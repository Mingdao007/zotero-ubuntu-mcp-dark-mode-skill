#!/usr/bin/env bash
set -euo pipefail

PROFILE_DIR="$HOME/.zotero/zotero/6gz5ey7t.default"
LOG_FILE="/tmp/zotero_restart_x11.log"

echo "[1] stop existing Zotero processes"
pkill -f 'zotero-bin -app /opt/zotero/app/application.ini' 2>/dev/null || true
pkill -f 'zotero-bin -contentproc' 2>/dev/null || true
sleep 1

echo "[2] clear stale lock files"
rm -f "$PROFILE_DIR/.parentlock" "$PROFILE_DIR/lock"

echo "[3] start Zotero in X11 desktop session"
setsid env \
  DISPLAY=:0 \
  XAUTHORITY=/run/user/1000/gdm/Xauthority \
  XDG_RUNTIME_DIR=/run/user/1000 \
  DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus \
  XDG_SESSION_TYPE=x11 \
  MOZ_ENABLE_WAYLAND=0 \
  /opt/zotero/zotero-bin -app /opt/zotero/app/application.ini \
  </dev/null >"$LOG_FILE" 2>&1 &

sleep 5

echo "[4] running processes"
pgrep -af 'zotero-bin -app /opt/zotero/app/application.ini|zotero-bin -contentproc' || true

echo
echo "[5] log file"
echo "$LOG_FILE"
