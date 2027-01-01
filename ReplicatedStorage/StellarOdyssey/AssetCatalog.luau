--========================================================
-- STELLAR ODYSSEY - ASSET CATALOG
-- ReplicatedStorage > StellarOdyssey > AssetCatalog
-- CENTRAL ASSET LIBRARY V4
-- SIDE BANNER BACKGROUND + FOREGROUND SUPPORT
--========================================================

local Assets = {}

-- Shared Forte node frame. Set NodeBase to the uploaded image asset ID;
-- every skill node uses this same artwork behind its individual skill icon.
Assets.ForteUI = {
	NodeBase = "121358165489342",
	-- Individual artwork slots for each Forte node. Fill these when the
	-- skill icons are ready; empty values keep the current fallback glyph.
	SkillIcons = {
		Attack1 = "",
		Attack2 = "",
		Attack3 = "",
		Attack4 = "",
		Attack5 = "",
		CounterAttack = "",
		Ability1 = "",
		Ability2 = "",
		Ability3 = "",
		Ultimate = "",
		Passive = "",
	},
}

--========================================================
-- CURRENCIES
--========================================================

Assets.Currency = {
	Azuras = "130309517988818",
	Astralitas = "115225944102888", -- Add the Astralitas currency image ID here.
	Stardust = "", -- Add the Stardust currency image ID here.
	GoldenTicket = "90582667930687", -- Add the golden ticket image ID here.
	BlueTicket = "97353497392305", -- Add the blue ticket image ID here.
}

--========================================================
-- FORTE MATERIAL LIBRARY
-- Inventory keys are shared by every character of the same element.
-- Add published icon IDs when the material artwork is ready.
--========================================================

Assets.ForteMaterials = {
	ForteMaterial_Electro = {
		Name = "Electro Forte Core",
		Element = "Electro",
		Rarity = 4,
		Icon = "",
		Description = "A material used to strengthen Electro Resonators' Forte talents.",
	},
	ForteMaterial_Glacio = {
		Name = "Glacio Forte Core",
		Element = "Glacio",
		Rarity = 4,
		Icon = "",
		Description = "A material used to strengthen Glacio Resonators' Forte talents.",
	},
}

--========================================================
-- INVENTORY ITEM CATALOG
-- Mission rewards draw from these real Inventory keys. Add new
-- inventory objects here when their item IDs are implemented by gameplay.
--========================================================

Assets.InventoryItems = {
    Iron = {Name = "Iron", Classification = "Common", Rarity = 1, MinMissionStar = 1, Weight = 30},
    WeaponExpSmall = {Name = "Small Weapon EXP", Classification = "Common", Rarity = 1, MinMissionStar = 1, Weight = 25},
    WeaponCore = {Name = "Weapon Core", Classification = "Uncommon", Rarity = 2, MinMissionStar = 2, Weight = 16},
    WeaponExpMedium = {Name = "Medium Weapon EXP", Classification = "Uncommon", Rarity = 2, MinMissionStar = 2, Weight = 14},
    WeaponExpLarge = {Name = "Large Weapon EXP", Classification = "Rare", Rarity = 3, MinMissionStar = 3, Weight = 8},
    ForteMaterial_Electro = {Name = "Electro Forte Core", Classification = "Epic", Rarity = 4, MinMissionStar = 4, Weight = 4},
    ForteMaterial_Glacio = {Name = "Glacio Forte Core", Classification = "Epic", Rarity = 4, MinMissionStar = 4, Weight = 3},
}

--========================================================
-- UI ICONS
--========================================================

Assets.WeaponUI = {
	-- Add the published Roblox image IDs here when the weapon UI icon assets are ready.
	Switch = "",
	Upgrade = "",
	Level = "",
	Rank = "",
	Iron = "",
	WeaponCore = "",
	WeaponExpSmall = "",
	WeaponExpMedium = "",
	WeaponExpLarge = "",
}

Assets.UI = {
	Summon = "138528009428574",
	History = "113211051615295",
	Shop = "134681618271334",
	Rates = "99766876193464",
	Pity = "119248449667528",
	PaymentSwitch = "", -- Image used by the small payment switch button.

	Back = "",
	Close = "79646767624700",
	Skip = "",
	Settings = "",
	Info = "",
	Refresh = "113211051615295",
	ArrowLeft = "",
	ArrowRight = "",
	Lock = "",

	Star = "83820560413837",
	UP = "140170184959311",
	Weapon = "",
	FourStarGlow = "",
	StarGlow = "",
}

--========================================================
-- BANNER CATEGORY TAG IMAGES
--========================================================

Assets.BannerTags = {
	Promotional = "130851556023898",
	Permanent = "103392956466191",
	Event = "134192800270718",
	Starter = "",
	Discount = "",
}

