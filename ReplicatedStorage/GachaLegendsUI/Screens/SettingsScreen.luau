-- GACHA LEGENDS - SETTINGS SCREEN
-- ReplicatedStorage > GachaLegendsUI > Screens > SettingsScreen
-- Preferences persist through SettingsService; presentation hooks are applied by client systems.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsScreen = {}
SettingsScreen.__index = SettingsScreen

local ORDER = {
    {Key = "MusicVolume", Label = "MUSIC VOLUME", Description = "Lobby and gameplay music level.", Kind = "Volume"},
    {Key = "SFXVolume", Label = "SOUND EFFECTS", Description = "Interface and combat sound level.", Kind = "Volume"},
    {Key = "ScreenShake", Label = "SCREEN SHAKE", Description = "Allow camera shake from gameplay effects.", Kind = "Toggle"},
    {Key = "DamageNumbers", Label = "DAMAGE NUMBERS", Description = "Show damage values during combat.", Kind = "Toggle"},
    {Key = "ReducedEffects", Label = "REDUCED EFFECTS", Description = "Reduce non-essential visual effects.", Kind = "Toggle"},
}

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end

function SettingsScreen.new(context)
    return setmetatable({Context = context, Root = nil, Values = {}, Rows = {}}, SettingsScreen)
end

function SettingsScreen:Build()
    if self.Root then return end
    local colors = self.Context.Theme.Colors
    local fonts = self.Context.Theme.Fonts
    local root = create("Frame", {
        Name = "SettingsScreen",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = colors.Background,
        BorderSizePixel = 0,
        Visible = false,
    }, self.Context.Content)
    self.Root = root

    local title = create("TextLabel", {
        Name = "Title", Position = UDim2.fromOffset(28, 20),
        Size = UDim2.new(1, -56, 0, 36), BackgroundTransparency = 1,
        Text = "SETTINGS", TextColor3 = colors.Text, TextSize = 26,
        Font = fonts.Display, TextXAlignment = Enum.TextXAlignment.Left,
    }, root)
    local subtitle = create("TextLabel", {
        Name = "Subtitle", Position = UDim2.fromOffset(30, 58),
        Size = UDim2.new(1, -60, 0, 20), BackgroundTransparency = 1,
        Text = "PREFERENCES  /  SAVED TO YOUR PLAYER PROFILE",
        TextColor3 = colors.AccentWarm, TextSize = 9, Font = fonts.Heading,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, root)

    local scroll = create("ScrollingFrame", {
        Name = "SettingsList", Position = UDim2.fromOffset(28, 96),
        Size = UDim2.new(1, -56, 1, -138), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.Accent, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, root)
    create("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, scroll)

    for index, item in ipairs(ORDER) do
        local row = create("Frame", {
            Name = item.Key, LayoutOrder = index,
            Size = UDim2.new(1, 0, 0, 78),
            BackgroundColor3 = colors.Surface, BorderSizePixel = 0,
        }, scroll)
        corner(row, 9)
        create("UIStroke", {Color = colors.Border, Transparency = 0.78, Thickness = 1}, row)

        local heading = create("TextLabel", {
            Position = UDim2.fromOffset(16, 12), Size = UDim2.new(0.62, -16, 0, 20),
            BackgroundTransparency = 1, Text = item.Label, TextColor3 = colors.Text,
            TextSize = 11, Font = fonts.Heading, TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local description = create("TextLabel", {
            Position = UDim2.fromOffset(16, 36), Size = UDim2.new(0.68, -16, 0, 24),
            BackgroundTransparency = 1, Text = item.Description, TextColor3 = colors.TextMuted,
            TextSize = 9, Font = fonts.Body, TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local value = create("TextButton", {
            Name = "Value", AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.new(0.25, -8, 0, 38),
            BackgroundColor3 = colors.SurfaceRaised, BorderSizePixel = 0,
            Text = "—", TextColor3 = colors.AccentWarm, TextSize = 10,
            Font = fonts.Heading, AutoButtonColor = true,
        }, row)
        corner(value, 7)
        value.Activated:Connect(function()
            self:Change(item)
        end)
        self.Rows[item.Key] = value
    end

    self.Status = create("TextLabel", {
        Name = "Status", AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 30, 1, -12), Size = UDim2.new(1, -60, 0, 16),
        BackgroundTransparency = 1, Text = "CHANGES SAVE AUTOMATICALLY",
        TextColor3 = colors.TextMuted, TextSize = 8, Font = fonts.Medium,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, root)
end

function SettingsScreen:Render()
    for _, item in ipairs(ORDER) do
        local button = self.Rows[item.Key]
        local value = self.Values[item.Key]
        if button then
            if item.Kind == "Volume" then
                button.Text = tostring(math.floor((tonumber(value) or 0) * 100 + 0.5)) .. "%"
            else
                button.Text = value == true and "ON" or "OFF"
            end
        end
    end
end

function SettingsScreen:Refresh()
    local remotes = ReplicatedStorage:WaitForChild("GachaLegendsUI"):WaitForChild("Remotes", 10)
    local request = remotes and remotes:FindFirstChild("GetSettings")
    if not request then
        self.Status.Text = "SETTINGS SERVICE UNAVAILABLE"
        return
    end
    local ok, response = pcall(function() return request:InvokeServer() end)
    if not ok or type(response) ~= "table" or response.Success ~= true then
        self.Status.Text = "COULD NOT LOAD SETTINGS"
        return
    end
    self.Values = response.Settings or {}
    self:Render()
    self.Status.Text = "CHANGES SAVE AUTOMATICALLY"
end

function SettingsScreen:Change(item)
    local remotes = ReplicatedStorage:WaitForChild("GachaLegendsUI"):WaitForChild("Remotes", 10)
    local update = remotes and remotes:FindFirstChild("UpdateSetting")
    if not update then
        self.Status.Text = "SETTINGS SERVICE UNAVAILABLE"
        return
    end

    local current = self.Values[item.Key]
    local nextValue
    if item.Kind == "Volume" then
        local steps = {0, 0.25, 0.5, 0.75, 1}
        local currentIndex = 1
        for index, step in ipairs(steps) do
            if math.abs((tonumber(current) or 1) - step) < 0.01 then currentIndex = index break end
        end
        nextValue = steps[(currentIndex % #steps) + 1]
    else
        nextValue = current ~= true
    end

    local ok, response = pcall(function()
        return update:InvokeServer(item.Key, nextValue)
    end)
    if ok and type(response) == "table" and response.Success == true then
        self.Values = response.Settings or self.Values
        self:Render()
        self.Status.Text = "SETTING SAVED"
    else
        self.Status.Text = "SAVE FAILED  /  " .. tostring(type(response) == "table" and response.Error or "REQUEST_FAILED")
    end
end

function SettingsScreen:Open()
    self:Build()
    self.Root.Visible = true
    self:Refresh()
end

function SettingsScreen:Close()
    if self.Root then self.Root.Visible = false end
end

return SettingsScreen
