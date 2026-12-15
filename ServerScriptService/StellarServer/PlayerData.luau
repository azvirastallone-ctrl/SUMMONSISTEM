
--========================================================
-- STELLAR ODYSSEY - PLAYER DATA
-- ServerScriptService > StellarServer > PlayerData
-- EXPANDED BANNER DATA + LEGACY MIGRATION
--========================================================

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local Store = DataStoreService:GetDataStore("StellarOdyssey_V4")

local PlayerData = {}
local Cache = {}

--========================================================
-- BANNER IDENTIFIERS
--========================================================

local BannerKeys = {
	"Eternal",
	"Stellar",
	"Stellar2",
	"Event",
	"EternalArmament",
	"Armament",
	"Armament2",
	"EventArmament",
}

--========================================================
-- DEFAULT DATA
--========================================================

local DEFAULT_DATA = {
	Azuras = 100000000000,
	TestArchiveLoadoutGranted = false,
	RosterResetV1 = false,
	TestWeaponProgressionGranted = false,
	TestWeaponExpGranted = false,
	TestForteMaterialsGranted = false,
	Oro = 0,
	Astralitas = 0,
	Stardust = 0,
	PremiumStardust = 0,
	PlayerLevel = 1,
	PlayerExperience = 0,
	PlayerExperienceToNext = 1000,

	Tickets = {
		Golden = 0,
		Blue = 0,
	},

	Characters = {},
	Weapons = {},
	Inventory = {},
	ResonanceWavebands = {},
	ResonanceNodes = {},
	ResonanceMigrationV1 = false,

	-- Character archive progression (versioned and backward-compatible).
	CharacterProgress = {},
	WeaponProgress = {},
	EquippedWeapons = {},
	EquippedTeam = {},
	UnlockedSkins = {},
	EquippedSkins = {},
	Echoes = {},
	CharacterDataVersion = 1,

	Pity = {},
	FourPity = {},
	Guaranteed = {},
	HistoryByBanner = {},

	-- Individual mission and Battle Pass progression.
	MissionState = {},
	BattlePass = {},

	Loaded = false,
}

for _, bannerKey in ipairs(BannerKeys) do
	DEFAULT_DATA.Pity[bannerKey] = 0
	DEFAULT_DATA.FourPity[bannerKey] = 0
	DEFAULT_DATA.Guaranteed[bannerKey] = false
	DEFAULT_DATA.HistoryByBanner[bannerKey] = {}
end

--========================================================
-- DEEP COPY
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

--========================================================
-- SAFE NUMBER
--========================================================

local function SafeNumber(value, fallback)
	local number = tonumber(value)

	if not number then
		return fallback or 0
	end

	return math.max(0, number)
end

--========================================================
-- HISTORY MIGRATION
--========================================================

local function MigrateHistory(data)

	if type(data.HistoryByBanner) ~= "table" then
		data.HistoryByBanner = {}
	end

	for _, bannerKey in ipairs(BannerKeys) do
		if type(data.HistoryByBanner[bannerKey]) ~= "table" then
			data.HistoryByBanner[bannerKey] = {}
		end
	end

	-- LEGACY CORE ARMAMENT

	if type(data.HistoryByBanner.CoreArmament) == "table" then
		for _, entry in ipairs(data.HistoryByBanner.CoreArmament) do
			if type(entry) == "table" then
				table.insert(
					data.HistoryByBanner.Armament,
					DeepCopy(entry)
				)
			end
		end
	end

	-- Migrate old banner history identifiers to current banner keys.
	local historyAliases = {
		StellarII = "Stellar2",
		ArmamentII = "Armament2",
	}

	for oldKey, newKey in pairs(historyAliases) do
		if type(data.HistoryByBanner[oldKey]) == "table" then
			for _, entry in ipairs(data.HistoryByBanner[oldKey]) do
				table.insert(data.HistoryByBanner[newKey], DeepCopy(entry))
			end
			data.HistoryByBanner[oldKey] = nil
		end
	end

	-- LEGACY GLOBAL HISTORY

	if type(data.History) == "table" then

		for _, entry in ipairs(data.History) do

			if type(entry) == "table" then

				local bannerKey = entry.Banner

				if bannerKey == "CoreArmament" then
					bannerKey = "Armament"
				end

				if data.HistoryByBanner[bannerKey] then

					local exists = false

					for _, savedEntry in ipairs(
						data.HistoryByBanner[bannerKey]
						) do

						if savedEntry.Name == entry.Name
							and (savedEntry.Time or savedEntry.Timestamp)
							== (entry.Time or entry.Timestamp) then

							exists = true
							break
						end

					end

					if not exists then

						local migrated = DeepCopy(entry)
						migrated.Banner = bannerKey

						table.insert(
							data.HistoryByBanner[bannerKey],
							migrated
						)

					end

				end

			end

		end

	end

	data.History = nil
	data.HistoryByBanner.CoreArmament = nil

