## 开始直播信息
class_name BiliLiveLiveStart
extends RefCounted

var room_id: int = 0
var open_id: String = ""
var union_id: String = ""
var timestamp: int = 0
var title: String = ""
## 开播二级分区名称
var area_name: String = ""


static func from_dict(data: Dictionary) -> BiliLiveLiveStart:
	var e := BiliLiveLiveStart.new()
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
