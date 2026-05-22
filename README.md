# Bili Live

[中文](README.md) | [English](README_EN.md)

Godot 插件：Bilibili 直播开放平台接入客户端。

## 介绍

`BiliLive` 是一个 Godot 插件，用于接入 Bilibili 直播开放平台。它支持直播弹幕、礼物、醒目留言、上舰、点赞、进房、开播/下播等直播互动事件。

## 快速开始

详细使用说明请查看插件目录下的 `addons/bili_live/start.md`。

## 目录结构

## 目录结构

- `addons/bili_live/` - 插件根目录
  - `bili_live.gd` - 插件注册脚本
  - `plugin.cfg` - 插件元信息
  - `core/` - 核心客户端、配置、日志、示例
  - `network/` - HTTP API 与 WebSocket 连接管理
  - `protocol/` - Bilibili 直播协议打包/解包
  - `entity/` - 事件数据结构定义
  - `demo/` - 使用示例场景与脚本

## 使用文档

- Chinese quick start: `addons/bili_live/start.md`
- Plugin info: `addons/bili_live/README.md`

## 示例场景

- `addons/bili_live/demo/bili_live_demo.tscn`
- `addons/bili_live/demo/bili_live_demo.gd`

## 说明

- 将 `addons/bili_live/` 目录复制到目标项目的 `addons/` 中即可使用。
- 启用插件后，可直接添加 `BiliLiveClient` 自定义节点并绑定 `BiliLiveConfig`。

## 视频讲解
- [BiliLive 插件介绍与使用教程](https://www.bilibili.com/video/BV1VALD6MEf5)

## 作者

- breztop - GitHub: [https://github.com/breztop](https://github.com/breztop)
- b站: [https://space.bilibili.com/630698674](https://space.bilibili.com/630698674)
- 版本：1.0.0
