## WebSocket 连接管理, 负责连接、poll、发包、收包、关闭
class_name BiliLiveWebSocket
extends RefCounted

## 连接建立且鉴权通过后触发
signal authenticated
## 连接被关闭时触发（code, reason）
signal closed(code: int, reason: String)
## 收到原始数据包时触发
signal packet_received(data: PackedByteArray)

var _ws := WebSocketPeer.new()
var _logger: BiliLiveLogger
var _config: BiliLiveConfig
var _was_open: bool = false


func setup(config: BiliLiveConfig, logger: BiliLiveLogger) -> void:
	_config = config
	_logger = logger


## 连接指定 URL 列表, 依次尝试, 鉴权成功返回 true
func connect_with_failover(urls: Array, auth_body: String) -> bool:
	for i in range(urls.size()):
		var url: String = urls[i]
		_logger.info("尝试连接ws集群 [%d/%d]: %s" % [i + 1, urls.size(), url])
		var ok := await _connect_and_auth(url, auth_body)
		if ok:
			_logger.info("ws连接并鉴权成功: %s" % url)
			return true
		_logger.warn("ws集群连接/鉴权失败, 切换下一个")
	_logger.error("所有ws集群均连接失败")
	return false


## 逐帧 poll, 在主节点 _process 中调用
func poll(delta: float) -> void:
	_ws.poll()
	var state := _ws.get_ready_state()

	if state == WebSocketPeer.STATE_OPEN:
		_was_open = true
		while _ws.get_available_packet_count() > 0:
			packet_received.emit(_ws.get_packet())

	elif state == WebSocketPeer.STATE_CLOSED and _was_open:
		_was_open = false
		closed.emit(_ws.get_close_code(), _ws.get_close_reason())


## 发送原始字节包
func send_packet(data: PackedByteArray) -> void:
	if _ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		_ws.put_packet(data)


## 主动关闭连接
func close() -> void:
	if _ws.get_ready_state() != WebSocketPeer.STATE_CLOSED:
		_ws.close()
	_was_open = false


## 是否处于 OPEN 状态
func is_open() -> bool:
	return _ws.get_ready_state() == WebSocketPeer.STATE_OPEN


# --- 内部 ---

func _connect_and_auth(url: String, auth_body: String) -> bool:
	_ws.close()
	_was_open = false

	var err := _ws.connect_to_url(url)
	if err != OK:
		_logger.warn("无法连接ws地址: %s" % url)
		return false

	# 等待连接建立或超时
	var elapsed := 0.0
	var timeout := _config.connect_timeout
	while _ws.get_ready_state() != WebSocketPeer.STATE_OPEN:
		if _ws.get_ready_state() == WebSocketPeer.STATE_CLOSED:
			_logger.warn("ws极短时间内失败: %s" % url)
			return false
		# 让出帧, 但需要外部场景树才能 await；此处用 Engine.get_main_loop().process_frame
		await Engine.get_main_loop().process_frame
		_ws.poll()
		elapsed += Engine.get_process_frames()  # rough approximation
		if elapsed > timeout * Engine.get_frames_per_second():
			_logger.warn("ws连接超时: %s" % url)
			_ws.close()
			return false

	# 发送鉴权包
	var pkt := BiliLiveProto.pack(BiliLiveProto.OP_AUTH, auth_body.to_utf8_buffer())
	_ws.put_packet(pkt)

	# 等待鉴权回包
	var auth_timeout := 5.0
	var auth_elapsed := 0.0
	while true:
		await Engine.get_main_loop().process_frame
		_ws.poll()
		auth_elapsed += Engine.get_main_loop().root.get_process_delta_time()
		if auth_elapsed > auth_timeout:
			_logger.warn("ws鉴权超时")
			_ws.close()
			return false
		while _ws.get_available_packet_count() > 0:
			var raw := _ws.get_packet()
			var packets := BiliLiveProto.unpack(raw)
			for p in packets:
				if p.op == BiliLiveProto.OP_AUTH_REPLY:
					var body_str := p.body.get_string_from_utf8()
					var json: Variant = JSON.parse_string(body_str)
					if json is Dictionary and (json as Dictionary).get("code") == 0:
						_was_open = true
						authenticated.emit()
						return true
					else:
						_logger.warn("ws鉴权失败: " + str(json))
						_ws.close()
						return false

	return false
