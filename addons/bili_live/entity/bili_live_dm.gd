## 弹幕信息
class_name BiliLiveDm
extends RefCounted

## 弹幕接收的直播间
var room_id: int = 0
## 用户UID（已废弃, 固定为0）
var uid: int = 0
## 用户唯一标识
var open_id: String = ""
## 用户在同一个开发者下的唯一标识
var union_id: String = ""
## 用户昵称
var uname: String = ""
## 弹幕内容
var msg: String = ""
## 消息唯一id
var msg_id: String = ""
## 对应房间勋章等级
var fans_medal_level: int = 0
## 粉丝勋章名
var fans_medal_name: String = ""
## 该房间粉丝勋章佩戴情况
var fans_medal_wearing_status: bool = false
## 大航海等级 1总督 2提督 3舰长
var guard_level: int = 0
## 弹幕发送时间秒级时间戳
var timestamp: int = 0
## 用户头像
var uface: String = ""
## 表情包图片地址
var emoji_img_url: String = ""
## 弹幕类型 0普通 1表情包
var dm_type: int = 0
## 直播荣耀等级
var glory_level: int = 0
## 被at用户唯一标识
var reply_open_id: String = ""
## 被at的用户昵称
var reply_uname: String = ""
## 是否是房管 0否 1是
var is_admin: int = 0


static func from_dict(data: Dictionary) -> BiliLiveDm:
	var e := BiliLiveDm.new()
	e.room_id = data.get("room_id", 0)
	e.uid = data.get("uid", 0)
	e.open_id = data.get("open_id", "")
	e.union_id = data.get("union_id", "")
	e.uname = data.get("uname", "")
	e.msg = data.get("msg", "")
	e.msg_id = data.get("msg_id", "")
	e.fans_medal_level = data.get("fans_medal_level", 0)
	e.fans_medal_name = data.get("fans_medal_name", "")
	e.fans_medal_wearing_status = data.get("fans_medal_wearing_status", false)
	e.guard_level = data.get("guard_level", 0)
	e.timestamp = data.get("timestamp", 0)
	e.uface = data.get("uface", "")
	e.emoji_img_url = data.get("emoji_img_url", "")
	e.dm_type = data.get("dm_type", 0)
	e.glory_level = data.get("glory_level", 0)
	e.reply_open_id = data.get("reply_open_id", "")
	e.reply_uname = data.get("reply_uname", "")
	e.is_admin = data.get("is_admin", 0)
	return e


func to_dict() -> Dictionary:
	return {
		"room_id": room_id, "uid": uid, "open_id": open_id, "union_id": union_id,
		"uname": uname, "msg": msg, "msg_id": msg_id,
		"fans_medal_level": fans_medal_level, "fans_medal_name": fans_medal_name,
		"fans_medal_wearing_status": fans_medal_wearing_status, "guard_level": guard_level,
		"timestamp": timestamp, "uface": uface, "emoji_img_url": emoji_img_url,
		"dm_type": dm_type, "glory_level": glory_level,
		"reply_open_id": reply_open_id, "reply_uname": reply_uname, "is_admin": is_admin,
	}
