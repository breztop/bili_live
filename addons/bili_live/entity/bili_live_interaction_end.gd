## 消息推送结束通知
class_name BiliLiveInteractionEnd
extends RefCounted

## 结束消息推送的 game_id
var game_id: String = ""
var timestamp: int = 0


static func from_dict(data: Dictionary) -> BiliLiveInteractionEnd:
	var e := BiliLiveInteractionEnd.new()
	e.game_id = data.get("game_id", "")
	e.timestamp = data.get("timestamp", 0)
	return e


func to_dict() -> Dictionary:
	return {"game_id": game_id, "timestamp": timestamp}
