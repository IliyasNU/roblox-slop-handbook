---
title: Blender to Roblox pipeline
status: RESEARCHED
updated: 2026-12-13
sources: [blender-uv, rbx-docs-blender-export, rbx-docs-mesh-specs, rbx-docs-feature-guidance, rbx-docs-studio-mcp, gh-ishsharm0-roblox-gamesmith, gh-syphodev-roblox-ai-skills]
---

# Blender to Roblox

Blender is free and scriptable, which makes it the natural tool for AI-assisted asset production: an
agent can write a Python script that builds, cleans and exports a whole kit without opening the UI.

## One-time setup

| Setting | Value | Why |
|---|---|---|
| Scene units | Unit System **None**, rotation in degrees | 1 Blender unit = 1 stud [S:rbx-docs-blender-export] |
| Axes | Blender is Z-up, Studio is Y-up. Set the axes in import and export dialogs | Prevents rotated imports [S:rbx-docs-blender-export] |
| FBX export | Path Mode **Copy** with **Embed Textures**; Apply Scalings **FBX Unit Scale**; **Add Leaf Bones off**; **Bake Animation off** unless exporting keyframes | Official settings [S:rbx-docs-blender-export] |
| Transfer | The official Roblox Blender plugin (open source, built on Open Cloud) sends assets straight to Studio | Saves export and import round trips [S:rbx-docs-blender-export] |

## Budgets

| Budget | Limit or guideline | Source |
|---|---|---|
| Triangles per mesh | at most 20,000 (avatar items have their own budgets) | [S:rbx-docs-mesh-specs] |
| Texture size | up to 4096×4096. Rough guide: 256 px for a 5×5-stud object, 512 for 10×10, 1024 for 20×20 | [S:rbx-docs-blender-export] |
| Mobile-friendly props | aim for hundreds, not thousands, of triangles for repeated props | heuristic, `EXPERIMENTAL` |

## Production pipeline

1. **Block out in Roblox first** (parts) to settle scale and gameplay space. Then model only what parts cannot do.
2. **Model low-poly**, with the pivot at the base center, on a stud grid (1, 2 or 4 studs), so kit pieces snap.
3. **UVs and textures:** share one **texture atlas** (a single image holding textures for many props so Roblox batches them into fewer draw calls) or use **palette texturing** (one tiny image of flat color squares where each face's UV sits on a color swatch). Palette texturing is the fastest way to keep an entire low-poly kit visually cohesive.
4. **Materials:** reserve `SurfaceAppearance` **PBR** (Physically Based Rendering—color, normal, metalness, and roughness maps) for hero props players inspect up close; stick to flat palettes for background props.
5. **Baking:** **bake** high-detail sculpt bumps into normal maps (textures that fake surface depth without extra triangles) only on close-up hero items.
6. **Optimize:** merge duplicate vertices by distance, delete hidden faces players never see, **decimate** (reduce triangle count on) background meshes, and check total triangles in Blender's Statistics overlay.
7. **Collision:** in Studio, set `CollisionFidelity` to `Box` or `Hull` for props, keeping precise collision only where characters actually walk.
8. **Export:** apply object transforms (`Ctrl + A → Scale`) so meshes never import with distorted sizes (**non-applied scale**), keep **Add Leaf Bones** off (extra helper bones that waste rig joints), and export with the settings above or push via the Roblox Blender plugin.

## Procedural and batch production

- **Geometry Nodes** produce variants from one setup: building facades from window modules, rock scatter,
  fences of any length. Bake the result to a mesh before export.
- **Batch export** with Python, run headless (`blender --background file.blend --python export.py`):

```python
# illustrative: export every object in collection "Kit" to its own FBX with Roblox-friendly settings
import bpy, os

out_dir = bpy.path.abspath("//export")
os.makedirs(out_dir, exist_ok=True)
for obj in bpy.data.collections["Kit"].objects:
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.fbx(
        filepath=os.path.join(out_dir, f"{obj.name}.fbx"),
        use_selection=True,
        path_mode="COPY",
        embed_textures=True,
        apply_scale_options="FBX_SCALE_UNITS",
        add_leaf_bones=False,
        bake_anim=False,
    )
```

- **Validate in the script:** fail the batch if any mesh exceeds the triangle budget, has no UVs, or has
  non-applied scale. Agents should never "eyeball" a batch.

## Rigging and animation

- **R15 rigging:** Roblox is migrating R15 characters from `Motor6D` to `AnimationConstraint` joints on 2027-02-18; drive custom poses through `joint.Transform` or `IKControl` instead (see [2026 platform changes](../engineering/platform-changes-2026.md#new-or-replaced-engine-features)) [S:rbx-docs-feature-guidance].
- Animation Graphs (stable since 2026-07-15) blend and switch clips inside one animation asset. Scripts only set
  parameters [S:rbx-docs-feature-guidance].
- The Studio MCP can generate R15 animations from prompts (up to 10 s) and convert R6 to R15
  [S:rbx-docs-studio-mcp]. Use them as drafts and polish the timing by hand.

## Blender and AI agents

| Approach | How it works | Notes |
|---|---|---|
| Headless Python scripts | The agent writes `bpy` scripts, runs Blender in the background, renders previews | No extra dependencies. Fully reproducible |
| Helper libraries in audited skills | gamesmith ships a Blender helper package with examples and tests [S:gh-ishsharm0-roblox-gamesmith]; SyphoDev builds models and animations headlessly from specs [S:gh-syphodev-roblox-ai-skills] | MIT and custom licenses respectively. Learn the approach; check the license before reusing code |
| Blender MCP servers (community) | Exposes Blender interactively over MCP | Not evaluated by this handbook. Apply the same caution as for third-party Roblox MCP repos: stick to known authors and inspect the code |

**Agent rule:** every generated mesh should get rendered front, side, and three-quarter previews that you (or the agent) inspect before export, plus an automated triangle/UV check.

## One reusable mesh check

Before re-unwrapping a mesh variant, duplicate its UV map so you can compare seams safely [S:blender-uv]. Export one sample mesh at your target scale, drop it into a blank Studio place, and check its silhouette, pivot point, and texture under your real game camera. Only make color variants once that first sample looks right, and record the import settings and asset license next to the source file.
