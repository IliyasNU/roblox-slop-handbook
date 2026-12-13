--!strict
--[[
	Signal: a minimal, dependency-free event for module APIs.

	PURPOSE    Let modules expose events (onChanged, onPurchased) without BindableEvents.
	API
		Signal.new(): Signal
		signal:Connect(handler: (...any) -> ()): Connection
		signal:Once(handler: (...any) -> ()): Connection
		signal:Fire(...: any)          -- calls handlers synchronously, in connection order
		signal:DisconnectAll()
		connection:Disconnect()
		connection.Connected: boolean
	USAGE
		local changed = Signal.new()
		local conn = changed:Connect(function(newValue) print(newValue) end)
		changed:Fire(42)
		conn:Disconnect()
	BEHAVIOR   Handlers run synchronously. A handler connected during Fire runs from the next Fire on.
	           A handler disconnected during Fire does not run if it has not run yet in that Fire.
	ERRORS     An error in a handler propagates to the Fire caller and stops later handlers.
	           Wrap risky handler bodies in task.spawn or pcall yourself.
	LIMITS     No Wait(). Handlers should not yield; spawn a thread if you need to.
	GENRES     all
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local Signal = {}
Signal.__index = Signal

local Connection = {}
Connection.__index = Connection

type ConnectionFields = {
	Connected: boolean,
	_signal: any,
	_handler: (...any) -> (),
	_once: boolean,
}
export type Connection = typeof(setmetatable({} :: ConnectionFields, Connection))

type SignalFields = {
	_handlers: { Connection },
}
export type Signal = typeof(setmetatable({} :: SignalFields, Signal))

function Connection.Disconnect(self: Connection)
	if not self.Connected then
		return
	end
	self.Connected = false
	local handlers = self._signal._handlers :: { Connection }
	local index = table.find(handlers, self)
	if index then
		table.remove(handlers, index)
	end
end

function Signal.new(): Signal
	local self: SignalFields = { _handlers = {} }
	return setmetatable(self, Signal)
end

local function makeConnection(signal: Signal, handler: (...any) -> (), once: boolean): Connection
	assert(type(handler) == "function", "Signal handler must be a function")
	local fields: ConnectionFields = {
		Connected = true,
		_signal = signal,
		_handler = handler,
		_once = once,
	}
	local connection = setmetatable(fields, Connection)
	table.insert(signal._handlers, connection)
	return connection
end

function Signal.Connect(self: Signal, handler: (...any) -> ()): Connection
	return makeConnection(self, handler, false)
end

function Signal.Once(self: Signal, handler: (...any) -> ()): Connection
	return makeConnection(self, handler, true)
end

function Signal.Fire(self: Signal, ...: any)
	local count = #self._handlers
	if count == 0 then
		return
	end
	if count == 1 then
		local connection = self._handlers[1]
		if connection.Connected then
			if connection._once then
				connection:Disconnect()
			end
			connection._handler(...)
		end
		return
	end
	-- Snapshot when multiple listeners exist so connects and disconnects during Fire behave predictably.
	local snapshot = table.clone(self._handlers)
	for _, connection in snapshot do
		if connection.Connected then
			if connection._once then
				connection:Disconnect()
			end
			connection._handler(...)
		end
	end
end

function Signal.DisconnectAll(self: Signal)
	local handlers = self._handlers
	if #handlers == 0 then
		return
	end
	self._handlers = {}
	for _, connection in handlers do
		connection.Connected = false
	end
end

return Signal
