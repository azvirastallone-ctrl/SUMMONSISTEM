-- GACHA LEGENDS - REDEEM CODE SERVICE
-- ServerScriptService > StellarServer > CodeService (ModuleScript)
-- Only server-configured currency/ticket rewards are supported in this first pass.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local Config = require(ReplicatedStorage:WaitForChild("GachaLegendsUI"):WaitForChild("Config"):WaitForChild("CodeConfig"))

local CodeService = {}
local CURRENCY_FIELDS = {
    Azuras = true,
    Oro = true,
    Astralitas = true,
    Stardust = true,
    PremiumStardust = true,
}

local function normalize(code)
    if type(code) ~= "string" then return nil end
    local value = string.upper(string.gsub(code, "^%s*(.-)%s*$", "%1"))
    if #value < 3 or #value > (tonumber(Config.MaxCodeLength) or 32) then
        return nil
    end
    if not string.match(value, "^[A-Z0-9_%-]+$") then return nil end
    return value
end

function CodeService.Redeem(player, rawCode)
    if Config.Enabled ~= true then
        return {Success = false, Error = "CodesDisabled"}
    end

    local code = normalize(rawCode)
    if not code then
        return {Success = false, Error = "InvalidCodeFormat"}
    end

    local definition = Config.Codes[code]
    if type(definition) ~= "table" or definition.Enabled ~= true then
        return {Success = false, Error = "CodeNotFound"}
    end

    local expiresAt = math.floor(tonumber(definition.ExpiresAt) or 0)
    if expiresAt > 0 and os.time() >= expiresAt then
        return {Success = false, Error = "CodeExpired"}
    end

    local data = PlayerData.Get(player)
    if not data or data.Loaded ~= true then
        return {Success = false, Error = "DataNotLoaded"}
    end

    data.RedeemedCodes = type(data.RedeemedCodes) == "table" and data.RedeemedCodes or {}
    local previousCount = math.max(0, math.floor(tonumber(data.RedeemedCodes[code]) or 0))
    local limit = math.max(1, math.floor(tonumber(definition.MaxRedemptionsPerPlayer) or 1))
    if previousCount >= limit then
        return {Success = false, Error = "AlreadyRedeemed"}
    end

    local rewards = definition.Rewards
    if type(rewards) ~= "table" then
        return {Success = false, Error = "RewardCatalogInvalid"}
    end

    local validated = {}
    for key, amountValue in pairs(rewards) do
        if CURRENCY_FIELDS[key] then
            local amount = tonumber(amountValue)
            if not amount or amount <= 0 or amount > 1000000000 or amount ~= math.floor(amount) then
                return {Success = false, Error = "RewardAmountInvalid"}
            end
            validated[key] = amount
        elseif key == "Tickets" and type(amountValue) == "table" then
            validated.Tickets = {}
            for ticketKey, ticketAmountValue in pairs(amountValue) do
                local ticketAmount = tonumber(ticketAmountValue)
                if (ticketKey ~= "Golden" and ticketKey ~= "Blue")
                    or not ticketAmount or ticketAmount <= 0
                    or ticketAmount > 100000 or ticketAmount ~= math.floor(ticketAmount) then
                    return {Success = false, Error = "TicketRewardInvalid"}
                end
                validated.Tickets[ticketKey] = ticketAmount
            end
        else
            -- Never grant arbitrary inventory keys or asset IDs from config.
            return {Success = false, Error = "UnsupportedRewardType"}
        end
    end

    if next(validated) == nil then
        return {Success = false, Error = "EmptyReward"}
    end

    local snapshot = {
        RedeemedCount = previousCount,
        Tickets = {
            Golden = tonumber((data.Tickets or {}).Golden) or 0,
            Blue = tonumber((data.Tickets or {}).Blue) or 0,
        },
    }
    for key in pairs(CURRENCY_FIELDS) do
        snapshot[key] = tonumber(data[key]) or 0
    end

    for key, amount in pairs(validated) do
        if key == "Tickets" then
            data.Tickets = type(data.Tickets) == "table" and data.Tickets or {Golden = 0, Blue = 0}
            for ticketKey, ticketAmount in pairs(amount) do
                data.Tickets[ticketKey] = (tonumber(data.Tickets[ticketKey]) or 0) + ticketAmount
            end
        else
            data[key] = (tonumber(data[key]) or 0) + amount
        end
    end
    data.RedeemedCodes[code] = previousCount + 1

    if not PlayerData.Save(player) then
        for key in pairs(CURRENCY_FIELDS) do
            data[key] = snapshot[key]
        end
        data.Tickets = snapshot.Tickets
        data.RedeemedCodes[code] = previousCount > 0 and previousCount or nil
        return {Success = false, Error = "SaveFailed"}
    end

    local leaderstats = player:FindFirstChild("leaderstats")
    local azurasValue = leaderstats and leaderstats:FindFirstChild("Azuras")
    if azurasValue then azurasValue.Value = data.Azuras or 0 end

    return {Success = true, Code = code, Rewards = validated}
end

return CodeService
