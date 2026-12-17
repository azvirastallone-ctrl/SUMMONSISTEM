--========================================================
-- GACHA LEGENDS - INTERASTRAL PHONE MENU
-- Responsive HSR-inspired phone hub.
-- Main apps open separately; Codes stays inside this panel.
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local HomeScreen = {}
HomeScreen.__index = HomeScreen

local player = Players.LocalPlayer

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
        Transparency = transparency or 0.7,
        Thickness = thickness or 1,
    }, parent)
end

local function gradient(parent, rotation, first, middle, last)
    create("UIGradient", {
        Rotation = rotation,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, first),
            ColorSequenceKeypoint.new(0.52, middle),
            ColorSequenceKeypoint.new(1, last),
        }),
    }, parent)
end

local function label(parent, name, text, size, color, font, position, dimensions, z)
    return create("TextLabel", {
        Name = name,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color,
        TextSize = size,
        Font = font,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Position = position,
        Size = dimensions,
        BorderSizePixel = 0,
        ZIndex = z or 3,
    }, parent)
end

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

function HomeScreen.new(context)
    return setmetatable({
        Context = context,
        Root = nil,
        RenderConnection = nil,
        ProfileConnections = {},
    }, HomeScreen)
end

function HomeScreen:Build()
    if self.Root then return end

    local fonts = self.Context.Theme.Fonts
    local ivory = Color3.fromRGB(241, 247, 250)
    local muted = Color3.fromRGB(166, 158, 143)
    local gold = Color3.fromRGB(224, 187, 112)
    local paleBlue = Color3.fromRGB(207, 171, 99)
    local line = Color3.fromRGB(125, 106, 75)
    local panelColor = Color3.fromRGB(9, 9, 10)

    local root = create("Frame", {
        Name = "PhoneHub",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 40,
    }, self.Context.Overlay or self.Context.Content)
    self.Root = root

    -- Full-screen shade. The avatar is re-rendered above this layer so its
    -- visible shape follows the real character instead of a rectangular cutout.
    local shade = create("Frame", {
        Name = "WorldShade",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(3, 7, 13),
        BackgroundTransparency = 0.70,
        BorderSizePixel = 0,
        ZIndex = 40,
    }, root)

    -- A transparent ViewportFrame renders a synchronized visual copy of the
    -- local character above the shade. The phone panel is created afterwards
    -- and remains in front of this layer.
    local avatarViewport = create("ViewportFrame", {
        Name = "AvatarSilhouetteLayer",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Ambient = Color3.fromRGB(190, 198, 210),
        -- Brighter, softer viewport lighting keeps the copied avatar readable
        -- without washing out its original clothing and accessory textures.
        LightColor = Color3.fromRGB(255, 250, 239),
        LightDirection = Vector3.new(-0.35, -1, -0.25),
        ZIndex = 41,
    }, root)
    local avatarWorld = create("WorldModel", {
        Name = "AvatarWorld",
    }, avatarViewport)
    local avatarCamera = create("Camera", {
        Name = "AvatarCamera",
        FieldOfView = 70,
    }, avatarViewport)
    avatarViewport.CurrentCamera = avatarCamera

    -- ViewportFrame is rendered separately from the 3D world, so this blur
    -- softens the scene behind the phone while leaving the avatar copy crisp.
    local phoneBackgroundBlur = Lighting:FindFirstChild("GachaLegendsPhoneBackgroundBlur")
    if not phoneBackgroundBlur then
        phoneBackgroundBlur = create("BlurEffect", {
            Name = "GachaLegendsPhoneBackgroundBlur",
            Size = 12,
            Enabled = false,
        }, Lighting)
    end
    self.PhoneBackgroundBlur = phoneBackgroundBlur

    self.AvatarViewport = avatarViewport
    self.AvatarWorld = avatarWorld
    self.AvatarCamera = avatarCamera
    self.AvatarPartPairs = {}
    self.AvatarBonePairs = {}
    self.AvatarClone = nil

    local function rebuildAvatarClone(character)
        for _, child in ipairs(avatarWorld:GetChildren()) do
            child:Destroy()
        end
        table.clear(self.AvatarPartPairs)
        table.clear(self.AvatarBonePairs)
        self.AvatarClone = nil
        if not character then
            avatarViewport.Visible = false
            return
        end

        -- Temporarily enable Archivable throughout the avatar hierarchy.
        -- Clone() otherwise omits non-Archivable accessories and clothing.
        local archivableStates = {}
        local previousArchivable = character.Archivable
        character.Archivable = true
        for _, descendant in ipairs(character:GetDescendants()) do
            table.insert(archivableStates, {
                Object = descendant,
                WasArchivable = descendant.Archivable,
            })
            descendant.Archivable = true
        end

        local ok, clone = pcall(function() return character:Clone() end)

        character.Archivable = previousArchivable
        for _, state in ipairs(archivableStates) do
            if state.Object.Parent then
                state.Object.Archivable = state.WasArchivable
            end
        end
        if not ok or not clone then
            avatarViewport.Visible = false
            warn("[Gacha Legends] Could not create the phone avatar render copy.")
            return
        end

        clone.Name = "LocalAvatarRenderCopy"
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
        local sourceParts, cloneParts = {}, {}
        local sourceBones, cloneBones = {}, {}
        for _, item in ipairs(character:GetDescendants()) do
            if item:IsA("BasePart") then
                table.insert(sourceParts, item)
            elseif item:IsA("Bone") then
                table.insert(sourceBones, item)
            end
        end
        for _, item in ipairs(clone:GetDescendants()) do
            if item:IsA("BasePart") then
                table.insert(cloneParts, item)
            elseif item:IsA("Bone") then
                table.insert(cloneBones, item)
            end
        end
        for index = 1, math.min(#sourceParts, #cloneParts) do
            table.insert(self.AvatarPartPairs, {
                Source = sourceParts[index],
                Copy = cloneParts[index],
            })
        end
        for index = 1, math.min(#sourceBones, #cloneBones) do
            table.insert(self.AvatarBonePairs, {
                Source = sourceBones[index],
                Copy = cloneBones[index],
            })
        end
        clone.Parent = avatarWorld
        self.AvatarClone = clone
        avatarViewport.Visible = true
    end

    local function queueAvatarRebuild(character)
        task.spawn(function()
            -- CharacterAdded may fire before the rig and appearance finish loading.
            local humanoid = character:WaitForChild("Humanoid", 10)
            local rootPart = character:WaitForChild("HumanoidRootPart", 10)
            if not humanoid or not rootPart then return end
            task.wait(1)
            if self.Root and self.Root.Parent and player.Character == character then
                rebuildAvatarClone(character)
            end
        end)
    end

    self.AvatarCharacterConnection = player.CharacterAdded:Connect(queueAvatarRebuild)
    self.AvatarAppearanceConnection = player.CharacterAppearanceLoaded:Connect(function(character)
        if self.Root and self.Root.Parent and player.Character == character then
            rebuildAvatarClone(character)
        end
    end)
    if player.Character then
        queueAvatarRebuild(player.Character)
    end

    -- Docked panel; dimensions are recalculated from the actual viewport.
    local panel = create("Frame", {
        Name = "PhonePanel",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 570, 1, 0),
        BackgroundColor3 = panelColor,
        BackgroundTransparency = 0.025,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 41,
    }, root)
    gradient(panel, 135,
        Color3.fromRGB(31, 29, 25),
        Color3.fromRGB(16, 16, 16),
        Color3.fromRGB(7, 7, 8))

    local panelEdge = create("Frame", {
        Name = "PanelEdge",
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = line,
        BackgroundTransparency = 0.72,
        BorderSizePixel = 0,
        ZIndex = 44,
    }, panel)

    local ornament = create("Frame", {
        Name = "PanelOrnament",
        Size = UDim2.new(1, 0, 0, 300),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 41,
    }, panel)

    local orbit = create("Frame", {
        Name = "OrbitRing",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.76, 0, 0.16, 0),
        Size = UDim2.fromOffset(250, 250),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 41,
    }, ornament)
    corner(orbit, 130)
    stroke(orbit, paleBlue, 0.91, 1)

    local orbitInner = create("Frame", {
        Name = "OrbitInner",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.76, 0, 0.16, 0),
        Size = UDim2.fromOffset(174, 174),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 41,
    }, ornament)
    corner(orbitInner, 100)
    stroke(orbitInner, gold, 0.93, 1)

    for i = 1, 12 do
        local x = ((i * 31) % 93) / 100
        local y = ((i * 47) % 85) / 100
        local star = create("Frame", {
            Name = "Star" .. i,
            Position = UDim2.new(x, 0, y, 0),
            Size = UDim2.fromOffset(i % 3 == 0 and 3 or 2, i % 3 == 0 and 3 or 2),
            BackgroundColor3 = i % 2 == 0 and ivory or paleBlue,
            BackgroundTransparency = 0.48,
            BorderSizePixel = 0,
            ZIndex = 42,
        }, ornament)
        corner(star, 3)
    end

    local rail = create("Frame", {
        Name = "UtilityRail",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 58, 1, 0),
        BackgroundColor3 = Color3.fromRGB(9, 9, 10),
        BackgroundTransparency = 0.10,
        BorderSizePixel = 0,
        ZIndex = 46,
    }, panel)
    create("Frame", {
        Name = "RailDivider",
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = line,
        BackgroundTransparency = 0.86,
        BorderSizePixel = 0,
        ZIndex = 47,
    }, rail)

    local body = create("ScrollingFrame", {
        Name = "PhoneContent",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, -58, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = gold,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ZIndex = 42,
    }, panel)
    create("UIPadding", {
        PaddingLeft = UDim.new(0, 22),
        PaddingRight = UDim.new(0, 18),
        PaddingTop = UDim.new(0, 18),
        PaddingBottom = UDim.new(0, 24),
    }, body)
    local bodyLayout = create("UIListLayout", {
        Padding = UDim.new(0, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, body)

    local header = create("Frame", {
        Name = "ProfileHeader",
        LayoutOrder = 1,
        Size = UDim2.new(1, 0, 0, 132),
        BackgroundColor3 = Color3.fromRGB(25, 24, 22),
        BackgroundTransparency = 0.16,
        BorderSizePixel = 0,
        ZIndex = 43,
    }, body)
    corner(header, 13)
    stroke(header, line, 0.82, 1)
    gradient(header, 0, Color3.fromRGB(39, 36, 30), Color3.fromRGB(24, 23, 21), Color3.fromRGB(16, 16, 17))

    local avatarImage = create("ImageLabel", {
        Name = "PlayerAvatar",
        Position = UDim2.fromOffset(16, 17),
        Size = UDim2.fromOffset(76, 76),
        BackgroundColor3 = Color3.fromRGB(43, 41, 36),
        BorderSizePixel = 0,
        Image = "",
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 45,
    }, header)
    corner(avatarImage, 38)
    stroke(avatarImage, gold, 0.24, 1)

    label(header, "ProfileEyebrow", "INTERASTRAL NETWORK", 8, gold, fonts.Heading,
        UDim2.fromOffset(108, 15), UDim2.new(1, -122, 0, 14), 45)
    local playerName = label(header, "PlayerName", player.DisplayName, 17, ivory, fonts.Display,
        UDim2.fromOffset(108, 31), UDim2.new(1, -122, 0, 26), 45)
    local playerLevel = label(header, "PlayerLevel", "TRAILBLAZER  ·  LEVEL --", 8, muted, fonts.Heading,
        UDim2.fromOffset(109, 61), UDim2.new(1, -122, 0, 15), 45)

    local progressBack = create("Frame", {
        Name = "ProfileProgressBack",
        Position = UDim2.fromOffset(109, 87),
        Size = UDim2.new(1, -128, 0, 4),
        BackgroundColor3 = Color3.fromRGB(62, 58, 50),
        BackgroundTransparency = 0.20,
        BorderSizePixel = 0,
        ZIndex = 45,
    }, header)
    corner(progressBack, 3)
    local progressFill = create("Frame", {
        Name = "ProfileProgressFill",
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = gold,
        BorderSizePixel = 0,
        ZIndex = 46,
    }, progressBack)
    corner(progressFill, 3)

    local uidLabel = label(header, "ProfileFootnote", "UID  " .. tostring(player.UserId), 7, muted, fonts.Body,
        UDim2.fromOffset(109, 96), UDim2.new(1, -122, 0, 16), 45)

    local function setProfileValue(valueObject)
        if not valueObject then return end
        local value = tonumber(valueObject.Value)
        if not value then return end
        local key = string.lower(valueObject.Name)
        if key == "level" or key == "playerlevel" then
            playerLevel.Text = "TRAILBLAZER  ·  LEVEL " .. tostring(math.floor(value))

        end
    end

    local function connectProfileData()
        for _, connection in ipairs(self.ProfileConnections) do connection:Disconnect() end
        table.clear(self.ProfileConnections)
        playerName.Text = player.DisplayName
        local leaderstats = player:FindFirstChild("leaderstats")
        if leaderstats then
            for _, child in ipairs(leaderstats:GetChildren()) do
                setProfileValue(child)
                table.insert(self.ProfileConnections, child.Changed:Connect(function()
                    setProfileValue(child)
                end))
            end
            table.insert(self.ProfileConnections, leaderstats.ChildAdded:Connect(function(child)
                setProfileValue(child)
                table.insert(self.ProfileConnections, child.Changed:Connect(function()
                    setProfileValue(child)
                end))
            end))
        end
    end
    connectProfileData()
    table.insert(self.ProfileConnections, player.ChildAdded:Connect(function(child)
        if child.Name == "leaderstats" then connectProfileData() end
    end))

    task.spawn(function()
        local ok, image = pcall(function()
            return Players:GetUserThumbnailAsync(
                player.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size150x150
            )
        end)
        if ok and avatarImage.Parent then
            avatarImage.Image = image
        end
    end)

    local menuHeading = create("Frame", {
        Name = "MenuHeading",
        LayoutOrder = 2,
        Size = UDim2.new(1, 0, 0, 66),
        BackgroundTransparency = 1,
        ZIndex = 44,
    }, body)
    label(menuHeading, "MenuTitle", "PHONE", 8, muted, fonts.Heading,
        UDim2.fromOffset(2, 8), UDim2.new(1, 0, 0, 14), 45)
    label(menuHeading, "MenuSubtitle", "Quick access to your journey", 16, ivory, fonts.Display,
        UDim2.fromOffset(2, 24), UDim2.new(1, 0, 0, 25), 45)
    create("Frame", {
        Name = "SectionLine",
        Position = UDim2.new(0, 2, 1, -1),
        Size = UDim2.new(1, -4, 0, 1),
        BackgroundColor3 = line,
        BackgroundTransparency = 0.84,
        BorderSizePixel = 0,
        ZIndex = 44,
    }, menuHeading)

    local appsHeading = create("Frame", {
        Name = "AppsHeading",
        LayoutOrder = 3,
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        ZIndex = 44,
    }, body)
    label(appsHeading, "AppsLabel", "APPLICATIONS", 8, gold, fonts.Heading,
        UDim2.fromOffset(2, 0), UDim2.new(0.7, 0, 1, 0), 45)
    local appCount = label(appsHeading, "AppCount", "16 INSTALLED", 7, muted, fonts.Heading,
        UDim2.new(1, -94, 0, 0), UDim2.fromOffset(90, 34), 45)
    appCount.TextXAlignment = Enum.TextXAlignment.Right

    local apps = {
        {Key="Characters", Name="Characters", Mark="CH"},
        {Key="Team", Name="Team", Mark="TM"},
        {Key="Party", Name="Party", Mark="PT"},
        {Key="Summon", Name="Summon", Mark="SU"},
        {Key="Shop", Name="Shop", Mark="SH"},
        {Key="Missions", Name="Missions", Mark="MI"},
        {Key="BattlePass", Name="Battle Pass", Mark="BP"},
        {Key="GameModes", Name="Game Modes", Mark="GM"},
        {Key="Enchantment", Name="Enchantment", Mark="EN"},
        {Key="Guild", Name="Guild", Mark="GU"},
        {Key="Index", Name="Index", Mark="IN"},
        {Key="Raids", Name="Raids", Mark="RA"},
        {Key="Events", Name="Events", Mark="EV"},
        {Key="Profile", Name="Profile", Mark="PR"},
        {Key="Settings", Name="Settings", Mark="ST"},
        {Key="Codes", Name="Codes", Mark="CD"},
    }

    local gridHolder = create("Frame", {
        Name = "AppGridHolder",
        LayoutOrder = 4,
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundTransparency = 1,
        ZIndex = 44,
    }, body)
    local grid = create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(7, 8),
        CellSize = UDim2.new(1/3, -6, 0, 82),
        FillDirectionMaxCells = 3,
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
    }, gridHolder)

    local codesPanel
    local codeInput
    local status

    local function createTile(app, order)
        local tile = create("TextButton", {
            Name = app.Key .. "App",
            LayoutOrder = order,
            BackgroundColor3 = Color3.fromRGB(29, 28, 26),
            BackgroundTransparency = 0.25,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 45,
        }, gridHolder)
        corner(tile, 10)
        stroke(tile, line, 0.90, 1)

        local iconPlate = create("Frame", {
            Name = "IconPlate",
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 7),
            Size = UDim2.fromOffset(42, 42),
            BackgroundColor3 = Color3.fromRGB(50, 47, 41),
            BackgroundTransparency = 0.08,
            BorderSizePixel = 0,
            ZIndex = 46,
        }, tile)
        corner(iconPlate, 12)
        stroke(iconPlate, paleBlue, 0.86, 1)
        gradient(iconPlate, 135,
            Color3.fromRGB(67, 61, 49),
            Color3.fromRGB(39, 37, 33),
            Color3.fromRGB(22, 21, 19))

        local iconText = label(iconPlate, "IconLetters", app.Mark, 13, ivory, fonts.Heading,
            UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 47)
        iconText.TextXAlignment = Enum.TextXAlignment.Center

        local accent = create("Frame", {
            Name = "GoldAccent",
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 51),
            Size = UDim2.fromOffset(18, 2),
            BackgroundColor3 = gold,
            BackgroundTransparency = 0.18,
            BorderSizePixel = 0,
            ZIndex = 47,
        }, tile)
        corner(accent, 2)

        local appName = label(tile, "AppName", app.Name, 9, ivory, fonts.Heading,
            UDim2.new(0, 3, 0, 56), UDim2.new(1, -6, 0, 18), 48)
        appName.TextXAlignment = Enum.TextXAlignment.Center
        appName.TextTruncate = Enum.TextTruncate.AtEnd

        tile.MouseEnter:Connect(function()
            tile.BackgroundTransparency = 0.08
            iconPlate.BackgroundColor3 = Color3.fromRGB(68, 62, 50)
        end)
        tile.MouseLeave:Connect(function()
            tile.BackgroundTransparency = 0.25
            iconPlate.BackgroundColor3 = Color3.fromRGB(50, 47, 41)
        end)
        tile.Activated:Connect(function()
            if app.Key == "Codes" then
                codesPanel.Visible = true
                status.Text = "Secure code redemption is not connected yet."
                codeInput:CaptureFocus()
            else
                self.Context.Navigate(app.Key)
            end
        end)
    end

    for index, app in ipairs(apps) do
        createTile(app, index)
    end

    local function railButton(name, textValue, callback)
        local button = create("TextButton", {
            Name = name,
            Size = UDim2.fromOffset(38, 38),
            BackgroundColor3 = Color3.fromRGB(38, 36, 32),
            BackgroundTransparency = 0.28,
            BorderSizePixel = 0,
            Text = textValue,
            TextColor3 = ivory,
            TextSize = 14,
            Font = fonts.Heading,
            AutoButtonColor = true,
            ZIndex = 48,
        }, rail)
        corner(button, 12)
        stroke(button, line, 0.86, 1)
        button.Activated:Connect(callback)
        return button
    end

    -- Explicit button positions keep decorative rail children out of layout flow.

    local closeButton = railButton("CloseMenu", "X", function()
        self:Close()
        if self.Context.OnPhoneDismiss then
            self.Context.OnPhoneDismiss()
        end
    end)
    closeButton.LayoutOrder = 1
    local profileButton = railButton("ProfileShortcut", "P", function()
        self.Context.Navigate("Profile")
    end)
    profileButton.LayoutOrder = 2
    local settingsButton = railButton("SettingsShortcut", "S", function()
        self.Context.Navigate("Settings")
    end)
    settingsButton.LayoutOrder = 3
    local codesButton = railButton("CodesShortcut", "C", function()
        codesPanel.Visible = true
        status.Text = "Secure code redemption is not connected yet."
    end)
    codesButton.LayoutOrder = 4

    local railCaption = label(rail, "RailCaption", "GL", 8, gold, fonts.Heading,
        UDim2.new(0, 0, 1, -34), UDim2.new(1, 0, 0, 16), 48)
    railCaption.TextXAlignment = Enum.TextXAlignment.Center

    codesPanel = create("Frame", {
        Name = "CodesPanel",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.53, 0),
        Size = UDim2.new(1, -80, 0, 218),
        BackgroundColor3 = Color3.fromRGB(14, 13, 12),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 60,
    }, panel)
    corner(codesPanel, 14)
    stroke(codesPanel, gold, 0.35, 1)
    gradient(codesPanel, 135, Color3.fromRGB(41, 37, 29), Color3.fromRGB(22, 21, 19), Color3.fromRGB(12, 12, 12))

    label(codesPanel, "CodesTitle", "REDEEM CODE", 14, ivory, fonts.Heading,
        UDim2.fromOffset(16, 14), UDim2.new(1, -56, 0, 24), 61)

    local closeCodes = create("TextButton", {
        Name = "CloseCodes",
        Position = UDim2.new(1, -38, 0, 11),
        Size = UDim2.fromOffset(25, 25),
        BackgroundColor3 = Color3.fromRGB(45, 41, 34),
        BorderSizePixel = 0,
        Text = "X",
        TextColor3 = ivory,
        TextSize = 13,
        Font = fonts.Heading,
        ZIndex = 62,
    }, codesPanel)
    corner(closeCodes, 13)

    codeInput = create("TextBox", {
        Name = "CodeInput",
        Position = UDim2.fromOffset(16, 53),
        Size = UDim2.new(1, -32, 0, 40),
        BackgroundColor3 = Color3.fromRGB(35, 32, 27),
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        PlaceholderText = "Enter your code",
        PlaceholderColor3 = muted,
        Text = "",
        TextColor3 = ivory,
        TextSize = 12,
        Font = fonts.Medium,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 61,
    }, codesPanel)
    corner(codeInput, 8)

    local redeem = create("TextButton", {
        Name = "RedeemButton",
        Position = UDim2.fromOffset(16, 104),
        Size = UDim2.new(1, -32, 0, 35),
        BackgroundColor3 = gold,
        BorderSizePixel = 0,
        Text = "REDEEM",
        TextColor3 = Color3.fromRGB(20, 25, 33),
        TextSize = 10,
        Font = fonts.Heading,
        ZIndex = 61,
    }, codesPanel)
    corner(redeem, 8)

    status = label(codesPanel, "CodeStatus",
        "Secure code redemption is not connected yet.", 9, muted, fonts.Body,
        UDim2.fromOffset(17, 148), UDim2.new(1, -34, 0, 52), 61)
    status.TextWrapped = true
    status.TextYAlignment = Enum.TextYAlignment.Top

    closeCodes.Activated:Connect(function()
        codesPanel.Visible = false
    end)
    redeem.Activated:Connect(function()
        local code = codeInput.Text
        if type(code) ~= "string" or string.gsub(code, "%s", "") == "" then
            status.Text = "Enter a code first."
            return
        end

        local shared = ReplicatedStorage:FindFirstChild("GachaLegendsUI")
        local remotes = shared and shared:FindFirstChild("Remotes")
        local redeemRemote = remotes and remotes:FindFirstChild("RedeemCode")
        if not redeemRemote or not redeemRemote:IsA("RemoteFunction") then
            status.Text = "Code service is unavailable. Please try again later."
            return
        end

        redeem.Active = false
        redeem.Text = "CHECKING..."
        status.Text = "VALIDATING CODE WITH THE SERVER"

        local ok, response = pcall(function()
            return redeemRemote:InvokeServer(code)
        end)

        redeem.Active = true
        redeem.Text = "REDEEM"

        if not ok or type(response) ~= "table" then
            status.Text = "The request failed. Please try again."
            return
        end

        if response.Success == true then
            local rewardLines = {}
            for key, amount in pairs(response.Rewards or {}) do
                if key == "Tickets" and type(amount) == "table" then
                    for ticketKey, ticketAmount in pairs(amount) do
                        table.insert(rewardLines, tostring(ticketAmount) .. " " .. ticketKey .. " Tickets")
                    end
                else
                    table.insert(rewardLines, tostring(amount) .. " " .. tostring(key))
                end
            end
            status.Text = "CODE REDEEMED  /  " .. table.concat(rewardLines, "  •  ")
            codeInput.Text = ""
        else
            status.Text = "CODE NOT REDEEMED  /  " .. tostring(response.Error or "UnknownError")
        end
    end)

    local function updateResponsiveLayout()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local viewport = camera.ViewportSize
        local width, height = viewport.X, viewport.Y

        local panelWidth
        if width < 600 then
            panelWidth = width
        elseif width < 900 then
            panelWidth = clamp(width * 0.70, 330, 570)
        else
            panelWidth = clamp(width * 0.42, 390, 620)
        end
        if height < 430 and width >= 600 then
            panelWidth = clamp(width * 0.70, 330, 540)
        end

        -- Reduce the phone panel width by one sixth while preserving responsive sizing.
        panelWidth = panelWidth * (5 / 6)
        panel.Size = UDim2.new(0, panelWidth, 1, 0)
        local compact = height < 500
        local mobilePortrait = width < 600
        local railWidth = mobilePortrait and 50 or 58
        rail.Size = UDim2.new(0, railWidth, 1, 0)
        body.Size = UDim2.new(1, -railWidth, 1, 0)

        local horizontalPadding = mobilePortrait and 12 or 22
        local rightPadding = mobilePortrait and 12 or 18
        local topPadding = compact and 10 or 18
        body.UIPadding.PaddingLeft = UDim.new(0, horizontalPadding)
        body.UIPadding.PaddingRight = UDim.new(0, rightPadding)
        body.UIPadding.PaddingTop = UDim.new(0, topPadding)

        header.Size = UDim2.new(1, 0, 0, compact and 100 or 132)
        avatarImage.Position = UDim2.fromOffset(14, compact and 12 or 17)
        avatarImage.Size = UDim2.fromOffset(compact and 62 or 76, compact and 62 or 76)
        local textX = compact and 88 or 108
        local textWidth = UDim2.new(1, -(textX + 14), 0, 14)
        header.ProfileEyebrow.Position = UDim2.fromOffset(textX, compact and 10 or 15)
        header.ProfileEyebrow.Size = textWidth
        playerName.Position = UDim2.fromOffset(textX, compact and 25 or 31)
        playerName.Size = UDim2.new(1, -(textX + 14), 0, 24)
        playerName.TextSize = mobilePortrait and 14 or 17
        playerLevel.Position = UDim2.fromOffset(textX, compact and 50 or 61)
        playerLevel.Size = UDim2.new(1, -(textX + 14), 0, 14)
        progressBack.Position = UDim2.fromOffset(textX, compact and 72 or 87)
        progressBack.Size = UDim2.new(1, -(textX + 28), 0, 4)
        uidLabel.Position = UDim2.fromOffset(textX, compact and 79 or 96)
        uidLabel.Size = UDim2.new(1, -(textX + 14), 0, 14)

        menuHeading.Size = UDim2.new(1, 0, 0, compact and 58 or 66)
        menuHeading.MenuTitle.Position = UDim2.fromOffset(2, compact and 4 or 8)
        menuHeading.MenuSubtitle.Position = UDim2.fromOffset(2, compact and 19 or 24)
        menuHeading.MenuSubtitle.TextSize = mobilePortrait and 14 or 16
        appsHeading.Size = UDim2.new(1, 0, 0, 30)

        local contentWidth = math.max(180, panelWidth - railWidth - horizontalPadding - rightPadding)
        local columns = contentWidth < 390 and 2 or 3
        local tileHeight = compact and 68 or (mobilePortrait and 76 or 82)
        local gapX = mobilePortrait and 6 or 7
        local gapY = compact and 6 or 8
        local cellWidth = (contentWidth - (columns - 1) * gapX) / columns
        grid.FillDirectionMaxCells = columns
        grid.CellPadding = UDim2.fromOffset(gapX, gapY)
        grid.CellSize = UDim2.fromOffset(cellWidth, tileHeight)
        gridHolder.Size = UDim2.new(1, 0, 0, math.ceil(#apps / columns) * (tileHeight + gapY))

        for _, tile in ipairs(gridHolder:GetChildren()) do
            if tile:IsA("TextButton") then
                local iconPlate = tile:FindFirstChild("IconPlate")
                local appName = tile:FindFirstChild("AppName")
                local accent = tile:FindFirstChild("GoldAccent")
                if iconPlate then
                    local iconSize = compact and 34 or (mobilePortrait and 38 or 42)
                    iconPlate.Size = UDim2.fromOffset(iconSize, iconSize)
                    iconPlate.Position = UDim2.new(0.5, 0, 0, compact and 5 or 7)
                end
                if accent then
                    accent.Position = UDim2.new(0.5, 0, 0, compact and 41 or 51)
                end
                if appName then
                    appName.Position = UDim2.new(0, 3, 0, compact and 46 or 56)
                    appName.Size = UDim2.new(1, -6, 0, 16)
                    appName.TextSize = mobilePortrait and 8 or 9
                end
            end
        end

        local railButtons = {closeButton, profileButton, settingsButton, codesButton}
        local railButtonSize = compact and 34 or 38
        local railTop = compact and 7 or 12
        local railStep = compact and 42 or 50
        for index, button in ipairs(railButtons) do
            button.Size = UDim2.fromOffset(railButtonSize, railButtonSize)
            button.Position = UDim2.new(
                0.5, -(railButtonSize / 2),
                0, railTop + ((index - 1) * railStep)
            )
        end
        railCaption.Visible = not compact
        codesPanel.Size = UDim2.new(1, -(railWidth + 22), 0, compact and 204 or 218)
        codesPanel.Position = UDim2.new(0.5, -(railWidth / 2), 0.53, 0)
    end

    updateResponsiveLayout()
    local camera = workspace.CurrentCamera
    if camera then
        self.ViewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveLayout)
    end
    self.CameraConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        if self.ViewportConnection then self.ViewportConnection:Disconnect() end
        local newCamera = workspace.CurrentCamera
        if newCamera then
            self.ViewportConnection = newCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveLayout)
            updateResponsiveLayout()
        end
    end)
