--!strict
--[[
	ObjectPool: reuse objects (parts, labels, emitters, debris) instead of creating and destroying them.

	PURPOSE    Instance.new and Destroy in hot paths cause frame spikes and garbage. Pools make
	           repeated effects cheap and give a hard cap on how many exist.
	API
		ObjectPool.new(config: Config): ObjectPool
		pool:Acquire(): any?            -- nil only when `max` objects are already in use
		pool:Release(object: any)       -- returns an object to the pool (double release is ignored)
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
	VERIFIED   EXPERIMENTAL. See AUDIT.md for per-environment evidence and limitations.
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
}
export type ObjectPool = typeof(setmetatable({} :: Fields, ObjectPool))

function ObjectPool.new(config: Config): ObjectPool
	assert(type(config) == "table" and type(config.create) == "function", "ObjectPool.new needs config.create")
	if config.max ~= nil then
		assert(config.max >= 1 and config.max == math.floor(config.max), "config.max must be a positive integer")
	end
	local fields: Fields = { _config = config, _free = {}, _inUse = {}, _known = {}, _count = 0 }
	return setmetatable(fields, ObjectPool)
end

local function createOne(self: ObjectPool): any?
	local max = self._config.max
	if max ~= nil and self._count >= max then
		return nil
	end
	local object = self._config.create()
	assert(object ~= nil, "config.create returned nil")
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
	self._known[object] = nil
	self._inUse[object] = nil
	self._count -= 1
	if self._config.destroy then
		self._config.destroy(object)
	elseif typeof(object) == "Instance" then
		(object :: any):Destroy()
	end
	error(err, 0)
end

function ObjectPool.Acquire(self: ObjectPool): any?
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
	end
	return object
end

function ObjectPool.Release(self: ObjectPool, object: any)
	assert(self._known[object], "ObjectPool:Release got an object this pool did not create")
	if not self._inUse[object] then
		return -- already free: ignore double release
	end
	self._inUse[object] = nil
	if self._config.reset then
		prepare(self, object, self._config.reset)
	end
	table.insert(self._free, object)
end

function ObjectPool.Prewarm(self: ObjectPool, count: number)
	for _ = 1, count do
		local object = createOne(self)
		if object == nil then
			return
		end
		if self._config.reset then
			prepare(self, object, self._config.reset)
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
	local destroy = self._config.destroy
	for object in self._known do
		if destroy then
			destroy(object)
		elseif typeof(object) == "Instance" then
			(object :: any):Destroy()
		end
	end
	self._free = {}
	self._inUse = {}
	self._known = {}
	self._count = 0
end

return ObjectPool
