---
title: Tycoon handbook
status: EXPERIMENTAL
updated: 2026-12-13
sources: [rolearn-market-2026-11, pecorella-math-of-idle-games, rbx-docs-feature-guidance, gh-blissdirective-roblox-game-design]
---

# Tycoons and management

A tycoon gives each player a **plot**. Buying producers on the plot creates **passive income**, which buys
more producers, which unlocks more of the plot. Management games add a hands-on job (serve customers,
cook, clean) to the same structure. Read [simulators](../simulators/README.md) first. This page covers only what differs.

Page status is `EXPERIMENTAL`: the structure is standard, but the numbers here are design heuristics that we have not yet validated in our own games.

## 1. Market analysis

- Tycoons fall inside ROLearn's "simulation" bucket, which held 41.7% of players in November 2026
  [S:rolearn-market-2026-11]. No separate tycoon share is published.
- Saturated. Classic dropper tycoons are the most cloned format on the platform (opinion, widely shared;
  one source rates tycoons the most saturated genre without data [S:gh-blissdirective-roblox-game-design]).
- **Opportunities:** a hands-on verb on top of passive income (job and cozy management), cooperative plots,
  and stealing or raiding modifiers, which Steal a Brainrot used successfully.
- **Failure patterns:** the first 5 minutes are only waiting; plots look identical, so there is nothing to
  show off; physics droppers lag the server at 20+ players.

## 2. Game design

```mermaid
flowchart LR
    A[Claim a plot] --> B[Buy producer]
    B --> C[Passive income]
    C --> D[Buy the next producer<br/>along the build path]
    D --> C
    C --> E[Expansion: new floor or area]
    E --> D
    C --> F[Rebirth: keep a multiplier]
    F --> A
    G[Hands-on action<br/>optional active income] --> C
```

- **Build path:** producers unlock in a visible order (glowing purchase pads). The player always sees the
  next 1 to 3 purchases and their prices. This is the tycoon's main onboarding tool.
- **Active vs. passive:** give players a hands-on action that earns roughly 2–5× passive income per minute so active players move faster while idle players still make steady progress (starting design target; tune with playtests).
- **Offline income:** pay a capped amount for time away (for example up to 2 hours at 50% rate). It gives
  a reason to return without punishing absence. Compute it on the server from saved timestamps.
- **Rebirth:** resets the plot and keeps a multiplier plus cosmetic badges. Prestige formulas: [economy](../../game-design/economy.md#prestige-and-rebirth).
- **Show-off value:** decorations, plot themes and visible upgrades are free social advertising inside the server.

## 3. Engineering

### Plot ownership

- The server assigns plots on join (first free plot) and frees them on leave. Store `plot.Owner` as an
  attribute (UserId) and **check it on every plot interaction**.
- Two spawning approaches:
  1. **Pre-placed, hidden producers** that become visible when bought. This is simple and lets you see the layout in Studio, but more parts exist in every plot at once.
  2. **Clone from ServerStorage on purchase.** Fewer parts, but the build becomes asynchronous. Prefer this for plots with more than about 300 parts.
- Restoring a saved plot = replaying the list of purchased producer ids in order.

### Income without physics lag

Classic droppers spawn physical parts that roll to a collector. With 20 players and 10 droppers each,
that is hundreds of moving parts. Instead:

1. The server computes income from a rate: `income/s = sum(producer rates) × multipliers`.
   It credits the CurrencyLedger on a 1-second tick.
2. The client renders **cosmetic drops** locally from an ObjectPool, timed to match the rate, then destroys them.
   The rewards stay exact, and the visuals are free for other players.
3. If drops must be physical (for example in a "steal the drops" mechanic), pool them on the server, cap them per plot, and set **network ownership** (`BasePart:SetNetworkOwner(nil)` so the server owns physics simulation rather than handing it to whichever player walks closest) ([Physics and debris](../../engineering/performance-mobile.md#physics-and-debris)).

### Data schema (illustrative)

```lua
-- illustrative
export type TycoonSave = {
	version: number,
	cash: number,
	purchased: { string }, -- producer ids in purchase order
	rebirths: number,
	lastOnline: number, -- os.time() at last save, for offline income
	cosmetics: { [string]: boolean },
}
```

### Remotes

| Remote | Payload | Server checks |
|---|---|---|
| `BuyProducer` | producer id | caller owns the plot; the id is next in the build path (or its prerequisites are met); price affordable |
| `CollectIncome` (if manual) | none | Plot owner; rate limited; read the earned amount from the server's running **accumulator** (a server-side total built up over time), never from the client |
| `Rebirth` | none | requirement met, server computes the new multiplier |

### Co-op tycoons

Shared plots need explicit roles (owner and helpers), server-side permission checks on every purchase,
and a rule for who gets the income. Keep the first version single-owner.

## 4. Visual direction

- Each producer tier should look different. Bigger tiers should be **taller**, so progress shows from across the map.
- The purchase pad shows its price in large text and its affordability by color, and juices the moment of purchase
  (build animation, dust, sound, camera nudge). See [game-juice](../../game-feel/README.md).
- Use themes that can expand vertically: factory to skyscraper, food truck to restaurant chain, rocket base to space station.

## 5. Production profile

| Dimension | Rating (opinion) |
|---|---|
| Complexity | low to medium. Plot replay and ownership are the tricky parts |
| Asset load | medium. Many producer models; kit-bash and recolor them |
| Multiplayer | low. Medium for co-op plots or raiding |
| AI automation fit | high. Producers are data |
| Maintenance | new tiers and themed events |

## 6. MVP blueprints

| Scope | Ship | Cut |
|---|---|---|
| 1 day | 1 plot, 8 producers on a build path, income tick, counter | Saves, rebirth, decorations |
| 3 days | Plot assignment for every player, 20 producers, ProfileStore, plot restore, offline income | Rebirth, monetization |
| 7 days | Rebirth, 2 floors, 2x cash pass, auto-collect pass, analytics funnel along the build path | Co-op, decorations shop |
| 14 days | Decorations, a hands-on active job, leaderboards, settings, store page art | Raiding, trading |
| 30 days | 3 themes or expansions, event system, tuned economy from playtest data | Anything not backed by data |

## 7. Monetization

Fair: 2x income pass, auto-collect, extra floor (cosmetic or capacity), decorations, VIP cosmetic
lounge. Avoid: income walls that only a pass removes, purchase prompts on every pad, paid random crates
for restricted players ([monetization](../../publishing/monetization.md)).

## 8. Deliverables

- Modules: CurrencyLedger, ProgressionCurves, ObjectPool (cosmetic drops), DataSchema, RemoteGuard, NumberFormat.
- Checklist additions to the [simulator lists](../simulators/README.md#development-checklist):
  - [ ] Plot ownership checked on every plot interaction
  - [ ] Plot restored from the purchase list after rejoining, including after a schema migration
  - [ ] Income ticks on the server; client drops are cosmetic
  - [ ] 20-player server: **server heartbeat** (frame tick time in the Developer Console) stays steady with every plot fully built
