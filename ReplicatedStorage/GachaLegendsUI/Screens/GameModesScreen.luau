--========================================================
-- GACHA LEGENDS - GAME MODES DIRECTORY
-- ReplicatedStorage > GachaLegendsUI > Screens > GameModesScreen
--
-- This screen is the lobby mode elevator. It sends a mode key to the server;
-- the server validates the elevator interaction and destination before transfer.
--========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("GachaLegendsUI"):WaitForChild("Config"):WaitForChild("GameModeConfig"))

local GameModesScreen = {}
GameModesScreen.__index = GameModesScreen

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
    return create("UIStroke", {Color = color, Transparency = transparency or 0.82, Thickness = 1}, parent)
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

function GameModesScreen.new(context)
    return setmetatable({
        Context = context,
        Root = nil,
        SelectedKey = "Dungeons",
        Cards = {},
    }, GameModesScreen)
end

function GameModesScreen:Build()
    if self.Root then
        return
    end

    local theme = self.Context.Theme
    local colors = theme.Colors
    local fonts = theme.Fonts

    local root = create("Frame", {
        Name = "GameModesScreen",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    }, self.Context.Content)
    self.Root = root

    label(root, "Title", "MODE ELEVATOR", 25, colors.Text, fonts.Display,
        UDim2.fromOffset(2, 0), UDim2.new(0.7, 0, 0, 32))
    label(root, "Subtitle", "SELECT YOUR NEXT DESTINATION", 9, colors.TextMuted, fonts.Heading,
        UDim2.fromOffset(3, 34), UDim2.new(0.7, 0, 0, 18))

    self.ModeScroll = create("ScrollingFrame", {
        Name = "ModeDirectory",
        Position = UDim2.fromOffset(0, 64),
        Size = UDim2.new(0.58, -10, 1, -64),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.Border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, root)

    local modeGrid = create("UIGridLayout", {
        CellPadding = UDim2.fromOffset(12, 12),
        CellSize = UDim2.new(0.5, -6, 0, 124),
        FillDirectionMaxCells = 2,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.ModeScroll)

    self.ModeGrid = modeGrid

    self.DetailPanel = create("Frame", {
        Name = "ModeDetails",
        Position = UDim2.new(0.6, 0, 0, 64),
        Size = UDim2.new(0.4, 0, 1, -64),
        BackgroundColor3 = colors.Surface,
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, root)
    corner(self.DetailPanel, 12)
    create("UIGradient", {Rotation = 135, Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(37, 33, 26)), ColorSequenceKeypoint.new(1, colors.BackgroundDeep)})}, self.DetailPanel)
    stroke(self.DetailPanel, colors.Border, 0.78)

    local function updateResponsiveLayout()
        local narrow = root.AbsoluteSize.X < 820
        if narrow then
            self.ModeScroll.Position = UDim2.new(0, 0, 0, 64)
            self.ModeScroll.Size = UDim2.new(1, 0, 0.39, -8)
            self.DetailPanel.Position = UDim2.new(0, 0, 0.43, 0)
            self.DetailPanel.Size = UDim2.new(1, 0, 0.57, 0)
        else
            self.ModeScroll.Position = UDim2.fromOffset(0, 64)
            self.ModeScroll.Size = UDim2.new(0.58, -10, 1, -64)
            self.DetailPanel.Position = UDim2.new(0.6, 0, 0, 64)
            self.DetailPanel.Size = UDim2.new(0.4, 0, 1, -64)
        end
    end
    root:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateResponsiveLayout)
    updateResponsiveLayout()

    self.DetailTitle = label(self.DetailPanel, "ModeTitle", "DUNGEONS", 20,
        colors.Text, fonts.Display,
        UDim2.fromOffset(18, 18), UDim2.new(1, -36, 0, 30))

    self.DetailCategory = label(self.DetailPanel, "ModeCategory", "EXPLORATION", 9,
        colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(19, 51), UDim2.new(1, -38, 0, 18))

    self.DetailStatus = label(self.DetailPanel, "ModeStatus", "DESIGN NOTES AVAILABLE", 8,
        colors.TextMuted, fonts.Heading,
        UDim2.fromOffset(19, 76), UDim2.new(1, -38, 0, 16))

    self.DetailDescription = label(self.DetailPanel, "ModeDescription", "", 11,
        colors.TextSecondary, fonts.Body,
        UDim2.fromOffset(19, 105), UDim2.new(1, -38, 0, 66))
    self.DetailDescription.TextWrapped = true
    self.DetailDescription.TextYAlignment = Enum.TextYAlignment.Top

    label(self.DetailPanel, "MechanicsHeader", "MODE NOTES", 9,
        colors.AccentWarm, fonts.Heading,
        UDim2.fromOffset(19, 180), UDim2.new(1, -38, 0, 18))

    self.MechanicsText = label(self.DetailPanel, "Mechanics", "", 10,
        colors.TextSecondary, fonts.Body,
        UDim2.fromOffset(19, 207), UDim2.new(1, -38, 1, -226))
    self.MechanicsText.TextWrapped = true
    self.MechanicsText.TextYAlignment = Enum.TextYAlignment.Top
    self.MechanicsText.Size = UDim2.new(1, -38, 1, -286)

    self.EnterButton = create("TextButton", {
        Name = "EnterModeButton",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 19, 1, -39),
        Size = UDim2.new(1, -38, 0, 42),
        BackgroundColor3 = colors.SurfaceRaised,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Active = false,
        Text = "DESTINATION NOT CONFIGURED",
        TextColor3 = colors.TextMuted,
        TextSize = 10,
        Font = fonts.Heading,
    }, self.DetailPanel)
    corner(self.EnterButton, 7)
    stroke(self.EnterButton, colors.Border, 0.7)

    self.EnterStatus = label(self.DetailPanel, "EnterStatus", "SELECT A MODE TO REVIEW ITS DETAILS",
        8, colors.TextMuted, fonts.Medium,
        UDim2.new(0, 19, 1, -20), UDim2.new(1, -38, 0, 12))

    self.EnterButton.Activated:Connect(function()
        local selectedMode
        for _, candidate in ipairs(Config.Modes) do
            if candidate.Key == self.SelectedKey then
                selectedMode = candidate
                break
            end
        end

        if not selectedMode or selectedMode.Enabled ~= true then
            self.EnterStatus.Text = "THIS MODE IS NOT CONNECTED YET"
            return
        end

        local remoteFolder = ReplicatedStorage:FindFirstChild("LobbySystem")
        local request = remoteFolder and remoteFolder:FindFirstChild("RequestModeTeleport")
        if not request or not request:IsA("RemoteFunction") then
            self.EnterStatus.Text = "MODE SERVICE IS UNAVAILABLE"
            return
        end

        self.EnterButton.Active = false
        self.EnterButton.Text = "CONNECTING..."
        self.EnterStatus.Text = "REQUESTING SERVER-VALIDATED MODE ENTRY"

        local ok, response = pcall(function()
            return request:InvokeServer(self.SelectedKey)
        end)

        if not ok or type(response) ~= "table" or response.Success ~= true then
            self.EnterButton.Active = true
            self.EnterButton.Text = "RETRY MODE ENTRY"
            self.EnterStatus.Text = type(response) == "table" and tostring(response.Message) or "TELEPORT REQUEST FAILED"
            return
        end

        self.EnterButton.Text = "DEPLOYING..."
        self.EnterStatus.Text = "TELEPORT STARTED"
    end)
