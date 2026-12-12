---
title: Data persistence and purchases
status: RESEARCHED
updated: 2026-12-13
sources: [rbx-docs-datastore-limits, gh-profilestore, rbx-docs-feature-guidance, rbx-docs-monetization-2026, rbx-docs-policyservice]
---

# Data persistence and purchases

Lost progress kills games. Duplicated items kill economies. Both come from the same mistakes: no session
locking, non-atomic updates, and purchase grants that are not idempotent.

## Platform limits (checked 2026-12-12)

| Limit | Value | Source |
|---|---|---|
| Data store name, key, scope length | 50 characters each | [S:rbx-docs-datastore-limits] |
| Value size | 4,194,304 characters per key | [S:rbx-docs-datastore-limits] |
| Per-key throughput | read 25 MB/min, write 4 MB/min | [S:rbx-docs-datastore-limits] |
| Storage | 500 MB + 1 MB per lifetime user (compressed latest versions; do not pre-compress) | [S:rbx-docs-datastore-limits] |
| Experience request limits (per minute, shared with Open Cloud) | read 300 + 40×CCU; write 300 + 20×CCU; list 300 + 2×CCU; remove 300 + 40×CCU. `UpdateAsync` uses both read and write budgets | [S:rbx-docs-datastore-limits] |

Check `DataStoreService:GetRequestBudgetForRequestType` before bursts of non-essential writes.

## Recommended stack: ProfileStore

[ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) (Apache-2.0) gives **session locking** (one
server owns a player's data at a time), auto-saves, and a final save when the session ends [S:gh-profilestore].
Its standard usage, in outline:

```lua
-- illustrative: adapted in our own words from ProfileStore's documented basic usage
local Players = game:GetService("Players")
local ProfileStore = require(script.Parent.Vendor.ProfileStore)
local DataSchema = require(game.ReplicatedStorage.Shared.Vendor.DataSchema)

local schema = DataSchema.new({ version = 2, defaults = { coins = 0, upgrades = {}, purchaseIds = {} } })
local store = ProfileStore.New("PlayerData_v1", schema:Defaults())
local profiles: { [Player]: any } = {}

local function onPlayerAdded(player: Player)
	local profile = store:StartSessionAsync("User_" .. player.UserId, {
		Cancel = function()
			return player.Parent ~= Players -- stop waiting if the player left
		end,
	})
	if profile == nil then
		player:Kick("Could not load your data. Please rejoin.")
		return
	end
	profile:AddUserId(player.UserId) -- GDPR and right-to-be-forgotten support
	profile.Data = schema:Migrate(profile.Data) -- versioned upgrades and filled defaults
	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick("Your session ended. Please rejoin.")
	end)
	if player.Parent == Players then
		profiles[player] = profile
	else
		profile:EndSession()
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end
Players.PlayerRemoving:Connect(function(player)
	local profile = profiles[player]
	if profile then
		profile:EndSession()
	end
end)
```

Notes:

- **Key format:** `"User_" .. UserId`. A fixed prefix plus the numeric id matches the pattern Roblox's automated
  right-to-be-forgotten deletion needs (beta, and you register the template in Creator Hub). With raw
  `SetAsync`/`UpdateAsync`, also pass the user id list so the association is kept [S:rbx-docs-feature-guidance].
- **Never store derived values** (total multiplier, income per second). Store the inputs and recompute them.
- **Version the schema** and migrate on load ([DataSchema](../modules/DataSchema/DataSchema.luau)). Keep old
  migrations forever, because an old player can return after a year.
- **Store names include a version** (`PlayerData_v1`) only for hard resets. Prefer migrations.

## Without ProfileStore

If you write your own layer, these are the non-negotiables:

1. `UpdateAsync` for read-modify-write, never `GetAsync` then `SetAsync`.
2. A session lock (an owner job id and timestamp in the saved value, checked in `UpdateAsync`), so that two
   servers never both own the data.
3. Retries with exponential backoff and a budget check.
4. Autosave every 1 to 5 minutes, a save on `PlayerRemoving`, and saves in `game:BindToClose` that finish
   within the shutdown window.
5. Tests that kill the server mid-session ([testing](testing.md#save-and-load)).

## Purchases and receipts

`MarketplaceService.ProcessReceipt` must be **idempotent**. Roblox retries a receipt until your callback returns
`PurchaseGranted`, and returns `NotProcessedYet` otherwise, retrying when the player next joins
[S:rbx-docs-monetization-2026]. The safe pattern stores each processed `PurchaseId` in the player's saved data
and confirms only after that data has been saved [S:gh-profilestore]:

1. Find the player and their loaded profile. If either is missing, return `NotProcessedYet`.
2. If `receipt.PurchaseId` is already in `profile.Data.purchaseIds`, the grant happened before. Return `PurchaseGranted` only
   once it is also present in the **saved** copy of the data.
3. Otherwise grant the product, append the `PurchaseId` (keep the last 50 or so), request a save, and return
   `NotProcessedYet` until the saved copy contains the id. Roblox calls again, and step 2 confirms.

Grant logic lives on the server, keyed by product id in a table. Never grant from a client event such as
`PromptProductPurchaseFinished`. Before shipping, run the Studio MCP's `rbx-process-receipt-misuse` skill if your
Studio offers it ([ai-workflows](../ai-workflows/README.md#roblox-authored-skills)).

Passes: check ownership on join with `UserOwnsGamePassAsync` (in `pcall`) and on `PromptGamePassPurchaseFinished`,
and cache the result for the session.

## Leaderboards and other stores

- Platform leaderboards (Friends and Global tabs in the player list) read one registered `OrderedDataStore`.
  Write one integer per player keyed by `tostring(UserId)` (or a prefix plus the id), and keep a `leaderstats`
  value for the in-server tab [S:rbx-docs-feature-guidance].
- For custom friend boards, `GetFriendsWhoPlayedAsync` plus `BatchGetAsync` (up to 100 keys) saves reads [S:rbx-docs-feature-guidance].
- `MemoryStoreService` (sorted maps, queues, hash maps) is for short-lived shared state such as matchmaking or
  live event counters, never permanent data.

## Policy-sensitive data

Store per-player policy flags only for the session. Re-read `PolicyService` each session
([monetization](../monetization/README.md#rules-that-are-not-optional)) [S:rbx-docs-policyservice].
