
--========================================================
-- STELLAR ODYSSEY - CONVENE UI
-- StarterGui > SummonGui > SummonClient
-- COMPLETE VERSION + ASSET CATALOG V3
-- 8 BANNERS + DYNAMIC CHARACTER / WEAPON ART
-- RATES + PITY + HISTORY + REVEAL + SHOP
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local gui = script.Parent

local Folder = ReplicatedStorage:WaitForChild("StellarOdyssey")
local Request = Folder:WaitForChild("SummonRequest")
local GetData = Folder:WaitForChild("GetSummonData")
local OpenSummon = Folder:WaitForChild("OpenSummon")
local SummonConfig = require(Folder:WaitForChild("SummonConfig"))
local AssetCatalog = SummonConfig.AssetCatalog or require(Folder:WaitForChild("AssetCatalog"))
local UIController = require(Folder:WaitForChild("UIController"))

gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 40

--========================================================
-- COLORS
--========================================================

local Colors = {
	Background = Color3.fromRGB(9, 11, 17),
	Panel = Color3.fromRGB(18, 21, 30),
	Panel2 = Color3.fromRGB(31, 36, 49),
	White = Color3.fromRGB(245, 245, 250),
	Muted = Color3.fromRGB(165, 175, 190),
	Gold = Color3.fromRGB(255, 220, 120),
	Blue = Color3.fromRGB(100, 185, 255),
	Purple = Color3.fromRGB(190, 125, 255),
	NeonWhite = Color3.fromRGB(255, 255, 255),
}

local RarityColors = {
	[3] = Color3.fromRGB(100, 175, 255),
	[4] = Color3.fromRGB(190, 125, 255),
	[5] = Color3.fromRGB(255, 220, 120),
}

--========================================================
-- SUMMON CONFIG FALLBACKS
--========================================================

local SINGLE_COST = tonumber(SummonConfig.Costs and SummonConfig.Costs.Single) or 160
local MULTI_COST = tonumber(SummonConfig.Costs and SummonConfig.Costs.Ten) or 1600

local FIVE_STAR_RATE = tonumber(SummonConfig.Rates and SummonConfig.Rates.FiveStar) or 0.008
local FOUR_STAR_RATE = tonumber(SummonConfig.Rates and SummonConfig.Rates.FourStar) or 0.06
local THREE_STAR_RATE = tonumber(SummonConfig.Rates and SummonConfig.Rates.ThreeStar) or 0.932

local FIVE_STAR_PITY = tonumber(SummonConfig.PityLimit) or 80
local SOFT_PITY_START = tonumber(SummonConfig.SoftPityStart) or 65
local FOUR_STAR_PITY = tonumber(SummonConfig.FourStarLimit) or 10

local function IsWeaponBanner(key)
	return key == "Armament"
		or key == "Armament2"
		or key == "EternalArmament"
		or key == "EventArmament"
end

local function GetProgressKey(bannerKey)
	-- Match the server: banner configuration defines its pity family.
	local banner = SummonConfig.Banners
		and SummonConfig.Banners[bannerKey]

	if banner and type(banner.PityKey) == "string" and banner.PityKey ~= "" then
		return banner.PityKey
	end

	return bannerKey
end

local function GetCategoryName(category)
	local categories = {
		Permanent = "PERMANENTE",
		Event = "EVENT",
		Promotional = "PROMOCIONAL",
	}

	return categories[category] or category or "EVENT"
end

local function FormatPercent(value)
	value = tonumber(value)

	if not value then
		return "Unknown"
	end

	if value <= 1 then
		value *= 100
	end

	return string.format("%.2f%%", value)
end

local function GetRateValue(rates, key, fallback)
	if type(rates) ~= "table" then
		return fallback
	end

	local value = tonumber(rates[key])

	if value == nil then
		return fallback
	end

	return value
end

--========================================================
-- ASSET ACCESS
--========================================================

local function GetAsset(path)
	local success, image = pcall(function()
		return AssetCatalog.Get(path)
	end)

	if success and image ~= nil then
		local value = tostring(image)
		if value ~= "" and value ~= "0" then
			if string.match(value, "^%d+$") then
				return "rbxassetid://" .. value
			end
			return value
		end
	end

	return ""
end

-- Roblox Image properties need a content URI. AssetCatalog V3 stores
-- many image IDs as plain numeric strings, so normalize every art route here.
local function NormalizeImage(image)
	if image == nil then
		return ""
	end

	local value = tostring(image)
	if value == "" or value == "0" then
		return ""
	end

	if string.match(value, "^%d+$") then
		return "rbxassetid://" .. value
	end

	return value
end

local function GetCharacterArt(name, artType)
	local success, image = pcall(function()
		return AssetCatalog.GetCharacterArt(name, artType)
	end)

	if success then
		return NormalizeImage(image)
	end

	return ""
end

local function GetWeaponArt(name, artType)
	local success, image = pcall(function()
		return AssetCatalog.GetWeaponArt(name, artType)
	end)

	if success then
		return NormalizeImage(image)
	end

	return ""
end

-- Forward declaration: this must exist before GetServerBannerData is defined,
-- otherwise Lua would resolve currentData as a global instead of this local.
local currentData

-- The server is authoritative for the currently rotated featured item.
-- Catalog banner defaults are used only before server data has loaded.
local function GetServerBannerData(key)
	return currentData
		and currentData.Banners
		and currentData.Banners[key]
		or nil
end

local function GetFeaturedItem(key)
	local serverBanner = GetServerBannerData(key)
	if serverBanner and serverBanner.Featured then
		return serverBanner.Featured
	end

	local success, item = pcall(function()
		return AssetCatalog.GetFeaturedItem(key)
	end)

	return success and item or nil
end

local function GetFeaturedInfo(key, featuredOverride)
	local serverBanner = GetServerBannerData(key)
	local item = featuredOverride
		or (serverBanner and serverBanner.Featured)
		or nil

	local bannerType = serverBanner and serverBanner.Type
		or (IsWeaponBanner(key) and "Weapon" or "Character")

	if item then
		if bannerType == "Weapon" or IsWeaponBanner(key) then
			return AssetCatalog.GetWeaponInfo(item)
		end
		return AssetCatalog.GetCharacterInfo(item)
	end

	local success, info = pcall(function()
		return AssetCatalog.GetFeaturedInfo(key)
	end)
	return success and info or nil
end

local function GetFeaturedArt(key, artType, featuredOverride)
	local item = featuredOverride or GetFeaturedItem(key)
	if not item then
		return ""
	end

	if IsWeaponBanner(key) then
		return GetWeaponArt(item, artType)
	end
	return GetCharacterArt(item, artType)
end

--========================================================
-- CHARACTER / WEAPON ART
--========================================================
-- The 4-star preview is populated from SummonConfig.RewardPools.
-- This keeps the UI preview synchronized with the server's real pools.

--========================================================
-- BANNER INFORMATION
--========================================================

local BannerInfo = {
	{
		Key = "Stellar",
		Name = "Stellar Odyssey I",
		Featured = "Kafka",
		Category = "PROMOCIONAL",
		TagAsset = "Promotional",
		Description = "New Voyage Companion Convene",
	},

	{
		Key = "Stellar2",
		Name = "Stellar Odyssey II",
		Featured = "Character2",
		Category = "PROMOCIONAL",
		TagAsset = "Promotional",
		Description = "Featured Companion Convene",
	},

	{
		Key = "Eternal",
		Name = "Eternal Odyssey",
		Featured = "Seele",
		Category = "PERMANENTE",
		TagAsset = "Permanent",
		Description = "Eternal Companion Convene",
	},

	{
		Key = "Event",
		Name = "Event Convene",
		Featured = "EventCharacter1",
		Category = "EVENT",
		TagAsset = "Event",
		Description = "Limited Event Companion Convene",
	},

	{
		Key = "Armament",
		Name = "Stellar Armament I",
		Featured = "StellarCore",
		Category = "PROMOCIONAL",
		TagAsset = "Promotional",
		Description = "Featured Weapon Convene",
	},

	{
		Key = "Armament2",
		Name = "Stellar Armament II",
		Featured = "Weapon2",
		Category = "PROMOCIONAL",
		TagAsset = "Promotional",
		Description = "Featured Weapon Convene",
	},

	{
		Key = "EternalArmament",
		Name = "Eternal Armament",
		Featured = "EternalCore",
		Category = "PERMANENTE",
		TagAsset = "Permanent",
		Description = "Permanent Weapon Convene",
	},

	{
		Key = "EventArmament",
		Name = "Event Armament",
		Featured = "EventWeapon1",
		Category = "EVENT",
		TagAsset = "Event",
		Description = "Limited Event Weapon Convene",
	},
}

local selectedBanner = "Stellar"
local selectedPayment = "Azuras"

local function GetSelectedCurrencyKey()
	local banner = SummonConfig.Banners and SummonConfig.Banners[selectedBanner]
	return banner and banner.Category == "Event" and "Astralitas" or "Azuras"
end

local summonBusy = false
local RefreshData
local ShopWalletTexts
local Shop

--========================================================
-- HELPERS
--========================================================

local function Create(class, properties, parent)
	local obj = Instance.new(class)

	for key, value in pairs(properties or {}) do
		obj[key] = value
	end

	obj.Parent = parent
	return obj
end

local function Corner(obj, size)
	Create("UICorner", {
		CornerRadius = UDim.new(0, size or 8),
	}, obj)
end

--========================================================
-- ANIMATED DIAGONAL SHINE - CUSTOM COLORS AND WIDTH
--========================================================

local function AddMovingShine(parent, zIndex, cornerRadius, duration, shineColor, highlightColor)

	local shine = Create("Frame", {
		Name = "AnimatedShine",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0, 0),

		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0,

		BorderSizePixel = 0,
		ZIndex = zIndex,
		ClipsDescendants = true,
	}, parent)

	Corner(shine, cornerRadius or 8)

	local baseColor = shineColor or Color3.fromRGB(255, 255, 255)
	local centerColor = highlightColor or baseColor

	local gradient = Create("UIGradient", {

		Rotation = 30,
		Offset = Vector2.new(-1, 0),

		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, baseColor),
			ColorSequenceKeypoint.new(0.5, centerColor),
			ColorSequenceKeypoint.new(1, baseColor),
		}),

		-- Wider diagonal reflection
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.25, 1),
			NumberSequenceKeypoint.new(0.38, 0.94),
			NumberSequenceKeypoint.new(0.44, 0.78),
			NumberSequenceKeypoint.new(0.56, 0.78),
			NumberSequenceKeypoint.new(0.62, 0.94),
			NumberSequenceKeypoint.new(0.75, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),

	}, shine)

	local animation = TweenService:Create(
		gradient,

		TweenInfo.new(
			duration or 3,
			Enum.EasingStyle.Linear,
			Enum.EasingDirection.Out,
			-1,
			false,
			0.3
		),

		{
			Offset = Vector2.new(1, 0),
		}
	)

	animation:Play()

	return shine
end


local function Border(obj, color, thickness, transparency)
	return Create("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, obj)
end

local function MakeText(parent, text, size, color, font)
	return Create("TextLabel", {
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = color or Colors.White,
		TextSize = size or 16,
		Font = font or Enum.Font.Gotham,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}, parent)
end

local function MakeButton(parent, text, color)
	local button = Create("TextButton", {
		BackgroundColor3 = color or Colors.Panel2,
		Text = text,
		TextColor3 = Colors.White,
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
	}, parent)

	Corner(button, 8)
	return button
end

local function FormatNumber(number)
	local s = tostring(math.floor(tonumber(number) or 0))

	while true do
		local result, count = s:gsub(
			"^(%d+)(%d%d%d)",
			"%1,%2"
		)

		s = result

		if count == 0 then
			break
		end
	end

	return s
end

local function FormatTime(seconds)
	seconds = math.max(0, math.floor(tonumber(seconds) or 0))

	local d = math.floor(seconds / 86400)
	local h = math.floor((seconds % 86400) / 3600)
	local m = math.floor((seconds % 3600) / 60)
	local sec = seconds % 60

	if d > 0 then
		return string.format("%dd %02dh %02dm %02ds", d, h, m, sec)
	end

	return string.format("%02dh %02dm %02ds", h, m, sec)
end

local function GetTimestamp(item)
	local timestamp = tonumber(item.Timestamp or item.Time)

	if not timestamp then
		return 0
	end

	if timestamp > 100000000000 then
		timestamp = math.floor(timestamp / 1000)
	end

	return timestamp
end

local function GetPityDescription(item)
	local rarity = tonumber(item.Rarity) or 3

	if rarity >= 5 then
		local count = tonumber(
			item.FiveStarPity
				or item.PityCount
				or item.PityAtPull
				or item.Pity
		)

		if count then
			return "5★ PITY: "
				.. tostring(count)
				.. "/"
				.. tostring(FIVE_STAR_PITY)
		end

	elseif rarity == 4 then
		local count = tonumber(
			item.FourStarPity
				or item.FourPityCount
				or item.FourPityAtPull
				or item.FourPity
		)

		if count then
			return "4★ PITY: "
				.. tostring(count)
				.. "/"
				.. tostring(FOUR_STAR_PITY)
		end
	end

	return "Pity count unavailable"
end

local function GetBannerConfig(key)
	for _, info in ipairs(BannerInfo) do
		if info.Key == key then
			return info
		end
	end

	return nil
end

--========================================================
-- BANNER IMAGE ROUTES - ASSET CATALOG V4
--========================================================

local function GetBannerImage(key, featuredOverride)

	local featured = featuredOverride or GetFeaturedItem(key)
	local image = ""

	if featured then
		if IsWeaponBanner(key) then
			image = GetWeaponArt(featured, "Banner")
		else
			image = GetCharacterArt(featured, "Banner")
		end
	end

	if image == "" then
		local success, result = pcall(function()
			return AssetCatalog.GetBannerArt(key, "Banner", featured)
		end)

		if success then
			image = NormalizeImage(result)
		end
	end

	return image or ""
end

local function GetBackgroundImage(key, featuredOverride)

	local featured = featuredOverride or GetFeaturedItem(key)
	local image = ""

	if featured then
		if IsWeaponBanner(key) then
			image = GetWeaponArt(featured, "Background")
		else
			image = GetCharacterArt(featured, "Background")
		end
	end

	if image == "" then
		local success, result = pcall(function()
			return AssetCatalog.GetBannerArt(key, "Background", featured)
		end)

		if success then
			image = NormalizeImage(result)
		end
	end

	return image or ""
end


--========================================================
-- SIDE BANNER BACKGROUND
-- Usa Banner como fondo de la tarjeta.
--========================================================

local function GetSideBannerBackground(key, featuredOverride)

	local success, result = pcall(function()
		return AssetCatalog.GetSideBannerBackground(
			key,
			featuredOverride
		)
	end)

	if success then
		return NormalizeImage(result)
	end

	return GetBannerImage(key, featuredOverride)
end

--========================================================
-- SIDE BANNER FOREGROUND
-- Usa solamente SideForeground.
-- Nunca reutiliza Banner como personaje frontal.
--========================================================

local function GetSideBannerForeground(key, featuredOverride)

	local success, result = pcall(function()
		return AssetCatalog.GetSideBannerForeground(
			key,
			featuredOverride
		)
	end)

	if success then
		return NormalizeImage(result)
	end

	return ""
end

--========================================================
-- CLEAN UI
--========================================================

for _, child in ipairs(gui:GetChildren()) do
	if child:IsA("GuiObject") then
		child:Destroy()
	end
end

--========================================================
-- MAIN SCREEN
--========================================================

local Screen = Create("Frame", {
	Name = "SummonScreen",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Colors.Background,
	BorderSizePixel = 0,
}, gui)

Screen.Visible = false

--========================================================
-- CHARACTER BACKGROUND
--========================================================

local BannerBackdrop = Create("ImageLabel", {
	Name = "CharacterBackdrop",
	Position = UDim2.fromScale(0, 0),
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(8, 10, 16),
	BackgroundTransparency = 1,
	Image = GetBackgroundImage("Stellar"),
	ImageTransparency = 0,
	ScaleType = Enum.ScaleType.Crop,
	BorderSizePixel = 0,
	ZIndex = 1,
}, Screen)

local BackdropShade = Create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(5, 7, 12),
	BackgroundTransparency = 0.82,
	BorderSizePixel = 0,
	ZIndex = 2,
}, Screen)