end

--========================================================
-- LEGACY BANNER MIGRATION
--========================================================

local function MigrateLegacyData(data)

	-- Old Stellar remains Stellar.
	-- Old Armament remains Armament.

	if data.Pity.CoreArmament ~= nil then
		data.Pity.Armament = math.max(
			SafeNumber(data.Pity.Armament, 0),
			SafeNumber(data.Pity.CoreArmament, 0)
		)
	end

	if data.FourPity.CoreArmament ~= nil then
		data.FourPity.Armament = math.max(
			SafeNumber(data.FourPity.Armament, 0),
			SafeNumber(data.FourPity.CoreArmament, 0)
		)
	end

	data.Pity.CoreArmament = nil
	data.FourPity.CoreArmament = nil

	-- Migrate legacy banner identifiers to current names without losing progress.
	local legacyMappings = {
		StellarII = "Stellar2",
		ArmamentII = "Armament2",
	}

	for oldKey, newKey in pairs(legacyMappings) do
		if data.Pity[oldKey] ~= nil then
			data.Pity[newKey] = math.max(
				SafeNumber(data.Pity[newKey], 0),
				SafeNumber(data.Pity[oldKey], 0)
			)
			data.Pity[oldKey] = nil
		end

		if data.FourPity[oldKey] ~= nil then
			data.FourPity[newKey] = math.max(
				SafeNumber(data.FourPity[newKey], 0),
				SafeNumber(data.FourPity[oldKey], 0)
			)
			data.FourPity[oldKey] = nil
		end

		if data.Guaranteed[oldKey] ~= nil then
			data.Guaranteed[newKey] =
				data.Guaranteed[newKey] == true
				or data.Guaranteed[oldKey] == true
			data.Guaranteed[oldKey] = nil
		end
	end

	if data.Guaranteed.Stellar == nil then
		data.Guaranteed.Stellar = false
	end

end

--========================================================
-- MERGE DEFAULTS
--========================================================

