---
name: zotero-ubuntu-mcp-dark-mode
description: Diagnose and maintain Zotero on this Ubuntu machine when Claude cannot see the Zotero MCP, when the Zotero MCP only works in some directories, or when Zotero reader light/dark mode behaves incorrectly or scrolls slowly on X11/NVIDIA. Use it for user-scope MCP fixes, Zotero 9 profile-level overrides, PDF pages staying dark despite white mode, plugin state checks, and stable X11 restart paths.
---

# Zotero Ubuntu MCP + Reader Theme

Machine scope: Ubuntu + X11 + NVIDIA on andy's workstation. Current observed
install is Zotero 9.x, but always confirm `/opt/zotero/app/application.ini`
before relying on version-specific reader behavior.

Read [`references/environment.md`](references/environment.md) when exact paths,
profile files, or MCP config locations matter.

Read [`references/dark-mode-implementation.md`](references/dark-mode-implementation.md)
when the issue is specifically about reader light/dark mode, PDF pages staying
dark in white mode, content dark mode, or reader scroll performance.

## Quick Start

Pick one branch:

1. `claude mcp list` cannot see Zotero, or Zotero MCP only works in some directories
   inspect user-scope MCP first, then compare project-scope entries
2. Zotero opens, but content dark mode or reader scrolling is very slow
   inspect profile overrides and dark-mode CSS path
3. Zotero reader is set to white/light, but PDF pages still render dark
   check for CSS selectors that follow the Ubuntu system dark theme instead of
   Zotero's reader setting; after inspection, use
   `bash scripts/fix_reader_light_mode_css.sh` for the known profile-CSS fix
4. Need to verify current profile, plugin, prefs, and process state quickly
   run `bash scripts/check_zotero_state.sh`
5. Need a stable restart on this X11 desktop session
   run `bash scripts/restart_zotero_x11.sh`

## Workflow

### 1. MCP Scope

Use this branch when:

- `claude mcp list` shows no Zotero server
- Zotero MCP works only from a specific cwd
- the user wants Claude-wide Zotero access

Preferred order:

1. Run `claude mcp list` in the current cwd
2. Inspect `~/.claude.json`
3. Prefer top-level `mcpServers.zotero` for user-scope availability
4. Keep project-level `projects[*].mcpServers` only for repo-specific extras

Do not treat missing MCP metadata as a blocker for reading papers. If the user
only needs document content, switch to a local-first reading skill instead.

### 2. Profile And Runtime State

Use this branch when:

- Zotero behavior differs across restarts
- the user suspects plugin, prefs, or profile drift
- a past fix may have been overwritten

Check:

- `~/Zotero/zotero.sqlite`
- `~/.zotero/zotero/profiles.ini`
- `/opt/zotero/app/application.ini`
- profile `prefs.js`
- profile `user.js`
- profile `chrome/userContent.css`
- `extensions.json` and installed `.xpi` files
- `zotero-bin` and `contentproc` processes

Prefer profile-level overrides over patching files under `/opt/zotero/`.

### 3. Dark Mode Performance

Use this branch when:

- the user explicitly says `content dark mode` is slow
- reader scrolling, thumbnails, or PDF previews stutter mainly in dark mode
- the user says the reader is set to white/light but PDF pages stay dark

Treat this as a reader rendering path issue, not a generic theme toggle.

Preferred order:

1. Confirm the issue is specific to content dark mode
2. Inspect current `user.js` and `chrome/userContent.css`
3. Inspect `extensions.zotero.reader.contentDarkMode` and
   `extensions.zotero.reader.darkTheme` in `prefs.js`
4. If light mode is selected, remove broad PDF canvas selectors that trigger on
   Ubuntu system dark mode, especially `@media (prefers-color-scheme: dark)` or
   `:root[data-color-scheme=dark] body:not(.disableDarkMode) canvas`
5. Keep actual Zotero content dark mode available; scope lightweight PDF canvas
   filters to `body.use-dark-mode-for-content`
6. For the known profile-CSS failure pattern, run
   `bash scripts/fix_reader_light_mode_css.sh` after backing up or confirming
   the script's backup behavior
7. Prefer profile CSS overrides that reduce heavy filters before touching the
   Zotero installation
8. Keep `layers.acceleration.disabled` aligned with the current known-good path
   from the profile, not with older trial settings

### 4. Restart Path

Use this branch when:

- Zotero needs a controlled restart after profile changes
- normal background launch fails or exits immediately

Use `scripts/restart_zotero_x11.sh` as the default path on this machine.

## Rules

- Keep the distinction explicit:
  local paper content = local-first reading skill
  Zotero/MCP/profile maintenance = `zotero-ubuntu-mcp-dark-mode`
- Prefer user-scope MCP for Zotero when the goal is availability across working
  directories.
- Prefer `user.js` and `chrome/userContent.css` over editing `prefs.js`
  directly.
- Prefer profile-level CSS overrides over editing `/opt/zotero/app/omni.ja`.
- Do not recommend "disable content dark mode" as the default fix for this
  machine.
- Do not use system-theme selectors to force PDF canvas dark mode when Zotero's
  reader prefs are set to white/light.
- If a command would kill or restart Zotero, state that clearly before running
  it.
