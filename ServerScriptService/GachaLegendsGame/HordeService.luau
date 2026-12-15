-- GACHA LEGENDS - CONTINUOUS HORDE SERVICE
-- ServerScriptService > GachaLegendsGame > HordeService (ModuleScript)
--
-- Each horde has a fixed 180-second continuous spawn window. Common enemies,
-- elites and minibosses are selected randomly using relative SpawnWeight values.
-- A HordeBoss is spawned after each non-final horde; the FinalBoss is spawned
-- after the final horde. The next horde begins only after its boss and remaining
-- enemies have been defeated.

local Players = game:GetService("Players")
local MissionService = require(game:GetService("ServerScriptService"):WaitForChild("StellarServer"):WaitForChild("MissionService"))

local HordeService = {}

local RANDOM_CATEGORIES = {
    Common = true,
    Elite = true,
    MiniBoss = true,
}

local function getRandomPool(config)
    local pool = {}
    local totalWeight = 0

    for enemyKey, definition in pairs(config.Enemies or {}) do
        if type(definition) == "table"
            and definition.Enabled == true
            and RANDOM_CATEGORIES[definition.Category] == true then
            local weight = math.max(0, tonumber(definition.SpawnWeight) or 0)
            if weight > 0 then
                totalWeight += weight
                table.insert(pool, {Key = enemyKey, Weight = weight})
            end
        end
    end

    return pool, totalWeight
end

