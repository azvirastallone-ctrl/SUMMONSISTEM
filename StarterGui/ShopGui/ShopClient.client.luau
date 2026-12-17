--========================================================
-- GACHA LEGENDS - STELLAR EXCHANGE
-- Wuthering Waves inspired shop interface
-- StarterGui > ShopGui > ShopClient
--
-- Visual redesign only. Existing server-validated skin purchases
-- and currency data source are preserved.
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
    Background = Color3.fromRGB(8, 13, 18),
    Header = Color3.fromRGB(12, 20, 27),
    Sidebar = Color3.fromRGB(10, 17, 23),
    Panel = Color3.fromRGB(16, 27, 35),
    PanelLight = Color3.fromRGB(22, 38, 47),
    PanelHover = Color3.fromRGB(29, 49, 59),
    Cyan = Color3.fromRGB(92, 221, 226),
    CyanBright = Color3.fromRGB(137, 244, 242),
    CyanDark = Color3.fromRGB(35, 119, 130),
    Text = Color3.fromRGB(235, 245, 246),
    Muted = Color3.fromRGB(133, 157, 164),
    Line = Color3.fromRGB(54, 89, 99),
    Gold = Color3.fromRGB(229, 190, 119),
    Red = Color3.fromRGB(220, 104, 104),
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
    create("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, parent)
end

local function stroke(parent, color, transparency, thickness)
    return create("UIStroke", {
        Color = color or C.Line,
        Transparency = transparency or 0.5,
        Thickness = thickness or 1,
    }, parent)
end

local function gradient(parent, first, last, rotation)
    return create("UIGradient", {
        Rotation = rotation or 0,
        Color = ColorSequence.new(first, last),
    }, parent)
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
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0,
}, gui)

-- Ambient background accents.
local ambient = create("Frame", {
    Name = "AmbientGlow",
    Position = UDim2.new(0, 190, 0, 70),
    Size = UDim2.new(1, -190, 1, -70),
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0,
    ZIndex = 0,
}, root)
gradient(ambient, Color3.fromRGB(13, 34, 42), C.Background, 25)

local header = create("Frame", {
    Name = "TopBar",
    Size = UDim2.new(1, 0, 0, 86),
    BackgroundColor3 = C.Header,
    BorderSizePixel = 0,
    ZIndex = 2,
}, root)
gradient(header, Color3.fromRGB(20, 39, 47), C.Header, 0)
create("Frame", {
    Position = UDim2.new(0, 0, 1, -1),
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = C.CyanDark,
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
}, header)

local brand = label(header, "GACHA LEGENDS", 11, C.Cyan, Enum.Font.GothamBold)
brand.Position = UDim2.fromOffset(28, 12)
brand.Size = UDim2.fromOffset(190, 16)
local heading = label(header, "STELLAR EXCHANGE", 23, C.Text, Enum.Font.GothamBold)
heading.Position = UDim2.fromOffset(28, 29)
heading.Size = UDim2.fromOffset(330, 34)

local walletLabels = {}
local currencies = {
    {Key = "Azuras", Name = "AZURAS", Icon = "✦"},
    {Key = "Oro", Name = "ORO", Icon = "◈"},
    {Key = "Astralitas", Name = "ASTRALITAS", Icon = "◇"},
    {Key = "Stardust", Name = "STARDUST", Icon = "✧"},
    {Key = "PremiumStardust", Name = "PREMIUM DUST", Icon = "✧"},
}

local wallet = create("Frame", {
    Name = "CurrencyBar",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -76, 0.5, 0),
    Size = UDim2.new(0, 610, 0, 54),
    BackgroundTransparency = 1,
}, header)

local walletLayout = create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 7),
}, wallet)

for _, currency in ipairs(currencies) do
    local tile = create("Frame", {
        Name = currency.Key,
        Size = UDim2.fromOffset(112, 46),
        BackgroundColor3 = C.Panel,
        BorderSizePixel = 0,
    }, wallet)
    corner(tile, 7)
    stroke(tile, C.Line, 0.62, 1)

    local icon = label(tile, currency.Icon, 17, C.Cyan, Enum.Font.GothamBold)
    icon.Position = UDim2.fromOffset(9, 4)
    icon.Size = UDim2.fromOffset(20, 18)

    local name = label(tile, currency.Name, 8, C.Muted, Enum.Font.GothamBold)
    name.Position = UDim2.fromOffset(31, 5)
    name.Size = UDim2.new(1, -36, 0, 13)

    local amount = label(tile, "—", 14, C.Text, Enum.Font.GothamBold)
    amount.Position = UDim2.fromOffset(31, 20)
    amount.Size = UDim2.new(1, -36, 0, 20)
    walletLabels[currency.Key] = amount
