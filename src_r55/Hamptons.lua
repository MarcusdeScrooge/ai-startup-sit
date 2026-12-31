-- R165. THE HAMPTONS: where the rich of New York have their summer. DUNE ROAD (module Land) runs along the ocean in the north-east: shingle houses behind hedges
-- with their backs to the dunes, a house of glass, MONTAUK LIGHT on its headland, the old village with a windmill on the way back to the city.
-- What one does here: BEACH FINDS lends metal detectors. It beeps the faster the nearer something lies under the sand; ten digs a time, small money,
-- now and then a watch or a smuggler's box, and eight old things that make a collection (pr.life.dug). Houses: tools/rooms/hamptons.py, module Quarter.
local Quarter=require(script.Parent:WaitForChild("Quarter")) local Land=require(script.Parent:WaitForChild("Land"))
local P=Quarter.plan({DATA=require(script.Parent:WaitForChild("HamptonsData"))})
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,abs,min,max,floor,sin,cos,sqrt,clamp=math.pi,math.abs,math.min,math.max,math.floor,math.sin,math.cos,math.sqrt,math.clamp
P.SIZE={shingle_a={126,60},shingle_b={126,60},shingle_c={126,60},dune={84,80},cot_a={36,40},cot_b={36,40},windmill={50,50},light={90,60},shack={40,30}}
P.LAND={2150,-4300,5750,-1815}
local WAY for _,w in ipairs(Land.PATHS) do if w.name=="DUNE ROAD" then WAY=w end end P.WAY=WAY local HALF,Y=WAY.half,-.24
-- a point of the road: s studs from its beginning; nx,nz: away from the island (side 1) or into it (-1)
function P.at(s) local K=WAY.path local q=K[clamp(floor(s/WAY.len*(#K-1)+1.5),1,#K)] return q end
function P.spot(s,side,d) local q=P.at(s) return q.x-q.fz*side*d,q.z+q.fx*side*d,q end
P.DRIVES,P.WALKS,P.HEDGES,P.DECKS={},{},{},{} -- frames with sizes: {cf,w,d}
-- R166: two homes for sale stand on this road (Land.HOMES, module Region, tools/rooms/dunehouse.py, montauk.py)
P.HOMES=Land.HOMES P.LIGHT,P.DUNE=Land.HOMES.montauk,Land.HOMES.dunehouse
local GAR={shingle_a={-48,14,30},shingle_b={48,14,30},shingle_c={-48,14,30},dune={32,15,16}} local DOOR={shingle_a={-1,27},shingle_b={1,27},shingle_c={-1,27},dune={4,16},cot_a={0,21},cot_b={0,21}}
local function lot(s,side,kind,set) -- the front looks at the road
    local x,z,q=P.spot(s,side,set) local h=P.set(kind,x,z,0) h.cf=CFrame.lookAt(V(x,Y,z),V(x+(x-q.x),Y,z+(z-q.z))) h.s,h.side,h.set=s,side,set
    local edge=set-HALF local g,d=GAR[kind],DOOR[kind] if g then P.DRIVES[#P.DRIVES+1]={h.cf*C(g[1],0,(g[2]+16+edge)/2),13,edge-g[2]-15} P.DRIVES[#P.DRIVES+1]={h.cf*C(g[1],0,g[2]+8),g[3],16} end
    if d then P.WALKS[#P.WALKS+1]={h.cf*C(d[1],0,(d[2]+edge)/2),5,edge-d[2]} end
    if g then local e,w=edge-7,88 local cuts={{g[1]-9,g[1]+9},{d[1]-4,d[1]+4}} table.sort(cuts,function(a,b) return a[1]<b[1] end) local at=-w for _,c in ipairs(cuts) do if c[1]-at>4 then P.HEDGES[#P.HEDGES+1]={h.cf*C((at+c[1])/2,0,e),c[1]-at} end at=c[2] end P.HEDGES[#P.HEDGES+1]={h.cf*C((at+w)/2,0,e),w-at} end return h
end
for _,q in ipairs({{500,"shingle_a"},{720,"shingle_c"},{1160,"shingle_b"},{1380,"shingle_a"},{1600,"shingle_c"},{2080,"shingle_b"},{2300,"dune"},{2520,"shingle_a"},{2740,"shingle_c"}}) do lot(q[1],1,q[2],q[2]=="dune" and 104 or 112) end
for _,q in ipairs({{830,"shingle_b"},{1270,"shingle_c"},{1500,"shingle_a"},{1960,"shingle_b"},{2410,"shingle_c"}}) do lot(q[1],-1,q[2],108) end
for i,s in ipairs({3560,3640,3720,3800,3960,4040,4120,4300,4380,4460,4640,4720,4800}) do lot(s,1,i%2==1 and "cot_a" or "cot_b",58) end for i,s in ipairs({3600,3680,3980,4060,4340,4420,4680,4760}) do lot(s,-1,i%2==0 and "cot_a" or "cot_b",58) end
P.MILL=lot(4200,-1,"windmill",92) P.WALKS[#P.WALKS+1]={P.MILL.cf*C(0,0,45),6,60}
P.DRIVES[#P.DRIVES+1]={P.LIGHT.cf*C(0,.02,(P.LIGHT.set-HALF+36)/2),14,P.LIGHT.set-HALF-36} P.DRIVES[#P.DRIVES+1]={P.LIGHT.cf*C(-33,.02,46),90,20} -- the way to the lighthouse and its forecourt
P.DRIVES[#P.DRIVES+1]={P.DUNE.cf*C(-23.75,.02,(P.DUNE.set-HALF+34)/2),17,P.DUNE.set-HALF-34} P.WALKS[#P.WALKS+1]={P.DUNE.cf*C(9.6,.02,(P.DUNE.set-HALF+34)/2),6,P.DUNE.set-HALF-34} do local e=P.DUNE.set-HALF-7 for _,q in ipairs({{-50,-33.4},{-14.6,5.6},{13.6,50}}) do P.HEDGES[#P.HEDGES+1]={P.DUNE.cf*C((q[1]+q[2])/2,.02,e),q[2]-q[1]} end end
do local s=1840 P.SHACK=lot(s,1,"shack",236) local f=P.SHACK.cf P.PARK={cf=f*C(0,0,174),w=92,d=56} P.DRIVES[#P.DRIVES+1]={f*C(0,0,212),16,24} P.DECKS[#P.DECKS+1]={f*C(0,0,82),9,130} end
-- does something of ours stand there (for whoever plants trees)
local boxes={} local function keep(cf,w,d) boxes[#boxes+1]={cf:Inverse(),w/2,d/2,cf.Position.X,cf.Position.Z,(w*w+d*d)/4+80} end
for _,h in pairs(P.HOMES) do local b=h.box keep(h.cf*C((b[1]+b[3])/2,0,(b[2]+b[4])/2),b[3]-b[1]+16,b[4]-b[2]+16) end for _,h in ipairs(P.HOUSES) do local s=P.SIZE[h.kind] keep(h.cf*C(0,0,4),s[1]+26,s[2]+38) end for _,L in ipairs({P.DRIVES,P.WALKS,P.DECKS}) do for _,q in ipairs(L) do keep(q[1],q[2]+10,q[3]+6) end end for _,q in ipairs(P.HEDGES) do keep(q[1],q[2]+4,9) end keep(P.PARK.cf,P.PARK.w+10,P.PARK.d+10)
function P.free(x,z)
    if x<P.LAND[1] or x>P.LAND[3] or z<P.LAND[2] or z>P.LAND[4] then return true end
    for _,b in ipairs(boxes) do local dx,dz=x-b[4],z-b[5] if dx*dx+dz*dz<b[6]+b[2]*b[3] then local l=b[1]*V(x,0,z) if abs(l.X)<b[2] and abs(l.Z)<b[3] then return false end end end
    local d=Land.road(x,z) if d and d<10 then return false end return Land.depth(x,z)>92 -- the dunes stay bare
end
-- kinds: Drive, Path, Deck, Lot (flat), Hedge, House (walls)
function P.deck(emit)
    for _,q in ipairs(P.DRIVES) do emit("Drive",q[1]*C(0,-.95,0),V(q[2],2,q[3])) end for _,q in ipairs(P.WALKS) do emit("Path",q[1]*C(0,-.93,0),V(q[2],2,q[3])) end for _,q in ipairs(P.DECKS) do emit("Deck",q[1]*C(0,-.6,0),V(q[2],2,q[3])) end
    emit("Lot",P.PARK.cf*C(0,-.96,0),V(P.PARK.w,2,P.PARK.d)) for _,q in ipairs(P.HEDGES) do emit("Hedge",q[1]*C(0,1.7,0),V(q[2],4.2,3)) end Quarter.solids(P,emit)
end
-- ================================================================================================ the metal detector
P.FROM,P.TO=620,2840 -- along the road: the piece of beach on which something lies
P.DIGS,P.NEAR,P.RARE=10,7.5,150000
P.FINDS={{"КРЫШКА ОТ ЛИМОНАДА",40,16},{"ГОРСТЬ МЕЛОЧИ",220,18},{"СВЯЗКА КЛЮЧЕЙ",350,12},{"СЕРЕБРЯНАЯ ЦЕПОЧКА",900,14},{"ТЕЛЕФОН В ЧЕХЛЕ",1300,11},{"ЗОЛОТОЕ КОЛЬЦО",2600,8},{"ЧАСЫ",4800,5},{"КОРОБКА КОНТРАБАНДИСТОВ",9000,4,true}} -- name, money, weight, the police has heard of it
P.OLD={"СЕРЕБРЯНЫЙ ДОЛЛАР 1889","ПУГОВИЦА КАПИТАНА","КОМПАС","ПОДКОВА СО СКАЧЕК","ЖЕТОН ТАКСИ №1","БРОНЗОВЫЙ КИТ","КЛЮЧ ОТ МАЯКА","ДОБЛОН"}
P.CHANCE,P.OLDPAY=.14,3500
function P.draw(r) local all=0 for _,q in ipairs(P.FINDS) do all+=q[3] end local x=r*all for i,q in ipairs(P.FINDS) do x-=q[3] if x<0 then return i end end return 1 end
function P.beach(s) -- where the sand is, s studs along the road
    local q=P.at(s) for d=120,520,8 do local x,z=q.x-q.fz*d,q.z+q.fx*d if Land.depth(x,z)<40 then local h=Land.soil(x,z) return V(x,h,z) end end return V(q.x-q.fz*300,-1,q.z+q.fx*300)
end
function P.beep(d) return d>150 and 1.6 or max(.09,.09+d*.0085) end -- seconds between two beeps
-- c: R,store,rootOf(p),life(p),touch(p),earn(p,sum,why),star(p),officer(p),event(p,kind),note(p,text),rnd()
function P.server(c)
    local X=c.R.origin local S={on=setmetatable({},{__mode="k"}),errors=0} local rnd=c.rnd or math.random local clock=c.now or os.clock local net=Instance.new("RemoteEvent") net.Name="FindsNet" net.Parent=c.store S.net=net local function tell(p,...) if c.tell then c.tell(p,...) else net:FireClient(p,...) end end
    local function book(p) local l=c.life(p) if not l then return end l.dug=type(l.dug)=="table" and l.dug or {} return l.dug end S.book=book local function count(b) local n=0 for i in ipairs(P.OLD) do if b["o"..i] then n+=1 end end return n end
    local function nextSpot(p) local q=S.on[p] local s for _=1,20 do s=P.FROM+rnd()*(P.TO-P.FROM) if not q.s or abs(s-q.s)>90 and abs(s-q.s)<620 then break end end q.s=s local b=P.beach(s) q.at=V(X+b.X+(rnd()-.5)*16,b.Y,b.Z+(rnd()-.5)*16) tell(p,"spot",q.at,q.left) end
    function S.start(p) local r=c.rootOf(p) local at=P.SHACK.cf if not r or p:GetAttribute("OnFoot")~=true or (r.Position-V(X+at.X,3,at.Z)).Magnitude>34 then return false end if S.on[p] then S.on[p]=nil tell(p,"stop") return true end S.on[p]={left=P.DIGS,t=clock(),sum=0} local b=book(p) tell(p,"go",b and count(b) or 0) nextSpot(p) if c.event then c.event(p,"finds") end return true end
    function S.dig(p)
        local q=S.on[p] local r,h=c.rootOf(p) if not q or not r or not h or h.Health<=0 or p:GetAttribute("OnFoot")~=true or clock()-q.t<4 or (V(r.Position.X-q.at.X,0,r.Position.Z-q.at.Z)).Magnitude>P.NEAR+5 then return false end q.t=clock() q.left-=1 local b=book(p) local name,pay,old
        if b and rnd()<P.CHANCE then local miss={} for i in ipairs(P.OLD) do if not b["o"..i] then miss[#miss+1]=i end end if #miss>0 then local i=miss[floor(rnd()*#miss*.9999)+1] b["o"..i]=1 c.touch(p) name,pay,old=P.OLD[i],P.OLDPAY,count(b) end end
        if not name then local f=P.FINDS[P.draw(rnd())] name,pay=f[1],f[2] if f[4] and not (c.officer and c.officer(p)) then c.star(p) end end c.earn(p,pay,"finds") q.sum+=pay tell(p,"found",name,pay,old,q.left)
        if old==#P.OLD and b and not b.all then b.all=1 c.touch(p) c.earn(p,P.RARE,"finds_all") tell(p,"whole",P.RARE) end if q.left<=0 then S.on[p]=nil tell(p,"over",q.sum) else nextSpot(p) end return true
    end
    net.OnServerEvent:Connect(function(p,op) if op=="start" then S.start(p) elseif op=="dig" then S.dig(p) elseif op=="stop" and S.on[p] then S.on[p]=nil tell(p,"stop") end end) return S
end
-- ================================================================================================ the device
-- R166: the owner of MONTAUK LIGHT chooses the colour of its beam for everybody: workspace.NYDLight
P.GLOW={0xFFF0C4,0xFF5A4A,0x4AE08A,0x5AA8FF,0xC07AFF,0xFFB03A,0xFF7AC8}
-- c: G,R,Park,Rooms,breathe(),player,store,say(a,b,sec,color),chime(),go(q)
function P.client(c)
    local M=Enum.Material local G=c.G local X=c.R.origin local O=C(X,0,0) local part=c.Park.part local snow=G.winter
    local K=Quarter.client({G=G,R=c.R,Park=c.Park,Rooms=c.Rooms,breathe=c.breathe,P=P,name="NYDHamptons",beat=5,reach=1.25,look={Drive={0xB3A58C,M.Pebble},Path={0xB9AE98,M.Limestone},Deck={0xA88E68,M.WoodPlanks},Lot={0x55585C,M.Asphalt},Hedge={0x3B5A33,M.Grass,wall=true}}})
    for i=-4,4 do part(K.base,O*P.PARK.cf*C(i*10,.06,14),V(.5,.05,20),0xE8E6DE,M.SmoothPlastic) end for _,s in ipairs({-1,1}) do for k=0,8 do part(K.base,O*P.DECKS[1][1]*C(s*4.3,1.6,-62+k*15.5),V(.4,3.4,.4),0x8C734F,M.Wood) end part(K.base,O*P.DECKS[1][1]*C(s*4.3,3.1,0),V(.3,.3,124),0x8C734F,M.Wood) end
    -- MONTAUK LIGHT at night: two arms of light go round over the sea
    local L=O*P.LIGHT.cf*C(40,77.4,-9) local arms={} for i=1,2 do local p=part(K.top,C(0,-900,0),V(4,4,420),0xFFF0C4,M.Neon) p.Transparency=.93 p.CanCollide=false p.CastShadow=false p.Name="Beam" arms[i]=p end local lamp=part(K.top,L,V(2.6,4,2.6),0xFFF3CF,M.Neon) lamp.CanCollide=false local glow=Instance.new("PointLight") glow.Range=60 glow.Brightness=2.4 glow.Color=Color3.fromRGB(255,226,160) glow.Parent=lamp
    -- the detector
    local me=c.player local on={} K.on=on local F={} K.finds=F local net local ring,prompt local function hue() local h=P.GLOW[(tonumber(workspace:GetAttribute("NYDLight")) or 1)] or P.GLOW[1] local k=Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) glow.Color=k lamp.Color=k for _,p in ipairs(arms) do p.Color=k end end K.hue=hue workspace:GetAttributeChangedSignal("NYDLight"):Connect(hue) hue() local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    local desk=part(K.top,O*P.SHACK.cf*C(-3,3.6,9.4),V(1,1,1),0,nil,{alpha=1}) desk.CanCollide=false desk.Transparency=1 local ask=Instance.new("ProximityPrompt") ask.Name="Finds" ask.ActionText="МЕТАЛЛОИСКАТЕЛЬ" ask.ObjectText="BEACH FINDS  •  бесплатно, "..P.DIGS.." раскопок" ask.HoldDuration=.3 ask.MaxActivationDistance=11 ask.RequiresLineOfSight=false ask.Style=Enum.ProximityPromptStyle.Custom ask.Parent=desk ask.Triggered:Connect(function() if net then net:FireServer("start") end end)
    local function drop() if ring then ring:Destroy() ring=nil prompt=nil end end
    local function hand() -- the detector in his hand, seen by himself
        local ch=me.Character local h=ch and (ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")) if not h then return end if F.tool and F.tool.Parent and F.of==h then return end if F.tool then F.tool:Destroy() end local m=Instance.new("Model") m.Name="Detector" F.tool,F.of=m,h
        for _,q in ipairs({{V(.16,.16,4.4),C(0,0,-1.6),0x2A2D31},{V(.3,.5,.5),C(0,.2,.3),0x17191C},{V(1.7,.14,1.7),C(0,-.3,-4.2)*A(.75,0,0),0xE2562C}}) do local p=Instance.new("Part") p.Size=q[1] p.Color=Color3.fromRGB(floor(q[3]/65536)%256,floor(q[3]/256)%256,q[3]%256) p.Material=M.SmoothPlastic p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Massless=true p.CFrame=h.CFrame*A(-pi/2,0,0)*A(-.75,0,0)*q[2] p.Parent=m local w=Instance.new("WeldConstraint") w.Part0=h w.Part1=p w.Parent=p end m.Parent=ch
    end
    local function off() F.on=nil F.at=nil drop() if F.tool then F.tool:Destroy() F.tool=nil end end
    function on.go(old) F.on=true F.next=0 c.say("МЕТАЛЛОИСКАТЕЛЬ","ИДИТЕ ПО ПЕСКУ. ЧЕМ ЧАЩЕ СИГНАЛ, ТЕМ БЛИЖЕ  •  РЕДКИХ НАХОДОК "..old.." ИЗ "..#P.OLD,7,0xFFC24A) end
    function on.spot(at,left) drop() F.at,F.left=at,left end
    function on.found(name,pay,old,left) drop() F.last=os.clock() c.say(name,(old and "РЕДКАЯ НАХОДКА "..old.." ИЗ "..#P.OLD.."  •  " or "").."+"..cash(pay).."  •  ОСТАЛОСЬ "..left,3.6,old and 0xFFC24A or 0x9BE36C) c.chime() end
    function on.whole(pay) task.delay(3.4,function() c.say("КОЛЛЕКЦИЯ СОБРАНА","ВОСЕМЬ РЕДКИХ НАХОДОК  •  +"..cash(pay),8,0xFFC24A) c.chime() end) end
    function on.over(sum) off() task.delay(3.2,function() c.say("БАТАРЕЯ СЕЛА","ЗА ПРОГУЛКУ НАЙДЕНО НА "..cash(sum),5,0x9BE36C) end) end
    function on.stop() off() c.say("МЕТАЛЛОИСКАТЕЛЬ СДАН",nil,3,0xF4ECD8) end
    task.spawn(function() net=c.store:WaitForChild("FindsNet",60) K.net=net if net then net.OnClientEvent:Connect(function(what,...) local f=on[what] if f then local ok,err=pcall(f,...) if not ok then warn("[NYD] finds: "..tostring(err)) end end end) end end)
    function K.pins(out) local a=P.SHACK.cf out[#out+1]={key="finds",icon="cash",color=0xFFC24A,name="BEACH FINDS: металлоискатель",x=X+a.X,z=a.Z} end
    function K.goal(pos) if not F.on or not F.at then return end local d=(V(pos.X-F.at.X,0,pos.Z-F.at.Z)).Magnitude return "ИЩИТЕ ПОД ПЕСКОМ",d<P.NEAR and "КОПАЙТЕ" or d<40 and "СОВСЕМ РЯДОМ" or d<110 and "ГОРЯЧО" or d<260 and "ТЕПЛО" or "ХОЛОДНО",(F.left or 0).." РАСК.",nil,clamp(1-d/260,0,1),d<40 and 0x9BE36C or 0xFFC24A end
    function F.beat(t,pos)
        local d=(V(pos.X-F.at.X,0,pos.Z-F.at.Z)).Magnitude if t>=(F.next or 0) then F.next=t+P.beep(d) if d<=150 and G.voice and G.voice.hit then G.voice.hit("tick",.9,1.5-min(1,d/150)*.7) end end
        if d<P.NEAR and not ring then local g=workspace:Raycast(F.at+V(0,12,0),V(0,-30,0)) local y=g and g.Position or F.at ring=part(K.top,C(y+V(0,.12,0))*A(0,0,pi/2),V(.14,5,5),0xFFC24A,M.Neon) ring.Shape=Enum.PartType.Cylinder ring.Transparency=.45 ring.CanCollide=false prompt=Instance.new("ProximityPrompt") prompt.Name="Dig" prompt.ActionText="КОПАТЬ" prompt.ObjectText="Что-то лежит под песком" prompt.HoldDuration=1.4 prompt.MaxActivationDistance=11 prompt.RequiresLineOfSight=false prompt.Style=Enum.ProximityPromptStyle.Custom prompt.Parent=ring prompt.Triggered:Connect(function() if net then net:FireServer("dig") end end)
        elseif d>P.NEAR+6 and ring then drop() end return d
    end
    local base=K.tick local frame=0
    function K.step(eye)
        base(eye) frame+=1 local t=os.clock() local x,z=eye.X-L.X,eye.Z-L.Z local near=x*x+z*z<3600^2 local hh=G.light and G.light.hour and G.light.hour() or 12 local dark=near and (hh>=18.6 or hh<5.8) if dark~=F.dark then F.dark=dark glow.Enabled=dark==true lamp.Transparency=dark and 0 or .5 if not dark then for _,p in ipairs(arms) do p.CFrame=C(0,-900,0) end end end
        if dark then for i,p in ipairs(arms) do p.CFrame=C(L.Position)*A(0,t*.5+i*pi,0)*C(0,0,-218) end end
        if F.on and F.at then local ch=me.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") if r and me:GetAttribute("OnFoot")==true then hand() F.beat(t,r.Position) end end
    end
    return K
end
return P
