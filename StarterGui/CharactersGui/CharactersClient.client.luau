--========================================================
-- STELLAR ODYSSEY - CHARACTERS CLIENT
-- StarterGui > CharactersGui > CharactersClient
--
-- Character Archive with Overview / Weapon / Forte /
-- Resonance Chain / Echoes / Skins.
-- 3D viewport support is prepared and activates when models
-- and idle animation IDs are registered in CharacterSystemConfig.
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local gui = script.Parent
gui.Name = "CharactersGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 30
gui.Enabled = false

local folder = ReplicatedStorage:WaitForChild("StellarOdyssey")
local Assets = require(folder:WaitForChild("AssetCatalog"))
local Config = require(folder:WaitForChild("CharacterSystemConfig"))
local Controller = require(folder:WaitForChild("UIController"))

local GetCharacterData = folder:WaitForChild("GetCharacterData")
local CharacterAction = folder:WaitForChild("CharacterAction")

local COLORS = {
	Background = Color3.fromRGB(3, 8, 15),
	Panel = Color3.fromRGB(7, 16, 27),
	Panel2 = Color3.fromRGB(12, 26, 41),
	Panel3 = Color3.fromRGB(19, 39, 57),
	Line = Color3.fromRGB(92, 145, 174),
	Text = Color3.fromRGB(239, 243, 248),
	Muted = Color3.fromRGB(169, 183, 198),
	Gold = Color3.fromRGB(224, 190, 128),
	Blue = Color3.fromRGB(105, 202, 225),
	Green = Color3.fromRGB(190, 213, 201),
	Red = Color3.fromRGB(218, 180, 180),
}

local function create(className, properties, parent)
	local object = Instance.new(className)
	for key, value in pairs(properties or {}) do object[key] = value end
	object.Parent = parent
	return object
end

local function corner(parent, radius)
	create("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, parent)
end

local function stroke(parent, color, transparency)
	return create("UIStroke", {
		Color = color or COLORS.Line,
		Transparency = transparency or 0.25,
		Thickness = 1,
	}, parent)
end

local function label(parent, text, size, color, font)
	return create("TextLabel", {
		BackgroundTransparency = 1,
		Text = text or "",
		TextColor3 = color or COLORS.Text,
		TextSize = size or 14,
		Font = font or Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}, parent)
end

local function formatNumber(value)
	local number = tonumber(value) or 0
	local text = tostring(math.floor(number))
	local formatted = text
	while true do
		local result, count = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
		formatted = result
		if count == 0 then break end
	end
	return formatted
end

--========================================================
-- WUTHERING WAVES-INSPIRED CHARACTER OVERVIEW
-- Individual character presentation: attributes / artwork / section navigation.
--========================================================

local root = create("Frame", {
	Name = "Root", Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = COLORS.Background, BackgroundTransparency = 0,
}, gui)

local archiveBackground = create("ImageLabel", {
	Name = "ArchiveBackground",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(4, 9, 16),
	BackgroundTransparency = 0,
	Image = Assets.Image((Assets.Backgrounds or {}).Characters or (Assets.Backgrounds or {}).ResonatorArchive),
	ImageTransparency = 0.08,
	ScaleType = Enum.ScaleType.Crop,
	BorderSizePixel = 0,
}, root)

local backgroundGlow = create("Frame", {
	Name = "Atmosphere", Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(2, 4, 7), BackgroundTransparency = 0.28,
}, root)
local glowGradient = create("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(3, 7, 16)),
		ColorSequenceKeypoint.new(0.58, Color3.fromRGB(7, 17, 34)),
		ColorSequenceKeypoint.new(0.82, Color3.fromRGB(13, 30, 54)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 43, 65)),
	}),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(0.72, 0.12),
		NumberSequenceKeypoint.new(1, 0.18),
	}),
}, backgroundGlow)

local top = create("Frame", {
	Name = "TopBar", Size = UDim2.new(1, 0, 0, 66),
	BackgroundTransparency = 1, ZIndex = 90,
}, root)

local overviewMark = label(top, "", 1, COLORS.Text, Enum.Font.Gotham)
overviewMark.Visible = false
local title = label(top, "", 1, COLORS.Text, Enum.Font.GothamBold)
title.Visible = false

local archiveBlur = Lighting:FindFirstChild("CharacterArchiveBlur")
if not archiveBlur then
	archiveBlur = Instance.new("BlurEffect")
	archiveBlur.Name = "CharacterArchiveBlur"
	archiveBlur.Size = 0
	archiveBlur.Parent = Lighting
end

local launcherGui
local closeArchive
local openedFromNavigation = false

local close = create("TextButton", {
	Name = "Close", Size = UDim2.fromOffset(42, 42),
	Position = UDim2.new(1, -62, 0, 12),
	BackgroundColor3 = Color3.fromRGB(18, 27, 39),
	BackgroundTransparency = 0.22, Text = "×",
	TextColor3 = COLORS.Text, TextSize = 29, Font = Enum.Font.Gotham,
	BorderSizePixel = 0, Active = true, Selectable = true, AutoButtonColor = false,
	ZIndex = 100,
}, top)
corner(close, 21)
stroke(close, Color3.fromRGB(190, 208, 224), 0.78)
close.MouseEnter:Connect(function()
	TweenService:Create(close, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(46, 61, 76), BackgroundTransparency = 0.04}):Play()
end)
close.MouseLeave:Connect(function()
	TweenService:Create(close, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(18, 27, 39), BackgroundTransparency = 0.22}):Play()
end)

local body = create("Frame", {
	Name = "Body", Position = UDim2.fromOffset(28, 70),
	Size = UDim2.new(1, -56, 1, -92), BackgroundTransparency = 1,
}, root)

-- Left: level, progress and combat attributes.
local left = create("Frame", {
	Name = "ResonatorContentPanel", Position = UDim2.new(0.075, 0, 0.025, 0),
	Size = UDim2.new(0.225, 0, 0.91, 0),
	ClipsDescendants = false,
	BackgroundColor3 = Color3.fromRGB(8, 15, 24), BackgroundTransparency = 1,
}, body)

-- The source artwork has a 100:60 aspect ratio. Its height is derived
-- from its actual rendered width, never from the panel's height.
local overviewIdentityBackdrop = create("ImageLabel", {
	Name = "OverviewIdentityBackdrop",
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, 0, 0, 0),
	BackgroundTransparency = 1,
	Image = "rbxassetid://104797898370497",
	ScaleType = Enum.ScaleType.Stretch,
	BorderSizePixel = 0,
	ZIndex = 1,
}, left)
-- Height is assigned explicitly below from the rendered panel width.
-- This avoids UIAspectRatioConstraint leaving a zero-height image during startup.

local statHeader = label(left, "Combat Attributes", 12, COLORS.Text, Enum.Font.GothamBold)
statHeader.Position = UDim2.fromOffset(10, 0)
statHeader.Size = UDim2.new(1, -20, 0, 18)
statHeader.Visible = false

local levelBarBack = create("Frame", {
	Name = "LevelBarBack", Position = UDim2.fromOffset(8, 0),
	Size = UDim2.new(1, -16, 0, 7),
	BackgroundColor3 = Color3.fromRGB(48, 55, 65),
	BackgroundTransparency = 0.04,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, left)
corner(levelBarBack, 4)
stroke(levelBarBack, Color3.fromRGB(225, 196, 139), 0.72)

-- The outer capsule is the frame; a smaller recessed track sits inside,
-- and only the inner track is filled by the progression value.
local levelBarTrack = create("Frame", {
	Name = "LevelBarTrack",
	Position = UDim2.fromOffset(2, 1),
	Size = UDim2.new(1, -4, 1, -2),
	BackgroundColor3 = Color3.fromRGB(25, 31, 39),
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, levelBarBack)
corner(levelBarTrack, 3)

local levelBar = create("Frame", {
	Name = "LevelBar", Size = UDim2.new(0, 0, 1, 0),
	BackgroundColor3 = Color3.fromRGB(255, 248, 226),
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, levelBarTrack)
corner(levelBar, 3)

local levelFillGradient = create("UIGradient", {
	Rotation = 0,
	-- Preserve the original pale ivory fill color.
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 247, 222)),
		ColorSequenceKeypoint.new(0.38, Color3.fromRGB(255, 251, 238)),
		ColorSequenceKeypoint.new(0.72, Color3.fromRGB(255, 255, 250)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
	}),
}, levelBar)

-- A soft moving highlight gives the full character-progression bar a premium sheen.
local levelShimmer = create("Frame", {
	Name = "LevelBarShimmer",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(-0.35, 0, 0.5, 0),
	Size = UDim2.new(0.22, 0, 2.2, 0),
	BackgroundColor3 = Color3.fromRGB(255, 255, 239),
	BackgroundTransparency = 0.48,
	BorderSizePixel = 0,
	Rotation = 16,
	ZIndex = 2,
}, levelBar)
create("UIGradient", {
	Rotation = 0,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.12),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, levelShimmer)
local levelShimmerTween = TweenService:Create(levelShimmer, TweenInfo.new(2.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 0.4), {
	Position = UDim2.new(1.35, 0, 0.5, 0),
})
levelShimmerTween:Play()

local levelText = label(left, "Lv. 1 / 90", 17, COLORS.Text, Enum.Font.GothamMedium)
levelText.Position = UDim2.fromOffset(8, 0)
levelText.Size = UDim2.new(1, -48, 0, 28)

-- Reserved for the custom max-level badge image supplied by the project owner.
local maxLevelBadge = create("ImageLabel", {
	Name = "MaxLevelBadge",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -8, 0, 0),
	Size = UDim2.fromOffset(24, 24),
	BackgroundTransparency = 1,
	Image = "",
	ScaleType = Enum.ScaleType.Fit,
	Visible = false,
}, left)

local rarityText = create("Frame", {
	Name = "AscensionStars",
	Position = UDim2.fromOffset(8, 0),
	Size = UDim2.new(1, -16, 0, 40),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, left)
local ascensionStarImages = {}
for index = 1, 6 do
	local star = create("ImageLabel", {
		Name = "AscensionStar" .. index,
		Position = UDim2.fromOffset((index - 1) * 39, 0),
		Size = UDim2.fromOffset(38, 38),
		BackgroundTransparency = 1,
		Image = "rbxassetid://135488461111112",
		ScaleType = Enum.ScaleType.Fit,
	}, rarityText)
	ascensionStarImages[index] = star
end

-- Forte's two boost indicators are independent from Overview's six ascension stars.
-- Keeping separate ImageLabels prevents section changes from reusing or mutating the
-- character's ascension artwork.
local forteSubskillIndicators = create("Frame", {
	Name = "ForteSubskillIndicators",
	-- This row is aligned to the same ascension-star slot used by Overview/Weapons.
	Position = UDim2.fromOffset(8, 0),
	Size = UDim2.fromOffset(82, 38),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
}, left)
local forteSubskillIndicatorImages = {}
for index = 1, 2 do
	forteSubskillIndicatorImages[index] = create("ImageLabel", {
		Name = "ForteSubskillIndicator" .. index,
		-- Center each 30px marker inside the matching 38px star slot (39px pitch).
		Position = UDim2.fromOffset(4 + (index - 1) * 39, 4),
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 1,
		Image = "rbxassetid://93389591005326",
		ScaleType = Enum.ScaleType.Fit,
	}, forteSubskillIndicators)
end

local statusLine = create("Frame", {
	Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 0, 1),
	BackgroundColor3 = COLORS.Line, BackgroundTransparency = 0.42,
}, left)

local statContent = create("ScrollingFrame", {
	Name = "ResonatorSectionContent", Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 0, ScrollingEnabled = false,
	ScrollBarImageColor3 = COLORS.Gold, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, left)

create("UIPadding", {
	PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4),
	PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2),
}, statContent)
create("UIListLayout", {
	Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder,
}, statContent)

-- Center stage: the selected character's 3D model is the intended focal point.
-- The ViewportFrame activates when its rig is registered in CharacterModels.
local stage = create("Frame", {
	Name = "CharacterStage", Position = UDim2.new(0.285, 0, 0, 0),
	Size = UDim2.new(0.625, 0, 1, 0),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
}, body)

local stageBackground = create("ImageLabel", {
	Name = "CharacterStageBackground",
	Size = UDim2.fromScale(1.12, 1.08),
	Position = UDim2.new(-0.06, 0, -0.04, 0),
	BackgroundTransparency = 1,
	Image = "",
	ImageTransparency = 0.18,
	ScaleType = Enum.ScaleType.Crop,
	BorderSizePixel = 0,
	ZIndex = 1,
}, stage)

local stageArtwork = create("ImageLabel", {
	Name = "CharacterStageArtwork",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.52, 0, 0.53, 0),
	Size = UDim2.new(0.96, 0, 0.98, 0),
	BackgroundTransparency = 1,
	Image = "",
	ImageTransparency = 0,
	ScaleType = Enum.ScaleType.Fit,
	BorderSizePixel = 0,
	ZIndex = 2,
}, stage)

-- Isolated overlay for Resonance Chain nodes. Never clear the stage itself,
-- because it owns the persistent character presentation and navigation controls.
local resonanceLayer = create("Frame", {
	Name = "ResonanceNodeLayer",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 10,
}, stage)

-- Prepared 3D Resonator viewport. It stays hidden until models and idle
-- animations are registered in CharacterSystemConfig.
local characterViewport = create("ViewportFrame", {
	Name = "ResonatorViewport",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Ambient = Color3.fromRGB(185, 195, 210),
	LightColor = Color3.fromRGB(255, 244, 225),
	LightDirection = Vector3.new(-1, -1, -1),
	Visible = false,
	ZIndex = 3,
}, stage)
local viewportWorld = create("WorldModel", {
	Name = "ResonatorWorld",
}, characterViewport)
local viewportCamera = create("Camera", {
	Name = "ResonatorCamera",
	FieldOfView = 35,
}, characterViewport)
characterViewport.CurrentCamera = viewportCamera

-- Keep the center stage intentional while the real character rig library is
-- being prepared. Never replace the required 3D presentation with fake art.
local modelUnavailable = create("TextLabel", {
	Name = "ModelUnavailable",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.52),
	Size = UDim2.new(0.72, 0, 0, 54),
	BackgroundTransparency = 1,
	Text = "3D CHARACTER MODEL NOT REGISTERED",
	TextColor3 = Color3.fromRGB(190, 205, 218),
	TextSize = 11,
	Font = Enum.Font.GothamMedium,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 5,
}, stage)

local previousCharacter = create("TextButton", {
	Name = "PreviousCharacter", AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 18, 1, -18), Size = UDim2.fromOffset(42, 42),
	BackgroundColor3 = Color3.fromRGB(12, 20, 29), BackgroundTransparency = 0.16,
	Text = "‹", TextColor3 = COLORS.Text, TextSize = 30, Font = Enum.Font.Gotham,
}, stage)
corner(previousCharacter, 21)
stroke(previousCharacter, Color3.fromRGB(166, 183, 199), 0.55)

local nextCharacter = create("TextButton", {
	Name = "NextCharacter", AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -18, 1, -18), Size = UDim2.fromOffset(42, 42),
	BackgroundColor3 = Color3.fromRGB(12, 20, 29), BackgroundTransparency = 0.16,
	Text = "›", TextColor3 = COLORS.Text, TextSize = 30, Font = Enum.Font.Gotham,
}, stage)
corner(nextCharacter, 21)
stroke(nextCharacter, Color3.fromRGB(166, 183, 199), 0.55)

previousCharacter.Visible = false
nextCharacter.Visible = false

local characterCounter = label(stage, "— / —", 10, COLORS.Muted, Enum.Font.GothamMedium)
characterCounter.Visible = false
characterCounter.AnchorPoint = Vector2.new(0.5, 1)
characterCounter.Position = UDim2.new(0.5, 0, 1, -29)
characterCounter.Size = UDim2.fromOffset(100, 18)
characterCounter.TextXAlignment = Enum.TextXAlignment.Center

-- Right: character identity and vertical section navigation.
local right = create("Frame", {
	Name = "LegacyDetailPanel", Position = UDim2.new(0.705, 0, 0.055, 0),
	Size = UDim2.new(0.19, 0, 0.16, 0), BackgroundTransparency = 1,
	Visible = false,
}, body)

local detailName = label(left, "SELECT A CHARACTER", 38, COLORS.Text, Enum.Font.Oswald)
detailName.ZIndex = 10 -- Keep the character name above the oversized element base emblem.
detailName.Position = UDim2.new(0, 8, 0.15, 0)
detailName.Size = UDim2.new(1, -16, 0, 54)
detailName.TextWrapped = true
detailName.TextTruncate = Enum.TextTruncate.AtEnd

local detailMeta = label(left, "—", 11, COLORS.Muted, Enum.Font.GothamMedium)
detailMeta.Position = UDim2.new(0, 8, 0.25, 0)
detailMeta.Size = UDim2.new(1, -42, 0, 20)
detailMeta.Visible = false

local elementIconBase = create("ImageLabel", {
	Name = "ElementIconBase",
	Position = UDim2.new(0, -18.5, 0.035, -26.5),
	Size = UDim2.fromOffset(121.5, 121.5),
	BackgroundTransparency = 1,
	ImageTransparency = 0.6,
	Image = "",
	ScaleType = Enum.ScaleType.Fit,
	Visible = false,
	ZIndex = 1,
}, left)

local elementIcon = create("ImageLabel", {
	Name = "ElementIcon",
	Position = UDim2.new(0, -5.5, 0.035, -13.5),
	Size = UDim2.fromOffset(54, 54),
	BackgroundTransparency = 1,
	Image = "",
	ScaleType = Enum.ScaleType.Fit,
	Visible = false,
	ZIndex = 6,
}, left)

local elementName = label(left, "ELEMENT", 16, COLORS.Muted, Enum.Font.GothamSemibold)
elementName.ZIndex = 10 -- Keep the element name above the oversized base emblem.
elementName.Position = UDim2.new(0, 68, 0.035, 0)
elementName.Size = UDim2.new(1, -76, 0, 29)

local ownership = label(left, "CHARACTER PREVIEW", 9, COLORS.Muted, Enum.Font.GothamMedium)
ownership.Position = UDim2.new(0, 8, 0.31, 0)
ownership.Size = UDim2.new(1, -16, 0, 16)


-- Lay out the identity details against the artwork's real 5:3 height.
-- Recalculate whenever the responsive left panel changes width.
local function updateOverviewIdentityLayout()
	local imageHeight = left.AbsoluteSize.X * 0.6
	overviewIdentityBackdrop.Size = UDim2.new(1, 0, 0, imageHeight)
	-- Give each identity row its own breathing room across the artwork.
	-- Move the identity information downward as one group, preserving its spacing.
	local contentDrop = imageHeight * 0.055
	-- Restore the original vertical spacing of the identity and ascension
	-- information above the stats; only Combat Role's layout is being refined.
	local identityDrop = imageHeight * 0.12
	elementName.Position = UDim2.fromOffset(68, imageHeight * 0.045 + contentDrop + identityDrop)
	-- Center both element symbols vertically against the element-name text.
	-- The larger base may extend beyond the panel bounds without being clipped.
	elementIcon.Position = UDim2.fromOffset(8, elementName.Position.Y.Offset + (elementName.Size.Y.Offset - elementIcon.Size.Y.Offset) / 2)
	elementIconBase.Position = UDim2.fromOffset(elementIcon.Position.X.Offset - 33.75, elementIcon.Position.Y.Offset - 33.75)
	detailName.Position = UDim2.fromOffset(8, imageHeight * 0.19 + contentDrop + identityDrop)
	detailMeta.Position = UDim2.fromOffset(8, imageHeight * 0.29 + contentDrop)
	ownership.Position = UDim2.fromOffset(8, imageHeight * 0.36 + contentDrop)
	local levelDrop = imageHeight * 0.10
	levelBarBack.Position = UDim2.fromOffset(8, imageHeight * 0.46 + contentDrop + levelDrop)
	levelText.Position = UDim2.fromOffset(8, imageHeight * 0.51 + contentDrop + levelDrop)
	maxLevelBadge.Position = UDim2.new(1, -8, 0, imageHeight * 0.55 + contentDrop + levelDrop)
	local ascensionRowPosition = UDim2.fromOffset(8, imageHeight * 0.72 + contentDrop)
	rarityText.Position = ascensionRowPosition
	-- Forte's two indicators occupy the exact same row as Overview's ascension
	-- stars and the weapon ascension stars, not an independent arbitrary offset.
	if forteSubskillIndicators then
		forteSubskillIndicators.Position = ascensionRowPosition
	end
	local weaponStars = left:FindFirstChild("WeaponAscensionStars")
	if weaponStars then
		weaponStars.Position = UDim2.fromOffset(8, imageHeight * 0.72 + contentDrop)
	end
	statusLine.Position = UDim2.fromOffset(8, imageHeight - 1)
	statContent.Position = UDim2.fromOffset(0, imageHeight)
	statContent.Size = UDim2.new(1, 0, 1, -imageHeight)
end
updateOverviewIdentityLayout()
left:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateOverviewIdentityLayout)

local tabs = create("Frame", {
	Name = "SectionTabs", Position = UDim2.new(0.002, 0, 0.04, 0),
	Size = UDim2.new(0, 92, 0.92, 0), BackgroundTransparency = 1,
}, body)

-- Dedicated section workspace, separate from the left stats panel.
local sectionContent = create("ScrollingFrame", {
	Name = "ResonatorContextPanel",
	Visible = false,
	Position = UDim2.new(0.705, 0, 0.13, 0),
	Size = UDim2.new(0.205, 0, 0.76, 0),
	-- Keep the Forte/context content floating directly over the character background.
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 2,
	ScrollBarImageColor3 = Color3.fromRGB(177, 199, 216),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ClipsDescendants = true,
}, body)
local content = statContent
local contextContent = sectionContent
create("UIPadding", {
	PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
	PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
}, contextContent)
create("UIListLayout", {
	Padding = UDim.new(0, 5),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, contextContent)
local overviewPage = "Summary"
local selectedKey = nil

-- Fixed Overview action: separate from the scrollable combat-statistics group.
local upgradeCharacterButton = create("TextButton", {
	Name = "UpgradeCharacterButton",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 10, 1, -8),
	Size = UDim2.new(1, -20, 0, 46),
	BackgroundColor3 = Color3.fromRGB(224, 232, 240),
	BackgroundTransparency = 0,
	Text = "SUBIR DE NIVEL",
	TextColor3 = Color3.fromRGB(8, 15, 23),
	TextSize = 12,
	Font = Enum.Font.GothamBold,
	AutoButtonColor = true,
	Visible = false,
}, left)
corner(upgradeCharacterButton, 14)
local upgradeOverviewCallback = nil
upgradeCharacterButton.MouseButton1Click:Connect(function()
	if not selectedKey then return end
	if overviewPage == "Upgrade" then
		if upgradeOverviewCallback then upgradeOverviewCallback() end
	else
		overviewPage = "Upgrade"
		renderSection(selectedKey)
	end
end)

-- Forte keeps its contextual action in the exact same fixed left-column
-- position as Overview's character-upgrade button. It is hidden everywhere
-- except Forte and its label/action are set for the current selected node.
local forteActionCallback = nil
local forteActionButton = create("TextButton", {
	Name = "ForteActionButton",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 10, 1, -8),
	Size = UDim2.new(1, -20, 0, 46),
	BackgroundColor3 = Color3.fromRGB(224, 232, 240),
	BackgroundTransparency = 0,
	Text = "UPGRADE",
	TextColor3 = Color3.fromRGB(8, 15, 23),
	TextSize = 12,
	Font = Enum.Font.GothamBold,
	AutoButtonColor = true,
	Visible = false,
}, left)
corner(forteActionButton, 14)
forteActionButton.Activated:Connect(function()
	if forteActionCallback and forteActionButton.Active then
		forteActionCallback()
	end
end)

-- Full-screen detail workspace: More Stats, Combat Style and Upgrade Character
-- are separate translucent screens, not nested in the compact overview column.
local detailOverlay = create("Frame", {
	Name = "CharacterDetailOverlay",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(1, 5, 10),
	BackgroundTransparency = 0.36,
	Visible = false,
	ZIndex = 120,
}, root)

local detailPanel = create("Frame", {
	Name = "DetailPanel",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -104, 1, -88),
	BackgroundColor3 = Color3.fromRGB(8, 16, 24),
	BackgroundTransparency = 0.04,
	BorderSizePixel = 0,
	ZIndex = 121,
}, detailOverlay)
corner(detailPanel, 5)
stroke(detailPanel, Color3.fromRGB(174, 197, 215), 0.88)

local detailTitle = label(detailPanel, "CHARACTER DETAILS", 20, COLORS.Text, Enum.Font.GothamBold)
detailTitle.Position = UDim2.fromOffset(28, 18)
detailTitle.Size = UDim2.new(1, -100, 0, 32)
detailTitle.ZIndex = 123

local detailSubtitle = label(detailPanel, "RESONATOR ARCHIVE  /  CHARACTER DATA", 9, COLORS.Muted, Enum.Font.GothamMedium)
detailSubtitle.Position = UDim2.fromOffset(29, 49)
detailSubtitle.Size = UDim2.new(1, -100, 0, 18)
detailSubtitle.ZIndex = 123

local detailClose = create("TextButton", {
	Name = "DetailClose",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -20, 0, 18),
	Size = UDim2.fromOffset(38, 38),
	BackgroundColor3 = Color3.fromRGB(24, 36, 49),
	BackgroundTransparency = 0.12,
	Text = "×",
	TextColor3 = COLORS.Text,
	TextSize = 25,
	Font = Enum.Font.Gotham,
	BorderSizePixel = 0,
	ZIndex = 124,
}, detailPanel)
corner(detailClose, 19)
stroke(detailClose, Color3.fromRGB(174, 197, 215), 0.76)

local detailScroll = create("ScrollingFrame", {
	Name = "DetailContent",
	Position = UDim2.fromOffset(24, 78),
	Size = UDim2.new(1, -48, 1, -102),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = Color3.fromRGB(180, 203, 220),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ZIndex = 122,
}, detailPanel)
create("UIPadding", {
	PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 18),
	PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
}, detailScroll)
create("UIListLayout", {
	Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
}, detailScroll)

local function openDetailPanel(panelTitle, subtitle)
	detailTitle.Text = string.upper(panelTitle)
	detailSubtitle.Text = subtitle or "RESONATOR ARCHIVE  /  CHARACTER DATA"
	detailOverlay.Visible = true
	content = detailScroll
	for _, child in ipairs(detailScroll:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end
end

local function closeDetailPanel()
	detailOverlay.Visible = false
	content = statContent
	overviewPage = "Summary"
	if selectedKey then renderSection(selectedKey) end
end

detailClose.Activated:Connect(closeDetailPanel)


create("UIPadding", {
	PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14),
	PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
}, contextContent)
create("UIListLayout", {
	Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
}, contextContent)
-- Section buttons are manually positioned on an inward-facing arc.

-- Right-side vertical Resonator carousel.
local grid = create("ScrollingFrame", {
	Name = "CharacterRoster", Visible = true, Position = UDim2.new(0.89, 0, 0.065, 0),
	Size = UDim2.new(0.105, 0, 0.88, 0),
	BackgroundColor3 = Color3.fromRGB(8, 14, 21),
	BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 2, ScrollBarImageColor3 = Color3.fromRGB(190, 204, 215),
	ScrollingEnabled = true, AutomaticCanvasSize = Enum.AutomaticSize.None,
	CanvasSize = UDim2.new(0, 0, 0, 0), ClipsDescendants = true,
}, body)
-- A clean, stationary divider separates the character roster from the 3D stage.
-- It deliberately has no selection animation or ornamental wave.
local rosterRailDivider = create("Frame", {
	Name = "CharacterRosterDivider",
	Position = UDim2.new(0.882, 0, 0.045, 0),
	Size = UDim2.new(0, 1.5, 0.91, 0),
	BackgroundColor3 = Color3.fromRGB(235, 241, 247),
	BackgroundTransparency = 0.34,
	BorderSizePixel = 0,
	ZIndex = 8,
}, body)
create("UIGradient", {
	Rotation = 90,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, 0.28),
		NumberSequenceKeypoint.new(0.5, 0.08),
		NumberSequenceKeypoint.new(0.88, 0.28),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, rosterRailDivider)

-- Portrait rail without a container panel, as in the reference.
local rosterLayout = nil -- Portraits are positioned manually on an arc.
create("UIPadding", {
	PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 12),
	PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5),
}, grid)
local rosterTitle = label(body, "RESONATORS", 11, COLORS.Text, Enum.Font.GothamBold)
rosterTitle.Visible = false
rosterTitle.Position = UDim2.new(0.012, 0, 0, 40)
rosterTitle.Size = UDim2.new(0.205, 0, 0, 25)
rosterTitle.TextXAlignment = Enum.TextXAlignment.Center
local rosterDivider = create("Frame", {
	Visible = false,
	Position = UDim2.new(0.012, 0, 0, 64), Size = UDim2.new(0.205, 0, 0, 1),
	BackgroundColor3 = Color3.fromRGB(150, 170, 185), BackgroundTransparency = 0.55,
}, body)

-- Kept as invisible search/filter state for compatibility with the archive logic.
local search = create("TextBox", {
	Name = "Search", Visible = false, Text = "",
	Position = UDim2.new(0.012, 0, 0, 2), Size = UDim2.new(0.205, 0, 0, 32),
	BackgroundColor3 = Color3.fromRGB(12, 20, 29), BackgroundTransparency = 0.12,
	PlaceholderText = "Search resonators...", PlaceholderColor3 = COLORS.Muted,
	TextColor3 = COLORS.Text, TextSize = 12, Font = Enum.Font.Gotham,
	ClearTextOnFocus = false, Parent = body,
})
corner(search, 7)
stroke(search, Color3.fromRGB(166, 183, 199), 0.78)
create("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8)}, search)
local filters = create("Frame", {
	Name = "Filters", Visible = false, Parent = root,
})

-- Full-screen Resonator selector opened from the bottom roster button.
local rosterDrawer = create("Frame", {
	Name = "ResonatorRosterDrawer",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(3, 8, 15),
	BackgroundTransparency = 0.10,
	Visible = false,
	ZIndex = 140,
}, root)
local rosterDrawerTitle = label(rosterDrawer, "RESONATORS", 22, COLORS.Text, Enum.Font.GothamBold)
rosterDrawerTitle.Position = UDim2.new(0.08, 0, 0.07, 0)
rosterDrawerTitle.Size = UDim2.new(0.5, 0, 0, 34)
rosterDrawerTitle.ZIndex = 142
local rosterDrawerClose = create("TextButton", {
	Size = UDim2.fromOffset(42, 42),
	Position = UDim2.new(1, -62, 0, 18),
	BackgroundColor3 = Color3.fromRGB(20, 31, 44),
	Text = "×", TextColor3 = COLORS.Text, TextSize = 26,
	Font = Enum.Font.Gotham, BorderSizePixel = 0, ZIndex = 142,
}, rosterDrawer)
corner(rosterDrawerClose, 21)
local rosterDrawerSearch = create("TextBox", {
	Position = UDim2.new(0.08, 0, 0.14, 0),
	Size = UDim2.new(0.34, 0, 0, 40),
	BackgroundColor3 = Color3.fromRGB(15, 25, 37),
	BackgroundTransparency = 0.12,
	Text = "", PlaceholderText = "Search Resonators...",
	PlaceholderColor3 = COLORS.Muted, TextColor3 = COLORS.Text,
	TextSize = 14, Font = Enum.Font.Gotham,
	ClearTextOnFocus = false, BorderSizePixel = 0, ZIndex = 142,
}, rosterDrawer)
corner(rosterDrawerSearch, 6)
local rosterDrawerGrid = create("ScrollingFrame", {
	Position = UDim2.new(0.08, 0, 0.22, 0),
	Size = UDim2.new(0.84, 0, 0.70, 0),
	BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 4, ScrollBarImageColor3 = Color3.fromRGB(127, 204, 239),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
	ZIndex = 142,
}, rosterDrawer)
create("UIGridLayout", {
	CellSize = UDim2.fromOffset(142, 170),
	CellPadding = UDim2.fromOffset(14, 14),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, rosterDrawerGrid)

local rosterDrawerRefresh
local function openRosterDrawer()
	rosterDrawer.Visible = true
	if rosterDrawerRefresh then rosterDrawerRefresh() end
end
rosterDrawerClose.MouseButton1Click:Connect(function() rosterDrawer.Visible = false end)
rosterDrawerSearch:GetPropertyChangedSignal("Text"):Connect(function()
	if rosterDrawerRefresh then rosterDrawerRefresh() end
end)

local rosterDrawerButton = create("TextButton", {
	Name = "OpenAllResonators",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.955, 0, 1, -24),
	Size = UDim2.fromOffset(58, 58),
	BackgroundColor3 = Color3.fromRGB(231, 240, 248),
	Text = Assets.Image(((Assets.CharacterUI or {}).RosterGridIcon)) ~= "" and "" or "▦",
	TextColor3 = Color3.fromRGB(8, 15, 23),
	TextSize = 29, Font = Enum.Font.GothamBold,
	BorderSizePixel = 0, ZIndex = 110,
}, root)
corner(rosterDrawerButton, 29)
stroke(rosterDrawerButton, Color3.fromRGB(248, 252, 255), 0.12)
rosterDrawerButton.MouseButton1Click:Connect(openRosterDrawer)

local ascensionPlannerButton = create("TextButton", {
	Name = "AscensionPlannerButton",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -112, 0, 18),
	Size = UDim2.fromOffset(178, 36),
	BackgroundColor3 = Color3.fromRGB(14, 25, 38),
	BackgroundTransparency = 0.18,
	Text = "✧  PLAN DE MEJORA",
	TextColor3 = COLORS.Text, TextSize = 10,
	Font = Enum.Font.GothamBold, BorderSizePixel = 0, ZIndex = 95,
}, top)
corner(ascensionPlannerButton, 18)
stroke(ascensionPlannerButton, Color3.fromRGB(169, 197, 219), 0.72)
ascensionPlannerButton.MouseEnter:Connect(function()
	TweenService:Create(ascensionPlannerButton, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
		BackgroundTransparency = 0.04,
		BackgroundColor3 = Color3.fromRGB(28, 43, 59),
	}):Play()
end)
ascensionPlannerButton.MouseLeave:Connect(function()
	TweenService:Create(ascensionPlannerButton, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
		BackgroundTransparency = 0.18,
		BackgroundColor3 = Color3.fromRGB(14, 25, 38),
	}):Play()
end)

local characterKeys = {}
for key, info in pairs(Assets.CharacterInfo or {}) do
	if type(info) == "table" and info.Type ~= "Weapon" then
		table.insert(characterKeys, key)
	end
end
table.sort(characterKeys, function(a, b)
	local ra = tonumber(Assets.CharacterInfo[a].Rarity) or 0
	local rb = tonumber(Assets.CharacterInfo[b].Rarity) or 0
	if ra == rb then
		return tostring(Assets.CharacterInfo[a].Name) < tostring(Assets.CharacterInfo[b].Name)
	end
	return ra > rb
end)

local activeFilter = "ALL"

local activeSection = "Overview"
local archiveData = {Characters = {}, Weapons = {}, UnlockedSkins = {}, Echoes = {}}
local currentTrack = nil
local currentModel = nil
local stageCameraTween = nil
local refreshGrid

local function getImage(key, presentation)
	-- Resolve portrait art defensively so a missing catalog entry cannot stop the archive.
	local ok, art = pcall(function()
		return Assets.GetCharacterArt(key, presentation or "Portrait")
	end)
	if ok and type(art) == "string" then
		return art
	end
	return ""
end

