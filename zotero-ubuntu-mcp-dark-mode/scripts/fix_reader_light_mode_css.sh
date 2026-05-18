#!/usr/bin/env bash
set -euo pipefail

PROFILE_DIR="${1:-$HOME/.zotero/zotero/6gz5ey7t.default}"
CSS_FILE="$PROFILE_DIR/chrome/userContent.css"

if [ ! -f "$CSS_FILE" ]; then
  echo "MISS $CSS_FILE" >&2
  exit 1
fi

stamp="$(date +%Y%m%d_%H%M%S)"
backup="$CSS_FILE.before_light_mode_fix_$stamp"
cp -p "$CSS_FILE" "$backup"

python3 - "$CSS_FILE" <<'PY'
import re
import sys
from pathlib import Path

path = Path(sys.argv[1])
text = path.read_text()

text = re.sub(
    r'\n?@media\s*\(prefers-color-scheme:\s*dark\)\s*\{\s*'
    r'body:not\(\.disableDarkMode\)\s+canvas,\s*'
    r'body:not\(\.disableDarkMode\)\s+\.textAnnotation\s*\{\s*'
    r'filter:\s*invert\(1\)\s+hue-rotate\(180deg\)\s*!important;\s*'
    r'\}\s*\}\s*',
    '\n',
    text,
    flags=re.S,
)

text = re.sub(
    r'\n?:root\[data-color-scheme=dark\]\s+body:not\(\.disableDarkMode\)\s+canvas,\s*'
    r':root\[data-color-scheme=dark\]\s+body:not\(\.disableDarkMode\)\s+\.textAnnotation\s*\{\s*'
    r'filter:\s*invert\(1\)\s+hue-rotate\(180deg\)\s*!important;\s*'
    r'\}\s*',
    '\n',
    text,
    flags=re.S,
)

rule = (
    "body.use-dark-mode-for-content canvas,\n"
    "body.use-dark-mode-for-content .textAnnotation {\n"
    "  filter: invert(1) hue-rotate(180deg) !important;\n"
    "}\n"
)

if "body.use-dark-mode-for-content canvas" not in text:
    if "Zotero's PDF dark mode applies" in text:
        text = text.rstrip() + "\n\n" + rule
    else:
        text = text.rstrip() + "\n\n/* Lightweight Zotero PDF content dark-mode filter. */\n" + rule

path.write_text(text)
PY

echo "backup: $backup"
echo "updated: $CSS_FILE"
if rg -q 'prefers-color-scheme|data-color-scheme=dark|body:not\(\.disableDarkMode\).*canvas' "$CSS_FILE"; then
  echo "WARN broad system-theme PDF canvas selector remains; inspect $CSS_FILE" >&2
  exit 2
fi
echo "OK no broad system-theme PDF canvas selector detected"
