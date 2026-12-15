-- GACHA LEGENDS - UNIT PLACEMENT SERVICE
-- ServerScriptService > GachaLegendsGame > UnitPlacementService (ModuleScript)

local ServerStorage = game:GetService("ServerStorage")

local PlayerData = require(game:GetService("ServerScriptService"):WaitForChild("StellarServer"):WaitForChild("PlayerData"))
local MissionService = require(game:GetService("ServerScriptService"):WaitForChild("StellarServer"):WaitForChild("MissionService"))
local UnitCombatService = require(script.Parent:WaitForChild("UnitCombatService"))

local UnitPlacementService = {}

local function isInsideBuildArea(area, position)
    local localPosition = area.CFrame:PointToObjectSpace(position)
    local half = area.Size * 0.5
    return math.abs(localPosition.X) <= half.X
        and math.abs(localPosition.Z) <= half.Z
        and localPosition.Y >= -half.Y - 4
        and localPosition.Y <= half.Y + 16
end

local function isEquipped(data, characterKey)
    for _, equippedKey in pairs(data.EquippedTeam or {}) do
        if equippedKey == characterKey then return true end
    end
    return false
end

local function getPrimaryPart(model)
    if model.PrimaryPart then return model.PrimaryPart end
    local root = model:FindFirstChild("HumanoidRootPart", true)
    if root and root:IsA("BasePart") then
        model.PrimaryPart = root
        return root
    end
    local part = model:FindFirstChildWhichIsA("BasePart", true)
    if part then model.PrimaryPart = part end
    return part
end

function UnitPlacementService.Place(player, match, unitKey, position, config, activeFolder)
    if not player or not match or match.State ~= "Running" or match.PlayerByUserId[player.UserId] ~= player then
        return {Success = false, Error = "NoActiveMatch"}
    end
    if type(unitKey) ~= "string" or #unitKey > 64 or typeof(position) ~= "Vector3" then
        return {Success = false, Error = "InvalidRequest"}
    end

    local definition = config.Units[unitKey]
    if type(definition) ~= "table" or definition.Enabled ~= true then
        return {Success = false, Error = "UnitNotConfigured"}
    end

    local data = PlayerData.Get(player)
    local characterKey = definition.CharacterKey or unitKey
    if not data or data.Loaded ~= true then
        return {Success = false, Error = "DataNotLoaded"}
    end
    if (tonumber(data.Characters[characterKey]) or 0) < 1 then
        return {Success = false, Error = "UnitNotOwned"}
    end
    if not isEquipped(data, characterKey) then
        return {Success = false, Error = "UnitNotEquipped"}
    end

    local unitList = match.UnitsByPlayer[player.UserId] or {}
    match.UnitsByPlayer[player.UserId] = unitList
    if #unitList >= (tonumber(config.MaxUnitsPerPlayer) or 6) then
        return {Success = false, Error = "UnitLimitReached"}
    end

    local mapConfig = match.MapConfig
    local buildArea = match.MapFolder:FindFirstChild(mapConfig.BuildAreaPart)
    if not buildArea or not buildArea:IsA("BasePart") or not isInsideBuildArea(buildArea, position) then
        return {Success = false, Error = "OutsideBuildArea"}
    end

    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root or (root.Position - position).Magnitude > (tonumber(config.UnitPlacementDistance) or 160) then
        return {Success = false, Error = "PlacementTooFar"}
    end

    local minimumSpacing = math.max(0, tonumber(config.MinimumUnitSpacing) or 5)
    for _, existing in ipairs(unitList) do
        if existing and existing.Parent
            and (existing:GetPivot().Position - position).Magnitude < minimumSpacing then
            return {Success = false, Error = "PlacementTooClose"}
        end
    end

    local cost = math.max(0, math.floor(tonumber(definition.Cost) or 0))
    if (match.Coins[player.UserId] or 0) < cost then
        return {Success = false, Error = "InsufficientMatchCoins"}
    end

    local assetRoot = ServerStorage:FindFirstChild(config.ServerStorageAssetsFolder)
    local unitFolder = assetRoot and assetRoot:FindFirstChild("Units")
    local source = unitFolder and unitFolder:FindFirstChild(definition.ModelName or unitKey)
    if not source or not source:IsA("Model") then
        return {Success = false, Error = "UnitModelMissing"}
    end

    local model = source:Clone()
    local primary = getPrimaryPart(model)
    if not primary then
        model:Destroy()
        return {Success = false, Error = "UnitModelHasNoBasePart"}
    end

    model:SetAttribute("MatchId", match.Id)
    model:SetAttribute("OwnerUserId", player.UserId)
    model:SetAttribute("UnitKey", unitKey)
    model:SetAttribute("Level", 1)
    model:SetAttribute("TotalCost", cost)
    model:SetAttribute("Damage", math.max(0, tonumber(definition.Damage) or 0))
    model:SetAttribute("Range", math.max(0, tonumber(definition.Range) or 0))
    model:SetAttribute("Cooldown", math.max(0.1, tonumber(definition.Cooldown) or 1))
    for _, part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Anchored = true
            part.CanCollide = false
            part.CanTouch = false
        end
    end

    model:PivotTo(CFrame.new(position))
    model.Parent = activeFolder

    match.Coins[player.UserId] = (match.Coins[player.UserId] or 0) - cost
    table.insert(unitList, model)
    table.insert(match.Units, model)
    MissionService.RecordProgress(player, "UnitsDeployed", 1)
    UnitCombatService.Register(match, model, player, definition)

    return {Success = true, UnitKey = unitKey, UnitCount = #unitList, Coins = match.Coins[player.UserId]}
end

function UnitPlacementService.ClearMatch(match)
    if not match then return end
    for _, model in ipairs(match.Units) do
        if model and model.Parent then model:Destroy() end
    end
    table.clear(match.Units)
    for userId in pairs(match.UnitsByPlayer) do
        match.UnitsByPlayer[userId] = {}
    end
end

return UnitPlacementService
