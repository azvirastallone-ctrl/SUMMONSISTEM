-- GACHA LEGENDS - PROFILE SCREEN
-- ReplicatedStorage > GachaLegendsUI > Screens > ProfileScreen
-- Shows only profile fields currently tracked by PlayerData.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProfileScreen = {}
ProfileScreen.__index = ProfileScreen

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end

function ProfileScreen.new(context)
    return setmetatable({Context = context, Root = nil, Fields = {}}, ProfileScreen)
end

function ProfileScreen:Build()
    if self.Root then return end
    local colors = self.Context.Theme.Colors
    local fonts = self.Context.Theme.Fonts
    local root = create("Frame", {
        Name = "ProfileScreen", Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = colors.Background, BorderSizePixel = 0, Visible = false,
    }, self.Context.Content)
    self.Root = root

    create("TextLabel", {
        Position = UDim2.fromOffset(28, 20), Size = UDim2.new(1, -56, 0, 36),
        BackgroundTransparency = 1, Text = "PLAYER PROFILE",
        TextColor3 = colors.Text, TextSize = 26, Font = fonts.Display,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, root)
    create("TextLabel", {
        Position = UDim2.fromOffset(30, 58), Size = UDim2.new(1, -60, 0, 18),
        BackgroundTransparency = 1, Text = "ACCOUNT SUMMARY  /  VERIFIED PLAYER DATA",
        TextColor3 = colors.AccentWarm, TextSize = 9, Font = fonts.Heading,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, root)

    local hero = create("Frame", {
        Name = "ProfileHero", Position = UDim2.fromOffset(28, 94),
        Size = UDim2.new(1, -56, 0, 118),
        BackgroundColor3 = colors.Surface, BorderSizePixel = 0,
    }, root)
    corner(hero, 12)
    create("UIStroke", {Color = colors.Border, Transparency = 0.7, Thickness = 1}, hero)

    self.Fields.Name = create("TextLabel", {
        Position = UDim2.fromOffset(20, 18), Size = UDim2.new(0.7, -20, 0, 30),
        BackgroundTransparency = 1, Text = "LOADING PROFILE",
        TextColor3 = colors.Text, TextSize = 20, Font = fonts.Display,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, hero)
    self.Fields.Username = create("TextLabel", {
        Position = UDim2.fromOffset(22, 52), Size = UDim2.new(0.7, -22, 0, 18),
        BackgroundTransparency = 1, Text = "@username",
        TextColor3 = colors.TextMuted, TextSize = 10, Font = fonts.Medium,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, hero)
    self.Fields.Level = create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -20, 0.5, 0),
        Size = UDim2.fromOffset(110, 54), BackgroundColor3 = colors.SurfaceRaised,
        Text = "LEVEL —", TextColor3 = colors.AccentWarm, TextSize = 14,
        Font = fonts.Heading,
    }, hero)
    corner(self.Fields.Level, 9)

    local grid = create("Frame", {
        Position = UDim2.fromOffset(28, 230), Size = UDim2.new(1, -56, 0, 220),
        BackgroundTransparency = 1,
    }, root)
    create("UIGridLayout", {
        CellSize = UDim2.new(0.333, -10, 0, 94),
        CellPadding = UDim2.fromOffset(12, 12),
        FillDirectionMaxCells = 3,
    }, grid)

    local metrics = {
        {"Characters", "CHARACTERS"},
        {"Weapons", "WEAPONS"},
        {"Skins", "SKINS"},
        {"Oro", "ORO"},
        {"Azuras", "AZURAS"},
        {"Experience", "ACCOUNT EXP"},
    }
    for _, metric in ipairs(metrics) do
        local card = create("Frame", {
            Name = metric[1], BackgroundColor3 = colors.Surface, BorderSizePixel = 0,
        }, grid)
        corner(card, 9)
        create("UIStroke", {Color = colors.Border, Transparency = 0.8, Thickness = 1}, card)
        create("TextLabel", {
            Position = UDim2.fromOffset(14, 13), Size = UDim2.new(1, -28, 0, 18),
            BackgroundTransparency = 1, Text = metric[2], TextColor3 = colors.TextMuted,
            TextSize = 8, Font = fonts.Heading, TextXAlignment = Enum.TextXAlignment.Left,
        }, card)
        self.Fields[metric[1]] = create("TextLabel", {
            Position = UDim2.fromOffset(14, 37), Size = UDim2.new(1, -28, 0, 34),
            BackgroundTransparency = 1, Text = "—", TextColor3 = colors.Text,
            TextSize = 19, Font = fonts.Display, TextXAlignment = Enum.TextXAlignment.Left,
        }, card)
    end

    self.Status = create("TextLabel", {
        Position = UDim2.new(0, 30, 1, -34), Size = UDim2.new(1, -60, 0, 18),
        BackgroundTransparency = 1, Text = "PROFILE DATA IS READ-ONLY",
        TextColor3 = colors.TextMuted, TextSize = 8, Font = fonts.Medium,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, root)
end

function ProfileScreen:Refresh()
    local remotes = ReplicatedStorage:WaitForChild("GachaLegendsUI"):WaitForChild("Remotes", 10)
    local request = remotes and remotes:FindFirstChild("GetProfileSummary")
    if not request then
        self.Status.Text = "PROFILE SERVICE UNAVAILABLE"
        return
    end

    local ok, data = pcall(function() return request:InvokeServer() end)
    if not ok or type(data) ~= "table" or data.Success ~= true then
        self.Status.Text = "PROFILE DATA COULD NOT BE LOADED"
        return
    end

    self.Fields.Name.Text = tostring(data.DisplayName or data.Username or "PLAYER")
    self.Fields.Username.Text = "@" .. tostring(data.Username or "unknown")
    self.Fields.Level.Text = "LEVEL " .. tostring(data.Level or 1)
    self.Fields.Characters.Text = tostring(data.CharactersOwned or 0)
    self.Fields.Weapons.Text = tostring(data.WeaponsOwned or 0)
    self.Fields.Skins.Text = tostring(data.SkinsOwned or 0)
    self.Fields.Oro.Text = tostring(data.Oro or 0)
    self.Fields.Azuras.Text = tostring(data.Azuras or 0)
    self.Fields.Experience.Text = tostring(data.Experience or 0) .. " / " .. tostring(data.ExperienceToNext or 0)
    self.Status.Text = "PROFILE DATA IS READ-ONLY  /  COSMETIC CUSTOMIZATION COMING LATER"
end

function ProfileScreen:Open()
    self:Build()
    self.Root.Visible = true
    self:Refresh()
end

function ProfileScreen:Close()
    if self.Root then self.Root.Visible = false end
end

return ProfileScreen
