---
title: Your first Luau script
status: EXPERIMENTAL
updated: 2026-12-14
sources: [rbx-docs-cantouch]
---

# Your first Luau script

In this lesson you will write your first **Luau** script (Roblox's scripting language), read the Output window, and make the coin from [Studio basics](studio-basics.md) react when your character touches it.

## Before you start

You should know how to open Explorer, Properties, and Output, and have a `Coin` part in `Workspace` ([Studio basics](studio-basics.md)).

## Step 1: Print your first message

1. In **Explorer**, hover over **ServerScriptService**, click the `+` button, and insert a **Script** (not a `LocalScript`).
2. Rename the new script to `HelloWorld`.
3. Double-click `HelloWorld` to open it. You will see one starter line:

```luau
-- illustrative
print("Hello world!")
```

4. Press **Play** and watch the **Output** window. You should see `Hello world!` printed in white text.
5. Press **Stop**.

## Step 2: Three Luau basics you use everywhere

You do not need to memorize all of Luau before building. Three building blocks cover most beginner scripts:

- **Local variables** store values:

```luau
-- illustrative
local coinValue = 10
local coinName = "Gold Coin"
print(coinName, "is worth", coinValue)
```

- **Functions** group reusable steps:

```luau
-- illustrative
local function greet(playerName: string)
	print("Welcome,", playerName)
end

greet("Builder")
```

- **Events** run your function when something happens in the world—for example, when a player touches a part or joins the game.

## Step 3: Make your Coin react when touched

Let's turn `Coin` into an interactive object that hides for three seconds when a player touches it.

1. In **Explorer**, add a **Script** inside **ServerScriptService** and name it `CoinTouchDemo` (you can delete `HelloWorld` if you like).
2. Paste this code:

```luau
-- illustrative
local Players = game:GetService("Players")
local coin = workspace:WaitForChild("Coin") :: BasePart

-- Multiple body parts can touch the coin. Count the first touch only.
local isAvailable = true

coin.Touched:Connect(function(hit: BasePart)
	if not isAvailable then
		return
	end

	-- Confirm a player character touched the coin, not the Baseplate.
	local character = hit.Parent
	if not character or not character:IsA("Model") then
		return
	end
	local player = Players:GetPlayerFromCharacter(character :: Model)
	if not player then
		return
	end

	isAvailable = false
	print(player.Name, "collected the coin!")

	-- Hide the coin, wait 3 seconds, then bring it back.
	coin.Transparency = 1
	task.wait(3)
	coin.Transparency = 0
	isAvailable = true
end)
```

Keep `CanTouch` enabled. Switching it off disconnects the handler, so turning it back on will not restore the pickup. [S:rbx-docs-cantouch]

- **`isAvailable` (a debounce):** a character has many body parts (feet, legs, torso). The guard ignores extra touches while the coin is hidden.
- **`Players:GetPlayerFromCharacter(character)`:** checks that a real player touched the coin rather than a stray falling part.

## Press Play and check the result

1. Press **Play** and walk through `Coin`.
2. The coin should vanish immediately and Output should print `<YourUsername> collected the coin!`.
3. Step away, wait three seconds and walk through the coin again. Look for a second message.
4. Stop Play and disable `CoinTouchDemo` before adding `CoinService` in the next lesson.

## Common problems

- **Nothing prints and the coin stays visible.** Check three things:
  1. The script is a **Script** (not a `LocalScript`) inside **ServerScriptService**.
  2. The part in **Workspace** is named `Coin` with a capital `C`.
  3. Look at the **Output** window for any red error line or yellow `Infinite yield possible on 'Workspace:WaitForChild("Coin")'` warning.
- **Output prints the same message five times in a row.** Check that `isAvailable = false` runs *before* `task.wait(3)`.

## Change it yourself

Change `task.wait(3)` to `task.wait(1)` and add a second variable `local totalCollected = 0` that increases by `1` each time you collect the coin and prints the running total.

## Next

Before adding a UI counter or multiplayer logic, read [Client and server](client-and-server.md) so you know why some scripts run on the server and others run on the player's device.
