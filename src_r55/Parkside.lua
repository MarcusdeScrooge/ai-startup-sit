-- R153. ROUND CENTRAL PARK: the owner wanted tall houses on the other sides of the park too, as in New York, and a fine way from the city into the
-- suburb. Here: the rows of CENTRAL PARK WEST, FIFTH AVENUE and CENTRAL PARK NORTH, behind the last one a wood with the stone viaduct of the
-- MAPLE HILLS LINE: the two streets to the suburb go through its great arches, trains run over it by the clock of the server.
-- Houses: tools/rooms/parkrow.py. Everything that comes and goes: module Quarter.
local Quarter=require(script.Parent:WaitForChild("Quarter"))
local P=Quarter.plan({DATA=require(script.Parent:WaitForChild("ParkData"))})
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,abs,min,max,floor=math.pi,math.abs,math.min,math.max,math.floor
P.SIZE={twin={154,104},mans={142,100},slab={122,94},brick={104,90},glass={96,96},deco={132,102},modern={116,84},span={120,38},half={60,38},gate={160,38},watertower={50,50}}
P.LAND={-1700,-1700,1600,-100}
local Y=.16 -- the pavement of the city
-- Central Park West: fronts to the east; Fifth Avenue: to the west; Central Park North: to the south
P.row(1,-1574,-1288,-730,{"twin","slab","brick","mans"}) P.row(1,-1574,-666,-112,{"deco","slab","twin","brick"}) -- R158: W 79 and E 79 STREET go through
P.row(3,1374,-1186,-692,{"mans","slab","glass","deco"}) P.row(3,1374,-290,-128,{"twin"}) -- between them the museum (module Museum)
P.row(0,-1438,-1478,-692,{"slab","twin","brick","deco","modern","slab"}) P.row(0,-1438,-588,848,{"mans","glass","slab","brick","twin","deco","modern","slab","mans","glass","brick"}) P.row(0,-1438,952,1312,{"twin","slab"})
for _,h in ipairs(P.HOUSES) do h.cf=C(0,Y,0)*h.cf end
-- the viaduct
P.LINE={z=-1628,y=36,gates={-640,900},from=-1560,to=1580}
do local z=P.LINE.z P.set("gate",-640,z,0) P.set("gate",900,z,0)
    for i=0,6 do P.set("span",-780-120*i,z,0) end P.set("half",-530,z,0) for i=0,10 do P.set("span",-440+120*i,z,0) end for i=0,4 do P.set("span",1040+120*i,z,0) end end
-- a train of the line: from end to end and back, it waits out of sight. seconds for the way, for the rest
P.RUN,P.REST=46,38
function P.train(t) -- x of its middle or nil, direction
    local round=(P.RUN+P.REST)*2 local u=t%round local back=u>=P.RUN+P.REST if back then u-=P.RUN+P.REST end if u>P.RUN then return nil,back and -1 or 1 end
    local k=u/P.RUN local a,b=P.LINE.from-150,P.LINE.to+150 return back and b+(a-b)*k or a+(b-a)*k,back and -1 or 1
end
-- kinds: Walk (pavement), Belt (the wood round the viaduct), House, Rail
function P.deck(emit)
    for _,q in ipairs({{-1546,-660},{-620,880},{920,1346}}) do emit("Walk",C((q[1]+q[2])/2,-.14,-1492),V(q[2]-q[1],.6,148)) emit("Belt",C((q[1]+q[2])/2,-.2,-1628),V(q[2]-q[1],.6,124)) end
    Quarter.solids(P,emit)
    for _,x in ipairs({P.LINE.from-21,P.LINE.to+21}) do emit("End",C(x,28,P.LINE.z),V(42,56,38)) end -- the line goes into the hill at both ends
