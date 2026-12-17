-- GACHA LEGENDS - SUMMON INTERACTION
-- Workspace > Interactions > SummonPart > OpenSummon
-- SummonPart may be a Folder or a single BasePart. Touch listeners are
-- attached only to actual BaseParts, never to the container Folder.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local triggerContainer = script.Parent
local stellarFolder = ReplicatedStorage:WaitForChild("StellarOdyssey")
local openSummonRemote = stellarFolder:WaitForChild("OpenSummon")

local debounce = {}
local connections = {}

local function onTouched(hit)
    if not hit then return end
    local character = hit:FindFirstAncestorOfClass("Model")
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return end
    local player = Players:GetPlayerFromCharacter(character)
    if not player or debounce[player] then return end

    debounce[player] = true
    openSummonRemote:FireClient(player)
    task.delay(2, function() debounce[player] = nil end)
end

local function bindTouch(part)
    if not part:IsA("BasePart") or connections[part] then return end
    connections[part] = part.Touched:Connect(onTouched)
end

if triggerContainer:IsA("BasePart") then
    bindTouch(triggerContainer)
else
    for _, descendant in ipairs(triggerContainer:GetDescendants()) do
        bindTouch(descendant)
    end
    triggerContainer.DescendantAdded:Connect(bindTouch)
end

Players.PlayerRemoving:Connect(function(player)
    debounce[player] = nil
end)
