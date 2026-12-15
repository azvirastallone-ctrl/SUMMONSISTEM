-- GACHA LEGENDS UI THEME
-- Install as ReplicatedStorage > GachaLegendsUI > Theme (ModuleScript).
-- Shared visual tokens. Keep screen-specific layout out of this module.

local Theme = {}

Theme.Colors = {
    Background = Color3.fromRGB(4, 8, 15),
    BackgroundDeep = Color3.fromRGB(2, 5, 10),
    Surface = Color3.fromRGB(9, 17, 28),
    SurfaceRaised = Color3.fromRGB(15, 29, 45),
    SurfaceHover = Color3.fromRGB(24, 45, 65),
    Border = Color3.fromRGB(93, 142, 169),
    Text = Color3.fromRGB(241, 247, 250),
    TextSecondary = Color3.fromRGB(166, 190, 205),
    TextMuted = Color3.fromRGB(111, 143, 164),
    Accent = Color3.fromRGB(108, 205, 225),
    AccentWarm = Color3.fromRGB(222, 185, 117),
    Success = Color3.fromRGB(135, 205, 163),
    Warning = Color3.fromRGB(235, 190, 105),
    Danger = Color3.fromRGB(220, 112, 119),
}

Theme.Rarity = {
    [3] = Color3.fromRGB(102, 174, 239),
    [4] = Color3.fromRGB(180, 132, 236),
    [5] = Color3.fromRGB(239, 199, 112),
    [6] = Color3.fromRGB(239, 235, 207),
}

Theme.Elements = {
    Fire = Color3.fromRGB(239, 112, 91),
    Ice = Color3.fromRGB(135, 199, 239),
    Lightning = Color3.fromRGB(190, 150, 245),
    Wind = Color3.fromRGB(132, 218, 188),
    Light = Color3.fromRGB(246, 218, 132),
    Dark = Color3.fromRGB(166, 145, 207),
}

Theme.Fonts = {
    Display = Enum.Font.GothamBlack,
    Heading = Enum.Font.GothamBold,
    Body = Enum.Font.Gotham,
    Medium = Enum.Font.GothamMedium,
}

Theme.Layout = {
    HeaderHeight = 72,
    SideRailWidth = 76,
    ContentPadding = 32,
    PanelRadius = 12,
    ButtonRadius = 7,
    MotionFast = 0.12,
    MotionNormal = 0.2,
    MotionSlow = 0.32,
}

return Theme
