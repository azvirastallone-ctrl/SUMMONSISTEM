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

local root = create("Frame", {
	Name = "Root",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = COLORS.Background,
	BackgroundTransparency = 0.025,
}, gui)

local top = create("Frame", {
	Name = "TopBar",
	Size = UDim2.new(1, 0, 0, 72),
	BackgroundColor3 = COLORS.Panel,
	BorderSizePixel = 0,
}, root)

local title = label(top, "CHARACTER ARCHIVE", 23, COLORS.Text, Enum.Font.GothamBold)
title.Position = UDim2.fromOffset(30, 8)
title.Size = UDim2.new(0.6, 0, 0, 30)

local subtitle = label(top, "STELLAR ODYSSEY  /  DATABASE", 10, COLORS.Muted, Enum.Font.GothamMedium)
subtitle.Position = UDim2.fromOffset(32, 39)
subtitle.Size = UDim2.new(0.6, 0, 0, 18)

local close = create("TextButton", {
	Name = "Close",
	Size = UDim2.fromOffset(42, 42),
	Position = UDim2.new(1, -58, 0, 15),
	BackgroundColor3 = COLORS.Panel2,
	Text = "×",
	TextColor3 = COLORS.Text,
	TextSize = 28,
	Font = Enum.Font.Gotham,
}, top)
corner(close, 10)
stroke(close)
close.MouseButton1Click:Connect(function() gui.Enabled = false end)

local body = create("Frame", {
	Name = "Body",
	Position = UDim2.fromOffset(24, 88),
	Size = UDim2.new(1, -48, 1, -108),
	BackgroundTransparency = 1,
}, root)

local left = create("Frame", {
	Name = "CatalogPanel",
	Size = UDim2.new(0.34, -8, 1, 0),
	BackgroundColor3 = COLORS.Panel,
}, body)
corner(left, 14)
stroke(left)

local right = create("Frame", {
	Name = "DetailPanel",
	Position = UDim2.new(0.34, 8, 0, 0),
	Size = UDim2.new(0.66, -8, 1, 0),
	BackgroundColor3 = COLORS.Panel,
}, body)
corner(right, 14)
stroke(right)

local catalogTitle = label(left, "CHARACTERS", 13, COLORS.Gold, Enum.Font.GothamBold)
catalogTitle.Position = UDim2.fromOffset(16, 12)
catalogTitle.Size = UDim2.new(1, -32, 0, 22)

local search = create("TextBox", {
	Name = "Search",
	Position = UDim2.fromOffset(14, 42),
	Size = UDim2.new(1, -28, 0, 38),
	BackgroundColor3 = COLORS.Panel2,
	Text = "",
	PlaceholderText = "Search characters...",
	PlaceholderColor3 = COLORS.Muted,
	TextColor3 = COLORS.Text,
	TextSize = 13,
	Font = Enum.Font.Gotham,
	ClearTextOnFocus = false,
}, left)
corner(search, 9)
stroke(search)

local filters = create("Frame", {
	Name = "Filters",
	Position = UDim2.fromOffset(14, 88),
	Size = UDim2.new(1, -28, 0, 32),
	BackgroundTransparency = 1,
}, left)
create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 6),
}, filters)

