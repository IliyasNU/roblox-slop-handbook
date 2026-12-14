--!strict
--[[
	ObjectPool: reuse objects (parts, labels, emitters, debris) instead of creating and destroying them.

	PURPOSE    Instance.new and Destroy in hot paths cause frame spikes and garbage. Pools make
	           repeated effects cheap and give a hard cap on how many exist.
	API
		ObjectPool.new(config: Config): ObjectPool
		pool:Acquire(): any?            -- nil at capacity or if a callback destroys the pool
		pool:Release(object: any)       -- returns an object to the pool (duplicate and post-destroy returns are ignored)
		pool:Prewarm(count: number)     -- create objects ahead of time (respects `max`)
		pool:CountFree(): number
		pool:CountInUse(): number
		pool:Destroy()                  -- calls config.destroy on every object it knows about
	CONFIG
		create: () -> any               -- required; builds one object
		reset: ((object: any) -> ())?   -- called on Release (hide it, move it away, clear text)
		onAcquire: ((object: any) -> ())?
		destroy: ((object: any) -> ())? -- default: object:Destroy() for Instances
		max: number?                    -- cap on objects that exist at once (default: unlimited)
	USAGE
		local debris = ObjectPool.new({
			create = function() local p = template:Clone(); p.Parent = folder; return p end,
			reset = function(p) p.Transparency = 1; p.CFrame = FAR_AWAY end,
			max = 120,
		})
		local part = debris:Acquire()
		if part then
			-- position and show it, then return it later
			task.delay(3, function() debris:Release(part) end)
		end
	BEHAVIOR   Acquire prefers free objects, then creates new ones up to `max`.
	ERRORS     Releasing an object that this pool did not create raises an error (programmer error).
	LIMITS     For Instances, moving parts away (CFrame) is usually cheaper than reparenting.
	GENRES     destruction, simulators (pickups), shooters (projectiles), any juice effects
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local ObjectPool = {}
ObjectPool.__index = ObjectPool

export type Config = {
	create: () -> any,
	reset: ((object: any) -> ())?,
	onAcquire: ((object: any) -> ())?,
	destroy: ((object: any) -> ())?,
	max: number?,
}

type Fields = {
	_config: Config,
	_free: { any },
	_inUse: { [any]: boolean },
	_known: { [any]: boolean },
	_count: number,
	_destroyed: boolean,
}
export type ObjectPool = typeof(setmetatable({} :: Fields, ObjectPool))

local function isFinite(value: any): boolean
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function destroyItem(self: ObjectPool, object: any)
	local destroy = self._config.destroy
	local ok, err = pcall(function()
		if destroy then
			destroy(object)
		elseif typeof(object) == "Instance" then
			(object :: any):Destroy()
		end
		return true
	end)
	if not ok then
		local report: any = warn or print -- warn is a Roblox global
		report("[ObjectPool] failed to destroy an item: " .. tostring(err))
	end
end

function ObjectPool.new(config: Config): ObjectPool
	assert(type(config) == "table" and type(config.create) == "function", "ObjectPool.new needs config.create")
	if config.max ~= nil then
		assert(
			isFinite(config.max) and config.max >= 1 and config.max == math.floor(config.max),
			"config.max must be a finite positive integer"
		)
	end
	local fields: Fields = {
		_config = config,
		_free = {},
		_inUse = {},
		_known = {},
		_count = 0,
		_destroyed = false,
	}
	return setmetatable(fields, ObjectPool)
end

local function createOne(self: ObjectPool): any?
	local max = self._config.max
	if max ~= nil and self._count >= max then
		return nil
	end
	local object = self._config.create()
	assert(object ~= nil, "config.create returned nil")
	if self._destroyed then
		destroyItem(self, object)
		return nil
	end
	assert(not self._known[object], "factory returned a duplicate object")
	self._known[object] = true
	self._count += 1
	return object
end

local function prepare(self: ObjectPool, object: any, callback: (any) -> ())
	local ok, err = pcall(function()
		callback(object)
		return true
	end)
	if ok then
		return
	end
	-- Destroy already detached and disposed every known item, even if reset raised.
	if self._destroyed then
		error(err, 0)
	end
	self._known[object] = nil
	self._inUse[object] = nil
	self._count -= 1
	destroyItem(self, object)
	error(err, 0)
end

function ObjectPool.Acquire(self: ObjectPool): any?
	assert(not self._destroyed, "ObjectPool:Acquire called after Destroy")
	local object = table.remove(self._free)
	if object == nil then
		object = createOne(self)
		if object == nil then
			return nil
		end
	end
	self._inUse[object] = true
	if self._config.onAcquire then
		prepare(self, object, self._config.onAcquire)
		if self._destroyed or not self._inUse[object] then
			return nil
		end
	end
	return object
end

function ObjectPool.Release(self: ObjectPool, object: any)
	-- Delayed effect returns can outlive the owning scene.
	if self._destroyed then
		return
	end
	assert(self._known[object], "ObjectPool:Release got an object this pool did not create")
	if not self._inUse[object] then
		return -- already free: ignore double release
	end
	self._inUse[object] = nil
	if self._config.reset then
		prepare(self, object, self._config.reset)
		if self._destroyed then
			return
		end
	end
	table.insert(self._free, object)
end

function ObjectPool.Prewarm(self: ObjectPool, count: number)
	assert(not self._destroyed, "ObjectPool:Prewarm called after Destroy")
	assert(isFinite(count) and count >= 0 and count == math.floor(count), "Prewarm count must be a finite integer >= 0")
	for _ = 1, count do
		local object = createOne(self)
		if object == nil then
			return
		end
		if self._config.reset then
			prepare(self, object, self._config.reset)
			if self._destroyed then
				return
			end
		end
		table.insert(self._free, object)
	end
end

function ObjectPool.CountFree(self: ObjectPool): number
	return #self._free
end

function ObjectPool.CountInUse(self: ObjectPool): number
	return self._count - #self._free
end

function ObjectPool.Destroy(self: ObjectPool)
	if self._destroyed then
		return
	end
	self._destroyed = true
	local known = self._known
	self._free = {}
	self._inUse = {}
	self._known = {}
	self._count = 0
	for object in known do
		destroyItem(self, object)
	end
end

return ObjectPool
