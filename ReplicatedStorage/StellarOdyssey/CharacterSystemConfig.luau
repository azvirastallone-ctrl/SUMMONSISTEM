--========================================================
-- STELLAR ODYSSEY - CHARACTER SYSTEM CONFIG
-- ReplicatedStorage > StellarOdyssey > CharacterSystemConfig
--
-- Central configuration for the Characters archive.
-- Character-specific stats, models, animations, skins and prices
-- are registered here as they become available.
--========================================================

local Config = {}

Config.DataVersion = 1

-- Main archive sections and their display order.
Config.Sections = {
	"Overview",
	"Weapon",
	"Forte",
	"ResonanceChain",
	"Echoes",
	"Outfits",
}

Config.Progression = {
	StartingLevel = 1,
	StartingAscension = 0,
	MaxResonanceNodes = 6,
	DefaultSkillLevel = 1,
	SkillKeys = {
		"CounterAttack", "Attack1", "Attack2", "Attack3", "Attack4", "Attack5",
		"Ability1", "Ability2", "Ability3",
		"Ultimate", "Passive",
	},
}

-- Per-character Resonance Chain library. Populate each node with the
-- actual effects for that Resonator; no combat values are invented here.
-- SkillBuffs: {Skill = "Attack1", Description = "...", Value = "..."}
-- StatBuffs: {Stat = "ATK", Description = "...", Value = "..."}
Config.ResonanceChains = {
	Kafka = {},
	March7th = {},
}
for _, nodes in pairs(Config.ResonanceChains) do
	for index = 1, 6 do
		nodes[index] = nodes[index] or {
			Name = "Resonance Chain " .. tostring(index),
			Description = "",
			SkillBuffs = {},
			StatBuffs = {},
		}
	end
end

-- Character-specific Forte presentation data.
-- The interface is shared; populate each character's node metadata here.
-- Each entry may define Name, Description, Category and Icon.
Config.ForteSkills = {
	Kafka = {},
	March7th = {},
}

-- Independent Forte progression. Every skill has eight ranks across levels 1-16.
-- Ranks 2-7 are gated by character ascension; rank 8 is gated by duplicates.
Config.ForteProgression = {
	MaxLevel = 16,
	RankUnlocks = {
		AscensionByRank = {[2] = 1, [3] = 2, [4] = 3, [5] = 4, [6] = 5, [7] = 6},
		DuplicateBySkill = {
			Attack1 = 1, Attack2 = 1,
			Attack3 = 2, Attack4 = 2,
			Attack5 = 3, CounterAttack = 3,
			Ability1 = 4, Ability2 = 4,
			Ability3 = 5, Passive = 5,
			Ultimate = 6,
		},
	},
	BaseGoldCost = 750,
	GoldCostPerLevel = 425,
	BaseMaterialCost = 1,
	MaterialCostPerLevel = 1,
	ElementMaterials = {
		Electro = "ForteMaterial_Electro",
		Glacio = "ForteMaterial_Glacio",
	},
	-- Skill-specific combat scaling is intentionally data-driven.
	-- Populate SkillEffects per character when exact combat specifications
	-- are finalized; no arbitrary damage/stat values are generated.
	SkillEffects = {
		Kafka = {},
		March7th = {},
	},
	-- Two optional stat-booster nodes attached to every Forte skill.
	-- Counts are centralized so the economy can be tuned without editing UI code.
	SubskillUnlocks = {
		[1] = {RequiredSkillLevel = 5, MaterialCount = 1},
		[2] = {RequiredSkillLevel = 10, MaterialCount = 2},
	},
}

