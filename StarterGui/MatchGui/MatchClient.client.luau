-- GACHA LEGENDS - MATCH HUD
-- Install as StarterGui > MatchGui (ScreenGui) > MatchClient (LocalScript).
-- This HUD only sends requests; the server owns all match state and rewards.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local gui = script.Parent
gui.Name = "MatchGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 30

local shared = ReplicatedStorage:WaitForChild("GachaLegendsGame")
local Config = require(shared:WaitForChild("Config"):WaitForChild("MatchConfig"))
local Stellar = ReplicatedStorage:WaitForChild("StellarOdyssey")
local GetCharacterData = Stellar:WaitForChild("GetCharacterData")
local remotes = shared:WaitForChild("Remotes", 15)

local colors = {
    Background = Color3.fromRGB(11, 11, 12),
    Surface = Color3.fromRGB(22, 21, 19),
    Raised = Color3.fromRGB(39, 36, 30),
    Gold = Color3.fromRGB(224, 187, 112),
    Text = Color3.fromRGB(244, 241, 233),
    Muted = Color3.fromRGB(166, 158, 143),
    Success = Color3.fromRGB(135, 190, 145),
    Danger = Color3.fromRGB(213, 105, 105),
}

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end

local root = create("Frame", {
    Name = "MatchHudRoot",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 16),
    Size = UDim2.new(0.92, 0, 0, 64),
    BackgroundColor3 = colors.Background,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    Visible = false,
}, gui)
corner(root, 10)
create("UIStroke", {Color = colors.Gold, Transparency = 0.72, Thickness = 1}, root)

local status = create("TextLabel", {
    Name = "Status",
    Position = UDim2.fromOffset(16, 8),
    Size = UDim2.new(0.58, -16, 0, 20),
    BackgroundTransparency = 1,
    Text = "GACHA LEGENDS  /  READY",
    TextColor3 = colors.Gold,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, root)

local details = create("TextLabel", {
    Name = "Details",
    Position = UDim2.fromOffset(16, 31),
    Size = UDim2.new(0.58, -16, 0, 20),
    BackgroundTransparency = 1,
    Text = "HORDE — / —    03:00    BASE —    COINS —",
    TextColor3 = colors.Muted,
    TextSize = 9,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left,
}, root)

local startButton = create("TextButton", {
    Name = "StartMatch",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.new(0.34, 0, 0, 38),
    BackgroundColor3 = Config.Enabled and colors.Gold or colors.Raised,
    BorderSizePixel = 0,
    AutoButtonColor = Config.Enabled == true,
    Active = Config.Enabled == true,
    Text = Config.Enabled and "START MATCH" or "MODE NOT CONFIGURED",
    TextColor3 = Config.Enabled and colors.Background or colors.Muted,
    TextSize = 9,
    Font = Enum.Font.GothamBold,
}, root)
corner(startButton, 7)

local deployPanel = create("Frame", {
    Name = "DeployPanel",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -18),
    Size = UDim2.new(0.94, 0, 0, 78),
    BackgroundColor3 = colors.Background,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    Visible = false,
}, gui)
corner(deployPanel, 10)
create("UIStroke", {Color = colors.Gold, Transparency = 0.72, Thickness = 1}, deployPanel)

local unitList = create("ScrollingFrame", {
    Name = "UnitList",
    Position = UDim2.fromOffset(10, 8),
    Size = UDim2.new(0.62, -10, 1, -16),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.X,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = colors.Gold,
}, deployPanel)
create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
    VerticalAlignment = Enum.VerticalAlignment.Center,
}, unitList)

local upgradeButton = create("TextButton", {
    Name = "UpgradeUnit",
    Position = UDim2.new(0.64, 0, 0, 12),
    Size = UDim2.new(0.16, -4, 0, 52),
    BackgroundColor3 = colors.Raised,
    BorderSizePixel = 0,
    Text = "UPGRADE",
    TextColor3 = colors.Gold,
    TextSize = 8,
    Font = Enum.Font.GothamBold,
    Active = false,
}, deployPanel)
corner(upgradeButton, 7)

