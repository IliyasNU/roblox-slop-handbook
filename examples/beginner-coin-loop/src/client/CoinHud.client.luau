--!strict
--[=[
	CoinHud (Beginner Coin Loop example)
	Client LocalScript: displays the local player's server-owned leaderstats.Coins value.
	Status: EXPERIMENTAL (static review only; not yet run in Studio or Luau CI).
]=]

local Players = game:GetService("Players")

local localPlayer = Players.LocalPlayer
if not localPlayer then
	return
end
local playerGui = localPlayer:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CoinHud"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local badge = Instance.new("TextLabel")
badge.Name = "CoinsLabel"
badge.AnchorPoint = Vector2.new(0.5, 0)
badge.Position = UDim2.new(0.5, 0, 0, 16)
badge.Size = UDim2.fromOffset(180, 44)
badge.BackgroundColor3 = Color3.fromRGB(20, 24, 33)
badge.BackgroundTransparency = 0.15
badge.TextColor3 = Color3.fromRGB(245, 247, 250)
badge.Font = Enum.Font.BuilderSansBold
badge.TextSize = 20
badge.Text = "Coins: 0"
badge.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = badge

local leaderstats = localPlayer:WaitForChild("leaderstats")
local coinsObject = leaderstats:WaitForChild("Coins")
if not coinsObject:IsA("IntValue") then
	warn("BeginnerCoinLoop: leaderstats.Coins must be an IntValue.")
	return
end

local coinsValue = coinsObject :: IntValue

local function updateLabel(newAmount: number)
	badge.Text = string.format("Coins: %d", newAmount)
end

updateLabel(coinsValue.Value)
coinsValue.Changed:Connect(updateLabel)
