---
title: Genre comparison and decision framework
status: EXPERIMENTAL
updated: 2026-12-13
sources: [rolearn-market-2026-11, bloxodes-report-2026-11, rbx-newsroom-global-economy-2025, rbx-docs-discovery]
---

# Genre comparison and decision framework

Choosing a realistic genre for your team size matters more than chasing whatever topped the charts last week. This page separates **market evidence** from **editorial judgment**:

- **Table A** summarizes dated player-share measurements (see the full breakdown in [Market snapshot](../publishing/market-snapshot.md)). **CCU** means concurrent users playing at the same time.
- **Table B** scores practical difficulty from 1 (low/easy) to 5 (high/hard) for a solo developer or small team. Treat these scores as starting opinions to revise once you run your own playtests.

## Table A: market evidence (November 2026)

Share = ROLearn's genre share of players; movement = October to November [S:rolearn-market-2026-11].
Examples carry November 2026 average CCU from the same report unless noted.

| Genre | Player share | Oct → Nov | Example in the top 10 |
|---|---|---|---|
| Simulation (simulators, tycoons, incremental, collection) | 41.7% | 42.9% → 41.7% | Steal An Egg 791,406; Throw Food For Animals 220,869 |
| Survival | 13.5% | 14.7% → 13.5% | 99 Nights in the Forest 161,318 |
| Roleplay | 9.2% | 9.3% → 9.2% | Brookhaven RP 355,697 |
| Action (fighting, battlegrounds) | 7.9% | 7.3% → 7.9% | n/a in the top 10 |
| RPG | 4.5% | 3.5% → 4.5% | Blox Fruits 275,839 |
| Obby | 4.4% | 4.6% → 4.4% | n/a |
| Shooter | 3.8% | 3.6% → 3.8% | RIVALS 145,829 |
| Sports and racing | 3.4% | 3.2% → 3.4% | Practical Basketball (gained about 38K [S:bloxodes-report-2026-11]) |
| Party (incl. social deduction) | 3.3% | 3.4% → 3.3% | Murder Mystery 2 202,416 |
| Strategy (incl. tower defense) | 3.1% | 2.2% → 3.1% | Anime Crusaders X 101,525 |

Share shows where players are, which is not the same as where a new game can win. A big share with
fast churn (simulation) means many slots open and close. A small share with a few long-lived leaders
(roleplay) is harder to enter.

## Table B: production scores (opinion, 1 = easy/low, 5 = hard/high)

| Genre | Tech | Multiplayer | Assets | Content treadmill | Mobile fit | Solo feasibility | AI fit | Juice potential |
|---|---|---|---|---|---|---|---|---|
| Simulator | 2 | 1 | 2 | 4 | 5 | 5 | 5 | 5 |
| Tycoon | 2 | 2 | 3 | 3 | 4 | 5 | 5 | 4 |
| Incremental | 2 | 1 | 1 | 3 | 5 | 5 | 5 | 4 |
| RNG / collection | 2 (5 with trading) | 1 | 3 | 5 | 5 | 4 | 4 | 5 |
| Destruction | 4 | 3 | 2 | 3 | 3 | 3 | 3 | 5 |
| Obby | 1 | 1 | 2 | 4 | 3 | 5 | 4 | 3 |
| Horror | 3 | 3 | 4 | 4 | 3 | 3 | 3 | 4 |
| Survival | 4 | 3 | 4 | 4 | 3 | 2 | 3 | 3 |
| Tower defense | 3 | 2 | 4 | 4 | 4 | 3 | 4 | 4 |
| Party / minigames | 3 | 3 | 3 | 4 | 4 | 3 | 4 | 4 |
| Fighting | 4 | 4 | 4 | 4 | 3 | 2 | 3 | 5 |
| Shooter | 5 | 5 | 4 | 3 | 3 | 1 | 2 | 5 |
| RPG | 4 | 3 | 5 | 5 | 3 | 2 | 3 | 4 |
| Roleplay | 3 | 4 | 5 | 4 | 4 | 2 | 3 | 2 |
| Racing | 4 | 4 | 4 | 3 | 3 | 2 | 3 | 4 |

