# 配置参考

## 配置文件一览

| 作用 | 路径 | 本仓库模板 |
| --- | --- | --- |
| WeTypeX 主配置 | `~/.config/fcitx5/wetypex.json` | [configs/wetypex.json](../configs/wetypex.json) |
| 候选框主题 | `~/.config/fcitx5/conf/classicui.conf` | [configs/classicui.conf](../configs/classicui.conf) |
| 输入法列表 | `~/.config/fcitx5/profile` | [configs/profile.example](../configs/profile.example) |
| 中文显示名 | `~/.local/share/fcitx5/inputmethod/wetypex.conf` | [configs/inputmethod-wetypex.conf](../configs/inputmethod-wetypex.conf) |
| Wayland 环境变量 | `~/.config/environment.d/60-fcitx5.conf` | [configs/60-fcitx5.conf](../configs/60-fcitx5.conf) |
| Plasma 会话环境变量 | `~/.config/plasma-workspace/env/60-fcitx5.sh` | [configs/60-fcitx5.sh](../configs/60-fcitx5.sh) |
| KWin 输入法配置 | `~/.config/kwinrc` 的 `[Wayland]` 段 | [configs/kwin-wayland-ime.ini](../configs/kwin-wayland-ime.ini) |
| 星火商店 IME 包装 | `~/.local/bin/spark-store-ime` + 用户级 desktop | [scripts/spark-store-ime](../scripts/spark-store-ime)、[configs/spark-store.desktop](../configs/spark-store.desktop) |

## 1. 输入法列表

本机 `profile` 的「默认」组包含两个条目：`wetypex` 和 `keyboard-us`，用 `Ctrl + Space` 在中文输入法和英文键盘间切换。完整结构见 [configs/profile.example](../configs/profile.example)。

推荐用 `fcitx5-configtool` 修改并保存；手动合并模板后务必注销重登，让 Fcitx5 重新加载输入法组。

## 2. 显示名改为「微信输入法」

复制 [configs/inputmethod-wetypex.conf](../configs/inputmethod-wetypex.conf) 到 `~/.local/share/fcitx5/inputmethod/wetypex.conf`：

```bash
mkdir -p ~/.local/share/fcitx5/inputmethod
cp configs/inputmethod-wetypex.conf ~/.local/share/fcitx5/inputmethod/wetypex.conf
```

这是用户级覆盖，优先于 `/usr/share/fcitx5/inputmethod/wetypex.conf`。重启 Fcitx5 后，`fcitx5-configtool` 的列表里即显示「微信输入法」。

## 3. 候选外观与深浅色跟随

本机 `wetypex.json`：

```json
{
  "candidate_label_style": "fcitx",
  "candidate_size": 14,
  "theme_mode": 0,
  "voice_hold_shortcut": true,
  "voice_launch_shortcut": false,
  "device_clipboard_sync": true,
  "device_dictionary_sync": true,
  "device_phrase_sync": true
}
```

- `theme_mode`：`0` 跟随系统、`1` 浅色、`2` 深色
- `candidate_label_style`：`fcitx` 为 `1. 候选`，`wetype` 为微信风格的 `1候选`
- `candidate_size`：候选字号 14

`classicui.conf` 配置 Fcitx5 的候选窗口主题：

```ini
Font=Sans 14
Theme=wetypex-light
DarkTheme=wetypex-dark
UseDarkTheme=True
UseAccentColor=False
PreferTextIcon=False
```

`wetypex-light` / `wetypex-dark` 主题由 WeTypeX 首次设置创建在 `~/.local/share/fcitx5/themes/`，实际指向 `~/.local/share/fcitx5-wetypex/runtime/assets/fcitx5/themes/` 下的目录（符号链接），不要手动删除。

注意：`classicui.conf` 是所有输入法共用的；WeTypeX 切换主题也会改变其它输入法的候选窗口。

修改后通过 Fcitx5 的「重新加载配置」或注销重登生效，也可以直接改 `~/.config/fcitx5/wetypex.json` 后重启 Fcitx5 或在设置窗口切换一下外观项。

## 4. 常用按键

| 按键 | 作用 |
| --- | --- |
| `Shift`（单独按下松开） | 切换中英文 |
| `Ctrl + Space` | 切换输入法（WeTypeX ↔ keyboard-us） |
| `Ctrl + .` | 中文模式下临时切换中英文标点 |
| `-` / `=`、`[` / `]` | 候选翻页 |
| `=`（无组合输入时） | 用光标前文本问 AI |
| `v` + 空格（中文全拼） | 打开 V 快捷栏（计算、剪贴板、常用语、符号） |
| `Ctrl + Win + Shift` | 开始 / 结束语音输入 |
| `Ctrl + Win`（按住） | 按住说话，松开结束 |
| `Ctrl + Shift + F` | 简繁切换（默认关闭，本机 conf/chttrans.conf 已启用） |

全部快捷键、候选每页数量、标点、模糊音等都可以在 `fcitx5-wetypex-settings` 图形设置里调整。

