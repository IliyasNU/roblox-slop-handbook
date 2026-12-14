---
title: Data persistence and purchases
status: RESEARCHED
updated: 2026-12-13
sources: [rbx-docs-datastore-limits, gh-profilestore, rbx-docs-feature-guidance, rbx-docs-monetization-2026, rbx-docs-policyservice, rbx-receipts, profile-api]
---

# Data persistence and purchases

Nothing makes players quit faster than losing their save—and nothing breaks a game's economy faster than an item duplication bug. Both problems usually come from three mistakes:

- **No session locking:** a player leaves Server A and joins Server B before Server A finishes saving, so Server B loads stale data or both servers overwrite each other.
- **Non-atomic updates:** reading a value with `GetAsync`, changing it, and calling `SetAsync` can silently wipe out changes written in between.
- **Non-idempotent purchases:** Roblox can deliver the same Developer Product receipt more than once. If your handler grants the reward every time it sees the receipt instead of remembering processed receipt IDs, players get duplicate items or Robux-bought currency.

If you are still building your first prototype in Studio, you can skip data saving until your core loop is fun. Add persistence as soon as players have progress worth keeping between sessions.

## Platform limits (checked 2026-12-12)

Before designing your save format, know the hard DataStore limits so your saves never fail silently at scale:

| Limit | Value | Source |
|---|---|---|
| Data store name, key, and scope length | 50 characters each | [S:rbx-docs-datastore-limits] |
| Value size per key | 4,194,304 characters (~4 MB) | [S:rbx-docs-datastore-limits] |
| Per-key throughput | Read 25 MB/min, write 4 MB/min | [S:rbx-docs-datastore-limits] |
| Total storage | 500 MB + 1 MB per lifetime user (Roblox compresses latest versions automatically; do not pre-compress) | [S:rbx-docs-datastore-limits] |
| Experience request budgets (per minute, shared with Open Cloud) | Read `300 + 40 × CCU`; write `300 + 20 × CCU`; list `300 + 2 × CCU`; remove `300 + 40 × CCU`. `UpdateAsync` uses both read and write budgets | [S:rbx-docs-datastore-limits] |

Check `DataStoreService:GetRequestBudgetForRequestType` before running bursts of non-essential background writes.

## Recommended stack: ProfileStore + DataSchema