local function MergeDefaults(data)

	if type(data) ~= "table" then
		data = {}
	end

	for key, value in pairs(DEFAULT_DATA) do
		if data[key] == nil then
			data[key] = DeepCopy(value)
		end
	end

	if type(data.Characters) ~= "table" then
		data.Characters = {}
	end

	if type(data.Weapons) ~= "table" then
		data.Weapons = {}
	end

	if type(data.Inventory) ~= "table" then
		data.Inventory = {}
	end

	-- Expand older save files without resetting existing summon inventory.
	local expandableTables = {
		"CharacterProgress",
		"WeaponProgress",
		"EquippedWeapons",
		"EquippedTeam",
		"UnlockedSkins",
		"EquippedSkins",
		"Echoes",
		"MissionState",
		"BattlePass",
		"ResonanceWavebands",
		"ResonanceNodes",
	}

	for _, key in ipairs(expandableTables) do
		if type(data[key]) ~= "table" then
			data[key] = {}
		end
	end

	-- One-time development loadout so the Characters archive can be tested
	-- immediately with Kafka, March 7th and exactly three sample weapons.
	if data.TestArchiveLoadoutGranted ~= true then
		-- This is a controlled development test profile: only these two
		-- Resonators and three weapons are seeded for the current UI pass.
		data.Characters = {Kafka = 1, March7th = 1}
		data.Weapons = {
			PatienceIsAllYouNeed = 1,
			DayOneOfMyNewLife = 1,
			Loop = 1,
		}
		data.CharacterProgress = {}
		data.EquippedWeapons = {
			Kafka = "PatienceIsAllYouNeed",
			March7th = "DayOneOfMyNewLife",
		}
		data.TestArchiveLoadoutGranted = true
	end

	-- One-time weapon-system test materials and duplicates. This does not reset
	-- a player's existing inventory and is isolated from the character test grant.
	if data.TestWeaponProgressionGranted ~= true then
		data.Weapons = type(data.Weapons) == "table" and data.Weapons or {}
		for _, weaponKey in ipairs({"PatienceIsAllYouNeed", "DayOneOfMyNewLife", "Loop"}) do
			data.Weapons[weaponKey] = math.max(5, tonumber(data.Weapons[weaponKey]) or 0)
		end
		data.Inventory = type(data.Inventory) == "table" and data.Inventory or {}
		data.Inventory.Iron = math.max(100, tonumber(data.Inventory.Iron) or 0)
		data.Inventory.WeaponCore = math.max(100, tonumber(data.Inventory.WeaponCore) or 0)
		data.Inventory.WeaponExpSmall = math.max(30, tonumber(data.Inventory.WeaponExpSmall) or 0)
		data.Inventory.WeaponExpMedium = math.max(30, tonumber(data.Inventory.WeaponExpMedium) or 0)
		data.Inventory.WeaponExpLarge = math.max(30, tonumber(data.Inventory.WeaponExpLarge) or 0)
		data.Oro = math.max(1000000, tonumber(data.Oro) or 0)
		data.WeaponProgress = type(data.WeaponProgress) == "table" and data.WeaponProgress or {}
		data.TestWeaponProgressionGranted = true
	end

	-- Separate one-time grant for the weapon EXP materials UI.
	if data.TestWeaponExpGranted ~= true then
		data.Inventory = type(data.Inventory) == "table" and data.Inventory or {}
		data.Inventory.WeaponExpSmall = math.max(30, tonumber(data.Inventory.WeaponExpSmall) or 0)
		data.Inventory.WeaponExpMedium = math.max(30, tonumber(data.Inventory.WeaponExpMedium) or 0)
		data.Inventory.WeaponExpLarge = math.max(30, tonumber(data.Inventory.WeaponExpLarge) or 0)
		data.TestWeaponExpGranted = true
	end

	-- One-time development grant for testing the independent Forte tree.
	-- This is a temporary test supply, not the final gameplay drop/reward source.
	if data.TestForteMaterialsGranted ~= true then
		data.Inventory = type(data.Inventory) == "table" and data.Inventory or {}
		data.Inventory.ForteMaterial_Lightning = math.max(600, tonumber(data.Inventory.ForteMaterial_Lightning) or 0)
		data.Inventory.ForteMaterial_Ice = math.max(600, tonumber(data.Inventory.ForteMaterial_Ice) or 0)
		data.TestForteMaterialsGranted = true
	end

	-- Preserve old saves whose copies previously unlocked nodes automatically.
	if data.ResonanceMigrationV1 ~= true then
		data.ResonanceWavebands = type(data.ResonanceWavebands) == "table" and data.ResonanceWavebands or {}
		data.ResonanceNodes = type(data.ResonanceNodes) == "table" and data.ResonanceNodes or {}
		for characterKey, copies in pairs(data.Characters) do
			if type(characterKey) == "string" and (tonumber(copies) or 0) > 0 then
				if type(data.ResonanceNodes[characterKey]) ~= "table" then
					local states = {}
					local oldUnlocked = math.clamp(math.floor(tonumber(copies) or 1) - 1, 0, 6)
					for node = 1, oldUnlocked do states[tostring(node)] = true end
					data.ResonanceNodes[characterKey] = states
				end
				data.ResonanceWavebands[characterKey] = math.max(0, math.floor(tonumber(data.ResonanceWavebands[characterKey]) or 0))
			end
		end
		data.ResonanceMigrationV1 = true
	end

	--========================================================
	-- GLOBAL DEVELOPMENT ROSTER RESET (V1)
	--
	-- Every existing profile is migrated once on its next login.
	-- Currencies, materials, pity, guarantees and summon history
	-- are intentionally preserved.
	--========================================================
	if data.RosterResetV1 ~= true then
		data.Characters = {
			Kafka = 1,
			March7th = 1,
		}

		-- Keep the same three test weapons for every profile.
		-- Five copies preserve the current refinement test setup.
		data.Weapons = {
			PatienceIsAllYouNeed = 5,
			DayOneOfMyNewLife = 5,
			Loop = 5,
		}

		local allowedCharacters = {
			Kafka = true,
			March7th = true,
		}
		local allowedWeapons = {
			PatienceIsAllYouNeed = true,
			DayOneOfMyNewLife = true,
			Loop = true,
		}

		local function KeepAllowedKeys(source, allowed)
			local result = {}
			if type(source) == "table" then
				for key, value in pairs(source) do
					if allowed[key] then
						result[key] = value
					end
				end
			end
			return result
		end

		data.CharacterProgress = KeepAllowedKeys(data.CharacterProgress, allowedCharacters)
		data.WeaponProgress = KeepAllowedKeys(data.WeaponProgress, allowedWeapons)
		data.ResonanceWavebands = KeepAllowedKeys(data.ResonanceWavebands, allowedCharacters)
		data.ResonanceNodes = KeepAllowedKeys(data.ResonanceNodes, allowedCharacters)
		data.UnlockedSkins = KeepAllowedKeys(data.UnlockedSkins, allowedCharacters)
		data.EquippedSkins = KeepAllowedKeys(data.EquippedSkins, allowedCharacters)
		data.Echoes = KeepAllowedKeys(data.Echoes, allowedCharacters)

		local equippedWeapons = {}
		for characterKey, weaponKey in pairs(type(data.EquippedWeapons) == "table" and data.EquippedWeapons or {}) do
			if allowedCharacters[characterKey] and allowedWeapons[weaponKey] then
				equippedWeapons[characterKey] = weaponKey
			end
		end
		equippedWeapons.Kafka = equippedWeapons.Kafka or "PatienceIsAllYouNeed"
		equippedWeapons.March7th = equippedWeapons.March7th or "DayOneOfMyNewLife"
		data.EquippedWeapons = equippedWeapons

		-- Inventory also stores summon records for characters and weapons.
		-- Remove those records while leaving all material/resource stacks intact.
		if type(data.Inventory) == "table" then
			for itemKey, itemData in pairs(data.Inventory) do
				if type(itemData) == "table"
					and (itemData.Type == "Character" or itemData.Type == "Weapon") then
					data.Inventory[itemKey] = nil
				end
			end
		end

		data.TestArchiveLoadoutGranted = true
		data.RosterResetV1 = true
	end

	-- Create progression records for characters already owned by the player.
	-- Stats are intentionally data-driven and are not fabricated here.
	for characterKey, copies in pairs(data.Characters) do
		if type(characterKey) == "string"
			and (tonumber(copies) or 0) > 0
			and type(data.CharacterProgress[characterKey]) ~= "table" then

			data.CharacterProgress[characterKey] = {
				Level = 1,
				Experience = 0,
				Ascension = 0,
				Skills = {
					BasicAttack = 1,
					ResonanceSkill = 1,
					ResonanceLiberation = 1,
					IntroSkill = 1,
					Passive = 1,
				},
				LastUpdated = os.time(),
			}
		end
	end

	data.CharacterDataVersion = math.max(
		1,
		math.floor(tonumber(data.CharacterDataVersion) or 1)
	)

	if type(data.Tickets) ~= "table" then
		data.Tickets = {}
	end

	data.Tickets.Golden = SafeNumber(data.Tickets.Golden, 0)
	data.Tickets.Blue = SafeNumber(data.Tickets.Blue, 0)
	data.Stardust = SafeNumber(data.Stardust, 0)
	data.PremiumStardust = SafeNumber(data.PremiumStardust, 0)

	if type(data.Pity) ~= "table" then
		data.Pity = {}
	end

	if type(data.FourPity) ~= "table" then
		data.FourPity = {}
	end

	if type(data.Guaranteed) ~= "table" then
		data.Guaranteed = {}
	end

	MigrateLegacyData(data)

	-- Ensure all current banner keys exist; linked promotional
	-- progress is consolidated by SummonServer after loading.

	for _, bannerKey in ipairs(BannerKeys) do

		data.Pity[bannerKey] =
			SafeNumber(data.Pity[bannerKey], 0)

		data.FourPity[bannerKey] =
			SafeNumber(data.FourPity[bannerKey], 0)

		if data.Guaranteed[bannerKey] == nil then
			data.Guaranteed[bannerKey] = false
		else
			data.Guaranteed[bannerKey] =
				data.Guaranteed[bannerKey] == true
		end

	end

	MigrateHistory(data)

	data.Azuras = SafeNumber(data.Azuras, 0)
	data.Oro = SafeNumber(data.Oro, 0)
	data.Astralitas = SafeNumber(data.Astralitas, 0)
	data.PlayerLevel = math.max(1, math.floor(SafeNumber(data.PlayerLevel, 1)))
	data.PlayerExperience = math.max(0, SafeNumber(data.PlayerExperience, 0))
	data.PlayerExperienceToNext = math.max(1, SafeNumber(data.PlayerExperienceToNext, 1000))

	return data

