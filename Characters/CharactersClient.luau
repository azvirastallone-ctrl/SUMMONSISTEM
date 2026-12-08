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
	Background = Color3.fromRGB(2, 4, 7),
	Panel = Color3.fromRGB(8, 13, 19),
	Panel2 = Color3.fromRGB(17, 24, 32),
	Panel3 = Color3.fromRGB(27, 35, 44),
	Line = Color3.fromRGB(105, 120, 135),
	Text = Color3.fromRGB(239, 243, 248),
	Muted = Color3.fromRGB(169, 183, 198),
	Gold = Color3.fromRGB(224, 231, 239),
	Blue = Color3.fromRGB(176, 201, 222),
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
	create("UIStroke", {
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
	BackgroundColor3 = Color3.fromRGB(8, 15, 24), BackgroundTransparency = 1,
}, body)

local statHeader = label(left, "Combat Attributes", 12, COLORS.Text, Enum.Font.GothamBold)
statHeader.Position = UDim2.fromOffset(10, 88)
statHeader.Size = UDim2.new(1, -20, 0, 18)
statHeader.Visible = false

local levelText = label(left, "Lv. 1 / 90", 17, COLORS.Text, Enum.Font.GothamMedium)
levelText.Position = UDim2.fromOffset(8, 88)
levelText.Size = UDim2.new(1, -16, 0, 25)

local levelBarBack = create("Frame", {
	Name = "LevelBarBack", Position = UDim2.fromOffset(8, 116),
	Size = UDim2.new(1, -16, 0, 5), BackgroundColor3 = Color3.fromRGB(224, 231, 239),
}, left)
corner(levelBarBack, 3)
local levelBar = create("Frame", {
	Name = "LevelBar", Size = UDim2.new(0, 0, 1, 0),
	BackgroundColor3 = COLORS.Gold,
}, levelBarBack)
corner(levelBar, 3)

local rarityText = label(left, "◇  ◇  ◇  ◇  ◇  ◇", 19, COLORS.Text, Enum.Font.GothamBold)
rarityText.Position = UDim2.fromOffset(8, 60)
rarityText.Size = UDim2.new(1, -16, 0, 24)

local statusLine = create("Frame", {
	Position = UDim2.fromOffset(8, 126), Size = UDim2.new(1, -16, 0, 1),
	BackgroundColor3 = COLORS.Line, BackgroundTransparency = 0.42,
}, left)

local statContent = create("ScrollingFrame", {
	Name = "ResonatorSectionContent", Position = UDim2.fromOffset(0, 132),
	Size = UDim2.new(1, 0, 1, -190), BackgroundTransparency = 1,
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

-- Center stage: use the character's registered banner background and summon
-- artwork as a 2D presentation until a live 3D Resonator rig is configured.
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
	ZIndex = 5,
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

local detailName = label(left, "SELECT A CHARACTER", 23, COLORS.Text, Enum.Font.GothamBold)
detailName.Position = UDim2.fromOffset(8, 2)
detailName.Size = UDim2.new(1, -16, 0, 34)
detailName.TextWrapped = true
detailName.TextTruncate = Enum.TextTruncate.AtEnd

local detailMeta = label(left, "—", 11, COLORS.Muted, Enum.Font.GothamMedium)
detailMeta.Position = UDim2.fromOffset(8, 36)
detailMeta.Size = UDim2.new(1, -42, 0, 20)

local elementIcon = create("ImageLabel", {
	Name = "ElementIcon",
	Position = UDim2.new(1, -32, 0, 36),
	Size = UDim2.fromOffset(20, 20),
	BackgroundTransparency = 1,
	Image = "",
	ScaleType = Enum.ScaleType.Fit,
	Visible = false,
}, left)

local ownership = label(left, "CHARACTER PREVIEW", 9, COLORS.Muted, Enum.Font.GothamMedium)
ownership.Position = UDim2.fromOffset(8, 58)
ownership.Size = UDim2.new(1, -16, 0, 16)

local tabs = create("Frame", {
	Name = "SectionTabs", Position = UDim2.new(0.002, 0, 0.13, 0),
	Size = UDim2.new(0, 62, 0.76, 0), BackgroundTransparency = 1,
}, body)

-- Dedicated section workspace, separate from the left stats panel.
local sectionContent = create("ScrollingFrame", {
	Name = "ResonatorContextPanel",
	Visible = false,
	Position = UDim2.new(0.705, 0, 0.13, 0),
	Size = UDim2.new(0.205, 0, 0.76, 0),
	BackgroundColor3 = Color3.fromRGB(5, 10, 16),
	BackgroundTransparency = 0.10,
	BorderSizePixel = 0,
	ScrollBarThickness = 2,
	ScrollBarImageColor3 = Color3.fromRGB(177, 199, 216),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ClipsDescendants = true,
}, body)
corner(sectionContent, 5)
stroke(sectionContent, Color3.fromRGB(150, 170, 188), 0.82)
local content = statContent
local contextContent = sectionContent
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
	Text = "UPGRADE CHARACTER",
	TextColor3 = Color3.fromRGB(8, 15, 23),
	TextSize = 12,
	Font = Enum.Font.GothamBold,
	AutoButtonColor = true,
	Visible = false,
}, left)
corner(upgradeCharacterButton, 5)
upgradeCharacterButton.MouseButton1Click:Connect(function()
	if selectedKey then
		overviewPage = "Upgrade"
		renderSection(selectedKey)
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
	BackgroundTransparency = 0.34,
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
	Name = "CharacterRoster", Visible = true, Position = UDim2.new(0.925, 0, 0.10, 0),
	Size = UDim2.new(0.065, 0, 0.82, 0),
	BackgroundColor3 = Color3.fromRGB(8, 14, 21),
	BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 2, ScrollBarImageColor3 = Color3.fromRGB(190, 204, 215),
	ScrollingEnabled = true, AutomaticCanvasSize = Enum.AutomaticSize.None,
	CanvasSize = UDim2.new(0, 0, 0, 0), ClipsDescendants = true,
}, body)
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
	Text = "✧  ASCENSION PLANNER",
	TextColor3 = COLORS.Text, TextSize = 10,
	Font = Enum.Font.GothamBold, BorderSizePixel = 0, ZIndex = 95,
}, top)
corner(ascensionPlannerButton, 18)
stroke(ascensionPlannerButton, Color3.fromRGB(169, 197, 219), 0.72)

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
local refreshGrid

local function getImage(_key, _presentation)
	-- Character portraits are intentionally disabled until the 3D rigs
	-- and their animations are added to the CharacterModels library.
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
		Position = UDim2.fromOffset(7, 6),
		Size = UDim2.fromOffset(19, 19),
		BackgroundTransparency = 1,
		Image = Assets.Image(((Assets.CharacterUI or {}).StatIcons or {})[titleText] or ((Assets.CharacterUI or {}).StatIcons or {})[string.upper(titleText)]),
		ScaleType = Enum.ScaleType.Fit,
	}, row)
	local leftText = label(row, titleText, 13, Color3.fromRGB(218, 226, 233), Enum.Font.GothamMedium)
	leftText.Position = UDim2.fromOffset(32, 0)
	leftText.Size = UDim2.new(0.60, -32, 1, 0)
	local rightText = label(row, tostring(valueText), 13, COLORS.Text, Enum.Font.GothamSemibold)
	rightText.Position = UDim2.new(0.60, 0, 0, 0)
	rightText.Size = UDim2.new(0.40, -8, 1, 0)
	rightText.TextXAlignment = Enum.TextXAlignment.Right
	return row
end

local function actionButton(text, callback, enabled)
	local button = create("TextButton", {
		Size = UDim2.new(1, -8, 0, 40),
		BackgroundColor3 = enabled == false and COLORS.Panel3 or COLORS.Gold,
		Text = text,
		TextColor3 = enabled == false and COLORS.Muted or COLORS.Background,
		TextSize = 12,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = enabled ~= false,
		Active = enabled ~= false,
	}, content)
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

local function weaponActionButton(textValue, iconKey, fallbackGlyph, callback, enabled)
	local button = actionButton(textValue, callback, enabled)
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
	if currentTrack then
		pcall(function() currentTrack:Stop() currentTrack:Destroy() end)
		currentTrack = nil
	end
	currentModel = nil
	for _, child in ipairs(viewportWorld:GetChildren()) do child:Destroy() end
	characterViewport.Visible = false

	-- Keep the registered 2D artwork visible as the fallback presentation.
	-- A configured 3D model may render above it, but must not erase the artwork.
	local presentation = Config.CharacterPresentation or {}
	if presentation.Enabled ~= true then return end

	local modelFolder = folder:FindFirstChild(presentation.ModelFolder or "CharacterModels")
	local sectionModels = presentation.SectionModels or {}
	local modelName = sectionModels[activeSection] or key
	local modelTemplate = modelFolder and modelFolder:FindFirstChild(modelName)
	if not modelTemplate or not modelTemplate:IsA("Model") then return end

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
	local focus = boundsCFrame.Position + Vector3.new(0, boundsSize.Y * 0.06, 0)
	local distance = largest * 2.15
	viewportCamera.CFrame = CFrame.new(
		focus + Vector3.new(distance * 0.12, boundsSize.Y * 0.08, distance),
		focus
	)
	characterViewport.Visible = true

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

local function renderMoreStats(key)
	openDetailPanel("More Stats", "RESONATOR ARCHIVE  /  COMPLETE COMBAT ATTRIBUTES")
	local stats = Config.CharacterStats[key] or {}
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
			for index, col in ipairs(columns) do
				local cell = label(row, values[index], index == 4 and 13 or 11, index == 4 and COLORS.Text or Color3.fromRGB(205, 215, 224), index == 4 and Enum.Font.GothamBold or Enum.Font.GothamMedium)
				cell.Position = UDim2.new(col[2], 0, 0, 0)
				cell.Size = UDim2.new(col[3], 0, 1, 0)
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