local BackdropGradient = Create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(10, 15, 25),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 2,
}, Screen)

Create("UIGradient", {
	Rotation = 0,
	Transparency = NumberSequence.new(1),
}, BackdropGradient)

local Background = Create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(16, 22, 34),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 3,
}, Screen)

Create("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 20, 32)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(28, 42, 65)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 10, 16)),
	}),
	Rotation = 30,
}, Background)

--========================================================
-- LEFT SIDE
--========================================================

local Left = Create("Frame", {
	-- Slightly more room from the screen edge so the banner borders
	-- remain fully visible on different resolutions.
	Position = UDim2.fromScale(0.025, 0.025),
	Size = UDim2.fromScale(0.17, 0.95),
	BackgroundTransparency = 1,
	ZIndex = 4,
}, Screen)

local ConveneTitle = MakeText(
	Left,
	"✧ CONVENE",
	21,
	Colors.White,
	Enum.Font.GothamBold
)

ConveneTitle.Position = UDim2.fromScale(0.02, 0)
ConveneTitle.Size = UDim2.fromScale(0.96, 0.075)
ConveneTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
ConveneTitle.TextTransparency = 0

-- ScrollingFrame permite mostrar los ocho banners sin cambiar
-- el tamaño ni la posición del selector lateral.

local BannerList = Create("ScrollingFrame", {
	-- Inset the viewport so neither the left border nor the first
	-- banner's top border touches the clipping boundary.
	Position = UDim2.fromScale(0.035, 0.125),
	Size = UDim2.fromScale(0.93, 0.855),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,

	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.None,

	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Colors.Muted,
	ScrollingDirection = Enum.ScrollingDirection.Y,

	ClipsDescendants = true,
}, Left)

local BannerListPadding = Create("UIPadding", {
	PaddingLeft = UDim.new(0, 8),
	PaddingRight = UDim.new(0, 10),
	PaddingTop = UDim.new(0, 9),
	PaddingBottom = UDim.new(0, 12),
}, BannerList)

local BannerListLayout = Create("UIListLayout", {
	Padding = UDim.new(0, 12),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, BannerList)

local function UpdateBannerCanvas()
	-- Include the top/bottom padding and selected-card expansion in the
	-- scrollable area so the first and last borders are never cropped.
	local contentHeight = BannerListLayout.AbsoluteContentSize.Y
	local verticalPadding = BannerListPadding.PaddingTop.Offset + BannerListPadding.PaddingBottom.Offset
	BannerList.CanvasSize = UDim2.new(0, 0, 0, math.ceil(contentHeight + verticalPadding + 8))
end

BannerListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(
	UpdateBannerCanvas
)

local BannerButtons = {}

local BannerBackgrounds = {}
local BannerForegrounds = {}
local BannerCharacterShades = {}

local BannerShades = {}
local BannerStrokes = {}
local BannerTags = {}
local BannerNames = {}
--========================================================
-- MAIN BANNER
--========================================================

local MainBanner = Create("Frame", {
	Position = UDim2.fromScale(0.20, 0.025),
	Size = UDim2.fromScale(0.785, 0.95),
	BackgroundColor3 = Colors.Panel,
	BackgroundTransparency = 0.92,
	ZIndex = 4,
}, Screen)

Corner(MainBanner, 12)
Border(MainBanner, Colors.Muted, 1, 0.75)

--========================================================
-- BANNER VISUAL
--========================================================

local BannerVisual = Create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(20, 32, 50),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 4,
}, MainBanner)

Corner(BannerVisual, 12)

Create("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 16, 24)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(30, 48, 75)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(70, 95, 130)),
	}),
	Rotation = 20,
}, BannerVisual)

--========================================================
-- CURRENCY
--========================================================

local Currency = Create("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(0.925, 0.035),
	Size = UDim2.fromScale(0.14, 0.055),
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 0.42,
	ZIndex = 10,
}, MainBanner)

Corner(Currency, 18)
Border(Currency, Colors.Muted, 1, 0.65)

local CurrencyIcon = Create("ImageLabel", {
	BackgroundTransparency = 1,
	Image = GetAsset({"Currency", "Azuras"}),
	ScaleType = Enum.ScaleType.Fit,
	Position = UDim2.fromScale(0.04, 0.12),
	Size = UDim2.fromScale(0.23, 0.76),
	ZIndex = 11,
}, Currency)

local CurrencyText = MakeText(
	Currency,
	"0",
	19,
	Colors.White,
	Enum.Font.GothamBold
)

CurrencyText.Position = UDim2.fromScale(0.29, 0)
CurrencyText.Size = UDim2.fromScale(0.53, 1)
CurrencyText.TextXAlignment = Enum.TextXAlignment.Right
CurrencyText.ZIndex = 11

local CurrencyPlus = MakeButton(Currency, "+", Colors.Panel2)
CurrencyPlus.Position = UDim2.fromScale(0.83, 0.08)
CurrencyPlus.Size = UDim2.fromScale(0.14, 0.84)
CurrencyPlus.ZIndex = 12

-- The ticket counter sits beside the active summon currency.
local TicketCurrency = Create("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(0.765, 0.035),
	Size = UDim2.fromScale(0.14, 0.055),
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 0.42,
	ZIndex = 10,
}, MainBanner)
Corner(TicketCurrency, 18)
Border(TicketCurrency, Colors.Muted, 1, 0.65)

local TicketCurrencyIcon = Create("ImageLabel", {
	BackgroundTransparency = 1,
	Image = GetAsset({"Currency", "GoldenTicket"}),
	ScaleType = Enum.ScaleType.Fit,
	Position = UDim2.fromScale(0.06, 0.12),
	Size = UDim2.fromScale(0.28, 0.76),
	ZIndex = 11,
}, TicketCurrency)

local TicketCurrencyText = MakeText(TicketCurrency, "0", 18, Colors.White, Enum.Font.GothamBold)
TicketCurrencyText.Position = UDim2.fromScale(0.34, 0)
TicketCurrencyText.Size = UDim2.fromScale(0.60, 1)
TicketCurrencyText.TextXAlignment = Enum.TextXAlignment.Right
TicketCurrencyText.ZIndex = 11

-- Summon HUD intentionally keeps only the two original counters:
-- active banner currency + matching ticket.

--========================================================
-- BANNER INFORMATION
--========================================================

local Category = MakeText(
	MainBanner,
	"EVENT",
	17,
	Colors.Gold,
	Enum.Font.GothamBold
)

Category.Position = UDim2.fromScale(0.025, 0.16)
Category.Size = UDim2.fromScale(0.45, 0.045)
Category.TextColor3 = Color3.fromRGB(255, 255, 255)
Category.TextTransparency = 0

local Title = MakeText(
	MainBanner,
	"Stellar Odyssey",
	33,
	Colors.White,
	Enum.Font.GothamBold
)

Title.Position = UDim2.fromScale(0.025, 0.205)
Title.Size = UDim2.fromScale(0.55, 0.075)
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextTransparency = 0

local Subtitle = MakeText(
	MainBanner,
	"New Voyage Companion Convene",
	22,
	Colors.Gold,
	Enum.Font.GothamBold
)

Subtitle.Position = UDim2.fromScale(0.025, 0.29)
Subtitle.Size = UDim2.fromScale(0.48, 0.07)
Subtitle.TextColor3 = Color3.fromRGB(255, 255, 255)
Subtitle.TextTransparency = 0

local Timer = MakeText(
	MainBanner,
	"◷ Remaining: --",
	18,
	Colors.Gold,
	Enum.Font.GothamBold
)

Timer.Position = UDim2.fromScale(0.025, 0.37)
Timer.Size = UDim2.fromScale(0.45, 0.055)

local Description = MakeText(
	MainBanner,
	"",
	18,
	Colors.White,
	Enum.Font.Gotham
)

Description.Position = UDim2.fromScale(0.025, 0.43)
Description.Size = UDim2.fromScale(0.43, 0.17)
Description.TextSize = 16
Description.TextYAlignment = Enum.TextYAlignment.Top
Description.TextColor3 = Color3.fromRGB(255, 255, 255)
Description.TextTransparency = 0

--========================================================
-- 4 STAR DISPLAY
--========================================================

local FourStarTitle = MakeText(
	MainBanner,
	"✧ 4-Star Rate Up",
	15,
	Colors.White,
	Enum.Font.GothamBold
)

FourStarTitle.Position = UDim2.fromScale(0.025, 0.735)
FourStarTitle.Size = UDim2.fromScale(0.30, 0.032)
FourStarTitle.TextSize = 14
FourStarTitle.ZIndex = 8

local FourStarBox = Create("Frame", {
	Position = UDim2.fromScale(0.025, 0.775),
	Size = UDim2.fromScale(0.30, 0.12),
	BackgroundTransparency = 1,
}, MainBanner)

Create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 6),
	VerticalAlignment = Enum.VerticalAlignment.Center,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
}, FourStarBox)

local FourStarImages = {}

for i = 1, 3 do
	local image = Create("ImageLabel", {
		Size = UDim2.new(0.30, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(25, 29, 40),
		BackgroundTransparency = 0,
		Image = "",
		Name = "FourStarPreview" .. tostring(i),
		ScaleType = Enum.ScaleType.Crop,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, FourStarBox)

	Corner(image, 7)

	-- Preserve the original purple aura and neon edge.
	Border(image, Color3.fromRGB(155, 65, 255), 5, 0.72)
	Border(image, Color3.fromRGB(205, 125, 255), 2, 0.04)

	local overlay = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(5, 7, 12),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, image)

	Corner(overlay, 7)

	-- DIAGONAL SHINE EFFECT

	-- PURPLE FOUR-STAR SHINE
	AddMovingShine(
		image,
		8,
		7,
		2.8,
		Color3.fromRGB(155, 70, 255),
		Color3.fromRGB(225, 180, 255)
	)

	local nameLabel = MakeText(
		overlay,
		"",
		11,
		Colors.White,
		Enum.Font.GothamBold
	)

	nameLabel.Position = UDim2.fromScale(0.04, 0.65)
	nameLabel.Size = UDim2.fromScale(0.92, 0.3)
	nameLabel.TextXAlignment = Enum.TextXAlignment.Center
	nameLabel.TextSize = 10
	nameLabel.ZIndex = 9

	FourStarImages[i] = {
		Image = image,
		Overlay = overlay,
		NameLabel = nameLabel,
	}
end

-- Render the exact 4-star pool selected by the server.
-- The client never performs a separate random selection.
local function UpdateFourStarPreview(bannerKey, serverPools)
	local bannerConfig = SummonConfig.Banners
		and SummonConfig.Banners[bannerKey]
	local pool = type(serverPools) == "table"
		and serverPools[bannerKey]
		or nil

	local isWeapon = (bannerConfig and bannerConfig.Type == "Weapon")
		or IsWeaponBanner(bannerKey)
	local validItems = {}

	if type(pool) == "table" then
		for _, itemKey in ipairs(pool) do
			local itemInfo
			local itemArt = ""

			if isWeapon then
				itemInfo = AssetCatalog.GetWeaponInfo(itemKey)
				itemArt = GetWeaponArt(itemKey, "Icon")
				if itemArt == "" then
					itemArt = GetWeaponArt(itemKey, "Portrait")
				end
			else
				itemInfo = AssetCatalog.GetCharacterInfo(itemKey)
				itemArt = GetCharacterArt(itemKey, "Portrait")
				if itemArt == "" then
					itemArt = GetCharacterArt(itemKey, "Summon")
				end
			end

			if type(itemInfo) == "table"
				and tonumber(itemInfo.Rarity) == 4
				and type(itemInfo.Name) == "string"
				and itemInfo.Name ~= "" then
				table.insert(validItems, {
					Key = itemKey,
					Name = itemInfo.Name,
					Image = itemArt,
				})
			end
		end
	end

	-- The server has already selected up to three unique entries.
	for i = 1, 3 do
		local slot = FourStarImages[i]
		local item = validItems[i]

		if item then
			slot.Image.Image = item.Image
			slot.Image.Visible = true
			slot.Image:SetAttribute("ItemKey", item.Key)
			slot.Image:SetAttribute("CharacterName", item.Name)
			slot.NameLabel.Text = item.Name
			slot.Overlay.BackgroundTransparency = item.Image ~= "" and 0.55 or 0.15
		else
			slot.Image.Image = ""
			slot.Image.Visible = false
			slot.Image:SetAttribute("ItemKey", nil)
			slot.Image:SetAttribute("CharacterName", nil)
			slot.NameLabel.Text = ""
		end
	end
end

--========================================================
-- BOTTOM UTILITIES
--========================================================

local Utility = Create("Frame", {
	Position = UDim2.fromScale(0.025, 0.91),
	Size = UDim2.fromScale(0.43, 0.075),
	BackgroundTransparency = 1,
}, MainBanner)

local function UtilityButton(imagePath, fallbackText, x)
	local button = MakeButton(Utility, "", Color3.fromRGB(22, 28, 40))

	button.AnchorPoint = Vector2.new(0, 0.5)
	button.Position = UDim2.new(0, x, 0.5, 0)
	button.Size = UDim2.new(0, 38, 0, 38)
	button.Text = fallbackText or ""
	button.TextColor3 = Colors.White
	button.TextSize = 20

	for _, child in ipairs(button:GetChildren()) do
		if child:IsA("UICorner") then
			child.CornerRadius = UDim.new(1, 0)
		end
	end

	Border(button, Colors.Muted, 1, 0.45)

	local imageId = GetAsset(imagePath)

	if imageId ~= "" then
		Create("ImageLabel", {
			Name = "UtilityIcon",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.68, 0.68),
			Image = imageId,
			ImageColor3 = Colors.White,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = button.ZIndex + 1,
		}, button)

		button.Text = ""
	end

	return button
end

local HistoryButton = UtilityButton({"UI", "History"}, "▤", 0)
local ShopButton = UtilityButton({"UI", "Shop"}, "◇", 48)
local RatesButton = UtilityButton({"UI", "Rates"}, "ⓘ", 96)
local PityButton = UtilityButton({"UI", "Pity"}, "◷", 144)

--========================================================
-- FEATURED CHARACTER / WEAPON INFO - LARGE NAME + COMPACT ICON ROW
--========================================================

local FeaturedInfo = Create("Frame", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.fromScale(0.975, 0.91),
	Size = UDim2.fromScale(0.51, 0.45),
	BackgroundTransparency = 1,
}, MainBanner)

-- Character name: enlarged to be much more prominent.
local FeaturedNameImage = Create("ImageLabel", {
	Name = "FeaturedNameImage",
	Position = UDim2.fromScale(0.015, 0.035),
	Size = UDim2.fromScale(0.96, 0.38),
	BackgroundTransparency = 1,
	Image = "",
	ScaleType = Enum.ScaleType.Fit,
	BorderSizePixel = 0,
	ZIndex = 15,
}, FeaturedInfo)

-- UP, Path and Element share one horizontal line.
-- Path and Element are grouped tightly against the right edge.
local FeaturedUP = Create("ImageLabel", {
	Name = "FeaturedUP",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.135, 0.54),
	Size = UDim2.fromScale(0.30, 0.30),
	BackgroundTransparency = 1,
	Image = GetAsset({"UI", "UP"}),
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 12,
}, FeaturedInfo)

local FeaturedClass = Create("ImageLabel", {
	Name = "FeaturedClassIcon",
	Position = UDim2.fromScale(0.74, 0.42),
	Size = UDim2.fromScale(0.10, 0.10),
	BackgroundTransparency = 1,
	Image = "",
	ScaleType = Enum.ScaleType.Fit,
	BorderSizePixel = 0,
	ZIndex = 8,
}, FeaturedInfo)

