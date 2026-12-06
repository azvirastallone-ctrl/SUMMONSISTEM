
--========================================================
-- STELLAR ODYSSEY - SUMMON CONFIG
-- ReplicatedStorage > StellarOdyssey > SummonConfig
--
-- 8 BANNERS
-- SHARED ASSET CATALOG
-- EXACTLY 3 FOUR-STAR REWARDS PER BANNER
-- CLIENT PREVIEW AND SERVER REWARDS USE THE SAME POOL
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Folder = ReplicatedStorage:WaitForChild("StellarOdyssey")
local Assets = require(Folder:WaitForChild("AssetCatalog"))

local Config = {}

Config.AssetCatalog = Assets
Config.Currency = "Azuras"

--========================================================
-- COSTS
--========================================================

Config.Costs = {
	Single = 160,
	Ten = 1600,
}

-- Ticket consumption is one ticket per summon.
Config.TicketCosts = {
	Single = 1,
	Ten = 10,
}

--========================================================
-- RATES
--========================================================

Config.Rates = {
	FiveStar = 0.008,
	FourStar = 0.06,
	ThreeStar = 0.932,
}

Config.WeaponRates = {
	FiveStar = 0.008,
	FourStar = 0.06,
	ThreeStar = 0.932,
}

--========================================================
-- PITY
--========================================================

Config.PityLimit = 80
Config.SoftPityStart = 65
Config.SoftPityIncrease = 0.06
Config.FourStarLimit = 10

--========================================================
-- ROTATIONS
--========================================================

Config.Rotations = {
	Stellar = 43200,
	Stellar2 = 43200,
	Eternal = 5400,

	Armament = 43200,
	Armament2 = 43200,
	EternalArmament = 5400,

	Event = 43200,
	EventArmament = 43200,
}

Config.Categories = Assets.BannerCategories

--========================================================
-- POOL UTILITIES
--========================================================

local function CopyPool(pool)
	local result = {}

	if type(pool) == "table" then
		for _, item in ipairs(pool) do
			table.insert(result, item)
		end
	end

	return result
end

local function GetCharacterPool(poolName)
	if Assets.GetCharacterPool then
		return CopyPool(Assets.GetCharacterPool(poolName))
	end

	return CopyPool(
		Assets.CharacterPools
			and Assets.CharacterPools[poolName]
	)
end

local function GetWeaponPool(poolName)
	if Assets.GetWeaponPool then
		return CopyPool(Assets.GetWeaponPool(poolName))
	end

	return CopyPool(
		Assets.WeaponPools
			and Assets.WeaponPools[poolName]
	)
end

--========================================================
-- FOUR-STAR SELECTION
--
-- Every banner receives three random unique entries
-- from its complete corresponding 4-star library.
-- The server shares its selected list with the client preview.
--========================================================

local FOUR_STAR_REWARD_COUNT = 3

