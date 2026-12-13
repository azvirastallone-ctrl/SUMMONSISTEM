-- GACHA LEGENDS - NAVIGATION CONFIG
-- ReplicatedStorage > GachaLegendsUI > Config > NavigationConfig

local NavigationConfig = {}

NavigationConfig.Groups = {
    {
        Name = "MAIN",
        Items = {
            { Key = "Home", Label = "HOME", Short = "HM" },
            { Key = "Characters", Label = "CHARACTERS", Short = "CH" },
            { Key = "Summon", Label = "SUMMON", Short = "SU" },
            { Key = "Inventory", Label = "INVENTORY", Short = "IN" },
            { Key = "Armory", Label = "ARMORY", Short = "AR" },
        },
    },
    {
        Name = "PROGRESSION",
        Items = {
            { Key = "Progression", Label = "PROGRESSION", Short = "PR" },
            { Key = "Missions", Label = "MISSIONS", Short = "MI" },
            { Key = "BattlePass", Label = "BATTLE PASS", Short = "BP" },
            { Key = "Index", Label = "INDEX", Short = "IX" },
        },
    },
    {
        Name = "WORLD",
        Items = {
            { Key = "GameModes", Label = "GAME MODES", Short = "GM" },
            { Key = "Guild", Label = "GUILD", Short = "GU" },
            { Key = "Shop", Label = "SHOP", Short = "SH" },
        },
    },
}

NavigationConfig.FooterItems = {
    { Key = "Profile", Label = "PROFILE", Short = "PF" },
    { Key = "Settings", Label = "SETTINGS", Short = "ST" },
}

return NavigationConfig
