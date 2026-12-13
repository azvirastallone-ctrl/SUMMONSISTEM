-- GACHA LEGENDS - HOME SCREEN
-- ReplicatedStorage > GachaLegendsUI > Screens > HomeScreen
-- Presentation only. No player data or gameplay rewards are invented here.

local HomeScreen = {}
HomeScreen.__index = HomeScreen

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    create("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function stroke(parent, color, transparency, thickness)
    create("UIStroke", {
        Color = color,
        Transparency = transparency or 0.7,
        Thickness = thickness or 1,
    }, parent)
end

local function label(parent, text, size, color, font, position, dimensions)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color,
        TextSize = size,
        Font = font,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Position = position,
        Size = dimensions,
        BorderSizePixel = 0,
    }, parent)
end

function HomeScreen.new(context)
    return setmetatable({
        Context = context,
        Root = nil,
    }, HomeScreen)
end

function HomeScreen:Build()
    if self.Root then return end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local root = create("Frame", {
        Name = "HomeScreen",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
    }, self.Context.Content)
    self.Root = root

    local eyebrow = label(root, "WELCOME BACK, RESONATOR", 11, colors.AccentWarm,
        theme.Fonts.Medium, UDim2.fromOffset(4, 0), UDim2.new(1, -8, 0, 22))
    eyebrow.TextXAlignment = Enum.TextXAlignment.Left

    label(root, "THE ODYSSEY BEGINS", 30, colors.Text, theme.Fonts.Display,
        UDim2.fromOffset(2, 24), UDim2.new(1, -4, 0, 42))

    label(root, "Build your team. Discover new worlds. Write your legend.",
        14, colors.TextSecondary, theme.Fonts.Body,
        UDim2.fromOffset(4, 68), UDim2.new(1, -8, 0, 26))

    local hero = create("Frame", {
        Name = "FeaturedPanel",
        Position = UDim2.new(0, 0, 0, 112),
        Size = UDim2.new(1, 0, 0, 238),
        BackgroundColor3 = colors.Surface,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, root)
    corner(hero, 12)
    stroke(hero, colors.Border, 0.72, 1)

    local heroGradient = create("UIGradient", {
        Rotation = 12,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 40, 54)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(16, 21, 31)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 13, 20)),
        }),
    }, hero)

    label(hero, "GACHA LEGENDS", 12, colors.AccentWarm, theme.Fonts.Medium,
        UDim2.fromOffset(26, 28), UDim2.new(0.7, -26, 0, 22))

    label(hero, "YOUR STORY\nSTARTS HERE", 34, colors.Text, theme.Fonts.Display,
        UDim2.fromOffset(24, 58), UDim2.new(0.65, -24, 0, 88))

    label(hero, "A universe of heroes is waiting to be discovered.",
        14, colors.TextSecondary, theme.Fonts.Body,
        UDim2.fromOffset(26, 153), UDim2.new(0.65, -26, 0, 26))

    local enter = create("TextButton", {
        Name = "ExploreButton",
        Position = UDim2.fromOffset(26, 190),
        Size = UDim2.fromOffset(174, 34),
        BackgroundColor3 = colors.AccentWarm,
        Text = "EXPLORE THE WORLD",
        TextColor3 = Color3.fromRGB(16, 18, 22),
        TextSize = 11,
        Font = theme.Fonts.Heading,
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, hero)
    corner(enter, 6)
    enter.Activated:Connect(function()
        self.Context.Navigate("GameModes")
    end)

    local visualMark = label(hero, "GL", 76, Color3.fromRGB(213, 222, 234),
        theme.Fonts.Display, UDim2.new(0.73, 0, 0, 70), UDim2.new(0.23, 0, 0, 90))
    visualMark.TextXAlignment = Enum.TextXAlignment.Center
    visualMark.TextTransparency = 0.86

    label(root, "QUICK ACCESS", 12, colors.TextSecondary, theme.Fonts.Heading,
        UDim2.new(0, 4, 0, 372), UDim2.new(1, -8, 0, 22))

    local quick = {
        { Key = "Characters", Title = "CHARACTERS", Detail = "Manage your resonators", Mark = "01" },
        { Key = "Summon", Title = "SUMMON", Detail = "Convene new allies", Mark = "02" },
        { Key = "Inventory", Title = "INVENTORY", Detail = "Review your resources", Mark = "03" },
        { Key = "GameModes", Title = "GAME MODES", Detail = "Choose your next challenge", Mark = "04" },
    }

    local grid = create("Frame", {
        Name = "QuickAccessGrid",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 402),
        Size = UDim2.new(1, 0, 0, 112),
    }, root)

    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(12, 10),
        CellSize = UDim2.new(0.5, -6, 0, 50),
        FillDirectionMaxCells = 2,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, grid)

    for index, item in ipairs(quick) do
        local card = create("TextButton", {
            Name = item.Key .. "QuickAccess",
            LayoutOrder = index,
            BackgroundColor3 = colors.Surface,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
        }, grid)
        corner(card, 8)
        stroke(card, colors.Border, 0.82, 1)

        label(card, item.Mark, 11, colors.AccentWarm, theme.Fonts.Heading,
            UDim2.fromOffset(12, 5), UDim2.fromOffset(28, 18))
        label(card, item.Title, 12, colors.Text, theme.Fonts.Heading,
            UDim2.fromOffset(48, 4), UDim2.new(1, -58, 0, 19))
        label(card, item.Detail, 10, colors.TextMuted, theme.Fonts.Body,
            UDim2.fromOffset(48, 23), UDim2.new(1, -58, 0, 17))

        card.Activated:Connect(function()
            self.Context.Navigate(item.Key)
        end)
    end
end

function HomeScreen:Open()
    self:Build()
    self.Root.Visible = true
end

function HomeScreen:Close()
    if self.Root then
        self.Root.Visible = false
    end
end

return HomeScreen
