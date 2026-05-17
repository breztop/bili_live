## Bilibili 直播开放平台接入客户端（主入口节点）
##
## 用法：
##   1. 在场景中添加 BiliLiveClient 节点
##   2. 为其指定一个 BiliLiveConfig Resource
##   3. 连接所需信号
##   4. 调用 start() 建立连接, 调用 stop() 主动断开
class_name BiliLiveClient
extends Node

# ── 信号 ────────────────────────────────────────────────────────────────────
## 连接建立并鉴权通过
signal connected
## 连接断开（包括主动断开和被动断开）
signal disconnected
## 连接失败（配置错误、网络错误等）
signal connection_failed(message: String)
## API 请求返回业务错误
signal api_error(code: int, message: String, raw_data: Dictionary)

## 收到原始直播数据（所有事件）
signal live_data(data: Dictionary)
## 弹幕
signal live_dm(data: BiliLiveDm)
## 跨房弹幕
signal live_dm_mirror(data: BiliLiveDmMirror)
## 礼物
signal live_send_gift(data: BiliLiveSendGift)
## 付费留言
signal live_super_chat(data: BiliLiveSuperChat)
## 付费留言下线
signal live_super_chat_del(data: BiliLiveSuperChatDel)
## 上舰
signal live_guard(data: BiliLiveGuard)
## 点赞
signal live_like(data: BiliLiveLike)
## 进房
signal live_room_enter(data: BiliLiveRoomEnter)
## 开播
signal live_live_start(data: BiliLiveLiveStart)
## 下播
signal live_live_end(data: BiliLiveLiveEnd)
## 消息推送结束
signal live_interaction_end(data: BiliLiveInteractionEnd)

# ── 客户端状态机 ─────────────────────────────────────────────────────────────
enum State {
	IDLE,
	STARTING,
	CONNECTING,
	AUTHENTICATING,
	CONNECTED,
	STOPPING,
	RECONNECTING,
	FAILED,
}

# ── 导出属性 ─────────────────────────────────────────────────────────────────
## 认证与网络配置
@export var config: BiliLiveConfig
## 进入场景树时自动连接
@export var auto_connect: bool = false

# ── 内部成员 ─────────────────────────────────────────────────────────────────
var _state: State = State.IDLE
var _game_id: String = ""
var _is_authenticated: bool = false
var _manual_stop: bool = false
var _reconnect_attempt: int = 0

var _logger: BiliLiveLogger
var _api: BiliLiveApi
var _ws: BiliLiveWebSocket

var _http: HTTPRequest

var _ws_heartbeat_timer: float = 0.0
var _app_heartbeat_timer: float = 0.0


# ── 生命周期 ─────────────────────────────────────────────────────────────────

func _ready() -> void:
	_http = HTTPRequest.new()
	add_child(_http)

	_logger = BiliLiveLogger.new(true if not config else config.print_log)
	_api = BiliLiveApi.new()
	_ws = BiliLiveWebSocket.new()

	if config:
		_api.setup(_http, config, _logger)
		_ws.setup(config, _logger)
		_logger = BiliLiveLogger.new(config.print_log)

	_ws.authenticated.connect(_on_ws_authenticated)
	_ws.closed.connect(_on_ws_closed)
	_ws.packet_received.connect(_on_ws_packet)

	if auto_connect and config:
		start()


func _process(delta: float) -> void:
	if _state == State.CONNECTED:
		_ws.poll(delta)

		_ws_heartbeat_timer -= delta
		if _ws_heartbeat_timer <= 0.0:
			_ws_heartbeat_timer = config.ws_heartbeat_interval
			_send_ws_heartbeat()

		_app_heartbeat_timer -= delta
		if _app_heartbeat_timer <= 0.0:
			_app_heartbeat_timer = config.app_heartbeat_interval
			_send_app_heartbeat()

	elif _state == State.RECONNECTING:
		_ws.poll(delta)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_cleanup()


# ── 公开 API ─────────────────────────────────────────────────────────────────

## 开始连接。若已在连接或已连接中, 安全返回。
func start() -> void:
	if _state in [State.STARTING, State.CONNECTING, State.AUTHENTICATING, State.CONNECTED]:
		return
	if not _validate_config():
		return
	_manual_stop = false
	_reconnect_attempt = 0
	await _do_start()


## 主动断开连接, 不触发自动重连。
func stop() -> void:
	_manual_stop = true
	_state = State.STOPPING
	await _do_stop()


## 当前连接状态
func get_state() -> State:
	return _state


## 当前 game_id（连接成功后有值）
func get_game_id() -> String:
	return _game_id


# ── 内部流程 ─────────────────────────────────────────────────────────────────

func _do_start() -> void:
	_state = State.STARTING
	_logger.info("正在开启互动玩法...")

	# 1. App Start
	var res := await _api.post("/v2/app/start", {"code": config.id_code, "app_id": config.app_id})
	if not res.success:
		var code: int = res.get("code", -1)
		var msg := BiliLiveApi.get_error_detail(code)
		_logger.error("App Start 失败: " + msg)
		api_error.emit(code, msg, res.data if res.data is Dictionary else {})
		_set_failed("App Start 失败: " + msg)
		return

	var data: Dictionary = res.data
	_game_id = data.get("game_info", {}).get("game_id", "")
	_logger.info("App Start 成功 (game_id: %s)" % _game_id)

	# 2. WebSocket 连接
	_state = State.CONNECTING
	var ws_info: Dictionary = data.get("websocket_info", {})
	var wss_links: Array = ws_info.get("wss_link", [])
	var auth_body: String = ws_info.get("auth_body", "")

	if wss_links.is_empty():
		_set_failed("服务器未返回 wss_link")
		return

	_state = State.AUTHENTICATING
	var ok := await _ws.connect_with_failover(wss_links, auth_body)
	if not ok:
		_set_failed("WebSocket 连接/鉴权失败")
		return
	# 鉴权成功由 _on_ws_authenticated 回调处理


