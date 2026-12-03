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
	Background = Color3.fromRGB(7, 10, 16),
	Panel = Color3.fromRGB(15, 20, 30),
	Panel2 = Color3.fromRGB(22, 29, 42),
	Panel3 = Color3.fromRGB(29, 38, 54),
	Line = Color3.fromRGB(55, 67, 87),
	Text = Color3.fromRGB(239, 243, 250),
	Muted = Color3.fromRGB(143, 155, 174),
	Gold = Color3.fromRGB(224, 185, 105),
	Blue = Color3.fromRGB(105, 170, 225),
	Green = Color3.fromRGB(116, 202, 158),
	Red = Color3.fromRGB(218, 112, 112),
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
	BackgroundColor3 = Color3.fromRGB(12, 22, 35), BackgroundTransparency = 0.18,
}, root)
local glowGradient = create("UIGradient", {
	Rotation = 0,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(5, 9, 16)),
		ColorSequenceKeypoint.new(0.52, Color3.fromRGB(13, 25, 39)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 8, 14)),
	}),
}, backgroundGlow)

local top = create("Frame", {
	Name = "TopBar", Size = UDim2.new(1, 0, 0, 66),
	BackgroundTransparency = 1,
}, root)

local overviewMark = label(top, "◉", 26, COLORS.Text, Enum.Font.Gotham)
overviewMark.Position = UDim2.fromOffset(38, 12)
overviewMark.Size = UDim2.fromOffset(36, 38)
local title = label(top, "CHARACTER OVERVIEW", 18, COLORS.Text, Enum.Font.GothamBold)
title.Position = UDim2.fromOffset(82, 13)
title.Size = UDim2.fromOffset(220, 38)

local close = create("TextButton", {
	Name = "Close", Size = UDim2.fromOffset(42, 42),
	Position = UDim2.new(1, -62, 0, 12),
	BackgroundColor3 = Color3.fromRGB(18, 27, 39),
	BackgroundTransparency = 0.22, Text = "×",
	TextColor3 = COLORS.Text, TextSize = 29, Font = Enum.Font.Gotham,
}, top)
corner(close, 21)
close.MouseButton1Click:Connect(function() gui.Enabled = false end)

local body = create("Frame", {
	Name = "Body", Position = UDim2.fromOffset(28, 70),
	Size = UDim2.new(1, -56, 1, -92), BackgroundTransparency = 1,
}, root)

-- Left: level, progress and combat attributes.
local left = create("Frame", {
	Name = "StatsPanel", Position = UDim2.new(0.145, 0, 0.075, 0),
	Size = UDim2.new(0.215, 0, 0.84, 0),
	BackgroundColor3 = Color3.fromRGB(8, 15, 24), BackgroundTransparency = 0.28,
}, body)
corner(left, 10)
stroke(left, Color3.fromRGB(166, 183, 199), 0.72)

local statHeader = label(left, "CHARACTER ATTRIBUTES", 10, COLORS.Muted, Enum.Font.GothamBold)
statHeader.Position = UDim2.fromOffset(10, 0)
statHeader.Size = UDim2.new(1, -20, 0, 18)

local levelText = label(left, "Lv. 1 / 90", 25, COLORS.Text, Enum.Font.GothamBold)
levelText.Position = UDim2.fromOffset(10, 22)
levelText.Size = UDim2.new(1, -20, 0, 34)

local levelBarBack = create("Frame", {
	Name = "LevelBarBack", Position = UDim2.fromOffset(10, 61),
	Size = UDim2.new(1, -20, 0, 5), BackgroundColor3 = Color3.fromRGB(50, 61, 72),
}, left)
corner(levelBarBack, 3)
local levelBar = create("Frame", {
	Name = "LevelBar", Size = UDim2.new(0, 0, 1, 0),
	BackgroundColor3 = COLORS.Gold,
}, levelBarBack)
corner(levelBar, 3)

local rarityText = label(left, "★★★★★", 20, COLORS.Gold, Enum.Font.GothamBold)
rarityText.Position = UDim2.fromOffset(10, 76)
rarityText.Size = UDim2.new(1, -20, 0, 26)

local statusLine = create("Frame", {
	Position = UDim2.fromOffset(10, 110), Size = UDim2.new(1, -20, 0, 1),
	BackgroundColor3 = COLORS.Line, BackgroundTransparency = 0.2,
}, left)

