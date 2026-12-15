-- Original, keyless starter. Demonstrates UI only; no third-party game automation.
return function(loadModule, version)
    local Library = loadModule("Library.lua")
    local icons = loadModule("source.lua")
    local createUI = loadModule("global_ui.lua")
    local ui = createUI(Library, icons, version)
    local ok, err = pcall(function()
        local P = Library.Palette
        local home, settings = ui.Pages.Home, ui.Pages.Settings
        local function text(parent, value, size, order, height, color)
            return Library.label(parent, value, size, {LayoutOrder = order,
                Size = UDim2.new(1, 0, 0, height), TextColor3 = color or P.text})
        end
        text(home, "Welcome to MAHARLIKAHUB", 19, 1, 28)
        text(home, "Independent UI starter for your own Roblox project. No key or external authentication required.", 13, 2, 56, P.muted)
        local test = Library.button(home, "Test UI", {LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 40)})
        local count = 0
        test.Activated:Connect(function()
            count = count + 1
            ui.SetStatus("UI test passed | " .. count)
        end)
        text(settings, "Display settings", 18, 1, 28)
        local compact = false
        local toggle = Library.button(settings, "Compact text: OFF", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 40)})
        toggle.Activated:Connect(function()
            compact = not compact
            toggle.Text = "Compact text: " .. (compact and "ON" or "OFF")
            for _, page in pairs(ui.Pages) do
                for _, child in ipairs(page:GetChildren()) do
                    if child:IsA("TextLabel") or child:IsA("TextButton") then
                        local original = child:GetAttribute("OriginalTextSize")
                        if not original then original = child.TextSize; child:SetAttribute("OriginalTextSize", original) end
                        child.TextSize = compact and math.max(11, original - 2) or original
                    end
                end
            end
            ui.SetStatus("Display settings updated")
        end)
        local unload = Library.button(settings, "Unload UI", {LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 40)})
        unload.Activated:Connect(ui.Destroy)
        ui.SetStatus("Ready | Keyless")
    end)
    if not ok then ui.Destroy(); error(err, 0) end
    return ui
end
