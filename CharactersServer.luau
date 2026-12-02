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
	data.UnlockedSkins = type(data.UnlockedSkins) == "table" and data.UnlockedSkins or {}
	data.EquippedSkins = type(data.EquippedSkins) == "table" and data.EquippedSkins or {}
	data.Echoes = type(data.Echoes) == "table" and data.Echoes or {}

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
	for _, skillKey in ipairs(Config.Progression.SkillKeys) do
		progress.Skills[skillKey] = math.max(1, math.floor(tonumber(progress.Skills[skillKey]) or 1))
	end
	progress.Level = math.clamp(math.floor(tonumber(progress.Level) or 1), 1, 90)
	progress.Ascension = math.max(0, math.floor(tonumber(progress.Ascension) or 0))
	progress.Experience = math.max(0, tonumber(progress.Experience) or 0)
	return progress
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
				EquippedWeapon = data.EquippedWeapons[key],
				EquippedSkin = data.EquippedSkins[key],
				ResonanceNodes = math.clamp(math.floor(tonumber(count) or 1) - 1, 0, Config.Progression.MaxResonanceNodes),
			}
		end
	end

	local weapons = {}
	for key, count in pairs(data.Weapons) do
		if IsValidWeapon(key) and (tonumber(count) or 0) > 0 then
			weapons[key] = math.floor(tonumber(count) or 0)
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
		UnlockedSkins = unlockedSkins,
		EquippedSkins = data.EquippedSkins,
		EquippedWeapons = data.EquippedWeapons,
		Echoes = echoes,
		Currencies = {
			Azuras = data.Azuras or 0,
			Astralitas = data.Astralitas or 0,
			Stardust = data.Stardust or 0,
			PremiumStardust = data.PremiumStardust or 0,
		},
	}
end

GetCharacterData.OnServerInvoke = function(player)
	return BuildClientData(player)
end

CharacterAction.OnServerInvoke = function(player, action, payload)
	if type(action) ~= "string" or type(payload) ~= "table" then
		return {Success = false, Error = "InvalidRequest"}
	end

	local data = GetOwnedCharacterData(player)
	if not data then
		return {Success = false, Error = "DataNotLoaded"}
	end

	local characterKey = payload.Character
	if not IsValidCharacter(characterKey) then
		return {Success = false, Error = "InvalidCharacter"}
	end
	if (tonumber(data.Characters[characterKey]) or 0) < 1 then
		return {Success = false, Error = "CharacterNotOwned"}
	end

	if action == "EquipWeapon" then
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
			data.EquippedWeapons[characterKey] = weaponKey
		end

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
		return {Success = false, Error = "SaveFailed"}
	end

	return {
		Success = true,
		Data = BuildClientData(player),
	}
end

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
