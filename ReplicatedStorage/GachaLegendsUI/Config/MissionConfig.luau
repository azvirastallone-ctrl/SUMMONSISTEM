--========================================================
-- GACHA LEGENDS - GUILD QUEST BOARD
-- Ten rotating quest posters, refreshed every hour.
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
    OfferCount = 10,
    MaxAccepted = 2,
    ResetPolicy = "TEN QUEST POSTERS ROTATE EVERY HOUR; ACCEPTED CONTRACTS KEEP THEIR OWN TWO-HOUR DEADLINE",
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

Config.Rewards = {
    Currency = {
        [1] = {Oro = {Min = 350, Max = 600}, Azuras = {Min = 2, Max = 5}},
        [2] = {Oro = {Min = 650, Max = 1000}, Azuras = {Min = 5, Max = 9}},
        [3] = {Oro = {Min = 1100, Max = 1700}, Azuras = {Min = 9, Max = 14}},
        [4] = {Oro = {Min = 1800, Max = 2600}, Azuras = {Min = 14, Max = 22}},
        [5] = {Oro = {Min = 2800, Max = 4000}, Azuras = {Min = 22, Max = 35}},
    },
    BonusDropChance = {[1] = 35, [2] = 50, [3] = 65, [4] = 80, [5] = 95},
    BonusDrops = {
        [1] = {
            {Item = "Iron", Min = 1, Max = 2, Weight = 65, Name = "Iron"},
            {Item = "WeaponExpSmall", Min = 1, Max = 1, Weight = 35, Name = "Small Weapon EXP"},
        },
        [2] = {
            {Item = "Iron", Min = 2, Max = 4, Weight = 45, Name = "Iron"},
            {Item = "WeaponExpSmall", Min = 1, Max = 2, Weight = 40, Name = "Small Weapon EXP"},
            {Item = "WeaponCore", Min = 1, Max = 1, Weight = 15, Name = "Weapon Core"},
        },
        [3] = {
            {Item = "Iron", Min = 3, Max = 5, Weight = 25, Name = "Iron"},
            {Item = "WeaponExpSmall", Min = 2, Max = 3, Weight = 35, Name = "Small Weapon EXP"},
            {Item = "WeaponExpMedium", Min = 1, Max = 2, Weight = 25, Name = "Medium Weapon EXP"},
            {Item = "WeaponCore", Min = 1, Max = 2, Weight = 15, Name = "Weapon Core"},
        },
        [4] = {
            {Item = "WeaponExpSmall", Min = 2, Max = 4, Weight = 20, Name = "Small Weapon EXP"},
            {Item = "WeaponExpMedium", Min = 2, Max = 3, Weight = 35, Name = "Medium Weapon EXP"},
            {Item = "WeaponExpLarge", Min = 1, Max = 2, Weight = 25, Name = "Large Weapon EXP"},
            {Item = "WeaponCore", Min = 2, Max = 3, Weight = 20, Name = "Weapon Core"},
        },
        [5] = {
            {Item = "WeaponExpMedium", Min = 2, Max = 4, Weight = 20, Name = "Medium Weapon EXP"},
            {Item = "WeaponExpLarge", Min = 2, Max = 4, Weight = 35, Name = "Large Weapon EXP"},
            {Item = "WeaponCore", Min = 3, Max = 5, Weight = 30, Name = "Weapon Core"},
            {Item = "ForteMaterial_Lightning", Min = 1, Max = 2, Weight = 15, Name = "Forte Material"},
        },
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
    BoardOfferCount = 10,
    BoardRotationSeconds = 3600,
    ContractDurationSeconds = 7200,
    WeeklyMissionsEnabled = false,
    ClientMaySetProgress = false,
    ClientMayGrantRewards = false,
    ProgressMustComeFromValidatedGameplayEvents = true,
}

return Config
