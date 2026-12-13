--========================================================
-- GACHA LEGENDS - ARMORY SCREEN
-- ReplicatedStorage > GachaLegendsUI > Screens > ArmoryScreen
--
-- Read-only overview of weapons already owned in PlayerData.
-- Equipment and upgrades remain in the existing Characters system.
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI"):WaitForChild("Shared")
local DataClient = require(Shared:WaitForChild("ArchiveDataClient"))
local Formatters = require(Shared:WaitForChild("Formatters"))

local ArmoryScreen = {}
ArmoryScreen.__index = ArmoryScreen

local FILTERS = {"ALL", "5★", "4★", "3★"}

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
        Transparency = transparency or 0.8,
        Thickness = 1,
    }, parent)
end

local function label(parent, name, text, size, color, font, position, dimensions)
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

function ArmoryScreen.new(context)
    return setmetatable({
        Context = context,
        Root = nil,
        Data = nil,
        Error = nil,
        Filter = "ALL",
        Assets = {},
    }, ArmoryScreen)
end

function ArmoryScreen:Build()
    if self.Root then
        return
    end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local fonts = theme.Fonts

    local root = create("Frame", {
        Name = "ArmoryScreen",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    }, self.Context.Content)
    self.Root = root

    label(root, "Title", "ARMORY", 25, colors.Text, fonts.Display,
        UDim2.fromOffset(2, 0), UDim2.new(0.6, 0, 0, 32))
    label(root, "Subtitle", "WEAPON COLLECTION  /  EQUIPMENT OVERVIEW", 9,
        colors.TextMuted, fonts.Heading,
        UDim2.fromOffset(3, 34), UDim2.new(0.7, 0, 0, 18))

    self.CountLabel = label(root, "Count", "OWNED WEAPONS  —", 10,
        colors.AccentWarm, fonts.Heading,
        UDim2.new(1, -210, 0, 10), UDim2.fromOffset(200, 22))
    self.CountLabel.TextXAlignment = Enum.TextXAlignment.Right

    local filterRow = create("Frame", {
        Name = "FilterRow",
        Position = UDim2.fromOffset(0, 66),
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
    }, root)

    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, filterRow)

    self.FilterButtons = {}
    for index, filterName in ipairs(FILTERS) do
        local button = create("TextButton", {
            Name = filterName:gsub("%W", "") .. "Filter",
            LayoutOrder = index,
            Size = UDim2.new(0.18, -6, 1, 0),
            BackgroundColor3 = filterName == self.Filter and colors.SurfaceRaised or colors.Surface,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = filterName,
            TextColor3 = filterName == self.Filter and colors.AccentWarm or colors.TextSecondary,
            TextSize = 10,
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
        Name = "WeaponCollection",
        Position = UDim2.fromOffset(0, 110),
        Size = UDim2.new(1, 0, 1, -110),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.Border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, root)

    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(12, 12),
        CellSize = UDim2.new(0.5, -7, 0, 128),
        FillDirectionMaxCells = 2,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.ItemScroll)

    self.EmptyState = label(root, "EmptyState",
        "LOADING WEAPON COLLECTION...", 12, colors.TextMuted, fonts.Medium,
        UDim2.fromOffset(0, 112), UDim2.new(1, 0, 1, -112))
    self.EmptyState.TextXAlignment = Enum.TextXAlignment.Center
    self.EmptyState.Visible = true
end

