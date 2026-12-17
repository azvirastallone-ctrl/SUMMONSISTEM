--========================================================
-- GACHA LEGENDS - GUILD QUEST BOARD
-- Anime guild-style mission posters / separate milestones.
--========================================================
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI")
local MissionsScreen = {}
MissionsScreen.__index = MissionsScreen

local PAPER = Color3.fromRGB(224, 208, 174)
local PAPER_DARK = Color3.fromRGB(190, 168, 128)
local INK = Color3.fromRGB(45, 39, 31)
local MUTED = Color3.fromRGB(103, 89, 68)
local RED = Color3.fromRGB(145, 55, 47)
local GOLD = Color3.fromRGB(194, 151, 77)

local function create(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do object[key] = value end
    object.Parent = parent
    return object
end
local function corner(parent, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end
local function stroke(parent, color, transparency, thickness)
    create("UIStroke", {Color = color, Transparency = transparency or 0.5, Thickness = thickness or 1}, parent)
end
local function label(parent, name, text, size, color, font, pos, dims)
    return create("TextLabel", {
        Name = name, Position = pos, Size = dims, BackgroundTransparency = 1,
        BorderSizePixel = 0, Text = text, TextColor3 = color, TextSize = size,
        Font = font, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, parent)
end
local function numberText(value)
    local reversed = string.reverse(tostring(math.floor(tonumber(value) or 0)))
    local grouped = string.reverse(string.gsub(reversed, "(%d%d%d)", "%1,"))
    if string.sub(grouped, 1, 1) == "," then grouped = string.sub(grouped, 2) end
    return grouped
end
local function remotes()
    local folder = Shared:WaitForChild("Remotes", 10)
    if not folder then return nil end
    local get = folder:WaitForChild("GetMissionState", 10)
    local claim = folder:WaitForChild("ClaimMission", 10)
    local accept = folder:WaitForChild("AcceptMission", 10)
    local updated = folder:WaitForChild("MissionStateUpdated", 10)
    if not get or not claim or not accept or not updated then return nil end
    return get, claim, accept, updated
end
local function difficultyColor(value)
    if value == "EASY" then return Color3.fromRGB(63, 113, 76) end
    if value == "NORMAL" then return Color3.fromRGB(70, 100, 139) end
    if value == "HARD" then return Color3.fromRGB(160, 102, 44) end
    if value == "ELITE" then return RED end
    if value == "LEGEND" then return Color3.fromRGB(111, 76, 137) end
    return GOLD
end

function MissionsScreen.new(context)
    return setmetatable({
        Context = context, Root = nil, State = nil, Remotes = nil,
        SelectedCategory = "Board", StateConnection = nil, TimerToken = 0,
        ServerOffset = 0, RotationEndsAt = 0,
    }, MissionsScreen)
end

function MissionsScreen:Build()
    if self.Root then return end
    local colors, fonts = self.Context.Theme.Colors, self.Context.Theme.Fonts
    local root = create("Frame", {
        Name = "MissionsScreen", Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, Visible = false,
    }, self.Context.Content)
    self.Root = root
    local bg = create("Frame", {
        Name = "GuildBoardAtmosphere", Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = colors.BackgroundDeep, BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
    }, root)
    create("UIGradient", {
        Rotation = 22,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 16, 14)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(10, 10, 11)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(6, 7, 8)),
        }),
    }, bg)
    label(root, "Title", "GUILD QUEST BOARD", 24, colors.Text, fonts.Display,
        UDim2.fromOffset(2, 0), UDim2.new(0.62, 0, 0, 32))
    label(root, "Subtitle", "REQUESTS FROM THE ADVENTURERS GUILD", 8, colors.TextMuted, fonts.Heading,
        UDim2.fromOffset(3, 32), UDim2.new(0.62, 0, 0, 17))

    self.MilestonesButton = create("TextButton", {
        Name = "MilestonesButton", AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 5), Size = UDim2.fromOffset(142, 34),
        BackgroundColor3 = colors.SurfaceRaised, BorderSizePixel = 0,
        AutoButtonColor = true, Text = "MILESTONES  ↗",
        TextColor3 = colors.AccentWarm, TextSize = 9, Font = fonts.Heading,
    }, root)
    corner(self.MilestonesButton, 6)
    stroke(self.MilestonesButton, colors.AccentWarm, 0.45, 1)
    self.MilestonesButton.Activated:Connect(function()
        self:SelectCategory(self.SelectedCategory == "Milestones" and "Board" or "Milestones")
    end)

    local overview = create("Frame", {
        Name = "BattlePassOverview", Position = UDim2.fromOffset(0, 56),
        Size = UDim2.new(1, 0, 0, 68), BackgroundColor3 = colors.Surface,
        BorderSizePixel = 0,
    }, root)
    corner(overview, 7)
    stroke(overview, colors.Border, 0.78)
    label(overview, "BPLabel", "BATTLE PASS EXPERIENCE", 8, colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(13, 6), UDim2.new(0.6, 0, 0, 14))
    self.BPValue = label(overview, "BPValue", "LEVEL 1  /  0 BP EXP", 14, colors.Text, fonts.Display,
        UDim2.fromOffset(13, 22), UDim2.new(0.58, 0, 0, 20))
    self.BPNote = label(overview, "BPNote", "0 XP TO NEXT LEVEL", 8, colors.TextMuted, fonts.Medium,
        UDim2.fromOffset(13, 45), UDim2.new(0.62, 0, 0, 12))
    self.SlotsLabel = create("TextLabel", {
        Name = "QuestSlots", AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(150, 25),
        BackgroundColor3 = colors.SurfaceRaised, BorderSizePixel = 0,
        Text = "ACTIVE CONTRACTS  0 / 2", TextColor3 = colors.TextSecondary,
        TextSize = 8, Font = fonts.Heading,
    }, overview)
    corner(self.SlotsLabel, 5)

    local header = create("Frame", {
        Name = "BoardHeader", Position = UDim2.fromOffset(0, 135),
        Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1,
    }, root)
    self.BoardHeading = label(header, "BoardHeading", "AVAILABLE CONTRACTS  /  6", 10,
        colors.Text, fonts.Heading, UDim2.fromOffset(2, 0), UDim2.new(0.68, 0, 1, 0))
    self.RotationTimer = label(header, "RotationTimer", "REFRESH IN 01:00:00", 8,
        colors.AccentWarm, fonts.Heading, UDim2.new(1, -190, 0, 0), UDim2.fromOffset(188, 38))
    self.RotationTimer.TextXAlignment = Enum.TextXAlignment.Right

    self.MissionScroll = create("ScrollingFrame", {
        Name = "MissionPosters", Position = UDim2.fromOffset(0, 174),
        Size = UDim2.new(1, 0, 1, -174), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.Border, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, root)
    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(10, 10),
        CellSize = UDim2.new(0.5, -6, 0, 256),
        FillDirectionMaxCells = 2, SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.MissionScroll)
