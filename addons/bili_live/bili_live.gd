@tool
extends EditorPlugin

const _CLIENT_SCRIPT := preload("res://addons/bili_live/core/bili_live_client.gd")
const _CLIENT_ICON := preload("res://addons/bili_live/icon.png")


func _enter_tree() -> void:
	add_custom_type("BiliLiveClient", "Node", _CLIENT_SCRIPT, _CLIENT_ICON)
	print("[BiliLive] 插件已加载")


func _exit_tree() -> void:
	remove_custom_type("BiliLiveClient")
	print("[BiliLive] 插件已卸载")
