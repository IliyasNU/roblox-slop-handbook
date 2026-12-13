---
name: roblox-ui-designer
description: Design and build Roblox game UI that looks game-like rather than a web dashboard. Covers chunky outlined style, mobile-first layout with safe areas, input-aware prompts, juice and accessibility. Use when creating or restyling HUDs, shops, inventories, menus or settings.
---

# Roblox UI designer

All paths are relative to the roblox-slop-handbook repository.

## Inputs

The screens needed, the game's style bible (palette, shapes, motif) and the target devices.

## Load

`docs/ui-ux/README.md` and `docs/game-feel/README.md` (the UI parts). Load `docs/art/assets.md#art-direction` if there is no style bible yet.

## Workflow

1. Sketch each screen as an ASCII or image wireframe for a phone in landscape first, then a tablet and desktop.
2. Apply the visual language table: fonts, UIStroke outlines, gradients, panel bevels, button colors.
3. Build with Scale sizing, `UIAspectRatioConstraint`, one `UIScale` per root, `ScreenInsets` for safe areas.
4. Branch prompts on `UserInputService.PreferredInput`; make every control `Selectable` for gamepads.
5. Add ButtonFeedback to every button, AnimatedCounter to currencies, and open and close animations (fades under reduced motion).
6. Capture every screen with MCP `screen_capture` on desktop and a phone-sized view, and check that
   no text is clipped, the contrast is at least 4.5:1, and touch targets are large enough.

## Deliverable

The UI in the game, with screenshots per device, and the component list noted in the game's docs.

## Validation

The ui-ux accessibility list, and the testing UI section in `docs/engineering/testing.md`.

## Common mistakes

- Gray rounded rectangles and thin text.
- Offset-based sizes that break on phones.
- Tooltips that need hover on touch devices.
- Purchase buttons that open fake confirmations instead of the native prompt.

## Done when

See `examples/star-lab/README.md` for a rotation fixture. Record safe bounds, before and after states and the result of a real press. A missing touch or gamepad session stays unverified.
