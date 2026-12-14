---
title: Multiplayer networking and defensive security
status: RESEARCHED
updated: 2026-12-13
sources: [rbx-prediction, rbx-docs-security, rbx-docs-unreliable-remote, rbx-docs-feature-guidance, rbx-docs-policyservice, gh-syphodev-roblox-ai-skills, gh-profilestore]
---

# Multiplayer networking and defensive security

This page protects games and players. It contains no exploit techniques. The model is simple: **assume
every client is hostile**, and design so that a hostile client can only ask for things the server would
allow anyway.

## Principles

1. **Never trust the client.** The server is the source of truth for currency, inventory, damage, position
   checks and time [S:rbx-docs-security].
2. **Clients send intents, not results.** "I want to buy upgrade X", not "set my coins to 500".
3. **Everything replicated is readable.** Client code and replicated modules can be decompiled. Keep admin logic,
   secrets and server config out of ReplicatedStorage [S:rbx-docs-security].
4. **Security by design beats detection.** Make cheating pointless (server-computed rewards) before trying to catch it.

## Validating a remote

Every `OnServerEvent` handler checks, in this order [S:rbx-docs-security]:

| Check | Example |
|---|---|
| Context and permission | The player owns this plot; the round is in the right state; the player is alive |
| Type and structure | `typeof(id) == "string"`, string length capped, tables have only the expected keys |
| NaN and infinity | Check `x == x` (false for `NaN`, or "Not a Number") and `math.abs(x) ~= math.huge`. Why it matters: `typeof(0/0)` is still `"number"`, and `if qty < 0 or qty > 100` evaluates to `false` for `NaN`, letting `NaN` slip straight past a naive check and corrupt a player's coin balance |
| Value range | Ids exist in config; quantities are whole numbers (`x % 1 == 0`) between 1 and the max |
| Rate | Per-player **token bucket** limiter—each player gets a small burst allowance that refills smoothly over time ([RateLimiter](../../modules/RateLimiter/RateLimiter.luau)) |
| Physical plausibility | The target is within reach of the character's server-side position; line of sight if relevant |
| Cooldown | Ability or tool cooldowns tracked on the server ([Cooldowns](../../modules/Cooldowns/Cooldowns.luau)) |

[RemoteGuard](../../modules/RemoteGuard/RemoteGuard.luau) wraps the type, NaN, range and rate checks into one
declarative call per remote.

Also secure client-triggered instances: `ProximityPrompt` and `ClickDetector` handlers run on the server but are
triggered by clients, so validate distance and state there too [S:rbx-docs-security].

## Limits that shape protocol design

- Client-to-server remote events are rate limited by the engine. Design for a few events per second per
  player, not hundreds.
- `UnreliableRemoteEvent` drops payloads over 1,000 bytes [S:rbx-docs-unreliable-remote]. Use it only for
  frequent, loss-tolerant cosmetic data.
- Send compact payloads (ids, not instance trees), and send snapshots on join plus small diffs after.

## Insecure patterns and their replacements

| Insecure pattern | Why it fails | Defensive replacement |
|---|---|---|
| `AddCoins:FireServer(amount)` | The client chooses its income | `ActionRequest:FireServer(targetId)`; the server computes the reward |
| Damage computed on the client | Instant kills | The server validates the hit (range, cooldown, line of sight) and computes damage |
| Purchase price sent by the client | Free items | The server reads the price from config |
| `RemoteFunction` invoked on the client by the server | A client that never answers stalls the server thread | Server-to-client events, and the client replies with its own event |
| Shop or admin UI hidden by visibility only | Exploiters fire the remotes directly | Server-side permission checks |
| Client-side teleport between places | Unauthorized destinations | The server validates and performs the teleport [S:rbx-docs-security] |
| `loadstring` or `require(assetId)` of remote code | Backdoors | Never. Sandbox third-party models and grant minimal Capabilities [S:rbx-docs-security] |
| Unfiltered player text shown to others | Policy violation, moderation risk | `TextService:FilterStringAsync` on the server, then the non-chat broadcast or per-user methods, at most 1 submission per player per minute [S:rbx-docs-feature-guidance] |
| Error messages that leak internals | Information disclosure | Friendly client message, details in server logs only |

