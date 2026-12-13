-- GACHA LEGENDS - GAME MODE DIRECTORY
-- ReplicatedStorage > GachaLegendsUI > Config > GameModeConfig
--
-- Descriptive catalogue only. No mode is marked playable until its server
-- queue, rules and reward logic are actually implemented.

local Config = {}

Config.Modes = {
    {
        Key = "History",
        Enabled = false, -- Enable only after the mode Place is published.
        PlaceId = 0, -- Replace with the approved PlaceId before enabling.
        Name = "HISTORY",
        Category = "STORY",
        Status = "SPECIFICATION PENDING",
        Description = "Story progression through the world and its chapters.",
        Mechanics = {"Chapter structure and progression rules are not connected yet."},
    },
    {
        Key = "Normal",
        Enabled = false, -- Enable only after the mode Place is published.
        PlaceId = 0, -- Replace with the approved PlaceId before enabling.
        Name = "NORMAL",
        Category = "STANDARD",
        Status = "SPECIFICATION PENDING",
        Description = "Standard tower-defense match entry.",
        Mechanics = {"Matchmaking, wave rules, difficulty and rewards are not connected yet."},
    },
    {
        Key = "Raids",
        Enabled = false, -- Enable only after the mode Place is published.
        PlaceId = 0, -- Replace with the approved PlaceId before enabling.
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
        Enabled = false, -- Enable only after the mode Place is published.
        PlaceId = 0, -- Replace with the approved PlaceId before enabling.
        Name = "LEGEND",
        Category = "CHALLENGE",
        Status = "SPECIFICATION PENDING",
        Description = "A dedicated high-difficulty mode.",
        Mechanics = {"Difficulty rules, progression and rewards are not connected yet."},
    },
    {
        Key = "Infinite",
        Enabled = false, -- Enable only after the mode Place is published.
        PlaceId = 0, -- Replace with the approved PlaceId before enabling.
        Name = "INFINITE",
        Category = "ENDURANCE",
        Status = "SPECIFICATION PENDING",
        Description = "An endurance mode planned for extended runs.",
        Mechanics = {"Wave scaling, completion rules and rewards are not connected yet."},
    },
    {
        Key = "Endless",
        Enabled = false, -- Enable only after the mode Place is published.
        PlaceId = 0, -- Replace with the approved PlaceId before enabling.
        Name = "ENDLESS",
        Category = "ENDURANCE",
        Status = "SPECIFICATION PENDING",
        Description = "An endless challenge mode.",
        Mechanics = {"Run rules, leaderboard and rewards are not connected yet."},
    },
    {
        Key = "Almighty",
        Enabled = false, -- Enable only after the mode Place is published.
        PlaceId = 0, -- Replace with the approved PlaceId before enabling.
        Name = "ALMIGHTY",
        Category = "CHALLENGE",
        Status = "SPECIFICATION PENDING",
        Description = "A special challenge mode.",
        Mechanics = {"Mode rules and rewards are not connected yet."},
    },
    {
        Key = "Dungeons",
        Enabled = false, -- Enable only after the mode Place is published.
        PlaceId = 0, -- Replace with the approved PlaceId before enabling.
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
        Enabled = false, -- Enable only after the mode Place is published.
        PlaceId = 0, -- Replace with the approved PlaceId before enabling.
        Name = "CHAOS",
        Category = "SPECIAL",
        Status = "SPECIFICATION PENDING",
        Description = "A special mode with rules still to be finalized.",
        Mechanics = {"Mode rules and rewards are not connected yet."},
    },
    {
        Key = "OClock",
        Enabled = false, -- Enable only after the mode Place is published.
        PlaceId = 0, -- Replace with the approved PlaceId before enabling.
        Name = "O'CLOCK",
        Category = "TIME CHALLENGE",
        Status = "SPECIFICATION PENDING",
        Description = "A time-focused challenge mode.",
        Mechanics = {"Time rules, objectives and rewards are not connected yet."},
    },
    {
        Key = "Ranked",
        Enabled = false, -- Enable only after the mode Place is published.
        PlaceId = 0, -- Replace with the approved PlaceId before enabling.
        Name = "RANKED / PVP",
        Category = "COMPETITIVE",
        Status = "SPECIFICATION PENDING",
        Description = "Competitive play and ranking.",
        Mechanics = {"Matchmaking, ranking points, seasons and rewards are not connected yet."},
    },
    {
        Key = "Events",
        Enabled = false, -- Enable only after the mode Place is published.
        PlaceId = 0, -- Replace with the approved PlaceId before enabling.
        Name = "EVENTS",
        Category = "LIMITED",
        Status = "SPECIFICATION PENDING",
        Description = "Limited-time activities and seasonal content.",
        Mechanics = {"Event schedules, objectives and reward catalogs are not connected yet."},
    },
    {
        Key = "AFK",
        Enabled = false, -- Enable only after the mode Place is published.
        PlaceId = 0, -- Replace with the approved PlaceId before enabling.
        Name = "AFK",
        Category = "PASSIVE PROGRESSION",
        Status = "SPECIFICATION PENDING",
        Description = "An AFK progression area.",
        Mechanics = {"AFK limits, reward rates and claim rules are not connected yet."},
    },
}

return Config
