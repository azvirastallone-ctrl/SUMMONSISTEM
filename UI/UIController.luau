--========================================================
-- STELLAR ODYSSEY - SHARED CLIENT UI CONTROLLER
-- ReplicatedStorage > StellarOdyssey > UIController
--========================================================

local Controller = {}

Controller.OpenCharacters = Instance.new("BindableEvent")
Controller.OpenShop = Instance.new("BindableEvent")

function Controller.ShowCharacter(characterKey)
	if type(characterKey) ~= "string" or characterKey == "" then
		return
	end
	Controller.OpenCharacters:Fire(characterKey)
end

function Controller.ShowShop()
	Controller.OpenShop:Fire()
end

return Controller