--========================================================
-- CHARACTER ART LIBRARY
--
-- Banner:
-- Imagen utilizada en el banner principal.
--
-- Background:
-- Fondo utilizado en la pantalla principal del summon.
--
-- SideBackground:
-- Fondo exclusivo de la tarjeta lateral.
--
-- SideForeground:
-- Personaje independiente que sobresale de la tarjeta.
--========================================================

Assets.Characters = {

	Kafka = {
		Portrait = "76704546978745",
		Profile = "",
		Icon = "",

		Banner = "86518975555704",
		Background = "80578642376225",

		SideBackground = "75067005156964",
		SideForeground = "76704546978745",

		Summon = "120306418297492",
		GIF = "",
		ResonanceSymbol = "", -- Character-specific symbol centered in each Resonance Chain node.
	},

	Seele = {
		Portrait = "76704546978745",
		Profile = "",
		Icon = "",

		Banner = "86518975555704",
		Background = "80578642376225",

		SideBackground = "75067005156964",
		SideForeground = "76704546978745",

		Summon = "120306418297492",
		GIF = "",
	},

	Character1 = {
		Portrait = "76704546978745",
		Profile = "",
		Icon = "",

		Banner = "86518975555704",
		Background = "80578642376225",

		SideBackground = "75067005156964",
		SideForeground = "76704546978745",

		Summon = "120306418297492",
		GIF = "",
	},

	Character2 = {
		Portrait = "76704546978745",
		Profile = "",
		Icon = "",

		Banner = "86518975555704",
		Background = "80578642376225",

		SideBackground = "75067005156964",
		SideForeground = "76704546978745",

		Summon = "120306418297492",
		GIF = "",
	},

	March7th = {
		Portrait = "76704546978745",
		Profile = "",
		Icon = "",

		Banner = "86518975555704",
		Background = "80578642376225",

		SideBackground = "75067005156964",
		SideForeground = "76704546978745",

		Summon = "120306418297492",
		GIF = "",
		ResonanceSymbol = "", -- Character-specific symbol centered in each Resonance Chain node.
	},

	Amber = {
		Portrait = "76704546978745",
		Profile = "",
		Icon = "",

		Banner = "86518975555704",
		Background = "80578642376225",

		SideBackground = "75067005156964",
		SideForeground = "76704546978745",

		Summon = "120306418297492",
		GIF = "",
	},

	Baizhi = {
		Portrait = "76704546978745",
		Profile = "",
		Icon = "",

		Banner = "86518975555704",
		Background = "80578642376225",

		SideBackground = "75067005156964",
		SideForeground = "76704546978745",

		Summon = "120306418297492",
		GIF = "",
	},

	EventCharacter1 = {
		Portrait = "76704546978745",
		Profile = "",
		Icon = "",

		Banner = "86518975555704",
		Background = "80578642376225",

		SideBackground = "75067005156964",
		SideForeground = "76704546978745",

		Summon = "120306418297492",
		GIF = "",
	},

	EventCharacter2 = {
		Portrait = "76704546978745",
		Profile = "",
		Icon = "",

		Banner = "86518975555704",
		Background = "80578642376225",

		SideBackground = "75067005156964",
		SideForeground = "76704546978745",

		Summon = "120306418297492",
		GIF = "",
	},
}

-- Character-specific symbol placed at the center of all six shared node images.
-- Add the character's published Roblox image ID to ResonanceSymbol.
for _, characterAssets in pairs(Assets.Characters) do
	if characterAssets.ResonanceSymbol == nil then
		characterAssets.ResonanceSymbol = ""
	end
end

--========================================================
-- ELEMENT ICON LIBRARY
--========================================================

Assets.Elements = {
	Fusion = "",
	Glacio = "",
	Electro = "",
	Aero = "",
	Spectro = "",
	Havoc = "",
}

-- Element artwork variants are shared across every character of that element.
-- Overview layers the bright symbol over a larger base silhouette.
Assets.ElementForms = {
	Electro = {
		Base = "115354398274277",
		Bright = "111793085384761",
	},
}

