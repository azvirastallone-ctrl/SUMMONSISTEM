--========================================================
-- GACHA LEGENDS - BATTLE PASS SCREEN
-- ReplicatedStorage > GachaLegendsUI > Screens > BattlePassScreen
--
-- Read-only presentation of the 100-level reward tracks.
-- No claim, purchase, XP, or persistence action is enabled here.
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI")
local BattlePassConfig = require(
    Shared:WaitForChild("Config"):WaitForChild("BattlePassConfig")
)

local BattlePassScreen = {}
BattlePassScreen.__index = BattlePassScreen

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
        Transparency = transparency or 0.8,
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

local function rewardText(item)
    local amount = tonumber(item.Amount) or 1
    if item.Type == "Currency" then
        return formatNumber(amount) .. " " .. tostring(item.Currency or item.Name)
    elseif item.Type == "UnitWeaponBundle" then
        local prefix = item.Indicator and ("[" .. item.Indicator .. "] ") or ""
        if item.IsDuplicate then
            return prefix .. "Duplicate: " .. tostring(item.UnitKey) .. " + " .. tostring(item.WeaponKey)
        end
        return prefix .. tostring(item.UnitKey) .. " + " .. tostring(item.WeaponKey)
    elseif item.Type == "WeaponToken" or item.Type == "UnitToken" then
        return tostring(amount) .. "x " .. tostring(item.Name)
    elseif amount > 1 then
        return tostring(amount) .. "x " .. tostring(item.Name)
    end
    return tostring(item.Name)
end

function BattlePassScreen.new(context)
    return setmetatable({
        Context = context,
        Root = nil,
        SelectedPath = "F2P",
        Cards = {},
        State = nil,
        StateConnection = nil,
        SeasonTag = nil,
        ProgressLabel = nil,
        ProgressHint = nil,
        ProgressFill = nil,
    }, BattlePassScreen)
end

