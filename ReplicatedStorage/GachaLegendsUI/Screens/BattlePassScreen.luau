--========================================================
-- GACHA LEGENDS - THREE-LANE BATTLE PASS
-- ReplicatedStorage > GachaLegendsUI > Screens > BattlePassScreen
--
-- 100 shared XP levels, three independent horizontal reward tracks.
-- Reward claiming and paid purchases remain server-authoritative and
-- are intentionally not exposed as client-side grants in this screen.
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI")
local BattlePassConfig = require(Shared:WaitForChild("Config"):WaitForChild("BattlePassConfig"))

local BattlePassScreen = {}
BattlePassScreen.__index = BattlePassScreen

local PATHS = {
    {Key = "F2P", Title = "FREE PASS", Subtitle = "40 PULLS", Color = Color3.fromRGB(190, 184, 171)},
    {Key = "PREMIUM", Title = "PREMIUM PASS", Subtitle = "80 EXTRA PULLS", Color = Color3.fromRGB(222, 65, 205)},
    {Key = "ULTIMATE", Title = "ULTIMATE PASS", Subtitle = "160 EXTRA PULLS", Color = Color3.fromRGB(245, 174, 55)},
}

local CELL_WIDTH = 112
local CELL_GAP = 7
local LABEL_WIDTH = 142
local ROW_HEIGHT = 112
local HEADER_HEIGHT = 34
local TRACK_WIDTH = LABEL_WIDTH + 100 * (CELL_WIDTH + CELL_GAP) + 12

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
        State = nil,
        StateConnection = nil,
        SeasonTag = nil,
        ProgressLabel = nil,
        ProgressHint = nil,
        ProgressFill = nil,
        RewardCells = {},
        PathStatusLabels = {},
    }, BattlePassScreen)
end

