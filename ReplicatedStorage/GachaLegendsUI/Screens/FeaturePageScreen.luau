--========================================================
-- GACHA LEGENDS - CINEMATIC FEATURE PAGE
-- Shared visual shell for design/status destinations.
-- Data and status remain sourced from FeaturePageConfig.
-- No gameplay actions are fabricated by this presentation layer.
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FeaturePageConfig = require(
    ReplicatedStorage:WaitForChild("GachaLegendsUI"):WaitForChild("Config"):WaitForChild("FeaturePageConfig")
)

local FeaturePageScreen = {}
FeaturePageScreen.__index = FeaturePageScreen

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end

local function stroke(parent, color, transparency, thickness)
    return create("UIStroke", {
        Color = color,
        Transparency = transparency or 0.82,
        Thickness = thickness or 1,
    }, parent)
end

local function gradient(parent, rotation, first, middle, last)
    create("UIGradient", {
        Rotation = rotation,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, first),
            ColorSequenceKeypoint.new(0.52, middle),
            ColorSequenceKeypoint.new(1, last),
        }),
    }, parent)
end

local function label(parent, name, text, size, color, font, position, dimensions)
    return create("TextLabel", {
        Name = name,
        Position = position,
        Size = dimensions,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = tostring(text or ""),
        TextColor3 = color,
        TextSize = size,
        Font = font,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, parent)
end

function FeaturePageScreen.new(context, pageKey)
    local config = FeaturePageConfig[pageKey]
    assert(config, "Missing FeaturePageConfig entry for " .. tostring(pageKey))
    return setmetatable({
        Context = context,
        PageKey = pageKey,
        Config = config,
        Root = nil,
    }, FeaturePageScreen)
end

function FeaturePageScreen:Build()
    if self.Root then return end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local fonts = theme.Fonts
    local config = self.Config

    local root = create("Frame", {
        Name = self.PageKey .. "Screen",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = colors.Background,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Visible = false,
        ClipsDescendants = true,
    }, self.Context.Content)
    self.Root = root

    local atmosphere = create("Frame", {
        Name = "Atmosphere",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = colors.BackgroundDeep,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ZIndex = 0,
    }, root)
    gradient(atmosphere, 28,
        Color3.fromRGB(14, 13, 12),
        Color3.fromRGB(9, 9, 10),
        Color3.fromRGB(6, 6, 7))

    local glow = create("Frame", {
        Name = "TopGlow",
        Position = UDim2.new(0.54, 0, -0.32, 0),
        Size = UDim2.fromScale(0.68, 0.72),
        BackgroundColor3 = colors.Accent,
        BackgroundTransparency = 0.94,
        BorderSizePixel = 0,
        ZIndex = 0,
    }, root)
    corner(glow, 300)

    local title = label(root, "Title", config.Title, 28, colors.Text, fonts.Display,
        UDim2.fromOffset(28, 18), UDim2.new(0.72, 0, 0, 36))
    title.ZIndex = 2
    local subtitle = label(root, "Subtitle", config.Subtitle, 9, colors.Accent, fonts.Heading,
        UDim2.fromOffset(30, 55), UDim2.new(0.82, 0, 0, 18))
    subtitle.ZIndex = 2

    local hero = create("Frame", {
        Name = "CinematicStatusPanel",
        Position = UDim2.fromOffset(28, 88),
        Size = UDim2.new(1, -56, 0, 112),
        BackgroundColor3 = colors.Surface,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 1,
    }, root)
    corner(hero, 12)
    stroke(hero, colors.Border, 0.68)
    gradient(hero, 0,
        Color3.fromRGB(37, 33, 26),
        Color3.fromRGB(22, 21, 19),
        Color3.fromRGB(12, 12, 12))

    local edge = create("Frame", {
        Name = "AccentEdge",
        Size = UDim2.new(0, 3, 1, -28),
        Position = UDim2.fromOffset(0, 14),
        BackgroundColor3 = colors.Accent,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, hero)
    corner(edge, 3)

    local eyebrow = label(hero, "StatusEyebrow", "GACHA LEGENDS  /  SYSTEM STATUS",
        8, colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(20, 12), UDim2.new(0.7, 0, 0, 14))
    eyebrow.ZIndex = 3

    local status = label(hero, "Status", config.Status, 10, colors.Accent, fonts.Heading,
        UDim2.fromOffset(20, 31), UDim2.new(0.95, -40, 0, 20))
    status.ZIndex = 3

    local description = label(hero, "Description", config.Description, 10,
        colors.TextSecondary, fonts.Body,
        UDim2.fromOffset(20, 57), UDim2.new(0.96, -40, 0, 43))
    description.TextWrapped = true
    description.TextYAlignment = Enum.TextYAlignment.Top
    description.ZIndex = 3

    local sectionHeading = label(root, "SectionHeading", "AVAILABLE SYSTEMS",
        9, colors.TextMuted, fonts.Heading,
        UDim2.fromOffset(30, 214), UDim2.new(0.7, 0, 0, 18))
    sectionHeading.ZIndex = 2

    self.SectionScroll = create("ScrollingFrame", {
        Name = "FeatureSections",
        Position = UDim2.fromOffset(28, 242),
        Size = UDim2.new(1, -56, 1, -260),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.Accent,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ZIndex = 2,
    }, root)

    local sectionGrid = create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(14, 14),
        CellSize = UDim2.new(0.5, -8, 0, 132),
        FillDirectionMaxCells = 2,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.SectionScroll)

    local function updateSectionLayout()
        local narrow = root.AbsoluteSize.X < 760
        sectionGrid.CellPadding = UDim2.fromOffset(narrow and 8 or 14, 12)
        sectionGrid.CellSize = UDim2.new(narrow and 1 or 0.5, narrow and -4 or -8, 0, narrow and 118 or 132)
        sectionGrid.FillDirectionMaxCells = narrow and 1 or 2
    end
    root:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateSectionLayout)
    updateSectionLayout()

    for index, section in ipairs(config.Sections or {}) do
        local card = create("Frame", {
            Name = "Section" .. index,
            LayoutOrder = index,
            BackgroundColor3 = colors.Surface,
            BackgroundTransparency = 0.08,
            BorderSizePixel = 0,
            ClipsDescendants = true,
        }, self.SectionScroll)
        corner(card, 10)
        stroke(card, colors.Border, 0.78)

        local topLine = create("Frame", {
            Name = "TopAccent",
            Size = UDim2.new(1, 0, 0, 2),
            BackgroundColor3 = index % 2 == 0 and colors.AccentWarm or colors.Accent,
            BorderSizePixel = 0,
        }, card)

        local indexLabel = label(card, "Index", string.format("%02d", index), 9,
            colors.TextMuted, fonts.Heading,
            UDim2.new(1, -40, 0, 12), UDim2.fromOffset(26, 16))
        indexLabel.TextXAlignment = Enum.TextXAlignment.Right

        label(card, "SectionTitle", section.Title, 12, colors.Text, fonts.Heading,
            UDim2.fromOffset(15, 14), UDim2.new(1, -58, 0, 22))

        local detail = label(card, "SectionDetail", section.Detail, 9,
            colors.TextSecondary, fonts.Body,
            UDim2.fromOffset(15, 43), UDim2.new(1, -30, 0, 54))
        detail.TextWrapped = true
        detail.TextYAlignment = Enum.TextYAlignment.Top

        local statusLine = label(card, "SectionStatus", section.Status or "PENDING", 8,
            colors.AccentWarm, fonts.Heading,
            UDim2.fromOffset(15, 105), UDim2.new(1, -30, 0, 15))
        statusLine.TextTruncate = Enum.TextTruncate.AtEnd
    end
end

function FeaturePageScreen:Open()
    self:Build()
    self.Root.Visible = true
end

function FeaturePageScreen:Close()
    if self.Root then self.Root.Visible = false end
end

return FeaturePageScreen