Writing your own session-locking layer is tricky to get right under server crashes and teleport hops. Most Roblox games use [ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) (Apache-2.0), which handles **session locking** (only one server owns a player's save at a time), periodic autosaves, and clean shutdown saves [S:gh-profilestore].

Pair it with [`modules/DataSchema/DataSchema.luau`](../../modules/DataSchema/DataSchema.luau) so you can safely evolve your save table when you add new fields or rename old ones.

Put your save controller in **ServerScriptService** (clients never touch DataStores directly):

```luau
-- illustrative: adapted from ProfileStore's documented basic usage + DataSchema migrations
local Players = game:GetService("Players")
local ProfileStore = require(script.Parent.Vendor.ProfileStore)
local DataSchema = require(game.ReplicatedStorage.Shared.Vendor.DataSchema)

-- Version 2 renames an old "gold" field to "coins" while keeping old saves working.
local schema = DataSchema.new({
	version = 2,
	defaults = { coins = 0, upgrades = {}, purchaseIds = {} },
	migrations = {
		[2] = function(old)
			if old.coins == nil then
				old.coins = old.gold
			end
			old.gold = nil
			return old
		end,
	},
})

local store = ProfileStore.New("PlayerData_v1", schema:Defaults())
local profiles: { [Player]: any } = {}

local function onPlayerAdded(player: Player)
	local profile = store:StartSessionAsync("User_" .. player.UserId, {
		Cancel = function()
			-- Stop retrying if the player already disconnected while loading.
			return player.Parent ~= Players
		end,
	})
	if profile == nil then
		player:Kick("Could not load your data. Please rejoin.")
		return
	end

	-- Tag the key with the player's UserId so Roblox GDPR deletion tools can find it.
	profile:AddUserId(player.UserId)

	-- Run schema migrations and validate basic shape before trusting the loaded table.
	local ok, candidate, info = pcall(function()
		return schema:Migrate(profile.Data)
	end)
	if
		not ok
		or info.newerThanSchema
		or type(candidate.coins) ~= "number"
		or candidate.coins < 0
		or candidate.coins > 1e15
		or candidate.coins % 1 ~= 0
		or type(candidate.upgrades) ~= "table"
		or type(candidate.purchaseIds) ~= "table"
	then
		profile:EndSession()
		player:Kick("Your save needs a newer server. Please rejoin.")
		return
	end

	profile.Data = candidate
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

### Practical rules for save data

- **Use `"User_" .. player.UserId` as the key.** A fixed prefix plus numeric ID matches Roblox's automated right-to-be-forgotten deletion template in Creator Hub. If you use raw `SetAsync` or `UpdateAsync`, pass the user ID list as well [S:rbx-docs-feature-guidance].
- **Store inputs, not derived totals.** Save the player's upgrade levels and equipped items, then recompute total multiplier or income-per-second on load. That way a balance patch updates everyone cleanly.
- **Keep old migrations forever.** A player can return a year later with a version-1 save. Use a new store name (`PlayerData_v2`) only when you intentionally want a hard reset.
- **Reject saves from newer server versions.** During a rolling update, a player can briefly hop from a new server back to an older server. Kicking them to rejoin (`info.newerThanSchema`) prevents an old server from overwriting new data fields.

## If you write your own DataStore layer

Skip writing a custom layer unless you have a strong reason. If you do build one, treat these five requirements as mandatory:

1. Use `UpdateAsync` for read-modify-write—never `GetAsync` followed by `SetAsync`.
2. Store a session lock (server JobId + timestamp) inside the value and verify it inside `UpdateAsync`.
3. Retry failed calls with exponential backoff and check request budgets first.
4. Save on a 1–5 minute autosave timer, on `PlayerRemoving`, and inside `game:BindToClose` within the shutdown time budget.
5. Test server shutdowns and rejoin races before shipping ([Testing](testing.md#save-and-load)).

## Purchases and receipts

Developer Products (repeatable Robux purchases like coin packs or revives) must be handled by **one** server-side `MarketplaceService.ProcessReceipt` callback that returns an `Enum.ProductPurchaseDecision` [S:rbx-receipts]. Never grant a product from a client event such as `PromptProductPurchaseFinished`.

Assume Roblox **will** deliver the same receipt ID more than once, and in any order. Here is the safe flow:

1. **Check the player and product first.** Confirm the player has an active loaded profile and that the `ProductId` exists in your server product table. If either is missing, return `Enum.ProductPurchaseDecision.NotProcessedYet` and log it so Roblox retries later.
2. **Check durable purchase history.** Look up `receiptInfo.PurchaseId` inside `profile.LastSavedData` [S:profile-api]—the snapshot that has *already* been written to DataStore. If the ID is already saved there, the player already received and saved the reward, so return `PurchaseGranted`.
3. **Stage the reward once.** If the ID is already in memory (not yet saved), skip re-granting and wait for the save to confirm. For a brand-new ID, serialize updates on that player's profile, verify inventory capacity if relevant, and write both the reward and the `PurchaseId` into `profile.Data` together before yielding.
4. **Confirm persistence before returning `PurchaseGranted`.** Trigger a save and wait (with a reasonable timeout) until `PurchaseId` appears in `profile.LastSavedData`. If the session ends, the save fails, or confirmation times out, return `NotProcessedYet`.

> **Important limitation:** [`CurrencyLedger:ApplyOnce`](../../modules/CurrencyLedger/CurrencyLedger.luau) only keeps a bounded in-memory window of recent operation IDs. A server crash or eviction can forget older IDs, so never use `CurrencyLedger` as your durable receipt log. The receipt outline above has not been tested against live Robux transactions—test rejoin, failure, and duplicate-receipt delivery in a private test place before enabling paid products.

If you use Roblox Studio's built-in MCP server, run `rbx-process-receipt-misuse` before shipping ([AI workflows](ai-workflows.md#roblox-authored-skills)).

**Game Passes** are simpler because a player buys them once: check `MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)` inside `pcall` on join, listen to `PromptGamePassPurchaseFinished` for mid-session buys, and cache ownership for that session.

## Leaderboards and temporary shared state

- **Global and Friends leaderboards:** register one `OrderedDataStore` for platform leaderboards, write one integer per player keyed by `tostring(player.UserId)` (or a prefix + ID), and keep a `leaderstats` value for the in-server player list [S:rbx-docs-feature-guidance].
- **Custom friend boards:** pair `GetFriendsWhoPlayedAsync` with `BatchGetAsync` (up to 100 keys per call) to save read budget [S:rbx-docs-feature-guidance].
- **Temporary shared state:** use `MemoryStoreService` (sorted maps, queues, hash maps) for short-lived cross-server data like matchmaking queues or live event counters—never for permanent player progress.

## Policy-sensitive data

Do not permanently cache per-player policy flags (such as paid random item restrictions) in a DataStore. Re-read `PolicyService:GetPolicyInfoForPlayerAsync(player)` each session so regional or account changes take effect right away ([Monetization](../publishing/monetization.md#rules-that-are-not-optional)) [S:rbx-docs-policyservice] [S:rbx-receipts] [S:profile-api].