end

--========================================================
-- LEADERSTATS
--========================================================

local function UpdateLeaderstats(player, data)

	local leaderstats = player:FindFirstChild("leaderstats")

	if not leaderstats then
		leaderstats = Instance.new("Folder")
		leaderstats.Name = "leaderstats"
		leaderstats.Parent = player
	end

	local azuras = leaderstats:FindFirstChild("Azuras")

	if not azuras then
		azuras = Instance.new("NumberValue")
		azuras.Name = "Azuras"
		azuras.Parent = leaderstats
	end

	azuras.Value = data.Azuras or 0

end

--========================================================
-- LOAD
--========================================================

function PlayerData.Load(player)

	if Cache[player.UserId] then
		return true
	end

	local key = "Player_" .. player.UserId

	local success, data = pcall(function()
		return Store:GetAsync(key)
	end)

	if not success then

		warn(
			"[Stellar Odyssey] Failed to load data for "
				.. player.Name
		)

		return false

	end

	if data == nil then
		data = DeepCopy(DEFAULT_DATA)
	end

	local requiresRosterReset = data.RosterResetV1 ~= true
	data = MergeDefaults(data)
	data.Loaded = true

	Cache[player.UserId] = data

	UpdateLeaderstats(player, data)

	-- Persist the one-time roster migration immediately for this profile.
	if requiresRosterReset then
		local saved = PlayerData.Save(player)
		if not saved then
			warn("[Stellar Odyssey] Roster reset will retry on the next save for " .. player.Name)
		end
	end

	print(
		"[Stellar Odyssey] Data loaded for "
			.. player.Name
	)

	return true