local FeaturedElement = Create("ImageLabel", {
	Name = "FeaturedElementIcon",
	Position = UDim2.fromScale(0.85, 0.42),
	Size = UDim2.fromScale(0.10, 0.10),
	BackgroundTransparency = 1,
	Image = "",
	ScaleType = Enum.ScaleType.Fit,
	BorderSizePixel = 0,
	ZIndex = 8,
}, FeaturedInfo)

-- Shorter single-image vignette.
local FeaturedCard = Create("Frame", {
	Name = "FeaturedCard",
	Position = UDim2.fromScale(0.02, 0.54),
	Size = UDim2.fromScale(0.96, 0.30),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ClipsDescendants = false,
	ZIndex = 5,
}, FeaturedInfo)

local FeaturedPanelImage = Create("ImageLabel", {
	Name = "FeaturedPanelImage",
	Position = UDim2.fromScale(0.12, 0),
	Size = UDim2.fromScale(0.84, 0.66),
	BackgroundTransparency = 1,
	Image = "", -- Se asigna desde SideBackground del personaje/arma destacado.
	ScaleType = Enum.ScaleType.Stretch,
	BorderSizePixel = 0,
	ZIndex = 5,
}, FeaturedCard)

-- Description sits immediately below the vignette.
local FeaturedDescription = MakeText(
	FeaturedInfo,
	"",
	17,
	Color3.fromRGB(255, 255, 255),
	Enum.Font.GothamSemibold
)
FeaturedDescription.Name = "FeaturedDescription"
FeaturedDescription.Position = UDim2.fromScale(0.14, 0.75)
FeaturedDescription.Size = UDim2.fromScale(0.82, 0.16)
FeaturedDescription.TextSize = 16
FeaturedDescription.TextColor3 = Color3.fromRGB(255, 255, 255)
FeaturedDescription.TextWrapped = true
FeaturedDescription.TextYAlignment = Enum.TextYAlignment.Top
FeaturedDescription.ZIndex = 8

--========================================================
-- PITY DISPLAY - MINIMAL TEXT, ABOVE FOUR-STAR RATE UP
--========================================================

local Pity5 = MakeText(
	MainBanner,
	"PITY: 0/80",
	15,
	Color3.fromRGB(255, 255, 255),
	Enum.Font.GothamBold
)
Pity5.Position = UDim2.fromScale(0.025, 0.695)
Pity5.Size = UDim2.fromScale(0.30, 0.035)
Pity5.TextSize = 15
Pity5.TextColor3 = Color3.fromRGB(255, 255, 255)
Pity5.TextTransparency = 0
Pity5.ZIndex = 8

-- Kept as hidden compatibility values for existing pity/guarantee logic
local Pity4 = MakeText(MainBanner, "0/10", 12, Colors.White, Enum.Font.GothamBold)
Pity4.Visible = false

local Guarantee = MakeText(MainBanner, "50/50", 12, Colors.Muted, Enum.Font.Gotham)
Guarantee.Visible = false

--========================================================
-- SUMMON BUTTONS
--========================================================

local PullButtons = Create("Frame", {
	Position = UDim2.fromScale(0, 0.66),
	Size = UDim2.fromScale(1, 0.23),
	BackgroundTransparency = 1,
}, FeaturedInfo)

local Pull1 = Create("TextButton", {
	Position = UDim2.fromScale(0.12, 1.25),
	Size = UDim2.fromScale(0.40, 0.78),
	BackgroundTransparency = 1,
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	Text = "",
	AutoButtonColor = false,
	ClipsDescendants = true,
}, PullButtons)

Corner(Pull1, 8)

local Pull1Background = Create("ImageLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Image = GetAsset({"UI", "Summon"}),
	ScaleType = Enum.ScaleType.Stretch,
	ZIndex = 1,
}, Pull1)

local Pull1Azuras = Create("ImageLabel", {
	BackgroundTransparency = 1,
	Image = GetAsset({"Currency", "Azuras"}),
	ScaleType = Enum.ScaleType.Fit,
	Position = UDim2.fromScale(0.17, 0.22),
	Size = UDim2.fromScale(0.105, 0.56),
	ZIndex = 2,
}, Pull1)

local Pull1Price = MakeText(
	Pull1,
	"160",
	13,
	Color3.fromRGB(20, 24, 32),
	Enum.Font.GothamBold
)

Pull1Price.Position = UDim2.fromScale(0.29, 0)
Pull1Price.Size = UDim2.fromScale(0.22, 1)
Pull1Price.TextColor3 = Color3.fromRGB(20, 24, 32)
Pull1Price.TextXAlignment = Enum.TextXAlignment.Left
Pull1Price.ZIndex = 2

local Pull1Label = MakeText(
	Pull1,
	"SUMMON ×1",
	13,
	Color3.fromRGB(20, 24, 32),
	Enum.Font.GothamBold
)

Pull1Label.Position = UDim2.fromScale(0.51, 0)
Pull1Label.Size = UDim2.fromScale(0.40, 1)
Pull1Label.TextColor3 = Color3.fromRGB(20, 24, 32)
Pull1Label.TextXAlignment = Enum.TextXAlignment.Center
Pull1Label.ZIndex = 2

local Pull10 = Create("TextButton", {
	Position = UDim2.fromScale(0.56, 1.25),
	Size = UDim2.fromScale(0.40, 0.78),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	ClipsDescendants = true,
}, PullButtons)

Corner(Pull10, 8)

local Pull10Background = Create("ImageLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Image = GetAsset({"UI", "Summon"}),
	ScaleType = Enum.ScaleType.Stretch,
	ZIndex = 1,
}, Pull10)

local Pull10Azuras = Create("ImageLabel", {
	BackgroundTransparency = 1,
	Image = GetAsset({"Currency", "Azuras"}),
	ScaleType = Enum.ScaleType.Fit,
	Position = UDim2.fromScale(0.17, 0.22),
	Size = UDim2.fromScale(0.105, 0.56),
	ZIndex = 2,
}, Pull10)

local Pull10Price = MakeText(
	Pull10,
	"1,600",
	13,
	Color3.fromRGB(20, 24, 32),
	Enum.Font.GothamBold
)

Pull10Price.Position = UDim2.fromScale(0.29, 0)
Pull10Price.Size = UDim2.fromScale(0.22, 1)
Pull10Price.TextColor3 = Color3.fromRGB(20, 24, 32)
Pull10Price.TextXAlignment = Enum.TextXAlignment.Left
Pull10Price.ZIndex = 2

local Pull10Label = MakeText(
	Pull10,
	"SUMMON ×10",
	13,
	Color3.fromRGB(20, 24, 32),
	Enum.Font.GothamBold
)

Pull10Label.Position = UDim2.fromScale(0.51, 0)
Pull10Label.Size = UDim2.fromScale(0.40, 1)
Pull10Label.TextColor3 = Color3.fromRGB(20, 24, 32)
Pull10Label.TextXAlignment = Enum.TextXAlignment.Center
Pull10Label.ZIndex = 2

-- Ticket fallback glyphs remain visible until custom ticket images are assigned.
local Pull1TicketFallback = MakeText(Pull1, "T", 15, Color3.fromRGB(20, 24, 32), Enum.Font.GothamBlack)
Pull1TicketFallback.Position = UDim2.fromScale(0.17, 0.08)
Pull1TicketFallback.Size = UDim2.fromScale(0.105, 0.80)
Pull1TicketFallback.TextXAlignment = Enum.TextXAlignment.Center
Pull1TicketFallback.ZIndex = 3
Pull1TicketFallback.Visible = false

local Pull10TicketFallback = MakeText(Pull10, "T", 15, Color3.fromRGB(20, 24, 32), Enum.Font.GothamBlack)
Pull10TicketFallback.Position = UDim2.fromScale(0.17, 0.08)
Pull10TicketFallback.Size = UDim2.fromScale(0.105, 0.80)
Pull10TicketFallback.TextXAlignment = Enum.TextXAlignment.Center
Pull10TicketFallback.ZIndex = 3
Pull10TicketFallback.Visible = false

local PaymentToggle = Create("ImageButton", {
	Name = "PaymentSwitch",
	Position = UDim2.fromScale(0, 1.25),
	Size = UDim2.fromScale(0.095, 0.78),
	BackgroundColor3 = Color3.fromRGB(22, 29, 43),
	BackgroundTransparency = 0.08,
	Image = GetAsset({"UI", "PaymentSwitch"}),
	ScaleType = Enum.ScaleType.Fit,
	AutoButtonColor = false,
	ZIndex = 5,
}, PullButtons)
Corner(PaymentToggle, 8)
Border(PaymentToggle, Colors.Muted, 1, 0.35)

local PaymentSwitchFallback = MakeText(PaymentToggle, "⇄", 25, Colors.White, Enum.Font.GothamBold)
PaymentSwitchFallback.Size = UDim2.fromScale(1, 1)
PaymentSwitchFallback.TextXAlignment = Enum.TextXAlignment.Center
PaymentSwitchFallback.ZIndex = 6
PaymentSwitchFallback.Visible = PaymentToggle.Image == ""

local function GetSelectedTicketType()
	local banner = SummonConfig.Banners and SummonConfig.Banners[selectedBanner]
	local ticketType = banner and banner.TicketType
	return ticketType == "Blue" and "Blue" or "Golden"
end

local function UpdatePaymentUI()
	local ticketType = GetSelectedTicketType()
	local tickets = currentData and currentData.Tickets or {}
	local ticketCount = tonumber(tickets[ticketType]) or 0
	local ticketImage = GetAsset({"Currency", ticketType .. "Ticket"})
	local currencyKey = GetSelectedCurrencyKey()
	local currencyCount = currentData and tonumber(currentData[currencyKey]) or 0
	local currencyImage = GetAsset({"Currency", currencyKey})

	-- Keep the original two HUD counters and switch both to the selected banner.
	CurrencyIcon.Image = currencyImage
	CurrencyIcon.Visible = currencyImage ~= ""
	CurrencyText.Text = FormatNumber(currencyCount)
	TicketCurrencyIcon.Image = ticketImage
	TicketCurrencyIcon.Visible = ticketImage ~= ""
	TicketCurrencyText.Text = FormatNumber(ticketCount)

	if selectedPayment == "Ticket" then
		Pull1Azuras.Image = ticketImage
		Pull10Azuras.Image = ticketImage
		Pull1Azuras.Visible = ticketImage ~= ""
		Pull10Azuras.Visible = ticketImage ~= ""
		Pull1TicketFallback.Visible = ticketImage == ""
		Pull10TicketFallback.Visible = ticketImage == ""
		Pull1Price.Text = "1"
		Pull10Price.Text = "10"
	else
		Pull1Azuras.Image = currencyImage
		Pull10Azuras.Image = currencyImage
		Pull1Azuras.Visible = currencyImage ~= ""
		Pull10Azuras.Visible = currencyImage ~= ""
		Pull1TicketFallback.Visible = false
		Pull10TicketFallback.Visible = false
		Pull1Price.Text = FormatNumber(SINGLE_COST)
		Pull10Price.Text = FormatNumber(MULTI_COST)
	end

end

PaymentToggle.MouseButton1Click:Connect(function()
	selectedPayment = selectedPayment == "Ticket" and GetSelectedCurrencyKey() or "Ticket"
	UpdatePaymentUI()
end)

--========================================================
-- BANNER SELECTOR
--========================================================

local function SelectBanner(key)
	selectedBanner = key
	if selectedPayment ~= "Ticket" then
		selectedPayment = GetSelectedCurrencyKey()
	end
	UpdatePaymentUI()
	UpdateFourStarPreview(key, currentData and currentData.FourStarPools)

	local info = GetBannerConfig(key)

	if not info then
		return
	end

	local serverBanner = GetServerBannerData(key)
	local featuredItem = GetFeaturedItem(key)
	local selectedBackground = GetBackgroundImage(key, featuredItem)

	BannerBackdrop.Image = selectedBackground
	BannerBackdrop.ImageTransparency = selectedBackground ~= "" and 0 or 1

	local catalogInfo = GetFeaturedInfo(key, featuredItem)
	local featuredSideImage = GetFeaturedArt(key, "SideBackground", featuredItem)
	FeaturedPanelImage.Image = featuredSideImage
	FeaturedPanelImage.ImageTransparency = featuredSideImage ~= "" and 0 or 1

	local featuredName = (catalogInfo and catalogInfo.Name)
		or (featuredItem and tostring(featuredItem))
		or info.Featured
	local featuredElement = ""
	local featuredClass = ""
	local featuredDescription = ""

	if catalogInfo then
		featuredName = catalogInfo.Name or featuredName
		featuredElement = tostring(catalogInfo.Element or "")
		featuredClass = tostring(catalogInfo.Class or "")
		featuredDescription = tostring(catalogInfo.Description or "")
	end

	if featuredName == "" or featuredName == nil then
		featuredName = featuredItem or "Unknown"
	end

	Category.Text = info.Category
	Title.Text = info.Name
	Subtitle.Text = info.Description

	FeaturedNameImage.Image = GetAsset({
		"FeaturedNameImages",
		tostring(featuredItem)
	})
	FeaturedDescription.Text = featuredDescription

	local elementAssetKey = featuredElement:gsub("^%l", string.upper)
	local classAssetKey = featuredClass:gsub("^%l", string.upper)
	FeaturedElement.Image = GetAsset({"Elements", elementAssetKey})
	FeaturedElement.Visible = FeaturedElement.Image ~= ""
	FeaturedClass.Image = GetAsset({"Classes", classAssetKey})
	FeaturedClass.Visible = FeaturedClass.Image ~= ""

	local upAsset = GetAsset({"UI", "UP"})
	FeaturedUP.Image = upAsset
	FeaturedUP.Visible = upAsset ~= ""

	Description.Text =
		"Every 10 Convenes guarantees a 4-Star or above item.\n\n"
		.. "A 5-Star is guaranteed within 80 Convenes.\n\n"
		.. "Use the banner's featured currency or its matching ticket to summon."

	for bannerKey, button in pairs(BannerButtons) do

		local isSelected = bannerKey == key

		button.BackgroundColor3 =
			isSelected
			and Color3.fromRGB(65, 90, 125)
			or Colors.Panel2

		-- CARD SIZE

		TweenService:Create(
			button,
			TweenInfo.new(
				0.22,
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			),
			{
				Size = UDim2.new(
					1,
					-16,
					0,
					isSelected and 104 or 82
				),
			}
		):Play()
		local sideShade = BannerShades and BannerShades[bannerKey]

		if sideShade then
			TweenService:Create(
				sideShade,
				TweenInfo.new(0.25),
				{
					BackgroundTransparency = isSelected and 1 or 0.20,
				}
			):Play()
		end

		-- BACKGROUND IMAGE

		local sideBackground = BannerBackgrounds[bannerKey]

		if sideBackground then

			TweenService:Create(
				sideBackground,
				TweenInfo.new(
					0.28,
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				),
				{
					Position = UDim2.fromOffset(0, 0),

					Size = UDim2.fromScale(1, 1),

					ImageTransparency = isSelected and 0 or 0.40,
				}
			):Play()

		end

		-- CHARACTER / WEAPON FOREGROUND

		local sideForeground = BannerForegrounds[bannerKey]

		if sideForeground then

			TweenService:Create(
				sideForeground,
				TweenInfo.new(
					0.28,
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				),
				{
					Position = isSelected
						and UDim2.new(0.148, 0, 1, 0)
						or UDim2.new(0.195, 0, 1, 0),

					Size = isSelected
						and UDim2.new(0.835, 0, 1.12, 0)
						or UDim2.new(0.78, 0, 1, 0),
				}
			):Play()

		end

		-- CHARACTER COLOR EFFECT

		local characterShade = BannerCharacterShades[bannerKey]

		if characterShade then

			TweenService:Create(
				characterShade,
				TweenInfo.new(
					0.28,
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				),
				{
					BackgroundTransparency = isSelected and 1 or 0.38,
				}
			):Play()

		end


		-- OUTLINE

		local stroke = BannerStrokes[bannerKey]

		if stroke then

			TweenService:Create(
				stroke,
				TweenInfo.new(
					0.22,
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				),
				{
					Color = isSelected
						and Colors.NeonWhite
						or Colors.Muted,

					Thickness = isSelected and 2.5 or 1,

					Transparency = isSelected and 0 or 0.5,
				}
			):Play()

		end

	end
	
	-- Refresh the selected banner's pity immediately.
	-- Without this, Pity5 keeps showing the previous banner's value
	-- until the automatic 10-second refresh runs.
	if RefreshData then
		RefreshData()
	end

