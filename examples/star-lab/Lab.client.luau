-- Local visual regression fixture. The scene, camera and HUD belong to this place only.
local run = game:GetService("RunService")
assert(game.PlaceId == 0 and run:IsStudio() and workspace:WaitForChild("HandbookAuditOnly"), "Lab only")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local player = Players.LocalPlayer
local storage = game:GetService("ReplicatedStorage")
local remote = storage:WaitForChild("Harvest")
local m = storage.Modules
local life = require(m.Cleanup.Cleanup).new()
local camera = workspace.CurrentCamera
local rgb = Color3.fromRGB
local navy = rgb(20, 20, 61)
local mint = rgb(100, 255, 214)
local gold = rgb(255, 216, 84)
local sky = game:GetService("Lighting")
sky.ClockTime = 0
sky.Ambient = rgb(138, 128, 202)
sky.OutdoorAmbient = sky.Ambient
local scene = life:Add(Instance.new("Folder"))
scene.Name = "StarLab"
scene.Parent = workspace
local function block(size, cf, color, glow)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.Parent = scene
	return p
end
local vec = Vector3.new
local cf = CFrame.new
local rng = Random.new(17)
block(vec(120, 80, 1), cf(0, 3, -18), rgb(35, 27, 87), false)
for _ = 1, 115 do
	local w = rng:NextNumber(0.035, 0.14)
	block(vec(w, w, w), cf(rng:NextNumber(-27, 27), rng:NextNumber(-12, 18), -15), rgb(173, 200, 255), true)
end
for i = -15, 15 do
	local h = rng:NextNumber(3, 12)
	block(vec(2, h, 3), cf(i * 2, -6, -10) * CFrame.Angles(0, 0.5, 0), rgb(58, 48, 118), false)
end
for i = 0, 2 do
	local d = 8 - i * 0.65
	local disc = block(
		vec(0.35, d, d),
		cf(0, 0.35 * i, 0) * CFrame.Angles(0, 0, math.pi / 2),
		if i == 1 then mint else rgb(74, 61, 159),
		i == 1
	)
	disc.Shape = Enum.PartType.Cylinder
end
local crystal = block(vec(2, 2, 2), cf(0, 3.25, 0), mint, false)
local light = Instance.new("PointLight")
light.Color = mint
light.Range = 9
light.Brightness = 2
light.Parent = crystal
local ring = {}
for i = 1, 12 do
	local a = math.pi * i / 6
	ring[i] = block(vec(0.17, 0.17, 0.17), cf(2.6 * math.cos(a), 3.25 + 2.6 * math.sin(a), -1), gold, true)
end
local pool = life:Add(require(m.ObjectPool.ObjectPool).new({
	max = 16,
	create = function()
		return block(vec(0.1, 0.1, 0.1), cf(), gold, true)
	end,
	reset = function(p)
		p.Transparency = 1
	end,
}))
pool:Prewarm(8)
local force = false
local function reduced()
	return force or GuiService.ReducedMotionEnabled
end
local shake = life:Add(require(m.CameraShake.CameraShake).new({
	reducedMotion = reduced,
	reducedMotionScale = 0,
	maxOffset = 0.38,
	maxRollDegrees = 1.4,
}))
local popups = life:Add(
	require(m.FloatingNumbers.FloatingNumbers).new({ maxActive = 3, lifetime = 1.25, reducedMotion = reduced })
)
local pulse = require(m.Spring.Spring).new(1, { frequency = 4.5, damping = 0.56 })
local hud = life:Add(Instance.new("ScreenGui"))
hud.Name = "LabHUD"
hud.ResetOnSpawn = false
hud.Parent = player:WaitForChild("PlayerGui")
local function badge(b: GuiObject, name: string, text: string, y: number, w: number, h: number, bg: Color3, fg: Color3)
	b.Name = name
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromScale(0.5, y)
	b.Size = UDim2.new(w, 0, 0, h)
	if b:IsA("TextButton") then
		b.AutoButtonColor = false
		b.Font = Enum.Font.FredokaOne
		b.TextColor3 = fg
		b.TextScaled = true
		b.Text = text
	elseif b:IsA("TextLabel") then
		b.Font = Enum.Font.FredokaOne
		b.TextColor3 = fg
		b.TextScaled = true
		b.Text = text
	end
	b.BackgroundColor3 = bg
	local size = Instance.new("UISizeConstraint")
	size.MaxSize = Vector2.new(310, h)
	size.Parent = b
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = pad.PaddingTop
	pad.PaddingLeft = UDim.new(0, 14)
	pad.PaddingRight = pad.PaddingLeft
	pad.Parent = b
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 15)
	c.Parent = b
	local outline = Instance.new("UIStroke")
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outline.Thickness = 3
	outline.Color = if b:IsA("TextButton") then navy else gold
	outline.Parent = b
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), rgb(223, 209, 251))
	gradient.Rotation = 90
	gradient.Parent = b
	if b:IsA("TextButton") then
		life:Add(require(m.ButtonFeedback.ButtonFeedback).attach(b, { reducedMotion = reduced }))
	end
	b.Parent = hud
