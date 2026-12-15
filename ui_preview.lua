-- RONAHUB Signature / UI-only development preview.
-- No game remote calls, key handling, or webhook requests.
return function(Library, Schema)
    local Players = game:GetService("Players")
    local UIS = game:GetService("UserInputService")
    local player = Players.LocalPlayer
    local rgb = Color3.fromRGB
    local palettes = {
        Signature = {rgb(19,20,24),rgb(30,31,37),rgb(232,193,112),rgb(56,57,64),rgb(245,242,233)},
        Midnight = {rgb(14,21,32),rgb(24,34,48),rgb(110,173,244),rgb(44,57,76),rgb(235,243,255)},
        Jade = {rgb(17,25,24),rgb(25,37,34),rgb(114,211,172),rgb(46,65,60),rgb(235,248,241)},
        Lavender = {rgb(24,20,32),rgb(36,30,47),rgb(188,162,248),rgb(65,53,81),rgb(248,240,255)},
        Ocean = {rgb(13,24,31),rgb(22,39,48),rgb(122,218,220),rgb(43,69,77),rgb(235,249,250)},
    }
    local paletteNames = {"Signature","Midnight","Jade","Lavender","Ocean"}
    local activeTheme = "Signature"
    local float, floatStroke, themeLabel, window, refreshGlass
    local themedLabels = {}
    local function hexColor(color)
        return string.format("#%02X%02X%02X",math.floor(color.R*255+.5),math.floor(color.G*255+.5),math.floor(color.B*255+.5))
    end
    local function brandTitle()
        return '<font color="#FFFFFF">RONA</font><font color="'..hexColor(Library.Scheme.AccentColor)..'">HUB</font>'
    end
    local function themeRichText(value)
        return (value:gsub('#00[fF][fF]80',hexColor(Library.Scheme.AccentColor)))
    end
    local function setTheme(name)
        local p = palettes[name]
        if not p then return end
        activeTheme = name
        local s = Library.Scheme
        s.BackgroundColor,s.MainColor,s.AccentColor,s.OutlineColor,s.FontColor = p[1],p[2],p[3],p[4],p[5]
        s.Font = Font.fromEnum(Enum.Font.GothamMedium)
        Library:UpdateColorsUsingRegistry()
        if window then
            window:SetBrandTitle(brandTitle())
            window:SetFooter("RONAHUB  /  "..name:upper().."  /  UI PREVIEW")
        end
        if refreshGlass then refreshGlass() end
        for _,entry in ipairs(themedLabels) do entry.control:SetText(themeRichText(entry.original)) end
        if float then float.BackgroundColor3=p[2];float.TextColor3=p[3];floatStroke.Color=p[3] end
        if themeLabel then themeLabel:SetText("Theme: "..name) end
    end
    setTheme(activeTheme)
    local camera = workspace.CurrentCamera
    local view = camera and camera.ViewportSize or Vector2.new(1280,720)
    local w = math.min(880,math.max(480,view.X-64))
    local h = math.min(560,math.max(320,view.Y-64))
    window = Library:CreateWindow({
        Title=brandTitle(),Footer="RONAHUB  /  SIGNATURE  /  UI PREVIEW",
        Size=UDim2.fromOffset(w,h),Center=true,AutoShow=true,Resizable=true,
        CornerRadius=8,Font=Enum.Font.GothamMedium,NotifySide="Right",
        ShowCustomCursor=false,Snapping=true,SnapDistance=18,AlwaysOnTop=true,
        ShowMobileButtons=false,GlobalSearch=true,EnableSidebarResize=true,
        MinSidebarWidth=120,SidebarCompactWidth=52,MinContainerWidth=256,
        TabButtonsStyle={FlatRows=true,FitSidebarToTitle=true,DarkSidebar=false,AccentIcons=true,RowHeight=36,Gap=0,Padding=0,CornerRadius=8,Indicator=true,IndicatorWidth=3,IndicatorHeight=24},
        Animations={ToggleWindow=true,TabSwitch=true,Groupbox=true,Dropdown=true,KeyPicker=true},
        TabTransitionTime=.16,TabSwipeOffset=12,TabSwipeFrom="right"
    })
    local main=window.MainFrame or Library.ScreenGui:FindFirstChild("Main")
    local function center()
        if main then main.AnchorPoint=Vector2.new(.5,.5);main.Position=UDim2.fromScale(.5,.5) end
    end
    local manualScale=false
    local compactOverride=nil
    local scaleLabel
    local function applyScale(value)
        value=math.clamp(math.floor(tonumber(value) or 100),40,130)
        Library:SetDPIScale(value)
        center()
        if scaleLabel then scaleLabel:SetText("UI scale: "..value.."%") end
    end
    local function autoScale()
        local v=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or view
        local width=main and main.Size.X.Offset or w
        local height=main and main.Size.Y.Offset or h
        local value=math.floor(math.min(1,(v.X-20)/math.max(1,width),(v.Y-20)/math.max(1,height))*100)
        applyScale(value)
        return math.clamp(value,40,130)
    end
    autoScale()
    if camera then
        Library:GiveSignal(camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            if not manualScale then autoScale() end
        end))
    end
    local function notice(message)
        Library:Notify({Title="RONAHUB",Description=message,Time=3})
    end
    -- Default image is shipped with the UI package, not an image mockup.
    local DEFAULT_BACKGROUND = "https://raw.githubusercontent.com/growagarden-script-lua/maharlikahub/refs/heads/main/assets/background.png"
    local DEFAULT_NAME = "Seaside Couple (Default)"
    local backgroundSources = {[DEFAULT_NAME]=DEFAULT_BACKGROUND}
    local backgroundNames = {DEFAULT_NAME}
    local DEFAULT_DIM = 55
    local backgroundDim = DEFAULT_DIM
    local backgroundInput, backgroundDropdown, dimControl
    local backgroundImage = Instance.new("ImageLabel")
    backgroundImage.Name = "RonaDefaultBackground"
    backgroundImage.Size = UDim2.fromScale(1,1)
    backgroundImage.Position = UDim2.fromScale(0,0)
    backgroundImage.BackgroundTransparency = 1
    backgroundImage.ImageTransparency = backgroundDim/100
    backgroundImage.ScaleType = Enum.ScaleType.Crop
    backgroundImage.ZIndex = 0
    backgroundImage.Active = false
    backgroundImage.Selectable = false
    backgroundImage.Visible = false
    backgroundImage.Parent = main
    local bgCorner = Instance.new("UICorner",backgroundImage)
    bgCorner.CornerRadius = UDim.new(0,8)
    -- One continuous glass surface; no separate sidebar rectangle.
    refreshGlass = function()
        backgroundImage.ImageColor3 = Color3.new(1,1,1):Lerp(Library.Scheme.BackgroundColor,0.08)
        for _,obj in ipairs(main:GetDescendants()) do
            if obj:IsA("Frame") and obj.Name == "GroupboxHolder" then
                obj.BackgroundTransparency = backgroundImage.Visible and 0.18 or 0.06
            end
        end
    end
    local function setBackgroundDim(value)
        backgroundDim = math.clamp(tonumber(value) or DEFAULT_DIM,10,85)
        backgroundImage.ImageTransparency = backgroundDim/100
    end
    local function resolveBackground(value)
        value = tostring(value or ""):match("^%s*(.-)%s*$")
        if value:match("^%d+$") then return "rbxassetid://"..value end
        if value:match("^rbxassetid://%d+$") then return value end
        if not value:match("^https://") then error("Enter an HTTPS image URL or Roblox asset ID.",0) end
        if type(getcustomasset)~="function" or type(writefile)~="function" then
            error("URL backgrounds need local image asset support; use a Roblox image asset ID instead.",0)
        end
        local hash=0
        for i=1,#value do hash=(hash*131+value:byte(i))%2147483647 end
        local clean=value:match("^[^?]+") or value
        local extension=clean:lower():match("%.(png)$") or clean:lower():match("%.(jpe?g)$")
        if not extension then error("Use a direct PNG or JPG image URL.",0) end
        local path="RONAHUB-background-"..tostring(hash).."."..extension
        if type(isfile)~="function" or not isfile(path) then
            local bytes=game:HttpGet(value)
            if type(bytes)~="string" or #bytes<8 or #bytes>10000000 then error("Invalid or oversized image download.",0) end
            if bytes:sub(1,8)~="\137PNG\13\10\26\10" and bytes:sub(1,3)~="\255\216\255" then
                error("Downloaded file is not a PNG or JPEG image.",0)
            end
            writefile(path,bytes)
        end
        local asset=getcustomasset(path)
        if type(asset)~="string" or asset=="" then error("Unable to register image asset.",0) end
        return asset
    end
    local backgroundRequest=0
    local function applyBackground(value,quiet)
        backgroundRequest=backgroundRequest+1
        local request=backgroundRequest
        local ok,asset=pcall(resolveBackground,value)
        if request~=backgroundRequest then return false end
        if not ok then
            warn("[RONAHUB Background] "..tostring(asset))
            if not quiet then notice(tostring(asset)) end
            return false
        end
        backgroundImage.Image=asset
        backgroundImage.Visible=true
        refreshGlass()
        if not quiet then notice("Background applied.") end
        return true
    end
    local function clearBackground()
        backgroundRequest=backgroundRequest+1
        backgroundImage.Visible=false
        backgroundImage.Image=""
        refreshGlass()
        if backgroundInput then backgroundInput:SetValue("") end
        if backgroundDropdown then backgroundDropdown:SetValue(nil) end
    end
    local function restoreBackground()
        if backgroundInput then backgroundInput:SetValue(DEFAULT_BACKGROUND) end
        if backgroundDropdown then backgroundDropdown:SetValue(DEFAULT_NAME) end
        if dimControl then dimControl:SetValue(DEFAULT_DIM) end
        setBackgroundDim(DEFAULT_DIM)
        applyBackground(DEFAULT_BACKGROUND,false)
    end
    local function previewAction()
        notice("Layout preview only. No game action or external request was performed.")
    end
    local tabs={}
    local top={
        {"account","Overview","layout-dashboard","Workspace and quick navigation",false},
        {"gardenTab","Garden","sprout","Planting, harvest and inventory",true},
        {"hatchingTab","Hatchery","egg","Egg setup, teams and hatch filters",false},
        {"petsTab","Pets","paw-print","Teams, progression and pet tools",true},
        {"giftingTradingTab","Trade","arrow-left-right","Gifts, trade and filters",false},
        {"eventTab","Events","calendar-days","Seasonal activities and weather",true},
        {"shopTab","Shop","shopping-bag","Seeds, gears, eggs and events",false},
        {"settingsTab","Settings","settings","Appearance, session and notifications",true}
    }
    for i,t in ipairs(top) do
        tabs[t[1]]=window:AddTab({Name=t[2],Icon=t[3],Description=t[4],Order=i,SubTabs=t[5]})
    end
    local subtabs={
        {"gardenTab","plantTab","Planting","sprout",1},
        {"gardenTab","fruitCollectionTab","Harvest","apple",2},
        {"gardenTab","sellingTab","Selling","coins",3},
        {"gardenTab","othersTab","Items","package-open",4},
        {"petsTab","teamsTab","Teams","users",1},
        {"petsTab","managerTab","Progression","trending-up",2},
        {"petsTab","petTools","Utilities","wrench",3},
        {"eventTab","weeklyEventsTab","Seasonal","calendar",1},
        {"eventTab","weatherTab","Weather","cloud-sun",2},
        {"settingsTab","generalTab","Appearance","palette",1},
        {"settingsTab","serverTab","Session","server",2},
        {"settingsTab","webhook","Notifications","bell",3}
    }
    for _,t in ipairs(subtabs) do
        tabs[t[2]]=tabs[t[1]]:AddSubTab({Name=t[3],Icon=t[4],Order=t[5]})
    end
    local function group(tab,name,icon,side,description)
        assert(tabs[tab],"Unknown UI section: "..tostring(tab))
        return tabs[tab]:AddGroupbox({Name=name,IconName=icon,Side=side,Description=description,Collapsed=false})
    end
    local overview=group("account","Your workspace","layout-dashboard",1,"RONAHUB Signature")
    overview:AddLabel({Text="Welcome, "..(player and player.DisplayName or "Player"),Size=19,DoesWrap=true})
    overview:AddLabel("UI development build. All game actions are disconnected.",true)
    overview:AddDivider()
    themeLabel=overview:AddLabel("Theme: "..activeTheme)
    scaleLabel=overview:AddLabel("UI scale: "..math.floor(Library.DPIScale*100+.5).."%")
    local selectedLabel=overview:AddLabel("Preview switches on: 0")
    local quick=group("account","Quick access","compass",2,"Jump straight to a workspace")
    for _,item in ipairs({{"Manage garden","plantTab","sprout"},{"Hatchery","hatchingTab","egg"},{"Pet progression","managerTab","trending-up"},{"Seasonal events","weeklyEventsTab","calendar"},{"Appearance","generalTab","palette"}}) do
        local label,key,icon=item[1],item[2],item[3]
        quick:AddButton({Text=label,Icon=icon,Func=function() tabs[key]:Show() end})
    end
    local profile=group("account","Player profile","user",1,"Local read-only information")
    if player then
        profile:AddLabel("Username: "..player.Name,true)
        profile:AddLabel("Display name: "..player.DisplayName,true)
        profile:AddLabel("Account age: "..player.AccountAge.." days")
    end
    local about=group("account","Build status","info",2)
    about:AddLabel("Dark Glass / UI preview 2.9",true)
    local coverage=about:AddLabel("Building controls...",true)
    about:AddLabel("No key system, live inventory or automation callbacks in this build.",true)
    local notif=group("webhook","Webhook setup","message-square",1,"Local preview inputs; do not enter real credentials")
    notif:AddInput("MHWebhookPreview",{Text="Discord Webhook",Default="",Placeholder="Example URL only",Finished=false})
    notif:AddInput("MHMentionPreview",{Text="Mention",Default="",Placeholder="Example role ID",Finished=false})
    notif:AddButton({Text="Preview test notification",Icon="bell",Func=function() notice("Sample notification — no webhook was sent.") end})
    local alerts=group("webhook","Notification preferences","bell",2,"Select which notifications to preview")
    local switches={}
    local switchValues={}
    local function updateCount()
        local count=0
        for _,value in pairs(switchValues) do if value then count=count+1 end end
        selectedLabel:SetText("Preview switches on: "..count)
    end
    local function trackedToggle(g,id,info)
        switchValues[id]=info.Default==true
        info.Callback=function(value) switchValues[id]=value==true;updateCount() end
        local toggle=g:AddToggle(id,info)
        table.insert(switches,toggle)
        return toggle
    end
    for i,label in ipairs({"Pet Leveling","Pet Mutation","KG Boosting","Egg Hatching","Specific Hatched Pet","Big Hatched Pets"}) do
        trackedToggle(alerts,"MHNotification"..i,{Text=label,Default=false})
    end
    local rename={
        ["Create Pet Team"]="Team management",["Level Pet"]="Age progression",["Pet Mutation"]="Mutation targets",
        ["KG Boosting"]="Weight progression",["Pet Mutation Machine"]="Mutation machine",["Cancel Animation"]="Animation settings",
        ["Favorite Pets"]="Pet favorites",["Auto Hatch"]="Hatch preferences",["Egg Placement"]="Placement settings",
        ["Hatching Teams"]="Hatch teams",["Pet Sell"]="Hatch sell filters",["Seeds Shop"]="Seeds",["Gears Shop"]="Gear",
        ["Egg Shop"]="Eggs",["Event Shop"]="Seasonal stock",["Seed Planting"]="Planting queue",["Trowel Plant"]="Plant movement",
        ["Shovel Plants"]="Remove plants",["Water Plant"]="Watering",["Fruit Filter"]="Harvest filters",["Sell All Fruit"]="Bulk fruit selling",
        ["Collect Fruit"]="Harvest queue",["Misc"]="Startup preferences",["FPS Booster"]="Performance preferences",
        ["Interface & Themes"]="Display & theme",["Server Hopping"]="Server preferences"
    }
    local descriptions={
        ["Level Pet"]="Targets, stages and booster teams",["KG Boosting"]="Weight target and team selection",
        ["Auto Hatch"]="Egg selection and hatch preferences",["Hatching Teams"]="Configure the team for each hatch stage",
        ["Seed Planting"]="Seed selection and planting position",["Fruit Filter"]="Mutation and weight filters",
        ["Create Pet Team"]="Create and organize your presets",["Interface & Themes"]="Personalize the workspace"
    }
    local moveToSession={Misc=true,["FPS Booster"]=true}
    local n,success,failed=0,0,{}
    local scaleControl,themeControl
    local scaleSync=false
    local function resetScale()
        manualScale=false
        local v=autoScale()
        if scaleControl then
            scaleSync=true;scaleControl:SetValue(v);scaleSync=false
        end
    end
    local function render(g,c)
        local id="MHControl_"..n
        local info={};for k,v in pairs(c.info or {}) do info[k]=v end
        local kind=c.kind
        if c.id=="PreviewBackgrounds" then
            info.Values=backgroundNames;info.Default=DEFAULT_NAME;info.AllowNull=true
            info.Callback=function(name)
                local value=backgroundSources[name]
                if value and backgroundInput then
                    backgroundInput:SetValue(value)
                    applyBackground(value,false)
                end
            end
            backgroundDropdown=g:AddDropdown(id,info)
        elseif c.id=="PreviewBackgroundInput" then
            info.Default=DEFAULT_BACKGROUND
            backgroundInput=g:AddInput(id,info)
        elseif c.id=="PreviewDim" then
            info.Default=DEFAULT_DIM;info.Min=10;info.Max=85
            info.Callback=setBackgroundDim
            dimControl=g:AddSlider(id,info)
        elseif kind=="Button" and c.text=="Apply" then
            g:AddButton(c.text,function()
                local value=backgroundInput and backgroundInput.Value or ""
                if applyBackground(value,false) then
                    local exists=false
                    for _,v in pairs(backgroundSources) do if v==value then exists=true;break end end
                    if not exists and backgroundDropdown then
                        local label="Custom Background "..tostring(#backgroundNames)
                        backgroundSources[label]=value
                        table.insert(backgroundNames,label)
                        backgroundDropdown:SetValues(backgroundNames)
                    end
                end
            end)
        elseif kind=="Button" and c.text=="Clear Background" then
            g:AddButton(c.text,clearBackground)
        elseif kind=="Label" then
            local label=c.text or ""
            if label=="Status: Idle" then label="Status: Preview" end
            local control=g:AddLabel(themeRichText(label),c.wrap==true)
            if label:lower():find("#00ff80",1,true) and control then
                table.insert(themedLabels,{control=control,original=label})
            end
        elseif kind=="Divider" then g:AddDivider()
        elseif kind=="Button" then
            local action=previewAction
            if c.text=="Center Window" then action=center
            elseif c.text=="Reset to Auto Scale" then action=resetScale end
            g:AddButton(c.text,action)
        elseif kind=="Toggle" then
            info.Tooltip="Preview preference only. No game action is performed."
            trackedToggle(g,id,info)
        elseif c.id=="PreviewUIScale" then
            info.Default=math.floor(Library.DPIScale*100+.5);info.Min=40;info.Max=130
            info.Callback=function(v) if not scaleSync then manualScale=true;applyScale(v) end end
            scaleControl=g:AddSlider(id,info)
        elseif c.id=="UIThemeDropdown" then
            info.Values=paletteNames;info.Default=activeTheme;info.AllowNull=false
            info.Callback=setTheme
            themeControl=g:AddDropdown(id,info)
        elseif kind=="Dropdown" and type(info.Values)=="table" and next(info.Values)==nil then
            info.Tooltip="Options require live data. Not connected in the UI preview."
            g:AddDropdown(id,info)
        else
            g["Add"..kind](g,id,info)
        end
    end
    local groupCount=0
    for _,definition in ipairs(Schema.groups) do
        local tab=definition.tab
        if tab=="managerTab" and (definition.Name=="Cancel Animation" or definition.Name=="Favorite Pets") then tab="petTools" end
        if tab=="generalTab" and moveToSession[definition.Name] then tab="serverTab" end
        local g=group(tab,rename[definition.Name] or definition.Name,definition.IconName,definition.Side,descriptions[definition.Name])
        groupCount=groupCount+1
        for _,control in ipairs(definition.controls) do
            n=n+1
            local ok,err=pcall(render,g,control)
            if ok then success=success+1 else
                table.insert(failed,definition.Name.." / "..tostring(control.id or control.text)..": "..tostring(err))
                warn("[RONAHUB UI] "..failed[#failed])
            end
        end
        -- Keep each page's first group expanded; collapse large secondary groups.
        if definition.Collapsed and definition.Name~="Level Pet" and definition.Name~="Interface & Themes" and definition.Name~="Auto Hatch" and definition.Name~="Seed Planting" and definition.Name~="Custom Background" then g:SetCollapsed(true) end
    end
    local tools=group("generalTab","Workspace controls","sliders-horizontal",2,"Local interface actions")
    tools:AddToggle("MHCompactSidebar",{Text="Compact sidebar",Default=window:IsSidebarCompacted(),Callback=function(value) window:SetCompact(value) end})
    tools:AddButton({Text="Reset preview switches",Icon="rotate-ccw",Func=function()
        for _,switch in ipairs(switches) do switch:SetValue(false) end
        updateCount();notice("Preview switches cleared.")
    end})
    tools:AddButton({Text="Restore default appearance",Icon="palette",Func=function()
        if themeControl then themeControl:SetValue("Signature") else setTheme("Signature") end
        window:SetCompact(false);resetScale();restoreBackground()
    end})
    tools:AddButton({Text="Close preview",Icon="x",DoubleClick=true,Func=function() Library:Unload() end})
    local xp=group("teamsTab","XP team","users",2,"Team selection preview")
    xp:AddDropdown("MHXPTeam",{Text="Select pets (0/7)",Values={},Multi=true,AllowNull=true,Tooltip="No live inventory connected"})
    xp:AddButton("Equip team",previewAction);xp:AddButton("Unequip team",previewAction)
    -- A compact branded launcher, draggable on touch or desktop.
    float=Instance.new("TextButton")
    float.Name="RonaSignatureLauncher";float.Size=UDim2.fromOffset(58,38);float.Position=UDim2.fromOffset(16,64)
    float.BackgroundColor3=Library.Scheme.MainColor;float.TextColor3=Library.Scheme.AccentColor
    float.Text="RH";float.TextSize=17;float.Font=Enum.Font.GothamBold;float.AutoButtonColor=false
    float.ZIndex=50;float.Active=true;float.Parent=Library.ScreenGui
    local corner=Instance.new("UICorner",float);corner.CornerRadius=UDim.new(0,10)
    floatStroke=Instance.new("UIStroke",float);floatStroke.Color=Library.Scheme.AccentColor;floatStroke.Thickness=1.5
    local dragStart,origin,activeInput,moved
    Library:GiveSignal(float.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            dragStart=input.Position;origin=float.Position;activeInput=input;moved=false
        end
    end))
    Library:GiveSignal(UIS.InputChanged:Connect(function(input)
        if not activeInput then return end
        if input~=activeInput and (activeInput.UserInputType~=Enum.UserInputType.MouseButton1 or input.UserInputType~=Enum.UserInputType.MouseMovement) then return end
        local d=input.Position-dragStart
        if d.Magnitude>5 then moved=true end
        if moved then
            local bounds=Library.ScreenGui.AbsoluteSize
            float.Position=UDim2.fromOffset(math.clamp(origin.X.Offset+d.X,0,math.max(0,bounds.X-float.AbsoluteSize.X)),math.clamp(origin.Y.Offset+d.Y,0,math.max(0,bounds.Y-float.AbsoluteSize.Y)))
        end
    end))
    Library:GiveSignal(UIS.InputEnded:Connect(function(input)
        if input==activeInput then
            local click=not moved;activeInput=nil
            if click then Library:Toggle() end
        end
    end))
    updateCount()
    refreshGlass()
    coverage:SetText(string.format("%d groups / %d of %d schema controls created",groupCount,success,n))
    tabs.account:Show()
    task.defer(function()
        if backgroundRequest==0 and backgroundImage.Parent then applyBackground(DEFAULT_BACKGROUND,false) end
    end)
    print(string.format("[RONAHUB Signature] %d/%d controls created; %d errors. UI-only.",success,n,#failed))
    return {Library=Library,Window=window,Errors=failed,Controls=success}
end
