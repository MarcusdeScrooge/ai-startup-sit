-- R156. WILLETS POINT: tyre shops round a scrapyard. Who comes with a stolen car can drive it on to the plate under the crane: the magnet
-- takes it, the press makes a cube of it. No car, no proof: two stars are gone at once, there is some money for the metal, and a few good
-- parts. With parts one of the old cars under the roof is rebuilt step by step, rust, primer, paint, and at the end it is one's own.
-- The server decides about the car, the stars, the money and the parts; the devices draw. Kept in pr.life.scrap={p=parts,b={[id]=built in}}.
local Quarter=require(script.Parent:WaitForChild("Quarter"))
local P=Quarter.plan({DATA=require(script.Parent:WaitForChild("BoroughData"))})
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,abs,min,max,floor,clamp=math.pi,math.abs,math.min,math.max,math.floor,math.clamp
P.SIZE={auto={80,46},pile_a={52,16},pile_b={34,16},cubes={30,18},press={48,20},mag={104,26}}
P.LAND={5262,-850,5872,-100}
P.AT=V(5590,0,-520) -- the middle of the crane
P.PLATE=V(5562,0,-520) P.BOX=V(5612,0,-520)
P.row(0,-114,5284,5530,{"auto","auto","auto"}) P.row(0,-114,5592,5858,{"auto","auto","auto"}) P.row(3,5276,-812,-556,{"auto","auto","auto"}) P.row(3,5276,-484,-190,{"auto","auto","auto"})
P.set("mag",P.AT.X,P.AT.Z,0) P.set("press",P.BOX.X,P.BOX.Z,0)
do local n=0 for _,z in ipairs({-812,-764,-690,-642}) do for x=5372,5836,66 do n+=1 if (n*7)%11~=3 then P.set(n%3==0 and "pile_b" or "pile_a",x,z,n%2==0 and 0 or 2) end end end
    for z=-566,-216,64 do n+=1 P.set(n%4==0 and "pile_b" or "pile_a",5834,z,n%2==0 and 1 or 3) if z>-480 then P.set(n%3==1 and "pile_b" or "pile_a",5768,z,n%2==0 and 3 or 1) end end P.set("cubes",5606,-474,0) P.set("cubes",5690,-470,2) P.set("cubes",5700,-574,0) end
for _,h in ipairs(P.HOUSES) do h.cf=C(0,h.kind=="auto" and -.24 or -.05,0)*h.cf end
P.STANDS={} P.SHED=C(5436,0,-330) -- five old cars under one roof, their noses to the south
P.BUILD={{"pico",6},{"wagon71",9},{"haul85",12},{"ironvale",18},{"impera",36}}
for i,b in ipairs(P.BUILD) do P.STANDS[i]={id=b[1],need=b[2],cf=P.SHED*C((i-3)*27,1.1,0)*A(0,pi,0)} end
P.FENCE={{5330,-842,5862,-842},{5862,-842,5862,-168},{5330,-168,5538,-168},{5582,-168,5862,-168},{5330,-842,5330,-540},{5330,-500,5330,-168}}
P.CYCLE=17
-- what a car is worth here: money by its price at the fence, parts by the car
function P.parts(value) return value>=9000 and 3 or value>=3500 and 2 or 1 end
function P.metal(price) return max(150,floor(price*.35/50)*50) end
function P.clean(t) t=type(t)=="table" and t or {} local b={} if type(t.b)=="table" then for _,q in ipairs(P.BUILD) do local n=tonumber(t.b[q[1]]) if n and n>0 then b[q[1]]=min(q[2],floor(n)) end end end return {p=clamp(floor(tonumber(t.p) or 0),0,999),b=b} end
-- the machine t seconds after the car was given: hook height, trolley x, where the car hangs (nil: in the box), how far the plate has come (0..1), the cube
function P.play(t)
    local function s(a,b) local k=clamp((t-a)/(b-a),0,1) return k*k*(3-2*k) end local low,high=5.6,27
    local y=high+(low-high)*s(.6,2.4) y=y+(high-y)*s(3,5) y=y+(9.5-y)*s(7.4,8.8) y=y+(high-y)*s(9.4,10.8) local x=P.PLATE.X+(P.BOX.X-P.PLATE.X)*s(4.8,7.6)-(P.BOX.X-P.PLATE.X)*s(12,15)
    local car if t<2.6 then car=V(P.PLATE.X,.1,P.PLATE.Z) elseif t<10.9 then car=V(t<9 and x or P.BOX.X,(t<9 and y or 9.5)-5.4,P.PLATE.Z) end local k=s(10.6,12.6)*(1-s(13,14)) local cube=t>12.4 and V(P.BOX.X-6-14*s(13.4,15.4),3.1,P.BOX.Z) or nil return y,x,car,k,cube
