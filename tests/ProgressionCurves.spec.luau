--!strict
local Ledger = require("../modules/CurrencyLedger/CurrencyLedger")
local Curves = require("../modules/ProgressionCurves/ProgressionCurves")

local function bruteTotal(base: number, growth: number, owned: number, count: number): number
	local total = 0
	for index = owned, owned + count - 1 do
		total += base * growth ^ index
	end
	return total
end

local function bruteMax(base: number, growth: number, owned: number, money: number): number
	local count, spent = 0, 0
	while true do
		local nextCost = base * growth ^ (owned + count)
		if spent + nextCost > money then
			return count
		end
		spent += nextCost
		count += 1
	end
end

return function(t: any)
	t.describe("ProgressionCurves", function()
		t.it("geometricTotal equals the brute-force sum", function()
			for _, case in { { 25, 1.15, 0, 10 }, { 10, 1.07, 37, 25 }, { 3, 1, 5, 4 }, { 100, 1.5, 3, 0 } } do
				local expected = bruteTotal(case[1], case[2], case[3], case[4])
				local actual = Curves.geometricTotal(case[1], case[2], case[3], case[4])
				t.expect(actual).toBeCloseTo(expected, math.max(1e-9, expected * 1e-10))
			end
		end)
		t.it("maxAffordable equals the brute-force answer across many budgets", function()
			for _, growth in { 1, 1.07, 1.15, 1.5 } do
				for owned = 0, 30, 6 do
					for _, money in { 0, 1, 24.99, 25, 100, 1234.5, 98765, 1e7 } do
						t.expect(Curves.maxAffordable(25, growth, owned, money))
							.toBe(bruteMax(25, growth, owned, money))
					end
				end
			end
		end)
		t.it("computes curve values", function()
			t.expect(Curves.linear(25, 10, 10)).toBe(125)
			t.expect(Curves.exponential(25, 1.15, 0)).toBe(25)
			t.expect(Curves.polynomial(25, 2, 1)).toBe(100)
			t.expect(Curves.logarithmic(1, 0)).toBe(0)
			local segments = {
				{
					fromLevel = 0,
					curve = function(x: number)
						return x
					end,
				},
				{
					fromLevel = 10,
					curve = function(x: number)
						return 100 + x * 10
					end,
				},
			}
			t.expect(Curves.piecewise(segments, 5)).toBe(5)
			t.expect(Curves.piecewise(segments, 12)).toBe(120)
		end)
		t.it("computes prestige and time to afford", function()
			t.expect(Curves.prestigeSqrt(4e6, 1e6)).toBe(2)
			t.expect(Curves.prestigeSqrt(0, 1e6)).toBe(0)
			t.expect(Curves.timeToAfford(100, 40, 10)).toBe(6)
			t.expect(Curves.timeToAfford(100, 140, 10)).toBe(0)
			t.expect(Curves.timeToAfford(100, 40, 0)).toBe(math.huge)
		end)
		t.it("charges the displayed integer prices through the default ledger", function()
			local ledger = Ledger.new({ currencies = { "Coins" } })
			ledger:Attach(1, { balances = { Coins = 87 } })
			for i, expected in { 25, 29, 33 } do
				local cost = Curves.coinQuote(25, 1.15, i - 1, 1)
				t.expect(cost).toBe(expected)
				local ok = ledger:Spend(1, { Coins = cost }, "upgrade")
				t.expect(ok).toBe(true)
			end
			t.expect(ledger:Balance(1, "Coins")).toBe(0)
		end)
		t.it("rounds each tier half up without compounding the rounding", function()
			local price = Curves.coinQuote(5, 1.5, 0, 3)
			t.expect(price).toBe(24)
			local nextTwo = Curves.coinQuote(5, 1.5, 1, 2)
			t.expect(nextTwo).toBe(19)
			local bulk = Curves.coinQuote(1, 1.5, 0, 3)
			t.expect(bulk).toBe(5)
		end)
		t.it("Buy Max agrees with repeated individual quotes including exact and short budgets", function()
			for owned = 0, 8 do
				local total = 0
				for n = 1, 10 do
					local unit = Curves.coinQuote(25, 1.15, owned + n - 1, 1)
					total += unit
					local cost, count = Curves.coinQuote(25, 1.15, owned, 10, total)
					t.expect(cost).toBe(total)
					t.expect(count).toBe(n)
					local less, fewer = Curves.coinQuote(25, 1.15, owned, 10, total - 1)
					t.expect(less).toBe(total - unit)
					t.expect(fewer).toBe(n - 1)
				end
			end
		end)
		t.it("bounds integer quotes", function()
			t.expect(function()
				Curves.coinQuote(25, 1, 0, 10001)
			end).toThrow()
			t.expect(function()
				Curves.coinQuote(25, 1, 0, 1, 2.5)
			end).toThrow()
			t.expect(function()
				Curves.coinQuote(2 ^ 52, 1, 0, 2)
			end).toThrow()
			t.expect(function()
				Curves.coinQuote(0, 1, 0, 2)
			end).toThrow()
		end)
		t.it("rejects invalid arguments", function()
			t.expect(function()
				Curves.exponential(25, 0.9, 1)
			end).toThrow()
			t.expect(function()
				Curves.linear(1, 1, -1)
			end).toThrow()
			t.expect(function()
				Curves.geometricTotal(1, 1.1, 0.5, 1)
			end).toThrow()
		end)
	end)
end
