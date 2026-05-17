## 付费留言下线信息
class_name BiliLiveSuperChatDel
extends RefCounted

var room_id: int = 0
## 留言id列表
var message_ids: Array = []
var msg_id: String = ""


static func from_dict(data: Dictionary) -> BiliLiveSuperChatDel:
	var e := BiliLiveSuperChatDel.new()
	e.room_id = data.get("room_id", 0)
	e.message_ids = data.get("message_ids", [])
	e.msg_id = data.get("msg_id", "")
	return e


func to_dict() -> Dictionary:
	return {"room_id": room_id, "message_ids": message_ids, "msg_id": msg_id}
