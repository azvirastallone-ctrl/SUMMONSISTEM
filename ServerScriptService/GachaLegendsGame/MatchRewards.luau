-- GACHA LEGENDS - MATCH REWARDS
-- ServerScriptService > GachaLegendsGame > MatchRewards (ModuleScript)

local Players = game:GetService("Players")
local PlayerData = require(game:GetService("ServerScriptService"):WaitForChild("StellarServer"):WaitForChild("PlayerData"))
local MissionService = require(game:GetService("ServerScriptService"):WaitForChild("StellarServer"):WaitForChild("MissionService"))

local MatchRewards = {}

function MatchRewards.Grant(match, outcome, config)
    local definition = config.Rewards[outcome]
    if type(definition) ~= "table" then
        return false, "RewardTableMissing"
    end

    local results = {}
    for _, player in ipairs(match.Players) do
        if player.Parent == Players then
            local data = PlayerData.Get(player)
            if not data or data.Loaded ~= true then
                results[player.UserId] = {Success = false, Error = "DataNotLoaded"}
            else
                local oro = math.max(0, math.floor(tonumber(definition.Oro) or 0))
                local oldOro = tonumber(data.Oro) or 0
                data.Oro = oldOro + oro
                if not PlayerData.Save(player) then
                    data.Oro = oldOro
                    results[player.UserId] = {Success = false, Error = "SaveFailed"}
                else
                    local missionOk, missionResult = MissionService.RecordMatchCompletion(player, match.Id)
                    results[player.UserId] = {
                        Success = true,
                        OroGranted = oro,
                        MissionRecorded = missionOk == true,
                        MissionResult = missionResult,
                    }
                end
            end
        end
    end

    return true, results
end

return MatchRewards