local statContent = create("ScrollingFrame", {
	Name = "SectionContent", Position = UDim2.fromOffset(0, 120),
	Size = UDim2.new(1, 0, 1, -120), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 2,
	ScrollBarImageColor3 = COLORS.Gold, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, left)
local content = statContent
create("UIPadding", {
	PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10),
	PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
}, content)
create("UIListLayout", {
	Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder,
}, content)

-- Center: large character artwork / optional 3D viewport.
local stage = create("Frame", {
	Name = "CharacterStage", Position = UDim2.new(0.375, 0, 0, -4),
	Size = UDim2.new(0.475, 0, 1, 8),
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
	Name = "DetailPanel", Position = UDim2.new(0.395, 0, 0.025, 0),
	Size = UDim2.new(0.43, 0, 0.16, 0), BackgroundTransparency = 1,
}, body)

local detailName = label(right, "SELECT A CHARACTER", 25, COLORS.Text, Enum.Font.GothamBold)
detailName.Position = UDim2.fromOffset(0, 0)
detailName.Size = UDim2.new(1, -4, 0, 38)
detailName.TextWrapped = true
detailName.TextTruncate = Enum.TextTruncate.AtEnd

local detailMeta = label(right, "—", 12, COLORS.Gold, Enum.Font.GothamMedium)
detailMeta.Position = UDim2.fromOffset(0, 40)
detailMeta.Size = UDim2.new(1, -4, 0, 22)

local ownership = label(right, "CHARACTER PREVIEW", 9, COLORS.Muted, Enum.Font.GothamMedium)
ownership.Position = UDim2.fromOffset(0, 63)
ownership.Size = UDim2.new(1, -4, 0, 18)

