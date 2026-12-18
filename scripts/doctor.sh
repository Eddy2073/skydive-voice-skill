#!/bin/bash
# Read-only diagnostics for SkydiveVoice. Prints no secret values.
set -u

APP="$HOME/Applications/SkydiveVoice.app"
KEY="$HOME/Library/Application Support/SkydiveVoice/doubao_api_key.txt"
DOMAIN="com.yasenaimaiti.SkydiveVoice"

echo "== macOS =="
sw_vers
uname -m

echo "== SkydiveVoice app =="
if [ -d "$APP" ]; then
  echo "app: $APP"
  /usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist" 2>/dev/null | sed 's/^/version: /'
  /usr/bin/codesign --verify --deep --strict "$APP" 2>/dev/null && echo 'signature: OK' || echo 'signature: FAIL'
  ls -l "$APP/Contents/MacOS/SkydiveVoice" 2>/dev/null | awk '{print "binary: "$5" bytes"}'
else
  echo "app: NOT FOUND"
fi

echo "== Process =="
pgrep -lf '[S]kydiveVoice.app/Contents/MacOS/SkydiveVoice' || echo 'SkydiveVoice is not running'

echo "== Settings =="
defaults read "$DOMAIN" 2>/dev/null || echo "no defaults yet"
echo -n 'skydive.launcherInput: '
defaults read com.openai.sky.dive skydive.launcherInput 2>/dev/null || echo '(unset)'

echo "== Doubao key =="
if [ -f "$KEY" ]; then
  stat -f 'exists: %z bytes; mode %Sp; owner %Su' "$KEY" 2>/dev/null
  # show permissions rule, not key content
  PERM=$(stat -f '%Lp' "$KEY" 2>/dev/null)
  if [ "$PERM" != "600" ]; then echo "WARN: chmod 600 '$KEY'  (currently $PERM)"; fi
else
  echo 'no doubao key file (local/Edge voice still works)'
fi

echo "== Runtime dependencies =="
if ls "$HOME"/.dsh/dsh-runtimes/*/dependencies/python/bin/python3 >/dev/null 2>&1; then
  PY=$(ls "$HOME"/.dsh/dsh-runtimes/*/dependencies/python/bin/python3 | head -1)
  echo "python: $PY ($($PY --version 2>&1))"
else
  echo 'python: DSH runtime not found; set SKYDIVEVOICE_PYTHON for Edge/Doubao voices'
fi
if [ -x /opt/homebrew/bin/ffplay ] || [ -x /usr/local/bin/ffplay ]; then
  echo "ffplay: $(command -v ffplay || echo /opt/homebrew/bin/ffplay) (Doubao streaming)"
else
  echo 'ffplay: missing (Doubao will download mp3 then afplay; slower)'
fi

echo "== Logging =="
if [ -f /tmp/skydivevoice-debug-on ]; then
  echo 'debug ON -> /tmp/skydivevoice-app.log'
else
  echo 'debug off (normal)'
fi

echo "== Permission checklist (manual) =="
echo 'System Settings > Privacy & Security > Screen & System Audio Recording: SkydiveVoice ON'
echo 'System Settings > Privacy & Security > Device Control and Data Access (Accessibility): SkydiveVoice ON'
echo 'Menu bar speaker: should read "正在监听 Skydive…（快速模式）"'
