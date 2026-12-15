-- GACHA LEGENDS - MATCH LIFECYCLE
-- ServerScriptService > GachaLegendsGame > MatchService (ModuleScript)

local HttpService = game:GetService("HttpService")

local MatchService = {}
local matches = {}
local playerMatches = {}

function MatchService.Create(player, mapKey, mapFolder, mapConfig, startingCoins)
    if not player or playerMatches[player] then
        return nil, "PlayerAlreadyInMatch"
    end
    if type(mapKey) ~= "string" or not mapFolder or type(mapConfig) ~= "table" then
        return nil, "InvalidMap"
    end

    local match = {
        Id = HttpService:GenerateGUID(false),
        MapKey = mapKey,
        MapFolder = mapFolder,
        MapConfig = mapConfig,
        State = "Preparing",
        Outcome = nil,
        Players = {player},
        PlayerByUserId = {[player.UserId] = player},
        Coins = {[player.UserId] = math.max(0, math.floor(tonumber(startingCoins) or 0))},
        Units = {},
        UnitsByPlayer = {[player.UserId] = {}},
        Enemies = {},
        AliveEnemies = 0,
        CurrentHorde = 0,
        TotalHordes = math.max(0, math.floor(tonumber(mapConfig.HordeCount) or 0)),
        BaseHealth = math.max(0, math.floor(tonumber(mapConfig.BaseHealth) or 0)),
        StartedAt = os.time(),
        EndedAt = nil,
    }

    matches[match.Id] = match
    playerMatches[player] = match
    return match
end

function MatchService.GetByPlayer(player)
    return playerMatches[player]
end

function MatchService.Get(matchId)
    return matches[matchId]
end

function MatchService.GetPublicState(match, player)
    if not match then return nil end
    return {
        Success = true,
        MatchId = match.Id,
        MapKey = match.MapKey,
        State = match.State,
        Outcome = match.Outcome,
        CurrentHorde = match.CurrentHorde,
        TotalHordes = match.TotalHordes,
        HordeTimeRemaining = match.HordeEndsAt and math.max(0, math.ceil(match.HordeEndsAt - os.clock())) or 0,
        BaseHealth = match.BaseHealth,
        Coins = match.Coins[player.UserId] or 0,
        UnitCount = #(match.UnitsByPlayer[player.UserId] or {}),
        UnitLimit = match.UnitLimit or 6,
    }
end

function MatchService.SetState(match, state)
    if not match or match.State == "Finished" or match.State == "Aborted" then
        return false
    end
    match.State = state
    return true
end

function MatchService.Finish(match, outcome)
    if not match or match.State == "Finished" or match.State == "Aborted" then
        return false
    end
    if outcome ~= "Victory" and outcome ~= "Defeat" and outcome ~= "Aborted" then
        return false
    end
    match.State = outcome == "Aborted" and "Aborted" or "Finished"
    match.HordeEndsAt = nil
    match.Outcome = outcome
    match.EndedAt = os.time()
    return true
end

function MatchService.Release(match)
    if not match then return end
    for _, player in ipairs(match.Players) do
        if playerMatches[player] == match then
            playerMatches[player] = nil
        end
    end
    matches[match.Id] = nil
end

function MatchService.RemovePlayer(player)
    local match = playerMatches[player]
    if not match then return nil end
    playerMatches[player] = nil
    match.PlayerByUserId[player.UserId] = nil
    match.Coins[player.UserId] = nil
    match.UnitsByPlayer[player.UserId] = nil
    for index, member in ipairs(match.Players) do
        if member == player then
            table.remove(match.Players, index)
            break
        end
    end
    if #match.Players == 0 then
        MatchService.Finish(match, "Aborted")
    end
    return match
end

return MatchService
