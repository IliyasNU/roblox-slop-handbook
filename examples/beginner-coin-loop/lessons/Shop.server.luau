--!strict
-- Lessons 3 and 6. Prompt text, eligibility and debit share one server price.

local storage = game:GetService("ReplicatedStorage")

local function applySpeed(character: Model)
	local human = character:WaitForChild("Humanoid", 10)
	if human and human:IsA("Humanoid") then
		human.WalkSpeed = 24
	end
end

local function offer(station: BasePart, flag: string, price: number, title: string)
	storage:SetAttribute(flag .. "Price", price)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Buy once"
	prompt.ObjectText = string.format("%s • %d coins", title, price)
	prompt.MaxActivationDistance = 7
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function(player: Player)
		local character = player.Character
		if not character or player:GetAttribute(flag) then
			return
		end
		local root = character:FindFirstChild("HumanoidRootPart")
		local human = character:FindFirstChildOfClass("Humanoid")
		if not root or not root:IsA("BasePart") or (station.Position - root.Position).Magnitude > 8 then
			return
		end
		if not human or human.Health <= 0 then
			return
		end
		local board = player:FindFirstChild("leaderstats")
		local coins = board and board:FindFirstChild("Coins")
		if not coins or not coins:IsA("IntValue") or coins.Value < price then
			return
		end
		coins.Value -= price
		player:SetAttribute(flag, true)
		if flag == "Speed" then
			player.CharacterAdded:Connect(applySpeed)
			applySpeed(character)
		end
	end)
	prompt.Parent = station
end

local speed = workspace:WaitForChild("SpeedShop")
assert(speed:IsA("BasePart"), "SpeedShop must be a Part")
offer(speed, "Speed", 5, "Speed")
local gate = workspace:FindFirstChild("IslandShop")
if gate and gate:IsA("BasePart") then
	offer(gate, "Island", 8, "Blue coins")
end
