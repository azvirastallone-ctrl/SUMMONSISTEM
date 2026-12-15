-- GACHA LEGENDS UI COMPONENTS
-- Install as ReplicatedStorage > GachaLegendsUI > Components (ModuleScript).
-- Shared construction helpers only; no game data or remote calls belong here.

local Components = {}

function Components.Create(className, properties, parent)
    local instance = Instance.new(className)
    for property, value in pairs(properties or {}) do
        instance[property] = value
    end
    instance.Parent = parent
    return instance
end

function Components.Corner(parent, radius)
    return Components.Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8),
    }, parent)
end

function Components.Stroke(parent, color, transparency, thickness)
    return Components.Create("UIStroke", {
        Color = color,
        Transparency = transparency == nil and 0.55 or transparency,
        Thickness = thickness or 1,
    }, parent)
end

function Components.Label(parent, text, size, color, font)
    return Components.Create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextSize = size or 14,
        TextColor3 = color,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        BorderSizePixel = 0,
    }, parent)
end

function Components.Button(parent, text, theme, callback)
    local button = Components.Create("TextButton", {
        AutoButtonColor = false,
        Text = text or "",
        TextSize = 14,
        Font = theme.Fonts.Medium,
        TextColor3 = theme.Colors.Text,
        BackgroundColor3 = theme.Colors.SurfaceRaised,
        BorderSizePixel = 0,
        Active = true,
        Selectable = true,
    }, parent)
    Components.Corner(button, theme.Layout.ButtonRadius)
    Components.Stroke(button, theme.Colors.Border, 0.72, 1)

    if callback then
        button.Activated:Connect(callback)
    end

    return button
end

function Components.Gradient(parent, rotation, first, middle, last)
    return Components.Create("UIGradient", {
        Rotation = rotation or 0,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, first),
            ColorSequenceKeypoint.new(0.52, middle),
            ColorSequenceKeypoint.new(1, last),
        }),
    }, parent)
end

function Components.AccentBar(parent, color, width)
    local bar = Components.Create("Frame", {
        Name = "AccentBar",
        Size = UDim2.new(0, width or 3, 1, 0),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
    }, parent)
    Components.Corner(bar, 3)
    return bar
end

function Components.Panel(parent, name, position, size, theme)
    local panel = Components.Create("Frame", {
        Name = name or "Panel",
        Position = position or UDim2.fromScale(0, 0),
        Size = size or UDim2.fromScale(1, 1),
        BackgroundColor3 = theme.Colors.Surface,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
    }, parent)
    Components.Corner(panel, theme.Layout.PanelRadius)
    Components.Stroke(panel, theme.Colors.Border, 0.82, 1)
    return panel
end

return Components
