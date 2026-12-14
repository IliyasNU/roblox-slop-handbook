---
title: Writing style guide
status: NAVIGATION
updated: 2026-12-13
---

# Writing style guide

This handbook teaches real people how to build Roblox games. Write for someone who is curious enough to try, even if they do not know Roblox terminology yet.

## Voice

Write like an experienced Roblox developer explaining a system to a junior teammate sitting beside you:

- Clear, direct, patient, and respectful.
- Second person (**you**) and active voice.
- Plain, concrete English that works well for non-native English speakers.

Do not sound like:

- an enterprise architecture spec;
- a marketing brochure;
- an AI assistant padding space;
- a fake Reddit persona packed with forced slang or memes.

The simplest test for any teaching paragraph: **could a 15-year-old who has built one Roblox obby understand why this paragraph matters?** If not, simplify it before adding more terminology.

## Separate the four kinds of documentation

Do not force every page into the same template. Know which job your page is doing:

- **Tutorial (`docs/getting-started/`, `docs/learning-paths/`):** teaches by building something observable from start to finish. State prerequisites, tell the reader exactly where each script goes in Studio, show what happens when they press **Play**, cover 2–3 common mistakes, and end with a small exercise.
- **How-to guide (`docs/ui-ux/`, `docs/game-feel/`, `docs/art/`, `docs/publishing/`):** solves one concrete problem. Get to the working approach quickly, explain common traps, and say when you do not need the advanced version.
- **Explanation (`docs/game-design/`, `docs/engineering/`, `docs/genres/`):** explains *why* a system works, architectural trade-offs, and design models using concrete Roblox examples.
- **Reference (`docs/reference/`, `modules/`):** exact facts, contracts, limits, and verification status for quick lookup.

## Practical editing rules

1. **Start with the reader's problem.** Say why the topic matters in a real Roblox game before naming the pattern.
2. **Assume intelligence, not prior vocabulary.** Define terms like `ReplicatedStorage`, `RemoteEvent`, `debounce`, or `pity` the first time a beginner sees them.
3. **Tell beginners where code goes.** Never write "Add this script." Write "In **Explorer**, add a **Script** inside **ServerScriptService** and name it `CoinService`."
4. **Show the smallest useful version first.** Put the advanced optimization or production caveat afterward, and state clearly *when you do not need it yet*.
5. **Explain failures by symptom.** Do not just say "avoid this." Say what breaks visibly when someone makes the mistake and how to spot it in the Output window.
6. **Keep one canonical home per topic.** Link to canonical explanations instead of pasting 30 lines of networking or persistence advice into every genre guide.
7. **Prefer short, meaningful paragraphs over walls of nested bullets.** Use lists for real sequences or sets.
8. **Be honest about verification.** Never write "production-ready," "battle-tested," or "we found in production" unless the evidence actually exists and is linked.

## Before and after examples

| Avoid | Prefer |
|---|---|
| Implement a robust, scalable server-authoritative architecture to ensure optimal gameplay integrity. | Keep the coin total on the server. The client can ask to collect a coin, and the server checks whether the player earned it. |
| Object pooling facilitates efficient resource reuse across performance-critical gameplay contexts. | If an effect spawns and destroys 100 parts every second, reuse them instead. Keep inactive parts in a table and pull from it when needed. Skip pooling if something spawns twice a minute. |
| Leverage TweenService to deliver seamless and visually engaging interactions. | A button feels more responsive when it reacts right away. Shrink it slightly when pressed, then spring it back with `TweenService`. |
| Simply configure the required dependencies. | Open Roblox Studio and create a Baseplate. You do not need any plugins or external tools for this lesson. |

## Vague phrases to watch for

These phrases are not strictly banned when genuinely accurate, but flag them during review and replace vague uses with specific facts:

- "In today's rapidly evolving landscape"
- "It is important to note that"
- "By leveraging" / "utilize" (prefer "use")
- "Seamlessly integrates" (prefer "works with")
- "Robust and scalable" / "comprehensive" / "cutting-edge" / "best-in-class"
- "Production-grade" / "enterprise-grade" / "battle-tested" (state exact tests instead)

## Citations and truthfulness

- Cite platform facts and market numbers with `[S:id]` entries from [`research/sources.toml`](../../research/sources.toml).
- Prefer primary Roblox documentation ([Roblox Creator Hub](https://create.roblox.com/docs)) over secondhand summaries.
- Treat Reddit and DevForum discussions as community experience, not platform law.
- Follow the metadata and code-labeling rules in [Knowledge quality standards](../reference/standards.md).
