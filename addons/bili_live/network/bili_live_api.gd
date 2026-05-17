## HTTP API 请求封装, 负责签名和请求
class_name BiliLiveApi
extends RefCounted

const _ERROR_MAP: Dictionary = {
	4000: "参数错误: 请检查必填参数, 参数大小限制",
	4001: "应用无效: 请检查header的x-bili-accesskeyid是否为空, 或者有效",
	4002: "签名异常: 请检查header的Authorization",
	4003: "请求过期: 请检查header的x-bili-timestamp",
	4004: "重复请求: 请检查header的x-bili-nonce",
	4005: "签名方法异常: 请检查header的x-bili-signature-method, 目前仅支持 HMAC-SHA256",
	4006: "版本异常: 请检查header的x-bili-version",
	4007: "IP白名单限制: 请确认请求服务器是否在报备的白名单内",
	4008: "权限异常: 请确认接口权限",
	4009: "接口访问限制: 请确认接口权限及请求频率",
	4010: "接口不存在: 请确认请求接口url",
	4011: "Content-Type 错误: 必须为 application/json",
	4012: "MD5 校验失败: Body 内容与 x-bili-content-md5 不符",
	4013: "Accept 错误: 必须为 application/json",
	5000: "服务异常: 请联系B站对接同学",
	5001: "请求超时: 请联系B站对接同学",
	5002: "请求超时: 请联系B站对接同学",
	5003: "配置错误: 请联系B站对接同学",
	5004: "房间白名单限制: 未上架的应用, 只能连接开发者自己的直播间",
	5005: "房间黑名单限制: 请联系B站对接同学",
	5011: "应用权限限制: 应用存在黑白名单限制",
	6000: "验证码错误: 验证码校验失败",
	6001: "手机号码错误: 检查手机号码",
	6002: "验证码已过期: 验证码超过规定有效期",
	6003: "验证码频率限制: 检查获取验证码的频率",
	6010: "房间号不能为空: 房间号不能为空",
	6011: "没有查询到房间: 没有查询到房间",
	6012: "主播信息为空: 主播信息为空",
	6013: "互玩游戏关闭失败: 互玩游戏关闭失败",
	6014: "插件关闭失败: 插件关闭失败",
	6015: "直播工具关闭失败: 直播工具关闭失败",
	7000: "不在游戏内: 当前房间未进行互动游戏",
	7001: "请求冷却期: 上个游戏正在结算中, 建议10秒后进行重试",
	7002: "房间重复游戏: 当前房间正在进行游戏",
	7003: "心跳过期: 当前 game_id 错误或互动游戏已关闭",
	7004: "批量心跳超过最大值: 批量心跳单次最大值为200",
	7005: "批量心跳ID重复: 批量心跳game_id存在重复",
	7007: "身份码错误: 请检查身份码是否正确",
	7008: "插件重复开启: 插件重复开启",
	7009: "无道具投放权限: 无道具投放权限",
	7010: "超过上限, 同一个应用单个直播间最多同时打开5个连接",
	8002: "项目无权限访问: 确认项目ID是否正确",
}

var _config: BiliLiveConfig
var _logger: BiliLiveLogger
var _http: HTTPRequest
var _crypto := Crypto.new()


func setup(http_node: HTTPRequest, config: BiliLiveConfig, logger: BiliLiveLogger) -> void:
	_http = http_node
	_config = config
	_logger = logger


## 获取可读的错误描述
static func get_error_detail(code: int) -> String:
	return _ERROR_MAP.get(code, "未知API错误 (Code: %d)" % code)


## 发起 POST 请求, 返回 { success, data, code }
func post(endpoint: String, params: Dictionary) -> Dictionary:
	var body_str := JSON.stringify(params)
	var headers := _build_headers(body_str)
	var url := _config.host + endpoint

	var err := _http.request(url, headers, HTTPClient.METHOD_POST, body_str)
	if err != OK:
		_logger.error("HTTPRequest 发起失败: %d" % err)
		return {"success": false, "data": {}, "code": -1}

	var result: Array = await _http.request_completed

	if result[0] != HTTPRequest.RESULT_SUCCESS:
		_logger.error("网络请求失败 (HTTPRequest Result: %d)" % result[0])
		return {"success": false, "data": {}, "code": -1}

	var body_raw: String = (result[3] as PackedByteArray).get_string_from_utf8()
	var parsed: Variant = JSON.parse_string(body_raw)
	if not parsed is Dictionary:
		_logger.error("JSON 解析失败: " + body_raw)
		return {"success": false, "data": {}, "code": -1}

	var json := parsed as Dictionary
	var code: int = json.get("code", -1)
	if code != 0:
		var msg := BiliLiveApi.get_error_detail(code)
		_logger.warn("API 错误 %d: %s" % [code, msg])
		return {"success": false, "data": json, "code": code}

	return {"success": true, "data": json.get("data", {}), "code": 0}


## 构造带签名的请求头
func _build_headers(body: String) -> PackedStringArray:
	# MD5
	var md5_ctx := HashingContext.new()
	md5_ctx.start(HashingContext.HASH_MD5)
	md5_ctx.update(body.to_utf8_buffer())
	var md5_str := md5_ctx.finish().hex_encode()

	var ts := str(int(Time.get_unix_time_from_system()))
	var nonce := str(randi() % 100000 + int(Time.get_unix_time_from_system()))

	var header_map := {
		"x-bili-timestamp": ts,
		"x-bili-signature-method": "HMAC-SHA256",
		"x-bili-signature-nonce": nonce,
		"x-bili-accesskeyid": _config.access_key_id,
		"x-bili-signature-version": "1.0",
		"x-bili-content-md5": md5_str,
	}

	var keys: Array = header_map.keys()
	keys.sort()
	var sign_str := ""
	for k in keys:
		sign_str += k + ":" + header_map[k] + "\n"
	sign_str = sign_str.trim_suffix("\n")

	var hmac := _crypto.hmac_digest(
		HashingContext.HASH_SHA256,
		_config.access_key_secret.to_utf8_buffer(),
		sign_str.to_utf8_buffer()
	)
	var signature := hmac.hex_encode()

	var headers := PackedStringArray()
	for k in keys:
		headers.append(k + ":" + header_map[k])
	headers.append("Authorization:" + signature)
	headers.append("Content-Type:application/json")
	headers.append("Accept:application/json")

	return headers
