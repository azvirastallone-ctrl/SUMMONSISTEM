--========================================================
-- GACHA LEGENDS - PARTY SCREEN
-- Six-player squad UI inspired by Fortnite's party lobby.
-- Server owns membership, invitations and capacity validation.
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local player = Players.LocalPlayer
local Stellar = ReplicatedStorage:WaitForChild("StellarOdyssey")
local GetPartyState = Stellar:WaitForChild("GetPartyState")
local PartyAction = Stellar:WaitForChild("PartyAction")
local PartyInvite = Stellar:WaitForChild("PartyInvite")
local PartyUpdated = Stellar:WaitForChild("PartyUpdated")

local MAX_PARTY_SIZE = 6

local PartyScreen = {}
PartyScreen.__index = PartyScreen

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
    create("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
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
        Text = tostring(text or ""),
        TextColor3 = color,
        TextSize = size,
        Font = font,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, parent)
end

local function getHeadshot(userId)
    local ok, image = pcall(function()
        return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
    end)
    return ok and image or ""
end

function PartyScreen.new(context)
    return setmetatable({
        Context = context,
        Root = nil,
        PartyState = nil,
        Invitations = {},
        MemberGrid = nil,
        PlayerList = nil,
        InviteList = nil,
        Status = nil,
        Connections = {},
        RefreshLoopActive = false,
    }, PartyScreen)
end

