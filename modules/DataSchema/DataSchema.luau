--!strict
--[[
	DataSchema: versioned save data with defaults, migrations and reconciliation.

	PURPOSE    Players return after months. Their saves must upgrade cleanly to the current shape,
	           without losing data and without crashing on missing fields.
	API
		DataSchema.new(definition: Definition): DataSchema
		schema:Defaults(): table                          -- a deep copy of defaults with `version` set
		schema:Reconcile(data: table): table              -- fills missing keys from defaults, in place
		schema:Migrate(data: table?): (table, MigrateInfo) -- nil -> defaults; old -> migrated + reconciled
	DEFINITION
		{
			version = 3,
			defaults = { coins = 0, upgrades = {}, settings = { music = 0.8 } },
			migrations = {
				[2] = function(data) data.coins = data.gold or 0; data.gold = nil; return data end,
				[3] = function(data) data.upgrades = data.upgrades or {}; return data end,
			},
		}
		migrations[n] upgrades data from version n-1 to n. Every step from 2 to `version` must exist.
	MIGRATEINFO { from: number, to: number, newerThanSchema: boolean, migrated: boolean }
	BEHAVIOR   Data without a version is treated as version 1. Reconcile never overwrites existing values
	           and never fills inside arrays (tables with sequential integer keys are left as they are).
	           Data saved by a newer schema is returned untouched with newerThanSchema = true. Do not
	           save it back from an older server.
	ERRORS     A missing migration step raises at construction. A migration that does not return a table raises.
	LIMITS     Defaults must be plain data (no Instances, functions or metatables).
	GENRES     every game with saves
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local DataSchema = {}
DataSchema.__index = DataSchema

export type Definition = {
	version: number,
	defaults: { [string]: any },
	migrations: { [number]: (data: { [string]: any }) -> { [string]: any } }?,
}

export type MigrateInfo = { from: number, to: number, newerThanSchema: boolean, migrated: boolean }

type Fields = { _definition: Definition }
export type DataSchema = typeof(setmetatable({} :: Fields, DataSchema))

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, inner in value do
		copy[key] = deepCopy(inner)
	end
	return copy
end

local function isArray(value: { [any]: any }): boolean
	local count = 0
	local maxIndex = 0
	for key in value do
		if type(key) ~= "number" or key < 1 or key % 1 ~= 0 then
			return false
		end
		count += 1
		if key > maxIndex then
			maxIndex = key
		end
	end
	return count > 0 and maxIndex == count
end

local function reconcile(target: { [any]: any }, template: { [any]: any })
	for key, defaultValue in template do
		local current = target[key]
		if current == nil then
			target[key] = deepCopy(defaultValue)
		elseif
			type(current) == "table"
			and type(defaultValue) == "table"
			and not isArray(defaultValue)
			and not isArray(current)
		then
			reconcile(current, defaultValue)
		end
	end
end

function DataSchema.new(definition: Definition): DataSchema
	assert(type(definition) == "table", "definition must be a table")
	assert(
		type(definition.version) == "number"
			and definition.version == definition.version
			and definition.version < math.huge
			and definition.version >= 1
			and definition.version == math.floor(definition.version),
		"version must be an integer >= 1"
	)
	assert(type(definition.defaults) == "table", "defaults must be a table")
	local migrations = definition.migrations or {}
	for step = 2, definition.version do
		assert(type(migrations[step]) == "function", "missing migration to version " .. step)
	end
	local fields: Fields = { _definition = definition }
	return setmetatable(fields, DataSchema)
end

function DataSchema.Defaults(self: DataSchema): { [string]: any }
	local data = deepCopy(self._definition.defaults)
	data.version = self._definition.version
	return data
end

function DataSchema.Reconcile(self: DataSchema, data: { [string]: any }): { [string]: any }
	assert(type(data) == "table", "Reconcile expects a table")
	reconcile(data, self._definition.defaults)
	return data
end

function DataSchema.Migrate(self: DataSchema, data: { [string]: any }?): ({ [string]: any }, MigrateInfo)
	local target = self._definition.version
	if data == nil then
		return self:Defaults(), { from = target, to = target, newerThanSchema = false, migrated = false }
	end
	assert(type(data) == "table", "Migrate expects a table or nil")
	local from = if data.version == nil then 1 else data.version
	assert(
		type(from) == "number" and from == from and from >= 1 and from < math.huge and from % 1 == 0,
		"invalid saved version"
	)
	if from > target then
		return data, { from = from, to = from, newerThanSchema = true, migrated = false }
	end
	-- Always deep-copy before migrating or reconciling so Migrate never mutates the caller's table.
	local current: { [string]: any } = deepCopy(data)
	local migrations = self._definition.migrations or {}
	for step = from + 1, target do
		local result = migrations[step](current)
		assert(type(result) == "table", "migration to version " .. step .. " must return a table")
		current = result
		current.version = step
	end
	reconcile(current, self._definition.defaults)
	current.version = target
	return current, { from = from, to = target, newerThanSchema = false, migrated = from < target }
end

return DataSchema