end

--========================================================
-- GET PLAYER DATA
--========================================================

function PlayerData.Get(player)
	return Cache[player.UserId]
end

--========================================================
-- GET ALL PLAYER DATA
--========================================================

function PlayerData.GetAll(player)

	local data = Cache[player.UserId]

	if not data then
		return nil
	end

	return DeepCopy(data)

end

--========================================================
-- SAVE
--========================================================

function PlayerData.Save(player)

	local data = Cache[player.UserId]

	if not data or not data.Loaded then

		warn(
			"[Stellar Odyssey] Save prevented: data not loaded for "
				.. player.Name
		)

		return false

	end

	local key = "Player_" .. player.UserId

	local saveData = DeepCopy(data)
	saveData.Loaded = nil

	local success, errorMessage = pcall(function()

		Store:UpdateAsync(key, function()
			return saveData
		end)

	end)

	if not success then

		warn(
			"[Stellar Odyssey] Save error for "
				.. player.Name
				.. ": "
				.. tostring(errorMessage)
		)

		return false

	end

	print(
		"[Stellar Odyssey] Data saved for "
			.. player.Name
	)

	return true

end

--========================================================
-- ADD AZURAS
--========================================================

function PlayerData.AddAzuras(player, amount)

	local data = Cache[player.UserId]

	if not data or not data.Loaded then
		return false
	end

	amount = tonumber(amount)

	if not amount or amount <= 0 then
		return false
	end

	data.Azuras += amount

	UpdateLeaderstats(player, data)

	PlayerData.Save(player)

	return true

end

--========================================================
-- REMOVE AZURAS
--========================================================

function PlayerData.RemoveAzuras(player, amount)

	local data = Cache[player.UserId]

	if not data or not data.Loaded then
		return false
	end

	amount = tonumber(amount)

	if not amount or amount <= 0 then
		return false
	end

	if data.Azuras < amount then
		return false
	end

	data.Azuras -= amount

	UpdateLeaderstats(player, data)

	PlayerData.Save(player)

	return true

end

--========================================================
-- ADD / REMOVE STARDUST
--========================================================

function PlayerData.AddStardust(player, amount)
	local data = Cache[player.UserId]
	if not data or not data.Loaded then return false end
	amount = math.floor(tonumber(amount) or 0)
	if amount <= 0 then return false end
	data.Stardust = math.max(0, tonumber(data.Stardust) or 0) + amount
	return PlayerData.Save(player)
end

