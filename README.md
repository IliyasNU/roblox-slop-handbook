---
title: roblox-slop-handbook
status: NAVIGATION
updated: 2026-12-13
---

# roblox-slop-handbook

An evidence-based handbook for making Roblox games with AI coding agents. It covers
market intelligence, genre playbooks, game feel, UI, assets, engineering and
security, plus reusable Luau modules and agent skills.

The name is a joke. The standards are not. Every claim carries a verification label and
a source, and code says whether anyone has run it ([STANDARDS.md](docs/reference/standards.md)).

> **Local audit, 2026-12-13.** Start with [the verification matrix](research/audits/2026-12-13-independent-audit.md#module-verification-matrix)
> or [build the Studio lab](examples/star-lab/README.md). Check your integration before release.

## Who it is for

- **Coding agents** (Claude Code, Codex, Gemini CLI, Roblox Assistant, any MCP client).
  Start at [AGENTS.md](AGENTS.md). It routes a task to the few files the agent needs,
  so it never has to load the whole repository.
- **Humans** running a small AI-assisted studio. Start with the
  [market snapshot](docs/publishing/market-snapshot.md), then the
  [genre decision framework](docs/game-design/choosing-a-genre.md).

## Map

| Area | Start here | What you get |
|---|---|---|
| Market | [market-analysis/](docs/publishing/market-snapshot.md) | Dated December 2026 snapshot, genre shares, trend lifecycles, why games fail |
| Genres | [genres/](docs/genres/README.md) | Taxonomy of 25+ genres, themes and modifiers, plus detailed handbooks for the Phase 2 genres |
| Choosing | [genre-comparison/](docs/game-design/choosing-a-genre.md) | Opportunity matrix, recommendations per developer profile, decision framework |
| Patterns | [gameplay-patterns/](docs/game-design/gameplay-patterns.md) | Cross-genre mechanics with implementation notes |
| Game feel | [game-juice/](docs/game-feel/README.md) | Juice, VFX and SFX techniques, ranked, with accessibility limits |
| UI | [ui-ux/](docs/ui-ux/README.md) | Roblox-style UI spec, mobile layout, components, genre differences |
| Economy | [economy/](docs/game-design/economy.md), [monetization/](docs/publishing/monetization.md) | Curves, sinks, prestige math, policy-compliant monetization |
| Art | [assets/](docs/art/assets.md), [blender/](docs/art/blender.md) | Legal asset sources, AI tools, budget pipelines, Blender to Roblox |
| Engineering | [engineering/](docs/engineering/README.md) | Architecture, Luau, data, networking and security, performance, testing |
| AI workflow | [ai-workflows/](docs/engineering/ai-workflows.md) | Studio MCP, Script Sync, the agent loop, AI failure modes |
| Code | [modules/](modules/README.md) | Standalone typed Luau modules with tests |
| Skills | [agent-skills/](agent-skills/README.md) | Portable `SKILL.md` instructions for agents |
| Research | [research/](research/README.md), [SOURCES.md](research/SOURCES.md) | Source registry, audit, continuous research workflow |
| Our games | [case-studies/](docs/case-studies/README.md) | Case-study template. First planned study: *Catch a Storm!* |

## Verification status

| Area | Status | Notes |
|---|---|---|
| Platform facts (limits, APIs, policy) | `DOCUMENTED` | Checked against Roblox/creator-docs at commit `f1ece7c` (2026-12-12) |
| Market snapshot | `RESEARCHED` | Third-party trackers and Roblox's Q3 2026 results via press coverage. Every number is dated. |
| Design guidance | `RESEARCHED` / `EXPERIMENTAL` | Labeled per claim |
| Luau modules | `EXPERIMENTAL` | Strict `luau-lsp` analysis across `modules/`, `tests/` and `genres/`. 89 tests passed in Lune, Luau CLI and Studio. See [scope](research/audits/2026-12-13-independent-audit.md). |
| Studio visuals | Single client | [Desktop and emulated phone captures](examples/star-lab/README.md#captured-evidence). Physical hardware and multiplayer remain open. |

## Quick start

```bash
# Documentation checks: links, metadata, labels, citations, source registry (Python 3.11+, no dependencies)
python3 scripts/check.py

# Regenerate SOURCES.md after editing research/sources.toml
python3 scripts/build_sources.py

# Luau checks (needs the toolchain from rokit.toml: Lune, StyLua, Selene, luau-lsp)
./scripts/check-luau.sh
```

## Contributing

Read [CONTRIBUTING.md](.github/CONTRIBUTING.md). New sources go through the
[continuous research workflow](research/README.md): integrate a source into existing pages,
do not give it a new article.

## License

Original content is MIT ([LICENSE](LICENSE)). Third-party material keeps its own license
([LICENSING.md](docs/reference/licensing.md)). Roblox and Roblox Studio are trademarks of Roblox Corporation.
This project is not affiliated with or endorsed by Roblox.
