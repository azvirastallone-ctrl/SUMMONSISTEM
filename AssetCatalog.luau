
--========================================================
-- STELLAR ODYSSEY - ASSET CATALOG
-- ReplicatedStorage > StellarOdyssey > AssetCatalog
-- CENTRAL ASSET LIBRARY V3
-- LINKED CHARACTER / WEAPON BANNER SYSTEM
-- DYNAMIC FEATURED OVERRIDE SUPPORT
--========================================================

local Assets = {}

--========================================================
-- CURRENCIES
--========================================================

Assets.Currency = {
	Azuras = "130309517988818",
}

--========================================================
-- UI ICONS
--========================================================

Assets.UI = {
	Summon = "138528009428574",
	History = "113211051615295",
	Shop = "134681618271334",
	Rates = "99766876193464",
	Pity = "119248449667528",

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
--========================================================

Assets.Characters = {

	Kafka = {
		Portrait = "",
		Profile = "",
		Icon = "",
		Banner = "86518975555704",
		Background = "80578642376225",
		Summon = "120306418297492",
		GIF = "",
	},

	Seele = {
		Portrait = "",
		Profile = "",
		Icon = "",
		Banner = "83900538009556",
		Background = "120306418297492",
		Summon = "",
		GIF = "",
	},

	Character1 = {
		Portrait = "",
		Profile = "",
		Icon = "",
		Banner = "",
		Background = "",
		Summon = "",
		GIF = "",
	},

	Character2 = {
		Portrait = "",
		Profile = "",
		Icon = "",
		Banner = "",
		Background = "",
		Summon = "",
		GIF = "",
	},

	March7th = {
		Portrait = "",
		Profile = "",
		Icon = "",
		Banner = "",
		Background = "",
		Summon = "",
		GIF = "",
	},

	Amber = {
		Portrait = "",
		Profile = "",
		Icon = "",
		Banner = "",
		Background = "",
		Summon = "",
		GIF = "",
	},

	Baizhi = {
		Portrait = "",
		Profile = "",
		Icon = "",
		Banner = "",
		Background = "",
		Summon = "",
		GIF = "",
	},

	EventCharacter1 = {
		Portrait = "",
		Profile = "",
		Icon = "",
		Banner = "",
		Background = "",
		Summon = "",
		GIF = "",
	},

	EventCharacter2 = {
		Portrait = "",
		Profile = "",
		Icon = "",
		Banner = "",
		Background = "",
		Summon = "",
		GIF = "",
	},
}

--========================================================
-- ELEMENT ICON LIBRARY
--========================================================

Assets.Elements = {
	Lightning = "",
	Electro = "",
	Quantum = "",
	Ice = "",
	Frost = "",
	Fire = "",
	Aero = "",
	Wind = "",
	Spectro = "",
	Glacio = "",
	Havoc = "",
}

--========================================================
-- FEATURED PANEL
--========================================================

Assets.FeaturedPanel = "137190262862496"

--========================================================
-- FEATURED ELEMENT SQUARE IMAGES
--========================================================

Assets.ElementPanels = {
	Lightning = "137940245372933",
	Electro = "",
	Quantum = "",
	Ice = "",
	Frost = "",
	Fire = "",
	Aero = "",
	Wind = "",
	Spectro = "",
	Glacio = "",
	Havoc = "",
}

--========================================================
-- CHARACTER INFORMATION
--========================================================

Assets.CharacterInfo = {

	Kafka = {
		Name = "Kafka",
		Rarity = 5,
		Element = "Lightning",
		Type = "Character",
		Category = "Common",
		Description = "Featured character of Stellar Odyssey.",
	},

	Seele = {
		Name = "Seele",
		Rarity = 5,
		Element = "Quantum",
		Type = "Character",
		Category = "Common",
		Description = "Character of Eternal Odyssey.",
	},

	March7th = {
		Name = "March 7th",
		Rarity = 4,
		Element = "Ice",
		Type = "Character",
		Category = "Common",
		Description = "",
	},

	Amber = {
		Name = "Amber",
		Rarity = 4,
		Element = "Fire",
		Type = "Character",
		Category = "Common",
		Description = "",
	},

	Baizhi = {
		Name = "Baizhi",
		Rarity = 4,
		Element = "Ice",
		Type = "Character",
		Category = "Common",
		Description = "",
	},

	EventCharacter1 = {
		Name = "Event Character 1",
		Rarity = 5,
		Element = "Unknown",
		Type = "Character",
		Category = "Event",
		Description = "",
	},

	EventCharacter2 = {
		Name = "Event Character 2",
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
--========================================================

Assets.Weapons = {

	StellarCore = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		GIF = "",
	},

	EternalCore = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		GIF = "",
	},

	Weapon1 = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		GIF = "",
	},

	Weapon2 = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		GIF = "",
	},

	EventWeapon1 = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		GIF = "",
	},

	EventWeapon2 = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		GIF = "",
	},

	TrainingSword = {
		Icon = "",
		Portrait = "",
		Banner = "",
		Background = "",
		GIF = "",
	},
}