function PartyScreen:Build()
    if self.Root then return end

    local colors = self.Context.Theme.Colors
    local fonts = self.Context.Theme.Fonts
    local cyan = Color3.fromRGB(68, 205, 232)
    local cyanDark = Color3.fromRGB(27, 91, 111)
    local panelColor = Color3.fromRGB(20, 27, 34)
    local cardColor = Color3.fromRGB(29, 39, 49)
    local muted = Color3.fromRGB(151, 169, 181)
    local white = Color3.fromRGB(239, 246, 250)

    local root = create("Frame", {
        Name = "PartyScreen",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(11, 16, 22),
        BorderSizePixel = 0,
        Visible = false,
    }, self.Context.Content)
    self.Root = root

    create("UIGradient", {
        Rotation = 25,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(17, 31, 42)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(11, 18, 25)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 26, 34)),
        }),
    }, root)

    label(root, "Eyebrow", "SOCIAL  /  MULTIPLAYER", 9, cyan, fonts.Heading,
        UDim2.fromOffset(30, 20), UDim2.fromOffset(300, 16))
    label(root, "Title", "PARTY", 31, white, fonts.Display,
        UDim2.fromOffset(28, 37), UDim2.fromOffset(320, 42))
    label(root, "Subtitle", "TEAM UP WITH YOUR FRIENDS AND ENTER THE BATTLE TOGETHER.", 9, muted, fonts.Medium,
        UDim2.fromOffset(31, 78), UDim2.new(1, -62, 0, 18))

    local main = create("Frame", {
        Name = "PartyMain",
        Position = UDim2.fromOffset(28, 112),
        Size = UDim2.new(1, -56, 1, -165),
        BackgroundTransparency = 1,
    }, root)

    local squad = create("Frame", {
        Name = "SquadPanel",
        Size = UDim2.new(0.68, -10, 1, 0),
        BackgroundColor3 = panelColor,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
    }, main)
    corner(squad, 12)
    stroke(squad, Color3.fromRGB(73, 112, 132), 0.66, 1)

    label(squad, "SquadTitle", "YOUR SQUAD", 13, white, fonts.Heading,
        UDim2.fromOffset(18, 13), UDim2.new(0.6, 0, 0, 23))
    self.MemberCount = label(squad, "MemberCount", "1 / 6 PLAYERS", 9, cyan, fonts.Heading,
        UDim2.new(1, -135, 0, 13), UDim2.fromOffset(115, 23))
    self.MemberCount.TextXAlignment = Enum.TextXAlignment.Right
    label(squad, "SquadHint", "THE PARTY LEADER CAN INVITE OR REMOVE MEMBERS.", 8, muted, fonts.Medium,
        UDim2.fromOffset(19, 38), UDim2.new(1, -38, 0, 17))

    self.MemberGrid = create("Frame", {
        Name = "MemberGrid",
        Position = UDim2.fromOffset(16, 67),
        Size = UDim2.new(1, -32, 1, -126),
        BackgroundTransparency = 1,
    }, squad)
    local grid = create("UIGridLayout", {
        Name = "SlotsLayout",
        CellPadding = UDim2.fromOffset(9, 9),
        CellSize = UDim2.new(1/3, -7, 0.5, -5),
        FillDirectionMaxCells = 3,
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
    }, self.MemberGrid)
    self.MemberGridLayout = grid

    self.LeaveButton = create("TextButton", {
        Name = "LeaveParty",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 16, 1, -13),
        Size = UDim2.fromOffset(142, 34),
        BackgroundColor3 = Color3.fromRGB(67, 43, 47),
        BorderSizePixel = 0,
        Text = "LEAVE PARTY",
        TextColor3 = Color3.fromRGB(255, 205, 205),
        TextSize = 9,
        Font = fonts.Heading,
        Visible = false,
        AutoButtonColor = true,
    }, squad)
    corner(self.LeaveButton, 6)
    self.LeaveButton.Activated:Connect(function()
        self:RunAction("Leave", {})
    end)

    local invitePanel = create("Frame", {
        Name = "InvitePanel",
        Position = UDim2.new(0.68, 10, 0, 0),
        Size = UDim2.new(0.32, -10, 1, 0),
        BackgroundColor3 = panelColor,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
    }, main)
    corner(invitePanel, 12)
    stroke(invitePanel, Color3.fromRGB(73, 112, 132), 0.66, 1)

    label(invitePanel, "InviteTitle", "ADD FRIENDS", 12, white, fonts.Heading,
        UDim2.fromOffset(15, 14), UDim2.new(1, -30, 0, 22))
    label(invitePanel, "InviteSubtitle", "INVITE PLAYERS FROM THIS SERVER", 8, muted, fonts.Medium,
        UDim2.fromOffset(16, 38), UDim2.new(1, -32, 0, 16))

    local friendsInvite = create("TextButton", {
        Name = "InviteFriendsToGame",
        Position = UDim2.fromOffset(14, 63),
        Size = UDim2.new(1, -28, 0, 38),
        BackgroundColor3 = cyanDark,
        BorderSizePixel = 0,
        Text = "＋   INVITE ROBLOX FRIENDS",
        TextColor3 = white,
        TextSize = 9,
        Font = fonts.Heading,
    }, invitePanel)
    corner(friendsInvite, 7)
    friendsInvite.Activated:Connect(function()
        local ok, err = pcall(function()
            SocialService:PromptGameInvite(player)
        end)
        self.Status.Text = ok and "ROBLOX FRIEND INVITE OPENED" or ("INVITE UNAVAILABLE  /  " .. tostring(err))
    end)

    self.PlayerList = create("ScrollingFrame", {
        Name = "ServerPlayers",
        Position = UDim2.fromOffset(13, 112),
        Size = UDim2.new(1, -26, 1, -126),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = cyan,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, invitePanel)
    create("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.Name,
    }, self.PlayerList)

    self.InviteList = create("Frame", {
        Name = "PendingInvitations",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -13),
        Size = UDim2.new(1, -56, 0, 48),
        BackgroundColor3 = Color3.fromRGB(27, 48, 57),
        BorderSizePixel = 0,
        Visible = false,
    }, root)
    corner(self.InviteList, 7)
    stroke(self.InviteList, cyan, 0.35, 1)

    self.Status = label(root, "Status", "PARTY READY  /  MAXIMUM 6 PLAYERS", 8, muted, fonts.Heading,
        UDim2.new(0, 30, 1, -30), UDim2.new(1, -60, 0, 15))
end

function PartyScreen:Clear(container)
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIGridLayout") and not child:IsA("UIListLayout") then
            child:Destroy()
        end
    end
end

function PartyScreen:RunAction(action, payload)
    local ok, result = pcall(function()
        return PartyAction:InvokeServer(action, payload or {})
    end)
    if not ok or type(result) ~= "table" or not result.Success then
        local reason = type(result) == "table" and result.Error or "CONNECTION_ERROR"
        self.Status.Text = "ACTION FAILED  /  " .. tostring(reason)
        return false
    end
    self:Refresh()
    self.Status.Text = result.Message == "InvitationSent" and "INVITATION SENT"
        or (result.Message == "JoinedParty" and "YOU JOINED THE PARTY" or "PARTY UPDATED")
    return true
