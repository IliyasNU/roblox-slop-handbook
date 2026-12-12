---
title: Changelog
status: NAVIGATION
updated: 2026-12-13
---

# Changelog

## 0.1.0: 2026-12-13 (iteration 1, foundation)

### Added

- Knowledge standards, verification labels, citation format and evidence classes ([STANDARDS.md](STANDARDS.md)).
- Source registry with generated [SOURCES.md](SOURCES.md), [research workflow](research/README.md),
  [research queue](research/queue.md) and the [initial source audit](research/audits/2026-12-initial-source-audit.md).
- Agent navigation ([AGENTS.md](AGENTS.md), [CLAUDE.md](CLAUDE.md)) with task and genre routing.
- Dated [market snapshot](market-analysis/README.md) for November and December 2026.
- [Genre taxonomy](genres/README.md) (five-axis classification, 25 entries) and the
  [comparison and decision framework](genre-comparison/README.md).
- Handbooks: [simulators](genres/simulators/README.md), [tycoons](genres/tycoons/README.md),
  [incremental](genres/incremental/README.md), [RNG and collection](genres/rng-collection/README.md),
  [brainrot](genres/brainrot/README.md), [destruction](genres/destruction/README.md).
- Craft guides: [game juice](game-juice/README.md), [UI/UX](ui-ux/README.md), [assets](assets/README.md),
  [Blender](blender/README.md), [world generation](world-generation/README.md), [economy](economy/README.md)
  (with a working progression simulator), [monetization and analytics](monetization/README.md),
  [gameplay patterns](gameplay-patterns/README.md), [AI workflows](ai-workflows/README.md).
- Engineering guides, including [platform changes 2025-2026](engineering/platform-changes-2026.md).
- 17 Luau modules, 13 unit specs, and a Python algorithm cross-check ([modules](modules/README.md), [tests](tests/README.md)).
- 12 agent skills ([agent-skills](agent-skills/README.md)) and templates.
- Checks: `scripts/check.py` (links, anchors, metadata, labels, citations, registry), `scripts/check-luau.sh`,
  and a CI workflow.

### Verification performed

- `scripts/check.py`: passes (see the commit that adds this entry).
- Economy simulator run on the example config (output recorded in [economy](economy/README.md#simulate-before-you-ship)).
- Python ports of four module algorithms: all expectations matched.
- Engine API names used by the modules checked against Roblox/creator-docs at commit `f1ece7c`.

### Not verified

- The Luau toolchain was not run: no formatting, lint, type check or unit test execution.
- No Roblox Studio tests. Nothing is labeled `TESTED`.
- The three starting YouTube videos could not be read.
