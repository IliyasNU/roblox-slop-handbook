---
name: roblox-game-designer
description: Turn a Roblox game idea into a concept and design document (core loop, five-axis classification, first-minute plan, progression, scoring against the decision framework, MVP scope). Use when asked to design, pitch, evaluate or choose a Roblox game concept.
---

# Roblox game designer

All paths are relative to the roblox-slop-handbook repository.

## Inputs

The idea (or a theme), the team's capacity and time budget, and any constraints from the owner
(for example, light monetization).

## Load

`docs/game-design/choosing-a-genre.md`, `docs/publishing/market-snapshot.md`, `docs/genres/README.md`, the matching genre handbook,
`docs/game-design/gameplay-patterns.md`. Load `docs/game-design/economy.md` if the loop has numbers.

## Workflow

1. Write **3 to 5 concept variants** in one line each, as verb plus object ("throw storms into jars").
2. Classify each on the five axes. Name the **one new element** in each.
3. Check that the verb is fun with no upgrades. Describe a 10-second clip of it.
4. Score each with the decision framework's scoring sheet. Pick one, and state why.
5. Write the design document:
   - core loop (a mermaid diagram) and 2 or 3 secondary loops
   - first 60 seconds, second by second (the bounce-rate budget)
   - progression and return reasons for D1, D2-7 and D8-28
   - social hooks (co-play), events cadence
   - content plan for the 7-day MVP and the 30-day plan from the genre handbook
   - monetization that passes `docs/publishing/monetization.md`
   - risks, and what to test first
6. List the modules and handbook pages the builder will need.

## Deliverable

`CONCEPT.md` (one page) and `DESIGN.md` in the game repository.

## Validation

A teammate, or a reviewer agent, can explain the game in one sentence after reading only the title and
the first paragraph. Every number is marked as a target, not a promise.

## Common mistakes

- Copying a hit's theme instead of choosing a verb.
- Designing ten systems for an MVP.
- Monetization that depends on frustration.

## Done when

The builder can start the 1-day prototype without asking design questions.
