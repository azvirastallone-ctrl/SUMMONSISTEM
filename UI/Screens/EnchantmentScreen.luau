--========================================================
-- GACHA LEGENDS - ENCHANTMENT / TRAIT CATALOG
-- ReplicatedStorage > GachaLegendsUI > Screens > EnchantmentScreen
--
-- Read-only trait reference. Rerolls, pity tracking, currency spending
-- and trait assignment are intentionally not implemented here.
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TraitCatalog = require(ReplicatedStorage:WaitForChild("GachaLegendsUI"):WaitForChild("Config"):WaitForChild("TraitCatalog"))

local EnchantmentScreen = {}
EnchantmentScreen.__index = EnchantmentScreen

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
    create("UIStroke", {Color = color, Transparency = transparency or 0.82, Thickness = 1}, parent)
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

function EnchantmentScreen.new(context)
    return setmetatable({Context = context, Root = nil}, EnchantmentScreen)
end

function EnchantmentScreen:Build()
    if self.Root then
        return
    end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local fonts = theme.Fonts

    local root = create("Frame", {
        Name = "EnchantmentScreen",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    }, self.Context.Content)
    self.Root = root

    label(root, "Title", "ENCHANTMENT", 25, colors.Text, fonts.Display,
        UDim2.fromOffset(2, 0), UDim2.new(0.6, 0, 0, 32))
    label(root, "Subtitle", "TRAIT LIBRARY  /  EFFECT REFERENCE", 9,
        colors.TextMuted, fonts.Heading,
        UDim2.fromOffset(3, 34), UDim2.new(0.7, 0, 0, 18))

    local infoPanel = create("Frame", {
        Name = "TraitSystemStatus",
        Position = UDim2.fromOffset(0, 62),
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundColor3 = colors.Surface,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, root)
    corner(infoPanel, 10)
    create("UIGradient", {Rotation = 0, Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 48, 68)), ColorSequenceKeypoint.new(1, colors.Surface)})}, infoPanel)
    stroke(infoPanel, colors.Border, 0.84)

    label(infoPanel, "Pity", "LEGENDARY TRAIT PITY  /  " .. tostring(TraitCatalog.LegendaryPity) .. " REROLLS",
        10, colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(14, 7), UDim2.new(0.55, -14, 0, 17))
    label(infoPanel, "Currency", "REROLL CURRENCY  /  " .. TraitCatalog.CurrencyStatus,
        9, colors.TextMuted, fonts.Medium,
        UDim2.fromOffset(14, 27), UDim2.new(0.55, -14, 0, 15))

    label(infoPanel, "Unavailable", "LEGACY EFFECTS — NOT CONFIRMED",
        8, colors.TextMuted, fonts.Heading,
        UDim2.new(0.57, 0, 0, 0), UDim2.new(0.41, -12, 0.5, 0)).TextXAlignment = Enum.TextXAlignment.Right

    label(infoPanel, "RerollStatus", "REROLL SERVICE NOT CONNECTED",
        8, colors.TextMuted, fonts.Medium,
        UDim2.new(0.57, 0, 0.5, 0), UDim2.new(0.41, -12, 0.5, 0)).TextXAlignment = Enum.TextXAlignment.Right

    self.TraitScroll = create("ScrollingFrame", {
        Name = "TraitCatalog",
        Position = UDim2.fromOffset(0, 128),
        Size = UDim2.new(1, 0, 1, -128),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.Border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, root)

    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(12, 12),
        CellSize = UDim2.new(0.5, -6, 0, 96),
        FillDirectionMaxCells = 2,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.TraitScroll)

    for index, trait in ipairs(TraitCatalog.Traits) do
        local card = create("Frame", {
            Name = "Trait" .. index,
            LayoutOrder = index,
            BackgroundColor3 = colors.Surface,
            BackgroundTransparency = 0.06,
            BorderSizePixel = 0,
            ClipsDescendants = true,
        }, self.TraitScroll)
        corner(card, 10)
        stroke(card, colors.Border, 0.72)

        label(card, "TraitName", trait.Name, 11, colors.Text, fonts.Heading,
            UDim2.fromOffset(14, 13), UDim2.new(1, -28, 0, 22))
        label(card, "TraitEffect", trait.Effect, 9, colors.TextSecondary, fonts.Body,
            UDim2.fromOffset(14, 42), UDim2.new(1, -28, 0, 44)).TextWrapped = true
    end
end

function EnchantmentScreen:Open()
    self:Build()
    self.Root.Visible = true
end

function EnchantmentScreen:Close()
    if self.Root then
        self.Root.Visible = false
    end
end

return EnchantmentScreen
