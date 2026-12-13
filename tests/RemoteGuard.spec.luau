--!strict
local RemoteGuard = require("../modules/RemoteGuard/RemoteGuard")
local Signal = require("../modules/Signal/Signal")
local tt = RemoteGuard.t

return function(t: any)
	t.describe("RemoteGuard validators", function()
		t.it("number rejects NaN, infinity, fractions and out-of-range values", function()
			local quantity = tt.number({ min = 1, max = 99, integer = true })
			t.expect((quantity(5))).toBe(true)
			t.expect((quantity(0 / 0))).toBe(false)
			t.expect((quantity(math.huge))).toBe(false)
			t.expect((quantity(2.5))).toBe(false)
			t.expect((quantity(0))).toBe(false)
			t.expect((quantity(100))).toBe(false)
			t.expect((quantity("5"))).toBe(false)
		end)
		t.it("string checks type, length and pattern", function()
			local name = tt.string({ maxLength = 8, pattern = "^%a+$" })
			t.expect((name("Storm"))).toBe(true)
			t.expect((name("ThisIsTooLong"))).toBe(false)
			t.expect((name("bad name"))).toBe(false)
			t.expect((name(42))).toBe(false)
		end)
		t.it("enum, boolean and optional", function()
			local zone = tt.enum({ "meadow", "coast" })
			t.expect((zone("coast"))).toBe(true)
			t.expect((zone("lava"))).toBe(false)
			t.expect((tt.boolean()(true))).toBe(true)
			t.expect((tt.boolean()(1))).toBe(false)
			t.expect((tt.optional(zone)(nil))).toBe(true)
			t.expect((tt.optional(zone)("lava"))).toBe(false)
		end)
		t.it("validate checks argument count and reports the failing index", function()
			local validators = { tt.enum({ "net" }), tt.number({ integer = true }) }
			t.expect((RemoteGuard.validate(validators, "net", 3))).toBe(true)
			local ok, reason = RemoteGuard.validate(validators, "net", 3, "extra")
			t.expect(ok).toBe(false)
			t.expect(reason).toBe("too many arguments")
			local ok2, reason2 = RemoteGuard.validate(validators, "net", 0 / 0)
			t.expect(ok2).toBe(false)
			t.expect(string.sub(reason2 :: string, 1, 10)).toBe("argument 2")
		end)
		t.it("rejects invalid validator options and vector3 overflow when Roblox Vector3 exists", function()
			t.expect(function()
				tt.number({ min = 10, max = 5 })
			end).toThrow()
			t.expect(function()
				tt.string({ minLength = 10, maxLength = 5 })
			end).toThrow()
			t.expect(function()
				tt.vector3({ maxMagnitude = -1 })
			end).toThrow()
			t.expect((tt.vector3()("not a vector"))).toBe(false)
			local Vector3Class: any = Vector3
			if Vector3Class ~= nil then
				local vCheck = tt.vector3({ maxMagnitude = 100 })
				t.expect((vCheck(Vector3Class.new(3, 4, 0)))).toBe(true)
				t.expect((vCheck(Vector3Class.new(3e38, 3e38, 3e38)))).toBe(false)
				t.expect((vCheck(Vector3Class.new(0 / 0, 0, 0)))).toBe(false)
			end
		end)
	end)
	t.describe("RemoteGuard.connect", function()
		t.it("keys rate limits by UserId, clears on PlayerRemoving, handles backwards clock and Disconnect", function()
			local remote = { OnServerEvent = Signal.new() }
			local leaving = Signal.new()
			local now = 10
			local handled = 0
			local rejections: { string } = {}
			local conn = RemoteGuard.connect(remote, {
				args = { tt.enum({ "collect" }) },
				rate = { capacity = 2, refillPerSecond = 1 },
				clock = function()
					return now
				end,
				playerRemoving = leaving,
				onReject = function(_, why)
					table.insert(rejections, why)
				end,
			}, function()
				handled += 1
			end)

			-- Distinct wrapper tables with the same UserId share one bucket (no reset on proxy GC).
			remote.OnServerEvent:Fire({ UserId = 42 }, "collect")
			remote.OnServerEvent:Fire({ UserId = 42 }, "collect")
			remote.OnServerEvent:Fire({ UserId = 42 }, "collect")
			t.expect(handled).toBe(2)
			t.expect(rejections[1]).toBe("rate limited")

			-- Backwards clock must not mint tokens.
			now = 5
			remote.OnServerEvent:Fire({ UserId = 42 }, "collect")
			now = 10
			remote.OnServerEvent:Fire({ UserId = 42 }, "collect")
			t.expect(handled).toBe(2)

			-- Leaving clears the player's bucket so a later session starts fresh.
			leaving:Fire({ UserId = 42 })
			remote.OnServerEvent:Fire({ UserId = 42 }, "collect")
			t.expect(handled).toBe(3)

			-- Invalid args are rejected without reaching handler.
			remote.OnServerEvent:Fire({ UserId = 42 }, "invalid")
			t.expect(handled).toBe(3)
			t.expect(rejections[#rejections]).toBe("argument 1: value not allowed")

			-- Disconnect unsubscribes both the remote and PlayerRemoving listener.
			conn:Disconnect()
			t.expect(conn.Connected).toBe(false)
			remote.OnServerEvent:Fire({ UserId = 42 }, "collect")
			t.expect(handled).toBe(3)
		end)
		t.it("rejects invalid rate specs at connect time", function()
			local remote = { OnServerEvent = Signal.new() }
			for _, badRate in
				{
					{ capacity = 0, refillPerSecond = 1 },
					{ capacity = math.huge, refillPerSecond = 1 },
					{ capacity = 2, refillPerSecond = -1 },
					{ capacity = 2, refillPerSecond = 0 / 0 },
				}
			do
				t.expect(function()
					RemoteGuard.connect(remote, { args = {}, rate = badRate }, function() end)
				end).toThrow()
			end
		end)
	end)
end
