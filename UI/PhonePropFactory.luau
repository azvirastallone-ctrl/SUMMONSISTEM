--========================================================
-- GACHA LEGENDS - PROVISIONAL PHONE PROP
-- Install as:
-- ReplicatedStorage > GachaLegendsUI > PhonePropFactory (ModuleScript)
--
-- Builds a lightweight, custom Gacha Legends smartphone from Parts.
-- Designed for the classic R6 Right Arm. No external asset IDs required.
--========================================================

local PhonePropFactory = {}

local COLORS = {
    Frame = Color3.fromRGB(18, 25, 37),
    Edge = Color3.fromRGB(48, 65, 83),
    Screen = Color3.fromRGB(7, 15, 27),
    Gold = Color3.fromRGB(218, 184, 125),
    Blue = Color3.fromRGB(104, 166, 205),
    Lens = Color3.fromRGB(10, 20, 34),
    White = Color3.fromRGB(235, 239, 241),
}

-- The offset is intentionally centralized so it can be tuned after
-- testing the R6 hand pose in Animation Editor.
local DEFAULT_GRIP_OFFSET =
    CFrame.new(0, -0.66, -0.43)
    * CFrame.Angles(0, 0, 0)

local function createPart(model, name, size, localCFrame, color, material, shape)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = model.PrimaryPart.CFrame * localCFrame
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.Shape = shape or Enum.PartType.Block
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Anchored = false
    part.Massless = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = true
    part.Parent = model

    local weld = Instance.new("WeldConstraint")
    weld.Name = "PhonePartWeld"
    weld.Part0 = model.PrimaryPart
    weld.Part1 = part
    weld.Parent = part

    return part
end

local function addScreenArtwork(screen)
    local surface = Instance.new("SurfaceGui")
    surface.Name = "GachaLegendsScreen"
    surface.Face = Enum.NormalId.Front
    surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    surface.PixelsPerStud = 220
    surface.LightInfluence = 0
    surface.Parent = screen

    local background = Instance.new("Frame")
    background.Name = "ScreenBackground"
    background.Size = UDim2.fromScale(1, 1)
    background.BackgroundColor3 = COLORS.Screen
    background.BorderSizePixel = 0
    background.Parent = surface

    local topLine = Instance.new("Frame")
    topLine.Name = "TopGoldLine"
    topLine.Position = UDim2.new(0.16, 0, 0.18, 0)
    topLine.Size = UDim2.new(0.68, 0, 0, 2)
    topLine.BackgroundColor3 = COLORS.Gold
    topLine.BorderSizePixel = 0
    topLine.Parent = background

    local emblem = Instance.new("TextLabel")
    emblem.Name = "Emblem"
    emblem.Position = UDim2.new(0, 0, 0.30, 0)
    emblem.Size = UDim2.new(1, 0, 0, 48)
    emblem.BackgroundTransparency = 1
    emblem.Text = "✦"
    emblem.TextColor3 = COLORS.Gold
    emblem.TextScaled = true
    emblem.Font = Enum.Font.GothamBold
    emblem.Parent = background

    local title = Instance.new("TextLabel")
    title.Name = "Brand"
    title.Position = UDim2.new(0.05, 0, 0.55, 0)
    title.Size = UDim2.new(0.90, 0, 0, 25)
    title.BackgroundTransparency = 1
    title.Text = "GACHA LEGENDS"
    title.TextColor3 = COLORS.White
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = background

    local subtitle = Instance.new("TextLabel")
    subtitle.Name = "Subtitle"
    subtitle.Position = UDim2.new(0.08, 0, 0.68, 0)
    subtitle.Size = UDim2.new(0.84, 0, 0, 17)
    subtitle.BackgroundTransparency = 1
    subtitle.Text = "THE ODYSSEY BEGINS"
    subtitle.TextColor3 = COLORS.Blue
    subtitle.TextScaled = true
    subtitle.Font = Enum.Font.Gotham
    subtitle.Parent = background

    local bottomLine = Instance.new("Frame")
    bottomLine.Name = "BottomGoldLine"
    bottomLine.Position = UDim2.new(0.30, 0, 0.84, 0)
    bottomLine.Size = UDim2.new(0.40, 0, 0, 2)
    bottomLine.BackgroundColor3 = COLORS.Gold
    bottomLine.BorderSizePixel = 0
    bottomLine.Parent = background
