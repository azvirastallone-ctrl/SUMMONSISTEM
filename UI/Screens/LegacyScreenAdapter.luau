--========================================================
-- GACHA LEGENDS - LEGACY SCREEN ADAPTER
-- ReplicatedStorage > GachaLegendsUI > Screens > LegacyScreenAdapter
--
-- Bridges an existing ScreenGui to the shared ScreenRegistry.
-- It does not rebuild, restyle or replace the legacy interface.
--========================================================

local Adapter = {}
Adapter.__index = Adapter

function Adapter.new(key, openCallback, closeCallback, closedEvent, onExternalClose)
    assert(type(key) == "string" and key ~= "", "Adapter requires a screen key")
    assert(type(openCallback) == "function", "Adapter requires an open callback")
    assert(type(closeCallback) == "function", "Adapter requires a close callback")

    local self = setmetatable({
        Key = key,
        IsOpen = false,
        _connection = nil,
    }, Adapter)

    if closedEvent and closedEvent.Event then
        self._connection = closedEvent.Event:Connect(function(reason)
            if reason == "User" and self.IsOpen then
                self.IsOpen = false
                if onExternalClose then
                    onExternalClose(key)
                end
            end
        end)
    end

    self._openCallback = openCallback
    self._closeCallback = closeCallback
    return self
end

function Adapter:Open(...)
    if self.IsOpen then
        return true
    end

    local ok, result = pcall(self._openCallback, ...)
    if not ok then
        warn("[GachaLegendsUI] Legacy screen failed to open:", self.Key, result)
        return false
    end

    if result == false then
        return false
    end

    self.IsOpen = true
    return true
end

function Adapter:Close(reason)
    if not self.IsOpen then
        return
    end

    self.IsOpen = false
    local ok, err = pcall(self._closeCallback, reason or "Navigation")
    if not ok then
        warn("[GachaLegendsUI] Legacy screen failed to close:", self.Key, err)
    end
end

function Adapter:Destroy()
    self:Close("Destroyed")
    if self._connection then
        self._connection:Disconnect()
        self._connection = nil
    end
end

return Adapter
