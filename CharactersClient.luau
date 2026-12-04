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
	Image = Assets.Image((Assets.Backgrounds or {}).ResonatorArchive),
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
		ColorSequenceKeypoint.new(0, Color3.fromRGB(3, 7, 13)),
		ColorSequenceKeypoint.new(0.58, Color3.fromRGB(9, 20, 31)),
		ColorSequenceKeypoint.new(0.82, Color3.fromRGB(31, 58, 70)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 161, 163)),
	}),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.03),
		NumberSequenceKeypoint.new(0.72, 0.08),
		NumberSequenceKeypoint.new(1, 0.32),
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
	Name = "ResonatorContentPanel", Position = UDim2.new(0.055, 0, 0.105, 0),
	Size = UDim2.new(0.235, 0, 0.84, 0),
	BackgroundColor3 = Color3.fromRGB(8, 15, 24), BackgroundTransparency = 1,
}, body)

local statHeader = label(left, "Combat Attributes", 12, COLORS.Text, Enum.Font.GothamBold)
statHeader.Position = UDim2.fromOffset(10, 88)
statHeader.Size = UDim2.new(1, -20, 0, 18)

local levelText = label(left, "Lv. 1 / 90", 20, COLORS.Text, Enum.Font.GothamMedium)
levelText.Position = UDim2.fromOffset(8, 108)
levelText.Size = UDim2.new(1, -16, 0, 30)

local levelBarBack = create("Frame", {
	Name = "LevelBarBack", Position = UDim2.fromOffset(8, 138),
	Size = UDim2.new(1, -20, 0, 5), BackgroundColor3 = Color3.fromRGB(50, 61, 72),
}, left)
corner(levelBarBack, 3)
local levelBar = create("Frame", {
	Name = "LevelBar", Size = UDim2.new(0, 0, 1, 0),
	BackgroundColor3 = COLORS.Gold,
}, levelBarBack)
corner(levelBar, 3)

local rarityText = label(left, "◇  ◇  ◇  ◇  ◇", 17, COLORS.Text, Enum.Font.GothamBold)
rarityText.Position = UDim2.fromOffset(8, 144)
rarityText.Size = UDim2.new(1, -16, 0, 24)

local statusLine = create("Frame", {
	Position = UDim2.fromOffset(8, 174), Size = UDim2.new(1, -16, 0, 1),
	BackgroundColor3 = COLORS.Line, BackgroundTransparency = 0.2,
}, left)

local statContent = create("ScrollingFrame", {
	Name = "ResonatorSectionContent", Position = UDim2.fromOffset(0, 182),
	Size = UDim2.new(1, 0, 1, -182), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 2,
	ScrollBarImageColor3 = COLORS.Gold, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, left)
create("UIPadding", {
	PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10),
	PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
}, statContent)
create("UIListLayout", {
	Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder,
}, statContent)

-- Center stage is intentionally clear: the reference uses a live 3D Resonator.
-- Until character rigs exist, only the shared environment background is shown.
local stage = create("Frame", {
	Name = "CharacterStage", Position = UDim2.new(0.295, 0, 0, 0),
	Size = UDim2.new(0.40, 0, 1, 0),
	BackgroundTransparency = 1,
}, body)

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
detailMeta.Size = UDim2.new(1, -16, 0, 20)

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

-- Full-screen detail workspace: More Stats, Combat Style and Upgrade Character
-- are separate translucent screens, not nested in the compact overview column.
local detailOverlay = create("Frame", {
	Name = "CharacterDetailOverlay",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(1, 4, 8),
	BackgroundTransparency = 0.28,
	Visible = false,
	ZIndex = 120,
}, root)

local detailBackdrop = create("ImageLabel", {
	Name = "DetailCharacterBackdrop",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = "",
	ImageColor3 = Color3.fromRGB(180, 190, 198),
	ImageTransparency = 0.62,
	ScaleType = Enum.ScaleType.Crop,
	BorderSizePixel = 0,
	ZIndex = 120,
}, detailOverlay)

local detailPanel = create("Frame", {
	Name = "DetailPanel",
	Position = UDim2.fromScale(0, 0),
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(4, 9, 15),
	BackgroundTransparency = 0.42,
	BorderSizePixel = 0,
	ZIndex = 121,
}, detailOverlay)

