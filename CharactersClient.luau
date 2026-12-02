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
-- WUTHERING WAVES-INSPIRED CHARACTER SCREEN
-- Full-screen character presentation: stats / artwork / menu / roster.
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
local title = label(top, "Overview", 22, COLORS.Text, Enum.Font.GothamMedium)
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

-- Left: level, progress and combat stats.
local left = create("Frame", {
	Name = "StatsPanel", Position = UDim2.new(0, 12, 0, 74),
	Size = UDim2.new(0.19, 0, 0.78, 0),
	BackgroundColor3 = Color3.fromRGB(8, 15, 24), BackgroundTransparency = 0.32,
}, body)

local statHeader = label(left, "CHARACTER STATUS", 10, COLORS.Muted, Enum.Font.GothamBold)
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
	Name = "CharacterStage", Position = UDim2.new(0.205, 0, 0, -4),
	Size = UDim2.new(0.535, 0, 1, 8),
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

-- Right: character identity and vertical section navigation.
local right = create("Frame", {
	Name = "DetailPanel", Position = UDim2.new(0.735, 0, 0, 0),
	Size = UDim2.new(0.175, 0, 1, 0), BackgroundTransparency = 1,
}, body)

local detailName = label(right, "SELECT A CHARACTER", 25, COLORS.Text, Enum.Font.GothamBold)
detailName.Position = UDim2.fromOffset(0, 72)
detailName.Size = UDim2.new(1, -4, 0, 36)
detailName.TextTruncate = Enum.TextTruncate.AtEnd

local detailMeta = label(right, "—", 12, COLORS.Gold, Enum.Font.GothamMedium)
detailMeta.Position = UDim2.fromOffset(0, 111)
detailMeta.Size = UDim2.new(1, -4, 0, 22)

local ownership = label(right, "CHARACTER PREVIEW", 9, COLORS.Muted, Enum.Font.GothamMedium)
ownership.Position = UDim2.fromOffset(0, 137)
ownership.Size = UDim2.new(1, -4, 0, 18)

local tabs = create("Frame", {
	Name = "SectionTabs", Position = UDim2.fromOffset(-6, 165),
	Size = UDim2.new(1, 0, 0, 390), BackgroundTransparency = 1,
}, right)
-- Section buttons are positioned manually along a second semicircular arc.

-- Far right: circular character portraits.
local grid = create("ScrollingFrame", {
	Name = "CharacterRoster", Position = UDim2.new(0.855, 0, 0, 58),
	Size = UDim2.new(0.145, 0, 1, -116),
	BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 0, ScrollingEnabled = false,
	ClipsDescendants = true, CanvasSize = UDim2.new(0, 0, 1, 0),
}, body)
-- Portraits orbit on a full wheel. Only the left/front side is visible;
-- the top and bottom naturally disappear behind the clipped roster frame.

-- Kept as invisible search/filter state for compatibility with the archive logic.
local search = create("TextBox", {
	Name = "Search", Visible = false, Text = "", Parent = root,
})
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
	sectionLabel("COMBAT ATTRIBUTES", COLORS.Gold)
	local level = owned and (tonumber(owned.Level) or 1) or 1
	levelText.Text = "Lv. " .. tostring(level) .. " / 90"
	levelBar.Size = UDim2.new(math.clamp(level / 90, 0, 1), 0, 1, 0)
	-- Ascension stars are updated from owned.Ascension in showCharacter().
	if not owned then
		note("NOT OWNED")
	else
		infoRow("HP", tostring((Config.CharacterStats[key] or {}).HP or "—"))
		infoRow("ATK", tostring((Config.CharacterStats[key] or {}).ATK or "—"))
		infoRow("DEF", tostring((Config.CharacterStats[key] or {}).DEF or "—"))
		infoRow("ENERGY REGEN", tostring((Config.CharacterStats[key] or {}).EnergyRegen or "—"))
		infoRow("CRIT. RATE", tostring((Config.CharacterStats[key] or {}).CritRate or "—"))
		infoRow("CRIT. DMG", tostring((Config.CharacterStats[key] or {}).CritDamage or "—"))
		infoRow("ASCENSION", tostring(owned.Ascension or 0))
		infoRow("DUPLICATE COPIES", tostring(math.max(0, (owned.Copies or 1) - 1)) .. " / 6")
		infoRow("EQUIPPED WEAPON", owned.EquippedWeapon or "None")
	end
	if type(Config.CharacterStats[key]) ~= "table" then
		note("Combat values will appear when base stats are registered in CharacterSystemConfig.")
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

local centerCharacterOnWheel

