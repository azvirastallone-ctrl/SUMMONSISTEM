--========================================================
-- GACHA LEGENDS - BATTLE PASS REWARD CATALOG
-- ReplicatedStorage > GachaLegendsUI > Config > BattlePassConfig
--
-- 100 levels across three independent reward paths. This is a design catalog only:
-- claims, BP EXP, ownership and persistence remain server-authoritative
-- and are intentionally not connected by this module.
--========================================================

local Config = {}

Config.Season = {
    LevelCap = 100,
    DurationDays = 45, -- Current project direction; season timer is not active.
    ProgressionSource = "BP EXP FROM CLAIMED INDIVIDUAL MISSIONS",
    BaseXPForLevel = 800,
    XPIncreasePerLevel = 28,
    FinalLevelRequirement = 3544,
    TotalBPExpForLevel100 = 215028,
    BalanceStatus = "FIXED CURVE - 215,028 XP TO LEVEL 100",
}

local function reward(kind, category, name, amount, extra)
    local item = {
        Type = kind,
        Category = category,
        Name = name,
        Amount = amount or 1,
    }
    for key, value in pairs(extra or {}) do
        item[key] = value
    end
    return item
end

local function makePath(pathKey, displayName, oroPerDrop, azurasPerDrop, mandatory, passType)
    local path = {
        Key = pathKey,
        DisplayName = displayName,
        PassType = passType,
        CurrencyTotals = {
            Oro = oroPerDrop * 20,
            Azuras = azurasPerDrop * 20,
        },
        Mandatory = mandatory,
        Levels = {},
    }

    local special = {}
    local function add(level, item)
        special[level] = special[level] or {}
        table.insert(special[level], item)
    end

    -- Twenty exact currency drops per path. The sum is fixed and auditable.
    for level = 5, 100, 5 do
        add(level, reward("Currency", "Normal", "Oro", oroPerDrop, {
            Currency = "Oro",
        }))
        add(level, reward("Currency", "Normal", "Azuras", azurasPerDrop, {
            Currency = "Azuras",
        }))
    end

    -- The ordinary rewards become more valuable as the player advances.
    local normalRewards = {
        reward("NameTag", "Normal", "Name Tag", 1, {AssetKey = "BP_" .. pathKey .. "_NAMETAG"}),
        reward("MaterialBundle", "Normal", "Basic Material Cache", 1, {AssetKey = "BP_BASIC_MATERIALS"}),
        reward("NameTag", "Normal", "Name Tag", 1, {AssetKey = "BP_" .. pathKey .. "_NAMETAG_02"}),
        reward("MaterialBundle", "Normal", "Basic Material Cache", 1, {AssetKey = "BP_BASIC_MATERIALS"}),
    }
    local improvedRewards = {
        reward("Reroll", "Improved", "Trait Reroll", 2),
        reward("MaterialBundle", "Improved", "Advanced Material Cache", 1, {AssetKey = "BP_ADVANCED_MATERIALS"}),
        reward("RareSkin", "Improved", "Rare Skin Voucher", 1, {AssetKey = "BP_" .. pathKey .. "_RARE_SKIN"}),
        reward("AvatarFrame", "Improved", "Avatar Frame", 1, {AssetKey = "BP_" .. pathKey .. "_FRAME"}),
    }
    local goodRewards = {
        reward("Emote", "Good", "Emote", 1, {AssetKey = "BP_" .. pathKey .. "_EMOTE"}),
        reward("Cosmetic", "Good", "Lobby Cosmetic", 1, {AssetKey = "BP_" .. pathKey .. "_COSMETIC"}),
        reward("EpicSkin", "Good", "Epic Skin Voucher", 1, {AssetKey = "BP_" .. pathKey .. "_EPIC_SKIN"}),
        reward("ProfileBackground", "Good", "Profile Background", 1, {AssetKey = "BP_" .. pathKey .. "_BACKGROUND"}),
    }
    local topRewards = {
        reward("LegendaryEmote", "Top", "Legendary Emote", 1, {AssetKey = "BP_" .. pathKey .. "_LEGENDARY_EMOTE"}),
        reward("LegendarySkin", "Top", "Legendary Skin Voucher", 1, {AssetKey = "BP_" .. pathKey .. "_LEGENDARY_SKIN"}),
        reward("MaterialBundle", "Top", "Legendary Material Cache", 1, {AssetKey = "BP_LEGENDARY_MATERIALS"}),
        reward("Reroll", "Top", "Premium Trait Reroll Pack", 5),
    }
    local ultimateRewards = {
        reward("MaterialBundle", "Ultimate", "Ultimate Material Cache", 1, {AssetKey = "BP_ULTIMATE_MATERIALS"}),
        reward("LegendaryEmote", "Ultimate", "Exclusive Emote", 1, {AssetKey = "BP_" .. pathKey .. "_EXCLUSIVE_EMOTE"}),
        reward("ProfileBackground", "Ultimate", "Exclusive Profile Background", 1, {AssetKey = "BP_" .. pathKey .. "_ULTIMATE_BACKGROUND"}),
        reward("AvatarFrame", "Ultimate", "Exclusive Avatar Frame", 1, {AssetKey = "BP_" .. pathKey .. "_ULTIMATE_FRAME"}),
    }

    local function cycle(list, level)
        return list[((level - 1) % #list) + 1]
    end

    for level = 1, 100 do
        local rewards = {}
        local tier
        if level <= 20 then
            tier = "Normal"
            table.insert(rewards, cycle(normalRewards, level))
        elseif level <= 40 then
            tier = "Improved"
            table.insert(rewards, cycle(improvedRewards, level))
        elseif level <= 60 then
            tier = "Good"
            table.insert(rewards, cycle(goodRewards, level))
        elseif level <= 80 then
            tier = "Top"
            table.insert(rewards, cycle(topRewards, level))
        else
            tier = "Ultimate"
            table.insert(rewards, cycle(ultimateRewards, level))
        end

        for _, item in ipairs(special[level] or {}) do
            table.insert(rewards, item)
        end

        path.Levels[level] = {
            Level = level,
            Tier = tier,
            Rewards = rewards,
        }
    end

    return path
end

local f2p = makePath("F2P", "FREE PASS", 2500, 320, {
    UnitA = 5,
    UnitB = 1,
    WeaponTokens = 2,
    UnitTokens = 2,
    UltimateSkins = 0,
}, "Free")

local premium = makePath("PREMIUM", "PREMIUM PASS", 7500, 640, {
    UnitA = 2,
    UnitB = 6,
    WeaponTokens = 1,
    UnitTokens = 1,
    UltimateSkins = 1,
}, "Premium")

local ultimate = makePath("ULTIMATE", "ULTIMATE PASS", 12000, 1280, {
    UnitA = 0,
    UnitB = 0,
    WeaponTokens = 2,
    UnitTokens = 2,
    UltimateSkins = 2,
}, "Ultimate")

local function addUnitWeaponBundle(path, unitKey, weaponKey, levels, indicator)
    for copyIndex, level in ipairs(levels) do
        local isFirst = copyIndex == 1
        local label = isFirst and "Unit + Signature Weapon" or "Unit Duplicate + Weapon Duplicate"
        local entry = reward(
            "UnitWeaponBundle",
            isFirst and "Top" or "Ultimate",
            label,
            1,
            {
                UnitKey = unitKey,
                WeaponKey = weaponKey,
                CopyIndex = copyIndex,
                IsDuplicate = not isFirst,
                Indicator = indicator,
                Bundle = true,
                AssetKey = "BP_" .. unitKey .. "_WEAPON_BUNDLE",
            }
        )
        table.insert(path.Levels[level].Rewards, entry)
    end
end

-- Every unit copy is paired with its corresponding weapon copy.
-- The first bundle unlocks the unit; later bundles are duplicates.
addUnitWeaponBundle(f2p, "UnitA", "UnitAWeapon", {20, 40, 55, 70, 85}, "UA")
addUnitWeaponBundle(f2p, "UnitB", "UnitBWeapon", {100}, "UB")
addUnitWeaponBundle(premium, "UnitA", "UnitAWeapon", {25, 65}, "UA")
addUnitWeaponBundle(premium, "UnitB", "UnitBWeapon", {15, 30, 45, 60, 75, 90}, "UB")

local function addToken(path, level, tokenType, count)
    table.insert(path.Levels[level].Rewards, reward(
        tokenType,
        "Ultimate",
        tokenType == "WeaponToken" and "Weapon Token" or "Unit Token",
        count,
        {TokenType = tokenType}
    ))
end

addToken(f2p, 35, "WeaponToken", 1)
addToken(f2p, 80, "WeaponToken", 1)
addToken(f2p, 50, "UnitToken", 1)
addToken(f2p, 95, "UnitToken", 1)
addToken(premium, 55, "WeaponToken", 1)
addToken(premium, 85, "UnitToken", 1)

-- The premium final level is the exclusive Ultimate skin.
table.insert(premium.Levels[100].Rewards, reward(
    "UltimateSkin",
    "Ultimate",
    "Ultimate Skin",
    1,
    {AssetKey = "BP_PREMIUM_FINAL_SKIN", Indicator = "UB"}
))

-- The F2P final level is the Unit B + its weapon bundle (added above).
-- Ultimate is an independent 160-pull reward track. Owning it also unlocks Premium.
addToken(ultimate, 35, "WeaponToken", 2)
addToken(ultimate, 50, "UnitToken", 2)
table.insert(ultimate.Levels[100].Rewards, reward(
    "UltimateSkin",
    "Ultimate",
    "Ultimate Exclusive Skin",
    1,
    {AssetKey = "BP_ULTIMATE_FINAL_SKIN", Indicator = "ULT"}
))

Config.Paths = {
    F2P = f2p,
    PREMIUM = premium,
    ULTIMATE = ultimate,
}

Config.PullCostAzuras = 160
Config.PullTotals = {
    F2P = 40,
    PREMIUM = 80,
    ULTIMATE = 160,
}
Config.AzurasTotals = {
    F2P = 6400,
    PREMIUM = 12800,
    ULTIMATE = 25600,
}

-- XP required to advance from the supplied level to the next one.
-- Level 100 is the cap and has no further requirement.
function Config.GetXPForLevel(level)
    level = math.floor(tonumber(level) or 0)
    if level < 1 or level >= Config.Season.LevelCap then
        return 0
    end
    return Config.Season.BaseXPForLevel
        + (level - 1) * Config.Season.XPIncreasePerLevel
end

-- Converts total earned BP EXP into the current level and in-level progress.
function Config.GetLevelFromXP(totalXP)
    local remaining = math.max(0, math.floor(tonumber(totalXP) or 0))
    local level = 1

    while level < Config.Season.LevelCap do
        local required = Config.GetXPForLevel(level)
        if remaining < required then
            return level, remaining, required
        end
        remaining -= required
        level += 1
    end

    return Config.Season.LevelCap, 0, 0
end

return Config
