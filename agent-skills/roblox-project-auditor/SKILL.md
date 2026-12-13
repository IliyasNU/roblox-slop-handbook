---
name: roblox-project-auditor
description: Audit an existing Roblox game or repository before changing it. Maps its structure, systems, risks and quick wins using the roblox-slop-handbook checklists. Use when asked to review, take over, fix up or improve an existing Roblox project.
---

# Roblox project auditor

All paths are relative to the roblox-slop-handbook repository.

## Inputs

- Access to the game: a repository (Rojo or Script Sync) and/or a Studio place connected through the Studio MCP.
- The owner's goal for the audit (launch readiness, performance, monetization, or "what should we fix first").

## Load

`AGENTS.md`, `docs/engineering/platform-changes-2026.md`, then the docs for the systems you find (data, security,
performance, UI). Load a genre handbook from `genres/` if the game's genre has one.

## Workflow

1. **Inventory.** Use the file tree, plus MCP `search_game_tree`, `script_search` and `script_grep`. List the entry scripts,
   services, remotes, data stores, products and third-party modules (with licenses).
2. **Classify** the game on the five axes (`docs/genres/README.md#how-to-classify-a-game`).
3. **Risk scan,** in this order:
   - Data: session locking, `UpdateAsync`, `BindToClose`, receipts (`docs/engineering/data-persistence.md`).
   - Security: the remote validation table and the release checklist (`docs/engineering/networking-security.md`).
     Grep for `FireServer` amounts, client-computed rewards, `loadstring`, and `require(<number>)`.
   - Outdated APIs: compare against `docs/engineering/platform-changes-2026.md`.
   - Performance: part counts, unpooled effects, per-frame allocations, leaked `PlayerRemoving` connections.
   - Policy: paid random items without PolicyService or odds, unfiltered player text.
4. **Play it.** Start a playtest, capture the first 60 seconds on desktop and a phone-sized view, and note
   friction against the discovery signals (`docs/publishing/market-snapshot.md#5-how-discovery-works-official`).
5. **Rank findings** by severity (data loss, exploit, crash, policy) and then by player impact.

## Deliverable

An `research/audits/2026-12-13-independent-audit.md` in the game repository with: inventory, classification, findings table (severity, evidence,
file and line, fix, effort), the top 5 quick wins, and the "verified / not verified / assumptions" lists.

## Validation

Every finding has evidence: a file and line, a console log or a screenshot. No finding comes from guessing.

## Common mistakes

- Rewriting instead of fixing. The audit proposes; the owner decides.
- Reporting style nits above data-loss risks.
- Trusting old community advice over the engine reference.

## Done when

The owner can pick fixes from a ranked list, and each item says how to verify it.
