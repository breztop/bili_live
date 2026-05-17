## 跨房弹幕信息
class_name BiliLiveDmMirror
extends RefCounted

## 弹幕接收的直播间
var room_id: int = 0
## 用户唯一标识
var open_id: String = ""
## 用户昵称
var uname: String = ""
## 弹幕内容
var msg: String = ""
## 消息唯一id
var msg_id: String = ""
## 弹幕发送时间秒级时间戳
var timestamp: int = 0
## 用户头像
var uface: String = ""
## 来源直播间id
var source_room_id: int = 0


static func from_dict(data: Dictionary) -> BiliLiveDmMirror:
	var e := BiliLiveDmMirror.new()
	e.room_id = data.get("room_id", 0)
	e.open_id = data.get("open_id", "")
	e.uname = data.get("uname", "")
	e.msg = data.get("msg", "")
	e.msg_id = data.get("msg_id", "")
	e.timestamp = data.get("timestamp", 0)
	e.uface = data.get("uface", "")
	e.source_room_id = data.get("source_room_id", 0)
	return e


func to_dict() -> Dictionary:
	return {
		"room_id": room_id, "open_id": open_id, "uname": uname,
		"msg": msg, "msg_id": msg_id, "timestamp": timestamp,
		"uface": uface, "source_room_id": source_room_id,
	}
