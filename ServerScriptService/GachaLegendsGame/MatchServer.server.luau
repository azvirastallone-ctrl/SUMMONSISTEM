-- GACHA LEGENDS - MATCH SERVER
-- ServerScriptService > GachaLegendsGame > MatchServer (Script)
--
-- All match state, enemy movement, combat, placement and rewards are server-owned.
-- The system is intentionally disabled until MatchConfig and world assets are ready.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("GachaLegendsGame")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("MatchConfig"))
local ServerFolder = script.Parent
local MatchService = require(ServerFolder:WaitForChild("MatchService"))
local EnemyService = require(ServerFolder:WaitForChild("EnemyService"))
local WaveService = require(ServerFolder:WaitForChild("WaveService"))
local UnitPlacementService = require(ServerFolder:WaitForChild("UnitPlacementService"))
local UnitUpgradeService = require(ServerFolder:WaitForChild("UnitUpgradeService"))
local MatchRewards = require(ServerFolder:WaitForChild("MatchRewards"))

local function getOrCreate(parent, name, className)
    local item = parent:FindFirstChild(name)
    if item and not item:IsA(className) then
        error(("[GachaLegendsGame] %s exists but is not a %s"):format(name, className))
    end
    if not item then
        item = Instance.new(className)
        item.Name = name
        item.Parent = parent
    end
    return item
end

local remotes = getOrCreate(Shared, "Remotes", "Folder")
local requestStart = getOrCreate(remotes, "RequestMatchStart", "RemoteFunction")
local requestPlacement = getOrCreate(remotes, "RequestUnitPlacement", "RemoteFunction")
local getMatchState = getOrCreate(remotes, "GetMatchState", "RemoteFunction")
local requestUnitUpgrade = getOrCreate(remotes, "RequestUnitUpgrade", "RemoteFunction")
local requestUnitSell = getOrCreate(remotes, "RequestUnitSell", "RemoteFunction")
local matchStateUpdated = getOrCreate(remotes, "MatchStateUpdated", "RemoteEvent")
local matchEnded = getOrCreate(remotes, "MatchEnded", "RemoteEvent")

local startCooldowns = {}
local placementCooldowns = {}
local unitActionCooldowns = {}

local function getWorld()
    local world = workspace:FindFirstChild(Config.WorldFolder)
    if not world then return nil end
    return world
end

local function pushState(match)
    for _, player in ipairs(match.Players) do
        if player.Parent == Players then
            matchStateUpdated:FireClient(player, MatchService.GetPublicState(match, player))
        end
    end
end

local function getMapFolder(world, mapConfig)
    local maps = world and world:FindFirstChild("Maps")
    return maps and maps:FindFirstChild(mapConfig.WorkspaceFolder)
end

