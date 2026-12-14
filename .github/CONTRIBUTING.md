---
title: Contributing to Roblox Slop Handbook
status: NAVIGATION
updated: 2026-12-13
---

# Contributing

Thanks for helping improve the Roblox Slop Handbook.

You do not need to be an experienced Roblox developer—or know Git—to make a useful contribution. If a page confused you while you were learning, telling us where you got stuck is valuable information.

If this is your very first open-source contribution, read the [First contribution walkthrough](../docs/contributing/first-contribution.md).

## Three ways to contribute

### 1. Small fixes (no local setup needed)

Typos, broken links, unclear sentences, outdated menu names, or missing terms are all real contributions. You can fix a single Markdown file directly in GitHub's web editor without installing Git or any Roblox toolchain:

1. Open the file on GitHub.
2. Click the **Edit** (pencil) button.
3. Make your fix.
4. Explain briefly what was confusing or wrong.
5. Select **Propose changes** and open a pull request.

### 2. Educational contributions

Tutorials, how-to guides, genre guides, Studio screenshots, diagrams, examples, and research updates help beginners learn faster.

Before adding a new page:

- Search the repository first. Improving an existing canonical guide is usually better than creating a new file.
- For large new guides or structural changes, open an issue first using the **Guide proposal** template so we can agree on scope before you spend hours writing.
- Follow the [Writing style guide](../docs/contributing/style-guide.md) and [Knowledge quality standards](../docs/reference/standards.md).
- Cite official Roblox documentation or primary sources using `[S:id]` entries in [`research/sources.toml`](../research/sources.toml).
- Keep your screenshots clean, legible on light and dark themes, and paired with meaningful alt text.

### 3. Engineering contributions

Changes to reusable Luau modules (`modules/`), unit tests (`tests/`), runnable examples (`examples/`), validation scripts (`scripts/`), or CI workflows (`.github/workflows/`) require running the repository checks locally.

See [Local setup](../docs/contributing/local-setup.md) for installing Python and the pinned Luau toolchain via Rokit.

Verified repository checks:

```bash
# Regenerate research/SOURCES.md after editing research/sources.toml
python3 scripts/build_sources.py

# Documentation, links, anchors, citations, skills, and verification metadata
python3 scripts/check.py

# Economy progression simulator smoke check
python3 examples/economy-simulator/simulate_progression.py examples/economy-simulator/sim-config.example.json --hours 2

# Independent Python algorithm cross-checks
python3 tests/algorithm_ports.py

# Luau format, lint, strict type-check, and Lune unit tests (requires tools in rokit.toml)
./scripts/check-luau.sh

# Build the disposable Studio validation place (requires Rojo on PATH)
python3 scripts/build_playground.py
```

If you change Luau behavior that depends on Roblox Studio (UI, camera, remotes, mobile touch, multiplayer), include what you actually tested in Studio—and what you did not test. A green formatter or linter is not runtime verification.

## AI-assisted contributions

Responsible use of AI coding and writing tools is welcome, but using AI does not change who is responsible for the pull request.

If an AI tool helped produce a meaningful part of your change:

- Disclose it in the pull request template.
- Read and understand every line you submit.
- Verify technical claims and Roblox APIs against current official documentation.
- Run the relevant checks yourself rather than trusting generated test claims.
- Never submit invented citations, fabricated Studio screenshots, fake personal anecdotes, or bulk rewrites that only pad word count.
- Do not copy third-party code or tutorials whose license does not allow redistribution (see [Licensing](../docs/reference/licensing.md)).

A simple rule: **do not submit something you could not explain to another contributor.**

## Community expectations and review

- **Beginner questions are welcome.** Use the **Beginner question** issue form if you got stuck following a lesson.
- **Keep pull requests focused.** One pull request should solve one clear problem. Small PRs are easier to review, test, and merge.
- **Review is collaborative, not a rejection.** Reviewers may ask for a smaller scope, a clearer beginner explanation, a primary source, a unit test, or evidence that a Studio change was actually run. If a comment is unclear, ask.
- Look for issues labeled `good first issue`, `documentation`, `help wanted`, or `beginner-friendly` when choosing a first task.
- Everyone participating in this repository agrees to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Licensing of contributions

By submitting a pull request, you agree that your original contributions are released under the MIT license ([LICENSE](../LICENSE)). Third-party material follows [Licensing](../docs/reference/licensing.md).

Thanks for helping the next developer have an easier time learning than you did.
