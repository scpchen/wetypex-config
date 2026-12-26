# 注意事项与踩坑记录

## 许可与合规

- WeTypeX 是非官方的第三方项目，与腾讯公司无关联；仅供个人学习交流，下载后 24 小时内删除。
- 可能包含微信输入法官方服务的遥测；项目处于早期开发阶段，许多功能未充分测试。
- 适配层代码是 MIT；原版输入核心、词典、模型、界面资源、商标归腾讯所有。本仓库不包含任何原版二进制或资源。
- 首次运行 `fcitx5-wetypex-setup --download --accept-upstream-license` 即表示接受微信输入法上游许可；运行时从官方服务下载并校验 SHA-256。
- 不要把自己的 `~/.local/share/fcitx5-wetypex/account`（账号身份）、`state`（词库/剪贴板状态）或任何设备码、匹配码提交到仓库。

## 选择上游与版本

- 原仓库 `panxuc/fcitx5-wetypex`（约 448 star）在 2026-12-14 之后被清空，只剩 README，没有 Releases，旧 README 里的 deb / rpm 下载链接已不可用。
- 使用活跃 fork `crrvx/fcitx5-wetypex`，最后提交 2026-12-18：相比 12-12 的 3.0.3.697-3 多了 `2e87ac15`（语音输入框内嵌预编辑可选并去重）和 `c1c148fa`（跳过含 NUL 字节的剪贴板文本）。
- fork 没有 Releases，只能源码构建；`scripts/install-wetypex.sh` 默认克隆该 fork 的 `main`，可用 `WETYPEX_REPO` / `WETYPEX_REF` 固定到某个提交或标签。
- 适配层版本与原版输入核心版本对应（`CMakeLists.txt` 的 `project(fcitx5-wetypex VERSION 3.0.3.697)`）；新版本发布后优先换成官方包。

## 构建相关

- Ubuntu 26.04 / Debian 13 没有 Qt5 版 LayerShellQt，必须用 Qt6 构建（`-DWETYPE_QT_VERSION=6 -DWETYPE_LAYER_SHELL=ON`），否则 CMake 报错或 Wayland 下 V 快捷栏不可用。
- 默认 `-DWETYPE_BUNDLED_CURL=ON` 会再下载一份 curl 8.22.0 源码；Ubuntu 26.04 系统 libcurl 8.18 已启用 ws/wss，用 `-DWETYPE_BUNDLED_CURL=OFF` 直接链接系统库。若 `fcitx5-wetypex-account network-info` 显示 `ws`/`wss` 为 false，改回 ON 重新构建。
- CMake 用 FetchContent 拉取 libkqueue 可能很慢或失败，可以预先把 `github.com/mheily/libkqueue` clone 下来，加 `-DFETCHCONTENT_SOURCE_DIR_KQUEUE=/path/to/libkqueue`；本机当时固定在提交 `46a3e130f88b0b0742575dcb01d77e336538024b`。
- 编译需要 clang、rustc、Qt6 WebEngine（问 AI 窗口）、LayerShellQt 开发包等完整依赖，缺一项 CMake 就会报错，清单见 [docs/install.md](install.md)。
- 安装后 `/usr/lib/<multiarch>/fcitx5-wetypex/locale.so` 和 `wcwss_bridge.so` 需要 755 权限（安装脚本已处理），否则非 root 用户无法加载翻译或网络桥。

## Fcitx5 配置的坑（重要）

- 改完 `~/.config/fcitx5/profile` 后，**旧的 Fcitx5 进程内存里仍是旧输入法列表**；它退出或崩溃时会把旧 profile 写回磁盘，`wetypex` 直接从列表消失。
  - 最稳：改完注销重新登录。
  - 或不重启：通过 D-Bus 调 `org.fcitx.Fcitx.Controller1.SetInputMethodGroupInfo` 把组名、布局和输入法列表同步进内存并落盘。
  - `fcitx5-remote -r` 只重载全局配置（config），不重载输入法组。
  - 不要调 `ResetIMList`：它会把当前组重置成键盘 + 拼音并可能覆写 profile。
- 直接用 `fcitx5-configtool` 修改并保存是安全的，它走 D-Bus 与运行中的 Fcitx5 同步。
- 中文显示名 `~/.local/share/fcitx5/inputmethod/wetypex.conf` 是用户级覆盖，优先于 `/usr/share/fcitx5/inputmethod/wetypex.conf`；改完重启 Fcitx5 生效。
- `~/.config/fcitx5/conf/pinyin.conf`（例如 `ShuangpinProfile=Ziranma`）只作用于 Fcitx5 自带拼音，与 WeTypeX 无关；WeTypeX 的输入方式在 `wetypex.json` 的 `input_mode` 或 `fcitx5-wetypex-settings` 里改。
- `classicui.conf` 是所有输入法共用的候选窗口配置；WeTypeX 切主题也会影响其它输入法。

## KDE Plasma Wayland

