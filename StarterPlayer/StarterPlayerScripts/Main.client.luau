--========================================================
-- GACHA LEGENDS - MAIN UI CONTROLLER
-- Install as:
-- StarterPlayer > StarterPlayerScripts > Main (LocalScript)
--
-- Owns the shared ScreenGui, global header, navigation and routing.
-- Individual screen modules are registered through ScreenRegistry.
-- This script never creates gameplay data or calls gameplay remotes.
--========================================================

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
local LegacyScreenAdapter = require(shared:WaitForChild("Screens"):WaitForChild("LegacyScreenAdapter"))
local GameModesScreenModule = require(shared:WaitForChild("Screens"):WaitForChild("GameModesScreen"))
local EnchantmentScreenModule = require(shared:WaitForChild("Screens"):WaitForChild("EnchantmentScreen"))
local FeaturePageScreenModule = require(shared:WaitForChild("Screens"):WaitForChild("FeaturePageScreen"))
local BattlePassScreenModule = require(shared:WaitForChild("Screens"):WaitForChild("BattlePassScreen"))
local MissionsScreenModule = require(shared:WaitForChild("Screens"):WaitForChild("MissionsScreen"))
local TeamScreenModule = require(shared:WaitForChild("Screens"):WaitForChild("TeamScreen"))
local PartyScreenModule = require(shared:WaitForChild("Screens"):WaitForChild("PartyScreen"))
local SettingsScreenModule = require(shared:WaitForChild("Screens"):WaitForChild("SettingsScreen"))
local ProfileScreenModule = require(shared:WaitForChild("Screens"):WaitForChild("ProfileScreen"))

local colors = Theme.Colors
local fonts = Theme.Fonts
local layout = Theme.Layout

local NAV_WIDTH = 222
local NAV_COMPACT_WIDTH = 76
local HEADER_HEIGHT = layout.HeaderHeight or 68
local MOTION = layout.MotionFast or 0.12

-- Only replace this system's own GUI if the LocalScript is restarted.
local previousGui = playerGui:FindFirstChild("GachaLegendsGui")
if previousGui then
    previousGui:Destroy()
end
local previousPhoneOverlay = playerGui:FindFirstChild("GachaLegendsPhoneOverlay")
if previousPhoneOverlay then
    previousPhoneOverlay:Destroy()
end

local function create(className, properties, parent)
    return Components.Create(className, properties, parent)
end

local function addCorner(parent, radius)
    return Components.Corner(parent, radius)
end

local function addStroke(parent, transparency, thickness)
    return Components.Stroke(parent, colors.Border, transparency, thickness)
end