function BattlePassScreen:Build()
    if self.Root then
        return
    end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local fonts = theme.Fonts

    local root = create("Frame", {
        Name = "BattlePassScreen",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    }, self.Context.Content)
    self.Root = root

    label(root, "Title", "BATTLE PASS", 25, colors.Text, fonts.Display,
        UDim2.fromOffset(2, 0), UDim2.new(0.7, 0, 0, 32))
    label(root, "Subtitle", "100 LEVELS  /  TWO REWARD PATHS  /  SEASON PROGRESSION", 9,
        colors.TextMuted, fonts.Heading,
        UDim2.fromOffset(3, 34), UDim2.new(0.9, 0, 0, 18))

    local overview = create("Frame", {
        Name = "Overview",
        Position = UDim2.fromOffset(0, 61),
        Size = UDim2.new(1, 0, 0, 92),
        BackgroundColor3 = colors.Surface,
        BorderSizePixel = 0,
    }, root)
    corner(overview, 8)
    stroke(overview, colors.Border, 0.78)

    label(overview, "SeasonLabel", "SEASON REWARD TRACK", 9, colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(15, 10), UDim2.new(0.5, 0, 0, 16))
    self.ProgressLabel = label(overview, "ProgressLabel", "LEVEL 1 / 100", 16, colors.Text, fonts.Display,
        UDim2.fromOffset(15, 31), UDim2.new(0.42, 0, 0, 24))
    self.ProgressHint = label(overview, "ProgressHint", "0 / 215,028 BP EXP", 8,
        colors.TextMuted, fonts.Medium,
        UDim2.fromOffset(15, 62), UDim2.new(0.66, 0, 0, 14))
    local progressBar = create("Frame", {
        Name = "ProgressBar",
        Position = UDim2.fromOffset(15, 81),
        Size = UDim2.new(0.64, 0, 0, 4),
        BackgroundColor3 = colors.BackgroundDeep,
        BorderSizePixel = 0,
    }, overview)
    corner(progressBar, 3)
    self.ProgressFill = create("Frame", {
        Name = "Fill",
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = colors.AccentWarm,
        BorderSizePixel = 0,
    }, progressBar)
    corner(self.ProgressFill, 3)

    local seasonTag = create("TextLabel", {
        Name = "SeasonTag",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 13),
        Size = UDim2.fromOffset(116, 25),
        BackgroundColor3 = colors.SurfaceRaised,
        BorderSizePixel = 0,
        Text = tostring(BattlePassConfig.Season.DurationDays) .. " DAY SEASON",
        TextColor3 = colors.TextSecondary,
        TextSize = 8,
        Font = fonts.Heading,
    }, overview)
    corner(seasonTag, 5)
    self.SeasonTag = seasonTag

    local pathTabs = create("Frame", {
        Name = "PathTabs",
        Position = UDim2.fromOffset(0, 164),
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundTransparency = 1,
    }, root)

    local freeButton = create("TextButton", {
        Name = "F2PPathButton",
        Size = UDim2.new(0.5, -5, 1, 0),
        BackgroundColor3 = colors.AccentWarm,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "FREE PATH  /  F2P",
        TextColor3 = colors.BackgroundDeep,
        TextSize = 10,
        Font = fonts.Heading,
    }, pathTabs)
    corner(freeButton, 6)

    local premiumButton = create("TextButton", {
        Name = "P2WPathButton",
        Position = UDim2.new(0.5, 5, 0, 0),
        Size = UDim2.new(0.5, -5, 1, 0),
        BackgroundColor3 = colors.Surface,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "PREMIUM PATH  /  P2W",
        TextColor3 = colors.TextSecondary,
        TextSize = 10,
        Font = fonts.Heading,
    }, pathTabs)
    corner(premiumButton, 6)
    stroke(premiumButton, colors.Border, 0.72)

    local totals = create("Frame", {
        Name = "CurrencyTotals",
        Position = UDim2.fromOffset(0, 214),
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = colors.BackgroundDeep,
        BorderSizePixel = 0,
    }, root)
    corner(totals, 6)
    label(totals, "OroTotal", "TOTAL ORO  —", 9, colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(13, 0), UDim2.new(0.5, -13, 1, 0))
    label(totals, "AzurasTotal", "TOTAL AZURAS  —", 9, colors.Text, fonts.Heading,
        UDim2.new(0.5, 8, 0, 0), UDim2.new(0.5, -20, 1, 0))

    self.RewardScroll = create("ScrollingFrame", {
        Name = "RewardTrack",
        Position = UDim2.fromOffset(0, 271),
        Size = UDim2.new(1, 0, 1, -271),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.Border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, root)

    self.Grid = create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(10, 10),
        CellSize = UDim2.new(0.5, -6, 0, 112),
        FillDirectionMaxCells = 2,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.RewardScroll)

    freeButton.Activated:Connect(function()
        self:SelectPath("F2P")
    end)
    premiumButton.Activated:Connect(function()
        self:SelectPath("P2W")
    end)

    self.FreeButton = freeButton
    self.PremiumButton = premiumButton
    self.OroTotal = totals.OroTotal
    self.AzurasTotal = totals.AzurasTotal
    self:SelectPath("F2P")
end