local detailTitle = label(detailPanel, "CHARACTER DETAILS", 20, COLORS.Text, Enum.Font.GothamBold)
detailTitle.Position = UDim2.new(0.12, 0, 0.045, 0)
detailTitle.Size = UDim2.new(0.76, 0, 0, 32)
detailTitle.ZIndex = 123

local detailSubtitle = label(detailPanel, "RESONATOR ARCHIVE  /  CHARACTER DATA", 9, COLORS.Muted, Enum.Font.GothamMedium)
detailSubtitle.Position = UDim2.new(0.12, 0, 0.09, 0)
detailSubtitle.Size = UDim2.new(0.76, 0, 0, 18)
detailSubtitle.ZIndex = 123

local detailClose = create("TextButton", {
	Name = "DetailClose",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -28, 0, 20),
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
	Position = UDim2.new(0.12, 0, 0.145, 0),
	Size = UDim2.new(0.80, 0, 0.80, 0),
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
	Name = "CharacterRoster", Visible = true, Position = UDim2.new(0.915, 0, 0.11, 0),
	Size = UDim2.new(0.07, 0, 0.84, 0),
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

local function getImage(key, presentation)
	-- GetCharacterArt also converts catalog IDs into Roblox image URLs.
	-- Empty strings are skipped explicitly because Lua treats them as true.
	local candidates
	if presentation == "Artwork" then
		candidates = {"Summon", "Banner", "Profile", "Portrait"}
	else
		candidates = {"Profile", "Portrait", "Icon", "Summon"}
	end
	for _, artType in ipairs(candidates) do
		local art = Assets.GetCharacterArt(key, artType)
		if type(art) == "string" and art ~= "" then
			return art
		end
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
		Size = UDim2.new(1, -8, 0, 38),
		BackgroundColor3 = Color3.fromRGB(13, 22, 31),
		BackgroundTransparency = 0.16,
		BorderSizePixel = 0,
	}, content)
	corner(row, 3)
	stroke(row, Color3.fromRGB(142, 164, 183), 0.91)
	local accent = create("Frame", {
		Position = UDim2.fromOffset(0, 6), Size = UDim2.new(0, 2, 1, -12),
		BackgroundColor3 = Color3.fromRGB(190, 211, 226), BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
	}, row)
	corner(accent, 2)
	local leftText = label(row, string.upper(titleText), 9, Color3.fromRGB(159, 177, 193), Enum.Font.GothamMedium)
	leftText.Position = UDim2.fromOffset(12, 0)
	leftText.Size = UDim2.new(0.58, -12, 1, 0)
	local rightText = label(row, tostring(valueText), 12, COLORS.Text, Enum.Font.GothamSemibold)
	rightText.Position = UDim2.new(0.58, 0, 0, 0)
	rightText.Size = UDim2.new(0.42, -12, 1, 0)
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
		button.MouseButton1Click:Connect(callback)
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
	-- Display the registered full character artwork as the central stage
	-- until a 3D Resonator rig is assigned in CharacterSystemConfig.
	if currentTrack then
		pcall(function() currentTrack:Stop() currentTrack:Destroy() end)
		currentTrack = nil
	end
	currentModel = nil

	local artwork = getImage(key, "Artwork")
	if artwork ~= "" then
		local portrait = create("ImageLabel", {
			Name = "ResonatorArtwork",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.51, 0),
			Size = UDim2.new(1.38, 0, 1.08, 0),
			BackgroundTransparency = 1,
			Image = artwork,
			ImageTransparency = 0,
			ScaleType = Enum.ScaleType.Fit,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, stage)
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
	openDetailPanel("More Stats", "RESONATOR  /  COMPLETE COMBAT ATTRIBUTES")
	local art = getImage(key, "Artwork")
	detailBackdrop.Image = art
	local stats = Config.CharacterStats[key] or {}

	local function readStat(statKey)
		local base = (stats.Base and stats.Base[statKey]) or stats[statKey]
		local bonus = (stats.Bonus and stats.Bonus[statKey]) or (stats.Additional and stats.Additional[statKey]) or 0
		local baseNumber = tonumber(base)
		local bonusNumber = tonumber(bonus) or 0
		if baseNumber ~= nil then
			local total = baseNumber + bonusNumber
			if type(base) == "string" and base:match("%%$") then
				return string.format("%.1f%%", total)
			end
			if statKey:find("Rate") or statKey:find("DamageBonus") or statKey:find("Regen") or statKey:find("Prob") or statKey:find("Reduction") then
				return string.format("%.1f%%", total)
			end
			return formatNumber(total)
		end
		if base ~= nil then return tostring(base) end
		if bonus ~= 0 then return tostring(bonus) end
		return nil
	end

	local entries = {
		{"✧", "HP", "HP"},
		{"⚔", "ATK", "ATK"},
		{"⬡", "DEF", "DEF"},
		{"✦", "Crit. Rate", "CritRate"},
		{"✧", "Crit. DMG", "CritDamage"},
		{"⌁", "Energy Regen", "EnergyRegen"},
		{"✧", "Resonance Skill DMG Bonus", "ResonanceSkillDamageBonus"},
		{"⚔", "Basic Attack DMG Bonus", "BasicAttackDamageBonus"},
		{"⬇", "Heavy Attack DMG Bonus", "HeavyAttackDamageBonus"},
		{"◉", "Resonance Liberation DMG Bonus", "ResonanceLiberationDamageBonus"},
		{"✦", "Physical DMG Bonus", "PhysicalDamageBonus"},
		{"❄", "Glacio DMG Bonus", "GlacioDamage"},
		{"♨", "Fusion DMG Bonus", "FusionDamage"},
		{"ϟ", "Electro DMG Bonus", "ElectroDamage"},
		{"❖", "Aero DMG Bonus", "AeroDamage"},
		{"☼", "Spectro DMG Bonus", "SpectroDamage"},
		{"◈", "Havoc DMG Bonus", "HavocDamage"},
		{"✚", "Healing Bonus", "HealingBonus"},
		{"◇", "Dodge Prob.", "DodgeProb"},
		{"✧", "Counterattack Prob.", "CounterattackProb"},
		{"⬡", "Damage Reduction", "DamageReduction"},
		{"⌛", "Cooldown Reduction", "CooldownReduction"},
	}
	local shown = 0
	for _, entry in ipairs(entries) do
		local value = readStat(entry[3])
		if value ~= nil then
			local row = create("Frame", {
				Size = UDim2.new(1, -10, 0, 56),
				BackgroundColor3 = Color3.fromRGB(19, 28, 38),
				BackgroundTransparency = 0.58,
				BorderSizePixel = 0,
			}, content)
			local glyph = label(row, entry[1], 23, Color3.fromRGB(226, 234, 240), Enum.Font.GothamMedium)
			glyph.Position = UDim2.new(0, 12, 0, 0)
			glyph.Size = UDim2.fromOffset(42, 56)
			glyph.TextXAlignment = Enum.TextXAlignment.Center
			local name = label(row, entry[2], 15, Color3.fromRGB(225, 231, 237), Enum.Font.GothamMedium)
			name.Position = UDim2.new(0, 62, 0, 0)
			name.Size = UDim2.new(0.72, -62, 1, 0)
			local amount = label(row, value, 16, COLORS.Text, Enum.Font.GothamBold)
			amount.Position = UDim2.new(0.76, 0, 0, 0)
			amount.Size = UDim2.new(0.21, -8, 1, 0)
			amount.TextXAlignment = Enum.TextXAlignment.Right
			shown += 1
		end
	end

	local other = stats.Other or stats.AdditionalAttributes or {}
	for statKey, value in pairs(other) do
		if type(value) == "number" or type(value) == "string" then
			local alreadyListed = false
			for _, entry in ipairs(entries) do
				if entry[3] == statKey then alreadyListed = true break end
			end
			if not alreadyListed then
				local row = create("Frame", {
					Size = UDim2.new(1, -10, 0, 56),
					BackgroundColor3 = Color3.fromRGB(19, 28, 38),
					BackgroundTransparency = 0.58,
					BorderSizePixel = 0,
				}, content)
				local glyph = label(row, "✧", 23, Color3.fromRGB(226, 234, 240), Enum.Font.GothamMedium)
				glyph.Position = UDim2.new(0, 12, 0, 0)
				glyph.Size = UDim2.fromOffset(42, 56)
				glyph.TextXAlignment = Enum.TextXAlignment.Center
				local name = label(row, string.upper(statKey:gsub("([A-Z])", " %1")), 14, Color3.fromRGB(225, 231, 237), Enum.Font.GothamMedium)
				name.Position = UDim2.new(0, 62, 0, 0)
				name.Size = UDim2.new(0.72, -62, 1, 0)
				local amount = label(row, tostring(value), 16, COLORS.Text, Enum.Font.GothamBold)
				amount.Position = UDim2.new(0.76, 0, 0, 0)
				amount.Size = UDim2.new(0.21, -8, 1, 0)
				amount.TextXAlignment = Enum.TextXAlignment.Right
				shown += 1
			end
		end
	end

	if shown == 0 then
		note("No combat attributes are registered for this Resonator yet. Add real values to CharacterSystemConfig to populate this list.")
	end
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

	overviewSectionHeader("COMBAT ATTRIBUTES", function()
		overviewPage = "MoreStats"
		renderSection(key)
	end)
	local keys = {"HP", "ATK", "DEF", "CritRate", "CritDamage", "EnergyRegen"}
	local names = {CritRate = "CRIT. RATE", CritDamage = "CRIT. DMG", EnergyRegen = "ENERGY REGEN"}
	for _, statKey in ipairs(keys) do
		local _, _, total = getStatParts(stats, statKey)
		infoRow(names[statKey] or statKey, total)
	end

	local roleHeader = overviewSectionHeader("COMBAT STYLE", function()
		overviewPage = "Role"
		renderSection(key)
	end)
	local role = stats.CombatType or info.CombatRole or info.Role or info.CombatType or "UNASSIGNED"
	local roleCard = create("Frame", {
		Size = UDim2.new(1, -8, 0, 43),
		BackgroundColor3 = Color3.fromRGB(13, 23, 33),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
	}, content)
	corner(roleCard, 5)
	stroke(roleCard, Color3.fromRGB(142, 164, 183), 0.82)
	local roleValue = label(roleCard, string.upper(tostring(role)), 11, COLORS.Text, Enum.Font.GothamBold)
	roleValue.Position = UDim2.fromOffset(12, 0)
	roleValue.Size = UDim2.new(1, -24, 1, 0)

	actionButton("UPGRADE CHARACTER", function()
		overviewPage = "Upgrade"
		renderSection(key)
	end, owned ~= nil)
	if not owned then note("PREVIEW MODE / CHARACTER NOT OWNED") end
	if type(Config.CharacterStats[key]) ~= "table" then note("Base attributes are not registered for this Resonator yet. Add them to CharacterSystemConfig.") end
