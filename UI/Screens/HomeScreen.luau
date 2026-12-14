--========================================================
-- GACHA LEGENDS - HOME SCREEN
-- Install as:
-- ReplicatedStorage > GachaLegendsUI > Screens > HomeScreen
--
-- Presentation only. It does not grant rewards, read player
-- data, or assume that unfinished systems are operational.
--========================================================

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
    create("UICorner", {
        CornerRadius = UDim.new(0, radius),
    }, parent)
end

local function stroke(parent, color, transparency, thickness)
    create("UIStroke", {
        Color = color,
        Transparency = transparency or 0.75,
        Thickness = thickness or 1,
    }, parent)
end

local function label(parent, name, text, size, color, font, position, dimensions)
    return create("TextLabel", {
        Name = name,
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
    if self.Root then
        return
    end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local fonts = theme.Fonts

    local root = create("Frame", {
        Name = "HomeScreen",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
    }, self.Context.Content)
    self.Root = root

    local scroll = create("ScrollingFrame", {
        Name = "HomeScroll",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = colors.Border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, root)

    create("UIPadding", {
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 2),
    }, scroll)

    create("UIListLayout", {
        Padding = UDim.new(0, 18),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, scroll)

    local hero = create("Frame", {
        Name = "FeaturedPanel",
        LayoutOrder = 1,
        Size = UDim2.new(1, -4, 0, 258),
        BackgroundColor3 = colors.Surface,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, scroll)
    corner(hero, 12)
    stroke(hero, colors.Border, 0.72, 1)

    create("UIGradient", {
        Rotation = 8,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 43, 58)),
            ColorSequenceKeypoint.new(0.54, Color3.fromRGB(17, 22, 31)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 10, 16)),
        }),
    }, hero)

    create("Frame", {
        Name = "GoldAccent",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 3, 1, 0),
        BackgroundColor3 = colors.AccentWarm,
        BorderSizePixel = 0,
    }, hero)

    local watermark = label(hero, "Watermark", "GL", 112,
        Color3.fromRGB(215, 224, 237), fonts.Display,
        UDim2.new(0.68, 0, 0.12, 0), UDim2.new(0.28, 0, 0.62, 0))
    watermark.TextTransparency = 0.91
    watermark.TextXAlignment = Enum.TextXAlignment.Center

    label(hero, "Eyebrow", "GACHA LEGENDS  /  THE ODYSSEY BEGINS", 10,
        colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(28, 28), UDim2.new(0.72, -28, 0, 20))

    label(hero, "HeroTitle", "FORGE YOUR\nOWN LEGEND", 34,
        colors.Text, fonts.Display,
        UDim2.fromOffset(26, 58), UDim2.new(0.72, -26, 0, 92))

    label(hero, "HeroDescription",
        "Build your squad, discover powerful companions, and write your story.",
        13, colors.TextSecondary, fonts.Body,
        UDim2.fromOffset(29, 157), UDim2.new(0.66, -29, 0, 38)).TextWrapped = true

    local explore = create("TextButton", {
        Name = "ExploreButton",
        Position = UDim2.fromOffset(28, 207),
        Size = UDim2.fromOffset(176, 34),
        BackgroundColor3 = colors.AccentWarm,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "ENTER THE WORLD",
        TextColor3 = Color3.fromRGB(18, 20, 24),
        TextSize = 10,
        Font = fonts.Heading,
    }, hero)
    corner(explore, 6)
    explore.Activated:Connect(function()
        self.Context.Navigate("GameModes")
    end)

    local quickSection = create("Frame", {
        Name = "QuickAccessSection",
        LayoutOrder = 2,
        -- Thirteen destinations in a two-column grid (seven rows).
        -- Home remains the initial page; all other areas are opened explicitly.
        Size = UDim2.new(1, -4, 0, 570),
        BackgroundTransparency = 1,
    }, scroll)

    label(quickSection, "QuickAccessTitle", "QUICK ACCESS", 11,
        colors.TextSecondary, fonts.Heading,
        UDim2.fromOffset(2, 0), UDim2.new(1, -4, 0, 22))

    local grid = create("Frame", {
        Name = "QuickAccessGrid",
        Position = UDim2.fromOffset(0, 32),
        Size = UDim2.new(1, 0, 0, 536),
        BackgroundTransparency = 1,
    }, quickSection)

    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(12, 10),
        CellSize = UDim2.new(0.5, -6, 0, 68),
        FillDirectionMaxCells = 2,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, grid)

    -- Temporary button-based access for every destination.
    -- Later, Lobby terminals can call the same Context.Navigate(key) route.
    local shortcuts = {
        { Key = "Characters", Title = "CHARACTERS", Detail = "Manage your roster", Mark = "01" },
        { Key = "Summon", Title = "SUMMON", Detail = "Discover new allies", Mark = "02" },
        { Key = "Shop", Title = "SHOP", Detail = "Exchange currencies and items", Mark = "03" },
        { Key = "Missions", Title = "MISSIONS", Detail = "Track objectives and rewards", Mark = "04" },
        { Key = "BattlePass", Title = "BATTLE PASS", Detail = "View seasonal progression", Mark = "05" },
        { Key = "GameModes", Title = "GAME MODES", Detail = "Choose your next challenge", Mark = "06" },
        { Key = "Enchantment", Title = "ENCHANTMENT", Detail = "Review trait references", Mark = "07" },
        { Key = "Guild", Title = "GUILD", Detail = "Guild features and status", Mark = "08" },
        { Key = "Index", Title = "INDEX", Detail = "Browse the collection index", Mark = "09" },
        { Key = "Raids", Title = "RAIDS", Detail = "Raid feature and status", Mark = "10" },
        { Key = "Events", Title = "EVENTS", Detail = "Event feature and status", Mark = "11" },
        { Key = "Profile", Title = "PROFILE", Detail = "Player profile and statistics", Mark = "12" },
        { Key = "Settings", Title = "SETTINGS", Detail = "Game preferences", Mark = "13" },
    }

    for index, item in ipairs(shortcuts) do
        local card = create("TextButton", {
            Name = item.Key .. "QuickAccess",
            LayoutOrder = index,
            BackgroundColor3 = colors.Surface,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
        }, grid)
        corner(card, 8)
        stroke(card, colors.Border, 0.82, 1)

        label(card, "Mark", item.Mark, 10, colors.AccentWarm, fonts.Heading,
            UDim2.fromOffset(13, 10), UDim2.fromOffset(26, 16))

        label(card, "Title", item.Title, 11, colors.Text, fonts.Heading,
            UDim2.fromOffset(48, 8), UDim2.new(1, -58, 0, 20))

        label(card, "Detail", item.Detail, 10, colors.TextMuted, fonts.Body,
            UDim2.fromOffset(48, 31), UDim2.new(1, -58, 0, 20))

        card.MouseEnter:Connect(function()
            card.BackgroundColor3 = colors.SurfaceHover
        end)
        card.MouseLeave:Connect(function()
            card.BackgroundColor3 = colors.Surface
        end)
        card.Activated:Connect(function()
            self.Context.Navigate(item.Key)
        end)
    end

    local note = create("Frame", {
        Name = "DevelopmentNote",
        LayoutOrder = 3,
        Size = UDim2.new(1, -4, 0, 54),
        BackgroundColor3 = colors.BackgroundDeep,
        BorderSizePixel = 0,
    }, scroll)
    corner(note, 7)
    stroke(note, colors.Border, 0.88, 1)

    label(note, "NoteTitle", "YOUR LEGEND IS TAKING SHAPE", 9,
        colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(14, 7), UDim2.new(1, -28, 0, 16))

    label(note, "NoteDetail", "New areas will appear here as their systems are completed.",
        10, colors.TextMuted, fonts.Body,
        UDim2.fromOffset(14, 25), UDim2.new(1, -28, 0, 18))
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