end

function MissionsScreen:RenderOverview()
    if not self.State then return end
    local bp = self.State.BattlePass or {}
    self.BPValue.Text = "LEVEL " .. tostring(bp.Level or 1) .. "  /  " .. numberText(bp.XP or 0) .. " BP EXP"
    if (bp.Level or 1) >= 100 then
        self.BPNote.Text = "MAXIMUM BATTLE PASS LEVEL REACHED"
    else
        self.BPNote.Text = numberText(bp.XPIntoLevel or 0) .. " / "
            .. numberText(bp.XPForNextLevel or 0) .. " XP TO NEXT LEVEL"
    end
    local board = self.State.Board or {}
    self.SlotsLabel.Text = "ACTIVE CONTRACTS  " .. tostring(board.SlotsUsed or 0) .. " / " .. tostring(board.MaxAccepted or 2)
    self.RotationEndsAt = tonumber(board.EndsAt) or 0
    self.ServerOffset = (tonumber(self.State.ServerTime) or os.time()) - os.time()
end

function MissionsScreen:RefreshState()
    local getState, claim, accept, updated = remotes()
    if not getState then self.BoardHeading.Text = "QUEST SERVER NOT INSTALLED"; return end
    self.Remotes = {Get = getState, Claim = claim, Accept = accept, Updated = updated}
    if not self.StateConnection then
        self.StateConnection = updated.OnClientEvent:Connect(function(state)
            if type(state) == "table" and state.Success then
                self.State = state
                self:RenderOverview()
                self:RenderSelected()
            end
        end)
    end
    local ok, state = pcall(function() return getState:InvokeServer() end)
    if ok and type(state) == "table" and state.Success then
        self.State = state
        self:RenderOverview()
        self:RenderSelected()
    else
        self.BoardHeading.Text = "QUEST DATA UNAVAILABLE"
    end
end