-- Character leveling and ascension economy.
-- Item keys below are inventory identifiers, not asset IDs.
Config.Progression.LevelCapByAscension = {15, 30, 45, 60, 75, 90, 95}
-- Character growth uses separate reference curves:
-- HP follows the level curve shape from Wuthering Waves; ATK and DEF follow HSR.
-- Ascension raises the growth coefficient from 1.5% to 3.9%.
-- Standard ascension and Limit Break bonuses remain separate from level growth.
Config.Progression.LevelGrowthRateByAscension = {0.015, 0.019, 0.023, 0.027, 0.031, 0.035, 0.039}
Config.Progression.AscensionStatBonusRate = 0.035
-- Limit Break is a distinct endgame power spike after the normal level-90 cap.
Config.Progression.LimitBreakStatBonusRate = 0.20
-- Tuned so Kafka reaches approximately 10.5k HP / 950 ATK / 700 DEF
-- at level 90 before Limit Break. Level 95 then receives the stronger
-- 3.9% growth coefficient and the separate 20% Limit Break bonus.
-- Other characters scale from their own level-1 base stats.
Config.Progression.StatGrowthScale = {
	HP = 2.60,
	ATK = 0.615,
	DEF = 0.637,
}
Config.Progression.StatGrowthCurves = {
	HP = {
		-- Wuthering Waves reference curve (Yangyang), normalized to level 1.
		{Level = 1, Value = 816},
		{Level = 20, Value = 2121.6},
		{Level = 40, Value = 4041.24},
		{Level = 50, Value = 5271.36},
		{Level = 60, Value = 6503.52},
		{Level = 70, Value = 7737.15},
		{Level = 80, Value = 8967.84},
		{Level = 90, Value = 10200},
		{Level = 95, Value = 10816.08},
	},
	ATK = {
		-- Honkai: Star Rail reference curve (Kafka), normalized to level 1.
		{Level = 1, Value = 92.4},
		{Level = 20, Value = 180.18},
		{Level = 30, Value = 263.34},
		{Level = 40, Value = 346.5},
		{Level = 50, Value = 429.66},
		{Level = 60, Value = 512.82},
		{Level = 70, Value = 595.98},
		{Level = 80, Value = 679.14},
		{Level = 95, Value = 803.88},
	},
	DEF = {
		-- Honkai: Star Rail reference curve (Kafka), normalized to level 1.
		{Level = 1, Value = 66},
		{Level = 20, Value = 128.7},
		{Level = 30, Value = 188.1},
		{Level = 40, Value = 247.5},
		{Level = 50, Value = 306.9},
		{Level = 60, Value = 366.3},
		{Level = 70, Value = 425.7},
		{Level = 80, Value = 485.1},
		{Level = 95, Value = 574.2},
	},
}
Config.Progression.LevelCosts = {
	Base = 250,
	PerLevel = 175,
}
Config.Progression.AscensionCosts = {
	[1] = {Gold = 5000, Materials = {AscensionFragment = 3}},
	[2] = {Gold = 12000, Materials = {AscensionFragment = 6, ElementCore = 2}},
	[3] = {Gold = 25000, Materials = {AscensionFragment = 10, ElementCore = 4}},
	[4] = {Gold = 45000, Materials = {AscensionFragment = 15, ElementCore = 8}},
	[5] = {Gold = 80000, Materials = {AscensionFragment = 20, ElementCore = 12}},
	[6] = {Gold = 250000, Materials = {LimitBreak = 1, AscensionFragment = 30, ElementCore = 20}},
}
Config.Progression.CharacterFlowers = {
	Kafka = "KafkaFlower",
	March7th = "March7thFlower",
}
Config.Progression.AscensionFlowerCount = {[1] = 2, [2] = 4, [3] = 6, [4] = 8, [5] = 12, [6] = 20}
Config.Progression.LevelUpCurrency = "Oro"
-- Character EXP uses the same three universal EXP materials as weapon upgrades.
-- Values are intentionally shared so inventory stacks remain consistent.
Config.Progression.ExperiencePerLevel = {Base = 500, PerLevel = 100}
Config.Progression.TotalExperienceToMax = 2692400

