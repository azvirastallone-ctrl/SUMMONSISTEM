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

local backgroundGlow = create("Frame", {
	Name = "Atmosphere", Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(2, 4, 7), BackgroundTransparency = 0,
}, root)
local glowGradient = create("UIGradient", {
	Rotation = 0,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(2, 4, 7)),
		ColorSequenceKeypoint.new(0.52, Color3.fromRGB(5, 8, 12)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(2, 4, 7)),
	}),
}, backgroundGlow)

local top = create("Frame", {
	Name = "TopBar", Size = UDim2.new(1, 0, 0, 66),
	BackgroundTransparency = 1,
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

local close = create("TextButton", {
	Name = "Close", Size = UDim2.fromOffset(42, 42),
	Position = UDim2.new(1, -62, 0, 12),
	BackgroundColor3 = Color3.fromRGB(18, 27, 39),
	BackgroundTransparency = 0.22, Text = "×",
	TextColor3 = COLORS.Text, TextSize = 29, Font = Enum.Font.Gotham,
}, top)
corner(close, 21)
close.MouseButton1Click:Connect(function()
	TweenService:Create(archiveBlur, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = 0}):Play()
	task.delay(0.16, function()
		if gui.Parent then gui.Enabled = false end
	end)
end)

local body = create("Frame", {
	Name = "Body", Position = UDim2.fromOffset(28, 70),
	Size = UDim2.new(1, -56, 1, -92), BackgroundTransparency = 1,
}, root)

-- Left: level, progress and combat attributes.
local left = create("Frame", {
	Name = "StatsPanel", Position = UDim2.new(0.065, 0, 0.16, 0),
	Size = UDim2.new(0.19, 0, 0.78, 0),
	BackgroundColor3 = Color3.fromRGB(8, 15, 24), BackgroundTransparency = 1,
}, body)

local statHeader = label(left, "Combat Attributes", 12, COLORS.Text, Enum.Font.GothamBold)
statHeader.Position = UDim2.fromOffset(10, 0)
statHeader.Size = UDim2.new(1, -20, 0, 18)

local levelText = label(left, "Lv. 1 / 90", 20, COLORS.Text, Enum.Font.GothamMedium)
levelText.Position = UDim2.fromOffset(8, 22)
levelText.Size = UDim2.new(1, -16, 0, 30)

local levelBarBack = create("Frame", {
	Name = "LevelBarBack", Position = UDim2.fromOffset(8, 52),
	Size = UDim2.new(1, -20, 0, 5), BackgroundColor3 = Color3.fromRGB(50, 61, 72),
}, left)
corner(levelBarBack, 3)
local levelBar = create("Frame", {
	Name = "LevelBar", Size = UDim2.new(0, 0, 1, 0),
	BackgroundColor3 = COLORS.Gold,
}, levelBarBack)
corner(levelBar, 3)

local rarityText = label(left, "◇  ◇  ◇  ◇  ◇", 17, COLORS.Text, Enum.Font.GothamBold)
rarityText.Position = UDim2.fromOffset(8, 58)
rarityText.Size = UDim2.new(1, -16, 0, 24)

local statusLine = create("Frame", {
	Position = UDim2.fromOffset(8, 88), Size = UDim2.new(1, -16, 0, 1),
	BackgroundColor3 = COLORS.Line, BackgroundTransparency = 0.2,
}, left)

local statContent = create("ScrollingFrame", {
	Name = "LeftSummaryContent", Position = UDim2.fromOffset(0, 96),
	Size = UDim2.new(1, 0, 1, -96), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 2,
	ScrollBarImageColor3 = COLORS.Gold, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, left)
local leftSummaryContent = statContent
create("UIPadding", {
	PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10),
	PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
}, leftSummaryContent)
create("UIListLayout", {
	Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder,
}, leftSummaryContent)

-- Center: large character artwork / optional 3D viewport.
local stage = create("Frame", {
	Name = "CharacterStage", Position = UDim2.new(0.245, 0, -0.015, 0),
	Size = UDim2.new(0.445, 0, 1.03, 0),
	BackgroundTransparency = 1, ClipsDescendants = true,
}, body)

local detailArt = create("ImageLabel", {
	Name = "CharacterArtFallback", Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Fit,
}, stage)

local viewport = create("ViewportFrame", {
	Name = "CharacterViewport3D", Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1, Visible = false,
	Ambient = Color3.fromRGB(170, 170, 180),
	LightColor = Color3.fromRGB(255, 244, 220),
	LightDirection = Vector3.new(-1, -1, -1),
}, stage)
local viewportWorld = create("WorldModel", {Name = "World"}, viewport)
local viewportCamera = create("Camera", {Name = "Camera"}, viewport)
viewport.CurrentCamera = viewportCamera

local stageHint = label(stage, "CHARACTER ARTWORK NOT CONFIGURED", 10, COLORS.Muted, Enum.Font.GothamMedium)
stageHint.Position = UDim2.new(0, 12, 1, -28)
stageHint.Size = UDim2.new(1, -24, 0, 18)
stageHint.TextXAlignment = Enum.TextXAlignment.Center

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
	Name = "DetailPanel", Position = UDim2.new(0.705, 0, 0.055, 0),
	Size = UDim2.new(0.19, 0, 0.16, 0), BackgroundTransparency = 1,
}, body)