## Economy and inventory integrity

- **Single writer:** only the server's ledger changes balances. Every change has a reason string and is logged as
  an economy event ([CurrencyLedger](../../modules/CurrencyLedger/CurrencyLedger.luau)).
- **Atomic multi-step operations:** "debit cost, then grant item" happens in one server function with no yield in
  between, on a session-locked profile. If anything fails, nothing changes.
- **Idempotent purchases:** see [data-persistence](data-persistence.md#purchases-and-receipts) [S:gh-profilestore].
- **Duplicate-transaction guards (nonces):** attach a unique one-time request ID (a **nonce**) to client-initiated purchases or crafts, and remember the last `N` seen per player so replaying the same packet cannot trigger the action twice.

## Trading

A trade is the highest-risk feature in most games. Build it as a server-owned state machine:

1. **Request and accept:** both players are in the same server and not already trading.
2. **Offer phase:** each side adds items. The server validates ownership on every change and shows both offers.
3. **Lock:** any change resets both confirmations. A countdown (for example 5 s) starts only when both lock.
4. **Commit:** re-validate everything, then swap atomically: remove from A and add to B, and remove from B and add to A,
   in one server step on session-locked profiles. Save both. Log the trade with a trade id.
5. **Policy:** paid items are tradable only for players where `IsPaidItemTradingAllowed` is true
   [S:rbx-docs-policyservice].
6. **Abuse limits:** trade cooldowns, value warnings for lopsided trades, and a minimum account age if scams appear.

## Silent failure traps

These multiplayer bugs rarely throw a red error in Output and often look fine during a quick solo Play test—until real players join [S:gh-syphodev-roblox-ai-skills]:

| Trap | Symptom | Prevention |
|---|---|---|
| A remote's payload changed on only two of its three ends (sender, server relay, receiver) | The feature does nothing; the sender's log says it fired | `grep` all three sites after any payload change; type the payload in a shared module |
| A remote created lazily inside a handler | Clients' `WaitForChild` times out once and never retries | Create all remotes at server start |
| A server event fired before the client connected its listener | Early state goes to the first listener only, or is missed | One client state module that connects first and replays the latest state; server re-sends state after join |
| A join path that yields before setting its guard | Two loads for one player; the second overwrites the first | Set the "loading" flag before the first yield |
| Weak tables keyed by Instances | Live entries vanish | Strong tables, removal on `Destroying` or `AncestryChanged` |
| A validator not updated when the client's range changed | Legitimate values silently clamped | Keep limits in shared config used by both sides |

## Physics, movement and anti-cheat

- If you enable Roblox's Server Authority / predicted movement features, read the [platform prerequisites](platform-changes-2026.md) first—a physics setting alone never replaces validating gameplay requests and rewards on the server [S:rbx-prediction].
- In standard movement games, validate movement-dependent actions (interaction reach, impossible travel speed between checkpoints) on the server and set network ownership deliberately for gameplay-critical parts [S:rbx-docs-security].
- **Device Trust** (`IntegrityService`) can route or restrict players by device trust level. `Unknown` does not
  mean untrusted, so restrict only where cheating would harm others (for example ranked modes) [S:rbx-docs-security].
- Respond to suspicious behavior with proportionate, logged consequences. Heuristics and honeypots beat instant
  bans on a single signal [S:rbx-docs-security].

## Release security checklist

- [ ] Every remote validated: context, type, NaN, range, rate, plausibility
- [ ] No client-sent prices, rewards, damage or currency amounts
- [ ] Receipts idempotent; passes checked on the server
- [ ] Trades (if any) atomic, session-locked, policy-checked, logged
- [ ] Player text filtered on the server and rate limited
- [ ] No `loadstring`, no `require(assetId)`; third-party models audited and sandboxed
- [ ] Admin commands check the user id against a server-side list
- [ ] Error messages shown to players reveal no internals
- [ ] Spam test: a test client firing each remote at 10× the expected rate gains nothing
