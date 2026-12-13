--========================================================
-- GACHA LEGENDS - PROGRESSION HUB
-- ReplicatedStorage > GachaLegendsUI > Screens > ProgressionScreen
--
-- Read-only overview of progression returned by the existing
-- CharactersServer. Upgrade actions remain in the protected
-- Characters interface and are not duplicated here.
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI"):WaitForChild("Shared")
local DataClient = require(Shared:WaitForChild("ArchiveDataClient"))
local Formatters = require(Shared:WaitForChild("Formatters"))

local ProgressionScreen = {}
ProgressionScreen.__index = ProgressionScreen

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
        Transparency = transparency or 0.82,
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

function ProgressionScreen.new(context)
    return setmetatable({
        Context = context,
        Root = nil,
        Data = nil,
        Error = nil,
        Assets = {},
    }, ProgressionScreen)
end

function ProgressionScreen:Build()
    if self.Root then
        return
    end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local fonts = theme.Fonts

    local root = create("Frame", {
        Name = "ProgressionScreen",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    }, self.Context.Content)
    self.Root = root

    label(root, "Title", "PROGRESSION", 25, colors.Text, fonts.Display,
        UDim2.fromOffset(2, 0), UDim2.new(0.55, 0, 0, 32))
    label(root, "Subtitle", "RESONATOR DEVELOPMENT  /  WEAPON GROWTH", 9,
        colors.TextMuted, fonts.Heading,
        UDim2.fromOffset(3, 34), UDim2.new(0.65, 0, 0, 18))

    local function actionButton(name, text, xScale, callback)
        local button = create("TextButton", {
            Name = name,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(xScale, 0, 0, 7),
            Size = UDim2.fromOffset(150, 32),
            BackgroundColor3 = colors.Surface,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = text,
            TextColor3 = colors.Text,
            TextSize = 9,
            Font = fonts.Heading,
        }, root)
        corner(button, 6)
        stroke(button, colors.Border, 0.84)
        button.Activated:Connect(callback)
    end

    actionButton("OpenCharacters", "CHARACTERS", 1, function()
        self.Context.Navigate("Characters")
    end)
    actionButton("OpenArmory", "ARMORY", 0.79, function()
        self.Context.Navigate("Armory")
    end)

    self.Summary = create("Frame", {
        Name = "Summary",
        Position = UDim2.fromOffset(0, 64),
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundTransparency = 1,
    }, root)

    create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(10, 0),
        CellSize = UDim2.new(1/3, -7, 1, 0),
        FillDirectionMaxCells = 3,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.Summary)

    self.ProgressScroll = create("ScrollingFrame", {
        Name = "ProgressLists",
        Position = UDim2.fromOffset(0, 142),
        Size = UDim2.new(1, 0, 1, -142),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.Border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, root)

    create("UIPadding", {
        PaddingBottom = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 2),
    }, self.ProgressScroll)

    create("UIListLayout", {
        Padding = UDim.new(0, 16),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.ProgressScroll)

    self.CharacterSection = create("Frame", {
        Name = "CharacterProgressSection",
        LayoutOrder = 1,
        Size = UDim2.new(1, -4, 0, 194),
        BackgroundTransparency = 1,
    }, self.ProgressScroll)

    self.WeaponSection = create("Frame", {
        Name = "WeaponProgressSection",
        LayoutOrder = 2,
        Size = UDim2.new(1, -4, 0, 194),
        BackgroundTransparency = 1,
    }, self.ProgressScroll)

    self.EmptyState = label(root, "EmptyState",
        "LOADING PROGRESSION DATA...", 12, colors.TextMuted, fonts.Medium,
        UDim2.fromOffset(0, 150), UDim2.new(1, 0, 1, -150))
    self.EmptyState.TextXAlignment = Enum.TextXAlignment.Center
    self.EmptyState.Visible = false
end

function ProgressionScreen:Render()
    if not self.Root then
        return
    end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local fonts = theme.Fonts

    for _, child in ipairs(self.Summary:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
    for _, child in ipairs(self.CharacterSection:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
    for _, child in ipairs(self.WeaponSection:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end

    if not self.Data then
        self.ProgressScroll.Visible = false
        self.EmptyState.Visible = true
        self.EmptyState.Text = self.Error or "PROGRESSION DATA IS UNAVAILABLE."
        return
    end

    local characters = type(self.Data.Characters) == "table" and self.Data.Characters or {}
    local weapons = type(self.Data.Weapons) == "table" and self.Data.Weapons or {}
    local weaponProgress = type(self.Data.WeaponProgress) == "table" and self.Data.WeaponProgress or {}
    local characterInfo = self.Assets.CharacterInfo or {}
    local weaponInfo = self.Assets.WeaponInfo or {}

    local characterCount = Formatters.CountEntries(characters)
    local weaponCount = Formatters.CountEntries(weapons)
    local resonanceTotal = 0
    for _, progress in pairs(characters) do
        if type(progress) == "table" then
            resonanceTotal += math.max(0, tonumber(progress.ResonanceNodes) or 0)
        end
    end

    local summaryValues = {
        {"RESONATORS", Formatters.Number(characterCount)},
        {"WEAPONS", Formatters.Number(weaponCount)},
        {"RESONANCE NODES", Formatters.Number(resonanceTotal)},
    }

    for index, data in ipairs(summaryValues) do
        local card = create("Frame", {
            Name = "Summary" .. index,
            LayoutOrder = index,
            BackgroundColor3 = colors.Surface,
            BorderSizePixel = 0,
        }, self.Summary)
        corner(card, 7)
        stroke(card, colors.Border, 0.86)
        label(card, "Caption", data[1], 8, colors.TextMuted, fonts.Heading,
            UDim2.fromOffset(10, 7), UDim2.new(1, -20, 0, 16))
        label(card, "Value", data[2], 16, colors.Text, fonts.Display,
            UDim2.fromOffset(10, 25), UDim2.new(1, -20, 0, 27))
    end

    local function buildSection(section, headingText, emptyText, entries, isWeapon)
        label(section, "SectionTitle", headingText, 10, colors.AccentWarm, fonts.Heading,
            UDim2.fromOffset(2, 0), UDim2.new(1, -4, 0, 20))

        local grid = create("Frame", {
            Name = "Cards",
            Position = UDim2.fromOffset(0, 28),
            Size = UDim2.new(1, 0, 0, 160),
            BackgroundTransparency = 1,
        }, section)

        create("UIGridLayout", {
            CellPadding = UDim2.fromOffset(10, 8),
            CellSize = UDim2.new(0.5, -6, 0, 72),
            FillDirectionMaxCells = 2,
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, grid)

        if #entries == 0 then
            label(grid, "Empty", emptyText, 10, colors.TextMuted, fonts.Body,
                UDim2.fromOffset(4, 0), UDim2.new(1, -8, 0, 32))
            return
        end

        for index, entry in ipairs(entries) do
            local card = create("Frame", {
                Name = entry.Key .. "ProgressCard",
                LayoutOrder = index,
                BackgroundColor3 = colors.Surface,
                BorderSizePixel = 0,
            }, grid)
            corner(card, 7)
            stroke(card, colors.Border, 0.86)

            label(card, "Name", entry.Name, 11, colors.Text, fonts.Heading,
                UDim2.fromOffset(10, 6), UDim2.new(1, -20, 0, 18))
            label(card, "Progress", entry.Progress, 9, colors.TextSecondary, fonts.Medium,
                UDim2.fromOffset(10, 29), UDim2.new(1, -20, 0, 16))
            label(card, "Detail", entry.Detail, 8, colors.TextMuted, fonts.Body,
                UDim2.fromOffset(10, 48), UDim2.new(1, -20, 0, 14))
        end
    end

    local characterEntries = {}
    for _, key in ipairs(Formatters.SortedKeys(characters)) do
        local progress = characters[key]
        if type(progress) == "table" then
            local info = characterInfo[key] or {}
            local name = info.Name or Formatters.Humanize(key)
            table.insert(characterEntries, {
                Key = tostring(key),
                Name = name,
                Progress = "LV. " .. tostring(progress.Level or 1) .. " / " .. tostring(progress.MaxLevel or "—"),
                Detail = "ASC. " .. tostring(progress.Ascension or 0)
                    .. "   ·   CHAIN " .. tostring(progress.ResonanceNodes or 0) .. "/6",
            })
        end
    end

    local weaponEntries = {}
    for _, key in ipairs(Formatters.SortedKeys(weapons)) do
        local info = weaponInfo[key] or {}
        local progress = weaponProgress[key] or {}
        table.insert(weaponEntries, {
            Key = tostring(key),
            Name = info.Name or Formatters.Humanize(key),
            Progress = "LV. " .. tostring(progress.Level or info.StartingLevel or 1)
                .. "   ·   RANK " .. tostring(progress.Rank or info.Rank or 1),
            Detail = "ASC. " .. tostring(progress.Ascension or 0)
                .. "   ·   COPIES × " .. Formatters.Number(weapons[key]),
        })
    end

    buildSection(self.CharacterSection, "RESONATOR DEVELOPMENT",
        "NO RESONATOR PROGRESSION DATA.", characterEntries, false)
    buildSection(self.WeaponSection, "WEAPON DEVELOPMENT",
        "NO WEAPON PROGRESSION DATA.", weaponEntries, true)

    self.ProgressScroll.Visible = true
    self.EmptyState.Visible = false
end

function ProgressionScreen:Refresh()
    local data, err = DataClient.Fetch(true)
    if not self.Root then
        return
    end
    self.Data = data
    self.Error = err
    self.Assets = getAssets()
    self:Render()
end

function ProgressionScreen:Open()
    self:Build()
    self.Root.Visible = true
    self.ProgressScroll.Visible = false
    self.EmptyState.Visible = true
    self.EmptyState.Text = "LOADING PROGRESSION DATA..."
    task.spawn(function()
        self:Refresh()
    end)
end

function ProgressionScreen:Close()
    if self.Root then
        self.Root.Visible = false
    end
end

return ProgressionScreen
