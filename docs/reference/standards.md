---
title: Knowledge quality standards
status: NAVIGATION
updated: 2026-12-13
---

# Knowledge quality standards

Every page in this handbook follows these rules. `scripts/check.py` enforces the
mechanical parts. Review enforces the rest.

## 1. Page metadata

Every Markdown page outside the root meta files starts with front matter:

```yaml
---
title: Short title
status: RESEARCHED        # one label from section 2
updated: 2026-12-13       # last time the content was checked, not just edited
sources: [rbx-docs-discovery, rolearn-market-2026-11]   # optional list of registry ids
---
```

Pages that only route readers elsewhere use `status: NAVIGATION`. Fill-in
templates use `status: TEMPLATE`. Agent skills use the Agent Skills front matter
(`name`, `description`) instead.

## 2. Verification labels

| Label | Meaning | Who may assign it |
|---|---|---|
| `TESTED` | Independently tested in Roblox Studio, with the test described next to the claim | Only someone who ran the test. Nothing in iteration 1 carries this label. |
| `DOCUMENTED` | Stated in official Roblox documentation (or the official docs of the tool in question) | Anyone who read the official page |
| `RESEARCHED` | Supported by credible external evidence: source code, a dated data report, reputable press, several independent developers | Anyone who read the evidence |
| `EXPERIMENTAL` | Plausible, untested. Code we wrote but never ran, design heuristics, and single-source claims | Default for anything new |
| `OUTDATED` | Superseded or no longer recommended. Keep the entry and link the replacement | Anyone, with the reason |

A page-level `status` is the weakest label on the page that matters for using it.
Use inline labels for individual claims: `` `DOCUMENTED` [S:rbx-docs-datastore-limits] ``.

Rules:

- Never write `TESTED` without a test you actually ran, in Studio, described next to the claim.
- Unit tests that run outside Roblox (luau CLI, Lune) are recorded in the module's
  verification table. They raise confidence but do not earn `TESTED`.
- Code we wrote but did not execute says so in plain words.

## 3. Citations

- Cite with `[S:<source-id>]`. Every id must exist in [`research/sources.toml`](../../research/sources.toml).
- [`research/SOURCES.md`](../../research/SOURCES.md) is generated from the registry by `python3 scripts/build_sources.py`.
- Cite the strongest source you have. Priority: official documentation, then reproducible
  demonstrations, then source code, then experienced developers, then several independent
  sources, then community observations.
- A source we could not open is registered with `access = "inaccessible"`. It is never cited
  as support for a claim.
- Videos: never claim a video was watched if only its metadata or a transcript was read.
  The registry's `access` field records what was actually read.
  Timestamps are recorded only when seen in a transcript or chapter list.

## 4. Evidence classes for market and business claims

| Class | Example |
|---|---|
| `fact (measured)` | "ROLearn's November 2026 monthly average for Steal An Egg: 791,406 CCU (snapshot 2026-12-04)" |
| `fact (reported)` | Numbers from a company filing or press coverage of it |
| `estimate` | Our own arithmetic on measured numbers, with the method shown |
| `hypothesis` | A testable explanation ("distance-based rarity reads well in short video") |
| `opinion` | Design taste. Say whose. |

Do not invent private revenue, retention, conversion, or financial data. A dated public
number is a snapshot, not a trend. Name the date, the source, and what was counted.

## 5. Code

- Files under [`modules/`](../../modules/) are real, standalone Luau ModuleScripts with a verification table.
- Code blocks inside pages are labeled by their first line:
  - `-- illustrative` means a sketch that shows the idea and may need adapting.
  - `-- from modules/<Name>` means an excerpt of a real module.
- Use only APIs you have checked against the engine reference. Agents check with
  `https://create.roblox.com/docs/reference/engine/llms.txt`, the Studio MCP docs skill, or the
  [Roblox/creator-docs](https://github.com/Roblox/creator-docs) repository.

## 6. Structure of a technique entry

A substantial technique states its purpose, applicable genres, use cases, implementation,
common mistakes, performance cost, limitations, sources, verification date and status.
Short techniques may compress this into a table row with the same information.

## 7. Copyright and licensing

- Summarize and re-implement. Do not copy articles, transcripts, guides or code wholesale.
- Quotes stay short (under 15 words) and attributed.
- External code or assets enter the repository only when the license allows it, with the license
  kept beside them (see [`docs/reference/licensing.md`](licensing.md)). Iteration 1 vendors no third-party code.
- Repositories without a license file are "all rights reserved": learn from them, cite them,
  and copy nothing.

## 8. Safety scope

- Shooter, fighting and destruction material covers fictional game mechanics and software
  engineering only. It does not cover real-world weapons or combat.
- Security material is defensive: protecting games and players. No exploit scripts and no
  methods for attacking existing experiences.
- Monetization material follows Roblox policy and avoids exploitative patterns. Do not use
  paid random rewards, manufactured frustration, fake urgency, or hidden prices.