local function showCharacter(key)
	local info = Assets.GetCharacterInfo(key)
	if not info then return end
	selectedKey = key
	if centerCharacterOnWheel then centerCharacterOnWheel(key) end
	detailName.Text = string.upper(info.Name or key)
	detailMeta.Text = string.format("%s★   •   %s   •   %s",
		tostring(info.Rarity or "?"),
		tostring(info.Element or "Unknown"),
		tostring(info.Class ~= "" and info.Class or "Unassigned"))
	detailArt.Image = getImage(key)
	local owned = ownedInfo(key)
	ownership.Text = owned and ("OWNED  •  " .. tostring(owned.Copies or 1) .. " COPIES") or "NOT OWNED  •  PREVIEW"

	-- Five hollow stars represent ascension, not character rarity.
	local ascension = owned and math.clamp(math.floor(tonumber(owned.Ascension) or 0), 0, 5) or 0
	rarityText.Text = string.rep("★", ascension) .. string.rep("☆", 5 - ascension)
	rarityText.TextColor3 = COLORS.Gold
	renderSection(key)
end

local function clearGrid()
	for _, child in ipairs(grid:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") then child:Destroy() end
	end
end

local function getRarityColor(rarity)
	rarity = tonumber(rarity) or 4
	if rarity >= 5 then
		return Color3.fromRGB(255, 194, 91) -- 5★ gold
	elseif rarity == 4 then
		return Color3.fromRGB(190, 132, 255) -- 4★ violet
	elseif rarity == 3 then
		return Color3.fromRGB(105, 190, 255) -- 3★ blue
	elseif rarity == 2 then
		return Color3.fromRGB(112, 220, 164) -- 2★ green
	end
	return Color3.fromRGB(210, 220, 235)
end

local function makeCard(key)
	local info = Assets.GetCharacterInfo(key)
	if not info then return end
	local owned = ownedInfo(key)
	local selected = selectedKey == key
	local rarityColor = getRarityColor(info.Rarity)
	local card = create("ImageButton", {
		Name = key,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = selected and UDim2.fromOffset(68, 68) or UDim2.fromOffset(56, 56),
		BackgroundColor3 = selected and rarityColor:Lerp(Color3.fromRGB(10, 16, 25), 0.68) or Color3.fromRGB(13, 20, 29),
		BackgroundTransparency = 0.04,
		Image = getImage(key),
		ImageColor3 = owned and Color3.new(1, 1, 1) or Color3.fromRGB(125, 130, 138),
		ScaleType = Enum.ScaleType.Crop,
		AutoButtonColor = true,
		ZIndex = 5,
	}, grid)
	corner(card, 100)

	if selected then
		-- Broad, translucent outer stroke creates the neon bloom.
		create("UIStroke", {
			Color = rarityColor,
			Transparency = 0.62,
			Thickness = 7,
		}, card)
		-- Crisp inner outline in the exact rarity color.
		create("UIStroke", {
			Color = rarityColor,
			Transparency = 0,
			Thickness = 2.6,
		}, card)
	else
		create("UIStroke", {
			Color = COLORS.Line,
			Transparency = 0.2,
			Thickness = 1,
		}, card)
	end

	card.MouseButton1Click:Connect(function()
		showCharacter(key)
		refreshGrid()
	end)
end

local rosterRotation = 0
local rosterCards = {}
local rosterDragging = false
local rosterLastY = 0

local function getRosterAngularStep(count)
	if count <= 1 then return 0 end
	-- Keep the portraits close. With a very large roster the spacing
	-- automatically tightens so every real character still has one slot
	-- around the circular track and no duplicates are created.
	return math.min(0.06, (2 * math.pi) / count)
end

local function arrangeRoster()
	local count = #rosterCards
	if count == 0 then return end

	local angularStep = getRosterAngularStep(count)
	for index, card in ipairs(rosterCards) do
		local offset = (index - (count + 1) * 0.5) * angularStep
		local angle = math.pi + offset + rosterRotation

		-- The wheel's axis is far beyond the right edge of this frame.
		-- Only its left/front arc enters the clipped viewport, like a
		-- giant circular carousel. Portraits themselves stay upright.
		local x = 2.40 + 2.00 * math.cos(angle)
		local y = 0.50 + 1.60 * math.sin(angle)

		card.Position = UDim2.fromScale(x, y)
		local frontness = (math.cos(angle) + 1) * 0.5
		card.ZIndex = 5 + math.floor(frontness * 10)
	end
end

centerCharacterOnWheel = function(key)
	local count = #rosterCards
	if count == 0 then return end
	local angularStep = getRosterAngularStep(count)
	for index, card in ipairs(rosterCards) do
		if card.Name == key then
			local offset = (index - (count + 1) * 0.5) * angularStep
			rosterRotation = (-offset) % (2 * math.pi)
			arrangeRoster()
			return
		end
	end
end

local function refreshGrid()
	clearGrid()
	rosterCards = {}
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
			local card = grid:FindFirstChild(key)
			if card then table.insert(rosterCards, card) end
		end
	end
	arrangeRoster()
end

-- Mouse wheel rotates the character wheel. Dragging up/down does the same.
grid.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		rosterRotation = (rosterRotation + input.Position.Z * 0.035) % (2 * math.pi)
		arrangeRoster()
	end
end)

