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
	BEHAVIOR   Semi-implicit Euler integration with substeps of at most 1/240 s, which stays stable for
	           frame-rate spikes. dt is clamped to 0.1 s so a long pause does not explode the spring.
	ERRORS     Non-finite or negative config values raise. Step with dt <= 0 returns the position unchanged.
	LIMITS     One number per spring. Use three springs for a Vector3, or two for UDim2 scale.
	GENRES     UI everywhere, pickups, cameras, reveal animations
	VERIFIED   EXPERIMENTAL: static review only; tests/Spring.spec.luau checks convergence and the absence
	           of overshoot at damping 1 (written, not yet executed).
]]

local Spring = {}
Spring.__index = Spring

export type Config = { frequency: number?, damping: number? }

type Fields = {
	Position: number,
	Velocity: number,
	Target: number,
	_stiffness: number,
	_dampingCoefficient: number,
}
export type Spring = typeof(setmetatable({} :: Fields, Spring))

local MAX_SUBSTEP = 1 / 240
local MAX_DT = 0.1

function Spring.new(initial: number, config: Config?): Spring
	local cfg: Config = config or {}
	local frequency = cfg.frequency or 4
	local damping = cfg.damping or 1
	assert(frequency > 0 and frequency ~= math.huge, "frequency must be finite and > 0")
	assert(damping >= 0 and damping ~= math.huge, "damping must be finite and >= 0")
	local omega = 2 * math.pi * frequency
	local fields: Fields = {
		Position = initial,
		Velocity = 0,
		Target = initial,
		_stiffness = omega * omega,
		_dampingCoefficient = 2 * damping * omega,
	}
	return setmetatable(fields, Spring)
end

function Spring.SetTarget(self: Spring, target: number)
	self.Target = target
end

function Spring.Impulse(self: Spring, velocity: number)
	self.Velocity += velocity
end

function Spring.Snap(self: Spring, value: number)
	self.Position = value
	self.Target = value
	self.Velocity = 0
end

function Spring.Step(self: Spring, dt: number): number
	if dt <= 0 then
		return self.Position
	end
	local remaining = math.min(dt, MAX_DT)
	while remaining > 0 do
		local h = math.min(remaining, MAX_SUBSTEP)
		local acceleration = -self._stiffness * (self.Position - self.Target) - self._dampingCoefficient * self.Velocity
		self.Velocity += acceleration * h
		self.Position += self.Velocity * h
		remaining -= h
	end
	return self.Position
end

function Spring.IsResting(self: Spring, epsilon: number?): boolean
	local eps = epsilon or 1e-3
	return math.abs(self.Position - self.Target) < eps and math.abs(self.Velocity) < eps
end

return Spring