function BattlePassScreen:Build()
    if self.Root then return end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local fonts = theme.Fonts

    local root = create("Frame", {
        Name = "BattlePassScreen",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
        ClipsDescendants = true,
    }, self.Context.Content)
    self.Root = root

    local atmosphere = create("Frame", {
        Name = "CinematicAtmosphere",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = colors.BackgroundDeep,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        ZIndex = 0,
    }, root)
    create("UIGradient", {
        Rotation = 24,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 12, 13)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(9, 9, 10)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(6, 6, 7)),
        }),
    }, atmosphere)

    label(root, "Title", "SMASH PASS", 25, colors.Text, fonts.Display,
        UDim2.fromOffset(2, 0), UDim2.new(0.65, 0, 0, 32))
    label(root, "Subtitle", "CHAPTER 01  /  100 STAGES  /  THREE REWARD TRACKS", 9,
        colors.TextMuted, fonts.Heading,
        UDim2.fromOffset(3, 34), UDim2.new(0.9, 0, 0, 18))

    local overview = create("Frame", {
        Name = "Overview",
        Position = UDim2.fromOffset(0, 59),
        Size = UDim2.new(1, 0, 0, 86),
        BackgroundColor3 = colors.Surface,
        BorderSizePixel = 0,
    }, root)
    corner(overview, 8)
    stroke(overview, colors.Border, 0.78)

    label(overview, "SeasonLabel", "SEASON REWARD PROGRESS", 9, colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(15, 8), UDim2.new(0.5, 0, 0, 16))
    self.ProgressLabel = label(overview, "ProgressLabel", "LEVEL 1 / 100", 17, colors.Text, fonts.Display,
        UDim2.fromOffset(15, 27), UDim2.new(0.42, 0, 0, 24))
    self.ProgressHint = label(overview, "ProgressHint", "0 / 215,028 BP EXP", 8,
        colors.TextMuted, fonts.Medium,
        UDim2.fromOffset(15, 55), UDim2.new(0.66, 0, 0, 13))

    local progressBar = create("Frame", {
        Name = "ProgressBar",
        Position = UDim2.fromOffset(15, 73),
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

    self.SeasonTag = create("TextLabel", {
        Name = "SeasonTag",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 12),
        Size = UDim2.fromOffset(126, 25),
        BackgroundColor3 = colors.SurfaceRaised,
        BorderSizePixel = 0,
        Text = tostring(BattlePassConfig.Season.DurationDays) .. " DAY SEASON",
        TextColor3 = colors.TextSecondary,
        TextSize = 8,
        Font = fonts.Heading,
    }, overview)
    corner(self.SeasonTag, 5)

    local totals = create("Frame", {
        Name = "PullTotals",
        Position = UDim2.fromOffset(0, 153),
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = colors.BackgroundDeep,
        BorderSizePixel = 0,
    }, root)
    corner(totals, 6)
    label(totals, "FreeTotal", "FREE  40 PULLS  /  6,400 AZURAS", 9,
        PATHS[1].Color, fonts.Heading, UDim2.fromScale(0, 0), UDim2.new(0.333, 0, 1, 0))
    label(totals, "PremiumTotal", "PREMIUM  +80  /  12,800", 9,
        PATHS[2].Color, fonts.Heading, UDim2.new(0.333, 0, 0, 0), UDim2.new(0.334, 0, 1, 0))
    label(totals, "UltimateTotal", "ULTIMATE  +160  /  25,600", 9,
        PATHS[3].Color, fonts.Heading, UDim2.new(0.667, 0, 0, 0), UDim2.new(0.333, 0, 1, 0))

    local trackFrame = create("Frame", {
        Name = "ThreeLaneTrack",
        Position = UDim2.fromOffset(0, 202),
        Size = UDim2.new(1, 0, 1, -202),
        BackgroundColor3 = colors.BackgroundDeep,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, root)
    corner(trackFrame, 7)

    self.TrackScroll = create("ScrollingFrame", {
        Name = "HorizontalRewardTrack",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 5,
        ScrollBarImageColor3 = colors.Border,
        ScrollingDirection = Enum.ScrollingDirection.X,
        CanvasSize = UDim2.fromOffset(TRACK_WIDTH, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.None,
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
    }, trackFrame)

    local trackContent = create("Frame", {
        Name = "TrackContent",
        Size = UDim2.fromOffset(TRACK_WIDTH, HEADER_HEIGHT + ROW_HEIGHT * 3 + 18),
        BackgroundTransparency = 1,
    }, self.TrackScroll)

    local stageHeader = create("Frame", {
        Name = "StageHeader",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
        BackgroundColor3 = colors.Surface,
        BorderSizePixel = 0,
    }, trackContent)
    label(stageHeader, "StageLabel", "STAGE", 9, colors.TextMuted, fonts.Heading,
        UDim2.fromOffset(14, 0), UDim2.fromOffset(LABEL_WIDTH - 14, HEADER_HEIGHT))

    for level = 1, 100 do
        local x = LABEL_WIDTH + 6 + (level - 1) * (CELL_WIDTH + CELL_GAP)
        local stage = create("TextLabel", {
            Name = "Stage" .. level,
            Position = UDim2.fromOffset(x, 4),
            Size = UDim2.fromOffset(CELL_WIDTH, HEADER_HEIGHT - 8),
            BackgroundColor3 = colors.SurfaceRaised,
            BorderSizePixel = 0,
            Text = tostring(level),
            TextColor3 = colors.TextSecondary,
            TextSize = 9,
            Font = fonts.Heading,
        }, stageHeader)
        corner(stage, 4)
    end

    for rowIndex, pathInfo in ipairs(PATHS) do
        local y = HEADER_HEIGHT + 6 + (rowIndex - 1) * (ROW_HEIGHT + 5)
        local path = BattlePassConfig.Paths[pathInfo.Key]
        local left = create("Frame", {
            Name = pathInfo.Key .. "Label",
            Position = UDim2.fromOffset(0, y),
            Size = UDim2.fromOffset(LABEL_WIDTH, ROW_HEIGHT),
            BackgroundColor3 = pathInfo.Color,
            BorderSizePixel = 0,
        }, trackContent)
        corner(left, 7)

        local title = label(left, "PathTitle", pathInfo.Title, 10, Color3.new(1, 1, 1), fonts.Heading,
            UDim2.fromOffset(11, 13), UDim2.new(1, -18, 0, 20))
        title.TextWrapped = true
        label(left, "PullCount", pathInfo.Subtitle, 9, Color3.new(1, 1, 1), fonts.Heading,
            UDim2.fromOffset(11, 38), UDim2.new(1, -18, 0, 16))
        local status = label(left, "OwnershipStatus", pathInfo.Key == "F2P" and "ALWAYS AVAILABLE" or "LOCKED",
            8, Color3.new(1, 1, 1), fonts.Medium,
            UDim2.fromOffset(11, 70), UDim2.new(1, -18, 0, 25))
        status.TextWrapped = true
        self.PathStatusLabels[pathInfo.Key] = status

        for levelNumber, levelData in ipairs(path.Levels) do
            local x = LABEL_WIDTH + 6 + (levelNumber - 1) * (CELL_WIDTH + CELL_GAP)
            local cell = create("Frame", {
                Name = pathInfo.Key .. "_Level" .. levelNumber,
                Position = UDim2.fromOffset(x, y),
                Size = UDim2.fromOffset(CELL_WIDTH, ROW_HEIGHT),
                BackgroundColor3 = colors.Surface,
                BorderSizePixel = 0,
                ClipsDescendants = true,
            }, trackContent)
            corner(cell, 6)
            stroke(cell, pathInfo.Color, 0.48, 1)

            local tier = label(cell, "Tier", string.upper(levelData.Tier), 7, pathInfo.Color, fonts.Heading,
                UDim2.fromOffset(7, 5), UDim2.new(1, -14, 0, 14))
            tier.TextTruncate = Enum.TextTruncate.AtEnd

            local rewardLabel = label(cell, "Reward", "", 8, colors.Text, fonts.Medium,
                UDim2.fromOffset(7, 23), UDim2.new(1, -14, 1, -30))
            local lines = {}
            for _, item in ipairs(levelData.Rewards) do
                table.insert(lines, rewardText(item))
            end
            rewardLabel.Text = table.concat(lines, "\n")
            rewardLabel.TextWrapped = true
            rewardLabel.TextYAlignment = Enum.TextYAlignment.Top
            rewardLabel.TextTruncate = Enum.TextTruncate.AtEnd

            local lock = create("TextLabel", {
                Name = "LockOverlay",
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Color3.fromRGB(11, 11, 12),
                BackgroundTransparency = 0.18,
                BorderSizePixel = 0,
                Text = "LOCKED",
                TextColor3 = colors.TextSecondary,
                TextSize = 9,
                Font = fonts.Heading,
                Visible = true,
                ZIndex = 4,
            }, cell)
            self.RewardCells[pathInfo.Key .. ":" .. levelNumber] = {
                Cell = cell,
                Lock = lock,
                Path = pathInfo.Key,
                Level = levelNumber,
            }
        end
    end
end

function BattlePassScreen:ApplyProgressState(state)
    if type(state) ~= "table" or not state.Success then return end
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
        self.SeasonTag.Text = tostring(state.SeasonDay or 1) .. " / "
            .. tostring(BattlePassConfig.Season.DurationDays) .. " DAYS"
    else
        self.SeasonTag.Text = string.upper(tostring(state.SeasonStatus or "INACTIVE"))
    end

    local ownership = bp.PassOwnership or {}
    local premiumOwned = ownership.PREMIUM == true or bp.PremiumOwned == true
    local ultimateOwned = ownership.ULTIMATE == true or bp.UltimateOwned == true
    local unlocked = {
        F2P = true,
        PREMIUM = premiumOwned or ultimateOwned,
        ULTIMATE = ultimateOwned,
    }

    self.PathStatusLabels.F2P.Text = "ALWAYS AVAILABLE"
    self.PathStatusLabels.PREMIUM.Text = premiumOwned and "UNLOCKED" or "PURCHASE PREMIUM"
    self.PathStatusLabels.ULTIMATE.Text = ultimateOwned and "UNLOCKED" or "PURCHASE ULTIMATE"

    for _, entry in pairs(self.RewardCells) do
        local levelLocked = entry.Level > level
        local passLocked = not unlocked[entry.Path]
        entry.Lock.Visible = levelLocked or passLocked
        if passLocked then
            entry.Lock.Text = "LOCKED"
        elseif levelLocked then
            entry.Lock.Text = "LEVEL " .. tostring(entry.Level)
        end
        entry.Cell.BackgroundTransparency = levelLocked and 0.08 or 0
    end
end

function BattlePassScreen:RefreshProgress()
    local remotes = Shared:WaitForChild("Remotes", 10)
    if not remotes then return end

    local getState = remotes:WaitForChild("GetMissionState", 10)
    local updated = remotes:WaitForChild("MissionStateUpdated", 10)
    if not getState or not updated then return end

    if not self.StateConnection then
        self.StateConnection = updated.OnClientEvent:Connect(function(state)
            self:ApplyProgressState(state)
        end)
    end

    local ok, state = pcall(function()
        return getState:InvokeServer()
    end)
    if ok then self:ApplyProgressState(state) end
end

function BattlePassScreen:Open()
    self:Build()
    self.Root.Visible = true
    self:RefreshProgress()
end

function BattlePassScreen:Close()
    if self.Root then self.Root.Visible = false end
end

return BattlePassScreen
