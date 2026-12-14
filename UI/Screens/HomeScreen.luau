--========================================================
-- GACHA LEGENDS - INTERASTRAL PHONE MENU
-- ReplicatedStorage > GachaLegendsUI > Screens > HomeScreen
-- HSR-inspired right-side command panel.
-- Main apps open separately; Codes stays inside this panel.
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
    create("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end

local function stroke(parent, color, transparency, thickness)
    create("UIStroke", {
        Color = color,
        Transparency = transparency or 0.7,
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

local function label(parent, name, text, size, color, font, position, dimensions, z)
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
        ZIndex = z or 3,
    }, parent)
end

local function makeIcon(parent, app, fonts, ivory, z)
    local plate = create("Frame", {
        Name = "IconPlate",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 8),
        Size = UDim2.fromOffset(43, 43),
        BackgroundColor3 = Color3.fromRGB(41, 52, 68),
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
        ZIndex = z,
    }, parent)
    corner(plate, 12)
    stroke(plate, Color3.fromRGB(205, 216, 229), 0.82, 1)

    create("TextLabel", {
        Name = "Glyph",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = app.Mark,
        TextColor3 = ivory,
        TextSize = 23,
        Font = fonts.Display,
        ZIndex = z + 1,
    }, plate)

    return plate
end

function HomeScreen.new(context)
    return setmetatable({Context = context, Root = nil}, HomeScreen)
end

