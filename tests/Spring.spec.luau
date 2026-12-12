--!strict
local Spring = require("../modules/Spring/Spring")

local function run(spring: any, seconds: number, dt: number): number
	local peak = -math.huge
	local elapsed = 0
	while elapsed < seconds do
		peak = math.max(peak, spring:Step(dt))
		elapsed += dt
	end
	return peak
end

return function(t: any)
	t.describe("Spring", function()
		t.it("converges to its target", function()
			local spring = Spring.new(0, { frequency = 4, damping = 1 })
			spring:SetTarget(1)
			run(spring, 3, 1 / 60)
			t.expect(spring.Position).toBeCloseTo(1, 1e-3)
			t.expect(spring:IsResting()).toBe(true)
		end)
		t.it("does not visibly overshoot when critically damped", function()
			local spring = Spring.new(0, { frequency = 4, damping = 1 })
			spring:SetTarget(1)
			local peak = run(spring, 2, 1 / 60)
			t.expect(peak).toBeLessThan(1.005)
		end)
		t.it("overshoots when under-damped", function()
			local spring = Spring.new(0, { frequency = 4, damping = 0.3 })
			spring:SetTarget(1)
			local peak = run(spring, 2, 1 / 60)
			t.expect(peak).toBeGreaterThan(1.1)
		end)
		t.it("handles zero dt, impulses and huge frame gaps", function()
			local spring = Spring.new(5)
			t.expect(spring:Step(0)).toBe(5)
			spring:Impulse(10)
			local value = spring:Step(10) -- clamped to 0.1 s internally
			t.expect(value == value).toBe(true)
			t.expect(math.abs(value) < 100).toBe(true)
			spring:Snap(2)
			t.expect(spring.Velocity).toBe(0)
		end)
	end)
end