local function chooseRandomEnemy(pool, totalWeight)
    if totalWeight <= 0 then return nil end
    local roll = math.random() * totalWeight
    local cursor = 0

    for _, entry in ipairs(pool) do
        cursor += entry.Weight
        if roll <= cursor then
            return entry.Key
        end
    end

    return pool[#pool] and pool[#pool].Key or nil
end

local function spawnAndCheck(match, enemyKey, config, enemyService, activeEnemiesFolder)
    local ok, result = enemyService.Spawn(match, enemyKey, config, activeEnemiesFolder)
    if not ok then
        warn("[GachaLegendsGame] Horde enemy spawn failed:", result, enemyKey)
        return false, "EnemySpawnFailed:" .. tostring(result)
    end
    return true
end

local function waitForHordeBoss(match, bossKey, config, enemyService, activeEnemiesFolder, onState)
    local ok, reason = spawnAndCheck(match, bossKey, config, enemyService, activeEnemiesFolder)
    if not ok then return "Aborted", reason end
    if onState then onState(match) end

    while match.State == "Running" and match.BaseHealth > 0 and match.AliveEnemies > 0 do
        if onState then onState(match) end
        task.wait(0.25)
    end

    if match.BaseHealth <= 0 then return "Defeat", "BaseDestroyed" end
    if match.State ~= "Running" then return "Aborted", "MatchStopped" end
    return "Cleared"
end

function HordeService.Validate(mapConfig, config, enemyFolder)
    local hordeCount = math.floor(tonumber(mapConfig.HordeCount) or 0)
    if hordeCount < 1 then return false, "HordeCountNotConfigured" end

    local duration = tonumber(config.HordeDurationSeconds) or 0
    local interval = tonumber(config.HordeSpawnIntervalSeconds) or 0
    if duration ~= 180 then return false, "HordeDurationMustBe180Seconds" end
    if interval <= 0 then return false, "HordeSpawnIntervalInvalid" end

    local pool, totalWeight = getRandomPool(config)
    if #pool == 0 or totalWeight <= 0 then
        return false, "RandomEnemyPoolNotConfigured"
    end

    local function validateBoss(enemyKey, expectedCategory)
        if type(enemyKey) ~= "string" or enemyKey == "" then
            return false, expectedCategory .. "KeyNotConfigured"
        end
        local definition = config.Enemies[enemyKey]
        if type(definition) ~= "table" or definition.Enabled ~= true
            or definition.Category ~= expectedCategory then
            return false, expectedCategory .. "NotConfigured:" .. enemyKey
        end
        local modelName = definition.ModelName or enemyKey
        local model = enemyFolder:FindFirstChild(modelName)
        if not model or not model:IsA("Model") then
            return false, "EnemyModelMissing:" .. tostring(modelName)
        end
        if (tonumber(definition.Health) or 0) <= 0
            or (tonumber(definition.Speed) or 0) <= 0 then
            return false, "EnemyStatsInvalid:" .. enemyKey
        end
        return true
    end

    local hordeBossOk, hordeBossError = validateBoss(mapConfig.HordeBossKey, "HordeBoss")
    if not hordeBossOk then return false, hordeBossError end
    local finalBossOk, finalBossError = validateBoss(mapConfig.FinalBossKey, "FinalBoss")
    if not finalBossOk then return false, finalBossError end

    for _, entry in ipairs(pool) do
        local definition = config.Enemies[entry.Key]
        local modelName = definition.ModelName or entry.Key
        local model = enemyFolder:FindFirstChild(modelName)
        if not model or not model:IsA("Model") then
            return false, "EnemyModelMissing:" .. tostring(modelName)
        end
        if (tonumber(definition.Health) or 0) <= 0
            or (tonumber(definition.Speed) or 0) <= 0 then
            return false, "EnemyStatsInvalid:" .. tostring(entry.Key)
        end
    end

    return true
end

function HordeService.Run(match, config, enemyService, activeEnemiesFolder, onState)
    local hordeCount = math.floor(tonumber(match.MapConfig.HordeCount) or 0)
    local duration = 180
    local interval = math.max(0.05, tonumber(config.HordeSpawnIntervalSeconds) or 1)
    local pool, totalWeight = getRandomPool(config)

    if hordeCount < 1 or #pool == 0 or totalWeight <= 0 then
        return "Aborted", "HordeConfigurationIncomplete"
    end

    for hordeIndex = 1, hordeCount do
        if match.State ~= "Running" then return "Aborted", "MatchStopped" end
        if match.BaseHealth <= 0 then return "Defeat", "BaseDestroyed" end

        match.CurrentHorde = hordeIndex
        if onState then onState(match) end

        local deadline = os.clock() + duration
        match.HordeEndsAt = deadline
        while match.State == "Running" and match.BaseHealth > 0 and os.clock() < deadline do
            local enemyKey = chooseRandomEnemy(pool, totalWeight)
            if not enemyKey then return "Aborted", "RandomEnemyPoolEmpty" end

            local ok, reason = spawnAndCheck(match, enemyKey, config, enemyService, activeEnemiesFolder)
            if not ok then return "Aborted", reason end
            if onState then onState(match) end

            local remaining = deadline - os.clock()
            if remaining > 0 then task.wait(math.min(interval, remaining)) end
        end

        match.HordeEndsAt = nil
        if match.BaseHealth <= 0 then return "Defeat", "BaseDestroyed" end
        if match.State ~= "Running" then return "Aborted", "MatchStopped" end

        local bossKey = hordeIndex == hordeCount
            and match.MapConfig.FinalBossKey
            or match.MapConfig.HordeBossKey
        local bossCategory = hordeIndex == hordeCount and "FinalBoss" or "HordeBoss"
        local bossDefinition = config.Enemies[bossKey]
        if type(bossDefinition) ~= "table" or bossDefinition.Category ~= bossCategory then
            return "Aborted", "HordeBossConfigurationInvalid"
        end

        local bossOutcome, bossReason = waitForHordeBoss(
            match, bossKey, config, enemyService, activeEnemiesFolder, onState
        )
        if bossOutcome ~= "Cleared" then return bossOutcome, bossReason end

        for _, player in ipairs(match.Players) do
            if player.Parent == Players then
                MissionService.RecordProgress(player, "HordesCleared", 1)
            end
        end
        if onState then onState(match) end
    end

    return "Victory", "FinalBossDefeated"
end

return HordeService
