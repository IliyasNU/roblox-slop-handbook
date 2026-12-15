--!strict
-- Lesson 7. One anonymous Output summary per visit. No external analytics.
local Players = game:GetService("Players")
local visits: { [Player]: { [string]: number } } = {}
local function join(player: Player)
	if visits[player] then
		return
	end
	local visit: { [string]: number } = { start = time() }
	visits[player] = visit
	local function watch(key: string)
		local function record()
			if visit[key] == nil and player:GetAttribute(key) then
				visit[key] = time() - visit.start
			end
		end
		player:GetAttributeChangedSignal(key):Connect(record)
		record()
	end
	watch("Pickups")
	watch("Speed")
	watch("Island")
end
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	join(player)
end
Players.PlayerRemoving:Connect(function(player: Player)
	local visit = visits[player]
	visits[player] = nil
	if not visit then
		return
	end
	local function seconds(key: string): string
		return if visit[key] then string.format("%.1f", visit[key]) else "missing"
	end
	print(
		string.format(
			"CoinRush seconds | visit=%.1f pickup=%s speed=%s island=%s",
			time() - visit.start,
			seconds("Pickups"),
			seconds("Speed"),
			seconds("Island")
		)
	)
end)
