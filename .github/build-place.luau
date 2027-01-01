local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local luau = require("@lune/luau")

local xml = fs.readFile("ApexImpact.rbxlx")
local start = assert(xml:find("<roblox ", 1, true))
local place = roblox.deserializePlace(xml:sub(start))
local sources = {}
local function verify(data, binary)
    local world = data.Workspace.ApexWorld
    assert(world.Aurora and world.Vega and world.Frost and #world:GetChildren() == 3)
    assert(data.ReplicatedStorage.Apex.Drivers.ClassName == "RemoteEvent")
    assert(#data.ServerScriptService.Apex.Server.Source > 1000)
    assert(#data.StarterPlayer.StarterPlayerScripts.Client.Source > 1000)
    local count = 0
    for _,obj in ipairs(data:GetDescendants()) do
        if obj:IsA("LuaSourceContainer") then
            local code = obj.Source
            if binary then
                assert(code == sources[obj.Name], "Script changed in RBXL: " .. obj.Name)
            else
                luau.compile(code)
                sources[obj.Name] = code
            end
            count += 1
        end
    end
    assert(count == (binary and 182 or 181), "Incomplete game scripts "..count)
    -- R57: the car materials must travel in the file: a running game may not write their maps
    local shelf=place:GetService("MaterialService")
    for _,n in ipairs({"NYDCarPaint","NYDChrome","NYDRim","NYDRubber","NYDTrim","NYDForged","NYDTwill"}) do
        local m=shelf:FindFirstChild(n) assert(m and m.ClassName=="MaterialVariant" and tostring(m.ColorMap):find("%d") and m.StudsPerTile>0,"Material "..n)
    end
    -- R118: the surfaces of the city and what they stand for
    for prop,n in pairs({AsphaltName="NYDAsphalt",PavementName="NYDSlabs",BrickName="NYDBrick",ConcreteName="NYDConcrete"}) do
        local m=shelf:FindFirstChild(n) assert(m and m.ClassName=="MaterialVariant" and tostring(m.NormalMap):find("%d") and tostring(m.RoughnessMap):find("%d"),"Surface "..n)
        assert(shelf[prop]==n,"Surface for "..prop)
    end
    -- R124: blades of grass on the hills can only be switched on in the file
    do local t=place:GetService("Workspace"):FindFirstChildOfClass("Terrain") assert(t and t.Decoration==true,"Terrain with grass") end
    -- Existing uploaded wet asphalt maps must travel with the place, and the variant must retain asphalt physics.
    local wet=shelf:FindFirstChild("NYDWetAsphalt")
    assert(wet and wet.ClassName=="MaterialVariant" and wet.BaseMaterial==roblox.Enum.Material.Asphalt,"Wet asphalt base material")
    assert(tostring(wet.ColorMap):find("100415570896626") and tostring(wet.NormalMap):find("115040780840020") and tostring(wet.RoughnessMap):find("77744021674985"),"Wet asphalt maps")
    assert(wet.StudsPerTile==12,"Wet asphalt tiling")
    if binary then assert(#data.Workspace.Exhibit:GetDescendants() > 1300) end
end
verify(place, false)
print("Compiled 54 Luau scripts")

-- Exercise deterministic gameplay without services, network or filesystem access.
local safe = {setmetatable=setmetatable,math=math, table=table, string=string, ipairs=ipairs, pairs=pairs, type=type, tostring=tostring}
for _,k in ipairs({"Vector2","Vector3","CFrame","Color3","UDim2","Enum","Instance"}) do
    safe[k] = roblox[k]
end
local function readModule(name)
    local src=sources[name]:gsub('local Cabin=require%b()',"local Cabin={}") -- the cockpit interiors are tested in the engine
    src=src:gsub('local Force=require%b()',"local Force=R68")
    src=src:gsub('local Roll=require%b()',"local Roll=ROLL")
    src=src:gsub('local Hills=require%b()',"local Hills=HILLS")
    src=src:gsub('local Land=require%b()',"local Land=LAND")
    return luau.load(src, {environment=safe, injectGlobals=false, debugName=name})()
end
safe.ROLL=readModule("Roll")
safe.LAND=readModule("Land") -- R154
safe.HILLS=readModule("Hills")
local R,D,cars = readModule("Region"),readModule("Dynamics"),readModule("Motors")
assert(#cars >= 6 and #R.routes == 5)
assert(place.ServerScriptService.Apex.MidtownService.ClassName=="Script")
assert(place.ServerScriptService.Apex.Teller.ClassName=="ModuleScript")
assert(place.ReplicatedStorage.Apex.Peds and place.ReplicatedStorage.Apex.Venues)
assert(#R.stores==11 and #R.places==27 and #R.boutiques==3)
for _,b in ipairs(R.boutiques) do assert(R.byLot[b.lot]==b and not table.find(R.stores,b)) end
local function inCity(p)
    local x=p.x-R.origin
    do local d=R.land.road(x,p.z) if d and d<=1 then return true end end -- R154: the streets of the island
    if p.z<=R.bounds.north then return R.hills.inside(x,p.z) end -- R107: the hills
    return x>R.bounds.west and x<R.bounds.east and p.z>R.bounds.north and p.z<R.bounds.south
end
for _,e in ipairs(R.edges) do
    assert(inCity(e.a) and inCity(e.b) and not e.bridge and not e.tunnel and (e.k==3 or e.k==4))
end
for _,route in ipairs(R.routes) do
    assert(inCity(route.start) and #route.gates>8)
    for _,g in ipairs(route.gates) do
        local e,d=R.near(g.x,g.z)
        assert(inCity(g) and e and d<e.w)
    end
end
for _,entry in ipairs(R.places) do
    if entry.store then
        local p=entry.start
        local v=R.stores[entry.store].frame:PointToObjectSpace(roblox.Vector3.new(p.x,0,p.z))
        assert(v.Z<0 and v.Z> -80 and math.abs(v.X)<52)
    end
end
assert(place.ServerScriptService.Apex.Cops.ClassName=="ModuleScript")
safe.R68=readModule("Force")
local cops=readModule("Cops")
assert(cops.count(0)==0 and cops.count(1)==2 and cops.count(2)==2 and cops.count(4)==4 and cops.count(5)==6)
assert(cops.accuracy(10,0,false,2,2,false)>cops.accuracy(80,0,false,2,2,false))
assert(not cops.mayFire(1,true,false,false,true,10,false) and cops.mayFire(2,false,false,false,true,40,false))
local a={}
assert(not cops.contact(a,10,1,true,true,6) and not cops.contact(a,11,1,true,true,6))
assert(not cops.contact(a,12,1,true,false,5) and not cops.contact(a,13,1,true,true,5))
assert(cops.contact(a,15,1,true,true,6))
assert(not cops.contact(a,16,2,true,true,5) and not cops.contact(a,19,1,false,true,5))
print("Verified pursuit sizing, sight interruption, distance accuracy and arrest clock")
-- R55: robberies were rewritten; their locks, payout and timing are tested in the engine (play/test.luau, guard "rob")
print("Verified Midtown bounds and entrances")
for _,car in ipairs(cars) do if not car.hidden then
    for k,course in ipairs(R.routes) do
        local v, n = D.start(course.start), 1
        for tick=1,30000 do
            local goal = course.gates[n]
            local dx,dz = goal.x-v.x,goal.z-v.z
            local dist = math.sqrt(dx*dx+dz*dz)
            local e,_,along = R.near(v.x,v.z)
            if e and course.loop and e.k==3 then
                local x,_,z = R.sample(R.roads[e.k],e.s+along+math.max(27,v.speed*.47),8)
                dx,dz = x-v.x,z-v.z
            end
            local turn = D.turn(math.atan2(dx,-dz)-v.yaw)
            local target = (course.loop and 158 or 160)-math.min(99,math.abs(turn)*325)
            local gas = math.clamp((target-v.speed)/8,-.97,1)
            assert(D.step(R,car,v,gas,math.clamp(turn*4.4,-1,1),false,1/120), "Left map")
            if dist<37 then n+=1 end
            if n>#course.gates then break end
        end
        assert(n>#course.gates, car.name.." missed gate "..n.." on course "..k)
    end
    local v=D.start(R.routes[1].start)
    for _=1,530 do assert(D.step(R,car,v,1,0,false,1/120)) end
    assert(v.speed>(car.accel<34 and 80 or 95) and D.contact(v,{x=v.x+1,z=v.z-10,yaw=math.pi,y=v.y,velocity=65}),car.name.." "..v.speed)
    assert(v.front>0 and v.impact>.5,car.name.." impact")
    for _=1,750 do assert(D.step(R,car,v,-1,0,false,1/120)) end
    assert(v.limp<=1 and (v.failed and v.speed==0 or v.speed<0),"One blow takes at most one wheel") -- R81
    v=D.start(R.routes[1].start)
    assert(not v.frame and not v.failed and v.serial==0)
    for _=1,240 do assert(D.step(R,car,v,-1,0,false,1/120)) end
    assert(v.speed < -20)
end end
print("Passed 20 Midtown routes without traffic, impact and reverse tests for 4 vehicles")

local structure = D.cage()
assert(#structure.nodes == 28 and #structure.links == 114)
local attempts = 0
for _,car in ipairs({1,3}) do
    for _,speed in ipairs({20,50,90,150,220}) do
        for k,pos in ipairs({{0,1},{-.71,1},{-1,0},{1,.27},{.28,1},{0,1},{-.6,1},{1,0}}) do
            local v=D.start(R.routes[4].start)
            v.speed=speed
            v.mid=car==1
            v.mass=car==1 and 1460 or 1740
            if k==6 then
                assert(D.contact(v,{x=v.x+math.sin(v.yaw)*9,z=v.z-math.cos(v.yaw)*9,yaw=v.yaw+math.pi,y=0,velocity=20,mass=1920}))
            else
                assert(D.impact(v,k==4 and speed*.16+4 or speed,pos[1],pos[2],k==5 and "pole" or "bench"))
            end
            if k==7 then v.cool=0 assert(D.impact(v,speed,1,.04,"bench")) end
            assert(v.frame.sleep)
            for _,node in ipairs(v.frame.nodes) do assert((node.p-node.rest).Magnitude<=node.cap+.001) end
            if k==8 then v=D.start(R.routes[4].start) assert(v.serial==0 and not v.frame and v.limp==0) end
            attempts+=1
        end
    end
end
print("Validated",attempts,"structural scenarios")
for index,patch in ipairs(D.patches) do
    for level,speed in ipairs(D.loads) do
        local v=D.start(R.routes[1].start)
        assert(D.loadTest(v,index,level) and v.hit.nominal==speed and v.frame.sleep)
        assert(not D.loadTest(v,index,level))
        if index==7 then assert(v.notches[-1]>0 and v.limp==0 and v.damage[2]<v.damage[1]) end
    end
end
print("Checked interactive load presets")
for i=1,7 do
    local canopy=readModule("Tree"..i)
    assert(#canopy==3)
    for _,layer in ipairs(canopy) do assert(#layer>0 and #layer%9==0) end
end
print("Checked seven canopy meshes")
-- Preview in Studio edit mode uses the mobile fallback. Play loads editable surfaces on supported clients.
local G,body,Shell = readModule("Geometry"),readModule("Coachwork"),readModule("Shell")
local C,V,M = roblox.CFrame.new,roblox.Vector3.new,roblox.Enum.Material
-- Guard a complete crossing between slow client frames and off-centre contacts.
local cache={}
for _,name in ipairs({"Orbit00","Orbit01","Orbit02","Orbit10","Orbit11","Orbit12","Lynx00","Lynx01","Lynx02","Lynx10","Lynx11","Lynx12","Nord00","Nord01","Nord02","Nord10","Nord11","Nord12","Cage00","Cage01","Cage02","Cage12","Cage10","Cage11"}) do cache[name]=readModule(name) end
safe.script={Parent={Cage02="Cage02",Cage12="Cage12",Cage00="Cage00",Cage01="Cage01",Cage10="Cage10",Cage11="Cage11"}}
safe.require=function(key) return assert(cache[key]) end
for name,rows in pairs(cache) do
    safe.script.Parent[name]=name
    for _,row in ipairs(rows) do
        assert(#row[3]%3==0 and #row[4]%3==0)
        if row[5] then assert(#row[5]==#row[3]) end
        for _,id in ipairs(row[4]) do assert(id>=1 and id*3<=#row[3]) end
    end
end
safe.tonumber=tonumber
for _,prefix in ipairs({"Cage","Lynx","Orbit","Nord"}) do
    local sets={{},{}}
    for level=0,1 do
        for i=0,2 do
            for _,r in ipairs(cache[prefix..level..i]) do
                sets[level+1][r[1].."_"..r[2]]=true
            end
        end
    end
    for i=1,2 do
        for id in pairs(sets[i]) do assert(sets[3-i][id],prefix.." unmatched "..id) end
    end
end
print("Verified high/low material and panel parity")
local CoachMesh=readModule("CoachMesh")
for _,entry in ipairs(R.places) do
    local v=D.start(entry.start)
    local e,gap=R.near(v.x,v.z)
    assert(e and gap<e.w-6,entry.title)
    for _=1,240 do assert(D.step(R,cars[1],v,1,0,false,1/120)) end
    assert(v.serial==0,entry.title)
end
print("Verified",#R.places,"free driving starts")
local function probe()
    local v = D.start(R.routes[1].start)
    v.speed = 316
    assert(D.contact(v,{x=v.x,z=v.z+19,yaw=math.pi,y=0,velocity=65},0,38.1))
    assert(v.front>.95 and v.rear==0)
    local side = D.start(R.routes[4].start)
    assert(D.impact(side,21,-1,.16,"rail"))
    assert(side.damage[3]>0 and side.damage[4]==0)
    assert(not D.impact(side,21,-1,.16,"rail"))
    local old = side.damage[3]
    side.cool=0
    assert(D.impact(side,58,-1,0,"rail") and side.damage[3]>old)
    local crash=D.start(R.bench)
    for _=1,760 do
        assert(D.step(R,cars[1],crash,1,0,false,1/120))
        R.testWall(crash,D)
    end
    assert(crash.crashComplete and crash.worst>.9 and crash.speed==0)
    local rig=body.build(G,cars[1],0xEF590E,Shell,CoachMesh)
    local panel=rig.skin.fields.Hood_Paint
    assert(#panel.g.faces>25)
    local before={}
    for _,p in ipairs(panel.group:GetChildren()) do before[p]=p.CFrame.Position end
    rig:crush(crash,D)
    local displacement=0
    for p,pos in pairs(before) do displacement=math.max(displacement,(pos-p.CFrame.Position).Magnitude) end
    assert(displacement>.4)
    assert(rig.skin.broken[1] and rig.amount>=3 and rig.moved>150)
    print("C10 impact verified",math.floor(crash.hit.power),"km/h",rig.moved,"vertices",rig.amount,"detached")
end
probe()
local exhibit = G.group(place.Workspace,"Exhibit")
for id,spec in ipairs(cars) do
    local before = G.count
    local rig = body.build(G,spec,({0xEF590E,0x1265E0,0x097565,0xE2B777})[id] or 0x808080,Shell,CoachMesh)
    assert(#rig.wheels==4 and #rig.lamps==2 and #rig.brakes>=4)
    for _,wheel in ipairs(rig.wheels) do
        local offset=V(spec.track*wheel.side,spec.rad,wheel.z)
        for _,p in ipairs(wheel.model:GetChildren()) do
            if p:IsA("BasePart") then p.CFrame = C(offset)*p.CFrame end
        end
    end
    for _,p in ipairs(rig.steer:GetChildren()) do
        if p:IsA("BasePart") then p.CFrame = rig.steerCF*p.CFrame end
    end
    assert(G.count-before>1300 and G.count-before<6900)
    print("Checked",spec.name,G.count-before,"parts")
    if id==1 then rig:place(exhibit) end
end
G.part(exhibit,C(0,-.55,0),V(130,1.1,130),0x273440,M.SmoothPlastic,nil,nil,.22)
G.part(exhibit,C(0,12,23),V(104,24,1),0x0C1B2A,M.Metal)
G.part(exhibit,C(-22,12,0),V(1,24,81),0x0E1E2B,M.Metal)
for _,y in ipairs({1,13}) do
    G.part(exhibit,C(-21.42,y,0),V(.23,.18,60),0x68F5DB,M.Neon)
    G.part(exhibit,C(0,y,22.42),V(43,.18,.23),0x68F5DB,M.Neon)
end
local board=G.part(exhibit,C(-7,7,22.39),V(24,4,.37),0x0C1B2A)
G.sign(board,"N E W   Y O R K     D R I V E",0xDEFAFF,nil,1000)
-- In a headless snapshot, Lune does not migrate the legacy Font enum.
-- Use the full serialized FontFace type for the preview labels.
for _,p in ipairs(exhibit:GetDescendants()) do
    if p:IsA("TextLabel") then
        p.FontFace = roblox.Font.new("rbxasset://fonts/families/Montserrat.json",
            roblox.Enum.FontWeight.Bold, roblox.Enum.FontStyle.Normal)
    end
end
-- R174: the loading screen stands in ReplicatedFirst: it runs before the city has come
do local first=place:GetService("ReplicatedFirst") for _,o in ipairs(first:GetChildren()) do o:Destroy() end local apex=place.ReplicatedStorage.Apex
    local m=roblox.Instance.new("ModuleScript") m.Name="Opening" m.Source=apex.Opening.Source m.Parent=first
    local l=roblox.Instance.new("LocalScript") l.Name="First" l.Source=apex.First.Source l.Parent=first apex.First:Destroy() end
-- R174: the models of the game travel inside the file (tools/shelf); a server used to fetch all of them while the first players were already playing
do local box=roblox.deserializeModel(fs.readFile("assets/shelf.rbxm"))[1] assert(box.Name=="NYDAssets" and #box:GetChildren()>400,"The shelf of models") box.Parent=place.ReplicatedStorage end
local packed = roblox.serializePlace(place)
verify(roblox.deserializePlace(packed),true)
fs.writeFile("ApexImpact.rbxl", packed)
print("Verified binary place", #packed, "bytes")