end

--========================================================
-- CREATE BANNER BUTTONS - LAYERED ART V4
--========================================================

for index, info in ipairs(BannerInfo) do

	-- MAIN CARD

	local button = Create("ImageButton", {

		Size = UDim2.new(1, -16, 0, 82),

		BackgroundColor3 = Color3.fromRGB(8, 10, 14),
		BackgroundTransparency = 0.18,

		Image = "",
		ImageTransparency = 1,

		ScaleType = Enum.ScaleType.Crop,

		LayoutOrder = index,

		AutoButtonColor = false,

		ClipsDescendants = false,

		ZIndex = 4,

	}, BannerList)

	Corner(button, 8)

	--====================================================
	-- SIDE BACKGROUND
	--====================================================

	local sideBackground = Create("ImageLabel", {

		Name = "SideBannerBackground",

		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),

		BackgroundColor3 = Color3.fromRGB(8, 10, 14),
		BackgroundTransparency = 1,

		BorderSizePixel = 0,

		Image = GetSideBannerBackground(info.Key),
		ImageTransparency = 0.08,

		ScaleType = Enum.ScaleType.Crop,

		ClipsDescendants = true,

		ZIndex = 5,

	}, button)

	Corner(sideBackground, 8)

	BannerBackgrounds[info.Key] = sideBackground

	--====================================================
	-- DARK OVERLAY
	--====================================================

	local imageShade = Create("Frame", {

		Size = UDim2.fromScale(1, 1),

		BackgroundColor3 = Color3.fromRGB(5, 7, 12),
		BackgroundTransparency = 0.38,

		BorderSizePixel = 0,

		ZIndex = 6,

	}, button)

	Corner(imageShade, 8)

	BannerShades[info.Key] = imageShade

	--====================================================
	-- SIDE FOREGROUND
	-- Character / Weapon render
	--====================================================

	local sideForeground = Create("ImageLabel", {

		Name = "SideBannerForeground",

		AnchorPoint = Vector2.new(0, 1),

		Position = UDim2.new(0.22, 0, 1, 0),

		Size = UDim2.new(0.78, 0, 1, 0),

		BackgroundTransparency = 1,

		BorderSizePixel = 0,

		Image = GetSideBannerForeground(info.Key),

		ImageTransparency = 0,

		ScaleType = Enum.ScaleType.Crop,

		ClipsDescendants = false,

		-- Above the outline so the artwork crosses its edge.
		ZIndex = 8,

	}, button)

	BannerForegrounds[info.Key] = sideForeground
	--====================================================
	-- CHARACTER COLOR SHADE
	--====================================================

	local characterShade = Create("Frame", {

		Name = "CharacterColorShade",

		Size = UDim2.fromScale(1, 1),

		BackgroundColor3 = Color3.fromRGB(5, 7, 12),
		BackgroundTransparency = 0.38,

		BorderSizePixel = 0,

		ZIndex = 9,

	}, button)

	Corner(characterShade, 8)

	BannerCharacterShades[info.Key] = characterShade

	-- BLUE-VIOLET TO WHITE BANNER SHINE
	AddMovingShine(
		button,
		10,
		8,
		3.5,
		Color3.fromRGB(115, 105, 255),
		Color3.fromRGB(245, 245, 255)
	)


	--====================================================
	-- OUTLINE
	--====================================================

	local outlineFrame = Create("Frame", {

		Name = "BannerOutline",

		Size = UDim2.fromScale(1, 1),

		BackgroundTransparency = 1,

		BorderSizePixel = 0,

		ZIndex = 7,

	}, button)

	Corner(outlineFrame, 8)

	local bannerStroke = Border(
		outlineFrame,
		Colors.Muted,
		1,
		0.5
	)

	BannerStrokes[info.Key] = bannerStroke

	--====================================================
	-- CATEGORY TAG
	--====================================================

	local tagImage = Create("ImageLabel", {

		Name = "BannerCategoryTag",

		AnchorPoint = Vector2.new(0, 0),

		Position = UDim2.new(0, -13, 0, 5),

		Size = UDim2.fromOffset(88, 26),

		BackgroundTransparency = 1,

		Image = GetAsset({
			"BannerTags",
			info.TagAsset or "Event"
		}),

		ScaleType = Enum.ScaleType.Fit,

		ZIndex = 9,

	}, button)

	local tag = MakeText(
		tagImage,
		info.Category,
		9,
		Colors.White,
		Enum.Font.GothamBold
	)

	tag.Size = UDim2.fromScale(1, 1)
	tag.Position = UDim2.fromScale(0, 0)

	tag.TextXAlignment = Enum.TextXAlignment.Center
	tag.TextYAlignment = Enum.TextYAlignment.Center

	tag.ZIndex = 10

	BannerTags[info.Key] = tag

	--====================================================
	-- BANNER NAME
	--====================================================

	local bannerName = MakeText(
		button,
		info.Name,
		14,
		Colors.White,
		Enum.Font.GothamBold
	)

	bannerName.Position = UDim2.fromScale(0.04, 0.48)

	bannerName.Size = UDim2.fromScale(0.92, 0.44)

	bannerName.ZIndex = 10

	BannerNames[info.Key] = bannerName

	--====================================================
	-- REGISTER BUTTON
	--====================================================

	BannerButtons[info.Key] = button

	button.MouseButton1Click:Connect(function()

		SelectBanner(info.Key)

	end)

end

UpdateBannerCanvas()
UpdateBannerCanvas()

--========================================================
-- DATA REFRESH
--========================================================

RefreshData = function()
	local success, data = pcall(function()
		return GetData:InvokeServer()
	end)

	if not success or type(data) ~= "table" then
		warn("Could not retrieve summon data.")
		return
	end

	currentData = data
	UpdateFourStarPreview(selectedBanner, data.FourStarPools)

	UpdatePaymentUI()
	if ShopWalletTexts then
		ShopWalletTexts.Azuras.Text = FormatNumber(data.Azuras or 0)
		ShopWalletTexts.Astralitas.Text = FormatNumber(data.Astralitas or 0)
		ShopWalletTexts.Stardust.Text = FormatNumber(data.Stardust or 0)
		ShopWalletTexts.PremiumStardust.Text = FormatNumber(data.PremiumStardust or 0)
	end

	local costs = data.Costs or data.Cost or {}

	SINGLE_COST = tonumber(
		costs.Single
			or costs.SingleCost
			or data.SingleCost
	) or SINGLE_COST

	MULTI_COST = tonumber(
		costs.Multi
			or costs.MultiCost
			or data.MultiCost
	) or MULTI_COST

	Pull1Price.Text = FormatNumber(SINGLE_COST)
	Pull10Price.Text = FormatNumber(MULTI_COST)
	UpdatePaymentUI()

	-- SERVER BANNER METADATA. Featured is the live rotation key returned by SummonServer.

	local bannerData = data.Banners and data.Banners[selectedBanner]

	if bannerData then
		local featured = bannerData.Featured
		local bannerType = bannerData.Type
		local isWeapon = bannerType == "Weapon" or IsWeaponBanner(selectedBanner)
		local featuredInfo

		if featured then
			if isWeapon then
				featuredInfo = AssetCatalog.GetWeaponInfo(featured)
			else
				featuredInfo = AssetCatalog.GetCharacterInfo(featured)
			end
		end

		-- Update all visual fields from the currently selected item, not from
		-- BannerDefinitions (which only contains static fallback values).
		if featured then
			local featuredSideImage = GetFeaturedArt(selectedBanner, "SideBackground", featured)
			FeaturedPanelImage.Image = featuredSideImage
			FeaturedPanelImage.ImageTransparency = featuredSideImage ~= "" and 0 or 1
			local displayFeaturedName = featuredInfo and featuredInfo.Name or tostring(featured)
			FeaturedNameImage.Image = GetAsset({
				"FeaturedNameImages",
				tostring(featured)
			})
			-- Weapon banners inherit Element and Class from the linked character banner.
			if isWeapon then
				featuredInfo = AssetCatalog.GetFeaturedInfo(selectedBanner, featured)
			end
			FeaturedDescription.Text = tostring(featuredInfo and featuredInfo.Description or "")

			local element = tostring(featuredInfo and featuredInfo.Element or "")
			local class = tostring(featuredInfo and featuredInfo.Class or "")
			local elementAssetKey = element:gsub("^%l", string.upper)
			local classAssetKey = class:gsub("^%l", string.upper)
			FeaturedElement.Image = GetAsset({"Elements", elementAssetKey})
			FeaturedElement.Visible = FeaturedElement.Image ~= ""
			FeaturedClass.Image = GetAsset({"Classes", classAssetKey})
			FeaturedClass.Visible = FeaturedClass.Image ~= ""

			local liveBackground = GetBackgroundImage(selectedBanner, featured)
			if liveBackground ~= "" then
				BannerBackdrop.Image = liveBackground
				BannerBackdrop.ImageTransparency = 0
			else
				BannerBackdrop.Image = ""
				BannerBackdrop.ImageTransparency = 1
			end

			local selectedButton = BannerButtons[selectedBanner]
			if selectedButton then
				selectedButton.Image = GetBannerImage(selectedBanner, featured)
			end
		end
		local displayName = bannerData.DisplayName
		local featured = bannerData.Featured
		local category = bannerData.Category
		local bannerType = bannerData.Type

		if displayName and displayName ~= "" then
			Title.Text = displayName
			if BannerNames[selectedBanner] then
				BannerNames[selectedBanner].Text = displayName
			end
		end

		if category then
			local categoryName = GetCategoryName(category)
			Category.Text = categoryName

			if BannerTags[selectedBanner] then
				BannerTags[selectedBanner].Text = categoryName
			end
		end

		--========================================================
		-- REFRESH SIDE BANNER ART FROM LIVE FEATURED ITEMS
		--========================================================

		for bannerKey, liveBanner in pairs(data.Banners or {}) do

			local button = BannerButtons[bannerKey]

			if button then

				local liveBackground = GetSideBannerBackground(
					bannerKey,
					liveBanner.Featured
				)

				local liveForeground = GetSideBannerForeground(
					bannerKey,
					liveBanner.Featured
				)

				local backgroundObject = BannerBackgrounds[bannerKey]
				local foregroundObject = BannerForegrounds[bannerKey]

				if backgroundObject and liveBackground ~= "" then

					backgroundObject.Image = liveBackground

				end

				if foregroundObject then

					foregroundObject.Image = liveForeground

					foregroundObject.Visible = liveForeground ~= ""

				end

			end

		end
	else
		Timer.Text = "◷ Permanent Banner"
	end

	-- PITY COUNTERS

	local pityData = data.Pity or {}
	local fourPityData = data.FourPity or {}

	local fiveLimit = tonumber(data.PityLimit) or FIVE_STAR_PITY
	local fourLimit = tonumber(data.FourStarLimit) or FOUR_STAR_PITY

	local progressKey = GetProgressKey(selectedBanner)
	local fiveCount = tonumber(pityData[progressKey]) or 0
	local fourCount = tonumber(fourPityData[progressKey]) or 0

	FIVE_STAR_PITY = fiveLimit
	FOUR_STAR_PITY = fourLimit

	Pity5.Text = "PITY: " .. tostring(fiveCount) .. "/" .. tostring(fiveLimit)
	Pity4.Text = tostring(fourCount) .. "/" .. tostring(fourLimit)
	Pity4.Visible = false

	-- FEATURED GUARANTEE

	local guaranteeData = data.Guaranteed or data.Guarantee or {}

	local bannerConfig = SummonConfig.Banners
		and SummonConfig.Banners[selectedBanner]
	local progressKey = GetProgressKey(selectedBanner)

	if bannerConfig and bannerConfig.GuaranteeMode == "FiftyFifty" then
		if guaranteeData[progressKey] then
			Guarantee.Text = "FEATURED GUARANTEED"
			Guarantee.TextColor3 = Colors.Gold
		else
			Guarantee.Text = "50 / 50"
			Guarantee.TextColor3 = Colors.Muted
		end
	else
		Guarantee.Text = "5★ GUARANTEE"
		Guarantee.TextColor3 = Colors.Muted
	end
end

--========================================================
-- MODAL
--========================================================

local Modal = Create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.25,
	Visible = false,
	ZIndex = 50,
}, Screen)

local ModalPanel = Create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.88, 0.86),
	BackgroundColor3 = Colors.Panel,
	ZIndex = 51,
}, Modal)

Corner(ModalPanel, 12)
Border(ModalPanel, Colors.Gold, 1, 0.3)

local ModalTitle = MakeText(
	ModalPanel,
	"",
	22,
	Colors.Gold,
	Enum.Font.GothamBold
)

ModalTitle.Position = UDim2.fromScale(0.035, 0.025)
ModalTitle.Size = UDim2.fromScale(0.85, 0.075)
ModalTitle.ZIndex = 52

local Close = MakeButton(ModalPanel, "✕", Colors.Panel2)
Close.Position = UDim2.fromScale(0.94, 0.025)
Close.Size = UDim2.fromScale(0.045, 0.06)
Close.ZIndex = 52

