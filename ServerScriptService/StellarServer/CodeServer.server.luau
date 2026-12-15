-- GACHA LEGENDS - REDEEM CODE REMOTE SERVER
-- ServerScriptService > StellarServer > CodeServer (Script)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI")
local ServerFolder = script.Parent
local CodeService = require(ServerFolder:WaitForChild("CodeService"))

local function getOrCreate(parent, name, className)
    local item = parent:FindFirstChild(name)
    if item and not item:IsA(className) then
        error(("[GachaLegends Codes] %s has an unexpected class"):format(name))
    end
    if not item then
        item = Instance.new(className)
        item.Name = name
        item.Parent = parent
    end
    return item
end

local remotes = getOrCreate(Shared, "Remotes", "Folder")
local redeemCode = getOrCreate(remotes, "RedeemCode", "RemoteFunction")
local lastRequestAt = {}
local COOLDOWN = 2

redeemCode.OnServerInvoke = function(player, code)
    local now = os.clock()
    local previous = lastRequestAt[player]
    if previous and now - previous < COOLDOWN then
        return {Success = false, Error = "RateLimited"}
    end
    lastRequestAt[player] = now

    if type(code) ~= "string" or #code > 64 then
        return {Success = false, Error = "InvalidCodeFormat"}
    end
    return CodeService.Redeem(player, code)
end

Players.PlayerRemoving:Connect(function(player)
    lastRequestAt[player] = nil
end)

print("[GachaLegends Codes] Redeem remote initialized. No codes are active until CodeConfig is populated.")