function MissionsScreen:StartTimer()
    self.TimerToken += 1
    local token = self.TimerToken
    task.spawn(function()
        while self.Root and self.Root.Visible and self.TimerToken == token do
            local left = math.max(0, self.RotationEndsAt - (os.time() + self.ServerOffset))
            self.RotationTimer.Text = string.format("REFRESH IN %02d:%02d:%02d",
                math.floor(left / 3600), math.floor((left % 3600) / 60), math.floor(left % 60))
            local contractExpired = false
            if self.MissionScroll then
                for _, timerLabel in ipairs(self.MissionScroll:GetDescendants()) do
                    if timerLabel.Name == "ContractDeadline" then
                        local seconds = math.max(0, (tonumber(timerLabel:GetAttribute("ExpiresAt")) or 0) - (os.time() + self.ServerOffset))
                        timerLabel.Text = string.format("TIME LEFT  %02d:%02d:%02d", math.floor(seconds / 3600), math.floor((seconds % 3600) / 60), math.floor(seconds % 60))
                        if seconds <= 0 then contractExpired = true end
                    end
                end
            end
            if contractExpired then self:RefreshState() end
            if left <= 0 then
                task.wait(1)
                self:RefreshState()
            else
                task.wait(1)
            end
        end
    end)
end

function MissionsScreen:InvokeAction(actionName, ...)
    if not self.Remotes then return end
    local remote = self.Remotes[actionName]
    local args = table.pack(...)
    local ok, result = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
    if ok and type(result) == "table" and result.Success then
        self.State = result.State or self.State
        self:RenderOverview()
        self:RenderSelected()
    else
        warn("[QuestBoard] Action failed:", ok and result and result.Error or "REQUEST_FAILED")
        self:RefreshState()
    end
end

