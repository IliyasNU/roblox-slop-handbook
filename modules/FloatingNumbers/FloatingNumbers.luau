--!strict
--[[
	FloatingNumbers: pooled, merging world-space number popups ("+125", "-40", "CRIT 900") on the client.

	PURPOSE    The most effective reward feedback in simulators and RPGs, without creating Instances per hit.
	API
		FloatingNumbers.new(config: Config?): FloatingNumbers
		numbers:Spawn(position: Vector3, amount: number, style: Style?)
		numbers:GetActiveCount(): number
		numbers:Destroy()
	CONFIG
		maxActive: number?           -- hard cap on visible popups (default 12); the oldest is recycled
		mergeWindow: number?         -- seconds in which popups with the same mergeKey add up (default 0.35)
		lifetime: number?            -- seconds on screen (default 0.9)
		rise: number?                -- studs to rise (default 3)
		baseSize: UDim2?             -- BillboardGui size at scale 1 (default UDim2.fromScale(4.5, 1.35) in studs)
		formatter: ((n: number) -> string)?  -- default: compact formatting such as 1.2K
		font: Enum.Font?             -- default FredokaOne
		reducedMotion: (() -> boolean)?      -- default GuiService.ReducedMotionEnabled (no rise, no pop)
	STYLE
		{ color: Color3?, prefix: string?, scale: number?, mergeKey: string? }
	USAGE (LocalScript)
		local numbers = FloatingNumbers.new({ maxActive = 10 })
		rewardRemote.OnClientEvent:Connect(function(position, amount)
			numbers:Spawn(position, amount, { prefix = "+", color = Color3.fromRGB(255, 220, 70), mergeKey = "coins" })
		end)
	BEHAVIOR   Popups with the same mergeKey inside mergeWindow update one label instead of stacking.
	           Each popup pops in with overshoot, rises, then fades on a single RenderStepped connection
	           (disconnected automatically when idle) without allocating Tween or Part instances per hit.
	           Anchors are local Attachments parented to workspace.Terrain.
	ERRORS     Invalid config raises at construction. Non-finite amounts and calls after Destroy are ignored.
	LIMITS     Client-only. Keep counts low on mobile (see docs/engineering/performance-mobile.md).
	GENRES     simulators, tycoons, RPG, fighting, destruction
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local FloatingNumbers = {}
FloatingNumbers.__index = FloatingNumbers

export type Config = {
	maxActive: number?,
	mergeWindow: number?,
	lifetime: number?,
	rise: number?,
	baseSize: UDim2?,
	formatter: ((n: number) -> string)?,
	font: Enum.Font?,
	reducedMotion: (() -> boolean)?,
}
export type Style = { color: Color3?, prefix: string?, scale: number?, mergeKey: string? }

type Popup = {
	anchor: Attachment,
	gui: BillboardGui,
	label: TextLabel,
	stroke: UIStroke,
	uiScale: UIScale,
	amount: number,
	mergeKey: string?,
	spawnedAt: number,
	elapsed: number,
	lifetime: number,
	rise: number,
	reduced: boolean,
}

type Fields = {
	_config: Config,
	_baseSize: UDim2,
	_free: { Popup },
	_active: { Popup },
	_stepConnection: RBXScriptConnection?,
	_destroyed: boolean,
}
export type FloatingNumbers = typeof(setmetatable({} :: Fields, FloatingNumbers))

local DEFAULT_BASE_SIZE = UDim2.fromScale(4.5, 1.35)
local POP_DURATION = 0.18
local FADE_START = 0.6
local MAX_STEP_DT = 0.1

local function isFinite(value: any): boolean
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function scaleUDim2(size: UDim2, factor: number): UDim2
	return UDim2.new(
		size.X.Scale * factor,
		math.round(size.X.Offset * factor),
		size.Y.Scale * factor,
		math.round(size.Y.Offset * factor)
	)
end

local function easeOutBack(t: number): number
	local c1 = 1.70158
	local c3 = c1 + 1
	local p = t - 1
	return 1 + c3 * p * p * p + c1 * p * p
end

local function defaultFormat(n: number): string
	if n == 0 then
		return "0"
	end
	local abs = math.abs(n)
	local sign = if n < 0 then "-" else ""
	local suffixes = { "", "K", "M", "B", "T" }
	local tier = 1
	while abs >= 1000 and tier < #suffixes do
		abs /= 1000
		tier += 1
	end
	local rounded = if tier == 1 then math.floor(abs + 0.5) else math.floor(abs * 10 + 0.5) / 10
	if rounded >= 1000 and tier < #suffixes then
		rounded /= 1000
		tier += 1
	end
	if rounded == 0 then
		return "0"
	end
	local text = if tier == 1 then tostring(math.floor(rounded + 0.5)) else string.format("%.1f", rounded)
	text = string.gsub(text, "%.0$", "")
	return sign .. text .. suffixes[tier]
end

function FloatingNumbers.new(config: Config?): FloatingNumbers
	local cfg: Config = config or {}
	local limit = if cfg.maxActive == nil then 12 else cfg.maxActive
	assert(isFinite(limit) and limit >= 1 and limit % 1 == 0, "invalid popup limit")
	if cfg.lifetime ~= nil then
		assert(isFinite(cfg.lifetime) and cfg.lifetime > 0, "invalid lifetime")
	end
	if cfg.mergeWindow ~= nil then
		assert(isFinite(cfg.mergeWindow) and cfg.mergeWindow >= 0, "invalid mergeWindow")
	end
	if cfg.rise ~= nil then
		assert(isFinite(cfg.rise), "invalid rise")
	end
	local fields: Fields = {
		_config = cfg,
		_baseSize = cfg.baseSize or DEFAULT_BASE_SIZE,
		_free = {},
		_active = {},
		_stepConnection = nil,
		_destroyed = false,
	}
	return setmetatable(fields, FloatingNumbers)
end

local function makePopup(self: FloatingNumbers): Popup
	local anchor = Instance.new("Attachment")
	anchor.Name = "FloatingNumberAnchor"

	local gui = Instance.new("BillboardGui")
	gui.Size = self._baseSize
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.MaxDistance = 120
	gui.Enabled = false
	gui.Adornee = anchor
	gui.Parent = anchor

	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = self._config.font or Enum.Font.FredokaOne
	label.TextScaled = true
	label.Parent = gui

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = Color3.new(0, 0, 0)
	stroke.Parent = label

	local uiScale = Instance.new("UIScale")
	uiScale.Parent = label

	anchor.Parent = workspace.Terrain
	return {
		anchor = anchor,
		gui = gui,
		label = label,
		stroke = stroke,
		uiScale = uiScale,
		amount = 0,
		mergeKey = nil,
		spawnedAt = 0,
		elapsed = 0,
		lifetime = 0.9,
		rise = 3,
		reduced = false,
	}
end

local function stopLoopIfIdle(self: FloatingNumbers)
	if #self._active == 0 and self._stepConnection ~= nil then
		self._stepConnection:Disconnect()
		self._stepConnection = nil
	end
end

local function releaseAt(self: FloatingNumbers, index: number)
	local popup = table.remove(self._active, index)
	if popup == nil then
		return
	end
	popup.gui.Enabled = false
	popup.mergeKey = nil
	table.insert(self._free, popup)
end

local function applyFrame(popup: Popup)
	local progress = math.clamp(popup.elapsed / popup.lifetime, 0, 1)
	if popup.reduced then
		popup.uiScale.Scale = 1
		popup.gui.StudsOffsetWorldSpace = Vector3.zero
	else
		local popT = math.clamp(popup.elapsed / POP_DURATION, 0, 1)
		popup.uiScale.Scale = 0.6 + 0.4 * easeOutBack(popT)
		local riseT = 1 - (1 - progress) * (1 - progress)
		popup.gui.StudsOffsetWorldSpace = Vector3.new(0, popup.rise * riseT, 0)
	end
	if progress > FADE_START then
		local fadeT = math.clamp((progress - FADE_START) / (1 - FADE_START), 0, 1)
		local alpha = fadeT * fadeT
		popup.label.TextTransparency = alpha
		popup.stroke.Transparency = alpha
	else
		popup.label.TextTransparency = 0
		popup.stroke.Transparency = 0
	end
end

local function ensureLoop(self: FloatingNumbers)
	if self._stepConnection ~= nil or self._destroyed then
		return
	end
	self._stepConnection = RunService.RenderStepped:Connect(function(dt: number)
		if self._destroyed then
			stopLoopIfIdle(self)
			return
		end
		local step = if dt == dt and dt > 0 then math.min(dt, MAX_STEP_DT) else 0
		for index = #self._active, 1, -1 do
			local popup = self._active[index]
			popup.elapsed += step
			if popup.elapsed >= popup.lifetime then
				releaseAt(self, index)
			else
				applyFrame(popup)
			end
		end
		stopLoopIfIdle(self)
	end)
end

local function startAnimation(self: FloatingNumbers, popup: Popup)
	local cfg = self._config
	popup.elapsed = 0
	popup.lifetime = cfg.lifetime or 0.9
	popup.rise = if cfg.rise == nil then 3 else cfg.rise
	popup.reduced = if cfg.reducedMotion then cfg.reducedMotion() else GuiService.ReducedMotionEnabled
	popup.gui.Enabled = true
	applyFrame(popup)
	ensureLoop(self)
end

function FloatingNumbers.Spawn(self: FloatingNumbers, position: Vector3, amount: number, style: Style?)
	if self._destroyed then
		return
	end
	if not isFinite(amount) then
		return
	end
	local cfg = self._config
	local st: Style = style or {}
	local scaleFactor = if st.scale ~= nil and isFinite(st.scale) and st.scale > 0 then st.scale else 1
	local now = os.clock()
	local format = cfg.formatter or defaultFormat
	local mergeWindow = if cfg.mergeWindow == nil then 0.35 else cfg.mergeWindow

	if st.mergeKey then
		for _, popup in self._active do
			if popup.mergeKey == st.mergeKey and now - popup.spawnedAt <= mergeWindow then
				popup.anchor.WorldPosition = position
				popup.gui.Size = scaleUDim2(self._baseSize, scaleFactor)
				popup.label.TextColor3 = st.color or Color3.new(1, 1, 1)
				popup.amount += amount
				popup.spawnedAt = now
				popup.label.Text = (st.prefix or "") .. format(popup.amount)
				startAnimation(self, popup)
				return
			end
		end
	end

	local popup = table.remove(self._free)
	if popup == nil then
		if #self._active >= (cfg.maxActive or 12) then
			local oldest = table.remove(self._active, 1)
			assert(oldest, "missing active popup")
			popup = oldest
		else
			popup = makePopup(self)
		end
	end
	local chosen = popup :: Popup
	chosen.amount = amount
	chosen.mergeKey = st.mergeKey
	chosen.spawnedAt = now
	chosen.anchor.WorldPosition = position + Vector3.new((math.random() - 0.5) * 1.2, 0, (math.random() - 0.5) * 1.2)
	chosen.label.Text = (st.prefix or "") .. format(amount)
	chosen.label.TextColor3 = st.color or Color3.fromRGB(255, 255, 255)
	chosen.gui.Size = scaleUDim2(self._baseSize, scaleFactor)
	table.insert(self._active, chosen)
	startAnimation(self, chosen)
end

function FloatingNumbers.GetActiveCount(self: FloatingNumbers): number
	return #self._active
end

function FloatingNumbers.Destroy(self: FloatingNumbers)
	if self._destroyed then
		return
	end
	self._destroyed = true
	if self._stepConnection ~= nil then
		self._stepConnection:Disconnect()
		self._stepConnection = nil
	end
	for _, popup in self._active do
		popup.anchor:Destroy()
	end
	for _, popup in self._free do
		popup.anchor:Destroy()
	end
	table.clear(self._active)
	table.clear(self._free)
end

return FloatingNumbers