local function renderUpgrade(key, owned)
	openDetailPanel("Upgrade Character", "RESONATOR ARCHIVE  /  LEVELS  •  ASCENSION  •  LIMIT BREAK")
	sectionLabel("UPGRADE CHARACTER", COLORS.Text)
	
	local stats = Config.CharacterStats[key] or {}
	local level = tonumber(owned.Level) or 1
	local maxLevel = tonumber(owned.MaxLevel) or 15
	local ascension = tonumber(owned.Ascension) or 0
	local oro = tonumber((archiveData.Currencies or {}).Oro) or 0
	local costs = Config.Progression.LevelCosts or {Base = 250, PerLevel = 175}
	local targetBox = create("TextBox", {
		Size = UDim2.new(1, -8, 0, 38), BackgroundColor3 = COLORS.Panel3,
		TextColor3 = COLORS.Text, PlaceholderColor3 = COLORS.Muted,
		Text = tostring(math.min(maxLevel, level + 1)), PlaceholderText = "Target level",
		TextSize = 13, Font = Enum.Font.GothamBold, ClearTextOnFocus = false,
	}, content)
	corner(targetBox, 6)
	local costLabel = label(content, "ORO REQUIRED: —  |  AVAILABLE: " .. formatNumber(oro), 10, COLORS.Muted, Enum.Font.GothamBold)
	costLabel.Size = UDim2.new(1, -8, 0, 22)
	local function updateCost()
		local target = math.floor(tonumber(targetBox.Text) or 0)
		if target <= level or target > maxLevel then costLabel.Text = "TARGET MUST BE " .. (level + 1) .. " - " .. maxLevel return end
		local total = 0
		for nextLevel = level + 1, target do total += math.floor((tonumber(costs.Base) or 0) + nextLevel * (tonumber(costs.PerLevel) or 0)) end
		costLabel.Text = "ORO REQUIRED: " .. formatNumber(total) .. "  |  AVAILABLE: " .. formatNumber(oro)
	end
	targetBox:GetPropertyChangedSignal("Text"):Connect(updateCost)
	updateCost()
	actionButton("CONFIRM LEVEL UP", function()
		local target = math.floor(tonumber(targetBox.Text) or 0)
		local ok, err = requestAction("LevelUp", {Character = key, TargetLevel = target})
		if ok then refreshGrid() renderSection(key) else note("Level up failed: " .. tostring(err)) end
	end, level < maxLevel)

	sectionLabel("NEXT LEVEL PREVIEW", COLORS.Gold)
	local growth = stats.GrowthPerLevel or {}
	local hasGrowth = false
	for _, statKey in ipairs({"HP", "ATK", "DEF"}) do
		local amount = tonumber(growth[statKey])
		if amount then
			hasGrowth = true
			local base = tonumber((stats.Base and stats.Base[statKey]) or stats[statKey]) or 0
			infoRow(statKey .. " / NEXT LEVEL", formatNumber(base + amount * level))
		end
	end
	

	local nextAscension = ascension + 1
	if nextAscension <= 6 then
		local requirement = (Config.Progression.AscensionCosts or {})[nextAscension] or {}
		local requiredLevel = nextAscension == 6 and 90 or nextAscension * 15
		sectionLabel(nextAscension == 6 and "LIMIT BREAK" or ("ASCENSION " .. nextAscension), COLORS.Gold)
		infoRow("REQUIRED LEVEL", requiredLevel)
		infoRow("CURRENT LEVEL", level)
		infoRow("ORO REQUIRED", formatNumber(requirement.Gold or 0))
		local inventory = archiveData.Inventory or {}
		local flowerKey = (Config.Progression.CharacterFlowers or {})[key] or (key .. "Flower")
		local flowerCount = (Config.Progression.AscensionFlowerCount or {})[nextAscension] or 0
		infoRow("CHARACTER FLOWER", tostring(inventory[flowerKey] or 0) .. " / " .. flowerCount)
		for itemKey, amount in pairs(requirement.Materials or {}) do
			if itemKey ~= flowerKey then infoRow(itemKey, tostring(inventory[itemKey] or 0) .. " / " .. amount) end
		end
		sectionLabel("ASCENSION EFFECT PREVIEW", COLORS.Gold)
		local ascensionEffects = (stats.AscensionBonuses or {})[nextAscension]
		local effectCount = 0
		for statName, amount in pairs(ascensionEffects or {}) do
			infoRow("+" .. string.upper(tostring(statName)), tostring(amount))
			effectCount += 1
		end
		
		actionButton(nextAscension == 6 and "UNLOCK LIMIT BREAK" or "ASCEND RESONATOR", function()
			local ok, err = requestAction("AscendCharacter", {Character = key})
			if ok then refreshGrid() renderSection(key) else note("Ascension failed: " .. tostring(err)) end
		end, level >= requiredLevel)
	else
		sectionLabel("MAXIMUM ASCENSION REACHED", COLORS.Green)
	end
	actionButton("BACK TO OVERVIEW", function() overviewPage = "Summary" renderSection(key) end, true)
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
	local header = create("Frame", {
		Size = UDim2.new(1, -8, 0, 30),
		BackgroundTransparency = 1,
	}, content)
	local title = label(header, titleText, 11, COLORS.Text, Enum.Font.GothamBold)
	title.Position = UDim2.fromOffset(0, 0)
	title.Size = UDim2.new(1, -42, 1, 0)
	title.TextXAlignment = Enum.TextXAlignment.Left
	local dots = overviewDotsButton(header, callback)
	dots.AnchorPoint = Vector2.new(1, 0.5)
	dots.Position = UDim2.new(1, 0, 0.5, 0)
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
	local stats = Config.CharacterStats[key] or {}
	local level = owned and (tonumber(owned.Level) or 1) or 1
	local maxLevel = owned and (tonumber(owned.MaxLevel) or 15) or 15
	levelText.Text = "Lv. " .. level .. " / " .. maxLevel
	levelBar.Size = UDim2.new(math.clamp(level / math.max(1, maxLevel), 0, 1), 0, 1, 0)
	if overviewPage == "MoreStats" then renderMoreStats(key) return end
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
		BackgroundColor3 = Color3.fromRGB(20, 31, 43),
		BackgroundTransparency = 0.16,
		BorderSizePixel = 0,
		Text = "·  ·  ·",
		TextColor3 = Color3.fromRGB(224, 233, 241),
		TextSize = 18,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = true,
	}, content)
	corner(moreStatsButton, 12)
	stroke(moreStatsButton, Color3.fromRGB(164, 187, 207), 0.78)
	moreStatsButton.MouseButton1Click:Connect(function()
		overviewPage = "MoreStats"
		renderSection(key)
	end)

	local roleHeader = overviewSectionHeader("COMBAT ROLES", function()
		overviewPage = "Role"
		renderSection(key)
	end)
	roleHeader.Size = UDim2.new(1, -4, 0, 25)
	local role = stats.CombatType or info.CombatRole or info.Role or info.CombatType or "UNASSIGNED"
	local roleStrip = create("Frame", {
		Name = "CombatRoleIcons",
		Size = UDim2.new(1, -4, 0, 34),
		BackgroundTransparency = 1,
	}, content)
	local roleList = type(role) == "table" and role or {role}
	local roleIcons = ((Assets.CharacterUI or {}).RoleIcons or {})
	for index, roleName in ipairs(roleList) do
		local normalized = tostring(roleName):gsub("%s+", "")
		local roleButton = create("TextButton", {
			Name = "Role_" .. normalized,
			Position = UDim2.fromOffset((index - 1) * 34, 1),
			Size = UDim2.fromOffset(30, 30),
			BackgroundColor3 = Color3.fromRGB(19, 30, 42),
			BackgroundTransparency = 0.34,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = true,
		}, roleStrip)
		corner(roleButton, 15)
		local iconId = roleIcons[normalized] or roleIcons[tostring(roleName)] or ""
		local roleIcon = create("ImageLabel", {
			Name = "RoleIcon",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(21, 21),
			BackgroundTransparency = 1,
			Image = Assets.Image(iconId),
			ScaleType = Enum.ScaleType.Fit,
		}, roleButton)
		if roleIcon.Image == "" then
			local fallback = label(roleButton, "✦", 19, COLORS.Text, Enum.Font.GothamBold)
			fallback.Size = UDim2.fromScale(1, 1)
			fallback.TextXAlignment = Enum.TextXAlignment.Center
		end
		roleButton.MouseButton1Click:Connect(function()
			overviewPage = "Role"
			renderSection(key)
		end)
	end

	upgradeCharacterButton.Visible = true
	upgradeCharacterButton.Active = owned ~= nil
	upgradeCharacterButton.AutoButtonColor = owned ~= nil
	upgradeCharacterButton.BackgroundTransparency = owned ~= nil and 0 or 0.35
	upgradeCharacterButton.TextColor3 = owned ~= nil and Color3.fromRGB(8, 15, 23) or COLORS.Muted
	
	
end

local selectedWeaponKey = nil
local selectedSkillKey = "CounterAttack"
local selectedEchoSlot = "Cost4"
local selectedResonanceNode = 1
local selectedSkinKey = nil
local weaponUpgradeTab = "Level"
local weaponExpSelection = {WeaponExpSmall = 0, WeaponExpMedium = 0, WeaponExpLarge = 0}
local weaponOverlayMode = nil

-- Separate weapon Switch / Upgrade workspaces. They replace the data panel
-- without covering the Resonator artwork, and hide the section/character rails.
local weaponOverlay = create("Frame", {
	Name = "WeaponWorkspace",
	Position = UDim2.fromScale(0, 0),
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(3, 8, 16),
	BackgroundTransparency = 0.38,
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
	Position = UDim2.new(0.035, 0, 0.105, 0),
	Size = UDim2.new(0.93, 0, 0.84, 0),
	BackgroundTransparency = 1,
	ZIndex = 111,
}, weaponOverlay)

local function weaponProgressFor(weaponKey)
	return (archiveData.WeaponProgress or {})[weaponKey] or {
		Level = 1, Ascension = 0, Rank = 1, MaxLevel = 20, BaseATK = 0,
		SecondaryStatName = "—", SecondaryStatValue = "—",
	}
end

