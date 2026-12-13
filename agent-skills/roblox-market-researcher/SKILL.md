---
name: roblox-market-researcher
description: Research the current Roblox market for a genre or idea (live leaders, rising formats, saturation, comparable games) with dated sources, separating facts from estimates. Use when asked what is trending, whether an idea has been done, or which genre to enter.
---

# Roblox market researcher

All paths are relative to the roblox-slop-handbook repository.

## Inputs

A genre, format or idea, and the decision the research must support.

## Load

`docs/publishing/market-snapshot.md` (method, last snapshot, why games fail), `research/README.md#market-data-refresh`,
`docs/reference/standards.md#4-evidence-classes-for-market-and-business-claims`.

## Workflow

1. Pull at least two independent trackers (monthly averages beat snapshots), plus Roblox's own charts.
   Record the observation time, the method and the definition of "players".
2. List comparable games with CCU, age, last update and like ratio. Note when each was created.
3. Count clones (search results for the format's words) and how many sit above 1K and 10K CCU.
4. Judge the format's phase: rising, plateau or fading. A clone usually needs to arrive early in the parent's rise.
5. Look for **why games failed**, not only why winners won.
6. Write the result with evidence classes: `fact (measured)`, `fact (reported)`, `estimate`, `hypothesis`.

## Deliverable

A dated market note. If the findings change the handbook, update `docs/publishing/market-snapshot.md` and
`research/sources.toml`.

## Validation

Every number has a date and a source. Survivorship bias is stated. Nothing private (revenue, retention) is guessed.

## Common mistakes

- Comparing CCU snapshots taken at different hours or weekdays.
- Treating one viral video as a trend.
- Quoting revenue estimates as facts.

## Done when

The decision-maker can see what is rising, what is crowded and how confident we are.
