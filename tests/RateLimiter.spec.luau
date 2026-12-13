--!strict
local RateLimiter = require("../modules/RateLimiter/RateLimiter")

return function(t: any)
	t.describe("RateLimiter", function()
		t.it("allows a burst up to capacity, then refills over time", function()
			local now = 0
			local limiter = RateLimiter.new({
				capacity = 3,
				refillPerSecond = 2,
				clock = function()
					return now
				end,
			})
			t.expect(limiter:Allow("p")).toBe(true)
			t.expect(limiter:Allow("p")).toBe(true)
			t.expect(limiter:Allow("p")).toBe(true)
			t.expect(limiter:Allow("p")).toBe(false)
			now = 0.5
			t.expect(limiter:Allow("p")).toBe(true)
			t.expect(limiter:Allow("p")).toBe(false)
		end)
		t.it("keeps keys separate and refuses invalid costs", function()
			local limiter = RateLimiter.new({
				capacity = 1,
				refillPerSecond = 1,
				clock = function()
					return 0
				end,
			})
			t.expect(limiter:Allow("a")).toBe(true)
			t.expect(limiter:Allow("b")).toBe(true)
			t.expect(limiter:Allow("c", 0 / 0)).toBe(false)
			t.expect(limiter:Allow("c", -1)).toBe(false)
		end)
		t.it("rejects invalid configuration", function()
			t.expect(function()
				RateLimiter.new({ capacity = 0, refillPerSecond = 1 })
			end).toThrow()
		end)
	end)
end
