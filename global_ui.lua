-- Original UI wrapper. Only PlayerGui is used; no account data or remote events.
return function(Library, icons, version)
    local P = Library.Palette
    local make, label, button, round = Library.make, Library.label, Library.button, Library.round
    local player = game:GetService("Players").LocalPlayer
    assert(player, "Start this UI from a client LocalScript")
    local playerGui = player:WaitForChild("PlayerGui", 10)
    assert(playerGui, "PlayerGui unavailable")
    local previous = playerGui:FindFirstChild("MAHARLIKAHUB")
    if previous then previous:Destroy() end

    local gui = make("ScreenGui", {Name = "MAHARLIKAHUB", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 20}, playerGui)
    local panel = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.92, 0.78), BackgroundColor3 = P.background, BorderSizePixel = 0}, gui)
    round(panel, 14)
    make("UISizeConstraint", {MaxSize = Vector2.new(620, 420)}, panel)
    local header = label(panel, "MAHARLIKAHUB", 22, {Position = UDim2.fromOffset(16, 8),
        Size = UDim2.new(1, -100, 0, 36), Font = Enum.Font.GothamBold})
    label(panel, "STANDALONE  /  v" .. version, 11, {Position = UDim2.fromOffset(17, 42),
        Size = UDim2.new(1, -90, 0, 18), TextColor3 = P.muted})
    local close = button(panel, icons.Close, {Position = UDim2.new(1, -48, 0, 14), Size = UDim2.fromOffset(34, 34)})
    local opener = button(gui, icons.Open, {Position = UDim2.fromOffset(12, 70), Size = UDim2.fromOffset(44, 44),
        BackgroundColor3 = P.accent, TextColor3 = P.dark, Visible = false})
    local tabbar = make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 70),
        Size = UDim2.new(1, -32, 0, 36)}, panel)
    local homeButton = button(tabbar, icons.Home, {Size = UDim2.new(0.5, -4, 1, 0)})
    local settingsButton = button(tabbar, icons.Settings, {Position = UDim2.new(0.5, 4, 0, 0), Size = UDim2.new(0.5, -4, 1, 0)})
    local content = make("Frame", {Position = UDim2.fromOffset(16, 118), Size = UDim2.new(1, -32, 1, -158),
        BackgroundColor3 = P.panel, BorderSizePixel = 0}, panel)
    round(content, 10)
    local footer = label(panel, "Ready", 12, {Position = UDim2.new(0, 16, 1, -32), Size = UDim2.new(1, -32, 0, 24), TextColor3 = P.accent})
    local pages = {}
    for _, name in ipairs({"Home", "Settings"}) do
        local page = make("ScrollingFrame", {Name = name, BackgroundTransparency = 1, BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
            ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false}, content)
        make("UIPadding", {PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12),
            PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}, page)
        Library.stack(page, 10)
        pages[name] = page
    end
    local function selectTab(name)
        for k, page in pairs(pages) do page.Visible = k == name end
        for k, b in pairs({Home = homeButton, Settings = settingsButton}) do
            b.BackgroundColor3 = k == name and P.accent or P.control
            b.TextColor3 = k == name and P.dark or P.text
        end
    end
    homeButton.Activated:Connect(function() selectTab("Home") end)
    settingsButton.Activated:Connect(function() selectTab("Settings") end)
    close.Activated:Connect(function() panel.Visible = false; opener.Visible = true end)
    opener.Activated:Connect(function() panel.Visible = true; opener.Visible = false end)
    selectTab("Home")
    return {Gui = gui, Pages = pages, SetStatus = function(message) footer.Text = tostring(message) end,
        Destroy = function() gui:Destroy() end}
end
