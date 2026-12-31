-- R158. The UPTOWN MUSEUM on Fifth Avenue. Everybody may walk in and look at the pictures of the east halls. In the west halls and in the treasury the
-- light beams are on: curtains that flicker, curtains with a gap that wanders, spokes that turn round the stone. Two pictures and the STAR OF THE HUDSON
-- can be taken; who touches a beam has the police on him, who lifts the stone too. A collector in RIVERDALE pays, but only to one without a tail.
-- The beams follow the clock of the server, so everybody sees the same. The server keeps what is gone and who carries it (workspace.NYDMuseum="a;b;c;alarm").
local Quarter=require(script.Parent:WaitForChild("Quarter"))
local P=Quarter.plan({DATA=require(script.Parent:WaitForChild("UptownData"))})
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,abs,min,max,floor,clamp,sin,cos,sqrt=math.pi,math.abs,math.min,math.max,math.floor,math.clamp,math.sin,math.cos,math.sqrt
P.SIZE={museum={228,139},museum_in={224,108}}
P.LAND={1360,-640,1700,-130}
P.HOUSE=C(1453,.16,-500)*A(0,pi*1.5,0) -- its steps look west, to the park
do local h=P.set("museum",1453,-500,3) h.cf=P.HOUSE h=P.set("museum_in",1453,-500,3) h.cf=P.HOUSE end
P.FY=3.4 -- the floor
P.ITEMS={{id="a",name="«РАССВЕТ НАД ХОЛМАМИ»",pay=5000,at=V(-109.8,12.2,18),turn=pi/2,hold=1.2},{id="b",name="«ОРАНЖЕВЫЙ ПАРУС»",pay=9000,at=V(-109.8,12.2,-36),turn=pi/2,hold=1.2},{id="c",name="ЗВЕЗДА ГУДЗОНА",pay=18000,at=V(0,9.7,-38),turn=0,hold=1.8},
    {id="d",name="«ДВЕ СЕСТРЫ»",pay=7000,at=V(-70,11.8,-9.1),turn=0,hold=1.2,cover={12,8}},{id="e",name="«ТИХИЙ ДОМ»",pay=6000,at=V(-62,11.8,-59.9),turn=0,hold=1.2,cover={11,8.4}},{id="f",name="«КРАСНЫЙ СТОЛ»",pay=10000,at=V(24,11.8,-59.9),turn=0,hold=1.4,cover={9,8.4}},{id="g",name="«ЗИМНИЙ МОСТ»",pay=6000,at=V(-84,11.8,41.9),turn=pi,hold=1.2,cover={9,9}}} -- R163: four more of the dark halls; where they hung one sees the bare board
P.IMAGES={a=79517796551077,b=114868749324895}
P.BACK,P.RING=600,28 -- seconds until a thing hangs there again; how long the alarm rings
-- ---- the beams. local frame of the house, y above the floor. on: burns now, warn: is about to
P.DARK={-111,-34.6,-60.5,42.5} -- the west halls and the treasury: x0,x1,z0,z1 (the lobby lies east of x0..x1)
local B={} for i=1,33 do B[i]={a=V(0,0,0),b=V(0,0,0)} end
function P.beams(t) -- answers the list and how many of it
    local n=0 local function beam(ax,y,az,bx,bz,on,warn) n+=1 local q=B[n] q.a=V(ax,y,az) q.b=V(bx,y,bz) q.on,q.warn=on,warn end
    for i,x in ipairs({-50,-66,-80}) do local u=(t+i*1.5)%4.6 local on=u<2.5 for _,y in ipairs({1.3,3.4,5.6}) do beam(x,y,-9,x,42,on,u>4.1) end end
    for i,q in ipairs({{-100,.8,0,13},{-74,.7,2,15},{-55,.9,4,15}}) do local g=-36+q[4]*sin(t*q[2]+q[3]) for _,y in ipairs({1.6,4.6}) do beam(q[1],y,-60,q[1],g-5,true) beam(q[1],y,g+5,q[1],-11,true) end end
    for i=0,2 do local a=t*.55+i*2*pi/3 for _,y in ipairs({1.6,4.2}) do beam(4*cos(a),y,-38+4*sin(a),21.4*cos(a),-38+21.4*sin(a),true) end end
    return B,n
