--========================================================
-- GACHA LEGENDS - MISSION / INDIVIDUAL BATTLE PASS SERVICE
-- Install as:
-- ServerScriptService > StellarServer > MissionService (ModuleScript)
--
-- Server-authoritative API. Gameplay server scripts may call:
--   MissionService.RecordProgress(player, objectiveType, amount)
--   MissionService.RecordMatchCompletion(player, uniqueMatchId)
--
-- Never call these methods from a LocalScript or accept client progress.
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ServerFolder = script.Parent
local PlayerData = require(ServerFolder:WaitForChild("PlayerData"))

local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("MissionConfig"))
local BattlePassConfig = require(Shared:WaitForChild("Config"):WaitForChild("BattlePassConfig"))

local MissionService = {}

local MAX_PROGRESS_PER_EVENT = 5000
local SECONDS_PER_DAY = 86400
local SECONDS_PER_WEEK = 7 * SECONDS_PER_DAY

local function deepCopy(value)
    if type(value) ~= "table" then
        return value
    end
    local copy = {}
    for key, child in pairs(value) do
        copy[key] = deepCopy(child)
    end
    return copy
end

local function ensureTable(parent, key)
    if type(parent[key]) ~= "table" then
        parent[key] = {}
    end
    return parent[key]
end

local function ensurePlayerData(player)
    local data = PlayerData.Get(player)
    if not data or data.Loaded ~= true then
        return nil
    end

    local missionState = ensureTable(data, "MissionState")
    local battlePass = ensureTable(data, "BattlePass")

    ensureTable(missionState, "Daily")
    ensureTable(missionState, "Weekly")
    ensureTable(missionState, "Milestones")
    ensureTable(missionState, "MatchRewards")

    ensureTable(missionState.Daily, "Progress")
    ensureTable(missionState.Daily, "Claimed")
    ensureTable(missionState.Weekly, "Progress")
    ensureTable(missionState.Weekly, "Claimed")
    ensureTable(missionState.Milestones, "Progress")
    ensureTable(missionState.Milestones, "Claimed")
    ensureTable(missionState.MatchRewards, "MatchIds")

    ensureTable(battlePass, "ClaimedRewards")
    ensureTable(battlePass.ClaimedRewards, "F2P")
    -- Backward compatibility: old P2W claims become Premium claims.
    if type(battlePass.ClaimedRewards.P2W) == "table" then
        battlePass.ClaimedRewards.PREMIUM = battlePass.ClaimedRewards.PREMIUM or battlePass.ClaimedRewards.P2W
    end
    ensureTable(battlePass.ClaimedRewards, "PREMIUM")
    ensureTable(battlePass.ClaimedRewards, "ULTIMATE")

    battlePass.XP = math.max(0, math.floor(tonumber(battlePass.XP) or 0))
    battlePass.UltimateOwned = battlePass.UltimateOwned == true
    battlePass.PremiumOwned = battlePass.PremiumOwned == true or battlePass.UltimateOwned

    return data
end

local function getSeasonWindow(now)
    local season = Config.Season or {}
    local startUnix = math.floor(tonumber(season.StartUnix) or 0)
    local durationDays = math.max(1, math.floor(tonumber(season.DurationDays) or 45))

    if startUnix <= 0 then
        return false, "SeasonNotConfigured", startUnix, 0
    end
    if now < startUnix then
        return false, "SeasonNotStarted", startUnix, startUnix + durationDays * SECONDS_PER_DAY
    end

    local endUnix = startUnix + durationDays * SECONDS_PER_DAY
    if now >= endUnix then
        return false, "SeasonEnded", startUnix, endUnix
    end

    return true, "Active", startUnix, endUnix
end

local function resetSeasonData(data)
    local seasonId = Config.Season.Id
    data.BattlePass.SeasonId = seasonId
    data.BattlePass.XP = 0
    data.BattlePass.PremiumOwned = false
    data.BattlePass.UltimateOwned = false
    data.BattlePass.ClaimedRewards = {F2P = {}, PREMIUM = {}, ULTIMATE = {}}

    data.MissionState = {
        SeasonId = seasonId,
        Daily = {PeriodKey = -1, Progress = {}, Claimed = {}},
        Weekly = {PeriodIndex = -1, Progress = {}, Claimed = {}},
        Milestones = {Progress = {}, Claimed = {}},
        MatchRewards = {DayKey = -1, Count = 0, MatchIds = {}},
    }
end