end
local total = Instance.new("TextLabel")
badge(total, "Total", "", 0.12, 0.58, 48, navy, gold)
local collect = Instance.new("TextButton")
badge(collect, "Collect", "COLLECT", 0.74, 0.6, 54, mint, navy)
local motion = Instance.new("TextButton")
badge(motion, "Motion", "", 0.91, 0.55, 44, rgb(233, 224, 255), navy)
local function layout()
	-- Keep interactive buttons clear of Roblox's standard touch thumbstick (bottom-left) and jump (bottom-right) zones.
	-- Note: Audit.server.luau disables CharacterAutoLoads, so those touch overlays do not render in this fixture.
	local wide = hud.AbsoluteSize.Y < 450 and hud.AbsoluteSize.X > hud.AbsoluteSize.Y * 1.42
	if wide then
		-- Leave space for the full counter pulse and simultaneous button hover.
		total.Position = UDim2.fromScale(0.40, 0.14)
		total.Size = UDim2.new(0.46, 0, 0, 48)
		collect.Position = UDim2.fromScale(0.5, 0.80)
		collect.Size = UDim2.new(0.28, 0, 0, 50)
		motion.Position = UDim2.fromScale(0.84, 0.14)
		motion.Size = UDim2.new(0.24, 0, 0, 44)
	else
		total.Position = UDim2.fromScale(0.5, 0.12)
		total.Size = UDim2.new(0.58, 0, 0, 48)
		collect.Position = UDim2.fromScale(0.5, 0.74)
		collect.Size = UDim2.new(0.6, 0, 0, 54)
		motion.Position = UDim2.fromScale(0.5, 0.91)
		motion.Size = UDim2.new(0.55, 0, 0, 44)
	end
end
layout()
life:Connect(hud:GetPropertyChangedSignal("AbsoluteSize"), layout)
local counter =
	life:Add(require(m.AnimatedCounter.AnimatedCounter).new(total, { prefix = "STARS   ", reducedMotion = reduced }))
-- Compare actual bounds at peak pulse and hover, including both border strokes.
if hud.AbsoluteSize.Y < 450 and hud.AbsoluteSize.X > hud.AbsoluteSize.Y * 1.42 then
	local counterScale = total:FindFirstChildOfClass("UIScale")
	local motionScale = motion:FindFirstChildOfClass("UIScale")
	assert(counterScale and motionScale, "Expected both feedback scales")
	counterScale.Scale = 1.12
	motionScale.Scale = 1.06
	run.RenderStepped:Wait()
	local gap = motion.AbsolutePosition.X - total.AbsolutePosition.X - total.AbsoluteSize.X
	counterScale.Scale = 1
	motionScale.Scale = 1
	assert(gap >= 8, "counter overlaps motion control during pulse")
end
local function redraw()
	motion.Text = if reduced() then "Motion: low" else "Motion: full"
	if reduced() then
		pulse:Snap(1)
		shake:Stop()
	end
