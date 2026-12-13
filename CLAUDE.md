---
title: Claude Code instructions
status: NAVIGATION
updated: 2026-12-13
---

# CLAUDE.md

@AGENTS.md

## Claude Code specifics

- The shared rules and routing live in `AGENTS.md` (imported above). Do not duplicate them here.
- Skills: the portable skills in `agent-skills/` follow the Agent Skills format. To use them in
  this repository, link or copy them into `.claude/skills/`
  (see [agent-skills/README.md](agent-skills/README.md#install)).
- Studio access: Roblox Studio has a built-in MCP server (Assistant, then the `...` menu, then
  **Manage MCP Servers**). Setup and the tool list are in [ai-workflows/README.md](docs/engineering/ai-workflows.md).
- When you edit `research/sources.toml`, run `python3 scripts/build_sources.py`, then
  `python3 scripts/check.py`, before you commit.
- Commit in small logical steps. Do not push or publish without the owner's go-ahead.