function MissionsScreen:CreatePoster(mission, index, category)
    local board = self.State.Board or {}
    local milestones = self.State.Milestones or {}
    local progressData = category == "Board" and (board.Progress or {}) or (milestones.Progress or {})
    local claimedData = category == "Board" and (board.Claimed or {}) or (milestones.Claimed or {})
    local acceptedData = category == "Board" and (board.Accepted or {}) or {}
    local acceptedRecord = acceptedData[mission.Id]
    local accepted, claimed = type(acceptedRecord) == "table", claimedData[mission.Id] == true
    local current = math.max(0, math.floor(tonumber(progressData[mission.Id]) or 0))
    local target = tonumber(mission.Target) or 1
    local complete = current >= target
    local fonts = self.Context.Theme.Fonts

    local poster = create("Frame", {
        Name = mission.Id, LayoutOrder = index, BackgroundColor3 = PAPER, BorderSizePixel = 0,
    }, self.MissionScroll)
    corner(poster, 3)
    stroke(poster, PAPER_DARK, 0.12, 2)
    create("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(Color3.fromRGB(235, 222, 193), PAPER),
    }, poster)
    create("Frame", {
        Name = "TopRule", Position = UDim2.fromOffset(10, 8),
        Size = UDim2.new(1, -20, 0, 1), BackgroundColor3 = PAPER_DARK, BorderSizePixel = 0,
    }, poster)
    label(poster, "GuildSeal", "✦  ADVENTURERS GUILD", 7, MUTED, fonts.Heading,
        UDim2.fromOffset(12, 11), UDim2.new(0.64, 0, 0, 14))
    local tag = label(poster, "QuestNumber", "CONTRACT  /  " .. mission.Id, 7, RED, fonts.Heading,
        UDim2.new(1, -100, 0, 11), UDim2.fromOffset(88, 14))
    tag.TextXAlignment = Enum.TextXAlignment.Right
    local starCount = math.clamp(math.floor(tonumber(mission.Star) or 1), 1, 5)
    local stars = string.rep("★", starCount) .. string.rep("☆", 5 - starCount)
    label(poster, "StarRank", stars .. "   " .. string.upper(tostring(mission.Difficulty or "QUEST")), 9,
        difficultyColor(mission.Difficulty), fonts.Heading,
        UDim2.fromOffset(12, 29), UDim2.new(1, -24, 0, 12))
    local title = label(poster, "MissionTitle", mission.Title, 12, INK, fonts.Display,
        UDim2.fromOffset(12, 43), UDim2.new(1, -24, 0, 22))
    title.TextTruncate = Enum.TextTruncate.AtEnd
    local description = label(poster, "Description", mission.Description, 8, MUTED, fonts.Body,
        UDim2.fromOffset(12, 66), UDim2.new(1, -24, 0, 28))
    description.TextWrapped = true
    description.TextYAlignment = Enum.TextYAlignment.Top
    label(poster, "Objective", "OBJECTIVE  /  " .. numberText(current) .. " OF " .. numberText(target),
        7, INK, fonts.Heading, UDim2.fromOffset(12, 97), UDim2.new(0.65, -12, 0, 14))
    local preview = mission.RewardPreview or {}
    local rewardPanel = create("Frame", {
        Name = "RewardBoxes", Position = UDim2.fromOffset(12, 113),
        Size = UDim2.new(1, -24, 0, 35), BackgroundColor3 = Color3.fromRGB(211, 193, 158), BorderSizePixel = 0,
    }, poster)
    corner(rewardPanel, 3)
    local rewards
    if category == "Board" then
        rewards = {
            {"PLAYER EXP", numberText(preview.PlayerExpMin or 0) .. "-" .. numberText(preview.PlayerExpMax or 0), Color3.fromRGB(71, 101, 133)},
            {"BP EXP", "+" .. numberText(mission.BPExp), RED},
            {"RANK EXP", numberText(preview.RankExpMin or 0) .. "-" .. numberText(preview.RankExpMax or 0), Color3.fromRGB(116, 77, 137)},
            {"ORO", numberText(preview.OroMin or 0) .. "-" .. numberText(preview.OroMax or 0), Color3.fromRGB(119, 91, 43)},
            {"AZURAS", numberText(preview.AzurasMin or 0) .. "-" .. numberText(preview.AzurasMax or 0), Color3.fromRGB(54, 105, 139)},
        }
    else
        rewards = {{"MILESTONE BP EXP", "+" .. numberText(mission.BPExp), RED}}
    end
    local rewardCount = #rewards
    for rewardIndex, rewardData in ipairs(rewards) do
        local cell = create("Frame", {
            Name = "Reward" .. rewardIndex, Position = UDim2.new((rewardIndex - 1) / rewardCount, 2, 0, 3),
            Size = UDim2.new(1 / rewardCount, -4, 1, -6), BackgroundColor3 = PAPER, BorderSizePixel = 0,
        }, rewardPanel)
        corner(cell, 2)
        label(cell, "RewardType", rewardData[1], 5, MUTED, fonts.Heading,
            UDim2.fromOffset(2, 1), UDim2.new(1, -4, 0, 12))
        local amount = label(cell, "RewardAmount", rewardData[2], 7, rewardData[3], fonts.Heading,
            UDim2.fromOffset(2, 14), UDim2.new(1, -4, 0, 14))
        amount.TextXAlignment = Enum.TextXAlignment.Center
    end
    if category == "Board" then
        local slotCount = math.clamp(math.floor(tonumber(preview.ItemSlots) or 1), 1, 3)
        label(poster, "ItemSlotsHeading", "GUARANTEED RANDOM ITEMS", 6, MUTED, fonts.Heading,
            UDim2.fromOffset(12, 149), UDim2.new(0.58, 0, 0, 10))
        for slotIndex = 1, slotCount do
            local slot = create("Frame", {
                Name = "ItemRewardSlot" .. slotIndex,
                Position = UDim2.fromOffset(12 + (slotIndex - 1) * 39, 161),
                Size = UDim2.fromOffset(34, 34),
                BackgroundColor3 = Color3.fromRGB(224, 211, 184), BorderSizePixel = 0,
            }, poster)
            corner(slot, 3)
            stroke(slot, PAPER_DARK, 0.18, 1)
            local question = label(slot, "UnknownItem", "?", 17, INK, fonts.Display,
                UDim2.fromOffset(0, 0), UDim2.fromScale(1, 0.72))
            question.TextXAlignment = Enum.TextXAlignment.Center
            local slotNumber = label(slot, "SlotNumber", string.format("%02d", slotIndex), 6, MUTED, fonts.Heading,
                UDim2.new(0, 0, 0.70, 0), UDim2.new(1, 0, 0.25, 0))
            slotNumber.TextXAlignment = Enum.TextXAlignment.Center
        end
        local poolLabel = label(poster, "DropPool", preview.DropSummary or "ITEM CLASSIFICATION POOL", 5,
            MUTED, fonts.Heading, UDim2.new(0, 132, 0, 163), UDim2.new(1, -144, 0, 30))
        poolLabel.TextWrapped = true
        poolLabel.TextYAlignment = Enum.TextYAlignment.Center
    end
    local track = create("Frame", {
        Name = "ProgressTrack", Position = UDim2.fromOffset(12, 202),
        Size = UDim2.new(1, -24, 0, 4), BackgroundColor3 = PAPER_DARK, BorderSizePixel = 0,
    }, poster)
    corner(track, 2)
    local fill = create("Frame", {
        Name = "ProgressFill", Size = UDim2.new(math.clamp(current / math.max(1, target), 0, 1), 0, 1, 0),
        BackgroundColor3 = RED, BorderSizePixel = 0,
    }, track)
    corner(fill, 2)

    if accepted and tonumber(acceptedRecord.ExpiresAt) then
        local remaining = math.max(0, acceptedRecord.ExpiresAt - (os.time() + (self.ServerOffset or 0)))
        local timerLabel = label(poster, "ContractDeadline", string.format("TIME LEFT  %02d:%02d:%02d",
            math.floor(remaining / 3600), math.floor((remaining % 3600) / 60), math.floor(remaining % 60)),
            7, RED, fonts.Heading, UDim2.fromOffset(12, 208), UDim2.new(1, -24, 0, 12))
        timerLabel:SetAttribute("ExpiresAt", acceptedRecord.ExpiresAt)
    end
    local action = create("TextButton", {
        Name = "QuestAction", Position = UDim2.fromOffset(10, 224),
        Size = UDim2.new(1, -20, 0, 25), BackgroundColor3 = INK,
        BorderSizePixel = 0, AutoButtonColor = true, TextColor3 = PAPER,
        TextSize = 8, Font = fonts.Heading,
    }, poster)
    corner(action, 3)

    local canAccept = category == "Board" and not accepted and not claimed
        and (board.SlotsUsed or 0) < (board.MaxAccepted or 2)
    local canClaim = accepted and complete and not claimed
    if claimed then
        action.Text = "REWARD COLLECTED"
        action.BackgroundColor3 = Color3.fromRGB(74, 101, 73)
        action.Active = false
    elseif canClaim then
        action.Text = "✦  CLAIM REWARD"
        action.BackgroundColor3 = RED
    elseif accepted then
        action.Text = "CONTRACT ACCEPTED  /  IN PROGRESS"
        action.BackgroundColor3 = Color3.fromRGB(91, 82, 64)
        action.Active = false
    elseif category == "Milestones" then
        action.Text = complete and "CLAIM MILESTONE" or "MILESTONE IN PROGRESS"
        action.BackgroundColor3 = complete and RED or INK
        action.Active = complete
    elseif canAccept then
        action.Text = "ACCEPT CONTRACT"
        action.BackgroundColor3 = RED
    else
        action.Text = "NO FREE CONTRACT SLOT"
        action.BackgroundColor3 = Color3.fromRGB(91, 82, 64)
        action.Active = false
    end
    action.Activated:Connect(function()
        if canClaim then
            self:InvokeAction("Claim", category, mission.Id)
        elseif category == "Milestones" and complete and not claimed then
            self:InvokeAction("Claim", "Milestones", mission.Id)
        elseif canAccept then
            self:InvokeAction("Accept", mission.Id)
        end
    end)