function ArmoryScreen:Render()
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
        self.CountLabel.Text = "OWNED WEAPONS  —"
        self.ItemScroll.Visible = false
        self.EmptyState.Visible = true
        self.EmptyState.Text = self.Error or "WEAPON DATA IS UNAVAILABLE."
        return
    end

    local owned = type(self.Data.Weapons) == "table" and self.Data.Weapons or {}
    local progress = type(self.Data.WeaponProgress) == "table" and self.Data.WeaponProgress or {}
    local equipped = type(self.Data.EquippedWeapons) == "table" and self.Data.EquippedWeapons or {}
    local weaponInfo = self.Assets.WeaponInfo or {}
    local characterInfo = self.Assets.CharacterInfo or {}

    local equippedBy = {}
    for characterKey, weaponKey in pairs(equipped) do
        if type(weaponKey) == "string" then
            equippedBy[weaponKey] = characterInfo[characterKey] and characterInfo[characterKey].Name
                or Formatters.Humanize(characterKey)
        end
    end

    local entries = {}
    for _, key in ipairs(Formatters.SortedKeys(owned)) do
        local copies = Formatters.Count(owned[key])
        local info = weaponInfo[key] or {}
        local rarity = tonumber(info.Rarity) or 0
        local passes = self.Filter == "ALL"
            or self.Filter == tostring(rarity) .. "★"

        if copies > 0 and passes then
            table.insert(entries, {
                Key = tostring(key),
                Copies = copies,
                Info = info,
                Progress = progress[key] or {},
                EquippedBy = equippedBy[key],
            })
        end
    end

    self.CountLabel.Text = "SHOWING  " .. tostring(#entries) .. " WEAPONS"
    if #entries == 0 then
        self.ItemScroll.Visible = false
        self.EmptyState.Visible = true
        self.EmptyState.Text = self.Filter == "ALL"
            and "NO WEAPONS FOUND IN YOUR COLLECTION."
            or ("NO " .. self.Filter .. " WEAPONS FOUND.")
        return
    end

    self.ItemScroll.Visible = true
    self.EmptyState.Visible = false

    for index, entry in ipairs(entries) do
        local info = entry.Info
        local rarity = tonumber(info.Rarity) or 3
        local accent = theme.Rarity[rarity] or colors.Accent
        local weaponName = info.Name or Formatters.Humanize(entry.Key)
        local className = type(info.Class) == "string" and info.Class ~= "" and info.Class or "PATH UNASSIGNED"
        local level = tonumber(entry.Progress.Level) or tonumber(info.StartingLevel) or 1
        local rank = tonumber(entry.Progress.Rank) or tonumber(info.Rank) or 1
        local ascension = tonumber(entry.Progress.Ascension) or 0
        local equippedText = entry.EquippedBy and ("EQUIPPED BY  " .. string.upper(entry.EquippedBy)) or "NOT EQUIPPED"

        local card = create("Frame", {
            Name = entry.Key .. "WeaponCard",
            LayoutOrder = index,
            BackgroundColor3 = colors.Surface,
            BorderSizePixel = 0,
        }, self.ItemScroll)
        corner(card, 9)
        stroke(card, colors.Border, 0.8)

        create("Frame", {
            Name = "RarityAccent",
            Size = UDim2.new(0, 4, 1, 0),
            BackgroundColor3 = accent,
            BorderSizePixel = 0,
        }, card)

        label(card, "WeaponName", weaponName, 13, colors.Text, fonts.Heading,
            UDim2.fromOffset(16, 10), UDim2.new(1, -28, 0, 22))
        label(card, "WeaponClass", string.upper(className) .. "  /  " .. tostring(rarity) .. "★",
            9, accent, fonts.Heading,
            UDim2.fromOffset(16, 34), UDim2.new(1, -28, 0, 16))
        label(card, "Progress", "LV. " .. tostring(level) .. "     RANK " .. tostring(rank)
            .. "     ASC. " .. tostring(ascension), 10, colors.TextSecondary, fonts.Medium,
            UDim2.fromOffset(16, 57), UDim2.new(1, -28, 0, 18))
        label(card, "Copies", "COPIES  × " .. Formatters.Number(entry.Copies),
            10, colors.Text, fonts.Heading,
            UDim2.fromOffset(16, 79), UDim2.new(1, -28, 0, 17))
        label(card, "Equipped", equippedText, 8, colors.TextMuted, fonts.Medium,
            UDim2.fromOffset(16, 103), UDim2.new(1, -28, 0, 15))
    end
end

function ArmoryScreen:Refresh()
    local data, err = DataClient.Fetch(true)
    if not self.Root then
        return
    end
    self.Data = data
    self.Error = err
    self.Assets = getAssets()
    self:Render()
end

function ArmoryScreen:Open()
    self:Build()
    self.Root.Visible = true
    self.EmptyState.Text = "LOADING WEAPON COLLECTION..."
    self.EmptyState.Visible = true
    self.ItemScroll.Visible = false
    task.spawn(function()
        self:Refresh()
    end)
end

function ArmoryScreen:Close()
    if self.Root then
        self.Root.Visible = false
    end
end

return ArmoryScreen
