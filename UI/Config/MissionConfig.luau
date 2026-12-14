--========================================================
-- GACHA LEGENDS - INDIVIDUAL MISSION CATALOG
-- ReplicatedStorage > GachaLegendsUI > Config > MissionConfig
--
-- Catalog and balance only. The server must validate every event,
-- progress update and claim. Client data is display-only.
--========================================================

local Config = {}

Config.Season = {
    Id = "SEASON_001_TEST",
    -- Temporary test season: 2026-12-14 00:15:16 UTC
    -- Equivalent to 2026-12-13 18:15:16 in central Mexico (UTC-6).
    -- Replace the season ID and timestamp when the official season is scheduled.
    StartUnix = 1797207316,
    DurationDays = 45,
    DailyResetHourUTC = 0,
}

Config.Progression = {
    BattlePassLevelCap = 100,
    SeasonLengthDays = 45,

    -- Exact approved level curve:
    -- Level 1 -> 2 costs 800 XP, then +28 XP per level.
    -- Level 99 -> 100 costs 3,544 XP.
    -- Sum of all 99 level requirements = 215,028 XP.
    BaseXPForLevel = 800,
    XPIncreasePerLevel = 28,
    FinalLevelRequirement = 3544,
    TotalBPExpForLevel100 = 215028,

    -- Maximum planned individual XP sources over a 45-day season.
    DailyMissionXP = 2800,
    DailyMatchXP = 800,
    DailyMatchLimit = 4,
    DailyMatchXPPerMatch = 200,
    WeeklyMissionXP = 8000,
    CountedWeeklyPeriods = 6,
    SeasonMilestoneXP = 6000,
    ExpectedMaxSeasonBPExp = 216000,

    BPExpSource = "CLAIMED MISSIONS + SERVER-VALIDATED MATCH COMPLETIONS",
    BalanceStatus = "BALANCED AGAINST 215,028 XP LEVEL CURVE",
}

Config.ResetPolicy = {
    Daily = "00:00 UTC DAILY RESET (18:00 THE PREVIOUS DAY IN CENTRAL MEXICO, UTC-6)",
    Weekly = "SIX SEASON WEEKLY PERIODS; FINAL THREE SEASON DAYS HAVE NO EXTRA WEEKLY SET",
    Milestones = "ONE-TIME PER SEASON",
}

local function mission(id, title, description, objectiveType, target, bpExp, category)
    return {
        Id = id,
        Title = title,
        Description = description,
        ObjectiveType = objectiveType,
        Target = target,
        BPExp = bpExp,
        Category = category,
        Track = "Individual",
        Status = "Catalog",
    }
end

Config.Individual = {
    Daily = {
        mission("D001", "First Deployment", "Deploy 5 units in any supported match.", "UnitsDeployed", 5, 500, "Daily"),
        mission("D002", "Enemy Suppression", "Defeat 100 enemies in any supported match.", "EnemiesDefeated", 100, 700, "Daily"),
        mission("D003", "Hold the Line", "Clear 15 waves in any supported match.", "WavesCleared", 15, 800, "Daily"),
    },

    DailyCompletionBonus = {
        Id = "D_BONUS",
        Title = "Daily Operations Complete",
        Description = "Claim all three daily missions to unlock this bonus.",
        BPExp = 800,
        Category = "Daily",
        RequiresAllDailyClaims = true,
        Status = "Catalog",
    },

    Weekly = {
        mission("W001", "Veteran Commander", "Complete 15 matches during this weekly period.", "MatchesCompleted", 15, 2000, "Weekly"),
        mission("W002", "Large-Scale Defense", "Defeat 1,500 enemies during this weekly period.", "EnemiesDefeated", 1500, 2000, "Weekly"),
        mission("W003", "Strategic Deployment", "Deploy 150 units during this weekly period.", "UnitsDeployed", 150, 2000, "Weekly"),
        mission("W004", "Battlefield Engineer", "Upgrade 60 units during this weekly period.", "UnitsUpgraded", 60, 2000, "Weekly"),
    },

    Milestones = {
        mission("M001", "Rookie Commander", "Complete your first match this season.", "MatchesCompleted", 1, 1000, "Milestone"),
        mission("M002", "Proven Tactician", "Complete 25 matches this season.", "MatchesCompleted", 25, 1000, "Milestone"),
        mission("M003", "Enemy Exterminator", "Defeat 2,500 enemies this season.", "EnemiesDefeated", 2500, 1200, "Milestone"),
        mission("M004", "Master of Deployment", "Deploy 250 units this season.", "UnitsDeployed", 250, 1400, "Milestone"),
        mission("M005", "Battlefield Architect", "Upgrade 100 units this season.", "UnitsUpgraded", 100, 1400, "Milestone"),
    },
}

-- Match completion XP is a separate server-validated activity reward.
-- It is capped at four rewarded matches per UTC day.
Config.MatchCompletion = {
    ObjectiveType = "MatchesCompleted",
    BPExpPerMatch = 200,
    DailyRewardLimit = 4,
    DailyMaximumBPExp = 800,
    RequiresServerConfirmedMatchEnd = true,
    RequiresVictory = false,
}

-- Guild and Clan objectives remain disabled until their task and currency
-- rules are confirmed. Do not fabricate their mission rewards.
Config.Guild = {
    Status = "SPECIFICATION REQUIRED",
    ConfirmedRewardTypes = {"Guild Points", "Fichas / Eris (naming conflict)", "Azuras", "Oro", "Rerolls", "Skins", "Enemy Echo Medals"},
}

Config.Clan = {
    Status = "SPECIFICATION REQUIRED",
    ConfirmedRewardTypes = {"Clan Points", "Seals (clan currency naming requires confirmation)"},
}

Config.Rules = {
    ClaimGrantsBPExp = true,
    UnclaimedMissionsGrantNothing = true,
    ClientMaySetProgress = false,
    ClientMayGrantRewards = false,
    DuplicateClaimBlockedByServer = true,
    ProgressMustComeFromValidatedGameplayEvents = true,
    DailyMatchRewardMustBeServerConfirmed = true,
}

return Config