func _do_stop() -> void:
	# 先结束 App 会话
	if not _game_id.is_empty():
		_logger.info("正在关闭互动玩法 (game_id: %s)" % _game_id)
		_api.post("/v2/app/end", {"game_id": _game_id, "app_id": config.app_id})
		_game_id = ""

	# 再关闭 WebSocket
	_ws.close()
	_is_authenticated = false
	_ws_heartbeat_timer = 0.0
	_app_heartbeat_timer = 0.0

	if _state != State.IDLE:
		_state = State.IDLE
		disconnected.emit()
	_logger.info("连接已关闭")


func _cleanup() -> void:
	_ws.close()


func _set_failed(reason: String) -> void:
	_state = State.FAILED
	_logger.error(reason)
	connection_failed.emit(reason)
	_maybe_reconnect()


func _maybe_reconnect() -> void:
	if _manual_stop or not config or not config.auto_reconnect:
		_state = State.IDLE
		return
	if config.reconnect_max_attempts > 0 and _reconnect_attempt >= config.reconnect_max_attempts:
		_logger.error("已达到最大重连次数 (%d), 放弃重连" % config.reconnect_max_attempts)
		_state = State.IDLE
		return

	_reconnect_attempt += 1
	var delay := minf(
		config.reconnect_base_delay * pow(2.0, _reconnect_attempt - 1),
		config.reconnect_max_delay
	)
	_logger.info("将在 %.1f 秒后进行第 %d 次重连..." % [delay, _reconnect_attempt])
	_state = State.RECONNECTING

	await get_tree().create_timer(delay).timeout
	if _manual_stop:
		_state = State.IDLE
		return
	await _do_start()


func _validate_config() -> bool:
	if not config:
		var msg := "缺少 BiliLiveConfig"
		_logger.error(msg)
		connection_failed.emit(msg)
		return false
	var errors := config.validate()
	if not errors.is_empty():
		var msg := "配置验证失败: " + ", ".join(errors)
		_logger.error(msg)
		connection_failed.emit(msg)
		return false
	return true


# ── 心跳 ─────────────────────────────────────────────────────────────────────

func _send_ws_heartbeat() -> void:
	_ws.send_packet(BiliLiveProto.pack(BiliLiveProto.OP_HEARTBEAT, PackedByteArray()))


func _send_app_heartbeat() -> void:
	if _game_id.is_empty():
		return
	_api.post("/v2/app/heartbeat", {"game_id": _game_id})


# ── WebSocket 回调 ────────────────────────────────────────────────────────────

func _on_ws_authenticated() -> void:
	_is_authenticated = true
	_state = State.CONNECTED
	_ws_heartbeat_timer = config.ws_heartbeat_interval
	_app_heartbeat_timer = config.app_heartbeat_interval
	_reconnect_attempt = 0
	_logger.info("连接并鉴权成功")
	connected.emit()


func _on_ws_closed(code: int, reason: String) -> void:
	if _state == State.STOPPING or _manual_stop:
		return
	_is_authenticated = false
	_logger.warn("ws被动断连 code=%d reason=%s" % [code, reason])
	_set_failed("ws断连: code=%d" % code)


func _on_ws_packet(raw: PackedByteArray) -> void:
	var packets := BiliLiveProto.unpack(raw)
	for p in packets:
		match p.op:
			BiliLiveProto.OP_HEARTBEAT_REPLY:
				if config and config.print_log:
					_logger.info("服务端心跳响应")
			BiliLiveProto.OP_SEND_SMS_REPLY:
				if p.json_data is Dictionary:
					_dispatch_event(p.json_data as Dictionary)


# ── 事件分发 ─────────────────────────────────────────────────────────────────

func _dispatch_event(json: Dictionary) -> void:
	var cmd: String = json.get("cmd", "")
	var data: Variant = json.get("data", {})
	var data_dict: Dictionary = data if data is Dictionary else {}

	if config and config.print_raw_data:
		_logger.info("RAW: " + str(json))

	live_data.emit(json)

	match StringName(cmd):
		BiliLiveCmd.DM:
			live_dm.emit(BiliLiveDm.from_dict(data_dict))
		BiliLiveCmd.DM_MIRROR:
			live_dm_mirror.emit(BiliLiveDmMirror.from_dict(data_dict))
		BiliLiveCmd.SEND_GIFT:
			live_send_gift.emit(BiliLiveSendGift.from_dict(data_dict))
		BiliLiveCmd.SUPER_CHAT:
			live_super_chat.emit(BiliLiveSuperChat.from_dict(data_dict))
		BiliLiveCmd.SUPER_CHAT_DEL:
			live_super_chat_del.emit(BiliLiveSuperChatDel.from_dict(data_dict))
		BiliLiveCmd.GUARD:
			live_guard.emit(BiliLiveGuard.from_dict(data_dict))
		BiliLiveCmd.LIKE:
			live_like.emit(BiliLiveLike.from_dict(data_dict))
		BiliLiveCmd.ROOM_ENTER:
			live_room_enter.emit(BiliLiveRoomEnter.from_dict(data_dict))
		BiliLiveCmd.LIVE_START:
			live_live_start.emit(BiliLiveLiveStart.from_dict(data_dict))
		BiliLiveCmd.LIVE_END:
			live_live_end.emit(BiliLiveLiveEnd.from_dict(data_dict))
		BiliLiveCmd.INTERACTION_END:
			live_interaction_end.emit(BiliLiveInteractionEnd.from_dict(data_dict))