end

local selectedWeaponKey = nil
local selectedSkillKey = "BasicAttack"
local selectedEchoSlot = "Cost4"
local selectedResonanceNode = 1
local selectedSkinKey = nil

local function renderWeapons(key, owned)
	sectionLabel("WEAPON INVENTORY", COLORS.Text)
	if not owned then
		note("Obtain this Resonator before equipping weapons.")
		contextHeading("WEAPON DETAILS")
		contextNote("Weapon attributes and equipment controls will appear here after this Resonator is obtained.")
		return
	end
	local equipped = owned.EquippedWeapon
	local weaponKeys = {}
	for weaponKey, count in pairs(archiveData.Weapons or {}) do
		if tonumber(count) and tonumber(count) > 0 and Assets.GetWeaponInfo(weaponKey) then table.insert(weaponKeys, weaponKey) end
	end
	table.sort(weaponKeys, function(a,b)
		local ia, ib = Assets.GetWeaponInfo(a), Assets.GetWeaponInfo(b)
		if tonumber(ia.Rarity) == tonumber(ib.Rarity) then return tostring(ia.Name) < tostring(ib.Name) end
		return (tonumber(ia.Rarity) or 0) > (tonumber(ib.Rarity) or 0)
	end)
	if not selectedWeaponKey or not table.find(weaponKeys, selectedWeaponKey) then selectedWeaponKey = equipped or weaponKeys[1] end
	local weaponGrid = create("Frame", {
		Name = "WeaponGrid",
		Size = UDim2.new(1, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, content)
	create("UIGridLayout", {
		CellSize = UDim2.fromOffset(104, 112),
		CellPadding = UDim2.fromOffset(8, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, weaponGrid)
	for index, weaponKey in ipairs(weaponKeys) do
		local weaponInfo = Assets.GetWeaponInfo(weaponKey)
		local rarity = tonumber(weaponInfo.Rarity) or 3
		local rarityColor = rarity >= 5 and Color3.fromRGB(242, 205, 132) or (rarity == 4 and Color3.fromRGB(170, 139, 222) or Color3.fromRGB(126, 177, 211))
		local chosen = selectedWeaponKey == weaponKey
		local card = create("TextButton", {
			Name = weaponKey, Size = UDim2.fromOffset(104, 112),
			BackgroundColor3 = chosen and Color3.fromRGB(49, 65, 78) or Color3.fromRGB(15, 24, 34),
			BackgroundTransparency = chosen and 0.02 or 0.18,
			Text = "", AutoButtonColor = false, LayoutOrder = index,
		}, weaponGrid)
		corner(card, 5)
		stroke(card, chosen and COLORS.Gold or rarityColor, chosen and 0.12 or 0.58)
		local icon = create("ImageLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(19, 7),
			Size = UDim2.fromOffset(66, 66),
			Image = Assets.GetWeaponArt(weaponKey, "Icon"),
			ScaleType = Enum.ScaleType.Fit,
		}, card)
		local name = label(card, weaponInfo.Name or weaponKey, 9, COLORS.Text, Enum.Font.GothamBold)
		name.Position = UDim2.fromOffset(4, 76)
		name.Size = UDim2.new(1, -8, 0, 18)
		name.TextXAlignment = Enum.TextXAlignment.Center
		name.TextTruncate = Enum.TextTruncate.AtEnd
		local meta = label(card, tostring(rarity) .. "★  •  x" .. tostring(archiveData.Weapons[weaponKey]), 9, rarityColor, Enum.Font.GothamBold)
		meta.Position = UDim2.fromOffset(4, 94)
		meta.Size = UDim2.new(1, -8, 0, 14)
		meta.TextXAlignment = Enum.TextXAlignment.Center
		if equipped == weaponKey then
			local tag = label(card, "EQUIPPED", 7, COLORS.Green, Enum.Font.GothamBold)
			tag.Position = UDim2.fromOffset(3, 2)
			tag.Size = UDim2.new(1, -6, 0, 12)
			tag.TextXAlignment = Enum.TextXAlignment.Center
		end
		card.MouseButton1Click:Connect(function()
			selectedWeaponKey = weaponKey
			renderSection(key)
		end)
	end
	if #weaponKeys == 0 then note("No registered weapons in your inventory.") end

	clearContext()
	contextHeading("WEAPON DETAILS")
	local selectedInfo = selectedWeaponKey and Assets.GetWeaponInfo(selectedWeaponKey)
	if selectedInfo then
		contextRow("NAME", selectedInfo.Name or selectedWeaponKey)
		contextRow("RARITY", tostring(selectedInfo.Rarity or "—") .. "★")
		contextRow("CLASS", selectedInfo.Class or "—")
		contextRow("CATEGORY", selectedInfo.Category or "—")
		contextNote(selectedInfo.Description ~= "" and (selectedInfo.Description or "") or "No weapon description has been registered.")
		contextButton(equipped == selectedWeaponKey and "CURRENTLY EQUIPPED" or "EQUIP WEAPON", function()
			local ok, err = requestAction("EquipWeapon", {Character = key, Weapon = selectedWeaponKey})
			if ok then refreshGrid() renderSection(key) else contextNote("Could not equip weapon: " .. tostring(err)) end
		end, equipped ~= selectedWeaponKey)
	end
	contextButton("UNEQUIP WEAPON", function()
		local ok, err = requestAction("EquipWeapon", {Character = key, Weapon = ""})
		if ok then refreshGrid() renderSection(key) else contextNote("Could not unequip weapon: " .. tostring(err)) end
	end, equipped ~= nil)
end

local FORTE_INFO = {
	BasicAttack = {"Basic Attack", "The Resonator's standard attack sequence and its enhanced variations."},
	ResonanceSkill = {"Resonance Skill", "A signature ability with its own cooldown and combat effect."},
	ResonanceLiberation = {"Resonance Liberation", "The Resonator's ultimate ability, activated after building Resonance Energy."},
	ForteCircuit = {"Forte Circuit", "The central mechanic that defines the Resonator's unique combat flow."},
	IntroSkill = {"Intro Skill", "An entry ability triggered when the Resonator enters the field."},
	OutroSkill = {"Outro Skill", "An exit ability triggered when the Resonator leaves the field."},
}

local function renderForte(key, owned)
	sectionLabel("FORTE / SKILL DEVELOPMENT", COLORS.Text)
	if not owned then
		note("Obtain this Resonator to inspect their Forte abilities.")
		contextHeading("FORTE DETAILS")
		contextNote("Skill details become available when this Resonator is owned.")
		return
	end
	for index, skillKey in ipairs(Config.Progression.SkillKeys or {}) do
		local info = FORTE_INFO[skillKey] or {skillKey, "Ability details are not configured."}
		local selected = selectedSkillKey == skillKey
		local level = tonumber((owned.Skills or {})[skillKey]) or 1
		local button = create("TextButton", {
			Size = UDim2.new(1, -8, 0, 48),
			BackgroundColor3 = selected and Color3.fromRGB(48, 65, 80) or Color3.fromRGB(16, 25, 35),
			BackgroundTransparency = selected and 0.04 or 0.18,
			Text = "", AutoButtonColor = false,
		}, content)
		corner(button, 4)
		stroke(button, selected and COLORS.Gold or COLORS.Line, selected and 0.25 or 0.82)
		local number = label(button, string.format("%02d", index), 12, selected and COLORS.Gold or COLORS.Muted, Enum.Font.GothamBold)
		number.Position = UDim2.fromOffset(10, 0)
		number.Size = UDim2.fromOffset(28, 48)
		local name = label(button, string.upper(info[1]), 9, COLORS.Text, Enum.Font.GothamBold)
		name.Position = UDim2.fromOffset(43, 4)
		name.Size = UDim2.new(1, -98, 0, 18)
		local levelLabel = label(button, "Lv. " .. level, 10, COLORS.Gold, Enum.Font.GothamBold)
		levelLabel.Position = UDim2.new(1, -54, 0, 0)
		levelLabel.Size = UDim2.fromOffset(45, 48)
		levelLabel.TextXAlignment = Enum.TextXAlignment.Right
		button.MouseButton1Click:Connect(function() selectedSkillKey = skillKey renderSection(key) end)
	end
	clearContext()
	contextHeading("FORTE DETAILS")
	local info = FORTE_INFO[selectedSkillKey] or {selectedSkillKey, "Ability details are not configured."}
	contextRow("ABILITY", info[1])
	contextRow("CURRENT LEVEL", "Lv. " .. tostring((owned.Skills or {})[selectedSkillKey] or 1))
	contextNote(info[2])
	contextNote("Skill upgrade costs and server actions have not been implemented yet. This panel will not display fake upgrade buttons.")
end

local function renderResonance(key, owned)
	for _, child in ipairs(stage:GetChildren()) do child:Destroy() end
	local unlocked = owned and math.clamp(tonumber(owned.ResonanceNodes) or 0, 0, 6) or 0
	local positions = {
		UDim2.new(0.5, -23, 0.12, 0),
		UDim2.new(0.27, -23, 0.34, 0),
		UDim2.new(0.73, -23, 0.34, 0),
		UDim2.new(0.27, -23, 0.60, 0),
		UDim2.new(0.73, -23, 0.60, 0),
		UDim2.new(0.5, -23, 0.82, 0),
	}
	local links = {{1,2},{1,3},{2,4},{3,5},{4,6},{5,6}}
	for _, link in ipairs(links) do
		local p1, p2 = positions[link[1]], positions[link[2]]
		local x1, y1 = p1.X.Scale, p1.Y.Scale
		local x2, y2 = p2.X.Scale, p2.Y.Scale
		local dx, dy = (x2-x1)*stage.AbsoluteSize.X, (y2-y1)*stage.AbsoluteSize.Y
		local length = math.sqrt(dx*dx+dy*dy)
		local line = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new((x1+x2)/2, 0, (y1+y2)/2, 0),
			Size = UDim2.fromOffset(length, 2),
			Rotation = math.deg(math.atan2(dy, dx)),
			BackgroundColor3 = Color3.fromRGB(183, 207, 222),
			BackgroundTransparency = 0.58,
			BorderSizePixel = 0,
		}, stage)
		line.ZIndex = 1
	end
	for index, position in ipairs(positions) do
		local isUnlocked = index <= unlocked
		local selected = selectedResonanceNode == index
		local node = create("TextButton", {
			Name = "ResonanceNode" .. index,
			Position = position,
			Size = UDim2.fromOffset(46, 46),
			BackgroundColor3 = isUnlocked and Color3.fromRGB(184, 207, 217) or Color3.fromRGB(21, 32, 45),
			BackgroundTransparency = isUnlocked and 0.02 or 0.08,
			Text = isUnlocked and "✦" or "◇",
			TextColor3 = isUnlocked and Color3.fromRGB(15, 29, 41) or COLORS.Muted,
			TextSize = 20,
			Font = Enum.Font.GothamBold,
			ZIndex = 2,
		}, stage)
		corner(node, 23)
		stroke(node, selected and COLORS.Text or (isUnlocked and COLORS.Blue or COLORS.Line), selected and 0 or 0.42)
		node.MouseButton1Click:Connect(function() selectedResonanceNode = index renderSection(key) end)
	end
	clearContent()
	sectionLabel("RESONANCE CHAIN", COLORS.Text)
	infoRow("UNLOCKED NODES", tostring(unlocked) .. " / 6")
	if not owned then note("Additional copies unlock Resonance nodes.") end
	clearContext()
	contextHeading("RESONANCE " .. tostring(selectedResonanceNode))
	contextRow("STATUS", selectedResonanceNode <= unlocked and "UNLOCKED" or "SEALED")
	contextRow("COPIES REQUIRED", tostring(selectedResonanceNode + 1))
	contextNote(selectedResonanceNode <= unlocked and "This Resonance node is active for this Resonator." or "Obtain additional copies of this Resonator to unlock this node.")
end

local function renderEchoes(key, owned)
	sectionLabel("ECHO LOADOUT", COLORS.Text)
	if not owned then
		note("Obtain this Resonator to prepare an Echo loadout.")
		contextHeading("ECHO DETAILS")
		contextNote("Echo loadout details become available when this Resonator is owned.")
		return
	end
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
	contextNote("Echo inventory, equip selection, main-stat rolls and set bonuses are not connected to the server yet. The five Wuthering Waves-style slots are displayed without fabricating Echo data.")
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
	if #skins == 0 then note("No outfits have been registered for this Resonator.") end
	clearContext()
	contextHeading("OUTFIT DETAILS")
	local skinInfo = selectedSkinKey and Config.Skins[selectedSkinKey]
	if not skinInfo then contextNote("No outfit selected.") return end
	local unlocked = archiveData.UnlockedSkins and archiveData.UnlockedSkins[selectedSkinKey] == true
	local equipped = owned and owned.EquippedSkin == selectedSkinKey
	contextRow("OUTFIT", skinInfo.DisplayName or selectedSkinKey)
	contextRow("ACQUISITION", skinInfo.Source or "Unavailable")
	contextRow("STATUS", equipped and "EQUIPPED" or (unlocked and "OWNED" or "LOCKED"))
	if not owned then contextNote("Obtain this Resonator before managing outfits.")
	elseif unlocked then
		contextButton(equipped and "CURRENT OUTFIT" or "EQUIP OUTFIT", function()
			local ok, err = requestAction("EquipSkin", {Character = key, Skin = selectedSkinKey})
			if ok then renderSection(key) else contextNote("Could not equip outfit: " .. tostring(err)) end
		end, not equipped)
	elseif skinInfo.Source == "Shop" then
		contextButton("PURCHASE  /  " .. tostring(skinInfo.Price or "—") .. " " .. tostring(skinInfo.Currency or ""), function()
			local ok, err = requestAction("PurchaseSkin", {Character = key, Skin = selectedSkinKey})
			if ok then renderSection(key) else contextNote("Purchase failed: " .. tostring(err)) end
		end, (tonumber(skinInfo.Price) or 0) > 0 and type(skinInfo.Currency) == "string")
	else
		contextNote("This outfit is not currently available for direct purchase.")
	end
end

function renderSection(key)
	detailOverlay.Visible = false
	content = statContent
	local info = Assets.GetCharacterInfo(key)
	if not info then return end
	-- Keep the main Resonator stats panel fixed at all times.
	-- More Stats, Combat Style and Upgrade Character open in the
	-- independent full-screen detail overlay and must never resize this panel.
	left.Size = UDim2.new(0.235, 0, 0.84, 0)
	local owned = ownedInfo(key)
	clearContent()
	clearContext()
	sectionContent.Visible = activeSection ~= "Overview"
	for _, child in ipairs(stage:GetChildren()) do child:Destroy() end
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
	selectedSkillKey = "BasicAttack"
	selectedEchoSlot = "Cost4"
	selectedResonanceNode = 1
	selectedSkinKey = nil
	local selectedIndex = table.find(characterKeys, key) or 1
	characterCounter.Text = string.format("%02d / %02d", selectedIndex, #characterKeys)
	detailName.Text = string.upper(info.Name or key)
	detailMeta.Text = tostring(info.Element or "Unknown") .. "   •   " .. tostring(info.Rarity or "—") .. "★"
	-- The character artwork is intentionally not displayed.
	local owned = ownedInfo(key)
	ownership.Text = owned and ("OWNED  •  " .. tostring(owned.Copies or 1) .. " COPIES") or "NOT OWNED  •  PREVIEW"

	-- Hollow stars represent ascension stages, not character rarity.
	local ascension = owned and math.clamp(math.floor(tonumber(owned.Ascension) or 0), 0, 6) or 0
	rarityText.Text = string.rep("◆", math.min(ascension, 5)) .. string.rep("◇", 5 - math.min(ascension, 5))
	rarityText.TextColor3 = COLORS.Text
	renderSection(key)
	if refreshGrid then refreshGrid() end
end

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
		Size = UDim2.fromOffset(62, 62),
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
	card.Position = UDim2.new(0.5, 0, 0, 10 + (rosterIndex - 1) * 74)
	corner(card, 35)
	create("UIAspectRatioConstraint", {AspectRatio = 1}, card)
	if selected then
		create("UIStroke", {Color = rarityColor, Thickness = 2.5, Transparency = 0}, card)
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

refreshGrid = function()
	clearGrid()
	for index, key in ipairs(characterKeys) do
		makeCard(key)
		local card = grid:FindFirstChild(key)
		if card then card.LayoutOrder = index end
	end
	grid.CanvasSize = UDim2.fromOffset(0, math.max(grid.AbsoluteSize.Y, #characterKeys * 74 + 24))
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
		Text = SECTION_ICONS[sectionKey] or "•",
		TextColor3 = selected and Color3.fromRGB(236, 244, 250) or Color3.fromRGB(159, 179, 196),
		TextSize = 20,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Center,
		AutoButtonColor = false,
	}, tabs)
	button:SetAttribute("SectionTitle", SECTION_TITLES[sectionKey] or sectionKey)
	corner(button, 23)
	local outline = stroke(button, selected and Color3.fromRGB(216, 231, 243) or Color3.fromRGB(130, 153, 171), selected and 0.08 or 0.84)
	local activeMark = create("Frame", {
		Name = "ActiveMark",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -5, 0.5, 0),
		Size = UDim2.new(0, 3, 0, selected and 25 or 0),
		BackgroundColor3 = Color3.fromRGB(226, 238, 247),
		BorderSizePixel = 0,
	}, button)
	corner(activeMark, 2)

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
				if mark then mark.Size = UDim2.new(0, 3, 0, isSelected and 25 or 0) end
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
		local tabCaption = label(button, string.upper(SECTION_TITLES[button.Name] or button.Name), 8, button.Name == activeSection and Color3.fromRGB(232, 241, 248) or COLORS.Muted, Enum.Font.GothamBold)
		tabCaption.AnchorPoint = Vector2.new(0.5, 0)
		tabCaption.Position = UDim2.new(0.5, 0, 1, -1)
		tabCaption.Size = UDim2.new(0, 76, 0, 12)
		tabCaption.TextXAlignment = Enum.TextXAlignment.Center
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