local Scroll = Create("ScrollingFrame", {
	Position = UDim2.fromScale(0.035, 0.12),
	Size = UDim2.fromScale(0.93, 0.84),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromScale(0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 4,
	ZIndex = 52,
}, ModalPanel)

Create("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, Scroll)

local function CloseModal()
	Modal.Visible = false
end

Close.MouseButton1Click:Connect(CloseModal)

local function OpenModal(title, rows)
	Modal.Visible = true
	ModalTitle.Text = title

	for _, child in ipairs(Scroll:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	for _, row in ipairs(rows) do
		local entry = Create("Frame", {
			Size = UDim2.new(1, -8, 0, 58),
			BackgroundColor3 = Colors.Panel2,
			ZIndex = 52,
		}, Scroll)

		Corner(entry, 8)

		local label = MakeText(
			entry,
			tostring(row),
			15,
			Colors.White,
			Enum.Font.Gotham
		)

		label.Position = UDim2.fromScale(0.04, 0)
		label.Size = UDim2.fromScale(0.92, 1)
		label.ZIndex = 53
	end
end

--========================================================
-- HISTORY
--========================================================

HistoryButton.MouseButton1Click:Connect(function()
	RefreshData()

	local allHistory = currentData and currentData.HistoryByBanner or {}
	local cutoff = os.time() - (180 * 24 * 60 * 60)
	local trackerBanners = {
		{Key = "Stellar", Name = "Stellar Odyssey I"},
		{Key = "Stellar2", Name = "Stellar Odyssey II"},
		{Key = "Eternal", Name = "Eternal Odyssey"},
		{Key = "Event", Name = "Event Convene"},
		{Key = "Armament", Name = "Stellar Armament I"},
		{Key = "Armament2", Name = "Stellar Armament II"},
		{Key = "EternalArmament", Name = "Eternal Armament"},
		{Key = "EventArmament", Name = "Event Armament"},
	}

	local function GetBannerHistory(key)
		local sourceKey = (key == "Stellar" or key == "Stellar2") and "Stellar" or key
		local result = {}
		for _, item in ipairs(allHistory[sourceKey] or {}) do
			local itemBanner = tostring(item.Banner or sourceKey)
			if (key == "ALL" or itemBanner == key)
				and GetTimestamp(item) >= cutoff
				and GetTimestamp(item) > 0 then
				table.insert(result, item)
			end
		end
		table.sort(result, function(a, b)
			return GetTimestamp(a) > GetTimestamp(b)
		end)
		return result
	end

	local selectedTrackerBanner = selectedBanner
	local trackerPage = 1
	local pageSize = 10
	local fiveLimit = tonumber(currentData and currentData.PityLimit) or FIVE_STAR_PITY
	local fourLimit = tonumber(currentData and currentData.FourStarLimit) or FOUR_STAR_PITY

	Modal.Visible = true
	ModalTitle.Text = "CONVENE TRACKER"
	for _, child in ipairs(Scroll:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end

	local root = Create("Frame", {
		Name = "TrackerDashboard",
		Size = UDim2.new(1, -8, 0, 1160),
		BackgroundTransparency = 1,
		ZIndex = 53,
	}, Scroll)

	local sidebar = Create("Frame", {
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(0.255, -8, 1, 0),
		BackgroundColor3 = Color3.fromRGB(13, 15, 21),
		ZIndex = 53,
	}, root)
	Corner(sidebar, 10)
	Border(sidebar, Colors.Muted, 1, 0.78)

	local sideHeading = MakeText(sidebar, "BANNERS  /  PITY", 14, Colors.Gold, Enum.Font.GothamBold)
	sideHeading.Position = UDim2.new(0, 14, 0, 12)
	sideHeading.Size = UDim2.new(1, -28, 0, 28)
	sideHeading.ZIndex = 55

	local bannerScroll = Create("ScrollingFrame", {
		Position = UDim2.new(0, 8, 0, 48),
		Size = UDim2.new(1, -16, 1, -58),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ZIndex = 54,
	}, sidebar)
	local bannerLayout = Create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, bannerScroll)

	local content = Create("Frame", {
		Position = UDim2.new(0.255, 4, 0, 0),
		Size = UDim2.new(0.745, -4, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 53,
	}, root)

	local function MakeTrackerLabel(parent, text, size, color, font)
		local label = MakeText(parent, text, size, color, font)
		label.ZIndex = 56
		return label
	end

	local function MakeTrackerCard(parent, position, size)
		local card = Create("Frame", {
			Position = position,
			Size = size,
			BackgroundColor3 = Color3.fromRGB(17, 19, 26),
			ZIndex = 54,
		}, parent)
		Corner(card, 10)
		Border(card, Colors.Muted, 1, 0.82)
		return card
	end

	local RenderTrackerContent

	local function BuildBannerButtons()
		for _, info in ipairs(trackerBanners) do
			local progressKey = GetProgressKey(info.Key)
			local five = tonumber(currentData and currentData.Pity and currentData.Pity[progressKey]) or 0
			local four = tonumber(currentData and currentData.FourPity and currentData.FourPity[progressKey]) or 0
			local featured = GetFeaturedItem(info.Key)
			local art = GetSideBannerBackground(info.Key, featured)
			local button = Create("ImageButton", {
				Name = "TrackerBanner_" .. info.Key,
				Size = UDim2.new(1, -4, 0, 106),
				BackgroundColor3 = Color3.fromRGB(25, 27, 35),
				BackgroundTransparency = 0,
				Image = art,
				ImageTransparency = art ~= "" and 0.38 or 1,
				ScaleType = Enum.ScaleType.Crop,
				AutoButtonColor = false,
				LayoutOrder = table.find(trackerBanners, info) or 1,
				ZIndex = 55,
			}, bannerScroll)
			Corner(button, 8)
			local shade = Create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.fromRGB(5, 7, 12),
				BackgroundTransparency = 0.25,
				ZIndex = 56,
			}, button)
			Corner(shade, 8)
			local name = MakeTrackerLabel(button, info.Name, 12, Colors.White, Enum.Font.GothamBold)
			name.Position = UDim2.new(0, 10, 0, 7)
			name.Size = UDim2.new(1, -20, 0, 22)
			local p5 = MakeTrackerLabel(button, string.format("5★  %d/%d", five, fiveLimit), 15, Colors.Gold, Enum.Font.GothamBold)
			p5.Position = UDim2.new(0, 10, 0, 35)
			p5.Size = UDim2.new(0.55, 0, 0, 22)
			local p4 = MakeTrackerLabel(button, string.format("4★  %d/%d", four, fourLimit), 13, Colors.Purple, Enum.Font.GothamBold)
			p4.Position = UDim2.new(0, 10, 0, 62)
			p4.Size = UDim2.new(0.55, 0, 0, 20)
			local count = #GetBannerHistory(info.Key)
			local total = MakeTrackerLabel(button, tostring(count) .. " pulls", 10, Colors.Muted, Enum.Font.Gotham)
			total.Position = UDim2.new(0, 10, 1, -20)
			total.Size = UDim2.new(0.6, 0, 0, 14)
			local stroke = Border(button, selectedTrackerBanner == info.Key and Colors.Gold or Colors.Muted, selectedTrackerBanner == info.Key and 2 or 1, selectedTrackerBanner == info.Key and 0.05 or 0.8)
			button.MouseButton1Click:Connect(function()
				selectedTrackerBanner = info.Key
				trackerPage = 1
				for _, child in ipairs(bannerScroll:GetChildren()) do
					if child:IsA("ImageButton") then
						local line = child:FindFirstChildOfClass("UIStroke")
						if line then
							line.Color = child.Name == "TrackerBanner_" .. selectedTrackerBanner and Colors.Gold or Colors.Muted
							line.Thickness = child.Name == "TrackerBanner_" .. selectedTrackerBanner and 2 or 1
							line.Transparency = child.Name == "TrackerBanner_" .. selectedTrackerBanner and 0.05 or 0.8
						end
					end
				end
				RenderTrackerContent()
			end)
		end
	end

	RenderTrackerContent = function()
		for _, child in ipairs(content:GetChildren()) do child:Destroy() end
		local entries = GetBannerHistory(selectedTrackerBanner)
		local bannerInfo = nil
		for _, info in ipairs(trackerBanners) do
			if info.Key == selectedTrackerBanner then bannerInfo = info break end
		end
		local title = bannerInfo and bannerInfo.Name or "All Banners"
		local featured = bannerInfo and GetFeaturedItem(selectedTrackerBanner) or nil
		local featuredInfo = bannerInfo and GetFeaturedInfo(selectedTrackerBanner, featured) or nil
		local featuredName = featuredInfo and (featuredInfo.Name or featured) or (featured or "All Convene History")
		local hero = MakeTrackerCard(content, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 188))
		local heroArt = bannerInfo and GetBackgroundImage(selectedTrackerBanner, featured) or ""
		local heroImage = Create("ImageLabel", {
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = heroArt,
			ImageTransparency = heroArt ~= "" and 0.2 or 1,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 54,
		}, hero)
		Corner(heroImage, 10)
		local heroShade = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(5, 7, 13),
			BackgroundTransparency = 0.28,
			ZIndex = 55,
		}, hero)
		Corner(heroShade, 10)
		local eyebrow = MakeTrackerLabel(hero, "STELLAR ODYSSEY  /  CONVENE RECORD", 10, Colors.Gold, Enum.Font.GothamBold)
		eyebrow.Position = UDim2.new(0, 18, 0, 15)
		eyebrow.Size = UDim2.new(0.7, 0, 0, 18)
		local heroTitle = MakeTrackerLabel(hero, title, 24, Colors.White, Enum.Font.GothamBold)
		heroTitle.Position = UDim2.new(0, 18, 0, 39)
		heroTitle.Size = UDim2.new(0.72, 0, 0, 34)
		local heroSub = MakeTrackerLabel(hero, bannerInfo and ("CURRENT FEATURED  •  " .. tostring(featuredName)) or "All banners combined", 12, Colors.Muted, Enum.Font.Gotham)
		heroSub.Position = UDim2.new(0, 18, 0, 78)
		heroSub.Size = UDim2.new(0.72, 0, 0, 22)
		if bannerInfo then
			local featuredArt = GetFeaturedArt(selectedTrackerBanner, "SideForeground", featured)
			if featuredArt == "" then featuredArt = GetFeaturedArt(selectedTrackerBanner, "Banner", featured) end
			local portrait = Create("ImageLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.new(0.34, 0, 0.98, 0),
				BackgroundTransparency = 1,
				Image = featuredArt,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 57,
			}, hero)
		end

		local total = #entries
		local fiveCount, fourCount, wins, losses, guaranteed = 0, 0, 0, 0, 0
		local fivePities, fourPities = {}, {}
		for _, item in ipairs(entries) do
			local rarity = tonumber(item.Rarity) or 3
			if rarity >= 5 then
				fiveCount += 1
				local p = tonumber(item.FiveStarPity or item.PityCount or item.PityAtPull or item.Pity)
				if p then table.insert(fivePities, p) end
				local outcome = string.upper(tostring(item.FiveStarOutcome or item.FiftyFifty or ""))
				if outcome == "WON" then wins += 1
				elseif outcome == "LOST" then losses += 1
				elseif outcome == "GUARANTEED" or outcome == "DIRECT" then guaranteed += 1 end
			elseif rarity == 4 then
				fourCount += 1
				local p = tonumber(item.FourStarPity or item.FourPityCount or item.FourPityAtPull or item.FourPity)
				if p then table.insert(fourPities, p) end
			end
		end
		local function Average(values)
			if #values == 0 then return 0 end
			local sum = 0
			for _, v in ipairs(values) do sum += v end
			return sum / #values
		end
		local stats = {
			{"TOTAL PULLS", tostring(total), "Last 180 days", Colors.White},
			{"5★ OBTAINED", tostring(fiveCount), total > 0 and string.format("%.2f%% of pulls", fiveCount / total * 100) or "No data", Colors.Gold},
			{"4★ OBTAINED", tostring(fourCount), total > 0 and string.format("%.2f%% of pulls", fourCount / total * 100) or "No data", Colors.Purple},
			{"50/50 RECORD", tostring(wins) .. "W / " .. tostring(losses) .. "L", tostring(guaranteed) .. " guaranteed", Colors.Gold},
		}
		for i, stat in ipairs(stats) do
			local x = (i - 1) * 0.25
			local card = MakeTrackerCard(content, UDim2.new(x, i == 1 and 0 or 6, 0, 200), UDim2.new(0.25, -7, 0, 94))
			local heading = MakeTrackerLabel(card, stat[1], 10, Colors.Muted, Enum.Font.GothamBold)
			heading.Position = UDim2.new(0, 10, 0, 9)
			heading.Size = UDim2.new(1, -20, 0, 17)
			local value = MakeTrackerLabel(card, stat[2], 20, stat[4], Enum.Font.GothamBold)
			value.Position = UDim2.new(0, 10, 0, 29)
			value.Size = UDim2.new(1, -20, 0, 28)
			local detail = MakeTrackerLabel(card, stat[3], 9, Colors.Muted, Enum.Font.Gotham)
			detail.Position = UDim2.new(0, 10, 0, 65)
			detail.Size = UDim2.new(1, -20, 0, 18)
		end

		local luck = MakeTrackerCard(content, UDim2.new(0, 0, 0, 304), UDim2.new(1, 0, 0, 74))
		local luckTitle = MakeTrackerLabel(luck, "LUCK PROFILE", 11, Colors.Gold, Enum.Font.GothamBold)
		luckTitle.Position = UDim2.new(0, 14, 0, 8)
		luckTitle.Size = UDim2.new(0.2, 0, 0, 18)
		local function MinMax(values, wantMin)
			if #values == 0 then return 0 end
			local result = values[1]
			for _, value in ipairs(values) do
				result = wantMin and math.min(result, value) or math.max(result, value)
			end
			return result
		end
		local luckBody = MakeTrackerLabel(luck,
			"5★ AVG " .. string.format("%.1f", Average(fivePities))
			.. "  •  BEST " .. tostring(MinMax(fivePities, true))
			.. "  •  WORST " .. tostring(MinMax(fivePities, false))
			.. "     |     4★ AVG " .. string.format("%.1f", Average(fourPities))
			.. "  •  BEST " .. tostring(MinMax(fourPities, true))
			.. "  •  WORST " .. tostring(MinMax(fourPities, false)),
			11, Colors.White, Enum.Font.GothamBold)
		luckBody.Position = UDim2.new(0, 14, 0, 29)
		luckBody.Size = UDim2.new(1, -28, 0, 30)

		local recentCard = MakeTrackerCard(content, UDim2.new(0, 0, 0, 390), UDim2.new(1, 0, 0, 172))
		local recentTitle = MakeTrackerLabel(recentCard, "RECENT 5★ / 4★ OBTAINED", 14, Colors.White, Enum.Font.GothamBold)
		recentTitle.Position = UDim2.new(0, 15, 0, 12)
		recentTitle.Size = UDim2.new(0.7, 0, 0, 22)
		local recent = {}
		for _, item in ipairs(entries) do
			if (tonumber(item.Rarity) or 3) >= 4 then table.insert(recent, item) end
			if #recent >= 10 then break end
		end
		if #recent == 0 then
			local none = MakeTrackerLabel(recentCard, "No 4★ or 5★ obtained in this banner yet.", 12, Colors.Muted, Enum.Font.Gotham)
			none.Position = UDim2.new(0, 15, 0, 55)
			none.Size = UDim2.new(1, -30, 0, 30)
		else
			for i, item in ipairs(recent) do
				local rarity = tonumber(item.Rarity) or 4
				local itemName = tostring(item.Name or item.Item or "Unknown")
				local itemType = tostring(item.Type or "")
				local art = itemType == "Weapon" and GetWeaponArt(itemName, "Icon") or GetCharacterArt(itemName, "Icon")
				if art == "" then art = itemType == "Weapon" and GetWeaponArt(itemName, "Portrait") or GetCharacterArt(itemName, "Portrait") end
				local tile = Create("Frame", {
					Position = UDim2.new(0, 14 + (i - 1) * 65, 0, 48),
					Size = UDim2.fromOffset(56, 108),
					BackgroundColor3 = Color3.fromRGB(27, 29, 38),
					ZIndex = 55,
				}, recentCard)
				Corner(tile, 7)
				local icon = Create("ImageLabel", {
					Position = UDim2.new(0.1, 0, 0.04, 0),
					Size = UDim2.new(0.8, 0, 0, 58),
					BackgroundTransparency = 1,
					Image = art,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 56,
				}, tile)
				local rarityLabel = MakeTrackerLabel(tile, tostring(rarity) .. "★", 11, rarity == 5 and Colors.Gold or Colors.Purple, Enum.Font.GothamBold)
				rarityLabel.Position = UDim2.new(0, 2, 0, 64)
				rarityLabel.Size = UDim2.new(1, -4, 0, 16)
				rarityLabel.TextXAlignment = Enum.TextXAlignment.Center
				local pity = tonumber(rarity == 5 and (item.PityCount or item.PityAtPull or item.Pity) or (item.FourPityCount or item.FourPityAtPull or item.FourPity)) or 0
				local pityLabel = MakeTrackerLabel(tile, "Pity " .. tostring(pity), 9, Colors.Muted, Enum.Font.Gotham)
				pityLabel.Position = UDim2.new(0, 2, 0, 82)
				pityLabel.Size = UDim2.new(1, -4, 0, 16)
				pityLabel.TextXAlignment = Enum.TextXAlignment.Center
				local itemLabel = MakeTrackerLabel(tile, itemName, 8, Colors.White, Enum.Font.Gotham)
				itemLabel.Position = UDim2.new(0, 2, 0, 96)
				itemLabel.Size = UDim2.new(1, -4, 0, 10)
				itemLabel.TextXAlignment = Enum.TextXAlignment.Center
				itemLabel.TextTruncate = Enum.TextTruncate.AtEnd
			end
		end

		local history = MakeTrackerCard(content, UDim2.new(0, 0, 0, 576), UDim2.new(1, 0, 0, 548))
		local historyTitle = MakeTrackerLabel(history, "PULL HISTORY", 16, Colors.White, Enum.Font.GothamBold)
		historyTitle.Position = UDim2.new(0, 15, 0, 12)
		historyTitle.Size = UDim2.new(0.65, 0, 0, 24)
		local countLabel = MakeTrackerLabel(history, tostring(total) .. " recorded pulls", 10, Colors.Muted, Enum.Font.Gotham)
		countLabel.Position = UDim2.new(0.68, 0, 0, 14)
		countLabel.Size = UDim2.new(0.28, 0, 0, 20)
		countLabel.TextXAlignment = Enum.TextXAlignment.Right

		local header = Create("Frame", {
			Position = UDim2.new(0, 12, 0, 48),
			Size = UDim2.new(1, -24, 0, 30),
			BackgroundColor3 = Color3.fromRGB(27, 29, 38),
			ZIndex = 55,
		}, history)
		Corner(header, 5)
		for _, col in ipairs({{"PULL",0.02,0.12},{"ITEM",0.16,0.42},{"PITY",0.63,0.15},{"DATE",0.79,0.19}}) do
			local label = MakeTrackerLabel(header, col[1], 10, Colors.Muted, Enum.Font.GothamBold)
			label.Position = UDim2.new(col[2], 0, 0, 0)
			label.Size = UDim2.new(col[3], 0, 1, 0)
		end
		local maxPage = math.max(1, math.ceil(total / pageSize))
		trackerPage = math.clamp(trackerPage, 1, maxPage)
		local first = (trackerPage - 1) * pageSize + 1
		local last = math.min(trackerPage * pageSize, total)
		for i = first, last do
			local item = entries[i]
			local rarity = tonumber(item.Rarity) or 3
			local row = Create("Frame", {
				Position = UDim2.new(0, 12, 0, 84 + (i - first) * 40),
				Size = UDim2.new(1, -24, 0, 36),
				BackgroundColor3 = i % 2 == 0 and Color3.fromRGB(22, 24, 32) or Color3.fromRGB(17, 19, 26),
				ZIndex = 55,
			}, history)
			Corner(row, 4)
			local stripe = Create("Frame", {
				Size = UDim2.new(0, 3, 1, 0),
				BackgroundColor3 = RarityColors[rarity] or Colors.Blue,
				ZIndex = 56,
			}, row)
			local values = {
				{tostring(i), 0.02, 0.12, Colors.Muted},
				{tostring(item.Name or item.Item or "Unknown"), 0.16, 0.42, Colors.White},
				{GetPityDescription(item), 0.63, 0.15, rarity >= 5 and Colors.Gold or Colors.Purple},
				{os.date("%Y-%m-%d %H:%M", GetTimestamp(item)), 0.79, 0.19, Colors.Muted},
			}
			for _, col in ipairs(values) do
				local label = MakeTrackerLabel(row, col[1], 10, col[4], Enum.Font.Gotham)
				label.Position = UDim2.new(col[2], 0, 0, 0)
				label.Size = UDim2.new(col[3], 0, 1, 0)
				label.TextTruncate = Enum.TextTruncate.AtEnd
			end
		end
		local previous = MakeButton(history, "‹  PREVIOUS", Colors.Panel2)
		previous.Position = UDim2.new(0, 14, 1, -43)
		previous.Size = UDim2.new(0, 125, 0, 30)
		previous.ZIndex = 57
		local pageLabel = MakeTrackerLabel(history, "PAGE " .. tostring(trackerPage) .. " / " .. tostring(maxPage), 11, Colors.Muted, Enum.Font.GothamBold)
		pageLabel.AnchorPoint = Vector2.new(0.5, 0)
		pageLabel.Position = UDim2.new(0.5, 0, 1, -42)
		pageLabel.Size = UDim2.new(0, 140, 0, 28)
		pageLabel.TextXAlignment = Enum.TextXAlignment.Center
		local nextButton = MakeButton(history, "NEXT  ›", Colors.Panel2)
		nextButton.AnchorPoint = Vector2.new(1, 0)
		nextButton.Position = UDim2.new(1, -14, 1, -43)
		nextButton.Size = UDim2.new(0, 125, 0, 30)
		nextButton.ZIndex = 57
		previous.MouseButton1Click:Connect(function()
			if trackerPage > 1 then trackerPage -= 1; RenderTrackerContent() end
		end)
		nextButton.MouseButton1Click:Connect(function()
			if trackerPage < maxPage then trackerPage += 1; RenderTrackerContent() end
		end)
	end

	BuildBannerButtons()
	RenderTrackerContent()
