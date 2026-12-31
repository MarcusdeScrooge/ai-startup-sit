-- R156. QUEENS: the working side of the island, east of the city. Rows of two-family houses with stoops and striped awnings along STEINWAY STREET,
-- JUNCTION AVENUE and NORTHERN BOULEVARD, garden flats, a shop at every other corner, the elevated line beside QUEENS BOULEVARD, a ball court.
-- Between UTOPIA PARKWAY and CROSS BAY ROAD lies WILLETS POINT with its tyre shops and the scrapyard (module Scrap).
-- Houses: tools/rooms/boroughs.py; everything that comes and goes: module Quarter.
local Quarter=require(script.Parent:WaitForChild("Quarter"))
local Data=table.clone(require(script.Parent:WaitForChild("BoroughData"))) local Red=require(script.Parent:WaitForChild("RedwaterData"))
local P=Quarter.plan({DATA=Data})
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,abs,min,max,floor,sin=math.pi,math.abs,math.min,math.max,math.floor,math.sin
P.SIZE={fam_a={37,56},fam_b={37,56},fam_c={37,56},garden={126,66},deli={48,50},auto={80,46},terr_a={105,50},terr_b={105,50},garages={84,22},yards={105,27},school={142,78}}
P.LAND={2960,-1900,5870,20}
P.ROADS={3360,4300,5240} -- the middles of the streets that run north
local Y=-.24 local KERB=25.9 local SET=8
P.PATHS={} P.FENCES={}
-- a street front filled with houses from a to b. turn: where they look (0 south, 1 east, 2 north, 3 west), line: the middle of the street
local count=0
local function front(turn,street,a,b,kinds,gap)
    local s=(turn==0 or turn==1) and -1 or 1 local line=street+s*(KERB+SET) local list,w={},0
    while true do local k=kinds[#list%#kinds+1] local n=P.SIZE[k][1] if w+n>b-a then break end list[#list+1]=k w+=n+(gap or 9) end if #list<1 then return end
    local n0=#P.HOUSES P.row(turn,line,a,b,list)
    for i=1,#list do local h=P.HOUSES[n0+i] count+=1 if h.kind:sub(1,3)=="fam" then -- the walk to the stoop
        local side=7.6 local d=turn==0 and {h.x+side,h.z} or turn==2 and {h.x-side,h.z} or turn==1 and {h.x,h.z-side} or {h.x,h.z+side} local edge=street+s*(KERB-.3)
        P.PATHS[#P.PATHS+1]=(turn==0 or turn==2) and {d[1],(edge+line)/2,5,abs(line-edge)+1} or {(edge+line)/2,d[2],abs(line-edge)+1,5} elseif h.kind:sub(1,4)=="terr" then local e=street+s*(KERB-.3) P.PATHS[#P.PATHS+1]=(turn==0 or turn==2) and {h.x,(e+line)/2,105,abs(line-e)+1} or {(e+line)/2,h.z,abs(line-e)+1,105} end end
end
local F1,F2,F3={"fam_a","fam_b","fam_c","fam_b"},{"fam_c","fam_a","garden","fam_b"},{"fam_b","fam_c","fam_a","fam_a","garden"}
local N,Q,U=-80,-880,-1800
front(0,N,3400,4262,{"deli","fam_a","fam_b","garden","fam_c","fam_a","fam_b","garden","fam_c"}) front(0,N,4338,5202,{"deli","fam_c","garden","fam_a","fam_b","fam_c","garden","fam_a"})
front(2,N,3010,3330,F1) front(2,N,3396,4262,{"fam_b","fam_a","fam_c","auto","fam_a","fam_b"},14) front(2,N,4338,5202,{"fam_c","fam_b","garden","fam_a","fam_c","fam_b","fam_a"},14)
front(1,3360,-1738,-1152,F2) front(1,3360,-1078,-944,{"fam_b","fam_a"}) front(1,3360,-816,-697,{"fam_a","fam_c"},13) front(1,3360,-623,-150,F1,13) -- R158: E 79 and E 96 STREET come in here
front(2,Q,3470,4190,{"deli","fam_a","fam_c","fam_b","garden","fam_a"}) front(2,Q,4410,5130,{"fam_b","garden","fam_c","fam_a","deli"})
-- R157: the blocks inside. Along the avenues terraces of five houses stand back to back with their yards between them; the avenues that cross leave gaps
P.IN={{-280,3360,5240},{-470,3360,4300},{-660,3360,5240},{-1115,3360,5240},{-1320,3360,5240},{-1525,3360,5240}}
local T1,T2,T3={"terr_a","terr_a","fam_b","terr_b","terr_b","fam_a","fam_c"},{"terr_b","terr_a","terr_a","fam_c","fam_a","terr_b"},{"terr_b","fam_a","fam_b","terr_b","terr_a","fam_c","terr_a"}
local West,East={3462,4198},{4402,5138}
for i,q in ipairs({{-280,T1,T1},{-470,T1,T2},{-660,T2,T3}}) do front(2,q[1],West[1],West[2],q[2]) front(0,q[1],West[1],West[2],q[3]) end
front(2,-280,East[1],East[2],T3) P.set("school",4522,-353,0) front(0,-280,4622,East[2],{"terr_a","fam_b","terr_b","fam_c","terr_a"}) front(2,-660,East[1],East[2],T1) front(0,-660,East[1],East[2],T2)
for _,w in ipairs({West,East}) do local e=w==East front(0,-924,w[1]-62,w[2]+64,e and {"garden","terr_b","fam_a","terr_a"} or {"terr_a","deli","terr_b","fam_c"},12) front(2,-1115,w[1],w[2],e and T2 or T3) front(0,-1115,w[1],w[2],e and T1 or T2) front(2,-1320,w[1],w[2],e and T1 or T2) front(0,-1320,w[1],w[2],e and T3 or T1) front(2,-1525,w[1],w[2],e and T3 or T1) front(0,-1525,w[1],w[2],e and T2 or T3)
    front(2,U,w[1],w[2],F1,14) front(0,U,w[1]-60,w[2]+60,e and {"fam_a","garden","fam_c","fam_b"} or {"fam_c","fam_b","fam_a","garden","fam_b"},14)
    for i=0,6 do local x=w[1]+58+i*104 if i~=3 then P.set("garages",x,-1685,0) P.set("garages",x,-1639,2) end end end
-- the short sides of the blocks, along STEINWAY STREET, JUNCTION AVENUE and UTOPIA PARKWAY: from one avenue to the next
local one,two={"fam_b"},{"fam_a","fam_c"}
for _,s in ipairs({{3,3360},{1,4300},{3,4300},{1,5240},{3,5240}}) do local w=s[2]==3360 or s[1]==1 and s[2]==4300
    if s[1]==1 or s[2]~=5240 then front(s[1],s[2],-246,-188,one) if w then front(s[1],s[2],-436,-314,{"terr_b"}) front(s[1],s[2],-626,-504,{"terr_a"}) else front(s[1],s[2],-626,-314,{"terr_a","fam_c","terr_b","fam_a"}) end front(s[1],s[2],-790,-694,two) end
    front(s[1],s[2],-1081,-1024,one) front(s[1],s[2],-1286,-1149,{"terr_a"}) front(s[1],s[2],-1491,-1354,{"terr_b"}) front(s[1],s[2],-1642,-1559,two) end
-- the yards: wherever two terraces stand back to back
do local T={} for _,h in ipairs(P.HOUSES) do if h.kind:sub(1,4)=="terr" and h.turn%2==0 then T[#T+1]=h end end for _,a in ipairs(T) do if a.turn==0 then for _,b in ipairs(T) do if b.turn==2 and abs(a.x-b.x)<4 and a.z-b.z>60 and a.z-b.z<96 then P.set("yards",(a.x+b.x)/2,(a.z+b.z)/2,0) end end end end end
P.ALLEY={{3386,4274},{4326,5214}} P.LANE=-1662
P.SAND={x=5000,z=-476} -- the sandlot in the park
-- the elevated line on the north side of the boulevard
P.EL={z=-922,y=26.3,from=3432,to=5178,stops={{3762,"STEINWAY ST"},{4891,"UTOPIA PKWY"}}}
do local spans={} for k=-13,13 do spans[#spans+1]=4297+66*k end for _,n in ipairs({"el_span","el_station"}) do Data[n]=Red[n] P.SIZE[n]=n=="el_span" and {66,30} or {132,56} end
    P.TRACK={} for _,x in ipairs(spans) do local free=true for _,s in ipairs(P.EL.stops) do if abs(x-s[1])<98 then free=false end end if free then P.TRACK[#P.TRACK+1]=x end end end
for _,h in ipairs(P.HOUSES) do h.cf=C(0,Y,0)*h.cf end
P.COURT={x=4770,z=-470} -- the park inside the eastern block
-- one train goes to and fro: x of its middle, whether it stands
P.RUN,P.STAND=34,14
function P.train(t) local a,b=P.EL.stops[1][1],P.EL.stops[2][1] local round=2*(P.RUN+P.STAND) local u=t%round local back=u>=P.RUN+P.STAND if back then u-=P.RUN+P.STAND end local k=min(1,u/P.RUN) k=k*k*(3-2*k) return back and b+(a-b)*k or a+(b-a)*k,u>P.RUN end
local boxes={} for _,h in ipairs(P.HOUSES) do local s=P.SIZE[h.kind] local a,b=s[1]/2+6,s[2]/2+7 if h.turn%2==1 then a,b=b,a end boxes[#boxes+1]={h.x-a,h.z-b,h.x+a,h.z+b} end
for _,q in ipairs(P.ALLEY) do boxes[#boxes+1]={q[1],P.LANE-15,q[2],P.LANE+15} end boxes[#boxes+1]={P.SAND.x-62,P.SAND.z-62,P.SAND.x+62,P.SAND.z+62} boxes[#boxes+1]={3400,-944,5210,-900} boxes[#boxes+1]={P.COURT.x-70,P.COURT.z-60,P.COURT.x+70,P.COURT.z+60} boxes[#boxes+1]={5268,-850,5872,-108} -- the line, the court, WILLETS POINT
function P.free(x,z) if x<P.LAND[1] or x>P.LAND[3] or z<P.LAND[2] or z>P.LAND[4] then return true end for _,b in ipairs(boxes) do if x>b[1] and x<b[3] and z>b[2] and z<b[4] then return false end end return (floor(x)*7+floor(z)*13)%7<2 end
-- kinds: Path, Court (flat), House, El (walls and decks)
function P.deck(emit)
    for _,p in ipairs(P.PATHS) do emit("Path",C(p[1],-1.12,p[2]),V(p[3],2,p[4])) end
    emit("Court",C(P.COURT.x,-1.13,P.COURT.z),V(118,2,96)) for _,q in ipairs(P.ALLEY) do emit("Alley",C((q[1]+q[2])/2,-1.115,P.LANE),V(q[2]-q[1],2,26)) end
    emit("Path",C(P.COURT.x,-1.12,-398),V(8,2,54)) emit("Path",C(P.COURT.x,-1.12,-545),V(8,2,54)) emit("Path",C(4556,-1.12,-470),V(306,2,8)) emit("Path",C(5050,-1.12,-398),V(560,2,6)) emit("Sand",C(P.SAND.x,-1.115,P.SAND.z)*A(0,pi/4,0),V(62,2,62)) emit("Lot",C(4522,-1.125,-430),V(120,2,88))
    Quarter.solids(P,emit)
    for _,x in ipairs(P.TRACK) do for _,s in ipairs(Red.el_span.solids) do emit("El",C(x,0,P.EL.z)*Quarter.frame(s),V(s.s[1],s.s[2],s.s[3])) end end
    for _,q in ipairs(P.EL.stops) do for _,s in ipairs(Red.el_station.solids) do emit("El",C(q[1],0,P.EL.z)*Quarter.frame(s),V(s.s[1],s.s[2],s.s[3])) end end
end
-- c: G,R,Park,Rooms,breathe()
function P.client(c)
    local M,N_=Enum.Material,Enum.NormalId local G,R=c.G,c.R local X=R.origin local O=C(X,0,0) local part,text=c.Park.part,c.Park.text
    local K=Quarter.client({G=G,R=R,Park=c.Park,Rooms=c.Rooms,breathe=c.breathe,P=P,name="NYDQueens",beat=5,look={Path={0x9A948A,M.Pavement},Court={0x4F6E62,M.Concrete},Alley={0x55575A,M.Asphalt},Sand={0xA98A62,M.Sand},Lot={0x6A6D70,M.Asphalt}}})
    -- the line: far bodies are plain boxes, the real spans of REDWATER near by
    local line={} for _,x in ipairs(P.TRACK) do line[#line+1]={kind="el_span",x=x,w=66} end for _,q in ipairs(P.EL.stops) do line[#line+1]={kind="el_station",x=q[1],w=132,name=q[2]} end
    for _,e in ipairs(line) do e.far=Instance.new("Folder") e.far.Name="Far" part(e.far,O*C(e.x,24.6,P.EL.z),V(e.w,2.6,27),0x2E4A40,M.Metal) for _,s in ipairs({-1,1}) do part(e.far,O*C(e.x-e.w/2+3,11.5,P.EL.z+s*14.8),V(1.8,23,1.8),0x2E4A40,M.Metal) end if e.name then part(e.far,O*C(e.x,39,P.EL.z),V(110,1.2,52),0x54605C,M.Metal) end e.far.Parent=K.base end
    local shelf local function rail(e) shelf=shelf or game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild(Red[e.kind].model) if not src then return end e.busy=true local m=Instance.new("Model") m.Name="El" if c.Rooms.dress(m,src,O*C(e.x,0,P.EL.z),function() c.breathe() end)==0 then m:Destroy() e.busy=nil return end
        if e.name then for _,s in ipairs({-1,1}) do local b=part(m,O*C(e.x,34.4,P.EL.z+s*25.6),V(24,2.6,.4),0x16181A) text(b,s==1 and N_.Back or N_.Front,e.name,0xF4F6F8,Enum.Font.GothamBold) end end m.Parent=K.top e.m=m e.far.Parent=nil e.busy=nil end
    -- the ball court and the benches round it
    local q=O*C(P.COURT.x,-.08,P.COURT.z) local W=0xE9ECE4 local function stripe(x,z,w,d) part(K.base,q*C(x,.0,z),V(w,.06,d),W) end
    for _,s in ipairs({-1,1}) do stripe(0,s*24,92,.5) stripe(s*46,0,.5,48.5) stripe(s*36.5,-8,19,.4) stripe(s*36.5,8,19,.4) stripe(s*27,0,.4,16.4) part(K.base,q*C(s*48,6,0),V(.7,12,.7),0x5A6268,M.Metal) part(K.base,q*C(s*45.6,11,0),V(.3,4,6.4),0xF1F3F0) part(K.base,q*C(s*46.6,11.8,0),V(2.6,.4,.4),0x5A6268,M.Metal) part(K.base,q*C(s*44.2,9.6,0),V(2.2,.16,2.2),0xE8662F,M.Metal) end stripe(0,0,.5,48)
    for _,s in ipairs({-1,1}) do for x=-40,40,20 do local f=q*C(x,.1,s*37) part(K.base,f*C(0,1.7,0),V(9,.35,2.2),0x7A5A3C,M.WoodPlanks) for _,k in ipairs({-1,1}) do part(K.base,f*C(k*3.6,.8,0),V(.4,1.7,2),0x3A4046,M.Metal) end end end
    -- the train
    local clock=c.now or function() return workspace:GetServerTimeNow() end local cars={}
    local function carriages() if #cars>0 then return true end shelf=shelf or game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild(Red.el_car.model) if not src then return false end
        for i=1,2 do local m=Instance.new("Model") m.Name="LineCar" if c.Rooms.dress(m,src,C())==0 then m:Destroy() cars={} return false end for _,p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then p.CanCollide=false p.CanQuery=false p.CastShadow=false end end m.WorldPivot=C() cars[i]={m=m} end return true end
    function K.train(at) local x=P.train(clock()) local near=(X+x-at.X)^2+(P.EL.z-at.Z)^2<1200^2 and carriages() for i,e in ipairs(cars) do if near then e.m:PivotTo(O*C(x+(i-1.5)*57,P.EL.y+1.1,P.EL.z)) end if (e.m.Parent~=nil)~=(near==true) then e.m.Parent=near and K.top or nil end end K.trainX=x end
    local base=K.tick local frame=0
    function K.tick(at) local slow=base(at) if K.close then K.train(at) end frame+=1
        if slow and K.close then local r=({260,360,520,700})[G.quality or 2] local best,bd for _,e in ipairs(line) do local d=max(0,abs(at.X-X-e.x)-e.w/2)+abs(at.Z-P.EL.z) if e.m then local on=d<r+60 if (e.m.Parent~=nil)~=on then e.m.Parent=on and K.top or nil e.far.Parent=not on and K.base or nil end elseif d<r and not e.busy and (not bd or d<bd) then best,bd=e,d end end if best and not K.raising then K.raising=true task.spawn(function() local ok,err=pcall(rail,best) K.raising=nil if not ok then K.errors+=1 K.last=err end end) end end end
    K.line=line return K
end
return P
