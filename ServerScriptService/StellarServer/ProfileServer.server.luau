-- GACHA LEGENDS - PROFILE REMOTE SERVER
-- ServerScriptService > StellarServer > ProfileServer

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("GachaLegendsUI")
local ProfileService = require(script.Parent:WaitForChild("ProfileService"))

local remotes = Shared:FindFirstChild("Remotes")
if not remotes then
    remotes = Instance.new("Folder")
    remotes.Name = "Remotes"
    remotes.Parent = Shared
end

local remote = remotes:FindFirstChild("GetProfileSummary")
if remote and not remote:IsA("RemoteFunction") then
    error("GetProfileSummary remote has an unexpected class")
end
if not remote then
    remote = Instance.new("RemoteFunction")
    remote.Name = "GetProfileSummary"
    remote.Parent = remotes
end

remote.OnServerInvoke = function(player)
    return ProfileService.GetSummary(player)
end

print("[GachaLegends Profile] Profile summary remote initialized.")
