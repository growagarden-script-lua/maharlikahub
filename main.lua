-- Original controls for the included Studio garden backend, not a third-party game.
return function(loadModule,version)
    local L=loadModule('Library.lua'); local ui=loadModule('global_ui.lua')(L,loadModule('source.lua'),version); local P=L.Palette
    local RS=game:GetService('ReplicatedStorage'); local busy=false; local labels={}; local toggles={}; local state
    local function line(g,key,text,height)
        local l=L.label(g,text,12,{Size=UDim2.new(1,0,0,height or 36),TextColor3=P.muted}); if key then labels[key]=l end; return l
    end
    local function btn(g,text,fn)
        local b=L.button(g,text,{Size=UDim2.new(1,0,0,30)}); b.Activated:Connect(fn); return b
    end
    local function update(s)
        state=s
        labels.balance.Text=string.format('Coins: %d | Seeds: %d\nCarrots: %d | Eggs: %d',s.coins,s.seeds,s.fruits,s.eggs)
        local crops={}; for i,c in ipairs(s.crops) do crops[i]=string.format('Plot %d: %s',i,c.readyIn==0 and 'Ready' or c.readyIn..'s') end
        labels.crops.Text='Plots: '..#crops..'/8\n'..table.concat(crops,'\n'); labels.crops.Size=UDim2.new(1,0,0,math.max(36,16*(#crops+1)))
        local pets,active={},nil
        for i,p in ipairs(s.pets) do if p.id==s.equipped then active=p end; pets[i]=string.format('%s%s | Age %d | %.2f KG',p.id==s.equipped and '* ' or '',p.name,p.age,p.weight) end
        labels.pets.Text=#pets>0 and table.concat(pets,'\n') or 'No pets yet'; labels.pets.Size=UDim2.new(1,0,0,math.max(36,#pets*28))
        labels.level.Text=active and ('Age: '..active.age..'/50') or 'Equip a pet first'
        labels.weight.Text=active and string.format('Weight: %.2f KG',active.weight) or 'Equip a pet first'
        labels.mutation.Text=active and ('Mutation: '..active.mutation) or 'Equip a pet first'
        labels.eggs.Text=string.format('Eggs: %d | Pets: %d/12',s.eggs,#s.pets)
        labels.fruits.Text='Carrots: '..s.fruits
        labels.event.Text=string.format('Harvest: %d/5 | %s',math.min(5,s.harvested),s.claimed and 'Claimed' or 'Unclaimed')
        labels.connection.Text='Connected to your garden server. Session-only inventory.'
    end
    local function invoke(id,quiet)
        if busy or not ui.Gui.Parent then return false end
        local remote=RS:FindFirstChild('MaharlikaGardenV1')
        if not remote or not remote:IsA('RemoteFunction') then labels.connection.Text='Backend not installed in this experience.'; if not quiet then ui.SetStatus('Install garden.server.lua in your own Studio place') end; return false end
        busy=true; local ok,result=pcall(function() return remote:InvokeServer(id) end); busy=false
        if not ui.Gui.Parent then return false end
        if ok and type(result)=='table' then if result.state then update(result.state) end; if not quiet then ui.SetStatus(result.message) end; return result.ok end
        if not quiet then ui.SetStatus('Server request failed') end; return false
    end
    local function act(g,text,id) return btn(g,text,function() invoke(id) end) end
    local function toggle(g,text,id)
        local b; b=btn(g,text..': OFF',function() toggles[id]=not toggles[id]; b.Text=text..(toggles[id] and ': ON' or ': OFF'); b.TextColor3=toggles[id] and P.accent or P.text end); return b
    end
    local function group(path,col,title) return ui.Group(path,col,title) end
    local function pending(path,col,title,description) local g=group(path,col,title); line(g,nil,description or 'Not implemented in this standalone build.',42); return g end
    local g=group('Pets/Teams',1,'Pet Inventory'); line(g,'pets','No pets yet'); act(g,'Equip Next Pet','cyclePet'); act(g,'Unequip Pet','unequip')
    pending('Pets/Teams',2,'Create Pet Team','Multi-pet teams are not implemented. The demo supports one equipped pet.')
    g=group('Pets/Manager',1,'Level Pet'); line(g,'level','Age unavailable'); act(g,'Train Pet (+1 Age)','train')
    g=group('Pets/Manager',1,'Pet Mutation'); line(g,'mutation','Mutation unavailable'); act(g,'Mutate Pet','mutate')
    pending('Pets/Manager',1,'Pet Mutation Machine')
    g=group('Pets/Manager',2,'KG Boosting'); line(g,'weight','Weight unavailable'); act(g,'Feed Pet (+0.25 KG)','feed')
    pending('Pets/Manager',2,'Cancel Animation'); pending('Pets/Manager',2,'Favorite Pets')
    g=group('Pets/Hatching',1,'Hatching'); line(g,'eggs','Inventory unavailable'); act(g,'Hatch Basic Egg','hatch'); toggle(g,'Auto Hatch','hatch')
    pending('Pets/Hatching',1,'Egg Placement'); pending('Pets/Hatching',2,'Hatching Teams'); pending('Pets/Hatching',2,'Pet Sell')
    pending('Gifting/Trading/Overview',1,'Gifting'); pending('Gifting/Trading/Overview',1,'Trade Ticket'); pending('Gifting/Trading/Overview',2,'Filters')
    g=group('Garden/Plant',1,'Seed Planting'); line(g,'crops','No crops'); act(g,'Plant Carrot','plant'); toggle(g,'Auto Plant','plant')
    pending('Garden/Plant',1,'Shovel Plants'); pending('Garden/Plant',1,'Sprinkler'); pending('Garden/Plant',1,'Favorite Fruits'); pending('Garden/Plant',2,'Trowel Plant'); pending('Garden/Plant',2,'Reclaimer')
    g=group('Garden/Plant',2,'Water Plant'); act(g,'Water Crops','water'); toggle(g,'Auto Water','water')
    g=group('Garden/Fruit Collection',1,'Collect Fruit'); act(g,'Harvest Ready Crops','harvest'); toggle(g,'Auto Collect','harvest'); pending('Garden/Fruit Collection',2,'Fruit Filter')
    pending('Garden/Selling',1,'Sell Pets'); pending('Garden/Selling',1,'Sell Fruits'); g=group('Garden/Selling',2,'Sell All Fruit'); line(g,'fruits','Carrots unavailable'); act(g,'Sell All Carrots','sell'); toggle(g,'Auto Sell','sell')
    pending('Garden/Others',1,'Auto Open')
    g=group('Event/Weekly Events',1,'Harvest Challenge'); line(g,'event','Harvest challenge unavailable'); act(g,'Claim Reward','claim')
    pending('Event/Weekly Events',1,'Advent Calendar'); pending('Event/Weekly Events',1,'Naughty or Nice'); pending('Event/Weekly Events',2,'Christmas Gift'); pending('Event/Weekly Events',2,'Festive Incubator'); pending('Event/Weather',1,'Weather Events')
    g=group('Shop/Overview',1,'Seeds Shop'); act(g,'Buy Carrot Seed (5 Coins)','buySeed'); pending('Shop/Overview',1,'Event Shop'); pending('Shop/Overview',2,'Gears Shop'); g=group('Shop/Overview',2,'Egg Shop'); act(g,'Buy Basic Egg (25 Coins)','buyEgg')
    g=group('Settings/General',1,'Interface & Themes'); line(g,nil,'Dark theme / emerald accent'); btn(g,'UI Scale: 80%',function() ui.SetScale(.8) end); btn(g,'UI Scale: 100%',function() ui.SetScale(1) end)
    g=group('Settings/General',1,'Misc'); btn(g,'Unload UI',ui.Destroy)
    g=group('Settings/General',2,'Inventory'); line(g,'balance','Inventory unavailable',42); act(g,'Refresh Inventory','state')
    pending('Settings/General',2,'Custom Background'); pending('Settings/Server',1,'Server Hopping'); pending('Settings/Server',1,'Farmer Market')
    g=group('Settings/Server',2,'Server Info'); line(g,'connection','Connecting to your garden server...',54); line(g,nil,'Place ID: '..tostring(game.PlaceId),32)
    local work={'plant','water','harvest','sell','hatch'}; local cursor=0
    task.spawn(function()
        while ui.Gui.Parent do
            cursor=cursor%#work+1; local id=work[cursor]
            if toggles[id] then invoke(id,true) else invoke('state',true) end
            task.wait(.8)
        end
    end)
    ui.SetStatus('Ready | Own Studio garden backend required')
    return ui
end
