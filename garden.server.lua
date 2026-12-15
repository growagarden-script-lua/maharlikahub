-- Original session-only garden game for an experience you own.
-- All economy and state changes are validated and performed on the server.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local remote = Instance.new("RemoteFunction")
remote.Name = "MaharlikaGardenV1"
local states, last = {}, {}
local rng = Random.new()
local function newState()
    return {coins=100, seeds=5, fruits=0, eggs=0, pets={}, crops={}, equipped=0,
        harvested=0, claimed=false, nextPet=0}
end
local function stateFor(player)
    if not states[player] then states[player] = newState() end
    return states[player]
end
local function snapshot(s)
    local crops, pets = {}, {}
    for i,c in ipairs(s.crops) do
        crops[i] = {readyIn=math.max(0, math.ceil(c.ready-os.clock())), watered=c.watered}
    end
    for i,p in ipairs(s.pets) do
        pets[i] = {id=p.id, name=p.name, age=p.age, weight=p.weight, mutation=p.mutation}
    end
    return {coins=s.coins,seeds=s.seeds,fruits=s.fruits,eggs=s.eggs,crops=crops,pets=pets,
        equipped=s.equipped,harvested=s.harvested,claimed=s.claimed}
end
local function selected(s)
    for _,p in ipairs(s.pets) do if p.id == s.equipped then return p end end
end
local function act(s, action)
    if action == "state" then return true,"Ready" end
    if action == "plant" then
        if s.seeds < 1 or #s.crops >= 8 then return false,"Need a seed and a free plot" end
        s.seeds=s.seeds-1; table.insert(s.crops,{ready=os.clock()+20,watered=false}); return true,"Carrot planted"
    elseif action == "water" then
        local count=0
        for _,c in ipairs(s.crops) do
            if not c.watered and c.ready>os.clock() then c.watered=true; c.ready=math.max(os.clock(),c.ready-8); count=count+1 end
        end
        return count>0,"Watered "..count.." crops"
    elseif action == "harvest" then
        local count=0
        for i=#s.crops,1,-1 do if s.crops[i].ready<=os.clock() then table.remove(s.crops,i); count=count+1 end end
        s.fruits=s.fruits+count; s.harvested=s.harvested+count
        return count>0,"Harvested "..count.." carrots"
    elseif action == "sell" then
        if s.fruits==0 then return false,"No carrots to sell" end
        local earned=s.fruits*8; s.coins=s.coins+earned; s.fruits=0; return true,"Sold for "..earned.." coins"
    elseif action == "buySeed" or action == "buyEgg" then
        local price=action=="buySeed" and 5 or 25
        if s.coins<price then return false,"Not enough coins" end
        if action=="buySeed" and s.seeds>=100 then return false,"Seed storage full" end
        if action=="buyEgg" and s.eggs>=20 then return false,"Egg storage full" end
        s.coins=s.coins-price
        if action=="buySeed" then s.seeds=s.seeds+1 else s.eggs=s.eggs+1 end
        return true,"Purchased"
    elseif action == "hatch" then
        if s.eggs==0 or #s.pets>=12 then return false,"Need an egg and free pet storage" end
        s.eggs=s.eggs-1; s.nextPet=s.nextPet+1
        local names={"Bunny","Chick","Turtle"}
        local p={id=s.nextPet,name=names[rng:NextInteger(1,#names)],age=1,weight=rng:NextInteger(10,30)/10,mutation="Normal"}
        table.insert(s.pets,p); s.equipped=p.id; return true,"Hatched "..p.name
    elseif action == "cyclePet" then
        if #s.pets==0 then return false,"Hatch a pet first" end
        local index=0
        for i,p in ipairs(s.pets) do if p.id==s.equipped then index=i end end
        local p=s.pets[index % #s.pets + 1]; s.equipped=p.id; return true,"Equipped "..p.name
    elseif action == "unequip" then
        s.equipped=0; return true,"Pet unequipped"
    elseif action == "train" or action == "feed" or action == "mutate" then
        local p=selected(s)
        if not p then return false,"Equip a pet first" end
        if action=="train" then
            if p.age>=50 then return false,"Maximum age reached" end
            if s.coins<3 then return false,"Training costs 3 coins" end
            s.coins=s.coins-3; p.age=p.age+1; return true,"Pet gained 1 age"
        elseif action=="feed" then
            if s.fruits<1 or p.weight>=20 then return false,"Need a carrot and weight below 20 kg" end
            s.fruits=s.fruits-1; p.weight=math.min(20,p.weight+0.25); return true,"Pet gained weight"
        else
            if p.age<10 or s.coins<20 then return false,"Mutation requires age 10 and 20 coins" end
            s.coins=s.coins-20; local types={"Golden","Crystal","Rainbow"}; p.mutation=types[rng:NextInteger(1,#types)]; return true,"Mutation: "..p.mutation
        end
    elseif action=="claim" then
        if s.claimed or s.harvested<5 then return false,"Harvest 5 carrots; reward once per session" end
        s.claimed=true; s.coins=s.coins+30; return true,"Harvest challenge: +30 coins"
    end
    return false,"Unknown action"
end
remote.OnServerInvoke = function(player, action)
    if type(action)~="string" or #action>24 then return {ok=false,message="Invalid action"} end
    local s=stateFor(player); local now=os.clock()
    if last[player] and now-last[player]<0.15 then return {ok=false,message="Please wait",state=snapshot(s)} end
    last[player]=now
    local ok,message=act(s,action)
    return {ok=ok,message=message,state=snapshot(s)}
end
Players.PlayerRemoving:Connect(function(p) states[p]=nil; last[p]=nil end)
remote.Parent=RS
