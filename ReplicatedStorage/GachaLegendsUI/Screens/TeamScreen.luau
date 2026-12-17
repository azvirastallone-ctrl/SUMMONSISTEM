--========================================================
-- GACHA LEGENDS - TEAM FORMATION
-- Wuthering Waves-inspired full 3D formation (no character cards).
-- Six saved presets; the active preset remains mirrored to EquippedTeam.
-- Character models are read from ReplicatedStorage/StellarOdyssey/CharacterModels.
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
local PRESET_COUNT = 6
-- Six characters stay in one side-by-side lineup, with alternating depth
-- so the formation feels layered without putting anyone above the others.
local X_POSITIONS = {-9.0, -5.4, -1.8, 1.8, 5.4, 9.0}
local Z_POSITIONS = {-2.4, 2.0, -1.3, -1.3, 2.0, -2.4}
local SLOT_SCREEN_X = {0.085, 0.255, 0.425, 0.595, 0.765, 0.935}
local SLOT_SCREEN_Y = {0.58, 0.52, 0.59, 0.59, 0.52, 0.58}
local SLOT_SCREEN_WIDTH = 0.155
local SLOT_SCREEN_HEIGHT = 0.58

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

local function label(parent, name, text, size, color, font, position, dimensions, zIndex)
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
        ZIndex = zIndex or 2,
    }, parent)
end

local function imageForCharacter(key)
    local entry = Assets.Characters and Assets.Characters[key]
    if not entry then return "" end
    return Assets.Image(entry.Portrait or entry.Icon or "")
end

-- Expected inside each character Model:
-- SlotPoses (Folder)
--   PoseSlot1 (Animation)
--   PoseSlot2 (Animation)
--   ...
--   PoseSlot6 (Animation)
-- Each animation is selected by the character's equipped team position.
local function playSlotPose(model, slot)
    local poseFolder = model:FindFirstChild("SlotPoses", true)
        or model:FindFirstChild("Poses", true)
    if not poseFolder then return nil end

    local pose = poseFolder:FindFirstChild("PoseSlot" .. tostring(slot))
    if not pose or not pose:IsA("Animation") or pose.AnimationId == "" then
        return nil
    end

    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local animator
    if humanoid then
        animator = humanoid:FindFirstChildOfClass("Animator")
        if not animator then
            animator = Instance.new("Animator")
            animator.Parent = humanoid
        end
    else
        local controller = model:FindFirstChildOfClass("AnimationController")
        if not controller then
            controller = Instance.new("AnimationController")
            controller.Name = "ViewportAnimationController"
            controller.Parent = model
        end
        animator = controller:FindFirstChildOfClass("Animator")
        if not animator then
            animator = Instance.new("Animator")
            animator.Parent = controller
        end
    end

    local ok, track = pcall(function()
        return animator:LoadAnimation(pose)
    end)
    if not ok or not track then
        warn("[TeamScreen] Could not load PoseSlot" .. tostring(slot) .. " for " .. model.Name)
        return nil
    end

    track.Looped = true
    track.Priority = Enum.AnimationPriority.Action
    track:Play(0.2, 1, 1)
    return track
end

local function cloneModel(source)
    local changed = {}
    local previous = source.Archivable
    source.Archivable = true
    for _, item in ipairs(source:GetDescendants()) do
        table.insert(changed, {Object = item, Value = item.Archivable})
        item.Archivable = true
    end
    local ok, result = pcall(function() return source:Clone() end)
    source.Archivable = previous
    for _, state in ipairs(changed) do
        if state.Object.Parent then state.Object.Archivable = state.Value end
    end
    if not ok then return nil end
    return result
end

