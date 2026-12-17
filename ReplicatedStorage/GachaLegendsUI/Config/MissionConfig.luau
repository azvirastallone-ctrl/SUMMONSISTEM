--========================================================
-- GACHA LEGENDS - GUILD QUEST BOARD
-- Six rotating quest posters, refreshed every hour.
--========================================================

local Config = {}

Config.Season = {
    Id = "SEASON_001_TEST",
    StartUnix = 1797207316,
    DurationDays = 45,
    DailyResetHourUTC = 0,
}

Config.Progression = {
    BattlePassLevelCap = 100,
    SeasonLengthDays = 45,
    BaseXPForLevel = 800,
    XPIncreasePerLevel = 28,
    FinalLevelRequirement = 3544,
    TotalBPExpForLevel100 = 215028,
}

Config.Board = {
    RotationSeconds = 3600,
    ContractDurationSeconds = 7200,
    OfferCount = 6,
    MaxAccepted = 2,
    ResetPolicy = "SIX QUEST POSTERS ROTATE EVERY HOUR; ACCEPTED CONTRACTS KEEP THEIR OWN TWO-HOUR DEADLINE",
}

local function quest(id, title, description, objectiveType, target, bpExp, difficulty)
    return {
        Id = id,
        Title = title,
        Description = description,
        ObjectiveType = objectiveType,
        Target = target,
        BPExp = bpExp,
        Difficulty = difficulty,
        Star = ({EASY = 1, NORMAL = 2, HARD = 3, ELITE = 4, LEGEND = 5})[difficulty] or 1,
        Category = "Board",
        Track = "Individual",
    }
end

Config.Individual = {
    Board = {
        quest("Q001", "First Deployment", "Deploy units onto the battlefield.", "UnitsDeployed", 5, 180, "EASY"),
        quest("Q002", "Enemy Hunt", "Defeat hostile forces in any supported match.", "EnemiesDefeated", 80, 220, "EASY"),
        quest("Q003", "Frontline Defender", "Survive and clear enemy waves.", "WavesCleared", 10, 250, "NORMAL"),
        quest("Q004", "Field Commander", "Complete matches and report back to the guild.", "MatchesCompleted", 2, 260, "NORMAL"),
        quest("Q005", "Battlefield Engineer", "Upgrade your deployed units.", "UnitsUpgraded", 8, 240, "NORMAL"),
        quest("Q006", "Elite Extermination", "Eliminate a large group of enemies.", "EnemiesDefeated", 180, 380, "HARD"),
        quest("Q007", "Reinforcement Order", "Deploy a full reinforcement squad.", "UnitsDeployed", 15, 350, "HARD"),
        quest("Q008", "Endless Front", "Push through a long enemy assault.", "WavesCleared", 25, 420, "HARD"),
        quest("Q009", "Veteran Tactician", "Finish several battlefield operations.", "MatchesCompleted", 4, 440, "HARD"),
        quest("Q010", "Master Engineer", "Improve your units before the next operation.", "UnitsUpgraded", 18, 400, "HARD"),
        quest("Q011", "Monster Breaker", "Defeat a relentless wave of enemies.", "EnemiesDefeated", 300, 520, "ELITE"),
        quest("Q012", "Grand Deployment", "Deploy units repeatedly across battles.", "UnitsDeployed", 25, 500, "ELITE"),
        quest("Q013", "Unbreakable Line", "Clear a major series of enemy waves.", "WavesCleared", 40, 600, "LEGEND"),
        quest("Q014", "Champion's Record", "Complete a series of missions.", "MatchesCompleted", 6, 620, "LEGEND"),
        quest("Q015", "Grand Strategist", "Upgrade units for a major operation.", "UnitsUpgraded", 30, 580, "LEGEND"),
    },

    Milestones = {
        quest("M001", "Rookie Adventurer", "Complete your first match.", "MatchesCompleted", 1, 1000, "MILESTONE"),
        quest("M002", "Guild Regular", "Complete 25 matches.", "MatchesCompleted", 25, 1500, "MILESTONE"),
        quest("M003", "Monster Slayer", "Defeat 2,500 enemies.", "EnemiesDefeated", 2500, 1800, "MILESTONE"),
        quest("M004", "Master of Deployment", "Deploy 250 units.", "UnitsDeployed", 250, 1800, "MILESTONE"),
        quest("M005", "Battlefield Architect", "Upgrade 100 units.", "UnitsUpgraded", 100, 2000, "MILESTONE"),
        quest("M006", "Wave Conqueror", "Clear 500 enemy waves.", "WavesCleared", 500, 2500, "MILESTONE"),
    },
}

