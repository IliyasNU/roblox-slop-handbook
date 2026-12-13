---
title: Licensing decisions
status: NAVIGATION
updated: 2026-12-13
---

# Licensing

## Our original contributions: MIT

**Decision (2026-12-13):** documentation and code written for this repository are released under
the MIT license ([LICENSE](../../LICENSE)).

Why MIT:

- The modules are meant to be pasted into commercial Roblox games. MIT is short, permissive and
  well understood, and one license for code and prose avoids confusion about which applies to a
  snippet inside a page.
- The alternatives were weighed. CC BY 4.0 for prose would require attribution every time a
  paragraph is reused, and agents cannot reliably track that. CC0 or Unlicense would give up the
  warranty disclaimer.
- The owner can change this decision before the first public release. Record any change here.

## Third-party material

| Rule | Detail |
|---|---|
| We do not claim ownership of external material | Summaries and re-implementations are ours. Facts and ideas belong to no one. The words and code of others stay theirs. |
| Nothing third-party is vendored in iteration 1 | All modules in `modules/` are original. |
| If something is vendored later | Put it in `third_party/<name>/` with its license file and a `SOURCE.md` (URL, commit, date). Keep its license header. List it in the table below. |
| Roblox documentation | [Roblox/creator-docs](https://github.com/Roblox/creator-docs) prose is CC BY 4.0 (Roblox Corporation). We cite it and paraphrase. Its images are not covered by that statement and are not copied. |
| Repositories without a license | All rights reserved. Learn from them and cite them, but copy no text, code, values or assets. |
| Custom licenses | Follow their terms. Example: the SyphoDev skills license forbids resale and requires a link back when shared. We copy nothing from it. |
| Game media (icons, thumbnails, screenshots) | Belong to their owners. Link, do not copy. |
| Fonts | Check each font's license before using it in UI mockups or games. Roblox's built-in fonts are covered by Roblox's terms. |

## Vendored third-party components

| Component | License | Location | Notes |
|---|---|---|---|
| none yet | | | |

## Modules we recommend but do not vendor

Licenses were checked on the dates shown. Re-check before vendoring.

| Module | License | Checked | Source |
|---|---|---|---|
| ProfileStore (MadStudioRoblox) | Apache-2.0 | 2026-12-13 | repository LICENSE file [S:gh-profilestore] |
| Trove (Sleitnick/RbxUtil) | MIT | 2026-11-14, by gamesmith | [S:gh-ishsharm0-roblox-gamesmith] |
| TopbarPlus (1ForeverHD) | MPL-2.0 plus a credit clause | 2026-11-14, by gamesmith | [S:gh-ishsharm0-roblox-gamesmith] |
| jest-roblox (Roblox) | MIT | 2026-11-14, by gamesmith | [S:gh-ishsharm0-roblox-gamesmith] |
