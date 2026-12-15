--========================================================
-- STELLAR ODYSSEY - SHOP CLIENT
-- StarterGui > ShopGui > ShopClient
-- Independent Stellar Exchange interface.
-- Purchases will be connected to the server catalog in the next stage.
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local gui = script.Parent
gui.Name = "ShopGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Enabled = false
gui.DisplayOrder = 50

local folder = ReplicatedStorage:WaitForChild("StellarOdyssey")
local Controller = require(folder:WaitForChild("UIController"))
local GetData = folder:WaitForChild("GetSummonData")

local C = {
	BG = Color3.fromRGB(3, 8, 15),
	Panel = Color3.fromRGB(8, 17, 29),
	Panel2 = Color3.fromRGB(16, 31, 48),
	Line = Color3.fromRGB(92, 145, 174),
	Text = Color3.fromRGB(239, 243, 250),
	Muted = Color3.fromRGB(153, 181, 199),
	Gold = Color3.fromRGB(229, 192, 126),
	Blue = Color3.fromRGB(105, 202, 225),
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

local function label(parent, text, size, color, font)
	return create("TextLabel", {
		BackgroundTransparency = 1,
		Text = text or "",
		TextColor3 = color or C.Text,
		TextSize = size or 14,
		Font = font or Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}, parent)
end

local root = create("Frame", {
	Name = "Root",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = C.BG,
	BackgroundTransparency = 0.03,
}, gui)

local header = create("Frame", {
	Size = UDim2.new(1, 0, 0, 82),
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
}, root)
create("UIGradient", {
    Rotation = 0,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 43, 62)),
        ColorSequenceKeypoint.new(1, C.Panel),
    }),
}, header)
local title = label(header, "STELLAR EXCHANGE", 24, C.Text, Enum.Font.GothamBold)
title.Position = UDim2.fromOffset(32, 12)
title.Size = UDim2.new(0.5, 0, 0, 30)
local subtitle = label(header, "CURRENCIES  /  EXCHANGE  /  LIMITED OFFERS", 10, C.Muted, Enum.Font.GothamMedium)
subtitle.Position = UDim2.fromOffset(34, 44)
subtitle.Size = UDim2.new(0.6, 0, 0, 18)

local close = create("TextButton", {
	Size = UDim2.fromOffset(42, 42),
	Position = UDim2.new(1, -58, 0, 20),
	BackgroundColor3 = C.Panel2,
	Text = "×",
	TextColor3 = C.Text,
	TextSize = 28,
	Font = Enum.Font.Gotham,
}, header)
corner(close, 10)
close.MouseButton1Click:Connect(function()
	gui.Enabled = false
	Controller.ShopClosed:Fire("User")
end)

Controller.CloseShop.Event:Connect(function()
	gui.Enabled = false
end)

local wallet = create("Frame", {
	Position = UDim2.fromOffset(28, 100),
	Size = UDim2.new(1, -56, 0, 94),
	BackgroundColor3 = C.Panel,
}, root)
corner(wallet, 12)

local walletLayout = create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 10),
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center,
}, wallet)

local walletLabels = {}
local currencies = {
	{Key = "Azuras", Name = "AZURAS", Color = C.Gold},
	{Key = "Astralitas", Name = "ASTRALITAS", Color = C.Blue},
	{Key = "Stardust", Name = "STARDUST", Color = C.Muted},
	{Key = "PremiumStardust", Name = "PREMIUM STARDUST", Color = C.Gold},
}

for _, currency in ipairs(currencies) do
	local tile = create("Frame", {
		Size = UDim2.new(0.24, -8, 0, 64),
		BackgroundColor3 = C.Panel2,
	}, wallet)
	corner(tile, 9)
	local name = label(tile, currency.Name, 9, currency.Color, Enum.Font.GothamBold)
	name.Position = UDim2.fromOffset(12, 8)
	name.Size = UDim2.new(1, -20, 0, 16)
	local amount = label(tile, "—", 18, C.Text, Enum.Font.GothamBold)
	amount.Position = UDim2.fromOffset(12, 29)
	amount.Size = UDim2.new(1, -20, 0, 24)
	walletLabels[currency.Key] = amount