local function weaponLevelCap(ascension)
	local caps = ((Config.WeaponProgression or {}).LevelCapByAscension) or {20,30,40,50,60,70,80,90}
	return caps[math.clamp(tonumber(ascension) or 0, 0, #caps - 1) + 1] or 20
end

local function weaponLevelCost(level)
	local costs = ((Config.WeaponProgression or {}).LevelCosts) or {}
	return math.floor((tonumber(costs.Base) or 0) + (level + 1) * (tonumber(costs.PerLevel) or 0))
end

local function weaponButton(parent, textValue, position, size, callback, enabled)
	local button = create("TextButton", {
		Position = position, Size = size,
		BackgroundColor3 = enabled == false and Color3.fromRGB(34, 43, 53) or Color3.fromRGB(225, 232, 239),
		BackgroundTransparency = enabled == false and 0.25 or 0.02,
		BorderSizePixel = 0, Text = textValue,
		TextColor3 = enabled == false and COLORS.Muted or Color3.fromRGB(8, 15, 23),
		TextSize = 13, Font = Enum.Font.GothamBold,
		AutoButtonColor = enabled ~= false, Active = enabled ~= false,
		ZIndex = 113,
	}, parent)
	corner(button, 3)
	if enabled ~= false then button.MouseButton1Click:Connect(callback) end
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

local function hideWeaponOverlay()
	weaponOverlay.Visible = false
	weaponOverlayMode = nil
	tabs.Visible = true
	grid.Visible = true
	left.Visible = true
	sectionContent.Visible = false
end

local function openWeaponSwitch(key)
	if not key or not Assets.GetCharacterInfo(key) then return end
	weaponOverlayMode = "Switch"
	weaponOverlay.Visible = true
	weaponOverlay.Active = true
	weaponOverlayTitle.Visible = true
	weaponOverlayBody.Visible = true
	weaponOverlayTitle.Text = "WEAPON SWITCH"
	tabs.Visible = false
	grid.Visible = false
	left.Visible = false
	sectionContent.Visible = false
	for _, child in ipairs(weaponOverlayBody:GetChildren()) do child:Destroy() end

	local weaponKeys = {}
	local characterInfo = Assets.GetCharacterInfo(key)
	local characterClass = characterInfo and characterInfo.Class
	for weaponKey, count in pairs(archiveData.Weapons or {}) do
		local weaponInfo = Assets.GetWeaponInfo(weaponKey)
		local compatible = weaponInfo and (not characterClass or characterClass == "" or not weaponInfo.Class or weaponInfo.Class == "" or weaponInfo.Class == characterClass)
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

	local listPanel = create("ScrollingFrame", {
		Name = "WeaponInventoryGrid",
		Position = UDim2.new(0.015, 0, 0.015, 0),
		Size = UDim2.new(0.24, 0, 0.94, 0),
		BackgroundColor3 = Color3.fromRGB(5, 12, 21),
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = COLORS.Muted,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 112,
	}, weaponOverlayBody)
	corner(listPanel, 4)
	stroke(listPanel, Color3.fromRGB(143, 164, 184), 0.84)
	create("UIPadding", {
		PaddingTop = UDim.new(0, 32), PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
	}, listPanel)
	local gridLayout = create("UIGridLayout", {
		CellSize = UDim2.new(0, 100, 0, 108),
		CellPadding = UDim2.fromOffset(7, 7),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, listPanel)
	local header = weaponOverlayText(weaponOverlayBody, "SELECT A WEAPON", UDim2.new(0.025, 0, 0.005, 0), UDim2.new(0.30, 0, 0, 22), 11, COLORS.Muted, Enum.Font.GothamBold)
	header.ZIndex = 114

	local detailPanel = create("Frame", {
		Name = "SelectedWeaponDetails",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 16),
		Size = UDim2.new(0.31, 0, 0.88, 0),
		BackgroundColor3 = Color3.fromRGB(5, 12, 21),
		BackgroundTransparency = 0.20,
		BorderSizePixel = 0,
		ZIndex = 112,
	}, weaponOverlayBody)
	corner(detailPanel, 4)
	stroke(detailPanel, Color3.fromRGB(143, 164, 184), 0.84)

	local equipped = (ownedInfo(key) or {}).EquippedWeapon
	local function showSelected(weaponKey)
		for _, child in ipairs(detailPanel:GetChildren()) do child:Destroy() end
		local info = Assets.GetWeaponInfo(weaponKey)
		local prog = weaponProgressFor(weaponKey)
		if not info then return end
		weaponOverlayText(detailPanel, info.Name or weaponKey, UDim2.fromOffset(18, 18), UDim2.new(1, -36, 0, 30), 17, COLORS.Gold, Enum.Font.GothamBold)
		weaponOverlayText(detailPanel, "Lv. " .. prog.Level .. "/" .. prog.MaxLevel .. "     RANK " .. prog.Rank, UDim2.fromOffset(18, 52), UDim2.new(1, -36, 0, 22), 11, COLORS.Muted, Enum.Font.GothamMedium)
		weaponOverlayText(detailPanel, "ATK                         " .. formatNumber(prog.BaseATK), UDim2.fromOffset(18, 88), UDim2.new(1, -36, 0, 26), 13, COLORS.Text, Enum.Font.GothamSemibold)
		weaponOverlayText(detailPanel, (prog.SecondaryStatName or info.SecondaryStatName or "SECONDARY STAT") .. "     " .. tostring(prog.SecondaryStatValue or "—"), UDim2.fromOffset(18, 118), UDim2.new(1, -36, 0, 26), 12, COLORS.Text, Enum.Font.GothamMedium)
		weaponOverlayText(detailPanel, "Rank " .. prog.Rank .. "  " .. tostring(info.PassiveName or "Weapon Skill"), UDim2.fromOffset(18, 164), UDim2.new(1, -36, 0, 28), 12, COLORS.Gold, Enum.Font.GothamBold)
		weaponOverlayText(detailPanel, info.Description or "", UDim2.fromOffset(18, 196), UDim2.new(1, -36, 0, 104), 11, COLORS.Muted, Enum.Font.Gotham)
		weaponButton(detailPanel, equipped == weaponKey and "CURRENTLY EQUIPPED" or "SWITCH", UDim2.new(0, 18, 1, -58), UDim2.new(1, -36, 0, 42), function()
			local ok, err = requestAction("EquipWeapon", {Character = key, Weapon = weaponKey})
			if ok then
				hideWeaponOverlay()
				refreshGrid()
				renderSection(key)
			else
				weaponOverlayText(detailPanel, err == "WeaponPathMismatch" and "This weapon belongs to a different Path." or ("Could not switch: " .. tostring(err)), UDim2.new(0, 18, 1, -88), UDim2.new(1, -36, 0, 24), 10, COLORS.Red)
			end
		end, equipped ~= weaponKey)
	end

	for index, weaponKey in ipairs(weaponKeys) do
		local info = Assets.GetWeaponInfo(weaponKey)
		local rarity = tonumber(info.Rarity) or 3
		local rarityColor = rarity >= 5 and Color3.fromRGB(235, 204, 135) or (rarity == 4 and Color3.fromRGB(173, 146, 220) or Color3.fromRGB(133, 183, 208))
		local card = create("TextButton", {
			Name = "WeaponCard_" .. weaponKey,
			BackgroundColor3 = weaponKey == equipped and Color3.fromRGB(48, 63, 78) or Color3.fromRGB(19, 29, 41),
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			Text = "",
			LayoutOrder = index,
			ZIndex = 113,
		}, listPanel)
		corner(card, 4)
		stroke(card, rarityColor, weaponKey == equipped and 0.05 or 0.42)
		local iconId = Assets.GetWeaponArt(weaponKey, "Icon")
		local icon = create("ImageLabel", {
			Position = UDim2.new(0.12, 0, 0.05, 0),
			Size = UDim2.new(0.76, 0, 0.65, 0),
			BackgroundTransparency = 1,
			Image = iconId,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 114,
		}, card)
		local name = label(card, info.Name or weaponKey, 9, COLORS.Text, Enum.Font.GothamMedium)
		name.Position = UDim2.new(0, 3, 0.70, 0)
		name.Size = UDim2.new(1, -6, 0, 24)
		name.TextWrapped = true
		name.TextXAlignment = Enum.TextXAlignment.Center
		name.ZIndex = 114
		card.Activated:Connect(function()
			selectedWeaponKey = weaponKey
			weaponExpSelection = {WeaponExpSmall = 0, WeaponExpMedium = 0, WeaponExpLarge = 0}
			showSelected(weaponKey)
		end)
	end
	if selectedWeaponKey and Assets.GetWeaponInfo(selectedWeaponKey) then showSelected(selectedWeaponKey) end
end

local function openWeaponUpgrade(key)
	if not key or not Assets.GetCharacterInfo(key) then return end
	if not selectedWeaponKey or not Assets.GetWeaponInfo(selectedWeaponKey) then
		local owned = ownedInfo(key)
		selectedWeaponKey = owned and owned.EquippedWeapon
	end
	if not selectedWeaponKey or not Assets.GetWeaponInfo(selectedWeaponKey) then
		weaponOverlayMode = "Upgrade"
		weaponOverlay.Visible = true
		weaponOverlay.Active = true
		weaponOverlayTitle.Visible = true
		weaponOverlayBody.Visible = true
		weaponOverlayTitle.Text = "WEAPON UPGRADE"
		tabs.Visible = false
		grid.Visible = false
		left.Visible = false
		sectionContent.Visible = false
		for _, child in ipairs(weaponOverlayBody:GetChildren()) do child:Destroy() end
		weaponOverlayText(weaponOverlayBody, "Select or equip a weapon first to upgrade it.", UDim2.new(0.12, 0, 0.12, 0), UDim2.new(0.76, 0, 0, 42), 15, COLORS.Text, Enum.Font.GothamMedium)
		return
	end
	weaponOverlayMode = "Upgrade"
	weaponOverlay.Visible = true
	weaponOverlay.Active = true
	weaponOverlayTitle.Visible = true
	weaponOverlayBody.Visible = true
	weaponOverlayTitle.Text = "WEAPON UPGRADE"
	tabs.Visible = false
	grid.Visible = false
	left.Visible = false
	sectionContent.Visible = false
	for _, child in ipairs(weaponOverlayBody:GetChildren()) do child:Destroy() end
	local weaponKey = selectedWeaponKey
	local info = weaponKey and Assets.GetWeaponInfo(weaponKey)
	if not info then return end
	local progress = weaponProgressFor(weaponKey)
	local ownedCopies = tonumber((archiveData.Weapons or {})[weaponKey]) or 0
	local oro = tonumber((archiveData.Currencies or {}).Oro) or 0
	local inventory = archiveData.Inventory or {}
	local cap = weaponLevelCap(progress.Ascension)

	local nav = create("Frame", {
		Position = UDim2.new(0.015, 0, 0.015, 0), Size = UDim2.new(0.075, 0, 0.96, 0),
		BackgroundTransparency = 1, ZIndex = 112,
	}, weaponOverlayBody)
	weaponButton(nav, "LEVEL", UDim2.new(0, 0, 0.08, 0), UDim2.new(1, 0, 0, 52), function()
		weaponUpgradeTab = "Level"
		openWeaponUpgrade(key)
	end, weaponUpgradeTab ~= "Level")
	weaponButton(nav, "RANK", UDim2.new(0, 0, 0.19, 0), UDim2.new(1, 0, 0, 52), function()
		weaponUpgradeTab = "Rank"
		openWeaponUpgrade(key)
	end, weaponUpgradeTab ~= "Rank")

	local details = create("Frame", {
		Position = UDim2.new(0.11, 0, 0.02, 0), Size = UDim2.new(0.40, 0, 0.94, 0),
		BackgroundColor3 = Color3.fromRGB(5, 12, 21), BackgroundTransparency = 0.30,
		BorderSizePixel = 0, ZIndex = 112,
	}, weaponOverlayBody)
	corner(details, 4)
	stroke(details, Color3.fromRGB(143, 164, 184), 0.86)
	weaponOverlayText(details, info.Name or weaponKey, UDim2.fromOffset(18, 16), UDim2.new(1, -36, 0, 30), 18, COLORS.Gold, Enum.Font.GothamBold)
	weaponOverlayText(details, "Lv. " .. progress.Level .. "   /   " .. cap .. "       ASCENSION " .. progress.Ascension .. "/7", UDim2.fromOffset(18, 52), UDim2.new(1, -36, 0, 24), 12, COLORS.Text, Enum.Font.GothamMedium)
	weaponOverlayText(details, "ATK       " .. formatNumber(progress.BaseATK), UDim2.fromOffset(18, 88), UDim2.new(1, -36, 0, 28), 14, COLORS.Text, Enum.Font.GothamSemibold)
	weaponOverlayText(details, tostring(progress.SecondaryStatName) .. "       " .. tostring(progress.SecondaryStatValue), UDim2.fromOffset(18, 120), UDim2.new(1, -36, 0, 28), 13, COLORS.Text, Enum.Font.GothamMedium)

	local materialPanel = create("Frame", {
		Position = UDim2.new(0, 14, 0.43, 0), Size = UDim2.new(1, -28, 0.52, 0),
		BackgroundTransparency = 1, ZIndex = 112,
	}, details)
	if weaponUpgradeTab == "Level" then
		weaponOverlayText(materialPanel, "WEAPON EXP MATERIALS", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 24), 11, COLORS.Muted, Enum.Font.GothamBold)
		if progress.Level < cap then
			local materialDefinitions = {
				{Key = "WeaponExpSmall", Name = "EXP Material S", EXP = 100},
				{Key = "WeaponExpMedium", Name = "EXP Material M", EXP = 500},
				{Key = "WeaponExpLarge", Name = "EXP Material L", EXP = 2000},
			}
			local selectedEXP = 0
			for index, definition in ipairs(materialDefinitions) do
				local have = tonumber(inventory[definition.Key]) or 0
				local chosen = math.clamp(math.floor(tonumber(weaponExpSelection[definition.Key]) or 0), 0, math.min(have, 20))
				weaponExpSelection[definition.Key] = chosen
				selectedEXP += chosen * definition.EXP
				local y = 32 + (index - 1) * 43
				weaponOverlayText(materialPanel, definition.Name .. "   +" .. definition.EXP .. " EXP", UDim2.new(0, 0, 0, y), UDim2.new(0.55, 0, 0, 28), 11, COLORS.Text, Enum.Font.GothamMedium)
				weaponOverlayText(materialPanel, tostring(chosen) .. " / " .. tostring(have), UDim2.new(0.57, 0, 0, y), UDim2.new(0.19, 0, 0, 28), 11, COLORS.Muted, Enum.Font.GothamMedium)
				weaponButton(materialPanel, "−", UDim2.new(0.77, 0, 0, y), UDim2.new(0.09, 0, 0, 28), function()
					weaponExpSelection[definition.Key] = math.max(0, chosen - 1)
					openWeaponUpgrade(key)
				end, chosen > 0)
				weaponButton(materialPanel, "+", UDim2.new(0.88, 0, 0, y), UDim2.new(0.09, 0, 0, 28), function()
					weaponExpSelection[definition.Key] = math.min(have, 20, chosen + 1)
					openWeaponUpgrade(key)
				end, chosen < math.min(have, 20))
			end
			local projectedLevel = progress.Level
			local projectedEXP = (tonumber(progress.Experience) or 0) + selectedEXP
			local expConfig = ((Config.WeaponProgression or {}).ExperiencePerLevel) or {}
			local function expRequired(level)
				return math.max(1, math.floor((tonumber(expConfig.Base) or 500) + level * (tonumber(expConfig.PerLevel) or 100)))
			end
			while projectedLevel < cap and projectedEXP >= expRequired(projectedLevel) do
				projectedEXP -= expRequired(projectedLevel)
				projectedLevel += 1
			end
			if projectedLevel >= cap then projectedEXP = 0 end
			local oroCost = 0
			for level = progress.Level + 1, projectedLevel do oroCost += weaponLevelCost(level - 1) end
			local expNeed = expRequired(progress.Level)
			weaponOverlayText(materialPanel, "EXP  " .. tostring(progress.Experience or 0) .. " / " .. expNeed .. "     +" .. selectedEXP, UDim2.new(0, 0, 0, 166), UDim2.new(1, 0, 0, 24), 11, COLORS.Muted, Enum.Font.GothamMedium)
			weaponOverlayText(materialPanel, "Lv. " .. progress.Level .. "  »  Lv. " .. projectedLevel .. "       ATK " .. formatNumber(progress.BaseATK) .. "  »  " .. formatNumber(math.floor((tonumber(info.BaseATK) or 0) + (projectedLevel - 1) * (tonumber(info.ATKPerLevel) or 0))), UDim2.new(0, 0, 0, 194), UDim2.new(1, 0, 0, 28), 11, COLORS.Gold, Enum.Font.GothamBold)
			weaponOverlayText(materialPanel, "Oro cost: " .. formatNumber(oroCost) .. "     Available: " .. formatNumber(oro), UDim2.new(0, 0, 0, 228), UDim2.new(1, 0, 0, 24), 11, COLORS.Text)
			weaponButton(materialPanel, "UPGRADE WEAPON", UDim2.new(0, 0, 0, 266), UDim2.new(1, -8, 0, 42), function()
				local ok, err = requestAction("AddWeaponExperience", {Character = key, Weapon = weaponKey, Materials = weaponExpSelection})
				if ok then
					weaponExpSelection = {WeaponExpSmall = 0, WeaponExpMedium = 0, WeaponExpLarge = 0}
					openWeaponUpgrade(key)
				else
					weaponOverlayText(materialPanel, "Upgrade failed: " .. tostring(err), UDim2.new(0, 0, 0, 314), UDim2.new(1, 0, 0, 34), 11, COLORS.Red)
				end
			end, selectedEXP > 0 and oro >= oroCost)
		else
			local ascension = progress.Ascension + 1
			local requirements = ((Config.WeaponProgression or {}).AscensionCosts or {})[ascension]
			if requirements then
				local ironHave = tonumber(inventory.Iron) or 0
				local coreHave = tonumber(inventory.WeaponCore) or 0
				local oroCost = tonumber(requirements.Oro) or 0
				local ironCost = tonumber(requirements.Iron) or 0
				local coreCost = tonumber(requirements.WeaponCore) or 0
				weaponOverlayText(materialPanel, "ASCENSION " .. progress.Ascension .. "  »  " .. ascension, UDim2.new(0, 0, 0, 34), UDim2.new(1, 0, 0, 26), 15, COLORS.Gold, Enum.Font.GothamBold)
				weaponOverlayText(materialPanel, "Oro       " .. formatNumber(oroCost) .. "   /   " .. formatNumber(oro), UDim2.new(0, 0, 0, 70), UDim2.new(1, 0, 0, 24), 12, COLORS.Text)
				weaponOverlayText(materialPanel, "Iron      " .. ironCost .. "   /   " .. ironHave, UDim2.new(0, 0, 0, 100), UDim2.new(1, 0, 0, 24), 12, COLORS.Text)
				weaponOverlayText(materialPanel, "Weapon Core      " .. coreCost .. "   /   " .. coreHave, UDim2.new(0, 0, 0, 130), UDim2.new(1, 0, 0, 24), 12, COLORS.Text)
				local canAscend = oro >= oroCost and ironHave >= ironCost and coreHave >= coreCost
				weaponButton(materialPanel, "ASCEND WEAPON", UDim2.new(0, 0, 0, 170), UDim2.new(1, -8, 0, 42), function()
					local ok, err = requestAction("AscendWeapon", {Character = key, Weapon = weaponKey})
					if ok then openWeaponUpgrade(key) else
						weaponOverlayText(materialPanel, "Ascension failed: " .. tostring(err), UDim2.new(0, 0, 0, 218), UDim2.new(1, 0, 0, 34), 11, COLORS.Red)
					end
				end, canAscend)
			else
				weaponOverlayText(materialPanel, "MAXIMUM ASCENSION REACHED", UDim2.new(0, 0, 0, 45), UDim2.new(1, 0, 0, 30), 13, COLORS.Gold, Enum.Font.GothamBold)
			end
		end
	else
		local rank = tonumber(progress.Rank) or 1
		local maxRank = ((Config.WeaponProgression or {}).MaxRank) or 5
		weaponOverlayText(materialPanel, "DUPLICATE CONSUMPTION", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 24), 11, COLORS.Muted, Enum.Font.GothamBold)
		weaponOverlayText(materialPanel, "RANK " .. rank .. "   »   RANK " .. math.min(rank + 1, maxRank), UDim2.new(0, 0, 0, 38), UDim2.new(1, 0, 0, 28), 16, COLORS.Gold, Enum.Font.GothamBold)
		weaponOverlayText(materialPanel, "Copies owned: " .. ownedCopies .. "     Required: 2 (one duplicate is consumed)", UDim2.new(0, 0, 0, 76), UDim2.new(1, 0, 0, 42), 12, COLORS.Text)
		weaponOverlayText(materialPanel, tostring(info.PassiveName or "Weapon Skill") .. " improves with each rank.", UDim2.new(0, 0, 0, 122), UDim2.new(1, 0, 0, 42), 11, COLORS.Muted)
		weaponButton(materialPanel, "UNLOCK NEXT RANK", UDim2.new(0, 0, 0, 176), UDim2.new(1, -8, 0, 42), function()
			local ok, err = requestAction("RefineWeapon", {Character = key, Weapon = weaponKey})
			if ok then openWeaponUpgrade(key) else
				weaponOverlayText(materialPanel, "Refinement failed: " .. tostring(err), UDim2.new(0, 0, 0, 224), UDim2.new(1, 0, 0, 34), 11, COLORS.Red)
			end
		end, ownedCopies >= 2 and rank < maxRank)
		if rank >= maxRank then
			weaponOverlayText(materialPanel, "MAXIMUM RANK REACHED", UDim2.new(0, 0, 0, 224), UDim2.new(1, 0, 0, 24), 11, COLORS.Gold, Enum.Font.GothamBold)
		end
	end

	local art = Assets.GetWeaponArt(weaponKey, "Full")
	if art == "" then art = Assets.GetWeaponArt(weaponKey, "Artwork") end
	if art == "" then art = Assets.GetWeaponArt(weaponKey, "Portrait") end
	if art == "" then art = Assets.GetWeaponArt(weaponKey, "Icon") end
	local weaponImage = create("ImageLabel", {
		Name = "WeaponUpgradeArtwork",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.76, 0, 0.52, 0),
		Size = UDim2.new(0.39, 0, 0.86, 0),
		BackgroundTransparency = 1,
		Image = art,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 112,
	}, weaponOverlayBody)
