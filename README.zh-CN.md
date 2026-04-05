# Zotero Ubuntu MCP + Dark Mode Skill

环境范围：

- Ubuntu
- X11
- NVIDIA 显卡
- Zotero `7`
- 带本地 Zotero MCP 的 Claude Code

主要处理的问题：

- `claude mcp list` 看不到 Zotero
- Zotero MCP 只在某些目录可用，本质上是 project scope 和 user scope 配置不对
- Zotero `content dark mode` 和 reader 滚动在 Linux/X11/NVIDIA 下明显卡顿
- 需要核对 Zotero profile 覆盖项、插件状态和稳定重启路径

Skill：

- [`zotero-ubuntu-mcp-dark-mode`](./zotero-ubuntu-mcp-dark-mode)

注意：

- 这个仓库不负责本地优先读论文；那类内容应由 `zotero-search` 一类 skill 处理