local function ensureSeasonAndPeriods(data, now)
    local active, status, startUnix, endUnix = getSeasonWindow(now)
    if not active then
        return false, status, nil
    end

    if data.BattlePass.SeasonId ~= Config.Season.Id
        or data.MissionState.SeasonId ~= Config.Season.Id then
        resetSeasonData(data)
    end

    local resetHour = math.clamp(math.floor(tonumber(Config.Season.DailyResetHourUTC) or 0), 0, 23)
    local dailyKey = math.floor((now - resetHour * 3600) / SECONDS_PER_DAY)

    if data.MissionState.Daily.PeriodKey ~= dailyKey then
        data.MissionState.Daily = {
            PeriodKey = dailyKey,
            Progress = {},
            Claimed = {},
        }
    end

    if data.MissionState.MatchRewards.DayKey ~= dailyKey then
        data.MissionState.MatchRewards = {
            DayKey = dailyKey,
            Count = 0,
            MatchIds = {},
        }
    end

    local elapsed = now - startUnix
    local weeklyIndex = math.floor(elapsed / SECONDS_PER_WEEK) + 1
    local weeklyAvailable = weeklyIndex >= 1
        and weeklyIndex <= (tonumber(Config.Progression.CountedWeeklyPeriods) or 6)
        and elapsed < (tonumber(Config.Progression.CountedWeeklyPeriods) or 6) * SECONDS_PER_WEEK

    if data.MissionState.Weekly.PeriodIndex ~= weeklyIndex then
        data.MissionState.Weekly = {
            PeriodIndex = weeklyIndex,
            Progress = {},
            Claimed = {},
        }
    end

    return true, "Active", {
        StartUnix = startUnix,
        EndUnix = endUnix,
        DailyKey = dailyKey,
        WeeklyIndex = weeklyIndex,
        WeeklyAvailable = weeklyAvailable,
        SeasonDay = math.floor(elapsed / SECONDS_PER_DAY) + 1,
    }
end

local function isSupportedObjective(objectiveType)
    for _, category in pairs(Config.Individual or {}) do
        if type(category) == "table" then
            for _, definition in ipairs(category) do
                if type(definition) == "table" and definition.ObjectiveType == objectiveType then
                    return true
                end
            end
        end
    end
    return false
end

local function findMission(category, missionId)
    local individual = Config.Individual or {}
    if category == "Daily" and missionId == "D_BONUS" then
        return individual.DailyCompletionBonus
    end

    local list = individual[category]
    if type(list) ~= "table" then
        return nil
    end

    for _, definition in ipairs(list) do
        if definition.Id == missionId then
            return definition
        end
    end
    return nil
end

local function applyObjective(data, objectiveType, amount, periods)
    local individual = Config.Individual or {}
    local categories = {
        {Name = "Daily", Enabled = true, Definitions = individual.Daily},
        {Name = "Weekly", Enabled = periods.WeeklyAvailable, Definitions = individual.Weekly},
        {Name = "Milestones", Enabled = true, Definitions = individual.Milestones},
    }

    for _, category in ipairs(categories) do
        if category.Enabled and type(category.Definitions) == "table" then
            local progress = data.MissionState[category.Name].Progress
            for _, definition in ipairs(category.Definitions) do
                if definition.ObjectiveType == objectiveType then
                    local current = math.max(0, math.floor(tonumber(progress[definition.Id]) or 0))
                    progress[definition.Id] = math.min(definition.Target, current + amount)
                end
            end
        end
    end
end

local function addBattlePassXP(data, amount)
    local cap = tonumber(BattlePassConfig.Season.TotalBPExpForLevel100)
        or tonumber(Config.Progression.TotalBPExpForLevel100)
        or 215028
    local current = math.max(0, math.floor(tonumber(data.BattlePass.XP) or 0))
    local granted = math.min(math.max(0, math.floor(tonumber(amount) or 0)), math.max(0, cap - current))
    data.BattlePass.XP = current + granted
    return granted
end