end

function PartyScreen:CreateMemberCard(member, index, isEmpty)
    local colors = self.Context.Theme.Colors
    local fonts = self.Context.Theme.Fonts
    local cyan = Color3.fromRGB(68, 205, 232)
    local card = create("Frame", {
        Name = isEmpty and ("EmptySlot_" .. index) or ("Member_" .. tostring(member.UserId)),
        LayoutOrder = index,
        BackgroundColor3 = isEmpty and Color3.fromRGB(22, 32, 41) or Color3.fromRGB(34, 48, 59),
        BackgroundTransparency = isEmpty and 0.12 or 0,
        BorderSizePixel = 0,
    }, self.MemberGrid)
    corner(card, 9)
    stroke(card, isEmpty and Color3.fromRGB(82, 111, 127) or cyan, isEmpty and 0.72 or 0.5, 1)

    if isEmpty then
        local plus = label(card, "Plus", "+", 30, Color3.fromRGB(105, 151, 171), fonts.Display,
            UDim2.new(0.5, -20, 0.5, -30), UDim2.fromOffset(40, 38))
        plus.TextXAlignment = Enum.TextXAlignment.Center
        local empty = label(card, "EmptyLabel", "OPEN SLOT", 8, Color3.fromRGB(135, 158, 171), fonts.Heading,
            UDim2.new(0, 6, 1, -29), UDim2.new(1, -12, 0, 16))
        empty.TextXAlignment = Enum.TextXAlignment.Center
        return
    end

    -- Compact horizontal header: profile on the left, all four stats on the right.
    local avatar = create("ImageLabel", {
        Name = "Avatar",
        Position = UDim2.fromOffset(8, 9),
        Size = UDim2.fromOffset(49, 49),
        BackgroundColor3 = Color3.fromRGB(16, 24, 31),
        BorderSizePixel = 0,
        Image = "",
        ScaleType = Enum.ScaleType.Crop,
    }, card)
    corner(avatar, 25)
    task.spawn(function()
        local image = getHeadshot(member.UserId)
        if avatar.Parent then avatar.Image = image end
    end)

    local name = label(card, "DisplayName", member.DisplayName or member.Name, 10, colors.Text, fonts.Heading,
        UDim2.new(0, 65, 0, 8), UDim2.new(1, -73, 0, 18))
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.TextTruncate = Enum.TextTruncate.AtEnd

    local username = label(card, "Username", "@" .. tostring(member.Name), 8, colors.TextMuted, fonts.Medium,
        UDim2.new(0, 65, 0, 26), UDim2.new(1, -73, 0, 14))
    username.TextXAlignment = Enum.TextXAlignment.Left
    username.TextTruncate = Enum.TextTruncate.AtEnd

    local statsRow = create("Frame", {
        Name = "PlayerStats",
        Position = UDim2.new(0, 65, 0, 44),
        Size = UDim2.new(1, -73, 0, 27),
        BackgroundColor3 = Color3.fromRGB(20, 30, 39),
        BorderSizePixel = 0,
    }, card)
    corner(statsRow, 5)

    local statValues = {
        {Name = "LEVEL", Value = tostring(member.Level or 1)},
        {Name = "RANK", Value = tostring(member.Rank or "UNRANKED")},
        {Name = "WINS", Value = tostring(member.Wins or 0)},
        {Name = "LOSSES", Value = tostring(member.Losses or 0)},
    }

    for statIndex, stat in ipairs(statValues) do
        local cell = create("Frame", {
            Name = stat.Name .. "Stat",
            Position = UDim2.new((statIndex - 1) / 4, 0, 0, 0),
            Size = UDim2.new(0.25, 0, 1, 0),
            BackgroundTransparency = 1,
        }, statsRow)

        local statLabel = label(cell, "Label", stat.Name, 6,
            Color3.fromRGB(119, 146, 161), fonts.Heading,
            UDim2.new(0, 2, 0, 2), UDim2.new(1, -4, 0, 9))
        statLabel.TextXAlignment = Enum.TextXAlignment.Center

        local statValue = label(cell, "Value", stat.Value, 8,
            Color3.fromRGB(231, 242, 248), fonts.Heading,
            UDim2.new(0, 2, 0, 11), UDim2.new(1, -4, 0, 14))
        statValue.TextXAlignment = Enum.TextXAlignment.Center
        statValue.TextTruncate = Enum.TextTruncate.AtEnd
    end

    label(card, "EquippedTitle", "EQUIPPED UNITS", 6,
        Color3.fromRGB(142, 169, 184), fonts.Heading,
        UDim2.new(0, 8, 0, 76), UDim2.new(1, -16, 0, 10))

    local units = type(member.EquippedUnits) == "table" and member.EquippedUnits or {}
    local unitsBySlot = {}
    for _, unit in ipairs(units) do
        unitsBySlot[tonumber(unit.Slot) or 0] = unit
    end

    local unitGrid = create("Frame", {
        Name = "EquippedUnits",
        Position = UDim2.new(0, 7, 0, 89),
        Size = UDim2.new(1, -14, 0, 145),
        BackgroundTransparency = 1,
    }, card)
    create("UIGridLayout", {
        Name = "EquippedUnitsLayout",
        CellPadding = UDim2.fromOffset(5, 5),
        CellSize = UDim2.new(1/3, -4, 0.5, -3),
        FillDirectionMaxCells = 3,
        FillDirection = Enum.FillDirection.Horizontal,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, unitGrid)

    for slot = 1, 6 do
        local unit = unitsBySlot[slot]
        local unitTile = create("Frame", {
            Name = "UnitSlot_" .. slot,
            LayoutOrder = slot,
            BackgroundColor3 = Color3.fromRGB(17, 25, 33),
            BorderSizePixel = 0,
        }, unitGrid)
        corner(unitTile, 5)
        create("UIAspectRatioConstraint", {
            AspectRatio = 1,
            DominantAxis = Enum.DominantAxis.Width,
        }, unitTile)
        stroke(unitTile, unit and (unit.Rarity >= 5 and Color3.fromRGB(232, 184, 91)
            or unit.Rarity == 4 and Color3.fromRGB(164, 124, 222)
            or Color3.fromRGB(91, 151, 174)) or Color3.fromRGB(72, 91, 104), 0.3, 1.2)

        if unit and type(unit.Image) == "string" and unit.Image ~= "" then
            local unitImage = create("ImageLabel", {
                Name = "UnitPortrait",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Image = unit.Image,
                ScaleType = Enum.ScaleType.Crop,
            }, unitTile)
            corner(unitImage, 5)
            unitImage:SetAttribute("UnitName", unit.Name or unit.Key or "")
            local namePlate = create("TextLabel", {
                Name = "UnitName",
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, 0, 1, 0),
                Size = UDim2.new(1, 0, 0, 19),
                BackgroundColor3 = Color3.fromRGB(7, 12, 18),
                BackgroundTransparency = 0.18,
                BorderSizePixel = 0,
                Text = tostring(unit.Name or unit.Key or "UNIT"),
                TextColor3 = Color3.fromRGB(245, 247, 249),
                TextSize = 7,
                Font = fonts.Heading,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = unitImage.ZIndex + 1,
            }, unitTile)
            namePlate.TextXAlignment = Enum.TextXAlignment.Center
        elseif unit then
            local initials = label(unitTile, "UnitInitial", string.sub(unit.Name or unit.Key or "?", 1, 1),
                14, Color3.fromRGB(219, 235, 244), fonts.Heading,
                UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
            initials.TextXAlignment = Enum.TextXAlignment.Center
        else
            local emptySlot = label(unitTile, "EmptyUnit", tostring(slot), 10,
                Color3.fromRGB(93, 113, 126), fonts.Heading,
                UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
            emptySlot.TextXAlignment = Enum.TextXAlignment.Center
        end
    end

    if member.IsLeader then
        -- Keep the leader badge on the far right of the profile header.
        local leader = create("TextLabel", {
            Name = "LeaderBadge",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -8, 0, 9),
            Size = UDim2.fromOffset(82, 19),
            BackgroundColor3 = Color3.fromRGB(31, 105, 128),
            BorderSizePixel = 0,
            Text = "PARTY LEADER",
            TextColor3 = Color3.fromRGB(224, 249, 255),
            TextSize = 7,
            Font = fonts.Heading,
        }, card)
        corner(leader, 4)
        name.Size = UDim2.new(1, -165, 0, 18)
        username.Size = UDim2.new(1, -165, 0, 14)
    elseif self.PartyState and self.PartyState.IsLeader then
        local kick = create("TextButton", {
            Name = "RemoveMember",
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -7, 1, -7),
            Size = UDim2.fromOffset(58, 22),
            BackgroundColor3 = Color3.fromRGB(83, 48, 52),
            BorderSizePixel = 0,
            Text = "REMOVE",
            TextColor3 = Color3.fromRGB(255, 218, 218),
            TextSize = 7,
            Font = fonts.Heading,
        }, card)
        corner(kick, 4)
        kick.Activated:Connect(function()
            self:RunAction("Kick", {TargetUserId = member.UserId})
        end)
    end
