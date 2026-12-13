---
title: Initial source audit (December 2026)
status: RESEARCHED
updated: 2026-12-13
sources: [gh-syphodev-roblox-ai-skills, gh-jestermaxdelta-roblox-building-skill, gh-blissdirective-roblox-game-design, gh-ishsharm0-roblox-gamesmith, yt-fdz8gx4agzc, yt-ofobwnrucry, yt-kogt6lokhbe]
---

# Initial source audit, 2026-12-13

The project owner provided four GitHub repositories and three YouTube videos as starting points.
Repositories were cloned read-only and inspected without running any of their code.

## Accessibility

| Source | Exists | What we could read | Notes |
|---|---|---|---|
| SyphoDev-yt/roblox-ai-skills | yes | everything (read-only) | Commit `cf6891a`, 2026-12-10 [S:gh-syphodev-roblox-ai-skills] |
| jestermaxdelta/roblox-building-skill | yes | everything (read-only) | Commit `a5f58ef`, 2026-11-27. Its README installs from a differently named repo [S:gh-jestermaxdelta-roblox-building-skill] |
| BlissDirective/Roblox-Game-Design | yes | everything (read-only) | Commit `d1b82b7`, 2026-09-11 [S:gh-blissdirective-roblox-game-design] |
| ishsharm0/roblox-gamesmith | yes | everything (read-only) | Commit `8a1412a`, 2026-11-17 [S:gh-ishsharm0-roblox-gamesmith] |
| youtube.com/watch?v=fDZ8GX4aGzc | unknown | nothing | YouTube's bot-protection page blocked the fetch, and the desktop browser was offline [S:yt-fdz8gx4agzc] |
| youtube.com/watch?v=OfObWnrucRY | yes | title, date, description and chapter list only | "Building a Viral Roblox Game with AI [FULL PROCESS]", tef, 2026-10-22 [S:yt-ofobwnrucry] |
| youtube.com/watch?v=KoGT6LokHBE | unknown | nothing | The fetch service's rate limit was hit twice, and the desktop browser was offline [S:yt-kogt6lokhbe] |

**No video was watched, and no transcript was read.** No claim in this handbook relies on these videos.
They are first in the [research queue](../queue.md).

## The four repositories at a glance

| | SyphoDev roblox-ai-skills | jestermaxdelta building skill | BlissDirective Game Design | ishsharm0 gamesmith |
|---|---|---|---|---|
| What it really is | 18 skills and 7 helper agents, idea to launch | One knowledge skill split into 14 small skills | A specific game project (Outpost-7) with general docs | One router skill plus command-line tools for whole games |
| License | Custom free license, no resale | **None (all rights reserved)** | MIT | MIT |
| Activity | 7 commits, Oct to Dec 2026 | 96 commits in Nov 2026 | 42 commits, May to Sep 2026 | 44 commits in Nov 2026 |
| Platform | Claude Code, others via `npx skills` | Claude Code plugin | Claude Code | Claude Code and Codex, **macOS only** for Studio tools |
| Studio access | Official Studio MCP | n/a (knowledge only) | Built-in Studio MCP | Built-in Studio MCP, driven from the shell |
| Code proof | Headless gates: build, tests, types, lint | n/a | Selene, StyLua, TestEZ | Selene, StyLua, Lune tests, bot playtests, screenshot tours |
| Best idea | Roblox's own `rbx-*` skills own engine facts. Our skills own the workflow | Small skills, loaded on demand, save context | A short always-loaded `CLAUDE.md` with "hardcoded, don't ask" rules | Bots that play like an error-prone human find difficulty walls |
| Main caution | Built on Knit, which is archived | Cannot be reused (no license) | Unsourced revenue estimates in genre docs | Studio tooling does not run on Windows |

## What we adopted, and how

We adopted ideas re-expressed in our own words. We copied no text or code.

1. **Route, don't dump** (all four). Agents load a router and then the few files the task needs. Ours is
   [AGENTS.md](../../AGENTS.md), with genre-to-module tables.
2. **Official facts beat skill files** (SyphoDev, gamesmith). Engine facts change monthly, so our pages
   point agents to the docs index, the `.md` doc pages, the Studio MCP docs skill and
   [engineering/platform-changes-2026.md](../../docs/engineering/platform-changes-2026.md).
3. **Proof before claims** (gamesmith, SyphoDev). Our verification labels, and the rule that a handoff lists
   what was not tested, come from the same principle ([STANDARDS.md](../../docs/reference/standards.md)).
4. **Silent multiplayer traps** (SyphoDev). These went into
   [engineering/networking-security.md](../../docs/engineering/networking-security.md#silent-failure-traps).
5. **Human-like bot playtests** (gamesmith). These went into [engineering/testing.md](../../docs/engineering/testing.md).
6. **Module hygiene** (gamesmith). Its adopt, adapt and skip review informs [LICENSING.md](../../docs/reference/licensing.md).
   Knit is archived, and the old `studio-rust-mcp-server` is superseded by the built-in MCP.
7. **Security warning** (gamesmith). Many unlicensed "Roblox MCP server" repositories with SEO titles
   appeared in late 2026. Never run them. Use Studio's built-in server
   ([ai-workflows/README.md](../../docs/engineering/ai-workflows.md#security-of-agent-tooling)).

## What we did not adopt

- **Unsourced numbers.** For example, revenue ceilings per genre and difficulty scores without a method.
  Our comparison matrix marks its scores as opinion and shows the method
  ([genre-comparison/README.md](../../docs/game-design/choosing-a-genre.md)).
- **Framework lock-in.** We prefer standalone modules over a service framework, which follows our mission
  statement and the archival of Knit.
- **Single-platform tooling.** Our checks need only Python and the cross-platform Rokit toolchain.

## Follow-ups

- Get the three video transcripts (signed-in browser), then re-audit the videos.
- Compare our [modules](../../modules/README.md) with Trove, Signal and jest-roblox before the first stable release.
- Check that the jestermaxdelta README's install repository is the same project as the URL we were given.