local function GetRandomFourStars(pool)
	local candidates = {}
	local seen = {}

	if type(pool) ~= "table" then
		return candidates
	end

	for _, item in ipairs(pool) do
		if type(item) == "string" and item ~= "" and not seen[item] then
			seen[item] = true
			table.insert(candidates, item)
		end
	end

	for i = #candidates, 2, -1 do
		local j = math.random(1, i)
		candidates[i], candidates[j] = candidates[j], candidates[i]
	end

	local result = {}
	for i = 1, math.min(FOUR_STAR_REWARD_COUNT, #candidates) do
		result[i] = candidates[i]
	end

	return result
end

--========================================================
-- AUTOMATIC THREE STAR WEAPON DETECTION
--
-- Only uses weapons registered in:
-- Assets.Weapons
-- Assets.WeaponInfo
--
-- No placeholder names.
-- No AssetCatalog modification.
--========================================================

local function GetThreeStarWeapons()
	local result = {}

	for weaponName, info in pairs(Assets.WeaponInfo or {}) do
		if type(info) == "table"
			and tonumber(info.Rarity) == 3
			and type(Assets.Weapons) == "table"
			and type(Assets.Weapons[weaponName]) == "table" then

			table.insert(result, weaponName)
		end
	end

	table.sort(result)

	return result
end

Config.ThreeStarWeapons = GetThreeStarWeapons()

--========================================================
-- GLOBAL FOUR STAR LIBRARIES FROM ASSET CATALOG
--
-- Character banners use registered 4-star characters.
-- Weapon banners use registered 4-star weapons.
-- Entries must exist in both Info and Art libraries.
--========================================================

local function GetAllFourStarCharacters()
	local result = {}

	for characterName, info in pairs(Assets.CharacterInfo or {}) do
		local art = Assets.Characters
			and Assets.Characters[characterName]

		if type(info) == "table"
			and tonumber(info.Rarity) == 4
			and type(info.Name) == "string"
			and info.Name ~= ""
			and type(art) == "table" then

			table.insert(result, characterName)
		end
	end

	table.sort(result)

	return result
end

local function GetAllFourStarWeapons()
	local result = {}

	for weaponName, info in pairs(Assets.WeaponInfo or {}) do
		local art = Assets.Weapons
			and Assets.Weapons[weaponName]

		if type(info) == "table"
			and tonumber(info.Rarity) == 4
			and type(info.Name) == "string"
			and info.Name ~= ""
			and type(art) == "table" then

			table.insert(result, weaponName)
		end
	end

	table.sort(result)

	return result
end

Config.AllFourStarCharacters = GetAllFourStarCharacters()
Config.AllFourStarWeapons = GetAllFourStarWeapons()

Config.ThreeStarFallbackToFourStar = true

--========================================================
-- CHARACTER AND WEAPON BANNERS
--========================================================

Config.Banners = {

	-- CHARACTER BANNERS

	Eternal = {
		TicketType = "Golden",
		DisplayName = "Eternal Odyssey",
		Type = "Character",
		Category = "Permanent",
		RotationSeconds = Config.Rotations.Eternal,

		FeaturedRotation = GetCharacterPool("CommonFiveStar"),

		FiveStarPool = "CommonFiveStar",
		FourStarPool = Config.AllFourStarCharacters,

		GuaranteeMode = "Direct",
		PityKey = "Eternal",
	},

	Stellar = {
		TicketType = "Golden",
		DisplayName = "Stellar Odyssey",
		Type = "Character",
		Category = "Promotional",
		RotationSeconds = Config.Rotations.Stellar,

		FeaturedRotation = GetCharacterPool("CommonFiveStar"),

		FiveStarPool = "CommonFiveStar",
		StandardFiveStarPool = "CommonFiveStar",
		FourStarPool = Config.AllFourStarCharacters,

		GuaranteeMode = "FiftyFifty",
		LinkedWeaponBanner = "Armament",
		PityKey = "Stellar",
	},

	Stellar2 = {
		TicketType = "Golden",
		DisplayName = "Stellar Odyssey II",
		Type = "Character",
		Category = "Promotional",
		RotationSeconds = Config.Rotations.Stellar2,

		FeaturedRotation = GetCharacterPool("CommonFiveStar"),

		FiveStarPool = "CommonFiveStar",
		StandardFiveStarPool = "CommonFiveStar",
		FourStarPool = Config.AllFourStarCharacters,

		GuaranteeMode = "FiftyFifty",
		LinkedWeaponBanner = "Armament2",
		PityKey = "Stellar",
	},

	Event = {
		TicketType = "Blue",
		DisplayName = "Event Odyssey",
		Type = "Character",
		Category = "Event",
		RotationSeconds = Config.Rotations.Event,

		FeaturedRotation = GetCharacterPool("EventFiveStar"),

		FiveStarPool = "EventFiveStar",
		StandardFiveStarPool = "CommonFiveStar",
		FourStarPool = Config.AllFourStarCharacters,

		GuaranteeMode = "FiftyFifty",
		LinkedWeaponBanner = "EventArmament",
		PityKey = "Event",
	},

	-- WEAPON BANNERS

	EternalArmament = {
		TicketType = "Golden",
		DisplayName = "Eternal Armament",
		Type = "Weapon",
		Category = "Permanent",
		RotationSeconds = Config.Rotations.EternalArmament,

		FeaturedRotation = GetWeaponPool("CommonFiveStar"),

		FiveStarPool = "CommonFiveStar",
		FourStarPool = Config.AllFourStarWeapons,

		GuaranteeMode = "Direct",
		PityKey = "EternalArmament",
	},

	Armament = {
		TicketType = "Golden",
		DisplayName = "Stellar Armament",
		Type = "Weapon",
		Category = "Promotional",
		RotationSeconds = Config.Rotations.Armament,

		FeaturedRotation = GetWeaponPool("PromotionalFiveStar"),

		FiveStarPool = "PromotionalFiveStar",
		StandardFiveStarPool = "CommonFiveStar",
		FourStarPool = Config.AllFourStarWeapons,

		GuaranteeMode = "FiftyFifty",
		LinkedCharacterBanner = "Stellar",
		PityKey = "Armament",
	},

	Armament2 = {
		TicketType = "Golden",
		DisplayName = "Stellar Armament II",
		Type = "Weapon",
		Category = "Promotional",
		RotationSeconds = Config.Rotations.Armament2,

		FeaturedRotation = GetWeaponPool("PromotionalFiveStar"),

		FiveStarPool = "PromotionalFiveStar",
		StandardFiveStarPool = "CommonFiveStar",
		FourStarPool = Config.AllFourStarWeapons,

		GuaranteeMode = "FiftyFifty",
		LinkedCharacterBanner = "Stellar2",
		PityKey = "Armament",
	},

	EventArmament = {
		TicketType = "Blue",
		DisplayName = "Event Armament",
		Type = "Weapon",
		Category = "Event",
		RotationSeconds = Config.Rotations.EventArmament,

		FeaturedRotation = GetWeaponPool("EventFiveStar"),

		FiveStarPool = "EventFiveStar",
		StandardFiveStarPool = "CommonFiveStar",
		FourStarPool = Config.AllFourStarWeapons,

		GuaranteeMode = "Direct",
		LinkedCharacterBanner = "Event",
		PityKey = "EventArmament",
	},
}

--========================================================
-- REWARD POOLS
--========================================================

Config.RewardPools = {}

for bannerKey, banner in pairs(Config.Banners) do
	local isWeapon = banner.Type == "Weapon"

	local fiveStarPool
	local fourStarPool
	local standardPool

	if isWeapon then
		fiveStarPool = GetWeaponPool(banner.FiveStarPool)

		fourStarPool = type(banner.FourStarPool) == "table"
			and CopyPool(banner.FourStarPool)
			or GetWeaponPool(banner.FourStarPool)

		if banner.StandardFiveStarPool then
			standardPool = GetWeaponPool(
				banner.StandardFiveStarPool
			)
		end
	else
		fiveStarPool = GetCharacterPool(banner.FiveStarPool)

		fourStarPool = type(banner.FourStarPool) == "table"
			and CopyPool(banner.FourStarPool)
			or GetCharacterPool(banner.FourStarPool)

		if banner.StandardFiveStarPool then
			standardPool = GetCharacterPool(
				banner.StandardFiveStarPool
			)
		end
	end

	-- IMPORTANT:
	-- The preview and the server reward system both read
	-- this exact same three-item list.
	fourStarPool = GetRandomFourStars(fourStarPool)

	Config.RewardPools[bannerKey] = {
		FiveStar = fiveStarPool,
		StandardFiveStar = standardPool or {},
		FourStar = fourStarPool,

		ThreeStar = CopyPool(Config.ThreeStarWeapons),
	}
end

return Config
