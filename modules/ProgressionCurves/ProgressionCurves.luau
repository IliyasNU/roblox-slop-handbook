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
		geometricTotal(base, growth, owned, count) -> total cost of buying `count` more when `owned` owned
		maxAffordable(base, growth, owned, money)  -> largest count with geometricTotal <= money
		prestigeSqrt(lifetimeEarnings, k)         -> floor(sqrt(lifetime / k))
		timeToAfford(cost, money, incomePerSecond) -> seconds (0 if affordable, math.huge if no income)
	USAGE
		local cost = ProgressionCurves.exponential(25, 1.15, level)
		local n = ProgressionCurves.maxAffordable(25, 1.15, owned, coins)  -- the "Buy Max" button
	BEHAVIOR   growth == 1 is handled as a flat price. maxAffordable corrects floating-point error by
	           checking its answer against geometricTotal.
	ERRORS     Invalid arguments (negative levels, growth < 1, non-finite numbers) raise.
	LIMITS     Plain Luau numbers: exact integers up to 2^53, overflow to inf near 1.8e308.
	           See genres/incremental for big-number strategy.
	GENRES     simulators, tycoons, incremental, RPG leveling
	VERIFIED   EXPERIMENTAL: static review only; tests/ProgressionCurves.spec.luau compares closed forms
	           with brute-force loops (written, not yet executed). The Python simulator in economy/ uses
	           the same formulas and was run on 2026-12-13.
]]

local ProgressionCurves = {}

local function finite(value: number, name: string)
	assert(type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge,
		name .. " must be a finite number")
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
	local count: number
	if growth == 1 then
		count = math.floor(money / base)
	else
		local first = base * growth ^ owned
		count = math.floor(math.log(money * (growth - 1) / first + 1) / math.log(growth))
		count = math.max(0, count)
	end
	-- Correct floating-point drift in either direction.
	while count > 0 and ProgressionCurves.geometricTotal(base, growth, owned, count) > money do
		count -= 1
	end
	while ProgressionCurves.geometricTotal(base, growth, owned, count + 1) <= money do
		count += 1
	end
	return count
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
