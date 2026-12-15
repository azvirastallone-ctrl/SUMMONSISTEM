--========================================================
-- GACHA LEGENDS - TEAM SCREEN
-- Six-unit loadout with a live player avatar centerpiece.
-- Uses the existing CharactersServer RemoteFunctions and AssetCatalog.
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Stellar = ReplicatedStorage:WaitForChild("StellarOdyssey")
local GetCharacterData = Stellar:WaitForChild("GetCharacterData")
local CharacterAction = Stellar:WaitForChild("CharacterAction")
local Assets = require(Stellar:WaitForChild("AssetCatalog"))

local TeamScreen = {}
TeamScreen.__index = TeamScreen

local SLOT_COUNT = 6
local CURRENCY_ORDER = {
    {Key = "Azuras", Label = "AZURAS", Color = Color3.fromRGB(229, 192, 126)},
    {Key = "Oro", Label = "ORO", Color = Color3.fromRGB(232, 201, 125)},
    {Key = "Astralitas", Label = "ASTRALITAS", Color = Color3.fromRGB(105, 202, 225)},
    {Key = "Stardust", Label = "STARDUST", Color = Color3.fromRGB(173, 187, 205)},
    {Key = "PremiumStardust", Label = "PREMIUM STARDUST", Color = Color3.fromRGB(190, 157, 232)},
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

local function stroke(parent, color, transparency, thickness)
    return create("UIStroke", {
        Color = color,
        Transparency = transparency or 0.7,
        Thickness = thickness or 1,
    }, parent)
end

local function gradient(parent, rotation, first, last)
    create("UIGradient", {
        Rotation = rotation or 0,
        Color = ColorSequence.new(first, last),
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

local function formatAmount(value)
    local number = math.max(0, tonumber(value) or 0)
    if number >= 1000000000 then
        return string.format("%.1fB", number / 1000000000)
    elseif number >= 1000000 then
        return string.format("%.1fM", number / 1000000)
    elseif number >= 10000 then
        return string.format("%.1fK", number / 1000)
    end
    return tostring(math.floor(number))
end

local function imageForCharacter(characterKey)
    local entry = Assets.Characters and Assets.Characters[characterKey]
    if not entry then return "" end
    return Assets.Image(entry.Portrait or entry.Icon or "")
end

function TeamScreen.new(context)
    return setmetatable({
        Context = context,
        Root = nil,
        Data = nil,
        SelectedSlot = nil,
        SlotCards = {},
        CurrencyLabels = {},
        AvatarWorld = nil,
        AvatarCamera = nil,
        RosterPanel = nil,
        StatusLabel = nil,
        ViewportConnection = nil,
        CharacterConnection = nil,
    }, TeamScreen)
end

function TeamScreen:Build()
    if self.Root then return end

    local colors = self.Context.Theme.Colors
    local fonts = self.Context.Theme.Fonts
    local root = create("Frame", {
        Name = "TeamScreen",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = colors.Background,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Visible = false,
        ClipsDescendants = true,
    }, self.Context.Content)
    self.Root = root
    gradient(root, 28, Color3.fromRGB(8, 29, 46), Color3.fromRGB(2, 6, 13))

    local glow = create("Frame", {
        Name = "CenterAtmosphere",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.48),
        Size = UDim2.fromScale(0.48, 0.72),
        BackgroundColor3 = colors.Accent,
        BackgroundTransparency = 0.96,
        BorderSizePixel = 0,
        ZIndex = 0,
    }, root)
    corner(glow, 400)

    label(root, "Title", "TEAM", 26, colors.Text, fonts.Display,
        UDim2.fromOffset(26, 14), UDim2.new(0.4, 0, 0, 32))
    label(root, "Subtitle", "SIX UNIT FORMATION  /  RESONATOR LOADOUT", 9,
        colors.Accent, fonts.Heading,
        UDim2.fromOffset(28, 47), UDim2.new(0.6, 0, 0, 16))

    local wallet = create("Frame", {
        Name = "CurrencyWallet",
        AnchorPoint = Vector2.new(0, 0),
        Position = UDim2.new(0, 24, 0, 68),
        Size = UDim2.new(1, -48, 0, 48),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, root)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, wallet)

    for index, currency in ipairs(CURRENCY_ORDER) do
        local tile = create("Frame", {
            Name = currency.Key,
            LayoutOrder = index,
            Size = UDim2.new(0.2, -6, 0, 42),
            BackgroundColor3 = colors.Surface,
            BackgroundTransparency = 0.08,
            BorderSizePixel = 0,
        }, wallet)
        corner(tile, 8)
        stroke(tile, colors.Border, 0.82, 1)
        label(tile, "CurrencyName", currency.Label, 7, currency.Color, fonts.Heading,
            UDim2.fromOffset(8, 4), UDim2.new(1, -14, 0, 12))
        self.CurrencyLabels[currency.Key] = label(tile, "Amount", "—", 12,
            colors.Text, fonts.Heading,
            UDim2.fromOffset(8, 18), UDim2.new(1, -14, 0, 18))
    end

    local formation = create("Frame", {
        Name = "FormationArea",
        Position = UDim2.new(0, 0, 0, 126),
        Size = UDim2.new(1, 0, 1, -234),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, root)

    local center = create("Frame", {
        Name = "PlayerAvatarRing",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.49),
        Size = UDim2.fromOffset(228, 228),
        BackgroundColor3 = colors.SurfaceRaised,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, formation)
    corner(center, 120)
    stroke(center, colors.Accent, 0.28, 2)
    gradient(center, 45, Color3.fromRGB(26, 65, 84), Color3.fromRGB(5, 14, 26))

    local avatar = create("ViewportFrame", {
        Name = "PlayerAvatar",
        Position = UDim2.fromOffset(8, 8),
        Size = UDim2.new(1, -16, 1, -16),
        BackgroundColor3 = colors.BackgroundDeep,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Ambient = Color3.fromRGB(180, 202, 216),
        LightColor = Color3.fromRGB(255, 239, 210),
        LightDirection = Vector3.new(-0.4, -1, -0.3),
        ZIndex = 3,
    }, center)
    corner(avatar, 120)
    self.AvatarViewport = avatar
    self.AvatarWorld = create("WorldModel", {Name = "AvatarWorld"}, avatar)
    self.AvatarCamera = create("Camera", {Name = "AvatarCamera", FieldOfView = 34}, avatar)
    avatar.CurrentCamera = self.AvatarCamera

    label(center, "PlayerTag", "YOUR RESONATOR", 8, colors.AccentWarm, fonts.Heading,
        UDim2.new(0.5, -70, 1, -28), UDim2.fromOffset(140, 16)).ZIndex = 4

    local function makeSlot(slotNumber, side, row)
        local slot = create("TextButton", {
            Name = "TeamSlot" .. slotNumber,
            AnchorPoint = Vector2.new(side == "Left" and 0 or 1, 0.5),
            Position = UDim2.new(side == "Left" and 0.055 or 0.945, 0, row, 0),
            Size = UDim2.fromOffset(112, 122),
            BackgroundColor3 = colors.Surface,
            BackgroundTransparency = 0.06,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 4,
        }, formation)
        corner(slot, 10)
        stroke(slot, colors.Border, 0.58, 1)

        local art = create("ImageLabel", {
            Name = "UnitPortrait",
            Position = UDim2.fromOffset(5, 5),
            Size = UDim2.new(1, -10, 1, -30),
            BackgroundColor3 = colors.SurfaceRaised,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Image = "",
            ScaleType = Enum.ScaleType.Crop,
            Visible = false,
            ZIndex = 5,
        }, slot)
        corner(art, 7)

        local empty = label(slot, "EmptyLabel", "＋\nEMPTY", 10, colors.TextMuted, fonts.Heading,
            UDim2.fromOffset(4, 24), UDim2.new(1, -8, 0, 56))
        empty.TextXAlignment = Enum.TextXAlignment.Center
        empty.TextYAlignment = Enum.TextYAlignment.Center
        empty.ZIndex = 6

        local name = label(slot, "UnitName", "SLOT " .. slotNumber, 8, colors.Text, fonts.Heading,
            UDim2.new(0, 7, 1, -23), UDim2.new(1, -14, 0, 16))
        name.TextXAlignment = Enum.TextXAlignment.Center
        name.TextTruncate = Enum.TextTruncate.AtEnd
        name.ZIndex = 7

        local clear = create("TextButton", {
            Name = "ClearSlot",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -2, 0, 2),
            Size = UDim2.fromOffset(22, 22),
            BackgroundColor3 = Color3.fromRGB(8, 13, 22),
            BackgroundTransparency = 0.08,
            BorderSizePixel = 0,
            Text = "×",
            TextColor3 = colors.Text,
            TextSize = 17,
            Font = fonts.Heading,
            Visible = false,
            ZIndex = 8,
        }, slot)
        corner(clear, 7)
        clear.Activated:Connect(function()
            self:ClearSlot(slotNumber)
        end)

        slot.Activated:Connect(function()
            self:OpenRoster(slotNumber)
        end)

        self.SlotCards[slotNumber] = {
            Button = slot,
            Art = art,
            Empty = empty,
            Name = name,
            Clear = clear,
        }
    end

    makeSlot(1, "Left", 0.22)
    makeSlot(2, "Left", 0.50)
    makeSlot(3, "Left", 0.78)
    makeSlot(4, "Right", 0.22)
    makeSlot(5, "Right", 0.50)
    makeSlot(6, "Right", 0.78)

    local bottom = create("Frame", {
        Name = "PlayerExperiencePanel",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -16),
        Size = UDim2.new(1, -52, 0, 78),
        BackgroundColor3 = colors.Surface,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, root)
    corner(bottom, 11)
    stroke(bottom, colors.Border, 0.76, 1)
    gradient(bottom, 0, Color3.fromRGB(18, 42, 60), colors.Surface)

    self.PlayerLevelLabel = label(bottom, "PlayerLevel", "PLAYER LEVEL  1", 12,
        colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(18, 10), UDim2.fromOffset(180, 22))
    self.PlayerExpLabel = label(bottom, "PlayerExperience", "0 / 1000 EXP", 9,
        colors.TextSecondary, fonts.Medium,
        UDim2.new(1, -180, 0, 10), UDim2.fromOffset(155, 20))
    self.PlayerExpLabel.TextXAlignment = Enum.TextXAlignment.Right

    local expBack = create("Frame", {
        Name = "ExperienceTrack",
        Position = UDim2.fromOffset(18, 43),
        Size = UDim2.new(1, -36, 0, 9),
        BackgroundColor3 = colors.BackgroundDeep,
        BorderSizePixel = 0,
        ZIndex = 5,
    }, bottom)
    corner(expBack, 8)
    self.ExperienceFill = create("Frame", {
        Name = "ExperienceFill",
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = colors.Accent,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, expBack)
    corner(self.ExperienceFill, 8)
    gradient(self.ExperienceFill, 0, colors.Accent, colors.AccentWarm)

    local preview = create("Frame", {
        Name = "BottomTeamPreview",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -145),
        Size = UDim2.new(1, -52, 0, 40),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 5,
    }, root)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, preview)
    self.PreviewSlots = {}
    for slot = 1, SLOT_COUNT do
        local previewSlot = create("Frame", {
            Name = "PreviewSlot" .. slot,
            LayoutOrder = slot,
            Size = UDim2.fromOffset(38, 38),
            BackgroundColor3 = colors.SurfaceRaised,
            BorderSizePixel = 0,
            ZIndex = 6,
        }, preview)
        corner(previewSlot, 7)
        stroke(previewSlot, colors.Border, 0.72, 1)
        local previewImage = create("ImageLabel", {
            Name = "Portrait",
            Size = UDim2.new(1, -4, 1, -4),
            Position = UDim2.fromOffset(2, 2),
            BackgroundTransparency = 1,
            Image = "",
            ScaleType = Enum.ScaleType.Crop,
            Visible = false,
            ZIndex = 7,
        }, previewSlot)
        corner(previewImage, 5)
        local previewNumber = label(previewSlot, "SlotNumber", tostring(slot), 8,
            colors.TextMuted, fonts.Heading,
            UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
        previewNumber.TextXAlignment = Enum.TextXAlignment.Center
        previewNumber.ZIndex = 8
        self.PreviewSlots[slot] = {Image = previewImage, Number = previewNumber}
    end

    self.StatusLabel = label(root, "TeamStatus", "SELECT A SLOT TO ASSIGN A UNIT",
        8, colors.TextMuted, fonts.Heading,
        UDim2.new(0.5, -170, 1, -174), UDim2.fromOffset(340, 16))
    self.StatusLabel.TextXAlignment = Enum.TextXAlignment.Center
    self.StatusLabel.ZIndex = 6

    self.RosterPanel = create("Frame", {
        Name = "UnitSelectionPanel",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0.78, 0, 0.56, 0),
        BackgroundColor3 = colors.BackgroundDeep,
        BackgroundTransparency = 0.02,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 20,
    }, root)
    corner(self.RosterPanel, 14)
    stroke(self.RosterPanel, colors.Accent, 0.35, 1.5)

    label(self.RosterPanel, "RosterTitle", "SELECT UNIT", 18, colors.Text,
        fonts.Display, UDim2.fromOffset(20, 14), UDim2.new(0.65, 0, 0, 28)).ZIndex = 22
    self.RosterSubtitle = label(self.RosterPanel, "RosterSubtitle", "ASSIGNING SLOT 1",
        8, colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(21, 43), UDim2.new(0.7, 0, 0, 16))
    self.RosterSubtitle.ZIndex = 22

    local closeRoster = create("TextButton", {
        Name = "CloseRoster",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 12),
        Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = colors.SurfaceRaised,
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = colors.Text,
        TextSize = 22,
        Font = fonts.Heading,
        ZIndex = 22,
    }, self.RosterPanel)
    corner(closeRoster, 8)
    closeRoster.Activated:Connect(function()
        self.RosterPanel.Visible = false
    end)

    self.RosterScroll = create("ScrollingFrame", {
        Name = "OwnedUnits",
        Position = UDim2.fromOffset(16, 72),
        Size = UDim2.new(1, -32, 1, -88),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 22,
    }, self.RosterPanel)
    create("UIGridLayout", {
        CellSize = UDim2.new(0, 112, 0, 142),
        CellPadding = UDim2.fromOffset(10, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.RosterScroll)

    self:updateResponsiveLayout()
end

function TeamScreen:RenderAvatar()
    if not self.AvatarWorld or not self.AvatarCamera then return end
    for _, child in ipairs(self.AvatarWorld:GetChildren()) do child:Destroy() end
    local character = player.Character
    if not character then return end

    local previous = character.Archivable
    character.Archivable = true
    local ok, clone = pcall(function() return character:Clone() end)
    character.Archivable = previous
    if not ok or not clone then return end

    for _, item in ipairs(clone:GetDescendants()) do
        if item:IsA("Script") or item:IsA("LocalScript") or item:IsA("ModuleScript") then
            item:Destroy()
        elseif item:IsA("BasePart") then
            item.Anchored = true
            item.CanCollide = false
            item.CanTouch = false
            item.CanQuery = false
        end
    end
    clone.Parent = self.AvatarWorld
    local pivot = clone:GetPivot()
    local _, size = clone:GetBoundingBox()
    local focus = pivot.Position + Vector3.new(0, size.Y * 0.12, 0)
    local distance = math.max(5, size.Y * 1.9)
    self.AvatarCamera.CFrame = CFrame.lookAt(
        focus + Vector3.new(0, size.Y * 0.08, distance),
        focus
    )
end

function TeamScreen:updateResponsiveLayout()
    if not self.Root then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local mobile = viewport.X < 760
    local compact = viewport.X < 1050

    local wallet = self.Root:FindFirstChild("CurrencyWallet")
    if wallet then
        wallet.Size = UDim2.new(1, -32, 0, 48)
        wallet.Position = UDim2.new(0, 16, 0, 68)
    end

    local center = self.Root:FindFirstChild("FormationArea")
        and self.Root.FormationArea:FindFirstChild("PlayerAvatarRing")
    if center then
        local diameter = mobile and 148 or (compact and 180 or 228)
        center.Size = UDim2.fromOffset(diameter, diameter)
    end

    for index, card in pairs(self.SlotCards) do
        local left = index <= 3
        local row = (index - 1) % 3
        local width = mobile and 76 or (compact and 90 or 112)
        local height = mobile and 92 or (compact and 104 or 122)
        card.Button.Size = UDim2.fromOffset(width, height)
        card.Button.Position = UDim2.new(left and (mobile and 0.025 or 0.055) or (mobile and 0.975 or 0.945), 0,
            row == 0 and 0.22 or (row == 1 and 0.5 or 0.78), 0)
        card.Name.TextSize = mobile and 7 or 8
    end

    if self.RosterPanel then
        self.RosterPanel.Size = UDim2.new(mobile and 0.94 or 0.78, 0, mobile and 0.68 or 0.56, 0)
    end
end

function TeamScreen:Render()
    if not self.Data then return end
    local data = self.Data
    local colors = self.Context.Theme.Colors

    for _, currency in ipairs(CURRENCY_ORDER) do
        local target = self.CurrencyLabels[currency.Key]
        if target then target.Text = formatAmount((data.Currencies or {})[currency.Key]) end
    end

    local progress = data.PlayerProgress or {}
    local level = math.max(1, math.floor(tonumber(progress.Level) or 1))
    local experience = math.max(0, tonumber(progress.Experience) or 0)
    local required = math.max(1, tonumber(progress.ExperienceToNext) or 1000)
    self.PlayerLevelLabel.Text = string.format("PLAYER LEVEL  %d", level)
    self.PlayerExpLabel.Text = string.format("%s / %s EXP", formatAmount(experience), formatAmount(required))
    self.ExperienceFill.Size = UDim2.new(math.clamp(experience / required, 0, 1), 0, 1, 0)

    local equipped = data.EquippedTeam or {}
    for slot = 1, SLOT_COUNT do
        local preview = self.PreviewSlots[slot]
        local previewKey = equipped[tostring(slot)] or equipped[slot]
        local previewInfo = previewKey and Assets.CharacterInfo and Assets.CharacterInfo[previewKey]
        if previewInfo then
            preview.Image.Image = imageForCharacter(previewKey)
            preview.Image.Visible = preview.Image.Image ~= ""
            preview.Number.Visible = not preview.Image.Visible
            local rarity = math.clamp(math.floor(tonumber(previewInfo.Rarity) or 4), 3, 5)
            local rarityColor = rarity == 5 and Color3.fromRGB(232, 192, 119)
                or (rarity == 4 and Color3.fromRGB(178, 143, 231) or colors.Accent)
            local previewStroke = preview.Image.Parent:FindFirstChildOfClass("UIStroke")
            if previewStroke then previewStroke.Color = rarityColor end
        else
            preview.Image.Visible = false
            preview.Number.Visible = true
            local previewStroke = preview.Image.Parent:FindFirstChildOfClass("UIStroke")
            if previewStroke then previewStroke.Color = colors.Border end
        end
    end

    for slot = 1, SLOT_COUNT do
        local card = self.SlotCards[slot]
        local key = equipped[tostring(slot)] or equipped[slot]
        local info = key and Assets.CharacterInfo and Assets.CharacterInfo[key]
        if info then
            card.Art.Image = imageForCharacter(key)
            card.Art.Visible = card.Art.Image ~= ""
            card.Empty.Visible = false
            card.Name.Text = info.Name or key
            card.Clear.Visible = true
            local rarity = math.clamp(math.floor(tonumber(info.Rarity) or 4), 3, 5)
            local rarityColor = rarity == 5 and Color3.fromRGB(232, 192, 119)
                or (rarity == 4 and Color3.fromRGB(178, 143, 231) or colors.Accent)
            local edge = card.Button:FindFirstChildOfClass("UIStroke")
            if edge then edge.Color = rarityColor end
        else
            card.Art.Visible = false
            card.Empty.Visible = true
            card.Name.Text = "SLOT " .. slot
            card.Clear.Visible = false
            local edge = card.Button:FindFirstChildOfClass("UIStroke")
            if edge then edge.Color = colors.Border end
        end
    end
end

function TeamScreen:Refresh()
    local ok, result = pcall(function()
        return GetCharacterData:InvokeServer()
    end)
    if not ok or type(result) ~= "table" or result.Success ~= true then
        if self.StatusLabel then self.StatusLabel.Text = "COULD NOT LOAD YOUR UNIT DATA" end
        return false
    end
    self.Data = result
    self:Render()
    return true
end

function TeamScreen:OpenRoster(slot)
    self.SelectedSlot = slot
    self:Refresh()
    self.RosterSubtitle.Text = "ASSIGNING SLOT " .. tostring(slot)
    for _, child in ipairs(self.RosterScroll:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIGridLayout") then child:Destroy() end
    end

    local owned = self.Data and self.Data.Characters or {}
    local keys = {}
    for key, entry in pairs(owned) do
        if type(entry) == "table" or (tonumber(entry) or 0) > 0 then
            table.insert(keys, key)
        end
    end
    table.sort(keys, function(a, b)
        local ai = Assets.CharacterInfo and Assets.CharacterInfo[a] or {}
        local bi = Assets.CharacterInfo and Assets.CharacterInfo[b] or {}
        if (tonumber(ai.Rarity) or 0) ~= (tonumber(bi.Rarity) or 0) then
            return (tonumber(ai.Rarity) or 0) > (tonumber(bi.Rarity) or 0)
        end
        return tostring(ai.Name or a) < tostring(bi.Name or b)
    end)

    local equipped = self.Data and self.Data.EquippedTeam or {}
    local alreadyEquipped = {}
    for otherSlot, characterKey in pairs(equipped) do
        if tonumber(otherSlot) ~= slot then alreadyEquipped[characterKey] = true end
    end

    for index, key in ipairs(keys) do
        local info = Assets.CharacterInfo and Assets.CharacterInfo[key]
        if info then
            local card = create("TextButton", {
                Name = "Unit_" .. key,
                LayoutOrder = index,
                BackgroundColor3 = alreadyEquipped[key] and self.Context.Theme.Colors.BackgroundDeep
                    or self.Context.Theme.Colors.SurfaceRaised,
                BackgroundTransparency = 0.04,
                BorderSizePixel = 0,
                AutoButtonColor = not alreadyEquipped[key],
                Text = "",
                ZIndex = 23,
            }, self.RosterScroll)
            corner(card, 9)
            local rarity = math.clamp(math.floor(tonumber(info.Rarity) or 4), 3, 5)
            local rarityColor = rarity == 5 and Color3.fromRGB(232, 192, 119)
                or (rarity == 4 and Color3.fromRGB(178, 143, 231) or self.Context.Theme.Colors.Accent)
            stroke(card, rarityColor, alreadyEquipped[key] and 0.82 or 0.42, 1)

            local portrait = create("ImageLabel", {
                Name = "Portrait",
                Position = UDim2.fromOffset(5, 5),
                Size = UDim2.new(1, -10, 1, -34),
                BackgroundColor3 = self.Context.Theme.Colors.Background,
                BorderSizePixel = 0,
                Image = imageForCharacter(key),
                ScaleType = Enum.ScaleType.Crop,
                ZIndex = 24,
            }, card)
            corner(portrait, 6)

            local unitName = label(card, "UnitName", info.Name or key, 9,
                self.Context.Theme.Colors.Text, self.Context.Theme.Fonts.Heading,
                UDim2.new(0, 5, 1, -27), UDim2.new(1, -10, 0, 18))
            unitName.TextXAlignment = Enum.TextXAlignment.Center
            unitName.TextTruncate = Enum.TextTruncate.AtEnd
            unitName.ZIndex = 25

            if alreadyEquipped[key] then
                local used = label(card, "EquippedTag", "IN TEAM", 7,
                    self.Context.Theme.Colors.AccentWarm, self.Context.Theme.Fonts.Heading,
                    UDim2.new(0, 0, 0, 5), UDim2.new(1, 0, 0, 14))
                used.TextXAlignment = Enum.TextXAlignment.Center
                used.ZIndex = 26
            else
                card.Activated:Connect(function()
                    self:Equip(slot, key)
                end)
            end
        end
    end

    if #keys == 0 then
        label(self.RosterScroll, "EmptyRoster", "NO UNITS OWNED YET", 10,
            self.Context.Theme.Colors.TextMuted, self.Context.Theme.Fonts.Heading,
            UDim2.fromOffset(12, 12), UDim2.new(1, -24, 0, 28)).ZIndex = 24
    end
    self.RosterPanel.Visible = true
end

function TeamScreen:Equip(slot, characterKey)
    local ok, result = pcall(function()
        return CharacterAction:InvokeServer("EquipTeamSlot", {
            Slot = slot,
            Character = characterKey,
        })
    end)
    if ok and type(result) == "table" and result.Success then
        self.Data = result.Data
        self:Render()
        self.RosterPanel.Visible = false
        self.StatusLabel.Text = "UNIT EQUIPPED  /  SLOT " .. tostring(slot)
    else
        local errorCode = type(result) == "table" and result.Error or "CONNECTION_ERROR"
        self.StatusLabel.Text = "COULD NOT EQUIP UNIT  /  " .. tostring(errorCode)
    end
end

function TeamScreen:ClearSlot(slot)
    local ok, result = pcall(function()
        return CharacterAction:InvokeServer("ClearTeamSlot", {Slot = slot})
    end)
    if ok and type(result) == "table" and result.Success then
        self.Data = result.Data
        self:Render()
        self.StatusLabel.Text = "SLOT " .. tostring(slot) .. " CLEARED"
    else
        self.StatusLabel.Text = "COULD NOT CLEAR THIS SLOT"
    end
end

function TeamScreen:Open()
    self:Build()
    self.Root.Visible = true
    self:Refresh()
    self:RenderAvatar()

    if self.CharacterConnection then self.CharacterConnection:Disconnect() end
    self.CharacterConnection = player.CharacterAdded:Connect(function()
        task.wait(1)
        if self.Root and self.Root.Visible then self:RenderAvatar() end
    end)

    if self.ViewportConnection then self.ViewportConnection:Disconnect() end
    local camera = workspace.CurrentCamera
    if camera then
        self.ViewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            self:updateResponsiveLayout()
        end)
    end
end

function TeamScreen:Close()
    if self.Root then
        self.Root.Visible = false
        self.RosterPanel.Visible = false
    end
    if self.CharacterConnection then
        self.CharacterConnection:Disconnect()
        self.CharacterConnection = nil
    end
    if self.ViewportConnection then
        self.ViewportConnection:Disconnect()
        self.ViewportConnection = nil
    end
end

return TeamScreen
