# Zotero Dark Mode Implementation Notes

## Reader Entry Points

Inside Zotero's packaged resources:

- `chrome/content/zotero/xpcom/reader.js`
- `resource/reader/reader.js`
- `resource/reader/reader.css`
- `resource/reader/pdf/web/viewer.css`

## Important Findings

### 1. Content dark mode is a dedicated rendering path

`reader.contentDarkMode` flows into `useDarkModeForContent`, which changes how
embedded reader content is rendered.

### 2. Zotero bundles Dark Reader logic

`resource/reader/reader.js` contains Dark Reader code paths for embedded reader
content.

### 3. PDF dark mode uses filter-heavy CSS on page canvases

`resource/reader/pdf/web/viewer.css` applies multi-stage dark-mode filters to
page canvases and text annotations.

### 4. Reader thumbnails and previews also use invert filters

`resource/reader/reader.css` applies dark-mode filters to preview images and
thumbnail images.

## Preferred Fix Strategy

Keep content dark mode enabled.

Prefer, in this order:

1. profile-level CSS overrides in `chrome/userContent.css`
2. persistent prefs in `user.js`
3. stable X11 restart path

Avoid:

- direct edits to `/opt/zotero/app/omni.ja`
- using "disable content dark mode" as the final recommendation
- assuming a project-local MCP config explains a reader rendering issue