function TeamScreen.new(context)
    return setmetatable({
        Context = context,
        Root = nil,
        Data = nil,
        SelectedSlot = nil,
        SelectedPreset = 1,
        StageWorld = nil,
        StageCamera = nil,
        StageViewport = nil,
        RosterPanel = nil,
        RosterScroll = nil,
        RosterSubtitle = nil,
        StatusLabel = nil,
        PresetButtons = {},
        SlotButtons = {},
        EquippedTeamButton = nil,
        EquippedTeamPanel = nil,
        EquippedTeamRows = {},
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
        BackgroundColor3 = Color3.fromRGB(5, 9, 16),
        BorderSizePixel = 0,
        Visible = false,
        ClipsDescendants = true,
    }, self.Context.Content)
    self.Root = root

    local atmosphere = create("Frame", {
        Name = "Atmosphere",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(7, 15, 26),
        BorderSizePixel = 0,
        ZIndex = 0,
    }, root)
    create("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(7, 12, 23)),
            ColorSequenceKeypoint.new(0.48, Color3.fromRGB(16, 34, 49)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(160, 190, 193)),
        }),
    }, atmosphere)

    -- Soft horizon and floor glow, inspired by the reference composition.
    local horizon = create("Frame", {
        Name = "HorizonGlow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.56, 0, 0.79, 0),
        Size = UDim2.new(0.92, 0, 0, 150),
        BackgroundColor3 = Color3.fromRGB(178, 221, 226),
        BackgroundTransparency = 0.78,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, root)
    corner(horizon, 100)

    local title = label(root, "TeamTitle", "TEAM", 25, colors.Text, fonts.Display,
        UDim2.fromOffset(28, 15), UDim2.fromOffset(250, 34), 5)
    title.TextStrokeTransparency = 0.8
    label(root, "TeamSubtitle", "FORMATION  /  RESONATOR SQUAD", 8,
        Color3.fromRGB(208, 190, 148), fonts.Heading,
        UDim2.fromOffset(30, 48), UDim2.fromOffset(300, 16), 5)

    -- One shared 3D scene: characters stand directly in the environment,
    -- not inside individual cards or portrait tiles.
    local stage = create("ViewportFrame", {
        Name = "Formation3D",
        Position = UDim2.new(0, 94, 0, 0),
        Size = UDim2.new(1, -112, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Ambient = Color3.fromRGB(185, 197, 205),
        LightColor = Color3.fromRGB(255, 241, 218),
        LightDirection = Vector3.new(-0.35, -1, -0.25),
        ZIndex = 2,
    }, root)
    self.StageViewport = stage
    self.StageWorld = create("WorldModel", {Name = "FormationWorld"}, stage)
    self.StageCamera = create("Camera", {Name = "FormationCamera", FieldOfView = 43}, stage)
    stage.CurrentCamera = self.StageCamera

    -- Preset selector on the far left, matching the numbered rail in the reference.
    local presetRail = create("Frame", {
        Name = "TeamPresetRail",
        Position = UDim2.fromOffset(15, 105),
        Size = UDim2.fromOffset(67, 390),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 8,
    }, root)
    create("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
    }, presetRail)

    for preset = 1, PRESET_COUNT do
        local button = create("TextButton", {
            Name = "Preset" .. preset,
            LayoutOrder = preset,
            Size = UDim2.fromOffset(56, 53),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = string.format("%02d", preset),
            TextColor3 = Color3.fromRGB(170, 183, 190),
            TextSize = 25,
            Font = fonts.Display,
            ZIndex = 9,
        }, presetRail)
        local marker = create("Frame", {
            Name = "SelectedMarker",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, -4, 0.5, 0),
            Size = UDim2.fromOffset(3, 27),
            BackgroundColor3 = Color3.fromRGB(242, 211, 139),
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 10,
        }, button)
        self.PresetButtons[preset] = {Button = button, Marker = marker}
        button.Activated:Connect(function()
            self:SelectPreset(preset)
        end)
    end

    -- Transparent hit targets float over the 3D characters. Empty positions
    -- show only a plus sign; there are deliberately no slot frames.
    local formationButtons = create("Frame", {
        Name = "FormationHitTargets",
        Position = UDim2.new(0, 94, 0, 75),
        Size = UDim2.new(1, -112, 1, -155),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 12,
    }, root)
    for slot = 1, SLOT_COUNT do
        local hit = create("TextButton", {
            Name = "FormationSlot" .. slot,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(SLOT_SCREEN_X[slot], 0, SLOT_SCREEN_Y[slot], 0),
            Size = UDim2.new(SLOT_SCREEN_WIDTH, 0, SLOT_SCREEN_HEIGHT, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 12,
        }, formationButtons)
        local plus = label(hit, "AddCharacter", "+", 42, Color3.fromRGB(246, 226, 176),
            fonts.Body, UDim2.new(0.5, -25, 0.34, -25), UDim2.fromOffset(50, 50), 14)
        plus.TextXAlignment = Enum.TextXAlignment.Center
        plus.TextStrokeTransparency = 0.35
        plus.Visible = false
        local name = label(hit, "CharacterName", "", 11, colors.Text,
            fonts.Heading, UDim2.new(0, 0, 0.80, 0), UDim2.new(1, 0, 0, 22), 14)
        name.TextXAlignment = Enum.TextXAlignment.Center
        name.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        name.TextStrokeTransparency = 0.2
        self.SlotButtons[slot] = {Button = hit, Plus = plus, Name = name}
        hit.Activated:Connect(function()
            self:OpenRoster(slot)
        end)
    end

    local teamName = label(root, "ActiveTeamName", "TEAM 01", 12, colors.Text,
        fonts.Heading, UDim2.new(0, 28, 1, -72), UDim2.fromOffset(180, 24), 15)
    teamName.TextStrokeTransparency = 0.5
    self.ActiveTeamName = teamName

    -- Simple toggle button for a readable summary of the currently equipped team.
    local equippedButton = create("TextButton", {
        Name = "EquippedTeamToggle",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -24, 0, 22),
        Size = UDim2.fromOffset(190, 34),
        BackgroundColor3 = Color3.fromRGB(17, 25, 34),
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        AutoButtonColor = true,
        Text = "EQUIPPED TEAM  ▼",
        TextColor3 = Color3.fromRGB(244, 220, 174),
        TextSize = 10,
        Font = fonts.Heading,
        ZIndex = 20,
    }, root)
    corner(equippedButton, 7)
    stroke(equippedButton, Color3.fromRGB(208, 177, 116), 0.38, 1)
    self.EquippedTeamButton = equippedButton

    local equippedPanel = create("Frame", {
        Name = "EquippedTeamDropdown",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -24, 0, 63),
        Size = UDim2.fromOffset(230, 258),
        BackgroundColor3 = Color3.fromRGB(10, 15, 22),
        BackgroundTransparency = 0.035,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 21,
    }, root)
    corner(equippedPanel, 9)
    stroke(equippedPanel, Color3.fromRGB(208, 177, 116), 0.42, 1)
    self.EquippedTeamPanel = equippedPanel

    label(equippedPanel, "DropdownTitle", "CURRENT FORMATION", 9,
        Color3.fromRGB(224, 190, 132), fonts.Heading,
        UDim2.fromOffset(12, 7), UDim2.new(1, -24, 0, 20), 23)

    for slot = 1, SLOT_COUNT do
        local row = create("Frame", {
            Name = "EquippedSlot" .. slot,
            Position = UDim2.fromOffset(9, 31 + (slot - 1) * 36),
            Size = UDim2.new(1, -18, 0, 32),
            BackgroundColor3 = Color3.fromRGB(25, 31, 39),
            BackgroundTransparency = 0.18,
            BorderSizePixel = 0,
            ZIndex = 22,
        }, equippedPanel)
        corner(row, 5)

        label(row, "SlotNumber", string.format("%02d", slot), 8,
            Color3.fromRGB(190, 178, 151), fonts.Heading,
            UDim2.fromOffset(7, 0), UDim2.fromOffset(22, 32), 24)

        local portrait = create("ImageLabel", {
            Name = "Portrait",
            Position = UDim2.fromOffset(31, 3),
            Size = UDim2.fromOffset(26, 26),
            BackgroundColor3 = Color3.fromRGB(12, 17, 24),
            BorderSizePixel = 0,
            Image = "",
            ScaleType = Enum.ScaleType.Crop,
            ZIndex = 24,
        }, row)
        corner(portrait, 4)

        local characterName = label(row, "CharacterName", "EMPTY", 9,
            Color3.fromRGB(190, 199, 205), fonts.Heading,
            UDim2.fromOffset(65, 0), UDim2.new(1, -72, 1, 0), 24)
        characterName.TextTruncate = Enum.TextTruncate.AtEnd

        self.EquippedTeamRows[slot] = {
            Portrait = portrait,
            Name = characterName,
        }
    end

    equippedButton.Activated:Connect(function()
        equippedPanel.Visible = not equippedPanel.Visible
        equippedButton.Text = equippedPanel.Visible and "EQUIPPED TEAM  ▲" or "EQUIPPED TEAM  ▼"
        if equippedPanel.Visible then
            self:RenderEquippedTeam()
        end
    end)

    self.StatusLabel = label(root, "TeamStatus", "SELECT A CHARACTER POSITION TO EDIT",
        8, Color3.fromRGB(220, 224, 219), fonts.Heading,
        UDim2.new(0.5, -190, 1, -29), UDim2.fromOffset(380, 16), 15)
    self.StatusLabel.TextXAlignment = Enum.TextXAlignment.Center
    self.StatusLabel.TextStrokeTransparency = 0.45

    local roster = create("Frame", {
        Name = "CharacterPicker",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.54, 0.5),
        Size = UDim2.new(0.76, 0, 0.66, 0),
        BackgroundColor3 = Color3.fromRGB(10, 13, 18),
        BackgroundTransparency = 0.035,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 30,
    }, root)
    corner(roster, 12)
    stroke(roster, Color3.fromRGB(208, 177, 116), 0.35, 1)
    self.RosterPanel = roster

    label(roster, "PickerTitle", "SELECT CHARACTER", 18, colors.Text,
        fonts.Display, UDim2.fromOffset(20, 13), UDim2.new(0.7, 0, 0, 28), 32)
    self.RosterSubtitle = label(roster, "PickerSubtitle", "ASSIGNING POSITION 01", 8,
        Color3.fromRGB(222, 190, 132), fonts.Heading,
        UDim2.fromOffset(22, 43), UDim2.new(0.7, 0, 0, 16), 32)

    local close = create("TextButton", {
        Name = "ClosePicker",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -13, 0, 10),
        Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = Color3.fromRGB(34, 36, 39),
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = colors.Text,
        TextSize = 22,
        Font = fonts.Heading,
        ZIndex = 33,
    }, roster)
    corner(close, 8)
    close.Activated:Connect(function() roster.Visible = false end)

    self.ClearSlotButton = create("TextButton", {
        Name = "RemoveFromTeam",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -56, 0, 10),
        Size = UDim2.fromOffset(82, 34),
        BackgroundColor3 = Color3.fromRGB(58, 35, 35),
        BorderSizePixel = 0,
        Text = "REMOVE",
        TextColor3 = Color3.fromRGB(242, 190, 181),
        TextSize = 8,
        Font = fonts.Heading,
        Visible = false,
        ZIndex = 33,
    }, roster)
    corner(self.ClearSlotButton, 7)
    self.ClearSlotButton.Activated:Connect(function()
        if self.SelectedSlot then
            self:ClearSelectedSlot(self.SelectedSlot)
            self.RosterPanel.Visible = false
        end
    end)

    self.RosterScroll = create("ScrollingFrame", {
        Name = "OwnedCharacters",
        Position = UDim2.fromOffset(16, 70),
        Size = UDim2.new(1, -32, 1, -84),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Color3.fromRGB(213, 180, 117),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 32,
    }, roster)
    create("UIGridLayout", {
        CellSize = UDim2.new(0, 112, 0, 142),
        CellPadding = UDim2.fromOffset(10, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.RosterScroll)

    self:updateResponsiveLayout()
end

function TeamScreen:RenderEquippedTeam()
    if not self.EquippedTeamRows then return end
    local equipped = self.Data and self.Data.EquippedTeam or {}

    for slot = 1, SLOT_COUNT do
        local key = equipped[tostring(slot)] or equipped[slot]
        local info = key and Assets.CharacterInfo and Assets.CharacterInfo[key]
        local row = self.EquippedTeamRows[slot]
        if row then
            row.Portrait.Image = key and imageForCharacter(key) or ""
            row.Name.Text = key and (info and (info.Name or key) or key) or "EMPTY"
            row.Name.TextColor3 = key and Color3.fromRGB(238, 238, 232)
                or Color3.fromRGB(132, 145, 153)

            local rarity = info and tonumber(info.Rarity) or 0
            local rarityColor = rarity >= 5 and Color3.fromRGB(235, 195, 120)
                or (rarity == 4 and Color3.fromRGB(183, 146, 230)
                    or Color3.fromRGB(115, 177, 222))
            local outline = row.Portrait:FindFirstChildOfClass("UIStroke")
            if outline then outline:Destroy() end
            if key then
                stroke(row.Portrait, rarityColor, 0.25, 1)
            end
        end
    end
end

function TeamScreen:RenderFormation()
    if not self.StageWorld then return end
    self.ActivePoseTracks = self.ActivePoseTracks or {}
    for _, track in ipairs(self.ActivePoseTracks) do
        pcall(function() track:Stop(0) end)
    end
    table.clear(self.ActivePoseTracks)
    for _, child in ipairs(self.StageWorld:GetChildren()) do child:Destroy() end

    local modelFolder = Stellar:FindFirstChild("CharacterModels")
    local equipped = self.Data and self.Data.EquippedTeam or {}
    local maxHeight = 5.5
    local rendered = {}

    for slot = 1, SLOT_COUNT do
        local key = equipped[tostring(slot)] or equipped[slot]
        if key and modelFolder then
            local source = modelFolder:FindFirstChild(key)
            if source and source:IsA("Model") then
                local clone = cloneModel(source)
                if clone then
                    clone.Name = key .. "_Formation"
                    for _, item in ipairs(clone:GetDescendants()) do
                        if item:IsA("Script") or item:IsA("LocalScript") or item:IsA("ModuleScript") then
                            item:Destroy()
                        elseif item:IsA("BasePart") then
                            item.Anchored = true
                            item.CanCollide = false
                            item.CanTouch = false
                            item.CanQuery = false
                            item.LocalTransparencyModifier = 0
                        end
                    end
                    clone.Parent = self.StageWorld
                    -- Keep the models at their authored scale: depth and camera
                    -- perspective naturally make nearer characters look larger.
                    clone:PivotTo(CFrame.new(X_POSITIONS[slot], 0, Z_POSITIONS[slot]))
                    local poseTrack = playSlotPose(clone, slot)
                    if poseTrack then
                        table.insert(self.ActivePoseTracks, poseTrack)
                    end
                    local bounds, size = clone:GetBoundingBox()
                    maxHeight = math.max(maxHeight, size.Y)
                    local bottom = bounds.Position.Y - size.Y / 2
                    clone:PivotTo(clone:GetPivot() * CFrame.new(0, -bottom, 0))
                    rendered[slot] = true
                end
            end
        end
    end

    local viewport = self.StageViewport.AbsoluteSize
    local aspect = math.max(1, viewport.X / math.max(1, viewport.Y))
    local distance = math.max(23, 23 / math.max(0.75, aspect / 1.75))
    self.StageCamera.FieldOfView = 43
    self.StageCamera.CFrame = CFrame.lookAt(
        Vector3.new(0, maxHeight * 0.52, distance),
        Vector3.new(0, maxHeight * 0.47, 0)
    )

    for slot = 1, SLOT_COUNT do
        local button = self.SlotButtons[slot]
        local key = equipped[tostring(slot)] or equipped[slot]
        local info = key and Assets.CharacterInfo and Assets.CharacterInfo[key]
        button.Plus.Visible = key == nil
        button.Name.Text = info and (info.Name or key) or ""
    end

    self:RenderEquippedTeam()
end

function TeamScreen:RenderPresets()
    local active = self.Data and tonumber(self.Data.ActiveTeamPreset) or self.SelectedPreset
    self.SelectedPreset = math.clamp(active or 1, 1, PRESET_COUNT)
    for preset, entry in pairs(self.PresetButtons) do
        local selected = preset == self.SelectedPreset
        entry.Button.TextColor3 = selected and Color3.fromRGB(255, 226, 155)
            or Color3.fromRGB(151, 168, 178)
        entry.Button.TextSize = selected and 29 or 24
        entry.Marker.Visible = selected
    end
    self.ActiveTeamName.Text = string.format("TEAM %02d", self.SelectedPreset)
end

function TeamScreen:Render()
    if not self.Data then return end
    self:RenderPresets()
    self:RenderFormation()
end

function TeamScreen:Refresh()
    local ok, result = pcall(function()
        return GetCharacterData:InvokeServer()
    end)
    if not ok or type(result) ~= "table" or result.Success ~= true then
        if self.StatusLabel then self.StatusLabel.Text = "COULD NOT LOAD TEAM DATA" end
        return false
    end
    self.Data = result
    self:Render()
    return true
end

function TeamScreen:RunAction(action, payload)
    local ok, result = pcall(function()
        return CharacterAction:InvokeServer(action, payload or {})
    end)
    if ok and type(result) == "table" and result.Success then
        self.Data = result.Data
        self:Render()
        return true
    end
    local reason = type(result) == "table" and result.Error or "CONNECTION_ERROR"
    if self.StatusLabel then self.StatusLabel.Text = "ACTION FAILED  /  " .. tostring(reason) end
    return false
end

function TeamScreen:SelectPreset(preset)
    if preset == self.SelectedPreset then return end
    self.StatusLabel.Text = "LOADING TEAM " .. string.format("%02d", preset)
    if self:RunAction("SetActiveTeamPreset", {Preset = preset}) then
        self.StatusLabel.Text = "TEAM " .. string.format("%02d", preset) .. " LOADED"
    end
end

function TeamScreen:OpenRoster(slot)
    self.SelectedSlot = slot
    self:Refresh()
    self.RosterSubtitle.Text = "ASSIGNING POSITION " .. string.format("%02d", slot)
    local current = self.Data and self.Data.EquippedTeam
    self.ClearSlotButton.Visible = current ~= nil and (current[tostring(slot)] ~= nil or current[slot] ~= nil)
    for _, child in ipairs(self.RosterScroll:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIGridLayout") then child:Destroy() end
    end

    local owned = self.Data and self.Data.Characters or {}
    local equipped = self.Data and self.Data.EquippedTeam or {}
    local alreadyEquipped = {}
    for otherSlot, characterKey in pairs(equipped) do
        if tonumber(otherSlot) ~= slot then alreadyEquipped[characterKey] = true end
    end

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

    for index, key in ipairs(keys) do
        local info = Assets.CharacterInfo and Assets.CharacterInfo[key]
        if info then
            local card = create("TextButton", {
                Name = "Character_" .. key,
                LayoutOrder = index,
                BackgroundColor3 = Color3.fromRGB(25, 28, 33),
                BackgroundTransparency = alreadyEquipped[key] and 0.45 or 0.05,
                BorderSizePixel = 0,
                AutoButtonColor = not alreadyEquipped[key],
                Text = "",
                ZIndex = 33,
            }, self.RosterScroll)
            corner(card, 8)
            local rarity = math.clamp(math.floor(tonumber(info.Rarity) or 4), 3, 5)
            local rarityColor = rarity == 5 and Color3.fromRGB(235, 195, 120)
                or (rarity == 4 and Color3.fromRGB(183, 146, 230) or Color3.fromRGB(115, 177, 222))
            stroke(card, rarityColor, 0.45, 1)

            local portrait = create("ImageLabel", {
                Name = "Portrait",
                Position = UDim2.fromOffset(5, 5),
                Size = UDim2.new(1, -10, 1, -34),
                BackgroundColor3 = Color3.fromRGB(12, 16, 22),
                BorderSizePixel = 0,
                Image = imageForCharacter(key),
                ScaleType = Enum.ScaleType.Crop,
                ZIndex = 34,
            }, card)
            corner(portrait, 6)
            local unitName = label(card, "UnitName", info.Name or key, 9,
                self.Context.Theme.Colors.Text, self.Context.Theme.Fonts.Heading,
                UDim2.new(0, 5, 1, -27), UDim2.new(1, -10, 0, 18), 35)
            unitName.TextXAlignment = Enum.TextXAlignment.Center
            unitName.TextTruncate = Enum.TextTruncate.AtEnd

            if alreadyEquipped[key] then
                local tag = label(card, "EquippedTag", "IN TEAM", 7,
                    Color3.fromRGB(224, 190, 132), self.Context.Theme.Fonts.Heading,
                    UDim2.new(0, 0, 0, 5), UDim2.new(1, 0, 0, 14), 36)
                tag.TextXAlignment = Enum.TextXAlignment.Center
            else
                card.Activated:Connect(function()
                    if self:RunAction("EquipTeamSlot", {Slot = slot, Character = key}) then
                        self.RosterPanel.Visible = false
                        self.StatusLabel.Text = "FORMATION SAVED AUTOMATICALLY"
                    end
                end)
            end
        end
    end

    if #keys == 0 then
        local empty = label(self.RosterScroll, "EmptyRoster", "NO CHARACTERS OWNED",
            10, self.Context.Theme.Colors.TextMuted, self.Context.Theme.Fonts.Heading,
            UDim2.fromOffset(12, 12), UDim2.new(1, -24, 0, 28), 34)
        empty.TextXAlignment = Enum.TextXAlignment.Center
    end
    self.RosterPanel.Visible = true
end

function TeamScreen:ClearSelectedSlot(slot)
    if self:RunAction("ClearTeamSlot", {Slot = slot}) then
        self.StatusLabel.Text = "POSITION CLEARED  /  FORMATION SAVED"
    end
end

function TeamScreen:updateResponsiveLayout()
    if not self.Root then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local width = camera.ViewportSize.X
    local mobile = width < 760
    local compact = width < 1050
    self.StageViewport.Position = UDim2.new(0, mobile and 70 or 94, 0, 0)
    self.StageViewport.Size = UDim2.new(1, -(mobile and 82 or 112), 1, 0)
    for slot, entry in pairs(self.SlotButtons) do
        entry.Button.Position = UDim2.new(SLOT_SCREEN_X[slot], 0, SLOT_SCREEN_Y[slot], 0)
        entry.Button.Size = UDim2.new(SLOT_SCREEN_WIDTH, 0, SLOT_SCREEN_HEIGHT, 0)
        entry.Name.TextSize = mobile and 7 or (compact and 9 or 11)
        entry.Plus.TextSize = mobile and 30 or 42
    end
    if self.RosterPanel then
        self.RosterPanel.Size = UDim2.new(mobile and 0.94 or 0.76, 0, mobile and 0.78 or 0.66, 0)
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
            self:RenderFormation()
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
