--!strict
--[[
	ButtonFeedback: hover, press and release juice for any GuiButton (client).

	PURPOSE    Every button should react: grow on hover or gamepad selection, squash on press, spring back
	           on release, and click with a slightly varied pitch.
	API
		ButtonFeedback.attach(button: GuiButton, config: Config?): () -> ()   -- returns a detach function
	CONFIG
		hoverScale: number?     -- default 1.06
		pressScale: number?     -- default 0.92
		sound: Sound?           -- played on activation, via SoundService:PlayLocalSound
		pitchJitter: number?    -- +/- PlaybackSpeed variation (default 0.06)
		reducedMotion: (() -> boolean)?  -- default GuiService.ReducedMotionEnabled (no scaling)
	USAGE (LocalScript)
		for _, button in shopFrame:GetDescendants() do
			if button:IsA("GuiButton") then
				ButtonFeedback.attach(button, { sound = clickSound })
			end
		end
	BEHAVIOR   Uses a UIScale child (created if missing) so layouts do not shift. Hover also responds to
	           gamepad selection (SelectionGained and SelectionLost). Release overshoots slightly (Back easing).
	ERRORS     Attaching twice to one button attaches twice; call the returned detach function first.
	LIMITS     Touch devices have no hover; press and release still work.
	GENRES     all UI
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local GuiService = game:GetService("GuiService")

local ButtonFeedback = {}

export type Config = {
	hoverScale: number?,
	pressScale: number?,
	sound: Sound?,
	pitchJitter: number?,
	reducedMotion: (() -> boolean)?,
}

local function isFinite(value: any): boolean
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

function ButtonFeedback.attach(button: GuiButton, config: Config?): () -> ()
	local cfg: Config = config or {}
	local hoverScale = if cfg.hoverScale == nil then 1.06 else cfg.hoverScale
	local pressScale = if cfg.pressScale == nil then 0.92 else cfg.pressScale
	local pitchJitter = if cfg.pitchJitter == nil then 0.06 else cfg.pitchJitter
	assert(isFinite(hoverScale) and hoverScale > 0, "hoverScale must be finite and > 0")
	assert(isFinite(pressScale) and pressScale > 0, "pressScale must be finite and > 0")
	assert(isFinite(pitchJitter) and pitchJitter >= 0, "pitchJitter must be finite and >= 0")

	local uiScale = button:FindFirstChildOfClass("UIScale")
	local owned = uiScale == nil
	if uiScale == nil then
		local created = Instance.new("UIScale")
		created.Parent = button
		uiScale = created
	end
	local scaleObject = uiScale :: UIScale
	local base = scaleObject.Scale
	local hovered = false
	local pressed = false
	local detached = false
	local current: Tween? = nil
	local connections: { RBXScriptConnection } = {}

	local function reduced(): boolean
		if cfg.reducedMotion then
			return cfg.reducedMotion()
		end
		return GuiService.ReducedMotionEnabled
	end

	local function tweenTo(scale: number, duration: number, style: Enum.EasingStyle)
		if current then
			current:Cancel()
			current = nil
		end
		if reduced() then
			scaleObject.Scale = base
			return
		end
		local tween = TweenService:Create(
			scaleObject,
			TweenInfo.new(duration, style, Enum.EasingDirection.Out),
			{ Scale = base * scale }
		)
		current = tween
		tween:Play()
	end

	local function resting(): number
		return if hovered then hoverScale else 1
	end

	local function onEnter()
		hovered = true
		if not pressed then
			tweenTo(resting(), 0.12, Enum.EasingStyle.Quad)
		end
	end

	local function onLeave()
		hovered = false
		pressed = false
		tweenTo(1, 0.12, Enum.EasingStyle.Quad)
	end

	local function onDown()
		pressed = true
		tweenTo(pressScale, 0.06, Enum.EasingStyle.Quad)
	end

	local function onUp()
		if not pressed then
			return
		end
		pressed = false
		tweenTo(resting(), 0.28, Enum.EasingStyle.Back)
	end

	local function onInputBegan(input: InputObject)
		if input.KeyCode == Enum.KeyCode.ButtonA then
			onDown()
		end
	end

	local function onInputEnded(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1
			or input.KeyCode == Enum.KeyCode.ButtonA
		then
			onUp()
		end
	end

	local function onActivated()
		local sound = cfg.sound
		if sound and sound.SoundId ~= "" then
			local speed = sound.PlaybackSpeed
			local nextSpeed = math.max(0.05, speed * (1 + (math.random() * 2 - 1) * pitchJitter))
			sound.PlaybackSpeed = nextSpeed
			pcall(function()
				SoundService:PlayLocalSound(sound)
				return true
			end)
			sound.PlaybackSpeed = speed
		end
	end

	table.insert(connections, button.MouseEnter:Connect(onEnter))
	table.insert(connections, button.MouseLeave:Connect(onLeave))
	table.insert(connections, button.SelectionGained:Connect(onEnter))
	table.insert(connections, button.SelectionLost:Connect(onLeave))
	table.insert(connections, button.MouseButton1Down:Connect(onDown))
	table.insert(connections, button.MouseButton1Up:Connect(onUp))
	table.insert(connections, button.InputBegan:Connect(onInputBegan))
	table.insert(connections, button.InputEnded:Connect(onInputEnded))
	table.insert(connections, button.Activated:Connect(onActivated))

	return function()
		if detached then
			return
		end
		detached = true
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		if current then
			current:Cancel()
			current = nil
		end
		if owned then
			scaleObject:Destroy()
		else
			scaleObject.Scale = base
		end
	end
end

return ButtonFeedback
