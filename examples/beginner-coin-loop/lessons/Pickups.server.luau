--!strict
-- Lesson 2 replaces CoinService. One cooldown per coin and one wallet per player.
local Players = game:GetService("Players")

local function join(player: Player)
	if player:FindFirstChild("leaderstats") then
		return
	end
	local board = Instance.new("Folder")
	board.Name = "leaderstats"
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Parent = board
	board.Parent = player
end
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	join(player)
end

local function connectCoin(coin: BasePart, bonus: boolean)
	local available = true
	coin.Touched:Connect(function(hit: BasePart)
		local character = hit.Parent
		if not available or not character or not character:IsA("Model") then
			return
		end
		local player = Players:GetPlayerFromCharacter(character)
		local root = character:FindFirstChild("HumanoidRootPart")
		local human = character:FindFirstChildOfClass("Humanoid")
		if not player or not root or not root:IsA("BasePart") or not human or human.Health <= 0 then
			return
		end
		if (root.Position - coin.Position).Magnitude > 7 then
			return
		end
		-- The blue island appears in lesson 6.
		if bonus and not player:GetAttribute("Island") then
			return
		end
		local board = player:FindFirstChild("leaderstats")
		local coins = board and board:FindFirstChild("Coins")
		if not coins or not coins:IsA("IntValue") then
			return
		end
		available = false
		coin.Transparency = 1
		coins.Value += if bonus then 2 else 1
		-- Count pickups independently of spending or the size of the reward.
		player:SetAttribute("Pickups", (tonumber(player:GetAttribute("Pickups")) or 0) + 1)
		task.wait(3)
		coin.Transparency = 0
		available = true
	end)
end

for _, part in workspace:GetChildren() do
	if part:IsA("BasePart") and (part.Name:match("^Coin%d*$") or part.Name:match("^BlueCoin%d+$")) then
		connectCoin(part, part.Name:match("^BlueCoin%d+$") ~= nil)
	end
end
