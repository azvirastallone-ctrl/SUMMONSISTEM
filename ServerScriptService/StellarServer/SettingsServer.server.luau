-- GACHA LEGENDS - PLAYER SETTINGS REMOTES
-- ServerScriptService > StellarServer > SettingsServer (Script)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI")
local Service = require(script.Parent:WaitForChild("SettingsService"))

local function getOrCreate(parent, name, className)
    local item = parent:FindFirstChild(name)
    if item and not item:IsA(className) then error("Settings remote class mismatch: " .. name) end
    if not item then
        item = Instance.new(className)
        item.Name = name
        item.Parent = parent
    end
    return item
end

local remotes = getOrCreate(Shared, "Remotes", "Folder")
local getSettings = getOrCreate(remotes, "GetSettings", "RemoteFunction")
local updateSetting = getOrCreate(remotes, "UpdateSetting", "RemoteFunction")
local lastUpdate = {}

getSettings.OnServerInvoke = function(player)
    return Service.Get(player)
end

updateSetting.OnServerInvoke = function(player, key, value)
    local now = os.clock()
    local previous = lastUpdate[player]
    if previous and now - previous < 0.3 then
        return {Success = false, Error = "RateLimited"}
    end
    lastUpdate[player] = now
    return Service.Update(player, key, value)
end

Players.PlayerRemoving:Connect(function(player)
    lastUpdate[player] = nil
end)

print("[GachaLegends Settings] Settings remotes initialized.")
