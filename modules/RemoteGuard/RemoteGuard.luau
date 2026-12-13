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
		RemoteGuard.connect(remote: RemoteEvent, spec: Spec, handler: (player: Player, ...any) -> ()): RBXScriptConnection
	SPEC
		{ args = { validators... }, rate = { capacity = 8, refillPerSecond = 4 }?, onReject = function(player, reason) end? }
	USAGE (server)
		RemoteGuard.connect(Remotes.PurchaseUpgrade, {
			args = { RemoteGuard.t.enum(UPGRADE_IDS) },
			rate = { capacity = 5, refillPerSecond = 2 },
		}, function(player, upgradeId)
			economy:purchaseUpgrade(player, upgradeId)  -- still checks price and ownership itself
		end)
	BEHAVIOR   Rejects calls with more arguments than declared. Rejected calls never reach the handler;
	           onReject (if given) receives the player and the reason for logging. Rate buckets are per
	           player and per connected remote, and are reclaimed once the Player is unreachable.
	ERRORS     A spec without args raises at connect time.
	LIMITS     Validates shape and range, not game rules (ownership, price, distance). Keep those checks
	           in the handler. Prefer primitive arguments; tables from clients are not supported here.
	GENRES     every networked game
	VERIFIED   EXPERIMENTAL. See AUDIT.md for per-environment evidence and limitations.
]]

local RemoteGuard = {}

export type Validator = (value: any) -> (boolean, string?)
export type Spec = {
	args: { Validator },
	rate: { capacity: number, refillPerSecond: number }?,
	onReject: ((player: any, reason: string) -> ())?,
}

local function isFinite(value: number): boolean
	return value == value and value ~= math.huge and value ~= -math.huge
end

local t = {}

function t.number(options: { min: number?, max: number?, integer: boolean? }?): Validator
	local opts: { min: number?, max: number?, integer: boolean? } = options or {}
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
	local maxLength = opts.maxLength or 200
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
	assert(#values > 0, "enum needs at least one value")
	local allowed: { [string]: boolean } = {}
	for _, item in values do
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
	return function(value: any): (boolean, string?)
		if value == nil then
			return true, nil
		end
		return validator(value)
	end
end

function t.instanceOf(className: string, ancestor: any?): Validator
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
	return function(value: any): (boolean, string?)
		if typeof(value) ~= "Vector3" then
			return false, "expected Vector3"
		end
		if not (isFinite(value.X) and isFinite(value.Y) and isFinite(value.Z)) then
			return false, "vector components must be finite"
		end
		if opts.maxMagnitude ~= nil and value.Magnitude > opts.maxMagnitude then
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

function RemoteGuard.connect(remote: any, spec: Spec, handler: (player: any, ...any) -> ()): any
	assert(type(spec) == "table" and type(spec.args) == "table", "RemoteGuard.connect needs spec.args")
	-- Weak keys tie buckets to Player lifetime without a second event subscription.
	local buckets: { [Player]: { tokens: number, updatedAt: number } } = {}
	setmetatable(buckets, { __mode = "k" })
	local rate = spec.rate

	local function allow(player: any): boolean
		if rate == nil then
			return true
		end
		local now = os.clock()
		local bucket = buckets[player]
		if bucket == nil then
			bucket = { tokens = rate.capacity, updatedAt = now }
			buckets[player] = bucket
		end
		bucket.tokens = math.min(rate.capacity, bucket.tokens + (now - bucket.updatedAt) * rate.refillPerSecond)
		bucket.updatedAt = now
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

	return remote.OnServerEvent:Connect(function(player, ...)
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
end

return RemoteGuard
