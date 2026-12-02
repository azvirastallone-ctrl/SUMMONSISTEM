--========================================================
-- STELLAR ODYSSEY - SKIN GRANT SERVICE
-- ServerScriptService > StellarServer > SkinGrantService
--
-- Server-only helper for quests, events and reward scripts.
-- Never call this from a LocalScript or RemoteEvent.
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local StellarFolder = ReplicatedStorage:WaitForChild("StellarOdyssey")
local Config = require(StellarFolder:WaitForChild("CharacterSystemConfig"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local SkinGrantService = {}

function SkinGrantService.Grant(player, skinKey, source)
	if not player or type(skinKey) ~= "string" then
		return false, "InvalidRequest"
	end

	if source ~= "Event" and source ~= "Reward" then
		return false, "InvalidGrantSource"
	end

	local skinInfo = Config.Skins[skinKey]
	if type(skinInfo) ~= "table" or skinInfo.Source ~= source then
		return false, "SkinNotConfiguredForSource"
	end

	local data = PlayerData.Get(player)
	if not data or not data.Loaded then
		return false, "DataNotLoaded"
	end

	data.UnlockedSkins = type(data.UnlockedSkins) == "table" and data.UnlockedSkins or {}
	if data.UnlockedSkins[skinKey] == true then
		return true, "AlreadyOwned"
	end

	data.UnlockedSkins[skinKey] = true
	local saved = PlayerData.Save(player)
	if not saved then
		data.UnlockedSkins[skinKey] = nil
		return false, "SaveFailed"
	end

	return true, "Granted"
end

return SkinGrantService