end

weaponOverlayClose.Activated:Connect(function()
	hideWeaponOverlay()
	if selectedKey then renderSection(selectedKey) end
end)

local function renderWeapons(key, owned)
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

	local selectedInfo = selectedWeaponKey and Assets.GetWeaponInfo(selectedWeaponKey)
	local progress = selectedWeaponKey and weaponProgressFor(selectedWeaponKey)
	sectionLabel("WEAPON", COLORS.Text)
	if selectedInfo and progress then
		local rarity = tonumber(selectedInfo.Rarity) or 3
		local rarityColor = rarity >= 5 and Color3.fromRGB(242, 205, 132)
			or (rarity == 4 and Color3.fromRGB(170, 139, 222) or Color3.fromRGB(126, 177, 211))
		local weaponName = label(content, selectedInfo.Name or selectedWeaponKey, 17, rarityColor, Enum.Font.GothamBold)
		weaponName.Size = UDim2.new(1, -8, 0, 25)
		local weaponLevel = label(content, "Lv. " .. progress.Level .. "/" .. progress.MaxLevel, 11, COLORS.Text, Enum.Font.GothamMedium)
		weaponLevel.Size = UDim2.new(1, -8, 0, 20)
		local ascension = label(content, string.rep("◇  ", 7 - (progress.Ascension or 0)) .. string.rep("◆  ", progress.Ascension or 0), 12, COLORS.Muted, Enum.Font.GothamBold)
		ascension.Size = UDim2.new(1, -8, 0, 22)
		infoRow("ATK", formatNumber(progress.BaseATK))
		infoRow(progress.SecondaryStatName or selectedInfo.SecondaryStatName or "SECONDARY STAT", progress.SecondaryStatValue or "—")
		sectionLabel("WEAPON SKILL", COLORS.Gold)
		local skillTitle = label(content, "Rank " .. tostring(progress.Rank) .. "  " .. tostring(selectedInfo.PassiveName or "Weapon Passive"), 11, COLORS.Text, Enum.Font.GothamBold)
		skillTitle.Size = UDim2.new(1, -8, 0, 22)
		local description = label(content, selectedInfo.Description or "", 10, COLORS.Muted, Enum.Font.Gotham)
		description.Size = UDim2.new(1, -8, 0, 0)
		description.AutomaticSize = Enum.AutomaticSize.Y
		description.TextWrapped = true
		description.TextYAlignment = Enum.TextYAlignment.Top
		local equippedText = label(content, equipped == selectedWeaponKey and "EQUIPPED" or "NOT EQUIPPED", 9, equipped == selectedWeaponKey and COLORS.Green or COLORS.Muted, Enum.Font.GothamBold)
		equippedText.Size = UDim2.new(1, -8, 0, 18)
		weaponActionButton("SWITCH", "Switch", "⇄", function()
			openWeaponSwitch(key)
		end, true)
		weaponActionButton("UPGRADE", "Upgrade", "⚒", function()
			weaponUpgradeTab = "Level"
			openWeaponUpgrade(key)
		end, true)
	else
		note("No weapon is available.")
	end

	-- Keep the character stage clear while browsing equipment as well.
	-- Weapon art can be added to its own dedicated presentation later.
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
	local forte = Config.ForteProgression or {}
	local maxLevel = math.clamp(math.floor(tonumber(forte.MaxLevel) or 10), 1, 10)
	local skills = owned.Skills or {}
	local characterInfo = Assets.GetCharacterInfo(key) or {}
	local element = characterInfo.Element or "Unknown"
	local materialKey = (forte.ElementMaterials or {})[element]
	local materialInfo = materialKey and ((Assets.ForteMaterials or {})[materialKey]) or nil
	local materialName = materialInfo and materialInfo.Name or (materialKey or "UNCONFIGURED")
	local inventory = archiveData.Inventory or {}
	local oro = tonumber((archiveData.Currencies or {}).Oro) or 0

	sectionLabel("FORTE  /  INDEPENDENT TALENT GROWTH", COLORS.Text)
	local intro = label(content, "Each talent levels independently up to " .. maxLevel .. ".", 9, COLORS.Muted, Enum.Font.Gotham)
	intro.Size = UDim2.new(1, -8, 0, 22)
	intro.TextWrapped = true

	local skillIndex = 0
	for _, group in ipairs(FORTE_GROUPS) do
		sectionLabel(group.Name, COLORS.Gold)
		local subtitle = label(content, group.Subtitle, 8, COLORS.Muted, Enum.Font.GothamMedium)
		subtitle.Size = UDim2.new(1, -8, 0, 14)
		for _, skillKey in ipairs(group.Skills) do
			if table.find(Config.Progression.SkillKeys or {}, skillKey) then
				skillIndex += 1
				local info = FORTE_INFO[skillKey] or {skillKey, ""}
				local level = math.clamp(math.floor(tonumber(skills[skillKey]) or 1), 1, maxLevel)
				local selected = selectedSkillKey == skillKey
				local button = create("TextButton", {
					Size = UDim2.new(1, -8, 0, 34),
					BackgroundColor3 = selected and Color3.fromRGB(44, 62, 78) or Color3.fromRGB(16, 25, 35),
					BackgroundTransparency = selected and 0.02 or 0.22,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
				}, content)
				corner(button, 4)
				stroke(button, selected and COLORS.Gold or COLORS.Line, selected and 0.34 or 0.88)

				local indexLabel = label(button, string.format("%02d", skillIndex), 8, selected and COLORS.Gold or COLORS.Muted, Enum.Font.GothamBold)
				indexLabel.Position = UDim2.fromOffset(7, 0)
				indexLabel.Size = UDim2.fromOffset(23, 34)
				local name = label(button, string.upper(info[1]), 8, COLORS.Text, Enum.Font.GothamBold)
				name.Position = UDim2.fromOffset(32, 0)
				name.Size = UDim2.new(1, -82, 1, 0)
				name.TextTruncate = Enum.TextTruncate.AtEnd
				local levelLabel = label(button, string.format("%d/%d", level, maxLevel), 9, COLORS.Gold, Enum.Font.GothamBold)
				levelLabel.Position = UDim2.new(1, -48, 0, 0)
				levelLabel.Size = UDim2.fromOffset(40, 34)
				levelLabel.TextXAlignment = Enum.TextXAlignment.Right
				button.Activated:Connect(function()
					selectedSkillKey = skillKey
					renderSection(key)
				end)
			end
		end
	end

	clearContext()
	local info = FORTE_INFO[selectedSkillKey] or {selectedSkillKey, ""}
	local currentLevel = math.clamp(math.floor(tonumber(skills[selectedSkillKey]) or 1), 1, maxLevel)
	local isMax = currentLevel >= maxLevel
	local nextLevel = math.min(maxLevel, currentLevel + 1)
	local goldCost, materialCost = getForteCosts(currentLevel)
	local materialOwned = materialKey and (tonumber(inventory[materialKey]) or 0) or 0
	local canAffordGold = oro >= goldCost
	local canAffordMaterial = materialKey ~= nil and materialOwned >= materialCost
	local effectLines = getForteEffectLines(key, selectedSkillKey, currentLevel)

	contextHeading("TALENT DETAILS")
	contextRow("SELECTED TALENT", info[1])
	contextRow("CURRENT RANK", string.format("LEVEL %d  /  %d", currentLevel, maxLevel))
	contextNote(info[2])

	local progressTrack = create("Frame", {
		Size = UDim2.new(1, -8, 0, 7),
		BackgroundColor3 = Color3.fromRGB(29, 40, 52),
		BorderSizePixel = 0,
	}, contextContent)
	corner(progressTrack, 3)
	for levelIndex = 1, maxLevel do
		local segment = create("Frame", {
			Position = UDim2.new((levelIndex - 1) / maxLevel, 1, 0, 0),
			Size = UDim2.new(1 / maxLevel, -2, 1, 0),
			BackgroundColor3 = levelIndex <= currentLevel and COLORS.Gold or Color3.fromRGB(65, 79, 92),
			BorderSizePixel = 0,
		}, progressTrack)
		corner(segment, 2)
	end

	contextHeading("EFFECT PREVIEW")
	if #effectLines > 0 then
		for _, effectLine in ipairs(effectLines) do
			contextRow(effectLine.Name, effectLine.Current .. "  →  " .. effectLine.Next)
		end
	else
		contextNote("Character-specific effect values are not configured yet. The upgrade system is ready to read these values once the exact skill specifications are defined.")
	end

	contextHeading("UPGRADE REQUIREMENTS")
	contextRow("ELEMENT MATERIAL", materialName, tostring(materialOwned) .. " owned  /  " .. (isMax and "MAX LEVEL" or tostring(materialCost) .. " required"))
	contextRow("ORO", isMax and "—" or formatNumber(goldCost), isMax and "No further upgrade" or (formatNumber(oro) .. " available"))
	if isMax then
		contextButton("MAXIMUM LEVEL REACHED", function() end, false)
	else
		local enabled = canAffordGold and canAffordMaterial
		local buttonText = enabled and ("UPGRADE TO LEVEL " .. nextLevel)
			or (not canAffordGold and "INSUFFICIENT ORO" or "MISSING ELEMENT MATERIAL")
		contextButton(buttonText, function()
			local success, err = requestAction("UpgradeSkill", {
				Character = key,
				Skill = selectedSkillKey,
			})
			renderSection(key)
			if not success then
				local errorText = tostring(err)
				if errorText:find("MissingMaterial:", 1, true) then
					errorText = "You do not have enough " .. materialName .. "."
				elseif errorText == "InsufficientOro" then
					errorText = "You do not have enough Oro."
				elseif errorText == "SkillMaxLevel" then
					errorText = "This talent has reached its maximum level."
				else
					errorText = "Upgrade failed: " .. errorText
				end
				contextNote(errorText)
			end
		end, enabled)
	end
	contextNote("Forte levels are independent from character level and ascension. Characters of the same element share the same material.")