grid.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		rosterDragging = true
		rosterLastY = input.Position.Y
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if rosterDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		local deltaY = input.Position.Y - rosterLastY
		rosterLastY = input.Position.Y
		rosterRotation = (rosterRotation + deltaY * 0.001) % (2 * math.pi)
		arrangeRoster()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		rosterDragging = false
	end
end)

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
		Name = sectionKey, Size = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = selected and Color3.fromRGB(27, 39, 50) or Color3.fromRGB(8, 14, 22),
		BackgroundTransparency = selected and 0.12 or 0.58,
		Text = displayText .. (selected and "   ◈" or ""),
		TextColor3 = selected and COLORS.Gold or COLORS.Text,
		TextSize = 13, Font = selected and Enum.Font.GothamBold or Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Right, AutoButtonColor = true,
	}, tabs)
	button.TextXAlignment = Enum.TextXAlignment.Right
	create("UIPadding", {PaddingRight = UDim.new(0, 12)}, button)
	button.MouseButton1Click:Connect(function()
		activeSection = sectionKey
		for _, tabButton in ipairs(tabs:GetChildren()) do
			if tabButton:IsA("TextButton") then
				local isSelected = tabButton.Name == sectionKey
				tabButton.BackgroundColor3 = isSelected and Color3.fromRGB(27, 39, 50) or Color3.fromRGB(8, 14, 22)
				tabButton.BackgroundTransparency = isSelected and 0.12 or 0.58
				tabButton.TextColor3 = isSelected and COLORS.Gold or COLORS.Text
				local displayNames = {
					Overview = "OVERVIEW", Weapon = "WEAPON", Echoes = "ECHO",
					ResonanceChain = "RESONANCE CHAIN", Forte = "SKILL TREE", Skins = "OUTFITS",
				}
				tabButton.Text = (displayNames[tabButton.Name] or tabButton.Name:upper()) .. (isSelected and "   ◈" or "")
			end
		end
		if selectedKey then renderSection(selectedKey) end
	end)
end

makeTab("Overview", "OVERVIEW")
makeTab("Weapon", "WEAPON")
makeTab("Echoes", "ECHO")
makeTab("ResonanceChain", "RESONANCE CHAIN")
makeTab("Forte", "SKILL TREE")
makeTab("Skins", "OUTFITS")

-- Match the roster's crescent with a separate, stationary button arc.
local function arrangeSectionArc()
	local buttons = {}
	for _, child in ipairs(tabs:GetChildren()) do
		if child:IsA("TextButton") then table.insert(buttons, child) end
	end
	local count = #buttons
	for index, button in ipairs(buttons) do
		local t = count == 1 and 0 or ((index - 1) / (count - 1))
		local angle = math.rad(-70 + t * 140)
		button.AnchorPoint = Vector2.new(0.5, 0.5)
		button.Size = UDim2.new(0.72, 0, 0, 43)
		button.Position = UDim2.fromScale(
			0.42 - 0.48 * (1 - math.cos(angle)),
			0.5 + 0.43 * math.sin(angle)
		)
		button.TextXAlignment = Enum.TextXAlignment.Center
		button.ZIndex = 10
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

local CAMERA_ZOOM_BLOCK_ACTION = "StellarOdyssey_BlockArchiveCameraZoom"

local function blockArchiveCameraZoom()
	return Enum.ContextActionResult.Sink
end

gui:GetPropertyChangedSignal("Enabled"):Connect(function()
	if gui.Enabled then
		-- Keep the mouse wheel dedicated to the character roster while this
		-- archive is open, instead of letting Roblox zoom the player's camera.
		ContextActionService:BindActionAtPriority(
			CAMERA_ZOOM_BLOCK_ACTION,
			blockArchiveCameraZoom,
			false,
			Enum.ContextActionPriority.High.Value,
			Enum.UserInputType.MouseWheel
		)
		refreshData()
		refreshGrid()
		if selectedKey then showCharacter(selectedKey) end
	else
		ContextActionService:UnbindAction(CAMERA_ZOOM_BLOCK_ACTION)
		rosterDragging = false
	end
end)

refreshGrid()
