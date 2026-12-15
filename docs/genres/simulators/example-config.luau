--!strict
-- Example content config for a simulator (sample data, not a finished game).
-- Status: EXPERIMENTAL. Static review only; not executed in Studio.
--
-- Everything a designer or agent tunes lives here. Gameplay code reads these tables
-- and never hard-codes prices or rewards. Costs use ProgressionCurves conventions:
--   Whole coins: ProgressionCurves.coinQuote(baseCost, growth, level, 1) from level 0.
--   Round each raw tier half up before summing a bundle. See docs/game-design/economy.md.

export type ZoneDef = {
	id: string,
	displayName: string,
	order: number,
	unlockCost: number, -- paid once, in coins
	rewardMultiplier: number, -- multiplies every action reward in this zone
	palette: { primary: Color3, accent: Color3 },
}

export type UpgradeDef = {
	id: string,
	displayName: string,
	baseCost: number,
	growth: number, -- per-level cost growth, usually 1.07 to 1.25
	maxLevel: number,
	effect: "actionPower" | "actionSpeed" | "capacity",
	perLevel: number, -- additive bonus per level within this upgrade
}

export type CollectibleDef = {
	id: string,
	displayName: string,
	rarity: "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythic",
	weight: number, -- relative weight inside its drop table (odds shown to players)
	multiplier: number, -- bonus to rewards while equipped
	zone: string,
}

local Config = {}

Config.Zones = {
	{
		id = "meadow",
		displayName = "Breezy Meadow",
		order = 1,
		unlockCost = 0,
		rewardMultiplier = 1,
		palette = { primary = Color3.fromRGB(120, 200, 90), accent = Color3.fromRGB(255, 240, 120) },
	},
	{
		id = "thunder_coast",
		displayName = "Thunder Coast",
		order = 2,
		unlockCost = 2_500,
		rewardMultiplier = 4,
		palette = { primary = Color3.fromRGB(70, 110, 190), accent = Color3.fromRGB(255, 230, 60) },
	},
	{
		id = "twister_plains",
		displayName = "Twister Plains",
		order = 3,
		unlockCost = 60_000,
		rewardMultiplier = 15,
		palette = { primary = Color3.fromRGB(190, 160, 100), accent = Color3.fromRGB(240, 240, 255) },
	},
} :: { ZoneDef }

Config.Upgrades = {
	{
		id = "net_strength",
		displayName = "Net Strength",
		baseCost = 25,
		growth = 1.15,
		maxLevel = 200,
		effect = "actionPower",
		perLevel = 1,
	},
	{
		id = "swing_speed",
		displayName = "Swing Speed",
		baseCost = 100,
		growth = 1.22,
		maxLevel = 50,
		effect = "actionSpeed",
		perLevel = 0.02,
	},
	{
		id = "jar_capacity",
		displayName = "Storm Jar",
		baseCost = 60,
		growth = 1.18,
		maxLevel = 100,
		effect = "capacity",
		perLevel = 5,
	},
} :: { UpgradeDef }

-- Weights are relative within a zone. Shown odds = weight / sum(weights in zone).
Config.Collectibles = {
	{ id = "breeze", displayName = "Breeze", rarity = "Common", weight = 600, multiplier = 1.05, zone = "meadow" },
	{ id = "drizzle", displayName = "Drizzle", rarity = "Uncommon", weight = 300, multiplier = 1.1, zone = "meadow" },
	{ id = "rainbow", displayName = "Rainbow", rarity = "Rare", weight = 95, multiplier = 1.25, zone = "meadow" },
	{ id = "sunshower", displayName = "Sunshower", rarity = "Epic", weight = 5, multiplier = 1.6, zone = "meadow" },
	{ id = "spark", displayName = "Spark", rarity = "Common", weight = 650, multiplier = 1.2, zone = "thunder_coast" },
	{ id = "bolt", displayName = "Bolt", rarity = "Rare", weight = 300, multiplier = 1.5, zone = "thunder_coast" },
	{
		id = "ball_lightning",
		displayName = "Ball Lightning",
		rarity = "Legendary",
		weight = 50,
		multiplier = 2.5,
		zone = "thunder_coast",
	},
} :: { CollectibleDef }

-- Rebirth: resets coins, upgrades and zones; keeps collectibles. Multiplier is additive per rebirth.
Config.Rebirth = {
	baseCost = 1_000_000,
	costGrowth = 3, -- each rebirth costs 3x the previous
	multiplierPerRebirth = 0.5, -- total multiplier = 1 + 0.5 * rebirths
}

return Config