end
function P.deck(emit) -- kinds: Dirt, Plate, Pad (flat), Fence, House
    emit("Dirt",C(5596,-1.08,-505),V(532,2,674)) emit("Dirt",C(5293.6,-1.03,-520),V(73,2,34)) emit("Dirt",C(5560,-1.02,-133),V(36,2,72)) emit("Plate",C(P.PLATE.X,-.93,P.PLATE.Z),V(20,2,10.5)) emit("Pad",P.SHED*C(0,-.95,0),V(146,2,34))
    for _,x in ipairs({5407,5725}) do emit("Pad",C(x,-1.05,-100.5),V(248,2,24)) end for _,z in ipairs({-684,-337}) do emit("Pad",C(5262.5,-1.05,z),V(24,2,z==-684 and 256 or 296)) end
    for _,f in ipairs(P.FENCE) do emit("Fence",C((f[1]+f[3])/2,4,(f[2]+f[4])/2),V(max(.7,abs(f[3]-f[1])),8.6,max(.7,abs(f[4]-f[2])))) end
    for i=0,3 do for _,s in ipairs({-1,1}) do emit("Post",P.SHED*C((i-1.5)*46,8,s*15),V(1.2,16,1.2)) end end
    Quarter.solids(P,emit)
end
-- ================================================================================================ the server
-- c: R,store,rootOf(p),life(p),touch(p),earn(p,sum,why),stars(p),setStars(p,n),carAt,hustle() -> hot(p),scrap(p) (sum,index), leave(p,cf),owns(p,id),own(p,id),event(p,kind),note(p,text),value(i)
function P.server(c)
    local X=c.R.origin local S={still={},told={},busy=0} local clock=c.now or function() return workspace:GetServerTimeNow() end
    local net=Instance.new("RemoteEvent") net.Name="ScrapNet" net.Parent=c.store S.net=net local function tell(p,...) if c.tell then c.tell(p,...) else net:FireClient(p,...) end end
    local group=Instance.new("Folder") group.Name="NYDScrapSpots" group.Parent=workspace
    local function state(p) local l=c.life(p) if not l then return end l.scrap=P.clean(l.scrap) return l.scrap end S.state=state
    local function send(p) local t=state(p) if not t then return end local mine={} for _,q in ipairs(P.BUILD) do mine[q[1]]=c.owns(p,q[1]) or nil end tell(p,"state",t.p,t.b,mine) end S.send=send
    function S.crush(p) -- the car stands on the plate
        local h=c.hustle() if not h or not h.isHot(p) then return false end if clock()<S.busy then return false,"busy" end local w=c.stars(p) if w>3 then return false,"hot" end
        local id=h.model(p) local sum,i=h.scrap(p) if not sum then return false end S.busy=clock()+P.CYCLE c.leave(p,C(X+P.PLATE.X-13,3.4,P.PLATE.Z+15)*A(0,-pi*.72,0)) local t=state(p) local n=P.parts(c.value(i)) t.p+=n c.touch(p)
        if w>0 then c.setStars(p,max(0,w-2)) end local pay=P.metal(sum) c.earn(p,pay,"scrap") if c.event then c.event(p,"scrap") end workspace:SetAttribute("NYDCrush",string.format("%.3f;%d;%d",clock(),i,(p.UserId or 1)%7)) tell(p,"crushed",pay,n,w>0) send(p) return true,id
    end
    function S.fit(p,i) -- all parts one has go into that car
        local q=P.BUILD[i] local t=state(p) if not q or not t then return false end local id,need=q[1],q[2] if c.owns(p,id) then c.note(p,"ЭТА МАШИНА У ВАС УЖЕ ЕСТЬ") return false end
        if t.p<=0 then c.note(p,"НЕТ ДЕТАЛЕЙ: СДАЙТЕ УГНАННУЮ МАШИНУ ПОД ПРЕСС") return false end local had=t.b[id] or 0 local n=min(t.p,need-had) t.p-=n t.b[id]=had+n c.touch(p)
        if t.b[id]>=need then t.b[id]=nil c.own(p,id) if c.event then c.event(p,"rebuilt") end tell(p,"built",i) else tell(p,"fitted",i,n,t.b[id],need) end send(p) return true
    end
    function S.tick(players)
        for _,p in ipairs(players) do local at=c.carAt[p] if at and not p:GetAttribute("OnFoot") and not p:GetAttribute("NoCar") then local dx,dz=at.X-X-P.PLATE.X,at.Z-P.PLATE.Z
            if abs(dx)<6.5 and abs(dz)<4.2 then S.still[p]=(S.still[p] or 0)+.5 if S.still[p]>=1 then S.still[p]=0 local ok,why=S.crush(p) if not ok and clock()-(S.told[p] or -99)>7 then S.told[p]=clock() c.note(p,why=="busy" and "ПРЕСС ЗАНЯТ, ПОДОЖДИТЕ" or why=="hot" and "СЛИШКОМ МНОГО ПОЛИЦИИ: НУЖНО НЕ БОЛЬШЕ ТРЁХ ЗВЁЗД" or "ПОД ПРЕСС ИДУТ ТОЛЬКО УГНАННЫЕ МАШИНЫ") end end else S.still[p]=nil end
        else S.still[p]=nil end end
    end
    function S.gone(p) S.still[p]=nil S.told[p]=nil end
    for i,s in ipairs(P.STANDS) do local part=Instance.new("Part") part.Name="ScrapFit" part.Size=V(1,1,1) part.CFrame=C(X,0,0)*s.cf*C(0,2.4,-9.4) part.Transparency=1 part.Anchored=true part.CanCollide=false part.CanTouch=false part.CanQuery=false part.Parent=group
        local q=Instance.new("ProximityPrompt") q.Name="ScrapFit" q.ActionText="ПОСТАВИТЬ ДЕТАЛИ" q.ObjectText="ПРОЕКТ" q.MaxActivationDistance=10 q.HoldDuration=.5 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=part q.Triggered:Connect(function(p) S.fit(p,i) end) end
    net.OnServerEvent:Connect(function(p,what) if what=="hello" then send(p) end end)
    if not c.still then task.spawn(function() while true do task.wait(.5) local ok,err=pcall(S.tick,c.players()) if not ok then warn("[NYD] scrapyard: "..tostring(err)) task.wait(2) end end end) end
    return S