end

local function renderResonance(key, owned)
	for _, child in ipairs(resonanceLayer:GetChildren()) do child:Destroy() end

	local nodeStates = owned and owned.ResonanceNodeStates or {}
	local wavebands = owned and math.max(0, tonumber(owned.Wavebands) or 0) or 0
	local copies = owned and math.max(1, math.floor(tonumber(owned.Copies) or 1)) or 1
	local duplicateCopies = math.max(0, copies - 1)
	local duplicateProgress = math.min(6, duplicateCopies)
	local characterAssets = Assets.Characters and Assets.Characters[key] or {}
	local characterLibrary = Config.ResonanceChains and Config.ResonanceChains[key] or {}
	local unlocked = 0
	for index = 1, 6 do
		if nodeStates[tostring(index)] == true then unlocked += 1 end
	end

	local gold = Color3.fromRGB(242, 198, 112)
	local paleGold = Color3.fromRGB(255, 231, 180)
	local ice = Color3.fromRGB(160, 190, 211)
	local dim = Color3.fromRGB(91, 111, 130)
	local positions = {
		Vector2.new(0.105, 0.56),
		Vector2.new(0.235, 0.285),
		Vector2.new(0.405, 0.145),
		Vector2.new(0.605, 0.145),
		Vector2.new(0.775, 0.285),
		Vector2.new(0.905, 0.56),
	}
	local links = {{1,2},{2,3},{3,4},{4,5},{5,6}}

	-- Fine architectural framing: restrained, luminous, and deliberately
	-- subordinate to the Resonator artwork in the center of the stage.
	local header = label(resonanceLayer, "RESONANCE CHAIN", 16, COLORS.Text, Enum.Font.GothamBold)
	header.Position = UDim2.new(0.035, 0, 0.025, 0)
	header.Size = UDim2.new(0.5, 0, 0, 25)
	header.ZIndex = 20
	local subheader = label(resonanceLayer, string.upper(key) .. "   /   DUPLICATE AWAKENING ARCHIVE", 9, COLORS.Muted, Enum.Font.GothamMedium)
	subheader.Position = UDim2.new(0.037, 0, 0.068, 0)
	subheader.Size = UDim2.new(0.55, 0, 0, 16)
	subheader.ZIndex = 20

	local progress = label(resonanceLayer, string.format("%02d  /  06", unlocked), 17, paleGold, Enum.Font.GothamBold)
	progress.AnchorPoint = Vector2.new(1, 0)
	progress.Position = UDim2.new(0.965, 0, 0.025, 0)
	progress.Size = UDim2.fromOffset(100, 24)
	progress.TextXAlignment = Enum.TextXAlignment.Right
	progress.ZIndex = 20
	local progressCaption = label(resonanceLayer, "SEQUENCES AWAKENED", 8, COLORS.Muted, Enum.Font.GothamMedium)
	progressCaption.AnchorPoint = Vector2.new(1, 0)
	progressCaption.Position = UDim2.new(0.965, 0, 0.066, 0)
	progressCaption.Size = UDim2.fromOffset(130, 14)
	progressCaption.TextXAlignment = Enum.TextXAlignment.Right
	progressCaption.ZIndex = 20

	-- Central ornamental seal. It gives the layout a focal point even before
	-- custom character/node illustrations have been uploaded.
	local seal = create("Frame", {
		Name = "ResonanceCentralSeal",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.505, 0.49),
		Size = UDim2.fromOffset(236, 236),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, resonanceLayer)
	local outerRing = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, seal)
	corner(outerRing, 118)
	local outerStroke = stroke(outerRing, Color3.fromRGB(191, 163, 112), 0.78)
	outerStroke.Thickness = 1
	local middleRing = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.82, 0.82),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, seal)
	corner(middleRing, 100)
	local middleStroke = stroke(middleRing, Color3.fromRGB(178, 198, 213), 0.86)
	middleStroke.Thickness = 1
	local innerDiamond = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(104, 104),
		Rotation = 45,
		BackgroundColor3 = Color3.fromRGB(12, 22, 32),
		BackgroundTransparency = 0.20,
		BorderSizePixel = 0,
	}, seal)
	corner(innerDiamond, 8)
	local diamondStroke = stroke(innerDiamond, Color3.fromRGB(216, 190, 137), 0.66)
	diamondStroke.Thickness = 1.2

	local sealGlyph = label(seal, "✧", 58, Color3.fromRGB(226, 207, 169), Enum.Font.Gotham)
	sealGlyph.AnchorPoint = Vector2.new(0.5, 0.5)
	sealGlyph.Position = UDim2.fromScale(0.5, 0.44)
	sealGlyph.Size = UDim2.fromOffset(80, 80)
	sealGlyph.TextXAlignment = Enum.TextXAlignment.Center
	sealGlyph.ZIndex = 4
	local sealName = label(seal, string.upper((Assets.GetCharacterInfo(key) or {}).Name or key), 10, COLORS.Text, Enum.Font.GothamBold)
	sealName.AnchorPoint = Vector2.new(0.5, 0)
	sealName.Position = UDim2.new(0.5, 0, 0.72, 0)
	sealName.Size = UDim2.new(1, -26, 0, 18)
	sealName.TextXAlignment = Enum.TextXAlignment.Center
	sealName.ZIndex = 4
	local sealCaption = label(seal, "RESONATOR SIGNATURE", 7, COLORS.Muted, Enum.Font.GothamMedium)
	sealCaption.AnchorPoint = Vector2.new(0.5, 0)
	sealCaption.Position = UDim2.new(0.5, 0, 0.81, 0)
	sealCaption.Size = UDim2.new(1, -20, 0, 13)
	sealCaption.TextXAlignment = Enum.TextXAlignment.Center
	sealCaption.ZIndex = 4

	-- A segmented constellation path replaces the plain straight connector bars.
	for _, link in ipairs(links) do
		local p1, p2 = positions[link[1]], positions[link[2]]
		local dx = (p2.X - p1.X) * stage.AbsoluteSize.X
		local dy = (p2.Y - p1.Y) * stage.AbsoluteSize.Y
		local distance = math.sqrt(dx * dx + dy * dy)
		local activeLink = nodeStates[tostring(link[1])] == true and nodeStates[tostring(link[2])] == true
		local connector = create("Frame", {
			Name = "SequenceConnector",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale((p1.X + p2.X) / 2, (p1.Y + p2.Y) / 2),
			Size = UDim2.fromOffset(distance, 1),
			Rotation = math.deg(math.atan2(dy, dx)),
			BackgroundColor3 = activeLink and gold or ice,
			BackgroundTransparency = activeLink and 0.25 or 0.78,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, resonanceLayer)
		local connectorGlow = stroke(connector, activeLink and paleGold or ice, activeLink and 0.58 or 0.92)
		connectorGlow.Thickness = activeLink and 3 or 1
	end

	for index, point in ipairs(positions) do
		local isUnlocked = nodeStates[tostring(index)] == true
		local isSelected = selectedResonanceNode == index
		local accent = isUnlocked and gold or dim
		local nodeSize = isSelected and 88 or 72

		local node = create("Frame", {
			Name = "ResonanceNode_" .. tostring(index),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(point.X, point.Y),
			Size = UDim2.fromOffset(nodeSize, nodeSize),
			BackgroundTransparency = 1,
			ZIndex = 6,
		}, resonanceLayer)

		-- Soft aura + double diamond frame, with a warm active state.
		local aura = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.48),
			Size = UDim2.fromScale(1.08, 1.08),
			BackgroundColor3 = accent,
			BackgroundTransparency = isUnlocked and 0.83 or 0.96,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, node)
		corner(aura, 12)
		local auraStroke = stroke(aura, accent, isUnlocked and 0.30 or 0.82)
		auraStroke.Thickness = isSelected and 2 or 1
		if isUnlocked then
			TweenService:Create(aura, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
				BackgroundTransparency = 0.92,
			}):Play()
		end

		local frame = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.48),
			Size = UDim2.fromOffset(isSelected and 58 or 48, isSelected and 58 or 48),
			Rotation = 45,
			BackgroundColor3 = isUnlocked and Color3.fromRGB(52, 42, 25) or Color3.fromRGB(17, 27, 37),
			BackgroundTransparency = 0.04,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, node)
		corner(frame, 7)
		local frameStroke = stroke(frame, accent, isSelected and 0.02 or 0.34)
		frameStroke.Thickness = isSelected and 2 or 1

		local inner = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.78, 0.78),
			Rotation = 0,
			BackgroundColor3 = isUnlocked and Color3.fromRGB(92, 70, 35) or Color3.fromRGB(9, 17, 26),
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, frame)
		corner(inner, 5)
		local innerStroke = stroke(inner, accent, isUnlocked and 0.38 or 0.72)
		innerStroke.Thickness = 1

		local assetId = Assets.Image(characterAssets["ResonanceChain" .. tostring(index)] or "")
		local emblem = create("ImageLabel", {
			Name = "SequenceArtwork",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.78, 0.78),
			BackgroundTransparency = 1,
			Image = assetId,
			ImageColor3 = isUnlocked and Color3.new(1, 1, 1) or Color3.fromRGB(118, 133, 147),
			ImageTransparency = isUnlocked and 0 or 0.38,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 9,
		}, inner)
		local number = label(inner, assetId == "" and string.format("%02d", index) or "", 17, isUnlocked and paleGold or ice, Enum.Font.GothamBold)
		number.Size = UDim2.fromScale(1, 1)
		number.TextXAlignment = Enum.TextXAlignment.Center
		number.ZIndex = 10

		local roman = {"I", "II", "III", "IV", "V", "VI"}
		local nodeTag = label(node, roman[index], 8, isUnlocked and paleGold or COLORS.Muted, Enum.Font.GothamBold)
		nodeTag.AnchorPoint = Vector2.new(0.5, 0)
		nodeTag.Position = UDim2.new(0.5, 0, 0.89, 0)
		nodeTag.Size = UDim2.fromOffset(36, 12)
		nodeTag.TextXAlignment = Enum.TextXAlignment.Center
		nodeTag.ZIndex = 11

		local hitbox = create("TextButton", {
			Name = "SelectSequence",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.48),
			Size = UDim2.fromOffset(78, 78),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 12,
		}, node)
		hitbox.Activated:Connect(function()
			selectedResonanceNode = index
			renderSection(key)
		end)
	end

	local wavebandBar = create("Frame", {
		Name = "WavebandStatus",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0.035, 0, 0.965, 0),
		Size = UDim2.fromOffset(330, 30),
		BackgroundColor3 = Color3.fromRGB(9, 17, 25),
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		ZIndex = 20,
	}, resonanceLayer)
	corner(wavebandBar, 5)
	stroke(wavebandBar, Color3.fromRGB(192, 167, 119), 0.72)
	local wavebandText = label(wavebandBar,
		string.format("✧   DUPLICATES  %d / 6      •      AVAILABLE WAVEBANDS  %d", duplicateProgress, wavebands),
		9, paleGold, Enum.Font.GothamBold)
	wavebandText.Position = UDim2.fromOffset(10, 0)
	wavebandText.Size = UDim2.new(1, -20, 1, 0)
	wavebandText.ZIndex = 21

	-- The library on the left always previews the selected sequence, locked or not.
	clearContent()
	local nodeInfo = characterLibrary[selectedResonanceNode] or {}
	sectionLabel("SEQUENCE ARCHIVE", gold)
	local sequenceName = label(content, string.upper(nodeInfo.Name or ("SEQUENCE " .. tostring(selectedResonanceNode))), 13, COLORS.Text, Enum.Font.GothamBold)
	sequenceName.Size = UDim2.new(1, -8, 0, 38)
	sequenceName.TextWrapped = true
	local sequenceIndex = label(content, "SEQUENCE  " .. tostring(selectedResonanceNode) .. "  /  06", 8, gold, Enum.Font.GothamBold)
	sequenceIndex.Size = UDim2.new(1, -8, 0, 15)
	local descriptionText = nodeInfo.Description or ""
	local description = label(content, descriptionText ~= "" and descriptionText or "The Resonance effect for this character has not been registered yet.", 10, COLORS.Muted, Enum.Font.Gotham)
	description.Size = UDim2.new(1, -10, 0, 0)
	description.AutomaticSize = Enum.AutomaticSize.Y
	description.TextWrapped = true
	description.TextYAlignment = Enum.TextYAlignment.Top

	sectionLabel("FORTE ENHANCEMENTS", gold)
	local skillBuffs = nodeInfo.SkillBuffs or {}
	if #skillBuffs == 0 then
		note("No Forte enhancement configured.")
	else
		for _, buff in ipairs(skillBuffs) do
			local skillInfo = FORTE_INFO[buff.Skill] or {buff.Skill or "Combat Talent", ""}
			local row = create("Frame", {
				Size = UDim2.new(1, -8, 0, 58),
				BackgroundColor3 = Color3.fromRGB(15, 25, 35),
				BackgroundTransparency = 0.08,
				BorderSizePixel = 0,
			}, content)
			corner(row, 4)
			stroke(row, Color3.fromRGB(198, 169, 116), 0.78)
			local skillName = label(row, string.upper(skillInfo[1]), 9, gold, Enum.Font.GothamBold)
			skillName.Position = UDim2.fromOffset(10, 5)
			skillName.Size = UDim2.new(1, -20, 0, 16)
			local buffDescription = label(row, buff.Description or buff.Value or "", 9, COLORS.Text, Enum.Font.Gotham)
			buffDescription.Position = UDim2.fromOffset(10, 23)
			buffDescription.Size = UDim2.new(1, -20, 0, 30)
			buffDescription.TextWrapped = true
			buffDescription.TextYAlignment = Enum.TextYAlignment.Top
		end
	end

	sectionLabel("ATTRIBUTE ENHANCEMENTS", gold)
	local statBuffs = nodeInfo.StatBuffs or {}
	if #statBuffs == 0 then
		note("No attribute enhancement configured.")
	else
		for _, buff in ipairs(statBuffs) do
			infoRow(string.upper(buff.Stat or "STAT"), buff.Value or buff.Description or "—")
		end
	end

	clearContext()
	contextHeading("SEQUENCE " .. tostring(selectedResonanceNode))
	local selectedUnlocked = nodeStates[tostring(selectedResonanceNode)] == true
	local previousUnlocked = selectedResonanceNode == 1 or nodeStates[tostring(selectedResonanceNode - 1)] == true
	local canActivate = wavebands > 0 and previousUnlocked and not selectedUnlocked
	contextRow("STATUS", selectedUnlocked and "AWAKENED" or "DORMANT")
	contextRow("DUPLICATE COPIES", tostring(duplicateProgress) .. " / 6")
	contextRow("AWAKENED SEQUENCES", tostring(unlocked) .. " / 6")
	contextRow("AVAILABLE WAVEBANDS", tostring(wavebands))
	contextRow("REQUIRED", "1 CHARACTER WAVEBAND")
	contextNote(selectedUnlocked and "This sequence is permanently active for this Resonator."
		or "Select a Waveband belonging to this Resonator. Sequences must be activated in order.")
	if not selectedUnlocked and owned then
		local buttonText = wavebands < 1 and "NO WAVEBANDS AVAILABLE"
			or (not previousUnlocked and "PREVIOUS SEQUENCE REQUIRED" or "AWAKEN SEQUENCE")
		local activate = create("TextButton", {
			Name = "ActivateSequenceButton",
			Size = UDim2.new(1, -8, 0, 42),
			BackgroundColor3 = canActivate and gold or Color3.fromRGB(38, 48, 59),
			BorderSizePixel = 0,
			Text = buttonText,
			TextColor3 = canActivate and Color3.fromRGB(24, 20, 13) or COLORS.Muted,
			TextSize = 10,
			Font = Enum.Font.GothamBold,
			AutoButtonColor = canActivate,
			Active = canActivate,
		}, contextContent)
		corner(activate, 5)
		activate.Activated:Connect(function()
			if not canActivate then return end
			activate.Active = false
			activate.Text = "AWAKENING..."
			local ok, response = pcall(function()
				return CharacterAction:InvokeServer("ActivateResonance", {Character = key, Node = selectedResonanceNode})
			end)
			if ok and type(response) == "table" and response.Success and response.Data then
				archiveData = response.Data
				renderSection(key)
			else
				activate.Active = canActivate
				activate.Text = "AWAKEN SEQUENCE"
				warn("[Characters] Resonance activation failed:", ok and response and response.Error or response)
			end
		end)
	end
