-- GACHA LEGENDS - STUDIO GRAYBOX BUILDER
-- Optional Studio-only bootstrap for the first playable Tower Defense prototype.
-- Set MatchConfig.GenerateGrayboxInStudio = true, run a Studio server session once,
-- then set it back to false. This creates editable placeholder geometry only.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

if not RunService:IsStudio() then
    return
end

local shared = ReplicatedStorage:WaitForChild("GachaLegendsGame")
local config = require(shared:WaitForChild("Config"):WaitForChild("MatchConfig"))
if config.GenerateGrayboxInStudio ~= true then
    return
end

local function getOrCreate(parent, name, className)
    local existing = parent:FindFirstChild(name)
    if existing then
        assert(existing:IsA(className), name .. " exists with the wrong class")
        return existing
    end
    local object = Instance.new(className)
    object.Name = name
    object.Parent = parent
    return object
end

local function makePart(parent, name, size, cframe, color, material, transparency)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cframe
    part.Anchored = true
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.Transparency = transparency or 0
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function makeBlockCharacter(parent, name, palette, scale, isUnit)
    local old = parent:FindFirstChild(name)
    if old then old:Destroy() end

    local model = Instance.new("Model")
    model.Name = name

    local root = makePart(model, "HumanoidRootPart", Vector3.new(2.2, 2.8, 1.5) * scale,
        CFrame.new(0, 2.1 * scale, 0), palette.Body, Enum.Material.SmoothPlastic)
    root.Name = "HumanoidRootPart"
    root.CanCollide = false
    model.PrimaryPart = root

    makePart(model, "Head", Vector3.new(1.55, 1.55, 1.45) * scale,
        CFrame.new(0, 4.25 * scale, 0), palette.Head or palette.Body, Enum.Material.SmoothPlastic)
    makePart(model, "LeftArm", Vector3.new(0.65, 2.2, 0.75) * scale,
        CFrame.new(-1.45 * scale, 2.2 * scale, 0), palette.Accent, Enum.Material.SmoothPlastic)
    makePart(model, "RightArm", Vector3.new(0.65, 2.2, 0.75) * scale,
        CFrame.new(1.45 * scale, 2.2 * scale, 0), palette.Accent, Enum.Material.SmoothPlastic)
    makePart(model, "LeftLeg", Vector3.new(0.75, 1.3, 0.85) * scale,
        CFrame.new(-0.55 * scale, 0.65 * scale, 0), palette.Limb or palette.Body, Enum.Material.SmoothPlastic)
    makePart(model, "RightLeg", Vector3.new(0.75, 1.3, 0.85) * scale,
        CFrame.new(0.55 * scale, 0.65 * scale, 0), palette.Limb or palette.Body, Enum.Material.SmoothPlastic)

    if isUnit then
        local weapon = makePart(model, "WeaponPlaceholder", Vector3.new(0.35, 2.8, 0.35) * scale,
            CFrame.new(1.85 * scale, 2.8 * scale, -0.1 * scale), palette.Weapon or palette.Accent, Enum.Material.Neon)
        weapon.CanCollide = false
    end

    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("BasePart") then
            descendant.Anchored = true
            descendant.CanCollide = false
            descendant.CanTouch = false
        end
    end

    model.Parent = parent
    return model
end

local world = getOrCreate(workspace, config.WorldFolder, "Folder")
local maps = getOrCreate(world, "Maps", "Folder")
local map = getOrCreate(maps, "Normal", "Folder")

