--========================================================
-- STELLAR ODYSSEY - SHARED UI BRIDGE
-- ReplicatedStorage > StellarOdyssey > UIController
--
-- Client-side BindableEvents for legacy screens and shared pages.
-- This module never creates gameplay remotes or edits player data.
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

-- Lobby terminals and world interactions request a registered shared page
-- through this event. Main.client validates the key through ScreenRegistry.
Controller.OpenPage = Instance.new("BindableEvent")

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

function Controller.RequestPage(pageKey, source)
    if type(pageKey) ~= "string" or pageKey == "" then
        return false
    end
    Controller.OpenPage:Fire(pageKey, source or "External")
    return true
end

return Controller
