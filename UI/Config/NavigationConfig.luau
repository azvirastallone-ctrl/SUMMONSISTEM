-- GACHA LEGENDS - NAVIGATION CONFIG
-- ReplicatedStorage > GachaLegendsUI > Config > NavigationConfig
-- This file defines destinations only. A destination without a registered
-- screen opens a development placeholder until its module is implemented.

local NavigationConfig = {}

NavigationConfig.Groups = {
    {
        Name = "MAIN",
        Items = {
            { Key = "Home", Label = "HOME", Short = "HM" },
            { Key = "Characters", Label = "CHARACTERS", Short = "CH" },
            { Key = "Summon", Label = "SUMMON", Short = "SU" },
        },
    },
    {
        Name = "COLLECTION",
        Items = {
            { Key = "Inventory", Label = "INVENTORY", Short = "IN" },
            { Key = "Armory", Label = "ARMORY", Short = "AR" },
            { Key = "Index", Label = "INDEX", Short = "IX" },
        },
    },
    {
        Name = "PROGRESSION",
        Items = {
            { Key = "Progression", Label = "PROGRESSION", Short = "PR" },
            { Key = "Enchantment", Label = "ENCHANTMENT", Short = "EN" },
            { Key = "Missions", Label = "MISSIONS", Short = "MI" },
            { Key = "BattlePass", Label = "BATTLE PASS", Short = "BP" },
        },
    },
    {
        Name = "WORLD",
        Items = {
            { Key = "GameModes", Label = "GAME MODES", Short = "GM" },
            { Key = "Raids", Label = "RAIDS", Short = "RA" },
            { Key = "Events", Label = "EVENTS", Short = "EV" },
            { Key = "Shop", Label = "SHOP", Short = "SH" },
        },
    },
    {
        Name = "SOCIAL",
        Items = {
            { Key = "Guild", Label = "GUILD", Short = "GU" },
        },
    },
}

NavigationConfig.FooterItems = {
    { Key = "Profile", Label = "PROFILE", Short = "PF" },
    { Key = "Settings", Label = "SETTINGS", Short = "ST" },
}

return NavigationConfig