- KWin 托管 Fcitx5 时（`kwinrc [Wayland]` 的 `InputMethod` 与 `VirtualKeyboardEnabled=true`），Fcitx5 的 `CanRestart` 为 `false`，在终端另起的 `fcitx5` 拿不到 `WAYLAND_SOCKET`，应用程序会直接失去输入法。
- 正确的重启方式：系统设置 → 键盘 → 虚拟键盘 → 先选「无」并应用，再选「Fcitx 5」并应用；或者保存工作后注销重登。
- 不要再放一个 Fcitx5 自启动项，会和 KWin 托管冲突。
- Wayland 会话只保留 `XMODIFIERS=@im=fcitx`（给 XWayland 程序）；不要在环境变量里全局设 `GTK_IM_MODULE` / `QT_IM_MODULE`，否则原生 Wayland 的 Qt/GTK 应用会绕过 KWin 的 text-input 桥接，出现候选框位置错误、预编辑重复等问题。
- 改 `kwinrc` 或环境变量后要重启 KWin 会话（注销重登）。

## 跨设备剪贴板同步

- KWin 6.6 只公布 `ext_data_control_manager_v1`，而本机的 wl-clipboard 2.2.1 只支持 `zwlr_data_control`；WeTypeX 的 syncd 检测到不兼容后会走 XWayland 静默 helper。
  - 文本：双向可用（helper 的 `--read-text` 正常）
  - 图片：读取失败（`--read-image` 返回 1），图片同步暂不可用
- 同步守护进程轮询间隔约 3 秒，远端剪贴板有效期 300 秒，端到端延迟约 3~10 秒。
- 升级适配层后，旧的 `fcitx5-wetypex-syncd` 进程不会自动退出，需要注销重登；只重载配置不一定替换它。
- 排查状态：`~/.local/share/fcitx5-wetypex/state/sync-runtime.json`（`local_digest`、`remote_version`）、`fcitx5-wetypex-account group-info`（`func_switch` 的位：1 剪贴板、2 常用语、4 个人词库）。

## Electron 应用（星火商店）

- 星火商店是 Electron 37 / Chromium 138，Wayland 下默认不启用 IME；用 `~/.local/bin/spark-store-ime` 包装并通过用户级 `~/.local/share/applications/spark-store.desktop` 覆盖系统的 `Exec`。
- 某些环境会继承 `ELECTRON_RUN_AS_NODE=1`，直接运行 Electron 会报 `bad option`；包装脚本先 `unset ELECTRON_RUN_AS_NODE NODE_OPTIONS`。
- 星火商店已有实例在运行时（SingletonLock），新启动的实例会直接退出；改完配置先彻底退出再从菜单重开。
- 原生 Wayland 输入异常时可临时回退：`SPARK_STORE_IME=x11 spark-store`（XWayland + `GTK_IM_MODULE=fcitx`）。

## 数据目录与备份

| 内容 | 路径 |
| --- | --- |
| 当前原版运行时（软链） | `~/.local/share/fcitx5-wetypex/runtime` |
| 运行时版本代与快照 | `~/.local/share/fcitx5-wetypex/runtime-generations` |
| 账号身份与配对 | `~/.local/share/fcitx5-wetypex/account` |
| 词库、常用语、语音、同步状态 | `~/.local/share/fcitx5-wetypex/state` |
| 官方 ZIP 与共享缓存 | `~/.cache/fcitx5-wetypex/archives` |
| WeTypeX 配置 | `~/.config/fcitx5/wetypex.json` |

- 卸载软件包只删除 `/usr` 下的适配层，用户目录的 runtime、account、state 和配置全部保留，重装后可继续使用旧配对。
- 备份时只需要 `wetypex.json`、`~/.config/fcitx5/profile` 和 `~/.local/share/fcitx5-wetypex/` 下的 `account`、`state`、`runtime-history.json`，不要复制几百 MB 的 runtime。
- 彻底卸载时在确认不再需要配对身份与词库后再手动删除上面的目录。

## 常见故障排查

| 现象 | 处理 |
| --- | --- |
| 输入法列表中没有微信输入法 | `fcitx5-diagnose`；确认 `/usr/lib/*/fcitx5/wetypex.so`、`/usr/share/fcitx5/addon/wetypex.conf` 存在；按上文重启 Fcitx5 |
| 提示核心不可用 | `fcitx5-wetypex-setup --check`；`missing_runtime` 非空则 `--update --download --accept-upstream-license` |
| 界面缺少图标 | `fcitx5-wetypex-setup --icons-only --download --accept-upstream-license` |
| 没有云候选 | 关闭设置里的「单机模式」；`fcitx5-wetypex-account network-info` 看 `ws`/`wss`；`group-info` 看设备是否关联 |
| 语音没有结果 | `fcitx5-wetypex-voice status`；缺 VAD 资源时 `fcitx5-wetypex-setup --repair-voice-resources --download --accept-upstream-license` |
| 更新一直显示「已准备」 | 适配层升级后需重启 Fcitx5；显示「已准备就绪，将在输入结束后切换」则等待下一次空闲即可 |
| 候选字体被重置 | 字体由 `classicui.conf` 管理；WeTypeX 只有调「候选字号」时才会改字号 |
| Electron 应用没有候选框 | 见上文「Electron 应用（星火商店）」 |

## 其他

- 本配置在 KDE Plasma 6.6.7 Wayland（Linux Mint 27 / Ubuntu 26.04 基线，x86_64）验证；Hyprland、GNOME 等环境按上游文档对应小节调整。
- 云候选、在线语音、问 AI、隔空传送需要联网；设置里开「单机模式」可全部离线，本地离线语音需另外下载模型。