end
-- ================================================================================================ the device
-- c: G,R,Park,Rooms,breathe(),player,store,Motors,palette,say(a,b,sec,color),chime(),oneShot(id,at,volume)
function P.client(c)
    local M,N=Enum.Material,Enum.NormalId local G,R=c.G,c.R local X=R.origin local O=C(X,0,0) local part,text=c.Park.part,c.Park.text
    local K=Quarter.client({G=G,R=R,Park=c.Park,Rooms=c.Rooms,breathe=c.breathe,P=P,name="NYDScrap",beat=1,look={Dirt={0x5E5243,M.Ground},Plate={0x55595C,M.DiamondPlate},Pad={0x77767A,M.Concrete},Fence={0x5C6B70,M.CorrodedMetal,wall=true},Post={0x7F3A2A,M.Metal,wall=true}}})
    local base,top=K.base,K.top local clock=c.now or function() return workspace:GetServerTimeNow() end local byId={} for i,m in ipairs(c.Motors) do byId[m.id]=m end
    for _,s in ipairs({-1,1}) do for _,q in ipairs({{5293,-520+s*18,0},{5560+s*20,-168,1}}) do part(base,O*C(q[1],8,q[2]),V(1.6,16,1.6),0x7F3A2A,M.Metal) end end local b=part(base,O*C(5293,17,-520),V(1.4,4.6,38),0x2A2320,M.Metal) for _,f in ipairs({N.Left,N.Right}) do text(b,f,"WILLETS POINT  •  ПРЕСС",0xFFC24A,Enum.Font.GothamBlack,{ppu=22,far=700}) end local b2=part(base,O*C(5560,17,-168),V(42,4.6,1.4),0x2A2320,M.Metal) for _,f in ipairs({N.Front,N.Back}) do text(b2,f,"АВТОРАЗБОР",0xFFC24A,Enum.Font.GothamBlack,{ppu=22,far=700}) end
    for i=0,4 do for _,s in ipairs({-1,1}) do part(base,O*C(P.PLATE.X-8+i*4,.09,P.PLATE.Z+s*4.6),V(2,.05,.9),0xF2C83C) end end K.night(part(base,O*C(P.PLATE.X-14,20,P.PLATE.Z-13),V(2.4,.4,1.4),0xFFF0D0,M.Neon),46,1.5) part(base,O*C(P.PLATE.X-14,10,P.PLATE.Z-13.6),V(.5,20,.5),0x4A5054,M.Metal)
    -- the shed of the old cars
    part(base,O*P.SHED*C(0,16.4,0)*A(.05,0,0),V(152,.7,38),0x6E7A80,M.CorrodedMetal) local sign=part(base,O*P.SHED*C(0,18.6,17.6),V(60,4,.8),0x22384A,M.Metal) text(sign,N.Back,"СОБЕРИ СВОЮ",0xF4F1E6,Enum.Font.GothamBlack,{ppu=22,far=500})
    K.parts,K.built,K.mine=0,{},{} local stands={}
    for i,s in ipairs(P.STANDS) do local f=O*s.cf for _,x in ipairs({-2.6,2.6}) do part(base,f*C(x,-.55,0),V(1.3,1,15),0x3A4046,M.Metal) end local tag=part(base,f*C(-8.6,2.4,-8.4),V(7.4,4.6,.3),0x16181A) local l=text(tag,N.Front,"",0xF4F6F8,Enum.Font.GothamBold) stands[i]={s=s,f=f,tag=tag,label=l} if i%2==1 then K.night(part(base,f*C(0,14.4,0),V(6,.3,1),0xFFF0D0,M.Neon),30,1.2) end end
    local function mark(i) local e=stands[i] local q=P.BUILD[i] local m=byId[q[1]] local n=K.mine[q[1]] and q[2] or K.built[q[1]] or 0 local words=((m and m.title or "").." "..(m and m.series or "")).."\n"..(K.mine[q[1]] and "УЖЕ ВАША" or n.." / "..q[2].." деталей") if e.label then e.label.Text=words end return n/q[2] end
    local RUST,PRIMER=0x7A4A30,0x8E9294
    local function shade(k) return k>=1 and nil or k>=.66 and PRIMER or RUST end
    local function dress(i) local e=stands[i] local q=P.BUILD[i] local k=mark(i) local stage=k>=1 and 3 or k>=.66 and 2 or k>=.33 and 1 or 0 if e.car and e.stage==stage then return end if not G.trafficModel3 then return end local m=byId[q[1]] if not m then return end
        local ok,car=pcall(G.trafficModel3,m.asset.."_v3",shade(k) or c.palette[m.color or 1]) if not ok or not car then return end if e.car then e.car:Destroy() end car.Name="Project" car:PivotTo(e.f)
        for _,p in ipairs(car:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false p.CanQuery=false if stage<3 and p.Material~=M.Glass then p.Reflectance=0 end if stage==0 and p.Name:lower():find("wheel",1,true) then p.Transparency=1 end end end car.Parent=top e.car=car e.stage=stage end
    local function bare() for _,e in ipairs(stands) do if e.car then e.car:Destroy() e.car=nil end end end
    -- the machine
    local trolley=part(base,O*C(P.PLATE.X,40.4,P.PLATE.Z),V(8,2.4,8),0x3A4046,M.Metal) local magnet=part(base,O*C(P.PLATE.X,27,P.PLATE.Z)*A(0,0,pi/2),V(1.6,8,8),0x2A2E31,M.Metal,{shape=Enum.PartType.Cylinder}) local rope=part(base,O*C(P.PLATE.X,33,P.PLATE.Z),V(.35,12,.35),0x16181A,M.Metal)
    local plate=part(base,O*C(P.BOX.X-14.4,5.6,P.BOX.Z),V(1.4,10,12),0xC9CCCE,M.DiamondPlate) local lid=part(base,O*C(P.BOX.X,12.4,P.BOX.Z+13),V(26,1,13),0x4A5054,M.DiamondPlate) local cube=part(base,C(0,-600,0),V(5.4,5.4,5.4),0x8A8D8A,M.CorrodedMetal) cube.Name="Cube"
    local spark=Instance.new("ParticleEmitter") spark.Enabled=false spark.Rate=90 spark.Lifetime=NumberRange.new(.3,.8) spark.Speed=NumberRange.new(12,30) spark.SpreadAngle=Vector2.new(60,60) spark.Acceleration=V(0,-60,0) spark.LightEmission=1 spark.Size=NumberSequence.new(.35,0) spark.Color=ColorSequence.new(Color3.fromRGB(255,214,120)) spark.Parent=lid
    local show={} local function drop() if show.car then show.car:Destroy() end show={} end
    function K.pose(t)
        local y,x,at,k,out=27,P.PLATE.X,nil,0,nil if t then y,x,at,k,out=P.play(t) end trolley.CFrame=O*C(x,40.4,P.PLATE.Z) magnet.CFrame=O*C(x,y,P.PLATE.Z)*A(0,0,pi/2) local len=max(.5,39-y-.8) rope.Size=V(.35,len,.35) rope.CFrame=O*C(x,y+.8+len/2,P.PLATE.Z)
        plate.CFrame=O*C(P.BOX.X-14.4+k*19,5.6,P.BOX.Z) local shut=t and clamp((t-9.6)/.8,0,1)*(1-clamp((t-13)/1,0,1)) or 0 lid.CFrame=O*C(P.BOX.X,12.4,P.BOX.Z+13*(1-shut)) cube.CFrame=out and O*C(out) or C(0,-600,0) spark.Enabled=t~=nil and t>10.6 and t<12.8
        if show.car then if at then show.car:PivotTo(O*C(at)*A(0,-pi/2,0)) elseif not show.gone then show.gone=true show.car:PivotTo(C(0,-600,0)) end end
    end
    K.pose(nil)
    local function begin(t0,i,col) drop() show={t0=t0} local m=c.Motors[i] if m and G.trafficModel3 then local ok,car=pcall(G.trafficModel3,m.asset.."_v3",({0x7A2A24,0x2C3F58,0xB9B6AC,0x3F5F4A,0x2A2D30,0x9A7A3A,0x8F9498})[col+1] or 0x7A2A24) if ok and car then car.Parent=top show.car=car end end cube.Color=({Color3.fromRGB(128,58,48),Color3.fromRGB(70,92,120),Color3.fromRGB(170,168,158)})[col%3+1] end
    local net=c.store:WaitForChild("ScrapNet",40) local on={}
    function on.state(n,b_,mine) K.parts,K.built,K.mine=n,b_ or {},mine or {} for i in ipairs(stands) do mark(i) if stands[i].car then dress(i) end end end
    local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    function on.crushed(pay,n,clean) c.say(clean and "НЕТ МАШИНЫ, НЕТ УЛИК" or "МАШИНЫ БОЛЬШЕ НЕТ","+"..cash(pay).."   •   деталей: +"..n..(clean and "   •   звёзд на две меньше" or ""),5,0x9BE36C) c.chime() end
    function on.fitted(i,n,have,need) local m=byId[P.BUILD[i][1]] c.say((m and m.title or "ПРОЕКТ").."  "..have.." / "..need,"Поставлено деталей: "..n,3.5,0xFFC24A) c.chime() end
    function on.built(i) local m=byId[P.BUILD[i][1]] c.say("ВЫ СОБРАЛИ "..(m and (m.title.." "..(m.series or "")) or "МАШИНУ"),"Она ваша и уже стоит в гараже",6,0x9BE36C) c.chime() end
    K.on=on if net then net.OnClientEvent:Connect(function(what,...) local f=on[what] if f then local ok,err=pcall(f,...) if not ok then warn("[NYD] scrapyard: "..tostring(err)) end end end) net:FireServer("hello") end
    function K.pins(out) out[#out+1]={key="scrap",icon="shop",color=0xFF8E62,name="ПРЕСС: СДАТЬ УГНАННУЮ МАШИНУ",x=X+P.PLATE.X,z=P.PLATE.Z} end
    local frame=0 local last
    function K.step(eye,dt)
        frame+=1 K.tick(eye) local x,z=eye.X-X,eye.Z local d=(x-P.AT.X)^2+(z-P.AT.Z)^2 if d>900^2 then if frame%60==9 then bare() if show.t0 then drop() K.pose(nil) end end return end
        local a=workspace:GetAttribute("NYDCrush") if a and a~=last then last=a local t0,i,col=a:match("([%d%.]+);(%d+);(%d+)") if t0 and clock()-tonumber(t0)<P.CYCLE then begin(tonumber(t0),tonumber(i),tonumber(col)) end end
        if show.t0 then local t=clock()-show.t0 K.pose(t<P.CYCLE and t or nil) if t>=P.CYCLE then drop() end end
        if frame%14==3 then local done=false for i,e in ipairs(stands) do local at=e.s.cf.Position local d2=(x-at.X)^2+(z-at.Z)^2 if d2<({45,60,90,130})[G.quality or 2]^2 then if not e.car and not done then done=true dress(i) end elseif e.car and d2>({80,100,150,200})[G.quality or 2]^2 then e.car:Destroy() e.car=nil end end end -- a show car is heavy: only those one stands before
    end
    return K
end
return P