end)

--========================================================
-- GACHA SYSTEM / CHARACTER INFORMATION
--========================================================

RatesButton.MouseButton1Click:Connect(function()
	RefreshData()

	local rates = currentData and currentData.Rates or {}
	local fiveRate = GetRateValue(rates, "FiveStar", FIVE_STAR_RATE)
	local fourRate = GetRateValue(rates, "FourStar", FOUR_STAR_RATE)
	local threeRate = GetRateValue(rates, "ThreeStar", THREE_STAR_RATE)

	local pityLimit = tonumber(currentData and currentData.PityLimit) or FIVE_STAR_PITY
	local fourLimit = tonumber(currentData and currentData.FourStarLimit) or FOUR_STAR_PITY
	local softPity = tonumber(currentData and currentData.SoftPityStart) or SOFT_PITY_START
	local pityData = currentData and currentData.Pity or {}
	local fourPityData = currentData and currentData.FourPity or {}
	local guaranteeData = currentData and (currentData.Guaranteed or currentData.Guarantee) or {}
	local progressKey = GetProgressKey(selectedBanner)
	local five = tonumber(pityData[progressKey]) or 0
	local four = tonumber(fourPityData[progressKey]) or 0
	local selectedConfig = SummonConfig.Banners and SummonConfig.Banners[selectedBanner]

	local rows = {
		"STELLAR ODYSSEY  /  GACHA SYSTEM",
		"",
		"SUMMON COST",
		"1 Convene: " .. FormatNumber(SINGLE_COST) .. " " .. GetSelectedCurrencyKey(),
		"10 Convenes: " .. FormatNumber(MULTI_COST) .. " " .. GetSelectedCurrencyKey(),
		"Matching tickets can also be used: 1 ticket per summon or 10 for a multi.",
		"",
		"BASE RATES",
		"5-Star: " .. FormatPercent(fiveRate),
		"4-Star: " .. FormatPercent(fourRate),
		"3-Star: " .. FormatPercent(threeRate),
		"",
		"CURRENT BANNER PROGRESS  /  " .. tostring(selectedBanner),
		"5-Star pity: " .. tostring(five) .. " / " .. tostring(pityLimit),
		"Remaining until hard pity: " .. tostring(math.max(0, pityLimit - five)),
		"Soft pity begins at summon " .. tostring(softPity) .. ".",
		"4-Star pity: " .. tostring(four) .. " / " .. tostring(fourLimit),
		"At least one 4-Star or higher is guaranteed every " .. tostring(fourLimit) .. " summons.",
		"",
		"FEATURED GUARANTEE",
	}

	if selectedConfig and selectedConfig.GuaranteeMode == "FiftyFifty" then
		if guaranteeData[progressKey] then
			table.insert(rows, "Your next 5-Star is guaranteed to be the featured item.")
		else
			table.insert(rows, "Your next 5-Star has a 50/50 chance to be the featured item.")
		end
		table.insert(rows, "If you lose the 50/50, your next 5-Star is guaranteed featured.")
	else
		table.insert(rows, "This banner uses its direct / independent featured reward rules.")
	end

	table.insert(rows, "")
	table.insert(rows, "Stellar Odyssey I and II share character pity. Weapon banners use their own pity.")
	table.insert(rows, "Permanent and event banners keep independent progress.")
	OpenModal("GACHA SYSTEM", rows)
end)

local characterInfoOverlay

local function OpenCharacterInformation()
	RefreshData()

	if characterInfoOverlay then
		characterInfoOverlay:Destroy()
		characterInfoOverlay = nil
	end

	local bannerData = currentData and currentData.Banners and currentData.Banners[selectedBanner]
	local featured = bannerData and bannerData.Featured
	local fourStarPool = currentData and currentData.FourStarPools
		and currentData.FourStarPools[selectedBanner] or {}

	local characterKeys = {}
	if featured and AssetCatalog.GetCharacterInfo(featured) then
		table.insert(characterKeys, featured)
	end
	for _, key in ipairs(fourStarPool) do
		if AssetCatalog.GetCharacterInfo(key) then
			table.insert(characterKeys, key)
		end
	end

	characterInfoOverlay = Create("Frame", {
		Name = "CharacterInformationOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(4, 7, 13),
		BackgroundTransparency = 0.08,
		ZIndex = 100,
	}, Screen)
	Corner(characterInfoOverlay, 12)

	local panel = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.72, 0.72),
		BackgroundColor3 = Colors.Panel,
		ZIndex = 101,
	}, characterInfoOverlay)
	Corner(panel, 14)
	Border(panel, Colors.Gold, 1, 0.35)

	local heading = MakeText(panel, "CHARACTER INFORMATION", 23, Colors.White, Enum.Font.GothamBold)
	heading.Position = UDim2.fromScale(0.04, 0.035)
	heading.Size = UDim2.fromScale(0.78, 0.08)
	heading.ZIndex = 102

	local bannerTitle = MakeText(panel, tostring(bannerData and bannerData.DisplayName or selectedBanner), 12, Colors.Gold, Enum.Font.GothamMedium)
	bannerTitle.Position = UDim2.fromScale(0.045, 0.115)
	bannerTitle.Size = UDim2.fromScale(0.75, 0.05)
	bannerTitle.ZIndex = 102

	local closeInfo = MakeButton(panel, "×", Colors.Panel2)
	closeInfo.Position = UDim2.new(1, -52, 0, 14)
	closeInfo.Size = UDim2.fromOffset(38, 38)
	closeInfo.ZIndex = 103
	closeInfo.MouseButton1Click:Connect(function()
		if characterInfoOverlay then
			characterInfoOverlay:Destroy()
			characterInfoOverlay = nil
		end
	end)

	local list = Create("ScrollingFrame", {
		Name = "FeaturedCharacters",
		Position = UDim2.fromScale(0.035, 0.20),
		Size = UDim2.fromScale(0.93, 0.75),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = Colors.Gold,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 102,
	}, panel)

	Create("UIGridLayout", {
		CellSize = UDim2.new(0, 190, 0, 230),
		CellPadding = UDim2.fromOffset(12, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)

	if #characterKeys == 0 then
		local empty = MakeText(list, "No featured character data is available for this banner.", 14, Colors.Muted, Enum.Font.Gotham)
		empty.Size = UDim2.new(1, -20, 0, 45)
		empty.ZIndex = 103
	end

	for index, characterKey in ipairs(characterKeys) do
		local info = AssetCatalog.GetCharacterInfo(characterKey)
		local art = AssetCatalog.GetCharacterArt(characterKey, "Portrait")
		if art == "" then art = AssetCatalog.GetCharacterArt(characterKey, "Banner") end

		local card = Create("TextButton", {
			Name = characterKey,
			BackgroundColor3 = Colors.Panel2,
			Text = "",
			AutoButtonColor = true,
			LayoutOrder = index,
			ZIndex = 103,
		}, list)
		Corner(card, 10)
		Border(card, (info.Rarity or 0) == 5 and Colors.Gold or Colors.Purple, 1, 0.15)

		local image = Create("ImageLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.05, 0.035),
			Size = UDim2.fromScale(0.90, 0.73),
			Image = art,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 104,
		}, card)

		local name = MakeText(card, info.Name or characterKey, 14, Colors.White, Enum.Font.GothamBold)
		name.Position = UDim2.fromScale(0.06, 0.77)
		name.Size = UDim2.fromScale(0.88, 0.10)
		name.TextXAlignment = Enum.TextXAlignment.Center
		name.ZIndex = 104

		local meta = MakeText(card, tostring(info.Rarity or "?") .. "★  •  " .. tostring(info.Element or "Unknown"), 11, Colors.Gold, Enum.Font.GothamMedium)
		meta.Position = UDim2.fromScale(0.06, 0.88)
		meta.Size = UDim2.fromScale(0.88, 0.08)
		meta.TextXAlignment = Enum.TextXAlignment.Center
		meta.ZIndex = 104

		card.MouseButton1Click:Connect(function()
			if characterInfoOverlay then
				characterInfoOverlay:Destroy()
				characterInfoOverlay = nil
			end
			Screen.Visible = false
			UIController.ShowCharacter(characterKey)
		end)
	end
end

PityButton.MouseButton1Click:Connect(OpenCharacterInformation)

--========================================================
-- REVEAL SYSTEM
--========================================================

local Reveal = Create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(5, 7, 12),
	Visible = false,
	ZIndex = 100,
}, Screen)

Create("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(5, 8, 15)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(25, 35, 55)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 8, 15)),
	}),
	Rotation = 45,
}, Reveal)

local Flash = Create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Colors.White,
	BackgroundTransparency = 1,
	ZIndex = 101,
}, Reveal)

local RevealTitle = MakeText(Reveal, "", 28, Colors.Gold, Enum.Font.GothamBold)
RevealTitle.AnchorPoint = Vector2.new(0.5, 0.5)
RevealTitle.Position = UDim2.fromScale(0.5, 0.25)
RevealTitle.Size = UDim2.fromScale(0.8, 0.1)
RevealTitle.TextXAlignment = Enum.TextXAlignment.Center
RevealTitle.ZIndex = 105

local RevealRarity = MakeText(Reveal, "", 32, Colors.Gold, Enum.Font.GothamBold)
RevealRarity.AnchorPoint = Vector2.new(0.5, 0.5)
RevealRarity.Position = UDim2.fromScale(0.5, 0.42)
RevealRarity.Size = UDim2.fromScale(0.8, 0.1)
RevealRarity.TextXAlignment = Enum.TextXAlignment.Center
RevealRarity.ZIndex = 105

local RevealName = MakeText(Reveal, "", 42, Colors.White, Enum.Font.GothamBold)
RevealName.AnchorPoint = Vector2.new(0.5, 0.5)
RevealName.Position = UDim2.fromScale(0.5, 0.55)
RevealName.Size = UDim2.fromScale(0.8, 0.12)
RevealName.TextXAlignment = Enum.TextXAlignment.Center
RevealName.ZIndex = 105

local Stars = MakeText(Reveal, "", 30, Colors.Gold, Enum.Font.GothamBold)
Stars.AnchorPoint = Vector2.new(0.5, 0.5)
Stars.Position = UDim2.fromScale(0.5, 0.65)
Stars.Size = UDim2.fromScale(0.8, 0.1)
Stars.TextXAlignment = Enum.TextXAlignment.Center
Stars.ZIndex = 105

local Hint = MakeText(Reveal, "", 18, Colors.Muted, Enum.Font.Gotham)
Hint.AnchorPoint = Vector2.new(0.5, 0.5)
Hint.Position = UDim2.fromScale(0.5, 0.83)
Hint.Size = UDim2.fromScale(0.8, 0.08)
Hint.TextXAlignment = Enum.TextXAlignment.Center
Hint.ZIndex = 105

local Skip = MakeButton(Reveal, "SKIP", Colors.Panel2)
Skip.AnchorPoint = Vector2.new(1, 1)
Skip.Position = UDim2.fromScale(0.97, 0.96)
Skip.Size = UDim2.fromScale(0.12, 0.07)
Skip.ZIndex = 110
Skip.Visible = false

local ClickArea = Create("TextButton", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "",
	ZIndex = 104,
}, Reveal)

ClickArea.Visible = false

--========================================================
-- REVEAL VARIABLES
--========================================================

local results = {}
local index = 0
local revealActive = false
local skipRequested = false

--========================================================
-- CLOSE SUMMON
--========================================================

local CloseSummon = Create("ImageButton", {
	Name = "CloseSummon",
	AnchorPoint = Vector2.new(1, 0.5),

	Position = UDim2.new(0.985, 0, 0.0625, 0),

	Size = UDim2.fromOffset(34, 34),
	BackgroundTransparency = 1,
	Image = GetAsset({"UI", "Close"}),
	ScaleType = Enum.ScaleType.Fit,
	AutoButtonColor = false,
	ZIndex = 20,
}, MainBanner)