end

function HomeScreen:Open()
    self:Build()
    self.Root.Visible = true
    if self.PhoneBackgroundBlur then
        self.PhoneBackgroundBlur.Enabled = true
        self.PhoneBackgroundBlur.Size = 12
    end
    if self.RenderConnection then self.RenderConnection:Disconnect() end
    local function refreshShade()
        if not self.Root or not self.Root.Visible then return end
        local camera = workspace.CurrentCamera
        local character = player.Character
        local viewport = self.AvatarViewport
        local renderCamera = self.AvatarCamera
        if not camera or not viewport or not renderCamera then
            if viewport then viewport.Visible = false end
            return
        end

        -- Match the live camera exactly so the duplicate occupies the same
        -- screen-space position and scale as the original avatar.
        renderCamera.CFrame = camera.CFrame
        renderCamera.FieldOfView = camera.FieldOfView
        renderCamera.Focus = camera.Focus
        renderCamera.CameraType = Enum.CameraType.Scriptable

        if not character or not self.AvatarClone or #self.AvatarPartPairs == 0 then
            viewport.Visible = false
            return
        end

        viewport.Visible = true
        for _, pair in ipairs(self.AvatarPartPairs) do
            if pair.Source.Parent and pair.Copy.Parent then
                pair.Copy.CFrame = pair.Source.CFrame
                pair.Copy.Transparency = pair.Source.Transparency
                pair.Copy.LocalTransparencyModifier = 0
            end
        end
        -- Copy skinned-mesh bone poses too (important for layered avatar parts).
        for _, pair in ipairs(self.AvatarBonePairs) do
            if pair.Source.Parent and pair.Copy.Parent then
                pair.Copy.Transform = pair.Source.Transform
            end
        end
    end
    self.RenderConnection = RunService.RenderStepped:Connect(refreshShade)
end

function HomeScreen:Close()
    if self.RenderConnection then
        self.RenderConnection:Disconnect()
        self.RenderConnection = nil
    end
    if self.PhoneBackgroundBlur then
        self.PhoneBackgroundBlur.Enabled = false
    end
    if self.Root then
        self.Root.Visible = false
        local panel = self.Root:FindFirstChild("PhonePanel")
        local codes = panel and panel:FindFirstChild("CodesPanel", true)
        if codes then codes.Visible = false end
    end
end

return HomeScreen
