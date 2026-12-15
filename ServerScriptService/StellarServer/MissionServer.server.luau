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
    return MissionService.GetState(player)
end

claimMission.OnServerInvoke = function(player, category, missionId)
    -- Strictly accept only the two scalar fields expected by the service.
    if type(category) ~= "string" or type(missionId) ~= "string" then
        return {Success = false, Error = "InvalidRequest"}
    end
    return MissionService.ClaimMission(player, category, missionId)
end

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