local sellButton = create("TextButton", {
    Name = "SellUnit",
    Position = UDim2.new(0.82, 0, 0, 12),
    Size = UDim2.new(0.16, -4, 0, 52),
    BackgroundColor3 = colors.Raised,
    BorderSizePixel = 0,
    Text = "SELL",
    TextColor3 = colors.Text,
    TextSize = 8,
    Font = Enum.Font.GothamBold,
    Active = false,
}, deployPanel)
corner(sellButton, 7)

local activeMatch = false
local selectedUnitKey = nil
local selectedUnitModel = nil
local unitButtonsLoaded = false

local function setStatus(text, color)
    status.Text = string.upper(tostring(text))
    status.TextColor3 = color or colors.Gold
end

if not remotes then
    setStatus("MATCH SERVER NOT INSTALLED", colors.Danger)
else
    local requestStart = remotes:WaitForChild("RequestMatchStart", 10)
    local matchStateUpdated = remotes:WaitForChild("MatchStateUpdated", 10)
    local matchEnded = remotes:WaitForChild("MatchEnded", 10)
    local requestPlacement = remotes:WaitForChild("RequestUnitPlacement", 10)
    local requestUpgrade = remotes:WaitForChild("RequestUnitUpgrade", 10)
    local requestSell = remotes:WaitForChild("RequestUnitSell", 10)

    local function loadDeployableUnits()
        for _, child in ipairs(unitList:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        selectedUnitKey = nil
        unitButtonsLoaded = true

        local ok, data = pcall(function() return GetCharacterData:InvokeServer() end)
        if not ok or type(data) ~= "table" or data.Success ~= true then return end
        local equipped = data.EquippedTeam or {}
        local owned = data.Characters or {}

        for unitKey, definition in pairs(Config.Units or {}) do
            local characterKey = definition.CharacterKey or unitKey
            local isEquipped = false
            for _, equippedKey in pairs(equipped) do
                if equippedKey == characterKey then isEquipped = true break end
            end
            if definition.Enabled == true and isEquipped and (tonumber(owned[characterKey]) or 0) > 0 then
                local button = create("TextButton", {
                    Size = UDim2.fromOffset(112, 52),
                    BackgroundColor3 = colors.Raised,
                    BorderSizePixel = 0,
                    Text = string.upper(tostring(definition.DisplayName or unitKey)),
                    TextColor3 = colors.Text,
                    TextSize = 8,
                    Font = Enum.Font.GothamBold,
                }, unitList)
                corner(button, 7)
                button.Activated:Connect(function()
                    selectedUnitKey = unitKey
                    selectedUnitModel = nil
                    upgradeButton.Active = false
                    sellButton.Active = false
                    setStatus("SELECTED UNIT  /  " .. tostring(unitKey), colors.Gold)
                end)
            end
        end
    end

    if not requestStart or not matchStateUpdated or not matchEnded or not requestPlacement or not requestUpgrade or not requestSell then
        setStatus("MATCH REMOTES UNAVAILABLE", colors.Danger)
        startButton.Active = false
    else
        startButton.Activated:Connect(function()
            if not Config.Enabled or activeMatch then return end
            startButton.Active = false
            startButton.Text = "CONNECTING..."
            setStatus("REQUESTING SERVER VALIDATION")
            local ok, response = pcall(function()
                return requestStart:InvokeServer(Config.DefaultMapKey)
            end)
            if not ok or type(response) ~= "table" or response.Success ~= true then
                setStatus(type(response) == "table" and response.Error or "REQUEST FAILED", colors.Danger)
                startButton.Text = "RETRY"
                startButton.Active = Config.Enabled == true
                return
            end
            activeMatch = true
            startButton.Text = "MATCH ACTIVE"
            setStatus("DEPLOYMENT STARTED", colors.Success)
            root.Visible = true
        end)

        matchStateUpdated.OnClientEvent:Connect(function(state)
            if type(state) ~= "table" or state.Success ~= true then return end
            activeMatch = state.State == "Running"
            root.Visible = activeMatch or state.State == "Finished" or state.State == "Aborted"
            deployPanel.Visible = activeMatch
            if activeMatch and not unitButtonsLoaded then loadDeployableUnits() end
            status.Text = string.upper(tostring(state.MapKey or "MATCH")) .. "  /  " .. string.upper(tostring(state.State or ""))
            status.TextColor3 = colors.Gold
            local remaining = math.max(0, tonumber(state.HordeTimeRemaining) or 0)
            local timerText = string.format("%02d:%02d", math.floor(remaining / 60), remaining % 60)
            details.Text = string.format("HORDE %s/%s  %s  BASE %s  COINS %s",
                tostring(state.CurrentHorde or 0),
                tostring(state.TotalHordes or 0),
                timerText,
                tostring(state.BaseHealth or 0),
                tostring(state.Coins or 0))
            startButton.Text = activeMatch and "MATCH ACTIVE" or "START MATCH"
            startButton.Active = Config.Enabled == true and not activeMatch
        end)

        local function selectedUnitAction(remote)
            if not selectedUnitModel then
                setStatus("SELECT A FRIENDLY UNIT FIRST", colors.Danger)
                return
            end
            local ok, response = pcall(function() return remote:InvokeServer(selectedUnitModel) end)
            if ok and type(response) == "table" and response.Success then
                if remote == requestSell then
                    selectedUnitModel = nil
                    upgradeButton.Active = false
                    sellButton.Active = false
                end
                setStatus(remote == requestUpgrade and "UNIT UPGRADED" or "UNIT SOLD", colors.Success)
            else
                setStatus(type(response) == "table" and response.Error or "UNIT ACTION FAILED", colors.Danger)
            end
        end
        upgradeButton.Activated:Connect(function() selectedUnitAction(requestUpgrade) end)
        sellButton.Activated:Connect(function() selectedUnitAction(requestSell) end)

        UserInputService.InputBegan:Connect(function(input, processed)
            if not activeMatch or processed then return end
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Touch then return end
            local point = Vector2.new(input.Position.X, input.Position.Y)
            if #playerGui:GetGuiObjectsAtPosition(point.X, point.Y) > 0 then return end
            local camera = workspace.CurrentCamera
            if not camera then return end
            local ray = camera:ViewportPointToRay(point.X, point.Y)
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = {localPlayer.Character}
            local hit = workspace:Raycast(ray.Origin, ray.Direction * 1200, params)
            if not hit then return end

            local model = nil
            local ancestor = hit.Instance
            while ancestor and ancestor ~= workspace do
                if ancestor:IsA("Model") and ancestor:GetAttribute("MatchId") then
                    model = ancestor
                    break
                end
                ancestor = ancestor.Parent
            end
            if model and model:GetAttribute("OwnerUserId") == localPlayer.UserId
                and model:GetAttribute("UnitKey") then
                selectedUnitModel = model
                selectedUnitKey = nil
                upgradeButton.Active = true
                sellButton.Active = true
                setStatus("SELECTED UNIT  /  " .. tostring(model:GetAttribute("UnitKey")) .. "  LV." .. tostring(model:GetAttribute("Level") or 1), colors.Gold)
                return
            end

            if selectedUnitKey and requestPlacement then
                local ok, response = pcall(function()
                    return requestPlacement:InvokeServer(selectedUnitKey, hit.Position)
                end)
                if ok and type(response) == "table" and response.Success then
                    setStatus("UNIT DEPLOYED  /  " .. tostring(response.UnitKey), colors.Success)
                    details.Text = "UNITS " .. tostring(response.UnitCount or 0) .. "    COINS " .. tostring(response.Coins or 0)
                else
                    setStatus(type(response) == "table" and response.Error or "PLACEMENT FAILED", colors.Danger)
                end
            end
        end)

        matchEnded.OnClientEvent:Connect(function(result)
            activeMatch = false
            deployPanel.Visible = false
            unitButtonsLoaded = false
            selectedUnitKey = nil
            selectedUnitModel = nil
            upgradeButton.Active = false
            sellButton.Active = false
            if type(result) ~= "table" then return end
            local outcome = tostring(result.Outcome or "MATCH ENDED")
            setStatus(outcome, outcome == "Victory" and colors.Success or colors.Danger)
            startButton.Text = "START MATCH"
            startButton.Active = Config.Enabled == true
            task.delay(8, function()
                if not activeMatch then root.Visible = false end
            end)
        end)
    end
end

if Config.Enabled == true then
    root.Visible = true
    startButton.Active = true
else
    root.Visible = false
end
