--!strict
-- Minimal test runner for pure-Luau modules. Runs under the luau CLI or Lune (no Roblox APIs).
-- Each spec file returns function(t) where t has describe, it and expect.

local Runner = {}

local passed = 0
local failed = 0
local failures: { string } = {}
local suite = ""

local function deepEqual(a: any, b: any): boolean
	if a == b then
		return true
	end
	if type(a) ~= "table" or type(b) ~= "table" then
		return false
	end
	for key, value in a do
		if not deepEqual(value, b[key]) then
			return false
		end
	end
	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

local function show(value: any): string
	if type(value) == "string" then
		return string.format("%q", value)
	end
	return tostring(value)
end

function Runner.describe(name: string, body: () -> ())
	local previous = suite
	suite = if previous == "" then name else previous .. " > " .. name
	body()
	suite = previous
end

function Runner.it(name: string, body: () -> ())
	local ok, err = pcall(function()
		body()
		return true
	end)
	if ok then
		passed += 1
	else
		failed += 1
		table.insert(failures, suite .. " > " .. name .. "\n    " .. tostring(err))
	end
end

function Runner.expect(actual: any)
	local matchers = {}
	function matchers.toBe(expected: any)
		if actual ~= expected then
			error("expected " .. show(expected) .. ", got " .. show(actual), 2)
		end
	end
	function matchers.toEqual(expected: any)
		if not deepEqual(actual, expected) then
			error("expected deep equality, got " .. show(actual), 2)
		end
	end
	function matchers.toBeCloseTo(expected: number, tolerance: number?)
		local tol = tolerance or 1e-9
		if type(actual) ~= "number" or not (tol >= 0 and tol < math.huge and math.abs(actual - expected) <= tol) then
			error("expected " .. show(expected) .. " +/- " .. tol .. ", got " .. show(actual), 2)
		end
	end
	function matchers.toBeTruthy()
		if not actual then
			error("expected a truthy value, got " .. show(actual), 2)
		end
	end
	function matchers.toBeFalsy()
		if actual then
			error("expected a falsy value, got " .. show(actual), 2)
		end
	end
	function matchers.toBeGreaterThan(expected: number)
		if not (actual > expected) then
			error("expected > " .. show(expected) .. ", got " .. show(actual), 2)
		end
	end
	function matchers.toBeLessThan(expected: number)
		if not (actual < expected) then
			error("expected < " .. show(expected) .. ", got " .. show(actual), 2)
		end
	end
	function matchers.toThrow()
		local ok = pcall(actual)
		if ok then
			error("expected the function to throw", 2)
		end
	end
	return matchers
end

function Runner.report(): boolean
	for _, failure in failures do
		print("FAIL " .. failure)
	end
	print(string.format("%d passed, %d failed", passed, failed))
	return failed == 0
end

return Runner
