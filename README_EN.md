# Bili Live

[中文](README.md) | [English](README_EN.md)

A Godot plugin for integrating with the Bilibili Live Open Platform.

## Introduction

`BiliLive` is a Godot plugin for Bilibili live streaming integration. It supports live chat, gifts, highlighted messages, guard events, likes, room entry, live start/end, and other interactive live events.

## Features

- `BiliLiveClient` custom node for Godot scenes
- `BiliLiveConfig` resource for API keys and network settings
- HTTP API support for interacting with live playback
- WebSocket long-connection support for live event streaming
- Auto-reconnect, heartbeat maintenance, and logging

## Quick Start

For the full setup guide, see `addons/bili_live/start.md`.

## Directory Structure

- `addons/bili_live/` - plugin root
  - `bili_live.gd` - plugin registration script
  - `plugin.cfg` - plugin metadata
  - `core/` - client, config, logger, examples
  - `network/` - HTTP API and WebSocket management
  - `protocol/` - Bilibili live protocol packing/unpacking
  - `entity/` - event data definitions
  - `demo/` - example scene and script

## Documentation

- Chinese quick start: `addons/bili_live/start.md`
- Plugin info: `addons/bili_live/README.md`

## Example Scene

- `addons/bili_live/demo/bili_live_demo.tscn`
- `addons/bili_live/demo/bili_live_demo.gd`

## Notes

- Copy the `addons/bili_live/` directory into the target project's `addons/` folder.
- Enable the plugin in Godot's plugin settings to use `BiliLiveClient` and `BiliLiveConfig`.

## Video Tutorial
- [BiliLive Plugin Introduction and Usage Tutorial](https://www.bilibili.com/video/BV1VALD6MEf5)

## Author

- breztop - GitHub: [https://github.com/breztop](https://github.com/breztop)
- Bilibili: [https://space.bilibili.com/630698674](https://space.bilibili.com/630698674)
