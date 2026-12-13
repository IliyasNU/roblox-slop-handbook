---
title: UI/UX and visual design for Roblox games
status: RESEARCHED
updated: 2026-12-13
sources: [garden-ui, egg-ui, cube-up, feedback-thread, rbx-docs-screengui, rbx-docs-guiservice, rbx-docs-feature-guidance, rbx-docs-thumbnails, w3c-wcag22-contrast, rbx-docs-discovery, rbx-creator-docs]
---

# UI/UX and visual design

Roblox game UI is **not** a web dashboard. It is chunky, playful, high-contrast and readable on a 6-inch
phone held in landscape. The two failure modes agents produce most often are flat, gray, rounded-rectangle
"admin panel" UI, and dense desktop layouts that become unusable on touch.

> Roblox retired its UI Styling entry from its own agent guidance in December 2026 because agents given it
> built *less creative* UI than agents without it [S:rbx-docs-feature-guidance]. Systems help consistency.
> They do not replace intentional visual design. Design the look first, then systematize it.

## Visual language

| Element | Default spec | Why |
|---|---|---|
| Font | Display: `FredokaOne`, `LuckiestGuy`, `Bangers` or `DenkOne`. Body: `BuilderSans` (Bold or ExtraBold). Horror: `Creepster` sparingly (all exist in `Enum.Font` [S:rbx-creator-docs]) | Round, bold faces read at small sizes and feel game-like |
| Text outline | `UIStroke` on the label, `ApplyStrokeMode = Contextual`, thickness 2 to 4 px, dark color at 0 to 0.2 transparency | The look players expect from Roblox games; keeps text readable over any 3D background |
| Text fill | `UIGradient` top-light to bottom-dark (for example white to pale yellow for currency) | Adds depth without images |
| Panels | Saturated base color, `UICorner` 8 to 16 px, `UIStroke` border 3 to 4 px in a darker shade, an inner lighter stripe at the top | A toy-like bevel. Avoid flat gray |
| Buttons | Primary actions in green, purchases in gold or Robux green, close buttons as a red "X" circle, all 15% larger than feels necessary on desktop | Thumb targets, instant recognition |
| Icons | Thick outlined, 1 to 2 colors plus highlight, readable at 32 px | Read at a glance |
| Contrast | Text at least 4.5:1 against its background (3:1 for large text) [S:w3c-wcag22-contrast] | Sunlight and small screens |
| Motion | Every button reacts: hover grows (desktop), press squashes, release springs back ([ButtonFeedback](../../modules/ButtonFeedback/ButtonFeedback.luau)) | UI juice is the cheapest juice |

Pick **one** signature motif (for example lightning-bolt corners for a storm game) and use it on panels,
icons and the logo. Consistency reads as quality.

## Layout and safe areas

```text
Phone, landscape (thumb zones marked T)
+--------------------------------------------------------------+
| [Roblox top bar]   [Coins 1.2M +] [Gems 350 +]               |
|                                                    [Shop]    |
| [Menu]                                             [Pets]    |
| [Quests]                                           [Rebirth] |
|                                                              |
|                 ( 3D world: keep the center clear )          |
|                                                              |
|  T                                                  T        |
| (thumbstick area)          [hotbar 1 2 3]     (ACTION) (JUMP)|
+--------------------------------------------------------------+
```

- Currencies at the **top-left or top-center**, below the Roblox top bar. Menu buttons on the **left edge**.
  Shop and monetization on the **right edge**. The main action button **bottom-right**, near the jump button.
- Keep the bottom-left free for the thumbstick and the center free for the game.
- Use `ScreenGui.ScreenInsets` to respect device insets and core UI. `ClipToDeviceSafeArea` defaults to true
  [S:rbx-docs-screengui]. Check against notches in Studio's device emulator.
- Size with **Scale**, not Offset. Add `UIAspectRatioConstraint` to panels and `UITextSizeConstraint` to scaled text.
- One `UIScale` on each root panel, driven by viewport size, gives a single knob for "everything is too big on tablets".