local function buildState(data, active, seasonStatus, periods)
    local xp = math.max(0, math.floor(tonumber(data.BattlePass.XP) or 0))
    local level, xpIntoLevel, xpForNext = BattlePassConfig.GetLevelFromXP(xp)

    return {
        Success = true,
        SeasonId = Config.Season.Id,
        SeasonConfigured = (tonumber(Config.Season.StartUnix) or 0) > 0,
        SeasonActive = active,
        SeasonStatus = seasonStatus,
        SeasonDay = periods and periods.SeasonDay or 0,
        SeasonEndsAt = periods and periods.EndUnix or 0,
        DailyPeriodKey = periods and periods.DailyKey or -1,
        WeeklyPeriodIndex = periods and periods.WeeklyIndex or -1,
        WeeklyAvailable = periods and periods.WeeklyAvailable or false,

        BattlePass = {
            XP = xp,
            Level = level,
            XPIntoLevel = xpIntoLevel,
            XPForNextLevel = xpForNext,
            LevelCap = BattlePassConfig.Season.LevelCap,
            TotalXPForLevel100 = BattlePassConfig.Season.TotalBPExpForLevel100,
            PremiumOwned = data.BattlePass.PremiumOwned == true or data.BattlePass.UltimateOwned == true,
            UltimateOwned = data.BattlePass.UltimateOwned == true,
            PassOwnership = {
                F2P = true,
                PREMIUM = data.BattlePass.PremiumOwned == true or data.BattlePass.UltimateOwned == true,
                ULTIMATE = data.BattlePass.UltimateOwned == true,
            },
        },

        Missions = {
            Daily = deepCopy(data.MissionState.Daily),
            Weekly = deepCopy(data.MissionState.Weekly),
            Milestones = deepCopy(data.MissionState.Milestones),
            MatchRewards = {
                Count = data.MissionState.MatchRewards.Count or 0,
                DailyLimit = Config.MatchCompletion.DailyRewardLimit,
                BPExpPerMatch = Config.MatchCompletion.BPExpPerMatch,
            },
        },
    }
end

local pendingPush = {}

local function pushState(player, immediate)
    local function send()
        pendingPush[player.UserId] = nil
        if not player.Parent then
            return
        end
        local remotes = Shared:FindFirstChild("Remotes")
        local event = remotes and remotes:FindFirstChild("MissionStateUpdated")
        if event and event:IsA("RemoteEvent") then
            event:FireClient(player, MissionService.GetState(player))
        end
    end

    if immediate then
        send()
        return
    end

    if pendingPush[player.UserId] then
        return
    end
    pendingPush[player.UserId] = true
    task.delay(0.75, send)
end

function MissionService.InitializePlayer(player)
    local deadline = os.clock() + 30
    while player.Parent and not PlayerData.Get(player) and os.clock() < deadline do
        task.wait(0.25)
    end

    local data = ensurePlayerData(player)
    if not data then
        warn("[GachaLegends Missions] PlayerData did not load for " .. player.Name)
        return false
    end

    local now = os.time()
    local active = ensureSeasonAndPeriods(data, now)
    if active then
        PlayerData.Save(player)
    end
    pushState(player, true)
    return true
end

function MissionService.GetState(player)
    local data = ensurePlayerData(player)
    if not data then
        return {Success = false, Error = "PlayerDataNotLoaded"}
    end

    local active, status, periods = ensureSeasonAndPeriods(data, os.time())
    return buildState(data, active, status, periods)
end

-- Trusted gameplay-server API. Call only after the server confirms an event.
-- objectiveType must be one of the configured mission objective types.
function MissionService.RecordProgress(player, objectiveType, amount)
    if type(objectiveType) ~= "string" or objectiveType == ""
        or objectiveType == "MatchesCompleted" or not isSupportedObjective(objectiveType) then
        return false, "InvalidObjectiveType"
    end

    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 or amount > MAX_PROGRESS_PER_EVENT then
        return false, "InvalidProgressAmount"
    end

    local data = ensurePlayerData(player)
    if not data then
        return false, "PlayerDataNotLoaded"
    end

    local active, status, periods = ensureSeasonAndPeriods(data, os.time())
    if not active then
        return false, status
    end

    applyObjective(data, objectiveType, amount, periods)
    pushState(player, false)
    return true
end