end

local close = create("TextButton", {
    Name = "Close",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -18, 0.5, 0),
    Size = UDim2.fromOffset(42, 42),
    BackgroundColor3 = C.PanelLight,
    BorderSizePixel = 0,
    Text = "×",
    TextColor3 = C.Text,
    TextSize = 28,
    Font = Enum.Font.Gotham,
    AutoButtonColor = true,
    ZIndex = 3,
}, header)
corner(close, 8)
stroke(close, C.Line, 0.45, 1)
close.Activated:Connect(function()
    gui.Enabled = false
    Controller.ShopClosed:Fire("User")
end)

Controller.CloseShop.Event:Connect(function()
    gui.Enabled = false
end)

-- Left navigation rail.
local sidebar = create("Frame", {
    Name = "CategorySidebar",
    Position = UDim2.fromOffset(0, 86),
    Size = UDim2.new(0, 218, 1, -86),
    BackgroundColor3 = C.Sidebar,
    BorderSizePixel = 0,
    ZIndex = 1,
}, root)
create("Frame", {
    Position = UDim2.new(1, -1, 0, 0),
    Size = UDim2.new(0, 1, 1, 0),
    BackgroundColor3 = C.Line,
    BackgroundTransparency = 0.55,
    BorderSizePixel = 0,
}, sidebar)

local categoryCaption = label(sidebar, "EXCHANGE MENU", 9, C.Muted, Enum.Font.GothamBold)
categoryCaption.Position = UDim2.fromOffset(22, 30)
categoryCaption.Size = UDim2.new(1, -40, 0, 18)

local categories = {
    {Key = "TROOP SKINS", Name = "Resonator Skins", Icon = "✧", Tag = "01"},
    {Key = "RECOMMENDED", Name = "Recommended", Icon = "✦", Tag = "02"},
    {Key = "BUNDLES", Name = "Supply Bundles", Icon = "▦", Tag = "03"},
    {Key = "ITEM EXCHANGE", Name = "Item Exchange", Icon = "◇", Tag = "04"},
    {Key = "LIMITED EXCHANGE", Name = "Limited Exchange", Icon = "◈", Tag = "05"},
    {Key = "POINTS SHOP", Name = "Points Shop", Icon = "◎", Tag = "06"},
}
local activeCategory = "TROOP SKINS"
local categoryButtons = {}

local nav = create("Frame", {
    Name = "CategoryButtons",
    Position = UDim2.fromOffset(12, 66),
    Size = UDim2.new(1, -24, 0, 300),
    BackgroundTransparency = 1,
}, sidebar)
create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, nav)

-- Main page header.
local main = create("Frame", {
    Name = "MainContent",
    Position = UDim2.fromOffset(218, 86),
    Size = UDim2.new(1, -218, 1, -86),
    BackgroundTransparency = 1,
}, root)

local pageEyebrow = label(main, "STORE  /  EXCHANGE TERMINAL", 9, C.Cyan, Enum.Font.GothamBold)
pageEyebrow.Position = UDim2.fromOffset(30, 22)
pageEyebrow.Size = UDim2.new(1, -60, 0, 16)

local pageTitle = label(main, "RESONATOR SKINS", 25, C.Text, Enum.Font.GothamBold)
pageTitle.Position = UDim2.fromOffset(30, 42)
pageTitle.Size = UDim2.new(1, -60, 0, 34)

local pageDescription = label(main, "Personalize your units with exclusive appearances.", 12, C.Muted, Enum.Font.Gotham)
pageDescription.Position = UDim2.fromOffset(31, 77)
pageDescription.Size = UDim2.new(1, -60, 0, 20)

local sectionLine = create("Frame", {
    Position = UDim2.fromOffset(30, 108),
    Size = UDim2.new(1, -60, 0, 1),
    BackgroundColor3 = C.Line,
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
}, main)

