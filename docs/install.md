# 安装

## 1. 选择上游仓库

原项目 `panxuc/fcitx5-wetypex` 已清空仓库（截至 2026-12-26 只剩一个 README，没有任何 Releases）。因此使用仍然活跃的 fork：

- **crrvx/fcitx5-wetypex**：最后提交 2026-12-18，在 3.0.3.697 基线之上多了语音内嵌预编辑可选（2e87ac15）和剪贴板 NUL 字节修复（c1c148fa）等提交
- 该 fork 不提供发布包，需要从源码构建
- 若之后上游或其它 fork 重新发布 deb / rpm，可优先使用官方包，并参考上游 `docs/installation.md`

## 2. 安装依赖（Debian / Ubuntu 系）

```bash
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  build-essential cmake ninja-build clang rustc pkg-config ca-certificates \
  libboost-dev libfcitx5core-dev libfcitx5config-dev libfcitx5utils-dev \
  fcitx5-modules-dev libfcitx5-qt6-dev libimecore-dev libimepinyin-dev \
  libjson-c-dev libssl-dev libcurl4-openssl-dev libfontconfig1-dev libwayland-dev \
  libc++-dev libc++abi-dev libc++1 llvm-libunwind1 \
  qt6-base-dev qt6-svg-dev qt6-webengine-dev liblayershellqtinterface-dev \
  ffmpeg opencc wl-clipboard libnotify-bin libpolkit-agent-1-0 pipewire-bin \
  python3 python3-fonttools python3-pil zenity
```

说明：

- Ubuntu 26.04 / Debian 13 不再提供 Qt5 版 LayerShellQt，用 Qt6 构建（`-DWETYPE_QT_VERSION=6 -DWETYPE_LAYER_SHELL=ON`）
- 系统 libcurl（Ubuntu 26.04 为 8.18，已启用 ws/wss）可替代默认 bundled 的 curl 8.22.0，用 `-DWETYPE_BUNDLED_CURL=OFF` 省掉一次源码下载
- 其他发行版的依赖见上游 `docs/installation.md`

## 3. 构建并安装

```bash
git clone https://github.com/crrvx/fcitx5-wetypex.git
cd fcitx5-wetypex
cmake -S . -B build -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX=/usr \
  -DCMAKE_C_COMPILER=clang \
  -DCMAKE_CXX_COMPILER=clang++ \
  -DWETYPE_QT_VERSION=6 \
  -DWETYPE_LAYER_SHELL=ON \
  -DWETYPE_BUNDLED_CURL=OFF
cmake --build build --parallel "$(nproc)"
sudo cmake --install build
sudo chmod 755 /usr/lib/*/fcitx5-wetypex/locale.so /usr/lib/*/fcitx5-wetypex/wcwss_bridge.so
sudo ldconfig
```

如果 CMake 拉取 libkqueue 很慢或失败，可以预先 clone 后指定路径（本机当时固定在提交 `46a3e130f88b0b0742575dcb01d77e336538024b`）：

```bash
git clone https://github.com/mheily/libkqueue.git /tmp/libkqueue
# cmake 参数里加：-DFETCHCONTENT_SOURCE_DIR_KQUEUE=/tmp/libkqueue
```

一键脚本见 [scripts/install-wetypex.sh](../scripts/install-wetypex.sh)：

```bash
sudo bash scripts/install-wetypex.sh
```

可用环境变量：`WETYPEX_WORK`（构建目录）、`WETYPEX_SRC`（本地源码目录）、`WETYPEX_REPO`、`WETYPEX_REF`、`WETYPEX_KQUEUE_SRC`、`WETYPEX_BUNDLED_CURL`。

## 4. 准备原版运行时（不要用 sudo）

```bash
fcitx5-wetypex-setup --download --accept-upstream-license
fcitx5-wetypex-setup --check --transport
```

`--accept-upstream-license` 表示已阅读并同意微信输入法上游许可。第二条命令以状态 0 退出且输出 `core_ready: true`、`missing_runtime` 和 `missing_ui` 为空，即准备完成。

运行时保存在 `~/.local/share/fcitx5-wetypex/runtime`（当前 3.0.3.697）。

## 5. 加入 Fcitx5 输入法列表

- 重启 Fcitx5 后运行 `fcitx5-configtool`，把 **WeTypeX** 添加到「默认」组
- 或直接参考 [configs/profile.example](../configs/profile.example) 合并 `~/.config/fcitx5/profile`
- 改完 profile 必须让 Fcitx5 重新读取（推荐直接注销重登），否则旧实例退出时可能把旧 profile 写回磁盘，原因见 [docs/notes.md](notes.md#fcitx5-配置的坑重要)

## 6. 重启 Fcitx5

KDE Plasma Wayland（KWin 托管）：

1. 系统设置 → 键盘 → 虚拟键盘：先选「无」并应用
2. 再选「Fcitx 5」并应用
3. 或直接注销重新登录

X11 / 自行启动 Fcitx5 的会话：`fcitx5 -r -d`。

## 7. 验证

```bash
fcitx5-diagnose | less
fcitx5-wetypex-setup --status
fcitx5-wetypex-setup --check --transport
```

确认 `fcitx5-diagnose` 中 WeTypeX 插件已加载、`fcitx5-remote -n` 能切到 `wetypex`。
