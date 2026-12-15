-- GACHA LEGENDS - UNIT UPGRADE AND SELL SERVICE
-- ServerScriptService > GachaLegendsGame > UnitUpgradeService

local UnitUpgradeService = {}

local function findOwnedUnit(match, player, model)
    if typeof(model) ~= "Instance" or not model:IsA("Model") or not model.Parent
        or model:GetAttribute("MatchId") ~= match.Id
        or model:GetAttribute("OwnerUserId") ~= player.UserId then
        return false
    end
    for _, owned in ipairs(match.UnitsByPlayer[player.UserId] or {}) do
        if owned == model then return true end
    end
    return false
end

function UnitUpgradeService.Upgrade(player, match, model, config)
    if not match or match.State ~= "Running" or not findOwnedUnit(match, player, model) then
        return {Success = false, Error = "UnitNotOwned"}
    end

    local unitKey = model:GetAttribute("UnitKey")
    local definition = config.Units[unitKey]
    if type(definition) ~= "table" then return {Success = false, Error = "UnitNotConfigured"} end

    local currentLevel = math.max(1, math.floor(tonumber(model:GetAttribute("Level")) or 1))
    local nextLevel = currentLevel + 1
    local upgrade = type(definition.Upgrades) == "table" and definition.Upgrades[nextLevel] or nil
    if type(upgrade) ~= "table" then return {Success = false, Error = "MaxUnitLevel"} end

    local cost = tonumber(upgrade.Cost)
    local damage = tonumber(upgrade.Damage)
    local range = tonumber(upgrade.Range)
    local cooldown = tonumber(upgrade.Cooldown)
    if not cost or cost < 0 or cost ~= math.floor(cost)
        or not damage or damage <= 0
        or not range or range <= 0
        or not cooldown or cooldown <= 0 then
        return {Success = false, Error = "UpgradeNotConfigured"}
    end

    local balance = match.Coins[player.UserId] or 0
    if balance < cost then return {Success = false, Error = "InsufficientMatchCoins"} end

    match.Coins[player.UserId] = balance - cost
    model:SetAttribute("Level", nextLevel)
    model:SetAttribute("Damage", damage)
    model:SetAttribute("Range", range)
    model:SetAttribute("Cooldown", cooldown)
    model:SetAttribute("TotalCost", (tonumber(model:GetAttribute("TotalCost")) or 0) + cost)

    return {
        Success = true,
        Level = nextLevel,
        Coins = match.Coins[player.UserId],
        Damage = damage,
        Range = range,
        Cooldown = cooldown,
    }
end

function UnitUpgradeService.Sell(player, match, model, config)
    if not match or match.State ~= "Running" or not findOwnedUnit(match, player, model) then
        return {Success = false, Error = "UnitNotOwned"}
    end

    local invested = math.max(0, math.floor(tonumber(model:GetAttribute("TotalCost")) or 0))
    local refundRate = math.clamp(tonumber(config.SellRefundPercent) or 0, 0, 1)
    local refund = math.floor(invested * refundRate)
    match.Coins[player.UserId] = (match.Coins[player.UserId] or 0) + refund

    local ownerList = match.UnitsByPlayer[player.UserId]
    for index = #ownerList, 1, -1 do
        if ownerList[index] == model then table.remove(ownerList, index) break end
    end
    for index = #match.Units, 1, -1 do
        if match.Units[index] == model then table.remove(match.Units, index) break end
    end
    model:Destroy()

    return {Success = true, Refund = refund, Coins = match.Coins[player.UserId]}
end

return UnitUpgradeService