local grid = create("ScrollingFrame", {
	Name = "CharacterGrid",
	Position = UDim2.fromOffset(14, 128),
	Size = UDim2.new(1, -28, 1, -142),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = COLORS.Gold,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, left)
create("UIGridLayout", {
	CellSize = UDim2.new(0, 112, 0, 154),
	CellPadding = UDim2.fromOffset(9, 9),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, grid)

-- Right panel: artwork / optional viewport, character info, section tabs and content.
local stage = create("Frame", {
	Name = "CharacterStage",
	Position = UDim2.fromOffset(16, 14),
	Size = UDim2.new(1, -32, 0.39, 0),
	BackgroundColor3 = COLORS.Panel2,
	BackgroundTransparency = 0.12,
	ClipsDescendants = true,
}, right)
corner(stage, 12)

local detailArt = create("ImageLabel", {
	Name = "CharacterArtFallback",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = "",
	ScaleType = Enum.ScaleType.Fit,
}, stage)

local viewport = create("ViewportFrame", {
	Name = "CharacterViewport3D",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Visible = false,
	Ambient = Color3.fromRGB(170, 170, 180),
	LightColor = Color3.fromRGB(255, 244, 220),
	LightDirection = Vector3.new(-1, -1, -1),
}, stage)

local viewportWorld = create("WorldModel", {Name = "World"}, viewport)
local viewportCamera = create("Camera", {Name = "Camera"}, viewport)
viewport.CurrentCamera = viewportCamera

local stageHint = label(stage, "3D CHARACTER PRESENTATION  •  MODEL PENDING", 10, COLORS.Muted, Enum.Font.GothamMedium)
stageHint.Position = UDim2.new(0, 12, 1, -25)
stageHint.Size = UDim2.new(1, -24, 0, 16)
stageHint.TextXAlignment = Enum.TextXAlignment.Center

local detailName = label(right, "SELECT A CHARACTER", 22, COLORS.Text, Enum.Font.GothamBold)
detailName.Position = UDim2.new(0, 18, 0.405, 0)
detailName.Size = UDim2.new(1, -36, 0, 28)

local detailMeta = label(right, "—", 12, COLORS.Gold, Enum.Font.GothamMedium)
detailMeta.Position = UDim2.new(0, 18, 0.405, 30)
detailMeta.Size = UDim2.new(1, -36, 0, 20)

local ownership = label(right, "Select a character from the archive.", 11, COLORS.Muted, Enum.Font.GothamMedium)
ownership.Position = UDim2.new(0, 18, 0.405, 51)
ownership.Size = UDim2.new(1, -36, 0, 18)

local tabs = create("Frame", {
	Name = "SectionTabs",
	Position = UDim2.new(0, 14, 0.405, 76),
	Size = UDim2.new(1, -28, 0, 38),
	BackgroundTransparency = 1,
}, right)
create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 5),
}, tabs)

