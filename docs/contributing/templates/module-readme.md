---
title: Module header template
status: TEMPLATE
updated: 2026-12-13
---

# Module header template

Every module in `modules/` starts with this header comment. It is the module's documentation.

```lua
--!strict
--[[
	ModuleName: one line saying what it does.

	PURPOSE    Why it exists and what problem it prevents.
	API
		ModuleName.new(config: Config): ModuleName
		object:Method(arg: Type): ReturnType     -- one line each
	CONFIG     Every option with its default.
	USAGE      A minimal, realistic example (server or client noted).
	BEHAVIOR   Ordering, edge cases, what happens on repeated calls.
	ERRORS     What raises (programmer errors) and what returns (false, reason) (runtime or player errors).
	LIMITS     Known limitations and when not to use it.
	GENRES     Where it applies.
	VERIFIED   Label plus what was actually run, for example:
	           EXPERIMENTAL: static review only; tests/X.spec.luau written, not yet executed.
	           TESTED: Test: <what was run in Studio, date, result>.
]]
```

Rules: standalone (no requires of other handbook modules), `--!strict`, injectable clocks and random
generators, and no comment text containing a closing double bracket inside the header block.
