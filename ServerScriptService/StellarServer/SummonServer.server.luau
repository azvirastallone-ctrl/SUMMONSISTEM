
--========================================================
-- STELLAR ODYSSEY - SUMMON SERVER
-- ServerScriptService > StellarServer > SummonServer
--
-- 8 BANNERS
-- GLOBAL PERSISTENT CHARACTER ROTATIONS
-- STELLAR I + II: NO SIMULTANEOUS DUPLICATES
-- STELLAR I + II: NO CONSECUTIVE REPEATS
-- ETERNAL: INDEPENDENT RANDOM ROTATION
-- SHARED CHARACTER PROMOTIONAL PITY: STELLAR I + II
-- SHARED CHARACTER PROMOTIONAL HISTORY: STELLAR I + II
-- SHARED PROMOTIONAL WEAPON PITY: ARMAMENT I + II
-- INDEPENDENT WEAPON BANNER HISTORY
-- 50/50 SYSTEM
-- HARD PITY / SOFT PITY
-- FOUR STAR GUARANTEE
-- AUTOMATIC THREE STAR WEAPON DETECTION
-- THREE STAR -> FOUR STAR FALLBACK
-- INVENTORY / OWNERSHIP / HISTORY
-- HISTORY PITY TRACKING
-- SAFE ROLLBACK
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local StellarFolder = ReplicatedStorage:WaitForChild("StellarOdyssey")
local Config = require(StellarFolder:WaitForChild("SummonConfig"))
local Assets = Config.AssetCatalog

local ServerFolder = script.Parent
local PlayerData = require(ServerFolder:WaitForChild("PlayerData"))

--========================================================
-- REMOTES
--========================================================

local function GetRemote(name, className)
	local remote = StellarFolder:FindFirstChild(name)

	if remote and remote.ClassName ~= className then
		remote:Destroy()
		remote = nil
	end

	if not remote then
		remote = Instance.new(className)
		remote.Name = name
		remote.Parent = StellarFolder
	end

	return remote
end

local SummonRequest = GetRemote("SummonRequest", "RemoteFunction")
local GetSummonData = GetRemote("GetSummonData", "RemoteFunction")
local OpenSummon = GetRemote("OpenSummon", "RemoteEvent")

--========================================================
-- SETTINGS
--========================================================

local HISTORY_LIMIT = 100
local HISTORY_RETENTION = 180 * 24 * 60 * 60

local Busy = {}

local BannerKeys = {
	"Stellar",
	"Stellar2",
	"Eternal",
	"Event",
	"Armament",
	"Armament2",
	"EternalArmament",
	"EventArmament",
}

--========================================================
-- GLOBAL ROTATION DATASTORE
--========================================================

-- This DataStore is separate from PlayerData.
-- All game servers read and update the same rotation state.

local GlobalRotationStore = DataStoreService:GetDataStore(
	"StellarOdyssey_GlobalFeaturedRotations_V1"
)

local STELLAR_ROTATION_KEY = "CharacterPromotionalPair"
local ETERNAL_ROTATION_KEY = "PermanentCharacter"

local FeaturedRotationCache = {
	StellarSlot = nil,
	Stellar = nil,
	Stellar2 = nil,

	EternalSlot = nil,
	Eternal = nil,
}

local LocalStellarState = nil
local LocalEternalState = nil

local RotationWarningShown = false

--========================================================
-- GENERAL UTILITIES
--========================================================

local function DeepCopy(original)
	if type(original) ~= "table" then
		return original
	end

	local copy = {}

	for key, value in pairs(original) do
		copy[key] = DeepCopy(value)
	end

	return copy
end