if not map:FindFirstChild("GrayboxGenerated") then
    makePart(map, "ArenaFloor", Vector3.new(220, 2, 140), CFrame.new(0, -1, 0),
        Color3.fromRGB(38, 39, 43), Enum.Material.Slate)

    makePart(map, "BuildArea", Vector3.new(190, 1, 112), CFrame.new(0, 0.55, 0),
        Color3.fromRGB(71, 79, 83), Enum.Material.ForceField, 0.88).CanCollide = false

    local pathFolder = getOrCreate(map, "EnemyPath", "Folder")
    local points = {
        Vector3.new(-95, 2, 0),
        Vector3.new(-62, 2, 0),
        Vector3.new(-25, 2, 25),
        Vector3.new(15, 2, 25),
        Vector3.new(48, 2, 0),
        Vector3.new(85, 2, 0),
    }

    local spawn = makePart(map, "EnemySpawn", Vector3.new(5, 1, 5), CFrame.new(points[1]),
        Color3.fromRGB(220, 95, 85), Enum.Material.Neon, 1)
    spawn.CanCollide = false
    for index, position in ipairs(points) do
        local waypoint = makePart(pathFolder, tostring(index), Vector3.new(2, 1, 2), CFrame.new(position),
            Color3.fromRGB(220, 180, 90), Enum.Material.Neon, 1)
        waypoint.CanCollide = false
    end

    makePart(map, "RoadVisual", Vector3.new(190, 0.18, 12), CFrame.new(0, 0.08, 0),
        Color3.fromRGB(67, 62, 54), Enum.Material.Slate)
    makePart(map, "BaseCore", Vector3.new(12, 8, 12), CFrame.new(92, 4, 0),
        Color3.fromRGB(218, 178, 95), Enum.Material.Metal)

    local marker = Instance.new("BoolValue")
    marker.Name = "GrayboxGenerated"
    marker.Value = true
    marker.Parent = map
end

local start = world:FindFirstChild(config.MatchStartPart)
if not start then
    start = makePart(world, config.MatchStartPart, Vector3.new(12, 1, 12),
        CFrame.new(0, 0.5, -88), Color3.fromRGB(218, 178, 95), Enum.Material.Metal)
end

local assetRoot = getOrCreate(ServerStorage, config.ServerStorageAssetsFolder, "Folder")
local enemies = getOrCreate(assetRoot, "Enemies", "Folder")
local units = getOrCreate(assetRoot, "Units", "Folder")

makeBlockCharacter(units, "KafkaTower_Graybox", {
    Body = Color3.fromRGB(105, 43, 67),
    Head = Color3.fromRGB(219, 183, 170),
    Accent = Color3.fromRGB(54, 35, 49),
    Limb = Color3.fromRGB(65, 39, 55),
    Weapon = Color3.fromRGB(226, 184, 112),
}, 1.15, true)

makeBlockCharacter(units, "March7thTower_Graybox", {
    Body = Color3.fromRGB(111, 165, 190),
    Head = Color3.fromRGB(232, 203, 188),
    Accent = Color3.fromRGB(230, 157, 185),
    Limb = Color3.fromRGB(74, 118, 151),
    Weapon = Color3.fromRGB(190, 224, 236),
}, 1.05, true)

makeBlockCharacter(enemies, "Riftling_Graybox", {
    Body = Color3.fromRGB(76, 128, 94),
    Head = Color3.fromRGB(105, 164, 111),
    Accent = Color3.fromRGB(42, 65, 52),
}, 0.8, false)

makeBlockCharacter(enemies, "RiftStalker_Graybox", {
    Body = Color3.fromRGB(75, 90, 139),
    Head = Color3.fromRGB(105, 125, 185),
    Accent = Color3.fromRGB(44, 49, 83),
}, 1.1, false)

makeBlockCharacter(enemies, "RiftWarden_Graybox", {
    Body = Color3.fromRGB(111, 71, 139),
    Head = Color3.fromRGB(163, 103, 190),
    Accent = Color3.fromRGB(59, 39, 84),
}, 1.45, false)

makeBlockCharacter(enemies, "HordeBrute_Graybox", {
    Body = Color3.fromRGB(139, 76, 65),
    Head = Color3.fromRGB(191, 108, 86),
    Accent = Color3.fromRGB(83, 44, 43),
}, 2.0, false)

makeBlockCharacter(enemies, "AbyssOverlord_Graybox", {
    Body = Color3.fromRGB(49, 48, 67),
    Head = Color3.fromRGB(107, 91, 148),
    Accent = Color3.fromRGB(26, 25, 42),
}, 2.7, false)

print("[GachaLegendsGame] Studio graybox map and placeholder models generated.")
print("[GachaLegendsGame] These are blockout assets only. Replace them with final art before release.")
