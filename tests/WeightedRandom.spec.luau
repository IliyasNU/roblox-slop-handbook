--!strict
local WeightedRandom = require("../modules/WeightedRandom/WeightedRandom")

-- Park-Miller "minimal standard" generator: deterministic and exact in double precision.
local function seeded(seed: number): () -> number
	local state = seed
	return function()
		state = (state * 16807) % 2147483647
		return state / 2147483647
	end
end

local ENTRIES = {
	{ id = "common", weight = 600, tier = 1 },
	{ id = "rare", weight = 300, tier = 2 },
	{ id = "epic", weight = 95, tier = 3 },
	{ id = "legendary", weight = 5, tier = 4 },
}

return function(t: any)
	t.describe("WeightedRandom", function()
		t.it("computes odds as weight / total that sum to 1", function()
			local tbl = WeightedRandom.new(ENTRIES, { rng = seeded(1) })
			local odds = tbl:Odds()
			local sum = 0
			for _, odd in odds do
				sum += odd.probability
			end
			t.expect(sum).toBeCloseTo(1, 1e-12)
			t.expect(odds[1].probability).toBeCloseTo(0.6, 1e-12)
			t.expect(odds[4].probability).toBeCloseTo(0.005, 1e-12)
		end)
		t.it("applies capped luck to high tiers in both odds and rolls", function()
			local tbl = WeightedRandom.new(ENTRIES, { rng = seeded(2), maxLuckMultiplier = 4 })
			local odds = tbl:Odds({ multiplier = 100, minTier = 4 }) -- clamped to 4
			-- legendary weight 5 * 4 = 20; total = 600 + 300 + 95 + 20 = 1015
			t.expect(odds[4].probability).toBeCloseTo(20 / 1015, 1e-12)
		end)
		t.it("observed frequencies match displayed odds (seeded, 200k rolls)", function()
			local tbl = WeightedRandom.new(ENTRIES, { rng = seeded(12345) })
			local counts: { [string]: number } = {}
			local rolls = 200000
			for _ = 1, rolls do
				local entry = tbl:Roll()
				counts[entry.id] = (counts[entry.id] or 0) + 1
			end
			for _, odd in tbl:Odds() do
				t.expect((counts[odd.id] or 0) / rolls).toBeCloseTo(odd.probability, 0.006)
			end
		end)
		t.it("pity guarantees a high tier on the threshold-th roll and resets", function()
			local tbl = WeightedRandom.new(ENTRIES, {
				rng = function()
					return 0
				end,
			}) -- always the first entry
			local state = { counter = 0 }
			local rule = { threshold = 5, minTier = 3 }
			for _ = 1, 4 do
				local entry, forced = tbl:RollWithPity(state, rule)
				t.expect(entry.id).toBe("common")
				t.expect(forced).toBe(false)
			end
			local entry, forced = tbl:RollWithPity(state, rule)
			t.expect(forced).toBe(true)
			t.expect((entry.tier :: number) >= 3).toBe(true)
			t.expect(state.counter).toBe(0)
		end)
		t.it("formats percentages and rejects invalid tables", function()
			t.expect(WeightedRandom.formatPercent(0.125)).toBe("12.5%")
			t.expect(WeightedRandom.formatPercent(0.1)).toBe("10%")
			t.expect(WeightedRandom.formatPercent(1 / 3)).toBe("33.33%")
			t.expect(WeightedRandom.formatPercent(0)).toBe("0%")
			t.expect(WeightedRandom.formatPercent(1e-5)).toBe("<0.01%")
			t.expect(WeightedRandom.formatPercent(1e-5, 3)).toBe("0.001%")
			t.expect(WeightedRandom.formatPercent(1e-6, 3)).toBe("<0.001%")
			t.expect(WeightedRandom.formatPercent(1e-5, 0)).toBe("<1%")
			t.expect(function()
				WeightedRandom.formatPercent(-0.1)
			end).toThrow()
			t.expect(function()
				WeightedRandom.formatPercent(0.5, -1)
			end).toThrow()
			t.expect(function()
				WeightedRandom.new({})
			end).toThrow()
			t.expect(function()
				WeightedRandom.new({ { id = "a", weight = 0 } })
			end).toThrow()
			t.expect(function()
				WeightedRandom.new({ { id = "a", weight = 1 }, { id = "a", weight = 2 } })
			end).toThrow()
			t.expect(function()
				WeightedRandom.new(ENTRIES, { maxLuckMultiplier = 0.5 })
			end).toThrow()
			t.expect(function()
				WeightedRandom.new(ENTRIES, { maxLuckMultiplier = math.huge })
			end).toThrow()
		end)
		t.it("rejects impossible pity rules eagerly on roll 1 and rejects invalid luck multipliers", function()
			local tbl = WeightedRandom.new(ENTRIES, { rng = seeded(7) })
			local state = { counter = 0 }
			t.expect(function()
				tbl:RollWithPity(state, { threshold = 50, minTier = 99 })
			end).toThrow()
			t.expect(state.counter).toBe(0)
			t.expect(function()
				tbl:OddsWithPity(state, { threshold = 50, minTier = 99 })
			end).toThrow()
			for _, badMultiplier in { 0, -2, 0 / 0, math.huge } do
				t.expect(function()
					tbl:Roll({ multiplier = badMultiplier, minTier = 4 })
				end).toThrow()
				t.expect(function()
					tbl:Odds({ multiplier = badMultiplier, minTier = 4 })
				end).toThrow()
			end
		end)
	end)
end