--========================================================
-- CHARACTER ARCHIVE UI ICONS
-- Add Roblox image asset IDs here when each symbol is ready.
-- Empty values keep the icon slots prepared without fake assets.
--========================================================
Assets.CharacterUI = {
	-- Shared artwork for the six Resonance Chain node positions.
	-- Each image is reused by every character; grayscale originals are recommended.
	ResonancePanel = "", -- Legacy slot; section artwork is configured in SectionArtworks below.
	ResonancePanelHeader = "", -- Duplicate artwork now uses the same identity-panel backdrop slot as Overview and Weapons.
	SectionArtworks = {
		Overview = "104797898370497",
		Weapon = "118848102812843",
		Forte = "116779647009863",
		ResonanceChain = "99402273923754",
	},
	ResonanceNumbers = { -- One number/emblem image for each selected duplicate sequence.
		[1] = "",
		[2] = "",
		[3] = "",
		[4] = "",
		[5] = "",
		[6] = "",
	},
	ResonanceNodes = { -- Shared node artwork: the same index image is used for every character.
		[1] = "",
		[2] = "",
		[3] = "",
		[4] = "",
		[5] = "",
		[6] = "",
	},
	SectionIcons = {
		Overview = "99878431897713",
		Weapon = "133276723759314",
		Forte = "89397114374945",
		ResonanceChain = "",
		Echoes = "",
		Outfits = "",
	},
	StatIcons = {
		-- Confirmed character-stat artwork. Remaining slots stay empty until IDs are supplied.
		HP = "105024279688062",
		ATK = "115380876792977",
		DEF = "99523831945254",
		CritRate = "107332146071035",
		CritDamage = "129647138337137",
		EnergyRegen = "125381686655511",
		["CRIT. RATE"] = "107332146071035",
		["CRIT. DMG"] = "129647138337137",
		["ENERGY REGEN"] = "125381686655511",
		["RECARGA DE ENERGIA"] = "125381686655511",
		["BASIC ATTACK DMG"] = "",
		["COUNTERATTACK DMG"] = "",
		["RESONANCE SKILL DMG"] = "",
		["RESONANCE LIBERATION DMG"] = "",
		["DAMAGE BONUS"] = "",
		["DAMAGE"] = "",
		["ELEMENTAL DMG"] = "",
		["ELEMENT DMG"] = "",
		["FUSION DMG"] = "",
		["GLACIO DMG"] = "",
		["ELECTRO DMG"] = "",
		["AERO DMG"] = "",
		["SPECTRO DMG"] = "",
		["HAVOC DMG"] = "",
		["HEALING BONUS"] = "",
		["DODGE PROB."] = "",
		["COUNTERATTACK PROB."] = "",
		["DAMAGE REDUCTION"] = "",
		["COOLDOWN REDUCTION"] = "",
	},
	ElementIcons = {
		Fusion = "",
		Glacio = "",
		Electro = "",
		Aero = "",
		Spectro = "",
		Havoc = "",
	},
	AscensionIcons = {
		Unlocked = "",
		Locked = "",
	},
	RoleIcons = {
		MainDPS = "",
		SubDPS = "",
		Support = "",
		Sustain = "",
		Tank = "",
		Nuke = "",
		Farm = "",
		Summon = "",
	},
	PlannerIcon = "",
	RosterGridIcon = "",
}

-- CLASS / PATH ICON LIBRARY
-- Fill these image IDs and set each character's Class field below.
Assets.Classes = {
	Destruction = "",
	Hunt = "",
	Erudition = "",
	Harmony = "",
	Nihility = "",
	Preservation = "",
	Abundance = "",
	Remembrance = "",
	Elation = "",
}

--========================================================
-- WARP RESULTS - IMAGE PLACEHOLDERS
--========================================================
-- Add your uploaded Roblox image IDs here later.
-- Keep empty strings until the assets are ready.

Assets.WarpResults = {
	PathEmblems = {
		Destruction = "",
		Hunt = "",
		Erudition = "",
		Harmony = "",
		Nihility = "",
		Preservation = "",
		Abundance = "",
		Remembrance = "",
		Elation = "",
	},

	-- One gold star image is repeated 3, 4, or 5 times
	-- according to the reward rarity.
	Star = "",
}

--========================================================
-- FEATURED PANEL
--========================================================

Assets.FeaturedFrame = "" -- Add the new featured vignette image ID here.
Assets.FeaturedPanel = "137190262862496" -- Legacy image retained for compatibility

--========================================================
-- FEATURED ELEMENT SQUARE IMAGES
--========================================================

Assets.ElementPanels = {
	Fusion = "",
	Glacio = "",
	Electro = "137940245372933",
	Aero = "",
	Spectro = "",
	Havoc = "",
}
--========================================================
-- FEATURED NAME IMAGES
-- Imágenes de los nombres encima de la viñeta.
--========================================================

Assets.FeaturedNameImages = {
	Kafka = "121667931584756",
	Seele = "121667931584756",
	Character1 = "121667931584756",
	Character2 = "121667931584756",
	March7th = "121667931584756",
	Amber = "121667931584756",
	Baizhi = "121667931584756",

	StellarCore = "",
	EternalCore = "",
	Weapon1 = "",
	Weapon2 = "",
}
--========================================================
-- CHARACTER INFORMATION
--========================================================

