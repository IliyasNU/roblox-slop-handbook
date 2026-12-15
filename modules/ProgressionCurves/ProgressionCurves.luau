--!strict
--[[
	ProgressionCurves: cost and reward curves, bulk buying, prestige and time-to-afford.

	PURPOSE    One tested place for the economy maths used by simulators, tycoons and idle games.
	API (all pure functions; levels and counts are integers >= 0)
		linear(base, step, level)                 -> base + step * level
		exponential(base, growth, level)          -> base * growth ^ level
		polynomial(base, exponent, level)         -> base * (level + 1) ^ exponent
		logarithmic(scale, level)                 -> scale * log(1 + level)   (diminishing rewards)
		piecewise(segments, level)                -> value from the segment that contains level
		    segments = { { fromLevel = 0, curve = function(levelInSegment) ... end }, ... } (sorted)
		coinQuote(base, growth, owned, count, budget?) -> integer total, units (at most count)
		geometricTotal(base, growth, owned, count) -> total cost of buying `count` more when `owned` owned
		maxAffordable(base, growth, owned, money)  -> largest count with geometricTotal <= money
		prestigeSqrt(lifetimeEarnings, k)         -> floor(sqrt(lifetime / k))
		timeToAfford(cost, money, incomePerSecond) -> seconds (0 if affordable, math.huge if no income)
	USAGE
		local cost = ProgressionCurves.coinQuote(25, 1.15, level, 1)
		local price, n = ProgressionCurves.coinQuote(25, 1.15, owned, cap - owned, coins)
	BEHAVIOR   maxAffordable brackets then binary-searches geometricTotal. It caps the resulting
               level at 2^53 - 1. These two functions use raw fractional costs.
               For integer wallets use coinQuote for display, Buy Max and server debit.
    ERRORS     Invalid arguments (negative levels, growth < 1, non-finite numbers) raise.
	LIMITS     Plain Luau numbers: exact integers up to 2^53, overflow to inf near 1.8e308.
	           See docs/genres/incremental for big-number strategy.
	GENRES     simulators, tycoons, incremental, RPG leveling
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local ProgressionCurves = {}

local function finite(value: number, name: string)
	assert(
		type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge,
		name .. " must be a finite number"
	)
end

local function level(value: number, name: string)
	finite(value, name)
	assert(value >= 0 and value == math.floor(value), name .. " must be an integer >= 0")
end

function ProgressionCurves.linear(base: number, step: number, lvl: number): number
	finite(base, "base")
	finite(step, "step")
	level(lvl, "level")
	return base + step * lvl
end

function ProgressionCurves.exponential(base: number, growth: number, lvl: number): number
	finite(base, "base")
	finite(growth, "growth")
	assert(growth >= 1, "growth must be >= 1")
	level(lvl, "level")
	return base * growth ^ lvl
end

function ProgressionCurves.polynomial(base: number, exponent: number, lvl: number): number
	finite(base, "base")
	finite(exponent, "exponent")
	level(lvl, "level")
	return base * (lvl + 1) ^ exponent
end

function ProgressionCurves.logarithmic(scale: number, lvl: number): number
	finite(scale, "scale")
	level(lvl, "level")
	return scale * math.log(1 + lvl)
end

export type Segment = { fromLevel: number, curve: (levelInSegment: number) -> number }

function ProgressionCurves.piecewise(segments: { Segment }, lvl: number): number
	level(lvl, "level")
	assert(#segments > 0 and segments[1].fromLevel == 0, "the first segment must start at level 0")
	local chosen = segments[1]
	for _, segment in segments do
		if segment.fromLevel <= lvl then
			chosen = segment
		else
			break
		end
	end
	return chosen.curve(lvl - chosen.fromLevel)
end

-- Half up per unit. Carry the unrounded price forward, as in simulate_progression.py.
-- O(owned + count). Use server-owned caps, and quote only when inputs change.
function ProgressionCurves.coinQuote(
	base: number,
	growth: number,
	owned: number,
	count: number,
	budget: number?
): (number, number)
	local safe = 2 ^ 53 - 1
	level(base, "base")
	assert(base > 0 and base <= safe, "expected a positive safe integer base")
	finite(growth, "growth")
	assert(growth >= 1, "growth must be >= 1")
	level(owned, "owned")
	level(count, "count")
	assert(owned + count <= 10000, "coin level cap exceeded")
	if budget ~= nil then
		level(budget, "budget")
		assert(budget <= safe, "budget exceeds safe integer range")
	end
	if count == 0 then
		return 0, 0
	end
	local raw = base
	for _ = 1, owned do
		raw *= growth
	end
	local total = 0
	for i = 1, count do
		local whole = math.floor(raw)
		local price = if raw - whole >= 0.5 then whole + 1 else whole
		if budget ~= nil and price > budget - total then
			return total, i - 1
		end
		assert(price <= safe - total, "total exceeds safe integer range")
		total += price
		raw *= growth
	end
	return total, count
end

function ProgressionCurves.geometricTotal(base: number, growth: number, owned: number, count: number): number
	finite(base, "base")
	finite(growth, "growth")
	assert(growth >= 1, "growth must be >= 1")
	level(owned, "owned")
	level(count, "count")
	if count == 0 then
		return 0
	end
	if growth == 1 then
		return base * count
	end
	return base * growth ^ owned * (growth ^ count - 1) / (growth - 1)
end

function ProgressionCurves.maxAffordable(base: number, growth: number, owned: number, money: number): number
	finite(base, "base")
	assert(base > 0, "base must be > 0")
	finite(growth, "growth")
	assert(growth >= 1, "growth must be >= 1")
	level(owned, "owned")
	finite(money, "money")
	if money <= 0 then
		return 0
	end
	-- Bound both the number of probes and the precision of the resulting level.
	local limit = 2 ^ 53 - 1 - owned
	assert(limit >= 0, "owned exceeds safe integer range")
	local function affordable(n: number): boolean
		return ProgressionCurves.geometricTotal(base, growth, owned, n) <= money
	end
	local low, high = 0, math.min(1, limit)
	while high < limit and affordable(high) do
		low = high
		high = math.min(limit, high * 2)
	end
	while low < high do
		local mid = low + math.ceil((high - low) / 2)
		if affordable(mid) then
			low = mid
		else
			high = mid - 1
		end
	end
	return low
end

function ProgressionCurves.prestigeSqrt(lifetimeEarnings: number, k: number): number
	finite(lifetimeEarnings, "lifetimeEarnings")
	finite(k, "k")
	assert(k > 0, "k must be > 0")
	if lifetimeEarnings <= 0 then
		return 0
	end
	return math.floor(math.sqrt(lifetimeEarnings / k))
end

function ProgressionCurves.timeToAfford(cost: number, money: number, incomePerSecond: number): number
	finite(cost, "cost")
	finite(money, "money")
	finite(incomePerSecond, "incomePerSecond")
	if money >= cost then
		return 0
	end
	if incomePerSecond <= 0 then
		return math.huge
	end
	return (cost - money) / incomePerSecond
end

return ProgressionCurves
