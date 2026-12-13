--!strict
--[[
	CameraShake: trauma-based screen shake for the default camera (client only).

	PURPOSE    Impacts, explosions and landings feel heavier with shake. The trauma model (Eiserloh,
	           GDC 2016) makes small hits subtle and stacked hits strong, and it decays smoothly.
	API
		CameraShake.new(config: Config?): CameraShake
		shake:AddTrauma(amount: number)      -- amount in [0, 1]; trauma is clamped to [0, 1]
		shake:SetIntensity(multiplier: number) -- user setting, 0..1
		shake:Start()                        -- binds after the default camera update
		shake:Stop()
		shake:GetOffset(): CFrame            -- offset applied this frame
		shake:Update(dt: number): CFrame     -- advance without touching the camera (custom cameras)
		shake:Destroy()
	CONFIG
		maxOffset: number?      -- studs at full shake (default 0.8)
		maxRollDegrees: number? -- roll at full shake (default 3)
		frequency: number?      -- noise speed (default 18)
		decayPerSecond: number? -- trauma lost per second (default 1.4)
		exponent: number?       -- shake = trauma ^ exponent (default 2)
		reducedMotion: (() -> boolean)?
		                        -- default reads GuiService.ReducedMotionEnabled; when true shake is scaled by
		reducedMotionScale: number? -- this factor (default 0.15)
	USAGE (LocalScript)
		local shake = CameraShake.new()
		shake:Start()
		explosionRemote.OnClientEvent:Connect(function(position)
			local distance = (workspace.CurrentCamera.CFrame.Position - position).Magnitude
			shake:AddTrauma(math.clamp(1 - distance / 80, 0, 0.6))
		end)
	BEHAVIOR   Each frame after Enum.RenderPriority.Camera, the offset is multiplied into Camera.CFrame.
	           The default camera recomputes its CFrame every frame, so the offset never accumulates.
	           Offsets use math.noise for smooth motion.
	ERRORS     Non-finite trauma is ignored. Calling Start twice is a no-op.
	LIMITS     For Scriptable cameras that do not reset CFrame each frame, do not Start(); call
	           Update(dt) each frame and multiply the returned CFrame into the CFrame you compute.
	GENRES     destruction, fighting, shooters, simulators (big rewards), horror (jump scares)
	VERIFIED   EXPERIMENTAL. See AUDIT.md for per-environment evidence and limitations.
]]

local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local CameraShake = {}
CameraShake.__index = CameraShake

export type Config = {
	maxOffset: number?,
	maxRollDegrees: number?,
	frequency: number?,
	decayPerSecond: number?,
	exponent: number?,
	reducedMotion: (() -> boolean)?,
	reducedMotionScale: number?,
}

type Fields = {
	_trauma: number,
	_intensity: number,
	_time: number,
	_seed: number,
	_bindName: string,
	_running: boolean,
	_offset: CFrame,
	_config: Config,
}
export type CameraShake = typeof(setmetatable({} :: Fields, CameraShake))

local bindCounter = 0

function CameraShake.new(config: Config?): CameraShake
	bindCounter += 1
	local fields: Fields = {
		_trauma = 0,
		_intensity = 1,
		_time = 0,
		_seed = math.random() * 1000,
		_bindName = "HandbookCameraShake" .. bindCounter,
		_running = false,
		_offset = CFrame.identity,
		_config = config or {},
	}
	return setmetatable(fields, CameraShake)
end

function CameraShake.AddTrauma(self: CameraShake, amount: number)
	if amount ~= amount or amount == math.huge or amount == -math.huge then
		return
	end
	self._trauma = math.clamp(self._trauma + amount, 0, 1)
end

function CameraShake.SetIntensity(self: CameraShake, multiplier: number)
	if multiplier ~= multiplier then
		return
	end
	self._intensity = math.clamp(multiplier, 0, 1)
end

local function reducedMotion(self: CameraShake): boolean
	local custom = self._config.reducedMotion
	if custom then
		return custom()
	end
	return GuiService.ReducedMotionEnabled
end

local function advance(self: CameraShake, dt: number): CFrame
	local cfg = self._config
	if not (dt >= 0 and dt < math.huge) then
		return self._offset
	end
	self._time += dt
	self._trauma = math.max(0, self._trauma - (cfg.decayPerSecond or 1.4) * dt)
	local amount = (self._trauma ^ (cfg.exponent or 2)) * self._intensity
	if reducedMotion(self) then
		amount *= cfg.reducedMotionScale or 0.15
	end
	if amount <= 0 then
		self._offset = CFrame.identity
		return self._offset
	end
	local t = self._time * (cfg.frequency or 18)
	local maxOffset = cfg.maxOffset or 0.8
	local maxRoll = math.rad(cfg.maxRollDegrees or 3)
	local x = math.noise(self._seed, t) * maxOffset * amount
	local y = math.noise(self._seed + 17.3, t) * maxOffset * amount
	local roll = math.noise(self._seed + 41.7, t) * maxRoll * amount
	self._offset = CFrame.new(x, y, 0) * CFrame.Angles(0, 0, roll)
	return self._offset
end

function CameraShake.Update(self: CameraShake, dt: number): CFrame
	return advance(self, dt)
end

function CameraShake.Start(self: CameraShake)
	if self._running then
		return
	end
	self._running = true
	RunService:BindToRenderStep(self._bindName, Enum.RenderPriority.Camera.Value + 1, function(dt: number)
		local offset = advance(self, dt)
		local camera = workspace.CurrentCamera
		if camera and offset ~= CFrame.identity then
			camera.CFrame = camera.CFrame * offset
		end
	end)
end

function CameraShake.Stop(self: CameraShake)
	self._offset = CFrame.identity
	self._trauma = 0
	if not self._running then
		return
	end
	self._running = false
	RunService:UnbindFromRenderStep(self._bindName)
	self._offset = CFrame.identity
end

function CameraShake.GetOffset(self: CameraShake): CFrame
	return self._offset
end

function CameraShake.Destroy(self: CameraShake)
	self:Stop()
	self._trauma = 0
end

return CameraShake
