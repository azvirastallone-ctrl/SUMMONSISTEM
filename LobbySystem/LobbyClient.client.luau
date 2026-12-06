-- GACHA LEGENDS - LOBBY CLIENT
-- StarterPlayer > StarterPlayerScripts > LobbyClient

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local transitionRemote = ReplicatedStorage
    :WaitForChild("LobbySystem")
    :WaitForChild("LobbyTransition")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LobbyTransitionGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 1000
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local fade = Instance.new("Frame")
fade.Name = "Fade"
fade.Size = UDim2.fromScale(1, 1)
fade.BackgroundColor3 = Color3.fromRGB(5, 6, 12)
fade.BackgroundTransparency = 1
fade.BorderSizePixel = 0
fade.ZIndex = 10
fade.Parent = screenGui

local activeTween

local function playFade(targetTransparency, duration)
    if activeTween then
        activeTween:Cancel()
        activeTween = nil
    end

    activeTween = TweenService:Create(
        fade,
        TweenInfo.new(math.max(0.05, tonumber(duration) or 0.25), Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {BackgroundTransparency = targetTransparency}
    )
    activeTween:Play()
end

transitionRemote.OnClientEvent:Connect(function(action, duration)
    if action == "FadeOut" then
        playFade(0, duration)
    elseif action == "FadeIn" then
        playFade(1, duration)
    end
end)