local function validateMapContent(mapFolder, mapConfig)
    local spawnPart = mapFolder:FindFirstChild(mapConfig.EnemySpawnPart)
    local pathFolder = mapFolder:FindFirstChild(mapConfig.EnemyPathFolder)
    local basePart = mapFolder:FindFirstChild(mapConfig.BasePart)
    local buildArea = mapFolder:FindFirstChild(mapConfig.BuildAreaPart)
    if not spawnPart or not spawnPart:IsA("BasePart")
        or not pathFolder or not pathFolder:IsA("Folder")
        or not basePart or not basePart:IsA("BasePart")
        or not buildArea or not buildArea:IsA("BasePart") then
        return false, "MapPartsMissing"
    end

    local waypointCount = 0
    for _, item in ipairs(pathFolder:GetChildren()) do
        if item:IsA("BasePart") then waypointCount += 1 end
    end
    if waypointCount < 2 then return false, "EnemyPathNeedsTwoWaypoints" end

    local assets = ServerStorage:FindFirstChild(Config.ServerStorageAssetsFolder)
    local enemyFolder = assets and assets:FindFirstChild("Enemies")
    local unitFolder = assets and assets:FindFirstChild("Units")
    if not enemyFolder or not unitFolder then return false, "ServerAssetsFoldersMissing" end

    local enabledUnits = 0
    for unitKey, definition in pairs(Config.Units or {}) do
        if type(definition) == "table" and definition.Enabled == true then
            local modelName = definition.ModelName or unitKey
            local model = unitFolder:FindFirstChild(modelName)
            if not model or not model:IsA("Model") then
                return false, "UnitModelMissing:" .. tostring(modelName)
            end
            if (tonumber(definition.Damage) or 0) <= 0
                or (tonumber(definition.Range) or 0) <= 0
                or (tonumber(definition.Cooldown) or 0) <= 0 then
                return false, "UnitCombatStatsInvalid:" .. tostring(unitKey)
            end
            enabledUnits += 1
        end
    end
    if enabledUnits == 0 then return false, "UnitCatalogNotReady" end

    for waveIndex, wave in ipairs(mapConfig.Waves or {}) do
        if type(wave) ~= "table" or type(wave.Groups) ~= "table" or #wave.Groups == 0 then
            return false, "WaveGroupMissing:" .. tostring(waveIndex)
        end
        for _, group in ipairs(wave.Groups) do
            local enemyKey = group.EnemyKey
            local definition = Config.Enemies[enemyKey]
            if type(definition) ~= "table" or definition.Enabled ~= true then
                return false, "EnemyNotConfigured:" .. tostring(enemyKey)
            end
            local modelName = definition.ModelName or enemyKey
            local model = enemyFolder:FindFirstChild(modelName)
            if not model or not model:IsA("Model") then
                return false, "EnemyModelMissing:" .. tostring(modelName)
            end
            if (tonumber(definition.Health) or 0) <= 0
                or (tonumber(definition.Speed) or 0) <= 0 then
                return false, "EnemyStatsInvalid:" .. tostring(enemyKey)
            end
            if (tonumber(group.Count) or 0) < 1 then
                return false, "InvalidWaveGroupCount"
            end
        end
    end

    return true
end

local function runMatch(player, mapKey)
    if Config.Enabled ~= true then
        return {Success = false, Error = "MatchSystemDisabled"}
    end
    if type(mapKey) ~= "string" or #mapKey > 32 then
        return {Success = false, Error = "InvalidMap"}
    end
    local mapConfig = Config.Maps[mapKey]
    if type(mapConfig) ~= "table" or mapConfig.Enabled ~= true then
        return {Success = false, Error = "MapNotEnabled"}
    end
    if type(mapConfig.Waves) ~= "table" or #mapConfig.Waves == 0
        or (tonumber(mapConfig.BaseHealth) or 0) <= 0 then
        return {Success = false, Error = "MapConfigurationIncomplete"}
    end

    local world = getWorld()
    local startPart = world and world:FindFirstChild(Config.MatchStartPart)
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not startPart or not startPart:IsA("BasePart") or not root
        or (root.Position - startPart.Position).Magnitude > Config.MatchStartDistance then
        return {Success = false, Error = "UseMatchStartTerminal"}
    end

    local mapFolder = getMapFolder(world, mapConfig)
    if not mapFolder then return {Success = false, Error = "MapFolderMissing"} end
    local contentReady, contentError = validateMapContent(mapFolder, mapConfig)
    if not contentReady then
        return {Success = false, Error = contentError}
    end

    local data = require(game:GetService("ServerScriptService"):WaitForChild("StellarServer"):WaitForChild("PlayerData")).Get(player)
    if not data or data.Loaded ~= true then return {Success = false, Error = "DataNotLoaded"} end
    if MatchService.GetByPlayer(player) then return {Success = false, Error = "AlreadyInMatch"} end

    local activeUnits = getOrCreate(world, Config.ActiveUnitsFolder, "Folder")
    local activeEnemies = getOrCreate(world, Config.ActiveEnemiesFolder, "Folder")
    local match, createError = MatchService.Create(player, mapKey, mapFolder, mapConfig, Config.StartingCoins)
    if not match then return {Success = false, Error = createError} end
    match.UnitLimit = Config.MaxUnitsPerPlayer
    match.State = "Running"
    match.ActiveUnitsFolder = activeUnits
    match.ActiveEnemiesFolder = activeEnemies

    pushState(match)
    task.spawn(function()
        local outcome, reason = WaveService.Run(match, Config, EnemyService, activeEnemies, pushState)
        if match.State == "Running" then
            MatchService.Finish(match, outcome)
        end

        EnemyService.ClearMatch(match)
        UnitPlacementService.ClearMatch(match)
        local rewardOk, rewardResult = false, "MatchAborted"
        if match.Outcome == "Victory" or match.Outcome == "Defeat" then
            rewardOk, rewardResult = MatchRewards.Grant(match, match.Outcome, Config)
        end

        for _, member in ipairs(match.Players) do
            if member.Parent == Players then
                matchEnded:FireClient(member, {
                    Success = true,
                    Outcome = match.Outcome or "Aborted",
                    Reason = reason,
                    RewardsSaved = rewardOk,
                    Rewards = rewardResult,
                })
                matchStateUpdated:FireClient(member, MatchService.GetPublicState(match, member))
            end
        end

        task.delay(8, function()
            MatchService.Release(match)
        end)
    end)

    return {Success = true, MatchId = match.Id}
