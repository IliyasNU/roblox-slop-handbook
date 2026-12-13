--!strict
--[[
	FloatingNumbers: pooled, merging world-space number popups ("+125", "-40", "CRIT 900") on the client.

	PURPOSE    The most effective reward feedback in simulators and RPGs, without creating Instances per hit.
	API
		FloatingNumbers.new(config: Config?): FloatingNumbers
		numbers:Spawn(position: Vector3, amount: number, style: Style?)
		numbers:Destroy()
	CONFIG
		maxActive: number?           -- hard cap on visible popups (default 12); the oldest is recycled
		mergeWindow: number?         -- seconds in which popups with the same mergeKey add up (default 0.35)
		lifetime: number?            -- seconds on screen (default 0.9)
		rise: number?                -- studs to rise (default 3)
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
	           Each popup pops in with overshoot, rises, then fades. Anchors are invisible, anchored,
	           non-colliding parts created locally (not replicated).
	ERRORS     Non-finite amounts are ignored.
	LIMITS     Client-only. Keep counts low on mobile (see engineering/performance-mobile.md).
	GENRES     simulators, tycoons, RPG, fighting, destruction
	VERIFIED   EXPERIMENTAL. See AUDIT.md for per-environment evidence and limitations.
]]

local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

local FloatingNumbers = {}
FloatingNumbers.__index = FloatingNumbers

export type Config = {
	maxActive: number?,
	mergeWindow: number?,
	lifetime: number?,
	rise: number?,
	formatter: ((n: number) -> string)?,
	font: Enum.Font?,
	reducedMotion: (() -> boolean)?,
}
export type Style = { color: Color3?, prefix: string?, scale: number?, mergeKey: string? }

type Popup = {
	anchor: Part,
	gui: BillboardGui,
	label: TextLabel,
	stroke: UIStroke,
	uiScale: UIScale,
	amount: number,
	mergeKey: string?,
	spawnedAt: number,
	token: number,
	tweens: { Tween },
}

type Fields = {
	_config: Config,
	_folder: Folder,
	_free: { Popup },
	_active: { Popup },
}
export type FloatingNumbers = typeof(setmetatable({} :: Fields, FloatingNumbers))

local function defaultFormat(n: number): string
	local abs = math.abs(n)
	local sign = if n < 0 then "-" else ""
	local suffixes = { "", "K", "M", "B", "T" }
	local tier = 1
	while abs >= 1000 and tier < #suffixes do
		abs /= 1000
		tier += 1
	end
	local text = if tier == 1 then tostring(math.floor(abs + 0.5)) else string.format("%.1f", abs)
	text = string.gsub(text, "%.0$", "")
	return sign .. text .. suffixes[tier]
end

function FloatingNumbers.new(config: Config?): FloatingNumbers
	local limit = if config then config.maxActive or 12 else 12
	assert(limit >= 1 and limit % 1 == 0, "invalid popup limit")
	if config and config.lifetime then
		assert(config.lifetime > 0 and config.lifetime < math.huge, "invalid lifetime")
	end
	local folder = Instance.new("Folder")
	folder.Name = "FloatingNumbers"
	folder.Parent = workspace
	local fields: Fields = { _config = config or {}, _folder = folder, _free = {}, _active = {} }
	return setmetatable(fields, FloatingNumbers)
end

local function makePopup(self: FloatingNumbers): Popup
	local anchor = Instance.new("Part")
	anchor.Name = "FloatingNumberAnchor"
	anchor.Size = Vector3.new(0.1, 0.1, 0.1)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CastShadow = false

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(200, 60)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.MaxDistance = 120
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

	anchor.Parent = self._folder
	return {
		anchor = anchor,
		gui = gui,
		label = label,
		stroke = stroke,
		uiScale = uiScale,
		amount = 0,
		mergeKey = nil,
		spawnedAt = 0,
		token = 0,
		tweens = {},
	}
end

local function cancelTweens(popup: Popup)
	for _, tween in popup.tweens do
		tween:Cancel()
	end
	table.clear(popup.tweens)
end

local function release(self: FloatingNumbers, popup: Popup)
	cancelTweens(popup)
	local index = table.find(self._active, popup)
	if index then
		table.remove(self._active, index)
	end
	popup.gui.Enabled = false
	popup.mergeKey = nil
	table.insert(self._free, popup)
end

local function play(popup: Popup, tween: Tween)
	table.insert(popup.tweens, tween)
	tween:Play()
end

local function animate(self: FloatingNumbers, popup: Popup)
	local cfg = self._config
	local lifetime = cfg.lifetime or 0.9
	local reduced = if cfg.reducedMotion then cfg.reducedMotion() else GuiService.ReducedMotionEnabled
	popup.token += 1
	cancelTweens(popup)
	local token = popup.token

	popup.label.TextTransparency = 0
	popup.stroke.Transparency = 0
	popup.gui.StudsOffsetWorldSpace = Vector3.zero
	popup.gui.Enabled = true

	if reduced then
		popup.uiScale.Scale = 1
	else
		popup.uiScale.Scale = 0.6
		play(
			popup,
			TweenService:Create(
				popup.uiScale,
				TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Scale = 1 }
			)
		)
		play(
			popup,
			TweenService:Create(popup.gui, TweenInfo.new(lifetime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				StudsOffsetWorldSpace = Vector3.new(0, cfg.rise or 3, 0),
			})
		)
	end
	local fadeInfo =
		TweenInfo.new(lifetime * 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, lifetime * 0.6)
	play(popup, TweenService:Create(popup.label, fadeInfo, { TextTransparency = 1 }))
	local strokeFade = TweenService:Create(popup.stroke, fadeInfo, { Transparency = 1 })
	play(popup, strokeFade)
	strokeFade.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed and popup.token == token then
			release(self, popup)
		end
	end)
end

function FloatingNumbers.Spawn(self: FloatingNumbers, position: Vector3, amount: number, style: Style?)
	if amount ~= amount or amount == math.huge or amount == -math.huge then
		return
	end
	local cfg = self._config
	local st: Style = style or {}
	local now = os.clock()
	local format = cfg.formatter or defaultFormat

	if st.mergeKey then
		for _, popup in self._active do
			if popup.mergeKey == st.mergeKey and now - popup.spawnedAt <= (cfg.mergeWindow or 0.35) then
				popup.anchor.Position = position
				popup.gui.Size = UDim2.fromOffset(200 * (st.scale or 1), 60 * (st.scale or 1))
				popup.label.TextColor3 = st.color or Color3.new(1, 1, 1)
				popup.amount += amount
				popup.spawnedAt = now
				popup.label.Text = (st.prefix or "") .. format(popup.amount)
				animate(self, popup)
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
	chosen.anchor.CFrame =
		CFrame.new(position + Vector3.new((math.random() - 0.5) * 1.2, 0, (math.random() - 0.5) * 1.2))
	chosen.label.Text = (st.prefix or "") .. format(amount)
	chosen.label.TextColor3 = st.color or Color3.fromRGB(255, 255, 255)
	chosen.gui.Size = UDim2.fromOffset(200 * (st.scale or 1), 60 * (st.scale or 1))
	table.insert(self._active, chosen)
	animate(self, chosen)
end

function FloatingNumbers.Destroy(self: FloatingNumbers)
	for _, popup in self._active do
		popup.token += 1
		cancelTweens(popup)
	end
	self._active = {}
	self._free = {}
	self._folder:Destroy()
end

return FloatingNumbers