local tabs = create("Frame", {
	Name = "SectionTabs", Position = UDim2.new(0.012, 0, 0.12, 0),
	Size = UDim2.new(0, 48, 0.72, 0), BackgroundTransparency = 1,
}, body)
create("UIListLayout", {
	Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, tabs)

-- Right-side vertical Resonator carousel.
local grid = create("ScrollingFrame", {
	Name = "CharacterRoster", Visible = true, Position = UDim2.new(0.865, 0, 0.025, 0),
	Size = UDim2.new(0.12, 0, 0.94, 0),
	BackgroundColor3 = Color3.fromRGB(8, 14, 21),
	BackgroundTransparency = 0.42, BorderSizePixel = 0,
	ScrollBarThickness = 2, ScrollBarImageColor3 = Color3.fromRGB(190, 204, 215),
	ScrollingEnabled = true, AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(), ClipsDescendants = true,
}, body)
corner(grid, 9)
stroke(grid, Color3.fromRGB(166, 183, 199), 0.78)
local rosterLayout = create("UIListLayout", {
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, grid)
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

local function getImage(key)
	local art = Assets.GetCharacterArt(key, "Profile")
	if art == "" then art = Assets.GetCharacterArt(key, "Portrait") end
	if art == "" then art = Assets.GetCharacterArt(key, "Banner") end
	return art
end

local function clearContent()
	for _, child in ipairs(content:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then child:Destroy() end
	end
end

local function sectionLabel(text, color)
	local item = label(content, text, 13, color or COLORS.Text, Enum.Font.GothamBold)
	item.Size = UDim2.new(1, -8, 0, 24)
	return item
end

local function infoRow(titleText, valueText)
	local row = create("Frame", {
		Size = UDim2.new(1, -8, 0, 36),
		BackgroundColor3 = Color3.fromRGB(177, 196, 211),
		BackgroundTransparency = 0.91,
		BorderSizePixel = 0,
	}, content)
	corner(row, 5)
	stroke(row, Color3.fromRGB(190, 207, 220), 0.91)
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
		Size = UDim2.new(1, -8, 0, 36),
		BackgroundColor3 = enabled == false and COLORS.Panel3 or COLORS.Gold,
		Text = text,
		TextColor3 = enabled == false and COLORS.Muted or COLORS.Background,
		TextSize = 12,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = enabled ~= false,
		Active = enabled ~= false,
	}, content)
	corner(button, 8)
	if enabled ~= false then button.MouseButton1Click:Connect(callback) end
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

	local animationId = Config.CharacterPresentation.IdleAnimations[activeSection]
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
	local heading = sectionLabel("RESONATOR  /  COMBAT PROFILE", COLORS.Gold)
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
	local typeCaption = label(typeCard, "COMBAT TYPE", 9, COLORS.Muted, Enum.Font.GothamBold)
	typeCaption.Position = UDim2.fromOffset(11, 4)
	typeCaption.Size = UDim2.new(1, -22, 0, 14)
	local typeValue = label(typeCard, tostring(combatType), 14, COLORS.Text, Enum.Font.GothamBold)
	typeValue.Position = UDim2.fromOffset(11, 17)
	typeValue.Size = UDim2.new(1, -22, 0, 21)

	sectionLabel("BASE ATTRIBUTES", COLORS.Text)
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
	stroke(moreButton, Color3.fromRGB(224, 185, 105), 0.72)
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
	sectionLabel("RESONATOR SKILLS", COLORS.Gold)
	if not owned then note("Character skills become available after obtaining this character.") return end
	local names = {
		BasicAttack = "Basic Attack",
		ResonanceSkill = "Resonance Skill",
		ResonanceLiberation = "Resonance Liberation",
		ForteCircuit = "Forte Circuit",
		IntroSkill = "Intro Skill",
		OutroSkill = "Outro Skill",
	}
	for _, skillKey in ipairs(Config.Progression.SkillKeys) do
		infoRow(names[skillKey] or skillKey, "LEVEL " .. tostring((owned.Skills or {})[skillKey] or 1))
	end
	note("Skill progression data is saved. Upgrade costs and materials will be connected after the character material economy is defined.")
end

local function renderResonance(key, owned)
	sectionLabel("RESONANCE CHAIN", COLORS.Gold)
	if not owned then note("Resonance nodes unlock as you obtain additional copies of this character.") return end
	local unlocked = math.clamp(tonumber(owned.ResonanceNodes) or 0, 0, 6)
	infoRow("DUPLICATE COPIES", tostring(unlocked) .. " / 6")
	for index = 1, 6 do
		local isUnlocked = index <= unlocked
		local row = create("Frame", {
			Size = UDim2.new(1, -8, 0, 40),
			BackgroundColor3 = isUnlocked and Color3.fromRGB(39, 55, 55) or COLORS.Panel3,
		}, content)
		corner(row, 8)
		local node = label(row, "R" .. tostring(index), 12, isUnlocked and COLORS.Green or COLORS.Muted, Enum.Font.GothamBold)
		node.Position = UDim2.fromOffset(12, 0)
		node.Size = UDim2.fromOffset(44, 40)
		local state = label(row, isUnlocked and "UNLOCKED" or "LOCKED", 11, isUnlocked and COLORS.Green or COLORS.Muted, Enum.Font.GothamBold)
		state.Position = UDim2.new(1, -110, 0, 0)
		state.Size = UDim2.fromOffset(96, 40)
		state.TextXAlignment = Enum.TextXAlignment.Right
	end
	note("Each additional copy unlocks one node. Node effects will be registered in the character database before they are displayed.")
end

local function renderEchoes(key, owned)
	sectionLabel("ECHO EQUIPMENT", COLORS.Gold)
	if not owned then note("Obtain this character to prepare their Echo loadout.") return end
	local equipped = (archiveData.Echoes or {})[key] or {}
	for _, slot in ipairs(Config.EchoSlots) do
		infoRow(slot, equipped[slot] or "EMPTY")
	end
	note("The five equipment slots are ready. Echo inventory, main stats and set bonuses are not active yet, so this screen will not invent or equip unavailable items.")
end

local function renderSkins(key, owned)
	sectionLabel("SKIN COLLECTION", COLORS.Gold)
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
	elseif activeSection == "Forte" then
		renderForte(key, owned)
	elseif activeSection == "ResonanceChain" then
		renderResonance(key, owned)
	elseif activeSection == "Echoes" then
		renderEchoes(key, owned)
	elseif activeSection == "Skins" then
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
	detailMeta.Text = string.format("%s★   •   %s   •   %s",
		tostring(info.Rarity or "?"),
		tostring(info.Element or "Unknown"),
		tostring(info.Class ~= "" and info.Class or "Unassigned"))
	detailArt.Image = getImage(key)
	local owned = ownedInfo(key)
	ownership.Text = owned and ("OWNED  •  " .. tostring(owned.Copies or 1) .. " COPIES") or "NOT OWNED  •  PREVIEW"

	-- Hollow stars represent ascension stages, not character rarity.
	local ascension = owned and math.clamp(math.floor(tonumber(owned.Ascension) or 0), 0, 6) or 0
	rarityText.Text = string.rep("★", ascension) .. string.rep("☆", 6 - ascension)
	rarityText.TextColor3 = COLORS.Gold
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
		Size = UDim2.fromOffset(70, 70),
		BackgroundColor3 = Color3.fromRGB(17, 23, 31),
		BackgroundTransparency = 0.04,
		Image = getImage(key),
		ImageColor3 = owned and Color3.new(1, 1, 1) or Color3.fromRGB(130, 134, 142),
		ScaleType = Enum.ScaleType.Crop,
		AutoButtonColor = true,
		ClipsDescendants = true,
		LayoutOrder = table.find(characterKeys, key) or 1,
	}, grid)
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
}
local SECTION_TITLES = {
	Overview = "Overview",
	Weapon = "Weapon",
	Forte = "Forte",
	ResonanceChain = "Resonance Chain",
	Echoes = "Echo",
}
local function makeTab(sectionKey, displayText)
	local selected = activeSection == sectionKey
	local button = create("TextButton", {
		Name = sectionKey, Size = UDim2.fromOffset(42, 42),
		BackgroundColor3 = selected and Color3.fromRGB(45, 57, 70) or Color3.fromRGB(8, 14, 22),
		BackgroundTransparency = selected and 0.05 or 0.48,
		Text = SECTION_ICONS[sectionKey] or "•",
		TextColor3 = selected and COLORS.Gold or COLORS.Muted,
		TextSize = 22, Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Center, AutoButtonColor = true,
	}, tabs)
	button:SetAttribute("SectionTitle", SECTION_TITLES[sectionKey] or displayText)
	corner(button, 21)
	if selected then stroke(button, COLORS.Gold, 0.25) end
	button.MouseButton1Click:Connect(function()
		activeSection = sectionKey
		for _, tabButton in ipairs(tabs:GetChildren()) do
			if tabButton:IsA("TextButton") then
				local isSelected = tabButton.Name == sectionKey
				tabButton.BackgroundColor3 = isSelected and Color3.fromRGB(45, 57, 70) or Color3.fromRGB(8, 14, 22)
				tabButton.BackgroundTransparency = isSelected and 0.05 or 0.48
				tabButton.TextColor3 = isSelected and COLORS.Gold or COLORS.Muted
				tabButton.Text = SECTION_ICONS[tabButton.Name] or "•"
				local existingStroke = tabButton:FindFirstChildOfClass("UIStroke")
				if existingStroke then existingStroke:Destroy() end
				if isSelected then stroke(tabButton, COLORS.Gold, 0.25) end
			end
		end
		if selectedKey then renderSection(selectedKey) end
	end)
