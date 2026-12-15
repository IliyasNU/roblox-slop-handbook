--!strict
-- Lesson 5. Enable only in a separate private test experience.
-- Monotonic personal record only. Never merge a spendable wallet using max.
local Players = game:GetService("Players")
local ENABLE_TEST_STORE = false
local store: GlobalDataStore? = nil
if ENABLE_TEST_STORE and game.GameId ~= 0 then
	store = game:GetService("DataStoreService"):GetDataStore("CoinRushPracticeBest_v1")
end

local function join(player: Player)
	if player:GetAttribute("Best") ~= nil then
		return
	end
	player:SetAttribute("Best", 0)
	local key = "best_" .. tostring(player.UserId)
	local loaded = false
	local saved = 0

	local function update()
		local best =
			math.max(tonumber(player:GetAttribute("LastRound")) or 0, tonumber(player:GetAttribute("Best")) or 0)
		player:SetAttribute("Best", best)
		local db = store
		if not db or not loaded or best <= saved then
			return
		end
		local ok, result = pcall(function()
			return db:UpdateAsync(key, function(old: any)
				if old ~= nil and type(old) ~= "number" then
					return nil
				end
				return math.max(old or 0, best)
			end)
		end)
		if ok and type(result) == "number" then
			saved = math.max(saved, result)
			player:SetAttribute("Best", math.max(saved, tonumber(player:GetAttribute("Best")) or 0))
			print("Saved best", saved)
		else
			warn("Best score save failed. Still local.")
		end
	end

	-- The round clock changes every round, even for consecutive equal scores.
	player:GetAttributeChangedSignal("RoundNumber"):Connect(update)
	local db = store
	if not db then
		print("Best score is session only.")
		return
	end
	local ok, previous = pcall(function()
		return db:GetAsync(key)
	end)
	if not ok or (previous ~= nil and type(previous) ~= "number") then
		warn("Best score unavailable. Writes disabled for this session.")
		return
	end
	saved = previous or 0
	loaded = true
	player:SetAttribute("Best", math.max(saved, tonumber(player:GetAttribute("Best")) or 0))
	update()
end
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	task.spawn(join, player)
end