local content = create("ScrollingFrame", {
	Name = "SectionContent",
	Position = UDim2.new(0, 14, 0.405, 120),
	Size = UDim2.new(1, -28, 0.595, -134),
	BackgroundColor3 = COLORS.Panel2,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = COLORS.Gold,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, right)
corner(content, 10)
create("UIPadding", {
	PaddingTop = UDim.new(0, 12),
	PaddingBottom = UDim.new(0, 12),
	PaddingLeft = UDim.new(0, 12),
	PaddingRight = UDim.new(0, 12),
}, content)
create("UIListLayout", {
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, content)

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

local function getImage(key)
	local art = Assets.GetCharacterArt(key, "Profile")
	if art == "" then art = Assets.GetCharacterArt(key, "Portrait") end
	if art == "" then art = Assets.GetCharacterArt(key, "Banner") end
	return art
end

local function clearContent()
	for _, child in ipairs(content:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end
end

local function sectionLabel(text, color)
	local item = label(content, text, 13, color or COLORS.Text, Enum.Font.GothamBold)
	item.Size = UDim2.new(1, -8, 0, 24)
	return item
end

local function infoRow(titleText, valueText)
	local row = create("Frame", {
		Size = UDim2.new(1, -8, 0, 34),
		BackgroundColor3 = COLORS.Panel3,
	}, content)
	corner(row, 7)
	local leftText = label(row, titleText, 11, COLORS.Muted, Enum.Font.GothamMedium)
	leftText.Position = UDim2.fromOffset(10, 0)
	leftText.Size = UDim2.new(0.52, -10, 1, 0)
	local rightText = label(row, tostring(valueText), 12, COLORS.Text, Enum.Font.GothamBold)
	rightText.Position = UDim2.new(0.52, 0, 0, 0)
	rightText.Size = UDim2.new(0.48, -10, 1, 0)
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
	stageHint.Visible = true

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
	sectionLabel("CHARACTER OVERVIEW", COLORS.Gold)
	if not owned then
		note("This character is not in your collection yet. Obtain them through the Summon system to unlock their progression.")
		return
	end
	infoRow("LEVEL", tostring(owned.Level or 1) .. " / 90")
	infoRow("EXPERIENCE", formatNumber(owned.Experience or 0))
	infoRow("ASCENSION", tostring(owned.Ascension or 0))
	infoRow("DUPLICATE COPIES", tostring(math.max(0, (owned.Copies or 1) - 1)) .. " / 6")
	infoRow("EQUIPPED WEAPON", owned.EquippedWeapon or "None")
	local stats = Config.CharacterStats[key]
	sectionLabel("COMBAT ATTRIBUTES")
	if type(stats) == "table" then
		for stat, value in pairs(stats) do infoRow(string.upper(stat), tostring(value)) end
	else
		note("Base combat attributes have not been registered for this character yet. Values will appear here when the character balance data is finalized.")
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
	sectionLabel("FORTE CIRCUIT", COLORS.Gold)
	if not owned then note("Character skills become available after obtaining this character.") return end
	local names = {
		BasicAttack = "Basic Attack",
		ResonanceSkill = "Resonance Skill",
		ResonanceLiberation = "Resonance Liberation",
		IntroSkill = "Intro Skill",
		Passive = "Passive Skill",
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
	detailName.Text = string.upper(info.Name or key)
	detailMeta.Text = string.format("%s★   •   %s   •   %s",
		tostring(info.Rarity or "?"),
		tostring(info.Element or "Unknown"),
		tostring(info.Class ~= "" and info.Class or "Unassigned"))
	detailArt.Image = getImage(key)
	local owned = ownedInfo(key)
	ownership.Text = owned and ("OWNED  •  " .. tostring(owned.Copies or 1) .. " COPY/COPIES")
		or "NOT OWNED  •  PREVIEW"
	renderSection(key)
end

local function clearGrid()
	for _, child in ipairs(grid:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIGridLayout") then child:Destroy() end
	end
end

local function makeCard(key)
	local info = Assets.GetCharacterInfo(key)
	if not info then return end
	local owned = ownedInfo(key)
	local card = create("TextButton", {
		Name = key,
		BackgroundColor3 = selectedKey == key and COLORS.Panel3 or COLORS.Panel2,
		Text = "",
		AutoButtonColor = true,
	}, grid)
	corner(card, 9)
	stroke(card, (tonumber(info.Rarity) or 0) >= 5 and COLORS.Gold or COLORS.Line, 0.15)

	local art = create("ImageLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(5, 5),
		Size = UDim2.new(1, -10, 1, -42),
		Image = getImage(key),
		ScaleType = Enum.ScaleType.Fit,
	}, card)
	local name = label(card, info.Name or key, 11, COLORS.Text, Enum.Font.GothamBold)
	name.Position = UDim2.new(0, 7, 1, -34)
	name.Size = UDim2.new(1, -14, 0, 16)
	name.TextTruncate = Enum.TextTruncate.AtEnd
	local metaText = tostring(info.Rarity or "?") .. "★  •  " .. tostring(info.Element or "Unknown")
	local meta = label(card, metaText, 9, owned and COLORS.Green or COLORS.Gold)
	meta.Position = UDim2.new(0, 7, 1, -18)
	meta.Size = UDim2.new(1, -14, 0, 13)
	card.MouseButton1Click:Connect(function()
		showCharacter(key)
		for _, item in ipairs(grid:GetChildren()) do
			if item:IsA("TextButton") then
				item.BackgroundColor3 = item.Name == key and COLORS.Panel3 or COLORS.Panel2
			end
		end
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
		if matchesFilter and string.find(name, query, 1, true) then makeCard(key) end
	end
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

local function makeTab(sectionKey, displayText)
	local selected = activeSection == sectionKey
	local button = create("TextButton", {
		Name = sectionKey,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = selected and COLORS.Gold or COLORS.Panel2,
		Text = "  " .. displayText .. "  ",
		TextColor3 = selected and COLORS.Background or COLORS.Text,
		TextSize = 10,
		Font = Enum.Font.GothamBold,
	}, tabs)
	corner(button, 7)
	button.MouseButton1Click:Connect(function()
		activeSection = sectionKey
		for _, tab in ipairs(tabs:GetChildren()) do
			if tab:IsA("TextButton") then
				local isSelected = tab.Name == sectionKey
				tab.BackgroundColor3 = isSelected and COLORS.Gold or COLORS.Panel2
				tab.TextColor3 = isSelected and COLORS.Background or COLORS.Text
			end
		end
		if selectedKey then renderSection(selectedKey) end
	end)
end

makeFilter("ALL")
makeFilter("5★")
makeFilter("4★")

makeTab("Overview", "OVERVIEW")
makeTab("Weapon", "WEAPON")
makeTab("Forte", "FORTE")
makeTab("ResonanceChain", "RESONANCE")
makeTab("Echoes", "ECHOES")
makeTab("Skins", "SKINS")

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
		if selectedKey then showCharacter(selectedKey) end
	end
end)

refreshGrid()
