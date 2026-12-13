---
title: Agent skills
status: EXPERIMENTAL
updated: 2026-12-13
sources: [rbx-docs-assistant-skills, gh-syphodev-roblox-ai-skills, gh-jestermaxdelta-roblox-building-skill]
---

# Agent skills

Twelve portable skills, one folder each, in the Agent Skills format: a `SKILL.md` with `name` and
`description` front matter and a short body. They own **workflow and quality bars**. Facts and techniques
live in the handbook pages they load, which keeps each skill small and lets agents load only what a task needs.
This split follows the audited projects: small skills loaded on demand [S:gh-jestermaxdelta-roblox-building-skill],
with engine facts delegated to official sources [S:gh-syphodev-roblox-ai-skills].

Status `EXPERIMENTAL`: the skills have not yet been exercised on a real build.

| Skill | Use when |
|---|---|
| [roblox-project-auditor](roblox-project-auditor/SKILL.md) | Taking over or reviewing an existing game |
| [roblox-game-designer](roblox-game-designer/SKILL.md) | Turning an idea into a concept and design document |
| [roblox-market-researcher](roblox-market-researcher/SKILL.md) | Checking trends, saturation and comparable games |
| [roblox-simulator-builder](roblox-simulator-builder/SKILL.md) | Building simulator, tycoon, incremental or collection games |
| [roblox-ui-designer](roblox-ui-designer/SKILL.md) | HUDs, shops, inventories, menus, settings |
| [roblox-vfx-designer](roblox-vfx-designer/SKILL.md) | Juice: VFX, SFX, camera and UI feedback |
| [roblox-economy-balancer](roblox-economy-balancer/SKILL.md) | Prices, curves, walls, prestige |
| [roblox-security-reviewer](roblox-security-reviewer/SKILL.md) | Remote validation, data and receipts, trading |
| [roblox-performance-auditor](roblox-performance-auditor/SKILL.md) | Lag, phones, memory, network |
| [roblox-playtester](roblox-playtester/SKILL.md) | Evidence-based playtests through the Studio MCP |
| [roblox-release-reviewer](roblox-release-reviewer/SKILL.md) | Go or no-go before publishing (it never publishes) |
| [roblox-handbook-researcher](roblox-handbook-researcher/SKILL.md) | Adding new sources and knowledge to this handbook |

Planned (see [ROADMAP.md](../docs/reference/roadmap.md)): genre builders for horror, shooters, RPG and sandbox; a world builder,
Blender artist and thumbnail designer.

## Install

Skills reference handbook files by repository-relative path (for example `docs/engineering/testing.md`). The
agent needs this repository available, as a checkout next to the game or as a git submodule.

| Agent | How |
|---|---|
| Claude Code | Copy or symlink skill folders into the game repository's `.claude/skills/`, or into `~/.claude/skills/` for every project, then restart. A skill loads when a request matches its description. Example: `ln -s ../roblox-slop-handbook/agent-skills/roblox-playtester .claude/skills/` |
| Codex and other agents | Point the agent at [AGENTS.md](../AGENTS.md), which routes to skills by task. If your agent supports Agent Skills folders, install them where its docs say. One audited project installs skills for several agents with `npx skills add <repo> --agent <agent>` [S:gh-syphodev-roblox-ai-skills] (not tested by us) |
| Roblox Assistant (in Studio) | Create a skill in the **Skills** tab with the same `name` and `description`. Assistant skills are single Markdown files; names cannot start with `rbx-`; skills belong to your Roblox account [S:rbx-docs-assistant-skills]. Assistant cannot read this repository, so paste the needed checklist into the skill body |

## Writing a new skill

Use [templates/skill.md](../docs/contributing/templates/skill.md). Rules:

- The description says **what** the skill does and **when** to use it, in one or two sentences. Agents load
  skills by matching it.
- The body owns the workflow, deliverable, validation, common mistakes and the "done when" condition. Facts go in
  handbook pages, which the skill names under **Load**.
- No vendor lock-in: plain Markdown, repository-relative paths, tools named generically where possible.
- `scripts/check.py` validates the front matter (the name must match the folder, the description must be present,
  and the name must not start with `rbx-`).
