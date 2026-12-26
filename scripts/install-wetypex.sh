#!/usr/bin/env bash
set -euo pipefail

if [ "${EUID:-$(id -u)}" -ne 0 ]; then
  echo "请用 sudo 运行：sudo bash $0" >&2
  exit 1
fi

REPO="${WETYPEX_REPO:-https://github.com/crrvx/fcitx5-wetypex.git}"
REF="${WETYPEX_REF:-}"
TARGET_USER="${SUDO_USER:-$(id -un)}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
TARGET_UID="$(id -u "$TARGET_USER")"
TARGET_GID="$(id -g "$TARGET_USER")"
WORK="${WETYPEX_WORK:-$TARGET_HOME/.cache/wetypex-build}"
SRC="${WETYPEX_SRC:-$WORK/src/fcitx5-wetypex}"
BUILD="$WORK/build"
mkdir -p "$WORK" "$BUILD"
chown "$TARGET_UID:$TARGET_GID" "$WORK" "$BUILD"
exec > >(tee -a "$WORK/install.log") 2>&1

as_user() {
  runuser -u "$TARGET_USER" -- env HOME="$TARGET_HOME" USER="$TARGET_USER" XDG_RUNTIME_DIR="/run/user/$TARGET_UID" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$TARGET_UID/bus" "$@"
}

echo "==> [1/5] 安装构建与运行时依赖"
export DEBIAN_FRONTEND=noninteractive
apt-get -o Acquire::Retries=3 update -qq
DEPS=(
  build-essential cmake ninja-build clang rustc pkg-config ca-certificates
  libboost-dev libfcitx5core-dev libfcitx5config-dev libfcitx5utils-dev
  fcitx5-modules-dev libfcitx5-qt6-dev libimecore-dev libimepinyin-dev
  libjson-c-dev libssl-dev libcurl4-openssl-dev libfontconfig1-dev libwayland-dev
  libc++-dev libc++abi-dev libc++1 llvm-libunwind1
  qt6-base-dev qt6-svg-dev qt6-webengine-dev liblayershellqtinterface-dev
  ffmpeg opencc wl-clipboard libnotify-bin libpolkit-agent-1-0 pipewire-bin
  python3 python3-fonttools python3-pil zenity
)
apt-get -o Acquire::Retries=3 install -y --no-install-recommends "${DEPS[@]}"

echo "==> [2/5] 获取源码"
if [ ! -f "$SRC/CMakeLists.txt" ]; then
  mkdir -p "$(dirname "$SRC")"
  if [ -n "$REF" ]; then
    git clone --depth 1 -b "$REF" "$REPO" "$SRC"
  else
    git clone --depth 1 "$REPO" "$SRC"
  fi
fi

echo "==> [3/5] 配置并编译"
CMAKE_ARGS=(
  -DCMAKE_BUILD_TYPE=Release
  -DCMAKE_INSTALL_PREFIX=/usr
  -DCMAKE_C_COMPILER=clang
  -DCMAKE_CXX_COMPILER=clang++
  -DWETYPE_QT_VERSION="${WETYPE_QT_VERSION:-6}"
  -DWETYPE_LAYER_SHELL="${WETYPE_LAYER_SHELL:-ON}"
  -DWETYPE_BUNDLED_CURL="${WETYPEX_BUNDLED_CURL:-OFF}"
)
if [ -n "${WETYPEX_KQUEUE_SRC:-}" ]; then
  CMAKE_ARGS+=("-DFETCHCONTENT_SOURCE_DIR_KQUEUE=$WETYPEX_KQUEUE_SRC")
fi
as_user cmake -S "$SRC" -B "$BUILD" -G Ninja "${CMAKE_ARGS[@]}"
as_user cmake --build "$BUILD" --parallel "$(nproc)"

echo "==> [4/5] 安装到 /usr"
cmake --install "$BUILD" >/dev/null
LIBDIR="$(find /usr/lib -maxdepth 2 -type d -name fcitx5-wetypex | head -n1)"
if [ -n "$LIBDIR" ]; then
  chmod 755 "$LIBDIR/locale.so" "$LIBDIR/wcwss_bridge.so" 2>/dev/null || true
fi
ldconfig
if command -v update-desktop-database >/dev/null 2>&1; then update-desktop-database /usr/share/applications >/dev/null 2>&1 || true; fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then gtk-update-icon-cache -q -t /usr/share/icons/hicolor >/dev/null 2>&1 || true; fi

echo "==> [5/5] 准备原版运行时并加入输入法列表"
as_user fcitx5-wetypex-setup --download --accept-upstream-license
as_user fcitx5-wetypex-setup --check --transport || true
as_user python3 - "$TARGET_HOME" <<'PY'
import os, shutil, sys, time
home = sys.argv[1]
path = os.path.join(home, ".config/fcitx5/profile")
if not os.path.exists(path):
    print("未找到 fcitx5 profile，稍后用 fcitx5-configtool 添加")
    raise SystemExit(0)
text = open(path, encoding="utf-8").read()
if "Name=wetypex" in text:
    print("wetypex 已在输入法列表中")
    raise SystemExit(0)
shutil.copy2(path, path + ".bak-wetypex-" + time.strftime("%Y%m%d-%H%M%S"))
lines = text.splitlines()
items = [l for l in lines if l.startswith("[Groups/0/Items/")]
idx = next((i for i, l in enumerate(lines) if l.startswith("[GroupOrder]")), len(lines))
lines[idx:idx] = ["[Groups/0/Items/%d]" % len(items), "# Name", "Name=wetypex", "# Layout", "Layout=", ""]
open(path, "w", encoding="utf-8").write("\n".join(lines) + "\n")
PY
chown "$TARGET_UID:$TARGET_GID" "$TARGET_HOME/.config/fcitx5/profile" 2>/dev/null || true

echo "完成。注销重登（或系统设置→键盘→虚拟键盘：无 → Fcitx 5）后生效。"
