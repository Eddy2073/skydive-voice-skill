#!/bin/bash
# Remove the SkydiveVoice app and its local settings. Does NOT delete TCC entries automatically.
set -euo pipefail

APP="$HOME/Applications/SkydiveVoice.app"
DATA="$HOME/Library/Application Support/SkydiveVoice"

pkill -f '[S]kydiveVoice.app/Contents/MacOS/SkydiveVoice' 2>/dev/null || true
rm -rf "$APP"
rm -rf "$DATA"
defaults delete com.yasenaimaiti.SkydiveVoice 2>/dev/null || true
rm -f /tmp/skydivevoice-debug-on /tmp/skydivevoice-app.log

cat <<'TXT'
已删除 SkydiveVoice.app、豆包密钥文件和 UserDefaults。
请到系统设置的「录屏与系统录音」「设备控制和数据访问」里移除 SkydiveVoice 的残留开关。
豆包 API Key 还可在火山引擎控制台「API Key 管理」里停用/删除。
TXT
