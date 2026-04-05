#!/usr/bin/env bash
set -euo pipefail

PROFILE_DIR="$HOME/.zotero/zotero/6gz5ey7t.default"
MCP_PATH="$HOME/.nvm/versions/node/v24.13.0/lib/node_modules/zotero-mcp/build/index.js"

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
echo "[5] running processes"
pgrep -af 'zotero-bin -app /opt/zotero/app/application.ini|zotero-bin -contentproc' || true

echo
echo "[6] key prefs"
rg -n 'reader\\.contentDarkMode|general\\.smoothScroll|apz\\.gtk\\.kinetic_scroll\\.enabled|layers\\.acceleration\\.disabled|toolkit\\.legacyUserProfileCustomizations\\.stylesheets' \
  "$PROFILE_DIR/prefs.js" "$PROFILE_DIR/user.js" 2>/dev/null || true

echo
echo "[7] installed Zotero extensions"
find "$PROFILE_DIR/extensions" -maxdepth 1 -type f 2>/dev/null | sort || true
