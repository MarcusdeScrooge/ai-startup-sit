-- R170. NIGHT OWL FREIGHT: trucks that stand at the truck stops while their drivers drink coffee. One picks the lock of the trailer, the leaves swing, a ramp comes
-- out, one walks in, carries the crates out one by one to one's own car and drives to the fence. The driver comes back after a while and calls the police.
-- The server knows which truck stands where, what is still inside and who carries what (the boot is that of module Burglar); the device builds the rest.
local Cargo={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,floor,min,max,clamp,abs,sin,cos,exp,ceil=math.pi,math.floor,math.min,math.max,math.clamp,math.abs,math.sin,math.cos,math.exp,math.ceil
local M=Enum.Material
Cargo.SITES={ -- lot, how its front (+z) looks to the road, studs from the lot to the kerb
    {lot=74,yaw=pi,kerb=28,name="СТОЯНКА НА 30-Й"},{lot=68,yaw=0,kerb=26,name="СТОЯНКА У ИСТ-РИВЕР"},{lot=62,yaw=-pi/2,kerb=30,name="СТОЯНКА НА ЗАПАДЕ"},
    {lot=38,yaw=pi,kerb=28,name="СТОЯНКА У БАТТЕРИ"},{lot=29,yaw=pi,kerb=28,name="СТОЯНКА У ПОРТА"}}
Cargo.OUT=3 -- so many trucks stand at a time
Cargo.BACK={75,115} -- the driver has finished his coffee
Cargo.LEAVE=70 -- after that the truck drives off
Cargo.GUARD=150 -- a lock that was broken badly
Cargo.REST=150 -- a place stays empty so long
Cargo.BOXES=10
Cargo.KINDS={tv={name="ТЕЛЕВИЗОР 65\"",sum={800,1300},w=3},tech={name="ЯЩИК НОУТБУКОВ",sum={1000,1700},w=3},shoes={name="ОДЕЖДА GRAVEN",sum={700,1200},w=3},tools={name="ИНСТРУМЕНТ",sum={400,800},w=2},watch={name="КЕЙС CORONEX",sum={2600,4200},w=0},art={name="КАРТИНА ИЗ МУЗЕЯ",sum={2000,3400},w=0}}
Cargo.ORDER={"tv","tech","shoes","tools","watch","art"}
Cargo.TRUCK=C(14,0,12)*A(0,pi/2,0) -- where the truck stands on its lot: the rear doors look to +x
function Cargo.frame(R,s) local g=R.greens[s.lot] return C(R.origin+(g[1]+g[3])/2,.30,(g[2]+g[4])/2)*A(0,s.yaw,0) end
function Cargo.truck(R,s) return Cargo.frame(R,s)*Cargo.TRUCK end
function Cargo.mark(Rooms,name) local m=Rooms.DATA.cargo_truck.marks[name] return C(m[1],m[2],m[3])*A(0,m[4] or 0,0) end
function Cargo.inside(cf,p,m) local l=cf:PointToObjectSpace(p) m=m or 0 return abs(l.X)<4.7+m and l.Z<m and l.Z>-46-m and l.Y>3 and l.Y<15 end
-- what a truck carries: the dear things lie at the far end (places 1..3)
function Cargo.load(rnd)
    local t={} local pool={} for _,k in ipairs(Cargo.ORDER) do for _=1,Cargo.KINDS[k].w do pool[#pool+1]=k end end for i=1,Cargo.BOXES do t[i]=pool[rnd:NextInteger(1,#pool)] end
    t[rnd:NextInteger(1,2)]="watch" t[3]="art" if rnd:NextNumber()<.3 then t[rnd:NextInteger(4,6)]="watch" end return t
end
-- ===================================================================== server
-- c: R,store,Rooms,Burglar (its server state),players(),rootOf(p),carAt,wanted(p,n),note(p,text),event(p,kind),officer(p)
function Cargo.server(c)
    local R=c.R local S={s={},try={}} local rnd=Random.new() S.rnd=rnd local clock=c.now or function() return workspace:GetServerTimeNow() end S.clock=clock
    local net=Instance.new("RemoteEvent") net.Name="CargoNet" net.Parent=c.store S.net=net local function tell(p,...) if c.tell then c.tell(p,...) else net:FireClient(p,...) end end
    for i,s in ipairs(Cargo.SITES) do S.s[i]={i=i,s=s,cf=Cargo.truck(R,s),st="none",till=0,seen={}} end
    -- st: none, parked, open, guarded, off (the driver has called, the truck is about to go)
    local function show(e) local t={} for i=1,Cargo.BOXES do t[i]=e.boxes and e.boxes[i] or "-" end local v=e.st..":"..(e.st=="open" and string.format("%.0f",e.back) or "0")..":"..table.concat(t,",") if workspace:GetAttribute("NYDCargo"..e.i)~=v then workspace:SetAttribute("NYDCargo"..e.i,v) end end S.show=show
    function S.where(p) local r=c.rootOf(p) if not r or p:GetAttribute("OnFoot")~=true or p:GetAttribute("Jail") or p:GetAttribute("Down") then return nil end return r.Position end
    local function near(cf,d) for _,p in ipairs(c.players()) do local r=c.rootOf(p) local at=p:GetAttribute("OnFoot")==true and r and r.Position or c.carAt[p] if at and ((at-cf.Position)*V(1,0,1)).Magnitude<d then return true end end return false end
    local function all(e,...) for _,p in ipairs(c.players()) do local at=S.where(p) or c.carAt[p] if at and ((at-e.cf.Position)*V(1,0,1)).Magnitude<220 then tell(p,...) end end end
    function S.park(e) e.st="parked" e.boxes=Cargo.load(rnd) e.seen={} e.called=nil show(e) end
    function S.clear(e,now) e.st="none" e.boxes=nil e.till=now+Cargo.REST show(e) end
    function S.pick(p,i)
        local e=S.s[i] local at=S.where(p) if not e or not at then return end if c.officer(p) then c.note(p,"ВЫ НА СЛУЖБЕ") return end if e.st=="guarded" then c.note(p,"У ФУРЫ ДЕЖУРИТ ОХРАНА, ПОПРОБУЙТЕ ПОЗЖЕ") return end if e.st~="parked" then return end
        local l=e.cf:PointToObjectSpace(at) if abs(l.X)>8 or l.Z<-3 or l.Z>14 then return end local L=c.Burglar.loot[p] if L and L.hand then c.note(p,"РУКИ ЗАНЯТЫ") return end
        S.try[p]={i=i,t=clock()} tell(p,"pick",i,2) return true
    end
    function S.result(p,ok)
        local t=S.try[p] S.try[p]=nil if not t then return end local e=S.s[t.i] local at=S.where(p) local now=clock() if not at or (e.cf.Position-at).Magnitude>34 or now-t.t<1 or now-t.t>150 or e.st~="parked" then return end
        if ok~=true then e.st="guarded" e.till=now+Cargo.GUARD show(e) c.wanted(p,1) all(e,"ring",t.i) return false end
        e.st="open" e.back=now+rnd:NextNumber(Cargo.BACK[1],Cargo.BACK[2]) e.seen[p]=now show(e) all(e,"open",t.i) return true
    end
    function S.take(p,i,k)
        local e=S.s[i] local at=S.where(p) if not e or not at or type(k)~="number" or (e.st~="open" and e.st~="off") or not e.boxes or not e.boxes[k] or e.boxes[k]=="-" then return end if c.officer(p) then return end
        local w=(e.cf*Cargo.mark(c.Rooms,"box"..k)).Position if ((w-at)*V(1,0,1)).Magnitude>7.5 or not Cargo.inside(e.cf,at,1.5) then return end
        local kind=e.boxes[k] local q=Cargo.KINDS[kind] local sum=floor(rnd:NextNumber(q.sum[1],q.sum[2])/10+.5)*10 if c.Burglar.carry(p,kind,q.name,sum)==false then return end e.boxes[k]="-" e.seen[p]=clock() show(e) if c.event then c.event(p,"cargo") end return true
    end
    function S.tick(now)
        local n=0 for _,e in ipairs(S.s) do if e.st~="none" then n+=1 end end
        for _,e in ipairs(S.s) do
            if e.st=="guarded" and now>=e.till then e.st="parked" e.seen={} show(e)
            elseif e.st=="open" then
                for _,p in ipairs(c.players()) do local at=S.where(p) if at and not c.officer(p) and (Cargo.inside(e.cf,at,2)) then e.seen[p]=now end end
                if now>=e.back then e.st="off" e.till=now+Cargo.LEAVE show(e) all(e,"driver",e.i) for p,t in pairs(e.seen) do if p.Parent and now-t<16 and not c.officer(p) then c.wanted(p,2) end end end
            elseif e.st=="off" and now>=e.till and not near(e.cf,170) then S.clear(e,now) end
        end
        if n<Cargo.OUT then local free={} for _,e in ipairs(S.s) do if e.st=="none" and now>=e.till and not near(e.cf,260) then free[#free+1]=e end end if #free>0 then S.park(free[rnd:NextInteger(1,#free)]) end end
    end
    if not c.still then task.spawn(function() while true do task.wait(.5) local ok,err=pcall(function() S.tick(clock()) end) if not ok then warn("[NYD] cargo: "..tostring(err)) task.wait(4) end end end) end
    local busy=setmetatable({},{__mode="k"}) net.OnServerEvent:Connect(function(p,op,a,b) local t=os.clock() if t-(busy[p] or 0)<.12 then return end busy[p]=t if op=="pick" and type(a)=="number" then S.pick(p,a) elseif op=="result" then if a=="left" then S.try[p]=nil else S.result(p,a==true) end elseif op=="take" and type(a)=="number" then S.take(p,a,b) end end)
    for _,e in ipairs(S.s) do show(e) end return S
end
-- ===================================================================== on the device
-- c: G,R,player,street,store,Rooms,Park,Peds,Atlas,say(a,b,sec,color),chime(),now()
function Cargo.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street local part=c.Park.part local K={s={},errors=0} local net local clock=c.now or function() return workspace:GetServerTimeNow() end
    local top=Instance.new("Folder") top.Name="NYDCargo" top.Parent=workspace K.top=top local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
    local AMBER,RED,GREEN,PAPER,INK=0xFFB03A,0xFF5A4A,0x86E58C,0xF4F8FC,0x0C1118 local function shelf() return game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") end
    local function baked(host,asset) local s=shelf() local src=s and s:FindFirstChild(asset) if not src then return end local m=Instance.new("Model") m.Name=asset if c.Rooms.dress(m,src,C())==0 then m:Destroy() return end m.WorldPivot=C() m.Parent=host return m end
    local function at_(q) return q.r and CFrame.new(q.p[1],q.p[2],q.p[3],table.unpack(q.r)) or C(q.p[1],q.p[2],q.p[3]) end
    local function solids(host,name,cf,from) local out={} for i,q in ipairs(c.Rooms.DATA[name].solids) do if not from or from(i,q) then local p=part(host,cf*at_(q),V(q.s[1],q.s[2],q.s[3]),0x2C2A28,nil,{alpha=1}) p.CanCollide=true p.CanQuery=true p.Name="Solid" out[#out+1]=p end end return out end
    local function block(name,cf,low) local t={} for _,q in ipairs(c.Rooms.DATA[name].solids) do if q.p[2]-q.s[2]/2<(low or 6) then if R.space then R.space.add(cf*at_(q),V(q.s[1],q.s[2],q.s[3]),M.Concrete,nil,t,true) end end end return t end
    -- ---------- the yards: always there
    for i,s in ipairs(Cargo.SITES) do
        local f=Cargo.frame(R,s) local g=R.greens[s.lot] local w,d=g[3]-g[1],g[4]-g[2] if abs(abs(s.yaw)-pi/2)<.1 then w,d=d,w end local m=Instance.new("Model") m.Name="Yard"..i m.Parent=top
        part(m,f*C(0,-.25,0),V(w,.6,d),0x4A4D50,M.Asphalt).CanCollide=true part(m,f*C(38,-.24,d/2+s.kerb/2+.5),V(44,.6,s.kerb+1),0x4A4D50,M.Asphalt).CanCollide=true part(m,f*C(-26,.07,-28),V(36,.06,14),0x9A9C9E,M.Concrete)
        for k=-1,1,2 do part(m,f*C(-18,.07,12+k*7),V(70,.03,.35),0xE6D9A8) end for k=0,3 do part(m,f*C(30+k*9,.07,-26),V(.3,.03,16),0xE6E1D2) end
        K.s[i]={i=i,s=s,f=f,cf=f*Cargo.TRUCK,d=d,yard=m,st="none",box={}} block("truck_stop",f)
    end
    -- ---------- the prompts
    local function prompt(name,reach,hold) local p=part(top,C(0,-900,0),V(1,1,1),0,nil,{alpha=1}) p.Name=name local q=Instance.new("ProximityPrompt") q.Name=name q.MaxActivationDistance=reach q.HoldDuration=hold q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Enabled=false q.Parent=p return q,p end
    local door,doorAt=prompt("CargoDoor",11,.35) door.ActionText="Вскрыть замок" door.ObjectText="Фура NIGHT OWL" local take,takeAt=prompt("CargoBox",7,.4) take.ActionText="Поднять" K.door,K.take=door,take
    door.Triggered:Connect(function() if K.near and not (G.lock and G.lock.game) then net:FireServer("pick",K.near.i) end end) take.Triggered:Connect(function() if K.at then net:FireServer("take",K.at.i,K.box) end end)
    -- ---------- the card: who comes back when, what is left
    local gui=Instance.new("ScreenGui") gui.Name="NYDCargoUI" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=41 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui") K.gui=gui
    local card=Instance.new("Frame") card.Name="Card" card.AnchorPoint=Vector2.new(.5,0) card.Position=UDim2.new(.5,0,0,60) card.Size=UDim2.fromOffset(330,58) card.BackgroundColor3=rgb(INK) card.BackgroundTransparency=.18 card.BorderSizePixel=0 card.Parent=gui local cr=Instance.new("UICorner") cr.CornerRadius=UDim.new(0,12) cr.Parent=card
    local function label(name,x,y,w,size,col,align) local t=Instance.new("TextLabel") t.Name=name t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(x,y) t.Size=UDim2.fromOffset(w,18) t.Font=Enum.Font.GothamBold t.TextSize=size t.TextColor3=rgb(col) t.TextXAlignment=align or Enum.TextXAlignment.Left t.Text="" t.Parent=card return t end
    local title,right,low=label("Title",14,9,190,13,PAPER),label("Time",176,9,140,13,AMBER,Enum.TextXAlignment.Right),label("Low",14,31,302,13,0xC9D5E0)
    -- ---------- a truck that stands there
    local function read(e) local v=workspace:GetAttribute("NYDCargo"..e.i) if v==e.v then return end e.v=v local st,back,list="none","0","" if type(v)=="string" then st,back,list=v:match("^(%a+):(%d+):(.*)$") end e.st=st or "none" e.back=tonumber(back) or 0 e.list=string.split(list or "",",") e.left=0 for _,k in ipairs(e.list) do if k~="-" and k~="" then e.left+=1 end end e.dirty=true end K.read=read
    local function drop(e) if e.m then e.m:Destroy() e.m=nil end if e.space and R.space and R.space.clear then R.space.clear(e.space) end e.space=nil e.box={} e.swing=0 e.lit=nil if e.man and typeof(e.man)=="table" and e.man.model then pcall(function() e.man.model:Destroy() end) end e.man=nil end
    local function build(e)
        local m=Instance.new("Model") m.Name="Truck"..e.i local t=baked(m,"cargo_truck") if not t then m:Destroy() return end t:PivotTo(e.cf) e.m=m e.walls=solids(m,"cargo_truck",e.cf) e.space=block("cargo_truck",e.cf,7)
        e.L,e.R=baked(m,"cargo_leafL"),baked(m,"cargo_leafR") e.ramp=baked(m,"cargo_ramp") e.shut=part(m,e.cf*C(0,9.3,.1),V(9.4,9.6,.4),0,nil,{alpha=1}) e.shut.CanCollide=true e.shut.CanQuery=true e.shut.Name="Solid" e.slope=part(m,C(0,-900,0),V(6.4,.3,12.9),0,nil,{alpha=1}) e.slope.CanCollide=true e.slope.Name="Solid"
        local d=c.Rooms.DATA.cargo_truck for _,l in ipairs(d.live or {}) do local p=part(m,e.cf*C(l.p[1],l.p[2],l.p[3]),V(.2,.2,.2),0,nil,{alpha=1}) local q=Instance.new("PointLight") q.Color=rgb(tonumber(l.c,16)) q.Range=l.r q.Brightness=l.b q.Shadows=false q.Enabled=false q.Parent=p e.lights=e.lights or {} e.lights[#e.lights+1]=q end
        e.swing=0 e.dirty=true m.Parent=top return true
    end
    local function pose(e) -- leaves and ramp by e.swing 0..1
        local u=clamp(e.swing/.6,0,1) u=u*u*(3-2*u) local a=u*4.25 if e.L then e.L:PivotTo(e.cf*C(-4.7,4.5,.3)*A(0,-a*.62,0)) end if e.R then e.R:PivotTo(e.cf*C(4.7,4.5,.3)*A(0,a*.62,0)) end
        local r=clamp((e.swing-.55)/.45,0,1) r=r*r*(3-2*r) if e.ramp then e.ramp:PivotTo(r<=0 and C(0,-900,0) or e.cf*C(0,4.5-(1-r)*.9,.35-(1-r)*11)*A((1-r)*-.35,0,0)) end
        local open=e.swing>.5 if e.shut and e.shut.CanCollide==open then e.shut.CanCollide=not open e.shut.CanQuery=not open end if e.slope then e.slope.CFrame=r>.9 and e.cf*C(0,2.1,6.35)*A(math.atan2(4.5,12),0,0) or C(0,-900,0) end
    end K.pose=pose
    local function stock(e) -- the crates that are still inside
        for k=1,Cargo.BOXES do local kind=e.list and e.list[k] local b=e.box[k] if b and b.kind~=kind then b.m:Destroy() e.box[k]=nil b=nil end if not b and kind and kind~="-" and kind~="" and Cargo.KINDS[kind] and (e.swing or 0)>0 then local m=baked(e.m,"crate_"..kind) if m then local at=e.cf*Cargo.mark(c.Rooms,"box"..k) m:PivotTo(at) e.box[k]={m=m,kind=kind,at=at} end end end
    end
    -- ---------- what the server says
    local on={} K.on=on
    function on.pick(i,level) local e=K.s[i] if G.lock and G.lock.open then G.lock.open({level=level,title="ФУРА NIGHT OWL",there=function() local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart") return r~=nil and (r.Position-e.cf.Position).Magnitude<30 end,done=function(how) net:FireServer("result",how=="open" and true or how=="lost" and "lost" or "left") end}) else net:FireServer("result",true) end end
    function on.open(i) local e=K.s[i] c.say("КУЗОВ ОТКРЫТ","ВОДИТЕЛЬ ПЬЁТ КОФЕ. САМОЕ ДОРОГОЕ У ДАЛЬНЕЙ СТЕНЫ",4,AMBER) if G.work and e.m then G.work("bolt",e.shut,.8) end end
    function on.ring(i) c.say("ЗАМОК ЗАКЛИНИЛО","СРАБОТАЛА СИГНАЛИЗАЦИЯ",3,RED) end
    function on.driver(i) local e=K.s[i] c.say("ВОДИТЕЛЬ ВЕРНУЛСЯ!","ОН ЗВОНИТ В ПОЛИЦИЮ. УЕЗЖАЙТЕ!",4,RED) if e.m and not e.man then local ok,a=pcall(c.Peds.actor,e.m,171+i,e.f*C(8,2.9,-14)*A(0,pi*.9,0),"phone") e.man=ok and a or true end end
    task.spawn(function() net=c.store:WaitForChild("CargoNet",120) K.net=net if net then net.OnClientEvent:Connect(function(op,...) local f=on[op] if f then local ok,err=pcall(f,...) if not ok then K.errors+=1 K.last=err warn("[NYD] cargo: "..tostring(err)) end end end) end end)
    -- R170: the sign on the maps: a truck that stands there, an empty yard, a guard
    function K.sign(i) local e=K.s[i] read(e) local st=e.st if st=="parked" then return "van",0xFFA24A,"Стоит фура. Водитель в кафе: вскройте замок сзади" elseif st=="open" or st=="off" then return "unlock",0xFF5E7A,"Кузов уже открыт" elseif st=="guarded" then return "lock",0x8D97A3,"Охрана у фуры: подождите" end return "van",0x5B6672,"Пусто. Фуры приезжают каждые несколько минут" end if c.Atlas then c.Atlas.cargo=K.sign end
    -- ---------- every frame
    local frame=0 local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.RespectCanCollide=true
    function K.tick(dt)
        frame+=1 local ch=player.Character local root=ch and ch:FindFirstChild("HumanoidRootPart") local foot=player:GetAttribute("OnFoot")==true local at=street.on and root and root.Position or c.car and c.car() if not at then return end
        if frame%15==0 then for _,e in ipairs(K.s) do read(e) local d=((e.cf.Position-at)*V(1,0,1)).Magnitude e.d_=d
            if d<520 and not e.stop then local m=baked(e.yard,"truck_stop") if m then m:PivotTo(e.f) e.stop=m solids(e.yard,"truck_stop",e.f) for _,l in ipairs(c.Rooms.DATA.truck_stop.live or {}) do local p=part(e.yard,e.f*C(l.p[1],l.p[2],l.p[3]),V(.2,.2,.2),0,nil,{alpha=1}) local q=Instance.new("PointLight") q.Color=rgb(tonumber(l.c,16)) q.Range=l.r q.Brightness=l.b q.Shadows=false q.Enabled=false q.Parent=p game:GetService("CollectionService"):AddTag(q,"NYDNight") end end end
            if e.st~="none" and d<460 and not e.m then build(e) if e.m then if e.st=="open" or e.st=="off" then e.swing=1 end pose(e) end elseif e.m and (e.st=="none" or d>560) then drop(e) end
            if e.m and e.dirty then e.dirty=nil stock(e) end end end
        local best,inside for _,e in ipairs(K.s) do if e.m then
            local want=(e.st=="open" or e.st=="off") and 1 or 0 if e.swing~=want then local was=e.swing e.swing=want>was and min(want,was+dt/1.7) or max(want,was-dt/1.2) pose(e) if was==0 or e.swing==1 then stock(e) end end
            local lit=want==1 if e.lit~=lit then e.lit=lit for _,l in ipairs(e.lights or {}) do l.Enabled=lit end end
            if foot and root then local l=e.cf:PointToObjectSpace(at) if abs(l.X)<40 and l.Z>-60 and l.Z<46 then best=e if Cargo.inside(e.cf,at,.2) then inside=e end end end end end
        K.close,K.inside=best,inside
        local hands=player:GetAttribute("Carry")~=nil local quiet=not street.menu and not (G.swat and G.swat.on and G.swat.on())
        if frame%6==0 then
            local e=best local l=e and e.cf:PointToObjectSpace(at) local free=e~=nil and e.st=="parked" and not hands and quiet and abs(l.X)<9 and l.Z>-2 and l.Z<13 K.near=free and e or nil if free then doorAt.CFrame=e.cf*C(0,6.4,1.2) end if door.Enabled~=free then door.Enabled=free end
            local pick,pd if inside and not hands and quiet then for k,b in pairs(inside.box) do local d=((b.at.Position-at)*V(1,0,1)).Magnitude if d<6.4 and (not pd or d<pd) then pick,pd=k,d end end end K.at,K.box=pick and inside or nil,pick if pick then local b=inside.box[pick] takeAt.CFrame=b.at*C(0,1.9,0) take.ObjectText=Cargo.KINDS[b.kind].name end if take.Enabled~=(pick~=nil) then take.Enabled=pick~=nil end
            local show=e~=nil and (e.st=="open" or e.st=="off") and not (G.boot and G.boot.on) if gui.Enabled~=show then gui.Enabled=show end
            if show then title.Text="NIGHT OWL FREIGHT" local left=e.back-clock() if e.st=="off" then right.Text="ПОЛИЦИЯ ЕДЕТ" right.TextColor3=rgb(RED) elseif left<20 then right.Text="ВОДИТЕЛЬ ИДЁТ" right.TextColor3=rgb(RED) else right.Text="ВОДИТЕЛЬ В КАФЕ" right.TextColor3=rgb(GREEN) end
                local B=G.burglar low.Text=hands and "НЕСИТЕ ЯЩИК К СВОЕЙ МАШИНЕ" or "ЯЩИКОВ В КУЗОВЕ "..(e.left or 0).."   •   В БАГАЖНИКЕ "..(B and B.boot_ or 0).." ИЗ 8" end
        end
        -- in the trailer the camera stays between its walls
        if inside and not street.scripted and not G.scene then local cam=workspace.CurrentCamera local head=at+V(0,1.6,0) local d=cam.CFrame.Position-head if d.Magnitude>1 then rp.FilterDescendantsInstances={inside.m} local hit=workspace:Raycast(head,d,rp) if hit then cam.CFrame=CFrame.new(head+d.Unit*max(.6,hit.Distance-.45))*cam.CFrame.Rotation end end end
    end
    G.cargo=K return K
end
return Cargo