-- Trusted match-server API. matchId must be a unique server-generated ID
-- for a match that has genuinely ended. This also updates match missions.
function MissionService.RecordMatchCompletion(player, matchId)
    if type(matchId) ~= "string" or #matchId < 1 or #matchId > 128 then
        return false, "InvalidMatchId"
    end

    local data = ensurePlayerData(player)
    if not data then
        return false, "PlayerDataNotLoaded"
    end

    local active, status, periods = ensureSeasonAndPeriods(data, os.time())
    if not active then
        return false, status
    end

    local rewards = data.MissionState.MatchRewards
    if rewards.MatchIds[matchId] then
        return false, "MatchAlreadyRecorded"
    end

    local oldMissionState = deepCopy(data.MissionState)
    local oldBattlePass = deepCopy(data.BattlePass)

    rewards.MatchIds[matchId] = true
    applyObjective(data, "MatchesCompleted", 1, periods)

    local limit = math.max(0, math.floor(tonumber(Config.MatchCompletion.DailyRewardLimit) or 4))
    local xpGranted = 0
    if rewards.Count < limit then
        rewards.Count += 1
        xpGranted = addBattlePassXP(data, Config.MatchCompletion.BPExpPerMatch)
    end

    if not PlayerData.Save(player) then
        data.MissionState = oldMissionState
        data.BattlePass = oldBattlePass
        return false, "SaveFailed"
    end

    pushState(player, true)
    return true, {
        BPExpGranted = xpGranted,
        RewardedMatchesToday = rewards.Count,
        DailyLimit = limit,
    }
end

function MissionService.ClaimMission(player, category, missionId)
    if type(category) ~= "string" or type(missionId) ~= "string" then
        return {Success = false, Error = "InvalidRequest"}
    end

    local definition = findMission(category, missionId)
    if not definition then
        return {Success = false, Error = "MissionNotFound"}
    end

    local data = ensurePlayerData(player)
    if not data then
        return {Success = false, Error = "PlayerDataNotLoaded"}
    end

    local active, status, periods = ensureSeasonAndPeriods(data, os.time())
    if not active then
        return {Success = false, Error = status}
    end

    if category == "Weekly" and not periods.WeeklyAvailable then
        return {Success = false, Error = "WeeklyPeriodUnavailable"}
    end

    local bucket = data.MissionState[category]
    if type(bucket) ~= "table" then
        return {Success = false, Error = "InvalidMissionCategory"}
    end

    if bucket.Claimed[missionId] == true then
        return {Success = false, Error = "AlreadyClaimed"}
    end

    if category == "Daily" and missionId == "D_BONUS" then
        for _, daily in ipairs(Config.Individual.Daily) do
            if bucket.Claimed[daily.Id] ~= true then
                return {Success = false, Error = "DailyMissionsNotAllClaimed"}
            end
        end
    else
        local current = math.max(0, math.floor(tonumber(bucket.Progress[missionId]) or 0))
        if current < (tonumber(definition.Target) or math.huge) then
            return {Success = false, Error = "MissionNotComplete"}
        end
    end

    local oldMissionState = deepCopy(data.MissionState)
    local oldBattlePass = deepCopy(data.BattlePass)

    bucket.Claimed[missionId] = true
    local xpGranted = addBattlePassXP(data, definition.BPExp)

    if not PlayerData.Save(player) then
        data.MissionState = oldMissionState
        data.BattlePass = oldBattlePass
        return {Success = false, Error = "SaveFailed"}
    end

    local state = MissionService.GetState(player)
    pushState(player, true)

    return {
        Success = true,
        BPExpGranted = xpGranted,
        State = state,
    }
end

-- Premium ownership must be granted by a trusted purchase/entitlement service.
-- There is deliberately no client remote for this method.
function MissionService.SetPremiumOwnership(player, ownsPremium)
    local data = ensurePlayerData(player)
    if not data then
        return false, "PlayerDataNotLoaded"
    end

    local active, status = ensureSeasonAndPeriods(data, os.time())
    if not active then
        return false, status
    end

    -- Store direct Premium ownership separately. Effective Premium access is
    -- calculated as PremiumOwned OR UltimateOwned in the replicated state.
    data.BattlePass.PremiumOwned = ownsPremium == true
    if not PlayerData.Save(player) then
        return false, "SaveFailed"
    end
    pushState(player, true)
    return true
end

-- Ultimate is the highest entitlement: it grants both paid tracks.
-- This method must only be called by a trusted server purchase/receipt handler.
function MissionService.SetUltimateOwnership(player, ownsUltimate)
    local data = ensurePlayerData(player)
    if not data then
        return false, "PlayerDataNotLoaded"
    end

    local active, status = ensureSeasonAndPeriods(data, os.time())
    if not active then
        return false, status
    end

    -- Do not write PremiumOwned here: Ultimate grants Premium access through
    -- the effective entitlement calculation, without converting it to a
    -- separate Premium purchase.

    if not PlayerData.Save(player) then
        return false, "SaveFailed"
    end
    pushState(player, true)
    return true
end

return MissionService
