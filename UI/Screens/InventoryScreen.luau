--========================================================
-- GACHA LEGENDS - INVENTORY SCREEN
-- ReplicatedStorage > GachaLegendsUI > Screens > InventoryScreen
--
-- Read-only view of the existing PlayerData Inventory and currencies.
-- Item ownership and quantities are never changed by this screen.
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI"):WaitForChild("Shared")
local DataClient = require(Shared:WaitForChild("ArchiveDataClient"))
local Formatters = require(Shared:WaitForChild("Formatters"))

local InventoryScreen = {}
InventoryScreen.__index = InventoryScreen

local FILTERS = {"ALL", "FORTE", "WEAPON EXP", "ASCENSION", "OTHER"}
local CURRENCIES = {
    {"Azuras", "AZURAS"},
    {"Oro", "ORO"},
    {"Astralitas", "ASTRALITAS"},
    {"Stardust", "STARDUST"},
    {"PremiumStardust", "PREMIUM STARDUST"},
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
    create("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end

local function stroke(parent, color, transparency)
    create("UIStroke", {
        Color = color,
        Transparency = transparency or 0.78,
        Thickness = 1,
    }, parent)
end

local function makeLabel(parent, name, text, size, color, font, position, dimensions)
    return create("TextLabel", {
        Name = name,
        Position = position,
        Size = dimensions,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = color,
        TextSize = size,
        Font = font,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, parent)
end

local function classify(key)
    if string.sub(key, 1, 14) == "ForteMaterial_" then
        return "FORTE"
    elseif string.sub(key, 1, 9) == "WeaponExp" then
        return "WEAPON EXP"
    elseif key == "Iron" or key == "WeaponCore"
        or key == "AscensionFragment" or key == "ElementCore"
        or key == "LimitBreak" or string.find(key, "Flower", 1, true) then
        return "ASCENSION"
    end
    return "OTHER"
end

local function getAssets()
    local folder = ReplicatedStorage:FindFirstChild("StellarOdyssey")
    local module = folder and folder:FindFirstChild("AssetCatalog")
    if module then
        local ok, result = pcall(require, module)
        if ok and type(result) == "table" then
            return result
        end
    end
    return {}
end

function InventoryScreen.new(context)
    return setmetatable({
        Context = context,
        Root = nil,
        Data = nil,
        Error = nil,
        Filter = "ALL",
        Assets = {},
    }, InventoryScreen)
end

function InventoryScreen:Build()
    if self.Root then
        return
    end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local fonts = theme.Fonts

    local root = create("Frame", {
        Name = "InventoryScreen",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    }, self.Context.Content)
    self.Root = root

    makeLabel(root, "Title", "INVENTORY", 25, colors.Text, fonts.Display,
        UDim2.fromOffset(2, 0), UDim2.new(0.6, 0, 0, 32))
    makeLabel(root, "Subtitle", "MATERIALS  /  RESOURCES  /  CURRENCIES", 9,
        colors.TextMuted, fonts.Heading,
        UDim2.fromOffset(3, 34), UDim2.new(0.7, 0, 0, 18))

    local currencyStrip = create("Frame", {
        Name = "CurrencyStrip",
        Position = UDim2.fromOffset(0, 62),
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundTransparency = 1,
    }, root)
    self.CurrencyStrip = currencyStrip

    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(8, 0),
        CellSize = UDim2.new(0.2, -7, 1, 0),
        FillDirectionMaxCells = 5,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, currencyStrip)

    local filterRow = create("Frame", {
        Name = "FilterRow",
        Position = UDim2.fromOffset(0, 128),
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
    }, root)

    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, filterRow)

    self.FilterButtons = {}
    for index, filterName in ipairs(FILTERS) do
        local button = create("TextButton", {
            Name = filterName:gsub("%s+", "") .. "Filter",
            LayoutOrder = index,
            Size = UDim2.new(0.2, -6, 1, 0),
            BackgroundColor3 = filterName == self.Filter and colors.SurfaceRaised or colors.Surface,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = filterName,
            TextColor3 = filterName == self.Filter and colors.AccentWarm or colors.TextSecondary,
            TextSize = 9,
            Font = fonts.Heading,
        }, filterRow)
        corner(button, 6)
        stroke(button, colors.Border, 0.86)
        button.Activated:Connect(function()
            self.Filter = filterName
            self:Render()
        end)
        self.FilterButtons[filterName] = button
    end

    self.ItemScroll = create("ScrollingFrame", {
        Name = "Items",
        Position = UDim2.fromOffset(0, 174),
        Size = UDim2.new(1, 0, 1, -174),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.Border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, root)

    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(10, 10),
        CellSize = UDim2.new(0.5, -6, 0, 92),
        FillDirectionMaxCells = 2,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.ItemScroll)

    self.EmptyState = makeLabel(root, "EmptyState",
        "LOADING INVENTORY...", 12, colors.TextMuted, fonts.Medium,
        UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
    self.EmptyState.TextXAlignment = Enum.TextXAlignment.Center
    self.EmptyState.TextYAlignment = Enum.TextYAlignment.Center
    self.EmptyState.Visible = true
end

function InventoryScreen:RenderCurrencies()
    local colors = self.Context.Theme.Colors
    local fonts = self.Context.Theme.Fonts

    for _, child in ipairs(self.CurrencyStrip:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end

    local balances = self.Data and self.Data.Currencies or {}
    for index, definition in ipairs(CURRENCIES) do
        local key, displayName = definition[1], definition[2]
        local card = create("Frame", {
            Name = key .. "Balance",
            LayoutOrder = index,
            BackgroundColor3 = colors.Surface,
            BorderSizePixel = 0,
        }, self.CurrencyStrip)
        corner(card, 6)
        stroke(card, colors.Border, 0.86)

        makeLabel(card, "Name", displayName, 8, colors.TextMuted, fonts.Heading,
            UDim2.fromOffset(8, 5), UDim2.new(1, -16, 0, 14))
        makeLabel(card, "Amount", Formatters.Number(balances[key] or 0), 12,
            colors.Text, fonts.Heading,
            UDim2.fromOffset(8, 21), UDim2.new(1, -16, 0, 23))
    end
end

function InventoryScreen:Render()
    if not self.Root then
        return
    end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local fonts = theme.Fonts

    for name, button in pairs(self.FilterButtons) do
        local selected = name == self.Filter
        button.BackgroundColor3 = selected and colors.SurfaceRaised or colors.Surface
        button.TextColor3 = selected and colors.AccentWarm or colors.TextSecondary
    end

    for _, child in ipairs(self.ItemScroll:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end

    if not self.Data then
        self.ItemScroll.Visible = false
        self.EmptyState.Visible = true
        self.EmptyState.Text = self.Error or "PLAYER INVENTORY IS UNAVAILABLE."
        return
    end

    local inventory = type(self.Data.Inventory) == "table" and self.Data.Inventory or {}
    local entries = {}

    for _, key in ipairs(Formatters.SortedKeys(inventory)) do
        local itemData = inventory[key]
        local itemType = type(itemData) == "table" and itemData.Type or nil
        local amount = Formatters.Count(itemData)

        if itemType ~= "Character" and itemType ~= "Weapon" and amount > 0 then
            local category = classify(tostring(key))
            if self.Filter == "ALL" or self.Filter == category then
                table.insert(entries, {
                    Key = tostring(key),
                    Amount = amount,
                    Category = category,
                    Data = itemData,
                })
            end
        end
    end

    self:RenderCurrencies()

    if #entries == 0 then
        self.ItemScroll.Visible = false
        self.EmptyState.Visible = true
        self.EmptyState.Text = self.Filter == "ALL"
            and "NO INVENTORY MATERIALS FOUND."
            or ("NO ITEMS IN " .. self.Filter .. ".")
        return
    end

    self.ItemScroll.Visible = true
    self.EmptyState.Visible = false

    for index, entry in ipairs(entries) do
        local info = self.Assets.ForteMaterials and self.Assets.ForteMaterials[entry.Key]
        local title = info and info.Name or Formatters.Humanize(entry.Key)
        local detail = info and info.Description or entry.Category

        local rarity = info and tonumber(info.Rarity)
        local accent = rarity and theme.Rarity[rarity] or colors.AccentWarm

        local card = create("Frame", {
            Name = entry.Key .. "ItemCard",
            LayoutOrder = index,
            BackgroundColor3 = colors.Surface,
            BorderSizePixel = 0,
        }, self.ItemScroll)
        corner(card, 8)
        stroke(card, colors.Border, 0.82)

        create("Frame", {
            Name = "Accent",
            Size = UDim2.new(0, 3, 1, 0),
            BackgroundColor3 = accent,
            BorderSizePixel = 0,
        }, card)

        makeLabel(card, "ItemName", title, 12, colors.Text, fonts.Heading,
            UDim2.fromOffset(14, 9), UDim2.new(1, -26, 0, 21))

        makeLabel(card, "Category", detail, 9, colors.TextMuted, fonts.Body,
            UDim2.fromOffset(14, 34), UDim2.new(1, -26, 0, 18))

        makeLabel(card, "Quantity", "× " .. Formatters.Number(entry.Amount), 13,
            accent, fonts.Heading,
            UDim2.fromOffset(14, 58), UDim2.new(1, -26, 0, 22))
    end
end

function InventoryScreen:Refresh()
    local data, err = DataClient.Fetch(true)
    if not self.Root then
        return
    end

    self.Data = data
    self.Error = err
    self.Assets = getAssets()
    self:Render()
end

function InventoryScreen:Open()
    self:Build()
    self.Root.Visible = true
    self.EmptyState.Text = "LOADING INVENTORY..."
    self.EmptyState.Visible = true
    self.ItemScroll.Visible = false
    task.spawn(function()
        self:Refresh()
    end)
end

function InventoryScreen:Close()
    if self.Root then
        self.Root.Visible = false
    end
end

return InventoryScreen
