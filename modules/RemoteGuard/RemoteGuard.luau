--!strict
--[[
	RemoteGuard: declarative validation and rate limiting for RemoteEvent handlers (server).

	PURPOSE    Every remote handler needs the same checks: argument count, types, NaN and infinity,
	           ranges, lengths, enums and a per-player rate limit. RemoteGuard makes them one declaration,
	           so the handler only runs with clean arguments.
	API
		RemoteGuard.t.number({ min: number?, max: number?, integer: boolean? }?)
		RemoteGuard.t.string({ minLength: number?, maxLength: number?, pattern: string? }?)  -- default maxLength 200
		RemoteGuard.t.boolean()
		RemoteGuard.t.enum(values: { string })
		RemoteGuard.t.optional(validator)
		RemoteGuard.t.instanceOf(className: string, ancestor: Instance?)
		RemoteGuard.t.vector3({ maxMagnitude: number? }?)
		RemoteGuard.validate(validators: { Validator }, ...: any): (boolean, string?)   -- pure, testable
		RemoteGuard.connect(remote: RemoteEvent, spec: Spec, handler: (player: Player, ...any) -> ()): Connection
	SPEC
		{
			args = { validators... },
			rate = { capacity = 8, refillPerSecond = 4 }?,
			onReject = function(player, reason) end?,
			clock = os.clock?,                -- injectable clock for tests
			playerRemoving = Players.PlayerRemoving?,  -- injectable leave signal for tests
		}
	USAGE (server)
		RemoteGuard.connect(Remotes.PurchaseUpgrade, {
			args = { RemoteGuard.t.enum(UPGRADE_IDS) },
			rate = { capacity = 5, refillPerSecond = 2 },
		}, function(player, upgradeId)
			economy:purchaseUpgrade(player, upgradeId)  -- still checks price and ownership itself
		end)
	BEHAVIOR   Rejects calls with more arguments than declared. Rejected calls never reach the handler;
	           onReject (if given) receives the player and the reason for logging. Rate buckets are keyed
	           by player.UserId per connected remote, cleared on Players.PlayerRemoving, and cleared when
	           the returned connection is disconnected.
	ERRORS     Invalid validator options, a spec without args, or an invalid rate spec raise at setup time.
	LIMITS     Validates shape and range, not game rules (ownership, price, distance). Keep those checks
	           in the handler. Prefer primitive arguments; tables from clients are not supported here.
	GENRES     every networked game
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local RemoteGuard = {}

export type Validator = (value: any) -> (boolean, string?)
export type RateSpec = {
	capacity: number,
	refillPerSecond: number,
}
export type Connection = {
	Connected: boolean,
	Disconnect: (self: Connection) -> (),
}
export type Spec = {
	args: { Validator },
	rate: RateSpec?,
	onReject: ((player: any, reason: string) -> ())?,
	clock: (() -> number)?,
	playerRemoving: any?,
}

local function isFinite(value: any): boolean
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function playerKey(player: any): any
	if typeof(player) == "Instance" or type(player) == "table" then
		local userId = player.UserId
		if userId ~= nil then
			return userId
		end
	end
	return player
end

local function getPlayerRemovingSignal(spec: Spec): any
	if spec.playerRemoving ~= nil then
		return spec.playerRemoving
	end
	local gameRef: any = game -- Roblox global; nil outside Roblox
	if gameRef ~= nil then
		local ok, players = pcall(function()
			return gameRef:GetService("Players")
		end)
		if ok and players ~= nil then
			return players.PlayerRemoving
		end
	end
	return nil
end

local t = {}

function t.number(options: { min: number?, max: number?, integer: boolean? }?): Validator
	local opts: { min: number?, max: number?, integer: boolean? } = options or {}
	if opts.min ~= nil then
		assert(isFinite(opts.min), "t.number min must be finite")
	end
	if opts.max ~= nil then
		assert(isFinite(opts.max), "t.number max must be finite")
	end
	if opts.min ~= nil and opts.max ~= nil then
		assert(opts.min <= opts.max, "t.number min cannot exceed max")
	end
	return function(value: any): (boolean, string?)
		if type(value) ~= "number" then
			return false, "expected number"
		end
		if not isFinite(value) then
			return false, "number must be finite (no NaN or infinity)"
		end
		if opts.integer and value ~= math.floor(value) then
			return false, "expected integer"
		end
		if opts.min ~= nil and value < opts.min then
			return false, "number below minimum"
		end
		if opts.max ~= nil and value > opts.max then
			return false, "number above maximum"
		end
		return true, nil
	end
end

function t.string(options: { minLength: number?, maxLength: number?, pattern: string? }?): Validator
	local opts: { minLength: number?, maxLength: number?, pattern: string? } = options or {}
	local maxLength = if opts.maxLength == nil then 200 else opts.maxLength
	assert(
		isFinite(maxLength) and maxLength >= 0 and maxLength % 1 == 0,
		"t.string maxLength must be a non-negative integer"
	)
	if opts.minLength ~= nil then
		assert(
			isFinite(opts.minLength) and opts.minLength >= 0 and opts.minLength % 1 == 0,
			"t.string minLength must be a non-negative integer"
		)
		assert(opts.minLength <= maxLength, "t.string minLength cannot exceed maxLength")
	end
	return function(value: any): (boolean, string?)
		if type(value) ~= "string" then
			return false, "expected string"
		end
		if #value > maxLength then
			return false, "string too long"
		end
		if opts.minLength ~= nil and #value < opts.minLength then
			return false, "string too short"
		end
		if opts.pattern ~= nil and string.match(value, opts.pattern) == nil then
			return false, "string has an invalid format"
		end
		return true, nil
	end
end

function t.boolean(): Validator
	return function(value: any): (boolean, string?)
		if type(value) ~= "boolean" then
			return false, "expected boolean"
		end
		return true, nil
	end
end

function t.enum(values: { string }): Validator
	assert(type(values) == "table" and #values > 0, "enum needs at least one value")
	local allowed: { [string]: boolean } = {}
	for _, item in values do
		assert(type(item) == "string", "enum values must be strings")
		allowed[item] = true
	end
	return function(value: any): (boolean, string?)
		if type(value) ~= "string" or not allowed[value] then
			return false, "value not allowed"
		end
		return true, nil
	end
end

function t.optional(validator: Validator): Validator
	assert(type(validator) == "function", "t.optional needs a validator function")
	return function(value: any): (boolean, string?)
		if value == nil then
			return true, nil
		end
		return validator(value)
	end
end

function t.instanceOf(className: string, ancestor: any?): Validator
	assert(type(className) == "string" and #className > 0, "t.instanceOf needs a non-empty className")
	return function(value: any): (boolean, string?)
		if typeof(value) ~= "Instance" then
			return false, "expected Instance"
		end
		if not value:IsA(className) then
			return false, "expected " .. className
		end
		if ancestor ~= nil and not value:IsDescendantOf(ancestor) then
			return false, "instance outside the allowed container"
		end
		return true, nil
	end
end

function t.vector3(options: { maxMagnitude: number? }?): Validator
	local opts: { maxMagnitude: number? } = options or {}
	if opts.maxMagnitude ~= nil then
		assert(isFinite(opts.maxMagnitude) and opts.maxMagnitude >= 0, "t.vector3 maxMagnitude must be finite and >= 0")
	end
	return function(value: any): (boolean, string?)
		if typeof(value) ~= "Vector3" then
			return false, "expected Vector3"
		end
		if not (isFinite(value.X) and isFinite(value.Y) and isFinite(value.Z)) then
			return false, "vector components must be finite"
		end
		-- Finite float32 components near 3e38 can still square to an infinite Magnitude (and NaN Unit).
		local magnitude = value.Magnitude
		if not isFinite(magnitude) then
			return false, "vector magnitude must be finite"
		end
		if opts.maxMagnitude ~= nil and magnitude > opts.maxMagnitude then
			return false, "vector too long"
		end
		return true, nil
	end
end

RemoteGuard.t = t

function RemoteGuard.validate(validators: { Validator }, ...: any): (boolean, string?)
	local count = select("#", ...)
	if count > #validators then
		return false, "too many arguments"
	end
	local args = table.pack(...)
	for index, validator in validators do
		local ok, reason = validator(args[index])
		if not ok then
			return false, "argument " .. index .. ": " .. (reason or "invalid")
		end
	end
	return true, nil
end

function RemoteGuard.connect(remote: any, spec: Spec, handler: (player: any, ...any) -> ()): Connection
	assert(remote ~= nil and remote.OnServerEvent ~= nil, "RemoteGuard.connect needs a RemoteEvent")
	assert(type(spec) == "table" and type(spec.args) == "table", "RemoteGuard.connect needs spec.args")
	assert(type(handler) == "function", "RemoteGuard.connect needs a handler function")
	local rate = spec.rate
	if rate ~= nil then
		assert(type(rate) == "table", "RemoteGuard.connect spec.rate must be a table")
		assert(
			isFinite(rate.capacity) and rate.capacity >= 1,
			"RemoteGuard.connect rate.capacity must be finite and >= 1"
		)
		assert(
			isFinite(rate.refillPerSecond) and rate.refillPerSecond >= 0,
			"RemoteGuard.connect rate.refillPerSecond must be finite and >= 0"
		)
	end
	local clock = spec.clock or os.clock
	assert(type(clock) == "function", "RemoteGuard.connect spec.clock must be a function")

	-- Key buckets strongly by UserId (not weak Player userdata, which can GC while the player is connected).
	local buckets: { [any]: { tokens: number, updatedAt: number } } = {}

	local function allow(player: any): boolean
		if rate == nil then
			return true
		end
		local now = clock()
		local key = playerKey(player)
		local bucket = buckets[key]
		if bucket == nil then
			bucket = { tokens = rate.capacity, updatedAt = now }
			buckets[key] = bucket
		end
		local elapsed = math.max(0, now - bucket.updatedAt)
		bucket.tokens = math.min(rate.capacity, bucket.tokens + elapsed * rate.refillPerSecond)
		bucket.updatedAt = math.max(now, bucket.updatedAt)
		if bucket.tokens >= 1 then
			bucket.tokens -= 1
			return true
		end
		return false
	end

	local function reject(player: any, reason: string)
		if spec.onReject then
			spec.onReject(player, reason)
		end
	end

	local removingConn: any = nil
	if rate ~= nil then
		local removingSignal = getPlayerRemovingSignal(spec)
		if removingSignal ~= nil then
			removingConn = removingSignal:Connect(function(leavingPlayer: any)
				buckets[playerKey(leavingPlayer)] = nil
			end)
		end
	end

	local remoteConn = remote.OnServerEvent:Connect(function(player, ...)
		if not allow(player) then
			reject(player, "rate limited")
			return
		end
		local ok, reason = RemoteGuard.validate(spec.args, ...)
		if not ok then
			reject(player, reason or "invalid")
			return
		end
		handler(player, ...)
	end)

	local connection: Connection
	connection = {
		Connected = true,
		Disconnect = function(self: Connection)
			if not self.Connected then
				return
			end
			self.Connected = false
			if remoteConn ~= nil then
				remoteConn:Disconnect()
			end
			if removingConn ~= nil then
				removingConn:Disconnect()
			end
			table.clear(buckets)
		end,
	}
	return connection
end

return RemoteGuard
