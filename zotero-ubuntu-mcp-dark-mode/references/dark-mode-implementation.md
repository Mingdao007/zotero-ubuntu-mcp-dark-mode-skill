# Zotero Dark Mode Implementation Notes

## Version Posture

This machine has been observed on Zotero 9.x. Do not assume Zotero 7 resource
paths or theme behavior without checking `/opt/zotero/app/application.ini`.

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

### 5. Light mode can be bypassed by profile CSS

On Ubuntu with system color scheme set to dark, profile CSS such as:

```css
@media (prefers-color-scheme: dark) {
  body:not(.disableDarkMode) canvas { ... }
}

:root[data-color-scheme=dark] body:not(.disableDarkMode) canvas { ... }
```

can keep PDF pages dark even when Zotero reader prefs say white/light:

```js
extensions.zotero.reader.contentDarkMode = false
extensions.zotero.reader.darkTheme = "false"
```

That selector follows the OS/theme state, not the reader's chosen content mode.

## Preferred Fix Strategy

Keep content dark mode available, but make reader light mode authoritative.

Prefer, in this order:

1. profile-level CSS overrides in `chrome/userContent.css`
2. persistent prefs in `user.js`
3. stable X11 restart path

For PDF pages that stay dark in white mode:

1. Confirm the symptom is the PDF page canvas, not the entire Zotero UI
2. Confirm reader prefs are light/white in `prefs.js`
3. Remove broad `prefers-color-scheme` and `data-color-scheme=dark` canvas
   filters from `userContent.css`
4. Scope any lightweight PDF inversion filter to
   `body.use-dark-mode-for-content canvas` and
   `body.use-dark-mode-for-content .textAnnotation`
5. Restart Zotero

Avoid:

- direct edits to `/opt/zotero/app/omni.ja`
- using "disable content dark mode" as the final recommendation
- using system dark theme selectors as a proxy for Zotero reader content dark
  mode
- assuming a project-local MCP config explains a reader rendering issue