## 5. 输入方式（全拼 / 双拼 / 五笔）

在 `fcitx5-wetypex-settings` → 输入 → 输入方式中切换，保存到 `wetypex.json` 的 `input_mode`（`pinyin`、`double_pinyin`、`wubi`）。

注意：`~/.config/fcitx5/conf/pinyin.conf` 里的 `ShuangpinProfile=Ziranma` 是 **Fcitx5 自带拼音** 的配置，对 WeTypeX 不生效。WeTypeX 有自己的双拼方案选择。

## 6. 设备同步（跨设备剪贴板 / 词库 / 常用语）

`wetypex.json` 中三个开关均为 `true`：

- `device_clipboard_sync`：跨设备剪贴板
- `device_dictionary_sync`：个人词库同步
- `device_phrase_sync`：常用语同步

常用命令：

```bash
fcitx5-wetypex-account pairing-code   # 生成六位匹配码，在手机微信输入法里确认配对
fcitx5-wetypex-account group-info     # 查看已关联设备和功能位（1 剪贴板，2 常用语，4 个人词库）
fcitx5-wetypex-account sync-now       # 立即请求同步词库与常用语
fcitx5-wetypex-account network-info   # 检查本地网络组件（不联网）
```

剪贴板同步在本机是 XWayland 静默路径（只能文本），延迟约 3~10 秒，详见 [docs/notes.md](notes.md#跨设备剪贴板同步)。

## 7. KDE Plasma Wayland

1. 系统设置 → 键盘 → 虚拟键盘 → 选择「Fcitx 5」
   - 等价于 `~/.config/kwinrc` 的 `[Wayland]`：`InputMethod=/usr/share/applications/org.fcitx.Fcitx5.desktop` 与 `VirtualKeyboardEnabled=true`（片段见 [configs/kwin-wayland-ime.ini](../configs/kwin-wayland-ime.ini)，请合并进现有 kwinrc，不要整文件覆盖）
2. 环境变量只保留 `XMODIFIERS=@im=fcitx`（给 XWayland 程序）：
   - `~/.config/environment.d/60-fcitx5.conf`
   - `~/.config/plasma-workspace/env/60-fcitx5.sh`（X11 会话分支里再补 GTK/QT/SDL 模块变量）
3. 不要在 Wayland 全局设置 `GTK_IM_MODULE` / `QT_IM_MODULE`：原生 Wayland 程序走 KWin 的 text-input 协议，设了反而会让 Qt/GTK 程序绕开 KWin，出现候选框不跟随光标或预编辑异常
4. 不要另加 Fcitx5 自启动项，Fcitx5 由 KWin 通过 `WAYLAND_SOCKET` 启动

修改 kwinrc / 环境变量后需要重启 KWin（注销重登）生效。

## 8. Electron / Chromium 应用输入法（星火商店）

星火应用商店是 Electron 37 / Chromium 138，默认在 Wayland 下不启用输入法。本机做法：

```bash
install -m 755 scripts/spark-store-ime ~/.local/bin/spark-store-ime
cp configs/spark-store.desktop ~/.local/share/applications/spark-store.desktop
```

（`configs/spark-store.desktop` 中的路径按实际用户名修改；用户级 .desktop 覆盖系统自带的 `/usr/share/applications/spark-store.desktop`。）

包装脚本做三件事：

- `unset ELECTRON_RUN_AS_NODE NODE_OPTIONS`，避免从某些终端继承环境后 Electron 被当成 Node 运行
- 设 `ELECTRON_OZONE_PLATFORM_HINT=wayland`，加 `--ozone-platform=wayland --enable-wayland-ime --wayland-text-input-version=3`
- 支持 `SPARK_STORE_IME=x11 spark-store` 回退到 XWayland + `GTK_IM_MODULE=fcitx`

其他 Electron 应用可通用：

```bash
env -u GTK_IM_MODULE -u QT_IM_MODULE <应用> --ozone-platform=wayland --enable-wayland-ime --wayland-text-input-version=3
```

## 9. 更新

- 设置窗口「升级和反馈」→「有新版本时自动更新」（`auto_update`，默认开）
- **原版运行时**：在用户目录热更新，输入空闲后自动切换，无需重启 Fcitx5；`fcitx5-wetypex-setup --status` 查看当前 / 默认 / 待应用版本
- **适配层**：软件包或源码更新后需要重启 Fcitx5 才加载新插件；KDE Wayland 用虚拟键盘切换或注销重登
- 手动更新运行时：`fcitx5-wetypex-setup --update --download --accept-upstream-license`
- 手动清理旧版本：`fcitx5-wetypex-setup --cleanup --dry-run`

## 10. 配置损坏时的恢复

退出 Fcitx5 → 备份并移走 `~/.config/fcitx5/wetypex.json` → 重新启动 Fcitx5，插件会按内置默认值生成新配置。`~/.local/share/fcitx5-wetypex/account` 与 `state` 保存配对身份和用户词库，请保持原样。
