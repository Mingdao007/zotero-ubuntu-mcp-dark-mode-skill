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

Current observed application metadata:

```ini
Name=Zotero
Version=9.0.3
```

Re-check this file before assuming Zotero reader internals; this skill was
originally written for Zotero 7-era behavior and has been updated for Zotero 9.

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
- never let Ubuntu system dark mode force PDF canvas inversion when Zotero
  reader prefs are set to white/light

## Stable Restart Path

This machine is using X11.

Use:

```bash
bash scripts/restart_zotero_x11.sh
```

## Known Reader Light-Mode Repair

Use this script after verifying the symptom is PDF pages staying dark while the
reader is set to white/light:

```bash
bash scripts/fix_reader_light_mode_css.sh
```

The script backs up `chrome/userContent.css`, removes broad system-theme PDF
canvas selectors, and keeps the lightweight filter scoped to Zotero content dark
mode.
