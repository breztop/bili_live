# BiliLive 快速开始

## 1. 插件简介

`BiliLive` 是一个 Godot 插件，用于接入 Bilibili 直播开放平台。它支持直播弹幕、礼物、醒目留言、上舰、点赞、进房、开播/下播等直播互动事件，并提供自动重连与日志输出。

## 2. 安装方法

1. 将整个 `addons/bili_live/` 目录复制到目标 Godot 项目的 `addons/` 目录。
2. 启动目标项目的 Godot 编辑器。
3. 打开 `Project -> Project Settings -> Plugins`。
4. 找到 `bili_live` 插件并启用。

## 3. 添加客户端节点

- 在场景中添加 `BiliLiveClient` 自定义节点。
- 建议将其放在场景根节点下，便于生命周期管理。

## 4. 创建并配置资源

1. 在 `FileSystem` 面板中右键项目目录，选择 `New Resource`。
2. 选择 `BiliLiveConfig`。
3. 保存资源，并填写以下字段：
   - `id_code`：主播身份码
   - `app_id`：项目 ID
   - `access_key_id`：开发者 Access Key
   - `access_key_secret`：开发者 Secret Key
4. 根据需要调整网络与重连参数。

## 5. 绑定配置

- 选中场景中的 `BiliLiveClient` 节点。
- 在 Inspector 中将已创建的 `BiliLiveConfig` 资源拖到 `config` 属性上。
- 如果希望随场景加载自动连接，可启用 `auto_connect`。

## 6. 连接信号

推荐连接以下信号：

- `connected`
- `disconnected`
- `connection_failed`
- `api_error`
- `live_dm`
- `live_dm_mirror`
- `live_send_gift`
- `live_super_chat`
- `live_super_chat_del`
- `live_guard`
- `live_like`
- `live_room_enter`
- `live_live_start`
- `live_live_end`
- `live_interaction_end`

## 7. 启动与停止

- `client.start()`：开始连接并进入直播互动玩法。
- `client.stop()`：主动断开连接。

## 8. 示例场景

项目已提供示例场景：

- `addons/bili_live/demo/bili_live_demo.tscn`
- `addons/bili_live/demo/bili_live_demo.gd`

该示例演示了绑定客户端、连接信号、启动/停止和输出事件日志的完整流程。

## 9. 资源说明

`BiliLiveConfig` 支持以下参数：

- `host`：API 地址，默认 `https://live-open.biliapi.com`
- `connect_timeout`：WebSocket 连接超时
- `request_timeout`：HTTP 请求超时
- `ws_heartbeat_interval`：WebSocket 心跳间隔
- `app_heartbeat_interval`：应用心跳间隔
- `auto_reconnect`：是否启用自动重连
- `reconnect_max_attempts`：最大重连次数，0 表示无限
- `reconnect_base_delay`：重连基础延迟
- `reconnect_max_delay`：重连最大延迟
- `print_log`：是否打印日志
- `print_raw_data`：是否打印原始直播数据

## 10. 注意事项

- 不要在公共仓库中提交真实的 `access_key_secret` 或其他密钥。
- `id_code`、`app_id`、`access_key_id` 和 `access_key_secret` 均为必填项。
- 只有通过官方直播开放平台授权的项目才能正常连接。
