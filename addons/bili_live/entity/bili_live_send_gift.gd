## 礼物信息
class_name BiliLiveSendGift
extends RefCounted

## 直播间
var room_id: int = 0
## 用户UID（已废弃）
var uid: int = 0
## 用户唯一标识
var open_id: String = ""
## 用户在同一开发者下的唯一标识
var union_id: String = ""
## 送礼用户昵称
var uname: String = ""
## 送礼用户头像
var uface: String = ""
## 道具id
var gift_id: int = 0
## 道具名
var gift_name: String = ""
## 赠送数量
var gift_num: int = 0
## 礼物单价（1000=1元=10电池）
var price: int = 0
## 实际价值（1000=1元=10电池）
var r_price: int = 0
## 是否是付费道具
var paid: bool = false
## 实际送礼人的勋章等级
var fans_medal_level: int = 0
## 粉丝勋章名
var fans_medal_name: String = ""
## 该房间粉丝勋章佩戴情况
var fans_medal_wearing_status: bool = false
## 大航海等级
var guard_level: int = 0
## 收礼时间秒级时间戳
var timestamp: int = 0
## 消息唯一id
var msg_id: String = ""
## 道具icon
var gift_icon: String = ""
## 是否是combo道具
var combo_gift: bool = false
## 主播信息
var anchor_info: BiliLiveSendGift.AnchorInfo = null
## 连击信息
var combo_info: BiliLiveSendGift.ComboInfo = null
## 盲盒信息
var blind_gift: BiliLiveSendGift.BlindGift = null


static func from_dict(data: Dictionary) -> BiliLiveSendGift:
	var e := BiliLiveSendGift.new()
	e.room_id = data.get("room_id", 0)
	e.uid = data.get("uid", 0)
	e.open_id = data.get("open_id", "")
	e.union_id = data.get("union_id", "")
	e.uname = data.get("uname", "")
	e.uface = data.get("uface", "")
	e.gift_id = data.get("gift_id", 0)
	e.gift_name = data.get("gift_name", "")
	e.gift_num = data.get("gift_num", 0)
	e.price = data.get("price", 0)
	e.r_price = data.get("r_price", 0)
	e.paid = data.get("paid", false)
	e.fans_medal_level = data.get("fans_medal_level", 0)
	e.fans_medal_name = data.get("fans_medal_name", "")
	e.fans_medal_wearing_status = data.get("fans_medal_wearing_status", false)
	e.guard_level = data.get("guard_level", 0)
	e.timestamp = data.get("timestamp", 0)
	e.msg_id = data.get("msg_id", "")
	e.gift_icon = data.get("gift_icon", "")
	e.combo_gift = data.get("combo_gift", false)
	var anchor_dict := data.get("anchor_info", null)
	if anchor_dict is Dictionary:
		e.anchor_info = AnchorInfo.from_dict(anchor_dict)
	var combo_dict := data.get("combo_info", null)
	if combo_dict is Dictionary:
		e.combo_info = ComboInfo.from_dict(combo_dict)
	var blind_dict := data.get("blind_gift", null)
	if blind_dict is Dictionary:
		e.blind_gift = BlindGift.from_dict(blind_dict)
	return e


func to_dict() -> Dictionary:
	var dict := {
		"room_id": room_id, "uid": uid, "open_id": open_id, "union_id": union_id,
		"uname": uname, "uface": uface, "gift_id": gift_id, "gift_name": gift_name,
		"gift_num": gift_num, "price": price, "r_price": r_price, "paid": paid,
		"fans_medal_level": fans_medal_level, "fans_medal_name": fans_medal_name,
		"fans_medal_wearing_status": fans_medal_wearing_status, "guard_level": guard_level,
		"timestamp": timestamp, "msg_id": msg_id, "gift_icon": gift_icon, "combo_gift": combo_gift,
	}
	if anchor_info:
		dict["anchor_info"] = anchor_info.to_dict()
	if combo_info:
		dict["combo_info"] = combo_info.to_dict()
	if blind_gift:
		dict["blind_gift"] = blind_gift.to_dict()
	return dict


## 主播信息
class AnchorInfo:
	extends RefCounted
	var uid: int = 0
	var open_id: String = ""
	var union_id: String = ""
	var uname: String = ""
	var uface: String = ""

	static func from_dict(data: Dictionary) -> AnchorInfo:
		var e := AnchorInfo.new()
		e.uid = data.get("uid", 0)
		e.open_id = data.get("open_id", "")
		e.union_id = data.get("union_id", "")
		e.uname = data.get("uname", "")
		e.uface = data.get("uface", "")
		return e

	func to_dict() -> Dictionary:
		return {"uid": uid, "open_id": open_id, "union_id": union_id, "uname": uname, "uface": uface}


## 连击信息
class ComboInfo:
	extends RefCounted
	var combo_base_num: int = 0
	var combo_count: int = 0
	var combo_id: String = ""
	var combo_timeout: int = 0

	static func from_dict(data: Dictionary) -> ComboInfo:
		var e := ComboInfo.new()
		e.combo_base_num = data.get("combo_base_num", 0)
		e.combo_count = data.get("combo_count", 0)
		e.combo_id = data.get("combo_id", "")
		e.combo_timeout = data.get("combo_timeout", 0)
		return e

	func to_dict() -> Dictionary:
		return {"combo_base_num": combo_base_num, "combo_count": combo_count,
				"combo_id": combo_id, "combo_timeout": combo_timeout}


## 盲盒信息
class BlindGift:
	extends RefCounted
	var blind_gift_id: int = 0
	var status: bool = false

	static func from_dict(data: Dictionary) -> BlindGift:
		var e := BlindGift.new()
		e.blind_gift_id = data.get("blind_gift_id", 0)
		e.status = data.get("status", false)
		return e

	func to_dict() -> Dictionary:
		return {"blind_gift_id": blind_gift_id, "status": status}
