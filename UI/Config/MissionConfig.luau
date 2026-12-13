--========================================================
-- GACHA LEGENDS - MISSION CATALOG
-- ReplicatedStorage > GachaLegendsUI > Config > MissionConfig
--
-- Design catalog only. Progress, reset windows, claims and rewards must
-- be validated by a server-owned MissionService before release.
-- BP EXP values are a first balancing proposal, not live economy values.
--========================================================

local Config = {}

Config.Progression = {
    BattlePassLevelCap = 100,
    BPExpPerLevel = 1000,
    TotalBPExpForLevel100 = 100000,
    SeasonLengthDays = 45,
    WeeklyResetPeriodsPerSeason = 7,
    ExpectedMaxSeasonBPExp = 123750,
    BPExpSource = "CLAIMED INDIVIDUAL MISSIONS",
    BalanceStatus = "PROVISIONAL - PLAYTEST AND ECONOMY REVIEW REQUIRED",
}

Config.ResetPolicy = {
    Daily = "SERVER-DEFINED DAILY RESET - TIMEZONE NOT YET APPROVED",
    Weekly = "SERVER-DEFINED WEEKLY RESET - DAY/TIME NOT YET APPROVED",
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
        Status = "Design",
    }
end

Config.Individual = {
    Daily = {
        mission("D001", "First Deployment", "Deploy units in any supported match.", "UnitsDeployed", 5, 350, "Daily"),
        mission("D002", "Enemy Suppression", "Defeat enemies in any supported match.", "EnemiesDefeated", 50, 100, "Daily"),
        mission("D003", "Hold the Line", "Clear waves in any supported match.", "WavesCleared", 10, 100, "Daily"),
        mission("D004", "Field Preparation", "Upgrade units during a match.", "UnitsUpgraded", 3, 100, "Daily"),
        mission("D005", "Daily Operation", "Complete a match.", "MatchesCompleted", 1, 100, "Daily"),
    },

    Weekly = {
        mission("W001", "Veteran Commander", "Complete matches across the week.", "MatchesCompleted", 10, 1250, "Weekly"),
        mission("W002", "Large-Scale Defense", "Defeat enemies across the week.", "EnemiesDefeated", 500, 500, "Weekly"),
        mission("W003", "Strategic Deployment", "Deploy units across the week.", "UnitsDeployed", 50, 500, "Weekly"),
        mission("W004", "Battlefield Engineer", "Upgrade units across the week.", "UnitsUpgraded", 20, 500, "Weekly"),
    },

    Milestones = {
        mission("M001", "Rookie Commander", "Complete your first match this season.", "MatchesCompleted", 1, 2000, "Milestone"),
        mission("M002", "Proven Tactician", "Complete 25 matches this season.", "MatchesCompleted", 25, 1000, "Milestone"),
        mission("M003", "Enemy Exterminator", "Defeat 2,500 enemies this season.", "EnemiesDefeated", 2500, 1000, "Milestone"),
        mission("M004", "Master of Deployment", "Deploy 250 units this season.", "UnitsDeployed", 250, 1000, "Milestone"),
        mission("M005", "Battlefield Architect", "Upgrade 100 units this season.", "UnitsUpgraded", 100, 1000, "Milestone"),
    },
}

-- Guild and Clan objectives are intentionally not fabricated here.
-- The project board confirms reward types, but not task conditions,
-- reset windows, contribution rules or approved currency names.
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
}

return Config
