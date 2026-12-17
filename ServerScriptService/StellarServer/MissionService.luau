--========================================================
-- GACHA LEGENDS - QUEST BOARD SERVICE
-- Server-authoritative rotating guild quest board.
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerFolder = script.Parent
local PlayerData = require(ServerFolder:WaitForChild("PlayerData"))
local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("MissionConfig"))
local BattlePassConfig = require(Shared:WaitForChild("Config"):WaitForChild("BattlePassConfig"))

local MissionService = {}
local MAX_PROGRESS_PER_EVENT = 5000
local SECONDS_PER_DAY = 86400
local ROTATION_SECONDS = Config.Board.RotationSeconds
local CONTRACT_SECONDS = Config.Board.ContractDurationSeconds or 7200
local QUESTS_BY_ID = {}

for _, listName in ipairs({"Board", "Milestones"}) do
    for _, definition in ipairs(Config.Individual[listName]) do
        QUESTS_BY_ID[definition.Id] = definition
    end
end

local function deepCopy(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for key, child in pairs(value) do copy[key] = deepCopy(child) end
    return copy
end

local function ensureTable(parent, key)
    if type(parent[key]) ~= "table" then parent[key] = {} end
    return parent[key]
end

local function ensurePlayerData(player)
    local data = PlayerData.Get(player)
    if not data or data.Loaded ~= true then return nil end

    local missionState = ensureTable(data, "MissionState")
    local battlePass = ensureTable(data, "BattlePass")
    ensureTable(missionState, "Milestones")
    ensureTable(missionState.Milestones, "Progress")
    ensureTable(missionState.Milestones, "Claimed")
    ensureTable(missionState, "MatchRewards")
    ensureTable(missionState.MatchRewards, "MatchIds")
    ensureTable(missionState, "Board")
    ensureTable(missionState.Board, "Accepted")
    ensureTable(missionState.Board, "Progress")
    ensureTable(missionState.Board, "Claimed")

    ensureTable(battlePass, "ClaimedRewards")
    ensureTable(battlePass.ClaimedRewards, "F2P")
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
    if startUnix <= 0 then return false, "SeasonNotConfigured", startUnix, 0 end
    if now < startUnix then return false, "SeasonNotStarted", startUnix, startUnix + durationDays * SECONDS_PER_DAY end
    local endUnix = startUnix + durationDays * SECONDS_PER_DAY
    if now >= endUnix then return false, "SeasonEnded", startUnix, endUnix end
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
        Board = {PeriodKey = -1, Offers = {}, Accepted = {}, Progress = {}, Claimed = {}},
        Milestones = {Progress = {}, Claimed = {}},
        MatchRewards = {DayKey = -1, Count = 0, MatchIds = {}},
    }
end