local gui = create("ScreenGui", {
    Name = "GachaLegendsGui",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 20,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

-- Keep the floating PHONE control above legacy app ScreenGuis such as CharactersGui.
-- The main app shell remains at DisplayOrder 20; only this small launcher uses a higher layer.
local phoneOverlayGui = create("ScreenGui", {
    Name = "GachaLegendsPhoneOverlay",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local shell = create("Frame", {
    Name = "Shell",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = colors.Background,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
}, gui)

local navigation = create("Frame", {
    Name = "Navigation",
    Size = UDim2.new(0, NAV_WIDTH, 1, 0),
    BackgroundColor3 = colors.BackgroundDeep,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, shell)
navigation.Visible = false
addStroke(navigation, 0.86, 1)

local brand = create("TextLabel", {
    Name = "Brand",
    Position = UDim2.fromOffset(22, 20),
    Size = UDim2.new(1, -42, 0, 58),
    BackgroundTransparency = 1,
    Text = "GACHA\nLEGENDS",
    TextColor3 = colors.Text,
    TextSize = 21,
    Font = fonts.Display,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Center,
}, navigation)

local brandCaption = create("TextLabel", {
    Name = "BrandCaption",
    Position = UDim2.fromOffset(23, 78),
    Size = UDim2.new(1, -44, 0, 16),
    BackgroundTransparency = 1,
    Text = "THE ODYSSEY BEGINS",
    TextColor3 = colors.AccentWarm,
    TextSize = 8,
    Font = fonts.Heading,
    TextXAlignment = Enum.TextXAlignment.Left,
}, navigation)

local navDivider = create("Frame", {
    Name = "BrandDivider",
    Position = UDim2.fromOffset(20, 104),
    Size = UDim2.new(1, -40, 0, 1),
    BackgroundColor3 = colors.Border,
    BackgroundTransparency = 0.76,
    BorderSizePixel = 0,
}, navigation)

local navScroll = create("ScrollingFrame", {
    Name = "NavigationList",
    Position = UDim2.fromOffset(12, 118),
    Size = UDim2.new(1, -24, 1, -204),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = colors.Border,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
}, navigation)

create("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, navScroll)

local footer = create("Frame", {
    Name = "NavigationFooter",
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 12, 1, -12),
    Size = UDim2.new(1, -24, 0, 72),
    BackgroundTransparency = 1,
}, navigation)

create("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, footer)

local header = create("Frame", {
    Name = "GlobalHeader",
    Position = UDim2.new(0, NAV_WIDTH, 0, 0),
    Size = UDim2.new(1, -NAV_WIDTH, 0, HEADER_HEIGHT),
    BackgroundColor3 = colors.BackgroundDeep,
    BackgroundTransparency = 0.18,
    BorderSizePixel = 0,
}, shell)
header.Visible = false

create("Frame", {
    Name = "HeaderDivider",
    Position = UDim2.new(0, 0, 1, -1),
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = colors.Border,
    BackgroundTransparency = 0.84,
    BorderSizePixel = 0,
}, header)

local pageTitle = create("TextLabel", {
    Name = "PageTitle",
    Position = UDim2.fromOffset(28, 0),
    Size = UDim2.new(0.55, -28, 1, 0),
    BackgroundTransparency = 1,
    Text = "HOME",
    TextColor3 = colors.Text,
    TextSize = 15,
    Font = fonts.Heading,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local pageEyebrow = create("TextLabel", {
    Name = "PageEyebrow",
    Position = UDim2.fromOffset(28, 43),
    Size = UDim2.new(0.55, -28, 0, 13),
    BackgroundTransparency = 1,
    Text = "GACHA LEGENDS  /  MAIN MENU",
    TextColor3 = colors.TextMuted,
    TextSize = 8,
    Font = fonts.Medium,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local wallet = create("Frame", {
    Name = "Wallet",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -24, 0.5, 0),
    Size = UDim2.fromOffset(166, 36),
    BackgroundColor3 = colors.Surface,
    BorderSizePixel = 0,
}, header)
addCorner(wallet, 7)
addStroke(wallet, 0.78, 1)

local walletLabel = create("TextLabel", {
    Name = "AzurasLabel",
    Position = UDim2.fromOffset(12, 0),
    Size = UDim2.new(1, -24, 1, 0),
    BackgroundTransparency = 1,
    Text = "AZURAS     —",
    TextColor3 = colors.AccentWarm,
    TextSize = 11,
    Font = fonts.Heading,
    TextXAlignment = Enum.TextXAlignment.Left,
}, wallet)

local content = create("Frame", {
    Name = "ScreenContent",
    Position = UDim2.fromScale(0, 0),
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
}, shell)

local contentPadding = create("UIPadding", {
    PaddingTop = UDim.new(0, 0),
    PaddingBottom = UDim.new(0, 0),
    PaddingLeft = UDim.new(0, 0),
    PaddingRight = UDim.new(0, 0),
}, content)

local activeButtons = {}
local currentKey = nil
local placeholder

local function setButtonSelected(button, selected)
    local targetColor = selected and colors.SurfaceRaised or colors.BackgroundDeep
    local targetText = selected and colors.AccentWarm or colors.TextSecondary
    TweenService:Create(button, TweenInfo.new(MOTION), {
        BackgroundColor3 = targetColor,
        TextColor3 = targetText,
    }):Play()

    local outline = button:FindFirstChild("SelectionStroke")
    if outline then
        TweenService:Create(outline, TweenInfo.new(MOTION), {
            Transparency = selected and 0.48 or 1,
        }):Play()
    end
end

local function updateNavigationSelection(key)
    for buttonKey, button in pairs(activeButtons) do
        setButtonSelected(button, buttonKey == key)
    end
end

local function setPlaceholder(key, labelText)
    for _, child in ipairs(content:GetChildren()) do
        if child:IsA("GuiObject") and child ~= contentPadding then
            child.Visible = false
        end
    end

    if not placeholder then
        placeholder = create("Frame", {
            Name = "DevelopmentPlaceholder",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
        }, content)

        local marker = create("TextLabel", {
            Name = "Marker",
            Position = UDim2.new(0, 0, 0.34, 0),
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Text = "GACHA LEGENDS  /  MODULE IN DEVELOPMENT",
            TextColor3 = colors.AccentWarm,
            TextSize = 9,
            Font = fonts.Heading,
            TextXAlignment = Enum.TextXAlignment.Center,
        }, placeholder)

        local title = create("TextLabel", {
            Name = "Title",
            Position = UDim2.new(0, 0, 0.40, 0),
            Size = UDim2.new(1, 0, 0, 48),
            BackgroundTransparency = 1,
            TextColor3 = colors.Text,
            TextSize = 26,
            Font = fonts.Display,
            TextXAlignment = Enum.TextXAlignment.Center,
        }, placeholder)

        local detail = create("TextLabel", {
            Name = "Detail",
            Position = UDim2.new(0.15, 0, 0.49, 0),
            Size = UDim2.new(0.7, 0, 0, 54),
            BackgroundTransparency = 1,
            TextColor3 = colors.TextSecondary,
            TextSize = 12,
            Font = fonts.Body,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Top,
        }, placeholder)

        create("Frame", {
            Name = "AccentLine",
            Position = UDim2.new(0.46, 0, 0.57, 0),
            Size = UDim2.new(0.08, 0, 0, 2),
            BackgroundColor3 = colors.AccentWarm,
            BorderSizePixel = 0,
        }, placeholder)
    end

    placeholder.Title.Text = string.upper(labelText or key)
    placeholder.Detail.Text = "This module is part of the Gacha Legends build plan. Its dedicated interface will be connected here without replacing the existing game systems."
    placeholder.Visible = true
end

local floatingPhoneButton

local function navigate(key, labelText)
    if type(key) ~= "string" or key == "" or currentKey == key then
        return
    end

    Registry.CloseActive("Navigation")
    currentKey = key

    local isPhoneHub = key == "Home"
    shell.Visible = not isPhoneHub
    if floatingPhoneButton then
        floatingPhoneButton.Visible = not isPhoneHub
    end

    local displayName = labelText or key
    pageTitle.Text = string.upper(displayName)
    pageEyebrow.Text = "GACHA LEGENDS  /  " .. string.upper(displayName)
    updateNavigationSelection(key)

    if Registry.Get(key) then
        if placeholder then
            placeholder.Visible = false
        end
        Registry.Open(key)
    else
        setPlaceholder(key, displayName)
    end
end

floatingPhoneButton = create("TextButton", {
    Name = "OpenPhoneButton",
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -24, 1, -24),
    Size = UDim2.fromOffset(64, 48),
    BackgroundColor3 = colors.SurfaceRaised,
    BorderSizePixel = 0,
    AutoButtonColor = true,
    Text = "PHONE",
    TextColor3 = colors.AccentWarm,
    TextSize = 10,
    Font = fonts.Heading,
    Visible = false,
    ZIndex = 60,
}, phoneOverlayGui)
addCorner(floatingPhoneButton, 12)
addStroke(floatingPhoneButton, 0.45, 1)
floatingPhoneButton.Activated:Connect(function()
    navigate("Home", "PHONE")
end)

local function makeNavigationButton(item, parent, order)
    local button = create("TextButton", {
        Name = item.Key .. "NavigationButton",
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = colors.BackgroundDeep,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = item.Label,
        TextColor3 = colors.TextSecondary,
        TextSize = 10,
        Font = fonts.Medium,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)

    addCorner(button, 6)
    create("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 8),
    }, button)

    create("UIStroke", {
        Name = "SelectionStroke",
        Color = colors.AccentWarm,
        Transparency = 1,
        Thickness = 1,
    }, button)

    button.MouseEnter:Connect(function()
        if currentKey ~= item.Key then
            TweenService:Create(button, TweenInfo.new(MOTION), {
                BackgroundColor3 = colors.SurfaceHover,
            }):Play()
        end
    end)

    button.MouseLeave:Connect(function()
        if currentKey ~= item.Key then
            TweenService:Create(button, TweenInfo.new(MOTION), {
                BackgroundColor3 = colors.BackgroundDeep,
            }):Play()
        end
    end)

    button.Activated:Connect(function()
        navigate(item.Key, item.Label)
    end)

    activeButtons[item.Key] = button
    return button
end

local order = 0
for _, group in ipairs(NavigationConfig.Groups) do
    order += 1
    local heading = create("TextLabel", {
        Name = group.Name .. "Heading",
        LayoutOrder = order * 100,
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Text = group.Name,
        TextColor3 = colors.TextMuted,
        TextSize = 9,
        Font = fonts.Heading,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, navScroll)

    create("UIPadding", {
        PaddingLeft = UDim.new(0, 8),
    }, heading)

    for _, item in ipairs(group.Items) do
        order += 1
        makeNavigationButton(item, navScroll, order * 100)
    end
end

-- Safety fallback: keep PARTY available even if a stale or overridden
-- NavigationConfig is loaded at runtime. Avoid creating a duplicate button.
if not activeButtons.Party then
    makeNavigationButton({
        Key = "Party",
        Label = "PARTY",
        Short = "PT",
    }, navScroll, 500)
    warn("[GachaLegendsUI] PARTY navigation fallback created; check the loaded NavigationConfig.")
end

for index, item in ipairs(NavigationConfig.FooterItems) do
    makeNavigationButton(item, footer, index)
end

local function updateResponsiveLayout()
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end

    local viewport = camera.ViewportSize
    local shouldCompact = viewport.X < 1050

    local navWidth = shouldCompact and NAV_COMPACT_WIDTH or NAV_WIDTH
    navigation.Size = UDim2.new(0, navWidth, 1, 0)
    -- App screens use the full viewport; the legacy navigation and header stay hidden.
    header.Position = UDim2.fromScale(0, 0)
    header.Size = UDim2.fromScale(1, 0)
    content.Position = UDim2.fromScale(0, 0)
    content.Size = UDim2.fromScale(1, 1)

    brand.Visible = not shouldCompact
    brandCaption.Visible = not shouldCompact
    navDivider.Visible = not shouldCompact
    navScroll.Position = UDim2.fromOffset(shouldCompact and 7 or 12, shouldCompact and 24 or 118)
    navScroll.Size = UDim2.new(1, shouldCompact and -14 or -24, 1, -204)
    footer.Position = UDim2.new(0, shouldCompact and 7 or 12, 1, -12)
    footer.Size = UDim2.new(1, shouldCompact and -14 or -24, 0, 72)

    contentPadding.PaddingLeft = UDim.new(0, 0)
    contentPadding.PaddingRight = UDim.new(0, 0)
    contentPadding.PaddingTop = UDim.new(0, 0)
    contentPadding.PaddingBottom = UDim.new(0, 0)

    if floatingPhoneButton then
        local touchLayout = viewport.X < 850
        floatingPhoneButton.Size = UDim2.fromOffset(touchLayout and 76 or 64, touchLayout and 50 or 48)
        floatingPhoneButton.Position = UDim2.new(1, touchLayout and -14 or -24, 1, touchLayout and -14 or -24)
        floatingPhoneButton.TextSize = touchLayout and 11 or 10
    end

    for _, group in ipairs(NavigationConfig.Groups) do
        local heading = navScroll:FindFirstChild(group.Name .. "Heading")
        if heading then
            heading.Visible = not shouldCompact
        end
        for _, item in ipairs(group.Items) do
            local button = activeButtons[item.Key]
            if button then
                button.Text = shouldCompact and item.Short or item.Label
                button.TextXAlignment = shouldCompact and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
                button.TextSize = shouldCompact and 11 or 10
                local padding = button:FindFirstChildOfClass("UIPadding")
                if padding then
                    padding.PaddingLeft = UDim.new(0, shouldCompact and 0 or 12)
                    padding.PaddingRight = UDim.new(0, shouldCompact and 0 or 8)
                end
            end
        end
    end

    for _, item in ipairs(NavigationConfig.FooterItems) do
        local button = activeButtons[item.Key]
        if button then
            button.Text = shouldCompact and item.Short or item.Label
            button.TextXAlignment = shouldCompact and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
            local padding = button:FindFirstChildOfClass("UIPadding")
            if padding then
                padding.PaddingLeft = UDim.new(0, shouldCompact and 0 or 12)
            end
        end
    end

    pageTitle.Position = UDim2.fromOffset(shouldCompact and 18 or 28, 0)
    pageEyebrow.Position = UDim2.fromOffset(shouldCompact and 18 or 28, 43)
    wallet.Position = UDim2.new(1, -16, 0.5, 0)
end

local homeContext = {
    Theme = Theme,
    Components = Components,
    Content = content,
    Overlay = gui,
    OnPhoneDismiss = function()
        Registry.CloseActive("PhoneDismiss")
        currentKey = nil
        if floatingPhoneButton then
            floatingPhoneButton.Visible = true
        end
    end,
    Navigate = function(key)
        local labelText = key
        for _, group in ipairs(NavigationConfig.Groups) do
            for _, item in ipairs(group.Items) do
                if item.Key == key then
                    labelText = item.Label
                    break
                end
            end
        end
        for _, item in ipairs(NavigationConfig.FooterItems) do
            if item.Key == key then
                labelText = item.Label
            end
        end
        navigate(key, labelText)
    end,
}

local function handleExternalClose(screenKey)
    if currentKey ~= screenKey then
        return
    end

    Registry.CloseActive("ExternalClose")
    currentKey = nil
    navigate("Home", "HOME")
end

local homeScreen = HomeScreenModule.new(homeContext)
Registry.Register("Home", homeScreen)
Registry.Register("GameModes", GameModesScreenModule.new(homeContext))
Registry.Register("Enchantment", EnchantmentScreenModule.new(homeContext))
Registry.Register("BattlePass", BattlePassScreenModule.new(homeContext))
Registry.Register("Missions", MissionsScreenModule.new(homeContext))
Registry.Register("Team", TeamScreenModule.new(homeContext))
Registry.Register("Party", PartyScreenModule.new(homeContext))

for _, pageKey in ipairs({
    "Guild",
    "Index",
    "Raids",
    "Events",
}) do
    Registry.Register(pageKey, FeaturePageScreenModule.new(homeContext, pageKey))
end
Registry.Register("Settings", SettingsScreenModule.new(homeContext))
Registry.Register("Profile", ProfileScreenModule.new(homeContext))

-- Register adapters only when the retained legacy controller is present.
-- These adapters open the existing ScreenGuis; they do not rebuild them.
local legacyFolder = ReplicatedStorage:FindFirstChild("StellarOdyssey")
local legacyControllerModule = legacyFolder and legacyFolder:FindFirstChild("UIController")

if legacyControllerModule then
    local LegacyController = require(legacyControllerModule)

    if LegacyController.OpenPage then
        LegacyController.OpenPage.Event:Connect(function(pageKey)
            if type(pageKey) == "string" and Registry.Get(pageKey) then
                navigate(pageKey, pageKey)
            else
                warn("[GachaLegendsUI] Requested page is not registered:", pageKey)
            end
        end)
    end

    if LegacyController.OpenCharacters and LegacyController.CloseCharacters
        and LegacyController.CharactersClosed then
        local charactersAdapter = LegacyScreenAdapter.new(
            "Characters",
            function()
                LegacyController.ShowCharacter(nil, "Navigation")
                return true
            end,
            function()
                LegacyController.HideCharacter("Navigation")
            end,
            LegacyController.CharactersClosed,
            handleExternalClose
        )
        Registry.Register("Characters", charactersAdapter)
    end

    if LegacyController.OpenSummon and LegacyController.CloseSummon
        and LegacyController.SummonClosed then
        local summonAdapter = LegacyScreenAdapter.new(
            "Summon",
            function()
                LegacyController.ShowSummon("Navigation")
                return true
            end,
            function()
                LegacyController.HideSummon("Navigation")
            end,
            LegacyController.SummonClosed,
            handleExternalClose
        )
        Registry.Register("Summon", summonAdapter)
    end

    if LegacyController.OpenShop and LegacyController.CloseShop
        and LegacyController.ShopClosed then
        local shopAdapter = LegacyScreenAdapter.new(
            "Shop",
            function()
                LegacyController.ShowShop("Navigation")
                return true
            end,
            function()
                LegacyController.HideShop("Navigation")
            end,
            LegacyController.ShopClosed,
            handleExternalClose
        )
        Registry.Register("Shop", shopAdapter)
    end

    -- External legacy entry points (world triggers, launchers and in-panel
    -- shortcuts) must enter through the same registry as Home navigation.
    -- Calls originating from an adapter carry "Navigation" and are ignored
    -- here to prevent a navigation loop.
    if LegacyController.OpenCharacters then
        LegacyController.OpenCharacters.Event:Connect(function(_, source)
            if source ~= "Navigation" then
                navigate("Characters", "CHARACTERS")
            end
        end)
    end

    if LegacyController.OpenSummon then
        LegacyController.OpenSummon.Event:Connect(function(source)
            if source ~= "Navigation" then
                navigate("Summon", "SUMMON")
            end
        end)
    end

    if LegacyController.OpenShop then
        LegacyController.OpenShop.Event:Connect(function(source)
            if source ~= "Navigation" then
                navigate("Shop", "SHOP")
            end
        end)
    end
end

local camera = workspace.CurrentCamera
if camera then
    camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveLayout)
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    local newCamera = workspace.CurrentCamera
    if newCamera then
        newCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveLayout)
        updateResponsiveLayout()
    end
end)

updateResponsiveLayout()
navigate("Home", "HOME")

print("[GachaLegendsUI] Main navigation initialized.")