-- Normalize the original increasing curve to an exact full-progression EXP budget.
function Config.GetExperienceRequired(currentLevel, absoluteMaxLevel, curve)
	currentLevel = math.floor(tonumber(currentLevel) or 1)
	absoluteMaxLevel = math.max(2, math.floor(tonumber(absoluteMaxLevel) or 2))
	curve = type(curve) == "table" and curve or Config.Progression.ExperiencePerLevel
	local base = tonumber(curve.Base) or 500
	local perLevel = tonumber(curve.PerLevel) or 100
	local totalRaw = 0
	for level = 1, absoluteMaxLevel - 1 do totalRaw += math.max(1, math.floor(base + level * perLevel)) end
	local targetTotal = math.max(1, math.floor(tonumber(Config.Progression.TotalExperienceToMax) or 2692400))
	if currentLevel >= absoluteMaxLevel then return 1 end
	local raw = math.max(1, math.floor(base + currentLevel * perLevel))
	if currentLevel == absoluteMaxLevel - 1 then
		local previousTotal = 0
		for level = 1, absoluteMaxLevel - 2 do
			local previousRaw = math.max(1, math.floor(base + level * perLevel))
			previousTotal += math.floor(previousRaw * targetTotal / totalRaw)
		end
		return math.max(1, targetTotal - previousTotal)
	end
	return math.max(1, math.floor(raw * targetTotal / totalRaw))
end
Config.Progression.ExperienceMaterials = {
	CharacterExp500 = 500,
	CharacterExp1000 = 1000,
	CharacterExp3000 = 3000,
	CharacterExp8000 = 8000,
	CharacterExp20000 = 20000,
}

-- Weapon progression is separate from Resonator progression.
Config.WeaponProgression = {
	LevelCapByAscension = {15, 30, 45, 60, 75, 90},
	LevelCosts = {Base = 120, PerLevel = 95},
	ExperiencePerLevel = {Base = 500, PerLevel = 100},
	TotalExperienceToMax = 2692400,
	-- Weapons use the exact same EXP bottle tiers as characters.
	ExperienceMaterials = {
		CharacterExp500 = 500,
		CharacterExp1000 = 1000,
		CharacterExp3000 = 3000,
		CharacterExp8000 = 8000,
		CharacterExp20000 = 20000,
	},
	-- EXP granted when a non-equipped duplicate weapon is consumed as fodder.
	WeaponConsumeExperienceByRarity = {[3] = 3000, [4] = 6000},
	WeaponConsumeMaxRarity = 4,
	AscensionCosts = {
		[1] = {Oro = 2500, Iron = 3, WeaponCore = 1},
		[2] = {Oro = 5000, Iron = 5, WeaponCore = 2},
		[3] = {Oro = 9000, Iron = 8, WeaponCore = 3},
		[4] = {Oro = 15000, Iron = 12, WeaponCore = 5},
		[5] = {Oro = 24000, Iron = 18, WeaponCore = 7},
		[6] = {Oro = 36000, Iron = 25, WeaponCore = 10},
	},
	MaxRank = 5,
	DuplicateCost = 1,
	TestResources = {Oro = 1000000, Iron = 100, WeaponCore = 100, CopiesPerWeapon = 5},
}

-- Echo equipment slots are prepared as data only.
-- Combat bonuses will be assigned once the Echo system is designed.
Config.EchoSlots = {
	"Cost4",
	"Cost3A",
	"Cost3B",
	"Cost1A",
	"Cost1B",
}

-- Every skin must declare its acquisition source.
-- Supported sources:
-- Shop, Event, Reward, Robux
--
-- Robux skins must use a real Developer Product ID and must be
-- granted by a server-side ProcessReceipt handler.
Config.SkinSources = {
	Shop = true,
	Event = true,
	Reward = true,
	Robux = true,
}

-- Register skin definitions here when their artwork and acquisition
-- details are ready. Do not insert fake ProductIds or prices.
Config.Skins = {
	-- Example structure:
	-- Kafka_Alternate = {
	--     Character = "Kafka",
	--     DisplayName = "Alternate Attire",
	--     Source = "Shop",
	--     Currency = "Astralitas",
	--     Price = 0,
	--     ProductId = nil, -- Required only when Source == "Robux".
	--     Model = nil,     -- Optional character model asset reference.
	--     PreviewImage = "",
	-- },
}

