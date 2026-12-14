# Pull request

## What changed?

<!-- Explain the change in plain language. -->

## Why?

<!-- What problem does this solve for someone learning or building with the handbook? -->

## How did you verify it?

Check only what you actually ran:

- [ ] Read/review only (small documentation edit)
- [ ] `python3 scripts/build_sources.py` (if `research/sources.toml` changed)
- [ ] `python3 scripts/check.py`
- [ ] `python3 tests/algorithm_ports.py`
- [ ] `python3 examples/economy-simulator/simulate_progression.py examples/economy-simulator/sim-config.example.json --hours 2`
- [ ] `./scripts/check-luau.sh` (StyLua, Selene, `luau-lsp analyze`, Lune unit tests)
- [ ] `python3 scripts/build_playground.py`
- [ ] Roblox Studio single-client runtime test
- [ ] Roblox Studio multiplayer test
- [ ] Mobile / narrow-viewport check

### Studio runtime notes (delete if not applicable)

- **Studio version / date:**
- **Clients / device or emulator:**
- **What you tested:**
- **What you did not test:**

## Sources

<!-- List primary sources or `[S:id]` entries added/updated for technical or time-sensitive claims. -->

## AI assistance

- [ ] No meaningful AI-generated content or code
- [ ] AI tools assisted this change (briefly describe what AI helped with and how you verified it below)

## Checklist

- [ ] I understand every change I am submitting.
- [ ] I did not invent citations, benchmarks, screenshots, or test results.
- [ ] I checked for an existing canonical page before creating a new one.
- [ ] I kept this pull request focused on one clear change.
