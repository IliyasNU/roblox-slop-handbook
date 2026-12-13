--!strict
--[[
	Cooldowns: per-key cooldown timers (abilities, tools, interactions).

	PURPOSE    One authoritative place on the server that answers "may this player do X now?".
	           Mirror it on the client only for UI.
	API
		Cooldowns.new(clock: (() -> number)?): Cooldowns   -- default clock: os.clock
		cooldowns:Ready(key: any): boolean
		cooldowns:Remaining(key: any): number               -- seconds, 0 when ready
		cooldowns:Trigger(key: any, duration: number): boolean
		                                                    -- starts the cooldown if ready; false if not ready
		cooldowns:Reset(key: any)
		cooldowns:ForgetPrefix(prefix: string)              -- drop string keys starting with prefix
		cooldowns:Clear()
	USAGE
		local cooldowns = Cooldowns.new()
		local key = player.UserId .. ":dash"
		if cooldowns:Trigger(key, 2.5) then
			performDash(player)
		end
		Players.PlayerRemoving:Connect(function(p) cooldowns:ForgetPrefix(p.UserId .. ":") end)
	BEHAVIOR   Trigger is atomic: it checks and starts the cooldown in one call, so two requests in the
	           same frame cannot both pass.
	ERRORS     Duration must be a finite number >= 0 (raises otherwise).
	LIMITS     Uses the server clock you pass in. Never trust client timestamps.
	GENRES     fighting, shooters, RPG abilities, tools in simulators, interaction spam protection
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local Cooldowns = {}
Cooldowns.__index = Cooldowns

type Fields = {
	_clock: () -> number,
	_readyAt: { [any]: number },
}
export type Cooldowns = typeof(setmetatable({} :: Fields, Cooldowns))

function Cooldowns.new(clock: (() -> number)?): Cooldowns
	local fields: Fields = { _clock = clock or os.clock, _readyAt = {} }
	return setmetatable(fields, Cooldowns)
end

function Cooldowns.Remaining(self: Cooldowns, key: any): number
	local readyAt = self._readyAt[key]
	if readyAt == nil then
		return 0
	end
	local remaining = readyAt - self._clock()
	if remaining <= 0 then
		self._readyAt[key] = nil
		return 0
	end
	return remaining
end

function Cooldowns.Ready(self: Cooldowns, key: any): boolean
	return self:Remaining(key) == 0
end

function Cooldowns.Trigger(self: Cooldowns, key: any, duration: number): boolean
	assert(
		type(duration) == "number" and duration == duration and duration >= 0 and duration ~= math.huge,
		"duration must be a finite number >= 0"
	)
	if not self:Ready(key) then
		return false
	end
	if duration > 0 then
		self._readyAt[key] = self._clock() + duration
	end
	return true
end

function Cooldowns.Reset(self: Cooldowns, key: any)
	self._readyAt[key] = nil
end

function Cooldowns.ForgetPrefix(self: Cooldowns, prefix: string)
	for key in table.clone(self._readyAt) do
		if type(key) == "string" and string.sub(key, 1, #prefix) == prefix then
			self._readyAt[key] = nil
		end
	end
end

function Cooldowns.Clear(self: Cooldowns)
	table.clear(self._readyAt)
end

return Cooldowns
