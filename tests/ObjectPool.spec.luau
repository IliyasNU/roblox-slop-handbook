--!strict
local ObjectPool = require("../modules/ObjectPool/ObjectPool")

return function(t: any)
	t.describe("ObjectPool", function()
		t.it("keeps an empty pool when reset destroys it, including prewarm", function()
			for _, warming in { true, false } do
				local pool: any
				local disposed = 0
				pool = ObjectPool.new({
					create = function()
						return {}
					end,
					reset = function()
						pool:Destroy()
					end,
					destroy = function()
						disposed += 1
					end,
				})
				if warming then
					pool:Prewarm(4)
				else
					pool:Release(pool:Acquire())
				end
				t.expect(pool:CountFree()).toBe(0)
				t.expect(pool:CountInUse()).toBe(0)
				t.expect(disposed).toBe(1)
			end
		end)
		t.it("does not dispose a second time when reset destroys then throws", function()
			local pool: any
			local disposed = 0
			pool = ObjectPool.new({
				create = function()
					return {}
				end,
				reset = function()
					pool:Destroy()
					error("reset")
				end,
				destroy = function()
					disposed += 1
				end,
			})
			t.expect(function()
				pool:Release(pool:Acquire())
			end).toThrow()
			t.expect(pool:CountInUse()).toBe(0)
			t.expect(disposed).toBe(1)
		end)
		t.it("ignores late returns and never hands out a disposed object", function()
			local p = ObjectPool.new({
				create = function()
					return {}
				end,
			})
			local item = p:Acquire()
			p:Destroy()
			p:Release(item)
			t.expect(p:CountFree()).toBe(0)
			for _, phase in { "create", "onAcquire" } do
				local pool: any
				local disposed = 0
				pool = ObjectPool.new({
					create = function()
						if phase == "create" then
							pool:Destroy()
						end
						return {}
					end,
					onAcquire = function()
						if phase == "onAcquire" then
							pool:Destroy()
						end
					end,
					destroy = function()
						disposed += 1
					end,
				})
				t.expect(pool:Acquire()).toBe(nil)
				t.expect(disposed).toBe(1)
				t.expect(pool:CountInUse()).toBe(0)
			end
		end)
		t.it("reuses released objects and resets them", function()
			local created, resets = 0, 0
			local pool = ObjectPool.new({
				create = function()
					created += 1
					return { id = created }
				end,
				reset = function()
					resets += 1
				end,
			})
			local a = pool:Acquire()
			pool:Release(a)
			local b = pool:Acquire()
			t.expect(b).toBe(a)
			t.expect(created).toBe(1)
			t.expect(resets).toBe(1)
		end)
		t.it("respects max and ignores double release", function()
			local pool = ObjectPool.new({
				create = function()
					return {}
				end,
				max = 2,
			})
			local a = pool:Acquire()
			local b = pool:Acquire()
			t.expect(a ~= nil and b ~= nil).toBe(true)
			t.expect(pool:Acquire()).toBe(nil)
			pool:Release(a)
			pool:Release(a)
			t.expect(pool:CountFree()).toBe(1)
			t.expect(pool:CountInUse()).toBe(1)
		end)
		t.it("prewarms within max and rejects foreign objects", function()
			local pool = ObjectPool.new({
				create = function()
					return {}
				end,
				max = 3,
			})
			pool:Prewarm(5)
			t.expect(pool:CountFree()).toBe(3)
			t.expect(function()
				pool:Release({})
			end).toThrow()
		end)
		t.it("rejects non-finite bounds, refuses post-Destroy calls, and isolates destroy errors", function()
			t.expect(function()
				ObjectPool.new({
					create = function()
						return {}
					end,
					max = math.huge,
				})
			end).toThrow()
			local destroyed = 0
			local id = 0
			local pool = ObjectPool.new({
				create = function()
					id += 1
					return { id = id }
				end,
				destroy = function(obj)
					destroyed += 1
					if obj.id == 1 then
						error("destroy failure")
					end
				end,
			})
			t.expect(function()
				pool:Prewarm(math.huge)
			end).toThrow()
			t.expect(function()
				pool:Prewarm(-1)
			end).toThrow()
			pool:Prewarm(3)
			pool:Destroy()
			pool:Destroy() -- idempotent
			t.expect(destroyed).toBe(3)
			t.expect(pool:CountFree()).toBe(0)
			t.expect(pool:CountInUse()).toBe(0)
			t.expect(function()
				pool:Acquire()
			end).toThrow()
		end)
	end)
end