How we scored: **Tech** covers server authority and physics difficulty; **Content treadmill** measures how much new content (items, zones, bosses) players expect every week to stay engaged; **AI fit** estimates how well coding agents help with data-driven systems versus heavy hand-crafted art or feel. These are judgments, not measurements.

## Recommendations by developer profile

| Profile | Start with | Why | Avoid at first |
|---|---|---|---|
| First-time Roblox developer | Obby or a 1-action simulator | Smallest system count; teaches the full publish loop | Shooters, trading |
| Experienced programmer, new to Roblox | Simulator or incremental with deep math | Engineering skill shows in tight systems and balance | Art-heavy RPGs |
| Solo AI-assisted developer | Simulator, incremental, tycoon, collection | Data-driven, high AI fit, low multiplayer risk | Competitive PvP, survival with many AI enemies |
| Small team (2–5) | Survival, horror co-op, tower defense | Second-largest player share; rewards art and design capacity | Roleplay (the **cold-start problem**: social hubs feel dead until servers are full) |
| No budget | Simulator with CC0 kits ([Assets](../art/assets.md)) | Kits and particles carry the look | Asset-heavy genres |
| Very limited time | Remix a rising format with one fresh verb | Speed matters while a trend is active | Anything with trading or matchmaking |
| Wants reusable systems | Simulator → tycoon → incremental → collection | Roughly 70% shared systems (estimate) | One-off gimmick games |

## Decision framework

Start by describing 3–5 candidate ideas using the [five-axis classification](../genres/README.md#how-to-classify-a-game), then test them against this flow:

```mermaid
flowchart TD
    A[List 3-5 candidate concepts<br/>using the five-axis description] --> B{Is the core verb<br/>fun with no upgrades?}
    B -- no --> X[Rework the verb]
    B -- yes --> C{Can the team ship the 7-day<br/>MVP in the genre's handbook?}
    C -- no --> Y[Cut scope or choose a simpler genre]
    C -- yes --> D[Score the concept<br/>with the sheet below]
    D --> E{Highest score and<br/>above the threshold?}
    E -- yes --> F[Build the 1-day prototype<br/>and playtest with 5 people]
    E -- no --> A
    F --> G{Did testers replay<br/>without being asked?}
    G -- yes --> H[Build the 7-day MVP and launch small]
    G -- no --> X
```

### Scoring sheet

Score each 1 to 5, multiply by the weight, and sum. A concept below 60% of the maximum goes back to the list.
The weights follow the official discovery signals [S:rbx-docs-discovery]: the click (play-through), the first
minute (bounce), and return days matter most.

| Criterion | Weight | Question |
|---|---|---|
| Clickable fantasy | 3 | Does the title plus thumbnail explain a fun verb in one second? |
| First-minute hook | 3 | Is there a reward within 15 seconds with no tutorial text? |
| Return reasons | 3 | Are there at least two reasons to come back tomorrow? |
| Novelty | 2 | Is there one element no top-100 game has? |
| Feasibility | 2 | Can this team ship the 7-day MVP? (use Table B) |
| Market momentum | 1 | Is the format rising, flat or falling in the latest trackers? (Table A) |
| Monetization fit | 1 | Are there fair purchases that do not harm the loop? |
| Mobile fit | 1 | Does it work with thumbs only on a 6-inch screen? |

### Expectations

Most launches stay small: the median participant in **DevEx** (Roblox's Developer Exchange program for cashing out earned Robux) received $1,440 over 12 months [S:rbx-newsroom-global-economy-2025]. Shipping a few focused, well-made experiences and doubling down on the one with strong **D1/D7 retention** (the share of new players returning 1 and 7 days later) is far healthier than betting everything on one giant project. Record every launch as a [case study](../case-studies/README.md).