local detailName = label(right, "SELECT A CHARACTER", 25, COLORS.Text, Enum.Font.GothamBold)
detailName.Position = UDim2.fromOffset(0, 0)
detailName.Size = UDim2.new(1, -4, 0, 38)
detailName.TextWrapped = true
detailName.TextTruncate = Enum.TextTruncate.AtEnd

local detailMeta = label(right, "—", 12, COLORS.Gold, Enum.Font.GothamMedium)
detailMeta.Position = UDim2.fromOffset(0, 42)
detailMeta.Size = UDim2.new(1, -4, 0, 24)

local ownership = label(right, "CHARACTER PREVIEW", 9, COLORS.Muted, Enum.Font.GothamMedium)
ownership.Position = UDim2.fromOffset(0, 68)
ownership.Size = UDim2.new(1, -4, 0, 18)

local tabs = create("Frame", {
	Name = "SectionTabs", Position = UDim2.new(0.002, 0, 0.13, 0),
	Size = UDim2.new(0, 62, 0.76, 0), BackgroundTransparency = 1,
}, body)

-- Dedicated section workspace, separate from the left stats panel.
local sectionContent = create("ScrollingFrame", {
	Name = "SectionWorkspace",
	Position = UDim2.new(0.705, 0, 0.225, 0),
	Size = UDim2.new(0.19, 0, 0.735, 0),
	BackgroundColor3 = Color3.fromRGB(5, 9, 14),
	BackgroundTransparency = 0.16,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = Color3.fromRGB(170, 190, 207),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ClipsDescendants = true,
}, body)
corner(sectionContent, 5)
stroke(sectionContent, Color3.fromRGB(150, 170, 188), 0.82)
local content = sectionContent
create("UIPadding", {
	PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 14),
	PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 9),
}, sectionContent)
create("UIListLayout", {
	Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder,
}, sectionContent)
-- Section buttons are manually positioned on an inward-facing arc.

