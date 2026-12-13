-- GACHA LEGENDS - UI BOOTSTRAP
-- StarterPlayer > StarterPlayerScripts > GachaLegendsUI (LocalScript)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local folder = ReplicatedStorage:WaitForChild("GachaLegendsUI")
local screens = folder:WaitForChild("Screens")

local Theme = require(folder:WaitForChild("Theme"))
local Components = require(folder:WaitForChild("Components"))
local Registry = require(folder:WaitForChild("ScreenRegistry"))
local HomeScreen = require(screens:WaitForChild("HomeScreen"))

local home = HomeScreen.new(playerGui, Theme, Components, function(key)
    if key == "Home" then
        Registry.Open("Home")
        return
    end

    if Registry.Get(key) then
        Registry.Open(key)
    else
        warn("[GachaLegendsUI] Screen not installed yet:", key)
    end
end)

Registry.Register("Home", home)
Registry.Open("Home")
