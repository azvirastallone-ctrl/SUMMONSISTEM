--========================================================
-- STELLAR ODYSSEY - CHARACTERS CLIENT
-- StarterGui > CharactersGui > CharactersClient
-- ScreenGui must be named CharactersGui.
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local gui = script.Parent
gui.Name = "CharactersGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Enabled = false

local folder = ReplicatedStorage:WaitForChild("StellarOdyssey")
local Assets = require(folder:WaitForChild("AssetCatalog"))
local Controller = require(folder:WaitForChild("UIController"))

local COLORS = {
	Background = Color3.fromRGB(7, 10, 16),
	Panel = Color3.fromRGB(15, 20, 30),
	Panel2 = Color3.fromRGB(22, 29, 42),
	Line = Color3.fromRGB(55, 67, 87),
	Text = Color3.fromRGB(239, 243, 250),
	Muted = Color3.fromRGB(143, 155, 174),
	Gold = Color3.fromRGB(224, 185, 105),
	Blue = Color3.fromRGB(105, 170, 225),
}

local function create(className, properties, parent)
	local object = Instance.new(className)
	for key, value in pairs(properties or {}) do
		object[key] = value
	end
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

local root = create("Frame", {
	Name = "Root",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = COLORS.Background,
	BackgroundTransparency = 0.04,
}, gui)

local top = create("Frame", {
	Name = "TopBar",
	Size = UDim2.new(1, 0, 0, 76),
	BackgroundColor3 = COLORS.Panel,
	BorderSizePixel = 0,
}, root)
local title = label(top, "CHARACTER ARCHIVE", 23, COLORS.Text, Enum.Font.GothamBold)
title.Position = UDim2.fromOffset(34, 10)
title.Size = UDim2.new(0.5, 0, 0, 30)
local subtitle = label(top, "STELLAR ODYSSEY  /  DATABASE", 10, COLORS.Muted, Enum.Font.GothamMedium)
subtitle.Position = UDim2.fromOffset(36, 42)
subtitle.Size = UDim2.new(0.5, 0, 0, 18)

local close = create("TextButton", {
	Name = "Close",
	Size = UDim2.fromOffset(42, 42),
	Position = UDim2.new(1, -58, 0, 17),
	BackgroundColor3 = COLORS.Panel2,
	Text = "×",
	TextColor3 = COLORS.Text,
	TextSize = 28,
	Font = Enum.Font.Gotham,
	AutoButtonColor = true,
}, top)
corner(close, 10)
stroke(close, COLORS.Line)
close.MouseButton1Click:Connect(function()
	gui.Enabled = false
end)

local body = create("Frame", {
	Name = "Body",
	Position = UDim2.fromOffset(28, 96),
	Size = UDim2.new(1, -56, 1, -124),
	BackgroundTransparency = 1,
}, root)

local left = create("Frame", {
	Name = "CatalogPanel",
	Size = UDim2.new(0.58, -10, 1, 0),
	BackgroundColor3 = COLORS.Panel,
}, body)
corner(left, 14)
stroke(left)

local right = create("Frame", {
	Name = "DetailPanel",
	Position = UDim2.new(0.58, 10, 0, 0),
	Size = UDim2.new(0.42, -10, 1, 0),
	BackgroundColor3 = COLORS.Panel,
}, body)
corner(right, 14)
stroke(right)

local search = create("TextBox", {
	Name = "Search",
	Position = UDim2.fromOffset(18, 18),
	Size = UDim2.new(1, -36, 0, 40),
	BackgroundColor3 = COLORS.Panel2,
	Text = "",
	PlaceholderText = "Search characters...",
	PlaceholderColor3 = COLORS.Muted,
	TextColor3 = COLORS.Text,
	TextSize = 14,
	Font = Enum.Font.Gotham,
	ClearTextOnFocus = false,
}, left)
corner(search, 9)
stroke(search)

local filters = create("Frame", {
	Name = "Filters",
	Position = UDim2.fromOffset(18, 68),
	Size = UDim2.new(1, -36, 0, 34),
	BackgroundTransparency = 1,
}, left)
local filterLayout = create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 8),
}, filters)

