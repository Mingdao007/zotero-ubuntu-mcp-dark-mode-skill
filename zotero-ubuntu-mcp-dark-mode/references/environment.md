# Zotero Ubuntu MCP + Dark Mode Environment

## Local Paths

- `~/Zotero/zotero.sqlite` - Zotero database
- `~/Zotero/storage/` - attachment storage
- `~/.zotero/zotero/profiles.ini` - Zotero profile registry
- `~/.zotero/zotero/6gz5ey7t.default/prefs.js` - live Zotero prefs
- `~/.zotero/zotero/6gz5ey7t.default/user.js` - persistent manual overrides
- `~/.zotero/zotero/6gz5ey7t.default/chrome/userContent.css` - profile CSS overrides
- `/opt/zotero/app/application.ini` - Zotero version metadata
- `/opt/zotero/zotero-bin` - direct executable

## Claude MCP

Current preferred location:

- top-level `mcpServers.zotero` in `~/.claude.json`

Server entry:

```json
"zotero": {
  "type": "stdio",
  "command": "node",
  "args": [
    "/home/andy/.nvm/versions/node/v24.13.0/lib/node_modules/zotero-mcp/build/index.js"
  ],
  "env": {}
}
```

Quick checks:

```bash
cd ~
claude mcp list
python3 - <<'PY'
import json, os
with open(os.path.expanduser('~/.claude.json')) as f:
    data = json.load(f)
print(data.get('mcpServers', {}).get('zotero'))
PY
```

## Profile Overrides

Current persistent profile prefs:

```js
user_pref("general.smoothScroll", false);
user_pref("apz.gtk.kinetic_scroll.enabled", false);
user_pref("layers.acceleration.disabled", false);
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
```

Current CSS override intent:

- remove dark-mode image filters on previews and thumbnails
- simplify the PDF canvas dark-mode filter chain without disabling content dark mode

## Stable Restart Path

This machine is using X11.

Use:

```bash
bash scripts/restart_zotero_x11.sh
```
