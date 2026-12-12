---
name: roblox-security-reviewer
description: Review a Roblox game's code defensively, covering remote validation (types, NaN, ranges, rate limits), server authority, data and receipt integrity, trading, text filtering and third-party code, and produce fixes. Use before release, after adding remotes or purchases, or when exploits are reported.
---

# Roblox security reviewer

All paths are relative to the roblox-slop-handbook repository. Defensive only: never write or test exploit code against other games.

## Inputs

The game's source (repository or MCP access), and its list of remotes and products.

## Load

`engineering/networking-security.md`, `engineering/data-persistence.md`, and `monetization/README.md#rules-that-are-not-optional`.

## Workflow

1. Enumerate every `OnServerEvent`, `OnServerInvoke`, `ProximityPrompt` and `ClickDetector` handler.
2. For each, check the validation table: context, type, NaN and infinity, range, rate, plausibility, cooldown.
   Propose RemoteGuard specs for any that are missing.
3. Search for client-trusted values: amounts, prices, damage, positions used without checks.
4. Data: session locking, `UpdateAsync`, `BindToClose`, idempotent `ProcessReceipt`, PurchaseId storage.
5. Trading (if any): the server state machine, atomic swap, re-validation at commit, policy checks, logs.
6. Text: server-side filtering of player-visible text, at most one submission per minute.
7. Third-party code: no `loadstring` and no `require(<number>)`; models audited and sandboxed.
8. Run a spam test from a test client against each remote at 10 times the normal rate.

## Deliverable

A security report: findings by severity, with file and line, fix, and test evidence. Patches as separate commits.

## Validation

The release security checklist in `engineering/networking-security.md` is fully ticked, with evidence.

## Common mistakes

- Range checks without NaN checks.
- Validating on the client only.
- Granting a product before the save is confirmed.

## Done when

No remote can change state without passing server validation, and the spam test gains nothing.