end

function MissionsScreen:RenderSelected()
    if not self.State or not self.MissionScroll then return end
    for _, child in ipairs(self.MissionScroll:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    local milestonesView = self.SelectedCategory == "Milestones"
    self.BoardHeading.Text = milestonesView and "GUILD ACHIEVEMENTS  /  MILESTONES"
        or "AVAILABLE CONTRACTS  /  6 POSTERS"
    self.MilestonesButton.Text = milestonesView and "← QUEST BOARD" or "MILESTONES  ↗"
    self.MilestonesButton.BackgroundColor3 = milestonesView
        and self.Context.Theme.Colors.AccentWarm or self.Context.Theme.Colors.SurfaceRaised
    self.MilestonesButton.TextColor3 = milestonesView
        and self.Context.Theme.Colors.BackgroundDeep or self.Context.Theme.Colors.AccentWarm
    if milestonesView then
        for index, mission in ipairs(self.State.Milestones and self.State.Milestones.Definitions or {}) do
            self:CreatePoster(mission, index, "Milestones")
        end
    else
        local shown = {}
        for index, mission in ipairs(self.State.Board and self.State.Board.Offers or {}) do
            shown[mission.Id] = true
            self:CreatePoster(mission, index, "Board")
        end
        for _, mission in ipairs(self.State.Board and self.State.Board.ActiveContracts or {}) do
            if not shown[mission.Id] then self:CreatePoster(mission, 11, "Board") end
        end
    end
end

function MissionsScreen:SelectCategory(category)
    self.SelectedCategory = category
    self:RenderSelected()
end

function MissionsScreen:Open()
    self:Build()
    self.Root.Visible = true
    self:RefreshState()
    self:StartTimer()
end
function MissionsScreen:Close()
    if self.Root then self.Root.Visible = false end
    self.TimerToken += 1
end

return MissionsScreen
