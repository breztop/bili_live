## 统一日志工具
class_name BiliLiveLogger
extends RefCounted

var _enabled: bool = true
var _tag: String = "BiliLive"


func _init(enabled: bool = true, tag: String = "BiliLive") -> void:
	_enabled = enabled
	_tag = tag


func info(msg: String) -> void:
	if not _enabled:
		return
	print("[%s %s] %s" % [_tag, _timestamp(), msg])


func warn(msg: String) -> void:
	if not _enabled:
		return
	printerr("[%s %s] [WARN] %s" % [_tag, _timestamp(), msg])


func error(msg: String) -> void:
	printerr("[%s %s] [ERROR] %s" % [_tag, _timestamp(), msg])


func _timestamp() -> String:
	return Time.get_datetime_string_from_system(false, true)
