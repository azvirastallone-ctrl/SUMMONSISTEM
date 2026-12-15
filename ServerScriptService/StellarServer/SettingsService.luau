-- GACHA LEGENDS - PLAYER SETTINGS SERVICE
-- ServerScriptService > StellarServer > SettingsService

local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local SettingsService = {}

local DEFAULTS = {
    MusicVolume = 1,
    SFXVolume = 1,
    ScreenShake = true,
    DamageNumbers = true,
    ReducedEffects = false,
}

local function getData(player)
    local data = PlayerData.Get(player)
    if not data or data.Loaded ~= true then return nil end
    data.Settings = type(data.Settings) == "table" and data.Settings or {}
    for key, value in pairs(DEFAULTS) do
        if data.Settings[key] == nil then data.Settings[key] = value end
    end
    return data
end

local function copySettings(settings)
    local result = {}
    for key in pairs(DEFAULTS) do result[key] = settings[key] end
    return result
end

function SettingsService.Get(player)
    local data = getData(player)
    if not data then return {Success = false, Error = "DataNotLoaded"} end
    return {Success = true, Settings = copySettings(data.Settings)}
end

function SettingsService.Update(player, key, value)
    if type(key) ~= "string" or DEFAULTS[key] == nil then
        return {Success = false, Error = "UnknownSetting"}
    end

    if key == "MusicVolume" or key == "SFXVolume" then
        if type(value) ~= "number" or value ~= value then
            return {Success = false, Error = "InvalidVolume"}
        end
        value = math.clamp(value, 0, 1)
    elseif type(value) ~= "boolean" then
        return {Success = false, Error = "InvalidSettingValue"}
    end

    local data = getData(player)
    if not data then return {Success = false, Error = "DataNotLoaded"} end

    local previous = data.Settings[key]
    data.Settings[key] = value
    if not PlayerData.Save(player) then
        data.Settings[key] = previous
        return {Success = false, Error = "SaveFailed"}
    end

    return {Success = true, Settings = copySettings(data.Settings)}
end

return SettingsService