end

local tabs = create("Frame", {
	Position = UDim2.fromOffset(28, 210),
	Size = UDim2.new(1, -56, 0, 42),
	BackgroundTransparency = 1,
}, root)
create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 8),
}, tabs)

local content = create("ScrollingFrame", {
	Position = UDim2.fromOffset(28, 266),
	Size = UDim2.new(1, -56, 1, -292),
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
	ScrollBarThickness = 5,
	ScrollBarImageColor3 = C.Gold,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, root)
corner(content, 12)
create("UIGridLayout", {
	CellSize = UDim2.new(0, 230, 0, 210),
	CellPadding = UDim2.fromOffset(14, 14),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, content)
create("UIPadding", {
	PaddingTop = UDim.new(0, 16),
	PaddingLeft = UDim.new(0, 16),
	PaddingRight = UDim.new(0, 16),
	PaddingBottom = UDim.new(0, 16),
}, content)

local categories = {
	"RECOMMENDED",
	"BUNDLES",
	"ITEM EXCHANGE",
	"LIMITED EXCHANGE",
	"POINTS SHOP",
}
local activeCategory = categories[1]

local function showNotice()
	for _, child in ipairs(content:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIGridLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end

	local card = create("Frame", {
		Size = UDim2.new(1, 0, 0, 184),
		BackgroundColor3 = C.Panel2,
	}, content)
	corner(card, 12)
	local heading = label(card, activeCategory, 17, C.Gold, Enum.Font.GothamBold)
	heading.Position = UDim2.fromOffset(20, 20)
	heading.Size = UDim2.new(1, -40, 0, 28)
	local message = label(card,
		"Exchange catalog is ready to be connected. No item can be purchased until its official price and reward are registered on the server.",
		13, C.Muted)
	message.Position = UDim2.fromOffset(20, 58)
	message.Size = UDim2.new(1, -40, 0, 70)
	message.TextWrapped = true
	message.TextYAlignment = Enum.TextYAlignment.Top
	local status = label(card, "SERVER-VALIDATED EXCHANGE  •  COMING IN THE NEXT SETUP", 10, C.Blue, Enum.Font.GothamBold)
	status.Position = UDim2.fromOffset(20, 140)
	status.Size = UDim2.new(1, -40, 0, 18)
end

local function refreshWallet()
	local ok, data = pcall(function()
		return GetData:InvokeServer()
	end)
	if not ok or type(data) ~= "table" or data.Success == false then return end
	for key, amountLabel in pairs(walletLabels) do
		local amount = tonumber(data[key]) or 0
		amountLabel.Text = string.format("%s", amount)
	end
end

local function selectCategory(category)
	activeCategory = category
	for _, child in ipairs(tabs:GetChildren()) do
		if child:IsA("TextButton") then
			local active = child:GetAttribute("Category") == category
			child.BackgroundColor3 = active and C.Gold or C.Panel2
			child.TextColor3 = active and C.BG or C.Text
		end
	end
	showNotice()
end

for _, category in ipairs(categories) do
	local button = create("TextButton", {
		Size = UDim2.fromOffset(150, 38),
		BackgroundColor3 = C.Panel2,
		Text = category,
		TextColor3 = C.Text,
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = true,
	}, tabs)
	button:SetAttribute("Category", category)
	corner(button, 8)
	button.MouseButton1Click:Connect(function() selectCategory(category) end)
end

Controller.OpenShop.Event:Connect(function()
	gui.Enabled = true
	refreshWallet()
	selectCategory(activeCategory)
end)

gui:GetPropertyChangedSignal("Enabled"):Connect(function()
	if gui.Enabled then
		refreshWallet()
		selectCategory(activeCategory)
	end
end)

selectCategory(activeCategory)
