---
title: Roblox Studio basics
status: EXPERIMENTAL
updated: 2026-12-13
---

# Roblox Studio basics

If you have never opened Roblox Studio before, start here. In about ten minutes you will create a blank world, learn the three panels you use constantly, and place an object you can walk around.

## What you will build

A clean Baseplate with a glowing yellow coin part anchored above the ground so it does not roll away when you press **Play**.

## Open a Baseplate

1. Install and open **Roblox Studio** from the official Roblox Creator Hub.
2. Sign in to your Roblox account.
3. On the **New** screen, click **Baseplate**.

You should see a flat grey grid with a small square spawn pad in the center.

## Turn on the three panels that matter

Almost everything you do in Studio happens across three panels. If any of them is hidden, open the **View** tab at the top of Studio and click its button:

- **Explorer:** the tree of every object in your game. Right now you will see top-level containers such as `Workspace`, `Players`, `ReplicatedStorage`, `ServerScriptService`, and `StarterGui`.
- **Properties:** the settings for whichever object is currently selected in Explorer (its name, color, size, position, and physics flags).
- **Output:** the log window where `print()` messages and script errors show up. Keep Output open every time you test—silent guesses waste hours.

## Place and configure your first Part

1. In the **Home** tab, click **Part** (or click the small arrow next to **Part** and choose **Cylinder**).
2. In **Explorer**, expand **Workspace**, find the new `Part`, right-click it, choose **Rename**, and name it `Coin`.
3. Select `Coin` in **Explorer**, then look at **Properties** and check these five settings:
   - **BrickColor** (or **Color**): pick bright yellow.
   - **Material**: set to `Neon` or `SmoothPlastic`.
   - **Anchored**: check the box (`true`) so gravity does not knock it over.
   - **CanCollide**: uncheck the box (`false`) so players can walk right through it later.
   - **CanTouch** should stay checked (`true`) for the pickup script.
4. Use the **Move** tool in the **Home** tab to lift `Coin` a few studs off the floor near the spawn pad.

## Press Play and check the result

1. Click **Play** (or press `F5`).
2. Walk your character through the yellow `Coin`.
3. Because `Anchored` is `true` and `CanCollide` is `false`, the coin stays floating in place and your character walks straight through it without bumping into it.
4. Click **Stop** (`Shift + F5`).

> Remember to click **Stop** before editing your game. Any change you make while **Play** is running disappears when you stop.

## Common problems

- **My coin fell onto the floor and rolled away.** Select `Coin` in **Explorer** and make sure **Anchored** is checked in **Properties** (while Play is stopped).
- **I cannot find Explorer, Properties, or Output.** Open the **View** tab in Studio's top ribbon and toggle each window on.

## Try changing it yourself

Change `Coin`'s **Size** in **Properties** to `2, 2, 0.5` and rotate it with the **Rotate** tool so it stands upright like a real coin.

## Next

Continue to [Your first Luau script](first-script.md).