Config.Ranks = {
    -- RequiredTotalXP is cumulative lifetime Rank EXP, not EXP within a tier.
    {Name = "Copper", RequiredTotalXP = 0},
    {Name = "Iron", RequiredTotalXP = 250},
    {Name = "Silver", RequiredTotalXP = 750},
    {Name = "Gold", RequiredTotalXP = 1600},
    {Name = "Platinum", RequiredTotalXP = 2900},
    {Name = "Obsidian", RequiredTotalXP = 4600},
    {Name = "Ruby", RequiredTotalXP = 6800},
    {Name = "Sapphire", RequiredTotalXP = 9500},
    {Name = "Hero", RequiredTotalXP = 12800},
    {Name = "Mithril", RequiredTotalXP = 16800},
    {Name = "Dragon Lord", RequiredTotalXP = 21500},
    {Name = "Monarch", RequiredTotalXP = 27000},
    {Name = "Orichalcum", RequiredTotalXP = 33500},
    {Name = "Adamantite", RequiredTotalXP = 41500},
    {Name = "Transcendent", RequiredTotalXP = 51000},
}

Config.Rewards = {
    PlayerExperience = {
        [1] = {Min = 180, Max = 260},
        [2] = {Min = 280, Max = 400},
        [3] = {Min = 450, Max = 650},
        [4] = {Min = 700, Max = 950},
        [5] = {Min = 1050, Max = 1450},
    },
    RankExperience = {
        [1] = {Min = 35, Max = 55},
        [2] = {Min = 60, Max = 90},
        [3] = {Min = 100, Max = 145},
        [4] = {Min = 160, Max = 220},
        [5] = {Min = 250, Max = 350},
    },
    Currency = {
        -- Azuras: 1-2★ stay the same, 3-4★ are doubled, and 5★ is tripled.
        [1] = {Oro = {Min = 350, Max = 600}, Azuras = {Min = 20, Max = 50}},
        [2] = {Oro = {Min = 650, Max = 1000}, Azuras = {Min = 50, Max = 90}},
        [3] = {Oro = {Min = 1100, Max = 1700}, Azuras = {Min = 180, Max = 280}},
        [4] = {Oro = {Min = 1800, Max = 2600}, Azuras = {Min = 280, Max = 440}},
        [5] = {Oro = {Min = 2800, Max = 4000}, Azuras = {Min = 660, Max = 1050}},
    },
    -- One guaranteed catalog drop slot for easy/normal, two for hard/elite,
    -- and three for legend contracts.
    ItemSlots = {[1] = 1, [2] = 1, [3] = 2, [4] = 2, [5] = 3},
    ItemClassificationChances = {
        [1] = {Common = 100, Uncommon = 0, Rare = 0, Epic = 0},
        [2] = {Common = 75, Uncommon = 25, Rare = 0, Epic = 0},
        [3] = {Common = 55, Uncommon = 30, Rare = 15, Epic = 0},
        [4] = {Common = 40, Uncommon = 28, Rare = 22, Epic = 10},
        [5] = {Common = 25, Uncommon = 25, Rare = 30, Epic = 20},
    },
    ItemAmounts = {
        [1] = {Min = 1, Max = 2},
        [2] = {Min = 1, Max = 2},
        [3] = {Min = 1, Max = 3},
        [4] = {Min = 2, Max = 3},
        [5] = {Min = 2, Max = 4},
    },
}

Config.MatchCompletion = {
    ObjectiveType = "MatchesCompleted",
    BPExpPerMatch = 200,
    DailyRewardLimit = 4,
    DailyMaximumBPExp = 800,
    RequiresServerConfirmedMatchEnd = true,
    RequiresVictory = false,
}

Config.Rules = {
    MaxAcceptedQuests = 2,
    BoardOfferCount = 6,
    BoardRotationSeconds = 3600,
    ContractDurationSeconds = 7200,
    WeeklyMissionsEnabled = false,
    ClientMaySetProgress = false,
    ClientMayGrantRewards = false,
    ProgressMustComeFromValidatedGameplayEvents = true,
}

return Config
