--========================================================
-- GACHA LEGENDS - MISSIONS SCREEN
-- ReplicatedStorage > GachaLegendsUI > Screens > MissionsScreen
--
-- Displays the server-owned mission state. Claims are sent to the
-- server; the client never submits progress or awards BP EXP.
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI")
local MissionConfig = require(Shared:WaitForChild("Config"):WaitForChild("MissionConfig"))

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

local function getRemotes()
    local remotes = Shared:WaitForChild("Remotes", 10)
    if not remotes then
        return nil
    end
    local getState = remotes:WaitForChild("GetMissionState", 10)
    local claim = remotes:WaitForChild("ClaimMission", 10)
    local updated = remotes:WaitForChild("MissionStateUpdated", 10)
    if not getState or not claim or not updated then
        return nil
    end
    return getState, claim, updated
end

function MissionsScreen.new(context)
    return setmetatable({
        Context = context,
        Root = nil,
        SelectedCategory = "Daily",
        State = nil,
        Remotes = nil,
        StateConnection = nil,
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
            ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 29, 46)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(5, 14, 26)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(2, 6, 13)),
        }),
    }, atmosphere)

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
        UDim2.fromOffset(14, 7), UDim2.new(0.6, 0, 0, 16))
    self.BPValue = label(overview, "BPValue", "LEVEL 1  /  0 BP EXP", 15, colors.Text, fonts.Display,
        UDim2.fromOffset(14, 25), UDim2.new(0.65, 0, 0, 23))
    self.BPNote = label(overview, "BPNote", "215,028 BP EXP REQUIRED FOR LEVEL 100", 8,
        colors.TextMuted, fonts.Medium,
        UDim2.fromOffset(14, 52), UDim2.new(0.72, 0, 0, 13))

    self.SeasonStatus = create("TextLabel", {
        Name = "SeasonStatus",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -13, 0.5, 0),
        Size = UDim2.fromOffset(154, 32),
        BackgroundColor3 = colors.SurfaceRaised,
        BorderSizePixel = 0,
        Text = "CONNECTING...",
        TextColor3 = colors.TextSecondary,
        TextSize = 8,
        Font = fonts.Heading,
    }, overview)
    corner(self.SeasonStatus, 5)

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
        CellSize = UDim2.new(0.5, -6, 0, 144),
        FillDirectionMaxCells = 2,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.MissionScroll)

    self:SelectCategory("Daily")
end

function MissionsScreen:RefreshState()
    local getState, _, updated = getRemotes()
    if not getState then
        self.SeasonStatus.Text = "SERVER NOT INSTALLED"
        self.SeasonStatus.TextColor3 = self.Context.Theme.Colors.TextMuted
        return
    end

    self.Remotes = {GetState = getState, Updated = updated}
    if not self.StateConnection then
        self.StateConnection = updated.OnClientEvent:Connect(function(state)
            if type(state) == "table" and state.Success then
                self.State = state
                self:RenderOverview()
                self:SelectCategory(self.SelectedCategory)
            end
        end)
    end

    local ok, state = pcall(function()
        return getState:InvokeServer()
    end)
    if ok and type(state) == "table" and state.Success then
        self.State = state
        self:RenderOverview()
        self:SelectCategory(self.SelectedCategory)
    else
        self.SeasonStatus.Text = "DATA UNAVAILABLE"
        self.SeasonStatus.TextColor3 = self.Context.Theme.Colors.TextMuted
    end
end

function MissionsScreen:RenderOverview()
    if not self.State then
        return
    end

    local colors = self.Context.Theme.Colors
    local bp = self.State.BattlePass or {}
    self.BPValue.Text = "LEVEL " .. tostring(bp.Level or 1) .. "  /  "
        .. formatNumber(bp.XP or 0) .. " BP EXP"

    if (bp.Level or 1) >= 100 then
        self.BPNote.Text = "MAXIMUM BATTLE PASS LEVEL REACHED"
    elseif (bp.XPForNextLevel or 0) > 0 then
        self.BPNote.Text = formatNumber(bp.XPIntoLevel or 0) .. " / "
            .. formatNumber(bp.XPForNextLevel) .. " XP TO NEXT LEVEL"
    else
        self.BPNote.Text = "215,028 BP EXP REQUIRED FOR LEVEL 100"
    end

    if not self.State.SeasonConfigured then
        self.SeasonStatus.Text = "SEASON DATE PENDING"
        self.SeasonStatus.TextColor3 = colors.TextMuted
    elseif self.State.SeasonActive then
        self.SeasonStatus.Text = "SEASON ACTIVE"
        self.SeasonStatus.TextColor3 = colors.Success
    else
        self.SeasonStatus.Text = string.upper(tostring(self.State.SeasonStatus or "INACTIVE"))
        self.SeasonStatus.TextColor3 = colors.TextMuted
    end
end

