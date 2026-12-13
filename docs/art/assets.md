---
title: Assets, art pipelines and art direction
status: RESEARCHED
updated: 2026-12-14
sources: [kenney-license, rbx-docs-assistant-guide, rbx-docs-studio-mcp, rbx-docs-mesh-specs, rbx-docs-feature-guidance, gh-ishsharm0-roblox-gamesmith, gh-syphodev-roblox-ai-skills]
---

# Assets, art pipelines and art direction

[Video exercise · What can disappear at a distance? (1:44)](../videos.md#what-can-disappear-at-a-distance)

How to get good-looking, legally usable, performant assets fast. Blender specifics are in
[blender/](blender.md).

## Asset sources

**Always check the license on the specific file you download.** Marketplaces mix licenses—for example, **CC0** (public domain, free for commercial games with no credit required), **CC BY** (free to use, but you must credit the author), and **CC BY-NC** (non-commercial—do **not** use in a monetized game). Keep a simple `ASSETS.md` file in your game listing each third-party asset's URL, license, author, date, and required credit.

| Source | Typical license | Commercial use | Notes |
|---|---|---|---|
| Kenney | CC0 | yes, attribution optional [S:kenney-license] | Clean, consistent low-poly kits. The safest default |
| Roblox Creator Store (models, audio, images) | Roblox terms for use in Roblox | yes, inside Roblox | **Security risk for models with scripts** (see below). Audio and images vary in quality |
| Sketchfab | per model (Creative Commons variants or store licenses) | depends on the model | Check for CC BY (attribution) or non-commercial clauses on each model |
| itch.io asset packs | per pack | usually yes | Read each pack's license text; many are CC0 or custom |
| Fab (Epic) | per listing | depends | Check engine and redistribution terms per listing |
| CGTrader | per listing (royalty-free license is common) | usually yes | Check redistribution and AI-training clauses |
| Freesound and other audio libraries | per sound (CC0, CC BY, CC BY-NC) | not for NC | Avoid non-commercial sounds in monetized games |

Experienced Roblox teams lean toward the same mix: CC0 low-poly kits plus vetted Creator Store assets, turning to generated 3D models only when needed [S:gh-ishsharm0-roblox-gamesmith].

### Security of third-party models

Free models can contain malicious scripts (backdoors). Before using any inserted model:

1. Search the model for `Script`, `LocalScript` and `ModuleScript` descendants. Delete every script you do not need.
2. Treat these as red flags: `require(<number>)` (loads remote code by asset id), `getfenv`/`setfenv`,
   `loadstring`, long obfuscated strings, `string.char` chains, and anything touching `HttpService`.
3. With the Studio MCP, `script_grep` across the place finds these patterns quickly [S:rbx-docs-studio-mcp].
4. Prefer mesh-only assets (MeshParts without scripts) from known creators.
5. Never run "plugins" or scripts recommended by an unknown asset's description.

## AI-generated assets

### Roblox's built-in generation (documented)

| Tool | What it does | Limits and notes |
|---|---|---|
| `/generate_mesh` (Assistant or MCP `generate_mesh`) | Textured mesh from a text prompt **or** an image | Optional bounding box from a selected Part; optional max triangles (default 10,000); segmentation into up to 8 parts with 4 previews [S:rbx-docs-assistant-guide] |
| `/generate_procedural_model` | Resizable `ProceduralModel` built from primitives | 50 per rolling 24 hours [S:rbx-docs-assistant-guide]. Regenerates when resized; hand edits to generated parts are lost [S:rbx-docs-feature-guidance] |
| Material generation | Custom material variants for parts | MCP `generate_material` [S:rbx-docs-studio-mcp] |
| `generate_avatar`, `generate_animation` (MCP) | Rigged R15 avatar from a prompt; R15 animation from a prompt (up to 10 s) | [S:rbx-docs-studio-mcp] |
| Roblox Cube | Roblox's generative 3D system, including in-game generation | [S:rbx-docs-assistant-guide] |

Advantages: no license questions about third-party terms, direct insertion, budgets in Roblox units. Generated content
is still subject to moderation and to your game's art direction.

### Third-party tools (evaluate terms before using)

Image generators, text-to-3D services, and audio generators change their pricing and commercial licenses frequently—this handbook does not vouch for any third-party generator's current terms. Before adopting one, run through this quick checklist:

| Check | Question |
|---|---|
| License of outputs | Do you own outputs on your plan? Are free-tier outputs CC BY or restricted? |
| Commercial use | Allowed on your plan? Any revenue caps? |
| Training-data concerns | Does the vendor indemnify? Does output imitate living artists or known IP? |
| Roblox compatibility | Exports FBX or glTF? Triangle counts within 20,000 per mesh [S:rbx-docs-mesh-specs]? Clean **UV maps** (how 2D textures wrap onto 3D faces) and **PBR** (Physically Based Rendering) maps? |
| Quality on your style | Generate 10 assets in your style bible. How many are usable without fixes? |
| Speed and cost | Time per usable asset, including cleanup |

Some teams automate asset generation with headless Blender Python scripts and treat text-to-3D meshes as optional drafts [S:gh-syphodev-roblox-ai-skills].

## Budget pipelines

Prices change, so these are allocation strategies, not quotes.

| Budget | Pipeline |
|---|---|
| $0 | Kenney CC0 kits + Roblox built-in generation + Studio parts and terrain + Creator Store audio (scripts removed) + Blender for recolors and **kit-bashing** (combining existing pieces into new props) |
| $25 | $0 pipeline + one themed asset pack that matches your style bible (props or UI icons) |
| $50 | $25 pipeline + one month of an image generator for icons, thumbnails and UI art, after the license check above |
| $100 | $50 pipeline + an audio pack (UI and impact sounds are worth paying for) or one commissioned icon from a human artist |
| Small commercial project | Commission the icon, thumbnail key art and hero character from artists; generate variations in-house; budget for advertising tests |

Spend first on what players see before they play (icon, thumbnail) and what they hear constantly
(action and UI sounds). Spend last on background props.

## Art direction

A style bible keeps human and AI output consistent. Write it before generating anything:

| Item | Decide |
|---|---|
| Three keywords | for example "chunky, stormy, cheerful" |
| Palette | 5 to 7 colors plus one accent reserved for rewards and rarity |
| Shape language | round and friendly, or sharp and dangerous, applied to props, UI and characters alike |
| Scale | Character height reference (an R15 avatar is about 5 **studs** tall, Roblox's standard distance unit); size doors, steps, and pickups against it |
| Materials | A short list (for example SmoothPlastic, Neon for rewards, one stylized wood) |
| Silhouettes | Every gameplay-relevant object is recognizable in silhouette at 30 studs |
| Lighting recipe | Technology, ambient, sun angle, atmosphere settings per zone |
| Motif | One signature shape repeated in world, UI and logo |

Rules for AI-assisted art: generate with the style bible in the prompt, keep a reference sheet of approved assets,
reject assets that break the palette or shape language, and batch-recolor in Blender rather than regenerating.
Reuse aggressively: one modular kit with 20 pieces and color variants builds a whole zone.