function HomeScreen:Build()
    if self.Root then return end

    local fonts = self.Context.Theme.Fonts
    local ivory = Color3.fromRGB(242, 242, 239)
    local muted = Color3.fromRGB(160, 174, 192)
    local gold = Color3.fromRGB(218, 184, 125)
    local paleBlue = Color3.fromRGB(151, 184, 211)
    local line = Color3.fromRGB(174, 192, 213)
    local panelColor = Color3.fromRGB(11, 17, 28)

    -- The game world remains visible behind the menu.
    local root = create("Frame", {
        Name = "PhoneHub",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(2, 5, 10),
        BackgroundTransparency = 0.48,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 40,
    }, self.Context.Overlay or self.Context.Content)
    self.Root = root

    -- Soft left-to-right shade gives the panel separation without hiding the world.
    local shade = create("Frame", {
        Name = "WorldShade",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(3, 7, 13),
        BackgroundTransparency = 0.38,
        BorderSizePixel = 0,
        ZIndex = 40,
    }, root)
    gradient(shade, 0,
        Color3.fromRGB(3, 7, 13),
        Color3.fromRGB(3, 7, 13),
        Color3.fromRGB(3, 7, 13))

    -- Main command panel docked to the right edge.
    local panel = create("Frame", {
        Name = "PhonePanel",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 570, 1, 0),
        BackgroundColor3 = panelColor,
        BackgroundTransparency = 0.035,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 41,
    }, root)
    create("UISizeConstraint", {
        MinSize = Vector2.new(330, 420),
        MaxSize = Vector2.new(620, 1100),
    }, panel)
    gradient(panel, 135,
        Color3.fromRGB(27, 39, 55),
        Color3.fromRGB(14, 22, 35),
        Color3.fromRGB(8, 13, 23))

    local panelEdge = create("Frame", {
        Name = "PanelEdge",
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = line,
        BackgroundTransparency = 0.75,
        BorderSizePixel = 0,
        ZIndex = 44,
    }, panel)

    -- Decorative orbital geometry in the panel background.
    local ornament = create("Frame", {
        Name = "PanelOrnament",
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(1, 0, 0, 300),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 41,
    }, panel)

    local orbit = create("Frame", {
        Name = "OrbitRing",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.78, 0, 0.18, 0),
        Size = UDim2.fromOffset(250, 250),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 41,
    }, ornament)
    corner(orbit, 130)
    stroke(orbit, Color3.fromRGB(153, 179, 207), 0.91, 1)

    local orbitInner = create("Frame", {
        Name = "OrbitInner",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.78, 0, 0.18, 0),
        Size = UDim2.fromOffset(174, 174),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 41,
    }, ornament)
    corner(orbitInner, 100)
    stroke(orbitInner, gold, 0.94, 1)

    for i = 1, 10 do
        local x = ((i * 31) % 93) / 100
        local y = ((i * 47) % 85) / 100
        local star = create("Frame", {
            Name = "Star" .. i,
            Position = UDim2.new(x, 0, y, 0),
            Size = UDim2.fromOffset(i % 3 == 0 and 3 or 2, i % 3 == 0 and 3 or 2),
            BackgroundColor3 = i % 2 == 0 and ivory or paleBlue,
            BackgroundTransparency = 0.48,
            BorderSizePixel = 0,
            ZIndex = 42,
        }, ornament)
        corner(star, 3)
    end

    -- Slim utility rail on the far right.
    local rail = create("Frame", {
        Name = "UtilityRail",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 58, 1, 0),
        BackgroundColor3 = Color3.fromRGB(5, 10, 18),
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
        ZIndex = 46,
    }, panel)
    local railLine = create("Frame", {
        Name = "RailDivider",
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = line,
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        ZIndex = 47,
    }, rail)

    local function railButton(name, mark, y, callback)
        local button = create("TextButton", {
            Name = name,
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, y),
            Size = UDim2.fromOffset(38, 38),
            BackgroundColor3 = Color3.fromRGB(45, 57, 74),
            BackgroundTransparency = 0.36,
            BorderSizePixel = 0,
            Text = mark,
            TextColor3 = ivory,
            TextSize = 19,
            Font = fonts.Display,
            AutoButtonColor = true,
            ZIndex = 48,
        }, rail)
        corner(button, 12)
        stroke(button, line, 0.88, 1)
        button.Activated:Connect(callback)
        return button
    end

    -- Header: profile identity and account status.
    local contentWidth = UDim2.new(1, -84, 0, 0)
    local header = create("Frame", {
        Name = "ProfileHeader",
        Position = UDim2.fromOffset(22, 28),
        Size = UDim2.new(1, -96, 0, 132),
        BackgroundColor3 = Color3.fromRGB(29, 42, 59),
        BackgroundTransparency = 0.28,
        BorderSizePixel = 0,
        ZIndex = 43,
    }, panel)
    corner(header, 13)
    stroke(header, line, 0.84, 1)

    local avatar = create("Frame", {
        Name = "AvatarFrame",
        Position = UDim2.fromOffset(16, 17),
        Size = UDim2.fromOffset(76, 76),
        BackgroundColor3 = Color3.fromRGB(61, 78, 99),
        BorderSizePixel = 0,
        ZIndex = 44,
    }, header)
    corner(avatar, 38)
    stroke(avatar, gold, 0.28, 1)
    gradient(avatar, 135,
        Color3.fromRGB(117, 142, 166),
        Color3.fromRGB(53, 76, 103),
        Color3.fromRGB(26, 39, 57))
    local avatarMark = label(avatar, "AvatarMark", "GL", 23, ivory, fonts.Display,
        UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 45)
    avatarMark.TextXAlignment = Enum.TextXAlignment.Center

    label(header, "ProfileEyebrow", "INTERASTRAL NETWORK", 8, gold, fonts.Heading,
        UDim2.fromOffset(108, 16), UDim2.new(1, -122, 0, 14), 45)
    label(header, "PlayerName", "PLAYER PROFILE", 17, ivory, fonts.Display,
        UDim2.fromOffset(108, 32), UDim2.new(1, -122, 0, 26), 45)
    label(header, "PlayerLevel", "TRAILBLAZER  ·  LEVEL --", 8, muted, fonts.Heading,
        UDim2.fromOffset(109, 61), UDim2.new(1, -122, 0, 15), 45)

    local progressBack = create("Frame", {
        Name = "ProfileProgressBack",
        Position = UDim2.fromOffset(109, 87),
        Size = UDim2.new(1, -128, 0, 4),
        BackgroundColor3 = Color3.fromRGB(75, 88, 105),
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ZIndex = 45,
    }, header)
    corner(progressBack, 3)
    local progressFill = create("Frame", {
        Name = "ProfileProgressFill",
        Size = UDim2.new(0.42, 0, 1, 0),
        BackgroundColor3 = gold,
        BorderSizePixel = 0,
        ZIndex = 46,
    }, progressBack)
    corner(progressFill, 3)

    label(header, "ProfileFootnote", "UID  ••••••••", 7, muted, fonts.Body,
        UDim2.fromOffset(109, 96), UDim2.new(1, -122, 0, 16), 45)

    label(panel, "MenuTitle", "PHONE", 8, muted, fonts.Heading,
        UDim2.fromOffset(24, 174), UDim2.new(1, -112, 0, 14), 45)
    label(panel, "MenuSubtitle", "Quick access to your journey", 16, ivory, fonts.Display,
        UDim2.fromOffset(24, 190), UDim2.new(1, -112, 0, 26), 45)

    local sectionLine = create("Frame", {
        Name = "SectionLine",
        Position = UDim2.fromOffset(24, 225),
        Size = UDim2.new(1, -112, 0, 1),
        BackgroundColor3 = line,
        BackgroundTransparency = 0.84,
        BorderSizePixel = 0,
        ZIndex = 44,
    }, panel)

    label(panel, "AppsHeading", "APPLICATIONS", 8, gold, fonts.Heading,
        UDim2.fromOffset(25, 237), UDim2.new(1, -116, 0, 16), 45)
    local appCount = label(panel, "AppCount", "14 INSTALLED", 7, muted, fonts.Heading,
        UDim2.new(1, -155, 0, 237), UDim2.fromOffset(64, 16), 45)
    appCount.TextXAlignment = Enum.TextXAlignment.Right

    local apps = {
        {Key="Characters", Name="Characters", Mark="✦"},
        {Key="Summon", Name="Summon", Mark="✧"},
        {Key="Shop", Name="Shop", Mark="◇"},
        {Key="Missions", Name="Missions", Mark="☷"},
        {Key="BattlePass", Name="Battle Pass", Mark="▤"},
        {Key="GameModes", Name="Game Modes", Mark="⚔"},
        {Key="Enchantment", Name="Enchantment", Mark="✥"},
        {Key="Guild", Name="Guild", Mark="♜"},
        {Key="Index", Name="Index", Mark="▧"},
        {Key="Raids", Name="Raids", Mark="⚑"},
        {Key="Events", Name="Events", Mark="✺"},
        {Key="Profile", Name="Profile", Mark="♙"},
        {Key="Settings", Name="Settings", Mark="⚙"},
    }

    local scroll = create("ScrollingFrame", {
        Name = "AppGridScroll",
        Position = UDim2.fromOffset(18, 263),
        Size = UDim2.new(1, -91, 1, -286),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = gold,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ZIndex = 44,
    }, panel)

    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(5, 7),
        CellSize = UDim2.new(1/3, -5, 0, 83),
        FillDirectionMaxCells = 3,
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
    }, scroll)

    local codesPanel
    local codeInput
    local status

    local function createTile(app, order, parent)
        local tile = create("TextButton", {
            Name = app.Key .. "App",
            LayoutOrder = order,
            BackgroundColor3 = Color3.fromRGB(30, 42, 58),
            BackgroundTransparency = 0.58,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 45,
        }, parent)
        corner(tile, 10)
        stroke(tile, line, 0.94, 1)
        makeIcon(tile, app, fonts, ivory, 46)

        local appName = label(tile, "AppName", app.Name, 9, ivory, fonts.Heading,
            UDim2.new(0, 2, 0, 55), UDim2.new(1, -4, 0, 18), 48)
        appName.TextXAlignment = Enum.TextXAlignment.Center

        tile.MouseEnter:Connect(function()
            tile.BackgroundTransparency = 0.28
        end)
        tile.MouseLeave:Connect(function()
            tile.BackgroundTransparency = 0.58
        end)
        tile.Activated:Connect(function()
            if app.Key == "Codes" then
                codesPanel.Visible = true
                status.Text = "Secure code redemption is not connected yet."
                codeInput:CaptureFocus()
            else
                self.Context.Navigate(app.Key)
            end
        end)
        return tile
    end

    for index, app in ipairs(apps) do
        createTile(app, index, scroll)
    end

    createTile({Key="Codes", Name="Codes", Mark="⌑"}, 14, scroll)

    -- Utility rail actions.
    railButton("CloseMenu", "×", 24, function()
        self:Close()
        if self.Context.OnPhoneDismiss then
            self.Context.OnPhoneDismiss()
        end
    end)
    railButton("ProfileShortcut", "◎", 78, function()
        self.Context.Navigate("Profile")
    end)
    railButton("SettingsShortcut", "⚙", 132, function()
        self.Context.Navigate("Settings")
    end)
    railButton("CodesShortcut", "⌑", 186, function()
        codesPanel.Visible = true
        status.Text = "Secure code redemption is not connected yet."
    end)

    local railCaption = label(rail, "RailCaption", "GL", 8, gold, fonts.Heading,
        UDim2.new(0, 0, 1, -38), UDim2.new(1, 0, 0, 16), 48)
    railCaption.TextXAlignment = Enum.TextXAlignment.Center

    -- Codes remains a small utility overlay inside the phone menu.
    codesPanel = create("Frame", {
        Name = "CodesPanel",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.47, 0, 0.54, 0),
        Size = UDim2.new(1, -118, 0, 218),
        BackgroundColor3 = Color3.fromRGB(11, 19, 32),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 60,
    }, panel)
    corner(codesPanel, 14)
    stroke(codesPanel, gold, 0.42, 1)
    gradient(codesPanel, 135, Color3.fromRGB(31, 43, 60), Color3.fromRGB(15, 25, 41), Color3.fromRGB(9, 15, 26))

    label(codesPanel, "CodesTitle", "REDEEM CODE", 14, ivory, fonts.Heading,
        UDim2.fromOffset(16, 14), UDim2.new(1, -56, 0, 24), 61)

    local closeCodes = create("TextButton", {
        Name = "CloseCodes",
        Position = UDim2.new(1, -38, 0, 11),
        Size = UDim2.fromOffset(25, 25),
        BackgroundColor3 = Color3.fromRGB(42, 55, 73),
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = ivory,
        TextSize = 19,
        Font = fonts.Body,
        ZIndex = 62,
    }, codesPanel)
    corner(closeCodes, 13)

    codeInput = create("TextBox", {
        Name = "CodeInput",
        Position = UDim2.fromOffset(16, 53),
        Size = UDim2.new(1, -32, 0, 40),
        BackgroundColor3 = Color3.fromRGB(27, 40, 59),
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        PlaceholderText = "Enter your code",
        PlaceholderColor3 = muted,
        Text = "",
        TextColor3 = ivory,
        TextSize = 12,
        Font = fonts.Medium,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 61,
    }, codesPanel)
    corner(codeInput, 8)

    local redeem = create("TextButton", {
        Name = "RedeemButton",
        Position = UDim2.fromOffset(16, 104),
        Size = UDim2.new(1, -32, 0, 35),
        BackgroundColor3 = gold,
        BorderSizePixel = 0,
        Text = "REDEEM",
        TextColor3 = Color3.fromRGB(20, 25, 33),
        TextSize = 10,
        Font = fonts.Heading,
        ZIndex = 61,
    }, codesPanel)
    corner(redeem, 8)

    status = label(codesPanel, "CodeStatus",
        "Secure code redemption is not connected yet.", 9, muted, fonts.Body,
        UDim2.fromOffset(17, 148), UDim2.new(1, -34, 0, 52), 61)
    status.TextWrapped = true
    status.TextYAlignment = Enum.TextYAlignment.Top

    closeCodes.Activated:Connect(function()
        codesPanel.Visible = false
    end)
    redeem.Activated:Connect(function()
        status.Text = "Redemption is unavailable until the secure server service is implemented."
    end)
end

function HomeScreen:Open()
    self:Build()
    self.Root.Visible = true
end

function HomeScreen:Close()
    if self.Root then
        self.Root.Visible = false
        local panel = self.Root:FindFirstChild("PhonePanel")
        local codes = panel and panel:FindFirstChild("CodesPanel")
        if codes then
            codes.Visible = false
        end
    end
end

return HomeScreen
