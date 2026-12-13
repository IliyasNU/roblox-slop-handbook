--!strict
-- Entry point: `luau tests/run.luau` or `lune run tests/run.luau`.
-- Requires each spec relative to this file and exits with an error if any test fails.

local Runner = require("./TestRunner")

local specs = {
	require("./Contracts.spec"),
	require("./Signal.spec"),
	require("./Cleanup.spec"),
	require("./StateMachine.spec"),
	require("./ObjectPool.spec"),
	require("./Cooldowns.spec"),
	require("./RateLimiter.spec"),
	require("./WeightedRandom.spec"),
	require("./NumberFormat.spec"),
	require("./ProgressionCurves.spec"),
	require("./Spring.spec"),
	require("./DataSchema.spec"),
	require("./CurrencyLedger.spec"),
	require("./RemoteGuard.spec"),
}

for _, spec in specs do
	spec(Runner)
end

if not Runner.report() then
	error("unit tests failed")
end
