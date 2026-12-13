-- GACHA LEGENDS - GAME MODE DIRECTORY
-- ReplicatedStorage > GachaLegendsUI > Config > GameModeConfig
--
-- Descriptive catalogue plus locked destination settings. A mode can only be
-- entered after its destination is installed and Enabled is explicitly true.

local Config = {}

Config.Modes = {
    {
        Key = "History",
        Enabled = false, -- Enable after the mode destination is ready.
        DestinationPart = "HistoryModeSpawn", -- Optional same-place destination under Lobby/Destinations.
        PlaceId = 0, -- Optional cross-place destination; use 0 when using DestinationPart.
        Name = "HISTORY",
        Category = "STORY",
        Status = "SPECIFICATION PENDING",
        Description = "Story progression through the world and its chapters.",
        Mechanics = {"Chapter structure and progression rules are not connected yet."},
    },
    {
        Key = "Normal",
        Enabled = false, -- Enable after the mode destination is ready.
        DestinationPart = "NormalModeSpawn", -- Optional same-place destination under Lobby/Destinations.
        PlaceId = 0, -- Optional cross-place destination; use 0 when using DestinationPart.
        Name = "NORMAL",
        Category = "STANDARD",
        Status = "SPECIFICATION PENDING",
        Description = "Standard tower-defense match entry.",
        Mechanics = {"Matchmaking, wave rules, difficulty and rewards are not connected yet."},
    },
    {
        Key = "Raids",
        Enabled = false, -- Enable after the mode destination is ready.
        DestinationPart = "RaidsModeSpawn", -- Optional same-place destination under Lobby/Destinations.
        PlaceId = 0, -- Optional cross-place destination; use 0 when using DestinationPart.
        Name = "RAIDS",
        Category = "SPECIAL MISSIONS",
        Status = "DESIGN NOTES AVAILABLE",
        Description = "Special missions with unique objectives, mechanics, enemies and rewards.",
        Mechanics = {
            "Defend multiple objectives or protect artifacts.",
            "Eliminate specific enemies or escort units.",
            "Activate mechanisms, close portals or recover resources.",
            "Survive timed encounters and dynamic events.",
            "Each Raid requires its own server-side rules and reward table.",
        },
    },
    {
        Key = "Legend",
        Enabled = false, -- Enable after the mode destination is ready.
        DestinationPart = "LegendModeSpawn", -- Optional same-place destination under Lobby/Destinations.
        PlaceId = 0, -- Optional cross-place destination; use 0 when using DestinationPart.
        Name = "LEGEND",
        Category = "CHALLENGE",
        Status = "SPECIFICATION PENDING",
        Description = "A dedicated high-difficulty mode.",
        Mechanics = {"Difficulty rules, progression and rewards are not connected yet."},
    },
    {
        Key = "Infinite",
        Enabled = false, -- Enable after the mode destination is ready.
        DestinationPart = "InfiniteModeSpawn", -- Optional same-place destination under Lobby/Destinations.
        PlaceId = 0, -- Optional cross-place destination; use 0 when using DestinationPart.
        Name = "INFINITE",
        Category = "ENDURANCE",
        Status = "SPECIFICATION PENDING",
        Description = "An endurance mode planned for extended runs.",
        Mechanics = {"Wave scaling, completion rules and rewards are not connected yet."},
    },
    {
        Key = "Endless",
        Enabled = false, -- Enable after the mode destination is ready.
        DestinationPart = "EndlessModeSpawn", -- Optional same-place destination under Lobby/Destinations.
        PlaceId = 0, -- Optional cross-place destination; use 0 when using DestinationPart.
        Name = "ENDLESS",
        Category = "ENDURANCE",
        Status = "SPECIFICATION PENDING",
        Description = "An endless challenge mode.",
        Mechanics = {"Run rules, leaderboard and rewards are not connected yet."},
    },
    {
        Key = "Almighty",
        Enabled = false, -- Enable after the mode destination is ready.
        DestinationPart = "AlmightyModeSpawn", -- Optional same-place destination under Lobby/Destinations.
        PlaceId = 0, -- Optional cross-place destination; use 0 when using DestinationPart.
        Name = "ALMIGHTY",
        Category = "CHALLENGE",
        Status = "SPECIFICATION PENDING",
        Description = "A special challenge mode.",
        Mechanics = {"Mode rules and rewards are not connected yet."},
    },
    {
        Key = "Dungeons",
        Enabled = false, -- Enable after the mode destination is ready.
        DestinationPart = "DungeonsModeSpawn", -- Optional same-place destination under Lobby/Destinations.
        PlaceId = 0, -- Optional cross-place destination; use 0 when using DestinationPart.
        Name = "DUNGEONS",
        Category = "EXPLORATION",
        Status = "DESIGN NOTES AVAILABLE",
        Description = "Tactical PvE exploration through branching rooms, encounters and temporary perks.",
        Mechanics = {
            "A run contains 12 connected rooms and has no traditional waves.",
            "Choose between safer paths and dangerous paths with better rewards.",
            "Rooms can contain combat, traps, events, treasure or bosses.",
            "If all units fall, the run ends.",
            "Temporary perks can affect enemies, the map or gameplay and are removed when advancing.",
            "Boss keys unlock new paths, special rooms and final bosses.",
            "A safe rest area and traveling merchant appear every three rooms.",
            "The merchant offers healing, potions, relics, item purchases and formation changes.",
            "A complete run is estimated at 30 to 60 minutes.",
            "Dungeon chests are opened in the Lobby after the run.",
            "Possible rewards include Oro, exclusive units, reroll tokens, EXP bottles, Cores, evolution and Phantom materials, Echo Medals and upgrade materials.",
        },
    },
    {
        Key = "Chaos",
        Enabled = false, -- Enable after the mode destination is ready.
        DestinationPart = "ChaosModeSpawn", -- Optional same-place destination under Lobby/Destinations.
        PlaceId = 0, -- Optional cross-place destination; use 0 when using DestinationPart.
        Name = "CHAOS",
        Category = "SPECIAL",
        Status = "SPECIFICATION PENDING",
        Description = "A special mode with rules still to be finalized.",
        Mechanics = {"Mode rules and rewards are not connected yet."},
    },
    {
        Key = "OClock",
        Enabled = false, -- Enable after the mode destination is ready.
        DestinationPart = "OClockModeSpawn", -- Optional same-place destination under Lobby/Destinations.
        PlaceId = 0, -- Optional cross-place destination; use 0 when using DestinationPart.
        Name = "O'CLOCK",
        Category = "TIME CHALLENGE",
        Status = "SPECIFICATION PENDING",
        Description = "A time-focused challenge mode.",
        Mechanics = {"Time rules, objectives and rewards are not connected yet."},
    },
    {
        Key = "Ranked",
        Enabled = false, -- Enable after the mode destination is ready.
        DestinationPart = "RankedModeSpawn", -- Optional same-place destination under Lobby/Destinations.
        PlaceId = 0, -- Optional cross-place destination; use 0 when using DestinationPart.
        Name = "RANKED / PVP",
        Category = "COMPETITIVE",
        Status = "SPECIFICATION PENDING",
        Description = "Competitive play and ranking.",
        Mechanics = {"Matchmaking, ranking points, seasons and rewards are not connected yet."},
    },
    {
        Key = "Events",
        Enabled = false, -- Enable after the mode destination is ready.
        DestinationPart = "EventsModeSpawn", -- Optional same-place destination under Lobby/Destinations.
        PlaceId = 0, -- Optional cross-place destination; use 0 when using DestinationPart.
        Name = "EVENTS",
        Category = "LIMITED",
        Status = "SPECIFICATION PENDING",
        Description = "Limited-time activities and seasonal content.",
        Mechanics = {"Event schedules, objectives and reward catalogs are not connected yet."},
    },
    {
        Key = "AFK",
        Enabled = false, -- Enable after the mode destination is ready.
        DestinationPart = "AFKModeSpawn", -- Optional same-place destination under Lobby/Destinations.
        PlaceId = 0, -- Optional cross-place destination; use 0 when using DestinationPart.
        Name = "AFK",
        Category = "PASSIVE PROGRESSION",
        Status = "SPECIFICATION PENDING",
        Description = "An AFK progression area.",
        Mechanics = {"AFK limits, reward rates and claim rules are not connected yet."},
    },
}

return Config
