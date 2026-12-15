--!strict
-- Added at lesson 3. CoinHud still owns the balance.
local player = game:GetService("Players").LocalPlayer
assert(player, "Status runs on the client")
local storage = game:GetService("ReplicatedStorage")
local hud = player:WaitForChild("PlayerGui"):WaitForChild("CoinHud")
local label = Instance.new("TextLabel")
label.Name = "NextStep"
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0, 64)
label.Size = UDim2.new(0.95, 0, 0, 54)
local size = Instance.new("UISizeConstraint")
size.MaxSize = Vector2.new(410, 54)
size.Parent = label
label.BackgroundColor3 = Color3.fromRGB(20, 24, 33)
label.BackgroundTransparency = 0.15
label.TextColor3 = Color3.fromRGB(167, 255, 214)
label.TextScaled = true
label.Font = Enum.Font.BuilderSansBold
Instance.new("UICorner").Parent = label
label.Parent = hud

local function redraw()
	local hint = if player:GetAttribute("Speed")
		then "Speed ✓"
		else "Pink • Speed " .. tostring(storage:GetAttribute("SpeedPrice") or "…")
	local islandPrice = storage:GetAttribute("IslandPrice")
	if islandPrice then
		hint ..= if player:GetAttribute("Island")
			then "    Blue coins ×2 ✓"
			else "    Blue • Unlock " .. tostring(islandPrice)
	end
	local seconds = storage:GetAttribute("Seconds")
	if type(seconds) == "number" then
		local phase = if seconds > 0 then tostring(seconds) .. "s" else "Results"
		hint ..= string.format(
			"\n%s    You %d    Top %d",
			phase,
			tonumber(player:GetAttribute("Score")) or 0,
			tonumber(storage:GetAttribute("High")) or 0
		)
		local best = player:GetAttribute("Best")
		if best then
			hint ..= "    Best " .. tostring(best)
		end
	end
	label.Text = hint
end
for _, key in { "Speed", "Island", "Best", "Score" } do
	player:GetAttributeChangedSignal(key):Connect(redraw)
end
for _, key in { "Seconds", "High", "SpeedPrice", "IslandPrice" } do
	storage:GetAttributeChangedSignal(key):Connect(redraw)
end
redraw()
