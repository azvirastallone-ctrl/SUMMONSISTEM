-- GACHA LEGENDS - ENEMY SERVICE
-- ServerScriptService > GachaLegendsGame > EnemyService (ModuleScript)

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local MissionService = require(game:GetService("ServerScriptService"):WaitForChild("StellarServer"):WaitForChild("MissionService"))

local EnemyService = {}

local function getPrimaryPart(model)
    if model.PrimaryPart then return model.PrimaryPart end
    local root = model:FindFirstChild("HumanoidRootPart", true)
    if root and root:IsA("BasePart") then
        model.PrimaryPart = root
        return root
    end
    local first = model:FindFirstChildWhichIsA("BasePart", true)
    if first then model.PrimaryPart = first end
    return first
end

local function resolve(match, model, reachedBase)
    if not model or not model.Parent or model:GetAttribute("Resolved") then
        return
    end
    model:SetAttribute("Resolved", true)
    match.Enemies[model] = nil
    match.AliveEnemies = math.max(0, match.AliveEnemies - 1)

    if reachedBase then
        local damage = math.max(0, math.floor(tonumber(model:GetAttribute("BaseDamage")) or 0))
        match.BaseHealth = math.max(0, match.BaseHealth - damage)
    end
    model:Destroy()
end

local function getWaypoints(mapFolder, mapConfig)
    local pathFolder = mapFolder:FindFirstChild(mapConfig.EnemyPathFolder)
    if not pathFolder then return nil end
    local waypoints = {}
    for _, child in ipairs(pathFolder:GetChildren()) do
        if child:IsA("BasePart") then
            table.insert(waypoints, child)
        end
    end
    table.sort(waypoints, function(a, b)
        local an, bn = tonumber(a.Name), tonumber(b.Name)
        if an and bn then return an < bn end
        return a.Name < b.Name
    end)
    return waypoints
end

function EnemyService.Spawn(match, enemyKey, config, activeFolder)
    local definition = config.Enemies[enemyKey]
    if type(definition) ~= "table" or definition.Enabled ~= true then
        return false, "EnemyNotConfigured"
    end

    local spawnPart = match.MapFolder:FindFirstChild(match.MapConfig.EnemySpawnPart)
    local waypoints = getWaypoints(match.MapFolder, match.MapConfig)
    if not spawnPart or not spawnPart:IsA("BasePart") or not waypoints or #waypoints < 2 then
        return false, "EnemyPathNotReady"
    end

    local assets = ServerStorage:FindFirstChild(config.ServerStorageAssetsFolder)
    local enemyFolder = assets and assets:FindFirstChild("Enemies")
    local source = enemyFolder and enemyFolder:FindFirstChild(definition.ModelName or enemyKey)
    if not source or not source:IsA("Model") then
        return false, "EnemyModelMissing"
    end

    local model = source:Clone()
    local primary = getPrimaryPart(model)
    if not primary then
        model:Destroy()
        return false, "EnemyModelHasNoBasePart"
    end

    local health = math.max(1, tonumber(definition.Health) or 1)
    model:SetAttribute("EnemyKey", enemyKey)
    model:SetAttribute("EnemyCategory", definition.Category or "Unclassified")
    model:SetAttribute("MatchId", match.Id)
    model:SetAttribute("Health", health)
    model:SetAttribute("MaxHealth", health)
    model:SetAttribute("Speed", math.max(0.1, tonumber(definition.Speed) or 1))
    model:SetAttribute("BaseDamage", math.max(0, math.floor(tonumber(definition.BaseDamage) or 0)))
    model:SetAttribute("RewardCoins", math.max(0, math.floor(tonumber(definition.RewardCoins) or 0)))
    model:SetAttribute("Resolved", false)

    for _, part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Anchored = true
            part.CanCollide = false
            part.CanTouch = false
        end
    end

    model:PivotTo(spawnPart.CFrame)
    model.Parent = activeFolder
    match.Enemies[model] = true
    match.AliveEnemies += 1

    task.spawn(function()
        local points = {spawnPart.Position}
        for _, waypoint in ipairs(waypoints) do
            table.insert(points, waypoint.Position)
        end

        for index = 2, #points do
            local target = points[index]
            while model.Parent and not model:GetAttribute("Resolved") and match.State == "Running" do
                local pivot = model:GetPivot()
                local current = pivot.Position
                local delta = target - current
                local distance = delta.Magnitude
                if distance <= 0.12 then break end

                local dt = RunService.Heartbeat:Wait()
                local speed = math.max(0.1, tonumber(model:GetAttribute("Speed")) or 1)
                local step = math.min(distance, speed * dt)
                local nextPosition = current + delta.Unit * step
                model:PivotTo(CFrame.lookAt(nextPosition, nextPosition + delta.Unit))
            end
            if not model.Parent or model:GetAttribute("Resolved") or match.State ~= "Running" then
                return
            end
        end

        if model.Parent and match.State == "Running" then
            resolve(match, model, true)
        end
    end)

    return true, model
end

function EnemyService.Damage(match, model, amount, attackingPlayer)
    if not match or match.State ~= "Running" or not model or not model.Parent
        or model:GetAttribute("MatchId") ~= match.Id or model:GetAttribute("Resolved") then
        return false, "InvalidEnemy"
    end

    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false, "InvalidDamage" end

    local health = math.max(0, tonumber(model:GetAttribute("Health")) or 0)
    health = math.max(0, health - amount)
    model:SetAttribute("Health", health)

    if health <= 0 then
        local reward = math.max(0, math.floor(tonumber(model:GetAttribute("RewardCoins")) or 0))
        if attackingPlayer and match.Coins[attackingPlayer.UserId] ~= nil then
            match.Coins[attackingPlayer.UserId] += reward
            MissionService.RecordProgress(attackingPlayer, "EnemiesDefeated", 1)
        end
        resolve(match, model, false)
        return true, "Defeated"
    end
    return true, "Damaged"
end

function EnemyService.ClearMatch(match)
    if not match then return end
    for model in pairs(match.Enemies) do
        if model and model.Parent then model:Destroy() end
        match.Enemies[model] = nil
    end
    match.AliveEnemies = 0
end

return EnemyService
