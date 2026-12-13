-- GACHA LEGENDS - LEGACY ARCHIVE DATA CLIENT
-- ReplicatedStorage > GachaLegendsUI > Shared > ArchiveDataClient
--
-- Read-only client wrapper around the existing GetCharacterData RemoteFunction.
-- It does not create remotes, mutate player data or issue gameplay actions.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ArchiveDataClient = {}
local cachedData = nil
local cachedAt = 0
local CACHE_SECONDS = 2

function ArchiveDataClient.Fetch(forceRefresh)
    if not forceRefresh and cachedData and os.clock() - cachedAt < CACHE_SECONDS then
        return cachedData
    end

    local legacyFolder = ReplicatedStorage:FindFirstChild("StellarOdyssey")
    if not legacyFolder then
        return nil, "StellarOdyssey folder is missing."
    end

    local remote = legacyFolder:WaitForChild("GetCharacterData", 10)
    if not remote or not remote:IsA("RemoteFunction") then
        return nil, "GetCharacterData RemoteFunction is unavailable. Install CharactersServer."
    end

    local result
    for attempt = 1, 3 do
        local ok, response = pcall(function()
            return remote:InvokeServer()
        end)

        if not ok then
            return nil, "Could not contact the player data service: " .. tostring(response)
        end

        if type(response) == "table" and response.Success == true then
            result = response
            break
        end

        local reason = type(response) == "table" and (response.Error or response.Message) or nil
        if reason ~= "DataNotLoaded" or attempt == 3 then
            return nil, tostring(reason or "Player data is not ready.")
        end

        task.wait(0.5)
    end

    if not result then
        return nil, "Player data is not ready."
    end

    cachedData = result
    cachedAt = os.clock()
    return cachedData
end

function ArchiveDataClient.Clear()
    cachedData = nil
    cachedAt = 0
end

return ArchiveDataClient
