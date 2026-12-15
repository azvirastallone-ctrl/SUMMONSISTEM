-- GACHA LEGENDS - TOWER DEFENSE MATCH CONFIG
-- ReplicatedStorage > GachaLegendsGame > Config > MatchConfig
--
-- Safe-by-default: the mode remains disabled until maps, units, enemy pools,
-- spawn weights, boss keys, rewards and Studio validation are complete.

local Config = {}

Config.Enabled = false
Config.DefaultMapKey = "Normal"
Config.WorldFolder = "GachaLegendsGame"
Config.MatchStartPart = "MatchStart"
Config.MatchStartDistance = 18
Config.ServerStorageAssetsFolder = "GachaLegendsAssets"
Config.ActiveUnitsFolder = "ActiveUnits"
Config.ActiveEnemiesFolder = "ActiveEnemies"
Config.MaxUnitsPerPlayer = 6
Config.StartingCoins = 0
Config.MinimumUnitSpacing = 5
Config.SellRefundPercent = 0 -- Set only after economy balancing.
Config.UnitPlacementDistance = 160
Config.UnitPlacementCooldown = 0.25
Config.StartCooldown = 5

-- Hordes are continuous spawn windows, not authored enemy waves.
Config.HordeDurationSeconds = 180 -- Exactly 3 minutes per horde.
Config.HordeSpawnIntervalSeconds = 1 -- Provisional pacing; tune after playtests.

-- Map objects are authored in Workspace/GachaLegendsGame/Maps/<WorkspaceFolder>.
Config.Maps = {
    Normal = {
        Enabled = false,
        WorkspaceFolder = "Normal",
        EnemySpawnPart = "EnemySpawn",
        EnemyPathFolder = "EnemyPath",
        BasePart = "BaseCore",
        BuildAreaPart = "BuildArea",
        BaseHealth = 0,
        HordeCount = 0, -- Set after the total match length is decided.
        HordeBossKey = nil, -- Required at the end of every non-final horde.
        FinalBossKey = nil, -- Required at the end of the final horde.
    },
}

-- Register actual character keys, model names and balanced combat values here.
Config.Units = {
    -- Kafka = {
    --     Enabled = true,
    --     CharacterKey = "Kafka",
    --     ModelName = "KafkaTower",
    --     Cost = 250,
    --     Damage = 30,
    --     Range = 24,
    --     Cooldown = 1.5,
    -- },
}

-- Enemy categories:
-- Common, Elite and MiniBoss can be selected randomly during the 3-minute
-- continuous spawn window. SpawnWeight is a relative weight, not a percentage:
-- chance = enemy weight / total weight of the eligible random pool.
-- HordeBoss is forced at the end of each non-final horde.
-- FinalBoss is forced at the end of the final horde only.
-- Keep weights at 0 until the enemy roster and probabilities are approved.
Config.Enemies = {
    -- Example schema only; do not enable until the real model and balance exist:
    -- BasicEnemy = {
    --     Enabled = true,
    --     Category = "Common",
    --     SpawnWeight = 0,
    --     ModelName = "BasicEnemy",
    --     Health = 100,
    --     Speed = 8,
    --     BaseDamage = 1,
    --     RewardCoins = 25,
    -- },
    -- MiniBossExample = {
    --     Enabled = true,
    --     Category = "MiniBoss",
    --     SpawnWeight = 0,
    --     ModelName = "MiniBossExample",
    --     Health = 1000,
    --     Speed = 5,
    --     BaseDamage = 5,
    --     RewardCoins = 100,
    -- },
    -- HordeBossExample = {
    --     Enabled = true,
    --     Category = "HordeBoss",
    --     SpawnWeight = 0,
    --     ModelName = "HordeBossExample",
    --     Health = 5000,
    --     Speed = 4,
    --     BaseDamage = 10,
    --     RewardCoins = 500,
    -- },
    -- FinalBossExample = {
    --     Enabled = true,
    --     Category = "FinalBoss",
    --     SpawnWeight = 0,
    --     ModelName = "FinalBossExample",
    --     Health = 15000,
    --     Speed = 3,
    --     BaseDamage = 25,
    --     RewardCoins = 1500,
    -- },
}

Config.Rewards = {
    Victory = {Oro = 0},
    Defeat = {Oro = 0},
}

return Config
