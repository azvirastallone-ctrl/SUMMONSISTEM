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

    local ok, result = pcall(function()
        return remote:InvokeServer()
    end)

    if not ok then
        return nil, "Could not contact the player data service: " .. tostring(result)
    end

    if type(result) ~= "table" or result.Success ~= true then
        local reason = type(result) == "table" and (result.Error or result.Message) or nil
        return nil, tostring(reason or "Player data is not ready.")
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