end
redraw()
life:Connect(motion.Activated, function()
	force = not force
	redraw()
end)
life:Connect(GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"), redraw)
life:Connect(collect.Activated, function()
	remote:FireServer("collect")
end)
local sparks = {}
local time = 0
local angle = 0
life:Connect(remote.OnClientEvent, function(balance, delta)
	counter:Set(balance)
	hud:SetAttribute("Balance", balance)
	popups:Spawn(vec(0, 3.25, 1.5), delta, { mergeKey = "Stars", prefix = "+", color = gold, scale = 0.78 })
	if reduced() then
		return
	end
	pulse:Impulse(13)
	shake:AddTrauma(0.64)
	for i = 1, 8 do
		local p = pool:Acquire()
		if not p then
			break
		end
		p.Transparency = 0
		local a = math.pi * i / 4
		sparks[p] = { dir = vec(math.cos(a), math.sin(a), 0.1), start = time }
	end
end)
camera.CameraType = Enum.CameraType.Scriptable
camera.FieldOfView = 44
life:Connect(run.RenderStepped, function(dt)
	time += dt
	local low = reduced()
	if not low then
		angle += dt * 0.65
	end
	local scale = pulse:Step(dt)
	local dist = math.max(16, 11 * camera.ViewportSize.Y / math.max(camera.ViewportSize.X, 1))
	camera.CFrame = CFrame.lookAt(vec(0, 3.25 + 0.17 * dist, dist), vec(0, 3.25, 0)) * shake:Update(dt)
	crystal.Size = vec(2 / math.sqrt(scale), 2 * scale, 2 / math.sqrt(scale))
	crystal.CFrame = cf(0, 3.25 + 0.14 * math.sin(angle * 3), 0)
		* CFrame.Angles(0, angle, 0.785)
		* CFrame.Angles(0.615, 0, 0)
	for p, burst in sparks do
		local a = math.min((time - burst.start) / 0.52, 1)
		if a >= 1 or low then
			sparks[p] = nil
			pool:Release(p)
		else
			p.Size = vec(0.22, 0.46, 0.22) * (1 - a)
			p.CFrame = cf(crystal.Position + burst.dir * (1 + 3 * a)) * CFrame.Angles(0, 0, 6 * a)
		end
	end
end)
-- One-shot checks on disposable objects. Leave the interactive HUD intact.
local fixture = Instance.new("TextButton")
local scale = Instance.new("UIScale")
scale.Scale = 0.75
scale.Parent = fixture
local detach = require(m.ButtonFeedback.ButtonFeedback).attach(fixture)
detach()
detach() -- idempotent
assert(scale.Scale == 0.75, "button reset")
fixture:Destroy()
local label = Instance.new("TextLabel")
local c = require(m.AnimatedCounter.AnimatedCounter).new(label, {
	reducedMotion = function()
		return true
	end,
})
c:Set(45)
assert(c:GetDisplayed() == 45, "instant total")
c:Destroy()
c:Set(99)
assert(c:GetDisplayed() == 45, "counter set after destroy ignored")
assert(not label:FindFirstChildOfClass("UIScale"), "owned scale survived")
label:Destroy()
local f = require(m.FloatingNumbers.FloatingNumbers).new({ maxActive = 2 })
for i = 1, 12 do
	f:Spawn(vec(0, 0, -200), i)
end
assert(f:GetActiveCount() == 2, "popup cap")
f:Destroy()
assert(f:GetActiveCount() == 0, "popup cleanup")
f:Spawn(vec(0, 0, -200), 99)
assert(f:GetActiveCount() == 0, "popup spawn after destroy ignored")
local probe = require(m.CameraShake.CameraShake).new({
	reducedMotion = function()
		return true
	end,
	reducedMotionScale = 0,
})
probe:Start()
probe:Start() -- idempotent
probe:Stop()
probe:AddTrauma(1)
assert(probe:Update(0.01) == CFrame.identity, "motion override")
probe:Destroy()
assert(probe:Update(0.01) == CFrame.identity, "shake after destroy")
hud:SetAttribute("ChecksPassed", true)
life:Connect(script.Destroying, function()
	life:Destroy()
end)
