local fs=require("@lune/fs")
local r=require("@lune/roblox")
local luau=require("@lune/luau")
local world=r.deserializePlace(fs.readFile("ApexImpact.rbxl"))
local src={}
for _,o in ipairs(world:GetDescendants()) do if o:IsA("LuaSourceContainer") then src[o.Name]=o.Source end end
local function part(source,a,b)
 local start=assert(string.find(source,a,1,true),a)
 local stop=assert(string.find(source,b,start+1,true),b)
 return source:sub(start,stop-1)
end
local env={_G={},workspace={GetServerTimeNow=function() return 100 end},task={delay=function(t,f) end}}
for _,k in ipairs({"Vector2","Vector3","CFrame","Color3","UDim2","Enum","Instance"}) do env[k]=r[k] end
local function run(src,n) return luau.load(src,{environment=env,debugName=n})() end
local svc=src.Server
env.rules=run(src.Region,"Region")
local test="local _G={}\n"..part(svc,"local PRICES=","local START_CASH")..[[
local queue={} local task={delay=function(t,f) table.insert(queue,f) end}
local pr={cash=60000,gear={},owned={},ammo={},rev=0}
local p=Instance.new("Folder")
p:SetAttribute("OnFoot",true) p:SetAttribute("InStore",true)
local char=Instance.new("Model") char.Name="Character" char.Parent=p
local bag=Instance.new("Folder") bag.Name="Backpack" bag.Parent=p
local root=Instance.new("Part") root.Position=Vector3.new(-10287,423,1158)
local hum={Health=100}
local function rootOf() return root,hum end
local function publish() end
local dirty,profile={},{[p]=pr}
local Economy={}
]]..part(svc,"function Economy.add(","function Economy.buy(")..part(svc,"local function tag(","-- Real weapon meshes")..part(svc,"function Atelier.attach","local function fitMods")..[[
local function giveWeapon() end
]]..svc:sub((assert(svc:find("-- Kiosk transactions",1,true))))..[[
local A=Atelier
local function buy(id) local r=_G.NYDArmsBuy(p,id) pr.debounce=0 return r end
local function catalog() return _G.NYDCatalog(p) end
assert(#catalog().items==24)
assert(buy("makarov")==true and pr.cash==58500)
assert(buy("mod_makarov_drum")=="error")
assert(buy("mod_makarov_scope")==true)
assert(A.tune(pr,"makarov").scope)
local cash=pr.cash
assert(buy("mod_makarov_scope")==true and not A.tune(pr,"makarov").scope and cash==pr.cash)
assert(buy("saiga")==true)
local function rounds() local w=A.tune(pr,"saiga") return A.rounds(pr,"saiga",w),w end
local a,u=rounds() assert(u.mag==5 and a.clip==5 and a.stock==40)
assert(buy("mod_saiga_drum")==true)
local b,v=rounds() assert(v.mag==10 and v.reload>u.reload and b.clip==5 and b.stock==40)
assert(buy("mod_saiga_heavy")==true)
local c,w=rounds() assert(w.mag==20 and w.reload>v.reload and c.clip==5)
print("Feed",u.mag,u.reload,v.mag,v.reload,w.mag,w.reload)
c.clip=20 c.stock=25
assert(buy("mod_saiga_heavy")==true)
local d,y=rounds() assert(d.clip==5 and d.stock==40 and y.mag==5)
cash=pr.cash
assert(buy("pack_saiga")==true and d.stock==45 and pr.cash==cash-35)
assert(buy("fill_saiga")==true and d.stock==120)
cash=pr.cash assert(buy("fill_saiga")=="full" and pr.cash==cash)
function hum:TakeDamage(damage) self.Health=math.max(0,self.Health-damage) end
hum.Health=63
assert(buy("armor")==true and hum.Health==63 and p:GetAttribute("Armor")==100)
cash=pr.cash
assert(buy("vest")=="full" and buy("armor")=="full" and pr.cash==cash)
rules.damagePlayer(p,hum,35)
assert(p:GetAttribute("Armor")==65 and hum.Health==63)
assert(buy("medkit")==true and hum.Health==100 and p:GetAttribute("Armor")==65)
rules.damagePlayer(p,hum,74)
assert(p:GetAttribute("Armor")==0 and hum.Health==91)
assert(buy("vest")==true and p:GetAttribute("Armor")==50 and hum.Health==91)
rules.damagePlayer(p,hum,145)
assert(hum.Health==0 and p:GetAttribute("Armor")==0)
assert(buy("medkit")=="away")
hum.Health=100
print("Armor, medkit, overkill, full and dead purchase cases passed")
assert(buy("pack_belt")=="error")
root.Position=Vector3.zero assert(buy("belt")=="away")
root.Position=Vector3.new(-10256,4,1126)
assert(buy("look_1_1")==true and pr.gear.style1=="look_1_1" and #catalog().items==12)
assert(buy("look_1_1")==true and not pr.gear.style1)
p:SetAttribute("InStore",true) root.Position=Vector3.new(-10287,423,1159) pr.cash=0
assert(buy("belt")=="cash")
for id in pairs(PRICES) do pr.owned[id]=true end
pr.gear.makarovfeed="mod_makarov_drum" assert(A.tune(pr,"makarov").mag==8)
local example=Instance.new("Tool")
for _,k in ipairs(ORDER) do
 local w=A.tune(pr,k)
 example:SetAttribute("Kind",k)
 example:SetAttribute("Damage",w.damage)
 example:SetAttribute("Melee",w.melee==true)
 example:SetAttribute("Taser",w.taser==true)
 example:SetAttribute("Rounds",w.mag or 0)
 local allowed=({pistol=true,makarov=true,m1911=true,prism=true,snub=true})[k]==true
 assert(rules.holdUp(example,false)==allowed,k)
 assert(rules.holdUp(example,true)==(not w.melee and not w.taser and k~="grenade"),k)
 example:SetAttribute("LoadingUntil",105)
 assert(not rules.holdUp(example,false) and not rules.holdUp(example,true))
 example:SetAttribute("LoadingUntil",nil)
 example:SetAttribute("Rounds",0)
 assert(not rules.holdUp(example,false) and not rules.holdUp(example,true))
end
assert(not rules.holdUp(nil,true))
print("21 tool kinds checked for tills and bank, loaded/empty/reloading")
local count=0
for _,k in ipairs(ORDER) do
 local w=A.tune(pr,k)
 if not w.asset then
    local t=A.bind(A.build(k),p,k)
    assert(t:FindFirstChild("Muzzle",true) and t:GetAttribute("Rounds")==w.mag)
    if w.mag>1 then assert(A.use(p,t,k,w,100) and t:GetAttribute("Rounds")==w.mag-1) end
    count+=1
 end
end
assert(count==8)
local t={Parent=char,Kind="saiga"}
function t:GetAttribute(k) return self[k] end
function t:SetAttribute(k,v) self[k]=v end
t.AncestryChanged={Connect=function(_,f) t.cancel=f return {Disconnect=function() end} end}
pr.ammo.saiga={clip=2,stock=4}
A.reload(p,t)
assert(t.LoadingUntil==102.5)
A.reload(p,t)
assert(#queue==1)
t.Parent=bag t.cancel() queue[1]()
assert(pr.ammo.saiga.clip==2 and pr.ammo.saiga.stock==4)
t.Parent=char A.reload(p,t) queue[2]()
assert(t.Rounds==5 and t.Stock==1 and not t.LoadingUntil)
t.Kind="shotgun" pr.ammo.shotgun={clip=1,stock=4}
A.reload(p,t) queue[3]()
assert(t.Rounds==2 and t.Stock==3 and t.LoadingUntil)
assert(A.use(p,t,t.Kind,A.tune(pr,t.Kind),101))
queue[4]() assert(t.Rounds==1 and t.Stock==3 and not t.LoadingUntil)
print("Passed reload, cancellation and shell interruption with simulated timing")
print("Passed catalogue, ownership, ammo, styles, armor and",count,"tool models")
]]
run(test,"ShopTest")
run("local Atelier={}\n"..part(svc,"function Atelier.exitPoint","footRemote.OnServerEvent")..[[
local function free() return 0 end
local function exit(yaw,check) return Atelier.exitPoint(Vector3.zero,yaw,check) end
assert(math.abs(exit(0,free).Position.X+6.8)<.001)
assert(math.abs(exit(math.pi/2,free).Position.Z+6.8)<.001)
assert(exit(0,function(v) if v.X>0 then return 1 end end).Position.X>6)
assert(exit(0,function(v) if v.Z>10 then return 0 end end).Position.Z>11)
assert(not exit(0,function() return nil end))
print("Exit sides, rotation, rear and blocked exit passed")
]],"Exit")
run("local _G={}\n"..part(svc,"local PRICES=","local START_CASH")..[[
local c=Instance.new("Model")
local p={Character=c,UserId=17,GetAttribute=function(_,n)return n=="OnFoot" end}
local tool=Instance.new("Tool") tool:SetAttribute("Kind","saiga") tool.Parent=c
local root={Position=Vector3.zero}
local function rootOf() return root,{Health=100} end
local pr={cash=0,gear={},owned={saiga=true},ammo={},rev=0}
local profile,dirty,shotAt={[p]=pr},{},{}
local RaycastParams={new=function()return {}end}
local workspace={GetServerTimeNow=function() return 100 end,Raycast=function() return nil end}
local Random={new=function()return {NextNumber=function() return .1 end} end}
local count,reports=0,0
local shotEvent={Fire=function() reports+=1 end}
local function stars()return 1 end
local receive
local armsRemote={OnServerEvent={Connect=function(_,cb)receive=cb end},FireAllClients=function(_,op,uid,origin,batch) assert(op=="volley" and uid==17 and #batch==8) count+=1 end}
]]..part(svc,"function Atelier.sync","local function fitMods")..part(svc,"armsRemote.OnServerEvent","-- ===== Patrol cars")..[[
local function fire(t) receive(p,"fire",Vector3.new(0,1.45,0),Vector3.new(0,0,-1),false,t) end
fire(Instance.new("Tool"))
assert(count==0 and reports==0 and pr.rev==0)
fire(tool) fire(tool)
assert(count==1 and reports==1 and tool:GetAttribute("Rounds")==4)
print("One volley, eight traces, one alert, stale tool and duplicate rejected")
]],"Volley")
local G=run(src.Geometry,"Geometry") G.quality=3
-- Run the real recycle function, with a minimal local pool.
env.G=G
local pool=part(src.Traffic,"    local function detach(a)","    local generated=0")
run([[local flow={pool={}} local dents={}
]]..pool..[[
local obj=Instance.new("Model")
local panel=Instance.new("Part") panel.Parent=obj
obj.PrimaryPart=panel obj:SetAttribute("TrafficStyle",3)
local glass=Instance.new("Part") glass.Parent=obj
glass:SetAttribute("Alpha0",.25) glass.Transparency=1
local smoke=Instance.new("Attachment") smoke.Name="WreckSmoke" smoke.Parent=panel
panel.CanCollide=false panel.CanQuery=false panel.Transparency=1
panel:SetAttribute("Torn",true) panel:SetAttribute("PanelSolid",true)
panel:SetAttribute("PanelQuery",true) panel:SetAttribute("PanelAlpha",0)
local a={obj=obj,style=5,hits=2,guns={burnt=true},wreck=true}
detach(a)
assert(a.obj==nil and not a.hits and not a.wreck and not a.guns)
assert(flow.pool[3][1]==obj and not flow.pool[5])
assert(glass.Transparency==.25 and not panel:FindFirstChild("WreckSmoke"))
assert(panel.Transparency==0 and panel.CanCollide and panel.CanQuery)
print("Recycled shot-only vehicle restored glass, collision, smoke and pool key")
]],"TrafficPool")
local Motors=run(src.Motors,"Motors")
env.G=G env.Motors=Motors
run(part(src.Client,"-- Shared kit schema","local Cars=module"),"Fleet")
local Cars=run(src.Coachwork,"Coachwork")
local Shell=run(src.Shell,"Shell")
local D=run(src.Dynamics,"Dynamics")
local R=run(src.Region,"Region")
local NY=run(src.Midtown,"Midtown")
local roofs,mask=NY.roofs(R)
for i=1,28 do local L=roofs[i] assert(mask[L.i] and L.i~=R.bank.lot and not R.byLot[L.i] and L.h<=220) end
print("28 service roofs, no bank or venues")
assert(#Motors==7)
for i=5,7 do
    local spec=Motors[i]
    local rig=Cars.build(G,spec,0xF28240,Shell,nil)
    assert(#rig.wheels==4 and #rig.brakes==(i==6 and 7 or 6) and rig.kit and #rig.kit.body>110)
    for _,e in ipairs(rig.skin.parts) do assert(e.part.Parent and e.part.Transparency<1) end
    local remote=G.trafficModel(spec.asset.."_skin",0xF28240,1)
    assert(remote and #remote:GetChildren()>150)
    print("Visible",spec.title,#rig.kit.body,"panels, remote",#remote:GetChildren())
end
local cars={Motors[5],Motors[6],Motors[7]}

for _,car in ipairs(cars) do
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
    print("Speed after 4.42s",car.name,v.speed)
    for _=1,430 do if v.speed>95 then break end assert(D.step(R,car,v,1,0,false,1/120)) end
    assert(v.speed>95 and D.contact(v,{x=v.x+1,z=v.z-10,yaw=math.pi,y=v.y,velocity=65}))
    assert(v.front>0 and v.impact>.5)
    for _=1,750 do assert(D.step(R,car,v,-1,0,false,1/120)) end
    assert(v.failed and v.limp>=2 and v.speed==0,"Destroyed axle should immobilise vehicle")
    v=D.start(R.routes[1].start)
    assert(not v.frame and not v.failed and v.serial==0)
    for _=1,240 do assert(D.step(R,car,v,-1,0,false,1/120)) end
    assert(v.speed < -20)
end
print("Passed 15 utility routes plus forward impact and reverse")
