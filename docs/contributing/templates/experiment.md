---
title: Experiment template
status: TEMPLATE
updated: 2026-12-13
---

# Experiment: SHORT NAME

| Field | Entry |
|---|---|
| Hypothesis | If we change X, then metric Y moves by about Z, because... |
| Change | Exactly what differs between control and variant (ConfigService key and values) |
| Success metric | One primary metric, with its definition |
| Guardrail metrics | Metrics that must not get worse (D1 retention, first-play bounce, complaints, frame rate) |
| Audience and split | Who is eligible, and the percentage per arm |
| Required data | Events and fields; confirm they fire before starting |
| Duration and sample size | Minimum days (whole weeks to cover weekdays and weekends) and players per arm |
| Stop rule | When we stop early (a guardrail breach) |
| Results | Numbers per arm with confidence intervals |
| Interpretation | What we conclude. Correlation is not causation outside the randomized comparison |
| Decision and next steps | Ship, revert or iterate |

Experiments that improve the player experience are in scope. Experiments that test how much pressure players
tolerate are not (`docs/publishing/monetization.md`).
