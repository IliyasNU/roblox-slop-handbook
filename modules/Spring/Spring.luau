--!strict
--[[
	Spring: a damped spring for numbers, for squash and stretch, UI bounce and smooth follow.

	PURPOSE    Springs keep velocity between impulses, so repeated taps and retargeting feel continuous,
	           which fixed-duration tweens cannot do.
	API
		Spring.new(initial: number, config: Config?): Spring
		spring:SetTarget(target: number)
		spring:Impulse(velocity: number)         -- add velocity instantly (a "kick")
		spring:Snap(value: number)               -- jump to value, zero velocity
		spring:Step(dt: number): number          -- advance and return the new position
		spring:IsResting(epsilon: number?): boolean
		spring.Position, spring.Velocity, spring.Target
	CONFIG
		frequency: number? -- oscillations per second when undamped (default 4). Higher is snappier.
		damping: number?   -- 1 = critically damped (no overshoot), < 1 bouncy, > 1 sluggish (default 1)
	USAGE (client, a UIScale bounce)
		local spring = Spring.new(1, { frequency = 5, damping = 0.45 })
		spring:Impulse(-3)                       -- squash on press
		RunService.RenderStepped:Connect(function(dt) uiScale.Scale = spring:Step(dt) end)
	BEHAVIOR   Closed-form analytical integration (O(1) per Step across underdamped, critically damped,
	           and overdamped regimes). dt is clamped to 0.1 s so a long pause does not jump the animation.
	ERRORS     Frequency must be in (0, 240], damping in [0, 10], and initial/target/impulse/snap values
	           must be finite. Step with NaN or dt <= 0 returns the position unchanged.
	LIMITS     One number per spring. Use three springs for a Vector3, or two for UDim2 scale.
	GENRES     UI everywhere, pickups, cameras, reveal animations
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local Spring = {}
Spring.__index = Spring

export type Config = { frequency: number?, damping: number? }

type Fields = {
	Position: number,
	Velocity: number,
	Target: number,
	_omega: number,
	_damping: number,
}
export type Spring = typeof(setmetatable({} :: Fields, Spring))

local MAX_DT = 0.1
local CRITICAL_EPSILON = 1e-5

local function isFinite(value: any): boolean
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

function Spring.new(initial: number, config: Config?): Spring
	assert(isFinite(initial), "initial must be finite")
	local cfg: Config = config or {}
	local frequency = if cfg.frequency == nil then 4 else cfg.frequency
	local damping = if cfg.damping == nil then 1 else cfg.damping
	assert(isFinite(frequency) and frequency > 0 and frequency <= 240, "frequency must be in (0, 240]")
	assert(isFinite(damping) and damping >= 0 and damping <= 10, "damping must be in [0, 10]")
	local fields: Fields = {
		Position = initial,
		Velocity = 0,
		Target = initial,
		_omega = 2 * math.pi * frequency,
		_damping = damping,
	}
	return setmetatable(fields, Spring)
end

function Spring.SetTarget(self: Spring, target: number)
	assert(isFinite(target), "target must be finite")
	self.Target = target
end

function Spring.Impulse(self: Spring, velocity: number)
	assert(isFinite(velocity), "velocity must be finite")
	self.Velocity += velocity
end

function Spring.Snap(self: Spring, value: number)
	assert(isFinite(value), "value must be finite")
	self.Position = value
	self.Target = value
	self.Velocity = 0
end

function Spring.Step(self: Spring, dt: number): number
	if dt ~= dt or dt <= 0 then
		return self.Position
	end
	local t = math.min(dt, MAX_DT)
	local omega = self._omega
	local damping = self._damping
	local x0 = self.Position - self.Target
	local v0 = self.Velocity

	local x: number
	local v: number
	if math.abs(damping - 1) <= CRITICAL_EPSILON then
		-- Critically damped: x(t) = e^(-w t) * (x0 + (v0 + w x0) t)
		local decay = math.exp(-omega * t)
		local c2 = v0 + omega * x0
		x = decay * (x0 + c2 * t)
		v = decay * (v0 - c2 * omega * t)
	elseif damping < 1 then
		-- Underdamped: damped angular frequency wd = w * sqrt(1 - d^2)
		local wd = omega * math.sqrt(1 - damping * damping)
		local decay = math.exp(-damping * omega * t)
		local cosT = math.cos(wd * t)
		local sinT = math.sin(wd * t)
		local a = x0
		local b = (v0 + damping * omega * x0) / wd
		x = decay * (a * cosT + b * sinT)
		v = decay * (v0 * cosT - ((omega * omega * x0 + damping * omega * v0) / wd) * sinT)
	else
		-- Overdamped: both roots r1, r2 < 0 so exponentials never overflow.
		local alpha = omega * math.sqrt(damping * damping - 1)
		local r1 = -damping * omega + alpha
		local r2 = -damping * omega - alpha
		local c1 = (v0 - r2 * x0) / (2 * alpha)
		local c2 = x0 - c1
		local e1 = math.exp(r1 * t)
		local e2 = math.exp(r2 * t)
		x = c1 * e1 + c2 * e2
		v = c1 * r1 * e1 + c2 * r2 * e2
	end

	self.Position = self.Target + x
	self.Velocity = v
	return self.Position
end

function Spring.IsResting(self: Spring, epsilon: number?): boolean
	local eps = if epsilon == nil then 1e-3 else epsilon
	return math.abs(self.Position - self.Target) < eps and math.abs(self.Velocity) < eps
end

return Spring