end

function PartyScreen:RenderMembers()
    self:Clear(self.MemberGrid)

    local members = self.PartyState and self.PartyState.Members or {}
    if #members == 0 then
        members = {self.SelfMember or {
            UserId = player.UserId,
            Name = player.Name,
            DisplayName = player.DisplayName,
            IsLeader = true,
            EquippedUnits = {},
        }}
    end

    self.MemberCount.Text = tostring(#members) .. " / " .. tostring(MAX_PARTY_SIZE) .. " PLAYERS"
    self.LeaveButton.Visible = self.PartyState ~= nil

    for index = 1, MAX_PARTY_SIZE do
        local member = members[index]
        self:CreateMemberCard(member, index, member == nil)
    end

    -- Scale-based cells keep the six-slot grid responsive while the phone UI resizes.
    self.MemberGridLayout.CellSize = UDim2.new(1/3, -7, 0.5, -5)
end

function PartyScreen:RenderPlayers()
    self:Clear(self.PlayerList)
    local inParty = self.PartyState ~= nil
    local isLeader = self.PartyState and self.PartyState.IsLeader
    local count = self.PartyState and #(self.PartyState.Members or {}) or 1
    local full = count >= MAX_PARTY_SIZE
    local any = false

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            any = true
            local alreadyInParty = false
            for _, member in ipairs((self.PartyState and self.PartyState.Members) or {}) do
                if member.UserId == target.UserId then alreadyInParty = true break end
            end

            local row = create("Frame", {
                Name = "Player_" .. tostring(target.UserId),
                Size = UDim2.new(1, -4, 0, 48),
                BackgroundColor3 = Color3.fromRGB(31, 43, 53),
                BorderSizePixel = 0,
            }, self.PlayerList)
            corner(row, 6)

            local avatar = create("ImageLabel", {
                Name = "Avatar",
                Position = UDim2.fromOffset(7, 6),
                Size = UDim2.fromOffset(35, 35),
                BackgroundColor3 = Color3.fromRGB(16, 24, 31),
                BorderSizePixel = 0,
                Image = "",
            }, row)
            corner(avatar, 18)
            task.spawn(function()
                local image = getHeadshot(target.UserId)
                if avatar.Parent then avatar.Image = image end
            end)

            label(row, "Name", target.DisplayName, 9, self.Context.Theme.Colors.Text,
                self.Context.Theme.Fonts.Heading, UDim2.fromOffset(49, 0), UDim2.new(1, -135, 1, 0))

            local canInvite = (not inParty or isLeader == true) and not alreadyInParty and not full
            local buttonText = alreadyInParty and "IN PARTY" or (full and "FULL" or (canInvite and "＋ ADD" or "LOCKED"))
            local invite = create("TextButton", {
                Name = "Invite",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -6, 0.5, 0),
                Size = UDim2.fromOffset(69, 28),
                BackgroundColor3 = canInvite and Color3.fromRGB(30, 103, 124) or Color3.fromRGB(48, 58, 66),
                BorderSizePixel = 0,
                Text = buttonText,
                TextColor3 = canInvite and Color3.fromRGB(226, 249, 255) or Color3.fromRGB(151, 166, 175),
                TextSize = 8,
                Font = self.Context.Theme.Fonts.Heading,
                Active = canInvite,
                AutoButtonColor = canInvite,
            }, row)
            corner(invite, 5)
            invite.Activated:Connect(function()
                if canInvite then self:RunAction("Invite", {TargetUserId = target.UserId}) end
            end)
        end
    end

    if not any then
        label(self.PlayerList, "NoPlayers", "NO OTHER PLAYERS IN THIS SERVER", 8,
            self.Context.Theme.Colors.TextMuted, self.Context.Theme.Fonts.Heading,
            UDim2.fromOffset(5, 12), UDim2.new(1, -10, 0, 28))
    end
