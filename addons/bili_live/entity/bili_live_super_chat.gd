## 付费留言信息
class_name BiliLiveSuperChat
extends RefCounted

var room_id: int = 0
var uid: int = 0
var open_id: String = ""
var union_id: String = ""
var uname: String = ""
var uface: String = ""
## 留言id（风控场景下撤回留言需要）
var message_id: int = 0
var message: String = ""
var msg_id: String = ""
## 支付金额（元）
var rmb: int = 0
var timestamp: int = 0
var start_time: int = 0
var end_time: int = 0
var guard_level: int = 0
var fans_medal_level: int = 0
var fans_medal_name: String = ""
var fans_medal_wearing_status: bool = false


static func from_dict(data: Dictionary) -> BiliLiveSuperChat:
	var e := BiliLiveSuperChat.new()
	e.room_id = data.get("room_id", 0)
	e.uid = data.get("uid", 0)
	e.open_id = data.get("open_id", "")
	e.union_id = data.get("union_id", "")
	e.uname = data.get("uname", "")
	e.uface = data.get("uface", "")
	e.message_id = data.get("message_id", 0)
	e.message = data.get("message", "")
	e.msg_id = data.get("msg_id", "")
	e.rmb = data.get("rmb", 0)
	e.timestamp = data.get("timestamp", 0)
	e.start_time = data.get("start_time", 0)
	e.end_time = data.get("end_time", 0)
	e.guard_level = data.get("guard_level", 0)
	e.fans_medal_level = data.get("fans_medal_level", 0)
	e.fans_medal_name = data.get("fans_medal_name", "")
	e.fans_medal_wearing_status = data.get("fans_medal_wearing_status", false)
	return e


func to_dict() -> Dictionary:
	return {
		"room_id": room_id, "uid": uid, "open_id": open_id, "union_id": union_id,
		"uname": uname, "uface": uface, "message_id": message_id, "message": message,
		"msg_id": msg_id, "rmb": rmb, "timestamp": timestamp, "start_time": start_time,
		"end_time": end_time, "guard_level": guard_level, "fans_medal_level": fans_medal_level,
		"fans_medal_name": fans_medal_name, "fans_medal_wearing_status": fans_medal_wearing_status,
	}
