-- GACHA LEGENDS - MAIN UI CONTROLLER
-- StarterPlayer > StarterPlayerScripts > Main.client
-- Creates the shared shell and routes navigation to registered screens.
-- Individual screens never own or destroy this ScreenGui.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local shared = ReplicatedStorage:WaitForChild("GachaLegendsUI")
local Theme = require(shared:WaitForChild("Theme"))
local Components = require(shared:WaitForChild("Components"))
local Registry = require(shared:WaitForChild("ScreenRegistry"))
local NavigationConfig = require(shared:WaitForChild("Config"):WaitForChild("NavigationConfig"))
local HomeScreenModule = require(shared:WaitForChild("Screens"):WaitForChild("HomeScreen"))

local colors = Theme.Colors
local gui = Instance.new("ScreenGui")
gui.Name = "GachaLegendsGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 20
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local shell = Instance.new("Frame")
shell.Name = "Shell"
shell.Size = UDim2.fromScale(1, 1)
shell.BackgroundColor3 = colors.Background
shell.BorderSizePixel = 0
shell.Parent = gui

local side = Instance.new("Frame")
side.Name = "Navigation"
side.Size = UDim2.new(0, Theme.Layout.SideRailWidth + 118, 1, 0)
side.BackgroundColor3 = colors.BackgroundDeep
side.BorderSizePixel = 0
side.Parent = shell

local sideStroke = Instance.new("UIStroke")
sideStroke.Color = colors.Border
sideStroke.Transparency = 0.88
sideStroke.Parent = side

local brand = Instance.new("TextLabel")
brand.Name = "Brand"
brand.Position = UDim2.fromOffset(20, 22)
brand.Size = UDim2.new(1, -36, 0, 46)
brand.BackgroundTransparency = 1
brand.Text = "GACHA\nLEGENDS"
brand.TextColor3 = colors.Text
brand.TextSize = 17
brand.Font = Theme.Fonts.Display
brand.TextXAlignment = Enum.TextXAlignment.Left
brand.TextYAlignment = Enum.TextYAlignment.Center
brand.Parent = side

local navScroll = Instance.new("ScrollingFrame")
navScroll.Name = "NavigationList"
navScroll.Position = UDim2.fromOffset(12, 92)
navScroll.Size = UDim2.new(1, -24, 1, -164)
navScroll.BackgroundTransparency = 1
navScroll.BorderSizePixel = 0
navScroll.ScrollBarThickness = 2
navScroll.ScrollBarImageColor3 = colors.Border
navScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
navScroll.CanvasSize = UDim2.new()
navScroll.Parent = side

local navLayout = Instance.new("UIListLayout")
navLayout.Padding = UDim.new(0, 7)
navLayout.SortOrder = Enum.SortOrder.LayoutOrder
navLayout.Parent = navScroll

local header = Instance.new("Frame")
header.Name = "GlobalHeader"
header.Position = UDim2.new(0, side.Size.X.Offset, 0, 0)
header.Size = UDim2.new(1, -side.Size.X.Offset, 0, Theme.Layout.HeaderHeight)
header.BackgroundColor3 = colors.Background
header.BorderSizePixel = 0
header.Parent = shell

local headerLine = Instance.new("Frame")
headerLine.Position = UDim2.new(0, 0, 1, -1)
headerLine.Size = UDim2.new(1, 0, 0, 1)
headerLine.BackgroundColor3 = colors.Border
headerLine.BackgroundTransparency = 0.82
headerLine.BorderSizePixel = 0
headerLine.Parent = header

local pageTitle = Instance.new("TextLabel")
pageTitle.Name = "PageTitle"
pageTitle.Position = UDim2.fromOffset(28, 0)
pageTitle.Size = UDim2.new(0.5, -28, 1, 0)
pageTitle.BackgroundTransparency = 1
pageTitle.Text = "HOME"
pageTitle.TextColor3 = colors.Text
pageTitle.TextSize = 15
pageTitle.Font = Theme.Fonts.Heading
pageTitle.TextXAlignment = Enum.TextXAlignment.Left
pageTitle.Parent = header

local currency = Instance.new("TextLabel")
currency.Name = "CurrencyDisplay"
currency.AnchorPoint = Vector2.new(1, 0.5)
currency.Position = UDim2.new(1, -24, 0.5, 0)
currency.Size = UDim2.fromOffset(160, 34)
currency.BackgroundColor3 = colors.Surface
currency.BorderSizePixel = 0
currency.Text = "AZURAS   —"
currency.TextColor3 = colors.AccentWarm
currency.TextSize = 12
currency.Font = Theme.Fonts.Heading
currency.Parent = header
local currencyCorner = Instance.new("UICorner")
currencyCorner.CornerRadius = UDim.new(0, 7)
currencyCorner.Parent = currency
local currencyStroke = Instance.new("UIStroke")
currencyStroke.Color = colors.Border
currencyStroke.Transparency = 0.78
currencyStroke.Parent = currency

local content = Instance.new("Frame")
content.Name = "ScreenContent"
content.Position = UDim2.new(0, side.Size.X.Offset, 0, Theme.Layout.HeaderHeight)
content.Size = UDim2.new(1, -side.Size.X.Offset, 1, -Theme.Layout.HeaderHeight)
content.BackgroundTransparency = 1
content.ClipsDescendants = true
content.Parent = shell

local pagePadding = Instance.new("UIPadding")
pagePadding.PaddingTop = UDim.new(0, 28)
pagePadding.PaddingBottom = UDim.new(0, 24)
pagePadding.PaddingLeft = UDim.new(0, 30)
pagePadding.PaddingRight = UDim.new(0, 30)
pagePadding.Parent = content

local activeButtons = {}
local currentKey = nil