end

function PartyScreen:RenderInvitations()
    self:Clear(self.InviteList)
    local invitations = self.Invitations or {}
    self.InviteList.Visible = #invitations > 0
    for index, invite in ipairs(invitations) do
        local text = label(self.InviteList, "InviteText", "INVITED BY  " .. tostring(invite.Name), 8,
            self.Context.Theme.Colors.Text, self.Context.Theme.Fonts.Heading,
            UDim2.fromOffset(10, 0), UDim2.new(0.46, -10, 1, 0))
        text.LayoutOrder = index

        local accept = create("TextButton", {
            Name = "Accept",
            Position = UDim2.new(0.49, 0, 0.14, 0),
            Size = UDim2.new(0.24, 0, 0.72, 0),
            BackgroundColor3 = Color3.fromRGB(35, 116, 91),
            BorderSizePixel = 0,
            Text = "ACCEPT",
            TextColor3 = Color3.fromRGB(231, 255, 242),
            TextSize = 8,
            Font = self.Context.Theme.Fonts.Heading,
        }, self.InviteList)
        corner(accept, 5)
        accept.Activated:Connect(function()
            self:RunAction("Accept", {LeaderUserId = invite.LeaderUserId})
        end)

        local decline = create("TextButton", {
            Name = "Decline",
            Position = UDim2.new(0.75, 0, 0.14, 0),
            Size = UDim2.new(0.23, 0, 0.72, 0),
            BackgroundColor3 = Color3.fromRGB(91, 48, 52),
            BorderSizePixel = 0,
            Text = "DECLINE",
            TextColor3 = Color3.fromRGB(255, 224, 224),
            TextSize = 8,
            Font = self.Context.Theme.Fonts.Heading,
        }, self.InviteList)
        corner(decline, 5)
        decline.Activated:Connect(function()
            self:RunAction("Decline", {LeaderUserId = invite.LeaderUserId})
        end)
    end