-- Right-side vertical Resonator carousel.
local grid = create("ScrollingFrame", {
	Name = "CharacterRoster", Visible = true, Position = UDim2.new(0.915, 0, 0.11, 0),
	Size = UDim2.new(0.075, 0, 0.84, 0),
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
local selectedKey = nil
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

local function clearLeftSummary()
	for _, child in ipairs(leftSummaryContent:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end
end

local function renderLeftSummary(key, info, owned)
	clearLeftSummary()
	local stats = Config.CharacterStats[key] or {}
	local rows = {
		{"HP", stats.HP or "—"},
		{"ATK", stats.ATK or "—"},
		{"DEF", stats.DEF or "—"},
		{"CRIT. RATE", stats.CritRate or "—"},
		{"CRIT. DMG", stats.CritDamage or "—"},
		{"ENERGY REGEN", stats.EnergyRegen or "—"},
	}
	for _, entry in ipairs(rows) do
		local row = create("Frame", {
			Size = UDim2.new(1, -6, 0, 34),
			BackgroundColor3 = Color3.fromRGB(170, 190, 207),
			BackgroundTransparency = 0.93,
			BorderSizePixel = 0,
		}, leftSummaryContent)
		local name = label(row, entry[1], 9, COLORS.Muted, Enum.Font.GothamMedium)
		name.Position = UDim2.fromOffset(7, 0)
		name.Size = UDim2.new(0.58, -7, 1, 0)
		local value = label(row, tostring(entry[2]), 11, COLORS.Text, Enum.Font.GothamBold)
		value.Position = UDim2.new(0.58, 0, 0, 0)
		value.Size = UDim2.new(0.42, -7, 1, 0)
		value.TextXAlignment = Enum.TextXAlignment.Right
	end
	local ascension = owned and math.clamp(math.floor(tonumber(owned.Ascension) or 0), 0, 6) or 0
	local ascensionLabel = label(leftSummaryContent, "ASCENSION  " .. tostring(ascension) .. " / 6", 10, COLORS.Text, Enum.Font.GothamBold)
	ascensionLabel.Size = UDim2.new(1, -6, 0, 24)
end

local function sectionLabel(text, color)
	local item = label(content, text, 13, color or COLORS.Text, Enum.Font.GothamBold)
	item.Size = UDim2.new(1, -8, 0, 24)
	return item
end

local function infoRow(titleText, valueText)
	local row = create("Frame", {
		Size = UDim2.new(1, -8, 0, 42),
		BackgroundColor3 = Color3.fromRGB(177, 196, 211),
		BackgroundTransparency = 0.89,
		BorderSizePixel = 0,
	}, content)
	corner(row, 4)
	stroke(row, Color3.fromRGB(190, 207, 220), 0.94)
	local accent = create("Frame", {
		Position = UDim2.fromOffset(0, 7), Size = UDim2.new(0, 2, 1, -14),
		BackgroundColor3 = COLORS.Gold, BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
	}, row)
	corner(accent, 2)
	local leftText = label(row, string.upper(titleText), 10, Color3.fromRGB(169, 184, 199), Enum.Font.GothamMedium)
	leftText.Position = UDim2.fromOffset(12, 0)
	leftText.Size = UDim2.new(0.58, -12, 1, 0)
	local rightText = label(row, tostring(valueText), 12, COLORS.Text, Enum.Font.GothamBold)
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
	if currentTrack then
		pcall(function() currentTrack:Stop() currentTrack:Destroy() end)
		currentTrack = nil
	end
	for _, child in ipairs(viewportWorld:GetChildren()) do child:Destroy() end
	currentModel = nil
	viewport.Visible = false
	detailArt.Visible = true
	stageHint.Visible = detailArt.Image == ""

	if not Config.CharacterPresentation.Enabled then return end
	local modelFolder = folder:FindFirstChild(Config.CharacterPresentation.ModelFolder)
	if not modelFolder then return end
	local source = modelFolder:FindFirstChild(key)
	if not source or not source:IsA("Model") then return end

	local clone = source:Clone()
	clone.Parent = viewportWorld
	currentModel = clone
	local primary = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart", true)
	if not primary then clone:Destroy() return end
	clone.PrimaryPart = primary
	clone:PivotTo(CFrame.new(0, 0, 0))
	local _, size = clone:GetBoundingBox()
	local largest = math.max(size.X, size.Y, size.Z)
	local distance = math.max(5, largest * 2.2)
	viewportCamera.CFrame = CFrame.lookAt(Vector3.new(distance * 0.15, size.Y * 0.12, distance), Vector3.new(0, size.Y * 0.12, 0))
	viewport.Visible = true
	detailArt.Visible = false
	stageHint.Visible = false

	local animationKey = activeSection
	if activeSection == "SkillTree" then animationKey = "Forte" end
	if activeSection == "Outfits" then animationKey = "Skins" end
	local animationId = Config.CharacterPresentation.IdleAnimations[activeSection] or Config.CharacterPresentation.IdleAnimations[animationKey]
	if animationId and tostring(animationId) ~= "" then
		local humanoid = clone:FindFirstChildOfClass("Humanoid")
		local animator
		if humanoid then
			animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
		else
			local controller = clone:FindFirstChildOfClass("AnimationController") or Instance.new("AnimationController", clone)
			animator = controller:FindFirstChildOfClass("Animator") or Instance.new("Animator", controller)
		end
		local animation = Instance.new("Animation")
		animation.AnimationId = tostring(animationId)
		local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
		if ok and track then
			currentTrack = track
			track.Looped = true
			track:Play()
		end
	end
end

local function renderOverview(key, info, owned)
	local stats = Config.CharacterStats[key] or {}
	local level = owned and (tonumber(owned.Level) or 1) or 1
	local maxLevel = owned and (tonumber(owned.MaxLevel) or 15) or 15
	levelText.Text = "Lv. " .. tostring(level) .. " / " .. tostring(maxLevel)
	levelBar.Size = UDim2.new(math.clamp(level / math.max(1, maxLevel), 0, 1), 0, 1, 0)

	-- Header strip inspired by the Resonator attribute panel.
	local heading = sectionLabel("Combat Roles", COLORS.Text)
	heading.Size = UDim2.new(1, -8, 0, 25)
	local combatType = stats.CombatType or stats.CombatStyle or info.CombatType or info.CombatStyle or "—"
	local typeCard = create("Frame", {
		Size = UDim2.new(1, -8, 0, 43),
		BackgroundColor3 = Color3.fromRGB(175, 195, 213),
		BackgroundTransparency = 0.91,
		BorderSizePixel = 0,
	}, content)
	corner(typeCard, 6)
	stroke(typeCard, Color3.fromRGB(190, 207, 220), 0.88)
	local typeCaption = label(typeCard, "WEAPON TYPE", 9, COLORS.Muted, Enum.Font.GothamBold)
	typeCaption.Position = UDim2.fromOffset(11, 4)
	typeCaption.Size = UDim2.new(1, -22, 0, 14)
	local typeValue = label(typeCard, tostring(combatType), 14, COLORS.Text, Enum.Font.GothamBold)
	typeValue.Position = UDim2.fromOffset(11, 17)
	typeValue.Size = UDim2.new(1, -22, 0, 21)

	sectionLabel(" ", COLORS.Text)
	infoRow("HP", tostring(stats.HP or "—"))
	infoRow("ATK", tostring(stats.ATK or "—"))
	infoRow("DEF", tostring(stats.DEF or "—"))
	infoRow("CRIT. RATE", tostring(stats.CritRate or "—"))
	infoRow("CRIT. DMG", tostring(stats.CritDamage or "—"))
	infoRow("ENERGY REGEN", tostring(stats.EnergyRegen or "—"))

	local expanded = false
	local extraHolder
	local moreButton = create("TextButton", {
		Size = UDim2.new(1, -8, 0, 37),
		BackgroundColor3 = Color3.fromRGB(184, 199, 214),
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		Text = "＋   MORE COMBAT STATS",
		TextColor3 = COLORS.Gold,
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = true,
	}, content)
	corner(moreButton, 5)
	stroke(moreButton, Color3.fromRGB(165, 190, 210), 0.72)
	moreButton.MouseButton1Click:Connect(function()
		expanded = not expanded
		moreButton.Text = expanded and "－   HIDE COMBAT STATS" or "＋   MORE COMBAT STATS"
		if extraHolder then extraHolder:Destroy() extraHolder = nil end
		if expanded then
			extraHolder = create("Frame", {
				Name = "AdditionalCombatStats",
				Size = UDim2.new(1, -8, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
			}, content)
			create("UIListLayout", {
				Padding = UDim.new(0, 7),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}, extraHolder)
			local function extraRow(titleText, value)
				local row = create("Frame", {
					Size = UDim2.new(1, 0, 0, 36),
					BackgroundColor3 = Color3.fromRGB(177, 196, 211),
					BackgroundTransparency = 0.91,
					BorderSizePixel = 0,
				}, extraHolder)
				corner(row, 5)
				stroke(row, Color3.fromRGB(190, 207, 220), 0.92)
				local leftText = label(row, titleText, 9, Color3.fromRGB(169, 184, 199), Enum.Font.GothamMedium)
				leftText.Position = UDim2.fromOffset(10, 0)
				leftText.Size = UDim2.new(0.64, -10, 1, 0)
				local rightText = label(row, tostring(value), 11, COLORS.Text, Enum.Font.GothamBold)
				rightText.Position = UDim2.new(0.64, 0, 0, 0)
				rightText.Size = UDim2.new(0.36, -10, 1, 0)
				rightText.TextXAlignment = Enum.TextXAlignment.Right
			end
			extraRow("ELEMENTAL DAMAGE", stats.ElementalDamage or stats.ElementDamage or "—")
			extraRow("COOLDOWN TIME", stats.CooldownTime or stats.Cooldown or "—")
			extraRow("DODGE CHANCE", stats.DodgeChance or "—")
			extraRow("COUNTERATTACK CHANCE", stats.CounterattackChance or stats.CounterAttackChance or "—")
		end
	end)

	sectionLabel("RESONATOR PROGRESSION", COLORS.Text)
	infoRow("ASCENSION", tostring(owned and owned.Ascension or 0))
	infoRow("RESONANCE CHAIN", tostring(owned and owned.ResonanceNodes or 0) .. " / 6")
	if owned then
		infoRow("EQUIPPED WEAPON", owned.EquippedWeapon or "None")
		sectionLabel("CHARACTER DEVELOPMENT", COLORS.Gold)
		local inventory = archiveData.Inventory or {}
		local oro = tonumber((archiveData.Currencies or {}).Oro) or 0
		local ascension = tonumber(owned.Ascension) or 0
		local costs = Config.Progression.LevelCosts or {Base = 250, PerLevel = 175}
		local targetDefault = math.min(maxLevel, level + 1)
		local targetBox = create("TextBox", {
			Size = UDim2.new(1, -8, 0, 38),
			BackgroundColor3 = COLORS.Panel3,
			TextColor3 = COLORS.Text,
			PlaceholderColor3 = COLORS.Muted,
			Text = tostring(targetDefault),
			PlaceholderText = "Target level",
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			ClearTextOnFocus = false,
			}, content)
		corner(targetBox, 7)
		stroke(targetBox, COLORS.Line, 0.35)
		local levelCostLabel = label(content, "ORO REQUIRED: —  •  AVAILABLE: " .. formatNumber(oro), 10, COLORS.Gold, Enum.Font.GothamBold)
		levelCostLabel.Size = UDim2.new(1, -8, 0, 22)
		local function updateLevelCost()
			local target = math.floor(tonumber(targetBox.Text) or 0)
			if target <= level or target > maxLevel then
				levelCostLabel.Text = "SELECT A LEVEL BETWEEN " .. tostring(level + 1) .. " AND " .. tostring(maxLevel)
				return
			end
			local total = 0
			for nextLevel = level + 1, target do
				total += math.floor((tonumber(costs.Base) or 0) + nextLevel * (tonumber(costs.PerLevel) or 0))
			end
			levelCostLabel.Text = "ORO REQUIRED: " .. formatNumber(total) .. "  •  AVAILABLE: " .. formatNumber(oro)
		end
		targetBox:GetPropertyChangedSignal("Text"):Connect(updateLevelCost)
		updateLevelCost()
		actionButton("LEVEL UP TO SELECTED LEVEL", function()
			local target = math.floor(tonumber(targetBox.Text) or 0)
			local ok, err = requestAction("LevelUp", {Character = key, TargetLevel = target})
			if ok then
				refreshGrid()
				renderSection(key)
			else
				local messages = {InsufficientOro = "Not enough Oro.", LevelCapReached = "You have reached the current level cap.", TargetNotHigher = "Choose a higher target level.", InvalidTargetLevel = "Enter a valid target level."}
				note(messages[err] or ("Level up failed: " .. tostring(err)))
			end
		end, level < maxLevel)
		local nextAscension = ascension + 1
		if nextAscension <= 6 then
			local requirement = (Config.Progression.AscensionCosts or {})[nextAscension] or {}
			local requiredLevel = nextAscension == 6 and 90 or nextAscension * 15
			sectionLabel(nextAscension == 6 and "LIMIT BREAK  /  LEVEL 95" or ("ASCENSION " .. tostring(nextAscension)), COLORS.Gold)
			infoRow("REQUIRED LEVEL", tostring(requiredLevel))
			infoRow("ORO COST", formatNumber(requirement.Gold or 0))
			local flowerKey = (Config.Progression.CharacterFlowers or {})[key] or (key .. "Flower")
			local flowerCount = (Config.Progression.AscensionFlowerCount or {})[nextAscension] or 0
			if flowerKey then
				infoRow("CHARACTER FLOWER", tostring(inventory[flowerKey] or 0) .. " / " .. tostring(flowerCount))
			else
				note("Character flower not configured for this character yet.")
			end
			for itemKey, amount in pairs(requirement.Materials or {}) do
				infoRow(itemKey, tostring(inventory[itemKey] or 0) .. " / " .. tostring(amount))
			end
			local canAttempt = level >= requiredLevel
			actionButton(nextAscension == 6 and "UNLOCK LIMIT BREAK" or "ASCEND CHARACTER", function()
				local ok, err = requestAction("AscendCharacter", {Character = key})
				if ok then
					refreshGrid()
					renderSection(key)
				else
					local message = tostring(err)
					if err == "InsufficientOro" then message = "Not enough Oro."
					elseif err == "RequiredLevel" then message = "The required character level has not been reached."
					elseif string.sub(message, 1, 15) == "MissingMaterial" then message = "Missing material: " .. string.sub(message, 17)
					elseif err == "AscensionNotConfigured" then message = "Ascension costs are not configured."
					end
					note("Ascension failed: " .. message)
				end
			end, canAttempt)
		end
	else
		note("PREVIEW MODE  •  CHARACTER NOT OWNED")
	end
	if type(Config.CharacterStats[key]) ~= "table" then
		note("Base combat attributes have not been registered for this Resonator yet. Add their values in CharacterSystemConfig.")
	end
end
local function renderWeapons(key, owned)
	sectionLabel("WEAPON EQUIPMENT", COLORS.Gold)
	if not owned then note("Obtain this character before equipping a weapon.") return end
	local equipped = owned.EquippedWeapon
	infoRow("CURRENT WEAPON", equipped or "None")
	actionButton("UNEQUIP WEAPON", function()
		local ok, err = requestAction("EquipWeapon", {Character = key, Weapon = ""})
		if ok then renderSection(key) else note("Could not unequip weapon: " .. tostring(err)) end
	end, equipped ~= nil)

	local found = 0
	for weaponKey, count in pairs(archiveData.Weapons or {}) do
		local weaponInfo = Assets.GetWeaponInfo(weaponKey)
		if weaponInfo then
			found += 1
			local rarity = tonumber(weaponInfo.Rarity) or 0
			local buttonText = (equipped == weaponKey and "EQUIPPED  •  " or "EQUIP  •  ")
				.. tostring(weaponInfo.Name or weaponKey)
				.. "  •  " .. tostring(rarity) .. "★  •  x" .. tostring(count)
			actionButton(buttonText, function()
				local ok, err = requestAction("EquipWeapon", {Character = key, Weapon = weaponKey})
				if ok then renderSection(key) else note("Could not equip weapon: " .. tostring(err)) end
			end, equipped ~= weaponKey)
		end
	end
	if found == 0 then note("You do not own any registered weapons yet. Weapons obtained from Summon will appear here.") end
end

local function renderForte(key, owned)
	sectionLabel("RESONANCE SKILL TREE", COLORS.Gold)
	if not owned then
		note("Obtain this Resonator to view and develop their skills.")
		return
	end

	local names = {
		BasicAttack = "Basic Attack",
		ResonanceSkill = "Resonance Skill",
		ResonanceLiberation = "Resonance Liberation",
		ForteCircuit = "Forte Circuit",
		IntroSkill = "Intro Skill",
		OutroSkill = "Outro Skill",
	}
	local descriptions = {
		BasicAttack = "Standard attack sequence",
		ResonanceSkill = "Resonance ability",
		ResonanceLiberation = "Ultimate ability",
		ForteCircuit = "Core mechanic",
		IntroSkill = "Entry ability",
		OutroSkill = "Exit ability",
	}

	for index, skillKey in ipairs(Config.Progression.SkillKeys or {}) do
		local skillLevel = tonumber((owned.Skills or {})[skillKey]) or 1
		local card = create("Frame", {
			Name = skillKey,
			Size = UDim2.new(1, -8, 0, 58),
			BackgroundColor3 = Color3.fromRGB(18, 28, 40),
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
		}, content)
		corner(card, 9)
		stroke(card, Color3.fromRGB(112, 143, 166), 0.76)

		local node = create("Frame", {
			Position = UDim2.fromOffset(10, 10),
			Size = UDim2.fromOffset(38, 38),
			BackgroundColor3 = Color3.fromRGB(37, 53, 68),
			BorderSizePixel = 0,
		}, card)
		corner(node, 19)
		stroke(node, COLORS.Gold, 0.62)
		local nodeText = label(node, string.format("%02d", index), 12, COLORS.Gold, Enum.Font.GothamBold)
		nodeText.Size = UDim2.fromScale(1, 1)
		nodeText.TextXAlignment = Enum.TextXAlignment.Center

		local skillName = label(card, string.upper(names[skillKey] or skillKey), 10, COLORS.Text, Enum.Font.GothamBold)
		skillName.Position = UDim2.fromOffset(58, 8)
		skillName.Size = UDim2.new(1, -126, 0, 18)
		local skillHint = label(card, descriptions[skillKey] or "Resonator ability", 9, COLORS.Muted, Enum.Font.Gotham)
		skillHint.Position = UDim2.fromOffset(58, 28)
		skillHint.Size = UDim2.new(1, -126, 0, 16)

		local levelPill = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(52, 28),
			BackgroundColor3 = Color3.fromRGB(45, 58, 70),
			BorderSizePixel = 0,
		}, card)
		corner(levelPill, 14)
		local levelValue = label(levelPill, "Lv. " .. tostring(skillLevel), 10, COLORS.Gold, Enum.Font.GothamBold)
		levelValue.Size = UDim2.fromScale(1, 1)
		levelValue.TextXAlignment = Enum.TextXAlignment.Center
	end
	note("Skill levels are shown here. Skill upgrade actions will appear when their progression rules are connected.")
end

local function renderResonance(key, owned)
	sectionLabel("RESONANCE CHAIN", COLORS.Gold)
	if not owned then
		note("Resonance nodes unlock as you obtain additional copies of this character.")
		return
	end
	local unlocked = math.clamp(tonumber(owned.ResonanceNodes) or 0, 0, 6)
	infoRow("UNLOCKED NODES", tostring(unlocked) .. " / 6")

	for index = 1, 6 do
		local isUnlocked = index <= unlocked
		local card = create("Frame", {
			Size = UDim2.new(1, -8, 0, 52),
			BackgroundColor3 = isUnlocked and Color3.fromRGB(25, 49, 48) or Color3.fromRGB(18, 26, 37),
			BackgroundTransparency = isUnlocked and 0.08 or 0.18,
			BorderSizePixel = 0,
		}, content)
		corner(card, 9)
		stroke(card, isUnlocked and COLORS.Green or COLORS.Line, isUnlocked and 0.48 or 0.72)

		local node = create("Frame", {
			Position = UDim2.fromOffset(10, 8),
			Size = UDim2.fromOffset(36, 36),
			BackgroundColor3 = isUnlocked and Color3.fromRGB(57, 91, 77) or COLORS.Panel3,
			BorderSizePixel = 0,
		}, card)
		corner(node, 18)
		local nodeLabel = label(node, "R" .. tostring(index), 11, isUnlocked and COLORS.Green or COLORS.Muted, Enum.Font.GothamBold)
		nodeLabel.Size = UDim2.fromScale(1, 1)
		nodeLabel.TextXAlignment = Enum.TextXAlignment.Center

		local state = label(card, isUnlocked and "RESONANCE UNLOCKED" or "RESONANCE SEALED", 9, isUnlocked and COLORS.Green or COLORS.Muted, Enum.Font.GothamBold)
		state.Position = UDim2.fromOffset(56, 0)
		state.Size = UDim2.new(1, -68, 1, 0)
	end
	note("Each additional copy unlocks one Resonance node. Locked nodes remain visible as progression milestones.")
end

local function renderEchoes(key, owned)
	sectionLabel("ECHO LOADOUT", COLORS.Gold)
	if not owned then
		note("Obtain this Resonator to prepare their Echo loadout.")
		return
	end
	local equipped = (archiveData.Echoes or {})[key] or {}
	for index, slot in ipairs(Config.EchoSlots or {}) do
		local itemName = equipped[slot]
		local card = create("Frame", {
			Size = UDim2.new(1, -8, 0, 58),
			BackgroundColor3 = Color3.fromRGB(17, 27, 39),
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
		}, content)
		corner(card, 9)
		stroke(card, itemName and COLORS.Blue or COLORS.Line, itemName and 0.58 or 0.76)

		local icon = create("Frame", {
			Position = UDim2.fromOffset(10, 9),
			Size = UDim2.fromOffset(40, 40),
			BackgroundColor3 = itemName and Color3.fromRGB(40, 61, 78) or COLORS.Panel3,
			BorderSizePixel = 0,
		}, card)
		corner(icon, 8)
		local iconText = label(icon, tostring(index), 13, itemName and COLORS.Blue or COLORS.Muted, Enum.Font.GothamBold)
		iconText.Size = UDim2.fromScale(1, 1)
		iconText.TextXAlignment = Enum.TextXAlignment.Center

		local slotName = label(card, string.upper(tostring(slot)), 10, COLORS.Text, Enum.Font.GothamBold)
		slotName.Position = UDim2.fromOffset(60, 7)
		slotName.Size = UDim2.new(1, -72, 0, 18)
		local itemLabel = label(card, itemName and tostring(itemName) or "EMPTY SLOT", 9, itemName and COLORS.Blue or COLORS.Muted, Enum.Font.GothamMedium)
		itemLabel.Position = UDim2.fromOffset(60, 28)
		itemLabel.Size = UDim2.new(1, -72, 0, 17)
	end
	note("Echo equipment slots are displayed here. Inventory, main stats and set bonuses will be shown when those systems are connected.")
end

local function renderSkins(key, owned)
	sectionLabel("OUTFIT COLLECTION", COLORS.Gold)
	if not owned then note("Obtain this character to manage their outfits.") return end
	local found = 0
	for skinKey, skinInfo in pairs(Config.Skins or {}) do
		if type(skinInfo) == "table" and skinInfo.Character == key then
			found += 1
			local unlocked = archiveData.UnlockedSkins and archiveData.UnlockedSkins[skinKey] == true
			local equipped = owned.EquippedSkin == skinKey
			infoRow(skinInfo.DisplayName or skinKey, unlocked and (equipped and "EQUIPPED" or "OWNED") or tostring(skinInfo.Source or "UNAVAILABLE"))
			if unlocked then
				actionButton(equipped and "CURRENT SKIN" or "EQUIP SKIN", function()
					local ok, err = requestAction("EquipSkin", {Character = key, Skin = skinKey})
					if ok then renderSection(key) else note("Could not equip skin: " .. tostring(err)) end
				end, not equipped)
			elseif skinInfo.Source == "Shop" then
				local priceText = tostring(skinInfo.Price or "—") .. " " .. tostring(skinInfo.Currency or "")
				actionButton("PURCHASE  •  " .. priceText, function()
					local ok, err = requestAction("PurchaseSkin", {Character = key, Skin = skinKey})
					if ok then
						renderSection(key)
					else
						local messages = {
							InsufficientCurrency = "You do not have enough currency.",
							SkinPriceNotConfigured = "This skin has no valid price configured yet.",
							SkinAlreadyOwned = "You already own this skin.",
						}
						note(messages[err] or ("Purchase failed: " .. tostring(err)))
					end
				end, (tonumber(skinInfo.Price) or 0) > 0 and type(skinInfo.Currency) == "string")
			elseif skinInfo.Source == "Robux" then
				actionButton("ROBUX PURCHASE  •  SETUP PENDING", function() end, false)
			else
				actionButton(string.upper(tostring(skinInfo.Source or "UNAVAILABLE")) .. " REWARD", function() end, false)
			end
		end
	end
	if found == 0 then
		note("No skins have been registered for this character yet. The system supports Shop, Event, Reward and Robux acquisitions. Skin entries will appear here once their assets and unlock details are configured.")
	end
end

function renderSection(key)
	local info = Assets.GetCharacterInfo(key)
	if not info then return end
	local owned = ownedInfo(key)
	clearContent()
	renderViewport(key)
	if activeSection == "Overview" then
		renderOverview(key, info, owned)
	elseif activeSection == "Weapon" then
		renderWeapons(key, owned)
	elseif activeSection == "SkillTree" or activeSection == "Forte" then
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
	local selectedIndex = table.find(characterKeys, key) or 1
	characterCounter.Text = string.format("%02d / %02d", selectedIndex, #characterKeys)
	detailName.Text = string.upper(info.Name or key)
	detailMeta.Text = tostring(info.Element or "Unknown") .. "   •   " .. tostring(info.Rarity or "—") .. "★"
	detailArt.Image = getImage(key, "Artwork")
	local owned = ownedInfo(key)
	renderLeftSummary(key, info, owned)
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
		Size = UDim2.fromOffset(54, 54),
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
	-- Curved portrait rail; images remain upright and hitboxes stay circular.
	local rosterT = #characterKeys > 1 and ((rosterIndex - 1) / (#characterKeys - 1) * 2 - 1) or 0
	local inwardOffset = (1 - rosterT * rosterT) * 12
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.Position = UDim2.new(0.5, -inwardOffset, 0, 10 + (rosterIndex - 1) * 66)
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
		Size = UDim2.fromOffset(42, 14),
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
	grid.CanvasSize = UDim2.fromOffset(0, math.max(grid.AbsoluteSize.Y, #characterKeys * 66 + 24))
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
		BackgroundColor3 = selected and Color3.fromRGB(48, 61, 73) or Color3.fromRGB(5, 9, 14),
		BackgroundTransparency = selected and 0.04 or 0.34,
		Text = SECTION_ICONS[sectionKey] or "•",
		TextColor3 = selected and COLORS.Gold or COLORS.Muted,
		TextSize = 21,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Center,
		AutoButtonColor = false,
	}, tabs)
	button:SetAttribute("SectionTitle", SECTION_TITLES[sectionKey] or sectionKey)
	corner(button, 23)
	local outline = stroke(button, selected and COLORS.Gold or Color3.fromRGB(130, 153, 171), selected and 0.22 or 0.78)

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
				tabButton.BackgroundColor3 = isSelected and Color3.fromRGB(48, 65, 80) or Color3.fromRGB(8, 14, 22)
				tabButton.BackgroundTransparency = isSelected and 0.04 or 0.34
				tabButton.TextColor3 = isSelected and COLORS.Gold or COLORS.Muted
				local tabStroke = tabButton:FindFirstChildOfClass("UIStroke")
				if tabStroke then
					tabStroke.Color = isSelected and COLORS.Gold or Color3.fromRGB(130, 153, 171)
					tabStroke.Transparency = isSelected and 0.22 or 0.78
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
		local t = #buttons > 1 and ((index - 1) / (#buttons - 1) * 2 - 1) or 0
		local inwardOffset = (1 - t * t) * 14
		button.AnchorPoint = Vector2.new(0, 0)
		button.Size = UDim2.fromOffset(48, 48)
		button.Position = UDim2.fromOffset(2 + inwardOffset, startY + (index - 1) * step)
		button.TextXAlignment = Enum.TextXAlignment.Center
		local tabCaption = label(button, string.upper(SECTION_TITLES[button.Name] or button.Name), 7, COLORS.Muted, Enum.Font.GothamBold)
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


local function openArchive(characterKey)
	refreshData()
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

local launcherGui = create("ScreenGui", {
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
		if gui.Enabled then
			TweenService:Create(archiveBlur, TweenInfo.new(0.16), {Size = 0}):Play()
			task.delay(0.16, function() if gui.Parent then gui.Enabled = false end end)
		else
			openArchive(selectedKey)
		end
	elseif input.KeyCode == Enum.KeyCode.Escape and gui.Enabled then
		TweenService:Create(archiveBlur, TweenInfo.new(0.16), {Size = 0}):Play()
		task.delay(0.16, function() if gui.Parent then gui.Enabled = false end end)
	end
end)

refreshGrid()
