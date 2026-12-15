-- GACHA LEGENDS UI THEME
-- Install as ReplicatedStorage > GachaLegendsUI > Theme (ModuleScript).
-- Shared visual tokens: charcoal surfaces, warm gold accents, clear ivory text.

local Theme = {}

Theme.Colors = {
    Background = Color3.fromRGB(11, 11, 12),
    BackgroundDeep = Color3.fromRGB(7, 7, 8),
    Surface = Color3.fromRGB(19, 19, 21),
    SurfaceRaised = Color3.fromRGB(29, 28, 26),
    SurfaceHover = Color3.fromRGB(42, 39, 33),
    Border = Color3.fromRGB(112, 96, 69),
    Text = Color3.fromRGB(244, 241, 233),
    TextSecondary = Color3.fromRGB(190, 184, 171),
    TextMuted = Color3.fromRGB(133, 126, 111),
    Accent = Color3.fromRGB(211, 174, 101),
    AccentWarm = Color3.fromRGB(238, 202, 128),
    Success = Color3.fromRGB(135, 190, 145),
    Warning = Color3.fromRGB(224, 177, 92),
    Danger = Color3.fromRGB(213, 105, 105),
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
