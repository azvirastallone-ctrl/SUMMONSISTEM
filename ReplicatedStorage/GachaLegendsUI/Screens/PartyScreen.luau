--========================================================
-- GACHA LEGENDS - PARTY SCREEN
-- Party management UI. The server owns membership and invite validation.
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

function PartyScreen.new(context)
    return setmetatable({
        Context = context,
        Root = nil,
        PartyState = nil,
        Invitations = {},
        PlayerList = nil,
        MemberList = nil,
        InviteList = nil,
        Status = nil,
        Connections = {},
    }, PartyScreen)
end

function PartyScreen:Build()
    if self.Root then return end
    local colors = self.Context.Theme.Colors
    local fonts = self.Context.Theme.Fonts

    local root = create("Frame", {
        Name = "PartyScreen",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = colors.Background,
        BorderSizePixel = 0,
        Visible = false,
    }, self.Context.Content)
    self.Root = root

    local heading = label(root, "Title", "PARTY", 25, colors.Text, fonts.Display,
        UDim2.fromOffset(28, 20), UDim2.fromOffset(300, 34))
    label(root, "Subtitle", "SOCIAL  /  SQUAD MANAGEMENT", 8, colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(30, 53), UDim2.fromOffset(300, 16))

    local left = create("Frame", {
        Name = "PartyMembersPanel",
        Position = UDim2.new(0, 28, 0, 92),
        Size = UDim2.new(0.48, -34, 1, -145),
        BackgroundColor3 = colors.Surface,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
    }, root)
    corner(left, 10)
    create("UIStroke", {Color = colors.Border, Transparency = 0.78}, left)
    label(left, "MembersHeading", "YOUR PARTY", 12, colors.Text, fonts.Heading,
        UDim2.fromOffset(17, 13), UDim2.new(1, -34, 0, 22))

    self.MemberList = create("ScrollingFrame", {
        Name = "Members",
        Position = UDim2.fromOffset(14, 48),
        Size = UDim2.new(1, -28, 1, -110),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, left)
    create("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, self.MemberList)

    self.LeaveButton = create("TextButton", {
        Name = "LeaveParty",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 14, 1, -13),
        Size = UDim2.new(1, -28, 0, 38),
        BackgroundColor3 = Color3.fromRGB(56, 35, 35),
        BorderSizePixel = 0,
        Text = "LEAVE PARTY",
        TextColor3 = Color3.fromRGB(240, 190, 183),
        TextSize = 10,
        Font = fonts.Heading,
        Visible = false,
    }, left)
    corner(self.LeaveButton, 7)
    self.LeaveButton.Activated:Connect(function()
        self:RunAction("Leave", {})
    end)

    local right = create("Frame", {
        Name = "InvitePanel",
        Position = UDim2.new(0.52, 6, 0, 92),
        Size = UDim2.new(0.48, -34, 1, -145),
        BackgroundColor3 = colors.Surface,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
    }, root)
    corner(right, 10)
    create("UIStroke", {Color = colors.Border, Transparency = 0.78}, right)
    label(right, "InviteHeading", "INVITE PLAYERS", 12, colors.Text, fonts.Heading,
        UDim2.fromOffset(17, 13), UDim2.new(1, -150, 0, 22))
    local friendsInvite = create("TextButton", {
        Name = "InviteFriendsToGame",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 10),
        Size = UDim2.fromOffset(124, 29),
        BackgroundColor3 = colors.SurfaceHover,
        BorderSizePixel = 0,
        Text = "INVITE FRIENDS",
        TextColor3 = colors.AccentWarm,
        TextSize = 8,
        Font = fonts.Heading,
    }, right)
    corner(friendsInvite, 6)
    friendsInvite.Activated:Connect(function()
        local ok, err = pcall(function()
            SocialService:PromptGameInvite(player)
        end)
        if not ok then
            self.Status.Text = "GAME INVITE UNAVAILABLE  /  " .. tostring(err)
        else
            self.Status.Text = "ROBLOX FRIEND INVITE OPENED"
        end
    end)
    label(right, "InviteHint", "PLAYERS CURRENTLY IN THIS SERVER", 8, colors.TextMuted, fonts.Medium,
        UDim2.fromOffset(18, 37), UDim2.new(1, -36, 0, 15))

    self.PlayerList = create("ScrollingFrame", {
        Name = "ServerPlayers",
        Position = UDim2.fromOffset(14, 61),
        Size = UDim2.new(1, -28, 1, -75),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, right)
    create("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.Name}, self.PlayerList)

    local invitations = create("Frame", {
        Name = "PendingInvitations",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -17),
        Size = UDim2.new(1, -56, 0, 54),
        BackgroundColor3 = Color3.fromRGB(29, 27, 23),
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        Visible = false,
    }, root)
    corner(invitations, 8)
    create("UIStroke", {Color = colors.AccentWarm, Transparency = 0.55}, invitations)
    self.InviteList = invitations
    self.Status = label(root, "Status", "PARTY READY", 8, colors.TextMuted, fonts.Heading,
        UDim2.new(0, 30, 1, -32), UDim2.new(1, -60, 0, 16))
end

function PartyScreen:Clear(container)
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIListLayout") then child:Destroy() end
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

function PartyScreen:RenderMembers()
    self:Clear(self.MemberList)
    local state = self.PartyState
    local members = state and state.Members or {}
    if #members == 0 then
        label(self.MemberList, "NoParty", "YOU ARE NOT IN A PARTY YET", 10,
            self.Context.Theme.Colors.TextMuted, self.Context.Theme.Fonts.Heading,
            UDim2.fromOffset(8, 14), UDim2.new(1, -16, 0, 28))
        self.LeaveButton.Visible = false
        return
    end

    self.LeaveButton.Visible = true
    for index, member in ipairs(members) do
        local row = create("Frame", {
            Name = "Member_" .. tostring(member.UserId),
            LayoutOrder = index,
            Size = UDim2.new(1, -4, 0, 54),
            BackgroundColor3 = self.Context.Theme.Colors.SurfaceRaised,
            BackgroundTransparency = 0.12,
            BorderSizePixel = 0,
        }, self.MemberList)
        corner(row, 7)
        label(row, "DisplayName", member.DisplayName or member.Name, 11,
            self.Context.Theme.Colors.Text, self.Context.Theme.Fonts.Heading,
            UDim2.fromOffset(12, 5), UDim2.new(0.66, -12, 0, 20))
        label(row, "Username", "@" .. tostring(member.Name), 8,
            self.Context.Theme.Colors.TextMuted, self.Context.Theme.Fonts.Medium,
            UDim2.fromOffset(12, 27), UDim2.new(0.66, -12, 0, 15))
        if member.IsLeader then
            local leader = label(row, "Leader", "LEADER", 8,
                self.Context.Theme.Colors.AccentWarm, self.Context.Theme.Fonts.Heading,
                UDim2.new(1, -76, 0, 0), UDim2.fromOffset(64, 54))
            leader.TextXAlignment = Enum.TextXAlignment.Center
        elseif state.IsLeader then
            local kick = create("TextButton", {
                Name = "Kick",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -7, 0.5, 0),
                Size = UDim2.fromOffset(58, 28),
                BackgroundColor3 = Color3.fromRGB(58, 35, 35),
                BorderSizePixel = 0,
                Text = "REMOVE",
                TextColor3 = Color3.fromRGB(241, 190, 182),
                TextSize = 8,
                Font = self.Context.Theme.Fonts.Heading,
            }, row)
            corner(kick, 5)
            kick.Activated:Connect(function()
                self:RunAction("Kick", {TargetUserId = member.UserId})
            end)
        end
    end