end

function GameModesScreen:SelectMode(mode)
    local colors = self.Context.Theme.Colors
    self.SelectedKey = mode.Key

    for key, card in pairs(self.Cards) do
        local selected = key == mode.Key
        card.BackgroundColor3 = selected
            and self.Context.Theme.Colors.SurfaceRaised
            or self.Context.Theme.Colors.Surface
        local outline = card:FindFirstChild("CardStroke")
        if outline then
            outline.Transparency = selected and 0.28 or 0.78
        end
    end

    self.DetailTitle.Text = mode.Name
    self.DetailCategory.Text = mode.Category
    self.DetailStatus.Text = mode.Status
    self.DetailDescription.Text = mode.Description
    self.MechanicsText.Text = "• " .. table.concat(mode.Mechanics, "\n• ")

    local isConfigured = mode.Enabled == true
    self.EnterButton.Active = isConfigured
    self.EnterButton.AutoButtonColor = isConfigured
    self.EnterButton.BackgroundColor3 = isConfigured and colors.AccentWarm or colors.SurfaceRaised
    self.EnterButton.TextColor3 = isConfigured and colors.BackgroundDeep or colors.TextMuted
    self.EnterButton.Text = isConfigured and "ENTER SELECTED MODE" or "DESTINATION NOT CONFIGURED"
    self.EnterStatus.Text = isConfigured
        and "SERVER WILL VALIDATE THE MODE DESTINATION"
        or "MODE DESTINATION IS NOT ENABLED YET"
end

function GameModesScreen:BuildCards()
    local colors = self.Context.Theme.Colors
    local fonts = self.Context.Theme.Fonts

    for _, child in ipairs(self.ModeScroll:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end

    self.Cards = {}
    for index, mode in ipairs(Config.Modes) do
        local card = create("TextButton", {
            Name = mode.Key .. "ModeCard",
            LayoutOrder = index,
            BackgroundColor3 = colors.Surface,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
        }, self.ModeScroll)
        corner(card, 10)
        local outline = stroke(card, colors.Border, 0.86)
        outline.Name = "CardStroke"

        label(card, "ModeName", mode.Name, 12, colors.Text, fonts.Heading,
            UDim2.fromOffset(14, 16), UDim2.new(1, -28, 0, 24))
        label(card, "Category", mode.Category, 8, colors.AccentWarm, fonts.Heading,
            UDim2.fromOffset(14, 47), UDim2.new(1, -28, 0, 16))
        label(card, "Status", mode.Status, 8, colors.TextMuted, fonts.Medium,
            UDim2.fromOffset(14, 77), UDim2.new(1, -28, 0, 20))

        card.Activated:Connect(function()
            self:SelectMode(mode)
        end)

        self.Cards[mode.Key] = card
    end

    local initial
    for _, mode in ipairs(Config.Modes) do
        if mode.Key == self.SelectedKey then
            initial = mode
            break
        end
    end
    if not initial then
        initial = Config.Modes[1]
    end
    self:SelectMode(initial)
end

function GameModesScreen:Open()
    self:Build()
    self.Root.Visible = true
    self:BuildCards()
end

function GameModesScreen:Close()
    if self.Root then
        self.Root.Visible = false
    end
end

return GameModesScreen
