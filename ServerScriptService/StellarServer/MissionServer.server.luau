--========================================================
-- GACHA LEGENDS - MISSION REMOTE SERVER
-- Install as:
-- ServerScriptService > StellarServer > MissionServer (Script)
--
-- Creates the client read/claim remotes. Progress is never accepted
-- from the client; gameplay server scripts call MissionService directly.
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI")
local ServerFolder = script.Parent
local MissionService = require(ServerFolder:WaitForChild("MissionService"))

-- Per-player remote throttles. Gameplay progress is never accepted from clients.
local lastStateRequest = {}
local lastClaimRequest = {}
local STATE_COOLDOWN = 0.35
local CLAIM_COOLDOWN = 0.75

local function getOrCreate(parent, name, className)
    local object = parent:FindFirstChild(name)
    if object and not object:IsA(className) then
        object:Destroy()
        object = nil
    end
    if not object then
        object = Instance.new(className)
        object.Name = name
        object.Parent = parent
    end
    return object
end

local remotes = getOrCreate(Shared, "Remotes", "Folder")
local getMissionState = getOrCreate(remotes, "GetMissionState", "RemoteFunction")
local claimMission = getOrCreate(remotes, "ClaimMission", "RemoteFunction")
getOrCreate(remotes, "MissionStateUpdated", "RemoteEvent")

getMissionState.OnServerInvoke = function(player)
    local now = os.clock()
    local previous = lastStateRequest[player]
    if previous and now - previous < STATE_COOLDOWN then
        return {Success = false, Error = "RateLimited"}
    end
    lastStateRequest[player] = now
    return MissionService.GetState(player)
end

claimMission.OnServerInvoke = function(player, category, missionId)
    local now = os.clock()
    local previous = lastClaimRequest[player]
    if previous and now - previous < CLAIM_COOLDOWN then
        return {Success = false, Error = "RateLimited"}
    end
    lastClaimRequest[player] = now

    -- Strictly accept only the two scalar fields expected by the service.
    if type(category) ~= "string" or #category > 24
        or type(missionId) ~= "string" or #missionId > 64 then
        return {Success = false, Error = "InvalidRequest"}
    end
    return MissionService.ClaimMission(player, category, missionId)
end

Players.PlayerRemoving:Connect(function(player)
    lastStateRequest[player] = nil
    lastClaimRequest[player] = nil
end)

local function initialize(player)
    task.spawn(function()
        MissionService.InitializePlayer(player)
    end)
end

Players.PlayerAdded:Connect(initialize)
for _, player in ipairs(Players:GetPlayers()) do
    initialize(player)
end

print("[GachaLegends Missions] Mission remotes initialized. Progress is server-authoritative.")