end

function PartyScreen:RenderPlayers()
    self:Clear(self.PlayerList)
    local inParty = self.PartyState ~= nil
    local isLeader = self.PartyState and self.PartyState.IsLeader
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            local row = create("Frame", {
                Name = "Player_" .. tostring(target.UserId),
                Size = UDim2.new(1, -4, 0, 48),
                BackgroundColor3 = self.Context.Theme.Colors.SurfaceRaised,
                BackgroundTransparency = 0.12,
                BorderSizePixel = 0,
            }, self.PlayerList)
            corner(row, 7)
            label(row, "Name", target.DisplayName, 10,
                self.Context.Theme.Colors.Text, self.Context.Theme.Fonts.Heading,
                UDim2.fromOffset(10, 0), UDim2.new(0.60, -10, 1, 0))
            local invite = create("TextButton", {
                Name = "Invite",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -7, 0.5, 0),
                Size = UDim2.fromOffset(76, 29),
                BackgroundColor3 = self.Context.Theme.Colors.SurfaceHover,
                BorderSizePixel = 0,
                Text = inParty and (isLeader and "INVITE" or "LEADER ONLY") or "INVITE",
                TextColor3 = self.Context.Theme.Colors.AccentWarm,
                TextSize = 8,
                Font = self.Context.Theme.Fonts.Heading,
                Active = not inParty or isLeader == true,
                AutoButtonColor = not inParty or isLeader == true,
            }, row)
            corner(invite, 5)
            invite.Activated:Connect(function()
                if not inParty or isLeader then
                    self:RunAction("Invite", {TargetUserId = target.UserId})
                end
            end)
        end
    end
    if #Players:GetPlayers() <= 1 then
        label(self.PlayerList, "NoPlayers", "NO OTHER PLAYERS IN THIS SERVER", 9,
            self.Context.Theme.Colors.TextMuted, self.Context.Theme.Fonts.Heading,
            UDim2.fromOffset(8, 12), UDim2.new(1, -16, 0, 28))
    end