Assets.CharacterInfo = {

	Kafka = {
		Name = "Kafka",
		Class = "Nihility",
		Rarity = 5,
		Element = "Electro",
		Type = "Character",
		Category = "Common",
		Description = "Featured character of Stellar Odyssey.",
	},

	Seele = {
		Name = "Seele",
		Class = "", -- Set to a key from Assets.Classes.
		Rarity = 5,
		Element = "Havoc",
		Type = "Character",
		Category = "Common",
		Description = "Character of Eternal Odyssey.",
	},

	March7th = {
		Name = "March 7th",
		Class = "Preservation",
		Rarity = 4,
		Element = "Glacio",
		Type = "Character",
		Category = "Common",
		Description = "",
	},

	Amber = {
		Name = "Amber",
		Class = "", -- Set to a key from Assets.Classes.
		Rarity = 4,
		Element = "Fusion",
		Type = "Character",
		Category = "Common",
		Description = "",
	},

	Baizhi = {
		Name = "Baizhi",
		Class = "", -- Set to a key from Assets.Classes.
		Rarity = 4,
		Element = "Glacio",
		Type = "Character",
		Category = "Common",
		Description = "",
	},

	EventCharacter1 = {
		Name = "Event Character 1",
		Class = "", -- Set to a key from Assets.Classes.
		Rarity = 5,
		Element = "Unknown",
		Type = "Character",
		Category = "Event",
		Description = "",
	},

	EventCharacter2 = {
		Name = "Event Character 2",
		Class = "", -- Set to a key from Assets.Classes.
		Rarity = 4,
		Element = "Unknown",
		Type = "Character",
		Category = "Event",
		Description = "",
	},
}

--========================================================
-- CHARACTER POOLS
--========================================================

Assets.CharacterPools = {

	CommonFiveStar = {
		"Kafka",
		"Seele",
	},

	CommonFourStar = {
		"March7th",
		"Amber",
		"Baizhi",
	},

	EventFiveStar = {
		"EventCharacter1",
	},

	EventFourStar = {
		"EventCharacter2",
	},
}

--========================================================
-- WEAPON ART LIBRARY
--
-- SideBackground y SideForeground funcionan igual que
-- en Characters, pero para los banners de armas.
--========================================================

Assets.Weapons = {

	-- TEST LOADOUT: Kafka
	PatienceIsAllYouNeed = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		SideBackground = "",
		SideForeground = "",
		GIF = "",
	},

	-- TEST LOADOUT: March 7th
	DayOneOfMyNewLife = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		SideBackground = "",
		SideForeground = "",
		GIF = "",
	},

	-- TEST LOADOUT: 3-star weapon
	Loop = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		SideBackground = "",
		SideForeground = "",
		GIF = "",
	},

	StellarCore = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		SideBackground = "",
		SideForeground = "",
		GIF = "",
	},

	EternalCore = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		SideBackground = "",
		SideForeground = "",
		GIF = "",
	},

	Weapon1 = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		SideBackground = "",
		SideForeground = "",
		GIF = "",
	},

	Weapon2 = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		SideBackground = "",
		SideForeground = "",
		GIF = "",
	},

	EventWeapon1 = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		SideBackground = "",
		SideForeground = "",
		GIF = "",
	},

	EventWeapon2 = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		SideBackground = "",
		SideForeground = "",
		GIF = "",
	},

	TrainingSword = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		SideBackground = "",
		SideForeground = "",
		GIF = "",
	},
}

--========================================================
-- WEAPON INFORMATION
--========================================================

