-- GACHA LEGENDS - MATCH HUD
-- Install as StarterGui > MatchGui (ScreenGui) > MatchClient (LocalScript).
-- This HUD only sends requests; the server owns all match state and rewards.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local gui = script.Parent
gui.Name = "MatchGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 30

local shared = ReplicatedStorage:WaitForChild("GachaLegendsGame")
local Config = require(shared:WaitForChild("Config"):WaitForChild("MatchConfig"))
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
    Text = "WAVE —    BASE —    COINS —",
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

local activeMatch = false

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

    if not requestStart or not matchStateUpdated or not matchEnded then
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
            status.Text = string.upper(tostring(state.MapKey or "MATCH")) .. "  /  " .. string.upper(tostring(state.State or ""))
            status.TextColor3 = colors.Gold
            details.Text = string.format("WAVE %s / %s    BASE %s    COINS %s    UNITS %s/%s",
                tostring(state.CurrentWave or 0),
                tostring(state.TotalWaves or 0),
                tostring(state.BaseHealth or 0),
                tostring(state.Coins or 0),
                tostring(state.UnitCount or 0),
                tostring(state.UnitLimit or 6))
            startButton.Text = activeMatch and "MATCH ACTIVE" or "START MATCH"
            startButton.Active = Config.Enabled == true and not activeMatch
        end)

        matchEnded.OnClientEvent:Connect(function(result)
            activeMatch = false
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
