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
local GetCharacterData = folder:WaitForChild("GetCharacterData")
local CharacterAction = folder:WaitForChild("CharacterAction")
local CharacterConfig = require(folder:WaitForChild("CharacterSystemConfig"))

local C = {
	BG = Color3.fromRGB(11, 11, 12),
	Panel = Color3.fromRGB(19, 19, 21),
	Panel2 = Color3.fromRGB(29, 28, 26),
	Line = Color3.fromRGB(112, 96, 69),
	Text = Color3.fromRGB(239, 243, 250),
	Muted = Color3.fromRGB(166, 158, 143),
	Gold = Color3.fromRGB(229, 192, 126),
	Blue = Color3.fromRGB(211, 174, 101),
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
        ColorSequenceKeypoint.new(0, Color3.fromRGB(37, 33, 26)),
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
	{Key = "Oro", Name = "ORO", Color = C.Gold},
	{Key = "Astralitas", Name = "ASTRALITAS", Color = C.Blue},
	{Key = "Stardust", Name = "STARDUST", Color = C.Muted},
	{Key = "PremiumStardust", Name = "PREMIUM STARDUST", Color = C.Gold},
}

for _, currency in ipairs(currencies) do
	local tile = create("Frame", {
		Size = UDim2.new(0.18, -8, 0, 64),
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

local tabs = create("ScrollingFrame", {
	Position = UDim2.fromOffset(28, 210),
	Size = UDim2.new(1, -56, 0, 42),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	ScrollBarThickness = 2,
	ScrollBarImageColor3 = C.Gold,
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
local contentGrid = create("UIGridLayout", {
	CellSize = UDim2.new(0, 230, 0, 210),
	CellPadding = UDim2.fromOffset(14, 14),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, content)

local function updateShopGrid()
    local width = content.AbsoluteSize.X
    if width <= 0 then return end
    local available = math.max(180, width - 32)
    local columns = math.max(1, math.floor((available + 14) / (230 + 14)))
    local cellWidth = math.max(180, (available - (columns - 1) * 14) / columns)
    contentGrid.CellSize = UDim2.new(0, cellWidth, 0, 210)
end
content:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateShopGrid)
updateShopGrid()
create("UIPadding", {
	PaddingTop = UDim.new(0, 16),
	PaddingLeft = UDim.new(0, 16),
	PaddingRight = UDim.new(0, 16),
	PaddingBottom = UDim.new(0, 16),
}, content)

local categories = {
	"TROOP SKINS",
	"RECOMMENDED",
	"BUNDLES",
	"ITEM EXCHANGE",
	"LIMITED EXCHANGE",
	"POINTS SHOP",
}
local activeCategory = "TROOP SKINS"

local currentCharacterData = nil

local function clearCatalog()
    for _, child in ipairs(content:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIGridLayout") and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

local function showNotice(message)
    clearCatalog()
    local card = create("Frame", {
        Size = UDim2.new(1, 0, 0, 184),
        BackgroundColor3 = C.Panel2,
    }, content)
    corner(card, 12)
    local heading = label(card, activeCategory, 17, C.Gold, Enum.Font.GothamBold)
    heading.Position = UDim2.fromOffset(20, 20)
    heading.Size = UDim2.new(1, -40, 0, 28)
    local messageLabel = label(card, message, 13, C.Muted)
    messageLabel.Position = UDim2.fromOffset(20, 58)
    messageLabel.Size = UDim2.new(1, -40, 0, 70)
    messageLabel.TextWrapped = true
    messageLabel.TextYAlignment = Enum.TextYAlignment.Top
    local status = label(card, "SERVER-VALIDATED CATALOG", 10, C.Blue, Enum.Font.GothamBold)
    status.Position = UDim2.fromOffset(20, 140)
    status.Size = UDim2.new(1, -40, 0, 18)
end

local refreshWallet

local function showSkinCatalog()
    clearCatalog()
    local skins = {}
    for skinKey, skinInfo in pairs(CharacterConfig.Skins or {}) do
        if type(skinInfo) == "table" and skinInfo.Source == "Shop" then
            table.insert(skins, {Key = skinKey, Info = skinInfo})
        end
    end
    table.sort(skins, function(a, b) return a.Key < b.Key end)

    if #skins == 0 then
        showNotice("No official troop skins are registered yet. The shop will list only skins with approved prices and server-side purchase rules.")
        return
    end

    for index, entry in ipairs(skins) do
        local skinKey, skinInfo = entry.Key, entry.Info
        local card = create("Frame", {
            Name = "Skin_" .. skinKey,
            LayoutOrder = index,
            BackgroundColor3 = C.Panel2,
            BorderSizePixel = 0,
        }, content)
        corner(card, 12)
        create("UIStroke", {Color = C.Gold, Transparency = 0.78, Thickness = 1}, card)

        local title = label(card, skinInfo.DisplayName or skinKey, 15, C.Text, Enum.Font.GothamBold)
        title.Position = UDim2.fromOffset(16, 16)
        title.Size = UDim2.new(1, -32, 0, 26)

        local character = label(card, "CHARACTER  /  " .. tostring(skinInfo.Character or "UNASSIGNED"), 9, C.Muted, Enum.Font.GothamMedium)
        character.Position = UDim2.fromOffset(16, 49)
        character.Size = UDim2.new(1, -32, 0, 18)

        local price = math.max(0, math.floor(tonumber(skinInfo.Price) or 0))
        local currency = tostring(skinInfo.Currency or "UNSET")
        local priceLabel = label(card, string.format("%s  %s", tostring(price), currency:upper()), 12, C.Gold, Enum.Font.GothamBold)
        priceLabel.Position = UDim2.fromOffset(16, 83)
        priceLabel.Size = UDim2.new(1, -32, 0, 22)

        local owned = currentCharacterData
            and type(currentCharacterData.UnlockedSkins) == "table"
            and currentCharacterData.UnlockedSkins[skinKey] == true

        local buy = create("TextButton", {
            Name = "PurchaseSkin",
            Position = UDim2.new(0, 16, 1, -52),
            Size = UDim2.new(1, -32, 0, 36),
            BackgroundColor3 = owned and C.Panel or C.Gold,
            BorderSizePixel = 0,
            Text = owned and "OWNED" or "PURCHASE",
            TextColor3 = owned and C.Muted or C.BG,
            TextSize = 10,
            Font = Enum.Font.GothamBold,
            AutoButtonColor = not owned,
            Active = not owned,
        }, card)
        corner(buy, 8)

        buy.Activated:Connect(function()
            if owned then return end
            buy.Active = false
            buy.Text = "PROCESSING..."
            local ok, response = pcall(function()
                return CharacterAction:InvokeServer("PurchaseSkin", {
                    Character = skinInfo.Character,
                    Skin = skinKey,
                })
            end)
            if ok and type(response) == "table" and response.Success == true then
                buy.Text = "OWNED"
                buy.BackgroundColor3 = C.Panel
                buy.TextColor3 = C.Muted
                refreshWallet()
            else
                buy.Text = "TRY AGAIN"
                buy.Active = true
                local errorCode = type(response) == "table" and tostring(response.Error) or "REQUEST_FAILED"
                priceLabel.Text = errorCode
                priceLabel.TextColor3 = Color3.fromRGB(213, 105, 105)
            end
        end)
    end
end

local function renderCategory()
    if activeCategory == "TROOP SKINS" then
        showSkinCatalog()
    else
        showNotice("This exchange category is not configured yet. No purchase is available until its catalog and server validation are implemented.")
    end
end

refreshWallet = function()
    local ok, data = pcall(function()
        return GetCharacterData:InvokeServer()
    end)
    if not ok or type(data) ~= "table" or data.Success == false then return end
    currentCharacterData = data
    local currencies = data.Currencies or {}
    for key, amountLabel in pairs(walletLabels) do
        local amount = tonumber(currencies[key]) or 0
        amountLabel.Text = string.format("%s", amount)
    end
    if activeCategory == "TROOP SKINS" then
        showSkinCatalog()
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
	renderCategory()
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
