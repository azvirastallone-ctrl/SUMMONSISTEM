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

local launcherGui
local closeArchive

local close = create("TextButton", {
	Name = "Close", Size = UDim2.fromOffset(42, 42),
	Position = UDim2.new(1, -62, 0, 12),
	BackgroundColor3 = Color3.fromRGB(18, 27, 39),
	BackgroundTransparency = 0.22, Text = "×",
	TextColor3 = COLORS.Text, TextSize = 29, Font = Enum.Font.Gotham,
}, top)
corner(close, 21)
close.MouseButton1Click:Connect(closeArchive)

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
local leftSummaryContent = statContent
create("UIPadding", {
	PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10),
	PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
}, leftSummaryContent)
create("UIListLayout", {
	Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder,
}, leftSummaryContent)

-- Center stage is intentionally clear: the reference uses a live 3D Resonator.
-- Until character rigs exist, only the shared environment background is shown.
local stage = create("Frame", {
	Name = "CharacterStage", Position = UDim2.new(0.285, 0, 0, 0),
	Size = UDim2.new(0.43, 0, 1, 0),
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
local content = statContent
local contextContent = sectionContent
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

local function renderViewport(_key)
	-- No character portraits, banner art or placeholder model in the stage.
	-- The central scene stays clean until a real 3D rig is provided.
	if currentTrack then
		pcall(function() currentTrack:Stop() currentTrack:Destroy() end)
		currentTrack = nil
	end
	currentModel = nil
end

local overviewPage = "Summary"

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
	local item = label(contextContent, string.upper(text), 13, COLORS.Text, Enum.Font.GothamBold)
	item.Size = UDim2.new(1, -6, 0, 25)
	return item
end

local function contextRow(name, value, noteText)
	local row = create("Frame", {
		Size = UDim2.new(1, -6, 0, noteText and 56 or 42),
		BackgroundColor3 = Color3.fromRGB(170, 190, 207),
		BackgroundTransparency = 0.91,
		BorderSizePixel = 0,
	}, contextContent)
	corner(row, 5)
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
	local stats = Config.CharacterStats[key] or {}
	sectionLabel("COMBAT ATTRIBUTES / DETAILS", COLORS.Text)
	sectionLabel("BASE ATTRIBUTES", COLORS.Gold)
	local keys = {"HP", "ATK", "DEF", "CritRate", "CritDamage", "EnergyRegen"}
	local names = {CritRate = "CRIT. RATE", CritDamage = "CRIT. DMG", EnergyRegen = "ENERGY REGEN"}
	for _, statKey in ipairs(keys) do
		local base, bonus, total = getStatParts(stats, statKey)
		infoRow(names[statKey] or statKey, base)
		infoRow("BONUS / " .. (names[statKey] or statKey), bonus)
		infoRow("TOTAL / " .. (names[statKey] or statKey), total)
	end
	sectionLabel("ADDITIONAL ATTRIBUTES", COLORS.Gold)
	local other = stats.Other or stats
	local extra = {
		{"ELEMENTAL DAMAGE", other.ElementalDamage or other.ElementDamage},
		{"COOLDOWN TIME", other.CooldownTime or other.Cooldown},
		{"DODGE CHANCE", other.DodgeChance},
		{"COUNTERATTACK CHANCE", other.CounterattackChance or other.CounterAttackChance},
	}
	local count = 0
	for _, item in ipairs(extra) do if item[2] ~= nil then infoRow(item[1], item[2]) count += 1 end end
	if count == 0 then note("No additional attributes are configured for this Resonator.") end
	actionButton("BACK TO OVERVIEW", function() overviewPage = "Summary" renderSection(key) end, true)
end

local function renderUpgrade(key, owned)
	sectionLabel("RESONATOR DEVELOPMENT", COLORS.Text)
	if not owned then
		note("This Resonator must be owned before it can be improved.")
		actionButton("BACK TO OVERVIEW", function() overviewPage = "Summary" renderSection(key) end, true)
		return
	end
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
	if not hasGrowth then note("Per-level stat growth is not configured. Add GrowthPerLevel values to CharacterSystemConfig; no stat increases are guessed.") end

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
		contextButton(nextAscension == 6 and "UNLOCK LIMIT BREAK" or "ASCEND RESONATOR", function()
			local ok, err = requestAction("AscendCharacter", {Character = key})
			if ok then refreshGrid() renderSection(key) else note("Ascension failed: " .. tostring(err)) end
		end, level >= requiredLevel)
	else
		sectionLabel("MAXIMUM ASCENSION REACHED", COLORS.Green)
	end
	actionButton("BACK TO OVERVIEW", function() overviewPage = "Summary" renderSection(key) end, true)
end

local function renderOverview(key, info, owned)
	local stats = Config.CharacterStats[key] or {}
	local level = owned and (tonumber(owned.Level) or 1) or 1
	local maxLevel = owned and (tonumber(owned.MaxLevel) or 15) or 15
	levelText.Text = "Lv. " .. level .. " / " .. maxLevel
	levelBar.Size = UDim2.new(math.clamp(level / math.max(1, maxLevel), 0, 1), 0, 1, 0)
	if overviewPage == "MoreStats" then renderMoreStats(key) return end
	if overviewPage == "Upgrade" then renderUpgrade(key, owned) return end
	sectionLabel("COMBAT ATTRIBUTES", COLORS.Text)
	local keys = {"HP", "ATK", "DEF", "CritRate", "CritDamage", "EnergyRegen"}
	local names = {CritRate = "CRIT. RATE", CritDamage = "CRIT. DMG", EnergyRegen = "ENERGY REGEN"}
	for _, statKey in ipairs(keys) do
		local _, _, total = getStatParts(stats, statKey)
		infoRow(names[statKey] or statKey, total)
	end
	actionButton("＋  MORE COMBAT STATS", function() overviewPage = "MoreStats" renderSection(key) end, true)
	actionButton("✧  IMPROVE RESONATOR", function() overviewPage = "Upgrade" renderSection(key) end, owned ~= nil)
	if not owned then note("PREVIEW MODE / CHARACTER NOT OWNED") end
	if type(Config.CharacterStats[key]) ~= "table" then note("Base attributes are not registered for this Resonator yet. Add them to CharacterSystemConfig.") end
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
	-- Straight vertical portrait rail; keep every portrait aligned.
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.Position = UDim2.new(0.5, 0, 0, 10 + (rosterIndex - 1) * 66)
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
		button.AnchorPoint = Vector2.new(0, 0)
		button.Size = UDim2.fromOffset(48, 48)
		button.Position = UDim2.fromOffset(2, startY + (index - 1) * step)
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


closeArchive = function()
	TweenService:Create(archiveBlur, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = 0}):Play()
	gui.Enabled = false
	if launcherGui then launcherGui.Enabled = true end
end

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
