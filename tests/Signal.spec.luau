--!strict
local Signal = require("../modules/Signal/Signal")

return function(t: any)
	t.describe("Signal", function()
		t.it("calls handlers in order with arguments", function()
			local signal = Signal.new()
			local log = {}
			signal:Connect(function(a, b)
				table.insert(log, "first:" .. a .. b)
			end)
			signal:Connect(function(a, b)
				table.insert(log, "second:" .. a .. b)
			end)
			signal:Fire("x", "y")
			t.expect(log).toEqual({ "first:xy", "second:xy" })
		end)
		t.it("disconnects and Once fires only once", function()
			local signal = Signal.new()
			local count, onceCount = 0, 0
			local connection = signal:Connect(function()
				count += 1
			end)
			signal:Once(function()
				onceCount += 1
			end)
			signal:Fire()
			connection:Disconnect()
			signal:Fire()
			t.expect(count).toBe(1)
			t.expect(onceCount).toBe(1)
			t.expect(connection.Connected).toBe(false)
		end)
		t.it("handlers connected during Fire wait for the next Fire", function()
			local signal = Signal.new()
			local late = 0
			signal:Connect(function()
				signal:Connect(function()
					late += 1
				end)
			end)
			signal:Fire()
			t.expect(late).toBe(0)
		end)
		t.it("DisconnectAll removes everything", function()
			local signal = Signal.new()
			local count = 0
			signal:Connect(function()
				count += 1
			end)
			signal:DisconnectAll()
			signal:Fire()
			t.expect(count).toBe(0)
		end)
	end)
end
