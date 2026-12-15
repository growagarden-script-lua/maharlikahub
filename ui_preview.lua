-- Independent visual review entry. No authentication or game automation is invoked.
return function(Library, Schema)
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    local function notice(text) Library:Notify(text, 3) end
    local function previewAction() notice("UI preview only — no game or network action was sent.") end
    local camera = workspace.CurrentCamera
    local view = camera and camera.ViewportSize or Vector2.new(1920,1080)
    local compact = view.Y < 500 or view.X < 900
    local w = compact and math.clamp(math.round(view.X * .86),560,700) or 700
    local h = compact and math.clamp(math.round(view.Y * .84),340,425) or 430
    local title = '<font color="#F2F6FF">MAHARLIKA</font><font color="#00E58A">HUB</font>'
    local window = Library:CreateWindow({Title=title,Footer="MAHARLIKAHUB",Size=UDim2.fromOffset(w,h),Center=true,AutoShow=true,CornerRadius=12,Font=Enum.Font.GothamMedium,NotifySide="Right",ShowCustomCursor=true,Snapping=true,SnapDistance=15,AlwaysOnTop=true,ShowMobileButtons=false,Resizable=true,GlobalSearch=true,TabButtonsStyle={Gap=4,Padding=8,CornerRadius=9,Indicator=true,IndicatorWidth=3,IndicatorHeight=18}})
    local main=window.MainFrame or Library.ScreenGui:FindFirstChild("Main")
    local function center()
        if main then main.AnchorPoint=Vector2.new(.5,.5);main.Position=UDim2.fromScale(.5,.5) end
    end
    local function autoScale()
        local v=workspace.CurrentCamera.ViewportSize
        local target=115
        if v.Y<450 then target=math.clamp(math.round(v.Y/420*100),82,105)
        elseif v.Y<650 then target=math.clamp(math.round(v.Y/540*100),96,112)
        elseif v.Y<900 then target=math.clamp(math.round(v.Y/740*100),104,116)
        elseif v.Y>=1400 then target=130 end
        local scale=math.clamp(math.min(target,math.floor(v.X*.94/w*100),math.floor(v.Y*.90/h*100)),60,130)
        Library:SetDPIScale(scale);center();return scale
    end
    autoScale()
    local userScale=false
    if camera then Library:GiveSignal(camera:GetPropertyChangedSignal("ViewportSize"):Connect(function() if not userScale then autoScale() end end)) end
    -- Footer treatment matching the reference's left version pill and center label.
    if main then
        for _,label in ipairs(main:GetDescendants()) do
            if label:IsA("TextLabel") and label.Text=="MAHARLIKAHUB" then
                local footer=label.Parent
                label.BackgroundColor3=Library.Scheme.MainColor;label.BackgroundTransparency=.45
                label.Size=UDim2.fromOffset(172,20);label.AnchorPoint=Vector2.new(.5,.5);label.Position=UDim2.fromScale(.5,.5)
                local corner=Instance.new("UICorner",label);corner.CornerRadius=UDim.new(0,9)
                local stroke=Instance.new("UIStroke",label);stroke.Color=Library.Scheme.OutlineColor;stroke.Transparency=.45
                local version=Instance.new("TextLabel",footer);version.BackgroundColor3=Library.Scheme.MainColor;version.BackgroundTransparency=.45;version.Text="v0.1.7";version.Font=Enum.Font.GothamBold;version.TextColor3=Color3.fromRGB(150,166,196);version.TextSize=10;version.Size=UDim2.fromOffset(52,18);version.Position=UDim2.new(0,14,.5,-9)
                local vc=Instance.new("UICorner",version);vc.CornerRadius=UDim.new(0,8)
                break
            end
        end
    end
    local tabs={};local top,sub={},{}
    for _,t in ipairs(Schema.tabs) do table.insert(t.Parent=="" and top or sub,t) end
    local function sort(a,b) return a.Order<b.Order end
    table.sort(top,sort);table.sort(sub,sort)
    for _,t in ipairs(top) do
        local has=false;for _,v in ipairs(sub) do if v.Parent==t.key then has=true;break end end
        tabs[t.key]=window:AddTab({Name=t.Name,Icon=t.Icon,Order=t.Order,Description=t.Description,SubTabs=has})
    end
    for _,t in ipairs(sub) do tabs[t.key]=tabs[t.Parent]:AddSubTab({Name=t.Name,Icon=t.Icon,Order=t.Order}) end
    local function group(t,name,icon,side,collapsed)
        return tabs[t]:AddGroupbox({Name=name,IconName=icon,Side=side,Collapsed=collapsed==true})
    end
    local account=group("account","Key Info","key",1,false)
    account:AddInput("PreviewKey",{Text="Enter your key",Default="",Placeholder="MAHARLIKAHUB key (preview)",Finished=false})
    account:AddLabel("Expires: Not connected")
    account:AddDivider();account:AddLabel("Account: "..(player and player.Name or "Unknown"));account:AddLabel("Game: Grow a Garden 1");account:AddLabel("Status: UI preview",true)
    local profile=group("account","Player Info","user",2,false)
    if player then
        local image=profile:AddImage("PreviewAvatar",{Image="rbxthumb://type=AvatarHeadShot&id="..player.UserId.."&w=150&h=150",Height=85})
        profile:AddLabel("Welcome, "..player.Name.."!");profile:AddDivider();profile:AddLabel("Username: "..player.Name);profile:AddLabel("Account Age: "..player.AccountAge.." days")
    end
    local webhook=group("webhook","Webhook Settings","message-square",1,false)
    webhook:AddInput("PreviewWebhook",{Text="Discord Webhook",Default="",Placeholder="paste your discord webhook URL here...",Finished=false})
    webhook:AddInput("PreviewMention",{Text="@mention",Default="",Placeholder="Role ID (e.g. 123456789) or leave empty",Finished=false})
    webhook:AddButton("Test Webhook",previewAction)
    local notify=group("webhook","Webhook Notifications","bell",2,false)
    for i,name in ipairs({"Pet Leveling","Pet Mutation","KG Boosting","Egg Hatching","Specific Hatched Pet","Big Hatched Pets"}) do notify:AddToggle("PreviewNotify"..i,{Text=name,Default=false}) end
    local n,failed=0,{}
    local accents={Default=Color3.fromRGB(0,229,138),Ocean=Color3.fromRGB(56,189,248),Amethyst=Color3.fromRGB(167,139,250),Crimson=Color3.fromRGB(244,63,94),Sunset=Color3.fromRGB(251,146,60),Emerald=Color3.fromRGB(16,185,129)}
    local function render(g,c)
        n+=1;local id="MHPreview_"..n;local info=c.info or {};local kind=c.kind
        if kind=="Label" then g:AddLabel(c.text,c.wrap==true)
        elseif kind=="Divider" then g:AddDivider()
        elseif kind=="Button" then
            local fn=previewAction
            if c.text=="Center Window" then fn=center elseif c.text=="Reset to Auto Scale" then fn=function() userScale=false;autoScale() end end
            g:AddButton(c.text,fn)
        else
            if c.id=="PreviewUIScale" then info.Callback=function(v) userScale=true;Library:SetDPIScale(v);center() end
            elseif c.id=="UIThemeDropdown" then info.Callback=function(v) if accents[v] then Library.Scheme.AccentColor=accents[v];Library:UpdateColorsUsingRegistry() end end
            elseif c.id=="HideUIOnExecutionToggle" then info.Callback=function(v) if v then Library:Toggle(false) end end end
            g["Add"..kind](g,id,info)
        end
    end
    for _,definition in ipairs(Schema.groups) do
        local g=group(definition.tab,definition.Name,definition.IconName,definition.Side,false)
        for _,control in ipairs(definition.controls) do
            local ok,err=pcall(render,g,control)
            if not ok then table.insert(failed,definition.Name..": "..tostring(err));warn("[MAHARLIKAHUB UI] "..failed[#failed]) end
        end
        if definition.Collapsed then g:SetCollapsed(true) end
    end
    if tabs.teamsTab then
        local xp=group("teamsTab","XP Team","sparkles",2,false)
        xp:AddDropdown("PreviewXPTeam",{Text="Select Pets (0/7)",Values={},Multi=true,AllowNull=true});xp:AddButton("Equip Team",previewAction);xp:AddButton("Unequip Team",previewAction)
        xp:SetCollapsed(true)
    end
    -- A local toggle restores the minimized window; no executor or game callbacks.
    local floating=Instance.new("TextButton");floating.Name="MaharlikaPreviewToggle";floating.Size=UDim2.fromOffset(50,50);floating.Position=UDim2.fromOffset(12,50);floating.BackgroundColor3=Color3.fromRGB(11,15,22);floating.TextColor3=Color3.fromRGB(0,229,138);floating.Text="M";floating.TextSize=22;floating.Font=Enum.Font.GothamBold;floating.Parent=Library.ScreenGui
    local corner=Instance.new("UICorner",floating);corner.CornerRadius=UDim.new(1,0)
    local stroke=Instance.new("UIStroke",floating);stroke.Color=Color3.fromRGB(0,229,138);stroke.Thickness=2
    Library:GiveSignal(floating.Activated:Connect(function() Library:Toggle() end))
    if tabs.webhook then tabs.webhook:Show() end
    print(string.format("[MAHARLIKAHUB UI] %d controls attempted, %d control errors. UI preview only.",n,#failed))
    return {Library=Library,Window=window,Errors=failed}
end