local function generateOffers(periodKey)
    local catalog = Config.Individual.Board
    local indices = {}
    for i = 1, #catalog do indices[i] = i end
    local rng = Random.new((periodKey * 7919 + 104729) % 2147483647)
    for i = #indices, 2, -1 do
        local j = rng:NextInteger(1, i)
        indices[i], indices[j] = indices[j], indices[i]
    end
    local offers = {}
    for i = 1, math.min(Config.Board.OfferCount, #indices) do
        table.insert(offers, catalog[indices[i]].Id)
    end
    return offers
end

local function ensureSeasonAndPeriods(data, now)
    local active, status, startUnix, endUnix = getSeasonWindow(now)
    if not active then return false, status, nil end

    if data.BattlePass.SeasonId ~= Config.Season.Id
        or data.MissionState.SeasonId ~= Config.Season.Id then
        resetSeasonData(data)
    end

    local board = data.MissionState.Board
    for id, accepted in pairs(board.Accepted) do
        if type(accepted) == "table" and tonumber(accepted.ExpiresAt) and now >= accepted.ExpiresAt then
            board.Accepted[id], board.Progress[id], board.Claimed[id] = nil, nil, nil
        elseif accepted == true then
            board.Accepted[id] = {AcceptedAt = now, ExpiresAt = now + CONTRACT_SECONDS}
        end
    end
    local periodKey = math.floor(now / ROTATION_SECONDS)
    if board.PeriodKey ~= periodKey then
        board.PeriodKey = periodKey
        board.Offers = generateOffers(periodKey)
        local activeProgress, activeClaimed = {}, {}
        for id, accepted in pairs(board.Accepted) do
            if type(accepted) == "table" then
                activeProgress[id] = board.Progress[id] or 0
                if board.Claimed[id] == true then activeClaimed[id] = true end
            end
        end
        board.Progress, board.Claimed = activeProgress, activeClaimed
    elseif type(board.Offers) ~= "table" or #board.Offers ~= Config.Board.OfferCount then
        board.Offers = generateOffers(periodKey)
    end

    local dayKey = math.floor(now / SECONDS_PER_DAY)
    if data.MissionState.MatchRewards.DayKey ~= dayKey then
        data.MissionState.MatchRewards = {DayKey = dayKey, Count = 0, MatchIds = {}}
    end

    return true, "Active", {
        StartUnix = startUnix,
        EndUnix = endUnix,
        BoardPeriodKey = periodKey,
        BoardEndsAt = (periodKey + 1) * ROTATION_SECONDS,
        SeasonDay = math.floor((now - startUnix) / SECONDS_PER_DAY) + 1,
    }
end

local function addBattlePassXP(data, amount)
    local cap = tonumber(BattlePassConfig.Season.TotalBPExpForLevel100)
        or tonumber(Config.Progression.TotalBPExpForLevel100) or 215028
    local current = math.max(0, math.floor(tonumber(data.BattlePass.XP) or 0))
    local granted = math.min(math.max(0, math.floor(tonumber(amount) or 0)), math.max(0, cap - current))
    data.BattlePass.XP = current + granted
    return granted
end

local function countAccepted(board)
    local count = 0
    for id, accepted in pairs(board.Accepted) do
        if type(accepted) == "table" and board.Claimed[id] ~= true
            and (tonumber(accepted.ExpiresAt) or 0) > os.time() then count += 1 end
    end
    return count
end

local function buildState(data, active, seasonStatus, periods)
    local xp = math.max(0, math.floor(tonumber(data.BattlePass.XP) or 0))
    local level, xpIntoLevel, xpForNext = BattlePassConfig.GetLevelFromXP(xp)
    local board = data.MissionState.Board
    local offers = {}
    for _, id in ipairs(board.Offers or {}) do
        local definition = QUESTS_BY_ID[id]
        if definition then
            local offer = deepCopy(definition)
            local star = math.clamp(math.floor(tonumber(offer.Star) or 1), 1, 5)
            local currency = Config.Rewards.Currency[star]
            local dropPool = Config.Rewards.BonusDrops[star] or {}
            local totalWeight = 0
            for _, drop in ipairs(dropPool) do totalWeight += math.max(0, tonumber(drop.Weight) or 0) end
            local dropSummary = {}
            for _, drop in ipairs(dropPool) do
                local chance = totalWeight > 0 and math.floor((drop.Weight / totalWeight) * 100 + 0.5) or 0
                table.insert(dropSummary, tostring(drop.Name) .. " " .. tostring(chance) .. "%")
            end
            offer.RewardPreview = {OroMin = currency.Oro.Min, OroMax = currency.Oro.Max,
                AzurasMin = currency.Azuras.Min, AzurasMax = currency.Azuras.Max,
                BonusDropChance = Config.Rewards.BonusDropChance[star] or 0,
                DropSummary = table.concat(dropSummary, "  /  ")}
            table.insert(offers, offer)
        end
    end
    return {
        Success = true,
        SeasonId = Config.Season.Id,
        SeasonConfigured = (tonumber(Config.Season.StartUnix) or 0) > 0,
        SeasonActive = active,
        SeasonStatus = seasonStatus,
        SeasonDay = periods and periods.SeasonDay or 0,
        SeasonEndsAt = periods and periods.EndUnix or 0,
        ServerTime = os.time(),
        Board = {
            PeriodKey = board.PeriodKey,
            Offers = offers,
            Accepted = deepCopy(board.Accepted),
            Progress = deepCopy(board.Progress),
            Claimed = deepCopy(board.Claimed),
            SlotsUsed = countAccepted(board),
            MaxAccepted = Config.Board.MaxAccepted,
            EndsAt = periods and periods.BoardEndsAt or 0,
            RotationSeconds = ROTATION_SECONDS,
            ContractDurationSeconds = CONTRACT_SECONDS,
            ActiveContracts = (function()
                local activeContracts = {}
                for id, accepted in pairs(board.Accepted) do
                    local definition = QUESTS_BY_ID[id]
                    if type(accepted) == "table" and definition and board.Claimed[id] ~= true then
                        local entry = deepCopy(definition)
                        local star = math.clamp(math.floor(tonumber(entry.Star) or 1), 1, 5)
                        local currency = Config.Rewards.Currency[star]
                        local dropPool = Config.Rewards.BonusDrops[star] or {}
                        local totalWeight = 0
                        for _, drop in ipairs(dropPool) do totalWeight += math.max(0, tonumber(drop.Weight) or 0) end
                        local dropSummary = {}
                        for _, drop in ipairs(dropPool) do
                            local chance = totalWeight > 0 and math.floor((drop.Weight / totalWeight) * 100 + 0.5) or 0
                            table.insert(dropSummary, tostring(drop.Name) .. " " .. tostring(chance) .. "%")
                        end
                        entry.RewardPreview = {OroMin = currency.Oro.Min, OroMax = currency.Oro.Max,
                            AzurasMin = currency.Azuras.Min, AzurasMax = currency.Azuras.Max,
                            BonusDropChance = Config.Rewards.BonusDropChance[star] or 0,
                            DropSummary = table.concat(dropSummary, "  /  ")}
                        entry.AcceptedAt, entry.ExpiresAt = accepted.AcceptedAt, accepted.ExpiresAt
                        table.insert(activeContracts, entry)
                    end
                end
                return activeContracts
            end)(),
        },
        Milestones = {
            Progress = deepCopy(data.MissionState.Milestones.Progress),
            Claimed = deepCopy(data.MissionState.Milestones.Claimed),
            Definitions = deepCopy(Config.Individual.Milestones),
        },
        MatchRewards = {
            Count = data.MissionState.MatchRewards.Count or 0,
            DailyLimit = Config.MatchCompletion.DailyRewardLimit,
            BPExpPerMatch = Config.MatchCompletion.BPExpPerMatch,
        },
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
    }
end

local pendingPush = {}
local function pushState(player, immediate)
    local function send()
        pendingPush[player.UserId] = nil
        if not player.Parent then return end
        local remotes = Shared:FindFirstChild("Remotes")
        local event = remotes and remotes:FindFirstChild("MissionStateUpdated")
        if event and event:IsA("RemoteEvent") then event:FireClient(player, MissionService.GetState(player)) end
    end
    if immediate then send(); return end
    if pendingPush[player.UserId] then return end
    pendingPush[player.UserId] = true
    task.delay(0.75, send)
end

function MissionService.InitializePlayer(player)
    local deadline = os.clock() + 30
    while player.Parent and not PlayerData.Get(player) and os.clock() < deadline do task.wait(0.25) end
    local data = ensurePlayerData(player)
    if not data then warn("[GachaLegends Missions] PlayerData did not load for " .. player.Name); return false end
    local active = ensureSeasonAndPeriods(data, os.time())
    if active then PlayerData.Save(player) end
    pushState(player, true)
    return true
end

function MissionService.GetState(player)
    local data = ensurePlayerData(player)
    if not data then return {Success = false, Error = "PlayerDataNotLoaded"} end
    local active, status, periods = ensureSeasonAndPeriods(data, os.time())
    return buildState(data, active, status, periods)
end

local function applyObjective(data, objectiveType, amount)
    local board = data.MissionState.Board
    for id, accepted in pairs(board.Accepted) do
        local definition = QUESTS_BY_ID[id]
        if type(accepted) == "table" and (tonumber(accepted.ExpiresAt) or 0) > os.time()
            and board.Claimed[id] ~= true and definition
            and definition.Category == "Board" and definition.ObjectiveType == objectiveType then
            local current = math.max(0, math.floor(tonumber(board.Progress[id]) or 0))
            board.Progress[id] = math.min(definition.Target, current + amount)
        end
    end
    local milestones = data.MissionState.Milestones
    for _, definition in ipairs(Config.Individual.Milestones) do
        if definition.ObjectiveType == objectiveType then
            local current = math.max(0, math.floor(tonumber(milestones.Progress[definition.Id]) or 0))
            milestones.Progress[definition.Id] = math.min(definition.Target, current + amount)
        end
    end
end

function MissionService.RecordProgress(player, objectiveType, amount)
    if type(objectiveType) ~= "string" or objectiveType == "" or objectiveType == "MatchesCompleted" then
        return false, "InvalidObjectiveType"
    end
    local supported = false
    for _, definition in pairs(QUESTS_BY_ID) do
        if definition.ObjectiveType == objectiveType then supported = true; break end
    end
    if not supported then return false, "InvalidObjectiveType" end
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 or amount > MAX_PROGRESS_PER_EVENT then return false, "InvalidProgressAmount" end
    local data = ensurePlayerData(player)
    if not data then return false, "PlayerDataNotLoaded" end
    local active, status = ensureSeasonAndPeriods(data, os.time())
    if not active then return false, status end
    applyObjective(data, objectiveType, amount)
    pushState(player, false)
    return true
end

function MissionService.RecordMatchCompletion(player, matchId)
    if type(matchId) ~= "string" or #matchId < 1 or #matchId > 128 then return false, "InvalidMatchId" end
    local data = ensurePlayerData(player)
    if not data then return false, "PlayerDataNotLoaded" end
    local active, status = ensureSeasonAndPeriods(data, os.time())
    if not active then return false, status end
    local rewards = data.MissionState.MatchRewards
    if rewards.MatchIds[matchId] then return false, "MatchAlreadyRecorded" end

    local oldMissionState = deepCopy(data.MissionState)
    local oldBattlePass = deepCopy(data.BattlePass)
    rewards.MatchIds[matchId] = true
    applyObjective(data, "MatchesCompleted", 1)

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
    return true, {BPExpGranted = xpGranted, RewardedMatchesToday = rewards.Count, DailyLimit = limit}
end

function MissionService.AcceptMission(player, missionId)
    if type(missionId) ~= "string" then return {Success = false, Error = "InvalidRequest"} end
    local data = ensurePlayerData(player)
    if not data then return {Success = false, Error = "PlayerDataNotLoaded"} end
    local active, status = ensureSeasonAndPeriods(data, os.time())
    if not active then return {Success = false, Error = status} end
    local board = data.MissionState.Board
    local isOffer = false
    for _, id in ipairs(board.Offers) do if id == missionId then isOffer = true; break end end
    if not isOffer or not QUESTS_BY_ID[missionId] then return {Success = false, Error = "QuestNotOnBoard"} end
    if board.Claimed[missionId] == true then return {Success = false, Error = "AlreadyClaimed"} end
    if type(board.Accepted[missionId]) == "table" then return {Success = false, Error = "AlreadyAccepted"} end
    if countAccepted(board) >= Config.Board.MaxAccepted then return {Success = false, Error = "QuestSlotsFull"} end

    local old = deepCopy(board)
    local acceptedAt = os.time()
    board.Accepted[missionId] = {AcceptedAt = acceptedAt, ExpiresAt = acceptedAt + CONTRACT_SECONDS}
    board.Progress[missionId] = 0
    if not PlayerData.Save(player) then
        data.MissionState.Board = old
        return {Success = false, Error = "SaveFailed"}
    end
    local state = MissionService.GetState(player)
    pushState(player, true)
    return {Success = true, State = state}
end

function MissionService.ClaimMission(player, category, missionId)
    if type(category) ~= "string" or type(missionId) ~= "string" then return {Success = false, Error = "InvalidRequest"} end
    local data = ensurePlayerData(player)
    if not data then return {Success = false, Error = "PlayerDataNotLoaded"} end
    local active, status = ensureSeasonAndPeriods(data, os.time())
    if not active then return {Success = false, Error = status} end

    local definition = QUESTS_BY_ID[missionId]
    if not definition or definition.Category ~= category then return {Success = false, Error = "QuestNotFound"} end
    local bucket
    if category == "Board" then
        bucket = data.MissionState.Board
        local accepted = bucket.Accepted[missionId]
        if type(accepted) ~= "table" then return {Success = false, Error = "QuestNotAccepted"} end
        if (tonumber(accepted.ExpiresAt) or 0) <= os.time() then
            bucket.Accepted[missionId], bucket.Progress[missionId] = nil, nil
            PlayerData.Save(player)
            pushState(player, true)
            return {Success = false, Error = "ContractExpired"}
        end
    elseif category == "Milestones" then
        bucket = data.MissionState.Milestones
    else
        return {Success = false, Error = "InvalidMissionCategory"}
    end
    if bucket.Claimed[missionId] == true then return {Success = false, Error = "AlreadyClaimed"} end
    local current = math.max(0, math.floor(tonumber(bucket.Progress[missionId]) or 0))
    if current < definition.Target then return {Success = false, Error = "MissionNotComplete"} end

    local oldMissionState = deepCopy(data.MissionState)
    local oldBattlePass = deepCopy(data.BattlePass)
    bucket.Claimed[missionId] = true
    if category == "Board" then bucket.Accepted[missionId] = nil end
    local xpGranted, rewardResult = 0, nil
    if category == "Board" then
        local star = math.clamp(math.floor(tonumber(definition.Star) or 1), 1, 5)
        local currency, drops = Config.Rewards.Currency[star], Config.Rewards.BonusDrops[star] or {}
        local function rollRange(range) return math.random(math.floor(range.Min), math.floor(range.Max)) end
        local oro, azuras = rollRange(currency.Oro), rollRange(currency.Azuras)
        local totalWeight = 0
        for _, drop in ipairs(drops) do totalWeight += math.max(0, tonumber(drop.Weight) or 0) end
        local roll, selected, running = math.random() * math.max(1, totalWeight), nil, 0
        for _, drop in ipairs(drops) do
            running += math.max(0, tonumber(drop.Weight) or 0)
            if roll <= running then selected = drop; break end
        end
        if math.random(1, 100) > (Config.Rewards.BonusDropChance[star] or 0) then selected = nil end
        local itemAmount = selected and rollRange(selected) or 0
        local oldOro, oldAzuras, oldInventory = tonumber(data.Oro) or 0, tonumber(data.Azuras) or 0, deepCopy(data.Inventory or {})
        data.Oro, data.Azuras = oldOro + oro, oldAzuras + azuras
        data.Inventory = type(data.Inventory) == "table" and data.Inventory or {}
        if selected then data.Inventory[selected.Item] = (tonumber(data.Inventory[selected.Item]) or 0) + itemAmount end
        xpGranted = addBattlePassXP(data, definition.BPExp)
        rewardResult = {BPExp = definition.BPExp, Oro = oro, Azuras = azuras, BonusItem = selected and selected.Name or nil, BonusAmount = itemAmount, Star = star}
        if not PlayerData.Save(player) then
            data.Oro, data.Azuras, data.Inventory = oldOro, oldAzuras, oldInventory
            data.MissionState, data.BattlePass = oldMissionState, oldBattlePass
            return {Success = false, Error = "SaveFailed"}
        end
        local leaderstats = player:FindFirstChild("leaderstats")
        local azurasValue = leaderstats and leaderstats:FindFirstChild("Azuras")
        if azurasValue then azurasValue.Value = data.Azuras end
    else
        xpGranted = addBattlePassXP(data, definition.BPExp)
        if not PlayerData.Save(player) then
            data.MissionState, data.BattlePass = oldMissionState, oldBattlePass
            return {Success = false, Error = "SaveFailed"}
        end
    end
    local state = MissionService.GetState(player)
    pushState(player, true)
    return {Success = true, BPExpGranted = xpGranted, Rewards = rewardResult, State = state}
end

function MissionService.SetPremiumOwnership(player, ownsPremium)
    local data = ensurePlayerData(player)
    if not data then return false, "PlayerDataNotLoaded" end
    local active, status = ensureSeasonAndPeriods(data, os.time())
    if not active then return false, status end
    local previous = data.BattlePass.PremiumOwned
    data.BattlePass.PremiumOwned = ownsPremium == true
    if not PlayerData.Save(player) then data.BattlePass.PremiumOwned = previous; return false, "SaveFailed" end
    pushState(player, true)
    return true
end

function MissionService.SetUltimateOwnership(player, ownsUltimate)
    local data = ensurePlayerData(player)
    if not data then return false, "PlayerDataNotLoaded" end
    local active, status = ensureSeasonAndPeriods(data, os.time())
    if not active then return false, status end
    local previous = data.BattlePass.UltimateOwned
    data.BattlePass.UltimateOwned = ownsUltimate == true
    if not PlayerData.Save(player) then data.BattlePass.UltimateOwned = previous; return false, "SaveFailed" end
    pushState(player, true)
    return true
end

return MissionService
