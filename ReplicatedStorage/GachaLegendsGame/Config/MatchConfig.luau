-- GACHA LEGENDS - TOWER DEFENSE MATCH CONFIG
-- Prototype values are temporary graybox balance, not final character balance.
-- Keep Config.Enabled=false until the generated map/assets are reviewed in Studio.

local Config = {}

Config.Enabled = false
Config.GenerateGrayboxInStudio = true
Config.DefaultMapKey = "Normal"
Config.WorldFolder = "GachaLegendsGame"
Config.MatchStartPart = "MatchStart"
Config.MatchStartDistance = 18
Config.ServerStorageAssetsFolder = "GachaLegendsAssets"
Config.ActiveUnitsFolder = "ActiveUnits"
Config.ActiveEnemiesFolder = "ActiveEnemies"
Config.MaxUnitsPerPlayer = 6
Config.StartingCoins = 1200
Config.MinimumUnitSpacing = 7
Config.SellRefundPercent = 0.5
Config.UnitPlacementDistance = 220
Config.UnitPlacementCooldown = 0.25
Config.StartCooldown = 5

Config.HordeDurationSeconds = 180
Config.HordeSpawnIntervalSeconds = 4

Config.Maps = {
    Normal = {
        Enabled = false,
        WorkspaceFolder = "Normal",
        EnemySpawnPart = "EnemySpawn",
        EnemyPathFolder = "EnemyPath",
        BasePart = "BaseCore",
        BuildAreaPart = "BuildArea",
        BaseHealth = 100,
        HordeCount = 3,
        HordeBossKey = "HordeBrute",
        FinalBossKey = "AbyssOverlord",
    },
}

-- Graybox units use existing character ownership keys.
-- Stats/costs below are temporary prototype values and must be balanced.
Config.Units = {
    Kafka = {
        Enabled = true,
        CharacterKey = "Kafka",
        DisplayName = "Kafka",
        ModelName = "KafkaTower_Graybox",
        Cost = 350,
        Damage = 90,
        Range = 42,
        Cooldown = 1.4,
        Upgrades = {
            [2] = {Cost = 450, Damage = 145, Range = 45, Cooldown = 1.25},
            [3] = {Cost = 800, Damage = 230, Range = 49, Cooldown = 1.1},
        },
    },
    March7th = {
        Enabled = true,
        CharacterKey = "March7th",
        DisplayName = "March 7th",
        ModelName = "March7thTower_Graybox",
        Cost = 250,
        Damage = 45,
        Range = 34,
        Cooldown = 0.9,
        Upgrades = {
            [2] = {Cost = 350, Damage = 75, Range = 37, Cooldown = 0.8},
            [3] = {Cost = 650, Damage = 120, Range = 40, Cooldown = 0.7},
        },
    },
}

-- All values and weights are graybox placeholders, not final balance.
Config.Enemies = {
    Riftling = {
        Enabled = true, Category = "Common", SpawnWeight = 65,
        ModelName = "Riftling_Graybox", Health = 650, Speed = 7,
        BaseDamage = 3, RewardCoins = 35,
    },
    RiftStalker = {
        Enabled = true, Category = "Elite", SpawnWeight = 25,
        ModelName = "RiftStalker_Graybox", Health = 2200, Speed = 5.5,
        BaseDamage = 8, RewardCoins = 90,
    },
    RiftWarden = {
        Enabled = true, Category = "MiniBoss", SpawnWeight = 10,
        ModelName = "RiftWarden_Graybox", Health = 7500, Speed = 3.8,
        BaseDamage = 18, RewardCoins = 220,
    },
    HordeBrute = {
        Enabled = true, Category = "HordeBoss", SpawnWeight = 0,
        ModelName = "HordeBrute_Graybox", Health = 18000, Speed = 3.2,
        BaseDamage = 28, RewardCoins = 500,
    },
    AbyssOverlord = {
        Enabled = true, Category = "FinalBoss", SpawnWeight = 0,
        ModelName = "AbyssOverlord_Graybox", Health = 42000, Speed = 2.6,
        BaseDamage = 50, RewardCoins = 1500,
    },
}

Config.Rewards = {
    Victory = {Oro = 1200},
    Defeat = {Oro = 250},
}

return Config
