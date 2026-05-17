## 结束直播信息
class_name BiliLiveLiveEnd
extends RefCounted

var room_id: int = 0
var open_id: String = ""
var union_id: String = ""
var timestamp: int = 0
var title: String = ""
var area_name: String = ""


static func from_dict(data: Dictionary) -> BiliLiveLiveEnd:
	var e := BiliLiveLiveEnd.new()
	e.room_id = data.get("room_id", 0)
	e.open_id = data.get("open_id", "")
	e.union_id = data.get("union_id", "")
	e.timestamp = data.get("timestamp", 0)
	e.title = data.get("title", "")
	e.area_name = data.get("area_name", "")
	return e


func to_dict() -> Dictionary:
	return {
		"room_id": room_id, "open_id": open_id, "union_id": union_id,
		"timestamp": timestamp, "title": title, "area_name": area_name,
	}