end

local function renderEchoes(key, owned)
	sectionLabel("ECHO LOADOUT", COLORS.Text)
	
	local equipped = (archiveData.Echoes or {})[key] or {}
	for index, slot in ipairs(Config.EchoSlots or {}) do
		local itemName = equipped[slot]
		local selected = selectedEchoSlot == slot
		local button = create("TextButton", {
			Size = UDim2.new(1, -8, 0, 54),
			BackgroundColor3 = selected and Color3.fromRGB(48, 65, 80) or Color3.fromRGB(16, 25, 35),
			BackgroundTransparency = selected and 0.04 or 0.18,
			Text = "", AutoButtonColor = false,
		}, content)
		corner(button, 4)
		stroke(button, selected and COLORS.Gold or COLORS.Line, selected and 0.25 or 0.82)
		local slotName = label(button, string.upper(slot), 10, COLORS.Text, Enum.Font.GothamBold)
		slotName.Position = UDim2.fromOffset(12, 3)
		slotName.Size = UDim2.new(1, -24, 0, 20)
		local itemLabel = label(button, itemName and tostring(itemName) or "EMPTY ECHO SLOT", 9, COLORS.Muted, Enum.Font.Gotham)
		itemLabel.Position = UDim2.fromOffset(12, 25)
		itemLabel.Size = UDim2.new(1, -24, 0, 18)
		button.MouseButton1Click:Connect(function() selectedEchoSlot = slot renderSection(key) end)
	end
	clearContext()
	contextHeading("ECHO DETAILS")
	contextRow("SELECTED SLOT", selectedEchoSlot)
	contextRow("EQUIPPED ECHO", equipped[selectedEchoSlot] or "EMPTY")
	
