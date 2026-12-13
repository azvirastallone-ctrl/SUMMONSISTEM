--========================================================
-- GACHA LEGENDS - CONFIG-DRIVEN FEATURE PAGE
-- ReplicatedStorage > GachaLegendsUI > Screens > FeaturePageScreen
--
-- Shared presentation for systems whose design is known but whose server
-- data/actions are not implemented. Each destination receives its own
-- config and independent screen instance.
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FeaturePageConfig = require(
    ReplicatedStorage:WaitForChild("GachaLegendsUI"):WaitForChild("Config"):WaitForChild("FeaturePageConfig")
)

local FeaturePageScreen = {}
FeaturePageScreen.__index = FeaturePageScreen

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end

local function stroke(parent, color, transparency)
    create("UIStroke", {
        Color = color,
        Transparency = transparency or 0.82,
        Thickness = 1,
    }, parent)
end

local function label(parent, name, text, size, color, font, position, dimensions)
    return create("TextLabel", {
        Name = name,
        Position = position,
        Size = dimensions,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = text,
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
    if self.Root then
        return
    end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local fonts = theme.Fonts
    local config = self.Config

    local root = create("Frame", {
        Name = self.PageKey .. "Screen",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    }, self.Context.Content)
    self.Root = root

    label(root, "Title", config.Title, 25, colors.Text, fonts.Display,
        UDim2.fromOffset(2, 0), UDim2.new(0.75, 0, 0, 32))
    label(root, "Subtitle", config.Subtitle, 9, colors.TextMuted, fonts.Heading,
        UDim2.fromOffset(3, 34), UDim2.new(0.8, 0, 0, 18))

    local statusPanel = create("Frame", {
        Name = "StatusPanel",
        Position = UDim2.fromOffset(0, 62),
        Size = UDim2.new(1, 0, 0, 76),
        BackgroundColor3 = colors.Surface,
        BorderSizePixel = 0,
    }, root)
    corner(statusPanel, 8)
    stroke(statusPanel, colors.Border, 0.82)

    create("Frame", {
        Name = "Accent",
        Size = UDim2.new(0, 3, 1, 0),
        BackgroundColor3 = colors.AccentWarm,
        BorderSizePixel = 0,
    }, statusPanel)

    label(statusPanel, "Status", config.Status, 9, colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(16, 9), UDim2.new(1, -32, 0, 17))

    local description = label(statusPanel, "Description", config.Description, 10,
        colors.TextSecondary, fonts.Body,
        UDim2.fromOffset(16, 31), UDim2.new(1, -32, 0, 36))
    description.TextWrapped = true
    description.TextYAlignment = Enum.TextYAlignment.Top

    self.SectionScroll = create("ScrollingFrame", {
        Name = "FeatureSections",
        Position = UDim2.fromOffset(0, 150),
        Size = UDim2.new(1, 0, 1, -150),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.Border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, root)

    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(12, 12),
        CellSize = UDim2.new(0.5, -7, 0, 116),
        FillDirectionMaxCells = 2,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.SectionScroll)

    for index, section in ipairs(config.Sections or {}) do
        local card = create("Frame", {
            Name = "Section" .. index,
            LayoutOrder = index,
            BackgroundColor3 = colors.Surface,
            BorderSizePixel = 0,
        }, self.SectionScroll)
        corner(card, 8)
        stroke(card, colors.Border, 0.86)

        label(card, "SectionTitle", section.Title, 11, colors.Text, fonts.Heading,
            UDim2.fromOffset(13, 9), UDim2.new(1, -26, 0, 19))

        local detail = label(card, "SectionDetail", section.Detail, 9,
            colors.TextSecondary, fonts.Body,
            UDim2.fromOffset(13, 32), UDim2.new(1, -26, 0, 53))
        detail.TextWrapped = true
        detail.TextYAlignment = Enum.TextYAlignment.Top

        label(card, "SectionStatus", section.Status or "PENDING", 8,
            colors.AccentWarm, fonts.Heading,
            UDim2.fromOffset(13, 91), UDim2.new(1, -26, 0, 15))
    end
end

function FeaturePageScreen:Open()
    self:Build()
    self.Root.Visible = true
end

function FeaturePageScreen:Close()
    if self.Root then
        self.Root.Visible = false
    end
end

return FeaturePageScreen