function BattlePassScreen:SelectPath(pathKey)
    local path = BattlePassConfig.Paths[pathKey]
    if not path then
        return
    end

    self.SelectedPath = pathKey
    local colors = self.Context.Theme.Colors
    local fonts = self.Context.Theme.Fonts

    local selectedColor = colors.AccentWarm
    self.FreeButton.BackgroundColor3 = pathKey == "F2P" and selectedColor or colors.Surface
    self.FreeButton.TextColor3 = pathKey == "F2P" and colors.BackgroundDeep or colors.TextSecondary
    self.PremiumButton.BackgroundColor3 = pathKey == "P2W" and selectedColor or colors.Surface
    self.PremiumButton.TextColor3 = pathKey == "P2W" and colors.BackgroundDeep or colors.TextSecondary

    self.OroTotal.Text = "TOTAL ORO  " .. formatNumber(path.CurrencyTotals.Oro)
    self.AzurasTotal.Text = "TOTAL AZURAS  " .. formatNumber(path.CurrencyTotals.Azuras)

    for _, child in ipairs(self.RewardScroll:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    for levelNumber, levelData in ipairs(path.Levels) do
        local card = create("Frame", {
            Name = "Level" .. levelNumber,
            LayoutOrder = levelNumber,
            BackgroundColor3 = colors.Surface,
            BorderSizePixel = 0,
        }, self.RewardScroll)
        corner(card, 7)
        stroke(card, colors.Border, 0.82)

        local levelBadge = create("TextLabel", {
            Name = "LevelNumber",
            Position = UDim2.fromOffset(10, 9),
            Size = UDim2.fromOffset(43, 22),
            BackgroundColor3 = colors.SurfaceRaised,
            BorderSizePixel = 0,
            Text = string.format("%03d", levelNumber),
            TextColor3 = colors.AccentWarm,
            TextSize = 10,
            Font = fonts.Heading,
        }, card)
        corner(levelBadge, 4)

        label(card, "Tier", string.upper(levelData.Tier), 8, colors.TextMuted, fonts.Heading,
            UDim2.fromOffset(61, 9), UDim2.new(1, -70, 0, 22))

        local lines = {}
        for _, item in ipairs(levelData.Rewards) do
            table.insert(lines, rewardText(item))
        end
        local rewardLabel = label(card, "Rewards", table.concat(lines, "\n"), 9,
            colors.Text, fonts.Medium,
            UDim2.fromOffset(11, 39), UDim2.new(1, -22, 1, -47))
        rewardLabel.TextWrapped = true
        rewardLabel.TextYAlignment = Enum.TextYAlignment.Top
        rewardLabel.TextTruncate = Enum.TextTruncate.AtEnd

        if levelNumber == 100 then
            stroke(card, colors.AccentWarm, 0.3, 1.5)
        end
    end
end

function BattlePassScreen:ApplyProgressState(state)
    if type(state) ~= "table" or not state.Success then
        return
    end

    self.State = state
    local bp = state.BattlePass or {}
    local level = math.clamp(math.floor(tonumber(bp.Level) or 1), 1, 100)
    local xp = math.max(0, math.floor(tonumber(bp.XP) or 0))
    local total = math.max(1, math.floor(tonumber(bp.TotalXPForLevel100) or 215028))
    local into = math.max(0, math.floor(tonumber(bp.XPIntoLevel) or 0))
    local required = math.max(0, math.floor(tonumber(bp.XPForNextLevel) or 0))

    self.ProgressLabel.Text = "LEVEL " .. tostring(level) .. " / 100"
    if level >= 100 then
        self.ProgressHint.Text = formatNumber(xp) .. " / " .. formatNumber(total) .. " BP EXP  /  COMPLETE"
        self.ProgressFill.Size = UDim2.new(1, 0, 1, 0)
    else
        self.ProgressHint.Text = formatNumber(xp) .. " TOTAL  /  "
            .. formatNumber(into) .. " OF " .. formatNumber(required) .. " TO NEXT LEVEL"
        self.ProgressFill.Size = UDim2.new(math.clamp(xp / total, 0, 1), 0, 1, 0)
    end

    if not state.SeasonConfigured then
        self.SeasonTag.Text = "DATE PENDING"
    elseif state.SeasonActive then
        self.SeasonTag.Text = tostring(state.SeasonDay or 1) .. " / 45 DAYS"
    else
        self.SeasonTag.Text = string.upper(tostring(state.SeasonStatus or "INACTIVE"))
    end
end

function BattlePassScreen:RefreshProgress()
    local remotes = Shared:WaitForChild("Remotes", 10)
    if not remotes then
        return
    end

    local getState = remotes:WaitForChild("GetMissionState", 10)
    local updated = remotes:WaitForChild("MissionStateUpdated", 10)
    if not getState or not updated then
        return
    end

    if not self.StateConnection then
        self.StateConnection = updated.OnClientEvent:Connect(function(state)
            self:ApplyProgressState(state)
        end)
    end

    local ok, state = pcall(function()
        return getState:InvokeServer()
    end)
    if ok then
        self:ApplyProgressState(state)
    end
end

function BattlePassScreen:Open()
    self:Build()
    self.Root.Visible = true
    self:RefreshProgress()
end

function BattlePassScreen:Close()
    if self.Root then
        self.Root.Visible = false
    end
end

return BattlePassScreen