end

local function renderSkins(key, owned)
	sectionLabel("OUTFIT COLLECTION", COLORS.Text)
	local skins = {}
	for skinKey, skinInfo in pairs(Config.Skins or {}) do
		if type(skinInfo) == "table" and skinInfo.Character == key then table.insert(skins, skinKey) end
	end
	table.sort(skins)
	if not selectedSkinKey or not table.find(skins, selectedSkinKey) then selectedSkinKey = skins[1] end
	for _, skinKey in ipairs(skins) do
		local skinInfo = Config.Skins[skinKey]
		local unlocked = archiveData.UnlockedSkins and archiveData.UnlockedSkins[skinKey] == true
		local selected = selectedSkinKey == skinKey
		local button = create("TextButton", {
			Size = UDim2.new(1, -8, 0, 48),
			BackgroundColor3 = selected and Color3.fromRGB(48, 65, 80) or Color3.fromRGB(16, 25, 35),
			BackgroundTransparency = selected and 0.04 or 0.18,
			Text = (unlocked and "◆  " or "◇  ") .. string.upper(skinInfo.DisplayName or skinKey),
			TextColor3 = COLORS.Text, TextSize = 10, Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false,
		}, content)
		corner(button, 4)
		stroke(button, selected and COLORS.Gold or COLORS.Line, selected and 0.25 or 0.82)
		create("UIPadding", {PaddingLeft = UDim.new(0, 12)}, button)
		button.MouseButton1Click:Connect(function() selectedSkinKey = skinKey renderSection(key) end)
	end
	
	clearContext()
	contextHeading("OUTFIT DETAILS")
	local skinInfo = selectedSkinKey and Config.Skins[selectedSkinKey]
	if skinInfo then
		local unlocked = archiveData.UnlockedSkins and archiveData.UnlockedSkins[selectedSkinKey] == true
		local equipped = owned and owned.EquippedSkin == selectedSkinKey
		contextRow("OUTFIT", skinInfo.DisplayName or selectedSkinKey)
		contextRow("ACQUISITION", skinInfo.Source or "Unavailable")
		contextRow("STATUS", equipped and "EQUIPPED" or (unlocked and "OWNED" or "LOCKED"))

		if unlocked then
			contextButton(equipped and "CURRENT OUTFIT" or "EQUIP OUTFIT", function()
				local ok, err = requestAction("EquipSkin", {Character = key, Skin = selectedSkinKey})
				if ok then renderSection(key) else contextNote("Could not equip outfit: " .. tostring(err)) end
			end, not equipped)
		elseif skinInfo.Source == "Shop" then
			contextButton("PURCHASE  /  " .. tostring(skinInfo.Price or "—") .. " " .. tostring(skinInfo.Currency or ""), function()
				local ok, err = requestAction("PurchaseSkin", {Character = key, Skin = selectedSkinKey})
				if ok then renderSection(key) else contextNote("Purchase failed: " .. tostring(err)) end
			end, (tonumber(skinInfo.Price) or 0) > 0 and type(skinInfo.Currency) == "string")
		end
	end
end