local grid = create("ScrollingFrame", {
	Name = "CharacterGrid",
	Position = UDim2.fromOffset(18, 112),
	Size = UDim2.new(1, -36, 1, -130),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = COLORS.Gold,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, left)
create("UIGridLayout", {
	CellSize = UDim2.new(0, 142, 0, 190),
	CellPadding = UDim2.fromOffset(12, 12),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, grid)

local detailArt = create("ImageLabel", {
	Name = "CharacterArt",
	Position = UDim2.new(0.08, 0, 0.04, 0),
	Size = UDim2.new(0.84, 0, 0.57, 0),
	BackgroundColor3 = COLORS.Panel2,
	BackgroundTransparency = 0.15,
	Image = "",
	ScaleType = Enum.ScaleType.Fit,
}, right)
corner(detailArt, 12)

local detailName = label(right, "SELECT A CHARACTER", 24, COLORS.Text, Enum.Font.GothamBold)
detailName.Position = UDim2.new(0, 22, 0.64, 0)
detailName.Size = UDim2.new(1, -44, 0, 34)

local detailMeta = label(right, "—", 13, COLORS.Gold, Enum.Font.GothamMedium)
detailMeta.Position = UDim2.new(0, 22, 0.64, 38)
detailMeta.Size = UDim2.new(1, -44, 0, 24)

local detailDescription = label(right, "Choose a character from the archive to view their information.", 13, COLORS.Muted)
detailDescription.Position = UDim2.new(0, 22, 0.64, 72)
detailDescription.Size = UDim2.new(1, -44, 0, 72)
detailDescription.TextWrapped = true
detailDescription.TextYAlignment = Enum.TextYAlignment.Top

local ownership = label(right, "", 12, COLORS.Muted, Enum.Font.GothamMedium)
ownership.Position = UDim2.new(0, 22, 1, -44)
ownership.Size = UDim2.new(1, -44, 0, 24)

local characterKeys = {}
for key, info in pairs(Assets.CharacterInfo or {}) do
	if type(info) == "table" and info.Type ~= "Weapon" then
		table.insert(characterKeys, key)
	end
end
table.sort(characterKeys, function(a, b)
	local ra = (Assets.CharacterInfo[a] and Assets.CharacterInfo[a].Rarity) or 0
	local rb = (Assets.CharacterInfo[b] and Assets.CharacterInfo[b].Rarity) or 0
	if ra == rb then
		return tostring(Assets.CharacterInfo[a].Name) < tostring(Assets.CharacterInfo[b].Name)
	end
	return ra > rb
end)

local activeFilter = "ALL"
local selectedKey = nil
local inventory = {}

local function getImage(key)
	local art = Assets.GetCharacterArt(key, "Portrait")
	if art == "" then art = Assets.GetCharacterArt(key, "Banner") end
	return art
end

local function showCharacter(key)
	local info = Assets.GetCharacterInfo(key)
	if not info then return end
	selectedKey = key
	detailName.Text = string.upper(info.Name or key)
	detailMeta.Text = string.format("%s★   •   %s   •   %s",
		tostring(info.Rarity or "?"),
		tostring(info.Element or "Unknown"),
		tostring(info.Class ~= "" and info.Class or "Unassigned"))
	detailDescription.Text = info.Description ~= "" and info.Description or "No additional character data has been registered yet."
	detailArt.Image = getImage(key)
	local copies = tonumber(inventory[key]) or 0
	ownership.Text = copies > 0 and ("OWNED  •  " .. tostring(copies) .. " COPY/COPIES") or "NOT OWNED"
end

local function clearGrid()
	for _, child in ipairs(grid:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIGridLayout") then
			child:Destroy()
		end
	end
end

local function makeCard(key)
	local info = Assets.GetCharacterInfo(key)
	if not info then return end
	local card = create("TextButton", {
		Name = key,
		BackgroundColor3 = COLORS.Panel2,
		Text = "",
		AutoButtonColor = true,
	}, grid)
	corner(card, 10)
	stroke(card, (info.Rarity or 0) >= 5 and COLORS.Gold or COLORS.Line, 0.15)

	local art = create("ImageLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(7, 7),
		Size = UDim2.new(1, -14, 1, -48),
		Image = getImage(key),
		ScaleType = Enum.ScaleType.Fit,
	}, card)
	local name = label(card, info.Name or key, 12, COLORS.Text, Enum.Font.GothamBold)
	name.Position = UDim2.new(0, 8, 1, -36)
	name.Size = UDim2.new(1, -16, 0, 18)
	name.TextTruncate = Enum.TextTruncate.AtEnd
	local meta = label(card, tostring(info.Rarity or "?") .. "★  •  " .. tostring(info.Element or "Unknown"), 10, COLORS.Gold)
	meta.Position = UDim2.new(0, 8, 1, -19)
	meta.Size = UDim2.new(1, -16, 0, 14)
	card.MouseButton1Click:Connect(function()
		showCharacter(key)
	end)
end

local function refreshGrid()
	clearGrid()
	local query = string.lower(search.Text or "")
	for _, key in ipairs(characterKeys) do
		local info = Assets.GetCharacterInfo(key)
		local name = string.lower((info and info.Name) or key)
		local rarity = tonumber(info and info.Rarity) or 0
		local matchesFilter = activeFilter == "ALL"
			or (activeFilter == "5★" and rarity == 5)
			or (activeFilter == "4★" and rarity == 4)
		if matchesFilter and string.find(name, query, 1, true) then
			makeCard(key)
		end
	end
end

local function makeFilter(text)
	local button = create("TextButton", {
		Size = UDim2.fromOffset(66, 30),
		BackgroundColor3 = text == activeFilter and COLORS.Gold or COLORS.Panel2,
		Text = text,
		TextColor3 = text == activeFilter and COLORS.Background or COLORS.Text,
		TextSize = 11,
		Font = Enum.Font.GothamBold,
	}, filters)
	corner(button, 8)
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

makeFilter("ALL")
makeFilter("5★")
makeFilter("4★")
search:GetPropertyChangedSignal("Text"):Connect(refreshGrid)

local function loadInventory()
	local getData = folder:FindFirstChild("GetSummonData")
	if getData and getData:IsA("RemoteFunction") then
		local ok, data = pcall(function()
			return getData:InvokeServer()
		end)
		if ok and type(data) == "table" then
			inventory = data.Characters or {}
		end
	end
end

local function openArchive(characterKey)
	loadInventory()
	refreshGrid()
	gui.Enabled = true
	if characterKey and Assets.GetCharacterInfo(characterKey) then
		showCharacter(characterKey)
	elseif not selectedKey and characterKeys[1] then
		showCharacter(characterKeys[1])
	end
end

Controller.OpenCharacters.Event:Connect(openArchive)

-- Also supports opening the archive directly for testing.
gui:GetPropertyChangedSignal("Enabled"):Connect(function()
	if gui.Enabled then
		loadInventory()
		refreshGrid()
	end
end)

refreshGrid()
