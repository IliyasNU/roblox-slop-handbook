--!strict
--[[
	WeightedRandom: weighted drop tables with displayable odds, capped luck and pity.

	PURPOSE    Rolls for eggs, crates, catches, loot and room picks, with the odds the player sees always
	           computed from the same data the server rolls with.
	API
		WeightedRandom.new(entries: { Entry }, options: Options?): WeightedTable
		tbl:Odds(luck: Luck?): { Odd }       -- every entry with probability in [0, 1]; the sum is 1
		tbl:OddsWithPity(state: PityState, rule: PityRule, luck: Luck?): { Odd }
		tbl:Roll(luck: Luck?): Entry
		tbl:RollWithPity(state: PityState, rule: PityRule, luck: Luck?): (Entry, boolean)
		                                     -- the boolean is true when pity forced the result
		WeightedRandom.formatPercent(probability: number, decimals: number?): string  -- "12.5%"
		WeightedRandom.formatOdds(odds: { Odd }): { string } -- same order, rounded as a group
	TYPES
		Entry    = { id: string, weight: number, tier: number? }   -- tier: 1 = common ... higher = rarer
		Luck     = { multiplier: number, minTier: number }         -- multiplies weights of tier >= minTier
		PityRule = { threshold: number, minTier: number }          -- guarantee tier >= minTier on the
		                                                           -- threshold-th roll without one
		PityState= { counter: number }                             -- store per player per table, persist it
		Options  = { rng: (() -> number)?, maxLuckMultiplier: number? }
		           rng returns a number in [0, 1); default uses Roblox Random, else math.random
	USAGE (server)
		local eggs = WeightedRandom.new(Config.EggTables.basic)
		local state = profile.Data.pity.basic      -- { counter = 0 }
		local rule = { threshold = 50, minTier = 4 }
        local labels = WeightedRandom.formatOdds(eggs:OddsWithPity(state, rule, currentLuck))
        -- Show the labels and rounding notice. Recheck offer state before committing.
        local entry, forced = eggs:RollWithPity(state, rule, currentLuck)
	BEHAVIOR   Odds covers ordinary rolls. OddsWithPity returns eligible rows for the next roll.
	           Luck multipliers are clamped to maxLuckMultiplier (default 10).
	ERRORS     Invalid entries (empty list, duplicate ids, non-positive or non-finite weights) raise at
	           construction. A pity rule with no eligible entries raises (configuration error).
	LIMITS     Roll on the server. Paid random items additionally need PolicyService checks
	           (see docs/publishing/monetization.md).
	GENRES     RNG and collection, simulators, tower defense units, loot in RPGs, procedural generation
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local WeightedRandom = {}
WeightedRandom.__index = WeightedRandom

export type Entry = { id: string, weight: number, tier: number? }
export type Luck = { multiplier: number, minTier: number }
export type PityRule = { threshold: number, minTier: number }
export type PityState = { counter: number }
export type Options = { rng: (() -> number)?, maxLuckMultiplier: number? }
export type Odd = { id: string, tier: number, probability: number }

type Fields = {
	_entries: { Entry },
	_rng: () -> number,
	_maxLuck: number,
}
export type WeightedTable = typeof(setmetatable({} :: Fields, WeightedRandom))

local function defaultRng(): () -> number
	local RandomClass: any = Random -- Roblox global; nil outside Roblox
	if RandomClass ~= nil then
		local generator = RandomClass.new()
		return function()
			return generator:NextNumber()
		end
	end
	return function()
		return math.random()
	end
end

local function isFinite(value: any): boolean
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function isFinitePositive(value: any): boolean
	return isFinite(value) and value > 0
end

local function validateLuck(luck: Luck?)
	if luck == nil then
		return
	end
	assert(type(luck) == "table", "luck must be a table")
	assert(isFinite(luck.minTier), "luck.minTier must be finite")
	assert(isFinitePositive(luck.multiplier), "luck.multiplier must be a finite positive number")
end

function WeightedRandom.new(entries: { Entry }, options: Options?): WeightedTable
	assert(type(entries) == "table" and #entries > 0, "WeightedRandom.new needs at least one entry")
	local seen: { [string]: boolean } = {}
	for index, entry in entries do
		assert(type(entry) == "table", "entry " .. index .. " must be a table")
		assert(type(entry.id) == "string", "entry " .. index .. " needs a string id")
		assert(not seen[entry.id], "duplicate entry id: " .. entry.id)
		seen[entry.id] = true
		assert(isFinitePositive(entry.weight), "entry " .. entry.id .. " needs a finite positive weight")
		assert(entry.tier == nil or isFinite(entry.tier), "entry " .. entry.id .. " tier must be finite")
	end
	local snapshots: { Entry } = {}
	for _, e in entries do
		table.insert(snapshots, table.clone(e))
	end
	local opts: Options = options or {}
	if opts.rng ~= nil then
		assert(type(opts.rng) == "function", "rng must be a function")
	end
	local maxLuck = if opts.maxLuckMultiplier == nil then 10 else opts.maxLuckMultiplier
	assert(isFinitePositive(maxLuck) and maxLuck >= 1, "maxLuckMultiplier must be finite and >= 1")
	local fields: Fields = {
		_entries = snapshots,
		_rng = opts.rng or defaultRng(),
		_maxLuck = maxLuck,
	}
	return setmetatable(fields, WeightedRandom)
end

local function effectiveWeight(self: WeightedTable, entry: Entry, luck: Luck?): number
	if luck == nil then
		return entry.weight
	end
	local tier = entry.tier or 1
	if tier >= luck.minTier then
		local multiplier = math.clamp(luck.multiplier, 0, self._maxLuck)
		return entry.weight * multiplier
	end
	return entry.weight
end

local function pick(self: WeightedTable, candidates: { Entry }, luck: Luck?): Entry
	validateLuck(luck)
	local total = 0
	for _, entry in candidates do
		total += effectiveWeight(self, entry, luck)
	end
	assert(total > 0 and total < math.huge, "no positive weight to roll")
	local target = self._rng() * total
	local cumulative = 0
	local lastPositive: Entry? = nil
	for _, entry in candidates do
		local weight = effectiveWeight(self, entry, luck)
		if weight > 0 then
			lastPositive = entry
			cumulative += weight
			if target < cumulative then
				return table.clone(entry)
			end
		end
	end
	-- Only reachable when rng() returned 1 or float rounding left target at the total.
	return table.clone(lastPositive :: Entry)
end

local function distribution(self: WeightedTable, candidates: { Entry }, luck: Luck?): { Odd }
	validateLuck(luck)
	local total = 0
	for _, entry in candidates do
		total += effectiveWeight(self, entry, luck)
	end
	assert(total > 0 and total < math.huge, "invalid total weight")
	local result: { Odd } = {}
	for _, entry in candidates do
		table.insert(result, {
			id = entry.id,
			tier = entry.tier or 1,
			probability = effectiveWeight(self, entry, luck) / total,
		})
	end
	return result
end

function WeightedRandom.Odds(self: WeightedTable, luck: Luck?): { Odd }
	return distribution(self, self._entries, luck)
end

local function candidatesFor(self: WeightedTable, state: PityState, rule: PityRule): ({ Entry }, boolean)
	assert(type(state) == "table", "invalid pity state")
	assert(isFinite(state.counter) and state.counter >= 0 and state.counter % 1 == 0, "invalid pity counter")
	assert(type(rule) == "table", "invalid pity rule")
	assert(isFinite(rule.threshold) and rule.threshold >= 1 and rule.threshold % 1 == 0, "invalid pity threshold")
	assert(isFinite(rule.minTier), "invalid pity minTier")
	local eligible: { Entry } = {}
	for _, entry in self._entries do
		if (entry.tier or 1) >= rule.minTier then
			table.insert(eligible, entry)
		end
	end
	-- Always check eligibility eagerly so a misconfigured minTier fails on the first roll, not on roll threshold.
	assert(#eligible > 0, "pity rule has no eligible entries at minTier " .. tostring(rule.minTier))
	if state.counter >= rule.threshold - 1 then
		return eligible, true
	end
	return self._entries, false
end

function WeightedRandom.OddsWithPity(self: WeightedTable, state: PityState, rule: PityRule, luck: Luck?): { Odd }
	local candidates = candidatesFor(self, state, rule)
	return distribution(self, candidates, luck)
end

function WeightedRandom.Roll(self: WeightedTable, luck: Luck?): Entry
	return pick(self, self._entries, luck)
end

function WeightedRandom.RollWithPity(
	self: WeightedTable,
	state: PityState,
	rule: PityRule,
	luck: Luck?
): (Entry, boolean)
	local candidates, forced = candidatesFor(self, state, rule)
	local entry = pick(self, candidates, luck)
	if (entry.tier or 1) >= rule.minTier then
		state.counter = 0
	else
		state.counter += 1
	end
	return entry, forced
end

local function percentText(percent: number, places: number): string
	local text = string.format("%." .. places .. "f", percent)
	if places > 0 then
		text = string.gsub(text, "0+$", "")
		text = string.gsub(text, "%.$", "")
	end
	return text .. "%"
end

-- Compact single labels. Increase precision when rounding would imply certainty.
function WeightedRandom.formatPercent(probability: number, decimals: number?): string
	assert(isFinite(probability) and probability >= 0 and probability <= 1, "expected probability in [0, 1]")
	local places = if decimals == nil then 2 else decimals
	assert(
		isFinite(places) and places >= 0 and places <= 10 and places % 1 == 0,
		"decimals must be an integer in [0, 10]"
	)
	if probability == 0 then
		return "0%"
	end
	if probability == 1 then
		return "100%"
	end
	for digits = places, 10 do
		local label = percentText(probability * 100, digits)
		if label ~= "0%" and label ~= "100%" then
			return label
		end
	end
	return if probability < 0.5 then "<0.0000000001%" else ">99.9999999999%"
end

-- Format a normalized offer once when it changes. Allocate whole decimal units
-- by largest remainder. Ties follow source order and input rows remain untouched.
function WeightedRandom.formatOdds(odds: { Odd }): { string }
	local total = 0
	local places = 4
	for _, row in odds do
		local p = row.probability
		assert(isFinite(p) and p >= 0 and p <= 1, "invalid probability")
		total += p
		-- Keep four decimal places beyond the first significant percentage digit.
		if p > 0 then
			while places < 10 and p * 100 * 10 ^ (places - 4) < 1 do
				places += 1
			end
			assert(p * 100 * 10 ^ (places - 4) >= 1, "odds need more than ten decimal places")
		end
	end
	assert(math.abs(total - 1) < 1e-12, "expected a complete probability distribution")
	local factor = 10 ^ places
	local remaining = 100 * factor
	local units: { number } = {}
	local order: { number } = {}
	local fractions: { number } = {}
	for i, row in ipairs(odds) do
		local value = row.probability / total * (100 * factor)
		units[i] = math.floor(value)
		remaining -= units[i]
		fractions[i] = value - units[i]
		if fractions[i] > 0 then
			table.insert(order, i)
		end
	end
	assert(remaining >= 0 and remaining <= #order, "cannot reconcile percentage precision")
	table.sort(order, function(a: number, b: number)
		if fractions[a] == fractions[b] then
			return a < b
		end
		return fractions[a] > fractions[b]
	end)
	for i = 1, remaining do
		units[order[i]] += 1
	end
	local labels: { string } = {}
	for i, value in ipairs(units) do
		labels[i] = percentText(value / factor, places)
	end
	return labels
end

return WeightedRandom
