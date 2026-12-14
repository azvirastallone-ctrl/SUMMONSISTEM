--========================================================
-- GACHA LEGENDS - PHONE HUB
-- ReplicatedStorage > GachaLegendsUI > Screens > HomeScreen
-- HSR-inspired phone interface. Main apps open separately;
-- Codes remains as an in-phone utility.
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

local function makeAppIcon(parent, app, fonts, ivory, z)
    local icon = create("Frame", {
        Name = "IconPlate",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 5),
        Size = UDim2.fromOffset(59, 59),
        BackgroundColor3 = app.Color,
        BorderSizePixel = 0,
        ZIndex = z,
    }, parent)
    corner(icon, 17)
    gradient(icon, 135, app.Light, app.Color, app.Dark)
    stroke(icon, Color3.fromRGB(225, 225, 235), 0.72, 1)

    create("TextLabel", {
        Name = "Glyph",
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0, 0),
        Size = UDim2.fromScale(1, 1),
        Text = app.Mark,
        TextColor3 = ivory,
        TextSize = 28,
        Font = fonts.Display,
        ZIndex = z + 1,
    }, icon)

    local shine = create("Frame", {
        Name = "IconShine",
        Position = UDim2.fromOffset(7, 5),
        Size = UDim2.new(1, -14, 0, 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = z + 1,
    }, icon)
    return icon
end

function HomeScreen.new(context)
    return setmetatable({Context = context, Root = nil}, HomeScreen)
end

function HomeScreen:Build()
    if self.Root then return end

    local fonts = self.Context.Theme.Fonts
    local ivory = Color3.fromRGB(241, 239, 232)
    local muted = Color3.fromRGB(166, 181, 199)
    local gold = Color3.fromRGB(218, 184, 125)
    local paleBlue = Color3.fromRGB(151, 184, 211)

    local root = create("Frame", {
        Name = "PhoneHub",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(1, 4, 10),
        BackgroundTransparency = 0.28,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 40,
    }, self.Context.Overlay or self.Context.Content)
    self.Root = root

    local phone = create("Frame", {
        Name = "PhoneBody",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0, 410, 0.96, 0),
        BackgroundColor3 = Color3.fromRGB(7, 13, 24),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 41,
    }, root)
    corner(phone, 27)
    stroke(phone, Color3.fromRGB(174, 194, 218), 0.16, 2)
    create("UISizeConstraint", {
        MinSize = Vector2.new(290, 480),
        MaxSize = Vector2.new(440, 820),
    }, phone)
    gradient(phone, 145,
        Color3.fromRGB(39, 57, 79),
        Color3.fromRGB(15, 29, 49),
        Color3.fromRGB(5, 9, 18))

    -- Abstract space-station wallpaper: subtle rings, light and stars.
    local wallpaper = create("Frame", {
        Name = "Wallpaper",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 1,
    }, phone)

    local halo = create("Frame", {
        Name = "MainHalo",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.82, 0, 0.38, 0),
        Size = UDim2.fromOffset(300, 300),
        BackgroundColor3 = Color3.fromRGB(91, 135, 177),
        BackgroundTransparency = 0.91,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, wallpaper)
    corner(halo, 150)
    stroke(halo, Color3.fromRGB(157, 190, 220), 0.82, 1)

    local ring = create("Frame", {
        Name = "OuterOrbit",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.82, 0, 0.38, 0),
        Size = UDim2.fromOffset(245, 245),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, wallpaper)
    corner(ring, 130)
    stroke(ring, Color3.fromRGB(177, 198, 221), 0.89, 1)

    local diagonal = create("Frame", {
        Name = "WallpaperBeam",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.82, 0, 0.42, 0),
        Size = UDim2.new(0, 170, 1.1, 0),
        Rotation = 32,
        BackgroundColor3 = Color3.fromRGB(104, 140, 180),
        BackgroundTransparency = 0.94,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, wallpaper)

    for i = 1, 13 do
        local x = ((i * 37) % 91) / 100
        local y = ((i * 53) % 83) / 100
        local dot = create("Frame", {
            Name = "Star" .. i,
            Position = UDim2.new(x, 0, y, 0),
            Size = UDim2.fromOffset(i % 3 == 0 and 3 or 2, i % 3 == 0 and 3 or 2),
            BackgroundColor3 = i % 2 == 0 and paleBlue or ivory,
            BackgroundTransparency = 0.38,
            BorderSizePixel = 0,
            ZIndex = 2,
        }, wallpaper)
        corner(dot, 3)
    end

    -- Status area and earpiece.
    label(phone, "Time", "09:41", 12, ivory, fonts.Heading,
        UDim2.fromOffset(22, 13), UDim2.fromOffset(55, 19), 5)

    local statusGroup = create("Frame", {
        Name = "StatusGroup",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -20, 0, 14),
        Size = UDim2.fromOffset(70, 16),
        BackgroundTransparency = 1,
        ZIndex = 5,
    }, phone)

    -- Signal strength bars.
    for i = 1, 4 do
        create("Frame", {
            Name = "SignalBar" .. i,
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, (i - 1) * 5, 1, 0),
            Size = UDim2.fromOffset(3, 4 + i * 2),
            BackgroundColor3 = ivory,
            BackgroundTransparency = 0.08,
            BorderSizePixel = 0,
            ZIndex = 6,
        }, statusGroup)
    end

    label(statusGroup, "NetworkType", "5G", 8, ivory, fonts.Heading,
        UDim2.fromOffset(24, 0), UDim2.fromOffset(19, 15), 6)

    local battery = create("Frame", {
        Name = "BatteryOutline",
        Position = UDim2.fromOffset(48, 3),
        Size = UDim2.fromOffset(17, 10),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, statusGroup)
    stroke(battery, ivory, 0.12, 1)
    corner(battery, 2)

    create("Frame", {
        Name = "BatteryLevel",
        Position = UDim2.fromOffset(2, 2),
        Size = UDim2.new(0.76, 0, 1, -4),
        BackgroundColor3 = ivory,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, battery)

    create("Frame", {
        Name = "BatteryContact",
        Position = UDim2.new(1, 1, 0.32, 0),
        Size = UDim2.fromOffset(2, 4),
        BackgroundColor3 = ivory,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, battery)

    local speaker = create("Frame", {
        Name = "Speaker",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 7),
        Size = UDim2.fromOffset(42, 3),
        BackgroundColor3 = Color3.fromRGB(106, 124, 148),
        BorderSizePixel = 0,
        ZIndex = 6,
    }, phone)
    corner(speaker, 3)

    -- Phone identity header.
    label(phone, "Brand", "GACHA LEGENDS  /  INTERASTRAL NETWORK", 8, gold, fonts.Heading,
        UDim2.fromOffset(23, 46), UDim2.new(1, -48, 0, 15), 5)

    label(phone, "DeviceTitle", "Welcome back.", 25, ivory, fonts.Display,
        UDim2.fromOffset(22, 64), UDim2.new(1, -74, 0, 35), 5)

    label(phone, "DeviceSubtitle", "All systems operational  ·  Select an application", 9, muted, fonts.Body,
        UDim2.fromOffset(23, 99), UDim2.new(1, -45, 0, 17), 5)

    local close = create("TextButton", {
        Name = "ClosePhone",
        Position = UDim2.new(1, -49, 0, 62),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = Color3.fromRGB(41, 55, 75),
        BackgroundTransparency = 0.14,
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = ivory,
        TextSize = 22,
        Font = fonts.Body,
        ZIndex = 8,
    }, phone)
    corner(close, 14)
    stroke(close, Color3.fromRGB(184, 202, 222), 0.82, 1)
    close.Activated:Connect(function()
        self:Close()
        if self.Context.OnPhoneDismiss then
            self.Context.OnPhoneDismiss()
        end
    end)

    local divider = create("Frame", {
        Name = "HeaderLine",
        Position = UDim2.fromOffset(22, 127),
        Size = UDim2.new(1, -44, 0, 1),
        BackgroundColor3 = Color3.fromRGB(174, 195, 220),
        BackgroundTransparency = 0.82,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, phone)

    label(phone, "AppsHeading", "APPLICATIONS", 9, gold, fonts.Heading,
        UDim2.fromOffset(23, 137), UDim2.new(1, -110, 0, 17), 5)

    local appCount = label(phone, "AppCount", "14 INSTALLED", 7, muted, fonts.Heading,
        UDim2.new(1, -112, 0, 137), UDim2.fromOffset(89, 17), 5)
    appCount.TextXAlignment = Enum.TextXAlignment.Right

    local apps = {
        {Key="Characters", Name="Characters", Mark="✦", Detail="ROSTER", Color=Color3.fromRGB(91,125,163), Light=Color3.fromRGB(151,184,214), Dark=Color3.fromRGB(37,60,91)},
        {Key="Summon", Name="Summon", Mark="✧", Detail="CONVENE", Color=Color3.fromRGB(129,98,145), Light=Color3.fromRGB(190,157,198), Dark=Color3.fromRGB(66,46,84)},
        {Key="Shop", Name="Shop", Mark="◇", Detail="EXCHANGE", Color=Color3.fromRGB(153,119,77), Light=Color3.fromRGB(207,174,123), Dark=Color3.fromRGB(83,59,35)},
        {Key="Missions", Name="Missions", Mark="☷", Detail="OBJECTIVES", Color=Color3.fromRGB(69,126,132), Light=Color3.fromRGB(139,190,186), Dark=Color3.fromRGB(36,72,79)},
        {Key="BattlePass", Name="Battle Pass", Mark="▤", Detail="SEASON", Color=Color3.fromRGB(151,111,77), Light=Color3.fromRGB(207,163,116), Dark=Color3.fromRGB(81,56,39)},
        {Key="GameModes", Name="Game Modes", Mark="⚔", Detail="ADVENTURE", Color=Color3.fromRGB(111,91,143), Light=Color3.fromRGB(173,153,202), Dark=Color3.fromRGB(57,45,83)},
        {Key="Enchantment", Name="Enchantment", Mark="✥", Detail="TRAITS", Color=Color3.fromRGB(87,117,151), Light=Color3.fromRGB(153,182,211), Dark=Color3.fromRGB(43,64,91)},
        {Key="Guild", Name="Guild", Mark="♜", Detail="COMMUNITY", Color=Color3.fromRGB(133,111,83), Light=Color3.fromRGB(191,169,133), Dark=Color3.fromRGB(72,59,42)},
        {Key="Index", Name="Index", Mark="▧", Detail="ARCHIVE", Color=Color3.fromRGB(74,121,139), Light=Color3.fromRGB(145,188,199), Dark=Color3.fromRGB(37,69,84)},
        {Key="Raids", Name="Raids", Mark="⚑", Detail="CHALLENGES", Color=Color3.fromRGB(145,89,96), Light=Color3.fromRGB(202,145,151), Dark=Color3.fromRGB(78,43,51)},
        {Key="Events", Name="Events", Mark="✺", Detail="LIMITED", Color=Color3.fromRGB(151,117,71), Light=Color3.fromRGB(211,174,115), Dark=Color3.fromRGB(83,61,35)},
        {Key="Profile", Name="Profile", Mark="♙", Detail="IDENTITY", Color=Color3.fromRGB(91,108,135), Light=Color3.fromRGB(157,174,199), Dark=Color3.fromRGB(45,57,78)},
        {Key="Settings", Name="Settings", Mark="⚙", Detail="OPTIONS", Color=Color3.fromRGB(94,103,119), Light=Color3.fromRGB(165,174,188), Dark=Color3.fromRGB(47,54,67)},
    }

    local scroll = create("ScrollingFrame", {
        Name = "AppGridScroll",
        Position = UDim2.fromOffset(15, 159),
        Size = UDim2.new(1, -30, 1, -237),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = gold,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ZIndex = 4,
    }, phone)

    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(5, 8),
        CellSize = UDim2.new(1/3, -4, 0, 91),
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
            BackgroundColor3 = Color3.fromRGB(15, 25, 41),
            BackgroundTransparency = 0.84,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 5,
        }, parent)
        corner(tile, 12)
        makeAppIcon(tile, app, fonts, ivory, 6)

        local name = label(tile, "AppName", app.Name, 9, ivory, fonts.Heading,
            UDim2.new(0, 0, 0, 66), UDim2.new(1, 0, 0, 13), 7)
        name.TextXAlignment = Enum.TextXAlignment.Center

        local detail = label(tile, "AppDetail", app.Detail, 7, muted, fonts.Body,
            UDim2.new(0, 0, 0, 79), UDim2.new(1, 0, 0, 10), 7)
        detail.TextXAlignment = Enum.TextXAlignment.Center

        tile.MouseEnter:Connect(function()
            tile.BackgroundTransparency = 0.56
        end)
        tile.MouseLeave:Connect(function()
            tile.BackgroundTransparency = 0.84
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

    -- Codes is intentionally an in-phone utility, not a full-screen destination.
    local codesApp = {
        Key="Codes", Name="Codes", Mark="⌑", Detail="GIFT CODES",
        Color=Color3.fromRGB(137,105,63),
        Light=Color3.fromRGB(205,171,111),
        Dark=Color3.fromRGB(77,54,30),
    }
    local codes = createTile(codesApp, 14, scroll)

    -- Bottom glass dock and home indicator.
    local dock = create("Frame", {
        Name = "Dock",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -17),
        Size = UDim2.new(1, -38, 0, 42),
        BackgroundColor3 = Color3.fromRGB(37, 51, 70),
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
        ZIndex = 8,
    }, phone)
    corner(dock, 15)
    stroke(dock, Color3.fromRGB(186, 202, 222), 0.82, 1)

    local dockText = label(dock, "DockCaption", "DEVICE LINK ESTABLISHED", 8, muted, fonts.Heading,
        UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 9)
    dockText.TextXAlignment = Enum.TextXAlignment.Center

    local dockSignal = create("Frame", {
        Name = "DockSignal",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 1, -2),
        Size = UDim2.fromOffset(28, 2),
        BackgroundColor3 = gold,
        BackgroundTransparency = 0.28,
        BorderSizePixel = 0,
        ZIndex = 10,
    }, dock)
    corner(dockSignal, 2)

    local homeIndicator = create("Frame", {
        Name = "HomeIndicator",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -5),
        Size = UDim2.fromOffset(64, 3),
        BackgroundColor3 = Color3.fromRGB(225, 229, 235),
        BackgroundTransparency = 0.24,
        BorderSizePixel = 0,
        ZIndex = 10,
    }, phone)
    corner(homeIndicator, 3)

    -- Codes overlay.
    codesPanel = create("Frame", {
        Name = "CodesPanel",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.55),
        Size = UDim2.new(1, -32, 0, 226),
        BackgroundColor3 = Color3.fromRGB(11, 19, 32),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 12,
    }, phone)
    corner(codesPanel, 15)
    stroke(codesPanel, gold, 0.42, 1)
    gradient(codesPanel, 135, Color3.fromRGB(31, 43, 60), Color3.fromRGB(15, 25, 41), Color3.fromRGB(9, 15, 26))

    label(codesPanel, "CodesTitle", "REDEEM CODE", 15, ivory, fonts.Heading,
        UDim2.fromOffset(16, 14), UDim2.new(1, -58, 0, 25), 13)

    local closeCodes = create("TextButton", {
        Name = "CloseCodes",
        Position = UDim2.new(1, -39, 0, 12),
        Size = UDim2.fromOffset(25, 25),
        BackgroundColor3 = Color3.fromRGB(42, 55, 73),
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = ivory,
        TextSize = 19,
        Font = fonts.Body,
        ZIndex = 14,
    }, codesPanel)
    corner(closeCodes, 13)

    codeInput = create("TextBox", {
        Name = "CodeInput",
        Position = UDim2.fromOffset(16, 55),
        Size = UDim2.new(1, -32, 0, 42),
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
        ZIndex = 13,
    }, codesPanel)
    corner(codeInput, 8)

    local redeem = create("TextButton", {
        Name = "RedeemButton",
        Position = UDim2.fromOffset(16, 108),
        Size = UDim2.new(1, -32, 0, 36),
        BackgroundColor3 = gold,
        BorderSizePixel = 0,
        Text = "REDEEM",
        TextColor3 = Color3.fromRGB(20, 25, 33),
        TextSize = 10,
        Font = fonts.Heading,
        ZIndex = 13,
    }, codesPanel)
    corner(redeem, 8)

    status = label(codesPanel, "CodeStatus",
        "Secure code redemption is not connected yet.", 9, muted, fonts.Body,
        UDim2.fromOffset(17, 154), UDim2.new(1, -34, 0, 48), 13)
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
        local phone = self.Root:FindFirstChild("PhoneBody")
        local codes = phone and phone:FindFirstChild("CodesPanel")
        if codes then
            codes.Visible = false
        end
    end
end

return HomeScreen
