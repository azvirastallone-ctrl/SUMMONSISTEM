--========================================================
-- GACHA LEGENDS - PHONE HUB
-- ReplicatedStorage > GachaLegendsUI > Screens > HomeScreen
-- HSR-inspired phone launcher. Full apps leave the phone;
-- small utilities (Codes) remain inside the device.
--========================================================

local HomeScreen = {}
HomeScreen.__index = HomeScreen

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
    create("UIStroke", {Color = color, Transparency = transparency or 0.7, Thickness = thickness or 1}, parent)
end

local function label(parent, name, text, size, color, font, position, dimensions, z)
    return create("TextLabel", {
        Name=name, BackgroundTransparency=1, Text=text, TextColor3=color,
        TextSize=size, Font=font, TextXAlignment=Enum.TextXAlignment.Left,
        TextYAlignment=Enum.TextYAlignment.Center, Position=position,
        Size=dimensions, BorderSizePixel=0, ZIndex=z or 3,
    }, parent)
end

function HomeScreen.new(context)
    return setmetatable({Context=context, Root=nil}, HomeScreen)
end

function HomeScreen:Build()
    if self.Root then return end
    local colors = self.Context.Theme.Colors
    local fonts = self.Context.Theme.Fonts
    local ivory = Color3.fromRGB(239, 235, 224)
    local muted = Color3.fromRGB(183, 195, 211)
    local gold = Color3.fromRGB(226, 190, 125)

    local root = create("Frame", {
        Name="PhoneHub", Size=UDim2.fromScale(1,1),
        BackgroundColor3=Color3.fromRGB(2,5,12), BackgroundTransparency=0.32,
        BorderSizePixel=0, Visible=false, ZIndex=40,
    }, self.Context.Overlay or self.Context.Content)
    self.Root = root

    local phone = create("Frame", {
        Name="PhoneBody", AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.fromScale(0.5,0.5), Size=UDim2.new(0,390,0.94,0),
        BackgroundColor3=Color3.fromRGB(9,16,29), BorderSizePixel=0,
        ClipsDescendants=true, ZIndex=41,
    }, root)
    corner(phone,30)
    stroke(phone,Color3.fromRGB(180,194,215),0.22,2)
    create("UISizeConstraint",{MinSize=Vector2.new(290,480),MaxSize=Vector2.new(430,780)},phone)
    create("UIGradient",{Rotation=135,Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(34,54,78)),
        ColorSequenceKeypoint.new(0.46,Color3.fromRGB(14,27,47)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(5,10,20)),
    })},phone)

    -- Soft ornamental wallpaper shapes behind the app grid.
    local glow = create("Frame",{Name="WallpaperGlow",AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.new(0.78,0,0.40,0),Size=UDim2.fromOffset(250,250),
        BackgroundColor3=Color3.fromRGB(75,105,145),BackgroundTransparency=0.84,
        BorderSizePixel=0,ZIndex=1},phone)
    corner(glow,125)
    local orbit = create("Frame",{Name="WallpaperOrbit",AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.new(0.78,0,0.40,0),Size=UDim2.fromOffset(205,205),
        BackgroundTransparency=1,BorderSizePixel=0,ZIndex=1},phone)
    corner(orbit,110)
    stroke(orbit,Color3.fromRGB(170,190,220),0.86,1)

    -- Device status bar.
    label(phone,"Time","09:41",11,ivory,fonts.Heading,UDim2.fromOffset(23,15),UDim2.fromOffset(55,18),4)
    label(phone,"StatusIcons","●  ▮▮▮  ▰",10,ivory,fonts.Medium,
        UDim2.new(1,-112,0,15),UDim2.fromOffset(88,18),4)
    local speaker=create("Frame",{Name="Speaker",AnchorPoint=Vector2.new(0.5,0),
        Position=UDim2.new(0.5,0,0,7),Size=UDim2.fromOffset(42,3),
        BackgroundColor3=Color3.fromRGB(105,120,143),BorderSizePixel=0,ZIndex=5},phone)
    corner(speaker,3)

    label(phone,"Brand","GACHA LEGENDS",8,gold,fonts.Heading,
        UDim2.fromOffset(23,47),UDim2.new(1,-46,0,16),4)
    label(phone,"DeviceTitle","Welcome back",25,ivory,fonts.Display,
        UDim2.fromOffset(22,66),UDim2.new(1,-65,0,34),4)
    label(phone,"DeviceSubtitle","Your journey continues.",10,muted,fonts.Body,
        UDim2.fromOffset(23,101),UDim2.new(1,-46,0,18),4)

    local close=create("TextButton",{Name="ClosePhone",Position=UDim2.new(1,-49,0,62),
        Size=UDim2.fromOffset(28,28),BackgroundColor3=Color3.fromRGB(39,53,72),
        BackgroundTransparency=0.1,BorderSizePixel=0,Text="×",TextColor3=ivory,
        TextSize=22,Font=fonts.Body,ZIndex=8},phone)
    corner(close,14)
    close.Activated:Connect(function()
        self:Close()
        if self.Context.OnPhoneDismiss then self.Context.OnPhoneDismiss() end
    end)

    local separator=create("Frame",{Name="HeaderLine",Position=UDim2.fromOffset(22,130),
        Size=UDim2.new(1,-44,0,1),BackgroundColor3=Color3.fromRGB(170,190,215),
        BackgroundTransparency=0.82,BorderSizePixel=0,ZIndex=3},phone)

    local apps={
        {Key="Characters",Name="Characters",Mark="✦",Color=Color3.fromRGB(104,132,164),Detail="Roster"},
        {Key="Summon",Name="Summon",Mark="✧",Color=Color3.fromRGB(145,112,151),Detail="Convene"},
        {Key="Shop",Name="Shop",Mark="◇",Color=Color3.fromRGB(177,139,91),Detail="Exchange"},
        {Key="Missions",Name="Missions",Mark="☷",Color=Color3.fromRGB(83,139,143),Detail="Objectives"},
        {Key="BattlePass",Name="Battle Pass",Mark="▤",Color=Color3.fromRGB(166,127,91),Detail="Season"},
        {Key="GameModes",Name="Game Modes",Mark="⚔",Color=Color3.fromRGB(132,111,158),Detail="Adventure"},
        {Key="Enchantment",Name="Enchantment",Mark="✥",Color=Color3.fromRGB(112,137,166),Detail="Traits"},
        {Key="Guild",Name="Guild",Mark="♜",Color=Color3.fromRGB(145,126,101),Detail="Community"},
        {Key="Index",Name="Index",Mark="▧",Color=Color3.fromRGB(99,139,151),Detail="Archive"},
        {Key="Raids",Name="Raids",Mark="⚑",Color=Color3.fromRGB(151,102,105),Detail="Challenges"},
        {Key="Events",Name="Events",Mark="✺",Color=Color3.fromRGB(164,131,91),Detail="Limited"},
        {Key="Profile",Name="Profile",Mark="♙",Color=Color3.fromRGB(111,128,151),Detail="Identity"},
        {Key="Settings",Name="Settings",Mark="⚙",Color=Color3.fromRGB(112,119,134),Detail="Options"},
    }

    local scroll=create("ScrollingFrame",{Name="AppGridScroll",
        Position=UDim2.fromOffset(17,145),Size=UDim2.new(1,-34,1,-213),
        BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,
        ScrollBarImageColor3=gold,AutomaticCanvasSize=Enum.AutomaticSize.Y,
        CanvasSize=UDim2.new(),ZIndex=3},phone)
    create("UIGridLayout",{CellPadding=UDim2.fromOffset(9,12),
        CellSize=UDim2.new(1/3,-7,0,91),FillDirectionMaxCells=3,
        SortOrder=Enum.SortOrder.LayoutOrder},scroll)

    for index,app in ipairs(apps) do
        local tile=create("TextButton",{Name=app.Key.."App",LayoutOrder=index,
            BackgroundColor3=Color3.fromRGB(20,32,50),BackgroundTransparency=0.12,
            BorderSizePixel=0,AutoButtonColor=false,Text="",ZIndex=4},scroll)
        corner(tile,13)
        stroke(tile,Color3.fromRGB(164,183,208),0.82,1)
        local icon=create("TextLabel",{Name="AppIcon",AnchorPoint=Vector2.new(0.5,0),
            Position=UDim2.new(0.5,0,0,7),Size=UDim2.fromOffset(43,43),
            BackgroundColor3=app.Color,BorderSizePixel=0,Text=app.Mark,
            TextColor3=ivory,TextSize=23,Font=fonts.Display,ZIndex=5},tile)
        corner(icon,13)
        label(tile,"AppName",app.Name,9,ivory,fonts.Heading,
            UDim2.new(0,2,0,54),UDim2.new(1,-4,0,15),5).TextXAlignment=Enum.TextXAlignment.Center
        label(tile,"AppDetail",app.Detail,8,muted,fonts.Body,
            UDim2.new(0,2,0,70),UDim2.new(1,-4,0,12),5).TextXAlignment=Enum.TextXAlignment.Center
        tile.MouseEnter:Connect(function() tile.BackgroundColor3=Color3.fromRGB(39,55,77) end)
        tile.MouseLeave:Connect(function() tile.BackgroundColor3=Color3.fromRGB(20,32,50) end)
        tile.Activated:Connect(function() self.Context.Navigate(app.Key) end)
    end

    local codes=create("TextButton",{Name="CodesApp",LayoutOrder=14,
        BackgroundColor3=Color3.fromRGB(56,46,34),BorderSizePixel=0,
        AutoButtonColor=false,Text="",ZIndex=4},scroll)
    corner(codes,13)
    stroke(codes,gold,0.48,1)
    local codesIcon=create("TextLabel",{AnchorPoint=Vector2.new(0.5,0),
        Position=UDim2.new(0.5,0,0,7),Size=UDim2.fromOffset(43,43),
        BackgroundColor3=Color3.fromRGB(117,86,49),BorderSizePixel=0,
        Text="⌑",TextColor3=ivory,TextSize=23,Font=fonts.Display,ZIndex=5},codes)
    corner(codesIcon,13)
    label(codes,"AppName","Codes",9,ivory,fonts.Heading,
        UDim2.new(0,2,0,54),UDim2.new(1,-4,0,15),5).TextXAlignment=Enum.TextXAlignment.Center
    label(codes,"AppDetail","Gift codes",8,muted,fonts.Body,
        UDim2.new(0,2,0,70),UDim2.new(1,-4,0,12),5).TextXAlignment=Enum.TextXAlignment.Center

    local dock=create("Frame",{Name="Dock",AnchorPoint=Vector2.new(0.5,1),
        Position=UDim2.new(0.5,0,1,-17),Size=UDim2.new(1,-36,0,43),
        BackgroundColor3=Color3.fromRGB(31,44,63),BackgroundTransparency=0.12,
        BorderSizePixel=0,ZIndex=4},phone)
    corner(dock,15)
    stroke(dock,Color3.fromRGB(171,188,210),0.86,1)
    label(dock,"DockCaption","G A C H A   L E G E N D S",8,muted,fonts.Heading,
        UDim2.fromScale(0,0),UDim2.fromScale(1,1),5).TextXAlignment=Enum.TextXAlignment.Center

    local codesPanel=create("Frame",{Name="CodesPanel",AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.fromScale(0.5,0.55),Size=UDim2.new(1,-32,0,226),
        BackgroundColor3=Color3.fromRGB(12,20,33),BorderSizePixel=0,
        Visible=false,ZIndex=12},phone)
    corner(codesPanel,15)
    stroke(codesPanel,gold,0.45,1)
    label(codesPanel,"CodesTitle","REDEEM CODE",15,ivory,fonts.Heading,
        UDim2.fromOffset(16,14),UDim2.new(1,-58,0,25),13)
    local closeCodes=create("TextButton",{Name="CloseCodes",
        Position=UDim2.new(1,-39,0,12),Size=UDim2.fromOffset(25,25),
        BackgroundColor3=Color3.fromRGB(42,55,73),BorderSizePixel=0,
        Text="×",TextColor3=ivory,TextSize=19,Font=fonts.Body,ZIndex=14},codesPanel)
    corner(closeCodes,13)
    local codeInput=create("TextBox",{Name="CodeInput",Position=UDim2.fromOffset(16,55),
        Size=UDim2.new(1,-32,0,42),BackgroundColor3=Color3.fromRGB(27,40,59),
        BorderSizePixel=0,ClearTextOnFocus=false,PlaceholderText="Enter your code",
        PlaceholderColor3=muted,Text="",TextColor3=ivory,TextSize=12,
        Font=fonts.Medium,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=13},codesPanel)
    corner(codeInput,8)
    local redeem=create("TextButton",{Name="RedeemButton",Position=UDim2.fromOffset(16,108),
        Size=UDim2.new(1,-32,0,36),BackgroundColor3=gold,BorderSizePixel=0,
        Text="REDEEM",TextColor3=Color3.fromRGB(20,25,33),TextSize=10,
        Font=fonts.Heading,ZIndex=13},codesPanel)
    corner(redeem,8)
    local status=label(codesPanel,"CodeStatus",
        "Secure code redemption is not connected yet.",9,muted,fonts.Body,
        UDim2.fromOffset(17,154),UDim2.new(1,-34,0,48),13)
    status.TextWrapped=true
    status.TextYAlignment=Enum.TextYAlignment.Top
    codes.Activated:Connect(function()
        codesPanel.Visible=true
        status.Text="Secure code redemption is not connected yet."
        codeInput:CaptureFocus()
    end)
    closeCodes.Activated:Connect(function() codesPanel.Visible=false end)
    redeem.Activated:Connect(function()
        status.Text="Redemption is unavailable until the secure server service is implemented."
    end)
end

function HomeScreen:Open()
    self:Build()
    self.Root.Visible=true
end

function HomeScreen:Close()
    if self.Root then
        self.Root.Visible=false
        local phone=self.Root:FindFirstChild("PhoneBody")
        local codes=phone and phone:FindFirstChild("CodesPanel")
        if codes then codes.Visible=false end
    end
end

return HomeScreen