end

function PartyScreen:RenderInvitations()
    self:Clear(self.InviteList)
    local invitations = self.Invitations or {}
    self.InviteList.Visible = #invitations > 0
    for index, invite in ipairs(invitations) do
        local text = label(self.InviteList, "InviteText", "INVITED BY  " .. tostring(invite.Name), 9,
            self.Context.Theme.Colors.Text, self.Context.Theme.Fonts.Heading,
            UDim2.fromOffset(12, 0), UDim2.new(0.50, -12, 1, 0))
        text.LayoutOrder = index
        local accept = create("TextButton", {
            Name = "Accept",
            Position = UDim2.new(0.55, 0, 0.16, 0),
            Size = UDim2.new(0.20, 0, 0.68, 0),
            BackgroundColor3 = Color3.fromRGB(57, 83, 67),
            BorderSizePixel = 0,
            Text = "ACCEPT",
            TextColor3 = Color3.fromRGB(222, 245, 224),
            TextSize = 8,
            Font = self.Context.Theme.Fonts.Heading,
        }, self.InviteList)
        corner(accept, 5)
        accept.Activated:Connect(function()
            self:RunAction("Accept", {LeaderUserId = invite.LeaderUserId})
        end)
        local decline = create("TextButton", {
            Name = "Decline",
            Position = UDim2.new(0.77, 0, 0.16, 0),
            Size = UDim2.new(0.19, 0, 0.68, 0),
            BackgroundColor3 = Color3.fromRGB(58, 37, 37),
            BorderSizePixel = 0,
            Text = "DECLINE",
            TextColor3 = Color3.fromRGB(245, 214, 208),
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
    self.Invitations = result.Invitations or {}
    self:RenderMembers()
    self:RenderPlayers()
    self:RenderInvitations()
end

function PartyScreen:Open()
    self:Build()
    self.Root.Visible = true
    self:Refresh()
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
        self.Connections.PlayerAdded = Players.PlayerAdded:Connect(function() self:RenderPlayers() end)
        self.Connections.PlayerRemoving = Players.PlayerRemoving:Connect(function() self:RenderPlayers() end)
    end
end

function PartyScreen:Close()
    if self.Root then self.Root.Visible = false end
end

return PartyScreen
