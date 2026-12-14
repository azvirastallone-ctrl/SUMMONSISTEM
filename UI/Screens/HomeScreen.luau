--========================================================
-- GACHA LEGENDS - PHONE HUB
-- ReplicatedStorage > GachaLegendsUI > Screens > HomeScreen
--
-- The phone is the central app launcher. Full applications route
-- through Context.Navigate; small utilities (such as Codes) stay
-- inside the phone. Code redemption is intentionally not simulated.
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
    return setmetatable({Context = context, Root = nil}, HomeScreen)
end

function HomeScreen:Build()
    if self.Root then return end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local fonts = theme.Fonts

    local root = create("Frame", {
        Name = "PhoneHub",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.38,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 40,
    }, self.Context.Overlay or self.Context.Content)
    self.Root = root

    local phone = create("Frame", {
        Name = "PhoneBody",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0.92, 0, 0.88, 0),
        BackgroundColor3 = Color3.fromRGB(9, 13, 21),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 41,
    }, root)
    corner(phone, 25)
    stroke(phone, Color3.fromRGB(150, 166, 188), 0.45, 1.5)

    create("UISizeConstraint", {
        MinSize = Vector2.new(280, 400),
        MaxSize = Vector2.new(430, 680),
    }, phone)

    create("UIGradient", {
        Rotation = 115,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 36, 52)),
            ColorSequenceKeypoint.new(0.48, Color3.fromRGB(11, 17, 27)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 8, 14)),
        }),
    }, phone)

    local topLine = create("Frame", {
        Name = "Speaker",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 9),
        Size = UDim2.fromOffset(48, 4),
        BackgroundColor3 = Color3.fromRGB(78, 91, 110),
        BorderSizePixel = 0,
        ZIndex = 43,
    }, phone)
    corner(topLine, 4)

    label(phone, "DeviceEyebrow", "GACHA LEGENDS  /  PERSONAL DEVICE", 8,
        colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(22, 28), UDim2.new(1, -44, 0, 18)).ZIndex = 43

    label(phone, "DeviceTitle", "Applications", 25,
        colors.Text, fonts.Display,
        UDim2.fromOffset(22, 51), UDim2.new(1, -80, 0, 34)).ZIndex = 43

    label(phone, "DeviceSubtitle", "Your journey, one touch away.", 10,
        colors.TextSecondary, fonts.Body,
        UDim2.fromOffset(23, 87), UDim2.new(1, -46, 0, 18)).ZIndex = 43

    local close = create("TextButton", {
        Name = "ClosePhone",
        Position = UDim2.new(1, -48, 0, 48),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = Color3.fromRGB(34, 43, 57),
        BorderSizePixel = 0,
        AutoButtonColor = true,
        Text = "×",
        TextColor3 = colors.Text,
        TextSize = 22,
        Font = fonts.Body,
        ZIndex = 45,
    }, phone)
    corner(close, 14)
    close.Activated:Connect(function()
        self:Close()
        if self.Context.OnPhoneDismiss then
            self.Context.OnPhoneDismiss()
        end
    end)

    local divider = create("Frame", {
        Name = "HeaderDivider",
        Position = UDim2.fromOffset(20, 116),
        Size = UDim2.new(1, -40, 0, 1),
        BackgroundColor3 = colors.Border,
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = 43,
    }, phone)

    local appScroll = create("ScrollingFrame", {
        Name = "AppGridScroll",
        Position = UDim2.fromOffset(18, 132),
        Size = UDim2.new(1, -36, 1, -184),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = colors.Border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ZIndex = 43,
    }, phone)

    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(10, 13),
        CellSize = UDim2.new(1/3, -8, 0, 88),
        FillDirectionMaxCells = 3,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, appScroll)

    local apps = {
        {Key="Characters", Name="Characters", Mark="CH", Detail="Your roster"},
        {Key="Summon", Name="Summon", Mark="SU", Detail="Find allies"},
        {Key="Shop", Name="Shop", Mark="SH", Detail="Exchange items"},
        {Key="Missions", Name="Missions", Mark="MI", Detail="Your objectives"},
        {Key="BattlePass", Name="Battle Pass", Mark="BP", Detail="Season rewards"},
        {Key="GameModes", Name="Game Modes", Mark="GM", Detail="Enter battle"},
        {Key="Enchantment", Name="Enchantment", Mark="EN", Detail="Traits"},
        {Key="Guild", Name="Guild", Mark="GU", Detail="Your community"},
        {Key="Index", Name="Index", Mark="IX", Detail="Collection"},
        {Key="Raids", Name="Raids", Mark="RA", Detail="Raid challenges"},
        {Key="Events", Name="Events", Mark="EV", Detail="Limited events"},
        {Key="Profile", Name="Profile", Mark="PF", Detail="Your profile"},
        {Key="Settings", Name="Settings", Mark="ST", Detail="Preferences"},
    }

    for index, app in ipairs(apps) do
        local tile = create("TextButton", {
            Name = app.Key .. "App",
            LayoutOrder = index,
            BackgroundColor3 = Color3.fromRGB(22, 30, 43),
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 44,
        }, appScroll)
        corner(tile, 12)
        stroke(tile, colors.Border, 0.78, 1)

        local icon = create("TextLabel", {
            Name = "AppIcon",
            Position = UDim2.new(0.5, -21, 0, 8),
            Size = UDim2.fromOffset(42, 42),
            BackgroundColor3 = Color3.fromRGB(39, 52, 70),
            BorderSizePixel = 0,
            Text = app.Mark,
            TextColor3 = colors.AccentWarm,
            TextSize = 13,
            Font = fonts.Heading,
            ZIndex = 45,
        }, tile)
        corner(icon, 11)

        local title = create("TextLabel", {
            Name = "AppName",
            Position = UDim2.new(0, 2, 0, 54),
            Size = UDim2.new(1, -4, 0, 16),
            BackgroundTransparency = 1,
            Text = app.Name,
            TextColor3 = colors.Text,
            TextSize = 9,
            Font = fonts.Heading,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 45,
        }, tile)

        local detail = create("TextLabel", {
            Name = "AppDetail",
            Position = UDim2.new(0, 2, 0, 69),
            Size = UDim2.new(1, -4, 0, 13),
            BackgroundTransparency = 1,
            Text = app.Detail,
            TextColor3 = colors.TextMuted,
            TextSize = 8,
            Font = fonts.Body,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 45,
        }, tile)

        tile.MouseEnter:Connect(function()
            tile.BackgroundColor3 = Color3.fromRGB(34, 47, 64)
        end)
        tile.MouseLeave:Connect(function()
            tile.BackgroundColor3 = Color3.fromRGB(22, 30, 43)
        end)
        tile.Activated:Connect(function()
            self.Context.Navigate(app.Key)
        end)
    end

    local codesTile = create("TextButton", {
        Name = "CodesApp",
        LayoutOrder = 14,
        BackgroundColor3 = Color3.fromRGB(48, 39, 29),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 44,
    }, appScroll)
    corner(codesTile, 12)
    stroke(codesTile, colors.AccentWarm, 0.5, 1)

    local codesIcon = create("TextLabel", {
        Position = UDim2.new(0.5, -21, 0, 8),
        Size = UDim2.fromOffset(42, 42),
        BackgroundColor3 = Color3.fromRGB(75, 57, 35),
        BorderSizePixel = 0,
        Text = "CD",
        TextColor3 = colors.AccentWarm,
        TextSize = 13,
        Font = fonts.Heading,
        ZIndex = 45,
    }, codesTile)
    corner(codesIcon, 11)

    local codesName = create("TextLabel", {
        Position = UDim2.new(0, 2, 0, 54),
        Size = UDim2.new(1, -4, 0, 16),
        BackgroundTransparency = 1,
        Text = "Codes",
        TextColor3 = colors.Text,
        TextSize = 9,
        Font = fonts.Heading,
        ZIndex = 45,
    }, codesTile)

    local codesDetail = create("TextLabel", {
        Position = UDim2.new(0, 2, 0, 69),
        Size = UDim2.new(1, -4, 0, 13),
        BackgroundTransparency = 1,
        Text = "Redeem gifts",
        TextColor3 = colors.TextMuted,
        TextSize = 8,
        Font = fonts.Body,
        ZIndex = 45,
    }, codesTile)

    local codesPanel = create("Frame", {
        Name = "CodesPanel",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.54),
        Size = UDim2.new(1, -34, 0, 230),
        BackgroundColor3 = Color3.fromRGB(13, 19, 29),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 50,
    }, phone)
    corner(codesPanel, 14)
    stroke(codesPanel, colors.AccentWarm, 0.55, 1)

    label(codesPanel, "CodesTitle", "REDEEM CODE", 15,
        colors.Text, fonts.Heading,
        UDim2.fromOffset(17, 15), UDim2.new(1, -55, 0, 24)).ZIndex = 51

    local closeCodes = create("TextButton", {
        Name = "CloseCodes",
        Position = UDim2.new(1, -39, 0, 12),
        Size = UDim2.fromOffset(25, 25),
        BackgroundColor3 = Color3.fromRGB(36, 45, 59),
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = colors.Text,
        TextSize = 19,
        Font = fonts.Body,
        ZIndex = 52,
    }, codesPanel)
    corner(closeCodes, 13)

    local codeInput = create("TextBox", {
        Name = "CodeInput",
        Position = UDim2.fromOffset(16, 57),
        Size = UDim2.new(1, -32, 0, 42),
        BackgroundColor3 = Color3.fromRGB(25, 34, 47),
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        PlaceholderText = "Enter your code",
        PlaceholderColor3 = colors.TextMuted,
        Text = "",
        TextColor3 = colors.Text,
        TextSize = 12,
        Font = fonts.Medium,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 51,
    }, codesPanel)
    corner(codeInput, 7)

    local redeem = create("TextButton", {
        Name = "RedeemButton",
        Position = UDim2.fromOffset(16, 111),
        Size = UDim2.new(1, -32, 0, 36),
        BackgroundColor3 = colors.AccentWarm,
        BorderSizePixel = 0,
        Text = "REDEEM",
        TextColor3 = Color3.fromRGB(18, 20, 24),
        TextSize = 10,
        Font = fonts.Heading,
        ZIndex = 51,
    }, codesPanel)
    corner(redeem, 7)

    local codeStatus = label(codesPanel, "CodeStatus",
        "Code redemption service is not connected yet.", 9,
        colors.TextSecondary, fonts.Body,
        UDim2.fromOffset(17, 158), UDim2.new(1, -34, 0, 42))
    codeStatus.TextWrapped = true
    codeStatus.TextYAlignment = Enum.TextYAlignment.Top
    codeStatus.ZIndex = 51

    local function closeCodesPanel()
        codesPanel.Visible = false
    end
    codesTile.Activated:Connect(function()
        codesPanel.Visible = true
        codeStatus.Text = "Code redemption service is not connected yet."
        codeInput:CaptureFocus()
    end)
    closeCodes.Activated:Connect(closeCodesPanel)
    redeem.Activated:Connect(function()
        codeStatus.Text = "Redemption is unavailable until the secure server code service is implemented."
    end)

    label(phone, "FooterHint", "GACHA LEGENDS  •  DEVICE LINK ACTIVE", 8,
        colors.TextMuted, fonts.Medium,
        UDim2.new(0, 20, 1, -35), UDim2.new(1, -40, 0, 16)).ZIndex = 43
end

function HomeScreen:Open()
    self:Build()
    self.Root.Visible = true
end

function HomeScreen:Close()
    if self.Root then
        self.Root.Visible = false
        local panel = self.Root:FindFirstChild("PhoneBody")
        local codes = panel and panel:FindFirstChild("CodesPanel")
        if codes then codes.Visible = false end
    end
end

return HomeScreen
