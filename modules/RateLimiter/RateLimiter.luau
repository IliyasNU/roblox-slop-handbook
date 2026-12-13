--!strict
--[[
	RateLimiter: token-bucket rate limiting per key (per player, per remote).

	PURPOSE    Stop request spam on the server without punishing normal bursts. The token-bucket approach
	           is the one Roblox's security guide recommends for remotes.
	API
		RateLimiter.new(config: Config): RateLimiter
		limiter:Allow(key: any, cost: number?): boolean     -- true and spends tokens, or false
		limiter:Tokens(key: any): number                    -- current tokens after refill
		limiter:Forget(key: any)                            -- call on PlayerRemoving
	CONFIG
		capacity: number          -- burst size, for example 10 requests
		refillPerSecond: number   -- sustained rate, for example 4 per second
		clock: (() -> number)?    -- default os.clock
	USAGE
		local limiter = RateLimiter.new({ capacity = 8, refillPerSecond = 4 })
		remote.OnServerEvent:Connect(function(player, ...)
			if not limiter:Allow(player.UserId) then return end
			-- handle the request
		end)
	BEHAVIOR   A new key starts with a full bucket. Tokens refill continuously up to capacity.
	ERRORS     Invalid config (non-positive or non-finite numbers) raises at construction.
	           A cost that is not a finite positive number is refused (returns false).
	LIMITS     In-memory per server. Remember to Forget keys of players who left.
	GENRES     all networked games
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local RateLimiter = {}
RateLimiter.__index = RateLimiter

export type Config = {
	capacity: number,
	refillPerSecond: number,
	clock: (() -> number)?,
}

type Bucket = { tokens: number, updatedAt: number }

type Fields = {
	_capacity: number,
	_refill: number,
	_clock: () -> number,
	_buckets: { [any]: Bucket },
}
export type RateLimiter = typeof(setmetatable({} :: Fields, RateLimiter))

local function isFinitePositive(value: any): boolean
	return type(value) == "number" and value == value and value > 0 and value ~= math.huge
end

function RateLimiter.new(config: Config): RateLimiter
	assert(isFinitePositive(config.capacity), "capacity must be a finite positive number")
	assert(isFinitePositive(config.refillPerSecond), "refillPerSecond must be a finite positive number")
	local fields: Fields = {
		_capacity = config.capacity,
		_refill = config.refillPerSecond,
		_clock = config.clock or os.clock,
		_buckets = {},
	}
	return setmetatable(fields, RateLimiter)
end

local function refill(self: RateLimiter, key: any): Bucket
	local now = self._clock()
	local bucket = self._buckets[key]
	if bucket == nil then
		bucket = { tokens = self._capacity, updatedAt = now }
		self._buckets[key] = bucket
		return bucket
	end
	local elapsed = math.max(0, now - bucket.updatedAt)
	bucket.tokens = math.min(self._capacity, bucket.tokens + elapsed * self._refill)
	bucket.updatedAt = math.max(now, bucket.updatedAt)
	return bucket
end

function RateLimiter.Allow(self: RateLimiter, key: any, cost: number?): boolean
	local amount = if cost == nil then 1 else cost
	if not isFinitePositive(amount) then
		return false
	end
	local bucket = refill(self, key)
	if bucket.tokens >= amount then
		bucket.tokens -= amount
		return true
	end
	return false
end

function RateLimiter.Tokens(self: RateLimiter, key: any): number
	return refill(self, key).tokens
end

function RateLimiter.Forget(self: RateLimiter, key: any)
	self._buckets[key] = nil
end

return RateLimiter
