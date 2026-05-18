extends Node

## Demo 脚本：展示 BiliLiveClient 的基本接入流程
## 不要在此处填写真实密钥

@onready var _client: BiliLiveClient = $BiliLiveClient
@onready var _label_state: Label = $UI/VBox/HBox/LabelState
@onready var _btn_start: Button = $UI/VBox/HBox/BtnStart
@onready var _btn_stop: Button = $UI/VBox/HBox/BtnStop
@onready var _log_list: ItemList = $UI/VBox/LogList


func _ready() -> void:
	_btn_start.pressed.connect(_on_btn_start)
	_btn_stop.pressed.connect(_on_btn_stop)

	_client.connected.connect(_on_connected)
	_client.disconnected.connect(_on_disconnected)
	_client.connection_failed.connect(_on_connection_failed)
	_client.api_error.connect(_on_api_error)
	_client.live_dm.connect(_on_live_dm)
	_client.live_send_gift.connect(_on_live_send_gift)
	_client.live_super_chat.connect(_on_live_super_chat)
	_client.live_guard.connect(_on_live_guard)
	_client.live_like.connect(_on_live_like)
	_client.live_room_enter.connect(_on_live_room_enter)
	_client.live_live_start.connect(_on_live_live_start)
	_client.live_live_end.connect(_on_live_live_end)
	_client.live_interaction_end.connect(_on_live_interaction_end)

	_update_ui()


func _on_btn_start() -> void:
	_client.start()
	_update_ui()


func _on_btn_stop() -> void:
	_client.stop()
	_update_ui()


func _on_connected() -> void:
	_add_log("[连接] 连接成功")
	_update_ui()


func _on_disconnected() -> void:
	_add_log("[连接] 已断开")
	_update_ui()


func _on_connection_failed(message: String) -> void:
	_add_log("[错误] 连接失败: " + message)
	_update_ui()


func _on_api_error(code: int, message: String, _raw: Dictionary) -> void:
	_add_log("[API错误] %d: %s" % [code, message])


func _on_live_dm(data: BiliLiveDm) -> void:
	_add_log("[弹幕] %s: %s" % [data.uname, data.msg])


func _on_live_send_gift(data: BiliLiveSendGift) -> void:
	_add_log("[礼物] %s 赠送 %s x%d" % [data.uname, data.gift_name, data.gift_num])


func _on_live_super_chat(data: BiliLiveSuperChat) -> void:
	_add_log("[醒目留言] %s (¥%d): %s" % [data.uname, data.rmb, data.message])


func _on_live_guard(data: BiliLiveGuard) -> void:
	var level_name_int : int = data.guard_level
	var level_name := ""
	if level_name_int == 1:
		level_name = "总督"
	elif level_name_int == 2:
		level_name = "提督"
	elif level_name_int == 3:
		level_name = "舰长"
	else:
		level_name = "未知"
	_add_log("[上舰] %s 开通 %s" % [
		data.user_info.uname if data.user_info else "未知",
		level_name
	])


func _on_live_like(data: BiliLiveLike) -> void:
	_add_log("[点赞] %s %s" % [data.uname, data.like_text])


func _on_live_room_enter(data: BiliLiveRoomEnter) -> void:
	_add_log("[进房] %s 进入直播间" % data.uname)


func _on_live_live_start(data: BiliLiveLiveStart) -> void:
	_add_log("[开播] 直播间 %d 开播: %s" % [data.room_id, data.title])


func _on_live_live_end(data: BiliLiveLiveEnd) -> void:
	_add_log("[下播] 直播间 %d 下播" % data.room_id)


func _on_live_interaction_end(data: BiliLiveInteractionEnd) -> void:
	_add_log("[推送结束] game_id: %s" % data.game_id)


func _add_log(text: String) -> void:
	_log_list.add_item(text)
	# 自动滚动到底部
	_log_list.ensure_current_is_visible()


func _update_ui() -> void:
	var state := _client.get_state()
	var state_names := {
		BiliLiveClient.State.IDLE: "空闲",
		BiliLiveClient.State.STARTING: "启动中",
		BiliLiveClient.State.CONNECTING: "连接中",
		BiliLiveClient.State.AUTHENTICATING: "鉴权中",
		BiliLiveClient.State.CONNECTED: "已连接",
		BiliLiveClient.State.STOPPING: "断开中",
		BiliLiveClient.State.RECONNECTING: "重连中",
		BiliLiveClient.State.FAILED: "失败",
	}
	_label_state.text = "状态: " + state_names.get(state, "未知")
	_btn_start.disabled = state in [
		BiliLiveClient.State.STARTING,
		BiliLiveClient.State.CONNECTING,
		BiliLiveClient.State.AUTHENTICATING,
		BiliLiveClient.State.CONNECTED,
	]
	_btn_stop.disabled = state in [
		BiliLiveClient.State.IDLE,
		BiliLiveClient.State.FAILED,
		BiliLiveClient.State.STOPPING,
	]