end
-- ================================================================================================ the device
-- c: G,R,Park,Rooms,breathe(),oneShot
function P.client(c)
    local M=Enum.Material local G,R=c.G,c.R local X=R.origin local O=C(X,0,0) local part=c.Park.part
    local K=Quarter.client({G=G,R=R,Park=c.Park,Rooms=c.Rooms,breathe=c.breathe,P=P,name="NYDParkside",beat=3,look={Walk={0x8F8B84,M.Pavement},Belt=G.winter and {0xD6DEE6,M.Snow} or {0x55632F,M.Grass},End={0x8D8579,M.Cobblestone,wall=true}}})
    for i,x in ipairs({P.LINE.from,P.LINE.to}) do local s=i==1 and 1 or -1 part(K.base,O*C(x-s*.1,46.5,P.LINE.z)*A(0,0,0),V(.6,18,30),0x0E0F11) end -- the dark mouths at the ends
    -- the pavement in front of the houses: lamps, trees, benches
    local IRON=0x24282B local near
    local function lamp(f,x,z,dir,lit) local p=O*C(x,.16,z)*A(0,dir,0) part(f,p*C(0,.9,0),V(1.3,1.8,1.3),IRON,M.Metal) part(f,p*C(0,8,0),V(.42,16,.42),IRON,M.Metal) part(f,p*C(0,16.3,1.3),V(.3,.3,3),IRON,M.Metal) local l=part(f,p*C(0,15.3,2.7),V(1.2,1,1.2),0xFFE2AE,M.Neon) if lit then K.night(l,40,1.15) end end
    local function bench(f,cf) part(f,cf*C(0,1.6,0),V(7,.3,2),0x7A5638,M.WoodPlanks) part(f,cf*C(0,2.9,-1),V(7,1.3,.25),0x7A5638,M.WoodPlanks) for _,s in ipairs({-1,1}) do part(f,cf*C(s*2.8,.8,0),V(.35,1.6,1.9),IRON,M.Metal) end end
    local function dress(i) -- a stretch of 280 studs
        local f=Instance.new("Folder") f.Name="Pavement" local n=0 local x0=i*280
        for x=x0+14,x0+279,28 do if x>-1530 and x<1330 and abs(x+640)>34 and abs(x-900)>34 then n+=1 local k=(n+i)%3
            if k==0 then lamp(f,x,-1420.5,0,n%2==0) elseif k==1 and G.tree then part(f,O*C(x,.18,-1423),V(5,.1,5),0x4A3B2C,M.Ground) G.tree(f,O*C(x,.1,-1423),20+n%4*2.2,n*7+i) else bench(f,O*C(x,.16,-1430)) end end if n%3==0 then c.breathe() end end
        return f
    end
    local zones={}
    local function pavement(x,z)
        local r=({190,260,340,440})[G.quality or 2] local dz=max(0,-1424-z,z+1424) local best,bd
        for i=-6,4 do local dx=max(0,i*280-x,x-(i+1)*280) local d=math.sqrt(dx*dx+dz*dz) local e=zones[i] if e and d>r+120 then if e.f then e.f:Destroy() end zones[i]=nil elseif not e and d<r and (not bd or d<bd) then best,bd=i,d end end
        if best and not near then near=true local e={} zones[best]=e task.spawn(function() local ok,f=pcall(dress,best) near=nil if not ok then warn("[NYD] park pavement: "..tostring(f)) return end if zones[best]==e then e.f=f f.Parent=K.top else f:Destroy() end end) end
    end K.zones=zones
    -- the train: three carriages of the line
    local clock=c.now or function() return workspace:GetServerTimeNow() end local cars={} local CAR=c.car
    local function carriages()
        if #cars>0 or not CAR then return #cars>0 end local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild(CAR.model) if not src then return false end
        for i=1,3 do local m=Instance.new("Model") m.Name="LineCar" if c.Rooms.dress(m,src,C())==0 then m:Destroy() return false end for _,p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then p.CanCollide=false p.CanQuery=false p.CastShadow=false end end m.WorldPivot=C() cars[i]={m=m} end return true
    end
    function K.train(at)
        local x,dir=P.train(clock()) local d=x and ((X+x-at.X)^2+(P.LINE.z-at.Z)^2)^.5 or 1e9 local show=d<1500 and carriages()
        for i,e in ipairs(cars) do local q=x and x+(i-2)*57 local on=show and q>P.LINE.from-20 and q<P.LINE.to+20 if on then e.m:PivotTo(O*C(q,P.LINE.y+1.1,P.LINE.z+dir*7)) end if (e.m.Parent~=nil)~=(on==true) then e.m.Parent=on and K.top or nil end end K.trainX=x
    end
    local base=K.tick
    function K.tick(at) local slow=base(at) if at.Z<900 then K.train(at) end if slow then pavement(at.X-X,at.Z) end end
    return K
end
return P
