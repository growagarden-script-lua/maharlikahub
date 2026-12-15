-- Original native Roblox UI helpers.
local Library = {}
Library.Palette = {
    background = Color3.fromRGB(12, 17, 25),
    panel = Color3.fromRGB(22, 30, 42),
    control = Color3.fromRGB(33, 44, 59),
    accent = Color3.fromRGB(47, 221, 159),
    text = Color3.fromRGB(240, 246, 252),
    muted = Color3.fromRGB(157, 174, 194),
    dark = Color3.fromRGB(12, 24, 22),
}

function Library.make(class, props, parent)
    local object = Instance.new(class)
    for key, value in pairs(props or {}) do object[key] = value end
    object.Parent = parent
    return object
end
function Library.round(parent, radius)
    return Library.make("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, parent)
end
function Library.label(parent, text, size, props)
    local p = {BackgroundTransparency = 1, Text = text, TextSize = size or 14,
        Font = Enum.Font.Gotham, TextColor3 = Library.Palette.text,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true}
    for k, v in pairs(props or {}) do p[k] = v end
    return Library.make("TextLabel", p, parent)
end
function Library.button(parent, text, props)
    local p = {BackgroundColor3 = Library.Palette.control, BorderSizePixel = 0,
        Text = text, TextSize = 14, Font = Enum.Font.GothamMedium,
        TextColor3 = Library.Palette.text, AutoButtonColor = true}
    for k, v in pairs(props or {}) do p[k] = v end
    local button = Library.make("TextButton", p, parent)
    Library.round(button, 8)
    return button
end
function Library.stack(parent, padding)
    return Library.make("UIListLayout", {Padding = UDim.new(0, padding or 8),
        SortOrder = Enum.SortOrder.LayoutOrder}, parent)
end
return Library