--========================================================
-- CLOSE BUTTON HOVER ANIMATION
--========================================================

local CloseNormalSize = UDim2.fromOffset(34, 34)

local CloseHoverSize = UDim2.fromOffset(38, 38)

CloseSummon.MouseEnter:Connect(function()

	TweenService:Create(
		CloseSummon,

		TweenInfo.new(
			0.18,
			Enum.EasingStyle.Back,
			Enum.EasingDirection.Out
		),

		{
			Size = CloseHoverSize,
			Rotation = 0,
		}

	):Play()

end)

CloseSummon.MouseLeave:Connect(function()

	TweenService:Create(
		CloseSummon,

		TweenInfo.new(
			0.16,
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		),

		{
			Size = CloseNormalSize,
			Rotation = 0,
		}

	):Play()

end)

CloseSummon.MouseButton1Click:Connect(function()
	if summonBusy or revealActive then
		return
	end

	Modal.Visible = false

	if Shop then
		Shop.Visible = false
	end

	Screen.Visible = false
	UIController.SummonClosed:Fire("User")
end)

UIController.CloseSummon.Event:Connect(function()
	Modal.Visible = false
	if Shop then Shop.Visible = false end
	Reveal.Visible = false
	Screen.Visible = false
end)

--========================================================
-- ITEM EXCHANGE / SHOP
--========================================================

Shop = Create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(12, 14, 18),
	Visible = false,
	ZIndex = 70,
}, Screen)

local ShopTop = Create("Frame", {
	Size = UDim2.new(1, 0, 0, 64),
	BackgroundColor3 = Color3.fromRGB(20, 23, 29),
	BorderSizePixel = 0,
	ZIndex = 71,
}, Shop)

local ShopHeading = MakeText(
	ShopTop,
	"✧  STELLAR EXCHANGE",
	23,
	Colors.White,
	Enum.Font.GothamBold
)

ShopHeading.Position = UDim2.new(0, 24, 0, 0)
ShopHeading.Size = UDim2.new(0.28, 0, 1, 0)
ShopHeading.ZIndex = 72

-- Shop wallet: currencies only (tickets are not shop currencies).
ShopWalletTexts = {}
local shopWalletDefinitions = {
	{Key = "Azuras", Label = "Azuras"},
	{Key = "Astralitas", Label = "Astralitas"},
	{Key = "Stardust", Label = "Stardust"},
	{Key = "PremiumStardust", Label = "Premium Stardust"},
}
for index, definition in ipairs(shopWalletDefinitions) do
	local wallet = Create("Frame", {
		Name = definition.Key .. "ShopWallet",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, - (92 + (index - 1) * 174), 0.5, 0),
		Size = UDim2.new(0, 158, 0, 42),
		BackgroundColor3 = Color3.fromRGB(10, 12, 17),
		BackgroundTransparency = 0.2,
		ZIndex = 72,
	}, ShopTop)
	Corner(wallet, 12)
	Border(wallet, Colors.Muted, 1, 0.7)
	local icon = Create("ImageLabel", {
		BackgroundTransparency = 1,
		Image = GetAsset({"Currency", definition.Key}),
		ScaleType = Enum.ScaleType.Fit,
		Position = UDim2.new(0, 7, 0, 6),
		Size = UDim2.new(0, 30, 0, 30),
		ZIndex = 73,
	}, wallet)
	local amount = MakeText(wallet,
		FormatNumber(currentData and currentData[definition.Key] or 0),
		14, Colors.White, Enum.Font.GothamBold)
	amount.Position = UDim2.new(0, 40, 0, 0)
	amount.Size = UDim2.new(1, -45, 1, 0)
	amount.TextXAlignment = Enum.TextXAlignment.Right
	amount.ZIndex = 73
	ShopWalletTexts[definition.Key] = amount
end

local ShopClose = MakeButton(ShopTop, "✕", Colors.Panel2)
ShopClose.AnchorPoint = Vector2.new(1, 0.5)
ShopClose.Position = UDim2.new(1, -20, 0.5, 0)
ShopClose.Size = UDim2.new(0, 42, 0, 42)
ShopClose.ZIndex = 73

local ShopSidebar = Create("Frame", {
	Position = UDim2.new(0, 0, 0, 64),
	Size = UDim2.new(0, 190, 1, -64),
	BackgroundColor3 = Color3.fromRGB(17, 20, 25),
	BorderSizePixel = 0,
	ZIndex = 71,
}, Shop)

local ShopContent = Create("Frame", {
	Position = UDim2.new(0, 190, 0, 64),
	Size = UDim2.new(1, -190, 1, -64),
	BackgroundTransparency = 1,
	ZIndex = 71,
}, Shop)

local ShopTabs = Create("Frame", {
	Position = UDim2.new(0, 20, 0, 14),
	Size = UDim2.new(1, -40, 0, 48),
	BackgroundTransparency = 1,
	ZIndex = 72,
}, ShopContent)

local ShopGrid = Create("ScrollingFrame", {
	Position = UDim2.new(0, 20, 0, 78),
	Size = UDim2.new(1, -40, 1, -95),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 5,
	ZIndex = 72,
}, ShopContent)

local shopCategories = {
	"Recommended",
	"Bundles",
	"Item Exchange",
	"Purchase",
	"Points Shop",
}

local shopTabs = {
	"Stardust Exchange",
	"Ticket Exchange",
	"Limited Exchange",
}

local selectedShopCategory = "Item Exchange"
local selectedShopTab = shopTabs[1]

local shopCategoryButtons = {}
local shopTabButtons = {}

