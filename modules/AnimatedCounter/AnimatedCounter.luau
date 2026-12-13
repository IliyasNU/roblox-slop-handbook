--!strict
--[[
	AnimatedCounter: a TextLabel number that rolls to its new value and pops on gains (client).

	PURPOSE    Currency counters that animate are one of the cheapest, most visible juice effects.
	API
		AnimatedCounter.new(label: TextLabel, config: Config?): AnimatedCounter
		counter:Set(value: number, instant: boolean?)  -- animate (or jump) to value
		counter:GetDisplayed(): number
		counter:Destroy()
	CONFIG
		duration: number?                     -- roll time in seconds (default 0.45)
		formatter: ((n: number) -> string)?   -- default: rounded integer with thousands separators
		prefix: string?                       -- e.g. "$"
		popScale: number?                     -- scale on gain (default 1.12; 1 disables)
		reducedMotion: (() -> boolean)?       -- default GuiService.ReducedMotionEnabled (no pop, immediate value)
	USAGE (LocalScript)
		local counter = AnimatedCounter.new(hud.Coins.Amount, { formatter = NumberFormat.abbreviate })
		player:GetAttributeChangedSignal("Coins"):Connect(function()
			local value = player:GetAttribute("Coins")
			if type(value) == "number" then counter:Set(value) end
		end)
	BEHAVIOR   Uses ease-out-cubic interpolation from the currently displayed value, so retargeting
	           mid-roll stays smooth. One RenderStepped connection exists only while rolling. The pop uses a
	           UIScale child (created if missing) and only plays on increases.
	ERRORS     Non-finite values are ignored.
	LIMITS     Display only: the server value is the truth. Formatter output length can change the label size.
	GENRES     simulators, tycoons, incremental, any game with currency
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

local AnimatedCounter = {}
AnimatedCounter.__index = AnimatedCounter

export type Config = {
	duration: number?,
	formatter: ((n: number) -> string)?,
	prefix: string?,
	popScale: number?,
	reducedMotion: (() -> boolean)?,
}

type Fields = {
	_label: TextLabel,
	_config: Config,
	_displayed: number,
	_from: number,
	_to: number,
	_elapsed: number,
	_connection: RBXScriptConnection?,
	_base: number,
	_owned: boolean,
	_uiScale: UIScale,
	_popTween: Tween?,
	_destroyed: boolean,
}
export type AnimatedCounter = typeof(setmetatable({} :: Fields, AnimatedCounter))

local MAX_STEP_DT = 0.1

local function isFinite(value: any): boolean
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function defaultFormat(n: number): string
	local rounded = math.floor(math.abs(n) + 0.5)
	if rounded == 0 then
		return "0"
	end
	local digits = string.format("%.0f", rounded)
	local formatted = string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")))
	formatted = string.gsub(formatted, "^,", "")
	return (if n < 0 then "-" else "") .. formatted
end

function AnimatedCounter.new(label: TextLabel, config: Config?): AnimatedCounter
	local cfg: Config = config or {}
	if cfg.duration ~= nil then
		assert(isFinite(cfg.duration) and cfg.duration >= 0, "duration must be finite and >= 0")
	end
	if cfg.popScale ~= nil then
		assert(isFinite(cfg.popScale) and cfg.popScale > 0, "popScale must be finite and > 0")
	end
	local uiScale = label:FindFirstChildOfClass("UIScale")
	local owned = uiScale == nil
	if uiScale == nil then
		local created = Instance.new("UIScale")
		created.Parent = label
		uiScale = created
	end
	local fields: Fields = {
		_label = label,
		_config = cfg,
		_displayed = 0,
		_from = 0,
		_to = 0,
		_elapsed = 0,
		_connection = nil,
		_base = (uiScale :: UIScale).Scale,
		_owned = owned,
		_uiScale = uiScale :: UIScale,
		_popTween = nil,
		_destroyed = false,
	}
	local self = setmetatable(fields, AnimatedCounter)
	self:Set(0, true)
	return self
end

local function render(self: AnimatedCounter)
	local format = self._config.formatter or defaultFormat
	self._label.Text = (self._config.prefix or "") .. format(self._displayed)
end

local function reduced(self: AnimatedCounter): boolean
	local custom = self._config.reducedMotion
	if custom then
		return custom()
	end
	return GuiService.ReducedMotionEnabled
end

local function pop(self: AnimatedCounter)
	local scale = if self._config.popScale == nil then 1.12 else self._config.popScale
	if scale == 1 or reduced(self) then
		return
	end
	if self._popTween then
		self._popTween:Cancel()
	end
	self._uiScale.Scale = self._base * scale
	local tween = TweenService:Create(
		self._uiScale,
		TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Scale = self._base }
	)
	self._popTween = tween
	tween:Play()
end

function AnimatedCounter.Set(self: AnimatedCounter, value: number, instant: boolean?)
	if self._destroyed or not isFinite(value) then
		return
	end
	local duration = if self._config.duration == nil then 0.45 else self._config.duration
	local increased = value > self._to
	if instant or reduced(self) or duration <= 0 then
		if self._popTween then
			self._popTween:Cancel()
			self._popTween = nil
		end
		self._uiScale.Scale = self._base
		if self._connection then
			self._connection:Disconnect()
			self._connection = nil
		end
		self._displayed = value
		self._from = value
		self._to = value
		render(self)
		return
	end
	if self._connection == nil and value == self._displayed and value == self._to then
		return
	end
	self._from = self._displayed
	self._to = value
	self._elapsed = 0
	if increased then
		pop(self)
	end
	if self._connection then
		return
	end
	self._connection = RunService.RenderStepped:Connect(function(dt: number)
		if self._destroyed then
			return
		end
		local activeDuration = if self._config.duration == nil then 0.45 else self._config.duration
		if reduced(self) or activeDuration <= 0 then
			self:Set(self._to, true)
			return
		end
		local step = if dt == dt and dt > 0 then math.min(dt, MAX_STEP_DT) else 0
		self._elapsed += step
		local alpha = math.clamp(self._elapsed / activeDuration, 0, 1)
		local eased = 1 - (1 - alpha) ^ 3
		self._displayed = self._from + (self._to - self._from) * eased
		if alpha >= 1 then
			self._displayed = self._to
			local connection = self._connection
			self._connection = nil
			if connection then
				connection:Disconnect()
			end
		end
		render(self)
	end)
end

function AnimatedCounter.GetDisplayed(self: AnimatedCounter): number
	return self._displayed
end

function AnimatedCounter.Destroy(self: AnimatedCounter)
	if self._destroyed then
		return
	end
	self._destroyed = true
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
	if self._popTween then
		self._popTween:Cancel()
		self._popTween = nil
	end
	if self._owned then
		self._uiScale:Destroy()
	else
		self._uiScale.Scale = self._base
	end
end

return AnimatedCounter
