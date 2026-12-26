# WeTypeX 微信输入法配置

在 Linux 上通过 Fcitx5 使用微信输入法（WeTypeX / fcitx5-wetypex）的部署记录：安装脚本、Fcitx5 配置模板和踩坑注意事项。

基于开源项目 [crrvx/fcitx5-wetypex](https://github.com/crrvx/fcitx5-wetypex)（原项目 [panxuc/fcitx5-wetypex](https://github.com/panxuc/fcitx5-wetypex)）。

## 适用环境

| 项目 | 版本 |
| --- | --- |
| 系统 | Linux Mint 27（Ubuntu 26.04 基线），x86_64 |
| 桌面 | KDE Plasma 6.6.7，Wayland 会话 |
| Fcitx5 | 5.1.19 |
| WeTypeX 适配层 | 3.0.3.697（crrvx fork，源码构建） |
| 原版运行时 | 3.0.3.697（官方服务下载） |

其他发行版可参考上游文档调整包名和 Qt 版本。

## 已实现的效果

- 微信输入法原版输入核心：全拼、双拼、五笔、云候选、模糊音、智能拼写
- 微信输入法外观主题，候选框深浅色跟随系统（`wetypex-light` / `wetypex-dark`）
- 输入法列表中显示中文名「微信输入法」
- 语音输入、问 AI、V 模式、日期时间快捷输入
- 跨设备剪贴板、个人词库、常用语同步
- KDE Plasma Wayland 原生输入法通道
- 星火应用商店（Electron）输入法修复

## 目录

```
configs/   可直接参考或复制的配置文件
scripts/   源码构建安装脚本、Electron 应用启动包装
docs/      安装、配置、注意事项文档
```

## 快速开始

1. 阅读 [docs/install.md](docs/install.md)，构建安装适配层并准备原版运行时。
2. 参考 [docs/configuration.md](docs/configuration.md)，套用配置模板。
3. 上线前先看 [docs/notes.md](docs/notes.md)，特别是 fcitx5 profile 被旧实例覆写、Wayland 下重启 Fcitx5 的方法和许可声明。

## 声明

> WeTypeX 是一个非官方的第三方开源项目，仅供个人学习交流使用，请于下载后 24 小时内删除。本项目并非由腾讯公司（Tencent）或其关联公司开发、维护或认可。可能包含微信输入法官方服务的遥测，且目前处于早期开发阶段。

本仓库只整理部署方法与配置，不包含、不分发任何微信输入法的专有代码、二进制文件或受版权保护的资源。原版输入核心、词典、模型、界面资源需由 `fcitx5-wetypex-setup` 从微信输入法官方服务获取，使用前需阅读并同意其上游许可；相关商标归腾讯公司所有。

本仓库的文档、脚本与配置模板采用 [MIT License](LICENSE)。WeTypeX 适配层代码同样为 MIT License。
