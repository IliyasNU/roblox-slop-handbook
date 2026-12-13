---
title: Continuous research workflow
status: NAVIGATION
updated: 2026-12-13
---

# Research

| File | Purpose |
|---|---|
| [sources.toml](sources.toml) | Canonical source registry. One entry per source actually opened, including inaccessible ones. |
| [SOURCES.md](SOURCES.md) | Generated human-readable view of `sources.toml` showing where each source is cited. |
| [verification.toml](verification.toml) | Canonical machine-readable verification record for reusable modules and runnable examples. |
| [queue.md](queue.md) | Sources discovered but not yet investigated, with priority. |
| [audits/2026-12-initial-source-audit.md](audits/2026-12-initial-source-audit.md) | Historical audit of the project's initial seven sources. |
| [audits/2026-12-13-independent-audit.md](audits/2026-12-13-independent-audit.md) | Historical technical audit (`ec801b1`) and PR 1 follow-up verification (`0cd7e94`). |

## Ingesting a new source

New videos, articles, repositories, PDFs and playtest results arrive all the time. For each one:

1. **Deduplicate.** Search `sources.toml` for the URL and title. If it is already registered, update
   the entry rather than adding a new one.
2. **Verify access.** Open it. Record honestly what you read in `access`:
   `read`, `partial` (excerpts or part of the page), `metadata-only`, or `inaccessible`.
3. **Investigate.** For repositories, read the README, license, file tree, agent instructions, a sample
   of the code, recent commits and issues. Do not execute anything from it.
   For videos, use the transcript and chapter list. Record a timestamp only when you saw it.
   For community threads, separate one person's anecdote from a practice several people confirm.
4. **Extract actionable knowledge.** Write the techniques, numbers and decisions a developer could act
   on in the registry's `knowledge` field, in your own words.
5. **Compare** it with what the handbook already says (`grep -rn` for the topic).
6. **Record contradictions.** If the new source disagrees with a page, keep both claims, cite both, and
   say which has the stronger evidence. If the page was wrong, fix it and note the correction in
   [CHANGELOG.md](../CHANGELOG.md).
7. **Mark outdated advice.** Label superseded advice `OUTDATED` with a link to the replacement. Do not
   silently delete it.
8. **Map it to genres and topics** using [Genre handbooks](../docs/genres/README.md) and [AGENTS.md](../AGENTS.md).
9. **Update existing pages.** Integrate the knowledge where readers will look for it. Do not write one
   article per source.
10. **Implement** a module or example only when the technique is reusable and you can verify it.
11. **Register** the source in `sources.toml` and cite it as `[S:id]`.
12. **Update verification labels** on every claim you touched.
13. **Run the checks:** `python3 scripts/build_sources.py && python3 scripts/check.py`, and
    `./scripts/check-luau.sh` if code changed.
14. **Log it** in [CHANGELOG.md](../CHANGELOG.md), and in [Roadmap](../docs/reference/roadmap.md) if priorities move.

## Evidence ladder

Prefer, in order: official documentation, reproducible demonstrations, source code, developers with
shipped games, several independent sources, single community observations. See
[Knowledge quality standards](../docs/reference/standards.md#3-citations).

## Market data refresh

Market numbers decay within weeks ([Market snapshot](../docs/publishing/market-snapshot.md)). To refresh:

1. Pull at least two independent trackers (for example ROLearn and Bloxodes) and Roblox's own charts.
2. Use a fixed UTC hour and a fixed weekday for comparisons, or use monthly averages. Never compare one
   snapshot with another taken at a different hour.
3. Record the observation time, the method and the tracker's definition of "players".
4. Mark each number `fact (measured)` or `fact (reported)`. Mark anything computed `estimate`.

## Our own games as evidence

Results from our own games are the most valuable evidence this repository can hold, because no one
else has them. Record them with the [case-study template](../docs/contributing/templates/case-study.md). Failed
experiments count. A failed thumbnail test or a dead launch is data.
