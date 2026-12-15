
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local part = script.Parent
local folder = ReplicatedStorage:WaitForChild("StellarOdyssey")
local OpenSummon = folder:WaitForChild("OpenSummon")

local debounce = {}

part.Touched:Connect(function(hit)
	local character = hit.Parent
	if not character then return end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	local player = Players:GetPlayerFromCharacter(character)
	if not player then return end

	if debounce[player] then return end
	debounce[player] = true

	OpenSummon:FireClient(player)

	task.wait(2)
	debounce[player] = nil
end)

Players.PlayerRemoving:Connect(function(player)
	debounce[player] = nil
end)

