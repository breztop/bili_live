## 点赞信息
class_name BiliLiveLike
extends RefCounted

var room_id: int = 0
var uid: int = 0
var open_id: String = ""
var union_id: String = ""
var uname: String = ""
var uface: String = ""
var timestamp: int = 0
## 点赞文案
var like_text: String = ""
## 对单个用户最近2秒点赞次数聚合
var like_count: int = 0
var fans_medal_wearing_status: bool = false
var fans_medal_name: String = ""
var fans_medal_level: int = 0
var msg_id: String = ""


static func from_dict(data: Dictionary) -> BiliLiveLike:
	var e := BiliLiveLike.new()
	e.room_id = data.get("room_id", 0)
	e.uid = data.get("uid", 0)
	e.open_id = data.get("open_id", "")
	e.union_id = data.get("union_id", "")
	e.uname = data.get("uname", "")
	e.uface = data.get("uface", "")
	e.timestamp = data.get("timestamp", 0)
	e.like_text = data.get("like_text", "")
	e.like_count = data.get("like_count", 0)
	e.fans_medal_wearing_status = data.get("fans_medal_wearing_status", false)
	e.fans_medal_name = data.get("fans_medal_name", "")
	e.fans_medal_level = data.get("fans_medal_level", 0)
	e.msg_id = data.get("msg_id", "")
	return e


func to_dict() -> Dictionary:
	return {
		"room_id": room_id, "uid": uid, "open_id": open_id, "union_id": union_id,
		"uname": uname, "uface": uface, "timestamp": timestamp, "like_text": like_text,
		"like_count": like_count, "fans_medal_wearing_status": fans_medal_wearing_status,
		"fans_medal_name": fans_medal_name, "fans_medal_level": fans_medal_level, "msg_id": msg_id,
	}