end
-- does a body whose feet are at p (local) touch one of them
function P.touch(p,t,slim)
    local list,n=P.beams(t) local r=slim or .95
    for i=1,n do local q=list[i] if q.on then local y=q.a.Y+P.FY if y>p.Y+.2 and y<p.Y+5.3 then
        local dx,dz=q.b.X-q.a.X,q.b.Z-q.a.Z local l=dx*dx+dz*dz local k=l>0 and clamp(((p.X-q.a.X)*dx+(p.Z-q.a.Z)*dz)/l,0,1) or 0 local ex,ez=p.X-q.a.X-dx*k,p.Z-q.a.Z-dz*k if ex*ex+ez*ez<r*r then return i end end end end
end
function P.inside(l) return l.X>-112 and l.X<112 and l.Z>-62 and l.Z<44 and l.Y>0 and l.Y<40 end
-- the collector: at the door of a house on PALISADE AVENUE
local buyer function P.buyer() if not buyer then local Ri=require(script.Parent:WaitForChild("Riverdale")) local best,bd for _,w in ipairs(Ri.WALKS) do local d=abs(w[2]+760)+(w[1]>-3500 and w[1]<-3380 and 0 or 900) if not bd or d<bd then best,bd=w,d end end buyer=V((best[1]+best[3])/2,0,best[2]) end return buyer end
function P.deck(emit) -- kinds: Lawn, Path (flat), House
    emit("Lawn",C(1448,-.74,-340),V(146,2,84)) emit("Path",C(1448,-.72,-340),V(146,2,9)) emit("Path",C(1448,-.725,-340),V(9,2,84)) emit("Lawn",C(1552,-.745,-470),V(66,2,280)) Quarter.solids(P,emit)