local function RandomFrom(list)
	if type(list) ~= "table" or #list == 0 then
		return nil
	end

	return list[math.random(1, #list)]
end

local function GetData(player)
	if not PlayerData.Get then
		return nil
	end

	return PlayerData.Get(player)
end

local function GetCurrencyValue(player)
	local leaderstats = player:FindFirstChild("leaderstats")

	if not leaderstats then
		return nil
	end

	return leaderstats:FindFirstChild(Config.Currency)
end

local function UpdateCurrencyDisplay(player, data)
	local currencyValue = GetCurrencyValue(player)

	if currencyValue then
		currencyValue.Value = tonumber(data.Azuras) or 0
	end
end

local function FormatTime(seconds)
	seconds = math.max(0, math.floor(seconds))

	local days = math.floor(seconds / 86400)
	local hours = math.floor((seconds % 86400) / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	local secs = seconds % 60

	if days > 0 then
		return string.format("%dd %02dh %02dm", days, hours, minutes)
	end

	return string.format("%02dh %02dm %02ds", hours, minutes, secs)
end

--========================================================
-- LINKED BANNER PROGRESS
--========================================================

local function GetProgressKey(bannerKey)
	-- SummonConfig is the single source of truth for each banner's pity family.
	local banner = Config.Banners[bannerKey]
	if banner and type(banner.PityKey) == "string" and banner.PityKey ~= "" then
		return banner.PityKey
	end

	return bannerKey
end

local function GetHistoryKey(bannerKey)
	if bannerKey == "Stellar" or bannerKey == "Stellar2" then
		return "Stellar"
	end

	return bannerKey
end

--========================================================
-- GLOBAL ROTATION UTILITIES
--========================================================

local function GetRotationItem(list, duration)
	if type(list) ~= "table" or #list == 0 then
		return nil
	end

	duration = math.max(1, tonumber(duration) or 1)

	local rotationIndex = math.floor(os.time() / duration)
	local index = (rotationIndex % #list) + 1

	return list[index]
end

local function GetRemainingRotation(duration)
	duration = math.max(1, tonumber(duration) or 1)

	local now = os.time()
	return duration - (now % duration)
end

-- Remove duplicate entries from a character pool.
local function GetUniquePool(list)
	local result = {}
	local seen = {}

	if type(list) ~= "table" then
		return result
	end

	for _, item in ipairs(list) do
		if type(item) == "string" and not seen[item] then
			seen[item] = true
			table.insert(result, item)
		end
	end

	return result
end

-- Deterministic seed: every server generates the same result
-- for the same rotation slot and selection salt.
local function GetRotationSeed(slot, salt)
	local seed = (
		(tonumber(slot) or 1) * 7919
			+ (tonumber(salt) or 1) * 104729
	) % 2147483646

	return math.max(1, math.floor(seed))
end

local function PickRotationCharacter(pool, excluded, seed)
	local candidates = {}

	for _, character in ipairs(pool) do
		if not excluded or not excluded[character] then
			table.insert(candidates, character)
		end
	end

	if #candidates == 0 then
		return nil
	end

	local random = Random.new(seed)

	return candidates[random:NextInteger(1, #candidates)]
end

--========================================================
-- STELLAR I + STELLAR II ROTATION GENERATION
--========================================================

local function CreateInitialStellarPair(pool, slot)
	if #pool == 0 then
		return {
			Slot = slot,
			Stellar = "",
			Stellar2 = "",
		}
	end

	local first = PickRotationCharacter(
		pool,
		nil,
		GetRotationSeed(slot, 11)
	)

	local excluded = {}

	if first then
		excluded[first] = true
	end

	local second = PickRotationCharacter(
		pool,
		excluded,
		GetRotationSeed(slot, 22)
	)

	-- With only one registered character, two different
	-- simultaneous featured characters are impossible.
	if not second then
		second = first
	end

	return {
		Slot = slot,
		Stellar = first or "",
		Stellar2 = second or "",
	}
end

local function AdvanceStellarPair(state, pool, targetSlot)
	local current = state

	if type(current) ~= "table"
		or tonumber(current.Slot) == nil then

		return CreateInitialStellarPair(pool, targetSlot)
	end

	local currentSlot = tonumber(current.Slot)

	-- Do not move the global rotation backwards.
	if currentSlot >= targetSlot then
		return current
	end

	-- Process every missed rotation in order.
	-- This preserves the no-consecutive-repeat rule even
	-- if all game servers were offline for several rotations.

	for slot = currentSlot + 1, targetSlot do
		local previousStellar = current.Stellar
		local previousStellar2 = current.Stellar2

		local excludedFirst = {}

		if previousStellar ~= nil and previousStellar ~= "" then
			excludedFirst[previousStellar] = true
		end

		local nextStellar = PickRotationCharacter(
			pool,
			excludedFirst,
			GetRotationSeed(slot, 11)
		)

		if not nextStellar then
			nextStellar = RandomFrom(pool)
		end

		local excludedSecond = {}

		if previousStellar2 ~= nil and previousStellar2 ~= "" then
			excludedSecond[previousStellar2] = true
		end

		if nextStellar then
			excludedSecond[nextStellar] = true
		end

		local nextStellar2 = PickRotationCharacter(
			pool,
			excludedSecond,
			GetRotationSeed(slot, 22)
		)

		if not nextStellar2 then
			nextStellar2 = RandomFrom(pool)
		end

		-- If the catalog has at least two characters,
		-- the two active Stellar banners will be different.
		-- If it has only one, this restriction is impossible.
		current = {
			Slot = slot,
			Stellar = nextStellar or "",
			Stellar2 = nextStellar2 or "",
		}
	end

	return current
end

--========================================================
-- STELLAR GLOBAL ROTATION
--========================================================

local function GetStellarFeaturedPair(list, duration)
	local pool = GetUniquePool(list)

	if #pool == 0 then
		return nil, nil
	end

	duration = math.max(1, tonumber(duration) or 1)

	local currentSlot = math.floor(os.time() / duration)

	-- Avoid repeated DataStore requests during the same slot.
	if FeaturedRotationCache.StellarSlot == currentSlot then
		return FeaturedRotationCache.Stellar,
			FeaturedRotationCache.Stellar2
	end

	local success, result = pcall(function()
		return GlobalRotationStore:UpdateAsync(
			STELLAR_ROTATION_KEY,
			function(oldState)
				return AdvanceStellarPair(
					oldState,
					pool,
					currentSlot
				)
			end
		)
	end)

	if success
		and type(result) == "table"
		and tonumber(result.Slot) then

		FeaturedRotationCache.StellarSlot = result.Slot
		FeaturedRotationCache.Stellar = result.Stellar
		FeaturedRotationCache.Stellar2 = result.Stellar2

		LocalStellarState = DeepCopy(result)

		return result.Stellar, result.Stellar2
	end

	-- Fallback for Studio sessions where DataStore access
	-- is unavailable. This fallback is local to this server.
	if not RotationWarningShown then
		RotationWarningShown = true

		warn(
			"[Stellar Odyssey] Global rotation DataStore unavailable. "
				.. "Using temporary server-local rotation. "
				.. "Enable Studio Access to API Services for testing."
		)
	end

	LocalStellarState = AdvanceStellarPair(
		LocalStellarState,
		pool,
		currentSlot
	)

	FeaturedRotationCache.StellarSlot = currentSlot
	FeaturedRotationCache.Stellar = LocalStellarState.Stellar
	FeaturedRotationCache.Stellar2 = LocalStellarState.Stellar2

	return LocalStellarState.Stellar,
		LocalStellarState.Stellar2
end

--========================================================
-- ETERNAL INDEPENDENT RANDOM ROTATION
--========================================================

local function AdvanceEternalRotation(state, pool, targetSlot)
	if type(state) ~= "table"
		or tonumber(state.Slot) == nil then

		local item = PickRotationCharacter(
			pool,
			nil,
			GetRotationSeed(targetSlot, 33)
		)

		return {
			Slot = targetSlot,
			Item = item or "",
		}
	end

	if tonumber(state.Slot) >= targetSlot then
		return state
	end

	local current = state

	for slot = tonumber(current.Slot) + 1, targetSlot do
		local item = PickRotationCharacter(
			pool,
			nil,
			GetRotationSeed(slot, 33)
		)

		current = {
			Slot = slot,
			Item = item or "",
		}
	end

	return current
end

local function GetEternalFeatured(list, duration)
	local pool = GetUniquePool(list)

	if #pool == 0 then
		return nil
	end

	duration = math.max(1, tonumber(duration) or 1)

	local currentSlot = math.floor(os.time() / duration)

	if FeaturedRotationCache.EternalSlot == currentSlot then
		return FeaturedRotationCache.Eternal
	end

	local success, result = pcall(function()
		return GlobalRotationStore:UpdateAsync(
			ETERNAL_ROTATION_KEY,
			function(oldState)
				return AdvanceEternalRotation(
					oldState,
					pool,
					currentSlot
				)
			end
		)
	end)

	if success
		and type(result) == "table"
		and tonumber(result.Slot) then

		FeaturedRotationCache.EternalSlot = result.Slot
		FeaturedRotationCache.Eternal = result.Item

		LocalEternalState = DeepCopy(result)

		return result.Item
	end

	if not RotationWarningShown then
		RotationWarningShown = true

		warn(
			"[Stellar Odyssey] Eternal rotation DataStore unavailable. "
				.. "Using temporary server-local rotation."
		)
	end

	LocalEternalState = AdvanceEternalRotation(
		LocalEternalState,
		pool,
		currentSlot
	)

	FeaturedRotationCache.EternalSlot = currentSlot
	FeaturedRotationCache.Eternal = LocalEternalState.Item

	return LocalEternalState.Item
end

--========================================================
-- FEATURED CHARACTER / WEAPON RESOLUTION
--========================================================

local function GetFeatured(bannerKey, banner)
	if bannerKey == "Stellar" or bannerKey == "Stellar2" then
		local stellar, stellar2 = GetStellarFeaturedPair(
			banner.FeaturedRotation,
			banner.RotationSeconds
		)

		if bannerKey == "Stellar" then
			return stellar
		end

		return stellar2
	end

	if bannerKey == "Eternal" then
		return GetEternalFeatured(
			banner.FeaturedRotation,
			banner.RotationSeconds
		)
	end

	-- Other banners retain their existing global rotation.
	return GetRotationItem(
		banner.FeaturedRotation,
		banner.RotationSeconds
	)
end

--========================================================
-- HISTORY MIGRATION
--========================================================

local function MigrateStellarHistory(data)
	if data.StellarLinkedMigrationV1 then
		return
	end

	local stellarHistory = data.HistoryByBanner.Stellar or {}
	local stellar2History = data.HistoryByBanner.Stellar2 or {}

	local combined = {}

	for _, entry in ipairs(stellarHistory) do
		table.insert(combined, DeepCopy(entry))
	end

	for _, entry in ipairs(stellar2History) do
		table.insert(combined, DeepCopy(entry))
	end

	table.sort(combined, function(a, b)
		return (tonumber(a.Timestamp) or 0)
			> (tonumber(b.Timestamp) or 0)
	end)

	data.HistoryByBanner.Stellar = combined
	data.HistoryByBanner.Stellar2 = {}

	data.StellarLinkedMigrationV1 = true
end

--========================================================
-- DATA INITIALIZATION
--========================================================

local function InitializePlayerData(data)
	data.Azuras = tonumber(data.Azuras) or 0
	data.Astralitas = math.max(0, tonumber(data.Astralitas) or 0)
	data.Stardust = math.max(0, tonumber(data.Stardust) or 0)

	data.Tickets = type(data.Tickets) == "table" and data.Tickets or {}
	data.Tickets.Golden = math.max(0, tonumber(data.Tickets.Golden) or 0)
	data.Tickets.Blue = math.max(0, tonumber(data.Tickets.Blue) or 0)

	data.Characters = data.Characters or {}
	data.Weapons = data.Weapons or {}
	data.Inventory = data.Inventory or {}
	data.ResonanceWavebands = type(data.ResonanceWavebands) == "table" and data.ResonanceWavebands or {}

	data.Pity = data.Pity or {}
	data.FourPity = data.FourPity or {}
	data.Guaranteed = data.Guaranteed or {}

	data.HistoryByBanner = data.HistoryByBanner or {}

	-- Migrate old CoreArmament and legacy II identifiers without losing progress.
	data.Pity.Armament = math.max(tonumber(data.Pity.Armament) or 0, tonumber(data.Pity.CoreArmament) or 0)
	data.FourPity.Armament = math.max(tonumber(data.FourPity.Armament) or 0, tonumber(data.FourPity.CoreArmament) or 0)
	data.Guaranteed.Armament = data.Guaranteed.Armament == true or data.Guaranteed.CoreArmament == true
	data.Pity.CoreArmament = nil
	data.FourPity.CoreArmament = nil
	data.Guaranteed.CoreArmament = nil

	local legacyMappings = {
		StellarII = "Stellar2",
		ArmamentII = "Armament2",
	}

	for oldKey, newKey in pairs(legacyMappings) do
		data.Pity[newKey] = math.max(tonumber(data.Pity[newKey]) or 0, tonumber(data.Pity[oldKey]) or 0)
		data.FourPity[newKey] = math.max(tonumber(data.FourPity[newKey]) or 0, tonumber(data.FourPity[oldKey]) or 0)
		data.Guaranteed[newKey] = data.Guaranteed[newKey] == true or data.Guaranteed[oldKey] == true
		data.Pity[oldKey] = nil
		data.FourPity[oldKey] = nil
		data.Guaranteed[oldKey] = nil
	end

	MigrateStellarHistory(data)

	for _, bannerKey in ipairs(BannerKeys) do
		data.Pity[bannerKey] = tonumber(data.Pity[bannerKey]) or 0
		data.FourPity[bannerKey] = tonumber(data.FourPity[bannerKey]) or 0
		if data.Guaranteed[bannerKey] == nil then
			data.Guaranteed[bannerKey] = false
		end
		data.HistoryByBanner[bannerKey] = data.HistoryByBanner[bannerKey] or {}
	end

	-- Promotional character banners share their progress.
	local sharedStellarPity = math.max(data.Pity.Stellar, data.Pity.Stellar2)
	local sharedStellarFour = math.max(data.FourPity.Stellar, data.FourPity.Stellar2)
	local sharedStellarGuarantee = data.Guaranteed.Stellar == true or data.Guaranteed.Stellar2 == true
	data.Pity.Stellar = sharedStellarPity
	data.Pity.Stellar2 = sharedStellarPity
	data.FourPity.Stellar = sharedStellarFour
	data.FourPity.Stellar2 = sharedStellarFour
	data.Guaranteed.Stellar = sharedStellarGuarantee
	data.Guaranteed.Stellar2 = sharedStellarGuarantee

	-- Promotional weapon banners share their own separate progress.
	local sharedArmamentPity = math.max(data.Pity.Armament, data.Pity.Armament2)
	local sharedArmamentFour = math.max(data.FourPity.Armament, data.FourPity.Armament2)
	local sharedArmamentGuarantee = data.Guaranteed.Armament == true or data.Guaranteed.Armament2 == true
	data.Pity.Armament = sharedArmamentPity
	data.Pity.Armament2 = sharedArmamentPity
	data.FourPity.Armament = sharedArmamentFour
	data.FourPity.Armament2 = sharedArmamentFour
	data.Guaranteed.Armament = sharedArmamentGuarantee
	data.Guaranteed.Armament2 = sharedArmamentGuarantee
end

--========================================================
-- BANNER INFORMATION
--========================================================

local function GetBannerInfo()
	local result = {}

	for bannerKey, banner in pairs(Config.Banners) do
		local remaining = GetRemainingRotation(banner.RotationSeconds)
		local featured = GetFeatured(bannerKey, banner)

		local featuredWeapon

		if banner.LinkedWeaponBanner then
			local weaponBanner = Config.Banners[banner.LinkedWeaponBanner]

			if weaponBanner then
				featuredWeapon = GetFeatured(
					banner.LinkedWeaponBanner,
					weaponBanner
				)
			end
		end

		result[bannerKey] = {
			Key = bannerKey,
			DisplayName = banner.DisplayName,
			Type = banner.Type,
			Category = banner.Category,

			Featured = featured,
			FeaturedWeapon = featuredWeapon,

			Remaining = remaining,
			RemainingFormatted = FormatTime(remaining),

			RotationSeconds = banner.RotationSeconds,
		}
	end

	return result
end

--========================================================
-- INVENTORY / OWNERSHIP
--========================================================

local function AddOwnership(data, item, itemType)
	if not item then
		return 0
	end

	local ownership

	if itemType == "Character" then
		ownership = data.Characters
	else
		ownership = data.Weapons
	end

	local previousCount = tonumber(ownership[item]) or 0
	ownership[item] = previousCount + 1
	return previousCount
end

local function AddInventory(data, item, rarity, itemType)
	if not item then
		return
	end

	local current = data.Inventory[item]

	if type(current) == "table" then
		current.Count = (tonumber(current.Count) or 0) + 1
		current.Rarity = rarity
		current.Type = itemType
	else
		data.Inventory[item] = {
			Count = 1,
			Rarity = rarity,
			Type = itemType,
		}
	end
end

--========================================================
-- HISTORY
--========================================================

local function PruneHistory(history)
	local now = os.time()

	for index = #history, 1, -1 do
		local entry = history[index]
		local timestamp = tonumber(entry.Timestamp)

		if not timestamp
			or now - timestamp > HISTORY_RETENTION then

			table.remove(history, index)
		end
	end

	while #history > HISTORY_LIMIT do
		table.remove(history, #history)
	end
end

local function AddHistory(
	data,
	bannerKey,
	item,
	rarity,
	itemType,
	pityAtPull,
	fourPityAtPull,
	fiveStarOutcome
)
	local historyKey = GetHistoryKey(bannerKey)
	local history = data.HistoryByBanner[historyKey]

	if not history then
		history = {}
		data.HistoryByBanner[historyKey] = history
	end

	table.insert(history, 1, {
		Item = item,
		Name = item,
		Rarity = rarity,
		Type = itemType,

		Banner = bannerKey,

		Timestamp = os.time(),

		Pity = pityAtPull,
		FourPity = fourPityAtPull,

		PityCount = pityAtPull,
		FourPityCount = fourPityAtPull,
		PityAtPull = pityAtPull,
		FourPityAtPull = fourPityAtPull,

		FiveStarOutcome = fiveStarOutcome,
		FiftyFifty = fiveStarOutcome,
	})

	PruneHistory(history)
end

--========================================================
-- REWARD POOLS
--========================================================

local function GetPool(bannerKey, poolName)
	local bannerPools = Config.RewardPools[bannerKey]

	if not bannerPools then
		return {}
	end

	local pool = bannerPools[poolName]

	if type(pool) ~= "table" then
		return {}
	end

	return pool
end

local function GetStandardPoolWithoutFeatured(pool, featured)
	local result = {}

	for _, item in ipairs(pool or {}) do
		if item ~= featured then
			table.insert(result, item)
		end
	end

	return result
end

--========================================================
-- THREE STAR VALIDATION
--========================================================

local function IsValidThreeStarWeapon(weaponName)
	if type(weaponName) ~= "string" then
		return false
	end

	local info = Assets.WeaponInfo
		and Assets.WeaponInfo[weaponName]

	local art = Assets.Weapons
		and Assets.Weapons[weaponName]

	return type(info) == "table"
		and tonumber(info.Rarity) == 3
		and type(art) == "table"
end

local function GetValidThreeStarPool(bannerKey)
	local pool = GetPool(bannerKey, "ThreeStar")
	local valid = {}

	for _, weaponName in ipairs(pool) do
		if IsValidThreeStarWeapon(weaponName) then
			table.insert(valid, weaponName)
		end
	end

	return valid
end

--========================================================
-- RARITY ROLL
--========================================================

local function GetFiveStarChance(pity, rates)
	if pity >= Config.PityLimit then
		return 1
	end

	local chance = rates.FiveStar

	if pity >= Config.SoftPityStart then
		local extraPulls = pity - Config.SoftPityStart + 1

		chance = chance
			+ (extraPulls * Config.SoftPityIncrease)
	end

	return math.clamp(chance, 0, 1)
end

local function RollRarity(data, bannerKey, banner)
	local progressKey = GetProgressKey(bannerKey)

	local pity = data.Pity[progressKey] or 0
	local fourPity = data.FourPity[progressKey] or 0

	local rates = banner.Type == "Weapon"
		and Config.WeaponRates
		or Config.Rates

	if pity + 1 >= Config.PityLimit then
		return 5
	end

	local fiveChance = GetFiveStarChance(pity, rates)

	if math.random() <= fiveChance then
		return 5
	end

	if fourPity + 1 >= Config.FourStarLimit then
		return 4
	end

	if math.random() <= rates.FourStar then
		return 4
	end

	return 3
end

--========================================================
-- FEATURED / 50-50
--========================================================

local function GetFiveStarReward(data, bannerKey, banner)
	local progressKey = GetProgressKey(bannerKey)

	local featured = GetFeatured(bannerKey, banner)

	local fivePool = GetPool(bannerKey, "FiveStar")
	local standardPool = GetPool(bannerKey, "StandardFiveStar")

	if banner.GuaranteeMode == "Direct" then
		return featured or RandomFrom(fivePool), "DIRECT"
	end

	if not featured then
		return RandomFrom(fivePool), "DIRECT"
	end

	if data.Guaranteed[progressKey] then
		data.Guaranteed[progressKey] = false

		return featured, "GUARANTEED"
	end

	local fallbackPool = GetStandardPoolWithoutFeatured(
		standardPool,
		featured
	)

	if #fallbackPool == 0 then
		return featured, "DIRECT"
	end

	if math.random() <= 0.5 then
		return featured, "WON"
	end

	data.Guaranteed[progressKey] = true

	return RandomFrom(fallbackPool), "LOST"
end

--========================================================
-- REWARD SELECTION
--========================================================

local function RollReward(data, bannerKey)
	local banner = Config.Banners[bannerKey]

	if not banner then
		return nil, "InvalidBanner"
	end

	local progressKey = GetProgressKey(bannerKey)

	local pityAtPull = (data.Pity[progressKey] or 0) + 1
	local fourPityAtPull = (data.FourPity[progressKey] or 0) + 1

	local rarity = RollRarity(data, bannerKey, banner)
	local itemType = banner.Type
	local item
	local fiveStarOutcome = nil

	if rarity == 5 then
		item, fiveStarOutcome = GetFiveStarReward(
			data,
			bannerKey,
			banner
		)

	elseif rarity == 4 then
		item = RandomFrom(GetPool(bannerKey, "FourStar"))

	else
		local threeStarPool = GetValidThreeStarPool(bannerKey)

		if #threeStarPool > 0 then
			item = RandomFrom(threeStarPool)
			itemType = "Weapon"

		elseif Config.ThreeStarFallbackToFourStar then
			rarity = 4
			item = RandomFrom(GetPool(bannerKey, "FourStar"))

		else
			return nil, "NoThreeStarWeaponsRegistered"
		end
	end

	if not item then
		return nil, "EmptyRewardPool_" .. tostring(rarity)
	end

	if rarity == 5 then
		data.Pity[progressKey] = 0
		data.FourPity[progressKey] = 0

	elseif rarity == 4 then
		data.Pity[progressKey] =
			(data.Pity[progressKey] or 0) + 1

		data.FourPity[progressKey] = 0

	else
		data.Pity[progressKey] =
			(data.Pity[progressKey] or 0) + 1

		data.FourPity[progressKey] =
			(data.FourPity[progressKey] or 0) + 1
	end

	if progressKey == "Stellar" then
		data.Pity.Stellar2 = data.Pity.Stellar
		data.FourPity.Stellar2 = data.FourPity.Stellar
		data.Guaranteed.Stellar2 = data.Guaranteed.Stellar
	elseif progressKey == "Armament" then
		data.Pity.Armament2 = data.Pity.Armament
		data.FourPity.Armament2 = data.FourPity.Armament
		data.Guaranteed.Armament2 = data.Guaranteed.Armament
	end

	-- Waveband duplicate conversion, reusing Stellar Exchange currencies.
	local ownership = itemType == "Character" and data.Characters or data.Weapons
	local copiesBeforePull = tonumber(ownership[item]) or 0
	local premiumEarned, stardustEarned, wavebandEarned = 0, 0, 0

	if itemType == "Character" then
		if rarity == 5 then
			if copiesBeforePull >= 7 then premiumEarned = 40
			else
				premiumEarned = 15
				if copiesBeforePull >= 1 then wavebandEarned = 1 end
			end
		elseif rarity == 4 then
			if copiesBeforePull >= 7 then premiumEarned = 8
			else
				premiumEarned = 3
				if copiesBeforePull >= 1 then wavebandEarned = 1 end
			end
		end
		if wavebandEarned > 0 then
			data.ResonanceWavebands[item] = math.max(0, tonumber(data.ResonanceWavebands[item]) or 0) + wavebandEarned
		end
	else
		if rarity == 5 then premiumEarned = 15
		elseif rarity == 4 then premiumEarned = 3
		elseif rarity == 3 then stardustEarned = 15 end
	end

	if itemType == "Character" and rarity == 5 and fiveStarOutcome == "LOST" then
		premiumEarned += 30
	end
	if premiumEarned > 0 then
		data.PremiumStardust = math.max(0, tonumber(data.PremiumStardust) or 0) + premiumEarned
	end
	if stardustEarned > 0 then
		data.Stardust = math.max(0, tonumber(data.Stardust) or 0) + stardustEarned
	end

	AddOwnership(data, item, itemType)
	AddInventory(data, item, rarity, itemType)

	AddHistory(
		data,
		bannerKey,
		item,
		rarity,
		itemType,
		pityAtPull,
		fourPityAtPull,
		fiveStarOutcome
	)

	return {
		Item = item,
		Name = item,
		Rarity = rarity,
		Type = itemType,
		Banner = bannerKey,

		Pity = pityAtPull,
		FourPity = fourPityAtPull,
		PityCount = pityAtPull,
		FourPityCount = fourPityAtPull,

		FiveStarOutcome = fiveStarOutcome,
		FiftyFifty = fiveStarOutcome,

		StardustEarned = stardustEarned,
		PremiumStardustEarned = premiumEarned,
		WavebandEarned = wavebandEarned,
		WavebandCharacter = wavebandEarned > 0 and item or nil,
	}
end

--========================================================
-- SAVE SNAPSHOT / ROLLBACK
--========================================================

local function CreateSnapshot(data)
	return {
		Azuras = data.Azuras,
		Astralitas = data.Astralitas,
		Stardust = data.Stardust,
		PremiumStardust = data.PremiumStardust,
		Tickets = DeepCopy(data.Tickets),
		Characters = DeepCopy(data.Characters),
		Weapons = DeepCopy(data.Weapons),
		Inventory = DeepCopy(data.Inventory),

		Pity = DeepCopy(data.Pity),
		FourPity = DeepCopy(data.FourPity),
		Guaranteed = DeepCopy(data.Guaranteed),

		HistoryByBanner = DeepCopy(data.HistoryByBanner),
		ResonanceWavebands = DeepCopy(data.ResonanceWavebands),

		StellarLinkedMigrationV1 = data.StellarLinkedMigrationV1,
	}
end

local function RestoreSnapshot(data, snapshot)
	data.Azuras = snapshot.Azuras
	data.Astralitas = snapshot.Astralitas
	data.Stardust = snapshot.Stardust
	data.PremiumStardust = snapshot.PremiumStardust
	data.Tickets = snapshot.Tickets

	data.Characters = snapshot.Characters
	data.Weapons = snapshot.Weapons
	data.Inventory = snapshot.Inventory

	data.Pity = snapshot.Pity
	data.FourPity = snapshot.FourPity
	data.Guaranteed = snapshot.Guaranteed

	data.HistoryByBanner = snapshot.HistoryByBanner
	data.ResonanceWavebands = snapshot.ResonanceWavebands

	data.StellarLinkedMigrationV1 =
		snapshot.StellarLinkedMigrationV1
end

--========================================================
-- CLIENT HISTORY DATA
--========================================================

local function GetClientHistory(data)
	local history = DeepCopy(data.HistoryByBanner)

	local sharedStellarHistory =
		DeepCopy(data.HistoryByBanner.Stellar or {})

	history.Stellar = DeepCopy(sharedStellarHistory)
	history.Stellar2 = DeepCopy(sharedStellarHistory)

	return history
end

--========================================================
-- CLIENT DATA
--========================================================

local function GetClientFourStarPools()
	local result = {}
	for bannerKey, pools in pairs(Config.RewardPools) do
		result[bannerKey] = DeepCopy(pools.FourStar or {})
	end
	return result
end

local function GetClientData(player)
	local data = GetData(player)

	if not data then
		return {
			Success = false,
			Error = "PlayerDataNotLoaded",
			Message = "Player data is not loaded.",
		}
	end

	InitializePlayerData(data)

	return {
		Success = true,

		Azuras = data.Azuras,
		Astralitas = data.Astralitas,
		Stardust = data.Stardust,
		PremiumStardust = data.PremiumStardust,
		Tickets = DeepCopy(data.Tickets),

		Characters = DeepCopy(data.Characters),
		Weapons = DeepCopy(data.Weapons),
		Inventory = DeepCopy(data.Inventory),

		Pity = DeepCopy(data.Pity),
		FourPity = DeepCopy(data.FourPity),
		Guaranteed = DeepCopy(data.Guaranteed),

		HistoryByBanner = GetClientHistory(data),

		FourStarPools = GetClientFourStarPools(),

		Banners = GetBannerInfo(),

		Rates = DeepCopy(Config.Rates),
		WeaponRates = DeepCopy(Config.WeaponRates),

		PityLimit = Config.PityLimit,
		SoftPityStart = Config.SoftPityStart,
		FourStarLimit = Config.FourStarLimit,

		Costs = DeepCopy(Config.Costs),
	}
end

--========================================================
-- PLAYER LOADING
--========================================================

local function LoadPlayer(player)
	local success, result = pcall(function()
		return PlayerData.Load(player)
	end)

	if not success then
		warn(
			"[Stellar Odyssey] Player data load failed:",
			player.Name,
			result
		)
		return
	end

	local data = GetData(player)

	if data then
		InitializePlayerData(data)
		UpdateCurrencyDisplay(player, data)
	end
end

Players.PlayerAdded:Connect(LoadPlayer)

--========================================================
-- GET SUMMON DATA
--========================================================

GetSummonData.OnServerInvoke = function(player)
	return GetClientData(player)
end

--========================================================
-- SUMMON REQUEST
--========================================================

SummonRequest.OnServerInvoke = function(player, bannerKey, amount, paymentType)
	if Busy[player] then
		return {
			Success = false,
			Error = "RequestInProgress",
			Message = "A summon request is already in progress.",
		}
	end

	Busy[player] = true

	local success, response = pcall(function()
		local data = GetData(player)

		if not data then
			return {
				Success = false,
				Error = "PlayerDataNotLoaded",
				Message = "Player data is not loaded.",
			}
		end

		InitializePlayerData(data)

		local banner = Config.Banners[bannerKey]

		if not banner then
			return {
				Success = false,
				Error = "InvalidBanner",
				Message = "Invalid banner.",
			}
		end

		amount = tonumber(amount)

		if amount ~= 1 and amount ~= 10 then
			return {
				Success = false,
				Error = "InvalidSummonAmount",
				Message = "Invalid summon amount.",
			}
		end

		local isEventBanner = banner.Category == "Event"
		local currencyType = isEventBanner and "Astralitas" or "Azuras"
		paymentType = paymentType == "Ticket" and "Ticket" or currencyType

		local ticketType = banner.TicketType
		if ticketType ~= "Golden" and ticketType ~= "Blue" then
			ticketType = isEventBanner and "Blue" or "Golden"
		end

		local ticketCost = amount == 10
			and Config.TicketCosts.Ten
			or Config.TicketCosts.Single
		local ticketBalance = tonumber(data.Tickets[ticketType]) or 0
		local cost = amount == 10 and Config.Costs.Ten or Config.Costs.Single
		local currencyBalance = tonumber(data[currencyType]) or 0

		if paymentType == "Ticket" then
			if ticketBalance < ticketCost then
				return {
					Success = false,
					Error = "NotEnoughTickets",
					Message = "Not enough " .. string.lower(ticketType) .. " tickets.",
					TicketType = ticketType,
					Required = ticketCost,
					Current = ticketBalance,
				}
			end
		elseif currencyBalance < cost then
			return {
				Success = false,
				Error = currencyType == "Astralitas" and "NotEnoughAstralitas" or "NotEnoughAzuras",
				Message = "Not enough " .. currencyType .. ".",
				Required = cost,
				Current = currencyBalance,
			}
		end

		local snapshot = CreateSnapshot(data)
		local rewards = {}

		local rollSuccess, rollError = pcall(function()
			if paymentType == "Ticket" then
				data.Tickets[ticketType] -= ticketCost
			else
				data[currencyType] -= cost
			end

			for index = 1, amount do
				local reward, errorMessage =
					RollReward(data, bannerKey)

				if not reward then
					error(errorMessage or "RewardRollFailed")
				end

				table.insert(rewards, reward)
			end
		end)

		if not rollSuccess then
			RestoreSnapshot(data, snapshot)
			UpdateCurrencyDisplay(player, data)

			warn(
				"[Stellar Odyssey] Summon rollback:",
				player.Name,
				bannerKey,
				rollError
			)

			return {
				Success = false,
				Error = "SummonFailed",
				Message = "The summon could not be completed.",
				Details = tostring(rollError),
			}
		end

		UpdateCurrencyDisplay(player, data)

		-- Temporary diagnostic: confirms the real server-side counters after each pull.
		print(string.format(
			"[PITY DEBUG] Player=%s Banner=%s ProgressKey=%s | Stellar=%s Stellar2=%s Eternal=%s Event=%s Armament=%s Armament2=%s EternalArmament=%s EventArmament=%s",
			player.Name,
			tostring(bannerKey),
			tostring(GetProgressKey(bannerKey)),
			tostring(data.Pity.Stellar),
			tostring(data.Pity.Stellar2),
			tostring(data.Pity.Eternal),
			tostring(data.Pity.Event),
			tostring(data.Pity.Armament),
			tostring(data.Pity.Armament2),
			tostring(data.Pity.EternalArmament),
			tostring(data.Pity.EventArmament)
		))

		local saved = false

		if PlayerData.Save then
			local saveSuccess, saveResult = pcall(function()
				return PlayerData.Save(player)
			end)

			saved = saveSuccess and saveResult ~= false

			if not saveSuccess then
				warn(
					"[Stellar Odyssey] Save failed:",
					player.Name,
					saveResult
				)
			end
		end

		local updatedData = GetClientData(player)

		return {
			Success = true,

			Banner = bannerKey,
			Amount = amount,
			PaymentType = paymentType,
			TicketType = ticketType,
			TicketCost = paymentType == "Ticket" and ticketCost or 0,
			Cost = paymentType ~= "Ticket" and cost or 0,
			CurrencyType = currencyType,

			Results = rewards,
			Rewards = rewards,

			Saved = saved,

			Data = updatedData,

			Azuras = data.Azuras,
			Astralitas = data.Astralitas,
			Stardust = data.Stardust,
			PremiumStardust = data.PremiumStardust,
			Tickets = DeepCopy(data.Tickets),
			Pity = DeepCopy(data.Pity),
			FourPity = DeepCopy(data.FourPity),
			Guaranteed = DeepCopy(data.Guaranteed),

			HistoryByBanner = GetClientHistory(data),
			Banners = GetBannerInfo(),
		}
	end)

	Busy[player] = nil

	if not success then
		warn(
			"[Stellar Odyssey] Summon request error:",
			player.Name,
			response
		)

		return {
			Success = false,
			Error = "SummonFailed",
			Message = "An unexpected summon error occurred.",
			Details = tostring(response),
		}
	end

	return response
end

--========================================================
-- OPEN SUMMON
--========================================================

OpenSummon.OnServerEvent:Connect(function(player)
	-- Reserved for future summon opening features.
end)

--========================================================
-- PLAYER REMOVING
--========================================================

Players.PlayerRemoving:Connect(function(player)
	Busy[player] = nil
end)

--========================================================
-- INITIALIZE EXISTING PLAYERS
--========================================================

for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(LoadPlayer, player)
end

-- Global featured rotations are implemented in this server file.
-- Do not load a second rotation module or write to a parallel rotation store.
--========================================================
-- INITIALIZATION LOG
--========================================================

print("========================================================")
print("[Stellar Odyssey] SUMMON SERVER INITIALIZED")
print("[Stellar Odyssey] 8 banners registered")
print("[Stellar Odyssey] Global persistent Stellar rotations enabled")
print("[Stellar Odyssey] Stellar I + II cannot share featured character")
print("[Stellar Odyssey] Stellar I + II cannot repeat consecutive characters")
print("[Stellar Odyssey] Eternal uses independent CommonFiveStar rotation")
print("[Stellar Odyssey] Stellar I + II shared character pity")
print("[Stellar Odyssey] Stellar I + II shared history")
print("[Stellar Odyssey] Promotional weapon pity remains independent")
print("[Stellar Odyssey] 50/50 system enabled")
print("[Stellar Odyssey] Soft pity and hard pity enabled")
print("[Stellar Odyssey] Automatic 3-star weapon detection enabled")
print("[Stellar Odyssey] 3-star fallback to 4-star enabled")
print("[Stellar Odyssey] History pity tracking enabled")
print("Registered 3-star weapons:", #(Config.ThreeStarWeapons or {}))
print("========================================================")
