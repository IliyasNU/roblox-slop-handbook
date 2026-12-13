--!strict
local Ledger = require("../modules/CurrencyLedger/CurrencyLedger")
local Schema = require("../modules/DataSchema/DataSchema")
local FSM = require("../modules/StateMachine/StateMachine")
local Pool = require("../modules/ObjectPool/ObjectPool")
local Spring = require("../modules/Spring/Spring")
local Cleanup = require("../modules/Cleanup/Cleanup")
local Rolls = require("../modules/WeightedRandom/WeightedRandom")
local Curves = require("../modules/ProgressionCurves/ProgressionCurves")
local Rate = require("../modules/RateLimiter/RateLimiter")

return function(t: any)
	t.describe("Production contracts", function()
		t.it("caps Buy Max at the last exact level", function()
			t.expect(Curves.maxAffordable(1, 1, 0, 1e20)).toBe(2 ^ 53 - 1)
		end)
		t.it("rejects NaN in approximate comparisons", function()
			t.expect(function()
				t.expect(0 / 0).toBeCloseTo(1)
			end).toThrow()
		end)
		t.it("unusable transaction windows are rejected at construction", function()
			t.expect(function()
				Ledger.new({ currencies = { "A" }, maxTransactionIds = -1 })
			end).toThrow()
		end)
		t.it("callbacks see all debits committed even if they throw", function()
			local w = { balances = { A = 5, B = 3 } }
			local observed = false
			local l = Ledger.new({
				currencies = { "A", "B" },
				onChanged = function()
					observed = w.balances.A == 3 and w.balances.B == 2
					error("observer failure")
				end,
			})
			l:Attach(1, w)
			t.expect((l:Spend(1, { A = 2, B = 1 }, "bundle"))).toBe(true)
			t.expect(observed).toBe(true)
		end)
		t.it("rejects malformed balances and empty costs", function()
			local l = Ledger.new({ currencies = { "A" } })
			t.expect(l:CanAfford(1, {})).toBe(false)
			for _, v in { -1, math.huge, 0 / 0, 0.5 } do
				t.expect(function()
					l:Attach(1, { balances = { A = v } })
				end).toThrow()
			end
		end)
		t.it("blocks a nested transaction and releases the reservation on error", function()
			local l = Ledger.new({ currencies = { "A" } })
			l:Attach(1, { balances = {} })
			local again = true
			local ok = l:ApplyOnce(1, "x", function()
				again = l:ApplyOnce(1, "x", function()
					return true, nil
				end)
				return true, nil
			end)
			t.expect(ok and not again).toBe(true)
			pcall(function()
				l:ApplyOnce(1, "y", function()
					error("preflight")
				end)
			end)
			local called = false
			l:ApplyOnce(1, "y", function()
				called = true
				return true, nil
			end)
			t.expect(called).toBe(true)
		end)
		t.it("a failed migration leaves the input unchanged", function()
			local schema = Schema.new({
				version = 2,
				defaults = {},
				migrations = {
					[2] = function(d: { [string]: any }): { [string]: any }
						d.stats.coins = 0
						error("bad record")
					end,
				},
			})
			local record = { stats = { coins = 15 } }
			t.expect(function()
				schema:Migrate(record)
			end).toThrow()
			t.expect(record.stats.coins).toBe(15)
		end)
		t.it("rejects invalid version tags before reconciling", function()
			local schema = Schema.new({ version = 1, defaults = {} })
			local invalidVersions: { any } = { "2", 1.5, 0 / 0, math.huge }
			for _, v in invalidVersions do
				t.expect(function()
					schema:Migrate({ version = v })
				end).toThrow()
			end
		end)
		t.it("a failed enter drops its queued work and releases busy state", function()
			local m = FSM.new({
				initial = "A",
				states = {
					A = {},
					B = {
						enter = function(machine)
							machine:Transition("A")
							error("enter")
						end,
					},
					C = {},
				},
			})
			t.expect(function()
				m:Transition("B")
			end).toThrow()
			m:Transition("C")
			t.expect(m:GetState()).toBe("C")
		end)
		t.it("rejects duplicate pooled identities", function()
			local v = {}
			local pool = Pool.new({
				create = function()
					return v
				end,
			})
			pool:Acquire()
			t.expect(function()
				pool:Acquire()
			end).toThrow()
		end)
		t.it("discards a failed acquisition and restores capacity", function()
			local n = 0
			local pool = Pool.new({
				max = 1,
				create = function()
					return {}
				end,
				onAcquire = function()
					n += 1
					if n == 1 then
						error("init")
					end
				end,
			})
			t.expect(function()
				pool:Acquire()
			end).toThrow()
			t.expect(pool:Acquire()).toBeTruthy()
		end)
		t.it("does not subscribe after lifetime ends", function()
			local scope = Cleanup.new()
			scope:Destroy()
			local connected = false
			t.expect(function()
				scope:Connect({
					Connect = function()
						connected = true
					end,
				}, function() end)
			end).toThrow()
			t.expect(connected).toBe(false)
		end)
		t.it("spring remains bounded with a stiff supported setting", function()
			local s = Spring.new(0, { frequency = 80, damping = 1 })
			s:SetTarget(1)
			for _ = 1, 5 do
				s:Step(0.1)
			end
			t.expect(s.Position).toBeCloseTo(1, 0.01)
		end)
		t.it("entries are snapshots and returned rolls cannot corrupt odds", function()
			local items = { { id = "a", weight = 1 }, { id = "b", weight = 1 } }
			local pool = Rolls.new(items, {
				rng = function()
					return 0
				end,
			})
			items[1].weight = 100
			local r = pool:Roll()
			r.weight = 5
			t.expect(pool:Odds()[1].probability).toBe(0.5)
		end)
		t.it("zero effective weight does not consume a pending guarantee", function()
			local pool = Rolls.new({ { id = "a", weight = 1, tier = 2 } })
			local state = { counter = 2 }
			local luck = { multiplier = 0, minTier = 2 }
			t.expect(function()
				pool:RollWithPity(state, { threshold = 3, minTier = 2 }, luck)
			end).toThrow()
			t.expect(state.counter).toBe(2)
			t.expect(function()
				pool:Odds(luck)
			end).toThrow()
		end)
		t.it("preview reflects eligibility and luck without consuming the guarantee", function()
			local pool = Rolls.new(
				{ { id = "a", weight = 8 }, { id = "b", weight = 1, tier = 2 }, { id = "c", weight = 1, tier = 3 } },
				{
					rng = function()
						return 0
					end,
				}
			)
			local state = { counter = 2 }
			local rule = { threshold = 3, minTier = 2 }
			local luck = { minTier = 3, multiplier = 3 }
			local preview = pool:OddsWithPity(state, rule, luck)
			t.expect(#preview).toBe(2)
			t.expect(preview[1].probability).toBe(0.25)
			t.expect(preview[2].probability).toBe(0.75)
			t.expect(state.counter).toBe(2)
			local selected, forced = pool:RollWithPity(state, rule, luck)
			t.expect(forced).toBe(true)
			t.expect(selected.id).toBe(preview[1].id)
			t.expect(#pool:OddsWithPity(state, rule, luck)).toBe(3)
		end)
		t.it("a backwards clock cannot mint extra tokens", function()
			local time = 10
			local r = Rate.new({
				capacity = 1,
				refillPerSecond = 1,
				clock = function()
					return time
				end,
			})
			r:Allow(1)
			time = 9
			r:Tokens(1)
			time = 10
			t.expect(r:Allow(1)).toBe(false)
		end)
	end)
end
