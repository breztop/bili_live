## 长连数据协议：打包/解包 Bilibili 直播二进制帧
class_name BiliLiveProto
extends RefCounted

## Header 固定长度
const HEADER_LEN: int = 16
## 普通 JSON 包版本
const VER_JSON: int = 0
## Zlib 压缩包版本
const VER_ZLIB: int = 2
## Brotli 压缩包版本（部分服务器使用）
const VER_BROTLI: int = 3

## 客户端发送的心跳包
const OP_HEARTBEAT: int = 2
## 服务器收到心跳包的回复
const OP_HEARTBEAT_REPLY: int = 3
## 服务器推送的业务消息包
const OP_SEND_SMS_REPLY: int = 5
## 客户端发送的鉴权包（第一个包）
const OP_AUTH: int = 7
## 服务器收到鉴权包后的回复
const OP_AUTH_REPLY: int = 8


## 单个解析完成的数据包
class Packet:
	extends RefCounted
	## 整个 Packet 长度, 包含 Header
	var packet_len: int = 0
	## Header 长度, 固定 16
	var header_len: int = 0
	## 版本
	var ver: int = 0
	## 消息类型
	var op: int = 0
	## 保留字段
	var seq: int = 0
	## 消息体原始字节
	var body: PackedByteArray = PackedByteArray()
	## 业务 JSON 数据（仅 OP_SEND_SMS_REPLY 有效）
	var json_data: Variant = null


## 打包数据（Client -> Server）
static func pack(op: int, body: PackedByteArray, seq: int = 1) -> PackedByteArray:
	var header_len := HEADER_LEN
	var packet_len := body.size() + header_len

	var buf := StreamPeerBuffer.new()
	buf.big_endian = true
	buf.put_32(packet_len)
	buf.put_16(header_len)
	buf.put_16(0)  # ver = 0 for outgoing
	buf.put_32(op)
	buf.put_32(seq)
	buf.put_data(body)

	return buf.data_array


## 解包数据（Server -> Client）, 返回 Packet 数组
## 对非法长度做保护, 不会死循环或越界
static func unpack(data: PackedByteArray) -> Array[Packet]:
	var packets: Array[Packet] = []
	var offset: int = 0
	var total_len := data.size()

	while offset < total_len:
		if total_len - offset < HEADER_LEN:
			break

		var buf := StreamPeerBuffer.new()
		buf.data_array = data
		buf.big_endian = true
		buf.seek(offset)

		var packet_len := buf.get_32()
		var header_len := buf.get_16()
		var ver := buf.get_16()
		var op := buf.get_32()
		var seq := buf.get_32()

		# 合法性校验
		if packet_len < HEADER_LEN or offset + packet_len > total_len:
			printerr("[BiliLiveProto] 非法 packet_len=%d, 跳过剩余数据" % packet_len)
			break

		var body := data.slice(offset + header_len, offset + packet_len)
		offset += packet_len

		match ver:
			VER_ZLIB:
				var decompressed := body.decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE)
				if not decompressed.is_empty():
					packets.append_array(unpack(decompressed))
				else:
					printerr("[BiliLiveProto] Zlib 解压失败: op=%d body_size=%d" % [op, body.size()])
			VER_BROTLI:
				# Godot 暂不内置 Brotli, 跳过并记录
				printerr("[BiliLiveProto] Brotli 暂不支持: op=%d body_size=%d" % [op, body.size()])
			_:
				var p := Packet.new()
				p.packet_len = packet_len
				p.header_len = header_len
				p.ver = ver
				p.op = op
				p.seq = seq
				p.body = body

				if op == OP_SEND_SMS_REPLY:
					var json_str := body.get_string_from_utf8()
					var parsed: Variant = JSON.parse_string(json_str)
					if parsed is Dictionary:
						p.json_data = parsed as Dictionary

				packets.append(p)

	return packets