end

function PartyScreen:Refresh()
    local ok, result = pcall(function() return GetPartyState:InvokeServer() end)
    if not ok or type(result) ~= "table" or not result.Success then
        self.Status.Text = "COULD NOT LOAD PARTY DATA"
        return
    end
    self.PartyState = result.Party
    self.SelfMember = result.SelfMember
    self.Invitations = result.Invitations or {}
    self:RenderMembers()
    self:RenderPlayers()
    self:RenderInvitations()
end

function PartyScreen:Open()
    self:Build()
    self.Root.Visible = true
    self:Refresh()

    -- Keep party loadout previews current when a member changes formation.
    if not self.RefreshLoopActive then
        self.RefreshLoopActive = true
        task.spawn(function()
            while self.Root and self.Root.Visible do
                task.wait(2)
                if self.Root and self.Root.Visible then
                    self:Refresh()
                end
            end
            self.RefreshLoopActive = false
        end)
    end

    if not self.Connections.Invite then
        self.Connections.Invite = PartyInvite.OnClientEvent:Connect(function(payload)
            self.Status.Text = "PARTY INVITATION FROM  " .. tostring(payload.LeaderName)
            self:Refresh()
        end)
        self.Connections.Updated = PartyUpdated.OnClientEvent:Connect(function(state)
            self.PartyState = state
            self:RenderMembers()
            self:RenderPlayers()
        end)
        self.Connections.PlayerAdded = Players.PlayerAdded:Connect(function()
            if self.Root and self.Root.Visible then self:RenderPlayers() end
        end)
        self.Connections.PlayerRemoving = Players.PlayerRemoving:Connect(function()
            if self.Root and self.Root.Visible then self:RenderPlayers() end
        end)
    end
end

function PartyScreen:Close()
    if self.Root then self.Root.Visible = false end
end

return PartyScreen