end

requestStart.OnServerInvoke = function(player, mapKey)
    local now = os.clock()
    local previous = startCooldowns[player]
    if previous and now - previous < Config.StartCooldown then
        return {Success = false, Error = "RateLimited"}
    end
    startCooldowns[player] = now
    return runMatch(player, mapKey or Config.DefaultMapKey)
end

requestPlacement.OnServerInvoke = function(player, unitKey, position)
    local now = os.clock()
    local previous = placementCooldowns[player]
    if previous and now - previous < Config.UnitPlacementCooldown then
        return {Success = false, Error = "RateLimited"}
    end
    placementCooldowns[player] = now

    local match = MatchService.GetByPlayer(player)
    if not match then return {Success = false, Error = "NoActiveMatch"} end
    return UnitPlacementService.Place(player, match, unitKey, position, Config, match.ActiveUnitsFolder)
end

getMatchState.OnServerInvoke = function(player)
    local match = MatchService.GetByPlayer(player)
    if not match then return {Success = false, Error = "NoActiveMatch"} end
    return MatchService.GetPublicState(match, player)
end

local function canUseUnitAction(player)
    local now = os.clock()
    local previous = unitActionCooldowns[player]
    if previous and now - previous < 0.25 then return false end
    unitActionCooldowns[player] = now
    return true
end

requestUnitUpgrade.OnServerInvoke = function(player, model)
    if not canUseUnitAction(player) then return {Success = false, Error = "RateLimited"} end
    local match = MatchService.GetByPlayer(player)
    if not match then return {Success = false, Error = "NoActiveMatch"} end
    return UnitUpgradeService.Upgrade(player, match, model, Config)
end

requestUnitSell.OnServerInvoke = function(player, model)
    if not canUseUnitAction(player) then return {Success = false, Error = "RateLimited"} end
    local match = MatchService.GetByPlayer(player)
    if not match then return {Success = false, Error = "NoActiveMatch"} end
    return UnitUpgradeService.Sell(player, match, model, Config)
end

Players.PlayerRemoving:Connect(function(player)
    startCooldowns[player] = nil
    placementCooldowns[player] = nil
    unitActionCooldowns[player] = nil
    local match = MatchService.RemovePlayer(player)
    if match and match.State == "Aborted" then
        EnemyService.ClearMatch(match)
        UnitPlacementService.ClearMatch(match)
        MatchService.Release(match)
    end
end)

local world = getWorld()
local startPart = world and world:FindFirstChild(Config.MatchStartPart)
if startPart and startPart:IsA("BasePart") and Config.Enabled == true then
    local prompt = startPart:FindFirstChild("MatchStartPrompt") or Instance.new("ProximityPrompt")
    prompt.Name = "MatchStartPrompt"
    prompt.ActionText = "Start Match"
    prompt.ObjectText = "Gacha Legends"
    prompt.HoldDuration = 0.5
    prompt.MaxActivationDistance = Config.MatchStartDistance
    prompt.RequiresLineOfSight = false
    prompt.Parent = startPart
    prompt.Triggered:Connect(function(player)
        local now = os.clock()
        local previous = startCooldowns[player]
        if previous and now - previous < Config.StartCooldown then return end
        startCooldowns[player] = now

        local result = runMatch(player, Config.DefaultMapKey)
        if not result.Success then
            warn("[GachaLegendsGame] Match start rejected:", player.Name, result.Error)
        end
    end)
else
    warn("[GachaLegendsGame] Match system is disabled or Workspace match start part is missing.")
end

print("[GachaLegendsGame] Match server loaded. Config.Enabled =", Config.Enabled)
