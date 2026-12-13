---
title: Contributing
status: NAVIGATION
updated: 2026-12-13
---

# Contributing

Humans and agents follow the same rules.

## Before you write

1. Read [STANDARDS.md](../docs/reference/standards.md): labels, citations, evidence classes, code labeling.
2. Search the repository first. Improve an existing page rather than adding a new one.
3. New source? Follow the [continuous research workflow](../research/README.md).

## What a good change looks like

- It is actionable. A developer or agent can act on it today.
- It states its evidence: `[S:id]` citations and a verification label.
- It says what is unknown. Remove gaps rather than padding them with filler.
- It keeps the mechanic separate from its theme (a pet loop is not a "brainrot loop").
- Code is either a real module with a verification table, or a block marked `-- illustrative`.

## Checks

```bash
python3 scripts/check.py          # links, anchors, metadata, labels, citations, registry
python3 scripts/build_sources.py  # regenerate SOURCES.md (check.py fails if it is stale)
./scripts/check-luau.sh           # stylua, selene, luau-lsp analyze, unit tests (toolchain needed)
```

The Luau toolchain versions are pinned in [`rokit.toml`](../rokit.toml). Install
[Rokit](https://github.com/rojo-rbx/rokit), then run `rokit install` in this directory.
CI runs the same checks ([`.github/workflows/checks.yml`](workflows/checks.yml)).

## Commits

- One logical change per commit, with a message that says what changed and why.
- Update [CHANGELOG.md](../CHANGELOG.md) for user-visible changes and [ROADMAP.md](../docs/reference/roadmap.md) when
  priorities move.
- Never commit secrets, API keys, `.rbxl` files with private content, or third-party assets
  without a license that allows redistribution.

## Licensing of contributions

By contributing you agree that your original work is released under the MIT license
([LICENSE](../LICENSE)). Third-party material follows [LICENSING.md](../docs/reference/licensing.md).
