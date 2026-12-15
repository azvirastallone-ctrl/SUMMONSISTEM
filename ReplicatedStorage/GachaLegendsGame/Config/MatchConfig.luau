-- GACHA LEGENDS - TOWER DEFENSE MATCH CONFIG
-- ReplicatedStorage > GachaLegendsGame > Config > MatchConfig
--
-- Safe-by-default: no mode can start until map, wave, enemy, unit and reward
-- data have been supplied and explicitly enabled by the developer.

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

-- Map objects are authored in Workspace/GachaLegendsGame/Maps/<WorkspaceFolder>.
-- All part/folder names below are exact and intentionally configurable.
Config.Maps = {
    Normal = {
        Enabled = false,
        WorkspaceFolder = "Normal",
        EnemySpawnPart = "EnemySpawn",
        EnemyPathFolder = "EnemyPath",
        BasePart = "BaseCore",
        BuildAreaPart = "BuildArea",
        BaseHealth = 0, -- Set a positive value only after the map is ready.
        Waves = {},
    },
}

-- Register actual character keys, model names and balanced combat values here.
-- A unit is unavailable unless it exists in PlayerData.Characters and the
-- player's EquippedTeam, and its matching model exists in ServerStorage.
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

Config.Enemies = {
    -- BasicEnemy = {
    --     Enabled = true,
    --     ModelName = "BasicEnemy",
    --     Health = 100,
    --     Speed = 8,
    --     BaseDamage = 1,
    --     RewardCoins = 25,
    -- },
}

-- Values are intentionally empty until the user approves the economy/balance.
Config.Rewards = {
    Victory = {Oro = 0},
    Defeat = {Oro = 0},
}

return Config
