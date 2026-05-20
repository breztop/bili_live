# BiliLive 插件说明

此文档与插件捆绑在一起，放在 `addons/bili_live/` 目录下。
当你直接传播该插件目录时，其他人无需访问项目根目录 README，就能直接读取使用说明。

## 1. 插件简介

`BiliLive` 是一个 Godot 插件，用于接入 Bilibili 直播开放平台，支持直播弹幕、礼物、醒目留言、上舰、点赞、进房、开播/下播等事件。

## 2. 快速开始

详细安装与使用指南请查看：

- `start.md`

## 3. 使用方法

### 3.1 添加节点

- 在场景中添加 `BiliLiveClient` 自定义节点。
- 建议将其放在场景根节点下，便于生命周期管理。

### 3.2 创建与绑定配置

- 使用 `BiliLiveConfig` 创建资源，并填写 `id_code`、`app_id`、`access_key_id`、`access_key_secret`。
- 将资源拖到 `BiliLiveClient` 的 `config` 属性上。

### 3.3 启动与停止

- `client.start()`：开始连接并进入直播互动玩法。
- `client.stop()`：主动断开连接。

## 4. 插件信息

- 名称：`bili_live`
- 作者：Breeze
- GitHub：https://github.com/breztop
- b站：https://space.bilibili.com/630698674
- 版本：1.0.0