Create("UIGridLayout", {
	CellSize = UDim2.new(0, 205, 0, 245),
	CellPadding = UDim2.new(0, 14, 0, 14),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, ShopGrid)

local function BuildShopCards()
	for _, child in ipairs(ShopGrid:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	local products = {
		"Featured Exchange Item",
		"Character Exchange",
		"Resource Bundle",
		"Growth Materials",
		"Convene Supplies",
		"Ascension Materials",
	}

	for i, name in ipairs(products) do
		local card = Create("Frame", {
			BackgroundColor3 = Color3.fromRGB(31, 35, 43),
			LayoutOrder = i,
			ZIndex = 73,
		}, ShopGrid)

		Corner(card, 10)
		Border(card, Color3.fromRGB(110, 120, 140), 1, 0.55)

		local art = Create("Frame", {
			Position = UDim2.new(0, 8, 0, 8),
			Size = UDim2.new(1, -16, 0, 135),
			BackgroundColor3 = Color3.fromRGB(46, 52, 65),
			ZIndex = 74,
		}, card)

		Corner(art, 8)

		local symbol = MakeText(art, "✧", 54, Colors.Purple, Enum.Font.GothamBold)
		symbol.Size = UDim2.fromScale(1, 1)
		symbol.TextXAlignment = Enum.TextXAlignment.Center
		symbol.ZIndex = 75

		local tag = MakeText(card, "LIMITED EXCHANGE", 11, Colors.Gold, Enum.Font.GothamBold)
		tag.Position = UDim2.new(0, 12, 0, 150)
		tag.Size = UDim2.new(1, -24, 0, 20)
		tag.ZIndex = 75

		local title = MakeText(card, name, 16, Colors.White, Enum.Font.GothamBold)
		title.Position = UDim2.new(0, 12, 0, 173)
		title.Size = UDim2.new(1, -24, 0, 28)
		title.ZIndex = 75

		local stock = MakeText(card, "Inventory: —", 12, Colors.Muted, Enum.Font.Gotham)
		stock.Position = UDim2.new(0, 12, 0, 199)
		stock.Size = UDim2.new(1, -24, 0, 18)
		stock.ZIndex = 75

		local buy = MakeButton(card, "COMING SOON", Color3.fromRGB(220, 220, 228))
		buy.Position = UDim2.new(0, 8, 1, -34)
		buy.Size = UDim2.new(1, -16, 0, 28)
		buy.TextColor3 = Color3.fromRGB(35, 38, 45)
		buy.TextSize = 12
		buy.ZIndex = 75
		buy.Active = false
	end
end

local function SelectShopCategory(category)
	selectedShopCategory = category

	for name, button in pairs(shopCategoryButtons) do
		button.BackgroundColor3 =
			name == category
			and Color3.fromRGB(75, 83, 66)
			or Color3.fromRGB(17, 20, 25)

		button.TextColor3 =
			name == category
			and Colors.Gold
			or Colors.White
	end

	BuildShopCards()
end

local function SelectShopTab(tab)
	selectedShopTab = tab

	for name, button in pairs(shopTabButtons) do
		button.BackgroundColor3 =
			name == tab
			and Color3.fromRGB(225, 225, 230)
			or Color3.fromRGB(35, 39, 47)

		button.TextColor3 =
			name == tab
			and Color3.fromRGB(30, 33, 40)
			or Colors.White
	end

	BuildShopCards()
end

for i, category in ipairs(shopCategories) do
	local button = MakeButton(ShopSidebar, category, Color3.fromRGB(17, 20, 25))
	button.Position = UDim2.new(0, 12, 0, 18 + (i - 1) * 58)
	button.Size = UDim2.new(1, -24, 0, 48)
	button.TextXAlignment = Enum.TextXAlignment.Left
	button.TextSize = 14
	button.ZIndex = 73

	shopCategoryButtons[category] = button

	button.MouseButton1Click:Connect(function()
		SelectShopCategory(category)
	end)
end

for i, tab in ipairs(shopTabs) do
	local button = MakeButton(ShopTabs, tab, Color3.fromRGB(35, 39, 47))
	button.Position = UDim2.new((i - 1) * 0.25, 0, 0, 0)
	button.Size = UDim2.new(0.23, 0, 1, 0)
	button.TextSize = 14
	button.ZIndex = 73

	shopTabButtons[tab] = button

	button.MouseButton1Click:Connect(function()
		SelectShopTab(tab)
	end)
end

local function OpenShop()
	if summonBusy or revealActive then
		return
	end

	Modal.Visible = false
	Shop.Visible = false
	UIController.ShowShop()
end

local function CloseShop()
	Shop.Visible = false
end

ShopClose.MouseButton1Click:Connect(CloseShop)
ShopButton.MouseButton1Click:Connect(OpenShop)
CurrencyPlus.MouseButton1Click:Connect(OpenShop)

SelectShopCategory(selectedShopCategory)
SelectShopTab(selectedShopTab)

--========================================================
-- OPEN SUMMON FROM WORLD PART
--========================================================

local function OpenSummonScreen()
	if summonBusy or revealActive then
		return false
	end

	Modal.Visible = false
	Shop.Visible = false
	Reveal.Visible = false
	Screen.Visible = true

	-- Keep the banner the player last selected; opening the UI must not reset it.
	if not selectedBanner or not GetBannerConfig(selectedBanner) then
		SelectBanner("Stellar")
	end

	return true
end

-- World triggers request the shared navigation route. Main then opens
-- this legacy screen through its registered adapter, closing any prior page.
OpenSummon.OnClientEvent:Connect(function()
    UIController.ShowSummon("External")
end)
UIController.OpenSummon.Event:Connect(OpenSummonScreen)

--========================================================
-- WARP RESULT SCREEN - DIAGONAL REWARD RIBBONS
--========================================================

local function ShowWarpResults()
	local previous = Reveal:FindFirstChild("WarpResultsPanel")
	if previous then
		previous:Destroy()
	end

	Flash.Visible = false
	RevealTitle.Visible = false
	RevealRarity.Visible = false
	RevealName.Visible = false
	Stars.Visible = false
	Hint.Visible = false
	Skip.Visible = false
	ClickArea.Visible = false

	local count = #results
	local panel = Create("Frame", {
		Name = "WarpResultsPanel",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(5, 9, 18),
		BorderSizePixel = 0,
		ZIndex = 120,
	}, Reveal)

	Create("ImageLabel", {
		Name = "WarpBackdrop",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = GetBackgroundImage(selectedBanner),
		ImageTransparency = 0.80,
		ScaleType = Enum.ScaleType.Crop,
		BorderSizePixel = 0,
		ZIndex = 120,
	}, panel)

	local shade = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(4, 8, 17),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ZIndex = 121,
	}, panel)
	Create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 14, 28)),
			ColorSequenceKeypoint.new(0.52, Color3.fromRGB(13, 20, 36)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(3, 6, 13)),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.04),
			NumberSequenceKeypoint.new(0.5, 0.24),
			NumberSequenceKeypoint.new(1, 0.02),
		}),
	}, shade)

	local heading = MakeText(panel, "RESULTS", 18, Color3.fromRGB(242, 246, 255), Enum.Font.GothamBold)
	heading.Position = UDim2.new(0, 42, 0, 24)
	heading.Size = UDim2.new(0.35, 0, 0, 26)
	heading.ZIndex = 145

	local subtitle = MakeText(panel, string.format("%02d / %02d", count, count), 11, Color3.fromRGB(166, 183, 207), Enum.Font.GothamMedium)
	subtitle.Position = UDim2.new(0, 43, 0, 51)
	subtitle.Size = UDim2.new(0.2, 0, 0, 18)
	subtitle.ZIndex = 145

	local bannerLabel = MakeText(panel, tostring(selectedBanner):upper(), 10, Color3.fromRGB(165, 183, 207), Enum.Font.GothamBold)
	bannerLabel.AnchorPoint = Vector2.new(1, 0)
	bannerLabel.Position = UDim2.new(1, -90, 0, 30)
	bannerLabel.Size = UDim2.new(0, 180, 0, 20)
	bannerLabel.TextXAlignment = Enum.TextXAlignment.Right
	bannerLabel.ZIndex = 145

	local close = MakeButton(panel, "✕", Color3.fromRGB(24, 34, 50))
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -28, 0, 20)
	close.Size = UDim2.fromOffset(38, 38)
	close.BackgroundTransparency = 0.08
	close.TextSize = 17
	close.ZIndex = 150
	Border(close, Color3.fromRGB(150, 174, 205), 1, 0.65)

	local cardArea = Create("Frame", {
		Name = "RewardCards",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.515),
		Size = UDim2.new(0.96, 0, 0.79, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		ZIndex = 124,
	}, panel)

	-- Three diagonal reward ribbons: compact cards sit on parallel rising lanes.
	local ribbonSpecs = {
		{Y = 0.235, X = 0.50, Width = 1.12, Color = Color3.fromRGB(45, 78, 125)},
		{Y = 0.505, X = 0.50, Width = 1.18, Color = Color3.fromRGB(65, 72, 125)},
		{Y = 0.775, X = 0.50, Width = 1.12, Color = Color3.fromRGB(45, 78, 125)},
	}
	for ribbonIndex, spec in ipairs(ribbonSpecs) do
		local ribbon = Create("Frame", {
			Name = "DiagonalRibbon_" .. tostring(ribbonIndex),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(spec.X, spec.Y),
			Size = UDim2.new(spec.Width, 0, 0, 3),
			Rotation = -12,
			BackgroundColor3 = spec.Color,
			BackgroundTransparency = 0.18,
			BorderSizePixel = 0,
			ZIndex = 124,
		}, cardArea)
		Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.12, 0.15),
				NumberSequenceKeypoint.new(0.88, 0.15),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, ribbon)
	end

	local positions = {}
	local rows = {}
	if count == 10 then
		-- HSR arrangement: 3 cards / 4 cards / 3 cards.
		-- Each lane follows the same diagonal rhythm and spacing.
		local top = {
			Vector2.new(0.17, 0.285),
			Vector2.new(0.50, 0.215),
			Vector2.new(0.83, 0.145),
		}
		local middle = {
			Vector2.new(0.105, 0.615),
			Vector2.new(0.365, 0.545),
			Vector2.new(0.635, 0.475),
			Vector2.new(0.895, 0.405),
		}
		local bottom = {
			Vector2.new(0.17, 0.895),
			Vector2.new(0.50, 0.825),
			Vector2.new(0.83, 0.755),
		}

		for i = 1, 3 do
			positions[i] = top[i]
			rows[i] = "Top"
		end
		for i = 1, 4 do
			positions[i + 3] = middle[i]
			rows[i + 3] = "Middle"
		end
		for i = 1, 3 do
			positions[i + 7] = bottom[i]
			rows[i + 7] = "Bottom"
		end
	else
		local width = math.min(0.78, math.max(0.18, count * 0.16))
		for i = 1, count do
			local x = count == 1 and 0.5 or (0.5 - width / 2 + (i - 1) * width / (count - 1))
			positions[i] = Vector2.new(x, 0.50 - (x - 0.5) * 0.25)
			rows[i] = "Middle"
		end
	end

	local starImage = GetAsset({"WarpResults", "Star"})

	for i, item in ipairs(results) do
		local rarity = math.clamp(tonumber(item.Rarity) or 3, 3, 5)
		local itemName = tostring(item.Name or item.Item or "Unknown")
		local itemKey = tostring(item.Item or item.Name or "Unknown")
		local isWeapon = tostring(item.Type or "") == "Weapon"
		local art = isWeapon and GetWeaponArt(itemKey, "Portrait") or GetCharacterArt(itemKey, "Portrait")
		if art == "" then
			art = isWeapon and GetWeaponArt(itemKey, "Icon") or GetCharacterArt(itemKey, "Icon")
		end

		local target = positions[i] or Vector2.new(0.5, 0.5)
		local rowName = rows[i] or "Middle"
		local featuredFiveStar = rarity == 5
		local cardWidth = featuredFiveStar and 0.235 or (count == 10 and 0.205 or math.min(0.28, 0.70 / math.max(count, 1)))
		local cardHeight = featuredFiveStar and 0.235 or (count == 10 and 0.205 or 0.38)
		local cardRotation = -12
		local finalY = target.Y - (featuredFiveStar and 0.045 or 0)
		local rarityColor = rarity == 5 and Color3.fromRGB(255, 205, 111)
			or rarity == 4 and Color3.fromRGB(190, 135, 255)
			or Color3.fromRGB(105, 177, 255)

		local initialX = rowName == "Middle" and -0.18 or 0.18
		local card = Create("Frame", {
			Name = "ResultCard_" .. tostring(i),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(target.X + initialX, 0, target.Y + 0.035, 0),
			Size = UDim2.new(cardWidth, 0, cardHeight, 0),
			BackgroundColor3 = Color3.fromRGB(9, 15, 27),
			BackgroundTransparency = 0.04,
			BorderSizePixel = 0,
			Rotation = cardRotation,
			ClipsDescendants = true,
			ZIndex = featuredFiveStar and 140 or (rarity == 4 and 132 or 127),
		}, cardArea)

		Corner(card, 4)
		Border(card, rarityColor, rarity == 5 and 3 or rarity == 4 and 2.2 or 1.1, 0.04)

		Create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, rarity == 5 and Color3.fromRGB(74, 57, 39)
					or rarity == 4 and Color3.fromRGB(54, 40, 78)
					or Color3.fromRGB(28, 49, 73)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 9, 17)),
			}),
		}, card)

		local artwork = Create("ImageLabel", {
			Name = "RewardArtwork",
			Position = UDim2.new(0.02, 0, 0.02, 0),
			Size = UDim2.new(0.96, 0, 0.78, 0),
			BackgroundTransparency = 1,
			Image = art,
			ImageTransparency = art == "" and 1 or 0,
			ScaleType = Enum.ScaleType.Crop,
			BorderSizePixel = 0,
			ZIndex = card.ZIndex + 1,
		}, card)

		-- Resolve the class emblem by the internal catalog key.
		local pathClass = item.Class
		if not pathClass then
			local info
			if isWeapon then
				local ok, value = pcall(function()
					return AssetCatalog.GetWeaponInfo(itemKey)
				end)
				if ok then info = value end
			else
				local ok, value = pcall(function()
					return AssetCatalog.GetCharacterInfo(itemKey)
				end)
				if ok then info = value end
			end
			pathClass = info and info.Class or ""
		end
		local pathImage = pathClass ~= "" and GetAsset({"WarpResults", "PathEmblems", pathClass}) or ""

		Create("ImageLabel", {
			Name = "PathEmblemSlot",
			Position = UDim2.new(0.055, 0, 0.045, 0),
			Size = UDim2.new(0.23, 0, 0.15, 0),
			BackgroundTransparency = 1,
			Image = pathImage,
			ImageTransparency = pathImage == "" and 1 or 0,
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			ScaleType = Enum.ScaleType.Fit,
			BorderSizePixel = 0,
			ZIndex = card.ZIndex + 4,
		}, card)

		local namePlate = Create("Frame", {
			Name = "NamePlate",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0.27, 0),
			BackgroundColor3 = Color3.fromRGB(5, 9, 17),
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			ZIndex = card.ZIndex + 2,
		}, card)

		local stars = Create("Frame", {
			Name = "RarityStarSlots",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 0.70, 0),
			Size = UDim2.new(0.82, 0, 0.10, 0),
			BackgroundTransparency = 1,
			ZIndex = card.ZIndex + 5,
		}, card)

		local starLayout = Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 1),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, stars)

		for starIndex = 1, rarity do
			Create("ImageLabel", {
				Name = "Star_" .. tostring(starIndex),
				Size = UDim2.fromOffset(11, 11),
				BackgroundTransparency = 1,
				Image = starImage,
				ImageTransparency = starImage == "" and 1 or 0,
				ImageColor3 = Color3.fromRGB(255, 213, 116),
				ScaleType = Enum.ScaleType.Fit,
				BorderSizePixel = 0,
				ZIndex = card.ZIndex + 6,
				LayoutOrder = starIndex,
			}, stars)
		end

		local nameText = MakeText(namePlate, itemName, 10, Color3.fromRGB(248, 249, 252), Enum.Font.GothamBold)
		nameText.Position = UDim2.new(0.04, 0, 0.06, 0)
		nameText.Size = UDim2.new(0.92, 0, 0.88, 0)
		nameText.TextXAlignment = Enum.TextXAlignment.Center
		nameText.TextYAlignment = Enum.TextYAlignment.Center
		nameText.TextTruncate = Enum.TextTruncate.AtEnd
		nameText.TextScaled = true
		nameText.ZIndex = card.ZIndex + 5

		-- Show duplicate conversion directly on the pull result card.
		local rewardParts = {}
		local wavebands = math.max(0, math.floor(tonumber(item.WavebandEarned) or 0))
		local premium = math.max(0, math.floor(tonumber(item.PremiumStardustEarned) or 0))
		local stardust = math.max(0, math.floor(tonumber(item.StardustEarned) or 0))
		if wavebands > 0 then table.insert(rewardParts, "+" .. wavebands .. " WAVEBAND") end
		if premium > 0 then table.insert(rewardParts, "+" .. premium .. " PREMIUM STARDUST") end
		if stardust > 0 then table.insert(rewardParts, "+" .. stardust .. " STARDUST") end
		if #rewardParts > 0 then
			local rewardBadge = Create("TextLabel", {
				Name = "DuplicateReward",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(0.97, 0, 0.055, 0),
				Size = UDim2.new(0.57, 0, 0.14, 0),
				BackgroundColor3 = Color3.fromRGB(5, 9, 17),
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
				Text = table.concat(rewardParts, "  /  "),
				TextColor3 = Color3.fromRGB(245, 225, 172),
				TextSize = 8,
				TextScaled = true,
				Font = Enum.Font.GothamBold,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = card.ZIndex + 8,
			}, card)
			Corner(rewardBadge, 3)
		end

		if rarity >= 4 then
			Create("Frame", {
				Name = "RarityTopEdge",
				Size = UDim2.new(1, 0, 0, rarity == 5 and 4 or 3),
				BackgroundColor3 = rarity == 5 and Color3.fromRGB(255, 220, 145) or Color3.fromRGB(210, 157, 255),
				BorderSizePixel = 0,
				ZIndex = card.ZIndex + 7,
			}, card)
		end

		if rarity >= 4 then
			local glow = Create("Frame", {
				Name = "RarityGlow",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = rarity == 5 and Color3.fromRGB(255, 198, 92) or Color3.fromRGB(174, 105, 255),
				BackgroundTransparency = rarity == 5 and 0.84 or 0.88,
				BorderSizePixel = 0,
				ZIndex = card.ZIndex,
			}, card)
			Create("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.35),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, glow)
		end

		local scale = Create("UIScale", {Scale = 0.78}, card)
		local delay = rowName == "Middle" and 0.06 or 0.15
		task.delay(delay + i * 0.055, function()
			if not card.Parent then
				return
			end
			TweenService:Create(card, TweenInfo.new(0.52, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Position = UDim2.new(target.X, 0, finalY, 0),
				BackgroundTransparency = 0,
			}):Play()
			TweenService:Create(scale, TweenInfo.new(0.52, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Scale = featuredFiveStar and 1.13 or 1,
			}):Play()
		end)
	end

	local footer = MakeText(panel, "STELLAR ODYSSEY  •  " .. tostring(count) .. " WARPS", 10, Color3.fromRGB(148, 166, 190), Enum.Font.GothamBold)
	footer.Position = UDim2.new(0, 40, 1, -42)
	footer.Size = UDim2.new(0.42, 0, 0, 18)
	footer.ZIndex = 146

	local confirm = MakeButton(panel, "CONFIRM", Color3.fromRGB(229, 234, 241))
	confirm.AnchorPoint = Vector2.new(1, 1)
	confirm.Position = UDim2.new(1, -34, 1, -26)
	confirm.Size = UDim2.fromOffset(158, 40)
	confirm.BackgroundColor3 = Color3.fromRGB(229, 234, 241)
	confirm.TextColor3 = Color3.fromRGB(27, 35, 47)
	confirm.TextSize = 13
	confirm.ZIndex = 150
	Corner(confirm, 4)

	local function CloseResults()
		panel:Destroy()
		Reveal.Visible = false
		summonBusy = false
		RefreshData()
	end

	confirm.MouseButton1Click:Connect(CloseResults)
	close.MouseButton1Click:Connect(CloseResults)
end

-- END REVEAL
--========================================================

local function EndReveal()
	if not revealActive then
		return
	end

	revealActive = false
	skipRequested = false

	ClickArea.Visible = false
	Skip.Visible = false

	ShowWarpResults()
	RefreshData()
end

--========================================================
-- SHOW ITEM
--========================================================

local function ShowItem(item)
	local rarity = tonumber(item.Rarity) or 3
	local color = RarityColors[rarity] or Colors.White

	RevealName.Text = tostring(item.Name or "Unknown")
	RevealName.TextColor3 = color

	RevealRarity.Text = tostring(rarity) .. " STAR"
	RevealRarity.TextColor3 = color

	Stars.Text = string.rep("★", rarity)
	Stars.TextColor3 = color

	if rarity >= 5 then
		RevealTitle.Text = "✦ LEGENDARY ✦"
		Flash.BackgroundColor3 = Colors.Gold
	elseif rarity == 4 then
		RevealTitle.Text = "✧ EPIC ✧"
		Flash.BackgroundColor3 = Colors.Purple
	else
		RevealTitle.Text = "STELLAR"
		Flash.BackgroundColor3 = Colors.Blue
	end

	RevealName.TextTransparency = 1
	RevealRarity.TextTransparency = 1
	Stars.TextTransparency = 1

	Flash.BackgroundTransparency = 0

	TweenService:Create(Flash, TweenInfo.new(0.6), {
		BackgroundTransparency = 1
	}):Play()

	TweenService:Create(
		RevealName,
		TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{TextTransparency = 0}
	):Play()

	TweenService:Create(RevealRarity, TweenInfo.new(0.4), {
		TextTransparency = 0
	}):Play()

	TweenService:Create(Stars, TweenInfo.new(0.4), {
		TextTransparency = 0
	}):Play()

	Hint.Text = "CLICK ANYWHERE TO CONTINUE"
end

--========================================================
-- NEXT ITEM
--========================================================

local function NextItem()
	if not revealActive then
		return
	end

	if skipRequested then
		EndReveal()
		return
	end

	index += 1

	if index > #results then
		EndReveal()
		return
	end

	ShowItem(results[index])
end

--========================================================
-- CLICK TO ADVANCE
--========================================================

ClickArea.MouseButton1Click:Connect(function()
	if revealActive then
		NextItem()
	end
end)

--========================================================
-- SKIP
--========================================================

Skip.MouseButton1Click:Connect(function()
	if revealActive then
		skipRequested = true
		EndReveal()
	end
end)

--========================================================
-- SUMMON FUNCTION
--========================================================

local function Summon(amount)
	if summonBusy then
		return
	end

	summonBusy = true

	Modal.Visible = false
	Shop.Visible = false

	local bannerAtRequest = selectedBanner
	local paymentAtRequest = selectedPayment

	local success, response = pcall(function()
		return Request:InvokeServer(
			bannerAtRequest,
			amount,
			paymentAtRequest
		)
	end)

	if not success then
		summonBusy = false

		OpenModal("SUMMON ERROR", {
			"Failed to contact the server.",
		})

		warn("Summon RemoteFunction error:", response)
		return
	end

	if not response or not response.Success then
		summonBusy = false

		OpenModal("SUMMON ERROR", {
			response and response.Message or "Summon failed.",
		})

		return
	end

	results = response.Results or {}

	if #results == 0 then
		summonBusy = false

		OpenModal("SUMMON ERROR", {
			"The server returned no summon results.",
		})

		warn("Summon returned an empty Results array.")
		return
	end

	RefreshData()

	index = 0
	skipRequested = false
	revealActive = true

	Reveal.Visible = true
	Flash.Visible = true
	RevealTitle.Visible = true
	RevealRarity.Visible = true
	RevealName.Visible = true
	Stars.Visible = true
	Hint.Visible = true
	ClickArea.Visible = false
	Skip.Visible = false

	RevealTitle.Text = "STELLAR ODYSSEY"
	RevealName.Text = ""
	RevealRarity.Text = ""
	Stars.Text = ""
	Hint.Text = "SUMMONING..."

	local highestRarity = 3

	for _, result in ipairs(results) do
		highestRarity = math.max(
			highestRarity,
			tonumber(result.Rarity) or 3
		)
	end

	Flash.BackgroundTransparency = 0
	Flash.BackgroundColor3 = RarityColors[highestRarity] or Colors.Blue

	task.wait(1)

	if not revealActive then
		return
	end

	TweenService:Create(Flash, TweenInfo.new(1.2), {
		BackgroundTransparency = 1
	}):Play()

	task.wait(1)

	if not revealActive then
		return
	end

	ClickArea.Visible = true
	Skip.Visible = true

	NextItem()
end

--========================================================
-- SUMMON BUTTON CONNECTIONS
--========================================================

Pull1.MouseButton1Click:Connect(function()
	Summon(1)
end)

Pull10.MouseButton1Click:Connect(function()
	Summon(10)
end)

--========================================================
-- INITIALIZATION
--========================================================

SelectBanner("Stellar")
RefreshData()

Screen.Visible = false

local lastDataRefresh = os.clock()

--========================================================
-- TIMER + AUTOMATIC DATA REFRESH
--========================================================

task.spawn(function()
	while gui.Parent do
		task.wait(1)

		if Screen.Visible
			and currentData
			and currentData.Banners
			and currentData.Banners[selectedBanner] then

			local bannerData = currentData.Banners[selectedBanner]

			if tonumber(bannerData.Remaining)
				and bannerData.Remaining > 0 then

				bannerData.Remaining -= 1

				Timer.Text =
					"◷ Remaining: "
					.. FormatTime(bannerData.Remaining)

			elseif bannerData.Remaining ~= nil then
				Timer.Text = "◷ Banner rotation pending"
			end
		end

		if Screen.Visible
			and not summonBusy
			and not Shop.Visible
			and os.clock() - lastDataRefresh >= 10 then

			lastDataRefresh = os.clock()
			RefreshData()
		end
	end
end)

--========================================================
-- LOADED
--========================================================

print("Stellar Odyssey UI successfully loaded.")