--========================================================
-- WEAPON INFORMATION
--========================================================

Assets.WeaponInfo = {

	StellarCore = {
		Name = "Stellar Core",
		Rarity = 5,
		Category = "Promotional",
		Description = "",
	},

	EternalCore = {
		Name = "Eternal Core",
		Rarity = 5,
		Category = "Permanent",
		Description = "",
	},

	Weapon1 = {
		Name = "Weapon 1",
		Rarity = 4,
		Category = "Common",
		Description = "",
	},

	Weapon2 = {
		Name = "Weapon 2",
		Rarity = 4,
		Category = "Common",
		Description = "",
	},

	EventWeapon1 = {
		Name = "Event Weapon 1",
		Rarity = 5,
		Category = "Event",
		Description = "",
	},

	EventWeapon2 = {
		Name = "Event Weapon 2",
		Rarity = 4,
		Category = "Event",
		Description = "",
	},

	TrainingSword = {
		Name = "Training Sword",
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

	Summon = "",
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
-- Supports server-provided featured overrides.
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
-- NOW SUPPORTS DYNAMIC FEATURED OVERRIDE
--
-- Example:
-- Assets.GetBannerArt("Stellar", "Banner", "Kafka")
-- Assets.GetBannerArt("Eternal", "Background", "Seele")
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
-- GET FEATURED ITEM NAME
-- NOW SUPPORTS DYNAMIC FEATURED OVERRIDE
--========================================================

function Assets.GetFeaturedItem(bannerKey, featuredOverride)

	return Assets.ResolveFeaturedItem(
		bannerKey,
		featuredOverride
	)
end

--========================================================
-- GET FEATURED ITEM INFORMATION
-- NOW SUPPORTS DYNAMIC FEATURED OVERRIDE
--========================================================

function Assets.GetFeaturedInfo(bannerKey, featuredOverride)

	local banner = Assets.BannerDefinitions[bannerKey]

	if not banner then
		return nil
	end

	local featured = Assets.ResolveFeaturedItem(
		bannerKey,
		featuredOverride
	)

	if not featured then
		return nil
	end

	if banner.Type == "Character" then

		return Assets.GetCharacterInfo(featured)
	end

	if banner.Type == "Weapon" then

		return Assets.GetWeaponInfo(featured)
	end

	return nil
end

--========================================================
-- IMAGE SETUP QUICK GUIDE
--========================================================
-- To customize the featured side panel, edit ONLY these values:
--
-- 1) Assets.UI.Star
--    Image used for the featured item's rarity stars.
--
-- 2) Assets.UI.UP
--    Transparent UP badge image.
--
-- 3) Assets.FeaturedPanel:
--    Shared image behind the featured name and rarity stars.
--
-- 4) Assets.ElementPanels:
--    Element images selected automatically by CharacterInfo.Element.
--
-- 5) Assets.Characters[CharacterName]:
--    Banner / Background / Summon / Portrait / Icon images.
--
-- 6) Assets.Weapons[WeaponName]:
--    Icon / Portrait / Banner / Background images.
--
-- All image values can be numeric IDs or rbxassetid:// strings.
--========================================================

return Assets
