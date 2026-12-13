--!strict
--[=[
	CoinService (Beginner Coin Loop example)
	Server script: creates leaderstats.Coins for each player and awards coins when
	a player touches Workspace.Coin.
	Status: EXPERIMENTAL (static review only; not yet run in Studio or Luau CI).
]=]

local Players = game:GetService("Players")

local COIN_REWARD = 1
local RESPAWN_SECONDS = 3

local function setupLeaderstats(player: Player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = 0
	coins.Parent = leaderstats
end

Players.PlayerAdded:Connect(setupLeaderstats)
for _, existingPlayer in ipairs(Players:GetPlayers()) do
	setupLeaderstats(existingPlayer)
end

local coinObject = workspace:WaitForChild("Coin")
if not coinObject:IsA("BasePart") then
	warn("BeginnerCoinLoop: Workspace.Coin must be a BasePart.")
	return
end

local coin = coinObject :: BasePart
local isAvailable = true

coin.Touched:Connect(function(hit: BasePart)
	if not isAvailable then
		return
	end

	local character = hit.Parent
	if not character or not character:IsA("Model") then
		return
	end

	local player = Players:GetPlayerFromCharacter(character :: Model)
	if not player then
		return
	end

	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return
	end

	local coinsValue = leaderstats:FindFirstChild("Coins")
	if not coinsValue or not coinsValue:IsA("IntValue") then
		return
	end

	local coins = coinsValue :: IntValue
	isAvailable = false
	coins.Value += COIN_REWARD

	coin.Transparency = 1
	coin.CanTouch = false
	task.wait(RESPAWN_SECONDS)
	coin.Transparency = 0
	coin.CanTouch = true
	isAvailable = true
end)
