## 大航海（上舰）信息
class_name BiliLiveGuard
extends RefCounted

## 大航海等级 1总督 2提督 3舰长
var guard_level: int = 0
var guard_num: int = 0
## 大航海单位（正常为"月"）
var guard_unit: String = ""
## 大航海金瓜子价格
var price: int = 0
var fans_medal_level: int = 0
var fans_medal_name: String = ""
var fans_medal_wearing_status: bool = false
var timestamp: int = 0
var room_id: int = 0
var msg_id: String = ""
var user_info: BiliLiveGuard.UserInfo = null


static func from_dict(data: Dictionary) -> BiliLiveGuard:
	var e := BiliLiveGuard.new()
	e.guard_level = data.get("guard_level", 0)
	e.guard_num = data.get("guard_num", 0)
	e.guard_unit = data.get("guard_unit", "")
	e.price = data.get("price", 0)
	e.fans_medal_level = data.get("fans_medal_level", 0)
	e.fans_medal_name = data.get("fans_medal_name", "")
	e.fans_medal_wearing_status = data.get("fans_medal_wearing_status", false)
	e.timestamp = data.get("timestamp", 0)
	e.room_id = data.get("room_id", 0)
	e.msg_id = data.get("msg_id", "")
	var ui := data.get("user_info", null)
	if ui is Dictionary:
		e.user_info = UserInfo.from_dict(ui)
	return e


func to_dict() -> Dictionary:
	var dict := {
		"guard_level": guard_level, "guard_num": guard_num, "guard_unit": guard_unit,
		"price": price, "fans_medal_level": fans_medal_level, "fans_medal_name": fans_medal_name,
		"fans_medal_wearing_status": fans_medal_wearing_status, "timestamp": timestamp,
		"room_id": room_id, "msg_id": msg_id,
	}
	if user_info:
		dict["user_info"] = user_info.to_dict()
	return dict


class UserInfo:
	extends RefCounted
	var uid: int = 0
	var open_id: String = ""
	var union_id: String = ""
	var uname: String = ""
	var uface: String = ""

	static func from_dict(data: Dictionary) -> UserInfo:
		var e := UserInfo.new()
		e.uid = data.get("uid", 0)
		e.open_id = data.get("open_id", "")
		e.union_id = data.get("union_id", "")
		e.uname = data.get("uname", "")
		e.uface = data.get("uface", "")
		return e

	func to_dict() -> Dictionary:
		return {"uid": uid, "open_id": open_id, "union_id": union_id, "uname": uname, "uface": uface}
