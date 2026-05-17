## 存储进行长连的认证信息
class_name BiliLiveConfig
extends Resource

@export_group("身份认证")
## 主播身份码 (必填)
@export var id_code: String = ""
## 项目ID (必填)
@export var app_id: int = 0
## 开发者 Access Key (必填)
@export var access_key_id: String = ""
## 开发者 Secret Key (必填)
@export var access_key_secret: String = ""

@export_group("网络配置")
## API地址
@export var host: String = "https://live-open.biliapi.com"
## WebSocket 连接超时 (秒)
@export var connect_timeout: float = 5.0
## HTTP 请求超时 (秒)
@export var request_timeout: float = 10.0
## WebSocket 心跳间隔 (秒)
@export var ws_heartbeat_interval: float = 20.0
## 项目心跳间隔 (秒)
@export var app_heartbeat_interval: float = 20.0

@export_group("重连")
## 是否启用自动重连
@export var auto_reconnect: bool = true
## 最大重连次数 (0 为无限)
@export var reconnect_max_attempts: int = 5
## 重连基础延迟 (秒)
@export var reconnect_base_delay: float = 1.0
## 重连最大延迟 (秒)
@export var reconnect_max_delay: float = 30.0

@export_group("调试")
## 是否打印日志
@export var print_log: bool = true
## 是否打印原始直播数据
@export var print_raw_data: bool = false


## 校验配置, 返回错误信息列表（空则通过）
func validate() -> Array[String]:
	var errors: Array[String] = []
	if id_code.is_empty():
		errors.append("缺少主播身份码 (id_code)")
	if app_id <= 0:
		errors.append("项目ID无效 (app_id)")
	if access_key_id.is_empty():
		errors.append("缺少开发者 Access Key (access_key_id)")
	if access_key_secret.is_empty():
		errors.append("缺少开发者 Secret Key (access_key_secret)")
	if ws_heartbeat_interval <= 0.0:
		errors.append("ws_heartbeat_interval 必须大于 0")
	if app_heartbeat_interval <= 0.0:
		errors.append("app_heartbeat_interval 必须大于 0")
	return errors
