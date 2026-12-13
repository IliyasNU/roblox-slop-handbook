--!strict
local DataSchema = require("../modules/DataSchema/DataSchema")

local function makeSchema()
	return DataSchema.new({
		version = 3,
		defaults = { coins = 0, upgrades = {}, settings = { music = 0.8, sfx = 1 }, tags = { "new" } },
		migrations = {
			[2] = function(data)
				data.coins = data.gold or 0
				data.gold = nil
				return data
			end,
			[3] = function(data)
				data.settings = data.settings or {}
				data.settings.music = data.settings.musicVolume or data.settings.music
				data.settings.musicVolume = nil
				return data
			end,
		},
	})
end

return function(t: any)
	t.describe("DataSchema", function()
		t.it("returns independent copies of defaults for new players", function()
			local schema = makeSchema()
			local data, info = schema:Migrate(nil)
			t.expect(data.version).toBe(3)
			t.expect(info.migrated).toBe(false)
			data.settings.music = 0
			t.expect(schema:Defaults().settings.music).toBe(0.8)
		end)
		t.it("migrates unversioned (v1) data through every step", function()
			local schema = makeSchema()
			local old = { gold = 150, settings = { musicVolume = 0.3 } }
			local data, info = schema:Migrate(old)
			t.expect(info.from).toBe(1)
			t.expect(info.to).toBe(3)
			t.expect(data.coins).toBe(150)
			t.expect(data.gold).toBe(nil)
			t.expect(data.settings.music).toBe(0.3)
			t.expect(data.settings.sfx).toBe(1)
			t.expect(data.upgrades).toEqual({})
		end)
		t.it("reconciles without overwriting and leaves arrays alone", function()
			local schema = makeSchema()
			local data = schema:Reconcile({ coins = 5, tags = { "vip", "beta" } })
			t.expect(data.coins).toBe(5)
			t.expect(data.tags).toEqual({ "vip", "beta" })
			t.expect(data.settings.music).toBe(0.8)
		end)
		t.it("returns newer saves untouched", function()
			local schema = makeSchema()
			local future = { version = 9, coins = 1 }
			local data, info = schema:Migrate(future)
			t.expect(info.newerThanSchema).toBe(true)
			t.expect(data).toBe(future)
			t.expect(data.version).toBe(9)
		end)
		t.it("requires every migration step", function()
			t.expect(function()
				DataSchema.new({
					version = 3,
					defaults = {},
					migrations = {
						[3] = function(d)
							return d
						end,
					},
				})
			end).toThrow()
		end)
	end)
end
