--!strict
--[[
	StateMachine: a small finite state machine for rounds, NPC brains, boss phases and UI flows.

	PURPOSE    Make allowed transitions explicit, and run enter/exit/update code in one place.
	API
		StateMachine.new(definition: Definition): StateMachine
		machine:GetState(): string
		machine:Can(target: string): boolean
		machine:Transition(target: string, ...: any): (boolean, string?)  -- false + reason if refused
		machine:Update(dt: number)               -- calls the current state's update(machine, dt)
		machine:OnChanged(handler: (to: string, from: string) -> ()): () -> ()  -- returns an unsubscribe function
	DEFINITION
		{
			initial = "Lobby",
			states = {
				Lobby = { enter = function(machine, ...) end, exit = function(machine) end,
				          update = function(machine, dt) end },
				Round = {}, Results = {},
			},
			-- optional: allowed targets per state; "*" as a key applies to every state.
			transitions = { Lobby = { "Round" }, Round = { "Results" }, Results = { "Lobby" } },
			-- optional: extra checks before a transition is allowed
			guard = function(from, to, ...) return true end,
		}
	BEHAVIOR   Transition order: guard, then exit(old), then the state changes, then enter(new, ...),
	           then OnChanged handlers. Transitions requested from inside enter/exit are queued and run after
	           the current one completes, so state never changes mid-callback.
	ERRORS     Unknown states in the definition raise at construction. A refused transition returns
	           false and a reason ("unknown state", "not allowed", "guard refused").
	LIMITS     No hierarchical states and no timers; drive timeouts from Update.
	GENRES     party rounds, horror AI, bosses, tower defense waves, UI flows
	VERIFIED   EXPERIMENTAL. See AUDIT.md for per-environment evidence and limitations.
]]

local StateMachine = {}
StateMachine.__index = StateMachine

export type StateDef = {
	enter: ((machine: any, ...any) -> ())?,
	exit: ((machine: any) -> ())?,
	update: ((machine: any, dt: number) -> ())?,
}

export type Definition = {
	initial: string,
	states: { [string]: StateDef },
	transitions: { [string]: { string } }?,
	guard: ((from: string, to: string, ...any) -> boolean)?,
}

type Fields = {
	_definition: Definition,
	_state: string,
	_busy: boolean,
	_queue: { { any } },
	_listeners: { (to: string, from: string) -> () },
}
export type StateMachine = typeof(setmetatable({} :: Fields, StateMachine))

function StateMachine.new(definition: Definition): StateMachine
	assert(type(definition) == "table", "StateMachine.new expects a definition table")
	assert(
		definition.states[definition.initial] ~= nil,
		"initial state is not defined: " .. tostring(definition.initial)
	)
	if definition.transitions then
		for from, targets in definition.transitions do
			assert(from == "*" or definition.states[from] ~= nil, "transitions reference unknown state: " .. from)
			for _, to in targets do
				assert(definition.states[to] ~= nil, "transitions reference unknown state: " .. to)
			end
		end
	end
	local fields: Fields = {
		_definition = definition,
		_state = definition.initial,
		_busy = false,
		_queue = {},
		_listeners = {},
	}
	local machine = setmetatable(fields, StateMachine)
	local initialDef = definition.states[definition.initial]
	if initialDef.enter then
		initialDef.enter(machine)
	end
	return machine
end

function StateMachine.GetState(self: StateMachine): string
	return self._state
end

local function allowed(self: StateMachine, target: string): (boolean, string?)
	local definition = self._definition
	if definition.states[target] == nil then
		return false, "unknown state"
	end
	local transitions = definition.transitions
	if transitions == nil then
		return true, nil
	end
	local fromList = transitions[self._state]
	if fromList and table.find(fromList, target) then
		return true, nil
	end
	local anyList = transitions["*"]
	if anyList and table.find(anyList, target) then
		return true, nil
	end
	return false, "not allowed"
end

function StateMachine.Can(self: StateMachine, target: string): boolean
	local ok = allowed(self, target)
	return ok
end

local function perform(self: StateMachine, target: string, ...: any): (boolean, string?)
	local ok, reason = allowed(self, target)
	if not ok then
		return false, reason
	end
	local definition = self._definition
	if definition.guard and not definition.guard(self._state, target, ...) then
		return false, "guard refused"
	end

	local from = self._state
	local fromDef = definition.states[from]
	if fromDef.exit then
		fromDef.exit(self)
	end
	self._state = target
	local toDef = definition.states[target]
	if toDef.enter then
		toDef.enter(self, ...)
	end
	for _, listener in table.clone(self._listeners) do
		listener(target, from)
	end
	return true, nil
end

local function drain(self: StateMachine, target: string, ...: any): (boolean, string?)
	local accepted, reason = perform(self, target, ...)
	local remaining = 128
	while #self._queue > 0 do
		assert(remaining > 0, "transition cycle")
		remaining -= 1
		local request: any = table.remove(self._queue, 1)
		perform(self, table.unpack(request, 1, request.n))
	end
	return accepted, reason
end

function StateMachine.Transition(self: StateMachine, target: string, ...: any): (boolean, string?)
	if self._busy then
		table.insert(self._queue, table.pack(target, ...))
		return true, "queued"
	end
	self._busy = true
	local ran, accepted, reason = pcall(drain, self, target, ...)
	self._busy = false
	table.clear(self._queue)
	-- enter/listener errors leave the selected state in place. Side effects cannot be undone.
	if not ran then
		error(accepted, 0)
	end
	return accepted, reason
end

function StateMachine.Update(self: StateMachine, dt: number)
	local def = self._definition.states[self._state]
	if def.update then
		def.update(self, dt)
	end
end

function StateMachine.OnChanged(self: StateMachine, handler: (to: string, from: string) -> ()): () -> ()
	table.insert(self._listeners, handler)
	return function()
		local index = table.find(self._listeners, handler)
		if index then
			table.remove(self._listeners, index)
		end
	end
end

return StateMachine
