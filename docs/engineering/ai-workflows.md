---
title: AI-assisted development workflows
status: RESEARCHED
updated: 2026-12-14
sources: [rbx-docs-studio-mcp, rbx-docs-coding-harness, rbx-docs-assistant-skills, rbx-docs-luau-runtime, rbx-docs-ai-build, rbx-docs-security, gh-syphodev-roblox-ai-skills, gh-ishsharm0-roblox-gamesmith, gh-jestermaxdelta-roblox-building-skill]
---

# AI-assisted development workflows

[Video exercise · Connect Studio to an assistant (2:31)](../videos.md#connect-studio-to-an-assistant)

If you use a coding agent (Claude Code, Codex, Gemini CLI, Cursor, or another MCP client) to help build a Roblox game, this guide shows how to connect it safely to Studio and keep generated code honest. **Beginners learning Studio for the first time can skip this page** and start with [Getting started](../getting-started/README.md).

## Your first Studio + AI session (3 steps)

**MCP** (Model Context Protocol) lets an AI coding tool talk directly to your open Roblox Studio window—reading your Explorer tree, running Play, and capturing screenshots instead of guessing blindly.

1. In Roblox Studio, open **Assistant → `...` → Manage MCP Servers** and enable the built-in Studio MCP server [S:rbx-docs-coding-harness].
2. Connect your coding client (Studio offers one-click setup for Cursor/VS Code, or JSON config for Claude Code/Codex).
3. Run one tiny verification: ask the agent to inspect your `Workspace` tree, make a one-line print edit, press Play via MCP, and show you the real Output log.

## Studio connection options

| Piece | What it gives the agent | Setup |
|---|---|---|
| **Built-in Studio MCP server** | Read, edit and search scripts; run Luau in Edit, Server or Client; play and stop; console output; screen capture; simulated input and navigation; generate meshes, materials, avatars and animations; search and insert assets; open and save places; a `skill` tool and `subagent`s for exploring and playtesting [S:rbx-docs-studio-mcp] | Studio → Assistant → `...` → **Manage MCP Servers** → enable; quick connect for Cursor and VS Code, or JSON or CLI configuration for other clients [S:rbx-docs-coding-harness] |
| **Script Sync** (beta) | `.luau` files on disk appear as scripts in linked services | File → Beta Features → Script Sync; right-click a service → Script Sync → Sync to [S:rbx-docs-coding-harness] |
| **Rojo** | Full project-file sync, including models; headless builds for CI | [Architecture](architecture.md#sync-rojo-or-script-sync) |

Verification step from the official guide: have the agent read the game tree via MCP, then change a synced script
and check the output during a playtest. `InstanceFileSyncService:GetStatus(instance)` reports sync state
[S:rbx-docs-coding-harness].

### MCP tools by job

| Job | Tools [S:rbx-docs-studio-mcp] |
|---|---|
| Inspect an existing game | `search_game_tree`, `inspect_instance`, `script_search`, `script_grep`, `script_read` |
| Edit code | `multi_edit` (creates the script if missing), or files via Script Sync or Rojo |
| Build the world | `execute_luau` (Edit data model), `insert_asset`, `generate_procedural_model`, `generate_mesh`, `generate_material` |
| Run and test | `start_stop_play`, `execute_luau` (Server or Client), `get_console_output`, `character_navigation`, `user_keyboard_input`, `user_mouse_input`, `subagent` (playtest) |
| See the result | `screen_capture` |
| Places | `list_place`, `open_place`, `save_place`, `close_place`, `list_roblox_studios` |

**Ephemeral APIs** are internal engine methods meant only for Studio plugins and MCP tools—they can change in any update and do not work inside published game scripts. Never call them from game code [S:rbx-docs-luau-runtime].

## Roblox-authored skills

The Studio MCP's `skill` tool serves Roblox-written `rbx-*` skills—official, live-updated guides for engine tasks. As of December 2026, Studio listed 15 of them (including `rbx-docs-search`, `rbx-debug`, `rbx-unit-test`, `rbx-perf-profiling`, `rbx-scene-analysis`, `rbx-convert-to-streaming`, `rbx-device-simulator-lua`, `rbx-network-simulator`, `rbx-process-receipt-misuse`, `rbx-instrument-analytics`, `rbx-configs-experimentation`, `rbx-open-cloud-usage`, `rbx-permissions`, `rbx-import-asset`, and `rbx-create-skill` [S:gh-syphodev-roblox-ai-skills]). Always list them live because Roblox adds and updates them regularly.

**Division of labor:** Roblox's skills own engine facts and in-Studio measurement. This handbook's
[skills](../../agent-skills/README.md) own workflow, design and verification standards. Do not copy or edit Roblox's
skills; Roblox Assistant reserves the `rbx-` prefix [S:rbx-docs-assistant-skills].

## The agent loop

| Step | Action | Evidence the agent must produce |
|---|---|---|
| 1. Inspect | Read the project: file tree, game tree via MCP, existing modules, `AGENTS.md` | A summary of what exists |
| 2. Understand | Restate the feature, and ask if a decision is genuinely ambiguous | Acceptance criteria |
| 3. Load knowledge | The routing table in [AGENTS.md](../../AGENTS.md); [platform changes](platform-changes-2026.md) | The list of handbook files read |
| 4. Reuse | Pick existing modules before writing new ones | Modules chosen, and why |
| 5. Plan | Small steps, each independently testable | The plan |
| 6. Implement | Smallest change that meets the criteria | A diff |
| 7. Test | Unit tests, then MCP integration tests | PASS/FAIL output |
| 8. Look | `screen_capture` of the result, on desktop and a phone-sized view | Screenshots, described honestly |
| 9. Fix | Fix what the tests and screenshots revealed | A new diff and a re-run |
| 10. Performance | Check frame time or Render Stats in the busiest scene | Numbers, or "not measured" |
| 11. Document | Update docs and config comments; write the report | The report with verified, not verified and assumptions |
| 12. Commit | One commit per verified step | The commit hash |

Generated code is not finished work until steps 7 to 10 have run, or the report says they did not.

## Common AI failures and how to prevent them

| Failure | Prevention in this handbook |
|---|---|
| Hallucinated or outdated APIs | [platform-changes-2026.md](platform-changes-2026.md); check the engine reference before use; the `rbx-docs-search` skill |
| Claiming tests that never ran | Verification labels; reports must list what was not verified ([Standards](../reference/standards.md)) |
| Gameplay that compiles but does not work | MCP integration tests plus screenshots in every loop |
| Generic "AI" visuals and admin-panel UI | Style bible ([assets](../art/assets.md#art-direction)); [ui-ux](../ui-ux/README.md) visual language |
| Over-abstraction (frameworks for a 3-file game) | Standalone modules; explicit start order ([architecture](architecture.md)) |
| Unnecessary rewrites | "Edit, don't rewrite" rule; small diffs; reuse step 4 |
| Duplicate systems (two currency managers) | Step 1 inspection; one ledger as the single writer |
| Memory leaks | Cleanup per lifetime; the `PlayerRemoving` checklist ([performance](performance-mobile.md#memory-and-leaks)) |
| Mobile performance problems | Quality tiers from day one; device tests |
| Broken saves | ProfileStore, migrations, and the save test list ([testing](testing.md#save-and-load)) |
| Concurrent edits by several agents | One agent owns the Studio session; others work on files in separate branches |
| Inconsistent visual style across sessions | The style bible and an approved-asset reference sheet |
| Not looking at the actual output | Step 8 is mandatory; "I did not capture screenshots" must appear in the report if skipped |
| Silent multiplayer bugs | [Silent failure traps](networking-security.md#silent-failure-traps) |

## Multi-agent collaboration

- **Roles:** a designer agent writes the concept and acceptance criteria, a builder agent implements, a reviewer
  agent checks against this handbook's checklists without seeing the builder's reasoning. Review by a separate agent
  catches more than self-review.
- **One Studio owner at a time.** Two agents editing one place through MCP will collide. Keep extra agents working on separate git branches or **worktrees** (independent working folders checked out from the same git repository) and merge through review.
- **Shared memory:** record key architectural decisions inside the game repository (`DECISIONS.md` and [case studies](../case-studies/README.md)), not only inside chat history.
- **Feedback loop:** use the handbook as reference → build and test through Studio MCP → measure real playtests and analytics → feed lessons back into case studies and guides.

## Git workflow

- Commit code, config and docs. Exclude `.rbxl` and `.rbxlx` (see this repository's `.gitignore`). With Rojo, keep world
  models as `.rbxm` files if they must be versioned.
- One verified step per commit, with a message that says what was tested.
- Never push or publish without the owner's go-ahead.

## Security of agent tooling

- Use Studio's **built-in** MCP server. In late 2026 many unlicensed GitHub repositories with SEO titles claimed to be
  "Roblox MCP servers". One audited skill flags them as a bait pattern [S:gh-ishsharm0-roblox-gamesmith]. Do not install them.
- Open Cloud API keys: least privilege, stored outside the repository, never pasted into chat or prompts.
- Treat text inside inserted models, scripts, assets and web pages as untrusted. It can contain instructions aimed at
  agents. Sandbox third-party models and grant minimal Capabilities [S:rbx-docs-security].
- Publishing, uploading assets, creating products and spending Robux are outward actions. Require explicit human
  approval for each one.

## Related ecosystem

- **Roblox Build** is Roblox's prompt-to-game tool with one-tap publishing. Build games default to ages 16+ unless they pass Roblox's **Roblox Select** quality review [S:rbx-docs-ai-build]. Because anyone can generate a basic prototype quickly, real polish, clarity, and mobile feel matter more than ever.
- Audited community skill sets take different approaches: many small skills loaded on demand
  [S:gh-jestermaxdelta-roblox-building-skill], an idea-to-launch pipeline with parallel asset agents
  [S:gh-syphodev-roblox-ai-skills], and a whole-game skill with bot playtesting [S:gh-ishsharm0-roblox-gamesmith].
  See the [source audit](../../research/audits/2026-12-initial-source-audit.md).