Assets.WeaponInfo = {

	PatienceIsAllYouNeed = {
		Name = "Patience Is All You Need",
		Class = "Nihility",
		Rarity = 5,
		Category = "Test",
		StartingLevel = 1,
		BaseATK = 100,
		ATKPerLevel = 9,
		SecondaryStatName = "Effect Hit Rate",
		SecondaryStatBase = 0.06,
		SecondaryStatPerLevel = 0.003,
		SecondaryStatSuffix = "%",
		Rank = 1,
		PassiveName = "Spider's Web",
		Description = "Each hit increases the wearer's ATK and grants a small Speed increase.",
	},

	DayOneOfMyNewLife = {
		Name = "Day One of My New Life",
		Class = "Preservation",
		Rarity = 4,
		Category = "Test",
		StartingLevel = 1,
		BaseATK = 90,
		ATKPerLevel = 7,
		SecondaryStatName = "DEF",
		SecondaryStatBase = 0.06,
		SecondaryStatPerLevel = 0.002,
		SecondaryStatSuffix = "%",
		Rank = 1,
		PassiveName = "At This Very Moment",
		Description = "Increases the wearer's DEF and grants damage resistance to all allies.",
	},

	Loop = {
		Name = "Loop",
		Class = "Nihility",
		Rarity = 3,
		Category = "Test",
		StartingLevel = 1,
		BaseATK = 70,
		ATKPerLevel = 5,
		SecondaryStatName = "Effect Hit Rate",
		SecondaryStatBase = 0.04,
		SecondaryStatPerLevel = 0.0015,
		SecondaryStatSuffix = "%",
		Rank = 1,
		PassiveName = "Detection",
		Description = "Increases damage dealt to slowed enemies.",
	},

	StellarCore = {
		Name = "Stellar Core",
		Class = "", -- Optional fallback; linked character class takes priority.
		Rarity = 5,
		Category = "Promotional",
		Description = "",
	},

	EternalCore = {
		Name = "Eternal Core",
		Class = "", -- Optional fallback; linked character class takes priority.
		Rarity = 5,
		Category = "Permanent",
		Description = "",
	},

	Weapon1 = {
		Name = "Weapon 1",
		Class = "", -- Optional fallback; linked character class takes priority.
		Rarity = 4,
		Category = "Common",
		Description = "",
	},

	Weapon2 = {
		Name = "Weapon 2",
		Class = "", -- Optional fallback; linked character class takes priority.
		Rarity = 4,
		Category = "Common",
		Description = "",
	},

	EventWeapon1 = {
		Name = "Event Weapon 1",
		Class = "", -- Optional fallback; linked character class takes priority.
		Rarity = 5,
		Category = "Event",
		Description = "",
	},

	EventWeapon2 = {
		Name = "Event Weapon 2",
		Class = "", -- Optional fallback; linked character class takes priority.
		Rarity = 4,
		Category = "Event",
		Description = "",
	},

	TrainingSword = {
		Name = "Training Sword",
		Class = "", -- Optional fallback; linked character class takes priority.
		Rarity = 3,
		Category = "Common",
		Description = "A basic training sword.",
	},
}

--========================================================
-- WEAPON POOLS
--========================================================

Assets.WeaponPools = {

	CommonFiveStar = {
		"EternalCore",
	},

	CommonFourStar = {
		"Weapon1",
		"Weapon2",
	},

	PromotionalFiveStar = {
		"StellarCore",
	},

	EventFiveStar = {
		"EventWeapon1",
	},

	EventFourStar = {
		"EventWeapon2",
	},
}
--========================================================
-- BANNER CATEGORY CONFIGURATION
--========================================================

Assets.BannerCategories = {

	Permanent = {
		DisplayName = "PERMANENTE",
		Order = 1,
	},

	Event = {
		DisplayName = "EVENTO",
		Order = 2,
	},

	Promotional = {
		DisplayName = "PROMOCIONAL",
		Order = 3,
	},
}

--========================================================
-- BANNER DEFINITIONS
--========================================================

Assets.BannerDefinitions = {

	-- CHARACTER BANNERS

	Eternal = {
		Name = "Eternal Odyssey",
		Type = "Character",
		Category = "Permanent",

		FeaturedCharacter = "Seele",

		PoolFiveStar = "CommonFiveStar",
		PoolFourStar = "CommonFourStar",
		FeaturedPool = "CommonFiveStar",

		WeaponBanner = "EternalArmament",
	},

	Stellar = {
		Name = "Stellar Odyssey I",
		Type = "Character",
		Category = "Promotional",

		FeaturedCharacter = "Kafka",

		PoolFiveStar = "CommonFiveStar",
		PoolFourStar = "CommonFourStar",
		FeaturedPool = "CommonFiveStar",

		WeaponBanner = "Armament",
	},

	Stellar2 = {
		Name = "Stellar Odyssey II",
		Type = "Character",
		Category = "Promotional",

		FeaturedCharacter = "Character2",

		PoolFiveStar = "CommonFiveStar",
		PoolFourStar = "CommonFourStar",
		FeaturedPool = "CommonFiveStar",

		WeaponBanner = "Armament2",
	},

	Event = {
		Name = "Event Convene",
		Type = "Character",
		Category = "Event",

		FeaturedCharacter = "EventCharacter1",

		PoolFiveStar = "EventFiveStar",
		PoolFourStar = "EventFourStar",
		FeaturedPool = "EventFiveStar",

		WeaponBanner = "EventArmament",
	},

	-- WEAPON BANNERS

	EternalArmament = {
		Name = "Eternal Armament",
		Type = "Weapon",
		Category = "Permanent",

		FeaturedWeapon = "EternalCore",
		LinkedCharacterBanner = "Eternal",

		PoolFiveStar = "CommonFiveStar",
		PoolFourStar = "CommonFourStar",
	},

	Armament = {
		Name = "Stellar Armament I",
		Type = "Weapon",
		Category = "Promotional",

		FeaturedWeapon = "StellarCore",
		LinkedCharacterBanner = "Stellar",

		PoolFiveStar = "PromotionalFiveStar",
		PoolFourStar = "CommonFourStar",
	},

	Armament2 = {
		Name = "Stellar Armament II",
		Type = "Weapon",
		Category = "Promotional",

		FeaturedWeapon = "Weapon2",
		LinkedCharacterBanner = "Stellar2",

		PoolFiveStar = "PromotionalFiveStar",
		PoolFourStar = "CommonFourStar",
	},

	EventArmament = {
		Name = "Event Armament",
		Type = "Weapon",
		Category = "Event",

		FeaturedWeapon = "EventWeapon1",
		LinkedCharacterBanner = "Event",

		PoolFiveStar = "EventFiveStar",
		PoolFourStar = "EventFourStar",
	},
}

