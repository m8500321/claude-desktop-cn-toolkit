#!/usr/bin/env bash
set -euo pipefail

echo "=== Claude Desktop Environment Doctor (macOS Read-Only) ==="

if pgrep -x "Claude" >/dev/null 2>&1; then
  echo "[WARN] Claude process is currently running (quit completely before applying new 3P config)."
else
  echo "[OK] No lingering Claude process."
fi

APP_PATH=""
if [ -d "/Applications/Claude.app" ]; then
  APP_PATH="/Applications/Claude.app"
elif [ -d "$HOME/Applications/Claude.app" ]; then
  APP_PATH="$HOME/Applications/Claude.app"
fi

if [ -n "$APP_PATH" ]; then
  echo "[OK] Found Claude.app at: $APP_PATH"
  if command -v codesign >/dev/null 2>&1; then
    codesign -dv --verbose=2 "$APP_PATH" 2>&1 | grep -E "Authority=|TeamIdentifier=" || true
  fi
else
  echo "[INFO] Claude.app not found in /Applications or ~/Applications."
fi

if [ -d "/Library/Managed Preferences" ] && ls /Library/Managed\ Preferences/*claude* >/dev/null 2>&1; then
  echo "[WARN] Organization Managed Preferences detected under /Library/Managed Preferences/"
fi

LOCAL_LIB="$HOME/Library/Application Support/Claude-3p/configLibrary"
if [ -d "$LOCAL_LIB" ]; then
  echo "[OK] Local 3P configLibrary exists: $LOCAL_LIB"
else
  echo "[INFO] No local Claude-3p configLibrary found."
fi

echo "=== Diagnostic Complete ==="