## Input-aware UI

- Branch prompts and layouts on `UserInputService.PreferredInput` (keyboard and mouse, gamepad, touch) and
  react when it changes. Do not guess from `TouchEnabled` or the last input type [S:rbx-docs-feature-guidance].
- Bind actions through the Input Action System (`InputContext`, `InputAction`, one binding per device).
  `ContextActionService` is being sunset [S:rbx-docs-feature-guidance].
- **Gamepad:** every interactive element is `Selectable`, menus set a sensible initial `GuiService.SelectedObject`,
  and selection shows a visible ring or scale (use `SelectionGained` and `SelectionLost`).
- **Touch:** there is no hover on phones. Tooltips need a tap-and-hold or an info button instead.

## Components

Each line is a spec an agent can build from. A module is named where we have one.

| Component | Spec |
|---|---|
| Currency counter | Icon + outlined number + "+" button to the shop. Rolls up on change and pops on gain. Abbreviated (1.2M). [AnimatedCounter](../../modules/AnimatedCounter/AnimatedCounter.luau), [NumberFormat](../../modules/NumberFormat/NumberFormat.luau) |
| Inventory grid | `UIGridLayout` in a `ScrollingFrame` (with `AutomaticCanvasSize`). Rarity-colored frames. Equipped check badge. Sort and filter tabs past 30 items |
| Item card | Square icon, rarity frame color + rarity name, a count badge, stats as multipliers ("×1.5 Coins") |
| Upgrade card | Name, level, effect now → next, cost button greyed out and showing the missing amount when unaffordable |
| Shop button | Robux price with the Robux icon. One tap opens the native purchase prompt, never a fake confirmation of our own |
| Progress bar | Frame with a fill frame; animate the fill with a tween; show text "350 / 1,000" inside or above |
| Health bar | Delayed "damage trail" bar behind the fill (white that catches up after 0.3 s) |
| Cooldown indicator | Darkened overlay shrinking from top to bottom, or a radial wipe with two half-masks; the remaining seconds as text at ≥ 1 s |
| Notifications | Toasts stacked at the top-center or right, auto-dismiss in 3 to 4 s, at most 3 visible, merging duplicates ("x3") |
| Tooltip | Desktop hover or gamepad selection. On touch, long-press or an info icon |
| Animated menu | Open: scale 0.8 → 1.05 → 1.0 with a fade over 0.2 s. Close: 0.12 s. Under reduced motion, fades only [S:rbx-docs-guiservice] |
| Confirmation dialog | For destructive or expensive actions only (rebirth, selling a rare item). States exactly what is lost |
| Settings | Music, SFX and UI volume; shake intensity; reduced motion (defaults to the platform setting); effects quality; button-size option |
| Quest tracker | A collapsed single line by default ("Catch 3 rainbows 1/3"), expands on tap |
| Leaderboard | Platform leaderboards can show friends and global tabs from a registered OrderedDataStore with no custom UI [S:rbx-docs-feature-guidance]. Build custom boards only when needed |
| Match interface | Round timer top-center, team scores flanking it, kill feed top-right (short), results screen with MVP |
| Mobile controls | Large action button (at least 80 px), and optional secondary buttons in an arc around it |

## Genre-specific UI

| Genre | UI priorities |
|---|---|
| Simulator | Currency and multiplier visibility, zone price gates in the world, one-tap upgrades, rebirth preview |
| Tycoon | World-space price pads (BillboardGui), "next purchase" arrow, income per second |
| Horror | Minimal HUD (stamina, item), diegetic UI (flashlight battery on the model), no bright menus during play |
| Shooter | Crosshair, ammo, hit markers, damage direction indicator, kill feed, scoreboard on hold |
| RPG | Health and mana, ability bar with cooldowns, quest tracker, inventory and equipment comparison |
| Racing | Speed, position, lap, mini-map or next-checkpoint arrow; large steering controls on mobile |
| Sandbox | Build toolbar, grid and rotation toggles, part budget meter, undo |
| Roleplay | Outfits, emotes wheel, house and vehicle spawners, minimal combat UI |
| Survival | Health, hunger and cold meters, hotbar, crafting menu with recipe preview, day counter |
| Strategy / tower defense | Unit bar with costs, wave counter, speed toggle, placement ghost with valid and invalid colors |
| Party | Lobby vote cards, round timer, scoreboard, spectate controls |

