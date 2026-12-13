--!strict
local StateMachine = require("../modules/StateMachine/StateMachine")

local function roundMachine(log: { string })
	return StateMachine.new({
		initial = "Lobby",
		states = {
			Lobby = {
				enter = function()
					table.insert(log, "enter Lobby")
				end,
				exit = function()
					table.insert(log, "exit Lobby")
				end,
			},
			Round = {
				enter = function(_, map)
					table.insert(log, "enter Round " .. tostring(map))
				end,
			},
			Results = {},
		},
		transitions = { Lobby = { "Round" }, Round = { "Results" }, Results = { "Lobby" } },
	})
end

return function(t: any)
	t.describe("StateMachine", function()
		t.it("enters the initial state and follows allowed transitions", function()
			local log = {}
			local machine = roundMachine(log)
			t.expect(machine:GetState()).toBe("Lobby")
			local ok = machine:Transition("Round", "Desert")
			t.expect(ok).toBe(true)
			t.expect(log).toEqual({ "enter Lobby", "exit Lobby", "enter Round Desert" })
		end)
		t.it("refuses transitions that are not allowed or unknown", function()
			local machine = roundMachine({})
			local ok, reason = machine:Transition("Results")
			t.expect(ok).toBe(false)
			t.expect(reason).toBe("not allowed")
			local ok2, reason2 = machine:Transition("Nowhere")
			t.expect(ok2).toBe(false)
			t.expect(reason2).toBe("unknown state")
		end)
		t.it("queues transitions requested inside enter", function()
			local machine
			machine = StateMachine.new({
				initial = "A",
				states = {
					A = {},
					B = {
						enter = function(m)
							m:Transition("C")
						end,
					},
					C = {},
				},
			})
			machine:Transition("B")
			t.expect(machine:GetState()).toBe("C")
		end)
		t.it("respects the guard and notifies listeners", function()
			local allow = false
			local changes = {}
			local machine = StateMachine.new({
				initial = "Idle",
				states = { Idle = {}, Chase = {} },
				guard = function()
					return allow
				end,
			})
			machine:OnChanged(function(to, from)
				table.insert(changes, from .. "->" .. to)
			end)
			t.expect((machine:Transition("Chase"))).toBe(false)
			allow = true
			t.expect((machine:Transition("Chase"))).toBe(true)
			t.expect(changes).toEqual({ "Idle->Chase" })
		end)
		t.it("rejects definitions that reference unknown states", function()
			t.expect(function()
				StateMachine.new({ initial = "A", states = { A = {} }, transitions = { A = { "Missing" } } })
			end).toThrow()
		end)
		t.it("queues transitions requested inside initial.enter until initial.enter returns", function()
			local log: { string } = {}
			local machine = StateMachine.new({
				initial = "Boot",
				states = {
					Boot = {
						enter = function(m)
							table.insert(log, "boot:start")
							local ok, note = m:Transition("Ready")
							t.expect(ok).toBe(true)
							t.expect(note).toBe("queued")
							t.expect(m:GetState()).toBe("Boot")
							table.insert(log, "boot:end")
						end,
						exit = function()
							table.insert(log, "boot:exit")
						end,
					},
					Ready = {
						enter = function()
							table.insert(log, "ready:enter")
						end,
					},
				},
			})
			t.expect(machine:GetState()).toBe("Ready")
			t.expect(log).toEqual({ "boot:start", "boot:end", "boot:exit", "ready:enter" })
		end)
		t.it("notifies OnChanged even when enter throws and reports refused queued transitions", function()
			local observed: { string } = {}
			local refused: { string } = {}
			local machine = StateMachine.new({
				initial = "A",
				states = {
					A = {},
					B = {
						enter = function()
							error("enter boom")
						end,
					},
					C = {
						enter = function(m)
							m:Transition("B")
						end,
					},
				},
				transitions = { A = { "B", "C" }, B = { "C" }, C = { "A" } },
				onRefused = function(from, to, reason)
					table.insert(refused, from .. "->" .. to .. ":" .. reason)
				end,
			})
			machine:OnChanged(function(to, from)
				table.insert(observed, from .. "->" .. to)
			end)
			t.expect(function()
				machine:Transition("B")
			end).toThrow()
			t.expect(machine:GetState()).toBe("B")
			t.expect(observed).toEqual({ "A->B" })

			-- C.enter queues B which is not allowed from C; onRefused receives it.
			t.expect((machine:Transition("C"))).toBe(true)
			t.expect(machine:GetState()).toBe("C")
			t.expect(refused).toEqual({ "C->B:not allowed" })
		end)
		t.it("unsubscribes duplicate listener handles independently and idempotently", function()
			local machine = StateMachine.new({
				initial = "A",
				states = { A = {}, B = {} },
			})
			local calls = 0
			local function handler()
				calls += 1
			end
			local unsub1 = machine:OnChanged(handler)
			local unsub2 = machine:OnChanged(handler)
			unsub1()
			unsub1() -- idempotent: must not remove unsub2
			machine:Transition("B")
			t.expect(calls).toBe(1)
			unsub2()
			machine:Transition("A")
			t.expect(calls).toBe(1)
		end)
	end)
end
