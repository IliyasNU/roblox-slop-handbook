--!strict
local Cooldowns = require("../modules/Cooldowns/Cooldowns")

return function(t: any)
	t.describe("Cooldowns", function()
		t.it("blocks until the duration passes", function()
			local now = 100
			local cooldowns = Cooldowns.new(function()
				return now
			end)
			t.expect(cooldowns:Trigger("dash", 2)).toBe(true)
			t.expect(cooldowns:Trigger("dash", 2)).toBe(false)
			now = 101
			t.expect(cooldowns:Remaining("dash")).toBeCloseTo(1)
			now = 102
			t.expect(cooldowns:Ready("dash")).toBe(true)
			t.expect(cooldowns:Trigger("dash", 2)).toBe(true)
		end)
		t.it("forgets keys by prefix and rejects bad durations", function()
			local now = 0
			local cooldowns = Cooldowns.new(function()
				return now
			end)
			cooldowns:Trigger("42:dash", 5)
			cooldowns:Trigger("43:dash", 5)
			cooldowns:ForgetPrefix("42:")
			t.expect(cooldowns:Ready("42:dash")).toBe(true)
			t.expect(cooldowns:Ready("43:dash")).toBe(false)
			t.expect(function()
				cooldowns:Trigger("x", 0 / 0)
			end).toThrow()
		end)
	end)
end
