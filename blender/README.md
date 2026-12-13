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
3. **UV and texture**: one shared texture atlas per kit, or palette textures (a small image of flat color swatches;
   UVs point at swatches). Palette texturing is the fastest way to give a whole kit one consistent style.
4. **Materials**: use `SurfaceAppearance` for PBR (color, normal, metalness, roughness) only on hero assets;
   flat palettes for everything else.
5. **Bake** detail from high-poly sculpts into normal maps only where the camera gets close.
6. **Optimize**: merge vertices by distance, delete hidden faces, decimate background assets, check the triangle
   count in the statistics overlay.
7. **Collision**: in Studio, set `CollisionFidelity` to `Box` or `Hull` for props (a property of mesh parts
   in the engine reference), and keep precise collision for walkable geometry only.
8. **Export** with the settings above, or push via the Blender plugin.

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

- Roblox characters are R15 or R6. R15 avatars are moving to `AnimationConstraint` joints; from 2027-02-18 every
  R15 game gets them. Code that edits Motor6D `C0`/`C1` breaks. Drive poses through `joint.Transform` or IK
  instead [S:rbx-docs-feature-guidance].
- Animation Graphs (stable since 2026-07-15) blend and switch clips inside one animation asset. Scripts only set
  parameters [S:rbx-docs-feature-guidance].
- The Studio MCP can generate R15 animations from prompts (up to 10 s) and convert R6 to R15
  [S:rbx-docs-studio-mcp]. Use them as drafts and polish the timing by hand.

## Blender and AI agents

| Approach | How it works | Notes |
|---|---|---|
| Headless Python scripts | The agent writes `bpy` scripts, runs Blender in the background, renders previews | No extra dependencies. Fully reproducible |
| Helper libraries in audited skills | gamesmith ships a Blender helper package with examples and tests [S:gh-ishsharm0-roblox-gamesmith]; SyphoDev builds models and animations headlessly from specs [S:gh-syphodev-roblox-ai-skills] | MIT and custom licenses respectively. Learn the approach; check the license before reusing code |
| Blender MCP servers (community) | An MCP server exposes Blender to the agent interactively | Not evaluated in iteration 1. Apply the same caution as for Roblox MCP lookalikes: known authors, read the code, no unlicensed SEO repositories |

**Agent rule:** every generated asset gets a rendered preview (front, side, three-quarter) that the agent
actually looks at before export, plus an automated budget check.

## One reusable mesh check

Before re-unwrapping a variant, duplicate its UV set and inspect seams [S:blender-uv].
Export one mesh at the intended scale, import it into a throwaway Studio place, and compare
the silhouette, pivot and texture under the actual camera. Approve the sample before multiplying
color variants. Record import settings and the asset license alongside the source file.
