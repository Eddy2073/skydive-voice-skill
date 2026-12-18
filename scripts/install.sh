#!/bin/bash
# Install SkydiveVoice from this skill's release zip. Does NOT touch TCC settings.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
ZIP="$ROOT/release/SkydiveVoice-0.1.0.zip"
APPS="$HOME/Applications"
APP="$APPS/SkydiveVoice.app"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "SkydiveVoice 只适用于 macOS。" >&2
  exit 1
fi
if [[ ! -f "$ZIP" ]]; then
  echo "找不到 $ZIP" >&2
  exit 1
fi

echo "安装到: $APP"
pkill -f '[S]kydiveVoice.app/Contents/MacOS/SkydiveVoice' 2>/dev/null || true
mkdir -p "$APPS"

TMP="$(mktemp -d /tmp/skydivevoice-install.XXXXXX)"
trap 'rm -rf "$TMP"' EXIT
ditto -x -k "$ZIP" "$TMP"
if [[ ! -d "$TMP/SkydiveVoice.app" ]]; then
  echo "压缩包里没有 SkydiveVoice.app" >&2
  exit 1
fi

rm -rf "$APP"
ditto "$TMP/SkydiveVoice.app" "$APP"
xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true

if ! /usr/bin/codesign --verify --deep --strict "$APP" 2>/dev/null; then
  echo "警告：ad-hoc 签名校验失败。请重新下载发布包。" >&2
  exit 1
fi

open "$APP"
cat <<'TXT'

已安装并打开。接下来必须由你亲手在系统设置里授权（脚本不能代点）：

  1. 屏幕录制： 系统设置 → 隐私与安全性 → 录屏与系统录音 → 打开 SkydiveVoice
  2. 辅助功能： 系统设置 → 隐私与安全性 → 设备控制和数据访问 → 打开 SkydiveVoice

每改完一个权限，退出 App 再打开一次（菜单栏喇叭 → 退出 SkydiveVoice，或 kill 后 open）。
成功时菜单栏喇叭里会显示「正在监听 Skydive…（快速模式）」。

注意：每次重新安装（ad-hoc 签名改变）都会让 macOS 重新要求这两个权限；授权一次后不要再重装。
TXT
