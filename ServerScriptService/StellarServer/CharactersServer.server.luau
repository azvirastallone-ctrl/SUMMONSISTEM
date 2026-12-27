--========================================================
-- STELLAR ODYSSEY - CHARACTERS SERVER
-- ServerScriptService > StellarServer > CharactersServer
--
-- Server-authoritative character archive data and equipment.
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local StellarFolder = ReplicatedStorage:WaitForChild("StellarOdyssey")
local ServerFolder = script.Parent

local PlayerData = require(ServerFolder:WaitForChild("PlayerData"))
local Assets = require(StellarFolder:WaitForChild("AssetCatalog"))
local Config = require(StellarFolder:WaitForChild("CharacterSystemConfig"))

local function GetRemote(name)
	local remote = StellarFolder:FindFirstChild(name)
	if remote and not remote:IsA("RemoteFunction") then
		remote:Destroy()
		remote = nil
	end
	if not remote then
		remote = Instance.new("RemoteFunction")
		remote.Name = name
		remote.Parent = StellarFolder
	end
	return remote
end

local GetCharacterData = GetRemote("GetCharacterData")
local CharacterAction = GetRemote("CharacterAction")

local function IsValidCharacter(key)
	return type(key) == "string"
		and type(Assets.CharacterInfo) == "table"
		and type(Assets.CharacterInfo[key]) == "table"
		and Assets.CharacterInfo[key].Type ~= "Weapon"
end

local function IsValidWeapon(key)
	return type(key) == "string"
		and type(Assets.WeaponInfo) == "table"
		and type(Assets.WeaponInfo[key]) == "table"
end

local function GetOwnedCharacterData(player)
	local data = PlayerData.Get(player)
	if not data or not data.Loaded then
		return nil
	end

	data.Characters = type(data.Characters) == "table" and data.Characters or {}
	data.Weapons = type(data.Weapons) == "table" and data.Weapons or {}
	data.CharacterProgress = type(data.CharacterProgress) == "table" and data.CharacterProgress or {}
	data.EquippedWeapons = type(data.EquippedWeapons) == "table" and data.EquippedWeapons or {}
	data.EquippedTeam = type(data.EquippedTeam) == "table" and data.EquippedTeam or {}
	data.TeamPresets = type(data.TeamPresets) == "table" and data.TeamPresets or {}
	data.ActiveTeamPreset = math.clamp(math.floor(tonumber(data.ActiveTeamPreset) or 1), 1, 6)
	if type(data.TeamPresets[tostring(data.ActiveTeamPreset)]) ~= "table" then
		local legacy = {}
		for slot, characterKey in pairs(data.EquippedTeam) do legacy[tostring(slot)] = characterKey end
		data.TeamPresets[tostring(data.ActiveTeamPreset)] = legacy
	end

	-- One-time cleanup for empty presets that older builds accidentally filled
	-- with an exact copy of EquippedTeam when the player selected them.
	if data.TeamPresetCleanupV1 ~= true then
		local function sameTeam(first, second)
			for slot = 1, 6 do
				local key = tostring(slot)
				if (first[key] or first[slot]) ~= (second[key] or second[slot]) then
					return false
				end
			end
			for slot in pairs(first) do
				local numericSlot = tonumber(slot)
				if not numericSlot or numericSlot < 1 or numericSlot > 6 then
					return false
				end
			end
			return true
		end
		for preset = 1, 6 do
			local presetKey = tostring(preset)
			local savedPreset = data.TeamPresets[presetKey]
			if preset ~= data.ActiveTeamPreset and type(savedPreset) == "table"
				and next(savedPreset) ~= nil and sameTeam(savedPreset, data.EquippedTeam) then
				data.TeamPresets[presetKey] = {}
			end
		end
		data.TeamPresetCleanupV1 = true
	end
	data.UnlockedSkins = type(data.UnlockedSkins) == "table" and data.UnlockedSkins or {}
	data.EquippedSkins = type(data.EquippedSkins) == "table" and data.EquippedSkins or {}
	data.Echoes = type(data.Echoes) == "table" and data.Echoes or {}
	data.Inventory = type(data.Inventory) == "table" and data.Inventory or {}
	data.ResonanceWavebands = type(data.ResonanceWavebands) == "table" and data.ResonanceWavebands or {}
	data.ResonanceNodes = type(data.ResonanceNodes) == "table" and data.ResonanceNodes or {}

	return data
end

local function EnsureProgress(data, characterKey)
	local progress = data.CharacterProgress[characterKey]
	if type(progress) ~= "table" then
		progress = {
			Level = Config.Progression.StartingLevel,
			Experience = 0,
			Ascension = Config.Progression.StartingAscension,
			Skills = {},
		}
		for _, skillKey in ipairs(Config.Progression.SkillKeys) do
			progress.Skills[skillKey] = Config.Progression.DefaultSkillLevel
		end
		data.CharacterProgress[characterKey] = progress
	end
	progress.Skills = type(progress.Skills) == "table" and progress.Skills or {}
	progress.Subskills = type(progress.Subskills) == "table" and progress.Subskills or {}
	for _, skillKey in ipairs(Config.Progression.SkillKeys or {}) do
		progress.Subskills[skillKey] = type(progress.Subskills[skillKey]) == "table" and progress.Subskills[skillKey] or {}
	end
	local maxSkillLevel = math.clamp(math.floor(tonumber((Config.ForteProgression or {}).MaxLevel) or 16), 1, 16)
	for _, skillKey in ipairs(Config.Progression.SkillKeys) do
		progress.Skills[skillKey] = math.clamp(math.floor(tonumber(progress.Skills[skillKey]) or 1), 1, maxSkillLevel)
	end
	progress.Ascension = math.clamp(math.floor(tonumber(progress.Ascension) or 0), 0, 6)
	local maxLevel = (Config.Progression.LevelCapByAscension or {15,30,45,60,75,90,95})[progress.Ascension + 1] or 15
	progress.Level = math.clamp(math.floor(tonumber(progress.Level) or 1), 1, maxLevel)
	progress.Experience = math.max(0, tonumber(progress.Experience) or 0)
	return progress
end

local function GetLevelCap(ascension)
	return (Config.Progression.LevelCapByAscension or {15,30,45,60,75,90,95})[math.clamp(ascension, 0, 6) + 1] or 15
end