end

function PhonePropFactory.Create(character, gripOffset)
    assert(typeof(character) == "Instance" and character:IsA("Model"),
        "PhonePropFactory.Create expects a character Model")

    local rightArm = character:FindFirstChild("Right Arm")
    assert(rightArm and rightArm:IsA("BasePart"),
        "Gacha Legends provisional phone requires an R6 character with Right Arm")

    local previous = character:FindFirstChild("GachaLegendsPhoneProp")
    if previous then
        previous:Destroy()
    end

    local model = Instance.new("Model")
    model.Name = "GachaLegendsPhoneProp"

    local root = Instance.new("Part")
    root.Name = "GripRoot"
    root.Size = Vector3.new(0.05, 0.05, 0.05)
    root.Transparency = 1
    root.Anchored = false
    root.Massless = true
    root.CanCollide = false
    root.CanTouch = false
    root.CanQuery = false
    root.CastShadow = false
    root.CFrame = rightArm.CFrame * (gripOffset or DEFAULT_GRIP_OFFSET)
    root.Parent = model
    model.PrimaryPart = root

    -- Main chassis and raised metallic frame.
    createPart(model, "PhoneBody", Vector3.new(0.38, 0.66, 0.055),
        CFrame.new(), COLORS.Frame, Enum.Material.Metal)

    createPart(model, "FrontBezel", Vector3.new(0.352, 0.625, 0.012),
        CFrame.new(0, 0, -0.034), COLORS.Edge, Enum.Material.SmoothPlastic)

    local screen = createPart(model, "Display", Vector3.new(0.326, 0.574, 0.008),
        CFrame.new(0, 0, -0.044), COLORS.Screen, Enum.Material.SmoothPlastic)
    addScreenArtwork(screen)

    -- Small earpiece and front camera details.
    createPart(model, "Earpiece", Vector3.new(0.075, 0.008, 0.004),
        CFrame.new(0, 0.294, -0.050), COLORS.Gold, Enum.Material.Metal)

    createPart(model, "FrontCamera", Vector3.new(0.018, 0.018, 0.006),
        CFrame.new(0.075, 0.294, -0.051) * CFrame.Angles(math.rad(90), 0, 0), COLORS.Lens, Enum.Material.Glass,
        Enum.PartType.Cylinder)

    -- Back camera island, visible when the prop is turned during the draw.
    createPart(model, "CameraIsland", Vector3.new(0.112, 0.142, 0.018),
        CFrame.new(0.115, 0.238, 0.036), COLORS.Edge, Enum.Material.Metal)

    for index, position in ipairs({
        Vector3.new(0.088, 0.270, 0.049),
        Vector3.new(0.140, 0.270, 0.049),
        Vector3.new(0.088, 0.211, 0.049),
    }) do
        createPart(model, "CameraLens" .. index, Vector3.new(0.027, 0.027, 0.009),
            CFrame.new(position) * CFrame.Angles(math.rad(90), 0, 0), COLORS.Lens, Enum.Material.Glass,
            Enum.PartType.Cylinder)
    end

    createPart(model, "GoldBackAccent", Vector3.new(0.19, 0.012, 0.006),
        CFrame.new(0, -0.255, 0.032), COLORS.Gold, Enum.Material.Metal)

    -- Side buttons.
    createPart(model, "PowerButton", Vector3.new(0.012, 0.085, 0.025),
        CFrame.new(0.196, 0.105, 0), COLORS.Gold, Enum.Material.Metal)
    createPart(model, "VolumeButton", Vector3.new(0.012, 0.115, 0.025),
        CFrame.new(-0.196, 0.115, 0), COLORS.Edge, Enum.Material.Metal)

    local armWeld = Instance.new("WeldConstraint")
    armWeld.Name = "PhoneGripWeld"
    armWeld.Part0 = rightArm
    armWeld.Part1 = root
    armWeld.Parent = root

    model.Parent = character
    return model
end

function PhonePropFactory.Remove(character)
    if not character then return end
    local model = character:FindFirstChild("GachaLegendsPhoneProp")
    if model then
        model:Destroy()
    end
end

function PhonePropFactory.GetDefaultGripOffset()
    return DEFAULT_GRIP_OFFSET
end

return PhonePropFactory
