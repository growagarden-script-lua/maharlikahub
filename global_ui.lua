-- Original implementation of a compact sidebar and two-column dashboard.
return function(L, icons, version)
    local P=L.Palette; local make,button,label,round=L.make,L.button,L.label,L.round
    local player=game:GetService('Players').LocalPlayer
    local guiParent=player:WaitForChild('PlayerGui')
    local old=guiParent:FindFirstChild('MAHARLIKAHUB'); if old then old:Destroy() end
    local gui=make('ScreenGui',{Name='MAHARLIKAHUB',ResetOnSpawn=false,DisplayOrder=20,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},guiParent)
    local frame=make('Frame',{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(700,430),BackgroundColor3=P.background,BorderSizePixel=0,ClipsDescendants=true},gui); round(frame,12); L.stroke(frame)
    local scale=make('UIScale',{Scale=1},frame)
    local userScale=1
    local function resize()
        local camera=workspace.CurrentCamera
        local v=camera and camera.ViewportSize or Vector2.new(700,430)
        scale.Scale=math.min(userScale,v.X*.95/700,v.Y*.9/430)
    end
    local camera=workspace.CurrentCamera; local resizeConn
    if camera then resizeConn=camera:GetPropertyChangedSignal('ViewportSize'):Connect(resize) end; resize()
    local header=make('Frame',{Size=UDim2.new(1,0,0,48),BackgroundColor3=P.panel,BorderSizePixel=0},frame)
    local brand=label(header,'<font color="#F2F6FF">MAHARLIKA</font><font color="#00E58A">HUB</font>',19,{RichText=true,Font=Enum.Font.GothamBold,Position=UDim2.fromOffset(15,0),Size=UDim2.new(1,-110,1,0)})
    local close=button(header,'X',{Position=UDim2.new(1,-40,0,8),Size=UDim2.fromOffset(32,32)})
    local minimize=button(header,'—',{Position=UDim2.new(1,-78,0,8),Size=UDim2.fromOffset(32,32)})
    local open=button(gui,'M',{Position=UDim2.fromOffset(12,70),Size=UDim2.fromOffset(50,50),BackgroundColor3=P.panel,TextColor3=P.accent,TextSize=23,Visible=false}); round(open,25); local ring=L.stroke(open); ring.Color=P.accent; ring.Thickness=2
    local function setVisible(value) frame.Visible=value; open.Visible=not value end
    close.Activated:Connect(function() setVisible(false) end); minimize.Activated:Connect(function() setVisible(false) end); open.Activated:Connect(function() setVisible(true) end)
    local sidebar=make('Frame',{Position=UDim2.fromOffset(0,48),Size=UDim2.new(0,155,1,-78),BackgroundColor3=P.panel,BorderSizePixel=0},frame)
    L.pad(sidebar,8); L.stack(sidebar,5)
    local region=make('Frame',{Position=UDim2.fromOffset(163,56),Size=UDim2.new(1,-171,1,-94),BackgroundTransparency=1},frame)
    local footer=label(frame,'Ready',11,{Position=UDim2.new(0,14,1,-29),Size=UDim2.new(1,-90,0,24),TextColor3=P.muted})
    label(frame,'v'..version,11,{Position=UDim2.new(1,-76,1,-29),Size=UDim2.fromOffset(66,24),TextXAlignment=Enum.TextXAlignment.Right,TextColor3=P.accent})
    local specs={{'Pets',{'Teams','Manager','Hatching'}},{'Gifting/Trading',{'Overview'}},{'Garden',{'Plant','Fruit Collection','Selling','Others'}},{'Event',{'Weekly Events','Weather'}},{'Shop',{'Overview'}},{'Settings',{'General','Server'}}}
    local tabs, pages, nav={}, {}, {}
    local activeTab
    local function paint(b,active)
        b.BackgroundColor3=active and P.control or P.panel; b.TextColor3=active and P.accent or P.muted
        local marker=b:FindFirstChild('Indicator'); if marker then marker.Visible=active end
    end
    for i,spec in ipairs(specs) do
        local name,subnames=spec[1],spec[2]
        local b=button(sidebar,'   '..name,{Size=UDim2.new(1,0,0,36),LayoutOrder=i,TextXAlignment=Enum.TextXAlignment.Left,BackgroundColor3=P.panel})
        local marker=make('Frame',{Name='Indicator',Position=UDim2.fromOffset(0,9),Size=UDim2.fromOffset(3,18),BackgroundColor3=P.accent,BorderSizePixel=0,Visible=false},b); round(marker,2)
        nav[name]=b
        local tab=make('Frame',{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},region); tabs[name]=tab
        local hasSubs=#subnames>1; local top=hasSubs and 36 or 0
        local subbar=make('Frame',{Size=UDim2.new(1,0,0,30),BackgroundTransparency=1,Visible=hasSubs},tab)
        local subbuttons,subpages={},{}
        local function selectSub(sub)
            for k,p in pairs(subpages) do p.Visible=k==sub end
            for k,sb in pairs(subbuttons) do paint(sb,k==sub) end
        end
        for j,sub in ipairs(subnames) do
            local sb=button(subbar,sub,{Position=UDim2.new((j-1)/#subnames,2,0,0),Size=UDim2.new(1/#subnames,-4,1,0),TextSize=11}); subbuttons[sub]=sb
            local scroll=make('ScrollingFrame',{Position=UDim2.fromOffset(0,top),Size=UDim2.new(1,0,1,-top),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=P.outline,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.fromOffset(0,0),Visible=false},tab)
            local cols={}
            for c=1,2 do
                local col=make('Frame',{Position=UDim2.new((c-1)*.5,2,0,0),Size=UDim2.new(.5,-8,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1},scroll); L.stack(col,8); cols[c]=col
            end
            -- Explicit canvas height follows the taller column.
            local function fit() scroll.CanvasSize=UDim2.fromOffset(0,math.max(cols[1].AbsoluteSize.Y,cols[2].AbsoluteSize.Y)/math.max(scale.Scale,.01)+8) end
            for _,col in ipairs(cols) do col:GetPropertyChangedSignal('AbsoluteSize'):Connect(fit) end
            scroll.AutomaticCanvasSize=Enum.AutomaticSize.None
            subpages[sub]=scroll; pages[name..'/'..sub]=cols
            local target=sub; sb.Activated:Connect(function() selectSub(target) end)
        end
        selectSub(subnames[1]); local target=name
        b.Activated:Connect(function()
            activeTab=target
            for k,t in pairs(tabs) do t.Visible=k==target end
            for k,n in pairs(nav) do paint(n,k==target) end
        end)
    end
    activeTab='Pets'; tabs.Pets.Visible=true; paint(nav.Pets,true)
    local function group(path,column,title)
        local parent=assert(pages[path],'Unknown page '..path)[column]
        local box=make('Frame',{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=P.panel,BorderSizePixel=0},parent); round(box,8); L.stroke(box); L.pad(box,9); L.stack(box,7)
        label(box,title,13,{Size=UDim2.new(1,0,0,22),TextColor3=P.accent,LayoutOrder=0})
        return box
    end
    -- Connections to long-lived services are released on unload.
    local uis=game:GetService('UserInputService'); local dragging=false; local start,startPos
    header.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true; start=input.Position; startPos=frame.Position; input.Changed:Connect(function() if input.UserInputState==Enum.UserInputState.End then dragging=false end end) end
    end)
    local move=uis.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then local d=input.Position-start; frame.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y) end
    end)
    gui.Destroying:Connect(function() move:Disconnect(); if resizeConn then resizeConn:Disconnect() end end)
    return {Gui=gui,Group=group,SetStatus=function(t) footer.Text=tostring(t) end,SetScale=function(s) userScale=s; resize() end,Destroy=function() gui:Destroy() end}
end