local function showPlaceholder(key, labelText)
    for _, child in ipairs(content:GetChildren()) do
        if child:IsA("GuiObject") and child.Name ~= "UIPadding" then
            child.Visible = false
        end
    end

    local placeholder = content:FindFirstChild("FutureScreen")
    if not placeholder then
        placeholder = Instance.new("Frame")
        placeholder.Name = "FutureScreen"
        placeholder.Size = UDim2.fromScale(1, 1)
        placeholder.BackgroundTransparency = 1
        placeholder.Parent = content

        local title = Instance.new("TextLabel")
        title.Name = "Title"
        title.Position = UDim2.fromScale(0, 0.36)
        title.Size = UDim2.new(1, 0, 0, 44)
        title.BackgroundTransparency = 1
        title.TextColor3 = colors.Text
        title.TextSize = 25
        title.Font = Theme.Fonts.Display
        title.Parent = placeholder

        local detail = Instance.new("TextLabel")
        detail.Name = "Detail"
        detail.Position = UDim2.fromScale(0, 0.36)
        detail.Size = UDim2.new(1, 0, 0, 82)
        detail.BackgroundTransparency = 1
        detail.TextColor3 = colors.TextSecondary
        detail.TextSize = 13
        detail.Font = Theme.Fonts.Body
        detail.TextWrapped = true
        detail.Parent = placeholder
    end
    placeholder.Visible = true
    placeholder.Title.Text = string.upper(labelText)
    placeholder.Detail.Text = "This module is part of the Gacha Legends build plan. Its dedicated screen will be connected here without changing the shared navigation."
end

local function navigate(key, labelText)
    if currentKey == key then return end
    if currentKey then
        Registry.CloseActive("Navigation")
    end

    currentKey = key
    pageTitle.Text = string.upper(labelText or key)

    for buttonKey, button in pairs(activeButtons) do
        local selected = buttonKey == key
        button.BackgroundColor3 = selected and colors.SurfaceRaised or colors.BackgroundDeep
        button.TextColor3 = selected and colors.AccentWarm or colors.TextSecondary
    end

    if Registry.Get(key) then
        local placeholder = content:FindFirstChild("FutureScreen")
        if placeholder then placeholder.Visible = false end
        Registry.Open(key)
    else
        showPlaceholder(key, labelText or key)
    end
end

local function makeNavButton(item, order)
    local button = Instance.new("TextButton")
    button.Name = item.Key .. "NavigationButton"
    button.LayoutOrder = order
    button.Size = UDim2.new(1, 0, 0, 38)
    button.BackgroundColor3 = colors.BackgroundDeep
    button.BorderSizePixel = 0
    button.AutoButtonColor = false
    button.Text = "   " .. item.Short .. "     " .. item.Label
    button.TextColor3 = colors.TextSecondary
    button.TextSize = 11
    button.Font = Theme.Fonts.Medium
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.Parent = navScroll

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button

    local line = Instance.new("UIStroke")
    line.Color = colors.Border
    line.Transparency = 1
    line.Parent = button

    button.Activated:Connect(function()
        navigate(item.Key, item.Label)
    end)
    activeButtons[item.Key] = button
end

local order = 0
for _, group in ipairs(NavigationConfig.Groups) do
    order += 1
    local groupLabel = Instance.new("TextLabel")
    groupLabel.LayoutOrder = order
    groupLabel.Size = UDim2.new(1, 0, 0, 20)
    groupLabel.BackgroundTransparency = 1
    groupLabel.Text = group.Name
    groupLabel.TextColor3 = colors.TextMuted
    groupLabel.TextSize = 9
    groupLabel.Font = Theme.Fonts.Heading
    groupLabel.TextXAlignment = Enum.TextXAlignment.Left
    groupLabel.Parent = navScroll

    for _, item in ipairs(group.Items) do
        order += 1
        makeNavButton(item, order)
    end
end

local footer = Instance.new("Frame")
footer.Name = "NavigationFooter"
footer.AnchorPoint = Vector2.new(0, 1)
footer.Position = UDim2.new(0, 12, 1, -14)
footer.Size = UDim2.new(1, -24, 0, 72)
footer.BackgroundTransparency = 1
footer.Parent = side

local footerLayout = Instance.new("UIListLayout")
footerLayout.Padding = UDim.new(0, 6)
footerLayout.Parent = footer

for _, item in ipairs(NavigationConfig.FooterItems) do
    local button = Instance.new("TextButton")
    button.Name = item.Key .. "NavigationButton"
    button.Size = UDim2.new(1, 0, 0, 32)
    button.BackgroundColor3 = colors.BackgroundDeep
    button.BorderSizePixel = 0
    button.AutoButtonColor = false
    button.Text = "   " .. item.Short .. "     " .. item.Label
    button.TextColor3 = colors.TextSecondary
    button.TextSize = 10
    button.Font = Theme.Fonts.Medium
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.Parent = footer
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button
    button.Activated:Connect(function()
        navigate(item.Key, item.Label)
    end)
    activeButtons[item.Key] = button
end

local context = {
    Theme = Theme,
    Components = Components,
    Content = content,
    Navigate = function(key)
        local labelText = key
        for _, group in ipairs(NavigationConfig.Groups) do
            for _, item in ipairs(group.Items) do
                if item.Key == key then labelText = item.Label end
            end
        end
        for _, item in ipairs(NavigationConfig.FooterItems) do
            if item.Key == key then labelText = item.Label end
        end
        navigate(key, labelText)
    end,
}

local homeScreen = HomeScreenModule.new(context)
Registry.Register("Home", homeScreen)

-- Initial route
navigate("Home", "HOME")

print("[GachaLegendsUI] Shared navigation initialized.")