--========================================================
-- ADD / REMOVE PREMIUM STARDUST
--========================================================

function PlayerData.AddPremiumStardust(player, amount)
	local data = Cache[player.UserId]
	if not data or not data.Loaded then return false end
	amount = math.floor(tonumber(amount) or 0)
	if amount <= 0 then return false end
	data.PremiumStardust = math.max(0, tonumber(data.PremiumStardust) or 0) + amount
	return PlayerData.Save(player)
end

function PlayerData.RemovePremiumStardust(player, amount)
	local data = Cache[player.UserId]
	if not data or not data.Loaded then return false end
	amount = math.floor(tonumber(amount) or 0)
	if amount <= 0 then return false end
	local current = math.max(0, tonumber(data.PremiumStardust) or 0)
	if current < amount then return false end
	data.PremiumStardust = current - amount
	return PlayerData.Save(player)
end

function PlayerData.RemoveStardust(player, amount)
	local data = Cache[player.UserId]
	if not data or not data.Loaded then return false end
	amount = math.floor(tonumber(amount) or 0)
	if amount <= 0 then return false end
	local current = math.max(0, tonumber(data.Stardust) or 0)
	if current < amount then return false end
	data.Stardust = current - amount
	return PlayerData.Save(player)
end

--========================================================
-- ADD / REMOVE ASTRALITAS
--========================================================

function PlayerData.AddAstralitas(player, amount)
	local data = Cache[player.UserId]
	if not data or not data.Loaded then return false end
	amount = math.floor(tonumber(amount) or 0)
	if amount <= 0 then return false end
	data.Astralitas = math.max(0, tonumber(data.Astralitas) or 0) + amount
	return PlayerData.Save(player)
end

function PlayerData.RemoveAstralitas(player, amount)
	local data = Cache[player.UserId]
	if not data or not data.Loaded then return false end
	amount = math.floor(tonumber(amount) or 0)
	if amount <= 0 then return false end
	local current = math.max(0, tonumber(data.Astralitas) or 0)
	if current < amount then return false end
	data.Astralitas = current - amount
	return PlayerData.Save(player)
end

--========================================================
-- ADD / REMOVE SUMMON TICKETS
-- ticketType: "Golden" or "Blue"
--========================================================

function PlayerData.AddTickets(player, ticketType, amount)
	local data = Cache[player.UserId]

	if not data or not data.Loaded then
		return false
	end

	if ticketType ~= "Golden" and ticketType ~= "Blue" then
		return false
	end

	amount = math.floor(tonumber(amount) or 0)
	if amount <= 0 then
		return false
	end

	data.Tickets = data.Tickets or { Golden = 0, Blue = 0 }
	data.Tickets[ticketType] = math.max(0, tonumber(data.Tickets[ticketType]) or 0) + amount

	return PlayerData.Save(player)
end

function PlayerData.RemoveTickets(player, ticketType, amount)
	local data = Cache[player.UserId]

	if not data or not data.Loaded then
		return false
	end

	if ticketType ~= "Golden" and ticketType ~= "Blue" then
		return false
	end

	amount = math.floor(tonumber(amount) or 0)
	if amount <= 0 then
		return false
	end

	data.Tickets = data.Tickets or { Golden = 0, Blue = 0 }
	local current = math.max(0, tonumber(data.Tickets[ticketType]) or 0)

	if current < amount then
		return false
	end

	data.Tickets[ticketType] = current - amount

	return PlayerData.Save(player)
end

--========================================================
-- REMOVE CACHE
--========================================================

function PlayerData.Remove(player)

	if not player then
		return
	end

	Cache[player.UserId] = nil

end

--========================================================
-- AUTOSAVE
--========================================================

task.spawn(function()

	while true do

		task.wait(120)

		for _, player in ipairs(Players:GetPlayers()) do

			local data = Cache[player.UserId]

			if data and data.Loaded then
				PlayerData.Save(player)
			end

		end

	end

end)

--========================================================
-- PLAYER LEAVING
--========================================================

Players.PlayerRemoving:Connect(function(player)

	PlayerData.Save(player)
	PlayerData.Remove(player)

end)

--========================================================
-- SERVER SHUTDOWN
--========================================================

game:BindToClose(function()

	for _, player in ipairs(Players:GetPlayers()) do
		PlayerData.Save(player)
	end

	task.wait(3)

end)

--========================================================
-- RETURN
--========================================================

return PlayerData
