--========================================================
-- GACHA LEGENDS - MISSIONS SCREEN
-- ReplicatedStorage > GachaLegendsUI > Screens > MissionsScreen
--
-- Read-only mission catalog preview. No progress or claim is simulated.
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MissionConfig = require(
    ReplicatedStorage:WaitForChild("GachaLegendsUI"):WaitForChild("Config"):WaitForChild("MissionConfig")
)

local MissionsScreen = {}
MissionsScreen.__index = MissionsScreen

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
        Transparency = transparency or 0.82,
        Thickness = thickness or 1,
    }, parent)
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

local function formatNumber(value)
    local text = tostring(math.floor(tonumber(value) or 0))
    local reversed = string.reverse(text)
    local grouped = string.gsub(reversed, "(%d%d%d)", "%1,")
    grouped = string.reverse(grouped)
    if string.sub(grouped, 1, 1) == "," then
        grouped = string.sub(grouped, 2)
    end
    return grouped
end

function MissionsScreen.new(context)
    return setmetatable({
        Context = context,
        Root = nil,
        SelectedCategory = "Daily",
    }, MissionsScreen)
end

function MissionsScreen:Build()
    if self.Root then
        return
    end

    local colors = self.Context.Theme.Colors
    local fonts = self.Context.Theme.Fonts

    local root = create("Frame", {
        Name = "MissionsScreen",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    }, self.Context.Content)
    self.Root = root

    label(root, "Title", "MISSIONS", 25, colors.Text, fonts.Display,
        UDim2.fromOffset(2, 0), UDim2.new(0.7, 0, 0, 32))
    label(root, "Subtitle", "OPERATIONS  /  OBJECTIVES  /  BATTLE PASS EXP", 9,
        colors.TextMuted, fonts.Heading,
        UDim2.fromOffset(3, 34), UDim2.new(0.9, 0, 0, 18))

    local overview = create("Frame", {
        Name = "ProgressionOverview",
        Position = UDim2.fromOffset(0, 61),
        Size = UDim2.new(1, 0, 0, 82),
        BackgroundColor3 = colors.Surface,
        BorderSizePixel = 0,
    }, root)
    corner(overview, 8)
    stroke(overview, colors.Border, 0.8)

    label(overview, "BPLabel", "BATTLE PASS PROGRESSION", 9, colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(14, 9), UDim2.new(0.6, 0, 0, 16))
    label(overview, "BPValue", "215,028 BP EXP = LEVEL 100", 15, colors.Text, fonts.Display,
        UDim2.fromOffset(14, 29), UDim2.new(0.65, 0, 0, 23))
    label(overview, "BPNote", "DAILY MISSIONS + MATCHES + WEEKLIES + SEASON MILESTONES", 8,
        colors.TextMuted, fonts.Medium,
        UDim2.fromOffset(14, 57), UDim2.new(0.72, 0, 0, 13))

    local status = create("TextLabel", {
        Name = "BalanceStatus",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -13, 0.5, 0),
        Size = UDim2.fromOffset(145, 32),
        BackgroundColor3 = colors.SurfaceRaised,
        BorderSizePixel = 0,
        Text = "BALANCE: SET",
        TextColor3 = colors.Success,
        TextSize = 8,
        Font = fonts.Heading,
    }, overview)
    corner(status, 5)

    local categoryBar = create("Frame", {
        Name = "CategoryBar",
        Position = UDim2.fromOffset(0, 153),
        Size = UDim2.new(1, 0, 0, 39),
        BackgroundTransparency = 1,
    }, root)

    local categoryButtons = {}
    local categories = {
        {Key = "Daily", Text = "DAILY"},
        {Key = "Weekly", Text = "WEEKLY"},
        {Key = "Milestones", Text = "MILESTONES"},
    }

    for index, data in ipairs(categories) do
        local button = create("TextButton", {
            Name = data.Key .. "Button",
            Position = UDim2.new((index - 1) / 3, 0, 0, 0),
            Size = UDim2.new(1 / 3, -7, 1, 0),
            BackgroundColor3 = colors.Surface,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = data.Text,
            TextColor3 = colors.TextSecondary,
            TextSize = 9,
            Font = fonts.Heading,
        }, categoryBar)
        corner(button, 6)
        stroke(button, colors.Border, 0.82)
        button.Activated:Connect(function()
            self:SelectCategory(data.Key)
        end)
        categoryButtons[data.Key] = button
    end

    self.CategoryButtons = categoryButtons

    self.MissionScroll = create("ScrollingFrame", {
        Name = "MissionList",
        Position = UDim2.fromOffset(0, 202),
        Size = UDim2.new(1, 0, 1, -202),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.Border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, root)

    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(10, 10),
        CellSize = UDim2.new(0.5, -6, 0, 124),
        FillDirectionMaxCells = 2,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.MissionScroll)

    self:SelectCategory("Daily")
end

function MissionsScreen:SelectCategory(category)
    local missions = MissionConfig.Individual[category]
    if not missions then
        return
    end

    self.SelectedCategory = category

    local colors = self.Context.Theme.Colors
    local fonts = self.Context.Theme.Fonts

    for key, button in pairs(self.CategoryButtons) do
        local selected = key == category
        button.BackgroundColor3 = selected and colors.AccentWarm or colors.Surface
        button.TextColor3 = selected and colors.BackgroundDeep or colors.TextSecondary
    end

    for _, child in ipairs(self.MissionScroll:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    local displayMissions = {}
    for _, mission in ipairs(missions) do
        table.insert(displayMissions, mission)
    end
    if category == "Daily" and MissionConfig.Individual.DailyCompletionBonus then
        table.insert(displayMissions, MissionConfig.Individual.DailyCompletionBonus)
    end

    for index, mission in ipairs(displayMissions) do
        local card = create("Frame", {
            Name = mission.Id,
            LayoutOrder = index,
            BackgroundColor3 = colors.Surface,
            BorderSizePixel = 0,
        }, self.MissionScroll)
        corner(card, 7)
        stroke(card, colors.Border, 0.84)

        label(card, "MissionTitle", mission.Title, 11, colors.Text, fonts.Heading,
            UDim2.fromOffset(12, 9), UDim2.new(1, -24, 0, 20))

        local description = label(card, "Description", mission.Description, 9,
            colors.TextSecondary, fonts.Body,
            UDim2.fromOffset(12, 34), UDim2.new(1, -24, 0, 31))
        description.TextWrapped = true
        description.TextYAlignment = Enum.TextYAlignment.Top

        label(card, "Objective", mission.RequiresAllDailyClaims and "UNLOCK  /  CLAIM ALL DAILY MISSIONS"
                or ("OBJECTIVE  /  " .. formatNumber(mission.Target)), 8,
            colors.TextMuted, fonts.Medium,
            UDim2.fromOffset(12, 70), UDim2.new(0.55, -12, 0, 15))

        label(card, "Reward", "+" .. formatNumber(mission.BPExp) .. " BP EXP", 9,
            colors.AccentWarm, fonts.Heading,
            UDim2.new(0.55, 0, 0, 70), UDim2.new(0.45, -12, 0, 15))
    end
end

function MissionsScreen:Open()
    self:Build()
    self.Root.Visible = true
end

function MissionsScreen:Close()
    if self.Root then
        self.Root.Visible = false
    end
end

return MissionsScreen