## Accessibility

- Text contrast and size: see the visual language table; respect `GuiService.PreferredTextSize` where the
  layout allows [S:rbx-docs-guiservice].
- Never use color alone for meaning (rarity, team, valid or invalid placement). Add text, icons or patterns.
- Reduced motion: replace movement with fades [S:rbx-docs-guiservice].
- Button size: minimum effective touch target about 44 to 48 px on a phone. Larger for the main action.
- Every gamepad-reachable screen has a visible selection state and a Back button binding.

## Marketing visuals

The icon and thumbnails are the first gameplay a player "plays". Play-through rate (clicks after an
impression) is one of Roblox's most important discovery signals [S:rbx-docs-discovery].

| Rule | Detail |
|---|---|
| Thumbnails are 16:9, ideally 1920×1080, under 3 MB, up to 10 images or videos | [S:rbx-docs-thumbnails] |
| Keep essential text and objects away from the bottom edge | Metadata such as player counts can cover it [S:rbx-docs-thumbnails] |
| Show the verb and the reward | One character mid-action, the payoff visible (a huge number, a rare item) |
| One focal point, strong silhouette, saturated contrast | It must read at the size of a postage stamp on a phone |
| Expressive faces | Surprise, delight, fear. Reactions are stories |
| Be accurate | Video thumbnails must show real gameplay. Overlay text should be sparse and describe gameplay [S:rbx-docs-thumbnails]. Misleading art costs trust and retention |
| Test | Compare thumbnails with Roblox's tools and record the result in a [case study](../contributing/templates/case-study.md). Do not guess the winner |

Icon checklist: readable at 64 px, one subject, no small text, a consistent brand motif, distinct from the top 10 in the genre.

## A simulator screen review

**RESEARCHED.** The Grow a Garden guide places travel destinations together and money near the lower left
[S:garden-ui]. The Steal an Egg guide identifies distinct shop and collection index buttons [S:egg-ui].
These are observations from secondary guides. Neither demonstrates that a position improves retention.
A separate mobile postmortem reports missed precision taps [S:cube-up]. Treat it as a reason to test the hit area.

**EXPERIMENTAL.** Choose placement by the action. For a roaming collector, keep the current task above the
world target, the bag near Sell and the index away from the movement thumb. For a stationary collection
scene, try [Star Lab](../../examples/star-lab/README.md). Its single numeric group and mint action leave the center
for the item. The gold edge identifies the result. Rounded FredokaOne lettering, dark border strokes and
a vertical value gradient survive the small view. Use separate wrappers for responsive layout and press
scale. A fixed glow behind white digits can erase their edge.

| Surface | Build one state transition | Reject the build if |
|---|---|---|
| Upgrade | Level 3 → 4, rate 8 → 10, cost 120. Show pending until the server responds | A double tap spends twice or a rejection strands the button |
| Inventory | Filter owned/new, select an item by stable ID and equip it. Preserve scroll position | Sorting while a response arrives equips the wrong row |
| Shop | Show the benefit, current price, ownership and a reachable close control. Reconcile after cancellation | Closing reopens the prompt or a cancelled purchase changes the balance |
| HUD | Rotate with the largest supported balance and long translation. Retest with gamepad focus | Counter covers a target or action collides with system controls |
| Feedback | Put an optional entry under settings, as a hypothesis from community discussion [S:feedback-thread] | Progress depends on a rating, or the UI requests personal data |

Compare [before](../../examples/star-lab/screens/landscape.jpg) and [after](../../examples/star-lab/screens/wide.jpg).
Measure separation after strokes and hover growth. In a character game repeat with joystick and jump visible.