-- The center-stage 3D viewport is the required character presentation.
-- It remains disabled until CharacterModels rigs and idle animations are
-- installed under ReplicatedStorage.StellarOdyssey and checked in Studio.
Config.CharacterPresentation = {
	Enabled = true,
	ShowArtwork = false, -- Keep all 2D character artwork disabled until 3D rigs are ready.
	ModelFolder = "CharacterModels",
	IdleAnimations = {
		Overview = nil,
		Weapon = nil,
		Forte = nil,
		ResonanceChain = nil,
		Echoes = nil,
		Outfits = nil,
		Skins = nil,
	},
	-- Per-section camera framing for the same 3D Resonator model.
	-- Lower DistanceMultiplier values produce a closer camera.
	SectionCamera = {
		Overview = {DistanceMultiplier = 2.15, FocusHeight = 0.06, VerticalOffset = 0.08, HorizontalOffset = 0.12},
		Weapon = {DistanceMultiplier = 2.05, FocusHeight = 0.08, VerticalOffset = 0.08, HorizontalOffset = 0.12},
		Forte = {DistanceMultiplier = 1.95, FocusHeight = 0.08, VerticalOffset = 0.08, HorizontalOffset = 0.12},
		ResonanceChain = {DistanceMultiplier = 1.78, FocusHeight = 0.08, VerticalOffset = 0.07, HorizontalOffset = 0.10},
		Echoes = {DistanceMultiplier = 2.00, FocusHeight = 0.06, VerticalOffset = 0.08, HorizontalOffset = 0.12},
		Outfits = {DistanceMultiplier = 2.15, FocusHeight = 0.06, VerticalOffset = 0.08, HorizontalOffset = 0.12},
		Skins = {DistanceMultiplier = 2.15, FocusHeight = 0.06, VerticalOffset = 0.08, HorizontalOffset = 0.12},
	},
	-- Section model slots are intentionally nil until rigs are published.
	SectionModels = {
		Overview = nil,
		Weapon = nil,
		Forte = nil,
		ResonanceChain = nil,
		Echoes = nil,
		Outfits = nil,
	},
	-- The archive environment is shared by every Resonator.
	UseSharedBackground = true,
}

-- Character-specific base stats should be registered when finalized.
-- No placeholder combat values are generated by the data migration.
Config.CharacterStats = {
	-- TEMPORARY TEST DATA for the Characters archive preview.
	-- Replace these values with the final in-game balance later.
	Kafka = {
		CombatType = "Main DPS",
		Base = {HP = 148, ATK = 92.4, DEF = 66, CritRate = "5.0%", CritDamage = "50.0%", EnergyRegen = "100.0%"},
		Bonus = {HP = 0, ATK = 0, DEF = 0, CritRate = "0.0%", CritDamage = "0.0%", EnergyRegen = "0.0%"},
		-- Legacy values retained for old data compatibility; progression now uses universal percentages.
		AscensionBonuses = {},
	},
	March7th = {
		CombatType = "Support",
		Base = {HP = 144, ATK = 69.3, DEF = 78.1, CritRate = "5.0%", CritDamage = "50.0%", EnergyRegen = "100.0%"},
		Bonus = {HP = 0, ATK = 0, DEF = 0, CritRate = "0.0%", CritDamage = "0.0%", EnergyRegen = "0.0%"},
		-- Legacy values retained for old data compatibility; progression now uses universal percentages.
		AscensionBonuses = {},
	},
	-- Per Resonator schema:
	-- Kafka = {
	--     CombatType = "Main DPS",
	--     Base = {HP = 0, ATK = 0, DEF = 0, CritRate = "5%", CritDamage = "150%", EnergyRegen = "100%"},
	--     Bonus = {HP = 0, ATK = 0, DEF = 0, CritRate = "0%", CritDamage = "0%", EnergyRegen = "0%"},
	--     GrowthPerLevel = {HP = 0, ATK = 0, DEF = 0},
	--     Other = {ElementalDamage = "0%", CooldownTime = "12s", DodgeChance = "0%", CounterattackChance = "0%"},
	-- }
	-- Base is the unmodified value, Bonus contains equipment/passive additions.
	-- GrowthPerLevel is used only for the upgrade preview; never guessed by UI.
	-- AscensionBonuses is keyed by ascension number (1-6) and contains only
	-- real stat changes granted by that ascension.
}

return Config
