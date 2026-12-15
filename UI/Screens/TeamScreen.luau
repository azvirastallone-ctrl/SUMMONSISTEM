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

    local formation = create("Frame", {
        Name = "FormationArea",
        Position = UDim2.new(0, 0, 0, 72),
        Size = UDim2.new(1, 0, 1, -132),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, root)

    local function makeSlot(slotNumber, side, row)
        local slot = create("TextButton", {
            Name = "TeamSlot" .. slotNumber,
            AnchorPoint = Vector2.new(side == "Left" and 0 or 1, 0.5),
            Position = UDim2.new(side == "Left" and 0.055 or 0.945, 0, row, 0),
            Size = UDim2.fromOffset(148, 164),
            BackgroundColor3 = colors.Surface,
            BackgroundTransparency = 0.06,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 4,
        }, formation)
        corner(slot, 10)
        stroke(slot, colors.Border, 0.58, 1)

        local viewport = create("ViewportFrame", {
            Name = "UnitModelViewport",
            Position = UDim2.fromOffset(5, 5),
            Size = UDim2.new(1, -10, 1, -30),
            BackgroundColor3 = colors.BackgroundDeep,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Ambient = Color3.fromRGB(170, 190, 205),
            LightColor = Color3.fromRGB(255, 235, 205),
            LightDirection = Vector3.new(-0.4, -1, -0.3),
            Visible = false,
            ZIndex = 5,
        }, slot)
        corner(viewport, 7)
        local world = create("WorldModel", {Name = "UnitWorld"}, viewport)
        local camera = create("Camera", {Name = "UnitCamera", FieldOfView = 34}, viewport)
        viewport.CurrentCamera = camera

        local art = create("ImageLabel", {
            Name = "UnitPortraitFallback",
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
            Viewport = viewport,
            World = world,
            Camera = camera,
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

    local preview = create("Frame", {
        Name = "BottomTeamPreview",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -48),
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
        UDim2.new(0.5, -170, 1, -20), UDim2.fromOffset(340, 16))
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

function TeamScreen:RenderUnitViewport(slot, characterKey)
    local card = self.SlotCards[slot]
    if not card or not card.World or not card.Camera then return false end

    for _, child in ipairs(card.World:GetChildren()) do child:Destroy() end

    local modelFolder = Stellar:FindFirstChild("CharacterModels")
    if not modelFolder then return false end

    local source = modelFolder:FindFirstChild(characterKey)
    if not source or not source:IsA("Model") then return false end

    local ok, clone = pcall(function()
        local wasArchivable = source.Archivable
        source.Archivable = true
        local result = source:Clone()
        source.Archivable = wasArchivable
        return result
    end)
    if not ok or not clone then
        warn("[Gacha Legends] Could not clone 3D character model: " .. tostring(characterKey))
        return false
    end

    clone.Name = characterKey .. "_TeamPreview"
    for _, descendant in ipairs(clone:GetDescendants()) do
        if descendant:IsA("Script") or descendant:IsA("LocalScript") or descendant:IsA("ModuleScript") then
            descendant:Destroy()
        elseif descendant:IsA("BasePart") then
            descendant.Anchored = true
            descendant.CanCollide = false
            descendant.CanTouch = false
            descendant.CanQuery = false
        end
    end

    clone.Parent = card.World
    local boundsCFrame, boundsSize = clone:GetBoundingBox()
    local focus = boundsCFrame.Position + Vector3.new(0, boundsSize.Y * 0.08, 0)
    local distance = math.max(boundsSize.Y * 1.75, boundsSize.X * 1.9, boundsSize.Z * 2.5, 4)
    card.Camera.FieldOfView = 34
    card.Camera.CFrame = CFrame.lookAt(
        focus + Vector3.new(distance * 0.10, boundsSize.Y * 0.06, distance),
        focus
    )
    return true
end

function TeamScreen:updateResponsiveLayout()
    if not self.Root then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local mobile = viewport.X < 760
    local compact = viewport.X < 1050

    for index, card in pairs(self.SlotCards) do
        local left = index <= 3
        local row = (index - 1) % 3
        local width = mobile and 82 or (compact and 116 or 148)
        local height = mobile and 104 or (compact and 132 or 164)
        card.Button.Size = UDim2.fromOffset(width, height)
        card.Button.Position = UDim2.new(left and (mobile and 0.018 or 0.045) or (mobile and 0.982 or 0.955), 0,
            row == 0 and 0.19 or (row == 1 and 0.5 or 0.81), 0)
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
            local hasModel = self:RenderUnitViewport(slot, key)
            card.Art.Image = imageForCharacter(key)
            card.Art.Visible = not hasModel and card.Art.Image ~= ""
            card.Viewport.Visible = hasModel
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
            card.Viewport.Visible = false
            for _, child in ipairs(card.World:GetChildren()) do child:Destroy() end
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
    if self.ViewportConnection then
        self.ViewportConnection:Disconnect()
        self.ViewportConnection = nil
    end
end

return TeamScreen