function MissionsScreen:Claim(category, missionId, button)
    local _, claim = getRemotes()
    if not claim then
        button.Text = "SERVER NOT INSTALLED"
        return
    end

    button.Active = false
    button.AutoButtonColor = false
    button.Text = "CLAIMING..."

    local ok, result = pcall(function()
        return claim:InvokeServer(category, missionId)
    end)

    if ok and type(result) == "table" and result.Success then
        self.State = result.State
        self:RenderOverview()
        self:SelectCategory(category)
    else
        local errorCode = ok and type(result) == "table" and result.Error or "REQUEST_FAILED"
        button.Text = string.upper(tostring(errorCode))
        task.delay(2, function()
            if button and button.Parent then
                self:SelectCategory(category)
            end
        end)
    end
end

function MissionsScreen:SelectCategory(category)
    local missions = MissionConfig.Individual[category]
    if not missions or not self.MissionScroll then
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

    local state = self.State
    local bucket = state and state.Missions and state.Missions[category] or nil
    local progressData = bucket and bucket.Progress or {}
    local claimedData = bucket and bucket.Claimed or {}
    local seasonActive = state ~= nil and state.SeasonActive == true
    local weeklyAvailable = category ~= "Weekly" or (state ~= nil and state.WeeklyAvailable == true)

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
            UDim2.fromOffset(12, 8), UDim2.new(1, -24, 0, 20))

        local description = label(card, "Description", mission.Description, 9,
            colors.TextSecondary, fonts.Body,
            UDim2.fromOffset(12, 31), UDim2.new(1, -24, 0, 31))
        description.TextWrapped = true
        description.TextYAlignment = Enum.TextYAlignment.Top

        local isBonus = mission.RequiresAllDailyClaims == true
        local current = math.max(0, math.floor(tonumber(progressData[mission.Id]) or 0))
        local target = tonumber(mission.Target) or 0
        local isClaimed = claimedData[mission.Id] == true
        local complete = isBonus and true or current >= target

        if isBonus then
            complete = true
            for _, daily in ipairs(MissionConfig.Individual.Daily) do
                if claimedData[daily.Id] ~= true then
                    complete = false
                    break
                end
            end
        end

        local objectiveText = isBonus and "UNLOCK  /  CLAIM ALL DAILY MISSIONS"
            or ("PROGRESS  /  " .. formatNumber(current) .. " OF " .. formatNumber(target))
        label(card, "Objective", objectiveText, 8,
            colors.TextMuted, fonts.Medium,
            UDim2.fromOffset(12, 67), UDim2.new(0.67, -12, 0, 15))

        label(card, "Reward", "+" .. formatNumber(mission.BPExp) .. " BP EXP", 9,
            colors.AccentWarm, fonts.Heading,
            UDim2.new(0.67, 0, 0, 67), UDim2.new(0.33, -12, 0, 15))

        local progressBar = create("Frame", {
            Name = "ProgressBar",
            Position = UDim2.fromOffset(12, 89),
            Size = UDim2.new(1, -24, 0, 4),
            BackgroundColor3 = colors.BackgroundDeep,
            BorderSizePixel = 0,
        }, card)
        corner(progressBar, 3)
        local ratio = isBonus and (complete and 1 or 0)
            or (target > 0 and math.clamp(current / target, 0, 1) or 0)
        local fill = create("Frame", {
            Name = "Fill",
            Size = UDim2.new(ratio, 0, 1, 0),
            BackgroundColor3 = colors.AccentWarm,
            BorderSizePixel = 0,
        }, progressBar)
        corner(fill, 3)

        local claimButton = create("TextButton", {
            Name = "ClaimButton",
            Position = UDim2.fromOffset(12, 101),
            Size = UDim2.new(1, -24, 0, 29),
            BackgroundColor3 = colors.SurfaceRaised,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            TextColor3 = colors.TextSecondary,
            TextSize = 8,
            Font = fonts.Heading,
        }, card)
        corner(claimButton, 5)

        local claimAllowed = seasonActive == true and weeklyAvailable == true and complete == true and not isClaimed
        if isClaimed then
            claimButton.Text = "CLAIMED"
            claimButton.TextColor3 = colors.Success
        elseif not state or not state.SeasonConfigured then
            claimButton.Text = "WAITING FOR SEASON START DATE"
        elseif not seasonActive then
            claimButton.Text = "SEASON NOT ACTIVE"
        elseif not weeklyAvailable then
            claimButton.Text = "NO WEEKLY SET IN FINAL 3 DAYS"
        elseif complete then
            claimButton.Text = "CLAIM BP EXP"
            claimButton.BackgroundColor3 = colors.AccentWarm
            claimButton.TextColor3 = colors.BackgroundDeep
        else
            claimButton.Text = "MISSION IN PROGRESS"
        end

        claimButton.Active = claimAllowed
        claimButton.Activated:Connect(function()
            if claimAllowed then
                self:Claim(category, mission.Id, claimButton)
            end
        end)
    end
end

function MissionsScreen:Open()
    self:Build()
    self.Root.Visible = true
    self:RefreshState()
end

function MissionsScreen:Close()
    if self.Root then
        self.Root.Visible = false
    end
end

return MissionsScreen