local function GetWeaponLevelCap(ascension)
	local progression = Config.WeaponProgression or {}
	return (progression.LevelCapByAscension or {15,30,45,60,75,90})[math.clamp(ascension, 0, 6) + 1] or 15
end

local function EnsureWeaponProgress(data, weaponKey)
	data.WeaponProgress = type(data.WeaponProgress) == "table" and data.WeaponProgress or {}
	local weapon = Assets.GetWeaponInfo(weaponKey)
	local progress = data.WeaponProgress[weaponKey]
	if type(progress) ~= "table" then
		progress = {
			Level = math.max(1, math.floor(tonumber(weapon.StartingLevel) or 1)),
			Ascension = 0,
			Rank = 1,
		}
		data.WeaponProgress[weaponKey] = progress
	end
	progress.Ascension = math.clamp(math.floor(tonumber(progress.Ascension) or 0), 0, 6)
	progress.Level = math.clamp(math.floor(tonumber(progress.Level) or 1), 1, GetWeaponLevelCap(progress.Ascension))
	progress.Rank = math.clamp(math.floor(tonumber(progress.Rank) or 1), 1, (Config.WeaponProgression or {}).MaxRank or 5)
	progress.Experience = math.max(0, tonumber(progress.Experience) or 0)
	return progress
end



local function GetWeaponLevelCost(currentLevel, targetLevel)
	local costs = (Config.WeaponProgression or {}).LevelCosts or {}
	local total = 0
	for level = currentLevel + 1, targetLevel do
		total += math.floor((tonumber(costs.Base) or 0) + level * (tonumber(costs.PerLevel) or 0))
	end
	return total
end

