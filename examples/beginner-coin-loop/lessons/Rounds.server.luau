--!strict
-- Lesson 4. Freeze scores for the result screen. Late arrivals start at zero.
local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local starts: { [Player]: number } = {}

local function pickups(player: Player): number
	return tonumber(player:GetAttribute("Pickups")) or 0
end
Players.PlayerRemoving:Connect(function(player: Player)
	starts[player] = nil
end)

local function scores()
	local high = 0
	for _, player in Players:GetPlayers() do
		local points = pickups(player) - (starts[player] or 0)
		player:SetAttribute("Score", points)
		high = math.max(high, points)
	end
	storage:SetAttribute("High", high)
end

while true do
	for _, player in Players:GetPlayers() do
		starts[player] = pickups(player)
	end
	local finish = time() + 30
	while time() < finish do
		scores()
		storage:SetAttribute("Seconds", math.ceil(finish - time()))
		task.wait(0.2)
	end
	scores()
	storage:SetAttribute("Seconds", 0)
	for _, player in Players:GetPlayers() do
		player:SetAttribute("LastRound", player:GetAttribute("Score"))
		player:SetAttribute("RoundNumber", (tonumber(player:GetAttribute("RoundNumber")) or 0) + 1)
	end
	task.wait(5)
end
