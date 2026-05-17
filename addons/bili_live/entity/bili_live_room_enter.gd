## 进入房间信息
class_name BiliLiveRoomEnter
extends RefCounted

var room_id: int = 0
var open_id: String = ""
var union_id: String = ""
var uname: String = ""
var uface: String = ""
var timestamp: int = 0


static func from_dict(data: Dictionary) -> BiliLiveRoomEnter:
	var e := BiliLiveRoomEnter.new()
	e.room_id = data.get("room_id", 0)
	e.open_id = data.get("open_id", "")
	e.union_id = data.get("union_id", "")
	e.uname = data.get("uname", "")
	e.uface = data.get("uface", "")
	e.timestamp = data.get("timestamp", 0)
	return e


func to_dict() -> Dictionary:
	return {
		"room_id": room_id, "open_id": open_id, "union_id": union_id,
		"uname": uname, "uface": uface, "timestamp": timestamp,
	}