--========================================================
-- LEGACY ASSET LIBRARIES
--========================================================

Assets.FourStarCharacters = {
	Character1 = "",
	Character2 = "",
	Character3 = "",
	Character4 = "",
}

Assets.ThreeStarWeapons = {
	TrainingSword = "",
	Weapon1 = "",
	Weapon2 = "",
	Weapon3 = "",
	Weapon4 = "",
}

--========================================================
-- BACKGROUNDS
--========================================================

Assets.Backgrounds = {

	-- GENERAL CHARACTERS ARCHIVE BACKGROUND.
	-- Este fondo pertenece a toda la interfaz de Characters; no cambia
	-- al seleccionar otro personaje. Coloca aquí el ID de la imagen de Roblox.
	Characters = "102276847253454",

	-- Legacy compatibility key. Characters takes priority when both are set.
	ResonatorArchive = "",

	Summon = "",
	SummonPanel = "89093892681529",
	History = "",
	Shop = "",
	Rates = "",
	Pity = "",

	MainMenu = "",
	Loading = "",
}

--========================================================
-- ANIMATION & EFFECTS
--========================================================

Assets.Effects = {

	SummonFlash = "",
	FiveStar = "",
	FourStar = "",
	ThreeStar = "",

	BackgroundAnimation = "",
	OpeningAnimation = "",
	RevealAnimation = "",
}

--========================================================
-- FONTS
--========================================================

Assets.Fonts = {
	LaguSans = "",
	Fallback = "",
}

--========================================================
-- ASSET CONVERSION
--========================================================

function Assets.Image(id)

	if id == nil then
		return ""
	end

	if type(id) ~= "string" and type(id) ~= "number" then
		return ""
	end

	local asset = tostring(id)

	if asset == "" then
		return ""
	end

	if asset:match("^rbxassetid://") then
		return asset
	end

	if asset:match("^%d+$") then
		return "rbxassetid://" .. asset
	end

	return ""
end

--========================================================
-- PATH RETRIEVAL
--========================================================

function Assets.Get(path)

	if type(path) ~= "table" then
		return ""
	end

	local current = Assets

	for _, key in ipairs(path) do

		if type(current) ~= "table" then
			return ""
		end

		current = current[key]

		if current == nil then
			return ""
		end
	end

	return Assets.Image(current)
end

--========================================================
-- RAW DATA RETRIEVAL
--========================================================

function Assets.GetInfo(category, name)

	local section = Assets[category]

	if type(section) ~= "table" then
		return nil
	end

	return section[name]
end

--========================================================
-- CHARACTER INFORMATION
--========================================================

function Assets.GetCharacterInfo(name)

	return Assets.CharacterInfo[name]
end

--========================================================
-- CHARACTER ART
--========================================================

function Assets.GetCharacterArt(name, artType)

	local character = Assets.Characters[name]

	if not character then
		return ""
	end

	return Assets.Image(character[artType])
end

--========================================================
-- WEAPON INFORMATION
--========================================================

function Assets.GetWeaponInfo(name)

	return Assets.WeaponInfo[name]
end

--========================================================
-- WEAPON ART
--========================================================

function Assets.GetWeaponArt(name, artType)

	local weapon = Assets.Weapons[name]

	if not weapon then
		return ""
	end

	return Assets.Image(weapon[artType])
end

--========================================================
-- BANNER INFORMATION
--========================================================

function Assets.GetBannerInfo(bannerKey)

	return Assets.BannerDefinitions[bannerKey]
end

--========================================================
-- BANNER CATEGORY
--========================================================

function Assets.GetBannerCategory(bannerKey)

	local banner = Assets.BannerDefinitions[bannerKey]

	if not banner then
		return nil
	end

	return Assets.BannerCategories[banner.Category]