end

makeTab("Overview", "OVERVIEW")
makeTab("Weapon", "WEAPON")
makeTab("Forte", "FORTE")
makeTab("ResonanceChain", "RESONANCE CHAIN")
makeTab("Echoes", "ECHO")

-- Compact vertical navigation, inspired by WuWa's clean menu hierarchy.
local function arrangeSectionArc()
	for _, button in ipairs(tabs:GetChildren()) do
		if button:IsA("TextButton") then
			button.AnchorPoint = Vector2.new(0, 0)
			button.Size = UDim2.fromOffset(42, 42)
			button.Position = UDim2.new()
			button.TextXAlignment = Enum.TextXAlignment.Center
		end
	end
end
arrangeSectionArc()

search:GetPropertyChangedSignal("Text"):Connect(refreshGrid)


local function openArchive(characterKey)
	refreshData()
	refreshGrid()
	gui.Enabled = true
	if characterKey and Assets.GetCharacterInfo(characterKey) then
		showCharacter(characterKey)
	elseif not selectedKey and characterKeys[1] then
		showCharacter(characterKeys[1])
	elseif selectedKey then
		showCharacter(selectedKey)
	end
end

Controller.OpenCharacters.Event:Connect(openArchive)

gui:GetPropertyChangedSignal("Enabled"):Connect(function()
	if gui.Enabled then
		refreshData()
		refreshGrid()
		if selectedKey then showCharacter(selectedKey) else refreshGrid() end
	end
end)

refreshGrid()
