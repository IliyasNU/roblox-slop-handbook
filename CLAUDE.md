---
title: Claude Code instructions
status: NAVIGATION
updated: 2026-12-13
---

# CLAUDE.md

@AGENTS.md

## Claude Code specifics

- Shared rules, writing expectations, and routing live in `AGENTS.md` (imported above). Do not duplicate them here.
- Portable skills live in `agent-skills/` (Agent Skills format). To install them in a project, symlink or copy skill folders into `.claude/skills/` (see [agent-skills/README.md](agent-skills/README.md#install)).
- Roblox Studio MCP setup and tools are documented in [docs/engineering/ai-workflows.md](docs/engineering/ai-workflows.md).
- After editing `research/sources.toml`, run `python3 scripts/build_sources.py` (updates `research/SOURCES.md`) and `python3 scripts/check.py` before committing.
- Commit in small, reviewable steps. Never push or publish without explicit approval.