function renderSection(key)
	if weaponOverlay.Visible then hideWeaponOverlay() end
	detailOverlay.Visible = false
	content = statContent
	local info = Assets.GetCharacterInfo(key)
	if not info then return end
	local isOverview = activeSection == "Overview"
	upgradeCharacterButton.Visible = isOverview and overviewPage == "Summary"
	for _, item in ipairs({detailName, detailMeta, elementIcon, levelText, levelBarBack, rarityText, statusLine}) do
		item.Visible = isOverview
	end
	-- Ownership remains available in data but is omitted from the compact
	-- reference-style Overview stack to avoid crowding ascension markers.
	ownership.Visible = false
	statHeader.Visible = false
	statContent.Visible = true
	statContent.Position = isOverview and UDim2.fromOffset(0, 132) or UDim2.fromOffset(0, 0)
	statContent.Size = isOverview and UDim2.new(1, 0, 1, -190) or UDim2.new(1, 0, 1, 0)
	statContent.ScrollingEnabled = not isOverview
	-- Keep contextual information in a compact side panel.
	-- The previous 60%-wide dark panel covered almost the entire artwork stage.
	sectionContent.Position = UDim2.new(0.705, 0, 0.13, 0)
	sectionContent.Size = UDim2.new(0.205, 0, 0.76, 0)
	if activeSection == "Weapon" then
		sectionContent.Position = UDim2.new(0.825, 0, 0.08, 0)
		sectionContent.Size = UDim2.new(0.105, 0, 0.82, 0)
	end
	-- Keep the main Resonator stats panel fixed at all times.
	-- More Stats, Combat Style and Upgrade Character open in the
	-- independent full-screen detail overlay and must never resize this panel.
	left.Size = UDim2.new(0.225, 0, 0.91, 0)
	local owned = ownedInfo(key)
	clearContent()
	clearContext()
	sectionContent.Visible = activeSection ~= "Overview" and activeSection ~= "Weapon"
	for _, child in ipairs(resonanceLayer:GetChildren()) do child:Destroy() end
	-- No 2D character art is shown in this archive. The central stage is
	-- reserved for the future 3D character rig and its idle animation.
	stageArtwork.Image = ""
	stageArtwork.Visible = false
	stageBackground.Image = ""
	stageBackground.Visible = false
	characterViewport.Visible = false
	renderViewport(key)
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
	weaponExpSelection = {WeaponExpSmall = 0, WeaponExpMedium = 0, WeaponExpLarge = 0}
	selectedSkillKey = "CounterAttack"
	selectedEchoSlot = "Cost4"
	selectedResonanceNode = 1
	selectedSkinKey = nil
	local selectedIndex = table.find(characterKeys, key) or 1
	characterCounter.Text = string.format("%02d / %02d", selectedIndex, #characterKeys)
	detailName.Text = string.upper(info.Name or key)
	detailMeta.Text = tostring(info.Element or "Unknown") .. "   •   " .. tostring(info.Rarity or "—") .. "★"
	elementIcon.Image = Assets.Image(((Assets.CharacterUI or {}).ElementIcons or {})[info.Element] or (Assets.Elements or {})[info.Element])
	elementIcon.Visible = elementIcon.Image ~= ""
	-- Character art stays hidden until its unique illustration/model assets are registered.
	local owned = ownedInfo(key)
	ownership.Text = owned and ("OWNED  •  " .. tostring(owned.Copies or 1) .. " COPIES") or "NOT OWNED  •  PREVIEW"

	-- Hollow stars represent ascension stages, not character rarity.
	local ascension = owned and math.clamp(math.floor(tonumber(owned.Ascension) or 0), 0, 6) or 0
	rarityText.Text = string.rep("◆", math.min(ascension, 6)) .. string.rep("◇", 6 - math.min(ascension, 6))
	rarityText.TextColor3 = COLORS.Text
	renderSection(key)
	if refreshGrid then refreshGrid() end
end


ascensionPlannerButton.MouseButton1Click:Connect(function()
	openDetailPanel("Ascension Planner", "RESONATOR ARCHIVE  /  ASCENSION PROGRESSION OVERVIEW")
	sectionLabel("CHARACTER ASCENSION STATUS", COLORS.Text)
	local plannedCount = 0
	for _, characterKey in ipairs(characterKeys) do
		local characterInfo = Assets.GetCharacterInfo(characterKey)
		local owned = ownedInfo(characterKey)
		if owned then
			plannedCount += 1
			local ascension = math.clamp(math.floor(tonumber(owned.Ascension) or 0), 0, 6)
			local row = create("TextButton", {
				Size = UDim2.new(1, -8, 0, 54),
				BackgroundColor3 = Color3.fromRGB(17, 29, 42),
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = true,
			}, detailScroll)
			local portrait = create("ImageLabel", {
				Position = UDim2.fromOffset(8, 5), Size = UDim2.fromOffset(44, 44),
				BackgroundTransparency = 1, Image = getImage(characterKey),
				ScaleType = Enum.ScaleType.Crop,
			}, row)
			corner(portrait, 22)
			local name = label(row, string.upper(characterInfo and characterInfo.Name or characterKey), 12, COLORS.Text, Enum.Font.GothamBold)
			name.Position = UDim2.fromOffset(62, 4)
			name.Size = UDim2.new(0.48, -62, 0, 22)
			local stageText = label(row, "ASCENSION  " .. ascension .. " / 6", 9, COLORS.Muted, Enum.Font.GothamMedium)
			stageText.Position = UDim2.fromOffset(62, 27)
			stageText.Size = UDim2.new(0.48, -62, 0, 17)
			local progress = label(row, string.rep("◆", ascension) .. string.rep("◇", 6 - ascension), 17, COLORS.Gold, Enum.Font.GothamBold)
			progress.AnchorPoint = Vector2.new(1, 0.5)
			progress.Position = UDim2.new(1, -12, 0.5, 0)
			progress.Size = UDim2.new(0.42, 0, 0, 24)
			progress.TextXAlignment = Enum.TextXAlignment.Right
			row.MouseButton1Click:Connect(function()
				detailOverlay.Visible = false
				activeSection = "Overview"
				for _, tabButton in ipairs(tabs:GetChildren()) do
					if tabButton:IsA("TextButton") then
						local selectedTab = tabButton.Name == "Overview"
						tabButton.BackgroundTransparency = selectedTab and 0.02 or 0.42
						local mark = tabButton:FindFirstChild("ActiveMark")
						if mark then mark.Size = UDim2.new(0, 4, 0, selectedTab and 34 or 0) end
						local icon = tabButton:FindFirstChild("SectionIcon")
						if icon then icon.ImageColor3 = selectedTab and Color3.fromRGB(242, 248, 255) or Color3.fromRGB(168, 184, 199) end
					end
				end
				showCharacter(characterKey)
				overviewPage = "Upgrade"
				renderSection(characterKey)
			end)
		end
	end
	if plannedCount == 0 then
		note("No owned Resonators are available for the ascension planner yet.")
	end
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
	local card = create("ImageButton", {
		Name = key,
		AnchorPoint = Vector2.new(0, 0),
		Size = UDim2.fromOffset(68, 68),
		BackgroundColor3 = Color3.fromRGB(17, 23, 31),
		BackgroundTransparency = 0.04,
		Image = getImage(key),
		ImageColor3 = owned and Color3.new(1, 1, 1) or Color3.fromRGB(130, 134, 142),
		ScaleType = Enum.ScaleType.Crop,
		AutoButtonColor = true,
		ClipsDescendants = true,
		LayoutOrder = table.find(characterKeys, key) or 1,
	}, grid)
	local rosterIndex = table.find(characterKeys, key) or 1
	-- Straight vertical portrait rail; keep every portrait aligned.
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.Position = UDim2.new(0.5, 0, 0, 10 + (rosterIndex - 1) * 82)
	corner(card, 35)
	create("UIAspectRatioConstraint", {AspectRatio = 1}, card)
	if selected then
		create("UIStroke", {Color = rarityColor, Thickness = 3.5, Transparency = 0}, card)
	else
		create("UIStroke", {Color = Color3.fromRGB(110, 125, 140), Thickness = 1, Transparency = 0.55}, card)
	end

	local rarityBar = create("Frame", {
		Name = "RarityAccent", AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.new(0.5, 0, 0, 3),
		BackgroundColor3 = rarityColor, BorderSizePixel = 0,
	}, card)
	corner(rarityBar, 2)

	local level = owned and tonumber(owned.Level) or 1
	local levelBack = create("Frame", {
		Name = "LevelBack", AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -5),
		Size = UDim2.fromOffset(48, 15),
		BackgroundColor3 = Color3.fromRGB(5, 9, 14),
		BackgroundTransparency = 0.12,
	}, card)
	corner(levelBack, 7)
	local levelText = label(levelBack, "Lv." .. tostring(level), 9, COLORS.Text, Enum.Font.GothamMedium)
	levelText.Size = UDim2.fromScale(1, 1)
	levelText.TextXAlignment = Enum.TextXAlignment.Center

	if selected then
		local selectedMark = label(card, "◆", 10, rarityColor, Enum.Font.GothamBold)
		selectedMark.Position = UDim2.fromOffset(4, 2)
		selectedMark.Size = UDim2.fromOffset(14, 14)
	end

	card.MouseButton1Click:Connect(function()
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
	grid.CanvasSize = UDim2.fromOffset(0, math.max(grid.AbsoluteSize.Y, #characterKeys * 82 + 24))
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
	Weapon = "Weapon",
	Forte = "Forte",
	ResonanceChain = "Resonance Chain",
	Echoes = "Echo",
	Outfits = "Outfits",
}
local SECTION_ORDER = {"Overview", "Weapon", "Forte", "ResonanceChain", "Echoes", "Outfits"}

local function makeTab(sectionKey)
	local selected = activeSection == sectionKey
	local button = create("TextButton", {
		Name = sectionKey,
		Size = UDim2.fromOffset(46, 46),
		BackgroundColor3 = selected and Color3.fromRGB(53, 72, 88) or Color3.fromRGB(7, 13, 20),
		BackgroundTransparency = selected and 0.02 or 0.42,
		Text = Assets.Image(((Assets.CharacterUI or {}).SectionIcons or {})[sectionKey]) ~= "" and "" or (SECTION_ICONS[sectionKey] or "◇"),
		TextColor3 = selected and Color3.fromRGB(236, 244, 250) or Color3.fromRGB(159, 179, 196),
		TextSize = 22,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Center,
		AutoButtonColor = false,
	}, tabs)
	button:SetAttribute("SectionTitle", SECTION_TITLES[sectionKey] or sectionKey)
	corner(button, 23)
	local outline = stroke(button, selected and Color3.fromRGB(216, 231, 243) or Color3.fromRGB(130, 153, 171), selected and 0.08 or 0.84)
	local sectionIcon = create("ImageLabel", {
		Name = "SectionIcon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.62, 0.62),
		BackgroundTransparency = 1,
		Image = Assets.Image(((Assets.CharacterUI or {}).SectionIcons or {})[sectionKey]),
		ImageColor3 = selected and Color3.fromRGB(242, 248, 255) or Color3.fromRGB(168, 184, 199),
		ScaleType = Enum.ScaleType.Fit,
	}, button)
	local activeMark = create("Frame", {
		Name = "ActiveMark",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -6, 0.5, 0),
		Size = UDim2.new(0, 4, 0, selected and 34 or 0),
		BackgroundColor3 = Color3.fromRGB(114, 211, 255),
		BorderSizePixel = 0,
	}, button)
	corner(activeMark, 2)
	stroke(activeMark, Color3.fromRGB(114, 211, 255), 0.18)

	button.MouseEnter:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.13), {BackgroundTransparency = 0.05}):Play()
	end)
	button.MouseLeave:Connect(function()
		local isSelected = activeSection == sectionKey
		TweenService:Create(button, TweenInfo.new(0.13), {BackgroundTransparency = isSelected and 0.04 or 0.34}):Play()
	end)
	button.MouseButton1Click:Connect(function()
		activeSection = sectionKey
		title.Text = SECTION_TITLES[sectionKey] or sectionKey
		for _, tabButton in ipairs(tabs:GetChildren()) do
			if tabButton:IsA("TextButton") then
				local isSelected = tabButton.Name == sectionKey
				tabButton.BackgroundColor3 = isSelected and Color3.fromRGB(53, 72, 88) or Color3.fromRGB(7, 13, 20)
				tabButton.BackgroundTransparency = isSelected and 0.02 or 0.42
				tabButton.TextColor3 = isSelected and Color3.fromRGB(236, 244, 250) or Color3.fromRGB(159, 179, 196)
					local mark = tabButton:FindFirstChild("ActiveMark")
				if mark then mark.Size = UDim2.new(0, 4, 0, isSelected and 34 or 0) end
				local icon = tabButton:FindFirstChild("SectionIcon")
				if icon then icon.ImageColor3 = isSelected and Color3.fromRGB(242, 248, 255) or Color3.fromRGB(168, 184, 199) end
				local tabStroke = tabButton:FindFirstChildOfClass("UIStroke")
				if tabStroke then
					tabStroke.Color = isSelected and Color3.fromRGB(216, 231, 243) or Color3.fromRGB(130, 153, 171)
					tabStroke.Transparency = isSelected and 0.08 or 0.84
				end
			end
		end
		if selectedKey then
			renderSection(selectedKey)
		end
	end)
end

for _, sectionKey in ipairs(SECTION_ORDER) do
	makeTab(sectionKey)
end

local function arrangeSectionNavigation()
	local buttons = {}
	for _, sectionKey in ipairs(SECTION_ORDER) do
		local button = tabs:FindFirstChild(sectionKey)
		if button then table.insert(buttons, button) end
	end
	local height = tabs.AbsoluteSize.Y
	if height <= 0 then height = 430 end
	local step = 66
	local totalHeight = (#buttons - 1) * step + 60
	local startY = math.max(0, (height - totalHeight) / 2)
	for index, button in ipairs(buttons) do
		button.AnchorPoint = Vector2.new(0, 0)
		button.Size = UDim2.fromOffset(48, 48)
		button.Position = UDim2.fromOffset(2, startY + (index - 1) * step)
		button.TextXAlignment = Enum.TextXAlignment.Center
		local icon = button:FindFirstChild("SectionIcon")
		if icon then
			icon.Image = Assets.Image(((Assets.CharacterUI or {}).SectionIcons or {})[button.Name])
			icon.ImageColor3 = button.Name == activeSection and Color3.fromRGB(242, 248, 255) or Color3.fromRGB(168, 184, 199)
		end
	end
end
arrangeSectionNavigation()
tabs:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrangeSectionNavigation)
body:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrangeSectionNavigation)

search:GetPropertyChangedSignal("Text"):Connect(refreshGrid)


closeArchive = function()
	if not gui.Enabled then
		if launcherGui then launcherGui.Enabled = true end
		return
	end
	local blurTween = TweenService:Create(archiveBlur, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = 0})
	blurTween:Play()
	gui.Enabled = false
	if launcherGui then launcherGui.Enabled = true end
end
close.Activated:Connect(closeArchive)

local function openArchive(characterKey)
	refreshData()
	if launcherGui then launcherGui.Enabled = false end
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
	openArchive(selectedKey)
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or UserInputService:GetFocusedTextBox() then return end
	if input.KeyCode == Enum.KeyCode.C then
		if gui.Enabled then closeArchive() else openArchive(selectedKey) end
	elseif input.KeyCode == Enum.KeyCode.Escape and gui.Enabled then
		closeArchive()
	end
end)

refreshGrid()