local content = create("ScrollingFrame", {
    Name = "ProductCatalog",
    Position = UDim2.fromOffset(30, 128),
    Size = UDim2.new(1, -60, 1, -154),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = C.CyanDark,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, main)

local contentGrid = create("UIGridLayout", {
    CellSize = UDim2.fromOffset(260, 354),
    CellPadding = UDim2.fromOffset(16, 16),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, content)

create("UIPadding", {
    PaddingTop = UDim.new(0, 4),
    PaddingBottom = UDim.new(0, 20),
    PaddingLeft = UDim.new(0, 2),
    PaddingRight = UDim.new(0, 8),
}, content)

local function updateShopGrid()
    local width = content.AbsoluteSize.X
    if width <= 0 then return end
    local available = math.max(220, width - 12)
    local columns = math.max(1, math.floor((available + 16) / (260 + 16)))
    local cellWidth = math.max(220, (available - (columns - 1) * 16) / columns)
    contentGrid.CellSize = UDim2.new(0, cellWidth, 0, 354)
end
content:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateShopGrid)
updateShopGrid()

local currentCharacterData = nil
local refreshWallet

local function clearCatalog()
    for _, child in ipairs(content:GetChildren()) do
        if child:IsA("GuiObject") and child ~= contentGrid and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
    content.CanvasPosition = Vector2.zero
end

local function setPage(category)
    local displayNames = {
        ["TROOP SKINS"] = {"RESONATOR SKINS", "Personalize your units with exclusive appearances."},
        ["RECOMMENDED"] = {"RECOMMENDED", "A selection of featured offers from the exchange."},
        ["BUNDLES"] = {"SUPPLY BUNDLES", "Useful resources gathered into special packages."},
        ["ITEM EXCHANGE"] = {"ITEM EXCHANGE", "Trade your collected currencies for useful items."},
        ["LIMITED EXCHANGE"] = {"LIMITED EXCHANGE", "A rotating selection of limited-time goods."},
        ["POINTS SHOP"] = {"POINTS SHOP", "Spend your exchange points on special rewards."},
    }
    local info = displayNames[category] or displayNames["TROOP SKINS"]
    pageTitle.Text = info[1]
    pageDescription.Text = info[2]
end

local function showNotice(message)
    clearCatalog()

    local panel = create("Frame", {
        Name = "CatalogNotice",
        Size = UDim2.fromOffset(360, 230),
        BackgroundColor3 = C.Panel,
        BorderSizePixel = 0,
        LayoutOrder = 1,
    }, content)
    corner(panel, 10)
    stroke(panel, C.Line, 0.35, 1)
    gradient(panel, C.PanelLight, C.Panel, 90)

    local emblem = label(panel, "◇", 34, C.Cyan, Enum.Font.Gotham)
    emblem.Position = UDim2.fromOffset(22, 22)
    emblem.Size = UDim2.fromOffset(50, 48)

    local heading = label(panel, activeCategory, 15, C.Text, Enum.Font.GothamBold)
    heading.Position = UDim2.fromOffset(24, 82)
    heading.Size = UDim2.new(1, -48, 0, 25)

    local body = label(panel, message, 12, C.Muted, Enum.Font.Gotham)
    body.Position = UDim2.fromOffset(24, 116)
    body.Size = UDim2.new(1, -48, 0, 68)
    body.TextWrapped = true
    body.TextYAlignment = Enum.TextYAlignment.Top

    local status = label(panel, "CATALOG NOT YET CONFIGURED", 9, C.Cyan, Enum.Font.GothamBold)
    status.Position = UDim2.fromOffset(24, 194)
    status.Size = UDim2.new(1, -48, 0, 18)
end

local function makeSkinCard(entry, index)
    local skinKey = entry.Key
    local skinInfo = entry.Info
    local card = create("Frame", {
        Name = "Skin_" .. skinKey,
        LayoutOrder = index,
        BackgroundColor3 = C.Panel,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, content)
    corner(card, 9)
    stroke(card, C.Line, 0.3, 1)
    gradient(card, Color3.fromRGB(25, 44, 53), C.Panel, 90)

    -- Large artwork window, using the configured preview image when supplied.
    local artwork = create("ImageLabel", {
        Name = "SkinArtwork",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 0, 205),
        BackgroundColor3 = Color3.fromRGB(12, 25, 32),
        BorderSizePixel = 0,
        Image = tostring(skinInfo.PreviewImage or ""),
        ImageColor3 = Color3.fromRGB(225, 245, 245),
        ScaleType = Enum.ScaleType.Crop,
    }, card)
    corner(artwork, 8)

    if artwork.Image == "" then
        local artPlaceholder = label(artwork, "✧", 54, C.Cyan, Enum.Font.Gotham)
        artPlaceholder.Size = UDim2.fromScale(1, 1)
        artPlaceholder.TextXAlignment = Enum.TextXAlignment.Center
        artPlaceholder.TextYAlignment = Enum.TextYAlignment.Center
    end

    local artFade = create("Frame", {
        Position = UDim2.new(0, 0, 1, -65),
        Size = UDim2.new(1, 0, 0, 65),
        BackgroundColor3 = C.Panel,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
    }, artwork)
    gradient(artFade, Color3.fromRGB(12, 25, 32), C.Panel, 90)

    local rarity = label(artwork, string.upper(tostring(skinInfo.Rarity or "EXCLUSIVE")), 8, C.CyanBright, Enum.Font.GothamBold)
    rarity.Position = UDim2.fromOffset(14, 12)
    rarity.Size = UDim2.new(1, -28, 0, 16)

    local name = label(card, tostring(skinInfo.DisplayName or skinKey), 16, C.Text, Enum.Font.GothamBold)
    name.Position = UDim2.fromOffset(16, 218)
    name.Size = UDim2.new(1, -32, 0, 25)
    name.TextTruncate = Enum.TextTruncate.AtEnd

    local character = label(card, "RESONATOR  /  " .. tostring(skinInfo.Character or "UNASSIGNED"):upper(), 9, C.Muted, Enum.Font.GothamMedium)
    character.Position = UDim2.fromOffset(16, 246)
    character.Size = UDim2.new(1, -32, 0, 17)

    local divider = create("Frame", {
        Position = UDim2.fromOffset(16, 273),
        Size = UDim2.new(1, -32, 0, 1),
        BackgroundColor3 = C.Line,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
    }, card)

    local price = math.max(0, math.floor(tonumber(skinInfo.Price) or 0))
    local currency = tostring(skinInfo.Currency or "UNSET")
    local priceIcon = label(card, "✦", 15, C.Cyan, Enum.Font.GothamBold)
    priceIcon.Position = UDim2.fromOffset(16, 284)
    priceIcon.Size = UDim2.fromOffset(20, 22)

    local priceLabel = label(card, string.format("%s  %s", tostring(price), currency:upper()), 12, C.Text, Enum.Font.GothamBold)
    priceLabel.Position = UDim2.fromOffset(39, 284)
    priceLabel.Size = UDim2.new(1, -55, 0, 22)

    local owned = currentCharacterData
        and type(currentCharacterData.UnlockedSkins) == "table"
        and currentCharacterData.UnlockedSkins[skinKey] == true

    local buy = create("TextButton", {
        Name = "PurchaseSkin",
        Position = UDim2.new(0, 14, 1, -43),
        Size = UDim2.new(1, -28, 0, 32),
        BackgroundColor3 = owned and C.PanelLight or C.Cyan,
        BorderSizePixel = 0,
        Text = owned and "OWNED" or "EXCHANGE",
        TextColor3 = owned and C.Muted or Color3.fromRGB(8, 20, 25),
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = not owned,
        Active = not owned,
    }, card)
    corner(buy, 6)

    if not owned then
        gradient(buy, C.CyanBright, C.Cyan, 0)
    end

    buy.Activated:Connect(function()
        if owned then return end
        buy.Active = false
        buy.AutoButtonColor = false
        buy.Text = "PROCESSING..."

        local ok, response = pcall(function()
            return CharacterAction:InvokeServer("PurchaseSkin", {
                Character = skinInfo.Character,
                Skin = skinKey,
            })
        end)

        if ok and type(response) == "table" and response.Success == true then
            buy.Text = "OWNED"
            buy.BackgroundColor3 = C.PanelLight
            buy.TextColor3 = C.Muted
            refreshWallet()
        else
            buy.Text = "TRY AGAIN"
            buy.Active = true
            buy.AutoButtonColor = true
            local errorCode = type(response) == "table" and tostring(response.Error) or "REQUEST_FAILED"
            priceLabel.Text = errorCode
            priceLabel.TextColor3 = C.Red
        end
    end)
end

local function showSkinCatalog()
    clearCatalog()

    local skins = {}
    for skinKey, skinInfo in pairs(CharacterConfig.Skins or {}) do
        if type(skinInfo) == "table" and skinInfo.Source == "Shop" then
            table.insert(skins, {Key = skinKey, Info = skinInfo})
        end
    end
    table.sort(skins, function(a, b)
        return a.Key < b.Key
    end)

    if #skins == 0 then
        showNotice("There are no skins registered in the exchange yet. Add a skin to CharacterSystemConfig with its approved price, currency and PreviewImage to display it here.")
        return
    end

    for index, entry in ipairs(skins) do
        makeSkinCard(entry, index)
    end
end

local function renderCategory()
    setPage(activeCategory)
    if activeCategory == "TROOP SKINS" then
        showSkinCatalog()
    else
        showNotice("This exchange section is ready for its own catalog. Products will appear here once their prices, artwork and server-side purchase validation are configured.")
    end
end

refreshWallet = function()
    local ok, data = pcall(function()
        return GetCharacterData:InvokeServer()
    end)
    if not ok or type(data) ~= "table" or data.Success == false then
        return
    end

    currentCharacterData = data
    local balances = data.Currencies or {}
    for key, amountLabel in pairs(walletLabels) do
        amountLabel.Text = tostring(tonumber(balances[key]) or 0)
    end

    if activeCategory == "TROOP SKINS" then
        showSkinCatalog()
    end
end

local function selectCategory(category)
    activeCategory = category
    for key, button in pairs(categoryButtons) do
        local active = key == category
        button.BackgroundColor3 = active and C.PanelHover or C.Sidebar
        button.TextColor3 = active and C.CyanBright or C.Muted
        local marker = button:FindFirstChild("ActiveMarker")
        if marker then
            marker.BackgroundTransparency = active and 0 or 1
        end
        local icon = button:FindFirstChild("CategoryIcon")
        if icon then
            icon.TextColor3 = active and C.CyanBright or C.Muted
        end
        local tag = button:FindFirstChild("CategoryTag")
        if tag then
            tag.TextColor3 = active and C.Cyan or Color3.fromRGB(75, 103, 111)
        end
    end
    renderCategory()
end

for index, category in ipairs(categories) do
    local button = create("TextButton", {
        Name = "Category_" .. tostring(index),
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = C.Sidebar,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = index,
    }, nav)
    corner(button, 6)
    categoryButtons[category.Key] = button

    local marker = create("Frame", {
        Name = "ActiveMarker",
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.new(0, 3, 1, -16),
        BackgroundColor3 = C.Cyan,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, button)
    corner(marker, 2)

    local icon = label(button, category.Icon, 19, C.Muted, Enum.Font.GothamBold)
    icon.Name = "CategoryIcon"
    icon.Position = UDim2.fromOffset(13, 0)
    icon.Size = UDim2.fromOffset(27, 48)
    icon.TextXAlignment = Enum.TextXAlignment.Center

    local name = label(button, category.Name, 11, C.Muted, Enum.Font.GothamMedium)
    name.Position = UDim2.fromOffset(49, 0)
    name.Size = UDim2.new(1, -84, 1, 0)

    local tag = label(button, category.Tag, 8, Color3.fromRGB(75, 103, 111), Enum.Font.GothamBold)
    tag.Name = "CategoryTag"
    tag.Position = UDim2.new(1, -34, 0, 0)
    tag.Size = UDim2.fromOffset(24, 48)
    tag.TextXAlignment = Enum.TextXAlignment.Right

    button.Activated:Connect(function()
        selectCategory(category.Key)
    end)
end

local footer = label(sidebar, "STELLAR EXCHANGE  •  v1.0", 8, Color3.fromRGB(74, 101, 109), Enum.Font.GothamBold)
footer.Position = UDim2.new(0, 20, 1, -34)
footer.Size = UDim2.new(1, -40, 0, 18)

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