local function GetWeaponExpRequired(level)
	local progression = Config.WeaponProgression or {}
	local caps = progression.LevelCapByAscension or {15, 30, 45, 60, 75, 90}
	local absoluteMax = tonumber(caps[#caps]) or 90
	return Config.GetExperienceRequired(level, absoluteMax, progression.ExperiencePerLevel)
end

local function BuildWeaponStats(weaponKey, progress)
	local info = Assets.GetWeaponInfo(weaponKey)
	local level = progress.Level
	local baseATK = math.floor((tonumber(info.BaseATK) or 0) + math.max(0, level - 1) * (tonumber(info.ATKPerLevel) or 0))
	local secondary = (tonumber(info.SecondaryStatBase) or 0) + math.max(0, level - 1) * (tonumber(info.SecondaryStatPerLevel) or 0)
	return {
		Level = level,
		Ascension = progress.Ascension,
		Rank = progress.Rank,
		Experience = progress.Experience,
		NextExperience = GetWeaponExpRequired(level),
		MaxLevel = GetWeaponLevelCap(progress.Ascension),
		BaseATK = baseATK,
		SecondaryStatName = info.SecondaryStatName or "—",
		SecondaryStatValue = string.format("%.1f%s", secondary * 100, info.SecondaryStatSuffix or "%"),
	}
end

local function GetLevelCost(currentLevel, targetLevel)
	local costs = Config.Progression.LevelCosts or {}
	local total = 0
	for level = currentLevel + 1, targetLevel do
		total += math.floor((tonumber(costs.Base) or 0) + level * (tonumber(costs.PerLevel) or 0))
	end
	return total
end

local function GetAscensionRequirements(characterKey, nextAscension)
	local definition = (Config.Progression.AscensionCosts or {})[nextAscension]
	if type(definition) ~= "table" then return nil end
	local materials = {}
	for itemKey, amount in pairs(definition.Materials or {}) do
		materials[itemKey] = math.max(0, math.floor(tonumber(amount) or 0))
	end
	local flowerKey = (Config.Progression.CharacterFlowers or {})[characterKey] or (characterKey .. "Flower")
	local flowerCount = (Config.Progression.AscensionFlowerCount or {})[nextAscension] or 0
	if flowerKey and flowerCount > 0 then materials[flowerKey] = flowerCount end
	return {Gold = math.max(0, math.floor(tonumber(definition.Gold) or 0)), Materials = materials}
end

local function BuildCharacterStats(characterKey, progress)
	local definition = (Config.CharacterStats or {})[characterKey]
	if type(definition) ~= "table" then return nil end

	local baseStats = type(definition.Base) == "table" and definition.Base or {}
	local bonusStats = type(definition.Bonus) == "table" and definition.Bonus or {}
	local progression = Config.Progression or {}
	local rateByAscension = progression.LevelGrowthRateByAscension or {0.015, 0.019, 0.023, 0.027, 0.031, 0.035, 0.039}
	local ascensionRate = math.max(0, tonumber(progression.AscensionStatBonusRate) or 0.035)
	local limitBreakRate = math.max(0, tonumber(progression.LimitBreakStatBonusRate) or 0.10)
	local ascensionCount = math.clamp(math.floor(tonumber(progress.Ascension) or 0), 0, 6)
	local currentLevel = math.max(1, math.floor(tonumber(progress.Level) or 1))

	local function numeric(value)
		if type(value) == "number" then return value end
		if type(value) == "string" then return tonumber(value:match("[-%d%.]+")) end
		return nil
	end

	local function getCurveRatio(statKey, level)
		local points = (progression.StatGrowthCurves or {})[statKey]
		if type(points) ~= "table" or #points == 0 then return 1 end
		local firstValue = math.max(0.0001, tonumber(points[1].Value) or 1)
		if level <= (tonumber(points[1].Level) or 1) then return 1 end
		for index = 1, #points - 1 do
			local lower = points[index]
			local upper = points[index + 1]
			local lowerLevel = tonumber(lower.Level) or 1
			local upperLevel = tonumber(upper.Level) or lowerLevel
			if level <= upperLevel then
				local span = math.max(1, upperLevel - lowerLevel)
				local alpha = math.clamp((level - lowerLevel) / span, 0, 1)
				local lowerValue = tonumber(lower.Value) or firstValue
				local upperValue = tonumber(upper.Value) or lowerValue
				local interpolated = lowerValue + (upperValue - lowerValue) * alpha
				return interpolated / firstValue
			end
		end
		local last = points[#points]
		return (tonumber(last.Value) or firstValue) / firstValue
	end

	local function calculateAtLevel(level, targetAscension)
		targetAscension = math.clamp(math.floor(tonumber(targetAscension) or ascensionCount), 0, 6)
		local standardAscensions = math.min(targetAscension, 5)
		local ascensionMultiplier = standardAscensions * ascensionRate
		if targetAscension >= 6 then
			ascensionMultiplier += limitBreakRate
		end
		local levelRate = math.max(0, tonumber(rateByAscension[targetAscension + 1]) or 0.015)
		local referenceRate = math.max(0.0001, tonumber(rateByAscension[1]) or 0.015)
		local effectiveBase = {}
		for statKey, baseValue in pairs(baseStats) do
			local parsedBase = numeric(baseValue)
			if parsedBase ~= nil then
				local value = parsedBase
				if statKey == "HP" or statKey == "ATK" or statKey == "DEF" then
					local curveGrowth = math.max(0, getCurveRatio(statKey, level) - 1)
					local statScale = math.max(0, tonumber((progression.StatGrowthScale or {})[statKey]) or 1)
					local ascensionScaledGrowth = curveGrowth * (levelRate / referenceRate) * statScale
					value = parsedBase * (1 + ascensionScaledGrowth + ascensionMultiplier)
				end
				local suffix = type(baseValue) == "string" and baseValue:match("%%$") and "%" or ""
				effectiveBase[statKey] = suffix ~= "" and (string.format("%.1f", value) .. suffix) or math.floor(value + 0.5)
			else
				effectiveBase[statKey] = baseValue
			end
		end
		return effectiveBase
	end

	local maxLevel = GetLevelCap(ascensionCount)
	local nextLevel = math.min(maxLevel, currentLevel + 1)
	local nextAscension = ascensionCount < 6 and calculateAtLevel(currentLevel, ascensionCount + 1) or nil
	return {
		Base = calculateAtLevel(currentLevel, ascensionCount),
		NextLevel = calculateAtLevel(nextLevel, ascensionCount),
		NextAscension = nextAscension,
		Bonus = bonusStats,
		Level = currentLevel,
		Ascension = ascensionCount,
		LevelGrowthRate = math.max(0, tonumber(rateByAscension[ascensionCount + 1]) or 0.015),
	}
end

local function BuildClientData(player)
	local data = GetOwnedCharacterData(player)
	if not data then
		return {Success = false, Error = "DataNotLoaded"}
	end

	local characters = {}
	for key, count in pairs(data.Characters) do
		if IsValidCharacter(key) and (tonumber(count) or 0) > 0 then
			local progress = EnsureProgress(data, key)
			characters[key] = {
				Copies = math.max(1, math.floor(tonumber(count) or 1)),
				Level = progress.Level,
				Experience = progress.Experience,
				Ascension = progress.Ascension,
				Skills = progress.Skills,
				Subskills = progress.Subskills,
				EquippedWeapon = data.EquippedWeapons[key],
				EquippedSkin = data.EquippedSkins[key],
				ResonanceNodes = (function()
					local states = data.ResonanceNodes[key]
					local total = 0
					if type(states) == "table" then
						for node = 1, 6 do
							if states[tostring(node)] == true then total += 1 end
						end
					end
					return total
				end)(),
				ResonanceNodeStates = type(data.ResonanceNodes[key]) == "table" and data.ResonanceNodes[key] or {},
				Wavebands = math.max(0, math.floor(tonumber(data.ResonanceWavebands[key]) or 0)),
				MaxLevel = GetLevelCap(progress.Ascension),
				Stats = BuildCharacterStats(key, progress),
			}
		end
	end

	local weapons = {}
	local weaponProgress = {}
	for key, count in pairs(data.Weapons) do
		if IsValidWeapon(key) and (tonumber(count) or 0) > 0 then
			weapons[key] = math.floor(tonumber(count) or 0)
			local progress = EnsureWeaponProgress(data, key)
			weaponProgress[key] = BuildWeaponStats(key, progress)
		end
	end

	local unlockedSkins = {}
	for skinKey, owned in pairs(data.UnlockedSkins) do
		if owned == true and Config.Skins[skinKey] then
			unlockedSkins[skinKey] = true
		end
	end

	local echoes = {}
	for echoKey, echoData in pairs(data.Echoes) do
		if type(echoData) == "table" then
			echoes[echoKey] = echoData
		end
	end

	return {
		Success = true,
		Characters = characters,
		Weapons = weapons,
		WeaponProgress = weaponProgress,
		UnlockedSkins = unlockedSkins,
		EquippedSkins = data.EquippedSkins,
		EquippedWeapons = data.EquippedWeapons,
		EquippedTeam = data.EquippedTeam,
		TeamPresets = data.TeamPresets,
		ActiveTeamPreset = data.ActiveTeamPreset,
		PlayerProgress = {
			Level = math.max(1, math.floor(tonumber(data.PlayerLevel) or 1)),
			Experience = math.max(0, tonumber(data.PlayerExperience) or 0),
			ExperienceToNext = math.max(1, tonumber(data.PlayerExperienceToNext) or 1000),
		},
		Echoes = echoes,
		Inventory = data.Inventory,
		Currencies = {
			Azuras = data.Azuras or 0,
			Oro = data.Oro or 0,
			Astralitas = data.Astralitas or 0,
			Stardust = data.Stardust or 0,
			PremiumStardust = data.PremiumStardust or 0,
		},
	}
end

GetCharacterData.OnServerInvoke = function(player)
	return BuildClientData(player)
end

local CharacterActionBusy = {}

CharacterAction.OnServerInvoke = function(player, action, payload)
    if CharacterActionBusy[player] then
        return {Success = false, Error = "RequestInProgress"}
    end

    CharacterActionBusy[player] = true
    local ok, response = pcall(function()
    	if type(action) ~= "string" or #action > 48 or type(payload) ~= "table" then
    		return {Success = false, Error = "InvalidRequest"}
    	end
    
    	local data = GetOwnedCharacterData(player)
    	if not data then
    		return {Success = false, Error = "DataNotLoaded"}
    	end

        local function copyTable(source)
            if type(source) ~= "table" then return source end
            local copy = {}
            for key, value in pairs(source) do
                copy[key] = copyTable(value)
            end
            return copy
        end

        local equipmentSnapshot = {
            EquippedWeapons = copyTable(data.EquippedWeapons),
            EquippedSkins = copyTable(data.EquippedSkins),
            Echoes = copyTable(data.Echoes),
        }
    
    	-- Saved presets are editable drafts. EquippedTeam changes only on EquipTeam.
	if action == "SetActiveTeamPreset" then
		local preset = tonumber(payload.Preset)
		if not preset or preset ~= math.floor(preset) or preset < 1 or preset > 6 then
			return {Success = false, Error = "InvalidTeamPreset"}
		end
		local previousPreset = data.ActiveTeamPreset
		data.ActiveTeamPreset = preset
		data.TeamPresets[tostring(preset)] = type(data.TeamPresets[tostring(preset)]) == "table" and data.TeamPresets[tostring(preset)] or {}
		if not PlayerData.Save(player) then
			data.ActiveTeamPreset = previousPreset
			return {Success = false, Error = "SaveFailed"}
		end
		return {Success = true, Data = BuildClientData(player)}
	elseif action == "EquipTeam" then
		local preset = tonumber(payload.Preset) or data.ActiveTeamPreset
		if preset ~= math.floor(preset) or preset < 1 or preset > 6 then
			return {Success = false, Error = "InvalidTeamPreset"}
		end
		local draft = data.TeamPresets[tostring(preset)]
		if type(draft) ~= "table" then return {Success = false, Error = "TeamPresetEmpty"} end
		local seen = {}
		for slot = 1, 6 do
			local key = draft[tostring(slot)] or draft[slot]
			if key ~= nil then
				if not IsValidCharacter(key) or (tonumber(data.Characters[key]) or 0) < 1 then
					return {Success = false, Error = "InvalidTeamCharacter"}
				end
				if seen[key] then return {Success = false, Error = "DuplicateTeamCharacter"} end
				seen[key] = true
			end
		end
		local previousTeam = copyTable(data.EquippedTeam)
		data.EquippedTeam = copyTable(draft)
		if not PlayerData.Save(player) then
			data.EquippedTeam = previousTeam
			return {Success = false, Error = "SaveFailed"}
		end
		return {Success = true, Data = BuildClientData(player)}
	elseif action == "EquipTeamSlot" then
		local slot = tonumber(payload.Slot)
		local characterKey = payload.Character
		if not slot or slot ~= math.floor(slot) or slot < 1 or slot > 6 then
			return {Success = false, Error = "InvalidTeamSlot"}
		end
		if not IsValidCharacter(characterKey) then return {Success = false, Error = "InvalidCharacter"} end
		if (tonumber(data.Characters[characterKey]) or 0) < 1 then return {Success = false, Error = "CharacterNotOwned"} end
		local presetKey = tostring(data.ActiveTeamPreset)
		local draft = data.TeamPresets[presetKey]
		if type(draft) ~= "table" then draft = {}; data.TeamPresets[presetKey] = draft end
		for equippedSlot, equippedCharacter in pairs(draft) do
			if tonumber(equippedSlot) ~= slot and equippedCharacter == characterKey then
				return {Success = false, Error = "CharacterAlreadyEquipped"}
			end
		end
		local slotKey = tostring(slot)
		local previous = draft[slotKey]
		draft[slotKey] = characterKey
		if not PlayerData.Save(player) then
			draft[slotKey] = previous
			return {Success = false, Error = "SaveFailed"}
		end
		return {Success = true, Data = BuildClientData(player)}
	elseif action == "ClearTeamSlot" then
		local slot = tonumber(payload.Slot)
		if not slot or slot ~= math.floor(slot) or slot < 1 or slot > 6 then
			return {Success = false, Error = "InvalidTeamSlot"}
		end
		local presetKey = tostring(data.ActiveTeamPreset)
		local draft = data.TeamPresets[presetKey]
		if type(draft) ~= "table" then draft = {}; data.TeamPresets[presetKey] = draft end
		local slotKey = tostring(slot)
		local previous = draft[slotKey]
		draft[slotKey] = nil
		if not PlayerData.Save(player) then
			draft[slotKey] = previous
			return {Success = false, Error = "SaveFailed"}
		end
		return {Success = true, Data = BuildClientData(player)}
	end
    	local characterKey = payload.Character
	-- Weapon-only progression actions carry payload.Weapon, not payload.Character.
	-- Validate character ownership only for actions that actually target a character.
	local weaponOnlyAction = action == "AddWeaponExperience"
		or action == "AscendWeapon"
		or action == "RefineWeapon"
	if not weaponOnlyAction then
		if not IsValidCharacter(characterKey) then
			return {Success = false, Error = "InvalidCharacter"}
		end
		if (tonumber(data.Characters[characterKey]) or 0) < 1 then
			return {Success = false, Error = "CharacterNotOwned"}
		end
	end
    
    	if action == "ActivateResonance" then
    		local nodeIndex = tonumber(payload.Node)
    		if not nodeIndex or nodeIndex ~= math.floor(nodeIndex) or nodeIndex < 1 or nodeIndex > 6 then
    			return {Success = false, Error = "InvalidResonanceNode"}
    		end
    		local nodeKey = tostring(nodeIndex)
    		local nodeStates = data.ResonanceNodes[characterKey]
    		if type(nodeStates) ~= "table" then
    			nodeStates = {}
    			data.ResonanceNodes[characterKey] = nodeStates
    		end
    		if nodeStates[nodeKey] == true then return {Success = false, Error = "ResonanceAlreadyUnlocked"} end
    		if nodeIndex > 1 and nodeStates[tostring(nodeIndex - 1)] ~= true then
    			return {Success = false, Error = "PreviousResonanceRequired"}
    		end
    		local wavebands = math.max(0, math.floor(tonumber(data.ResonanceWavebands[characterKey]) or 0))
    		if wavebands < 1 then return {Success = false, Error = "MissingWaveband"} end
    		data.ResonanceWavebands[characterKey] = wavebands - 1
    		nodeStates[nodeKey] = true
    		if not PlayerData.Save(player) then
    			data.ResonanceWavebands[characterKey] = wavebands
    			nodeStates[nodeKey] = nil
    			return {Success = false, Error = "SaveFailed"}
    		end
    		return {Success = true, Data = BuildClientData(player)}
    
    	elseif action == "UnlockSubskill" then
    		local progress = EnsureProgress(data, characterKey)
    		local skillKey = payload.Skill
    		local subskillIndex = tonumber(payload.Subskill)
    		if type(skillKey) ~= "string" or not subskillIndex or subskillIndex ~= math.floor(subskillIndex) or subskillIndex < 1 or subskillIndex > 2 then
    			return {Success = false, Error = "InvalidSubskill"}
    		end
    		local validSkill = false
    		for _, configuredSkill in ipairs(Config.Progression.SkillKeys or {}) do
    			if configuredSkill == skillKey then validSkill = true break end
    		end
    		if not validSkill then return {Success = false, Error = "InvalidSkill"} end
    		local unlockConfig = ((Config.ForteProgression or {}).SubskillUnlocks or {})[subskillIndex]
    		if type(unlockConfig) ~= "table" then return {Success = false, Error = "SubskillNotConfigured"} end
    		local currentSkillLevel = math.floor(tonumber(progress.Skills[skillKey]) or 1)
    		local requiredLevel = math.max(1, math.floor(tonumber(unlockConfig.RequiredSkillLevel) or (subskillIndex == 1 and 5 or 10)))
    		if currentSkillLevel < requiredLevel then return {Success = false, Error = "SubskillLevelRequired"} end
    		local unlockedForSkill = progress.Subskills[skillKey]
    		local subskillKey = tostring(subskillIndex)
    		if unlockedForSkill[subskillKey] == true then return {Success = false, Error = "SubskillAlreadyUnlocked"} end
    		local characterInfo = Assets.CharacterInfo[characterKey]
    		local element = characterInfo and characterInfo.Element
    		local materialKey = ((Config.ForteProgression or {}).ElementMaterials or {})[element]
    		if type(materialKey) ~= "string" or materialKey == "" then return {Success = false, Error = "ForteMaterialNotConfigured"} end
    		local materialCost = math.max(1, math.floor(tonumber(unlockConfig.MaterialCount) or subskillIndex))
    		local ownedMaterials = math.max(0, tonumber(data.Inventory[materialKey]) or 0)
    		if ownedMaterials < materialCost then return {Success = false, Error = "MissingMaterial:" .. materialKey} end
    		data.Inventory[materialKey] = ownedMaterials - materialCost
    		unlockedForSkill[subskillKey] = true
    		if not PlayerData.Save(player) then
    			data.Inventory[materialKey] = ownedMaterials
    			unlockedForSkill[subskillKey] = nil
    			return {Success = false, Error = "SaveFailed"}
    		end
    		return {Success = true, Data = BuildClientData(player)}
    
    	elseif action == "UpgradeSkill" then
    		local progress = EnsureProgress(data, characterKey)
    		local skillKey = payload.Skill
    		local validSkill = false
    		for _, configuredSkill in ipairs(Config.Progression.SkillKeys or {}) do
    			if configuredSkill == skillKey then validSkill = true break end
    		end
    		if not validSkill then return {Success = false, Error = "InvalidSkill"} end
    
    		local forte = Config.ForteProgression or {}
    		local maxSkillLevel = math.clamp(math.floor(tonumber(forte.MaxLevel) or 16), 1, 16)
    		local currentLevel = math.clamp(math.floor(tonumber(progress.Skills[skillKey]) or 1), 1, maxSkillLevel)
    		if currentLevel >= maxSkillLevel then return {Success = false, Error = "SkillMaxLevel"} end

		local nextLevel = currentLevel + 1
		local nextRank = math.ceil(nextLevel / 2)
		local rankUnlocks = forte.RankUnlocks or {}
		if nextRank >= 2 and nextRank <= 7 then
			local requiredAscension = tonumber((rankUnlocks.AscensionByRank or {})[nextRank]) or (nextRank - 1)
			if progress.Ascension < requiredAscension then
				return {Success = false, Error = "ForteAscensionRequired:" .. tostring(requiredAscension)}
			end
		elseif nextRank == 8 then
			local requiredDuplicates = tonumber((rankUnlocks.DuplicateBySkill or {})[skillKey])
			if not requiredDuplicates then return {Success = false, Error = "ForteDuplicateRequirementMissing"} end
			local ownedCopies = math.max(1, math.floor(tonumber(data.Characters[characterKey]) or 1))
			if ownedCopies - 1 < requiredDuplicates then
				return {Success = false, Error = "ForteDuplicateRequired:" .. tostring(requiredDuplicates)}
			end
		end

    		local characterInfo = Assets.CharacterInfo[characterKey]
    		local element = characterInfo and characterInfo.Element
    		local materialKey = (forte.ElementMaterials or {})[element]
    		if type(materialKey) ~= "string" or materialKey == "" then
    			return {Success = false, Error = "ForteMaterialNotConfigured"}
    		end
    
    		local nextLevel = currentLevel + 1
    		local goldCost = math.max(0, math.floor((tonumber(forte.BaseGoldCost) or 0)
    			+ nextLevel * (tonumber(forte.GoldCostPerLevel) or 0)))
    		local materialCost = math.max(1, math.floor((tonumber(forte.BaseMaterialCost) or 1)
    			+ (nextLevel - 1) * (tonumber(forte.MaterialCostPerLevel) or 0)))
    		if (tonumber(data.Oro) or 0) < goldCost then return {Success = false, Error = "InsufficientOro"} end
    		if (tonumber(data.Inventory[materialKey]) or 0) < materialCost then
    			return {Success = false, Error = "MissingMaterial:" .. materialKey}
    		end
    
    		local oldGold = data.Oro
    		local oldMaterial = data.Inventory[materialKey]
    		progress.Skills[skillKey] = nextLevel
    		data.Oro = (tonumber(data.Oro) or 0) - goldCost
    		data.Inventory[materialKey] = (tonumber(data.Inventory[materialKey]) or 0) - materialCost
    		if not PlayerData.Save(player) then
    			progress.Skills[skillKey] = currentLevel
    			data.Oro = oldGold
    			data.Inventory[materialKey] = oldMaterial
    			return {Success = false, Error = "SaveFailed"}
    		end
    		return {Success = true, Data = BuildClientData(player)}
    
    	elseif action == "AddCharacterExperience" then
		local progress = EnsureProgress(data, characterKey)
		local cap = GetLevelCap(progress.Ascension)
		if progress.Level >= cap then return {Success = false, Error = "CharacterLevelCapReached"} end
		local allowed = (Config.Progression or {}).ExperienceMaterials or {}
		local materials = type(payload.Materials) == "table" and payload.Materials or {}
		local expGain, oldItems = 0, {}
		for itemKey, expValue in pairs(allowed) do
			local amount = math.floor(tonumber(materials[itemKey]) or 0)
			if amount < 0 or amount > 99 then return {Success = false, Error = "InvalidMaterialAmount"} end
			if amount > 0 then
				if (tonumber(data.Inventory[itemKey]) or 0) < amount then
					return {Success = false, Error = "MissingMaterial:" .. itemKey}
				end
				oldItems[itemKey] = data.Inventory[itemKey]
				expGain += amount * math.floor(tonumber(expValue) or 0)
			end
		end
		if expGain <= 0 then return {Success = false, Error = "NoCharacterExperienceSelected"} end
		local oldLevel, oldExp, oldOro = progress.Level, progress.Experience, data.Oro
		local newLevel = progress.Level
		local newExp = progress.Experience + expGain
		local characterCaps = Config.Progression.LevelCapByAscension or {15, 30, 45, 60, 75, 90, 95}
		local absoluteMax = tonumber(characterCaps[#characterCaps]) or 95
		local function expRequired(level)
			return Config.GetExperienceRequired(level, absoluteMax, Config.Progression.ExperiencePerLevel)
		end
		while newLevel < cap and newExp >= expRequired(newLevel) do
			newExp -= expRequired(newLevel)
			newLevel += 1
		end
		if newLevel >= cap then newExp = 0 end
		local oroCost = 0
		local levelCosts = (Config.Progression or {}).LevelCosts or {}
		for targetLevel = oldLevel + 1, newLevel do
			oroCost += math.floor((tonumber(levelCosts.Base) or 0) + targetLevel * (tonumber(levelCosts.PerLevel) or 0))
		end
		if (tonumber(data.Oro) or 0) < oroCost then return {Success = false, Error = "InsufficientOro"} end
		progress.Level, progress.Experience = newLevel, newExp
		data.Oro = (tonumber(data.Oro) or 0) - oroCost
		for itemKey in pairs(oldItems) do
			data.Inventory[itemKey] = (tonumber(data.Inventory[itemKey]) or 0) - math.floor(tonumber(materials[itemKey]) or 0)
		end
		if not PlayerData.Save(player) then
			progress.Level, progress.Experience, data.Oro = oldLevel, oldExp, oldOro
			for itemKey, oldAmount in pairs(oldItems) do data.Inventory[itemKey] = oldAmount end
			return {Success = false, Error = "SaveFailed"}
		end
		return {Success = true, Data = BuildClientData(player)}
	
	elseif action == "LevelUp" then
    		local progress = EnsureProgress(data, characterKey)
    		local target = tonumber(payload.TargetLevel)
    		if not target or target ~= math.floor(target) then return {Success = false, Error = "InvalidTargetLevel"} end
    		target = math.floor(target)
    		local cap = GetLevelCap(progress.Ascension)
    		if target <= progress.Level then return {Success = false, Error = "TargetNotHigher"} end
    		if target > cap then return {Success = false, Error = "LevelCapReached"} end
    		local cost = GetLevelCost(progress.Level, target)
    		local balance = math.max(0, tonumber(data.Oro) or 0)
    		if balance < cost then return {Success = false, Error = "InsufficientOro"} end
    		local oldLevel, oldGold = progress.Level, data.Oro
    		progress.Level = target
    		data.Oro = balance - cost
    		if not PlayerData.Save(player) then
    			progress.Level, data.Oro = oldLevel, oldGold
    			return {Success = false, Error = "SaveFailed"}
    		end
    		return {Success = true, Data = BuildClientData(player)}
    
    	elseif action == "AscendCharacter" then
    		local progress = EnsureProgress(data, characterKey)
    		local nextAscension = progress.Ascension + 1
    		if nextAscension > 6 then return {Success = false, Error = "MaxAscension"} end
    		local requiredLevel = GetLevelCap(progress.Ascension)
    		if progress.Level < requiredLevel then return {Success = false, Error = "RequiredLevel"} end
    		local requirements = GetAscensionRequirements(characterKey, nextAscension)
    		if not requirements then return {Success = false, Error = "AscensionNotConfigured"} end
    		local gold = math.max(0, tonumber(data.Oro) or 0)
    		if gold < requirements.Gold then return {Success = false, Error = "InsufficientOro"} end
    		for itemKey, amount in pairs(requirements.Materials) do
    			if (tonumber(data.Inventory[itemKey]) or 0) < amount then
    				return {Success = false, Error = "MissingMaterial:" .. itemKey}
    			end
    		end
    		local oldGold, oldAscension = data.Oro, progress.Ascension
    		local oldItems = {}
    		data.Oro = gold - requirements.Gold
    		for itemKey, amount in pairs(requirements.Materials) do
    			oldItems[itemKey] = data.Inventory[itemKey]
    			data.Inventory[itemKey] = (tonumber(data.Inventory[itemKey]) or 0) - amount
    		end
    		progress.Ascension = nextAscension
    		if not PlayerData.Save(player) then
    			data.Oro, progress.Ascension = oldGold, oldAscension
    			for itemKey, oldAmount in pairs(oldItems) do data.Inventory[itemKey] = oldAmount end
    			return {Success = false, Error = "SaveFailed"}
    		end
    		return {Success = true, Data = BuildClientData(player)}
    
    	elseif action == "EquipWeapon" then
    		local weaponKey = payload.Weapon
    		if weaponKey == nil or weaponKey == "" then
    			data.EquippedWeapons[characterKey] = nil
    		else
    			if not IsValidWeapon(weaponKey) then
    				return {Success = false, Error = "InvalidWeapon"}
    			end
    			if (tonumber(data.Weapons[weaponKey]) or 0) < 1 then
    				return {Success = false, Error = "WeaponNotOwned"}
    			end
    			local characterClass = Assets.CharacterInfo[characterKey].Class
    			local weaponClass = Assets.WeaponInfo[weaponKey].Class
    			if type(characterClass) == "string" and characterClass ~= ""
    				and type(weaponClass) == "string" and weaponClass ~= ""
    				and characterClass ~= weaponClass then
    				return {Success = false, Error = "WeaponPathMismatch"}
    			end
    			data.EquippedWeapons[characterKey] = weaponKey
    		end
    
    	elseif action == "AddWeaponExperience" then
		local weaponKey = payload.Weapon
		if not IsValidWeapon(weaponKey) or (tonumber(data.Weapons[weaponKey]) or 0) < 1 then
			return {Success = false, Error = "WeaponNotOwned"}
		end
		local progress = EnsureWeaponProgress(data, weaponKey)
		local cap = GetWeaponLevelCap(progress.Ascension)
		if progress.Level >= cap then return {Success = false, Error = "WeaponLevelCapReached"} end

		local allowed = (Config.Progression or {}).ExperienceMaterials or {}
		local materials = type(payload.Materials) == "table" and payload.Materials or {}
		local fodder = type(payload.Weapons) == "table" and payload.Weapons or {}
		local expGain, oldItems, oldWeapons = 0, {}, {}
		for itemKey, expValue in pairs(allowed) do
			local amount = math.floor(tonumber(materials[itemKey]) or 0)
			if amount < 0 or amount > 1100 then return {Success = false, Error = "InvalidMaterialAmount"} end
			if amount > 0 then
				if (tonumber(data.Inventory[itemKey]) or 0) < amount then
					return {Success = false, Error = "MissingMaterial:" .. itemKey}
				end
				oldItems[itemKey] = data.Inventory[itemKey]
				expGain += amount * math.floor(tonumber(expValue) or 0)
			end
		end

		local fodderExp = (Config.WeaponProgression or {}).WeaponConsumeExperienceByRarity or {[3] = 3000, [4] = 6000}
		local maxFodderRarity = tonumber((Config.WeaponProgression or {}).WeaponConsumeMaxRarity) or 4
		local equippedCounts = {}
		for _, equippedKey in pairs(data.EquippedWeapons or {}) do
			if type(equippedKey) == "string" then
				equippedCounts[equippedKey] = (equippedCounts[equippedKey] or 0) + 1
			end
		end
		for fodderKey, rawAmount in pairs(fodder) do
			local amount = math.floor(tonumber(rawAmount) or 0)
			if amount < 0 or amount > 999 then return {Success = false, Error = "InvalidWeaponFodderAmount"} end
			if amount > 0 then
				if fodderKey == weaponKey or not IsValidWeapon(fodderKey) then
					return {Success = false, Error = "InvalidWeaponFodder"}
				end
				local fodderInfo = Assets.GetWeaponInfo(fodderKey)
				local rarity = tonumber(fodderInfo and fodderInfo.Rarity) or 0
				local perWeaponExp = math.floor(tonumber(fodderExp[rarity]) or 0)
				if rarity < 3 or rarity > maxFodderRarity or perWeaponExp <= 0 then
					return {Success = false, Error = "WeaponFodderRarityNotAllowed"}
				end
				local ownedCount = tonumber(data.Weapons[fodderKey]) or 0
				local protectedCount = equippedCounts[fodderKey] or 0
				if ownedCount - protectedCount < amount then
					return {Success = false, Error = "WeaponFodderNotAvailable"}
				end
				oldWeapons[fodderKey] = ownedCount
				expGain += amount * perWeaponExp
			end
		end
		if expGain <= 0 then return {Success = false, Error = "NoWeaponExperienceSelected"} end
		local remainingEXP = -(tonumber(progress.Experience) or 0)
		for level = progress.Level, cap - 1 do
			remainingEXP += GetWeaponExpRequired(level)
		end
		-- The selector adds one complete bottle/copy per click. Permit that final
		-- indivisible item to pass the exact remaining amount, as Characters does.
		-- Reject larger payloads so a client cannot submit an arbitrary over-cap stack.
		local maxSingleItemOverfill = 20000
		if expGain > math.max(0, remainingEXP) + maxSingleItemOverfill then
			return {Success = false, Error = "SelectedExperienceExceedsWeaponCap"}
		end

		local oldLevel, oldExp, oldOro = progress.Level, progress.Experience, data.Oro
		local newLevel = progress.Level
		local newExp = progress.Experience + expGain
		while newLevel < cap and newExp >= GetWeaponExpRequired(newLevel) do
			newExp -= GetWeaponExpRequired(newLevel)
			newLevel += 1
		end
		if newLevel >= cap then newExp = 0 end
		local oroCost = newLevel > oldLevel and GetWeaponLevelCost(oldLevel, newLevel) or 0
		if (tonumber(data.Oro) or 0) < oroCost then return {Success = false, Error = "InsufficientOro"} end

		progress.Level, progress.Experience = newLevel, newExp
		data.Oro = (tonumber(data.Oro) or 0) - oroCost
		for itemKey in pairs(oldItems) do
			data.Inventory[itemKey] = (tonumber(data.Inventory[itemKey]) or 0) - math.floor(tonumber(materials[itemKey]) or 0)
		end
		for fodderKey in pairs(oldWeapons) do
			data.Weapons[fodderKey] = (tonumber(data.Weapons[fodderKey]) or 0) - math.floor(tonumber(fodder[fodderKey]) or 0)
		end
		if not PlayerData.Save(player) then
			progress.Level, progress.Experience, data.Oro = oldLevel, oldExp, oldOro
			for itemKey, oldAmount in pairs(oldItems) do data.Inventory[itemKey] = oldAmount end
			for fodderKey, oldAmount in pairs(oldWeapons) do data.Weapons[fodderKey] = oldAmount end
			return {Success = false, Error = "SaveFailed"}
		end
		return {Success = true, Data = BuildClientData(player)}

    	elseif action == "AscendWeapon" then
    		local weaponKey = payload.Weapon
    		if not IsValidWeapon(weaponKey) or (tonumber(data.Weapons[weaponKey]) or 0) < 1 then
    			return {Success = false, Error = "WeaponNotOwned"}
    		end
    		local progress = EnsureWeaponProgress(data, weaponKey)
    		local nextAscension = progress.Ascension + 1
    		local definition = ((Config.WeaponProgression or {}).AscensionCosts or {})[nextAscension]
    		if not definition then return {Success = false, Error = "MaxWeaponAscension"} end
    		if progress.Level < GetWeaponLevelCap(progress.Ascension) then
    			return {Success = false, Error = "WeaponLevelCapRequired"}
    		end
    		local oroCost = math.max(0, math.floor(tonumber(definition.Oro) or 0))
    		local ironCost = math.max(0, math.floor(tonumber(definition.Iron) or 0))
    		local coreCost = math.max(0, math.floor(tonumber(definition.WeaponCore) or 0))
    		if (tonumber(data.Oro) or 0) < oroCost then return {Success = false, Error = "InsufficientOro"} end
    		if (tonumber(data.Inventory.Iron) or 0) < ironCost then return {Success = false, Error = "MissingMaterial:Iron"} end
    		if (tonumber(data.Inventory.WeaponCore) or 0) < coreCost then return {Success = false, Error = "MissingMaterial:WeaponCore"} end
    		local oldAscension, oldOro = progress.Ascension, data.Oro
    		local oldIron, oldCore = data.Inventory.Iron, data.Inventory.WeaponCore
    		progress.Ascension = nextAscension
    		data.Oro = data.Oro - oroCost
    		data.Inventory.Iron = data.Inventory.Iron - ironCost
    		data.Inventory.WeaponCore = data.Inventory.WeaponCore - coreCost
    		if not PlayerData.Save(player) then
    			progress.Ascension, data.Oro = oldAscension, oldOro
    			data.Inventory.Iron, data.Inventory.WeaponCore = oldIron, oldCore
    			return {Success = false, Error = "SaveFailed"}
    		end
    		return {Success = true, Data = BuildClientData(player)}
    
    	elseif action == "RefineWeapon" then
    		local weaponKey = payload.Weapon
    		if not IsValidWeapon(weaponKey) or (tonumber(data.Weapons[weaponKey]) or 0) < 2 then
    			return {Success = false, Error = "MissingWeaponDuplicate"}
    		end
    		local progress = EnsureWeaponProgress(data, weaponKey)
    		local maxRank = (Config.WeaponProgression or {}).MaxRank or 5
    		if progress.Rank >= maxRank then return {Success = false, Error = "MaxWeaponRank"} end
    		local oldCopies, oldRank = data.Weapons[weaponKey], progress.Rank
    		data.Weapons[weaponKey] = data.Weapons[weaponKey] - 1
    		progress.Rank = progress.Rank + 1
    		if not PlayerData.Save(player) then
    			data.Weapons[weaponKey], progress.Rank = oldCopies, oldRank
    			return {Success = false, Error = "SaveFailed"}
    		end
    		return {Success = true, Data = BuildClientData(player)}
    
    	elseif action == "PurchaseSkin" then
    		local skinKey = payload.Skin
    		local skinInfo = type(skinKey) == "string" and Config.Skins[skinKey] or nil
    		if type(skinInfo) ~= "table" or skinInfo.Character ~= characterKey then
    			return {Success = false, Error = "InvalidSkin"}
    		end
    		if skinInfo.Source ~= "Shop" then
    			return {Success = false, Error = "SkinNotForDirectPurchase"}
    		end
    		if data.UnlockedSkins[skinKey] == true then
    			return {Success = false, Error = "SkinAlreadyOwned"}
    		end
    
    		local currency = skinInfo.Currency
    		local price = math.floor(tonumber(skinInfo.Price) or 0)
    		local currencyFields = {
    			Azuras = "Azuras",
    			Astralitas = "Astralitas",
    			Stardust = "Stardust",
    			PremiumStardust = "PremiumStardust",
    		}
    		if not currencyFields[currency] or price <= 0 then
    			return {Success = false, Error = "SkinPriceNotConfigured"}
    		end
    		local field = currencyFields[currency]
    		local balance = math.max(0, tonumber(data[field]) or 0)
    		if balance < price then
    			return {Success = false, Error = "InsufficientCurrency"}
    		end
    
    		-- Charge and grant in one save operation; revert the in-memory
    		-- changes if the DataStore write fails.
    		data[field] = balance - price
    		data.UnlockedSkins[skinKey] = true
    		local saved = PlayerData.Save(player)
    		if not saved then
    			data[field] = balance
    			data.UnlockedSkins[skinKey] = nil
    			return {Success = false, Error = "SaveFailed"}
    		end
    		if currency == "Azuras" then
    			local leaderstats = player:FindFirstChild("leaderstats")
    			local value = leaderstats and leaderstats:FindFirstChild("Azuras")
    			if value then value.Value = data.Azuras end
    		end
            return {Success = true, Data = BuildClientData(player)}
    
    	elseif action == "EquipSkin" then
    		local skinKey = payload.Skin
    		if skinKey == nil or skinKey == "" then
    			data.EquippedSkins[characterKey] = nil
    		else
    			local skinInfo = Config.Skins[skinKey]
    			if type(skinInfo) ~= "table" or skinInfo.Character ~= characterKey then
    				return {Success = false, Error = "InvalidSkin"}
    			end
    			if data.UnlockedSkins[skinKey] ~= true then
    				return {Success = false, Error = "SkinNotOwned"}
    			end
    			data.EquippedSkins[characterKey] = skinKey
    		end
    
    	elseif action == "EquipEcho" then
    		local slot = payload.Slot
    		local echoKey = payload.Echo
    		local validSlot = false
    		for _, allowedSlot in ipairs(Config.EchoSlots) do
    			if slot == allowedSlot then validSlot = true break end
    		end
    		if not validSlot then
    			return {Success = false, Error = "InvalidEchoSlot"}
    		end
    		if echoKey == nil or echoKey == "" then
    			if type(data.Echoes[characterKey]) == "table" then
    				data.Echoes[characterKey][slot] = nil
    			end
    		else
    			-- Echo inventory is not implemented yet. Do not accept client-created items.
    			return {Success = false, Error = "EchoInventoryNotImplemented"}
    		end
    
    	else
    		return {Success = false, Error = "UnknownAction"}
    	end
    
    	local saved = PlayerData.Save(player)
    	if not saved then

            data.EquippedWeapons = equipmentSnapshot.EquippedWeapons
            data.EquippedSkins = equipmentSnapshot.EquippedSkins
            data.Echoes = equipmentSnapshot.Echoes
    		return {Success = false, Error = "SaveFailed"}
    	end
    
    	return {
    		Success = true,
    		Data = BuildClientData(player),
    	}
    end)
    CharacterActionBusy[player] = nil

    if not ok then
        warn("[CharactersServer] Character action failed for", player.Name, response)
        return {Success = false, Error = "ServerError"}
    end

    return response
end

Players.PlayerRemoving:Connect(function(player)
    CharacterActionBusy[player] = nil
end)

Players.PlayerAdded:Connect(function(player)
	task.defer(function()
		local deadline = os.clock() + 30
		while player.Parent and not PlayerData.Get(player) and os.clock() < deadline do
			task.wait(0.25)
		end
		if player.Parent then
			BuildClientData(player)
		end
	end)
end)

print("[Stellar Odyssey] CharactersServer ready.")