local function clearContent()
	for _, child in ipairs(content:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then child:Destroy() end
	end
end

local function sectionLabel(text, color)
	local item = label(content, text, 12, color or COLORS.Text, Enum.Font.GothamBold)
	item.Size = UDim2.new(1, -8, 0, 26)
	item.TextXAlignment = Enum.TextXAlignment.Left
	return item
end

local function infoRow(titleText, valueText)
	local row = create("Frame", {
		Size = UDim2.new(1, -4, 0, 32),
		BackgroundColor3 = Color3.fromRGB(22, 32, 42),
		BackgroundTransparency = 0.56,
		BorderSizePixel = 0,
	}, content)
	corner(row, 3)
	stroke(row, Color3.fromRGB(142, 164, 183), 0.98)
	local accent = create("Frame", {
		Position = UDim2.fromOffset(0, 6), Size = UDim2.new(0, 2, 1, -12),
		BackgroundColor3 = Color3.fromRGB(190, 211, 226), BackgroundTransparency = 0.62,
		BorderSizePixel = 0,
	}, row)
	corner(accent, 2)
	local statIcon = create("ImageLabel", {
		Name = "StatIcon",
		Position = UDim2.fromOffset(5, 1),
		Size = UDim2.fromOffset(29, 29),
		BackgroundTransparency = 1,
		Image = Assets.Image(((Assets.CharacterUI or {}).StatIcons or {})[titleText] or ((Assets.CharacterUI or {}).StatIcons or {})[string.upper(titleText)]),
		ScaleType = Enum.ScaleType.Fit,
	}, row)
	local leftText = label(row, titleText, 13, Color3.fromRGB(218, 226, 233), Enum.Font.GothamMedium)
	leftText.Position = UDim2.fromOffset(40, 0)
	leftText.Size = UDim2.new(0.60, -40, 1, 0)
	local rightText = label(row, tostring(valueText), 14, Color3.fromRGB(248, 250, 253), Enum.Font.GothamBold)
	rightText.Position = UDim2.new(0.60, 0, 0, 0)
	rightText.Size = UDim2.new(0.40, -8, 1, 0)
	rightText.TextXAlignment = Enum.TextXAlignment.Right
	return row
end

local function actionButton(text, callback, enabled, parent)
	local button = create("TextButton", {
		Size = UDim2.new(1, -8, 0, 40),
		BackgroundColor3 = enabled == false and COLORS.Panel3 or COLORS.Gold,
		Text = text,
		TextColor3 = enabled == false and COLORS.Muted or COLORS.Background,
		TextSize = 12,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = enabled ~= false,
		Active = enabled ~= false,
	}, parent or content)
	corner(button, 9)
	if enabled ~= false then
		stroke(button, Color3.fromRGB(255, 232, 177), 0.58)
		button.MouseEnter:Connect(function()
			TweenService:Create(button, TweenInfo.new(0.14), {BackgroundTransparency = 0.08}):Play()
		end)
		button.MouseLeave:Connect(function()
			TweenService:Create(button, TweenInfo.new(0.14), {BackgroundTransparency = 0}):Play()
		end)
		button.Activated:Connect(callback)
	end
	return button
end

local function weaponActionButton(textValue, iconKey, fallbackGlyph, callback, enabled, parent)
	local button = actionButton(textValue, callback, enabled, parent)
	if parent then button.ZIndex = parent.ZIndex + 1 end
	button.Size = UDim2.new(1, -8, 0, 46)
	button.BackgroundColor3 = enabled == false and Color3.fromRGB(39, 48, 58) or Color3.fromRGB(225, 232, 239)
	button.TextColor3 = enabled == false and COLORS.Muted or Color3.fromRGB(8, 15, 23)
	button.TextXAlignment = Enum.TextXAlignment.Center
	local iconId = ((Assets.WeaponUI or {})[iconKey]) or ""
	local iconImage = Assets.Image(iconId)
	local icon = create("ImageLabel", {
		Name = "ActionIcon",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(25, 25),
		BackgroundTransparency = 1,
		Image = iconImage,
		ScaleType = Enum.ScaleType.Fit,
		Visible = iconImage ~= "",
		ZIndex = button.ZIndex + 1,
	}, button)
	if iconImage == "" then
		local glyph = label(button, fallbackGlyph or "✦", 22, button.TextColor3, Enum.Font.GothamBold)
		glyph.Name = "ActionFallbackIcon"
		glyph.Position = UDim2.new(0, 10, 0.5, -14)
		glyph.Size = UDim2.fromOffset(28, 28)
		glyph.TextXAlignment = Enum.TextXAlignment.Center
		glyph.ZIndex = button.ZIndex + 1
	end
	return button
end

local function note(text)
	local item = label(content, text, 11, COLORS.Muted, Enum.Font.Gotham)
	item.Size = UDim2.new(1, -8, 0, 42)
	item.TextWrapped = true
	item.TextYAlignment = Enum.TextYAlignment.Top
	return item
end

local function requestAction(action, payload)
	local ok, result = pcall(function()
		return CharacterAction:InvokeServer(action, payload)
	end)
	if not ok or type(result) ~= "table" then
		return false, "ServerUnavailable"
	end
	if result.Success and result.Data then
		archiveData = result.Data
	end
	return result.Success == true, result.Error
end

local function refreshData()
	local ok, result = pcall(function()
		return GetCharacterData:InvokeServer()
	end)
	if ok and type(result) == "table" and result.Success then
		archiveData = result
		return true
	end
	return false
end

local function ownedInfo(key)
	return archiveData.Characters and archiveData.Characters[key]
end

local function renderViewport(key)
	if stageCameraTween then
		stageCameraTween:Cancel()
		stageCameraTween = nil
	end
	if currentTrack then
		pcall(function() currentTrack:Stop() currentTrack:Destroy() end)
		currentTrack = nil
	end
	currentModel = nil
	for _, child in ipairs(viewportWorld:GetChildren()) do child:Destroy() end
	characterViewport.Visible = false

	-- Character presentation is 3D-only. The shared archive background
	-- remains outside this viewport and is never replaced by character art.
	local presentation = Config.CharacterPresentation or {}
	modelUnavailable.Visible = true

	if presentation.Enabled ~= true then
		modelUnavailable.Text = "3D PRESENTATION IS DISABLED IN CHARACTERS CONFIG"
		return
	end

	local modelFolder = folder:FindFirstChild(presentation.ModelFolder or "CharacterModels")
	local sectionModels = presentation.SectionModels or {}
	local modelName = sectionModels[activeSection] or key
	local modelTemplate = modelFolder and modelFolder:FindFirstChild(modelName)
	if not modelTemplate or not modelTemplate:IsA("Model") then
		modelUnavailable.Text = "3D MODEL NOT FOUND: " .. tostring(modelName)
		return
	end

	local model = modelTemplate:Clone()
	model.Name = key .. "_" .. activeSection .. "_Preview"
	model.Parent = viewportWorld
	currentModel = model
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
		end
	end

	local boundsCFrame, boundsSize = model:GetBoundingBox()
	local largest = math.max(boundsSize.X, boundsSize.Y, boundsSize.Z, 1)
	local cameraProfiles = presentation.SectionCamera or {}
	local cameraProfile = cameraProfiles[activeSection] or {}
	local focusHeight = tonumber(cameraProfile.FocusHeight) or 0.06
	local verticalOffset = tonumber(cameraProfile.VerticalOffset) or 0.08
	local horizontalOffset = tonumber(cameraProfile.HorizontalOffset) or 0.12
	local distanceMultiplier = tonumber(cameraProfile.DistanceMultiplier) or 2.15
	local focus = boundsCFrame.Position + Vector3.new(0, boundsSize.Y * focusHeight, 0)
	local distance = largest * distanceMultiplier
	local targetCameraCFrame = CFrame.new(
		focus + Vector3.new(distance * horizontalOffset, boundsSize.Y * verticalOffset, distance),
		focus
	)
	if stageCameraTween then
		stageCameraTween:Cancel()
		stageCameraTween = nil
	end
	-- Each selected Resonator enters with a restrained cinematic camera push.
	viewportCamera.CFrame = CFrame.new(
		focus + Vector3.new(distance * horizontalOffset * 1.08, boundsSize.Y * (verticalOffset + 0.025), distance * 1.16),
		focus
	)
	stageCameraTween = TweenService:Create(
		viewportCamera,
		TweenInfo.new(0.58, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{CFrame = targetCameraCFrame}
	)
	stageCameraTween:Play()
	characterViewport.Visible = true
	modelUnavailable.Visible = false

	local idleAnimations = presentation.IdleAnimations or {}
	local animationId = idleAnimations[activeSection] or idleAnimations.Overview
	if animationId ~= nil and tostring(animationId) ~= "" then
		local controller = model:FindFirstChildOfClass("Humanoid")
			or model:FindFirstChildOfClass("AnimationController")
		if not controller then
			controller = Instance.new("AnimationController")
			controller.Name = "PreviewAnimationController"
			controller.Parent = model
		end
		local animator = controller:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Parent = controller
		end
		local animation = Instance.new("Animation")
		animation.AnimationId = tostring(animationId):match("^rbxassetid://")
			and tostring(animationId)
			or ("rbxassetid://" .. tostring(animationId))
		local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
		if ok and track then
			currentTrack = track
			currentTrack.Looped = true
			currentTrack:Play()
		end
	end
end

local function getStatParts(stats, statKey)
	local base = (stats.Base and stats.Base[statKey]) or stats[statKey]
	local bonus = (stats.Bonus and stats.Bonus[statKey]) or (stats.Additional and stats.Additional[statKey]) or 0
	local function asNumber(value)
		if type(value) == "number" then return value end
		if type(value) == "string" then return tonumber(value:match("[-%d%.]+")) end
		return nil
	end
	local b, a = asNumber(base), asNumber(bonus)
	local suffix = type(base) == "string" and base:match("%%$") and "%" or ""
	local total = "—"
	if b then total = tostring(b + (a or 0)) .. suffix elseif base ~= nil then total = tostring(base) end
	return base ~= nil and tostring(base) or "—", bonus ~= nil and tostring(bonus) or "0", total
end

local function getDisplayStats(characterKey, owned)
	local definition = Config.CharacterStats[characterKey] or {}
	local stats = table.clone(definition)
	if owned and type(owned.Stats) == "table" then
		stats.Base = owned.Stats.Base or stats.Base
		stats.NextLevel = owned.Stats.NextLevel or stats.NextLevel
		stats.NextAscension = owned.Stats.NextAscension or stats.NextAscension
		stats.Bonus = owned.Stats.Bonus or stats.Bonus
	end
	return stats
end

local function clearContext()
	for _, child in ipairs(contextContent:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then child:Destroy() end
	end
end

local function contextHeading(text)
	local item = label(contextContent, string.upper(text), 12, COLORS.Text, Enum.Font.GothamBold)
	item.Size = UDim2.new(1, -6, 0, 30)
	return item
end

local function contextRow(name, value, noteText)
	local row = create("Frame", {
		Size = UDim2.new(1, -6, 0, noteText and 58 or 44),
		BackgroundColor3 = Color3.fromRGB(15, 25, 35),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
	}, contextContent)
	corner(row, 4)
	stroke(row, Color3.fromRGB(142, 164, 183), 0.92)
	local titleLabel = label(row, string.upper(name), 9, COLORS.Muted, Enum.Font.GothamMedium)
	titleLabel.Position = UDim2.fromOffset(10, 2)
	titleLabel.Size = UDim2.new(1, -20, 0, 16)
	local valueLabel = label(row, tostring(value), 12, COLORS.Text, Enum.Font.GothamBold)
	valueLabel.Position = UDim2.fromOffset(10, 18)
	valueLabel.Size = UDim2.new(1, -20, 0, 19)
	if noteText then
		local detail = label(row, noteText, 9, COLORS.Muted, Enum.Font.Gotham)
		detail.Position = UDim2.fromOffset(10, 37)
		detail.Size = UDim2.new(1, -20, 0, 16)
	end
	return row
end

local function contextNote(text)
	local item = label(contextContent, text, 10, COLORS.Muted, Enum.Font.Gotham)
	item.Size = UDim2.new(1, -8, 0, 48)
	item.TextWrapped = true
	item.TextYAlignment = Enum.TextYAlignment.Top
	return item
end

local function contextButton(text, callback, enabled)
	local button = create("TextButton", {
		Size = UDim2.new(1, -6, 0, 38),
		BackgroundColor3 = enabled == false and COLORS.Panel3 or Color3.fromRGB(222, 231, 239),
		BackgroundTransparency = enabled == false and 0.12 or 0,
		Text = text,
		TextColor3 = enabled == false and COLORS.Muted or COLORS.Background,
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		Active = enabled ~= false,
	}, contextContent)
	corner(button, 5)
	if enabled ~= false then button.MouseButton1Click:Connect(callback) end
	return button
end

local function renderMoreStats(key, owned)
	openDetailPanel("More Stats", "RESONATOR ARCHIVE  /  COMPLETE COMBAT ATTRIBUTES")
	local stats = getDisplayStats(key, owned)
	local function display(value)
		if value == nil then return "—" end
		if type(value) == "number" then return formatNumber(value) end
		return tostring(value)
	end
	local function parse(value)
		if type(value) == "number" then return value end
		if type(value) == "string" then return tonumber(value:match("[-%d%.]+")) end
		return nil
	end
	local function totalValue(base, bonus)
		local b, a = parse(base), parse(bonus)
		if b == nil then return display(base) end
		local suffix = type(base) == "string" and base:match("%%$") and "%" or ""
		return display(b + (a or 0)) .. suffix
	end
	local function statGroup(titleText, entries)
		local present = {}
		for _, entry in ipairs(entries) do
			local keyName = entry[1]
			local base = (stats.Base and stats.Base[keyName]) or stats[keyName]
			local bonus = (stats.Bonus and stats.Bonus[keyName]) or (stats.Additional and stats.Additional[keyName]) or 0
			if base ~= nil or bonus ~= nil then
				table.insert(present, {entry[2], base, bonus, totalValue(base, bonus)})
			end
		end
		if #present == 0 then return 0 end
		sectionLabel(titleText, COLORS.Gold)
		local header = create("Frame", {
			Size = UDim2.new(1, -8, 0, 26),
			BackgroundColor3 = Color3.fromRGB(28, 40, 52),
			BackgroundTransparency = 0.48,
			BorderSizePixel = 0,
		}, content)
		local columns = {{ "ATTRIBUTE", 0.02, 0.40 }, {"BASE", 0.43, 0.18}, {"BONUS", 0.62, 0.18}, {"TOTAL", 0.81, 0.17}}
		for _, col in ipairs(columns) do
			local cell = label(header, col[1], 9, Color3.fromRGB(195, 207, 218), Enum.Font.GothamBold)
			cell.Position = UDim2.new(col[2], 0, 0, 0)
			cell.Size = UDim2.new(col[3], 0, 1, 0)
			cell.TextXAlignment = col[1] == "ATTRIBUTE" and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
		end
		for _, entry in ipairs(present) do
			local row = create("Frame", {
				Size = UDim2.new(1, -8, 0, 42),
				BackgroundColor3 = Color3.fromRGB(18, 29, 39),
				BackgroundTransparency = 0.50,
				BorderSizePixel = 0,
			}, content)
			local values = {entry[1], display(entry[2]), display(entry[3]), entry[4]}
			local statIcons = (Assets.CharacterUI or {}).StatIcons or {}
			local statImage = statIcons[entry[1]] or statIcons[entry[1]:upper()] or statIcons[entry[1]:gsub("%s+", " ")] or statIcons[entry[1]]
			if statImage and statImage ~= "" then
				create("ImageLabel", {
					Name = "StatIcon",
					Position = UDim2.new(columns[1][2], 5, 0.5, -15),
					Size = UDim2.fromOffset(30, 30),
					BackgroundTransparency = 1,
					Image = Assets.Image(statImage),
					ScaleType = Enum.ScaleType.Fit,
				}, row)
			end
			for index, col in ipairs(columns) do
				local cell = label(row, values[index], index == 4 and 13 or 11, index == 4 and COLORS.Text or Color3.fromRGB(205, 215, 224), index == 4 and Enum.Font.GothamBold or Enum.Font.GothamMedium)
				cell.Position = UDim2.new(col[2], index == 1 and 40 or 0, 0, 0)
				cell.Size = UDim2.new(col[3], index == 1 and -40 or 0, 1, 0)
				cell.TextXAlignment = index == 1 and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
				cell.TextTruncate = Enum.TextTruncate.AtEnd
			end
		end
		return #present
	end
	sectionLabel("RESONATOR / COMBAT ATTRIBUTES", COLORS.Text)
	local total = 0
	total += statGroup("BASIC ATTRIBUTES", {
		{"HP", "HP"}, {"ATK", "ATK"}, {"DEF", "DEF"},
	})
	total += statGroup("OFFENSIVE ATTRIBUTES", {
		{"CritRate", "CRIT. RATE"}, {"CritDamage", "CRIT. DMG"},
		{"BasicAttackDamageBonus", "BASIC ATTACK DMG"}, {"CounterattackDamageBonus", "COUNTERATTACK DMG"},
		{"ResonanceSkillDamageBonus", "RESONANCE SKILL DMG"}, {"ResonanceLiberationDamageBonus", "RESONANCE LIBERATION DMG"},
		{"DamageBonus", "DAMAGE BONUS"}, {"Damage", "DAMAGE"},
	})
	total += statGroup("ELEMENTAL ATTRIBUTES", {
		{"ElementalDamage", "ELEMENTAL DMG"}, {"ElementDamage", "ELEMENT DMG"},
		{"FusionDamage", "FUSION DMG"}, {"GlacioDamage", "GLACIO DMG"},
		{"ElectroDamage", "ELECTRO DMG"}, {"AeroDamage", "AERO DMG"},
		{"SpectroDamage", "SPECTRO DMG"}, {"HavocDamage", "HAVOC DMG"},
	})
	total += statGroup("ENERGY & SURVIVABILITY", {
		{"EnergyRegen", "ENERGY REGEN"}, {"HealingBonus", "HEALING BONUS"},
		{"DodgeProb", "DODGE PROB."}, {"CounterattackProb", "COUNTERATTACK PROB."},
		{"DamageReduction", "DAMAGE REDUCTION"}, {"CooldownReduction", "COOLDOWN REDUCTION"},
	})
	local other = stats.Other or stats.AdditionalAttributes or {}
	local extraKeys = {}
	for statKey in pairs(other) do
		if type(other[statKey]) == "number" or type(other[statKey]) == "string" then
			local known = {ElementalDamage=true, ElementDamage=true, CooldownTime=true, Cooldown=true, DodgeChance=true, DodgeProb=true, CounterattackChance=true, CounterAttackChance=true, CounterattackProb=true}
			if not known[statKey] then table.insert(extraKeys, statKey) end
		end
	end
	table.sort(extraKeys)
	if #extraKeys > 0 then
		sectionLabel("OTHER REGISTERED ATTRIBUTES", COLORS.Gold)
		for _, statKey in ipairs(extraKeys) do infoRow(string.upper(statKey), display(other[statKey])) end
	end
	local knownExtra = {
		{"Elemental Damage", other.ElementalDamage or other.ElementDamage},
		{"Cooldown Time", other.CooldownTime or other.Cooldown},
		{"Dodge Prob.", other.DodgeProb or other.DodgeChance},
		{"Counterattack Prob.", other.CounterattackProb or other.CounterattackChance or other.CounterAttackChance},
	}
	local extrasShown = 0
	for _, item in ipairs(knownExtra) do
		if item[2] ~= nil then
			if extrasShown == 0 then sectionLabel("ADDITIONAL COMBAT DATA", COLORS.Gold) end
			infoRow(item[1], display(item[2]))
			extrasShown += 1
		end
	end
	
	actionButton("‹  BACK TO OVERVIEW", function()
		overviewPage = "Summary"
		renderSection(key)
	end, true)
end

local characterExpSelection = {CharacterExp500 = 0, CharacterExp1000 = 0, CharacterExp3000 = 0, CharacterExp8000 = 0, CharacterExp20000 = 0}
local characterExpSelectionKey = nil

local function renderUpgrade(key, owned)
	-- This is the existing Overview content area, not a separate detail screen.
	-- Keep every upgrade/ascension control inside the same left panel.
	content = statContent
	local stats = Config.CharacterStats[key] or {}
	local currentStats = getDisplayStats(key, owned)
	local level = tonumber(owned.Level) or 1
	local ascension = math.clamp(math.floor(tonumber(owned.Ascension) or 0), 0, 6)
	local caps = (Config.Progression or {}).LevelCapByAscension or {15, 30, 45, 60, 75, 90, 95}
	local absoluteMax = tonumber(caps[#caps]) or 95
	local levelCap = tonumber(owned.MaxLevel) or tonumber(caps[ascension + 1]) or absoluteMax
	levelCap = math.min(levelCap, absoluteMax)
	local nextAscension = ascension + 1
	local canAscend = nextAscension <= 6
	local atLevelCap = level >= levelCap
	local showingAscension = atLevelCap and canAscend
	local oro = tonumber((archiveData.Currencies or {}).Oro) or 0
	local inventory = archiveData.Inventory or {}
	local costs = Config.Progression.LevelCosts or {Base = 120, PerLevel = 95}
	local requirement = canAscend and ((Config.Progression.AscensionCosts or {})[nextAscension] or {}) or {}
	local nextLevel = math.min(level + 1, absoluteMax)
	local nextLevelStats = currentStats.NextLevel or {}
	local nextAscensionStats = currentStats.NextAscension or {}

	-- Replace the artwork in the exact same responsive image slot used by
	-- Overview / Weapons / Forte. Keep its original 5:3 sizing and position.
	local previousBackground = left:FindFirstChild("UpgradeAscensionBackground")
	if previousBackground then previousBackground:Destroy() end
	overviewIdentityBackdrop.Image = "rbxassetid://87324714972628"
	overviewIdentityBackdrop.ScaleType = Enum.ScaleType.Stretch
	overviewIdentityBackdrop.Visible = true
	updateOverviewIdentityLayout()

	-- Reuse the exact Overview identity stack: character name, rank in the
	-- element-name slot, six ascension icons, level text and the original bar.
	overviewIdentityBackdrop.Visible = true
	local characterInfo = Assets.GetCharacterInfo(key) or {}
	detailName.Text = string.upper(characterInfo.Name or key)
	-- Put the rank on the same identity row as the character name; it is text only,
	-- with no element emblem or elemental tint.
	detailName.Position = UDim2.fromOffset(8, detailName.Position.Y.Offset)
	detailName.Size = UDim2.new(0.57, -8, 0, 54)
	detailName.TextSize = 38
	detailName.TextWrapped = false
	elementName.Text = "ASCENSION RANK  " .. tostring(ascension)
	elementName.Position = UDim2.new(0.57, 0, 0, detailName.Position.Y.Offset + 5)
	elementName.Size = UDim2.new(0.43, -8, 0, 24)
	elementName.TextSize = 12
	elementName.TextXAlignment = Enum.TextXAlignment.Right
	elementName.TextColor3 = COLORS.Gold
	for _, item in ipairs({detailName, elementName, rarityText, statusLine, levelText, levelBarBack}) do
		item.Visible = true
	end
	elementIcon.Visible = false
	elementIconBase.Visible = false
	ownership.Visible = false
	maxLevelBadge.Visible = false
	for index, star in ipairs(ascensionStarImages) do
		star.Visible = true
		star.Image = index <= ascension
			and "rbxassetid://83079228713200"
			or "rbxassetid://135488461111112"
	end
	levelText.RichText = true
	local nextDisplayLevel = showingAscension and math.min(level + 1, tonumber(caps[ascension + 2]) or absoluteMax) or nextLevel
	local nextDisplayCap = showingAscension and (tonumber(caps[ascension + 2]) or absoluteMax) or levelCap
	levelText.Text = string.format(
		'<font color="#FFFFFF"><b>%s / %s</b></font> <font color="#AAB5C1">→</font> <font color="#F1D373"><b>%s / %s</b></font>',
		tostring(level), tostring(levelCap), tostring(nextDisplayLevel), tostring(nextDisplayCap)
	)
	local levelProgress = absoluteMax > 1 and math.clamp((level - 1) / (absoluteMax - 1), 0, 1) or 1
	levelBar.Size = UDim2.new(levelProgress, 0, 1, 0)
	levelShimmer.Visible = levelProgress > 0.015 and level < absoluteMax
	levelBar.BackgroundTransparency = levelProgress <= 0 and 1 or 0
	updateOverviewIdentityLayout()
	-- The responsive Overview layout recalculates default positions; reapply the
	-- compact name + rank row after that pass so both remain horizontally aligned.
	detailName.Position = UDim2.fromOffset(8, detailName.Position.Y.Offset)
	elementName.Position = UDim2.new(0.57, 0, 0, detailName.Position.Y.Offset + 5)
	local identityHeight = left.AbsoluteSize.X * 0.6
	statusLine.Visible = true
	statContent.Position = UDim2.fromOffset(0, identityHeight)
	statContent.Size = UDim2.new(1, 0, 1, -identityHeight - (showingAscension and 188 or 78))
	statContent.ZIndex = 2
	statContent.ScrollingEnabled = true
	statContent.ScrollBarThickness = 2
	statContent.AutomaticCanvasSize = Enum.AutomaticSize.Y
	upgradeCharacterButton.Visible = true
	upgradeCharacterButton.AnchorPoint = Vector2.new(0.5, 1)
	upgradeCharacterButton.Position = UDim2.new(0.5, 0, 1, -27)
	upgradeCharacterButton.Size = UDim2.new(1, -20, 0, 42)
	upgradeCharacterButton.Text = showingAscension and "ASCEND CHARACTER" or ("UPGRADE  →  LV. " .. tostring(math.min(level + 1, absoluteMax)))
	upgradeCharacterButton.Active = false
	upgradeCharacterButton.AutoButtonColor = false

	local function statPreviewRow(statKey, displayName, currentValue, nextValue)
		local row = create("Frame", {
			Size = UDim2.new(1, -12, 0, 32),
			LayoutOrder = 1 + (statKey == "HP" and 0 or statKey == "ATK" and 1 or 2),
			BackgroundColor3 = Color3.fromRGB(18, 30, 43),
			BackgroundTransparency = 0.58,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, content)
		local name = label(row, displayName, 12, Color3.fromRGB(222, 230, 238), Enum.Font.GothamMedium)
		name.Position = UDim2.fromOffset(10, 0)
		name.Size = UDim2.new(0.27, -10, 1, 0)
		name.ZIndex = 3
		local current = label(row, formatNumber(currentValue or 0), 13, COLORS.Text, Enum.Font.GothamBold)
		current.Position = UDim2.new(0.28, 0, 0, 0)
		current.Size = UDim2.new(0.27, -4, 1, 0)
		current.TextXAlignment = Enum.TextXAlignment.Right
		current.ZIndex = 3
		local arrow = label(row, "»", 16, Color3.fromRGB(205, 215, 225), Enum.Font.GothamBold)
		arrow.Position = UDim2.new(0.56, 0, 0, 0)
		arrow.Size = UDim2.new(0.08, 0, 1, 0)
		arrow.TextXAlignment = Enum.TextXAlignment.Center
		arrow.ZIndex = 3
		local preview = label(row, nextValue ~= nil and formatNumber(nextValue) or "—", 13, Color3.fromRGB(241, 211, 115), Enum.Font.GothamBold)
		preview.Position = UDim2.new(0.66, 0, 0, 0)
		preview.Size = UDim2.new(0.32, -5, 1, 0)
		preview.TextXAlignment = Enum.TextXAlignment.Right
		preview.ZIndex = 3
	end

	local baseStats = currentStats.Base or {}
	local statNames = {{ "HP", "BASE HP" }, { "ATK", "BASE ATK" }, { "DEF", "BASE DEF" }}
	for _, entry in ipairs(statNames) do
		local statKey, displayName = entry[1], entry[2]
		local currentValue = tonumber(baseStats[statKey] or currentStats[statKey]) or 0
		local previewValue
		if showingAscension then
			-- Use the exact server-side progression formula for the next rank:
			-- direct ascension bonus plus the stronger level-growth coefficient.
			previewValue = tonumber(nextAscensionStats[statKey]) or currentValue
		else
			previewValue = tonumber(nextLevelStats[statKey])
		end
		statPreviewRow(statKey, displayName, currentValue, previewValue)
	end

	local previousExpTitle = left:FindFirstChild("CharacterExpMaterialsTitle")
	if previousExpTitle then previousExpTitle:Destroy() end
	local previousExpRow = left:FindFirstChild("CharacterExpMaterialsRow")
	if previousExpRow then previousExpRow:Destroy() end

	if showingAscension then
		local oldMaterialTitle = left:FindFirstChild("AscensionMaterialsTitle")
		if oldMaterialTitle then oldMaterialTitle:Destroy() end
		local oldMaterialRow = left:FindFirstChild("AscensionMaterialsRow")
		if oldMaterialRow then oldMaterialRow:Destroy() end
		-- Pin the material requirement block directly above the fixed action button,
		-- matching the bottom-anchored ascension layout used by Wuthering Waves.
		local materialsTitle = label(left, "ASCENSION MATERIALS REQUIRED", 11, COLORS.Gold, Enum.Font.GothamBold)
		materialsTitle.Name = "AscensionMaterialsTitle"
		materialsTitle.AnchorPoint = Vector2.new(0, 1)
		materialsTitle.Position = UDim2.new(0, 8, 1, -157)
		materialsTitle.Size = UDim2.new(1, -16, 0, 22)
		materialsTitle.ZIndex = 4
		local materialRow = create("Frame", {
			Name = "AscensionMaterialsRow",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 6, 1, -77),
			Size = UDim2.new(1, -12, 0, 76),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, left)
		local materialEntries = {}
		local flowerKey = (Config.Progression.CharacterFlowers or {})[key] or (key .. "Flower")
		local flowerCount = (Config.Progression.AscensionFlowerCount or {})[nextAscension] or 0
		if flowerCount > 0 then table.insert(materialEntries, {flowerKey, flowerCount, tonumber(inventory[flowerKey]) or 0}) end
		for itemKey, amount in pairs(requirement.Materials or {}) do
			if itemKey ~= flowerKey then table.insert(materialEntries, {itemKey, amount, tonumber(inventory[itemKey]) or 0}) end
		end
		table.sort(materialEntries, function(a, b) return a[1] < b[1] end)
		local availableWidth = left.AbsoluteSize.X - 28
		local slotWidth = math.max(48, math.min(76, math.floor((availableWidth - math.max(0, #materialEntries - 1) * 8) / math.max(#materialEntries, 1))))
		local materialGap = 8
		local materialGroupWidth = #materialEntries * slotWidth + math.max(0, #materialEntries - 1) * materialGap
		local materialStartX = math.max(0, ((left.AbsoluteSize.X - 12) - materialGroupWidth) / 2)
		for index, item in ipairs(materialEntries) do
			local slot = create("Frame", {
				Position = UDim2.new(0, materialStartX + (index - 1) * (slotWidth + materialGap), 0, 0),
				Size = UDim2.fromOffset(slotWidth, 76),
				BackgroundColor3 = Color3.fromRGB(10, 20, 31),
				BackgroundTransparency = 0.20,
				BorderSizePixel = 0,
				ZIndex = 2,
			}, materialRow)
			corner(slot, 3)
			local materialName = label(slot, string.upper(item[1]), 8, COLORS.Text, Enum.Font.GothamBold)
			materialName.Position = UDim2.fromOffset(3, 5)
			materialName.Size = UDim2.new(1, -6, 0, 34)
			materialName.TextWrapped = true
			materialName.TextTruncate = Enum.TextTruncate.AtEnd
			materialName.TextXAlignment = Enum.TextXAlignment.Center
			materialName.ZIndex = 3
			local count = label(slot, tostring(item[3]) .. " / " .. tostring(item[2]), 10, item[3] >= item[2] and Color3.fromRGB(241, 211, 115) or Color3.fromRGB(224, 139, 139), Enum.Font.GothamBold)
			count.AnchorPoint = Vector2.new(0.5, 1)
			count.Position = UDim2.new(0.5, 0, 1, -5)
			count.Size = UDim2.new(1, -4, 0, 18)
			count.TextXAlignment = Enum.TextXAlignment.Center
			count.ZIndex = 3
		end
		local price = label(content, "COST   ◉  " .. formatNumber(requirement.Gold or 0) .. " ORO", 12, COLORS.Text, Enum.Font.GothamBold)
		price.LayoutOrder = 6
		price.Size = UDim2.new(1, -12, 0, 26)
		price.TextXAlignment = Enum.TextXAlignment.Center
		price.ZIndex = 2
		local enoughMaterials = true
		for _, item in ipairs(materialEntries) do if item[3] < item[2] then enoughMaterials = false end end
		local canPay = oro >= (tonumber(requirement.Gold) or 0)
		local requiredLevel = tonumber(caps[ascension + 1]) or level
		upgradeCharacterButton.Text = nextAscension == 6 and "UNLOCK LIMIT BREAK" or "ASCEND CHARACTER"
		-- Keep the button clickable when materials are missing so the feedback
		-- appears directly on the button instead of in a separate note.
		upgradeCharacterButton.Active = level >= requiredLevel and (not enoughMaterials or canPay)
		upgradeCharacterButton.AutoButtonColor = upgradeCharacterButton.Active
		upgradeCharacterButton.BackgroundColor3 = upgradeCharacterButton.Active and Color3.fromRGB(224, 232, 240) or Color3.fromRGB(45, 55, 65)
		upgradeCharacterButton.TextColor3 = upgradeCharacterButton.Active and Color3.fromRGB(8, 15, 23) or COLORS.Muted
		local defaultAscensionButtonText = upgradeCharacterButton.Text
		upgradeOverviewCallback = function()
			if not enoughMaterials then
				upgradeCharacterButton.Text = "NOT ENOUGH MATERIALS"
				upgradeCharacterButton.TextColor3 = Color3.fromRGB(235, 76, 76)
				task.delay(1.6, function()
					if upgradeCharacterButton.Parent and upgradeCharacterButton.Text == "NOT ENOUGH MATERIALS" then
						upgradeCharacterButton.Text = defaultAscensionButtonText
						upgradeCharacterButton.TextColor3 = upgradeCharacterButton.Active and Color3.fromRGB(8, 15, 23) or COLORS.Muted
					end
				end)
				return
			end
			local ok, err = requestAction("AscendCharacter", {Character = key})
			if ok then refreshGrid() renderSection(key) else note("Ascension failed: " .. tostring(err)) end
		end
	else
		-- Level Up is a separate state from Ascend. Remove the pinned
		-- ascension-only material UI so it cannot remain visible after switching.
		local staleAscensionTitle = left:FindFirstChild("AscensionMaterialsTitle")
		if staleAscensionTitle then staleAscensionTitle:Destroy() end
		local staleAscensionRow = left:FindFirstChild("AscensionMaterialsRow")
		if staleAscensionRow then staleAscensionRow:Destroy() end
		if characterExpSelectionKey ~= key then
			characterExpSelection = {CharacterExp500 = 0, CharacterExp1000 = 0, CharacterExp3000 = 0, CharacterExp8000 = 0, CharacterExp20000 = 0}
			characterExpSelectionKey = key
		end
		local expDefinitions = {
			{Key = "CharacterExp500", Name = "500 EXP", EXP = 500, Image = "120124755693014"},
			{Key = "CharacterExp1000", Name = "1,000 EXP", EXP = 1000, Image = "115457885257763"},
			{Key = "CharacterExp3000", Name = "3,000 EXP", EXP = 3000, Image = "78437758888301"},
			{Key = "CharacterExp8000", Name = "8,000 EXP", EXP = 8000, Image = "98027063652076"},
			{Key = "CharacterExp20000", Name = "20,000 EXP", EXP = 20000, Image = "105911600700940"},
		}
		local expConfig = (Config.Progression or {}).ExperiencePerLevel or {}
		local function expRequired(targetLevel)
			return Config.GetExperienceRequired(targetLevel, absoluteMax, expConfig)
		end
		local selectedEXP = 0
		for _, definition in ipairs(expDefinitions) do
			local have = math.max(0, math.floor(tonumber(inventory[definition.Key]) or 0))
			local chosen = math.clamp(math.floor(tonumber(characterExpSelection[definition.Key]) or 0), 0, math.min(have, 99))
			characterExpSelection[definition.Key] = chosen
			selectedEXP += chosen * definition.EXP
		end
		local projectedLevel = level
		local projectedEXP = (tonumber(owned.Experience) or 0) + selectedEXP
		while projectedLevel < levelCap and projectedEXP >= expRequired(projectedLevel) do
			projectedEXP -= expRequired(projectedLevel)
			projectedLevel += 1
		end
		if projectedLevel >= levelCap then projectedEXP = 0 end
		local oroCost = 0
		for targetLevel = level + 1, projectedLevel do
			oroCost += math.floor((tonumber(costs.Base) or 0) + targetLevel * (tonumber(costs.PerLevel) or 0))
		end
		-- Wuthering Waves-style XP selector: tap a bottle to add one;
		-- once a stack has more than one selected, its top-right minus badge removes one.
		local oldExpTitle = left:FindFirstChild("CharacterExpMaterialsTitle")
		if oldExpTitle then oldExpTitle:Destroy() end
		local oldExpRow = left:FindFirstChild("CharacterExpMaterialsRow")
		if oldExpRow then oldExpRow:Destroy() end
		local expTitle = label(left, "SELECT MATERIAL", 12, COLORS.Gold, Enum.Font.GothamBold)
		expTitle.Name = "CharacterExpMaterialsTitle"
		expTitle.AnchorPoint = Vector2.new(0.5, 1)
		expTitle.Position = UDim2.new(0.5, 0, 1, -210)
		expTitle.Size = UDim2.new(1, -16, 0, 20)
		expTitle.TextXAlignment = Enum.TextXAlignment.Center
		expTitle.ZIndex = 4
		local autoSelect = create("TextButton", {
			Name = "CharacterExpAutoSelect",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -182),
			Size = UDim2.new(0.82, 0, 0, 20),
			BackgroundColor3 = Color3.fromRGB(8, 15, 23),
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			Text = "AUTO SELECT",
			TextColor3 = COLORS.Text,
			TextSize = 10,
			Font = Enum.Font.GothamMedium,
			AutoButtonColor = true,
			ZIndex = 4,
		}, left)
		corner(autoSelect, 5)
		stroke(autoSelect, Color3.fromRGB(166, 188, 207), 0.42)
		local expMaterialRow = create("Frame", {
			Name = "CharacterExpMaterialsRow",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -75),
			Size = UDim2.new(1, -18, 0, 96),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, left)
		local expGap = 5
		local expSlotWidth = math.max(38, math.min(54, math.floor((left.AbsoluteSize.X - 18 - expGap * 4) / 5)))
		local expGroupWidth = expSlotWidth * 5 + expGap * 4
		local expStartX = math.max(0, (expMaterialRow.AbsoluteSize.X - expGroupWidth) / 2)
		for index, definition in ipairs(expDefinitions) do
			local have = math.max(0, math.floor(tonumber(inventory[definition.Key]) or 0))
			local chosen = math.clamp(math.floor(tonumber(characterExpSelection[definition.Key]) or 0), 0, math.min(have, 99))
			characterExpSelection[definition.Key] = chosen
			local slot = create("Frame", {
				Name = "CharacterExp_" .. definition.Key,
				Position = UDim2.fromOffset(expStartX + (index - 1) * (expSlotWidth + expGap), 0),
				Size = UDim2.fromOffset(expSlotWidth, 96),
				BackgroundColor3 = Color3.fromRGB(17, 25, 38),
				BackgroundTransparency = 0.08,
				BorderSizePixel = 0,
				ClipsDescendants = false,
				ZIndex = 2,
			}, expMaterialRow)
			corner(slot, 4)
			create("UIStroke", {
				Color = chosen > 0 and COLORS.Gold or Color3.fromRGB(83, 96, 111),
				Transparency = chosen > 0 and 0.12 or 0.45,
				Thickness = chosen > 0 and 1.4 or 1,
			}, slot)
			local bottleImage = create("ImageLabel", {
				Name = "BottleIcon",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 5),
				Size = UDim2.new(1, -6, 0, 54),
				BackgroundTransparency = 1,
				Image = "rbxassetid://" .. definition.Image,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 3,
			}, slot)
			local expValue = label(slot, "+" .. formatNumber(definition.EXP), 8, COLORS.Gold, Enum.Font.GothamBold)
			expValue.Position = UDim2.new(0, 1, 0, 59)
			expValue.Size = UDim2.new(1, -2, 0, 12)
			expValue.TextXAlignment = Enum.TextXAlignment.Center
			expValue.ZIndex = 4
			local amount = label(slot, tostring(chosen) .. "/" .. tostring(have), 8, Color3.fromRGB(241, 211, 115), Enum.Font.GothamBold)
			amount.Position = UDim2.new(0, 1, 1, -17)
			amount.Size = UDim2.new(1, -2, 0, 14)
			amount.TextXAlignment = Enum.TextXAlignment.Center
			amount.ZIndex = 4
			local addItem = create("TextButton", {
				Name = "AddBottle",
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				Active = have > chosen and chosen < 99,
				ZIndex = 5,
			}, slot)
			addItem.Activated:Connect(function()
				if chosen >= math.min(have, 99) then return end
				characterExpSelection[definition.Key] = chosen + 1
				renderSection(key)
			end)
			if chosen > 0 then
				local removeItem = create("TextButton", {
					Name = "RemoveOneBottle",
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, 3, 0, -3),
					Size = UDim2.fromOffset(19, 19),
					BackgroundColor3 = Color3.fromRGB(8, 15, 23),
					BorderSizePixel = 0,
					Text = "−",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14,
					Font = Enum.Font.GothamBold,
					AutoButtonColor = true,
					ZIndex = 8,
				}, slot)
				corner(removeItem, 4)
				stroke(removeItem, Color3.fromRGB(205, 216, 226), 0.35)
				removeItem.Activated:Connect(function()
					characterExpSelection[definition.Key] = math.max(0, chosen - 1)
					renderSection(key)
				end)
			end
		end
		autoSelect.Activated:Connect(function()
			local remainingEXP = math.max(0, (function()
				local total = 0
				for targetLevel = level, levelCap - 1 do total += expRequired(targetLevel) end
				return total - (tonumber(owned.Experience) or 0)
			end)())
			local autoDefinitions = table.clone(expDefinitions)
			table.sort(autoDefinitions, function(a, b) return a.EXP > b.EXP end)
			for _, definition in ipairs(expDefinitions) do characterExpSelection[definition.Key] = 0 end
			for _, definition in ipairs(autoDefinitions) do
				local have = math.max(0, math.floor(tonumber(inventory[definition.Key]) or 0))
				local amount = math.min(have, 99, math.ceil(remainingEXP / definition.EXP))
				characterExpSelection[definition.Key] = amount
				remainingEXP = math.max(0, remainingEXP - amount * definition.EXP)
			end
			renderSection(key)
		end)
		local currentRequired = expRequired(level)
		local currentEXP = tonumber(owned.Experience) or 0
		local expSummary = label(content,
			"EXP  " .. formatNumber(currentEXP) .. " / " .. formatNumber(currentRequired) .. "   +" .. formatNumber(selectedEXP),
			10, COLORS.Muted, Enum.Font.GothamMedium)
		expSummary.LayoutOrder = 9
		expSummary.Size = UDim2.new(1, -12, 0, 22)
		expSummary.TextXAlignment = Enum.TextXAlignment.Center
		expSummary.ZIndex = 2
		local levelPreview = label(content,
			"Lv. " .. tostring(level) .. "  »  Lv. " .. tostring(projectedLevel)
				.. "      ORO  " .. formatNumber(oroCost),
			11, COLORS.Gold, Enum.Font.GothamBold)
		levelPreview.LayoutOrder = 10
		levelPreview.Size = UDim2.new(1, -12, 0, 24)
		levelPreview.TextXAlignment = Enum.TextXAlignment.Center
		levelPreview.ZIndex = 2
		upgradeCharacterButton.Text = selectedEXP > 0 and ("USE EXP  →  LV. " .. tostring(projectedLevel)) or "SELECT EXP BOTTLES"
		upgradeCharacterButton.Active = selectedEXP > 0 and oro >= oroCost
		upgradeCharacterButton.AutoButtonColor = upgradeCharacterButton.Active
		upgradeCharacterButton.BackgroundColor3 = upgradeCharacterButton.Active and Color3.fromRGB(224, 232, 240) or Color3.fromRGB(45, 55, 65)
		upgradeCharacterButton.TextColor3 = upgradeCharacterButton.Active and Color3.fromRGB(8, 15, 23) or COLORS.Muted
		upgradeOverviewCallback = function()
			if selectedEXP <= 0 then return end
			if oro < oroCost then
				note("Not enough Oro for the selected EXP.")
				return
			end
			local ok, err = requestAction("AddCharacterExperience", {Character = key, Materials = characterExpSelection})
			if ok then
				characterExpSelection = {CharacterExp500 = 0, CharacterExp1000 = 0, CharacterExp3000 = 0, CharacterExp8000 = 0, CharacterExp20000 = 0}
				refreshGrid()
				renderSection(key)
			else
				note("EXP upgrade failed: " .. tostring(err))
			end
		end
	end
	local previousBackButton = left:FindFirstChild("UpgradeBackToOverview")
	if previousBackButton then previousBackButton:Destroy() end
	local backToOverview = create("TextButton", {
		Name = "UpgradeBackToOverview",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -3),
		Size = UDim2.new(1, -20, 0, 20),
		BackgroundTransparency = 1,
		Text = "‹  BACK TO OVERVIEW",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 11,
		Font = Enum.Font.GothamBold,
		TextStrokeColor3 = Color3.fromRGB(12, 18, 26),
		TextStrokeTransparency = 0.55,
		AutoButtonColor = false,
		ZIndex = 3,
	}, left)
	backToOverview.Activated:Connect(function()
		overviewPage = "Summary"
		upgradeOverviewCallback = nil
		renderSection(key)
	end)
end

local ROLE_DESCRIPTIONS = {
	["Main DPS"] = "Primary damage dealer. Stays active on the field and provides the largest share of the team's damage.",
	["Sub DPS"] = "Secondary damage dealer. Adds damage through off-field abilities, coordinated attacks or short rotations.",
	["Support"] = "Improves the team's performance through buffs, utility, control or ability-based support.",
	["Sustain"] = "Keeps the team alive through healing, shielding or damage mitigation.",
	["Tank"] = "Absorbs or mitigates incoming damage and protects the rest of the team.",
	["Nuke"] = "Specializes in powerful burst damage during short damage windows.",
	["Farm"] = "Specializes in resource collection or economy generation.",
	["Summon"] = "Deals damage or provides utility through summoned units."
}

local function overviewDotsButton(parent, callback)
	local button = create("TextButton", {
		Size = UDim2.fromOffset(34, 27),
		BackgroundColor3 = Color3.fromRGB(18, 29, 40),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Text = "•••",
		TextColor3 = Color3.fromRGB(196, 211, 224),
		TextSize = 11,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = true,
		ZIndex = 3,
	}, parent or content)
	corner(button, 5)
	stroke(button, Color3.fromRGB(142, 164, 183), 0.78)
	button.MouseButton1Click:Connect(callback)
	return button
end

local function overviewSectionHeader(titleText, callback)
	-- Compact title strip inspired by the reference: a quiet translucent
	-- header band, with the overflow control aligned to its right edge.
	local header = create("Frame", {
		Size = UDim2.new(1, -8, 0, 30),
		BackgroundColor3 = Color3.fromRGB(180, 194, 207),
		BackgroundTransparency = 0.91,
		BorderSizePixel = 0,
	}, content)
	local title = label(header, titleText, 12, Color3.fromRGB(218, 228, 237), Enum.Font.GothamMedium)
	title.Position = UDim2.fromOffset(10, 0)
	title.Size = UDim2.new(1, -48, 1, 0)
	title.TextXAlignment = Enum.TextXAlignment.Left
	local dots = overviewDotsButton(header, callback)
	dots.AnchorPoint = Vector2.new(1, 0.5)
	dots.Position = UDim2.new(1, -4, 0.5, 0)
	return header
end

local function renderCombatRole(key, info)
	openDetailPanel("Combat Style", "RESONATOR ARCHIVE  /  ROLE  •  COMBAT CLASSIFICATION")
	local stats = Config.CharacterStats[key] or {}
	local role = stats.CombatType or info.CombatRole or info.Role or info.CombatType or "UNASSIGNED"
	local roleText = tostring(role)
	local roleDescription = stats.CombatRoleDescription or info.CombatRoleDescription or info.RoleDescription or ROLE_DESCRIPTIONS[roleText]
	sectionLabel("COMBAT STYLE / CLASSIFICATION", COLORS.Text)
	local roleCard = create("Frame", {
		Size = UDim2.new(1, -8, 0, 92),
		BackgroundColor3 = Color3.fromRGB(13, 23, 33),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
	}, content)
	corner(roleCard, 5)
	stroke(roleCard, Color3.fromRGB(142, 164, 183), 0.78)
	local eyebrow = label(roleCard, "ROLE NOMENCLATURE", 8, COLORS.Muted, Enum.Font.GothamBold)
	eyebrow.Position = UDim2.fromOffset(12, 9)
	eyebrow.Size = UDim2.new(1, -24, 0, 14)
	local roleName = label(roleCard, string.upper(roleText), 16, COLORS.Text, Enum.Font.GothamBold)
	roleName.Position = UDim2.fromOffset(12, 25)
	roleName.Size = UDim2.new(1, -24, 0, 23)
	local description = label(roleCard, roleDescription or "No role description has been configured for this Resonator yet.", 9, COLORS.Muted, Enum.Font.Gotham)
	description.Position = UDim2.fromOffset(12, 51)
	description.Size = UDim2.new(1, -24, 0, 32)
	description.TextWrapped = true
	description.TextYAlignment = Enum.TextYAlignment.Top
	actionButton("BACK TO OVERVIEW", function() overviewPage = "Summary" renderSection(key) end, true)
end

local function renderOverview(key, info, owned)
	-- Overview and Weapons share the same left identity column. Remove the
	-- weapon-only ascension row before rebuilding Overview so it can never
	-- remain layered over the character's six ascension stars.
	local weaponStars = left:FindFirstChild("WeaponAscensionStars")
	if weaponStars then weaponStars:Destroy() end
	forteSubskillIndicators.Visible = false
	rarityText.Visible = true
	statusLine.Visible = true

	-- Restore the six real ascension icons whenever Overview is rendered.
	-- Forte indicators have their own objects and can never overwrite these.
	local ascension = owned and math.clamp(math.floor(tonumber(owned.Ascension) or 0), 0, 6) or 0
	for index, star in ipairs(ascensionStarImages) do
		star.Visible = true
		star.Image = index <= ascension
			and "rbxassetid://83079228713200"
			or "rbxassetid://135488461111112"
	end

	local stats = getDisplayStats(key, owned)
	local level = owned and (tonumber(owned.Level) or 1) or 1
	-- Overview always displays progression against the character's absolute
	-- level ceiling. Ascension caps remain temporary gates handled by Upgrade.
	local levelCaps = (Config.Progression or {}).LevelCapByAscension or {20, 40, 60, 80, 100, 120, 140}
	local maxLevel = tonumber(levelCaps[#levelCaps]) or 140
	levelText.RichText = true
	levelText.Text = string.format('<font color="#FFFFFF"><b>Lv. %s</b></font> <font color="#AAB5C1">/ %s</font>', tostring(level), tostring(maxLevel))
	local overallProgress = maxLevel > 1 and math.clamp((level - 1) / (maxLevel - 1), 0, 1) or 1
	levelBar.Size = UDim2.new(overallProgress, 0, 1, 0)
	levelShimmer.Visible = overallProgress > 0.015 and level < maxLevel
	levelBar.BackgroundTransparency = overallProgress <= 0 and 1 or 0
	maxLevelBadge.Visible = owned ~= nil and level >= maxLevel and maxLevelBadge.Image ~= ""
	if overviewPage == "MoreStats" then renderMoreStats(key, owned) return end
	if overviewPage == "Role" then renderCombatRole(key, info) return end
	if overviewPage == "Upgrade" then renderUpgrade(key, owned) return end

	-- Fixed Overview stack: character identity, ascension, level, stats,
	-- More Stats shortcut and Combat Roles. This column never scrolls.
	local keys = {"HP", "ATK", "DEF", "CritRate", "CritDamage", "EnergyRegen"}
	local names = {CritRate = "CRIT. RATE", CritDamage = "CRIT. DMG", EnergyRegen = "ENERGY REGEN"}
	for _, statKey in ipairs(keys) do
		local _, _, total = getStatParts(stats, statKey)
		infoRow(names[statKey] or statKey, total)
	end

	local moreStatsButton = create("TextButton", {
		Name = "MoreStatsButton",
		Size = UDim2.new(1, -4, 0, 27),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = true,
	}, content)
	corner(moreStatsButton, 12)
	create("UIStroke", {
		Name = "MoreStatsBorder",
		Color = Color3.fromRGB(255, 255, 255),
		Transparency = 0.65,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, moreStatsButton)
	local dotsHolder = create("Frame", {
		Name = "DotsHolder",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(30, 14),
		BackgroundTransparency = 1,
	}, moreStatsButton)
	local dotSpecs = {
		{X = 3, Size = 5},
		{X = 12, Size = 8},
		{X = 23, Size = 5},
	}
	for index, spec in ipairs(dotSpecs) do
		local dot = create("Frame", {
			Name = "Dot" .. index,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(spec.X, 7),
			Size = UDim2.fromOffset(spec.Size, spec.Size),
			BackgroundColor3 = Color3.fromRGB(245, 248, 252),
			BorderSizePixel = 0,
		}, dotsHolder)
		corner(dot, spec.Size)
	end
	moreStatsButton.MouseButton1Click:Connect(function()
		overviewPage = "MoreStats"
		renderSection(key)
	end)

	-- Small breathing gap separates Combat Role from the final stat row.
	create("Frame", {
		Name = "CombatRoleTopSpacing",
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundTransparency = 1,
	}, content)
	local roleHeader = overviewSectionHeader("Combat Role", function()
		overviewPage = "Role"
		renderSection(key)
	end)
	roleHeader.Size = UDim2.new(1, -4, 0, 29)
	local role = stats.CombatType or info.CombatRole or info.Role or info.CombatType or "UNASSIGNED"
	local roleStrip = create("Frame", {
		Name = "CombatRoleIcons",
		Size = UDim2.new(1, -4, 0, 43),
		-- Match the exact stat-row surface; only the vertical fade differs.
		BackgroundColor3 = Color3.fromRGB(22, 32, 42),
		BackgroundTransparency = 0.56,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, content)
	corner(roleStrip, 6)
	create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, roleStrip)
	create("UIStroke", {
		Color = Color3.fromRGB(142, 164, 183),
		Transparency = 0.98,
		Thickness = 1,
	}, roleStrip)
	local roleList = type(role) == "table" and role or {role}
	local roleIcons = ((Assets.CharacterUI or {}).RoleIcons or {})
	local roleGlyphs = {
		["Main DPS"] = "⚔", ["Sub DPS"] = "✧", Support = "✦",
		Sustain = "✚", Tank = "⬡", Nuke = "✹", Farm = "◇", Summon = "◈",
	}
	for index, roleName in ipairs(roleList) do
		local normalized = tostring(roleName):gsub("%s+", "")
		local roleButton = create("TextButton", {
			Name = "Role_" .. normalized,
			Position = UDim2.fromOffset(8 + (index - 1) * 49, 3),
			Size = UDim2.fromOffset(39, 36),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
		}, roleStrip)
		local iconId = roleIcons[normalized] or roleIcons[tostring(roleName)] or ""
		local roleIcon = create("ImageLabel", {
			Name = "RoleIcon",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(32, 32),
			BackgroundTransparency = 1,
			Image = Assets.Image(iconId),
			ImageColor3 = Color3.fromRGB(224, 232, 239),
			ScaleType = Enum.ScaleType.Fit,
		}, roleButton)
		if roleIcon.Image == "" then
			local fallback = label(roleButton, roleGlyphs[tostring(roleName)] or "✦", 25, Color3.fromRGB(224, 232, 239), Enum.Font.GothamMedium)
			fallback.Size = UDim2.fromScale(1, 1)
			fallback.TextXAlignment = Enum.TextXAlignment.Center
		end
		roleButton.MouseButton1Click:Connect(function()
			overviewPage = "Role"
			renderSection(key)
		end)
	end

	local isMaxLevel = level >= maxLevel
	upgradeCharacterButton.Text = isMaxLevel and "MAX REACHED" or "SUBIR DE NIVEL"
	upgradeCharacterButton.Visible = true
	upgradeCharacterButton.Active = owned ~= nil and not isMaxLevel
	upgradeCharacterButton.AutoButtonColor = owned ~= nil and not isMaxLevel
	upgradeCharacterButton.BackgroundTransparency = owned ~= nil and (isMaxLevel and 0.16 or 0) or 0.35
	upgradeCharacterButton.BackgroundColor3 = isMaxLevel and Color3.fromRGB(45, 55, 65) or Color3.fromRGB(224, 232, 240)
	upgradeCharacterButton.TextColor3 = owned ~= nil and (isMaxLevel and Color3.fromRGB(205, 216, 226) or Color3.fromRGB(8, 15, 23)) or COLORS.Muted
	
	
end

local selectedWeaponKey = nil
local renderWeapons
local selectedSkillKey = nil
local selectedSubskillIndex = nil
local forteInfoTab = "Info"
local forteLastSelectedIndex = 1
local forteCurrentRotation = nil
local selectedEchoSlot = "Cost4"
local selectedResonanceNode = 1
local selectedSkinKey = nil
local weaponUpgradeTab = "Level"
local weaponExpSelection = {CharacterExp500 = 0, CharacterExp1000 = 0, CharacterExp3000 = 0, CharacterExp8000 = 0, CharacterExp20000 = 0}
local weaponFodderSelection = {}
local weaponMaterialDrawerOpen = false
local weaponOverlayMode = nil

-- Separate weapon Switch / Upgrade workspaces. They replace the data panel
-- without covering the Resonator artwork, and hide the section/character rails.
local weaponOverlay = create("Frame", {
	Name = "WeaponWorkspace",
	Position = UDim2.fromScale(0, 0),
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(3, 8, 16),
	BackgroundTransparency = 1,
	ZIndex = 80,
	BorderSizePixel = 0,
	Active = true,
	Visible = false,
	ZIndex = 110,
}, root)
local weaponOverlayTitle = label(weaponOverlay, "WEAPON", 21, COLORS.Text, Enum.Font.GothamBold)
weaponOverlayTitle.Position = UDim2.new(0.045, 0, 0.035, 0)
weaponOverlayTitle.Size = UDim2.new(0.7, 0, 0, 34)
weaponOverlayTitle.ZIndex = 112
local weaponOverlayClose = create("TextButton", {
	Name = "CloseWeaponWorkspace",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -24, 0, 18),
	Size = UDim2.fromOffset(42, 42),
	BackgroundColor3 = Color3.fromRGB(20, 31, 44),
	BackgroundTransparency = 0.08,
	BorderSizePixel = 0,
	Text = "×",
	TextColor3 = COLORS.Text,
	TextSize = 27,
	Font = Enum.Font.Gotham,
	ZIndex = 113,
}, weaponOverlay)
corner(weaponOverlayClose, 21)
stroke(weaponOverlayClose, Color3.fromRGB(188, 207, 223), 0.65)
local weaponOverlayBody = create("Frame", {
	Name = "WeaponWorkspaceBody",
	Position = UDim2.fromScale(0, 0),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 111,
}, weaponOverlay)

local function weaponProgressFor(weaponKey)
	local info = Assets.GetWeaponInfo(weaponKey) or {}
	local stored = (archiveData.WeaponProgress or {})[weaponKey] or {}
	local level = math.max(1, tonumber(stored.Level) or tonumber(info.StartingLevel) or 1)
	local ascension = math.max(0, tonumber(stored.Ascension) or 0)
	local baseATK = tonumber(stored.BaseATK)
	if not baseATK or baseATK <= 0 then
		baseATK = math.floor((tonumber(info.BaseATK) or 0) + math.max(0, level - 1) * (tonumber(info.ATKPerLevel) or 0))
	end
	local secondary = (tonumber(info.SecondaryStatBase) or 0) + math.max(0, level - 1) * (tonumber(info.SecondaryStatPerLevel) or 0)
	local secondaryValue = stored.SecondaryStatValue
	if secondaryValue == nil or secondaryValue == "" or secondaryValue == "—" then
		secondaryValue = string.format("%.1f%s", secondary * 100, info.SecondaryStatSuffix or "%")
	end
	local caps = ((Config.WeaponProgression or {}).LevelCapByAscension) or {15, 30, 45, 60, 75, 90}
	local maxLevel = tonumber(stored.MaxLevel) or tonumber(caps[math.clamp(ascension, 0, #caps - 1) + 1]) or 15
	return {
		Level = level,
		Ascension = ascension,
		Rank = math.max(1, tonumber(stored.Rank) or tonumber(info.Rank) or 1),
		MaxLevel = maxLevel,
		BaseATK = baseATK,
		SecondaryStatName = stored.SecondaryStatName or info.SecondaryStatName or "—",
		SecondaryStatValue = secondaryValue,
		Experience = tonumber(stored.Experience) or 0,
	}
end

local function weaponLevelCap(ascension)
	local caps = ((Config.WeaponProgression or {}).LevelCapByAscension) or {15,30,45,60,75,90}
	return caps[math.clamp(tonumber(ascension) or 0, 0, #caps - 1) + 1] or 20
end

local function weaponLevelCost(level)
	local costs = ((Config.WeaponProgression or {}).LevelCosts) or {}
	return math.floor((tonumber(costs.Base) or 0) + (level + 1) * (tonumber(costs.PerLevel) or 0))
end

local function weaponButton(parent, textValue, position, size, callback, enabled)
	local isEnabled = enabled ~= false
	local button = create("TextButton", {
		Position = position, Size = size,
		BackgroundColor3 = isEnabled and Color3.fromRGB(225, 232, 239) or Color3.fromRGB(34, 43, 53),
		BackgroundTransparency = isEnabled and 0.02 or 0.25,
		BorderSizePixel = 0, Text = textValue,
		TextColor3 = isEnabled and Color3.fromRGB(8, 15, 23) or COLORS.Muted,
		TextSize = 13, Font = Enum.Font.GothamBold,
		AutoButtonColor = false, Active = isEnabled, Selectable = isEnabled,
		ZIndex = 113,
	}, parent)
	corner(button, 3)
	if isEnabled then
		stroke(button, Color3.fromRGB(255, 232, 177), 0.58)
		local hovering = false
		button.MouseEnter:Connect(function()
			hovering = true
			TweenService:Create(button, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
				BackgroundTransparency = 0.08,
				BackgroundColor3 = Color3.fromRGB(242, 239, 224),
			}):Play()
		end)
		button.MouseLeave:Connect(function()
			hovering = false
			TweenService:Create(button, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
				BackgroundTransparency = 0.02,
				BackgroundColor3 = Color3.fromRGB(225, 232, 239),
			}):Play()
		end)
		button.Activated:Connect(function()
			if callback then callback() end
			if button.Parent then
				local targetTransparency = hovering and 0.08 or 0.02
				TweenService:Create(button, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
					BackgroundTransparency = targetTransparency,
				}):Play()
			end
		end)
	end
	return button
end

local function weaponOverlayText(parent, textValue, position, size, textSize, color, font)
	local item = label(parent, textValue, textSize or 13, color or COLORS.Text, font or Enum.Font.Gotham)
	item.Position = position
	item.Size = size
	item.ZIndex = 113
	item.TextWrapped = true
	item.TextYAlignment = Enum.TextYAlignment.Center
	return item
end

local savedWeaponStagePosition = stage.Position
local savedWeaponStageSize = stage.Size
local savedWeaponStageVisible = stage.Visible
local savedCharacterViewportVisible = characterViewport.Visible
local savedStageArtworkVisible = stageArtwork.Visible
local savedStageBackgroundVisible = stageBackground.Visible
local savedArchiveCloseVisible = close.Visible
local savedOverviewIdentityImage = overviewIdentityBackdrop.Image

local function clearWeaponWorkspace()
	for _, child in ipairs(weaponOverlayBody:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
end

local sectionHeaderTitle, sectionHeaderSubtitle, sectionHeaderIcon, updateSectionHeader
local weaponActionDock = nil

local function prepareWeaponWorkspace(mode, titleText)
	weaponOverlayMode = mode
	local isWeaponSwitch = mode == "Switch"
	if isWeaponSwitch then
		-- Switch is a transparent two-column workspace: weapon details on the
		-- left stats column, inventory on the right character-stage column.
		weaponOverlay.Parent = root
		weaponOverlay.Position = UDim2.fromScale(0, 0)
		weaponOverlay.Size = UDim2.fromScale(1, 1)
		weaponOverlay.BackgroundTransparency = 1
	else
		-- Upgrade/Syntonize keeps its existing full-screen workspace.
		weaponOverlay.Parent = root
		weaponOverlay.Position = UDim2.fromScale(0, 0)
		weaponOverlay.Size = UDim2.fromScale(1, 1)
		weaponOverlay.BackgroundTransparency = 1
	end
	weaponOverlay.Visible = true
	weaponOverlay.Active = true
	weaponOverlayTitle.Text = titleText
	-- Weapon Upgrade/Syntonize reuses the existing WEAPONS section heading
	-- in its original position. The overlay must not draw a second title.
	if mode == "Upgrade" then
		weaponOverlayTitle.Visible = false
		if sectionHeaderTitle then
			sectionHeaderTitle.Text = titleText
		end
		if sectionHeaderSubtitle then
			sectionHeaderSubtitle.Text = "WEAPON PROGRESSION  /  LEVEL & SYNTONIZE"
		end
	else
		-- The Switch title is placed above the inventory on the right column.
		weaponOverlayTitle.Visible = false
		if mode == "Switch" then
			-- The regular archive heading belongs to the Weapons page, not Switch.
			if sectionHeaderIcon then sectionHeaderIcon.Visible = false end
			if sectionHeaderTitle then sectionHeaderTitle.Visible = false end
			if sectionHeaderSubtitle then sectionHeaderSubtitle.Visible = false end
		end
	end
	weaponOverlayTitle.ZIndex = 112
	weaponOverlayClose.Visible = true
	weaponOverlayClose.ZIndex = 113
	close.Visible = false
	weaponOverlayBody.Visible = true
	weaponOverlayBody.ZIndex = 111
	tabs.Visible = false
	grid.Visible = false
	left.Visible = isWeaponSwitch
	sectionContent.Visible = false
	if isWeaponSwitch then
		-- Switch uses a three-part composition: weapon info on the left,
		-- the 3D character preview in the center, and inventory on the right.
		stage.Visible = savedWeaponStageVisible
		characterViewport.Visible = savedCharacterViewportVisible
		modelUnavailable.Visible = false
		statContent.Visible = true
		statContent.ScrollingEnabled = false
		statContent.CanvasPosition = Vector2.new(0, 0)
		-- Switch reuses the exact Weapons archive identity/stat layout; only its
		-- identity artwork changes to the dedicated Switch image.
		-- The Switch artwork replaces the Weapons section artwork in the same
		-- identity slot. Hide any stage-level section artwork so the two images
		-- cannot stack over one another; keep the shared archive backdrop intact.
		overviewIdentityBackdrop.Image = "rbxassetid://132989386456294"
		overviewIdentityBackdrop.Visible = true
		stageArtwork.Image = ""
		stageArtwork.Visible = false
		stageBackground.Image = ""
		stageBackground.Visible = false
	end
	previousCharacter.Visible = false
	nextCharacter.Visible = false
	clearWeaponWorkspace()
end

local function hideWeaponOverlay()
	weaponOverlay.Visible = false
	weaponOverlayMode = nil
	weaponOverlay.Parent = root
	weaponOverlay.Position = UDim2.fromScale(0, 0)
	weaponOverlay.Size = UDim2.fromScale(1, 1)
	weaponOverlay.BackgroundTransparency = 1
	weaponOverlayTitle.Visible = false
	if sectionHeaderIcon then sectionHeaderIcon.Visible = true end
	if sectionHeaderTitle then sectionHeaderTitle.Visible = true end
	if sectionHeaderSubtitle then sectionHeaderSubtitle.Visible = true end
	overviewIdentityBackdrop.Image = savedOverviewIdentityImage
	if updateSectionHeader then updateSectionHeader(activeSection) end
	close.Visible = savedArchiveCloseVisible
	tabs.Visible = true
	grid.Visible = true
	left.Visible = true
	sectionContent.Visible = false
	stage.Position = savedWeaponStagePosition
	stage.Size = savedWeaponStageSize
	stage.Visible = savedWeaponStageVisible
	characterViewport.Visible = savedCharacterViewportVisible
	stageArtwork.Visible = savedStageArtworkVisible
	stageBackground.Visible = savedStageBackgroundVisible
end

local function weaponRarityColor(rarity)
	rarity = tonumber(rarity) or 3
	if rarity >= 5 then return Color3.fromRGB(242, 205, 132) end
	if rarity == 4 then return Color3.fromRGB(190, 164, 226) end
	return Color3.fromRGB(151, 190, 215)
end

local function weaponArtFor(key)
	local art = Assets.GetWeaponArt(key, "Full")
	if art == "" then art = Assets.GetWeaponArt(key, "Artwork") end
	if art == "" then art = Assets.GetWeaponArt(key, "Portrait") end
	if art == "" then art = Assets.GetWeaponArt(key, "Icon") end
	return art
end


local openWeaponSwitch, openWeaponUpgrade

local function createWeaponNavigation(key, activeMode)
	local upgradeNav = create("Frame", {
		Name = "WeaponWorkspaceNavigation",
		Position = UDim2.new(0.002, 28, 0.04, 70),
		Size = UDim2.new(0, 92, 0.92, 0),
		BackgroundTransparency = 1,
		ZIndex = 120,
	}, weaponOverlayBody)
	local navHeight = math.max(1, upgradeNav.AbsoluteSize.Y)
	local startY = math.max(0, (navHeight - 272) * 0.5) + 34
	local function makeTab(name, glyph, offsetY, callback, selected)
		local tab = weaponButton(upgradeNav, glyph, UDim2.fromOffset(-8, startY + offsetY), UDim2.fromOffset(72, 72), callback, true)
		tab.Name = name
		tab.ZIndex = 123
		tab.BackgroundTransparency = selected and 0.10 or 0.48
		tab.BackgroundColor3 = selected and Color3.fromRGB(225, 232, 239) or Color3.fromRGB(18, 29, 40)
		tab.TextColor3 = selected and Color3.fromRGB(8, 15, 23) or COLORS.Text
		return tab
	end
	local switchTab = makeTab("WeaponSwitchTab", "⇄", 0, function()
		openWeaponSwitch(key)
	end, activeMode == "Switch")
	local levelTab = makeTab("WeaponLevelTab", "✦", 100, function()
		weaponUpgradeTab = "Level"
		openWeaponUpgrade(key)
	end, activeMode == "Upgrade" and weaponUpgradeTab == "Level")
	local rankTab = makeTab("WeaponSyntonizeTab", "⚔", 200, function()
		weaponUpgradeTab = "Rank"
		openWeaponUpgrade(key)
	end, activeMode == "Upgrade" and weaponUpgradeTab == "Rank")
	local selectorTrace = create("Frame", {
		Name = "WeaponWorkspaceContinuousTrace",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0, 81, 0, -22),
		Size = UDim2.new(0, 1.5, 1, 44),
		BackgroundColor3 = Color3.fromRGB(245, 248, 255),
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		ZIndex = 121,
	}, upgradeNav)
	create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.16, 0.35),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(0.84, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, selectorTrace)
	local waveParts = {}
	local sampleCount = 300
	for sample = 1, sampleCount do
		local strands = {}
		for strand = 1, 3 do
			local segment = create("Frame", {
				Name = "WeaponWorkspaceWave_" .. sample .. "_" .. strand,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(2, strand == 1 and 2.6 or 1.9),
				BackgroundColor3 = strand == 1 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 231, 174),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 122,
			}, upgradeNav)
			corner(segment, 2)
			strands[strand] = segment
		end
		waveParts[sample] = strands
	end
	local started = os.clock()
	local connection
	connection = RunService.Heartbeat:Connect(function(deltaTime)
		if not upgradeNav.Parent then
			connection:Disconnect()
			return
		end
		local selectedTab = activeMode == "Switch" and switchTab
			or (weaponUpgradeTab == "Rank" and rankTab or levelTab)
		local targetY = selectedTab.Position.Y.Offset + selectedTab.Size.Y.Offset * 0.5
		local height = math.max(1, upgradeNav.AbsoluteSize.Y)
		local elapsed = os.clock() - started
		for sample, strands in ipairs(waveParts) do
			local y1 = ((sample - 1) / sampleCount) * height
			local y2 = (sample / sampleCount) * height
			local centerDistance = math.abs((y1 + y2) * 0.5 - targetY)
			local activation = math.clamp(1 - centerDistance / 82, 0, 1)
			activation = activation * activation * (3 - 2 * activation)
			for strand, segment in ipairs(strands) do
				if segment.Parent then
					local phase = (y1 + y2) * 0.025 - elapsed * (2.0 + strand * 0.31) + strand * 1.4
					local x1 = 81 + (4 + math.sin(y1 * 0.052 - elapsed * 2.1 + strand) * (7 + strand) + strand * 1.5) * activation
					local x2 = 81 + (4 + math.sin(y2 * 0.052 - elapsed * 2.1 + strand) * (7 + strand) + strand * 1.5) * activation
					local dx, dy = x2 - x1, y2 - y1
					segment.Position = UDim2.fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5)
					segment.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + 4, strand == 1 and 2.6 or 1.9)
					segment.Rotation = math.deg(math.atan2(dy, dx))
					segment.BackgroundTransparency = 1 - activation * (strand == 1 and 0.92 or 0.76)
					local shimmer = (math.sin(phase) + 1) * 0.5
					segment.BackgroundColor3 = Color3.fromRGB(221, 170, 91):Lerp(Color3.fromRGB(255, 250, 232), shimmer)
				end
			end
		end
	end)
	return upgradeNav
end

openWeaponSwitch = function(key)
	if not key or not Assets.GetCharacterInfo(key) then return end
	prepareWeaponWorkspace("Switch", "WEAPON SWITCH")
	-- Switch keeps the 3D character preview between the weapon identity
	-- panel and the inventory panel. Only decorative stage artwork is hidden.
	stage.Visible = savedWeaponStageVisible
	characterViewport.Visible = savedCharacterViewportVisible
	modelUnavailable.Visible = false
	stageArtwork.Image = ""
	stageArtwork.Visible = false
	stageBackground.Image = ""
	stageBackground.Visible = false

	local characterInfo = Assets.GetCharacterInfo(key)
	local characterClass = characterInfo and characterInfo.Class
	local weaponKeys = {}
	for weaponKey, count in pairs(archiveData.Weapons or {}) do
		local info = Assets.GetWeaponInfo(weaponKey)
		local compatible = info and (not characterClass or characterClass == "" or not info.Class or info.Class == "" or info.Class == characterClass)
		if (tonumber(count) or 0) > 0 and compatible then
			table.insert(weaponKeys, weaponKey)
		end
	end
	table.sort(weaponKeys, function(a, b)
		local ia, ib = Assets.GetWeaponInfo(a), Assets.GetWeaponInfo(b)
		if (tonumber(ia.Rarity) or 0) == (tonumber(ib.Rarity) or 0) then
			return tostring(ia.Name) < tostring(ib.Name)
		end
		return (tonumber(ia.Rarity) or 0) > (tonumber(ib.Rarity) or 0)
	end)
	local equipped = (ownedInfo(key) or {}).EquippedWeapon
	if not selectedWeaponKey or not table.find(weaponKeys, selectedWeaponKey) then
		selectedWeaponKey = equipped or weaponKeys[1]
	end

	local leftOffset = left.AbsolutePosition - root.AbsolutePosition
	local leftSize = left.AbsoluteSize
	local rightY = leftOffset.Y
	-- Match the inventory panel's width to the weapon-information panel and
	-- anchor it to the far right, leaving the center lane for the 3D preview.
	local inventoryWidth = leftSize.X
	local rightX = root.AbsoluteSize.X - inventoryWidth - math.max(24, leftOffset.X)
	local rightHeight = leftSize.Y
	local previewX = leftOffset.X + leftSize.X + 12
	local previewWidth = math.max(180, rightX - previewX - 12)
	stage.Position = UDim2.fromOffset(previewX, rightY)
	stage.Size = UDim2.fromOffset(previewWidth, rightHeight)
	stage.Visible = savedWeaponStageVisible
	characterViewport.Visible = savedCharacterViewportVisible
	local inventoryPanel = create("Frame", {
		Name = "WeaponInventoryPanel",
		Position = UDim2.fromOffset(rightX, rightY),
		Size = UDim2.fromOffset(inventoryWidth, rightHeight),
		BackgroundColor3 = Color3.fromRGB(8, 15, 25),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0, ZIndex = 112,
	}, weaponOverlayBody)
	corner(inventoryPanel, 5)
	stroke(inventoryPanel, Color3.fromRGB(110, 128, 151), 0.72)
	local switchTitle = weaponOverlayText(inventoryPanel, "WEAPON SWITCH", UDim2.new(0, 24, 0, 20), UDim2.new(1, -48, 0, 34), 22, COLORS.Text, Enum.Font.GothamBold)
	switchTitle.ZIndex = 114
	weaponOverlayText(inventoryPanel, "SELECT A WEAPON", UDim2.new(0, 24, 0, 62), UDim2.new(1, -48, 0, 22), 12, COLORS.Gold, Enum.Font.GothamBold)
	local listPanel = create("ScrollingFrame", {
		Name = "WeaponInventoryGrid",
		Position = UDim2.new(0, 20, 0, 98),
		Size = UDim2.new(1, -40, 1, -118),
		BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 5, ScrollBarImageColor3 = COLORS.Muted,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 113,
	}, inventoryPanel)
	-- Three weapons per row. The inventory remains vertically scrollable,
	-- so additional rows continue below the visible area.
	local columns = 3
	local cardGap = 8
	local rowGap = 10
	local cardWidth = math.max(64, math.floor((inventoryWidth - 40 - cardGap * (columns - 1)) / columns))
	local cardHeight = 174
	local artHeight = 96
	create("UIGridLayout", {
		CellSize = UDim2.fromOffset(cardWidth, cardHeight),
		CellPadding = UDim2.fromOffset(cardGap, rowGap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, listPanel)

	-- A soft bottom fade masks the edge of the scrolling list: cards gently
	-- disappear into the panel and reveal themselves as the player scrolls.
	local inventoryBottomFade = create("Frame", {
		Name = "WeaponInventoryBottomFade",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = Color3.fromRGB(8, 15, 25),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		Selectable = false,
		ZIndex = 120,
	}, inventoryPanel)
	create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.45, 0.55),
			NumberSequenceKeypoint.new(1, 0),
		}),
	}, inventoryBottomFade)

	-- The left column is the live Weapons archive panel, not a second
	-- hand-built approximation. Refresh it with the newly selected weapon.
	if renderWeapons then renderWeapons(key, ownedInfo(key), false) end
	-- Hard-reset the artwork layer after rendering the shared Weapons panel.
	-- Upgrade artwork may survive as a nested ImageLabel, so checking only a
	-- direct child is insufficient. Keep the shared identity image and normal
	-- weapon/stat icons; remove only leftover background/artwork layers.
	for _, descendant in ipairs(left:GetDescendants()) do
		if descendant:IsA("GuiObject") then
			local descendantName = string.lower(descendant.Name)
			local isArtworkLayer = descendantName == "upgradeascensionbackground"
				or string.find(descendantName, "background", 1, true) ~= nil
				or string.find(descendantName, "artwork", 1, true) ~= nil
			if descendant ~= overviewIdentityBackdrop and isArtworkLayer then
				descendant:Destroy()
			end
		end
	end
	-- Switch has exactly one large artwork source: this identity backdrop.
	overviewIdentityBackdrop.Image = "rbxassetid://132989386456294"
	overviewIdentityBackdrop.ImageTransparency = 0
	overviewIdentityBackdrop.Visible = true
	stageArtwork.Image = ""
	stageArtwork.Visible = false
	stageBackground.Image = ""
	stageBackground.Visible = false
	left.Visible = true
	statContent.Visible = true

	local function selectWeapon(weaponKey)
		selectedWeaponKey = weaponKey
		weaponExpSelection = {CharacterExp500=0, CharacterExp1000=0, CharacterExp3000=0, CharacterExp8000=0, CharacterExp20000=0}
		weaponFodderSelection = {}
		if renderWeapons then renderWeapons(key, ownedInfo(key), false) end
		openWeaponSwitch(key)
	end

	for index, weaponKey in ipairs(weaponKeys) do
		local info = Assets.GetWeaponInfo(weaponKey)
		local rarity = tonumber(info.Rarity) or 3
		local card = create("TextButton", {
			Name = "WeaponCard_" .. weaponKey, Text = "",
			BackgroundColor3 = Color3.fromRGB(30, 42, 54), BackgroundTransparency = 0.08,
			BorderSizePixel = 0, LayoutOrder = index, ZIndex = 113,
		}, listPanel)
		corner(card, 3)
		stroke(card, weaponRarityColor(rarity), weaponKey == selectedWeaponKey and 0.08 or 0.58)
		local rarityLine = create("Frame", {
			Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 4),
			BackgroundColor3 = weaponRarityColor(rarity), BorderSizePixel = 0, ZIndex = 114,
		}, card)
		local artSlot = create("Frame", {
			Position = UDim2.new(0.06, 0, 0, 10), Size = UDim2.new(0.88, 0, 0, artHeight),
			BackgroundColor3 = Color3.fromRGB(12, 22, 34), BackgroundTransparency = 0.12,
			BorderSizePixel = 0, ZIndex = 114,
		}, card)
		corner(artSlot, 4)
		local art = weaponArtFor(weaponKey)
		if art ~= "" then
			create("ImageLabel", {
				Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
				Image = art, ScaleType = Enum.ScaleType.Fit, ZIndex = 115,
			}, artSlot)
		else
			-- Never use a multiline weapon name as fake artwork. The actual name
			-- is already displayed in the card's title row beneath the art slot.
			local emblem = label(artSlot, "✦", 46, weaponRarityColor(rarity), Enum.Font.Gotham)
			emblem.Size = UDim2.fromScale(1, 1)
			emblem.TextXAlignment = Enum.TextXAlignment.Center
			emblem.TextYAlignment = Enum.TextYAlignment.Center
			emblem.TextTransparency = 0.55
			emblem.ZIndex = 116
		end
		local progress = weaponProgressFor(weaponKey)
		local rarityText = label(card, string.rep("★", math.clamp(rarity, 1, 5)), 11, weaponRarityColor(rarity), Enum.Font.GothamBold)
		rarityText.Position = UDim2.new(0.06, 0, 0, artHeight + 8)
		rarityText.Size = UDim2.new(0.55, 0, 0, 14)
		rarityText.ZIndex = 115
		local level = label(card, "Lv. " .. tostring(progress.Level), 11, COLORS.Text, Enum.Font.GothamBold)
		level.Position = UDim2.new(0.58, 0, 0, artHeight + 8)
		level.Size = UDim2.new(0.36, 0, 0, 14)
		level.TextXAlignment = Enum.TextXAlignment.Right
		level.ZIndex = 115
		local name = label(card, info.Name or weaponKey, 10, COLORS.Text, Enum.Font.GothamBold)
		name.Position = UDim2.new(0.06, 0, 0, artHeight + 24)
		name.Size = UDim2.new(0.88, 0, 0, 28)
		name.TextWrapped = true
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.ZIndex = 115
		local footer = label(card, weaponKey == equipped and "EQUIPPED" or string.upper(tostring(info.Category or "WEAPON")), 8, weaponKey == equipped and COLORS.Gold or COLORS.Muted, Enum.Font.GothamBold)
		footer.Position = UDim2.new(0.06, 0, 1, -17)
		footer.Size = UDim2.new(0.88, 0, 0, 12)
		footer.TextXAlignment = Enum.TextXAlignment.Left
		footer.ZIndex = 115
		card.Activated:Connect(function() selectWeapon(weaponKey) end)
	end
	if #weaponKeys == 0 then
		weaponOverlayText(inventoryPanel, "NO COMPATIBLE WEAPONS", UDim2.new(0, 24, 0, 112), UDim2.new(1, -48, 0, 32), 13, COLORS.Muted, Enum.Font.GothamBold)
	end
	createWeaponNavigation(key, "Switch")
end

openWeaponUpgrade = function(key)
	if not key or not Assets.GetCharacterInfo(key) then return end
	if not selectedWeaponKey or not Assets.GetWeaponInfo(selectedWeaponKey) then
		local owned = ownedInfo(key)
		selectedWeaponKey = owned and owned.EquippedWeapon
	end
	local weaponKey = selectedWeaponKey
	local info = weaponKey and Assets.GetWeaponInfo(weaponKey)
	prepareWeaponWorkspace("Upgrade", weaponUpgradeTab == "Rank" and "WEAPONS SYNTONIZE" or "WEAPONS UPGRADE")
	stage.Visible = false
	characterViewport.Visible = false
	modelUnavailable.Visible = false
	stageArtwork.Visible = false
	stageBackground.Visible = true

	if not info then
		weaponOverlayText(weaponOverlayBody, "SELECT A WEAPON FIRST", UDim2.new(0.09, 0, 0.16, 0), UDim2.new(0.36, 0, 0, 34), 16, COLORS.Text, Enum.Font.GothamBold)
		createWeaponNavigation(key, "Upgrade")
		return
	end

	local progress = weaponProgressFor(weaponKey)
	local inventory = archiveData.Inventory or {}
	local oro = tonumber((archiveData.Currencies or {}).Oro) or 0
	local cap = weaponLevelCap(progress.Ascension)
	local bottleDefs = {
		{Key="CharacterExp500", Name="500", Value=500, Image="120124755693014"},
		{Key="CharacterExp1000", Name="1K", Value=1000, Image="115457885257763"},
		{Key="CharacterExp3000", Name="3K", Value=3000, Image="78437758888301"},
		{Key="CharacterExp8000", Name="8K", Value=8000, Image="98027063652076"},
		{Key="CharacterExp20000", Name="20K", Value=20000, Image="105911600700940"},
	}
	local function remainingWeaponEXP()
		local total = -(tonumber(progress.Experience) or 0)
		local caps = (Config.WeaponProgression or {}).LevelCapByAscension or {15,30,45,60,75,90}
		local absoluteMax = tonumber(caps[#caps]) or 90
		for level = progress.Level, cap - 1 do
			total += Config.GetExperienceRequired(level, absoluteMax, (Config.WeaponProgression or {}).ExperiencePerLevel or {})
		end
		return math.max(0, total)
	end
	local function isEquippedWeapon(candidate)
		for _, equippedKey in pairs(archiveData.EquippedWeapons or {}) do
			if equippedKey == candidate then return true end
		end
		return false
	end
	local function fodderEXP(candidate)
		local candidateInfo = Assets.GetWeaponInfo(candidate)
		local rarity = tonumber(candidateInfo and candidateInfo.Rarity) or 0
		return rarity == 3 and 3000 or (rarity == 4 and 6000 or 0)
	end
	local function fodderCount(candidate)
		local count = tonumber((archiveData.Weapons or {})[candidate]) or 0
		return math.max(0, count - (isEquippedWeapon(candidate) and 1 or 0))
	end
	local fodderKeys = {}
	for candidate in pairs(archiveData.Weapons or {}) do
		if candidate ~= weaponKey and Assets.GetWeaponInfo(candidate) and fodderCount(candidate) > 0 and fodderEXP(candidate) > 0 then
			table.insert(fodderKeys, candidate)
		end
	end
	table.sort(fodderKeys, function(a,b)
		local ia,ib=Assets.GetWeaponInfo(a),Assets.GetWeaponInfo(b)
		return (tonumber(ia.Rarity) or 0) > (tonumber(ib.Rarity) or 0)
	end)

	-- Use the exact Character Upgrade left-column frame geometry.
	-- Character's left panel is inside Body (offset 28,70), so reproduce that
	-- parent-relative rectangle inside the full-screen weapon workspace.
	local weaponUpgradePanel = create("Frame", {
		Name = "WeaponUpgradeCharacterLayout",
		-- Match the actual Body-relative left panel bounds. This workspace is
		-- full-screen, so compensate for Body's 28x70 inset and 56x92 size loss.
		Position = UDim2.new(0.075, 23.8, 0.025, 67.7),
		Size = UDim2.new(0.225, -12.6, 0.91, -83.72),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		ZIndex = 112,
	}, weaponOverlayBody)
	local weaponIdentityBackdrop = create("ImageLabel", {
		Name = "WeaponUpgradeIdentityBackdrop",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Image = "rbxassetid://137174355477571",
		ScaleType = Enum.ScaleType.Stretch,
		BorderSizePixel = 0,
		ZIndex = 113,
	}, weaponUpgradePanel)
	local function fitWeaponIdentityBackdrop()
		weaponIdentityBackdrop.Size = UDim2.new(1, 0, 0, weaponUpgradePanel.AbsoluteSize.X * 0.6)
	end
	fitWeaponIdentityBackdrop()
	weaponUpgradePanel:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitWeaponIdentityBackdrop)

	local ascension = math.clamp(math.floor(tonumber(progress.Ascension) or 0), 0, 6)
	local weaponCaps = (Config.WeaponProgression or {}).LevelCapByAscension or {15,30,45,60,75,90}
	local absoluteWeaponMax = tonumber(weaponCaps[#weaponCaps]) or 90
	local weaponLevelCap = tonumber(progress.MaxLevel) or weaponLevelCap(ascension)
	local nextAscension = ascension + 1
	local canAscendWeapon = nextAscension <= #weaponCaps
	local showingWeaponAscension = weaponUpgradeTab == "Level" and progress.Level >= weaponLevelCap and canAscendWeapon
	local nextLevelATK = (tonumber(progress.BaseATK) or 0) + (tonumber(info.ATKPerLevel) or 0)
	local secondaryBase = tonumber(info.SecondaryStatBase) or 0
	local secondaryPerLevel = tonumber(info.SecondaryStatPerLevel) or 0
	local secondarySuffix = tostring(info.SecondaryStatSuffix or "%")
	local nextSecondary = string.format("%.1f%s", (secondaryBase + math.max(0, progress.Level) * secondaryPerLevel) * 100, secondarySuffix)
	local imageHeight = weaponUpgradePanel.AbsoluteSize.X * 0.6
	local contentDrop = imageHeight * 0.055
	local identityDrop = imageHeight * 0.12
	local levelDrop = imageHeight * 0.10

	local identity = weaponOverlayText(weaponUpgradePanel, string.upper(info.Name or weaponKey),
		UDim2.fromOffset(8, imageHeight * 0.19 + contentDrop + identityDrop), UDim2.new(1, -16, 0, 54), 38, COLORS.Text, Enum.Font.Oswald)
	identity.TextTruncate = Enum.TextTruncate.AtEnd
	identity.TextWrapped = false
	local rankLabel = weaponOverlayText(weaponUpgradePanel, "ASCENSION RANK  " .. tostring(ascension),
		-- Match the exact identity-row height used by the weapon archive's
		-- rarity/equipped label, placing Ascension Rank above the weapon name.
		UDim2.fromOffset(8, imageHeight * 0.29 + contentDrop), UDim2.new(1, -16, 0, 16), 12, COLORS.Gold, Enum.Font.GothamBold)
	rankLabel.TextXAlignment = Enum.TextXAlignment.Left
	local nextWeaponLevel = showingWeaponAscension
		and (tonumber(weaponCaps[ascension + 2]) or absoluteWeaponMax)
		or math.min(progress.Level + 1, weaponLevelCap)
	local nextWeaponCap = showingWeaponAscension
		and (tonumber(weaponCaps[ascension + 2]) or absoluteWeaponMax)
		or weaponLevelCap
	local levelLabel = weaponOverlayText(weaponUpgradePanel, "",
		UDim2.fromOffset(8, imageHeight * 0.51 + contentDrop + levelDrop), UDim2.new(1, -16, 0, 28), 17, COLORS.Text, Enum.Font.GothamMedium)
	levelLabel.RichText = true
	levelLabel.Text = string.format(
		'<font color="#FFFFFF"><b>%d / %d</b></font> <font color="#AAB5C1">→</font> <font color="#F1D373"><b>%d / %d</b></font>',
		progress.Level, weaponLevelCap, nextWeaponLevel, nextWeaponCap
	)
	local expRequired = Config.GetExperienceRequired(progress.Level, absoluteWeaponMax, (Config.WeaponProgression or {}).ExperiencePerLevel or {})
	local xpLine = weaponOverlayText(weaponUpgradePanel,
		formatNumber(progress.Experience or 0) .. " / " .. formatNumber(expRequired),
		UDim2.fromOffset(8, imageHeight * 0.46 + contentDrop + levelDrop - 19), UDim2.new(1, -16, 0, 18), 10, COLORS.Muted, Enum.Font.GothamMedium)
	xpLine.TextXAlignment = Enum.TextXAlignment.Right
	xpLine.ZIndex = 114
	-- Match the Switch/Weapons archive progression bar: recessed dark track,
	-- pale ivory gradient fill, and the same soft animated shimmer.
	local xpTrack = create("Frame", {
		Name = "WeaponUpgradeXPBarBack",
		Position = UDim2.fromOffset(8, imageHeight * 0.46 + contentDrop + levelDrop),
		Size = UDim2.new(1, -16, 0, 7),
		BackgroundColor3 = Color3.fromRGB(48, 55, 65),
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 114,
	}, weaponUpgradePanel)
	corner(xpTrack, 4)
	stroke(xpTrack, Color3.fromRGB(225, 196, 139), 0.72)
	-- This is the second, recessed inner bar used by Switch's LevelBarBack.
	local xpTrackInset = create("Frame", {
		Name = "WeaponUpgradeXPBarTrack",
		Position = UDim2.fromOffset(2, 1),
		Size = UDim2.new(1, -4, 1, -2),
		BackgroundColor3 = Color3.fromRGB(25, 31, 39),
		BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 114,
	}, xpTrack)
	corner(xpTrackInset, 3)
	local xpFill = create("Frame", {
		Size = UDim2.new(math.clamp((tonumber(progress.Experience) or 0) / math.max(1, expRequired), 0, 1), 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(255, 248, 226),
		BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 115,
	}, xpTrackInset)
	corner(xpFill, 3)
	create("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 247, 222)),
			ColorSequenceKeypoint.new(0.38, Color3.fromRGB(255, 251, 238)),
			ColorSequenceKeypoint.new(0.72, Color3.fromRGB(255, 255, 250)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
		}),
	}, xpFill)
	local xpShimmer = create("Frame", {
		Name = "WeaponUpgradeXPShimmer",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(-0.35, 0, 0.5, 0),
		Size = UDim2.new(0.22, 0, 2.2, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 239),
		BackgroundTransparency = 0.48,
		BorderSizePixel = 0,
		Rotation = 16,
		ZIndex = 116,
	}, xpFill)
	create("UIGradient", {
		Rotation = 0,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.12),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, xpShimmer)
	local xpShimmerTween = TweenService:Create(xpShimmer, TweenInfo.new(2.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 0.4), {
		Position = UDim2.new(1.35, 0, 0.5, 0),
	})
	if (tonumber(progress.Experience) or 0) > 0 then xpShimmerTween:Play() else xpShimmer.Visible = false end

	local weaponStars = create("Frame", {
		Name = "WeaponAscensionStars",
		Position = UDim2.fromOffset(8, imageHeight * 0.72 + contentDrop),
		Size = UDim2.fromOffset(6 * 39, 38), BackgroundTransparency = 1, ZIndex = 83,
	}, weaponUpgradePanel)
	for starIndex = 1, 6 do
		create("ImageLabel", {
			Name = "AscensionStar" .. starIndex,
			Position = UDim2.fromOffset((starIndex - 1) * 39, 0),
			Size = UDim2.fromOffset(38, 38), BackgroundTransparency = 1,
			Image = starIndex <= ascension and "rbxassetid://83079228713200" or "rbxassetid://135488461111112",
			ScaleType = Enum.ScaleType.Fit, ZIndex = 84,
		}, weaponStars)
	end

	-- Same thin blue divider used by the other character sections, directly
	-- below the identity artwork and ascension markers.
	local weaponUpgradeDivider = create("Frame", {
		Name = "WeaponUpgradeSectionDivider",
		Position = UDim2.fromOffset(8, imageHeight - 1),
		Size = UDim2.new(1, -16, 0, 1),
		BackgroundColor3 = COLORS.Line,
		BackgroundTransparency = 0.42,
		BorderSizePixel = 0,
		ZIndex = 82,
	}, weaponUpgradePanel)

	local function weaponPreviewStat(labelText, currentValue, nextValue, y)
		local row = create("Frame", {
			Position = UDim2.fromOffset(6, y), Size = UDim2.new(1, -12, 0, 32),
			BackgroundColor3 = Color3.fromRGB(18,30,43), BackgroundTransparency = 0.58,
			BorderSizePixel = 0, ZIndex = 83,
		}, weaponUpgradePanel)
		local statName = weaponOverlayText(row, labelText, UDim2.new(0, 10, 0, 0), UDim2.new(0.27, -10, 1, 0), 12, Color3.fromRGB(222,230,238), Enum.Font.GothamMedium)
		statName.TextTruncate = Enum.TextTruncate.AtEnd
		local current = weaponOverlayText(row, tostring(currentValue), UDim2.new(0.28, 0, 0, 0), UDim2.new(0.27, -4, 1, 0), 13, COLORS.Text, Enum.Font.GothamBold)
		current.TextXAlignment = Enum.TextXAlignment.Right
		local arrow = weaponOverlayText(row, "»", UDim2.new(0.56, 0, 0, 0), UDim2.new(0.08, 0, 1, 0), 16, COLORS.Muted, Enum.Font.GothamBold)
		arrow.TextXAlignment = Enum.TextXAlignment.Center
		local preview = weaponOverlayText(row, tostring(nextValue), UDim2.new(0.66, 0, 0, 0), UDim2.new(0.32, -5, 1, 0), 13, COLORS.Gold, Enum.Font.GothamBold)
		preview.TextXAlignment = Enum.TextXAlignment.Right
	end
	weaponPreviewStat("BASE ATK", formatNumber(progress.BaseATK), formatNumber(nextLevelATK), imageHeight + 8)
	weaponPreviewStat(progress.SecondaryStatName or info.SecondaryStatName or "SECONDARY", tostring(progress.SecondaryStatValue or "—"), nextSecondary, imageHeight + 46)

	createWeaponNavigation(key, "Upgrade")

	local art = create("ImageLabel", {
		Name="WeaponUpgradeArtwork", AnchorPoint=Vector2.new(0.5,0.5),
		Position=UDim2.new(0.73,0,0.49,0), Size=UDim2.new(0.43,0,0.72,0),
		BackgroundTransparency=1, Image=weaponArtFor(weaponKey),
		ScaleType=Enum.ScaleType.Fit, ZIndex=82,
	}, weaponOverlayBody)

	if weaponUpgradeTab == "Rank" then
		weaponOverlayTitle.Text = "Syntonize"
		weaponOverlayText(weaponUpgradePanel,"Rank "..progress.Rank.."   ✦   Rank "..math.min((tonumber(progress.Rank) or 1)+1,((Config.WeaponProgression or {}).MaxRank or 5)),UDim2.fromOffset(8,imageHeight+8),UDim2.new(1,-16,0,32),20,COLORS.Gold,Enum.Font.GothamBold)
		weaponOverlayText(weaponUpgradePanel,tostring(info.PassiveName or "Weapon Skill"),UDim2.fromOffset(8,imageHeight+48),UDim2.new(1,-16,0,24),14,COLORS.Text,Enum.Font.GothamBold)
		local desc=weaponOverlayText(weaponUpgradePanel,info.Description or "The weapon passive improves with each rank.",UDim2.fromOffset(8,imageHeight+78),UDim2.new(1,-16,0,84),13,COLORS.Muted,Enum.Font.Gotham)
		desc.TextYAlignment=Enum.TextYAlignment.Top
		local ownedCopies=tonumber((archiveData.Weapons or {})[weaponKey]) or 0
		weaponOverlayText(weaponUpgradePanel,"Consumes weapons of the same name",UDim2.fromOffset(8,imageHeight+168),UDim2.new(1,-16,0,24),13,COLORS.Text,Enum.Font.GothamMedium)
		local duplicateSlot=create("Frame",{Position=UDim2.fromOffset(8,imageHeight+198),Size=UDim2.fromOffset(76,112),BackgroundColor3=Color3.fromRGB(55,68,79),BackgroundTransparency=0.28,BorderSizePixel=0,ZIndex=83},weaponUpgradePanel)
		corner(duplicateSlot,3);stroke(duplicateSlot,weaponRarityColor(tonumber(info.Rarity) or 3),0.55)
		create("ImageLabel",{Position=UDim2.new(0.08,0,0.04,0),Size=UDim2.new(0.84,0,0.70,0),BackgroundTransparency=1,Image=Assets.GetWeaponArt(weaponKey,"Icon"),ScaleType=Enum.ScaleType.Fit,ZIndex=84},duplicateSlot)
		weaponOverlayText(duplicateSlot,"+"..math.max(0,ownedCopies-1).." available",UDim2.new(0,0,0.76,0),UDim2.new(1,0,0,22),9,COLORS.Text,Enum.Font.GothamMedium)
		local maxRank=(Config.WeaponProgression or {}).MaxRank or 5
		local syntonizeButton = weaponButton(weaponUpgradePanel,"SYNTONIZE",UDim2.new(0.5,0,1,-27),UDim2.new(1,-20,0,42),function()
			local ok,err=requestAction("RefineWeapon",{Character=key,Weapon=weaponKey})
			if ok then openWeaponUpgrade(key) else weaponOverlayText(weaponOverlayBody,"Could not syntonize: "..tostring(err),UDim2.new(0.095,0,0.83,0),UDim2.new(0.34,0,0,24),10,COLORS.Red) end
		end,ownedCopies>=2 and (tonumber(progress.Rank) or 1)<maxRank)
		syntonizeButton.AnchorPoint = Vector2.new(0.5, 1)
		syntonizeButton.Position = UDim2.new(0.5, 0, 1, -27)
		syntonizeButton.Size = UDim2.new(1, -20, 0, 42)
		return
	end

	if showingWeaponAscension then
		local definition = ((Config.WeaponProgression or {}).AscensionCosts or {})[nextAscension] or {}
		local ironRequired = math.max(0, math.floor(tonumber(definition.Iron) or 0))
		local coreRequired = math.max(0, math.floor(tonumber(definition.WeaponCore) or 0))
		local oroRequired = math.max(0, math.floor(tonumber(definition.Oro) or 0))
		local ironOwned = math.max(0, math.floor(tonumber(inventory.Iron) or 0))
		local coreOwned = math.max(0, math.floor(tonumber(inventory.WeaponCore) or 0))
		local ascensionTitle = weaponOverlayText(weaponUpgradePanel, "ASCENSION MATERIALS REQUIRED", UDim2.new(0,8,1,-184), UDim2.new(1,-16,0,22), 11, COLORS.Gold, Enum.Font.GothamBold)
		ascensionTitle.AnchorPoint = Vector2.new(0,1)
		local materialRow = create("Frame", {
			Name = "WeaponAscensionMaterialsRow", AnchorPoint = Vector2.new(0,1),
			Position = UDim2.new(0,6,1,-96), Size = UDim2.new(1,-12,0,76),
			BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 82,
		}, weaponUpgradePanel)
		local function ascensionMaterialCard(name, owned, required, x)
			local card = create("Frame", {
				Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(72, 76),
				BackgroundColor3 = Color3.fromRGB(10,20,31), BackgroundTransparency = 0.20,
				BorderSizePixel = 0, ZIndex = 83,
			}, materialRow)
			corner(card, 3)
			local itemName = weaponOverlayText(card, string.upper(name), UDim2.new(0,3,0,6), UDim2.new(1,-6,0,35), 9, COLORS.Text, Enum.Font.GothamBold)
			itemName.TextWrapped = true
			itemName.TextXAlignment = Enum.TextXAlignment.Center
			local count = weaponOverlayText(card, tostring(owned) .. " / " .. tostring(required), UDim2.new(0,2,1,-23), UDim2.new(1,-4,0,18), 10, owned >= required and COLORS.Gold or COLORS.Red, Enum.Font.GothamBold)
			count.TextXAlignment = Enum.TextXAlignment.Center
		end
		ascensionMaterialCard("Iron", ironOwned, ironRequired, 0)
		ascensionMaterialCard("Weapon Core", coreOwned, coreRequired, 80)
		local canAfford = (tonumber(oro) or 0) >= oroRequired and ironOwned >= ironRequired and coreOwned >= coreRequired
		-- Match the gold-cost row to the same content position used by Character Ascension.
		local ascensionCost = weaponOverlayText(weaponUpgradePanel, "COST   ◉  " .. formatNumber(oroRequired) .. " ORO", UDim2.fromOffset(8, imageHeight + 106), UDim2.new(1,-16,0,26), 12, COLORS.Text, Enum.Font.GothamBold)
		ascensionCost.TextXAlignment = Enum.TextXAlignment.Center
		local ascendButton = weaponButton(weaponUpgradePanel, "ASCEND WEAPON", UDim2.new(0.5,0,1,-8), UDim2.new(1,-16,0,38), function()
			local ok, err = requestAction("AscendWeapon", {Weapon = weaponKey})
			if ok then
				weaponExpSelection = {CharacterExp500=0,CharacterExp1000=0,CharacterExp3000=0,CharacterExp8000=0,CharacterExp20000=0}
				weaponFodderSelection = {}
				openWeaponUpgrade(key)
			else
				weaponOverlayText(weaponOverlayBody, "ASCENSION FAILED: " .. tostring(err), UDim2.new(0.085,32,0.86,0), UDim2.new(0.205,-13,0,24), 10, COLORS.Red)
			end
		end, canAfford)
		ascendButton.AnchorPoint = Vector2.new(0.5,1)
		return
	end

	local consumptionTitle=weaponOverlayText(weaponUpgradePanel,"SELECT MATERIAL",UDim2.new(0.5,0,1,-198),UDim2.new(1,-16,0,20),12,COLORS.Gold,Enum.Font.GothamBold)
	consumptionTitle.AnchorPoint=Vector2.new(0.5,1)
	consumptionTitle.TextXAlignment=Enum.TextXAlignment.Center
	local function selectedFodderCount(candidate)
		local copies=weaponFodderSelection[candidate]
		local count=0
		if type(copies)=="table" then
			for _,selected in pairs(copies) do if selected==true then count+=1 end end
		elseif type(copies)=="number" then
			count=math.max(0,math.floor(copies))
		end
		return count
	end
	local function recalcChosen()
		local total=0
		for _,def in ipairs(bottleDefs) do total+=(tonumber(weaponExpSelection[def.Key]) or 0)*def.Value end
		for candidate in pairs(weaponFodderSelection) do total+=selectedFodderCount(candidate)*fodderEXP(candidate) end
		return total
	end
	local selectedEXP=recalcChosen()
	local selectedCount=0
	-- Bottles count as one selector item per stack; every weapon copy is independent.
	for _,def in ipairs(bottleDefs) do if (tonumber(weaponExpSelection[def.Key]) or 0)>0 then selectedCount+=1 end end
	for candidate in pairs(weaponFodderSelection) do selectedCount+=selectedFodderCount(candidate) end
	local selectedSummary=create("ScrollingFrame",{Name="WeaponSelectedMaterialCards",AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,1,-75),Size=UDim2.new(1,-16,0,68),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,ScrollBarImageColor3=COLORS.Muted,ScrollingDirection=Enum.ScrollingDirection.X,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.X,ZIndex=84},weaponUpgradePanel)
	local selectedSummaryLayout=create("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=Enum.HorizontalAlignment.Left,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},selectedSummary)
	local function addSelectedSummaryCard(title,image,amount,order)
		local card=create("Frame",{Name="SelectedMaterial_"..tostring(order),Size=UDim2.fromOffset(58,62),BackgroundColor3=Color3.fromRGB(17,25,38),BackgroundTransparency=0.08,BorderSizePixel=0,LayoutOrder=order,ZIndex=85},selectedSummary)
		corner(card,4);stroke(card,COLORS.Gold,0.35)
		create("ImageLabel",{Position=UDim2.new(0.08,0,0.03,0),Size=UDim2.new(0.84,0,0.70,0),BackgroundTransparency=1,Image=image or "",ScaleType=Enum.ScaleType.Fit,ZIndex=86},card)
		local countLabel=weaponOverlayText(card,"×"..tostring(amount),UDim2.new(0,1,1,-19),UDim2.new(1,-2,0,17),10,COLORS.Gold,Enum.Font.GothamBold)
		countLabel.TextXAlignment=Enum.TextXAlignment.Center
	end
	local summaryOrder=0
	for _,def in ipairs(bottleDefs) do
		local amount=tonumber(weaponExpSelection[def.Key]) or 0
		if amount>0 then summaryOrder+=1;addSelectedSummaryCard(def.Name.." EXP","rbxassetid://"..def.Image,amount,summaryOrder) end
	end
	for _,candidate in ipairs(fodderKeys) do
		local selectedCopies=weaponFodderSelection[candidate]
		if type(selectedCopies)=="table" then
			local weaponInfo=Assets.GetWeaponInfo(candidate)
			for copyIndex=1,fodderCount(candidate) do
				if selectedCopies[copyIndex]==true then
					summaryOrder+=1
					addSelectedSummaryCard(weaponInfo.Name or candidate,Assets.GetWeaponArt(candidate,"Icon"),1,summaryOrder)
				end
			end
		end
	end
	if summaryOrder==0 then
		local empty=weaponOverlayText(selectedSummary,"No materials selected",UDim2.new(0,6,0,0),UDim2.new(1,-12,1,0),10,COLORS.Muted,Enum.Font.GothamMedium)
		empty.TextXAlignment=Enum.TextXAlignment.Center
	end
	local selectMaterialsButton=weaponButton(weaponUpgradePanel,"SELECT MATERIALS",UDim2.new(0.02,0,1,-190),UDim2.new(0.47,-6,0,30),function()
		weaponMaterialDrawerOpen=true
		openWeaponUpgrade(key)
	end,true)

	if weaponMaterialDrawerOpen then
		-- Match the Switch inventory container to the exact dimensions of
		-- the weapon information panel: same width, same height, mirrored
		-- horizontal placement, and aligned to the same top edge.
		local infoPanelOffset = weaponUpgradePanel.AbsolutePosition - weaponOverlayBody.AbsolutePosition
		local drawer=create("Frame",{
			Name="WeaponMaterialSelectionDrawer",
			AnchorPoint=Vector2.new(1,0),
			Position=UDim2.new(1,-infoPanelOffset.X,0,infoPanelOffset.Y),
			Size=UDim2.fromOffset(weaponUpgradePanel.AbsoluteSize.X,weaponUpgradePanel.AbsoluteSize.Y),
			BackgroundColor3=Color3.fromRGB(9,18,29),BackgroundTransparency=0.035,
			BorderSizePixel=0,ZIndex=100,
		},weaponOverlayBody)
		stroke(drawer,Color3.fromRGB(190,205,218),0.72)
		weaponOverlayText(drawer,"SELECT MATERIALS",UDim2.new(0.07,0,0.035,0),UDim2.new(0.72,0,0,30),18,COLORS.Text,Enum.Font.GothamBold)
		weaponOverlayText(drawer,"Up to 10 different items; bottle stacks can exceed 10.",UDim2.new(0.07,0,0.075,0),UDim2.new(0.78,0,0,22),11,COLORS.Muted,Enum.Font.GothamMedium)
		weaponButton(drawer,"×",UDim2.new(0.86,0,0.025,0),UDim2.new(0.10,0,0,34),function()
			weaponMaterialDrawerOpen=false
			openWeaponUpgrade(key)
		end,true)
		local grid=create("ScrollingFrame",{
			Name="WeaponMaterialCardGrid",Position=UDim2.new(0.045,0,0.13,0),Size=UDim2.new(0.91,0,0.73,0),
			BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,
			ScrollBarImageColor3=COLORS.Muted,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,
			ScrollingDirection=Enum.ScrollingDirection.Y,
			ZIndex=101,
		},drawer)
		create("UIGridLayout",{
			-- Match the Switch inventory: three weapon/material cards per row,
			-- with as many vertically scrollable rows as the inventory needs.
			CellSize=UDim2.new(0.305,0,0,174),
			CellPadding=UDim2.new(0.035,0,0,10),
			SortOrder=Enum.SortOrder.LayoutOrder,
		},grid)
		local materialBottomFade=create("Frame",{
			Name="WeaponMaterialGridBottomFade",
			AnchorPoint=Vector2.new(0,1),
			Position=UDim2.new(0.045,0,0.86,0),
			Size=UDim2.new(0.91,0,0,38),
			BackgroundColor3=Color3.fromRGB(9,18,29),
			BackgroundTransparency=0,
			BorderSizePixel=0,
			Active=false,Selectable=false,ZIndex=120,
		},drawer)
		create("UIGradient",{
			Rotation=90,
			Transparency=NumberSequence.new({
				NumberSequenceKeypoint.new(0,1),
				NumberSequenceKeypoint.new(0.45,0.55),
				NumberSequenceKeypoint.new(1,0),
			}),
		},materialBottomFade)
		local function addCard(title,image,owned,chosen,order,expValue,onChange,copyIndex,isWeapon)
			local card=create("Frame",{
				Name="MaterialCard_"..tostring(order),BackgroundColor3=Color3.fromRGB(34,49,64),
				BackgroundTransparency=0.12,BorderSizePixel=0,LayoutOrder=order,ZIndex=102,
			},grid)
			local isSelected=isWeapon and chosen==true or (not isWeapon and chosen>0)
			corner(card,5);stroke(card,isSelected and COLORS.Gold or Color3.fromRGB(155,177,194),isSelected and 0.25 or 0.78)
			local art=create("ImageLabel",{
				Name="ItemArtwork",Position=UDim2.new(0.08,0,0.035,0),Size=UDim2.new(0.84,0,0,96),
				BackgroundTransparency=1,Image=image or "",ScaleType=Enum.ScaleType.Fit,ZIndex=103,
			},card)
			local titleLabel=weaponOverlayText(card,title,UDim2.new(0.04,0,0.59,0),UDim2.new(0.92,0,0,24),10,COLORS.Text,Enum.Font.GothamSemibold)
			titleLabel.TextXAlignment=Enum.TextXAlignment.Center
			local ownedLabel=weaponOverlayText(card,isWeapon and ("Copy "..tostring(copyIndex).." / "..tostring(owned)) or ("Owned "..tostring(owned)),UDim2.new(0.04,0,0.77,0),UDim2.new(0.92,0,0,16),9,COLORS.Muted,Enum.Font.GothamMedium)
			ownedLabel.TextXAlignment=Enum.TextXAlignment.Center
			local amountLabel=weaponOverlayText(card,isWeapon and (chosen==true and "SELECTED" or "SELECT") or ("×"..tostring(chosen)),UDim2.new(0.04,0,0.88,0),UDim2.new(0.92,0,0,17),10,COLORS.Gold,Enum.Font.GothamBold)
			amountLabel.TextXAlignment=Enum.TextXAlignment.Center
			if isWeapon then
				local selectCopy=create("TextButton",{
					Name="SelectWeaponCopy",Position=UDim2.fromScale(0,0),Size=UDim2.fromScale(1,1),
					BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=104,
				},card)
				selectCopy.Activated:Connect(function()
					if chosen==true then
						onChange(false)
					elseif selectedCount<10 and recalcChosen()+expValue<=remainingWeaponEXP() then
						onChange(true)
					end
					openWeaponUpgrade(key)
				end)
			else
				local add=weaponButton(card,"+",UDim2.new(0.73,0,0.86,0),UDim2.new(0.22,0,0,22),function()
					local hasRemainingCapacity=recalcChosen()<remainingWeaponEXP()
					if chosen<owned and hasRemainingCapacity and (chosen>0 or selectedCount<10) then
						onChange(math.min(owned,chosen+1))
					end
					openWeaponUpgrade(key)
				end,chosen<owned and recalcChosen()<remainingWeaponEXP() and (chosen>0 or selectedCount<10))
				add.ZIndex=105
				local remove=weaponButton(card,"−",UDim2.new(0.05,0,0.86,0),UDim2.new(0.22,0,0,22),function()
					onChange(math.max(0,chosen-1))
					openWeaponUpgrade(key)
				end,chosen>0)
				remove.ZIndex=105
			end
			if isWeapon and chosen==true then
				local selectedMark=weaponOverlayText(card,"✓",UDim2.new(0.72,0,0.03,0),UDim2.new(0.22,0,0,22),15,COLORS.Gold,Enum.Font.GothamBold)
				selectedMark.TextXAlignment=Enum.TextXAlignment.Center
			end
		end
		for index,def in ipairs(bottleDefs) do
			local have=tonumber(inventory[def.Key]) or 0
			local chosen=math.clamp(math.floor(tonumber(weaponExpSelection[def.Key]) or 0),0,have)
			weaponExpSelection[def.Key]=chosen
			addCard(def.Name.." EXP","rbxassetid://"..def.Image,have,chosen,index,def.Value,function(value) weaponExpSelection[def.Key]=value end,nil,false)
		end
		local fodderCardOrder=5
		for _,candidate in ipairs(fodderKeys) do
			local fodderInfo=Assets.GetWeaponInfo(candidate)
			local have=fodderCount(candidate)
			local selectedCopies=weaponFodderSelection[candidate]
			if type(selectedCopies)~="table" then
				selectedCopies={}
				weaponFodderSelection[candidate]=selectedCopies
			end
			for copyIndex=1,have do
				fodderCardOrder+=1
				local isCopySelected=selectedCopies[copyIndex]==true
				addCard(fodderInfo.Name or candidate,Assets.GetWeaponArt(candidate,"Icon"),have,isCopySelected,fodderCardOrder,fodderEXP(candidate),function(value)
					selectedCopies[copyIndex]=value and true or nil
					if next(selectedCopies)==nil then weaponFodderSelection[candidate]=nil end
				end,copyIndex,true)
			end
		end
		weaponOverlayText(drawer,"Selected: "..tostring(selectedCount).." items     +"..formatNumber(selectedEXP).." EXP",UDim2.new(0.07,0,0.88,0),UDim2.new(0.86,0,0,24),12,COLORS.Gold,Enum.Font.GothamBold)
		weaponButton(drawer,"DONE",UDim2.new(0.07,0,0.925,0),UDim2.new(0.86,0,0,42),function()
			weaponMaterialDrawerOpen=false
			openWeaponUpgrade(key)
		end,true)
	end
	local auto=weaponButton(weaponUpgradePanel,"4-Star and Below",UDim2.new(0.98,0,1,-190),UDim2.new(0.47,-6,0,30),function()
		weaponExpSelection={CharacterExp500=0,CharacterExp1000=0,CharacterExp3000=0,CharacterExp8000=0,CharacterExp20000=0}
		weaponFodderSelection={}
		local remaining=remainingWeaponEXP()
		for _,def in ipairs({bottleDefs[5],bottleDefs[4],bottleDefs[3],bottleDefs[2],bottleDefs[1]}) do
			local amount=math.min(tonumber(inventory[def.Key]) or 0,math.floor(remaining/def.Value))
			weaponExpSelection[def.Key]=amount
			remaining-=amount*def.Value
		end
		local availableItemSlots=10
		for _,def in ipairs(bottleDefs) do
			if (weaponExpSelection[def.Key] or 0)>0 then availableItemSlots-=1 end
		end
		for _,candidate in ipairs(fodderKeys) do
			local exp=fodderEXP(candidate)
			local amount=math.min(fodderCount(candidate),availableItemSlots,math.floor(remaining/exp))
			local selectedCopies={}
			for copyIndex=1,amount do selectedCopies[copyIndex]=true end
			if amount>0 then weaponFodderSelection[candidate]=selectedCopies end
			availableItemSlots-=amount
			remaining-=amount*exp
		end
		openWeaponUpgrade(key)
	end,true)
	auto.AnchorPoint=Vector2.new(1,0);auto.BackgroundColor3=Color3.fromRGB(18,29,40);auto.BackgroundTransparency=0.22;auto.TextColor3=COLORS.Text
	local selectedEXP=recalcChosen()
	local caps=(Config.WeaponProgression or {}).LevelCapByAscension or {15,30,45,60,75,90}
	local absoluteMax=tonumber(caps[#caps]) or 90
	local projectedLevel=progress.Level
	local projectedEXP=(tonumber(progress.Experience) or 0)+selectedEXP
	while projectedLevel<cap and projectedEXP>=Config.GetExperienceRequired(projectedLevel,absoluteMax,(Config.WeaponProgression or {}).ExperiencePerLevel or {}) do
		projectedEXP-=Config.GetExperienceRequired(projectedLevel,absoluteMax,(Config.WeaponProgression or {}).ExperiencePerLevel or {})
		projectedLevel+=1
	end
	local oroCost=0
	for level=progress.Level+1,projectedLevel do oroCost+=weaponLevelCost(level-1) end
	-- Keep EXP and Oro feedback beside the stat preview, matching Characters Upgrade;
	-- do not pin these values beside the bottom action button.
	local currentRequired = Config.GetExperienceRequired(progress.Level, absoluteMax, (Config.WeaponProgression or {}).ExperiencePerLevel or {})
	local expSummary = weaponOverlayText(weaponUpgradePanel,
		"EXP  " .. formatNumber(progress.Experience or 0) .. " / " .. formatNumber(currentRequired) .. "   +" .. formatNumber(selectedEXP),
		UDim2.new(0.5, 0, 1, -248), UDim2.new(1, -16, 0, 18), 10, COLORS.Muted, Enum.Font.GothamMedium)
	expSummary.AnchorPoint = Vector2.new(0.5, 1)
	expSummary.TextXAlignment = Enum.TextXAlignment.Center
	local levelPreview = weaponOverlayText(weaponUpgradePanel,
		"Lv. " .. tostring(progress.Level) .. "  »  Lv. " .. tostring(projectedLevel) .. "      ORO  " .. formatNumber(oroCost),
		UDim2.new(0.5, 0, 1, -224), UDim2.new(1, -16, 0, 20), 11, COLORS.Gold, Enum.Font.GothamBold)
	levelPreview.AnchorPoint = Vector2.new(0.5, 1)
	levelPreview.TextXAlignment = Enum.TextXAlignment.Center
	local selectedMaterials={}
	for _,def in ipairs(bottleDefs) do if (weaponExpSelection[def.Key] or 0)>0 then selectedMaterials[def.Key]=weaponExpSelection[def.Key] end end
	local selectedFodder={}
	for candidate,amount in pairs(weaponFodderSelection) do if amount>0 then selectedFodder[candidate]=amount end end
	local weaponUpgradeActionButton = weaponButton(weaponUpgradePanel,"UPGRADE",UDim2.new(0,10,1,-8),UDim2.new(1,-20,0,46),function()
		local ok,err=requestAction("AddWeaponExperience",{Character=key,Weapon=weaponKey,Materials=selectedMaterials,Weapons=selectedFodder})
		if ok then
			weaponExpSelection={CharacterExp500=0,CharacterExp1000=0,CharacterExp3000=0,CharacterExp8000=0,CharacterExp20000=0}
			weaponFodderSelection={}
			weaponMaterialDrawerOpen=false
			openWeaponUpgrade(key)
		else
			weaponOverlayText(weaponOverlayBody,"Could not upgrade: "..tostring(err),UDim2.new(0.095,0,0.86,0),UDim2.new(0.34,0,0,24),10,COLORS.Red)
		end
	end,selectedEXP>0 and oro>=oroCost)
	-- Match the Character Upgrade action button exactly: 42px tall and
	-- positioned 27px above the bottom edge of the identity panel.
	weaponUpgradeActionButton.AnchorPoint = Vector2.new(0.5, 1)
	weaponUpgradeActionButton.Position = UDim2.new(0.5, 0, 1, -27)
	weaponUpgradeActionButton.Size = UDim2.new(1, -20, 0, 42)
end

weaponOverlayClose.Activated:Connect(function()
	hideWeaponOverlay()
	if selectedKey then renderSection(selectedKey) end
end)

renderWeapons = function(key, owned, showActions)
	-- renderWeapons is called both when entering Switch and when changing the
	-- selected weapon. Remove the previous weapon's rows before rebuilding so
	-- attributes and passive descriptions can never stack or duplicate.
	clearContent()
	if weaponActionDock then
		weaponActionDock:Destroy()
		weaponActionDock = nil
	end
	local equipped = owned and owned.EquippedWeapon
	local weaponKeys = {}
	for weaponKey, count in pairs(archiveData.Weapons or {}) do
		if tonumber(count) and tonumber(count) > 0 and Assets.GetWeaponInfo(weaponKey) then
			table.insert(weaponKeys, weaponKey)
		end
	end
	table.sort(weaponKeys, function(a, b)
		local ia, ib = Assets.GetWeaponInfo(a), Assets.GetWeaponInfo(b)
		if tonumber(ia.Rarity) == tonumber(ib.Rarity) then
			return tostring(ia.Name) < tostring(ib.Name)
		end
		return (tonumber(ia.Rarity) or 0) > (tonumber(ib.Rarity) or 0)
	end)
	if not selectedWeaponKey or not table.find(weaponKeys, selectedWeaponKey) then
		selectedWeaponKey = equipped or weaponKeys[1]
	end

	-- Reuse the Overview identity stack, but replace character-only details
	-- with weapon identity and progression.
	elementName.Visible = false
	elementIcon.Visible = false
	elementIconBase.Visible = false
	ownership.Visible = false
	detailName.Visible = true
	detailMeta.Visible = true
	levelText.Visible = true
	levelBarBack.Visible = true
	-- This divider belongs exclusively to the character Overview layout.
	-- Weapons has its own ascension markers and must not inherit Overview chrome.
	statusLine.Visible = false
	rarityText.Visible = false
	forteSubskillIndicators.Visible = false
	maxLevelBadge.Visible = false

	local oldWeaponStars = left:FindFirstChild("WeaponAscensionStars")
	if oldWeaponStars then oldWeaponStars:Destroy() end
	local weaponStars = create("Frame", {
		Name = "WeaponAscensionStars",
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -16, 0, 40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, left)
	local imageHeight = left.AbsoluteSize.X * 0.6
	local contentDrop = imageHeight * 0.055
	weaponStars.Position = UDim2.fromOffset(8, imageHeight * 0.72 + contentDrop)
	local weaponStarImages = {}
	for index = 1, 6 do
		local star = create("ImageLabel", {
			Name = "AscensionStar" .. index,
			Position = UDim2.fromOffset((index - 1) * 39, 0),
			Size = UDim2.fromOffset(38, 38),
			BackgroundTransparency = 1,
			Image = "rbxassetid://135488461111112",
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 6,
		}, weaponStars)
		weaponStarImages[index] = star
	end

	-- Reserve a fixed action area at the bottom of the Weapons column. The
	-- information above it gets its own space, so long passive descriptions
	-- can never push Switch / Upgrade out of the reference positions.
	local imageHeight = left.AbsoluteSize.X * 0.6
	local actionDockHeight = 46
	local actionDockBottom = 10
	statContent.Position = UDim2.fromOffset(0, imageHeight + 16)
	local reserveActionDock = showActions ~= false
	statContent.Size = UDim2.new(1, 0, 1, -(imageHeight + 16 + (reserveActionDock and actionDockHeight + actionDockBottom or 10)))
	if reserveActionDock then
		weaponActionDock = create("Frame", {
			Name = "WeaponActionDock",
			AnchorPoint = Vector2.new(0, 1),
			-- Match the exact bottom inset and bounds of Overview's Upgrade button.
			Position = UDim2.new(0, 10, 1, -8),
			Size = UDim2.new(1, -20, 0, actionDockHeight),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, left)
	end

	local selectedInfo = selectedWeaponKey and Assets.GetWeaponInfo(selectedWeaponKey)
	local progress = selectedWeaponKey and weaponProgressFor(selectedWeaponKey)
	if selectedInfo and progress then
		local rarity = tonumber(selectedInfo.Rarity) or 3
		local rarityColor = rarity >= 5 and Color3.fromRGB(242, 205, 132)
			or (rarity == 4 and Color3.fromRGB(190, 164, 226) or Color3.fromRGB(151, 190, 215))
		detailName.Text = string.upper(selectedInfo.Name or selectedWeaponKey)
		detailName.TextSize = 38
		detailName.Size = UDim2.new(1, -16, 0, 54)
		detailName.TextWrapped = true
		detailName.TextColor3 = COLORS.Text
		detailMeta.Text = string.format("%d★  •  %s", rarity, equipped == selectedWeaponKey and "EQUIPPED" or "NOT EQUIPPED")
		detailMeta.TextColor3 = rarityColor

		local level = math.max(1, tonumber(progress.Level) or 1)
		local maxLevel = math.max(level, tonumber(progress.MaxLevel) or weaponLevelCap(progress.Ascension))
		-- Weapons archive bar mirrors Characters Overview: show total level
		-- progression toward the absolute weapon level ceiling, not current EXP.
		-- The dedicated Weapon Upgrade screen keeps its separate per-level EXP bar.
		local weaponCaps = (Config.WeaponProgression or {}).LevelCapByAscension or {15,30,45,60,75,90}
		local absoluteWeaponMax = tonumber(weaponCaps[#weaponCaps]) or 90
		local levelProgress = absoluteWeaponMax > 1
			and math.clamp((level - 1) / (absoluteWeaponMax - 1), 0, 1)
			or 1
		levelText.RichText = true
		levelText.Text = string.format('<font color="#FFFFFF"><b>Lv. %d</b></font> <font color="#AAB5C1">/ %d</font>', level, maxLevel)
		levelBar.Size = UDim2.new(levelProgress, 0, 1, 0)
		levelBar.BackgroundTransparency = levelProgress <= 0 and 1 or 0
		levelShimmer.Visible = levelProgress > 0.015 and level < maxLevel
		local ascension = math.clamp(math.floor(tonumber(progress.Ascension) or 0), 0, 6)
		for index, star in ipairs(weaponStarImages) do
			star.Image = index <= ascension
				and "rbxassetid://83079228713200"
				or "rbxassetid://135488461111112"
		end

		local attributesHeader = sectionLabel("WEAPON ATTRIBUTES", COLORS.Text)
		attributesHeader.TextSize = 14
		attributesHeader.Size = UDim2.new(1, -8, 0, 28)

		local function weaponAttributeRow(titleText, valueText)
			-- Match Overview's stat cards exactly: same translucent panel,
			-- subtle border/accent, icon placement, and typography.
			local row = create("Frame", {
				Size = UDim2.new(1, -4, 0, 32),
				BackgroundColor3 = Color3.fromRGB(22, 32, 42),
				BackgroundTransparency = 0.56,
				BorderSizePixel = 0,
			}, content)
			corner(row, 3)
			stroke(row, Color3.fromRGB(142, 164, 183), 0.98)
			local accent = create("Frame", {
				Position = UDim2.fromOffset(0, 6),
				Size = UDim2.new(0, 2, 1, -12),
				BackgroundColor3 = Color3.fromRGB(190, 211, 226),
				BackgroundTransparency = 0.62,
				BorderSizePixel = 0,
			}, row)
			corner(accent, 2)
			create("ImageLabel", {
				Name = "StatIcon",
				Position = UDim2.fromOffset(5, 1),
				Size = UDim2.fromOffset(29, 29),
				BackgroundTransparency = 1,
				Image = Assets.Image(((Assets.CharacterUI or {}).StatIcons or {})[titleText] or ((Assets.CharacterUI or {}).StatIcons or {})[string.upper(titleText)]),
				ScaleType = Enum.ScaleType.Fit,
			}, row)
			local leftText = label(row, titleText, 13, Color3.fromRGB(218, 226, 233), Enum.Font.GothamMedium)
			leftText.Position = UDim2.fromOffset(32, 0)
			leftText.Size = UDim2.new(0.60, -32, 1, 0)
			local rightText = label(row, tostring(valueText), 14, Color3.fromRGB(248, 250, 253), Enum.Font.GothamBold)
			rightText.Position = UDim2.new(0.60, 0, 0, 0)
			rightText.Size = UDim2.new(0.40, -8, 1, 0)
			rightText.TextXAlignment = Enum.TextXAlignment.Right
			return row
		end

		weaponAttributeRow("BASE ATK", formatNumber(progress.BaseATK))
		weaponAttributeRow(progress.SecondaryStatName or selectedInfo.SecondaryStatName or "SECONDARY STAT", progress.SecondaryStatValue or "—")

		local skillHeader = sectionLabel("WEAPON SKILL", COLORS.Gold)
		skillHeader.TextSize = 14
		skillHeader.Size = UDim2.new(1, -8, 0, 28)
		local skillTitle = label(content, "Rank " .. tostring(progress.Rank) .. "  " .. tostring(selectedInfo.PassiveName or "Weapon Passive"), 13, COLORS.Text, Enum.Font.GothamBold)
		skillTitle.Size = UDim2.new(1, -8, 0, 26)
		skillTitle.TextWrapped = true
		local description = label(content, selectedInfo.Description or "", 12, COLORS.Muted, Enum.Font.Gotham)
		description.Size = UDim2.new(1, -8, 0, 0)
		description.AutomaticSize = Enum.AutomaticSize.Y
		description.TextWrapped = true
		description.TextYAlignment = Enum.TextYAlignment.Top

		if reserveActionDock and weaponActionDock then
			-- Keep Switch beside Upgrade in the Weapons archive action dock.
			-- Both actions share the same row and equal button sizing.
			local switchButton = weaponActionButton("SWITCH", "Switch", "⇄", function()
				openWeaponSwitch(key)
			end, true, weaponActionDock)
			switchButton.Position = UDim2.new(0, 0, 0, 0)
			switchButton.Size = UDim2.new(0.5, -4, 0, 46)
			local upgradeButton = weaponActionButton("UPGRADE", "Upgrade", "⚒", function()
				weaponUpgradeTab = "Level"
				openWeaponUpgrade(key)
			end, true, weaponActionDock)
			upgradeButton.Position = UDim2.new(0.5, 4, 0, 0)
			upgradeButton.Size = UDim2.new(0.5, -4, 0, 46)
		end
	else
		if weaponActionDock then
			weaponActionDock.Visible = false
		end
		detailName.Text = "NO WEAPON"
		detailMeta.Text = "EQUIP OR OBTAIN A WEAPON"
		detailName.Visible = true
		detailMeta.Visible = true
		levelText.Visible = false
		levelBarBack.Visible = false
		weaponStars.Visible = false
		note("No weapon is available.")
	end

	-- Keep the character stage clear while browsing equipment.
	stageArtwork.Image = ""
	stageArtwork.Visible = false
	stageBackground.Image = ""
	stageBackground.Visible = false
	characterViewport.Visible = false
	previousCharacter.Visible = false
	nextCharacter.Visible = false
	characterCounter.Visible = false

	for _, child in ipairs(sectionContent:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end
	sectionContent.Visible = false
end

local FORTE_INFO = {
	CounterAttack = {"Counter Attack", "A reactive counter performed after a precisely timed defensive action."},
	Attack1 = {"Basic Attack I", "First stage of the Resonator's normal attack sequence."},
	Attack2 = {"Basic Attack II", "Second stage of the Resonator's normal attack sequence."},
	Attack3 = {"Basic Attack III", "Third stage of the Resonator's normal attack sequence."},
	Attack4 = {"Basic Attack IV", "Fourth stage of the Resonator's normal attack sequence."},
	Attack5 = {"Basic Attack V", "Final stage of the Resonator's normal attack sequence."},
	Ability1 = {"Resonance Skill I", "The Resonator's first signature combat ability."},
	Ability2 = {"Resonance Skill II", "The Resonator's second signature combat ability."},
	Ability3 = {"Resonance Skill III", "The Resonator's third signature combat ability."},
	Ultimate = {"Ultimate", "The Resonator's ultimate ability, unleashed when its energy is ready."},
	Passive = {"Passive", "A passive talent that provides its character-specific effect during combat."},
}

local FORTE_GROUPS = {
	{Name = "BASIC ATTACKS", Subtitle = "NORMAL ATTACK SEQUENCE", Skills = {"Attack1", "Attack2", "Attack3", "Attack4", "Attack5"}},
	{Name = "DEFENSIVE TECHNIQUE", Subtitle = "REACTION / COUNTER", Skills = {"CounterAttack"}},
	{Name = "RESONANCE SKILLS", Subtitle = "ACTIVE ABILITIES", Skills = {"Ability1", "Ability2", "Ability3"}},
	{Name = "ULTIMATE & PASSIVE", Subtitle = "SPECIAL TALENTS", Skills = {"Ultimate", "Passive"}},
}

local function getForteCosts(currentLevel)
	local forte = Config.ForteProgression or {}
	local nextLevel = currentLevel + 1
	local gold = math.max(0, math.floor((tonumber(forte.BaseGoldCost) or 0)
		+ nextLevel * (tonumber(forte.GoldCostPerLevel) or 0)))
	local material = math.max(1, math.floor((tonumber(forte.BaseMaterialCost) or 1)
		+ (nextLevel - 1) * (tonumber(forte.MaterialCostPerLevel) or 0)))
	return gold, material
end

local function getForteEffectLines(characterKey, skillKey, skillLevel)
	local forte = Config.ForteProgression or {}
	local characterEffects = (forte.SkillEffects or {})[characterKey] or {}
	local effect = characterEffects[skillKey]
	local lines = {}
	if type(effect) ~= "table" then return lines end

	-- Effect entries are data-driven: {Name, Base, PerLevel, Suffix}.
	-- This keeps the UI ready for real character-specific combat values
	-- without inventing damage multipliers or stat bonuses.
	for _, entry in ipairs(effect) do
		if type(entry) == "table" and entry.Name and tonumber(entry.Base) then
			local base = tonumber(entry.Base) or 0
			local perLevel = tonumber(entry.PerLevel) or 0
			local suffix = tostring(entry.Suffix or "")
			local current = base + math.max(0, skillLevel - 1) * perLevel
			local nextValue = base + math.max(0, skillLevel) * perLevel
			table.insert(lines, {
				Name = tostring(entry.Name),
				Current = string.format("%.2f%s", current, suffix),
				Next = string.format("%.2f%s", nextValue, suffix),
			})
		end
	end
	return lines
end

local function renderForte(key, owned)
	-- Forte is a reusable character-independent UI. Character-specific names,
	-- descriptions and icons can be supplied later through the character data.
	local skillOrder = {
		"Attack1", "Attack2", "Attack3", "Attack4", "Attack5",
		"CounterAttack", "Ability1", "Ability2", "Ability3", "Ultimate", "Passive",
	}
	-- Default to Attack 1 only when no skill has been selected yet.
	-- Keep the current selection during ordinary Forte re-renders/navigation.
	if not selectedSkillKey then
		selectedSkillKey = "Attack1"
	end
	local skills = owned and owned.Skills or {}
	local characterForte = ((Config.ForteSkills or {})[key]) or {}
	-- Kafka uses her own spider/thread-themed combat symbols.
	-- Other Resonators continue using their existing character-specific icons.
	local kafkaSkillIcons = key == "Kafka" and {
		Attack1 = "rbxassetid://99675315370519",
		Attack2 = "rbxassetid://136716519872225",
		Attack3 = "rbxassetid://128099753075313",
		Attack4 = "rbxassetid://129781650328081",
		Attack5 = "rbxassetid://94691312695001",
		Ability1 = "rbxassetid://123660902905273",
		Ability2 = "rbxassetid://123660902905273",
		Ability3 = "rbxassetid://100621492708675",
		CounterAttack = "rbxassetid://72472819738793",
		Passive = "rbxassetid://70645014938908",
		Ultimate = "rbxassetid://132484137300410",
	} or nil

	local function getSkillInfo(skillKey)
		local custom = characterForte[skillKey]
		local fallback = FORTE_INFO[skillKey] or {skillKey, "Description pending."}
		if type(custom) == "table" then
			return {
				Name = tostring(custom.Name or fallback[1]),
				Description = tostring(custom.Description or fallback[2]),
				Category = tostring(custom.Category or ""),
				Icon = tostring(custom.Icon or ""),
				Subskills = type(custom.Subskills) == "table" and custom.Subskills or {},
			}
		end
		return {Name = fallback[1], Description = fallback[2], Category = "", Icon = "", Subskills = {}}
	end
	local maxLevel = math.clamp(math.floor(tonumber((Config.ForteProgression or {}).MaxLevel) or 16), 1, 16)
	local groupForSkill = {}
	for _, group in ipairs(FORTE_GROUPS) do
		for _, skillKey in ipairs(group.Skills) do groupForSkill[skillKey] = group.Name end
	end

	activeSection = "Forte"
	stageArtwork.Image = ""
	stageArtwork.Visible = false
	stageBackground.Image = ""
	stageBackground.Visible = false
	renderViewport(key)
	-- Until a character rig is registered, keep the center stage clean rather
	-- than showing a missing-model diagnostic over the skill-tree composition.
	modelUnavailable.Visible = false

	-- Keep the archive background and the existing character stage untouched.
	stage.Position = UDim2.new(0.245, 0, 0, 0)
	stage.Size = UDim2.new(0.69, 0, 1, 0)
	stage.ClipsDescendants = false
	left.Visible = true
	left.BackgroundTransparency = 1
	left.Size = UDim2.new(0.225, 0, 0.91, 0)
	for _, item in ipairs({detailName, detailMeta, elementIcon, elementIconBase, elementName, levelText, levelBarBack, rarityText, statusLine, forteSubskillIndicators}) do
		item.Visible = false
	end
	ownership.Visible = false
	upgradeCharacterButton.Visible = false
	statHeader.Visible = false
	statContent.Visible = false
	-- Forte uses the same left identity-artwork column as Overview and Weapons.
	-- Its own name, level and two subskill indicators are populated below.
	overviewIdentityBackdrop.Visible = true
	updateOverviewIdentityLayout()

	sectionContent.Visible = false
	sectionContent.BackgroundTransparency = 0.12
	sectionContent.BackgroundColor3 = Color3.fromRGB(8, 17, 28)
	sectionContent.BorderSizePixel = 0
	-- Place Forte's information panel directly beneath the representative
	-- artwork in the left identity column (the same image that carries the
	-- character name / element / level), not beneath the central 3D stage.
	local forteArtworkHeight = left.AbsoluteSize.X * 0.6
	local fortePanelTop = forteArtworkHeight + 8
	sectionContent.Position = UDim2.new(left.Position.X.Scale, left.Position.X.Offset,
		left.Position.Y.Scale, fortePanelTop)
	sectionContent.Size = UDim2.new(left.Size.X.Scale, left.Size.X.Offset,
		1 - left.Position.Y.Scale, -(fortePanelTop + 12))
	sectionContent.ScrollBarThickness = 0
	local panelStroke = sectionContent:FindFirstChildOfClass("UIStroke")
	if panelStroke then
		panelStroke.Color = Color3.fromRGB(164, 190, 210)
		panelStroke.Transparency = 0.72
	end
	for _, child in ipairs(sectionContent:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end
	for _, child in ipairs(resonanceLayer:GetChildren()) do child:Destroy() end

	local entries = {}
	for _, skillKey in ipairs(skillOrder) do
		table.insert(entries, {Key = skillKey, Group = groupForSkill[skillKey] or "FORTE"})
	end
	local selectedIndex = nil
	for index, entry in ipairs(entries) do
		if entry.Key == selectedSkillKey then
			selectedIndex = index
			break
		end
	end

	-- Reuse the shared identity column so Forte information follows the
	-- exact same artwork alignment as Overview and Weapons.
	local focusedSkillInfo = selectedIndex and getSkillInfo(entries[selectedIndex].Key) or nil
	local focusedSkillLevel = selectedIndex
		and math.clamp(math.floor(tonumber(skills[entries[selectedIndex].Key]) or 1), 1, maxLevel) or 1
	local focusedSubskillStates = selectedIndex
		and ((owned and owned.Subskills and owned.Subskills[entries[selectedIndex].Key]) or {}) or {}
	local function isSubskillActive(subIndex)
		local savedState = focusedSubskillStates[tostring(subIndex)]
		if savedState == nil then savedState = focusedSubskillStates[subIndex] end
		return savedState == true or (type(savedState) == "table" and savedState.Unlocked == true)
	end

	-- The artwork column shows the selected main skill or selected subskill.
	-- Main skills show their Forte rank; subskills show their activation state.
	local isFocusedSubskill = selectedSubskillIndex ~= nil
	local focusedSubskill = isFocusedSubskill and focusedSubskillStates
		and (focusedSubskillStates[tostring(selectedSubskillIndex)] or focusedSubskillStates[selectedSubskillIndex]) or nil
	local subskillIsActive = isFocusedSubskill and isSubskillActive(selectedSubskillIndex) or false
	local focusedSubskillDefinition = isFocusedSubskill and focusedSkillInfo
		and focusedSkillInfo.Subskills[selectedSubskillIndex] or nil
	local focusedDisplayName = isFocusedSubskill
		and tostring((focusedSubskillDefinition and focusedSubskillDefinition.Name) or ("SUBSKILL " .. tostring(selectedSubskillIndex)))
		or tostring(focusedSkillInfo and focusedSkillInfo.Name or entries[selectedIndex or 1].Key)
	local function getForteRank(level)
		if level <= 2 then return 1 end
		if level <= 4 then return 2 end
		if level <= 6 then return 3 end
		if level <= 8 then return 4 end
		if level <= 10 then return 5 end
		if level <= 12 then return 6 end
		if level <= 14 then return 7 end
		return 8
	end
	detailName.Text = string.upper(focusedDisplayName)
	detailName.TextSize = 38
	detailName.Size = UDim2.new(1, -16, 0, 54)
	detailName.Visible = true
	detailMeta.Position = UDim2.fromOffset(8, math.max(0, detailName.Position.Y.Offset - 19))
	detailMeta.Text = isFocusedSubskill and (subskillIsActive and "ACTIVE" or "INACTIVE")
		or ("RANK " .. tostring(getForteRank(focusedSkillLevel)))
	detailMeta.TextColor3 = isFocusedSubskill and (subskillIsActive and COLORS.Green or COLORS.Muted) or COLORS.Gold
	detailMeta.Visible = true
	elementIcon.Visible = false
	elementIconBase.Visible = false
	elementName.Visible = false
	levelText.RichText = true
	if isFocusedSubskill then
		levelText.Text = subskillIsActive
			and '<font color="#FFFFFF"><b>Lv. 1</b></font> <font color="#AAB5C1">/ 1</font>'
			or '<font color="#FFFFFF"><b>Lv. 0</b></font> <font color="#AAB5C1">/ 1</font>'
	else
		levelText.Text = string.format('<font color="#FFFFFF"><b>Lv. %d</b></font> <font color="#AAB5C1">/ %d</font>', focusedSkillLevel, maxLevel)
	end
	levelText.Visible = true
	levelBarBack.Visible = true
	levelBar.Visible = true
	levelShimmer.Visible = not isFocusedSubskill and focusedSkillLevel < maxLevel
	local forteProgress = isFocusedSubskill and (subskillIsActive and 1 or 0)
		or math.clamp(focusedSkillLevel / maxLevel, 0, 1)
	levelBar.Size = UDim2.new(forteProgress, 0, 1, 0)
	levelBar.BackgroundTransparency = forteProgress <= 0 and 1 or 0
	rarityText.Visible = false
	statusLine.Visible = false
	maxLevelBadge.Visible = false
	forteSubskillIndicators.Visible = true
	for subIndex = 1, 2 do
		forteSubskillIndicatorImages[subIndex].Image = isSubskillActive(subIndex)
			and "rbxassetid://88188668939637" or "rbxassetid://93389591005326"
	end
	ownership.Visible = false
	local weaponStars = left:FindFirstChild("WeaponAscensionStars")
	if weaponStars then weaponStars:Destroy() end

	local gold = Color3.fromRGB(238, 207, 151)
	local pale = Color3.fromRGB(232, 239, 246)
	local muted = Color3.fromRGB(153, 174, 192)
	local dim = Color3.fromRGB(93, 119, 140)
	local count = #entries
	local step = (2 * math.pi) / count

	-- Each node is its own GUI object. We tween its position around a wide
	-- ellipse, never rotating a parent frame; text and symbols stay upright.
	local previousRotation = forteCurrentRotation or 0
	local targetRotation = previousRotation
	if selectedIndex then
		local selectedAngle = -math.pi / 2 + (selectedIndex - 1) * step + previousRotation
		local rawDelta = (math.pi / 2) - selectedAngle
		if math.cos(selectedAngle) < -0.0001 then
			while rawDelta > 0 do rawDelta -= 2 * math.pi end
			while rawDelta <= -2 * math.pi do rawDelta += 2 * math.pi end
		else
			while rawDelta < 0 do rawDelta += 2 * math.pi end
			while rawDelta >= 2 * math.pi do rawDelta -= 2 * math.pi end
		end
		targetRotation = previousRotation + rawDelta
	end

	local heading = label(resonanceLayer, "FORTE", 14, pale, Enum.Font.GothamBold)
	heading.Visible = false
	local subtitle = label(resonanceLayer, "SKILL TREE  /  RESONANCE TALENTS", 8, muted, Enum.Font.GothamMedium)
	subtitle.Visible = false

	local instruction = label(resonanceLayer, selectedIndex and "SELECT ANOTHER NODE TO CHANGE THE FOCUS" or "SELECT A NODE TO VIEW ITS DESCRIPTION", 8, muted, Enum.Font.GothamMedium)
	instruction.AnchorPoint = Vector2.new(0.5, 0)
	instruction.Position = UDim2.new(0.49, 0, 0.105, 0)
	instruction.Size = UDim2.new(0.62, 0, 0, 18)
	instruction.TextXAlignment = Enum.TextXAlignment.Center
	instruction.ZIndex = 40

	local nodeLayer = create("Frame", {
		Name = "ForteNodeLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 20,
	}, resonanceLayer)

	local nodeButtons = {}
	local ellipseX, ellipseY = 0.365, 0.18
	local centerX, centerY = 0.49, 0.625
	local tweenInfo = TweenInfo.new(0.68, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	local function nodePosition(index, rotation)
		local angle = -math.pi / 2 + (index - 1) * step + rotation
		local localX = math.cos(angle) * ellipseX
		local localY = math.sin(angle) * ellipseY
		return UDim2.fromScale(centerX + localX, centerY + localY)
	end

	for index, entry in ipairs(entries) do
		local level = math.clamp(math.floor(tonumber(skills[entry.Key]) or 1), 1, maxLevel)
		local isSelected = index == selectedIndex
		local isUnlocked = level > 1
		local info = getSkillInfo(entry.Key)
		local startPosition = nodePosition(index, previousRotation)
		local finalPosition = nodePosition(index, targetRotation)

		local node = create("TextButton", {
			Name = "ForteNode_" .. entry.Key,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = startPosition,
			Size = UDim2.fromOffset(isSelected and 246 or 174, isSelected and 246 or 174),
			BackgroundColor3 = isSelected and Color3.fromRGB(61, 53, 37)
				or (isUnlocked and Color3.fromRGB(23, 48, 43) or Color3.fromRGB(13, 27, 42)),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Active = true,
			Selectable = true,
			ZIndex = isSelected and 35 or 30,
		}, nodeLayer)
		-- The node artwork itself defines the silhouette; no circular mask or frame.
		local forteUI = Assets.ForteUI or {}
		local unselectedNodeImage = "rbxassetid://126591112345490"
		local selectedNodeImage = "rbxassetid://89753847528224"
		local baseImage = create("ImageLabel", {
			Name = "ForteNodeArtwork",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = isSelected and selectedNodeImage or unselectedNodeImage,
			ImageTransparency = 0,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 36,
		}, node)
		local skillIconId = (kafkaSkillIcons and kafkaSkillIcons[entry.Key])
			or (forteUI.SkillIcons and forteUI.SkillIcons[entry.Key]) or info.Icon or ""
		local skillImageId = Assets.Image(skillIconId)
		local skillImage = create("ImageLabel", {
			Name = "SkillArtwork",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(kafkaSkillIcons and 0.75 or 0.84, kafkaSkillIcons and 0.75 or 0.84),
			BackgroundTransparency = 1,
			Image = skillImageId,
			ImageColor3 = Color3.fromRGB(133, 118, 93),
			ImageTransparency = skillImageId ~= "" and 0 or 1,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 37,
		}, node)

		local glyph = label(node, isSelected and "✦" or "◇", isSelected and 60 or 48,
			isSelected and gold or (isUnlocked and Color3.fromRGB(181, 225, 201) or pale), Enum.Font.GothamMedium)
		glyph.Size = UDim2.fromScale(1, 1)
		glyph.TextXAlignment = Enum.TextXAlignment.Center
		glyph.ZIndex = 38
		glyph.Visible = false
		local nodePips = {}

		-- Universal markers appear below every unselected Forte node only.
		-- The selected skill intentionally has no markers beneath it.
		if not isSelected then
			local saved = (owned and owned.Subskills and owned.Subskills[entry.Key]) or {}
			for subIndex = 1, 2 do
				local savedState = saved[tostring(subIndex)]
				if savedState == nil then savedState = saved[subIndex] end
				local isSubskillActive = savedState == true or (type(savedState) == "table" and savedState.Unlocked == true)
				local marker = create("ImageLabel", {
					Name = "SubskillState_" .. tostring(subIndex),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, subIndex == 1 and -17 or 17, 1, 5),
					Size = UDim2.fromOffset(27, 27),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Image = isSubskillActive and "rbxassetid://88188668939637" or "rbxassetid://93389591005326",
					ImageTransparency = 0,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 39,
				}, node)
				table.insert(nodePips, {Image = marker, Index = subIndex, Active = isSubskillActive})
			end
		end

		local initialAngle = -math.pi / 2 + (index - 1) * step + previousRotation
		local initialDepth = math.sin(initialAngle)
		local initialVisibility = isSelected and 1 or math.clamp((initialDepth + 0.10) / 0.20, 0, 1)
		local initialSize = (isSelected and 164 or (76 + math.floor(math.max(0, initialDepth) * 40))) * 1.5
		node.Size = UDim2.fromOffset(initialSize, initialSize)
		node.BackgroundTransparency = 1
		node.Active = initialVisibility > 0.12
		glyph.TextTransparency = 1
		baseImage.ImageTransparency = 1 - initialVisibility
		skillImage.ImageTransparency = skillImageId ~= "" and (1 - initialVisibility) or 1
		for _, pip in ipairs(nodePips) do
			pip.Image.ImageTransparency = 1 - initialVisibility
		end

		-- Allow every visible Forte node to be selected directly. The previous
		-- carousel only moved through the arrow controls and never connected
		-- the node buttons to the skill-selection state.
		node.Activated:Connect(function()
			-- Clicking the focused main skill while a subskill is open
			-- returns to the main skill details instead of doing nothing.
			if index == selectedIndex then
				if selectedSubskillIndex ~= nil then
					selectedSubskillIndex = nil
					renderSection(key)
				end
				return
			end
			selectedSkillKey = entry.Key
			selectedSubskillIndex = nil
			renderSection(key)
		end)

		table.insert(nodeButtons, {
			Button = node, Glyph = glyph, BaseImage = baseImage, SkillImage = skillImage,
			Pips = nodePips, Index = index,
		})
	end

	local orbitValue = Instance.new("NumberValue")
	orbitValue.Value = previousRotation
	local orbitConnection = orbitValue.Changed:Connect(function(angle)
		forteCurrentRotation = angle
		for _, item in ipairs(nodeButtons) do
			local position = nodePosition(item.Index, angle)
			local nodeAngle = -math.pi / 2 + (item.Index - 1) * step + angle
			local depthY = math.sin(nodeAngle)
			local isFocused = item.Index == selectedIndex
			-- The rear half fades behind the character; front nodes grow as they approach the viewer.
			local visibility = isFocused and 1 or math.clamp((depthY + 0.10) / 0.20, 0, 1)
			local nodeSize = (isFocused and 164 or (76 + math.floor(math.max(0, depthY) * 40))) * 1.5
			item.Button.Position = position
			item.Button.Size = UDim2.fromOffset(nodeSize, nodeSize)
			-- The node artwork is the visual surface. Never restore the
			-- old placeholder circle, outline, or center glyph during orbit updates.
			item.Button.BackgroundTransparency = 1
			item.Button.Active = visibility > 0.12
			item.Glyph.TextTransparency = 1
			local desiredNodeImage = isFocused and "rbxassetid://89753847528224" or "rbxassetid://126591112345490"
			if item.BaseImage.Image ~= desiredNodeImage then
				-- Swap the node skin immediately while the orbit is moving;
				-- a very short crossfade keeps the state change visually clean.
				item.BaseImage.ImageTransparency = 1
				item.BaseImage.Image = desiredNodeImage
				TweenService:Create(item.BaseImage, TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					ImageTransparency = 1 - visibility,
				}):Play()
			else
				item.BaseImage.ImageTransparency = 1 - visibility
			end
			item.BaseImage.ImageColor3 = Color3.new(1, 1, 1)
			item.SkillImage.ImageColor3 = Color3.fromRGB(133, 118, 93)
			item.SkillImage.ImageTransparency = item.SkillImage.Image ~= "" and (1 - visibility) or 1
			for _, pip in ipairs(item.Pips) do
				pip.Image.ImageTransparency = 1 - visibility
			end
		end
	end)
	local orbitFinished = false
	local orbitTween = TweenService:Create(orbitValue, tweenInfo, {Value = targetRotation})
	orbitTween:Play()
	orbitTween.Completed:Connect(function()
		orbitFinished = true
		forteCurrentRotation = targetRotation
		orbitConnection:Disconnect()
		orbitValue:Destroy()
	end)

	-- Direction controls let players step through the skill tree without
	-- needing to hit a small node. They remain available in either state.
	local function moveSelection(direction)
		local current = selectedIndex or (direction > 0 and 0 or 1)
		local nextIndex = ((current - 1 + direction) % count) + 1
		selectedSkillKey = entries[nextIndex].Key
		selectedSubskillIndex = nil
		renderSection(key)
	end

	local forteArrowImage = "rbxassetid://120534339969952"
	local forteLeftArrowImage = "rbxassetid://121051612221198"

	local previous = create("ImageButton", {
		Name = "FortePreviousNode",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.065, 0, 0.64, 0),
		Size = UDim2.fromOffset(68, 68),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = forteLeftArrowImage,
		ImageColor3 = pale,
		ImageTransparency = 0,
		ScaleType = Enum.ScaleType.Fit,
		AutoButtonColor = false,
		ZIndex = 42,
	}, resonanceLayer)
	-- Arrow directions are intentionally inverted to match the visual artwork.
	previous.Activated:Connect(function() moveSelection(1) end)

	local nextButton = create("ImageButton", {
		Name = "ForteNextNode",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.915, 0, 0.64, 0),
		Size = UDim2.fromOffset(68, 68),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = forteArrowImage,
		ImageColor3 = pale,
		ImageTransparency = 0,
		ScaleType = Enum.ScaleType.Fit,
		AutoButtonColor = false,
		ZIndex = 42,
	}, resonanceLayer)
	
nextButton.Activated:Connect(function() moveSelection(-1) end)

	-- Subtle pointer feedback: enlarge on hover, compress on click, then
	-- return smoothly to the hovered/default size without changing placement.
	local function addArrowFeedback(arrow)
		local hovered = false
		local activeTween
		local clickSequence = 0

		local function animateSize(size, duration, easingStyle)
			if activeTween then
				activeTween:Cancel()
				activeTween = nil
			end
			activeTween = TweenService:Create(arrow, TweenInfo.new(
				duration, easingStyle or Enum.EasingStyle.Quad, Enum.EasingDirection.Out
			), {Size = UDim2.fromOffset(size, size)})
			activeTween:Play()
		end

		arrow.MouseEnter:Connect(function()
			hovered = true
			clickSequence += 1
			animateSize(78, 0.16)
		end)

		arrow.MouseLeave:Connect(function()
			hovered = false
			clickSequence += 1
			animateSize(68, 0.16)
		end)

		arrow.Activated:Connect(function()
			clickSequence += 1
			local thisClick = clickSequence
			animateSize(58, 0.07, Enum.EasingStyle.Quad)

			task.delay(0.08, function()
				-- Ignore callbacks from older clicks or pointer transitions.
				if not arrow.Parent or thisClick ~= clickSequence then return end
				hovered = true
				animateSize(78, 0.18, Enum.EasingStyle.Back)
			end)
		end)
	end

	addArrowFeedback(previous)
	addArrowFeedback(nextButton)

	if selectedIndex then
		local entry = entries[selectedIndex]
		local info = getSkillInfo(entry.Key)
		local currentLevel = math.clamp(math.floor(tonumber(skills[entry.Key]) or 1), 1, maxLevel)
		local nextLevel = math.min(maxLevel, currentLevel + 1)
		local forteConfig = Config.ForteProgression or {}
		local element = (Assets.CharacterInfo[key] or {}).Element
		local materialKey = (forteConfig.ElementMaterials or {})[element]
		local materialInfo = materialKey and ((Assets.ForteMaterials or {})[materialKey] or (Assets.InventoryItems or {})[materialKey]) or nil
		local materialName = materialInfo and materialInfo.Name or tostring(materialKey or "Forte material not configured")
		local inventory = archiveData.Inventory or {}
		local materialOwned = materialKey and (tonumber(inventory[materialKey]) or 0) or 0
		local goldCost = currentLevel < maxLevel and math.max(0, math.floor(
			(tonumber(forteConfig.BaseGoldCost) or 0) + nextLevel * (tonumber(forteConfig.GoldCostPerLevel) or 0))) or 0
		local materialCost = currentLevel < maxLevel and math.max(1, math.floor(
			(tonumber(forteConfig.BaseMaterialCost) or 1) + (nextLevel - 1) * (tonumber(forteConfig.MaterialCostPerLevel) or 0))) or 0
		local goldOwned = tonumber((archiveData.Currencies or {}).Oro) or 0
		local effects = getForteEffectLines(key, entry.Key, currentLevel)

		sectionContent.Visible = true
		-- The tabs are the first content in this panel. Do not render the
		-- duplicate skill title/category/level/description above them.

		local subskillStates = (owned and owned.Subskills and owned.Subskills[entry.Key]) or {}
		local subskillUnlocks = forteConfig.SubskillUnlocks or {}
		local subskillNodes = {}
		for subIndex = 1, 2 do
			local definition = info.Subskills[subIndex] or {}
			local unlock = subskillUnlocks[subIndex] or {}
			local requiredLevel = math.floor(tonumber(unlock.RequiredSkillLevel) or (subIndex == 1 and 5 or 10))
			local materialCount = math.max(1, math.floor(tonumber(unlock.MaterialCount) or subIndex))
			table.insert(subskillNodes, {
				Index = subIndex, Definition = definition, RequiredLevel = requiredLevel,
				MaterialCount = materialCount,
				Unlocked = subskillStates[tostring(subIndex)] == true or subskillStates[subIndex] == true
					or (type(subskillStates[tostring(subIndex)]) == "table" and subskillStates[tostring(subIndex)].Unlocked == true)
					or (type(subskillStates[subIndex]) == "table" and subskillStates[subIndex].Unlocked == true),
				MaterialOwned = materialKey and (tonumber(inventory[materialKey]) or 0) or 0,
			})
		end

		-- Two subskill nodes unfold vertically above the selected Forte node.
		local focusedPosition = nodePosition(selectedIndex, targetRotation)
		local branchX, branchY = focusedPosition.X.Scale, focusedPosition.Y.Scale

		-- Two independent connector segments: main skill -> Subskill 1 -> Subskill 2.
		-- Each segment keeps its center line; unlocked subskills additionally reveal inner/outer glow.
		local connectorSegments = {
			{ Name = "MainToSubskill1", StartOffset = 0, Length = 221, Data = subskillNodes[1] },
			{ Name = "Subskill1ToSubskill2", StartOffset = -221, Length = 169, Data = subskillNodes[2] },
		}
		local connectorTween = TweenInfo.new(1.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local connectorWaveParts = {}

		for segmentIndex, segment in ipairs(connectorSegments) do
			local segmentUnlocked = segment.Data and segment.Data.Unlocked == true
			local segmentPosition = UDim2.new(branchX, 0, branchY, segment.StartOffset)
			local segmentHeight = selectedSubskillIndex and segment.Length or 0
			local outerGlow = create("Frame", {
				Name = "ForteSubskillConnectorOuter_" .. segment.Name,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = segmentPosition,
				Size = UDim2.fromOffset(10, segmentHeight),
				BackgroundColor3 = Color3.fromRGB(214, 231, 255),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 25,
			}, nodeLayer)
			local innerGlow = create("Frame", {
				Name = "ForteSubskillConnectorInner_" .. segment.Name,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = segmentPosition,
				Size = UDim2.fromOffset(5, segmentHeight),
				BackgroundColor3 = Color3.fromRGB(225, 237, 255),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 26,
			}, nodeLayer)
			local centerLine = create("Frame", {
				Name = "ForteSubskillConnectorCenter_" .. segment.Name,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = segmentPosition,
				Size = UDim2.fromOffset(2, segmentHeight),
				BackgroundColor3 = Color3.fromRGB(235, 242, 255),
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
				ZIndex = 27,
			}, nodeLayer)

			local waveColor = segmentUnlocked
				and Color3.fromRGB(255, 240, 190)
				or Color3.fromRGB(222, 207, 180)
			-- Keep the Forte stroke at a stable two-pixel sampling interval; denser rotated UI quads create sub-pixel aliasing.
			local connectorWaveSamples = math.max(72, math.ceil(segment.Length / 2.0))
			local segmentWaveParts = {}
			for waveIndex = 1, connectorWaveSamples do
				local progress = (waveIndex - 0.5) / connectorWaveSamples
				local wavePart = create("Frame", {
					Name = "ForteSubskillEnergyWave_" .. segment.Name .. "_" .. tostring(waveIndex),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = segmentPosition,
					Size = UDim2.fromOffset(2.6, 5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = (segmentUnlocked and selectedSubskillIndex) and 0.22 or 1,
					BorderSizePixel = 0,
					ZIndex = 27,
				}, nodeLayer)
				corner(wavePart, 3)
				local fineWavePart = create("Frame", {
					Name = "ForteSubskillEnergyWaveFine_" .. segment.Name .. "_" .. tostring(waveIndex),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = segmentPosition,
					Size = UDim2.fromOffset(1.9, 5),
					BackgroundColor3 = waveColor,
					BackgroundTransparency = (segmentUnlocked and selectedSubskillIndex) and 0.34 or 1,
					BorderSizePixel = 0,
					ZIndex = 27,
				}, nodeLayer)
				corner(fineWavePart, 2)
				local irregularWavePart = create("Frame", {
					Name = "ForteSubskillEnergyWaveIrregular_" .. segment.Name .. "_" .. tostring(waveIndex),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = segmentPosition,
					Size = UDim2.fromOffset(1.9, 5),
					BackgroundColor3 = waveColor,
					BackgroundTransparency = (segmentUnlocked and selectedSubskillIndex) and 0.42 or 1,
					BorderSizePixel = 0,
					ZIndex = 27,
				}, nodeLayer)
				corner(irregularWavePart, 2)
				local waveData = {
					Object = wavePart,
					FineObject = fineWavePart,
					IrregularObject = irregularWavePart,
					Progress = progress,
					Index = waveIndex,
					Length = segment.Length,
					StartOffset = segment.StartOffset,
					Phase = (segmentIndex - 1) * math.pi,
				}
				table.insert(segmentWaveParts, waveData)
				table.insert(connectorWaveParts, waveData)
			end

			if not selectedSubskillIndex then
				local revealDelay = (segmentIndex - 1) * 0.28
				task.spawn(function()
					while not orbitFinished do task.wait() end
					if not centerLine.Parent then return end
					task.wait(revealDelay)
					if not centerLine.Parent then return end
					TweenService:Create(centerLine, connectorTween, {
						Size = UDim2.fromOffset(1, segment.Length),
					}):Play()
					if segmentUnlocked then
						for _, waveData in ipairs(segmentWaveParts) do
							TweenService:Create(waveData.Object, connectorTween, {BackgroundTransparency = 0.22}):Play()
							TweenService:Create(waveData.FineObject, connectorTween, {BackgroundTransparency = 0.34}):Play()
							TweenService:Create(waveData.IrregularObject, connectorTween, {BackgroundTransparency = 0.42}):Play()
						end
					end
				end)
			end

			local waveConnection
			local waveStartedAt = os.clock()
			waveConnection = RunService.Heartbeat:Connect(function(deltaTime)
				if not nodeLayer.Parent then
					waveConnection:Disconnect()
					return
				end

				local elapsed = os.clock() - waveStartedAt

				-- Use the exact continuous-stroke construction from the section selector:
				-- sample both ends of every interval, then join them with one rotated,
				-- slightly overlapping stroke. Only the coordinate system is adapted
				-- to Forte's upward-running connector.
				local function curvePoint(filament, y, progress)
					local phaseOffset = filament == 2 and 0.72 or (filament == 3 and -0.88 or 0)
					local strandOffset = filament == 2 and -2.0 or (filament == 3 and 2.0 or 0)
					local amplitude = filament == 1 and 7.2 or (filament == 2 and 9.0 or 8.2)
					local speed = filament == 1 and 2.25 or (filament == 2 and 1.72 or 2.85)
					local spatialFrequency = filament == 1 and 0.052 or (filament == 2 and 0.046 or 0.061)
					local temporalFrequency = filament == 1 and 0.8 or (filament == 2 and 0.53 or (filament == 3 and 1.07 or 0.72))
					local strandPhase = y * spatialFrequency - elapsed * speed + phaseOffset
						+ math.sin(elapsed * temporalFrequency + y * 0.018) * (filament == 1 and 0.10 or 0.24)
					local secondaryMotion = math.sin(elapsed * (filament == 2 and 1.13 or 0.67)
						+ y * (filament == 3 and 0.031 or 0.024) + phaseOffset) * (filament == 1 and 0.35 or 1.15)
					-- All three strands converge smoothly at both node centers and fan out between them.
					local convergence = math.sin(math.pi * math.clamp(progress, 0, 1))
					return (math.sin(strandPhase) * amplitude + secondaryMotion + strandOffset) * convergence
				end

				for _, waveData in ipairs(segmentWaveParts) do
					local progress1 = (waveData.Index - 1) / connectorWaveSamples
					local progress2 = waveData.Index / connectorWaveSamples
					local y1 = waveData.StartOffset - waveData.Length * progress1
					local y2 = waveData.StartOffset - waveData.Length * progress2

					for filament, part in ipairs({waveData.Object, waveData.FineObject, waveData.IrregularObject}) do
						if part and part.Parent then
							local x1 = curvePoint(filament, y1, progress1)
							local x2 = curvePoint(filament, y2, progress2)
							local dx = x2 - x1
							local dy = y2 - y1
							part.Position = UDim2.new(branchX, (x1 + x2) * 0.5, branchY, (y1 + y2) * 0.5)
							part.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + 4.2, filament == 1 and 3.4 or 2.8)
							part.Rotation = math.deg(math.atan2(dy, dx))
						end
					end
				end
			end)
		end

		for subIndex, subData in ipairs(subskillNodes) do
			local isActive = selectedSubskillIndex == subIndex
			-- Subskill 1 (level 5) sits below; subskill 2 (level 10) sits above.
			local targetPosition = UDim2.new(branchX, 0, branchY, -52 - (subIndex * 169))
			local subNode = create("TextButton", {
				Name = "ForteSubskill_" .. tostring(subIndex), AnchorPoint = Vector2.new(0.5, 0.5),
				-- Start hidden directly behind the main skill, then rise into view.
				Position = UDim2.new(branchX, 0, branchY, subIndex == 1 and -8 or -221),
				Size = UDim2.fromOffset(isActive and 144 or 126, isActive and 144 or 126),
				BackgroundTransparency = 1,
				BorderSizePixel = 0, Text = subData.Unlocked and "✦" or "◇",
				TextColor3 = isActive and gold or (subData.Unlocked and Color3.fromRGB(190, 226, 193) or muted),
				TextSize = isActive and 22 or 19, Font = Enum.Font.GothamBold, ZIndex = 29,
			}, nodeLayer)
			corner(subNode, 999)
			local subArtwork = create("ImageLabel", {
				Name = "SubskillInactiveArtwork",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				-- Unlocked subskills permanently use the active-node artwork.
				-- The state comes from owned.Subskills, so it survives reopening Forte.
				Image = subData.Unlocked and "rbxassetid://89753847528224" or "rbxassetid://126591112345490",
				ImageTransparency = 1,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 28,
			}, subNode)
			corner(subArtwork, 999)
			local subStroke = create("UIStroke", {
				Color = isActive and gold or dim,
				Transparency = 1,
				Thickness = isActive and 1.8 or 1.2,
			}, subNode)
			subNode.TextTransparency = 1
			subNode.BackgroundTransparency = 1
			-- Play the entrance only when the main Forte skill is opened.
			-- Re-rendering to inspect a subskill must not replay its reveal.
			if selectedSubskillIndex then
				subNode.Position = targetPosition
				subNode.BackgroundTransparency = 1
				subArtwork.ImageTransparency = 0
				subNode.TextTransparency = 0
				subStroke.Transparency = isActive and 0.05 or 0.28
			else
				local revealIndex = subIndex
				task.spawn(function()
					while not orbitFinished do task.wait() end
					if not subNode.Parent then return end
					task.wait((revealIndex - 1) * 0.28)
					if not subNode.Parent then return end
					TweenService:Create(subNode, TweenInfo.new(1.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
						Position = targetPosition,
						BackgroundTransparency = 1,
					}):Play()
					TweenService:Create(subArtwork, TweenInfo.new(1.02, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						ImageTransparency = 0,
					}):Play()
					TweenService:Create(subNode, TweenInfo.new(0.92, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						TextTransparency = 0,
					}):Play()
					TweenService:Create(subStroke, TweenInfo.new(0.98, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Transparency = isActive and 0.05 or 0.28,
					}):Play()
				end)
			end
			subNode.Activated:Connect(function()
				selectedSubskillIndex = subIndex
				renderSection(key)
			end)
		end

		-- Compact WuWa-inspired information panel: small title, two tabs,
		-- readable skill text, and materials / upgrade requirements at the bottom.
		-- Keep the two tabs at the top of the panel; omit the separate
		-- skill-name / level header that previously appeared above them.

		local tabBar = create("Frame", {
			Size = UDim2.new(1, -6, 0, 32),
			BackgroundColor3 = Color3.fromRGB(12, 22, 33),
			BackgroundTransparency = 0.28,
			BorderSizePixel = 0,
		}, contextContent)
		local tabLayout = create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 3),
		}, tabBar)
		local function makeForteTab(tabKey, tabText)
			local active = forteInfoTab == tabKey
			local tab = create("TextButton", {
				Size = UDim2.new(0.5, -2, 1, 0),
				BackgroundColor3 = active and Color3.fromRGB(43, 62, 79) or Color3.fromRGB(17, 29, 41),
				BackgroundTransparency = active and 0.12 or 0.58,
				BorderSizePixel = 0,
				Text = tabText,
				TextColor3 = active and COLORS.Text or COLORS.Muted,
				TextSize = 11,
				Font = Enum.Font.GothamBold,
				AutoButtonColor = true,
			}, tabBar)
			if active then
				local underline = create("Frame", {
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, 0),
					Size = UDim2.new(0.72, 0, 0, 2),
					BackgroundColor3 = COLORS.Gold,
					BorderSizePixel = 0,
				}, tab)
			end
			tab.Activated:Connect(function()
				forteInfoTab = tabKey
				renderSection(key)
			end)
		end
		makeForteTab("Info", "SKILL INFO")
		makeForteTab("Detail", "SKILL DETAIL")

		local selectedSubData = selectedSubskillIndex and subskillNodes[selectedSubskillIndex] or nil
		-- Main skill information stays independent from subskill information.
		-- Subskills are inspected only after selecting their own Forte node.
		local displayDefinition = entry
		if forteInfoTab == "Info" then
			local categoryText = label(contextContent, string.upper(tostring(entry.Category or entry.Type or "FORTE SKILL")),
				9, COLORS.Gold, Enum.Font.GothamBold)
			categoryText.Size = UDim2.new(1, -8, 0, 18)
			local descriptionTitle = label(contextContent, "DESCRIPTION", 10, COLORS.Text, Enum.Font.GothamBold)
			descriptionTitle.Size = UDim2.new(1, -8, 0, 20)
			local descriptionText = label(contextContent, tostring(displayDefinition.Description or entry.Description or "No skill description configured."),
				10, COLORS.Muted, Enum.Font.Gotham)
			descriptionText.Size = UDim2.new(1, -8, 0, 0)
			descriptionText.AutomaticSize = Enum.AutomaticSize.Y
			descriptionText.TextWrapped = true
			descriptionText.TextYAlignment = Enum.TextYAlignment.Top
		else
			if selectedSubData then
				local sub = selectedSubData
				contextHeading("SUBSKILL  /  " .. (sub.Unlocked and "UNLOCKED" or "LOCKED"))
				contextNote(tostring(sub.Definition.Description or "No subskill description configured."))
				contextRow("STAT BOOSTER", tostring(sub.Definition.Stat or "Not configured"),
					"Current: " .. tostring(sub.Definition.Value or "—") .. "  |  Next: " .. tostring(sub.Definition.NextValue or "—"))
				if not sub.Unlocked then
					contextHeading("UNLOCK REQUIREMENTS")
					contextRow("SKILL LEVEL", string.format("%d / %d", currentLevel, sub.RequiredLevel),
						currentLevel >= sub.RequiredLevel and "Requirement met" or "Upgrade the main skill first")
					contextRow(materialName, string.format("%d / %d", sub.MaterialOwned, sub.MaterialCount),
						sub.MaterialOwned >= sub.MaterialCount and "Material available" or "Missing material")
					local canUnlock = currentLevel >= sub.RequiredLevel and materialKey ~= nil and sub.MaterialOwned >= sub.MaterialCount
					forteActionButton.Text = "ACTIVATE SUBSKILL"
					forteActionButton.Visible = true
					forteActionButton.Active = canUnlock
					forteActionButton.AutoButtonColor = canUnlock
					forteActionButton.BackgroundTransparency = canUnlock and 0 or 0.35
					forteActionButton.BackgroundColor3 = canUnlock and Color3.fromRGB(224, 232, 240) or Color3.fromRGB(45, 55, 65)
					forteActionButton.TextColor3 = canUnlock and Color3.fromRGB(8, 15, 23) or COLORS.Muted
					forteActionCallback = function()
						local success, reason = requestAction("UnlockSubskill", {
							Character = key, Skill = entry.Key, Subskill = sub.Index,
						})
						if success then
							selectedSubskillIndex = sub.Index
							renderSection(key)
						else
							warn("[Characters] Subskill unlock failed:", reason)
						end
					end
				end
			else
				-- No subskill is selected: show details for the main skill only.
				contextHeading("SKILL DETAILS")
				contextRow("CATEGORY", tostring(entry.Category or entry.Type or "FORTE SKILL"),
					"Main Forte skill")
				contextRow("SKILL LEVEL", string.format("%d / %d", currentLevel, maxLevel),
					"Current level of this skill")
				contextNote(tostring(entry.Description or "No additional skill details configured."))
			end
		end

		local requirementHeader = label(contextContent, "NEXT LEVEL REQUIREMENTS", 10, COLORS.Text, Enum.Font.GothamBold)
		requirementHeader.Size = UDim2.new(1, -8, 0, 22)
		if currentLevel >= maxLevel then
			contextNote("MAX LEVEL  •  This skill has reached its maximum level.")
		else
			local materialLine = label(contextContent,
				string.format("%s   %d / %d       •       ORO   %s / %s",
					materialName, materialOwned, materialCost, formatNumber(goldOwned), formatNumber(goldCost)),
				10, COLORS.Muted, Enum.Font.GothamMedium)
			materialLine.Size = UDim2.new(1, -8, 0, 30)
			materialLine.TextWrapped = true
			local canUpgrade = materialKey ~= nil and goldOwned >= goldCost and materialOwned >= materialCost
			forteActionButton.Text = "UPGRADE  →  LV." .. tostring(nextLevel)
			forteActionButton.Visible = true
			forteActionButton.Active = canUpgrade
			forteActionButton.AutoButtonColor = canUpgrade
			forteActionButton.BackgroundTransparency = canUpgrade and 0 or 0.35
			forteActionButton.BackgroundColor3 = canUpgrade and Color3.fromRGB(224, 232, 240) or Color3.fromRGB(45, 55, 65)
			forteActionButton.TextColor3 = canUpgrade and Color3.fromRGB(8, 15, 23) or COLORS.Muted
			forteActionCallback = function()
				local success, reason = requestAction("UpgradeSkill", {
					Character = key,
					Skill = entry.Key,
				})
				if success then
					renderSection(key)
				else
					warn("[Characters] Forte upgrade failed:", reason)
				end
			end
		end
	else
		sectionContent.Visible = false
	end
end

local function renderResonance(key, owned)
	for _, child in ipairs(resonanceLayer:GetChildren()) do child:Destroy() end

	-- Resonance Chain: six Sequence Nodes arranged around the Resonator.
	-- The node data remains character-specific and is never fabricated here.
	sectionContent.Visible = false
	grid.Visible = true
	right.Visible = true
	left.Visible = true
	-- Resonance uses the same left identity-artwork frame as Overview/Weapons.
	-- Its image is already mounted on overviewIdentityBackdrop by renderSection.
	left.Position = UDim2.new(0.075, 0, 0.025, 0)
	left.BackgroundTransparency = 1
	left.BorderSizePixel = 0
	left.ClipsDescendants = false

	left.ZIndex = 4
	statContent.ZIndex = 5
	for _, item in ipairs({detailName, detailMeta, elementIcon, levelText, levelBarBack, rarityText, statusLine, upgradeCharacterButton}) do
		item.Visible = false
	end
	ownership.Visible = false
	statHeader.Visible = false
	statContent.Visible = true
	-- updateOverviewIdentityLayout reserves the same artwork-height region used
	-- by the other identity sections; keep Resonance text below that image.
	statContent.ScrollingEnabled = true
	statContent.ScrollBarThickness = 2
	statContent.ScrollBarImageTransparency = 0.45
	content = statContent
	clearContent()

	local nodeStates = owned and owned.ResonanceNodeStates or {}
	local wavebands = owned and math.max(0, math.floor(tonumber(owned.Wavebands) or 0)) or 0
	local copies = owned and math.max(1, math.floor(tonumber(owned.Copies) or 1)) or 1
	local duplicateCopies = math.min(6, math.max(0, copies - 1))
	local characterLibrary = Config.ResonanceChains and Config.ResonanceChains[key] or {}
	local unlocked = 0
	for index = 1, 6 do
		if nodeStates[tostring(index)] == true then unlocked += 1 end
	end

	local gold = Color3.fromRGB(238, 207, 151)
	local pale = Color3.fromRGB(244, 246, 247)
	local muted = Color3.fromRGB(164, 180, 194)
	local dim = Color3.fromRGB(92, 108, 124)
	local roman = {"I", "II", "III", "IV", "V", "VI"}
	local nodeNames = {"SEQUENCE I", "SEQUENCE II", "SEQUENCE III", "SEQUENCE IV", "SEQUENCE V", "SEQUENCE VI"}

	stage.Position = UDim2.new(0.325, 0, 0, 0)
	stage.Size = UDim2.new(0.585, 0, 1, 0)
	stage.ClipsDescendants = true
	stageArtwork.Visible = false
	stageBackground.Visible = false
	previousCharacter.Visible = false
	nextCharacter.Visible = false
	characterCounter.Visible = false

	local chainCaption = label(resonanceLayer, "RESONANCE CHAIN", 10, pale, Enum.Font.GothamBold)
	chainCaption.Visible = false
	local characterCaption = label(resonanceLayer, string.upper((Assets.GetCharacterInfo(key) or {}).Name or key), 9, muted, Enum.Font.GothamMedium)
	characterCaption.Visible = false

	local chainProgress = label(resonanceLayer, string.format("%d / 6 ACTIVATED", unlocked), 11, pale, Enum.Font.GothamBold)
	chainProgress.AnchorPoint = Vector2.new(1, 0)
	chainProgress.Position = UDim2.new(0.965, 0, 0.04, 0)
	chainProgress.Size = UDim2.fromOffset(130, 20)
	chainProgress.TextXAlignment = Enum.TextXAlignment.Right
	chainProgress.ZIndex = 20

	-- A hexagonal constellation replaces the old diagonal stack.
	-- Each node is independently selectable; the character model remains behind it.
	local center = Vector2.new(0.50, 0.535)
	local radiusX, radiusY = 0.315, 0.335
	local positions = {}
	for index = 1, 6 do
		local angle = math.rad(-90 + (index - 1) * 60)
		positions[index] = Vector2.new(
			center.X + math.cos(angle) * radiusX,
			center.Y + math.sin(angle) * radiusY
		)
	end

	-- Subtle central rings and emblem make the chain read as one connected system.
	local centralRing = create("Frame", {
		Name = "ResonanceCoreRing",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(center.X, center.Y),
		Size = UDim2.fromOffset(186, 186),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, resonanceLayer)
	corner(centralRing, 99)
	local coreStroke = stroke(centralRing, Color3.fromRGB(169, 191, 207), 0.78)
	coreStroke.Thickness = 1.2
	local innerRing = create("Frame", {
		Name = "ResonanceCoreInnerRing",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(142, 142),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, centralRing)
	corner(innerRing, 99)
	stroke(innerRing, gold, 0.84)

	local symbolAssets = Assets.Characters and Assets.Characters[key] or {}
	local characterSymbolId = Assets.Image(symbolAssets.ResonanceSymbol or "")
	if characterSymbolId ~= "" then
		create("ImageLabel", {
			Name = "ResonanceCoreSymbol",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(center.X, center.Y),
			Size = UDim2.fromOffset(72, 72),
			BackgroundTransparency = 1,
			Image = characterSymbolId,
			ImageColor3 = Color3.fromRGB(226, 232, 238),
			ImageTransparency = 0.12,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 8,
		}, resonanceLayer)
	else
		local coreGlyph = label(resonanceLayer, "✧", 48, gold, Enum.Font.Gotham)
		coreGlyph.AnchorPoint = Vector2.new(0.5, 0.5)
		coreGlyph.Position = UDim2.fromScale(center.X, center.Y)
		coreGlyph.Size = UDim2.fromOffset(82, 82)
		coreGlyph.TextXAlignment = Enum.TextXAlignment.Center
		coreGlyph.ZIndex = 8
	end
	local coreCaption = label(resonanceLayer, "RESONATOR", 8, muted, Enum.Font.GothamBold)
	coreCaption.AnchorPoint = Vector2.new(0.5, 0)
	coreCaption.Position = UDim2.new(center.X, 0, center.Y, 92)
	coreCaption.Size = UDim2.fromOffset(110, 16)
	coreCaption.TextXAlignment = Enum.TextXAlignment.Center
	coreCaption.ZIndex = 8

	-- Circular connectors follow an elliptical route through the center of every node.
	-- Activated links gain three moving energy filaments, matching the Forte subskill effect.
	local resonanceWaveParts = {}
	for index = 1, 6 do
		local startAngle = math.rad(-90 + (index - 1) * 60)
		local endAngle = startAngle + math.rad(60)
		local nextIndex = index == 6 and 1 or index + 1
		local activeLink = nodeStates[tostring(index)] == true and nodeStates[tostring(nextIndex)] == true
		for segment = 1, 18 do
			local a0 = startAngle + (endAngle - startAngle) * ((segment - 1) / 18)
			local a1 = startAngle + (endAngle - startAngle) * (segment / 18)
			local mid = (a0 + a1) * 0.5
			local p0 = Vector2.new(center.X + math.cos(a0) * radiusX, center.Y + math.sin(a0) * radiusY)
			local p1 = Vector2.new(center.X + math.cos(a1) * radiusX, center.Y + math.sin(a1) * radiusY)
			local dx = (p1.X - p0.X) * stage.AbsoluteSize.X
			local dy = (p1.Y - p0.Y) * stage.AbsoluteSize.Y
			create("Frame", {
				Name = "ResonanceArc_" .. index .. "_" .. segment,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(center.X + math.cos(mid) * radiusX, center.Y + math.sin(mid) * radiusY),
				Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + 1, 1.5),
				Rotation = math.deg(math.atan2(dy, dx)),
				BackgroundColor3 = Color3.fromRGB(245, 248, 255),
				BackgroundTransparency = activeLink and 0.76 or 0.34,
				BorderSizePixel = 0,
				ZIndex = 6,
			}, resonanceLayer)
		end
		if activeLink then
			for waveIndex = 1, 48 do
				local progress = (waveIndex - 0.5) / 48
				local parts = {}
				for filament = 1, 3 do
					local part = create("Frame", {
						Name = "ResonanceWave_" .. index .. "_" .. waveIndex .. "_" .. filament,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Size = UDim2.fromOffset(2, filament == 1 and 13 or 11),
						BackgroundColor3 = filament == 1 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 240, 190),
						BackgroundTransparency = filament == 1 and 0.22 or (filament == 2 and 0.34 or 0.42),
						BorderSizePixel = 0,
						ZIndex = 7,
					}, resonanceLayer)
					corner(part, 2)
					parts[filament] = part
				end
				table.insert(resonanceWaveParts, {Parts = parts, Progress = progress, Start = startAngle, Finish = endAngle, Phase = (index - 1) * math.pi})
			end
		end
	end
	local resonanceWaveConnection
	local resonanceWaveStarted = os.clock()
	if #resonanceWaveParts > 0 then
		resonanceWaveConnection = RunService.Heartbeat:Connect(function()
			if not resonanceLayer.Parent then
				if resonanceWaveConnection then resonanceWaveConnection:Disconnect() end
				return
			end
			local elapsed = os.clock() - resonanceWaveStarted
			for _, waveData in ipairs(resonanceWaveParts) do
				local progress = (waveData.Progress + elapsed * 0.16) % 1
				local angle = waveData.Start + (waveData.Finish - waveData.Start) * progress
				local sway = math.sin(progress * math.pi * 4 - elapsed * 3.2 + waveData.Phase) * 0.002
				local x = center.X + math.cos(angle) * (radiusX + sway)
				local y = center.Y + math.sin(angle) * (radiusY + sway)
				for filament, part in ipairs(waveData.Parts) do
					if part.Parent then
						local offset = filament == 2 and 0.002 or (filament == 3 and -0.002 or 0)
						part.Position = UDim2.fromScale(x + math.cos(angle) * offset, y + math.sin(angle) * offset)
						part.Rotation = math.deg(angle + math.pi / 2) + (filament - 2) * 3
					end
				end
			end
		end)
	end

	for index, point in ipairs(positions) do
		local isUnlocked = nodeStates[tostring(index)] == true
		local isAvailable = owned ~= nil and not isUnlocked
			and (index == 1 or nodeStates[tostring(index - 1)] == true)
		local isSelected = selectedResonanceNode == index
		local nodeColor = isUnlocked and gold or (isAvailable and pale or dim)
		local nodeButton = create("ImageButton", {
			Name = "ResonanceNode_" .. index,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(point.X, point.Y),
			Size = UDim2.fromOffset(isSelected and 86 or 72, isSelected and 86 or 72),
			BackgroundColor3 = isUnlocked and Color3.fromRGB(68, 57, 37)
				or (isSelected and Color3.fromRGB(39, 53, 67) or Color3.fromRGB(12, 23, 35)),
			BackgroundTransparency = isUnlocked and 0.03 or 0.12,
			BorderSizePixel = 0,
			Image = "",
			AutoButtonColor = false,
			ZIndex = isSelected and 32 or 30,
		}, resonanceLayer)
		corner(nodeButton, 99)
		local nodeStroke = stroke(nodeButton, nodeColor, isSelected and 0.02 or (isUnlocked and 0.12 or 0.48))
		nodeStroke.Thickness = isSelected and 2.5 or 1.5
		local nodeGlyph = label(nodeButton, isUnlocked and "✦" or "◇", isSelected and 31 or 26, nodeColor, Enum.Font.GothamMedium)
		nodeGlyph.AnchorPoint = Vector2.new(0.5, 0)
		nodeGlyph.Position = UDim2.new(0.5, 0, 0, 6)
		nodeGlyph.Size = UDim2.new(1, 0, 0, 36)
		nodeGlyph.TextXAlignment = Enum.TextXAlignment.Center
		nodeGlyph.ZIndex = 33
		local nodeRoman = label(nodeButton, roman[index], 12, nodeColor, Enum.Font.GothamBold)
		nodeRoman.AnchorPoint = Vector2.new(0.5, 1)
		nodeRoman.Position = UDim2.new(0.5, 0, 1, -7)
		nodeRoman.Size = UDim2.new(1, 0, 0, 20)
		nodeRoman.TextXAlignment = Enum.TextXAlignment.Center
		nodeRoman.ZIndex = 33
		if isSelected then
			local selectionRing = create("Frame", {
				Name = "SelectionRing",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 12, 1, 12),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 31,
			}, nodeButton)
			corner(selectionRing, 99)
			stroke(selectionRing, gold, 0.24)
		end
		local stateCaption = label(resonanceLayer,
			isUnlocked and "ACTIVATED" or (isAvailable and "AVAILABLE" or "LOCKED"),
			8, isUnlocked and gold or (isAvailable and pale or muted), Enum.Font.GothamBold)
		stateCaption.AnchorPoint = Vector2.new(0.5, 0)
		stateCaption.Position = UDim2.new(point.X, 0, point.Y, 43)
		stateCaption.Size = UDim2.fromOffset(94, 14)
		stateCaption.TextXAlignment = Enum.TextXAlignment.Center
		stateCaption.ZIndex = 34

		nodeButton.Activated:Connect(function()
			selectedResonanceNode = index
			renderSection(key)
		end)
	end

	local nodeInfo = characterLibrary[selectedResonanceNode] or {}
	local selectedUnlocked = nodeStates[tostring(selectedResonanceNode)] == true
	local previousUnlocked = selectedResonanceNode == 1 or nodeStates[tostring(selectedResonanceNode - 1)] == true
	local canActivate = owned ~= nil and wavebands > 0 and previousUnlocked and not selectedUnlocked

	local sequenceName = label(content, tostring(nodeInfo.Name or nodeNames[selectedResonanceNode]), 17, pale, Enum.Font.GothamBold)
	sequenceName.Size = UDim2.new(1, -12, 0, 42)
	sequenceName.TextWrapped = true
	sequenceName.TextYAlignment = Enum.TextYAlignment.Top
	sequenceName.LayoutOrder = 1

	local sequenceMeta = label(content, "SEQUENCE  " .. roman[selectedResonanceNode] .. "   /   " .. (selectedUnlocked and "ACTIVATED" or "NOT ACTIVATED"), 8, gold, Enum.Font.GothamBold)
	sequenceMeta.Size = UDim2.new(1, -12, 0, 18)
	sequenceMeta.LayoutOrder = 2

	local divider = create("Frame", {
		Size = UDim2.new(1, -12, 0, 1),
		BackgroundColor3 = Color3.fromRGB(156, 177, 194),
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		LayoutOrder = 3,
	}, content)

	local descriptionText = nodeInfo.Description
	if type(descriptionText) ~= "string" or descriptionText == "" then
		descriptionText = "This Sequence Node has no character-specific effect data configured yet."
	end
	local description = label(content, descriptionText, 12, pale, Enum.Font.Gotham)
	description.Size = UDim2.new(1, -14, 0, 0)
	description.AutomaticSize = Enum.AutomaticSize.Y
	description.TextWrapped = true
	description.TextYAlignment = Enum.TextYAlignment.Top
	description.LayoutOrder = 4

	local function addEffectGroup(titleText, entries, order)
		local heading = label(content, titleText, 9, gold, Enum.Font.GothamBold)
		heading.Size = UDim2.new(1, -12, 0, 20)
		heading.LayoutOrder = order
		local count = 0
		for _, effect in ipairs(type(entries) == "table" and entries or {}) do
			count += 1
			local effectName = effect.Skill or effect.Stat or effect.Name or "Effect"
			local effectValue = effect.Value or effect.Bonus or ""
			local effectDescription = effect.Description or ""
			local row = create("Frame", {
				Size = UDim2.new(1, -12, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Color3.fromRGB(16, 29, 42),
				BackgroundTransparency = 0.18,
				BorderSizePixel = 0,
				LayoutOrder = order + count,
			}, content)
			corner(row, 5)
			create("UIPadding", {
				PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7),
				PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
			}, row)
			local effectTitle = label(row, tostring(effectName) .. (effectValue ~= "" and ("  •  " .. tostring(effectValue)) or ""), 10, pale, Enum.Font.GothamBold)
			effectTitle.Size = UDim2.new(1, 0, 0, 18)
			local effectText = label(row, tostring(effectDescription), 9, muted, Enum.Font.Gotham)
			effectText.Position = UDim2.fromOffset(0, 18)
			effectText.Size = UDim2.new(1, 0, 0, 0)
			effectText.AutomaticSize = Enum.AutomaticSize.Y
			effectText.TextWrapped = true
			effectText.TextYAlignment = Enum.TextYAlignment.Top
		end
		if count == 0 then
			local empty = label(content, "No character-specific bonuses configured.", 9, muted, Enum.Font.Gotham)
			empty.Size = UDim2.new(1, -12, 0, 24)
			empty.TextWrapped = true
			empty.LayoutOrder = order + 1
		end
	end
	addEffectGroup("SKILL ENHANCEMENTS", nodeInfo.SkillBuffs, 6)
	addEffectGroup("STAT BONUSES", nodeInfo.StatBuffs, 10)

	local costTitle = label(content, "WAVEBANDS REQUIRED", 9, muted, Enum.Font.GothamBold)
	costTitle.Size = UDim2.new(1, -12, 0, 18)
	costTitle.LayoutOrder = 14
	local costRow = create("Frame", {
		Size = UDim2.new(1, -12, 0, 44),
		BackgroundColor3 = Color3.fromRGB(16, 29, 42),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		LayoutOrder = 15,
	}, content)
	corner(costRow, 5)
	local costGlyph = label(costRow, "✧", 22, gold, Enum.Font.Gotham)
	costGlyph.Position = UDim2.fromOffset(8, 0)
	costGlyph.Size = UDim2.fromOffset(32, 44)
	costGlyph.TextXAlignment = Enum.TextXAlignment.Center
	local costAmount = label(costRow, string.format("%d / 1 AVAILABLE", wavebands), 10, pale, Enum.Font.GothamBold)
	costAmount.Position = UDim2.fromOffset(44, 0)
	costAmount.Size = UDim2.new(1, -52, 1, 0)

	local statusMessage = selectedUnlocked and "THIS SEQUENCE IS ALREADY ACTIVE"
		or (not owned and "RESONATOR NOT OWNED"
		or (wavebands < 1 and "OBTAIN A DUPLICATE TO RECEIVE A WAVEBAND"
		or (not previousUnlocked and "ACTIVATE THE PREVIOUS NODE FIRST" or "READY TO ACTIVATE")))
	local status = label(content, statusMessage, 9, selectedUnlocked and gold or muted, Enum.Font.GothamMedium)
	status.Size = UDim2.new(1, -12, 0, 32)
	status.TextWrapped = true
	status.LayoutOrder = 16

	local activate = create("TextButton", {
		Name = "ActivateSequenceButton",
		Size = UDim2.new(1, -12, 0, 42),
		BackgroundColor3 = canActivate and Color3.fromRGB(239, 242, 244) or Color3.fromRGB(44, 56, 68),
		BackgroundTransparency = canActivate and 0 or 0.12,
		BorderSizePixel = 0,
		Text = selectedUnlocked and "SEQUENCE ACTIVATED" or "ACTIVATE SEQUENCE",
		TextColor3 = canActivate and Color3.fromRGB(13, 20, 27) or muted,
		TextSize = 11,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = canActivate,
		Active = canActivate,
		LayoutOrder = 17,
	}, content)
	corner(activate, 6)
	if canActivate then stroke(activate, Color3.fromRGB(255, 255, 255), 0.12) end
	activate.Activated:Connect(function()
		if not canActivate then return end
		activate.Active = false
		activate.Text = "ACTIVATING..."
		local ok, response = pcall(function()
			return CharacterAction:InvokeServer("ActivateResonance", {
				Character = key,
				Node = selectedResonanceNode,
			})
		end)
		if ok and type(response) == "table" and response.Success and response.Data then
			archiveData = response.Data
			renderSection(key)
		else
			local reason = ok and response and response.Error or response
			warn("[Characters] Resonance activation failed:", reason)
			activate.Active = canActivate
			activate.Text = "ACTIVATE SEQUENCE"
			status.Text = "Activation failed: " .. tostring(reason or "Unknown error")
		end
	end)

	local footer = label(content,
		string.format("COPIES  %d / 7     •     WAVEBANDS  %d     •     UNLOCKED  %d / 6", copies, wavebands, unlocked),
		8, muted, Enum.Font.GothamMedium)
	footer.Size = UDim2.new(1, -12, 0, 24)
	footer.TextWrapped = true
	footer.LayoutOrder = 18
end

function renderSection(key)
	if weaponOverlay.Visible then hideWeaponOverlay() end
	detailOverlay.Visible = false
	content = statContent
	upgradeOverviewCallback = nil
	if activeSection ~= "Overview" or overviewPage ~= "Upgrade" then
		local previousUpgradeReturn = left:FindFirstChild("UpgradeBackToOverview")
		if previousUpgradeReturn then previousUpgradeReturn:Destroy() end
		local progressionBackground = left:FindFirstChild("UpgradeAscensionBackground")
		if progressionBackground then progressionBackground:Destroy() end
		local oldMaterialTitle = left:FindFirstChild("AscensionMaterialsTitle")
		if oldMaterialTitle then oldMaterialTitle:Destroy() end
		local oldMaterialRow = left:FindFirstChild("AscensionMaterialsRow")
		if oldMaterialRow then oldMaterialRow:Destroy() end
	end
	local info = Assets.GetCharacterInfo(key)
	if not info then return end
	local isOverview = activeSection == "Overview"
	if updateSectionHeader then updateSectionHeader(activeSection) end
	if isOverview and overviewPage == "Upgrade" then
		sectionHeaderTitle.Text = "UPGRADES AND ASCENSIONS"
		sectionHeaderSubtitle.Text = "CHARACTER PROGRESSION  /  LEVEL & ASCENSION"
		sectionHeaderIcon.Visible = true
		sectionHeaderTitle.Position = UDim2.fromOffset(38, 1)
		sectionHeaderTitle.Size = UDim2.new(1, -38, 0, 28)
	else
		sectionHeaderIcon.Visible = true
		sectionHeaderTitle.Position = UDim2.fromOffset(38, 1)
		sectionHeaderTitle.Size = UDim2.new(1, -38, 0, 28)
	end
	upgradeCharacterButton.Visible = isOverview and overviewPage == "Summary"
	forteActionButton.Visible = false
	forteActionCallback = nil
	-- Weapon actions are persistent children of the shared left panel. Hide
	-- them on every other section before that section starts rendering.
	if weaponActionDock then
		weaponActionDock.Visible = activeSection == "Weapons"
	end

	-- Reset the shared identity column before rendering any section. Each
	-- section must opt into only its own fields; no previous tab may leave
	-- character or weapon labels, icons, bars, or badges behind.
	detailName.Text = string.upper(info.Name or key)
	-- Reapply the large identity typography on every section render; Upgrade
	-- temporarily uses a compact name/rank row and must not leak that size.
	detailName.TextSize = 38
	detailName.Size = UDim2.new(1, -16, 0, 54)
	detailName.TextWrapped = true
	elementName.Text = string.upper(tostring(info.Element or "UNKNOWN"))
	elementName.TextSize = 16
	elementName.TextXAlignment = Enum.TextXAlignment.Left
	local elementKey = tostring(info.Element or "")
	local elementForms = (Assets.ElementForms or {})[elementKey]
	local brightElementAsset = elementForms and elementForms.Bright
	local baseElementAsset = elementForms and elementForms.Base
	local elementTextColors = {
		Fusion = Color3.fromRGB(255, 133, 76),
		Glacio = Color3.fromRGB(119, 205, 255),
		Electro = Color3.fromRGB(190, 135, 255),
		Aero = Color3.fromRGB(112, 220, 190),
		Spectro = Color3.fromRGB(255, 218, 125),
		Havoc = Color3.fromRGB(225, 119, 174),
	}
	elementName.TextColor3 = elementTextColors[elementKey] or COLORS.Muted
	elementIcon.Image = brightElementAsset and brightElementAsset ~= ""
		and Assets.Image(brightElementAsset)
		or Assets.Image(((Assets.CharacterUI or {}).ElementIcons or {})[info.Element] or (Assets.Elements or {})[info.Element])
	elementIconBase.Image = Assets.Image(baseElementAsset or "")
	for _, item in ipairs({detailName, elementName, elementIcon, elementIconBase, levelText, levelBarBack, rarityText, statusLine, ownership, maxLevelBadge}) do
		item.Visible = isOverview
	end
	detailMeta.Visible = false
	-- Ownership remains available in data but is omitted from the compact
	-- reference-style Overview stack to avoid crowding ascension markers.
	ownership.Visible = false
	statHeader.Visible = false
	statContent.Visible = true
	-- In Overview, the stats list begins exactly below the identity artwork.
	-- Keep the Element-to-Ascension information aligned to the artwork's 5:3 bounds.
	if isOverview or activeSection == "Weapon" or activeSection == "Forte" or activeSection == "ResonanceChain" then
		updateOverviewIdentityLayout()
	else
		statContent.Position = UDim2.fromOffset(0, 0)
		statContent.Size = UDim2.new(1, 0, 1, 0)
	end
	statContent.ScrollingEnabled = not isOverview
	-- Keep contextual information in a compact side panel.
	-- The previous 60%-wide dark panel covered almost the entire artwork stage.
	sectionContent.Position = UDim2.new(0.705, 0, 0.17, 0)
	sectionContent.Size = UDim2.new(0.205, 0, 0.72, 0)
	if activeSection == "Weapon" then
		sectionContent.Position = UDim2.new(0.825, 0, 0.17, 0)
		sectionContent.Size = UDim2.new(0.105, 0, 0.72, 0)
	end
	-- Keep the main Resonator stats panel fixed at all times.
	-- More Stats, Combat Style and Upgrade Character open in the
	-- independent full-screen detail overlay and must never resize this panel.
	left.Size = UDim2.new(0.225, 0, 0.91, 0)
	local resonancePanelArtwork = body:FindFirstChild("ResonancePanelArtwork")
	if resonancePanelArtwork then resonancePanelArtwork.Visible = false end
	grid.Visible = true
	right.Visible = true
	left.Position = UDim2.new(0.075, 0, 0.025, 0)
	left.BackgroundTransparency = 1
	left.ClipsDescendants = false
	stage.Position = UDim2.new(0.285, 0, 0, 0)
	stage.Size = UDim2.new(0.625, 0, 1, 0)
	stageArtwork.Image = ""
	stageArtwork.Visible = false
	stageBackground.Image = ""
	stageBackground.Visible = false
	-- Overview, Weapons, Forte and Resonance use the exact same identity-artwork
	-- slot and responsive 5:3 sizing; only the section-specific image changes.
	local sectionArtworks = (Assets.CharacterUI or {}).SectionArtworks or {}
	local sectionArtworkId = Assets.Image(sectionArtworks[activeSection] or "")
	overviewIdentityBackdrop.Image = sectionArtworkId
	overviewIdentityBackdrop.Visible = sectionArtworkId ~= ""
	local owned = ownedInfo(key)
	-- Remove the pinned character EXP bottle tiles whenever the archive
	-- rebuilds a section. Upgrade recreates them only when that view is active.
	local staleExpTitle = left:FindFirstChild("CharacterExpMaterialsTitle")
	if staleExpTitle then staleExpTitle:Destroy() end
	local staleExpRow = left:FindFirstChild("CharacterExpMaterialsRow")
	if staleExpRow then staleExpRow:Destroy() end
	local staleExpAutoSelect = left:FindFirstChild("CharacterExpAutoSelect")
	if staleExpAutoSelect then staleExpAutoSelect:Destroy() end
	-- Do not carry a pending bottle selection into another section/page.
	if activeSection ~= "Overview" or overviewPage ~= "Upgrade" then
		characterExpSelection = {CharacterExp500 = 0, CharacterExp1000 = 0, CharacterExp3000 = 0, CharacterExp8000 = 0, CharacterExp20000 = 0}
		characterExpSelectionKey = nil
	end
	clearContent()
	clearContext()
	sectionContent.Visible = activeSection ~= "Overview" and activeSection ~= "Weapon"
	for _, child in ipairs(resonanceLayer:GetChildren()) do child:Destroy() end
	-- No 2D character art is shown in this archive. The central stage is
	-- reserved for the future 3D character rig and its idle animation.
	-- The archive background is global and remains owned by the shared screen.
	-- Only the character presentation is refreshed for the selected section.
	stageArtwork.Visible = false
	stageBackground.Visible = false
	if activeSection == "Weapon" then
		-- Weapons is an independent equipment view: never mount the character
		-- model/placeholder behind its identity and progression information.
		characterViewport.Visible = false
		modelUnavailable.Visible = false
		if stageCameraTween then
			stageCameraTween:Cancel()
			stageCameraTween = nil
		end
		for _, child in ipairs(viewportWorld:GetChildren()) do child:Destroy() end
		currentModel = nil
	else
		renderViewport(key)
	end
	if activeSection == "Overview" then
		renderOverview(key, info, owned)
	elseif activeSection == "Weapon" then
		renderWeapons(key, owned)
	elseif activeSection == "Forte" or activeSection == "SkillTree" then
		renderForte(key, owned)
	elseif activeSection == "ResonanceChain" then
		renderResonance(key, owned)
	elseif activeSection == "Echoes" then
		renderEchoes(key, owned)
	elseif activeSection == "Outfits" or activeSection == "Skins" then
		renderSkins(key, owned)
	end
end

local function showCharacter(key)
	local info = Assets.GetCharacterInfo(key)
	if not info then return end
	selectedKey = key
	overviewPage = "Summary"
	selectedWeaponKey = nil
	weaponExpSelection = {CharacterExp500 = 0, CharacterExp1000 = 0, CharacterExp3000 = 0, CharacterExp8000 = 0, CharacterExp20000 = 0}
	weaponFodderSelection = {}
	selectedSkillKey = nil
	selectedSubskillIndex = nil
	forteCurrentRotation = 0
	selectedEchoSlot = "Cost4"
	selectedResonanceNode = 1
	selectedSkinKey = nil
	local selectedIndex = table.find(characterKeys, key) or 1
	characterCounter.Text = string.format("%02d / %02d", selectedIndex, #characterKeys)
	detailName.Text = string.upper(info.Name or key)
	detailMeta.Text = tostring(info.Rarity or "—") .. "★"
	elementName.Text = string.upper(tostring(info.Element or "UNKNOWN"))
	local elementTextColors = {
		Fusion = Color3.fromRGB(255, 133, 76),
		Glacio = Color3.fromRGB(119, 205, 255),
		Electro = Color3.fromRGB(190, 135, 255),
		Aero = Color3.fromRGB(112, 220, 190),
		Spectro = Color3.fromRGB(255, 218, 125),
		Havoc = Color3.fromRGB(225, 119, 174),
	}
	local elementKey = tostring(info.Element or "")
	local elementColor = elementTextColors[elementKey] or COLORS.Muted
	elementName.TextColor3 = elementColor
	local elementForms = (Assets.ElementForms or {})[elementKey]
	local brightElementAsset = elementForms and elementForms.Bright
	local baseElementAsset = elementForms and elementForms.Base
	if brightElementAsset and brightElementAsset ~= "" then
		elementIcon.Image = Assets.Image(brightElementAsset)
	else
		elementIcon.Image = Assets.Image(((Assets.CharacterUI or {}).ElementIcons or {})[info.Element] or (Assets.Elements or {})[info.Element])
	end
	elementIconBase.Image = Assets.Image(baseElementAsset or "")
	elementIcon.Visible = elementIcon.Image ~= ""
	elementIconBase.Visible = elementIcon.Visible and elementIconBase.Image ~= ""
	-- Fade the identity into place whenever the selected Resonator changes.
	for _, identityLabel in ipairs({detailName, elementName}) do
		identityLabel.TextTransparency = 1
		TweenService:Create(identityLabel, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			TextTransparency = 0,
		}):Play()
	end
	if elementIcon.Visible then
		elementIcon.ImageTransparency = 1
		TweenService:Create(elementIcon, TweenInfo.new(0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			ImageTransparency = 0,
		}):Play()
	end
	-- Character art stays hidden until its unique illustration/model assets are registered.
	local owned = ownedInfo(key)
	ownership.Text = owned and ("OWNED  •  " .. tostring(owned.Copies or 1) .. " COPIES") or "NOT OWNED  •  PREVIEW"

	-- Hollow stars represent ascension stages, not character rarity.
	local ascension = owned and math.clamp(math.floor(tonumber(owned.Ascension) or 0), 0, 6) or 0
	for index, star in ipairs(ascensionStarImages) do
		star.Image = index <= ascension
			and "rbxassetid://83079228713200"
			or "rbxassetid://135488461111112"
	end
	forteSubskillIndicators.Visible = false
	renderSection(key)
	if refreshGrid then refreshGrid() end
end


ascensionPlannerButton.MouseButton1Click:Connect(function()
	openDetailPanel("Ascension Planner", "RESONATOR ASCENSION PLANNER")
	detailPanel.Visible = false

	-- Rebuild the planner as a full-screen workspace. It is intentionally
	-- independent from the standard detail panel so its proportions match
	-- the Wuthering Waves-style reference at the moment it opens.
	local oldPlanner = detailOverlay:FindFirstChild("AscensionPlannerScreen")
	if oldPlanner then oldPlanner:Destroy() end

	local C = {
		ink = Color3.fromRGB(22, 38, 49),
		navy = Color3.fromRGB(12, 22, 34),
		navy2 = Color3.fromRGB(24, 37, 50),
		panel = Color3.fromRGB(211, 222, 227),
		panel2 = Color3.fromRGB(191, 207, 215),
		muted = Color3.fromRGB(91, 110, 120),
		white = Color3.fromRGB(244, 248, 250),
		gold = Color3.fromRGB(235, 197, 91),
		line = Color3.fromRGB(143, 164, 176),
		blue = Color3.fromRGB(112, 193, 231),
	}
	local screen = create("Frame", {
		Name = "AscensionPlannerScreen",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 130,
	}, detailOverlay)

	local function makePanel(parent, name, position, size, color, transparency)
		local frame = create("Frame", {
			Name = name, Position = position, Size = size,
			BackgroundColor3 = color or C.panel,
			BackgroundTransparency = transparency or 0.025,
			BorderSizePixel = 0, ZIndex = 132,
		}, parent)
		corner(frame, 5)
		stroke(frame, C.line, 0.58)
		return frame
	end
	local function makeText(parent, value, position, size, fontSize, color, font, align)
		local item = label(parent, tostring(value), fontSize or 13, color or C.ink, font or Enum.Font.GothamSemibold)
		item.Position = position
		item.Size = size
		item.ZIndex = 135
		item.TextXAlignment = align or Enum.TextXAlignment.Left
		item.TextYAlignment = Enum.TextYAlignment.Center
		item.TextTruncate = Enum.TextTruncate.AtEnd
		return item
	end
	local function makeButton(parent, value, position, size, callback, color)
		local item = create("TextButton", {
			Position = position, Size = size,
			BackgroundColor3 = color or C.navy2,
			BackgroundTransparency = 0.08, BorderSizePixel = 0,
			Text = value, TextColor3 = C.white, TextSize = 10,
			Font = Enum.Font.GothamBold, AutoButtonColor = true, ZIndex = 136,
		}, parent)
		corner(item, 14)
		stroke(item, C.line, 0.72)
		if callback then item.Activated:Connect(callback) end
		return item
	end
	local function imageAsset(characterKey, artType)
		local art = Assets.GetCharacterArt(characterKey, artType or "Portrait")
		return art and art ~= "" and art or ""
	end

	-- Header
	local topBar = create("Frame", {
		Name = "PlannerTopBar", Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 70), BackgroundTransparency = 1, ZIndex = 132,
	}, screen)
	makeText(topBar, "◈  Resonator Ascension Planner",
		UDim2.new(0, 34, 0, 8), UDim2.new(0.55, 0, 0, 42), 21, C.white, Enum.Font.GothamBold)
	makeText(topBar, "▣", UDim2.new(1, -178, 0, 12), UDim2.fromOffset(38, 34), 25, C.white, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	makeText(topBar, "✥", UDim2.new(1, -116, 0, 12), UDim2.fromOffset(38, 34), 25, C.white, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	makeButton(topBar, "×", UDim2.new(1, -58, 0, 12), UDim2.fromOffset(38, 34), function()
		screen:Destroy()
		detailPanel.Visible = true
		closeDetailPanel()
	end, Color3.fromRGB(42, 53, 64))

	-- Left roster: featured cards followed by the complete owned resonator list.
	local left = create("Frame", {
		Name = "PlannerRosterColumn", Position = UDim2.new(0.028, 0, 0, 76),
		Size = UDim2.new(0.245, 0, 1, -100),
		BackgroundTransparency = 1, ZIndex = 132,
	}, screen)
	local rosterScroll = create("ScrollingFrame", {
		Name = "PlannerRosterScroll", Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, ScrollBarImageColor3 = C.line,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 132,
	}, left)
	create("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, rosterScroll)
	create("UIPadding", {
		PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 7),
	}, rosterScroll)

	local main = create("Frame", {
		Name = "PlannerMainColumn", Position = UDim2.new(0.295, 0, 0, 112),
		Size = UDim2.new(0.675, 0, 1, -136),
		BackgroundTransparency = 1, ZIndex = 132,
	}, screen)
	create("Frame", {Name = "PlannerRosterDivider", Position = UDim2.new(0.282, 0, 0, 76), Size = UDim2.new(0, 2, 1, -100), BackgroundColor3 = Color3.fromRGB(220, 231, 236), BackgroundTransparency = 0.18, BorderSizePixel = 0, ZIndex = 133}, screen)

	local focusedKey = selectedKey or characterKeys[1]
	local activeTab = "OVERVIEW"
	local drawPlanner

	local function addRosterGroup(groupTitle, keys, groupOrder)
		local group = create("Frame", {
			Name = "RosterGroup_" .. groupOrder,
			Size = UDim2.new(1, 0, 0, 1),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, LayoutOrder = groupOrder, ZIndex = 133,
		}, rosterScroll)
		makeText(group, groupTitle, UDim2.fromOffset(2, 0), UDim2.new(1, -4, 0, 25), 13, C.white, Enum.Font.GothamBold)
		local grid = create("Frame", {
			Name = "RosterCards", Position = UDim2.fromOffset(0, 29),
			Size = UDim2.new(1, 0, 0, 1), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, ZIndex = 133,
		}, group)
		local layout = create("UIGridLayout", {
			CellSize = UDim2.new(1/3, -6, 0, 112),
			CellPadding = UDim2.fromOffset(6, 7),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, grid)
		for index, characterKey in ipairs(keys) do
			local info = Assets.GetCharacterInfo(characterKey) or {}
			local owned = ownedInfo(characterKey)
			local selected = characterKey == focusedKey
			local card = create("TextButton", {
				Name = "Roster_" .. characterKey, LayoutOrder = index,
				BackgroundColor3 = selected and Color3.fromRGB(70, 79, 70) or Color3.fromRGB(29, 43, 56),
				BackgroundTransparency = selected and 0.02 or 0.12,
				BorderSizePixel = 0, Text = "", AutoButtonColor = true, ZIndex = 134,
			}, grid)
			corner(card, 5)
			if selected then stroke(card, C.gold, 0.08) else stroke(card, C.line, 0.82) end
			local portrait = create("ImageLabel", {
				Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -27),
				BackgroundColor3 = Color3.fromRGB(13, 21, 30), BackgroundTransparency = 0.08,
				BorderSizePixel = 0, Image = imageAsset(characterKey, "Portrait"),
				ScaleType = Enum.ScaleType.Crop, ZIndex = 135,
			}, card)
			corner(portrait, 4)
			local badge = makeText(card, owned and "CURRENT" or "PREVIEW",
				UDim2.new(0, 4, 1, -43), UDim2.new(1, -8, 0, 16), 9,
				owned and C.gold or C.blue, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			badge.BackgroundColor3 = C.navy
			badge.BackgroundTransparency = 0.08
			local name = makeText(card, info.Name or characterKey,
				UDim2.new(0, 2, 1, -25), UDim2.new(1, -4, 0, 21), 11, C.white, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			card.Activated:Connect(function()
				focusedKey = characterKey
				refreshRosterSelection()
				drawPlanner()
			end)
		end
		local rows = math.ceil(#keys / 3)
		group.Size = UDim2.new(1, 0, 0, 29 + rows * 119)
		return group
	end

	local ownedKeys, previewKeys = {}, {}
	for _, characterKey in ipairs(characterKeys) do
		if ownedInfo(characterKey) then table.insert(ownedKeys, characterKey) else table.insert(previewKeys, characterKey) end
	end
	local featuredKeys, featuredSet, remainingOwned, remainingPreview = {}, {}, {}, {}
	for index = 1, math.min(8, #characterKeys) do
		local key = characterKeys[index]
		table.insert(featuredKeys, key)
		featuredSet[key] = true
	end
	for _, key in ipairs(ownedKeys) do if not featuredSet[key] then table.insert(remainingOwned, key) end end
	for _, key in ipairs(previewKeys) do if not featuredSet[key] then table.insert(remainingPreview, key) end end
	addRosterGroup("FOCUS RESONATORS", featuredKeys, 1)
	if #remainingOwned > 0 then addRosterGroup("RESONATORS", remainingOwned, 2) end
	if #remainingPreview > 0 then addRosterGroup("PREVIEW", remainingPreview, 3) end

	local function refreshRosterSelection()
		for _, descendant in ipairs(rosterScroll:GetDescendants()) do
			if descendant:IsA("TextButton") and string.sub(descendant.Name, 1, 7) == "Roster_" then
				local isSelected = descendant.Name == ("Roster_" .. tostring(focusedKey))
				descendant.BackgroundColor3 = isSelected and Color3.fromRGB(70, 79, 70) or Color3.fromRGB(29, 43, 56)
				local outline = descendant:FindFirstChildOfClass("UIStroke")
				if outline then outline.Color = isSelected and C.gold or C.line; outline.Transparency = isSelected and 0.08 or 0.82 end
			end
		end
	end

	local function makeInfoPanel(name, titleValue, position, size)
		local frame = makePanel(main, name, position, size, C.panel, 0.015)
		makeText(frame, titleValue, UDim2.fromOffset(10, 4), UDim2.new(1, -20, 0, 28), 16, C.ink, Enum.Font.GothamBold)
		return frame
	end
	local function drawWeaponTile(parent, weaponKey, x, count, labelText)
		local tile = create("Frame", {
			Position = UDim2.new(x, 0, 0, 42), Size = UDim2.new(0, 82, 0, 92),
			BackgroundColor3 = Color3.fromRGB(68, 83, 91), BackgroundTransparency = 0.12,
			BorderSizePixel = 0, ZIndex = 135,
		}, parent)
		corner(tile, 4)
		local weaponInfo = weaponKey and Assets.GetWeaponInfo(weaponKey)
		local weaponArt = weaponKey and Assets.GetWeaponArt(weaponKey, "Icon") or ""
		if weaponArt and weaponArt ~= "" then
			create("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = weaponArt, ScaleType = Enum.ScaleType.Fit, ZIndex = 136}, tile)
		else
			makeText(tile, weaponInfo and string.sub(weaponInfo.Name or weaponKey, 1, 16) or "—",
				UDim2.fromOffset(4, 4), UDim2.new(1, -8, 1, -8), 10, C.white, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		end
		local tileLabel = makeText(tile, labelText or (weaponInfo and ("Lv. " .. tostring((weaponProgressFor(weaponKey) or {}).Level or 1)) or "—"),
			UDim2.new(0, 2, 1, -22), UDim2.new(1, -4, 0, 20), 10, C.white, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		tileLabel.BackgroundColor3 = C.navy
		tileLabel.BackgroundTransparency = 0.08
	end

	local function drawSkillDiamonds(parent, owned)
		local skillKeys = {"Attack1", "Attack2", "Attack3", "Ultimate", "Passive"}
		local skillData = owned and (owned.SkillLevels or owned.Skills) or {}
		for index, skillKey in ipairs(skillKeys) do
			local holder = create("Frame", {
				Position = UDim2.new((index - 1) * 0.19 + 0.025, 0, 0, 42),
				Size = UDim2.new(0.17, 0, 0, 96),
				BackgroundTransparency = 1, ZIndex = 135,
			}, parent)
			local diamond = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4),
				Size = UDim2.fromOffset(43, 43), Rotation = 45,
				BackgroundColor3 = Color3.fromRGB(70, 86, 96), BackgroundTransparency = 0.04,
				BorderSizePixel = 0, ZIndex = 136,
			}, holder)
			corner(diamond, 3)
			stroke(diamond, Color3.fromRGB(247, 249, 248), 0.28)
			local glyph = makeText(holder, ({"⚔","✧","◇","✦","✣"})[index],
				UDim2.new(0, 0, 0, 8), UDim2.new(1, 0, 0, 38), 22, C.white, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			local value = type(skillData) == "table" and (skillData[skillKey] or 1) or 1
			if type(value) == "table" then value = value.Level or 1 end
			local levelLabel = makeText(holder, "Lv." .. tostring(value) .. "/10",
				UDim2.new(0, 0, 0, 65), UDim2.new(1, 0, 0, 20), 11, C.gold, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
			levelLabel.BackgroundColor3 = C.navy
			levelLabel.BackgroundTransparency = 0.04
			corner(levelLabel, 9)
		end
	end

	drawPlanner = function()
		for _, child in ipairs(main:GetChildren()) do child:Destroy() end
		local info = Assets.GetCharacterInfo(focusedKey) or {}
		local owned = ownedInfo(focusedKey)
		local level = owned and tonumber(owned.Level) or 1
		local ascension = owned and math.clamp(math.floor(tonumber(owned.Ascension) or 0), 0, 6) or 0
		local copies = owned and tonumber(owned.Copies) or 0
		local portraitAsset = imageAsset(focusedKey, "Portrait")

		-- Focused resonator header.
		local header = makePanel(main, "FocusedResonator", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 42), C.navy, 0.08)
		local portrait = create("ImageLabel", {
			Position = UDim2.fromOffset(5, -3), Size = UDim2.fromOffset(48, 48),
			BackgroundColor3 = C.navy2, BackgroundTransparency = 0,
			Image = portraitAsset, ScaleType = Enum.ScaleType.Crop, ZIndex = 136,
		}, header)
		corner(portrait, 24)
		stroke(portrait, C.line, 0.3)
		makeText(header, info.Name or focusedKey, UDim2.fromOffset(61, 1), UDim2.new(0.45, -61, 0, 24), 19, C.white, Enum.Font.GothamBold)
		makeText(header, string.upper(tostring(info.Element or "UNKNOWN")) .. (owned and "  •  CURRENT" or "  •  PREVIEW"),
			UDim2.fromOffset(63, 23), UDim2.new(0.48, -63, 0, 16), 9, C.gold, Enum.Font.GothamBold)
		makeButton(header, "★  REMOVE FOCUS", UDim2.new(1, -174, 0.5, -15), UDim2.fromOffset(164, 30), function()
			focusedKey = selectedKey or characterKeys[1]
			drawPlanner()
		end, C.navy2)

		-- Tabs and active underline.
		local tabs = create("Frame", {
			Name = "PlannerTabs", Position = UDim2.new(0, 0, 0, 62),
			Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ZIndex = 133,
		}, main)
		local tabNames = {"OVERVIEW", "RESONATOR", "WEAPONS", "ECHOES", "SKILLS"}
		for index, tabName in ipairs(tabNames) do
			local tab = create("TextButton", {
				Position = UDim2.new((index - 1) / #tabNames, 0, 0, 0),
				Size = UDim2.new(1 / #tabNames, 0, 1, 0),
				BackgroundTransparency = 1, BorderSizePixel = 0,
				Text = tabName, TextColor3 = tabName == activeTab and C.white or Color3.fromRGB(184, 199, 207),
				TextSize = 13, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 135,
			}, tabs)
			if tabName == activeTab then
				create("Frame", {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(0.82, 0, 0, 3), BackgroundColor3 = C.gold, BorderSizePixel = 0, ZIndex = 136}, tab)
			end
			tab.Activated:Connect(function() activeTab = tabName; drawPlanner() end)
		end

		-- Level and resonance-chain strip.
		local summary = makePanel(main, "ProgressSummary", UDim2.new(0, 0, 0, 94), UDim2.new(1, 0, 0, 42), C.panel2, 0.015)
		makeText(summary, "Lv. " .. tostring(level), UDim2.fromOffset(14, 0), UDim2.new(0, 105, 1, 0), 16, C.ink, Enum.Font.GothamBold)
		makeText(summary, "✥  RESONANCE CHAIN  " .. tostring(copies) .. "     •     ASCENSION  " .. tostring(ascension) .. "/6",
			UDim2.fromOffset(120, 0), UDim2.new(1, -270, 1, 0), 14, C.ink, Enum.Font.GothamBold)
		makeButton(summary, "PROCEED  ›", UDim2.new(1, -132, 0.5, -15), UDim2.fromOffset(120, 30), function()
			activeTab = "RESONATOR"
			drawPlanner()
		end, Color3.fromRGB(199, 213, 220))

		local topY = 202
		if activeTab == "OVERVIEW" then
			-- Current/recommended weapon block and five diamond skill icons.
			local weaponPanel = makeInfoPanel("WeaponOverview", "Current Weapon   /   Recommended Weapon",
				UDim2.new(0, 0, 0, topY), UDim2.new(0.53, -5, 0, 154))
			local equippedWeapon = owned and owned.EquippedWeapon
			if equippedWeapon and Assets.GetWeaponInfo(equippedWeapon) then
				drawWeaponTile(weaponPanel, equippedWeapon, 0.035, 1, nil)
				makeText(weaponPanel, "›", UDim2.new(0, 101, 0, 65), UDim2.fromOffset(26, 30), 24, C.muted, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
				makeText(weaponPanel, "Recommended weapon data is not configured yet", UDim2.new(0.47, 0, 0, 53), UDim2.new(0.49, -8, 0, 42), 11, C.muted, Enum.Font.GothamMedium)
			else
				makeText(weaponPanel, "No weapon equipped", UDim2.fromOffset(14, 54), UDim2.new(0.46, -14, 0, 36), 12, C.muted, Enum.Font.GothamMedium)
				makeText(weaponPanel, "Recommended weapon data unavailable", UDim2.new(0.50, 0, 0, 54), UDim2.new(0.48, -8, 0, 36), 11, C.muted, Enum.Font.GothamMedium)
			end
			local skillPanel = makeInfoPanel("SkillsOverview", "Skills",
				UDim2.new(0.53, 5, 0, topY), UDim2.new(0.47, -5, 0, 154))
			drawSkillDiamonds(skillPanel, owned)

			-- Echoes: reserved for actual equipped Echo data, never fabricated.
			local echoPanel = makeInfoPanel("EchoOverview", "Current Echoes",
				UDim2.new(0, 0, 0, topY + 172), UDim2.new(0.68, -5, 0, 160))
			local recommendedEchoPanel = makeInfoPanel("RecommendedEchoes", "Recommended Echoes",
				UDim2.new(0.68, 5, 0, topY + 172), UDim2.new(0.32, -5, 0, 160))
			makeText(echoPanel, "No equipped Echo data available yet",
				UDim2.fromOffset(14, 47), UDim2.new(1, -28, 0, 38), 12, C.muted, Enum.Font.GothamMedium)
			makeText(recommendedEchoPanel, "Recommendations will appear here",
				UDim2.fromOffset(12, 47), UDim2.new(1, -24, 0, 44), 11, C.muted, Enum.Font.GothamMedium)
			local lineup = makeInfoPanel("RecommendedLineup", "Recommended Lineup (Beta)",
				UDim2.new(0, 0, 0, topY + 340), UDim2.new(1, 0, 1, -(topY + 346)))
			makeText(lineup, "Lineup recommendations are not connected yet",
				UDim2.fromOffset(16, 48), UDim2.new(1, -32, 0, 36), 13, C.ink, Enum.Font.GothamSemibold)
			makeText(lineup, "DATA SOURCE  •  PENDING INTEGRATION",
				UDim2.new(1, -250, 0, 10), UDim2.fromOffset(232, 20), 9, C.muted, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
		else
			local section = makeInfoPanel("PlannerTabContent", activeTab,
				UDim2.new(0, 0, 0, topY), UDim2.new(1, 0, 1, -topY))
			if activeTab == "RESONATOR" then
				makeText(section, "LEVEL  " .. tostring(level) .. "       ASCENSION  " .. tostring(ascension) .. " / 6",
					UDim2.fromOffset(16, 48), UDim2.new(1, -32, 0, 30), 16, C.ink, Enum.Font.GothamBold)
				makeText(section, "Resonance Chain  " .. tostring(copies),
					UDim2.fromOffset(16, 88), UDim2.new(1, -32, 0, 26), 13, C.muted, Enum.Font.GothamMedium)
			elseif activeTab == "WEAPONS" then
				local equippedWeapon = owned and owned.EquippedWeapon
				local weaponInfo = equippedWeapon and Assets.GetWeaponInfo(equippedWeapon)
				local progress = equippedWeapon and weaponProgressFor(equippedWeapon)
				makeText(section, weaponInfo and weaponInfo.Name or "No weapon equipped",
					UDim2.fromOffset(16, 48), UDim2.new(1, -32, 0, 28), 16, C.ink, Enum.Font.GothamBold)
				makeText(section, progress and ("Lv. " .. tostring(progress.Level) .. "   •   Rank " .. tostring(progress.Rank)) or "Weapon progression data unavailable",
					UDim2.fromOffset(16, 82), UDim2.new(1, -32, 0, 24), 13, C.muted, Enum.Font.GothamMedium)
			elseif activeTab == "SKILLS" then
				drawSkillDiamonds(section, owned)
			elseif activeTab == "ECHOES" then
				makeText(section, "Echo equipment data will appear here when the loadout system is connected.",
					UDim2.fromOffset(16, 48), UDim2.new(1, -32, 0, 40), 13, C.muted, Enum.Font.GothamMedium)
			end
		end
	end

	refreshRosterSelection()
	drawPlanner()
end)

local function cycleCharacter(direction)
	if #characterKeys == 0 then return end
	local currentIndex = table.find(characterKeys, selectedKey) or 1
	local nextIndex = ((currentIndex - 1 + direction) % #characterKeys) + 1
	showCharacter(characterKeys[nextIndex])
	characterCounter.Text = string.format("%02d / %02d", nextIndex, #characterKeys)
end

previousCharacter.MouseButton1Click:Connect(function() cycleCharacter(-1) end)
nextCharacter.MouseButton1Click:Connect(function() cycleCharacter(1) end)

local function clearGrid()
	for _, child in ipairs(grid:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") then child:Destroy() end
	end
end

local function getRarityColor(rarity)
	rarity = tonumber(rarity) or 4
	if rarity >= 5 then return Color3.fromRGB(242, 205, 132) end
	if rarity == 4 then return Color3.fromRGB(170, 139, 222) end
	if rarity == 3 then return Color3.fromRGB(126, 177, 211) end
	return Color3.fromRGB(135, 185, 160)
end

local function makeCard(key)
	local info = Assets.GetCharacterInfo(key)
	if not info then return end
	local owned = ownedInfo(key)
	local selected = selectedKey == key
	local rarityColor = getRarityColor(info.Rarity)
	local rosterIndex = table.find(characterKeys, key) or 1
	local cardY = 8 + (rosterIndex - 1) * 142
	local cardWidth = 112
	local cardHeight = 132
	local portraitSize = selected and 86 or 76

	-- A complete glass roster tile replaces the old floating portrait-only bubbles.
	local tile = create("Frame", {
		Name = "RosterTile_" .. key,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, cardY),
		Size = UDim2.fromOffset(cardWidth, cardHeight),
		BackgroundColor3 = selected and Color3.fromRGB(28, 37, 47) or Color3.fromRGB(8, 17, 27),
		BackgroundTransparency = selected and 0.12 or 0.42,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, grid)
	corner(tile, 8)
	local tileStroke = stroke(tile, selected and Color3.fromRGB(255, 231, 174) or rarityColor, selected and 0.08 or 0.72)
	tileStroke.Thickness = selected and 1.6 or 1

	local tileAccent = create("Frame", {
		Name = "RarityAccent",
		Position = UDim2.fromOffset(9, 5),
		Size = UDim2.new(1, -18, 0, 2),
		BackgroundColor3 = rarityColor,
		BackgroundTransparency = selected and 0.05 or 0.42,
		BorderSizePixel = 0,
		ZIndex = 11,
	}, tile)
	corner(tileAccent, 2)

	local halo = create("Frame", {
		Name = "RosterHalo",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(portraitSize + 12, portraitSize + 12),
		BackgroundColor3 = rarityColor,
		BackgroundTransparency = selected and 0.78 or 0.91,
		BorderSizePixel = 0,
		ZIndex = 11,
	}, tile)
	corner(halo, 999)

	local portrait = create("ImageButton", {
		Name = key,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 16),
		Size = UDim2.fromOffset(portraitSize, portraitSize),
		BackgroundColor3 = Color3.fromRGB(14, 22, 32),
		BackgroundTransparency = 0.02,
		Image = getImage(key, "Portrait"),
		ImageColor3 = owned and Color3.new(1, 1, 1) or Color3.fromRGB(170, 179, 190),
		ScaleType = Enum.ScaleType.Crop,
		AutoButtonColor = false,
		ClipsDescendants = true,
		LayoutOrder = rosterIndex,
		ZIndex = 13,
	}, tile)
	corner(portrait, 999)
	local portraitStroke = stroke(portrait, selected and Color3.fromRGB(255, 246, 220) or rarityColor, selected and 0.02 or 0.35)
	portraitStroke.Thickness = selected and 2.4 or 1.25

	local innerRim = create("Frame", {
		Name = "RosterInnerRim",
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		BackgroundTransparency = 1,
		ZIndex = 14,
	}, portrait)
	corner(innerRim, 999)
	local innerStroke = stroke(innerRim, Color3.fromRGB(246, 248, 255), selected and 0.28 or 0.78)
	innerStroke.Thickness = 1

	local crystal = create("Frame", {
		Name = "RarityCrystal",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -3, 0, 9),
		Size = UDim2.fromOffset(selected and 11 or 9, selected and 11 or 9),
		Rotation = 45,
		BackgroundColor3 = rarityColor,
		BorderSizePixel = 0,
		ZIndex = 16,
	}, portrait)
	stroke(crystal, Color3.fromRGB(255, 247, 224), 0.18)

	local name = label(tile, string.upper(info.Name or key), selected and 10 or 9,
		selected and Color3.fromRGB(255, 244, 216) or COLORS.Text, Enum.Font.GothamBold)
	name.Name = "RosterName"
	name.AnchorPoint = Vector2.new(0.5, 0)
	name.Position = UDim2.new(0.5, 0, 0, 106)
	name.Size = UDim2.new(1, -10, 0, 13)
	name.TextXAlignment = Enum.TextXAlignment.Center
	name.TextTruncate = Enum.TextTruncate.AtEnd
	name.ZIndex = 15

	local level = label(tile, owned and ("LV. " .. tostring(owned.Level or 1)) or "NOT OWNED",
		8, owned and Color3.fromRGB(177, 194, 207) or Color3.fromRGB(139, 151, 164), Enum.Font.GothamMedium)
	level.Name = "RosterLevel"
	level.AnchorPoint = Vector2.new(0.5, 0)
	level.Position = UDim2.new(0.5, 0, 0, 119)
	level.Size = UDim2.new(1, -10, 0, 10)
	level.TextXAlignment = Enum.TextXAlignment.Center
	level.ZIndex = 15

	if selected then
		local selectedMark = create("Frame", {
			Name = "SelectedMark",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -12, 0, 13),
			Size = UDim2.fromOffset(8, 8),
			Rotation = 45,
			BackgroundColor3 = Color3.fromRGB(255, 238, 190),
			BorderSizePixel = 0,
			ZIndex = 17,
		}, tile)
		stroke(selectedMark, Color3.fromRGB(255, 255, 240), 0.1)
	end

	portrait.MouseEnter:Connect(function()
		if not selected then
			TweenService:Create(tile, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundTransparency = 0.18,
			}):Play()
			TweenService:Create(halo, TweenInfo.new(0.14), {BackgroundTransparency = 0.82}):Play()
		end
	end)
	portrait.MouseLeave:Connect(function()
		if not selected then
			TweenService:Create(tile, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundTransparency = 0.42,
			}):Play()
			TweenService:Create(halo, TweenInfo.new(0.14), {BackgroundTransparency = 0.91}):Play()
		end
	end)
	portrait.Activated:Connect(function()
		showCharacter(key)
		refreshGrid()
	end)
end

rosterDrawerRefresh = function()
	for _, child in ipairs(rosterDrawerGrid:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIGridLayout") then child:Destroy() end
	end
	local query = string.lower(rosterDrawerSearch.Text or "")
	for index, key in ipairs(characterKeys) do
		local info = Assets.GetCharacterInfo(key)
		local displayName = tostring(info and info.Name or key)
		if query == "" or string.find(string.lower(displayName), query, 1, true) or string.find(string.lower(key), query, 1, true) then
			local owned = ownedInfo(key)
			local tile = create("ImageButton", {
				Name = "Roster_" .. key,
				BackgroundColor3 = Color3.fromRGB(15, 25, 38),
				BackgroundTransparency = 0.08,
				Image = getImage(key),
				ImageColor3 = owned and Color3.new(1,1,1) or Color3.fromRGB(130,136,145),
				ScaleType = Enum.ScaleType.Crop,
				LayoutOrder = index,
				AutoButtonColor = true,
				ZIndex = 143,
			}, rosterDrawerGrid)
			corner(tile, 8)
			local rarity = getRarityColor(info and info.Rarity)
			stroke(tile, rarity, 0.35)
			local tileName = label(tile, string.upper(displayName), 11, COLORS.Text, Enum.Font.GothamBold)
			tileName.Position = UDim2.new(0, 8, 1, -34)
			tileName.Size = UDim2.new(1, -16, 0, 18)
			tileName.TextXAlignment = Enum.TextXAlignment.Center
			tileName.ZIndex = 144
			local tileLevel = label(tile, owned and ("LV. " .. tostring(owned.Level or 1)) or "NOT OWNED", 9, COLORS.Muted, Enum.Font.GothamMedium)
			tileLevel.Position = UDim2.new(0, 8, 1, -18)
			tileLevel.Size = UDim2.new(1, -16, 0, 13)
			tileLevel.TextXAlignment = Enum.TextXAlignment.Center
			tileLevel.ZIndex = 144
			tile.MouseButton1Click:Connect(function()
				rosterDrawer.Visible = false
				showCharacter(key)
				refreshGrid()
			end)
		end
	end
end


refreshGrid = function()
	clearGrid()
	for index, key in ipairs(characterKeys) do
		makeCard(key)
		local card = grid:FindFirstChild(key)
		if card then card.LayoutOrder = index end
	end
	grid.CanvasSize = UDim2.fromOffset(0, math.max(grid.AbsoluteSize.Y, #characterKeys * 142 + 16))
	grid.CanvasPosition = Vector2.new(0, 0)
end

local function makeFilter(text)
	local button = create("TextButton", {
		Size = UDim2.fromOffset(62, 29),
		BackgroundColor3 = text == activeFilter and COLORS.Gold or COLORS.Panel2,
		Text = text,
		TextColor3 = text == activeFilter and COLORS.Background or COLORS.Text,
		TextSize = 10,
		Font = Enum.Font.GothamBold,
	}, filters)
	corner(button, 7)
	button.MouseButton1Click:Connect(function()
		activeFilter = text
		for _, item in ipairs(filters:GetChildren()) do
			if item:IsA("TextButton") then
				item.BackgroundColor3 = item.Text == activeFilter and COLORS.Gold or COLORS.Panel2
				item.TextColor3 = item.Text == activeFilter and COLORS.Background or COLORS.Text
			end
		end
		refreshGrid()
	end)
end

local SECTION_ICONS = {
	Overview = "⌂",
	Weapon = "⚔",
	Forte = "✧",
	ResonanceChain = "◇",
	Echoes = "◉",
	Outfits = "✦",
}
local SECTION_TITLES = {
	Overview = "Overview",
	Weapon = "Weapons",
	Forte = "Forte",
	ResonanceChain = "Resonance Chain",
	Echoes = "Echo",
	Outfits = "Outfits",
}
local SECTION_ORDER = {"Overview", "Weapon", "Forte", "ResonanceChain", "Echoes", "Outfits"}

-- Shared section title, positioned like the reference's upper-left heading.
title.Visible = false

local sectionHeader = create("Frame", {
	Name = "SectionHeader",
	Position = UDim2.new(0.075, 8, 0, -38),
	Size = UDim2.new(0.5, 0, 0, 38),
	BackgroundTransparency = 1,
	ZIndex = 80,
}, body)
sectionHeaderIcon = create("ImageLabel", {
	Name = "SectionHeaderIcon",
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.fromOffset(30, 30),
	BackgroundTransparency = 1,
	Image = Assets.Image(((Assets.CharacterUI or {}).SectionIcons or {}).Overview),
	ImageColor3 = Color3.fromRGB(245, 248, 255),
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 81,
}, sectionHeader)
sectionHeaderTitle = label(sectionHeader, "OVERVIEW", 18, Color3.fromRGB(245, 248, 255), Enum.Font.GothamBold)
sectionHeaderTitle.Position = UDim2.fromOffset(38, 1)
sectionHeaderTitle.Size = UDim2.new(1, -38, 0, 28)
sectionHeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
sectionHeaderTitle.ZIndex = 81
sectionHeaderSubtitle = label(sectionHeader, "RESONATOR ARCHIVE", 8, Color3.fromRGB(164, 180, 194), Enum.Font.GothamMedium)
sectionHeaderSubtitle.Position = UDim2.fromOffset(39, 25)
sectionHeaderSubtitle.Size = UDim2.new(1, -39, 0, 12)
sectionHeaderSubtitle.TextXAlignment = Enum.TextXAlignment.Left
sectionHeaderSubtitle.ZIndex = 81

updateSectionHeader = function(sectionKey)
	sectionHeaderTitle.Text = string.upper(SECTION_TITLES[sectionKey] or sectionKey)
	sectionHeaderIcon.Image = Assets.Image(((Assets.CharacterUI or {}).SectionIcons or {})[sectionKey])
	sectionHeaderSubtitle.Text = sectionKey == "Weapon" and "WEAPON ARCHIVE  /  ASCENSION  •  RANK"
		or (sectionKey == "ResonanceChain" and "RESONANCE DUPLICATES  /  SEQUENCES"
		or (sectionKey == "Forte" and "SKILL TREE  /  RESONANCE TALENTS" or "RESONATOR ARCHIVE"))
end

local sectionWaveSet = nil
local sectionWaveTarget = activeSection and 1 or 0
local sectionWaveSeparation = sectionWaveTarget

local function makeTab(sectionKey)
	local selected = activeSection == sectionKey
	local hasSectionArtwork = Assets.Image(((Assets.CharacterUI or {}).SectionIcons or {})[sectionKey]) ~= ""
	local isArtworkSection = (sectionKey == "Overview" or sectionKey == "Weapon" or sectionKey == "Forte") and hasSectionArtwork
	local button = create("TextButton", {
		Name = sectionKey,
		Size = UDim2.fromOffset(46, 46),
		BackgroundColor3 = selected and Color3.fromRGB(53, 48, 37) or Color3.fromRGB(7, 13, 20),
		BackgroundTransparency = isArtworkSection and 1 or (selected and 0.08 or 0.42),
		Text = hasSectionArtwork and "" or (SECTION_ICONS[sectionKey] or "◇"),
		TextColor3 = selected and Color3.fromRGB(255, 240, 190) or Color3.fromRGB(159, 179, 196),
		TextSize = 22,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Center,
		AutoButtonColor = false,
	}, tabs)
	button:SetAttribute("SectionTitle", SECTION_TITLES[sectionKey] or sectionKey)
	corner(button, 48)
	local outline = stroke(button, selected and Color3.fromRGB(255, 240, 190) or Color3.fromRGB(130, 153, 171), isArtworkSection and 1 or (selected and 0.22 or 0.84))
	local sectionIcon = create("ImageLabel", {
		Name = "SectionIcon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = isArtworkSection and UDim2.fromScale((selected and 1.12 or 1) * 1.15, (selected and 1.12 or 1) * 1.15) or UDim2.fromScale((selected and 0.70 or 0.62) * 1.15, (selected and 0.70 or 0.62) * 1.15),
		BackgroundTransparency = 1,
		Image = Assets.Image(((Assets.CharacterUI or {}).SectionIcons or {})[sectionKey]),
		ImageColor3 = selected and Color3.fromRGB(255, 247, 222) or (isArtworkSection and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(168, 184, 199)),
		ScaleType = Enum.ScaleType.Fit,
	}, button)
	-- White idle trace stays beside each tab; only the selected tab receives moving filaments.
	-- The navigation trace is now a single shared element behind the entire section list.

	button.MouseEnter:Connect(function()
		if not isArtworkSection then
			TweenService:Create(button, TweenInfo.new(0.13), {BackgroundTransparency = 0.05}):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		local isSelected = activeSection == sectionKey
		if not isArtworkSection then
			TweenService:Create(button, TweenInfo.new(0.13), {BackgroundTransparency = isSelected and 0.04 or 0.34}):Play()
		end
	end)
	button.MouseButton1Click:Connect(function()
		activeSection = sectionKey
		title.Text = SECTION_TITLES[sectionKey] or sectionKey
		updateSectionHeader(sectionKey)
		for _, tabButton in ipairs(tabs:GetChildren()) do
			if tabButton:IsA("TextButton") then
				local isSelected = tabButton.Name == sectionKey
				local isArtworkSectionTab = (tabButton.Name == "Overview" or tabButton.Name == "Weapon" or tabButton.Name == "Forte") and Assets.Image(((Assets.CharacterUI or {}).SectionIcons or {})[tabButton.Name]) ~= ""
				tabButton.BackgroundColor3 = isSelected and Color3.fromRGB(53, 48, 37) or Color3.fromRGB(7, 13, 20)
				tabButton.BackgroundTransparency = isArtworkSectionTab and 1 or (isSelected and 0.08 or 0.42)
				tabButton.TextColor3 = isSelected and Color3.fromRGB(255, 240, 190) or Color3.fromRGB(159, 179, 196)
				local icon = tabButton:FindFirstChild("SectionIcon")
				if icon then
					local baseScale = (isArtworkSectionTab and 1 or 0.62) * 1.15
					local targetScale = baseScale * (isSelected and 1.12 or 1)
					icon.ImageColor3 = isSelected and Color3.fromRGB(255, 247, 222) or (isArtworkSectionTab and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(168, 184, 199))
					TweenService:Create(icon, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Size = UDim2.fromScale(targetScale, targetScale),
					}):Play()
				end
				local tabStroke = tabButton:FindFirstChildOfClass("UIStroke")
				if tabStroke then
					tabStroke.Color = isSelected and Color3.fromRGB(255, 240, 190) or Color3.fromRGB(130, 153, 171)
					tabStroke.Transparency = isArtworkSectionTab and 1 or (isSelected and 0.22 or 0.84)
				end
			end
		end
		sectionWaveTarget = 1
		sectionWaveBurst = 1
		if selectedKey then
			renderSection(selectedKey)
		end
	end)
end

for _, sectionKey in ipairs(SECTION_ORDER) do
	makeTab(sectionKey)
end
updateSectionHeader(activeSection)

-- A single continuous white separator runs just to the right of the section buttons.
-- Only the selected button's vertical span blooms into the three moving filaments.
local sectionTrace = create("Frame", {
	Name = "SectionContinuousTrace",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0, 81, 0, -22),
	Size = UDim2.new(0, 1.5, 1, 44),
	BackgroundColor3 = Color3.fromRGB(245, 248, 255),
	BackgroundTransparency = 0.18,
	BorderSizePixel = 0,
	ZIndex = 1,
}, tabs)
local sectionTraceGradient = create("UIGradient", {
	Rotation = 90,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.16, 0.35),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.84, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, sectionTrace)
-- Diffuse golden smoke wisps behind the selector filaments (not hard-edged dots).
-- Roblox's soft smoke texture gives each wisp a feathered, cloud-like silhouette.
local sectionGlowClouds = {}
for cloudIndex = 1, 7 do
	local layers = {}
	for layerIndex = 1, 2 do
		local glow = create("ImageLabel", {
			Name = "SectionGlowCloud_" .. cloudIndex .. "_" .. layerIndex,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(81, 0),
			Size = UDim2.fromOffset(72, 42),
			BackgroundTransparency = 1,
			Image = "rbxasset://textures/particles/smoke_main.dds",
			ImageColor3 = layerIndex == 1 and Color3.fromRGB(255, 221, 151) or Color3.fromRGB(255, 244, 211),
			ImageTransparency = 1,
			ScaleType = Enum.ScaleType.Stretch,
			Rotation = (cloudIndex * 31 + layerIndex * 17) % 360,
			ZIndex = 1,
		}, tabs)
		layers[layerIndex] = glow
	end
	table.insert(sectionGlowClouds, {Layers = layers, Index = cloudIndex})
end

local sectionWaveParts = {}
-- Four continuous filaments share the same animated selector path.
local sectionWaveSamples = 440
for waveIndex = 1, sectionWaveSamples do
	local parts = {}
	for filament = 1, 4 do
		local part = create("Frame", {
			Name = "SectionContinuousWave_" .. waveIndex .. "_" .. filament,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(81, 0),
			Size = UDim2.fromOffset(2, filament == 1 and 3.0 or 2.3),
			BackgroundColor3 = filament == 1 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 240, 190),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, tabs)
		corner(part, 2)
		parts[filament] = part
	end
	table.insert(sectionWaveParts, {Parts = parts, Index = waveIndex})
end

local sectionWaveStarted = os.clock()
local sectionWaveBurst = 0
local sectionWaveConnection
sectionWaveConnection = RunService.Heartbeat:Connect(function(deltaTime)
	local elapsed = os.clock() - sectionWaveStarted
	sectionWaveBurst *= math.exp(-deltaTime * 2.6)
	sectionWaveSeparation += (sectionWaveTarget - sectionWaveSeparation) * math.min(1, deltaTime * 5.5)
	local separation = sectionWaveSeparation
	local tabsHeight = tabs.AbsoluteSize.Y
	local selectedButton = tabs:FindFirstChild(activeSection)
	local selectedCenterY = selectedButton and (selectedButton.Position.Y.Offset + selectedButton.Size.Y.Offset * 0.5) or -1000

	for _, cloud in ipairs(sectionGlowClouds) do
		local index = cloud.Index
		local phase = elapsed * (0.30 + index * 0.021) + index * 1.91
		local pulse = (math.sin(phase) + 1) * 0.5
		-- Keep the haze tightly wrapped around the same narrow corridor as the selector waves.
		local cloudY = selectedCenterY + math.sin(index * 1.31) * 30
			+ math.sin(elapsed * 0.30 + index * 2.2) * 8
		local wavePhase = cloudY * 0.052 - elapsed * 2.25
		local cloudX = 81 + math.sin(wavePhase) * 6.5
			+ math.sin(phase * 0.7) * 2.5
		local life = math.clamp(separation, 0, 1) * (0.10 + pulse * 0.42)
		for layerIndex, glow in ipairs(cloud.Layers) do
			local layerPhase = phase + (layerIndex - 1) * 1.2
			local sizePulse = 0.92 + (math.sin(layerPhase) + 1) * 0.09
			local width = (layerIndex == 1 and 64 or 50) * sizePulse
			local height = (layerIndex == 1 and 34 or 27) * (1.0 + pulse * 0.07)
			local offsetX = layerIndex == 1 and math.sin(phase * 0.8) * 3 or -math.sin(phase) * 2
			local offsetY = layerIndex == 1 and math.cos(phase * 0.7) * 4 or math.sin(phase * 0.9) * 3
			glow.Position = UDim2.fromOffset(cloudX + offsetX, cloudY + offsetY)
			glow.Size = UDim2.fromOffset(width, height)
			glow.Rotation = (index * 31 + layerIndex * 17 + elapsed * (layerIndex == 1 and 3 or -4)) % 360
			local baseTransparency = layerIndex == 1 and 0.82 or 0.88
			glow.ImageTransparency = 1 - (1 - baseTransparency) * life
			glow.ImageColor3 = layerIndex == 1
				and Color3.fromRGB(255, 218 + math.floor(pulse * 12), 151)
				or Color3.fromRGB(255, 245, 221)
		end
	end

	local function curvePoint(filament, y)
		local distance = math.abs(y - selectedCenterY)
		local mask = math.clamp(1 - distance / 82, 0, 1)
		local activation = separation * mask * mask * (3 - 2 * mask)
		if activation <= 0.001 then
			return 81, 1
		end

		local phaseOffset = filament == 2 and 0.72 or (filament == 3 and -0.88 or (filament == 4 and 1.48 or 0))
		local strandOffset = filament == 2 and -2.0 or (filament == 3 and 2.0 or (filament == 4 and -1.0 or 0))
		local amplitude = filament == 1 and 7.2 or (filament == 2 and 9.0 or (filament == 3 and 8.2 or 6.8))
		local speed = filament == 1 and 2.25 or (filament == 2 and 1.72 or (filament == 3 and 2.85 or 2.05))
		local targetTransparency = filament == 1 and 0.08 or (filament == 2 and 0.22 or (filament == 3 and 0.30 or 0.38))
		local spatialFrequency = filament == 1 and 0.052 or (filament == 2 and 0.046 or (filament == 3 and 0.061 or 0.049))
		local temporalFrequency = filament == 1 and 0.8 or (filament == 2 and 0.53 or 1.07)
		local strandPhase = y * spatialFrequency - elapsed * speed + phaseOffset
			+ math.sin(elapsed * temporalFrequency + y * 0.018) * (filament == 1 and 0.10 or 0.24)
		local secondaryMotion = math.sin(elapsed * (filament == 2 and 1.13 or (filament == 4 and 0.91 or 0.67))
			+ y * (filament == 3 and 0.031 or (filament == 4 and 0.027 or 0.024)) + phaseOffset) * (filament == 1 and 0.35 or (filament == 4 and 0.82 or 1.15))
		local burstMotion = math.sin(elapsed * (3.8 + filament * 0.37) + y * (0.035 + filament * 0.004)) * sectionWaveBurst * (filament == 1 and 2.0 or 3.2)
		-- The fourth strand sits closer to the center instead of sharing the full rightward lean.
		local rightwardLean = filament == 4 and 1.4 or 4.5
		local energizedAmplitude = amplitude * (1 + sectionWaveBurst * 0.78)
		local x = 81 + (rightwardLean + math.sin(strandPhase - sectionWaveBurst * 0.55) * energizedAmplitude + secondaryMotion + burstMotion + strandOffset) * activation
		local transparency = 1 - (1 - targetTransparency) * activation
		return x, transparency
	end

	-- Subtle moving gold iridescence: champagne, warm gold and pearl highlights.
	local function iridescentGold(filament, y)
		local phaseOffset = filament == 2 and 1.15 or (filament == 3 and -1.05 or 0)
		local shimmer = (math.sin(y * 0.018 - elapsed * 1.05 + phaseOffset) + 1) * 0.5
		local pearl = Color3.fromRGB(255, 250, 232)
		local champagne = Color3.fromRGB(255, 229, 169)
		local softGold = Color3.fromRGB(235, 190, 105)
		local honeyGold = Color3.fromRGB(205, 151, 66)
		if filament == 1 then
			return champagne:Lerp(pearl, math.clamp((shimmer - 0.35) * 1.35, 0, 0.78))
		elseif filament == 2 then
			return honeyGold:Lerp(champagne, 0.28 + shimmer * 0.58)
		elseif filament == 3 then
			return softGold:Lerp(pearl, math.clamp((shimmer - 0.2) * 1.05, 0, 0.62))
		end
		return champagne:Lerp(softGold, 0.24 + shimmer * 0.38)
	end

	for _, wave in ipairs(sectionWaveParts) do
		local y1 = ((wave.Index - 1) / sectionWaveSamples) * tabsHeight
		local y2 = (wave.Index / sectionWaveSamples) * tabsHeight
		for filament, part in ipairs(wave.Parts) do
			if part.Parent then
				local x1, transparency1 = curvePoint(filament, y1)
				local x2, transparency2 = curvePoint(filament, y2)
				part.BackgroundTransparency = (transparency1 + transparency2) * 0.5
				part.BackgroundColor3 = iridescentGold(filament, (y1 + y2) * 0.5)
				if part.BackgroundTransparency < 0.999 then
					local dx = x2 - x1
					local dy = y2 - y1
					part.Position = UDim2.fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5)
					-- Extra overlap hides sub-pixel seams where adjacent rotated strokes meet.
					part.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + 4.0, filament == 1 and 2.6 or 1.9)
					part.Rotation = math.deg(math.atan2(dy, dx))
				end
			end
		end
	end
end)

local function arrangeSectionNavigation()
	local buttons = {}
	for _, sectionKey in ipairs(SECTION_ORDER) do
		local button = tabs:FindFirstChild(sectionKey)
		if button then table.insert(buttons, button) end
	end
	local height = tabs.AbsoluteSize.Y
	if height <= 0 then height = 430 end
	local step = 100
	local totalHeight = (#buttons - 1) * step + 72
	local startY = math.max(0, (height - totalHeight) / 2) + 34
	for index, button in ipairs(buttons) do
		button.AnchorPoint = Vector2.new(0, 0)
		button.Size = UDim2.fromOffset(72, 72)
		-- Center each 72px button in the 81px space left of the separator.
		button.Position = UDim2.fromOffset(-8, startY + (index - 1) * step)
		button.TextXAlignment = Enum.TextXAlignment.Center
		local icon = button:FindFirstChild("SectionIcon")
		if icon then
			icon.Image = Assets.Image(((Assets.CharacterUI or {}).SectionIcons or {})[button.Name])
			local isSelected = button.Name == activeSection
			local isArtworkSectionTab = (button.Name == "Overview" or button.Name == "Weapon" or button.Name == "Forte") and Assets.Image(((Assets.CharacterUI or {}).SectionIcons or {})[button.Name]) ~= ""
			local baseScale = (isArtworkSectionTab and 1 or 0.62) * 1.15
			icon.ImageColor3 = isSelected and Color3.fromRGB(255, 247, 222) or (isArtworkSectionTab and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(168, 184, 199))
			icon.Size = UDim2.fromScale(baseScale * (isSelected and 1.12 or 1), baseScale * (isSelected and 1.12 or 1))
		end
	end
end
arrangeSectionNavigation()
tabs:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrangeSectionNavigation)
body:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrangeSectionNavigation)

search:GetPropertyChangedSignal("Text"):Connect(refreshGrid)


closeArchive = function(source)
	if not gui.Enabled then
		return
	end

	local wasOpenedFromNavigation = openedFromNavigation
	local blurTween = TweenService:Create(archiveBlur, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = 0})
	blurTween:Play()
	gui.Enabled = false
	if launcherGui then
		launcherGui.Enabled = not wasOpenedFromNavigation
	end
	openedFromNavigation = false

	if source ~= "Navigation" then
		Controller.CharactersClosed:Fire("User")
	end
end

close.Activated:Connect(function()
	closeArchive("User")
end)

Controller.CloseCharacters.Event:Connect(function()
	closeArchive("Navigation")
end)

local function openArchive(characterKey, source)
	refreshData()
	openedFromNavigation = source == "Navigation"
	if launcherGui then
		launcherGui.Enabled = not openedFromNavigation
	end
	gui.Enabled = true
	TweenService:Create(archiveBlur, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = 16}):Play()
	refreshGrid()
	if characterKey and Assets.GetCharacterInfo(characterKey) then
		showCharacter(characterKey)
	elseif not selectedKey and characterKeys[1] then
		showCharacter(characterKeys[1])
	elseif selectedKey then
		showCharacter(selectedKey)
	end
end

Controller.OpenCharacters.Event:Connect(openArchive)

-- Standalone launcher remains visible while the archive ScreenGui is closed.
local playerGui = player:WaitForChild("PlayerGui")
local oldLauncher = playerGui:FindFirstChild("CharacterArchiveLauncher")
if oldLauncher then oldLauncher:Destroy() end

launcherGui = create("ScreenGui", {
	Name = "CharacterArchiveLauncher",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 20,
}, playerGui)
launcherGui.Enabled = false

local launcher = create("TextButton", {
	Name = "OpenCharacters",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 14, 0.5, 0),
	Size = UDim2.fromOffset(54, 54),
	BackgroundColor3 = Color3.fromRGB(13, 22, 32),
	BackgroundTransparency = 0.12,
	BorderSizePixel = 0,
	Text = "◈",
	TextColor3 = Color3.fromRGB(232, 239, 245),
	TextSize = 25,
	Font = Enum.Font.GothamMedium,
	AutoButtonColor = true,
}, launcherGui)
corner(launcher, 27)
stroke(launcher, Color3.fromRGB(180, 199, 215), 0.32)

local launcherHint = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 0, 1, 3),
	Size = UDim2.new(1, 0, 0, 16),
	Text = "RESONATORS",
	TextColor3 = Color3.fromRGB(220, 229, 237),
	TextSize = 8,
	Font = Enum.Font.GothamBold,
}, launcher)

launcher.MouseButton1Click:Connect(function()
	Controller.ShowCharacter(selectedKey, "Launcher")
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or UserInputService:GetFocusedTextBox() then return end
	if input.KeyCode == Enum.KeyCode.C then
		if gui.Enabled then closeArchive("User") else openArchive(selectedKey, "Keyboard") end
	elseif input.KeyCode == Enum.KeyCode.Escape and gui.Enabled then
		closeArchive("User")
	end
end)

refreshGrid()
