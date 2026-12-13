-- GACHA LEGENDS SCREEN REGISTRY
-- Install as ReplicatedStorage > GachaLegendsUI > ScreenRegistry (ModuleScript).
-- Navigation registry only. Screen modules register their own render/open logic.
-- This module deliberately does not create or replace existing ScreenGuis.

local Registry = {}
Registry._screens = {}
Registry._active = nil

function Registry.Register(key, screen)
    assert(type(key) == "string" and key ~= "", "Screen key must be a non-empty string")
    assert(type(screen) == "table", "Screen definition must be a table")
    assert(type(screen.Open) == "function", "Screen definition requires Open()")
    assert(type(screen.Close) == "function", "Screen definition requires Close()")
    Registry._screens[key] = screen
end

function Registry.Get(key)
    return Registry._screens[key]
end

function Registry.GetActive()
    return Registry._active
end

function Registry.Open(key, ...)
    local arguments = table.pack(...)
    local nextScreen = Registry._screens[key]
    if not nextScreen then
        warn("[GachaLegendsUI] Screen is not registered:", key)
        return false
    end

    if Registry._active == key then
        return true
    end

    if Registry._active then
        local current = Registry._screens[Registry._active]
        if current then
            current:Close("Navigation")
        end
    end

    Registry._active = key
    local ok, err = pcall(function()
        nextScreen:Open(table.unpack(arguments, 1, arguments.n))
    end)

    if not ok then
        Registry._active = nil
        warn("[GachaLegendsUI] Failed to open screen", key, err)
        return false
    end

    return true
end

function Registry.CloseActive(reason)
    if not Registry._active then
        return
    end

    local key = Registry._active
    local screen = Registry._screens[key]
    Registry._active = nil

    if screen then
        local ok, err = pcall(function()
            screen:Close(reason or "Closed")
        end)
        if not ok then
            warn("[GachaLegendsUI] Failed to close screen", key, err)
        end
    end
end

function Registry.Unregister(key)
    if Registry._active == key then
        Registry.CloseActive("Unregistered")
    end
    Registry._screens[key] = nil
end

return Registry
