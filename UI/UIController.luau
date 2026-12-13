--========================================================
-- STELLAR ODYSSEY - SHARED LEGACY UI BRIDGE
-- ReplicatedStorage > StellarOdyssey > UIController
--
-- Client-side BindableEvents used to open/close the existing
-- Characters, Summon and Shop interfaces from shared navigation.
-- This module does not create gameplay remotes or touch player data.
--========================================================

local Controller = {}

Controller.OpenCharacters = Instance.new("BindableEvent")
Controller.CloseCharacters = Instance.new("BindableEvent")
Controller.CharactersClosed = Instance.new("BindableEvent")

Controller.OpenSummon = Instance.new("BindableEvent")
Controller.CloseSummon = Instance.new("BindableEvent")
Controller.SummonClosed = Instance.new("BindableEvent")

Controller.OpenShop = Instance.new("BindableEvent")
Controller.CloseShop = Instance.new("BindableEvent")
Controller.ShopClosed = Instance.new("BindableEvent")

function Controller.ShowCharacter(characterKey, source)
    if characterKey ~= nil and (type(characterKey) ~= "string" or characterKey == "") then
        return false
    end
    Controller.OpenCharacters:Fire(characterKey, source or "External")
    return true
end

function Controller.HideCharacter(source)
    Controller.CloseCharacters:Fire(source or "External")
end

function Controller.ShowSummon(source)
    Controller.OpenSummon:Fire(source or "External")
end

function Controller.HideSummon(source)
    Controller.CloseSummon:Fire(source or "External")
end

function Controller.ShowShop(source)
    Controller.OpenShop:Fire(source or "External")
end

function Controller.HideShop(source)
    Controller.CloseShop:Fire(source or "External")
end

return Controller