end

--========================================================
-- GET CHARACTER POOL
--========================================================

function Assets.GetCharacterPool(poolName)

	return Assets.CharacterPools[poolName] or {}
end

--========================================================
-- GET WEAPON POOL
--========================================================

function Assets.GetWeaponPool(poolName)

	return Assets.WeaponPools[poolName] or {}
end

--========================================================
-- RANDOM VALID CHARACTER
--========================================================

function Assets.GetRandomCharacter(poolName)

	local pool = Assets.GetCharacterPool(poolName)
	local validCharacters = {}

	for _, name in ipairs(pool) do

		local info = Assets.CharacterInfo[name]

		if info and info.Name and info.Rarity then
			table.insert(validCharacters, name)
		end
	end

	if #validCharacters == 0 then
		return nil
	end

	return validCharacters[math.random(1, #validCharacters)]
end

--========================================================
-- RANDOM VALID WEAPON
--========================================================

function Assets.GetRandomWeapon(poolName)

	local pool = Assets.GetWeaponPool(poolName)
	local validWeapons = {}

	for _, name in ipairs(pool) do

		local info = Assets.WeaponInfo[name]

		if info and info.Name and info.Rarity then
			table.insert(validWeapons, name)
		end
	end

	if #validWeapons == 0 then
		return nil
	end

	return validWeapons[math.random(1, #validWeapons)]
end

--========================================================
-- RANDOM FEATURED CHARACTER FOR BANNER
--========================================================

function Assets.GetRandomBannerCharacter(bannerKey)

	local banner = Assets.BannerDefinitions[bannerKey]

	if not banner or banner.Type ~= "Character" then
		return nil
	end

	return Assets.GetRandomCharacter(banner.FeaturedPool)
end

--========================================================
-- RANDOM FEATURED WEAPON FOR BANNER
--========================================================

function Assets.GetRandomBannerWeapon(bannerKey)

	local banner = Assets.BannerDefinitions[bannerKey]

	if not banner or banner.Type ~= "Weapon" then
		return nil
	end

	return Assets.GetRandomWeapon(banner.PoolFiveStar)
end

--========================================================
-- RESOLVE FEATURED ITEM
--========================================================

function Assets.ResolveFeaturedItem(bannerKey, featuredOverride)

	local banner = Assets.BannerDefinitions[bannerKey]

	if not banner then
		return nil
	end

	if type(featuredOverride) == "string"
		and featuredOverride ~= "" then

		return featuredOverride
	end

	if banner.Type == "Character" then
		return banner.FeaturedCharacter
	end

	if banner.Type == "Weapon" then
		return banner.FeaturedWeapon
	end

	return nil
end

--========================================================
-- GET BANNER ART AUTOMATICALLY
--========================================================

function Assets.GetBannerArt(bannerKey, artType, featuredOverride)

	local banner = Assets.BannerDefinitions[bannerKey]

	if not banner then
		return ""
	end

	local featured = Assets.ResolveFeaturedItem(
		bannerKey,
		featuredOverride
	)

	if not featured then
		return ""
	end

	if banner.Type == "Character" then
		return Assets.GetCharacterArt(featured, artType)
	end

	if banner.Type == "Weapon" then
		return Assets.GetWeaponArt(featured, artType)
	end

	return ""
end


--========================================================
-- GET SIDE BANNER BACKGROUND
--
-- IMPORTANTE:
-- La imagen Banner es el fondo de la tarjeta lateral.
-- Background NO se utiliza aquí.
--========================================================

function Assets.GetSideBannerBackground(bannerKey, featuredOverride)

	local banner = Assets.BannerDefinitions[bannerKey]

	if not banner then
		return ""
	end

	local featured = Assets.ResolveFeaturedItem(
		bannerKey,
		featuredOverride
	)

	if not featured then
		return ""
	end

	if banner.Type == "Character" then
		return Assets.GetCharacterArt(featured, "Banner")
	end

	if banner.Type == "Weapon" then
		return Assets.GetWeaponArt(featured, "Banner")
	end

	return ""
end

--========================================================
-- GET SIDE BANNER FOREGROUND
--
-- Utiliza EXCLUSIVAMENTE SideForeground.
-- No reutiliza Banner, Background, Portrait ni Icon.
-- Así evitamos duplicar la imagen del fondo.
--========================================================

function Assets.GetSideBannerForeground(bannerKey, featuredOverride)

	local banner = Assets.BannerDefinitions[bannerKey]

	if not banner then
		return ""
	end

	local featured = Assets.ResolveFeaturedItem(
		bannerKey,
		featuredOverride
	)

	if not featured then
		return ""
	end

	if banner.Type == "Character" then
		return Assets.GetCharacterArt(featured, "SideForeground")
	end

	if banner.Type == "Weapon" then
		return Assets.GetWeaponArt(featured, "SideForeground")
	end

	return ""
end


--========================================================
-- GET FEATURED ITEM NAME
--========================================================

function Assets.GetFeaturedItem(bannerKey, featuredOverride)

	return Assets.ResolveFeaturedItem(
		bannerKey,
		featuredOverride
	)
end

--========================================================
-- GET FEATURED ITEM INFORMATION
--========================================================

function Assets.GetFeaturedInfo(bannerKey, featuredOverride)

	local banner = Assets.BannerDefinitions[bannerKey]
	if not banner then return nil end

	local featured = Assets.ResolveFeaturedItem(bannerKey, featuredOverride)
	if not featured then return nil end

	if banner.Type == "Character" then
		return Assets.GetCharacterInfo(featured)
	end

	if banner.Type == "Weapon" then
		local weaponInfo = Assets.GetWeaponInfo(featured)
		if not weaponInfo then return nil end

		-- Copy metadata to avoid mutating the shared WeaponInfo entry.
		local result = {}
		for key, value in pairs(weaponInfo) do result[key] = value end

		local linkedBanner = Assets.BannerDefinitions[banner.LinkedCharacterBanner]
		local linkedCharacter = linkedBanner and linkedBanner.FeaturedCharacter
		local linkedInfo = linkedCharacter and Assets.GetCharacterInfo(linkedCharacter)
		if linkedInfo then
			result.Class = linkedInfo.Class or result.Class or ""
			result.Element = linkedInfo.Element or result.Element or ""
		end
		return result
	end

	return nil
end

-- IMAGE SETUP QUICK GUIDE
--
-- For each character or weapon:
--
-- SideBackground = "ID_DE_LA_IMAGEN_DE_FONDO"
-- SideForeground = "ID_DE_LA_IMAGEN_DEL_PERSONAJE"
--
-- SideBackground:
-- Imagen horizontal/de fondo para la tarjeta lateral.
--
-- SideForeground:
-- Render del personaje o arma con fondo transparente.
--
-- Si estos campos están vacíos, el sistema usa las imágenes
-- Banner / Background existentes como respaldo.
--========================================================


--========================================================
-- ACTIVE DEVELOPMENT CATALOG
-- Only Kafka, March 7th and the three approved test weapons
-- are exposed to the game systems during this development phase.
--========================================================

local ACTIVE_CHARACTERS = {
	Kafka = true,
	March7th = true,
}

local ACTIVE_WEAPONS = {
	PatienceIsAllYouNeed = true,
	DayOneOfMyNewLife = true,
	Loop = true,
}

local function KeepCatalogEntries(source, allowed)
	for key in pairs(source) do
		if not allowed[key] then
			source[key] = nil
		end
	end
end

KeepCatalogEntries(Assets.Characters, ACTIVE_CHARACTERS)
KeepCatalogEntries(Assets.CharacterInfo, ACTIVE_CHARACTERS)
KeepCatalogEntries(Assets.FeaturedNameImages, ACTIVE_CHARACTERS)
KeepCatalogEntries(Assets.Weapons, ACTIVE_WEAPONS)
KeepCatalogEntries(Assets.WeaponInfo, ACTIVE_WEAPONS)

Assets.CharacterPools = {
	CommonFiveStar = {"Kafka"},
	CommonFourStar = {"March7th"},
	EventFiveStar = {"Kafka"},
	EventFourStar = {"March7th"},
}

Assets.WeaponPools = {
	CommonFiveStar = {"PatienceIsAllYouNeed"},
	CommonFourStar = {"DayOneOfMyNewLife"},
	PromotionalFiveStar = {"PatienceIsAllYouNeed"},
	EventFiveStar = {"PatienceIsAllYouNeed"},
	EventFourStar = {"DayOneOfMyNewLife"},
}

Assets.FourStarCharacters = {}
Assets.ThreeStarWeapons = {
	Loop = "",
}

-- Keep all existing banner UI slots, but point every banner to the
-- two active characters and the three active weapons only.
for bannerKey, banner in pairs(Assets.BannerDefinitions) do
	if banner.Type == "Character" then
		banner.FeaturedCharacter = "Kafka"
		banner.PoolFiveStar = "CommonFiveStar"
		banner.PoolFourStar = "CommonFourStar"
		banner.FeaturedPool = "CommonFiveStar"
	elseif banner.Type == "Weapon" then
		banner.FeaturedWeapon = "PatienceIsAllYouNeed"
		banner.PoolFiveStar = "CommonFiveStar"
		banner.PoolFourStar = "CommonFourStar"
	end
end

return Assets