end
function P.pack(back,ring) local t={} for i,q in ipairs(P.ITEMS) do t[i]=string.format("%.1f",back[q.id] or 0) end t[#t+1]=string.format("%.1f",ring or 0) return table.concat(t,";") end
function P.read(s) local o,k={},{} for x in string.gmatch(type(s)=="string" and s or "","[%d%.]+") do k[#k+1]=tonumber(x) or 0 end local whole=#k==#P.ITEMS+1 for i,q in ipairs(P.ITEMS) do o[q.id]=whole and k[i] or 0 end return o,whole and k[#k] or 0 end
-- ================================================================================================ the server
-- c: R,store,players(),rootOf(p),carAt,earn(p,sum,why),stars(p),setStars(p,n),officer(p),busy(p),event(p,kind),note(p,text)
function P.server(c)
    local X=c.R.origin local O=C(X,0,0)*P.HOUSE local S={back={},bag={},ring=0,told={},touched={},errors=0} local clock=c.now or function() return workspace:GetServerTimeNow() end
    local net=Instance.new("RemoteEvent") net.Name="MuseumNet" net.Parent=c.store S.net=net local function tell(p,...) if c.tell then c.tell(p,...) else net:FireClient(p,...) end end
    local function show() workspace:SetAttribute("NYDMuseum",P.pack(S.back,S.ring)) end show()
    local group=Instance.new("Folder") group.Name="NYDMuseumSpots" group.Parent=workspace
    local function items(b) local n,sum=0,0 for _,q in ipairs(P.ITEMS) do if b[q.id] then n+=1 sum+=q.pay end end return n,sum end
    local function push(p) local b=S.bag[p] local s="" for _,q in ipairs(P.ITEMS) do if b and b[q.id] then s=s..q.id end end p:SetAttribute("Loot",s~="" and s or nil) end
    function S.alarm(p,stone)
        if c.officer and c.officer(p) then return false end S.ring=clock()+P.RING show() local w=c.stars(p) or 0 local n=(stone or S.bag[p]) and 3 or 2 if w<n then c.setStars(p,n) end
        for _,q in ipairs(c.players()) do local r=c.rootOf(q) if r and P.inside(O:PointToObjectSpace(r.Position)) then tell(q,"alarm",q==p,stone==true) end end return true
    end
    function S.touch(p) -- the device of the player says he has met a beam; it must be possible where he stands
        local r=c.rootOf(p) if not r then return false end local l=O:PointToObjectSpace(r.Position) if not P.inside(l) or l.X>30 or clock()-(S.touched[p] or -9)<4 then return false end S.touched[p]=clock() return S.alarm(p)
    end
    function S.take(p,i)
        local q=P.ITEMS[i] local r,h=c.rootOf(p) if not q or not r or not h or h.Health<=0 or p:GetAttribute("OnFoot")~=true or c.busy and c.busy(p) then return false end if (O:PointToObjectSpace(r.Position)-q.at).Magnitude>16 then return false end
        if c.officer and c.officer(p) then c.note(p,"ВЫ НА СЛУЖБЕ") return false end if (S.back[q.id] or 0)>clock() then c.note(p,"ЗДЕСЬ УЖЕ ПУСТО") return false end
        S.back[q.id]=clock()+P.BACK S.bag[p]=S.bag[p] or {} S.bag[p][q.id]=true push(p) show() if c.event then c.event(p,"museum") end local n,sum=items(S.bag[p]) tell(p,"took",i,n,sum) if q.id=="c" then S.alarm(p,true) end return true
    end
    function S.lose(p,why) local b=S.bag[p] if not b then return end S.bag[p]=nil for id in pairs(b) do S.back[id]=min(S.back[id] or 0,clock()+60) end show() if p.Parent then push(p) tell(p,"lost",why) end end
    function S.tick()
        local at=P.buyer() for p,b in pairs(S.bag) do local r,h=c.rootOf(p) if not p.Parent then S.lose(p) elseif r and h and h.Health<=0 or p:GetAttribute("Jail")~=nil and p:GetAttribute("Jail")~=false then S.lose(p,"caught") else
            local pos=p:GetAttribute("OnFoot")~=true and c.carAt and c.carAt[p] or r and r.Position if pos and abs(pos.X-X-at.X)<22 and abs(pos.Z-at.Z)<22 and abs(pos.Y)<14 then
                if (c.stars(p) or 0)>1 then if clock()-(S.told[p] or -99)>7 then S.told[p]=clock() c.note(p,"СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ: НУЖНО НЕ БОЛЬШЕ ОДНОЙ ЗВЕЗДЫ") end
                else local n,sum=items(b) S.bag[p]=nil push(p) c.earn(p,sum,"museum") if c.event then c.event(p,"collector") end tell(p,"sold",n,sum) end end end end
    end
    function S.gone(p) S.lose(p) S.told[p]=nil S.touched[p]=nil end
    for i,q in ipairs(P.ITEMS) do local a=Instance.new("Part") a.Name="MuseumTake"..i a.Size=V(1,1,1) a.CFrame=O*C(q.at.X+(q.id=="c" and 0 or sin(q.turn)*3),P.FY+3.4,q.at.Z+(q.id=="c" and 0 or cos(q.turn)*3)) a.Transparency=1 a.Anchored=true a.CanCollide=false a.CanTouch=false a.CanQuery=false a.Parent=group
        local k=Instance.new("ProximityPrompt") k.Name=a.Name k.ActionText="ЗАБРАТЬ" k.ObjectText=q.name k.MaxActivationDistance=q.id=="c" and 8 or 9 k.HoldDuration=q.hold k.RequiresLineOfSight=false k.Style=Enum.ProximityPromptStyle.Custom k.Parent=a k.Triggered:Connect(function(p) S.take(p,i) end) end
    net.OnServerEvent:Connect(function(p,what) if what=="touch" then S.touch(p) end end)
    if not c.still then task.spawn(function() while true do task.wait(.5) local ok,err=pcall(S.tick) if not ok then S.errors+=1 warn("[NYD] museum: "..tostring(err)) task.wait(3) end end end) end
    return S
end
-- ================================================================================================ the device
-- c: G,R,Park,Rooms,breathe(),player,store,say(a,b,sec,color),chime(),go(q),sound(start,length,volume,parent,looped)
function P.client(c)
    local M=Enum.Material local G,R=c.G,c.R local X=R.origin local O=C(X,0,0) local H=O*P.HOUSE local part=c.Park.part local clock=c.now or function() return workspace:GetServerTimeNow() end
    local K=Quarter.client({G=G,R=R,Park=c.Park,Rooms=c.Rooms,breathe=c.breathe,P=P,name="NYDMuseum",beat=9,reach=1.35,look={Lawn=G.winter and {0xD6DEE6,M.Snow} or {0x566A34,M.Grass},Path={0x9A948A,M.Pavement}}})
    local top=K.top local live=Instance.new("Folder") live.Name="Beams" local lights={}
    -- the garden beside it: benches, four stones as sculptures
    for _,s in ipairs({-1,1}) do for _,x in ipairs({-46,-20,20,46}) do local f=O*C(1448+x,.26,-340+s*8) part(K.base,f*C(0,1.7,0),V(8,.35,2.2),0x6A4F36,M.WoodPlanks) for _,k in ipairs({-1,1}) do part(K.base,f*C(k*3.2,.8,0),V(.4,1.7,2),0x2A2D30,M.Metal) end end end
    for i,q in ipairs({{-52,-28,0xB8553C},{52,-28,0x2F5A78},{-52,28,0xD9B45C},{52,28,0xE9E4D8}}) do local f=O*C(1448+q[1],.26,-340+q[2]) part(K.base,f*C(0,.8,0),V(8,1.6,8),0xCFC6B2,M.Concrete) for k=0,2 do part(K.base,f*C(sin(k*2.1+i)*1.2,4.2+k*3.4,cos(k*1.7+i)*1.2)*A(k*.5+i,k*.9,i*.4),V(4.6-k,4.4-k*.6,4.6-k),q[3],M.SmoothPlastic) end end
    local rods={} for i=1,27 do local p=part(live,C(0,-900,0),V(.14,.14,1),0xFF2B3C,M.Neon) p.CanCollide=false p.CanQuery=false p.CastShadow=false p.Name="Beam" rods[i]=p end
    -- the lamps at both ends of the curtains
    for _,x in ipairs({-50,-66,-80}) do for _,z in ipairs({-8.6,41.6}) do part(live,H*C(x,P.FY+3.6,z),V(.7,6.6,.5),0x16181A,M.Metal) end end for _,x in ipairs({-100,-74,-55}) do for _,z in ipairs({-59.6,-11.2}) do part(live,H*C(x,P.FY+3.6,z),V(.7,6.6,.5),0x16181A,M.Metal) end end
    local red={} for i,q in ipairs({{-73,18},{-73,-36},{0,-38},{0,16}}) do local p=part(live,H*C(q[1],P.FY+22.6,q[2]),V(3,.4,3),0x5A1014,M.SmoothPlastic) local l=Instance.new("PointLight") l.Color=Color3.fromRGB(255,40,40) l.Range=56 l.Brightness=2.4 l.Shadows=false l.Enabled=false l.Parent=p red[i]={p=p,l=l} end
    -- what can be taken
    local things={} for i,q in ipairs(P.ITEMS) do if P.IMAGES[q.id] then local w,h=q.id=="a" and 12 or 13,q.id=="a" and 9 or 9.5 local p=part(live,H*C(q.at+V(.1,0,0))*A(0,pi/2,0),V(w,h,.12),0xFFFFFF) p.Name="Picture" local d=Instance.new("Decal") d.Face=Enum.NormalId.Back d.Texture="rbxassetid://"..string.format("%.0f",P.IMAGES[q.id]) d.Parent=p things[q.id]={p=p,d=d} elseif q.cover then local p=part(live,H*C(q.at)*A(0,q.turn,0)*C(0,0,.14),V(q.cover[1]-.9,q.cover[2]-.9,.1),0x3A3128,M.Fabric) p.Name="Bare" p.CanCollide=false p.Transparency=1 things[q.id]={bare=p} end end
    local function stone() if things.c then return end local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild(P.DATA.gem.model) if not src then return end local m=Instance.new("Model") m.Name="Stone" if c.Rooms.dress(m,src,C())==0 then m:Destroy() return end
        for _,p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then p.CanCollide=false p.CanQuery=false p.Reflectance=.25 end end local l=Instance.new("PointLight") l.Color=Color3.fromRGB(170,215,255) l.Range=14 l.Brightness=1.6 l.Shadows=false l.Parent=m:FindFirstChildWhichIsA("BasePart") m.WorldPivot=C() m.Parent=live things.c={m=m} end
    local me=c.player local on={} K.on=on local sent=-99 local flash
    local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    function K.route() local b=P.buyer() c.go({name="КОЛЛЕКЦИОНЕР",p=V(X+b.X,0,b.Z),kind="story",icon="◆"}) end
    function on.took(i,n,sum) c.say(P.ITEMS[i].name,i==3 and "Под камнем были весы. Уходите!" or "Тихо к выходу. Всего на "..cash(sum),4.5,0xFFC24A) c.chime() K.route() end
    function on.alarm(mine,stone_) if not stone_ then c.say("ТРЕВОГА",mine and "Вы задели луч. Полиция едет" or "Кто-то задел луч",3.5,0xFF5E5E) end end
    function on.sold(n,sum) c.go(nil) c.say("КОЛЛЕКЦИОНЕР ДОВОЛЕН","+"..cash(sum),5,0x9BE36C) c.chime() end
    function on.lost() c.go(nil) c.say("ДОБЫЧА ВЕРНУЛАСЬ В МУЗЕЙ",nil,4,0xFFA24A) end
    local net=c.store:WaitForChild("MuseumNet",40) if net then net.OnClientEvent:Connect(function(what,...) local f=on[what] if f then local ok,err=pcall(f,...) if not ok then warn("[NYD] museum: "..tostring(err)) end end end) end
    function K.pins(out) out[#out+1]={key="museum",icon="heist",color=0xFFC24A,name="МУЗЕЙ: картины и камень",x=X+1360,z=-500} if me:GetAttribute("Loot") then local b=P.buyer() out[#out+1]={key="collector",icon="cash",color=0x9BE36C,name="КОЛЛЕКЦИОНЕР",x=X+b.X,z=b.Z} end end
    local base=K.tick local frame=0 local horn,been
    function K.step(eye)
        base(eye) frame+=1 local t=clock() local l=H:PointToObjectSpace(eye) local near=abs(l.X)<170 and abs(l.Z)<150
        if near~=(live.Parent~=nil) then live.Parent=near and top or nil end
        local back,ring=K.back or {a=0,b=0,c=0},K.ring or 0 if frame%20==4 or not K.back then back,ring=P.read(workspace:GetAttribute("NYDMuseum")) K.back,K.ring=back,ring end
        if K.lit then ring=max(ring,K.lit) end local loud=near and t<ring if loud and not horn and not G.muted and c.sound then local h=part(top,H*C(-20,P.FY+16,0),V(1,1,1),0,nil,{alpha=1}) h.CanCollide=false local s=c.sound(1,8,.5,h,true) horn={h=h,s=s} elseif horn and not loud then if horn.s then horn.s:Destroy() end horn.h:Destroy() horn=nil end
        if not near then been=nil return end
        stone() for _,q in ipairs(P.ITEMS) do local e=things[q.id] local there=(back[q.id] or 0)<=t if e then if q.id=="c" then e.m:PivotTo(there and H*C(q.at+V(0,sin(t*1.3)*.12,0))*A(0,t*.6,0) or C(0,-900,0)) elseif e.bare then if e.there~=there then e.there=there e.bare.Transparency=there and 1 or 0 end elseif e.there~=there then e.there=there e.p.Transparency=there and 0 or 1 e.d.Transparency=there and 0 or 1 end end end
        local blink=loud and t%1<.5 if blink~=K.blink then K.blink=blink for _,q in ipairs(red) do q.l.Enabled=blink==true q.p.Material=blink and M.Neon or M.SmoothPlastic q.p.Color=blink and Color3.fromRGB(255,50,50) or Color3.fromRGB(90,16,20) end end
        local list,n=P.beams(t) if K.still then n=0 end for i,p in ipairs(rods) do local q=list[i] if i<=n and (q.on or q.warn and t%.16<.08) then local a,b=q.a+V(0,P.FY,0),q.b+V(0,P.FY,0) local d=b-a local len=d.Magnitude p.Size=V(.14,.14,len) p.CFrame=H*CFrame.lookAt((a+b)/2,b) p.Transparency=q.on and .1 or .6 elseif p.Transparency~=1 then p.Transparency=1 end end
        local ch=me.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") if r and me:GetAttribute("OnFoot")==true then local f=H:PointToObjectSpace(r.Position)-V(0,3,0)
            if P.inside(f+V(0,3,0)) then if not been then been=true if not me:GetAttribute("Loot") then c.say("UPTOWN MUSEUM","Справа выставка. Слева лучи, за ними картины и камень",4.5,0xF4ECD8) end end if f.X<30 and not K.still and t-sent>4 and P.touch(f,t) then sent=t if net then net:FireServer("touch") end if K.touched then K.touched() end end elseif been and (abs(f.X)>125 or abs(f.Z)>95) then been=nil end end
    end
    K.live,K.rods,K.goods=live,rods,things return K
end
return P
