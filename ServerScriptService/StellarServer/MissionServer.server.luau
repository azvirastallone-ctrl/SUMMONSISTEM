--========================================================
-- GACHA LEGENDS - QUEST BOARD REMOTES
-- All acceptance, progress and claims are validated server-side.
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI")
local MissionService = require(script.Parent:WaitForChild("MissionService"))

local lastStateRequest = {}
local lastActionRequest = {}
local STATE_COOLDOWN = 0.35
local ACTION_COOLDOWN = 0.5

local function getOrCreate(parent, name, className)
    local object = parent:FindFirstChild(name)
    if object and not object:IsA(className) then object:Destroy(); object = nil end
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
local acceptMission = getOrCreate(remotes, "AcceptMission", "RemoteFunction")
getOrCreate(remotes, "MissionStateUpdated", "RemoteEvent")

getMissionState.OnServerInvoke = function(player)
    local now = os.clock()
    if lastStateRequest[player] and now - lastStateRequest[player] < STATE_COOLDOWN then
        return {Success = false, Error = "RateLimited"}
    end
    lastStateRequest[player] = now
    return MissionService.GetState(player)
end

local function canAct(player)
    local now = os.clock()
    if lastActionRequest[player] and now - lastActionRequest[player] < ACTION_COOLDOWN then return false end
    lastActionRequest[player] = now
    return true
end

acceptMission.OnServerInvoke = function(player, missionId)
    if not canAct(player) then return {Success = false, Error = "RateLimited"} end
    if type(missionId) ~= "string" or #missionId > 64 then return {Success = false, Error = "InvalidRequest"} end
    return MissionService.AcceptMission(player, missionId)
end

claimMission.OnServerInvoke = function(player, category, missionId)
    if not canAct(player) then return {Success = false, Error = "RateLimited"} end
    if type(category) ~= "string" or #category > 24
        or type(missionId) ~= "string" or #missionId > 64 then
        return {Success = false, Error = "InvalidRequest"}
    end
    return MissionService.ClaimMission(player, category, missionId)
end

Players.PlayerRemoving:Connect(function(player)
    lastStateRequest[player] = nil
    lastActionRequest[player] = nil
end)

local function initialize(player)
    task.spawn(function() MissionService.InitializePlayer(player) end)
end

Players.PlayerAdded:Connect(initialize)
for _, player in ipairs(Players:GetPlayers()) do initialize(player) end

print("[Gacha Legends] Guild quest board online: 10 offers / 2-hour rotation / 2 active slots.")
