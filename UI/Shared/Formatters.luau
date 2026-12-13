-- GACHA LEGENDS - SHARED FORMATTERS
-- ReplicatedStorage > GachaLegendsUI > Shared > Formatters

local Formatters = {}

function Formatters.Number(value)
    local number = tonumber(value) or 0
    local sign = number < 0 and "-" or ""
    local formatted = tostring(math.floor(math.abs(number)))

    while true do
        local result, count = string.gsub(formatted, "^(%d+)(%d%d%d)", "%1,%2")
        formatted = result
        if count == 0 then
            break
        end
    end

    return sign .. formatted
end

function Formatters.Humanize(value)
    local text = tostring(value or "Unknown")
    text = string.gsub(text, "([%l%d])([%u])", "%1 %2")
    text = string.gsub(text, "_", " ")
    text = string.gsub(text, "%s+", " ")
    return text
end

function Formatters.Count(value)
    if type(value) == "table" then
        return math.max(0, tonumber(value.Count) or tonumber(value.Amount) or 0)
    end
    return math.max(0, tonumber(value) or 0)
end

function Formatters.SortedKeys(dictionary)
    local keys = {}
    if type(dictionary) == "table" then
        for key in pairs(dictionary) do
            table.insert(keys, key)
        end
    end
    table.sort(keys, function(a, b)
        return tostring(a) < tostring(b)
    end)
    return keys
end

function Formatters.CountEntries(dictionary)
    local total = 0
    if type(dictionary) == "table" then
        for _ in pairs(dictionary) do
            total += 1
        end
    end
    return total
end

return Formatters
