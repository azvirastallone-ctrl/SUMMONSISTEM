-- GACHA LEGENDS - PROFILE SUMMARY SERVICE
-- ServerScriptService > StellarServer > ProfileService

local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local ProfileService = {}

local function countOwned(source)
    local total = 0
    if type(source) == "table" then
        for _, amount in pairs(source) do
            if type(amount) == "number" then
                total += math.max(0, math.floor(amount))
            elseif amount == true then
                total += 1
            end
        end
    end
    return total
end

function ProfileService.GetSummary(player)
    local data = PlayerData.Get(player)
    if not data or data.Loaded ~= true then
        return {Success = false, Error = "DataNotLoaded"}
    end

    return {
        Success = true,
        Username = player.Name,
        DisplayName = player.DisplayName,
        Level = math.max(1, math.floor(tonumber(data.PlayerLevel) or 1)),
        Experience = math.max(0, math.floor(tonumber(data.PlayerExperience) or 0)),
        ExperienceToNext = math.max(1, math.floor(tonumber(data.PlayerExperienceToNext) or 1000)),
        CharactersOwned = countOwned(data.Characters),
        WeaponsOwned = countOwned(data.Weapons),
        SkinsOwned = countOwned(data.UnlockedSkins),
        Oro = math.max(0, math.floor(tonumber(data.Oro) or 0)),
        Azuras = math.max(0, math.floor(tonumber(data.Azuras) or 0)),
    }
end

return ProfileService
