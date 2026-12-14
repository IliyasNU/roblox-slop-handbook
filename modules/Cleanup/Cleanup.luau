--!strict
--[[
	Cleanup: one object that owns everything a lifetime created, and releases it in one call.

	PURPOSE    Prevent leaks: connections, instances, threads and callbacks tied to a player, a round,
	           a UI screen or an effect are released together.
	API
		Cleanup.new(): Cleanup
		cleanup:Add(item: any): any        -- returns item; accepts function, RBXScriptConnection,
		                                    -- Instance, thread, or a table/object with Destroy/destroy/Disconnect
		cleanup:Connect(signal: RBXScriptSignal, handler: (...any) -> ()): RBXScriptConnection
		cleanup:Clean()                     -- releases everything, newest first; the object stays usable
		cleanup:Destroy()                   -- Clean() and refuse further Add calls
	USAGE
		local life = Cleanup.new()
		life:Connect(player.CharacterAdded, onCharacter)
		life:Add(effectPart)
		life:Connect(Players.PlayerRemoving, function(p) if p == player then life:Destroy() end end)
	BEHAVIOR   Items are released in reverse order of addition. Errors while releasing one item are
	           caught (pcall) and reported with warn(), so one bad item never blocks the rest.
	ERRORS     Add() on a destroyed Cleanup or with an unsupported type raises an error (programmer error).
	LIMITS     Threads are cancelled with task.cancel when available, otherwise coroutine.close.
	GENRES     all
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local Cleanup = {}
Cleanup.__index = Cleanup

type Fields = {
	_items: { any },
	_destroyed: boolean,
}
export type Cleanup = typeof(setmetatable({} :: Fields, Cleanup))

local function isCleanableTable(item: any): boolean
	return type(item.Destroy) == "function" or type(item.destroy) == "function" or type(item.Disconnect) == "function"
end

local function release(item: any)
	local kind = typeof(item)
	if kind == "function" then
		item()
	elseif kind == "RBXScriptConnection" then
		item:Disconnect()
	elseif kind == "Instance" then
		item:Destroy()
	elseif kind == "thread" then
		if item == coroutine.running() then
			-- Skipping self-cancellation ensures the remaining items in this scope still get released.
			return
		end
		-- `task` is a Roblox global; outside Roblox (unit tests) fall back to coroutine.close.
		local taskLib: any = task
		if taskLib ~= nil and taskLib.cancel ~= nil then
			taskLib.cancel(item)
		elseif coroutine.status(item) ~= "dead" then
			coroutine.close(item)
		end
	elseif kind == "table" then
		if type(item.Destroy) == "function" then
			item:Destroy()
		elseif type(item.destroy) == "function" then
			item:destroy()
		elseif type(item.Disconnect) == "function" then
			item:Disconnect()
		end
	end
end

local SUPPORTED = {
	["function"] = true,
	RBXScriptConnection = true,
	Instance = true,
	thread = true,
	table = true,
}

function Cleanup.new(): Cleanup
	local self: Fields = { _items = {}, _destroyed = false }
	return setmetatable(self, Cleanup)
end

function Cleanup.Add(self: Cleanup, item: any): any
	assert(not self._destroyed, "Cleanup:Add called after Destroy")
	local kind = typeof(item)
	assert(SUPPORTED[kind], "Cleanup:Add does not support type " .. kind)
	if kind == "table" then
		assert(isCleanableTable(item), "Cleanup:Add table item needs Destroy, destroy or Disconnect")
	end
	table.insert(self._items, item)
	return item
end

function Cleanup.Connect(self: Cleanup, signal: any, handler: (...any) -> ()): any
	assert(not self._destroyed, "Cleanup:Connect after Destroy")
	local connection = signal:Connect(handler)
	self:Add(connection)
	return connection
end

function Cleanup.Clean(self: Cleanup)
	local items = self._items
	self._items = {}
	for index = #items, 1, -1 do
		local ok, err = pcall(function()
			release(items[index])
			return true
		end)
		if not ok then
			local report: any = warn or print -- warn is a Roblox global
			report("[Cleanup] failed to release an item: " .. tostring(err))
		end
	end
end

function Cleanup.Destroy(self: Cleanup)
	self._destroyed = true
	self:Clean()
end

return Cleanup
