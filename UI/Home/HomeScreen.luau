-- GACHA LEGENDS - HOME SCREEN
-- ReplicatedStorage > GachaLegendsUI > Screens > HomeScreen

local HomeScreen = {}
local Components

local NAV = {
    {"MAIN", "Home", "HOME"},
    {"MAIN", "Characters", "CHARACTERS"},
    {"MAIN", "Summon", "SUMMON"},
    {"MAIN", "Inventory", "INVENTORY"},
    {"MAIN", "Armory", "ARMORY"},
    {"MAIN", "Progression", "PROGRESSION"},
    {"PLAY", "GameModes", "GAME MODES"},
    {"PLAY", "Missions", "MISSIONS"},
    {"PLAY", "Guild", "GUILD"},
    {"PLAY", "BattlePass", "BATTLE PASS"},
    {"WORLD", "Index", "INDEX"},
    {"WORLD", "Shop", "SHOP"},
}

local function create(className, props, parent)
    return Components.Create(className, props, parent)
end

function HomeScreen.new(playerGui, theme, componentLibrary, onNavigate)
    Components = componentLibrary
    local c, f, l = theme.Colors, theme.Fonts, theme.Layout

    local gui = create("ScreenGui", {
        Name = "GachaLegendsHome",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 20,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Enabled = false,
    }, playerGui)

    local root = create("Frame", {
        Name = "Root", Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = c.Background, BorderSizePixel = 0,
    }, gui)

    local rail = create("Frame", {
        Name = "NavigationRail", Size = UDim2.new(0, 205, 1, 0),
        BackgroundColor3 = c.BackgroundDeep, BorderSizePixel = 0,
    }, root)
    create("UIStroke", {Color = c.Border, Transparency = 0.82}, rail)

    create("TextLabel", {
        Name = "Brand", Position = UDim2.fromOffset(22, 20),
        Size = UDim2.new(1, -40, 0, 58), BackgroundTransparency = 1,
        Text = "GACHA\nLEGENDS", TextColor3 = c.Text, TextSize = 22,
        Font = f.Display, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, rail)

    create("Frame", {
        Position = UDim2.fromOffset(22, 91), Size = UDim2.new(1, -44, 0, 1),
        BackgroundColor3 = c.AccentWarm, BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
    }, rail)

    local nav = create("ScrollingFrame", {
        Name = "NavigationList", Position = UDim2.fromOffset(12, 108),
        Size = UDim2.new(1, -24, 1, -150), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
    }, rail)
    create("UIListLayout", {
        Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder,
    }, nav)

    local previousGroup
    for index, item in ipairs(NAV) do
        local group, key, label = item[1], item[2], item[3]
        if group ~= previousGroup then
            previousGroup = group
            local heading = create("TextLabel", {
                Name = group .. "Heading", Size = UDim2.new(1, -8, 0, 24),
                BackgroundTransparency = 1, Text = group, TextColor3 = c.TextMuted,
                TextSize = 10, Font = f.Heading, TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = index * 10 - 1,
            }, nav)
            create("UIPadding", {PaddingLeft = UDim.new(0, 10)}, heading)
        end

        local active = key == "Home"
        local button = create("TextButton", {
            Name = key .. "Button", Size = UDim2.new(1, -5, 0, 37),
            BackgroundColor3 = active and c.SurfaceRaised or c.BackgroundDeep,
            BackgroundTransparency = active and 0.05 or 0.35,
            BorderSizePixel = 0, AutoButtonColor = false, Text = label,
            TextColor3 = active and c.Text or c.TextSecondary,
            TextSize = 12, Font = f.Medium, TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = index * 10,
        }, nav)
        create("UICorner", {CornerRadius = UDim.new(0, l.ButtonRadius)}, button)
        create("UIPadding", {PaddingLeft = UDim.new(0, 12)}, button)
        if active then
            create("UIStroke", {Color = c.AccentWarm, Transparency = 0.45}, button)
        end
        button.Activated:Connect(function()
            if onNavigate then onNavigate(key) end
        end)
    end

    create("TextLabel", {
        Name = "VersionLabel", AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 20, 1, -14), Size = UDim2.new(1, -35, 0, 18),
        BackgroundTransparency = 1, Text = "GACHA LEGENDS  •  DEVELOPMENT",
        TextColor3 = c.TextMuted, TextSize = 8, Font = f.Medium,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, rail)

    local content = create("Frame", {
        Name = "Content", Position = UDim2.new(0, 205, 0, 0),
        Size = UDim2.new(1, -205, 1, 0), BackgroundTransparency = 1,
    }, root)

    local top = create("Frame", {
        Name = "TopBar", Size = UDim2.new(1, 0, 0, l.HeaderHeight),
        BackgroundColor3 = c.BackgroundDeep, BackgroundTransparency = 0.22,
        BorderSizePixel = 0,
    }, content)
    create("UIStroke", {Color = c.Border, Transparency = 0.88}, top)

    create("TextLabel", {
        Position = UDim2.fromOffset(28, 0), Size = UDim2.new(0.4, 0, 1, 0),
        BackgroundTransparency = 1, Text = "WELCOME BACK, PLAYER",
        TextColor3 = c.TextSecondary, TextSize = 12, Font = f.Heading,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, top)

    local wallet = create("Frame", {
        Name = "Wallet", AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -24, 0.5, 0), Size = UDim2.fromOffset(300, 36),
        BackgroundTransparency = 1,
    }, top)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 8),
    }, wallet)

    local function walletPill(name, text)
        local pill = create("Frame", {
            Name = name, Size = UDim2.fromOffset(142, 31),
            BackgroundColor3 = c.Surface, BorderSizePixel = 0,
        }, wallet)
        create("UICorner", {CornerRadius = UDim.new(0, 7)}, pill)
        create("UIStroke", {Color = c.Border, Transparency = 0.78}, pill)
        create("TextLabel", {
            Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -18, 1, 0),
            BackgroundTransparency = 1, Text = text .. "   --",
            TextColor3 = c.Text, TextSize = 11, Font = f.Medium,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, pill)
    end
    walletPill("Azuras", "AZURAS")
    walletPill("Gold", "GOLD")

    local hero = create("Frame", {
        Name = "HeroPanel", Position = UDim2.new(0, 28, 0, l.HeaderHeight + 24),
        Size = UDim2.new(1, -56, 0.55, 0), BackgroundColor3 = c.Surface,
        BorderSizePixel = 0, ClipsDescendants = true,
    }, content)
    create("UICorner", {CornerRadius = UDim.new(0, 12)}, hero)
    create("UIStroke", {Color = c.Border, Transparency = 0.76}, hero)
    create("UIGradient", {
        Rotation = 10,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 43, 58)),
            ColorSequenceKeypoint.new(0.58, c.Surface),
            ColorSequenceKeypoint.new(1, c.BackgroundDeep),
        }),
    }, hero)

    create("TextLabel", {
        Position = UDim2.new(0, 32, 0, 30), Size = UDim2.new(0.7, 0, 0, 22),
        BackgroundTransparency = 1, Text = "THE JOURNEY BEGINS",
        TextColor3 = c.AccentWarm, TextSize = 11, Font = f.Heading,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, hero)

    create("TextLabel", {
        Position = UDim2.new(0, 30, 0, 62), Size = UDim2.new(0.75, 0, 0, 100),
        BackgroundTransparency = 1, Text = "FORGE YOUR\nOWN LEGEND",
        TextColor3 = c.Text, TextSize = 38, Font = f.Display,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
    }, hero)

    create("TextLabel", {
        Position = UDim2.new(0, 33, 0, 170), Size = UDim2.new(0.62, 0, 0, 48),
        BackgroundTransparency = 1,
        Text = "Build your squad, discover powerful companions, and write your story.",
        TextColor3 = c.TextSecondary, TextSize = 13, Font = f.Body,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, hero)

    local enter = create("TextButton", {
        Name = "EnterWorld", Position = UDim2.new(0, 32, 1, -66),
        Size = UDim2.fromOffset(190, 42), BackgroundColor3 = c.AccentWarm,
        BorderSizePixel = 0, AutoButtonColor = false, Text = "ENTER THE WORLD",
        TextColor3 = Color3.fromRGB(20, 20, 22), TextSize = 12, Font = f.Heading,
    }, hero)
    create("UICorner", {CornerRadius = UDim.new(0, 7)}, enter)
    enter.Activated:Connect(function()
        if onNavigate then onNavigate("GameModes") end
    end)

    create("TextLabel", {
        Position = UDim2.new(0, 28, 0.62, 0), Size = UDim2.new(1, -56, 0, 24),
        BackgroundTransparency = 1, Text = "QUICK ACCESS",
        TextColor3 = c.TextSecondary, TextSize = 11, Font = f.Heading,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, content)

    local quick = create("Frame", {
        Name = "QuickAccess", Position = UDim2.new(0, 28, 0.62, 30),
        Size = UDim2.new(1, -56, 0, 96), BackgroundTransparency = 1,
    }, content)
    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(10, 0),
        CellSize = UDim2.new(0.25, -8, 1, 0),
        FillDirectionMaxCells = 4,
    }, quick)

    local shortcuts = {
        {"Characters", "CHARACTERS", "Manage your squad"},
        {"Summon", "SUMMON", "Convene companions"},
        {"Inventory", "INVENTORY", "Your collected items"},
        {"Shop", "SHOP", "Exchange resources"},
    }
    for _, data in ipairs(shortcuts) do
        local card = create("TextButton", {
            Name = data[1] .. "Shortcut", BackgroundColor3 = c.Surface,
            BorderSizePixel = 0, AutoButtonColor = false, Text = "",
        }, quick)
        create("UICorner", {CornerRadius = UDim.new(0, 9)}, card)
        create("UIStroke", {Color = c.Border, Transparency = 0.78}, card)
        create("TextLabel", {
            Position = UDim2.fromOffset(12, 13), Size = UDim2.new(1, -22, 0, 22),
            BackgroundTransparency = 1, Text = data[2], TextColor3 = c.Text,
            TextSize = 11, Font = f.Heading, TextXAlignment = Enum.TextXAlignment.Left,
        }, card)
        create("TextLabel", {
            Position = UDim2.fromOffset(12, 40), Size = UDim2.new(1, -22, 0, 28),
            BackgroundTransparency = 1, Text = data[3], TextColor3 = c.TextMuted,
            TextSize = 10, Font = f.Body, TextXAlignment = Enum.TextXAlignment.Left,
        }, card)
        card.Activated:Connect(function()
            if onNavigate then onNavigate(data[1]) end
        end)
    end

    local self = {}
    function self:Open() gui.Enabled = true end
    function self:Close() gui.Enabled = false end
    function self:Destroy() gui:Destroy() end
    self.Gui = gui
    return self
end

return HomeScreen
