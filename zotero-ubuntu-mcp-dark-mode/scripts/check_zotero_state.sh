#!/usr/bin/env bash
set -euo pipefail

PROFILE_DIR="$HOME/.zotero/zotero/6gz5ey7t.default"
MCP_PATH="$HOME/.nvm/versions/node/v24.13.0/lib/node_modules/zotero-mcp/build/index.js"
APP_INI="/opt/zotero/app/application.ini"

echo "[1] cwd"
pwd

echo
echo "[2] claude mcp list"
if command -v claude >/dev/null 2>&1; then
  claude mcp list || true
else
  echo "claude not found"
fi

echo
echo "[3] top-level Zotero MCP entry"
python3 - <<'PY'
import json, os
with open(os.path.expanduser("~/.claude.json")) as f:
    data = json.load(f)
print(json.dumps(data.get("mcpServers", {}).get("zotero"), ensure_ascii=False, indent=2))
PY

echo
echo "[4] local paths"
for path in \
  "$HOME/Zotero/zotero.sqlite" \
  "$HOME/.zotero/zotero/profiles.ini" \
  "$APP_INI" \
  "$PROFILE_DIR/prefs.js" \
  "$PROFILE_DIR/user.js" \
  "$PROFILE_DIR/chrome/userContent.css" \
  "$MCP_PATH"
do
  if [ -e "$path" ]; then
    echo "OK  $path"
  else
    echo "MISS $path"
  fi
done

echo
echo "[5] Zotero application version"
if [ -r "$APP_INI" ]; then
  rg -n '^(Name|Version)=' "$APP_INI" || true
else
  echo "MISS $APP_INI"
fi

echo
echo "[6] desktop color scheme"
if command -v gsettings >/dev/null 2>&1; then
  gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null || true
  gsettings get org.gnome.desktop.interface gtk-theme 2>/dev/null || true
else
  echo "gsettings not found"
fi

echo
echo "[7] running processes"
pgrep -af 'zotero-bin -app /opt/zotero/app/application.ini|zotero-bin -contentproc' || true

echo
echo "[8] key prefs"
rg -n 'reader\.contentDarkMode|reader\.darkTheme|general\.smoothScroll|apz\.gtk\.kinetic_scroll\.enabled|layers\.acceleration\.disabled|toolkit\.legacyUserProfileCustomizations\.stylesheets' \
  "$PROFILE_DIR/prefs.js" "$PROFILE_DIR/user.js" 2>/dev/null || true

echo
echo "[9] reader CSS dark-mode selectors"
if [ -r "$PROFILE_DIR/chrome/userContent.css" ]; then
  rg -n 'prefers-color-scheme|data-color-scheme=dark|use-dark-mode-for-content|body:not\(\.disableDarkMode\).*canvas|canvas|textAnnotation' \
    "$PROFILE_DIR/chrome/userContent.css" || true
else
  echo "MISS $PROFILE_DIR/chrome/userContent.css"
fi

echo
echo "[10] light-mode bypass warning"
if [ -r "$PROFILE_DIR/chrome/userContent.css" ] && \
  rg -q 'prefers-color-scheme|data-color-scheme=dark|body:not\(\.disableDarkMode\).*canvas' "$PROFILE_DIR/chrome/userContent.css"; then
  echo "WARN broad system-theme PDF canvas selector found; this can keep pages dark even when Zotero reader is set to white"
else
  echo "OK no broad system-theme PDF canvas selector detected"
fi

echo
echo "[11] installed Zotero extensions"
find "$PROFILE_DIR/extensions" -maxdepth 1 -type f 2>/dev/null | sort || true
