-- R104. BLACKROCK: a prison on an island in the Hudson north of LUNA SHORE. Who is caught by a player of the squad (module Swat), or by
-- the patrol with four or five stars, serves a sentence here: seconds that work makes shorter, a tunnel under the sixth cell, and
-- friends who blow a hole into the wall from outside. The server counts and decides, the devices draw the island, the lights, the panel.
-- The block with its cells is baked (tools/rooms/blackrock.py), walls, towers and yard are plain parts of Jail.deck.
local Jail={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local pi,sin,cos,abs,min,max,floor,ceil=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.ceil
Jail.AT={-4230,240} -- the middle of the yard, from the zero point of the city
Jail.HALF={120,100} -- the walls stand so far from it
Jail.LAND={-4480,40,-3980,470}
Jail.BRIDGE=-4386 -- x of the bridge from LUNA SHORE
Jail.HIGH=26
Jail.BLOCK=C(-4230,0,166) -- where the baked block stands, its door looks into the yard (south)
Jail.DRAIN=C(-4300,3.4,66)*A(0,pi,0) -- where the tunnel ends
Jail.TERM={45,75,120,180,240} -- seconds by stars
Jail.COP=900 -- for an officer of the squad on duty
Jail.OPEN=75 -- seconds a hole in the wall stays open
Jail.CHARGE=2500
Jail.FUSE=8
Jail.GAP=14
Jail.WORK={press={"Штамповать номера","Пресс",7,35},wash={"Загрузить стирку","Прачечная",7,30},shelf={"Разложить бельё","Склад",6,30}} -- action, place, seconds off, dollars
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
Jail.cash=cash
function Jail.clock(s) s=max(0,ceil(s)) return string.format("%d:%02d",floor(s/60),s%60) end
function Jail.bail(left,why) local cop=why=="cop" return max(cop and 25000 or 1500,ceil(left*(cop and 250 or 45)/100)*100) end -- R143: dearer; a quarter of an hour for an officer can be bought off too, for a fortune ($225,000 at the start)
function Jail.base(R) return C(R.origin,0,0)*Jail.BLOCK end
function Jail.side(R,k) return C(R.origin+Jail.AT[1]+k*Jail.HALF[1],0,Jail.AT[2]+8) end -- the middle of the weak piece in the west (-1) or east (1) wall
function Jail.outside(R,pos) local x,z=pos.X-R.origin-Jail.AT[1],pos.Z-Jail.AT[2] return abs(x)>Jail.HALF[1]+4 or abs(z)>Jail.HALF[2]+4 end
-- ------------------------------------------------------------------------------------------------ the plan of everything solid (as Luna.deck)
function Jail.deck(emit) -- kinds: Ground, Road, Wall, Rail, Tower
    local L,O,H=Jail.LAND,Jail.AT,Jail.HALF local x,z=O[1],O[2]
    emit("Ground",C((L[1]+L[3])/2,-4,(L[2]+L[4])/2),V(L[3]-L[1],8,L[4]-L[2]))
    emit("Road",C(Jail.BRIDGE,-1,(L[4]+862)/2-1),V(28,2,862-L[4]+6)) emit("Road",C(Jail.BRIDGE,-.95,880),V(28,2,40))
    for _,s in ipairs({-1,1}) do emit("Rail",C(Jail.BRIDGE+s*13.4,1.6,(L[4]+862)/2),V(1.2,3.4,862-L[4])) end
    -- the road round the walls
    local rx,rz=H[1]+36,H[2]+34
    emit("Road",C(x-rx,-.95,(z-rz-13+L[4]+2)/2),V(26,2,L[4]+2-(z-rz-13))) emit("Road",C(x+rx,-.95,z),V(26,2,rz*2+26)) emit("Road",C(x,-.955,z-rz),V(rx*2,2,26)) emit("Road",C(x,-.955,z+rz),V(rx*2,2,26))
    emit("Road",C(x,-.945,z+H[2]+12),V(30,2,24)) -- to the gate
    emit("Yard",C(x,-.94,z),V(H[1]*2-4,2,H[2]*2-4))
    -- the walls; the weak pieces are parts of the server
    local h=Jail.HIGH local g=Jail.GAP/2
    emit("Wall",C(x,h/2,z-H[2]),V(H[1]*2+4,h,4)) emit("Wall",C(x,h/2,z+H[2]),V(H[1]*2+4,h,4))
    for _,s in ipairs({-1,1}) do
        local a,b=z-H[2]+2,z+8-g emit("Wall",C(x+s*H[1],h/2,(a+b)/2),V(4,h,b-a)) a,b=z+8+g,z+H[2]-2 emit("Wall",C(x+s*H[1],h/2,(a+b)/2),V(4,h,b-a))
        emit("Wall",C(x+s*H[1],(h+15)/2,z+8),V(4,h-15,Jail.GAP)) emit("Core",C(x+s*H[1],7.5,z+8),V(4,15,Jail.GAP)) -- Core: only cars feel it
        for _,q in ipairs({-1,1}) do emit("Tower",C(x+s*(H[1]+4),17,z+q*(H[2]+4)),V(13,34,13)) end
    end
    emit("Rail",C(x+34,5,z+H[2]+22),V(12,10,9)) -- the hut at the gate
    emit("Core",C(x,11,166),V(85,22,37))
    for _,t in ipairs({{-66,30},{-50,30},{66,24},{52,34},{66,44}}) do emit("Rail",C(x+t[1],1.4,z+t[2]),V(8,2.8,3)) end
end
function Jail.towers(R) local t={} for _,s in ipairs({-1,1}) do for _,q in ipairs({-1,1}) do t[#t+1]=C(R.origin+Jail.AT[1]+s*(Jail.HALF[1]+4),34,Jail.AT[2]+q*(Jail.HALF[2]+4)) end end return t end
-- ------------------------------------------------------------------------------------------------ server
-- c: R,store,players(),profile,touch(p),rootOf(p),Economy,note(p,text),stars(p),setStars(p,n),Guards,stand(p,cf) on foot at a place,home(p),strip(p),arm(p),
-- car(p,id,pos,yaw),onEscape(p,by,left),event(p,kind),now
function Jail.server(c)
    local R=c.R local now=c.now or os.clock local rnd=c.rnd or Random.new() local X=R.origin
    local S={inn={},due={},wall={},tunnel={p=0},fled=setmetatable({},{__mode="k"}),last=setmetatable({},{__mode="k"})}
    local Rooms=require(c.store:WaitForChild("Rooms")) local net
    local function tell(p,...) if net then net:FireClient(p,...) end end
    local function all(...) for _,p in ipairs(c.players()) do tell(p,...) end end
    local function life(p) local pr=c.profile[p] if not pr then return end pr.life=type(pr.life)=="table" and pr.life or {} return pr.life end
    local base=Jail.base(R) local function mark(k) return Rooms.mark("jail_block",base,k) end S.mark=mark
    -- ---------- the place
    local model=Instance.new("Model") model.Name="NYDJail" S.model=model
    Jail.deck(function(kind,cf,size) if kind=="Core" then return end local p=Instance.new("Part") p.Name="JL_"..kind p.Size=size p.CFrame=C(X,0,0)*cf p.Anchored=true p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Parent=model end)
    local function spot(cf,name,action,object,o)
        local p=Instance.new("Part") p.Name=name p.Size=V(1,1,1) p.CFrame=cf p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Parent=model
        local q=Instance.new("ProximityPrompt") q.Name=name q.ActionText=action q.ObjectText=object q.MaxActivationDistance=o.reach or 9 q.HoldDuration=o.hold or .3 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=p return q,p
    end
    Rooms.raise("jail_block",base,{parent=model})
    local function at(p) local r,h=c.rootOf(p) if r and h and h.Health>0 then return r.Position,r,h end end
    local function near(p,pos,far) local q=at(p) return q and (q-pos).Magnitude<=far end
    function S.left(p) local q=S.inn[p] return q and max(0,q.till-now()) or 0 end
    local function sign(p) -- what his device shows
        local q=S.inn[p] local t=workspace:GetServerTimeNow()
        p:SetAttribute("Jail",q and t+S.left(p) or nil) p:SetAttribute("JailFor",q and q.total or nil) p:SetAttribute("JailWhy",q and q.why or nil)
    end
    local function keep(p) local l=life(p) if not l then return end local q=S.inn[p] l.jail=q and {s=ceil(S.left(p)),t=q.total,w=q.why} or nil c.touch(p) end
    -- ---------- in
    function S.sentence(p,sec,why,by) S.due[p]={s=sec,t=sec,w=why,by=by} local l=life(p) if l then l.jail={s=sec,t=sec,w=why} c.touch(p) end end -- the arrest itself follows (bust)
    function S.has(p) return S.inn[p]~=nil or S.due[p]~=nil end
    function S.arrive(p) -- true: he belongs here and not at home
        local l=life(p) local d=S.due[p] or l and type(l.jail)=="table" and l.jail or nil S.due[p]=nil
        if not d or type(d.s)~="number" or d.s<3 then if l and l.jail then l.jail=nil c.touch(p) end S.inn[p]=nil sign(p) return false end
        local t=type(d.t)=="number" and d.t or d.s
        S.inn[p]={till=now()+min(d.s,Jail.COP),total=max(t,d.s),why=d.w,by=d.by,since=now()}
        local cell=mark("cell"..(1+(p.UserId%5))) if not cell then return false end
        for _=1,3 do
            c.stand(p,cell*A(0,pi,0)) p:SetAttribute("Room","jail") p:SetAttribute("InStore",true)
            task.wait(.7) local q=at(p) if not p.Parent or q and q.Y>-100 then break end p:SetAttribute("OnFoot",false)
        end
        c.setStars(p,0) c.strip(p) sign(p) keep(p) S.dress(p,true) tell(p,"in",S.inn[p] and S.inn[p].total or t,d.w,d.by) return true
    end
    local function clear(p)
        S.inn[p]=nil sign(p) keep(p) p:SetAttribute("InStore",false) p:SetAttribute("Room",nil) S.dress(p,false)
    end
    function S.dress(p,on) if c.dress then pcall(c.dress,p,on) end end
    function S.release(p,how) -- the term is over, or bail is paid
        if not S.inn[p] then return end clear(p) c.arm(p) tell(p,"free",how) task.spawn(c.home,p) return true
    end
    -- ---------- the way out without leave
    function S.escaped(p,how,by)
        local q=S.inn[p] if not q then return end local left=S.left(p) clear(p) c.arm(p) c.setStars(p,q.why=="cop" and 5 or 4) S.fled[p]=now()
        all("escape",p.DisplayName,how,by and by.DisplayName) if c.event then c.event(p,"escape") end
        if by and by.Parent and by~=p then
            local sum=min(8000,1500+floor(left/10)*50) S.last[by]=S.last[by] or {} local seen=S.last[by][p.UserId] if not seen or now()-seen>600 then S.last[by][p.UserId]=now() c.Economy.add(by,sum,"escape") tell(by,"thanks",p.DisplayName,sum) if c.event then c.event(by,"rescue") end end
        end
        if S.guard then pcall(c.Guards.alarm,S.guard,p,26) end
        if c.onEscape then pcall(c.onEscape,p,by,left) end return true
    end
    -- ---------- work: every piece takes some seconds off, the same place twice in a row takes half
    function S.work(p,k)
        local q=S.inn[p] local w=Jail.WORK[k] if not q or not w or not near(p,mark(k).Position,13) then return end
        local t=now() if t-(q.workAt or -9)<1.9 then return end q.workAt=t
        local off=w[3]*(q.lastWork==k and .5 or 1) if q.why=="cop" then off*=1.25 end q.lastWork=k
        q.till-=off q.done=(q.done or 0)+1 c.Economy.add(p,w[4],"jail") sign(p) tell(p,"work",ceil(off),w[4]) if q.done%4==0 then keep(p) end return off
    end
    for k,w in pairs(Jail.WORK) do spot(mark(k),"JailWork_"..k,w[1],w[2],{reach=9,hold=2}).Triggered:Connect(function(p) S.work(p,k) end) end
    -- ---------- bail
    function S.pay(p)
        local q=S.inn[p] if not q then return end local sum=Jail.bail(S.left(p),q.why)
        if not sum then tell(p,"say","ЗА БОЙЦА ЗАЛОГ НЕ БЕРУТ","РАБОТА, ПОДКОП ИЛИ ДРУЗЬЯ СНАРУЖИ") return false end
        if not c.Economy.spend(p,sum,"bail") then tell(p,"say","НА ЗАЛОГ НУЖНО "..cash(sum),"РАБОТА СОКРАЩАЕТ СРОК") return false end
        S.release(p,"bail") return sum
    end
    spot(mark("bail"),"JailBail","Внести залог","Окно охраны",{reach=9,hold=.8}).Triggered:Connect(function(p) S.pay(p) end)
    -- ---------- the tunnel: dig while the warder is far
    local hole=mark("tunnel")
    local dig,digPart=spot(hole*C(0,2.2,0),"JailDig","Копать","Плитка в шестой камере",{reach=7,hold=2})
    function S.warder() local a=S.watch and S.watch.men and S.watch.men[1] if a and not a.dead and a.r and a.r.Parent then return a.r.Position end end
    function S.dig(p)
        local q=S.inn[p] if not q or not near(p,hole.Position+V(0,3,0),12) then return end
        local t=now() if t-(q.digAt or -9)<1.8 then return end q.digAt=t local T=S.tunnel
        if T.open then S.crawl(p) return "out" end
        local w=S.warder() if w and (w-hole.Position).Magnitude<25 then
            q.till+=12 q.total=max(q.total,S.left(p)) T.p=max(0,T.p-12) sign(p) tell(p,"caught",12) S.showTunnel() return "caught" end
        T.p=min(100,T.p+(q.why=="cop" and 4 or 7)) if T.p>=100 then T.open=t+60 for r in pairs(S.inn) do tell(r,"say","ПОДКОП ГОТОВ","ШЕСТАЯ КАМЕРА  •  МИНУТА, ПОКА НЕ НАШЛИ") end end
        tell(p,"dig",T.p) S.showTunnel() return T.p
    end
    function S.crawl(p) if not S.inn[p] then return end local out=C(X,0,0)*Jail.DRAIN S.escaped(p,"tunnel") c.stand(p,out) tell(p,"say","ВЫ НА СВОБОДЕ","СТАРАЯ МАШИНА У ТРУБЫ  •  УЕЗЖАЙТЕ ПО МОСТУ") end
    function S.showTunnel() local T=S.tunnel workspace:SetAttribute("NYDTunnel",T.open and 101 or floor(T.p)) dig.ActionText=T.open and "Уйти через подкоп" or "Копать" dig.ObjectText=T.open and "Подкоп готов" or T.p>0 and "Подкоп: "..floor(T.p).."%" or "Плитка в шестой камере" end
    dig.Triggered:Connect(function(p) S.dig(p) end)
    -- an old car at the drain for whoever has just crawled out
    local carAt=C(X,0,0)*Jail.DRAIN*C(9,0,-7) S.carAt=carAt
    spot(carAt,"JailCar","Завести","Брошенная машина",{reach=10,hold=.8}).Triggered:Connect(function(p) S.drive(p) end)
    function S.drive(p) if S.inn[p] or not S.fled[p] or now()-S.fled[p]>240 or S.fled[p]==S.used then c.note(p,"ОНА ЗАВОДИТСЯ ТОЛЬКО У БЕГЛЕЦОВ") return end if c.car then S.used=S.fled[p] return c.car(p,"street_sialia",V(X-4300,.1,Jail.AT[2]-134),-pi/2) end end
    -- ---------- the wall: a friend outside, a charge, eight seconds, a hole
    for n,k in ipairs({-1,1}) do
        local f=Jail.side(R,k) local w={f=f,k=k,name=k<0 and "ЗАПАДНАЯ СТЕНА" or "ВОСТОЧНАЯ СТЕНА",ready=0} S.wall[n]=w
        w.part=Instance.new("Part") w.part.Name="JailWeak"..n w.part.Size=V(3.6,15,Jail.GAP) w.part.CFrame=f*C(0,7.5,0) w.part.Anchored=true w.part.Color=rgb(0x9A958A) w.part.Material=M.Concrete w.part.TopSurface=Enum.SurfaceType.Smooth w.part.BottomSurface=Enum.SurfaceType.Smooth w.part.Parent=model
        w.prompt=spot(f*C(k*4,3.4,0),"JailCharge"..n,"Заложить заряд  •  "..cash(Jail.CHARGE),"Трещина в стене",{reach=11,hold=2.5}) w.prompt.Triggered:Connect(function(p) S.charge(p,n) end)
    end
    local function inside() local n=0 for p in pairs(S.inn) do if p.Parent then n+=1 end end return n end S.count=inside
    function S.charge(p,n)
        local w=S.wall[n] local t=now() if not w or S.inn[p] or not near(p,(w.f*C(w.k*4,3,0)).Position,18) then return end
        if p:GetAttribute("Swat") then c.note(p,"ВЫ НА СЛУЖБЕ") return "duty" end
        if w.open or w.fuse then return "busy" end
        if inside()==0 then c.note(p,"ВНУТРИ НИКОГО: СПАСАТЬ НЕКОГО") return "empty" end
        if t<w.ready then c.note(p,"СТЕНУ ТОЛЬКО ЧТО ЗАДЕЛАЛИ  •  ДРУГАЯ СТОРОНА ИЛИ "..ceil(w.ready-t).." С") return "wait" end
        if not c.Economy.spend(p,Jail.CHARGE,"escape") then c.note(p,"ЗАРЯД СТОИТ "..cash(Jail.CHARGE)) return "cash" end
        w.fuse=t+Jail.FUSE w.by=p w.prompt.Enabled=false w.part:SetAttribute("Fuse",workspace:GetServerTimeNow()+Jail.FUSE)
        for r in pairs(S.inn) do tell(r,"rescue",p.DisplayName,w.name,Jail.FUSE) end tell(p,"say","ЗАРЯД ЗАЛОЖЕН","ОТОЙДИТЕ: "..Jail.FUSE.." СЕКУНД") return true
    end
    function S.burst(w)
        w.fuse=nil w.open=now()+Jail.OPEN w.part:SetAttribute("Fuse",nil) w.part.CanCollide=false w.part.CanQuery=false w.part.Transparency=1
        local p=w.by if p and p.Parent then if c.stars(p)<3 then c.setStars(p,3) end if S.guard then pcall(c.Guards.alarm,S.guard,p,30) end end
        workspace:SetAttribute("NYDJailAlarm",workspace:GetServerTimeNow()+Jail.OPEN) all("boom",w.f.Position,w.name,p and p.DisplayName) if c.onBreach then pcall(c.onBreach,p,w) end
    end
    function S.mend(w) w.open=nil w.ready=now()+120 w.part.CanCollide=true w.part.CanQuery=true w.part.Transparency=0 w.prompt.Enabled=true end
    -- ---------- a call to friends
    function S.call(p)
        local q=S.inn[p] if not q then return end local t=now() if t-(q.callAt or -99)<45 then tell(p,"say","ДРУЗЬЯ УЖЕ ЗНАЮТ","ПОВТОРИТЬ МОЖНО ЧЕРЕЗ "..ceil(45-t+q.callAt).." С") return false end q.callAt=t
        local n=0 for _,o in ipairs(c.players()) do if o~=p and not S.inn[o] and not o:GetAttribute("Swat") then n+=1 tell(o,"help",p.DisplayName,p.UserId,min(8000,1500+floor(S.left(p)/10)*50)) end end
        tell(p,"say",n>0 and "ДРУЗЬЯ ПОЛУЧИЛИ ЗОВ" or "СЕЙЧАС В ГОРОДЕ НИКОГО",n>0 and "ДЕРЖИТЕСЬ БЛИЖЕ К СТЕНАМ ДВОРА" or "РАБОТА, ЗАЛОГ ИЛИ ПОДКОП") return n
    end
    function S.net(p,op) if op=="bail" then return S.pay(p) elseif op=="call" then return S.call(p) end end
    -- ---------- every half second
    local rounds={V(-30,3.4,4.6),V(-4,3.4,-2.2),V(19,3.4,-3.4),V(33,3.4,6),V(8,3.4,9),V(-20,3.4,7)} local leg=1
    function S.tick()
        local t=now()
        for p,q in pairs(S.inn) do
            if not p.Parent then S.inn[p]=nil
            else
                local pos,r=at(p)
                if pos and not r.Anchored and p:GetAttribute("OnFoot") and t-q.since>3 then
                    local off=(pos-(C(X,0,0)*C(Jail.AT[1],3,Jail.AT[2])).Position).Magnitude
                    if off>900 or pos.Y<-14 then c.stand(p,mark("cell1")*A(0,pi,0)) p:SetAttribute("Room","jail") p:SetAttribute("InStore",true)
                    elseif Jail.outside(R,pos) then
                        local by for _,w in ipairs(S.wall) do if w.open and (pos-w.f.Position).Magnitude<60 then by=w.by end end S.escaped(p,by and "wall" or "roof",by) continue end
                end
                if t>=q.till then S.release(p,"time") elseif t-(q.keptAt or q.since)>20 then q.keptAt=t keep(p) end
            end
        end
        for _,w in ipairs(S.wall) do if w.fuse and t>=w.fuse then S.burst(w) elseif w.open and t>=w.open then S.mend(w) end end
        local T=S.tunnel if T.open and t>=T.open then T.open=nil T.p=0 S.showTunnel() elseif T.p>0 and inside()==0 then T.p=0 S.showTunnel() end
        -- who got away and lost the police is free for good
        for p,since in pairs(S.fled) do if not p.Parent or S.inn[p] or t-since>900 then S.fled[p]=nil elseif t-since>8 and c.stars(p)==0 then S.fled[p]=nil c.Economy.add(p,3000,"escape") tell(p,"clean",3000) end end
        -- the warder walks his round
        local a=S.watch and S.watch.men and S.watch.men[1] if a and a.r and a.r.Parent then local g=(base*C(rounds[leg])) if ((a.r.Position-g.Position)*V(1,0,1)).Magnitude<3.4 or t-(S.legAt or t)>14 then leg=leg%#rounds+1 S.legAt=t end S.legAt=S.legAt or t a.post=base*C(rounds[leg]) end
    end
    function S.gone(p) S.inn[p]=nil S.due[p]=nil S.fled[p]=nil end
    if c.Guards then
        S.watch=c.Guards.group({at=base.Position,posts={{cf=base*C(rounds[1]),gun="pistol"}},reach=60,hear=0,cap=4,stars=0,near=260,tag="BLACKROCK",look="guard"})
        local posts={} for i,f in ipairs(Jail.towers(R)) do posts[i]={cf=f*C(0,3.4,0)*A(0,0,0),gun="rifle"} end S.guard=c.Guards.group({at=C(X+Jail.AT[1],0,Jail.AT[2]).Position,posts=posts,reach=2,hear=0,cap=4,stars=0,near=420,sight=230,tag="BLACKROCK",look="swat"})
    end
    model.Parent=workspace S.showTunnel()
    net=Instance.new("RemoteEvent") net.Name="JailNet" net.Parent=c.store S.remote=net
    net.OnServerEvent:Connect(function(p,op) if type(op)=="string" then S.net(p,op) end end)
    if not c.still then task.spawn(function() while true do task.wait(.5) local ok,err=pcall(S.tick) if not ok then warn("[NYD] jail: "..tostring(err)) task.wait(3) end end end) end
    return S
end
-- ------------------------------------------------------------------------------------------------ client
-- c: G,R,player,street,store,say(title,sub,sec,color),chime(),sound(start,len,vol,parent,loop),go(place),ask(o,done)
function Jail.client(c)
    local G,R,player=c.G,c.R,c.player local X=R.origin local O=C(X,0,0) local K={}
    local top=Instance.new("Folder") top.Name="NYDJailLook" top.Parent=workspace K.top=top
    local function part(parent,cf,size,color,material,o)
        local p=Instance.new(o and o.wedge and "WedgePart" or "Part") p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=o~=nil and o.shadow==true p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
        p.Size=size p.CFrame=cf p.Color=rgb(color) p.Material=material or M.SmoothPlastic if o then if o.shape then p.Shape=o.shape end if o.alpha then p.Transparency=o.alpha end if o.name then p.Name=o.name end end p.Parent=parent return p
    end
    local function words(p,face,text,color,ppu) local g=Instance.new("SurfaceGui") g.Face=face g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=ppu or 20 g.LightInfluence=.7 g.MaxDistance=700 g.Parent=p local l=Instance.new("TextLabel") l.BackgroundTransparency=1 l.Size=UDim2.fromScale(1,1) l.Font=Enum.Font.GothamBlack l.TextScaled=true l.TextColor3=rgb(color) l.Text=text l.Parent=g return l end
    -- ===== the ground and the walls: solid for cars at once, drawn at once
    local snow=G.winter
    local LOOK={Ground={snow and 0xD3DAE1 or 0x6C7364,snow and M.Snow or M.Slate},Road={0x3C4045,M.Asphalt},Yard={0x85867F,M.Concrete},Wall={0x9A978C,M.Concrete},Rail={0x8D8F8C,M.Concrete},Tower={0x8B8A82,M.Concrete}}
    Jail.deck(function(kind,cf,size)
        local w=O*cf local q=LOOK[kind] local flat=kind=="Ground" or kind=="Road" or kind=="Yard"
        R.space.add(w,size,q and flat and q[2] or M.Concrete,nil,nil,not flat) if not q or kind=="Rail" and size.Y<=2.8 then return end
        part(top,w,size,q[1],q[2],{shadow=kind=="Wall" or kind=="Tower"}).Name="JL_"..kind
    end)
    local x0,z0,hx,hz,H=Jail.AT[1],Jail.AT[2],Jail.HALF[1],Jail.HALF[2],Jail.HIGH
    -- a dark foot and a pale edge on the walls, posts with wire
    for _,s in ipairs({-1,1}) do
        part(top,O*C(x0,2,z0+s*(hz+2.1)),V(hx*2+4,4,.3),0x6F6D65,M.Concrete) part(top,O*C(x0,H+.3,z0+s*hz),V(hx*2+5,.6,5),0x7C7A71,M.Concrete)
        part(top,O*C(x0+s*(hx+2.1),2,z0-(hz-1+8-hz)/2-hz/2+1),V(.3,4,hz+8-Jail.GAP/2),0x6F6D65,M.Concrete) part(top,O*C(x0+s*hx,H+.3,z0),V(5,.6,hz*2+5),0x7C7A71,M.Concrete)
    end
    for i=-5,5 do for _,s in ipairs({-1,1}) do if s<0 or abs(i)>1 then part(top,O*C(x0+i*21.5,H/2,z0+s*(hz+2.3)),V(2.6,H,.9),0x88857A,M.Concrete) end part(top,O*C(x0+i*21.5,H/2,z0+s*(hz-2.3)),V(2.6,H,.9),0x88857A,M.Concrete) end end -- ribs of the walls
    for _,i in ipairs({-4,-3,-2,-1,2,3,4}) do for _,s in ipairs({-1,1}) do for _,q in ipairs({-1,1}) do part(top,O*C(x0+s*(hx+q*2.3),H/2,z0+i*21.5),V(.9,H,2.6),0x88857A,M.Concrete) end end end
    for x=Jail.LAND[4]+16,846,40 do part(top,O*C(Jail.BRIDGE,.04,x),V(.5,.05,18),0xF5C265) end -- the middle line of the bridge
    for z=Jail.LAND[4]+30,840,74 do for _,s in ipairs({-1,1}) do part(top,O*C(Jail.BRIDGE+s*13.4,-11,z),V(4,20,5),0x74797C,M.Concrete) part(top,O*C(Jail.BRIDGE+s*14.6,8,z),V(.5,16,.5),0x2F3338,M.Metal) local l=part(top,O*C(Jail.BRIDGE+s*13,16,z),V(3.4,.3,.9),0xFFE3A8,M.Neon) if s==1 then local q=Instance.new("PointLight") q.Color=rgb(0xFFDFA6) q.Range=30 q.Brightness=1 q.Shadows=false q.Enabled=false q.Parent=l game:GetService("CollectionService"):AddTag(q,"NYDNight") end end end
    -- the gate: two steel wings in the south wall, the name over it
    local gate=O*C(x0,0,z0+hz+2.1) part(top,gate*C(0,8,.1),V(26,16,.6),0x4A4F55,M.DiamondPlate) part(top,gate*C(0,8,.5),V(.3,16,.2),0x15171A) for _,s in ipairs({-1,1}) do part(top,gate*C(s*13.8,9,.4),V(1.8,18,1.4),0x35393E,M.Metal) for i=0,3 do part(top,gate*C(s*6.5,2.5+i*3.6,.5),V(11.6,.4,.3),0x33373C,M.Metal) end end
    local board=part(top,gate*C(0,21,.6),V(52,6,.7),0x15181C,M.Metal) words(board,Enum.NormalId.Back,"BLACKROCK",0xEFE8D6)
    part(top,O*C(x0+34,5,z0+hz+22),V(12.1,10.1,9.1),0x59616A,M.Concrete) part(top,O*C(x0+34,6.4,z0+hz+26.6),V(9,3.6,.3),0x9CC7D4,M.Glass,{alpha=.35}) part(top,O*C(x0+34,10.4,z0+hz+22),V(14,.8,11),0x33383E,M.Metal)
    -- the far picture of the block, while its model is not needed
    local far=Instance.new("Folder") far.Name="Far" K.far=far part(far,O*Jail.BLOCK*C(0,10.6,0),V(84,21.6,36),0x74787C,M.Concrete) for i=-4,4 do if i~=0 then part(far,O*Jail.BLOCK*C(i*9,14.6,18.05),V(1.8,5,.3),0x0D1216) end end
    -- ===== near by: towers, wire, yard, stones at the water
    local near local beams={}
    local function build()
        near=Instance.new("Folder") near.Name="Near" near.Parent=top K.near=near local q=G.quality or 2
        for i,f in ipairs(Jail.towers(R)) do
            part(near,f*C(0,.4,0),V(17,.8,17),0x4B5056,M.Metal) for _,a in ipairs({{0,-7.6,15.4,.3},{0,7.6,15.4,.3},{-7.6,0,.3,15.4},{7.6,0,.3,15.4}}) do part(near,f*C(a[1],3.6,a[2]),V(a[3],.25,a[4]),0x2F3338,M.Metal) part(near,f*C(a[1],2.2,a[2]),V(a[3],.25,a[4]),0x2F3338,M.Metal) end
            for _,a in ipairs({{-1,-1},{1,-1},{-1,1},{1,1}}) do part(near,f*C(a[1]*7.4,5.4,a[2]*7.4),V(.7,10,.7),0x2F3338,M.Metal) end part(near,f*C(0,10.8,0),V(19,.9,19),0x3A3F45,M.Metal) part(near,f*C(0,12,0),V(9,1.6,9),0x33373C,M.Metal)
        end
        local n=q>=3 and 9 or 14 -- the wire: posts that lean out, three lines
        for _,s in ipairs({-1,1}) do
            for x=-hx+6,hx-6,n do part(near,O*C(x0+x,H+1.9,z0+s*hz)*A(s*.42,0,0),V(.25,3.4,.25),0x3A3E42,M.Metal) end for z=-hz+6,hz-6,n do part(near,O*C(x0+s*hx,H+1.9,z0+z)*A(0,0,-s*.42),V(.25,3.4,.25),0x3A3E42,M.Metal) end
            for k=0,2 do local up,off=H+1.2+k*.95,s*(.2+k*.42) part(near,O*C(x0,up,z0+s*hz+off),V(hx*2,.09,.09),0xB9BEC2,M.Metal) part(near,O*C(x0+s*hx+off,up,z0),V(.09,.09,hz*2),0xB9BEC2,M.Metal) end
            if q>=2 then for z=-hz+4,hz-4,q>=3 and 5 or 9 do part(near,O*C(x0+s*(hx+.5),H+2.4,z0+z)*A(0,pi/2,0),V(.16,2.6,2.6),0xAEB4B8,M.Metal,{shape=Enum.PartType.Cylinder,alpha=.55}) end end
        end
        -- the yard: a ball court, benches with weights, tables, lamps on poles
        local y=O*C(x0,.06,z0) local court=y*C(-72,0,4) part(near,court,V(56,.06,64),0x5B6E63,M.Concrete) for _,a in ipairs({{0,-31.7,56,.4},{0,31.7,56,.4},{-27.8,0,.4,64},{27.8,0,.4,64},{0,0,56,.4}}) do part(near,court*C(a[1],.05,a[2]),V(a[3],.04,a[4]),0xE8E6DC) end
        for _,s in ipairs({-1,1}) do local h=court*C(0,0,s*29)*A(0,s>0 and pi or 0,0) part(near,h*C(0,5.5,-1),V(.5,11,.5),0x2F3338,M.Metal) part(near,h*C(0,10.6,0),V(7,4.6,.3),0xECEBE4) part(near,h*C(0,9.6,.2),V(2.6,1.9,.1),0xC23A2A,nil,{alpha=.2}) local r=part(near,h*C(0,8.9,1.5)*A(0,0,pi/2),V(.14,2.4,2.4),0xD8571F,M.Metal,{shape=Enum.PartType.Cylinder,alpha=.35}) r.Name="Hoop" end
        for _,t in ipairs({{-66,30},{-50,30},{66,24},{52,34},{66,44}}) do local b=O*C(x0+t[1],0,z0+t[2]) part(near,b*C(0,2.6,0),V(8,.4,3),0x7D6A55,M.WoodPlanks,{shadow=true}) for _,s in ipairs({-1,1}) do part(near,b*C(s*3,1.2,0),V(.4,2.4,2.4),0x3A3E42,M.Metal) part(near,b*C(0,1.5,s*2.9),V(8,.3,1.1),0x7D6A55,M.WoodPlanks) end end
        for i=0,2 do local b=y*C(48+i*14,0,-16) part(near,b*C(0,1.7,0),V(1.6,.5,5.4),0x20242A,M.Fabric) for _,s in ipairs({-1,1}) do part(near,b*C(s*1.5,2.6,-1.9),V(.3,5.2,.3),0x3A3E42,M.Metal) end part(near,b*C(0,5,-1.9)*A(0,0,0),V(9,.22,.22),0xB9BEC2,M.Metal) for _,s in ipairs({-1,1}) do part(near,b*C(s*3.7,5,-1.9),V(.7,2.6,2.6),0x17191C,M.Metal,{shape=Enum.PartType.Cylinder}) end end
        for _,t in ipairs({{-100,76},{100,76},{-100,-20},{100,-20}}) do local f=y*C(t[1],0,t[2]) part(near,f*C(0,14,0),V(.7,28,.7),0x3A3E42,M.Metal) local l=part(near,f*C(-t[1]/40,28,-t[2]/60),V(4,.8,2),0xF6F1DE,M.Neon) if q>=2 then local s=Instance.new("PointLight") s.Color=rgb(0xF3EBD0) s.Range=52 s.Brightness=1.2 s.Shadows=false s.Enabled=false s.Parent=l game:GetService("CollectionService"):AddTag(s,"NYDNight") end end
        -- cracks: here the wall is weak
        for _,k in ipairs({-1,1}) do local f=Jail.side(R,k) for _,s in ipairs({-1,1}) do for i,a in ipairs({{0,3,5,.2},{1.1,6.2,4.2,-.5},{-1.3,6.6,4,.6},{.4,9.6,3.4,.1},{2.6,8.8,2.6,-1},{-2.8,4,2.4,1.1}}) do local w=part(near,f*C(s*1.84,a[2],a[1])*A(a[4],0,0),V(.05,a[3],.16),0x2E2C28) w.Name="Crack"..(k<0 and 1 or 2) end end
            part(near,f*C(k*2.05,2,0),V(.1,3.4,8),0xC8BFA6,M.Concrete,{alpha=.75}).Name="Crack"..(k<0 and 1 or 2) end
        -- stones at the shore
        local rnd=Random.new(7) local L=Jail.LAND for i=1,q>=3 and 84 or q==2 and 46 or 24 do local side=i%4 local a=rnd:NextNumber() local x=side==0 and L[1] or side==1 and L[3] or L[1]+(L[3]-L[1])*a local z=side==2 and L[2] or side==3 and L[4] or L[2]+(L[4]-L[2])*a
            if not (side==3 and abs(x-Jail.BRIDGE)<26) and not (side==2 and abs(x+4300)<22) then local s=rnd:NextNumber(12,30) local h=s*rnd:NextNumber(.34,.5) part(near,O*C(x,rnd:NextNumber(.6,2.6)-h/2,z)*A(rnd:NextNumber(-.3,.3),rnd:NextNumber()*6,rnd:NextNumber(-.3,.3)),V(s,h,s*rnd:NextNumber(.55,.9)),snow and i%3==0 and 0xC9D1D8 or ({0x5E625F,0x6B6E68,0x525652})[i%3+1],M.Slate) end end
        -- the drain and the old car beside it
        local d=O*Jail.DRAIN part(near,d*C(0,-.6,4.6)*A(0,pi/2,0),V(10,7,7),0x6E6C64,M.Concrete,{shape=Enum.PartType.Cylinder}) part(near,d*C(0,-.6,-.5)*A(0,pi/2,0),V(.2,5.8,5.8),0x0E1012,nil,{shape=Enum.PartType.Cylinder})
        if G.trafficModel3 then local ok,m=pcall(G.trafficModel3,"sialia_t3",0x7A5A3C) if ok and m then m.Name="JailCarLook" m:PivotTo(O*C(-4309,.06,73)*A(0,pi/2,0)) m.Parent=near end end
        -- the searchlights
        for i,f in ipairs(Jail.towers(R)) do
            local lamp=part(near,f*C(0,13.4,0),V(3,3,3),0xFFF6DC,M.Neon,{shape=Enum.PartType.Ball}) local h=part(near,f*C(0,13.4,0),V(.2,.2,.2),0,nil,{alpha=1}) local a,b=Instance.new("Attachment"),Instance.new("Attachment") a.Parent=h b.Parent=h
            local r=Instance.new("Beam") r.Attachment0=a r.Attachment1=b r.Width0=2.4 r.Width1=26 r.FaceCamera=true r.LightEmission=1 r.LightInfluence=0 r.Segments=1 r.Color=ColorSequence.new(rgb(0xFFF3CF)) r.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(1,.93)}) r.Parent=h
            local pool=part(near,C(0,-50,0),V(.1,24,24),0xFFF3CF,M.Neon,{shape=Enum.PartType.Cylinder,alpha=.82}) beams[i]={lamp=lamp,h=h,b=b,r=r,pool=pool,f=f,i=i}
        end
    end
    -- ===== the panel of a prisoner
    local gui=Instance.new("ScreenGui") gui.Name="NYDJailUI" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=6 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui") K.gui=gui
    local function box(parent,x,y,w,h,color,alpha,round) local f=Instance.new("Frame") f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h) f.BackgroundColor3=rgb(color) f.BackgroundTransparency=alpha or 0 f.BorderSizePixel=0 f.Parent=parent if round then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,round) u.Parent=f end return f end
    local function label(parent,x,y,w,h,text,size,color,font,align) local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(x,y) t.Size=UDim2.fromOffset(w,h) t.Text=text t.TextSize=size t.Font=font or Enum.Font.GothamBold t.TextColor3=rgb(color) t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=parent return t end
    local function button(parent,x,y,w,h,text,color,ink,fn) local b=Instance.new("TextButton") b.Position=UDim2.fromOffset(x,y) b.Size=UDim2.fromOffset(w,h) b.BackgroundColor3=rgb(color) b.BorderSizePixel=0 b.AutoButtonColor=true b.Selectable=false b.Font=Enum.Font.GothamBlack b.TextSize=14 b.TextColor3=rgb(ink) b.Text=text b.Parent=parent local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,10) u.Parent=b b.Activated:Connect(fn) return b end
    local net local function send(op) if net then net:FireServer(op) end end
    local card=box(gui,0,0,372,118,0x0D1218,.08,14) card.Name="JailCard" card.AnchorPoint=Vector2.new(1,0) local scale=Instance.new("UIScale") scale.Parent=card
    box(card,0,0,6,118,0xE07A2C,0,3) local title=label(card,18,10,200,20,"BLACKROCK",16,0xF4F8FC,Enum.Font.GothamBlack) local time=label(card,222,6,134,30,"0:00",27,0xFFB03A,Enum.Font.GothamBlack,Enum.TextXAlignment.Right)
    local sub=label(card,18,33,338,18,"",13,0xA9BACB,Enum.Font.GothamMedium) box(card,18,58,336,5,0x2A3440,0,3) local fill=box(card,18,58,336,5,0xE07A2C,0,3)
    local bail=button(card,18,72,164,36,"ЗАЛОГ",0xFFB03A,0x14181F,function() local t=os.clock() if K.sure and t-K.sure<4 then K.sure=nil send("bail") else K.sure=t K.paint() end end) bail.Name="JailBail"
    local call=button(card,190,72,164,36,"ПОЗВАТЬ ДРУЗЕЙ",0x2B3645,0xF4F8FC,function() send("call") end) call.Name="JailCall"
    function K.left() local t=player:GetAttribute("Jail") return type(t)=="number" and max(0,t-workspace:GetServerTimeNow()) or nil end
    function K.paint()
        local left=K.left() local on=left~=nil if gui.Enabled~=on then gui.Enabled=on end if not on then return end
        local vp=workspace.CurrentCamera.ViewportSize local tall=vp.X<vp.Y local k=tall and math.clamp(vp.X/430,.7,1.1) or math.clamp(vp.Y/760,.58,1.12) scale.Scale=k card.Position=UDim2.new(1,-12,0,tall and 330 or vp.Y<500 and 43 or 26)
        local total,why=max(1,player:GetAttribute("JailFor") or 60),player:GetAttribute("JailWhy") time.Text=Jail.clock(left) fill.Size=UDim2.fromOffset(336*math.clamp(1-left/total,0,1),5)
        local dug=workspace:GetAttribute("NYDTunnel") or 0
        sub.Text=dug>100 and "ПОДКОП ОТКРЫТ: ШЕСТАЯ КАМЕРА" or K.word and os.clock()<K.word.t and K.word.s or why=="cop" and "Срок за бойца SWAT. Работа быстро его сокращает" or "Работа в мастерской сокращает срок"
        local sum=Jail.bail(left,why) bail.Text=not sum and "ЗАЛОГА НЕТ" or K.sure and os.clock()-K.sure<4 and "ТОЧНО?  "..cash(sum) or "ЗАЛОГ  "..cash(sum) bail.BackgroundColor3=rgb(sum and 0xFFB03A or 0x2B3645) bail.TextColor3=rgb(sum and 0x14181F or 0x8FA1B3)
    end
    local function word(s,sec) K.word={s=s,t=os.clock()+(sec or 3)} K.paint() end
    -- ===== what the server tells
    local on={}
    function on.say(a,b) c.say(a,b,4) end
    on["in"]=function(sec,why,by) c.say(why=="cop" and "СРОК ЗА БОЙЦА SWAT: "..Jail.clock(sec) or "ТЮРЬМА BLACKROCK: "..Jail.clock(sec),by and "ВАС ПРИВЁЗ "..tostring(by) or "РАБОТАЙТЕ, КОПАЙТЕ ИЛИ ЗОВИТЕ ДРУЗЕЙ",6,0xFF9A4A) end
    function on.free(how) c.say(how=="bail" and "ЗАЛОГ ВНЕСЁН" or "СРОК ОТБЫТ","ВЫ СВОБОДНЫ",4,0x9BE36C) c.chime() end
    function on.work(off,sum) word("−"..off.." с   и   +"..cash(sum)) end
    function on.dig(p) word("Подкоп: "..floor(p).."%.  Следите за охранником") end
    function on.caught(n) c.say("ОХРАННИК ЗАМЕТИЛ","К СРОКУ +"..n.." С  •  КОПАЙТЕ, КОГДА ОН ДАЛЕКО",3.4,0xFF7A5C) end
    function on.rescue(who,wall,sec) c.say("ВАС ВЫТАСКИВАЕТ "..tostring(who),wall.."  •  ВЗРЫВ ЧЕРЕЗ "..sec.." С",5,0x9BE36C) c.chime() end
    function on.boom(at,wall,who)
        if G.boom and G.boom.fire then pcall(G.boom.fire,at+V(0,6,0),17,{}) end local cam=workspace.CurrentCamera if cam and (cam.CFrame.Position-at).Magnitude<900 and c.sound then pcall(c.sound,1,8,.5,K.horn or top,false) end
        if K.left() then c.say(wall.." ОТКРЫТА","БЕГИТЕ: "..Jail.OPEN.." СЕКУНД",5,0x9BE36C) end
    end
    function on.escape(who,how,by) if who~=player.DisplayName then c.row("Побег из BLACKROCK: "..who..(by and "  •  помог "..by or "")) else c.say("ПОБЕГ!","ОТОРВИТЕСЬ ОТ ПОЛИЦИИ: +$3,000",5,0x9BE36C) c.chime() end end
    function on.thanks(who,sum) c.say("ВЫ ВЫТАЩИЛИ: "..who,"+"..cash(sum),4,0x9BE36C) c.chime() end
    function on.clean(sum) c.say("ВЫ НА СВОБОДЕ","+"..cash(sum).."  •  ВАС БОЛЬШЕ НЕ ИЩУТ",5,0x9BE36C) c.chime() end
    function on.help(who,uid,sum) K.friend={who=who,uid=uid,sum=sum,till=os.clock()+120} c.ask({name="JailHelp",title=who.." просит вытащить его",sub="Взорвите стену BLACKROCK: до "..cash(sum),yes="ПОМОЧЬ",no="НЕТ"},function(yes) if yes then c.go({kind="mark",icon="●",name="СТЕНА BLACKROCK",p=(Jail.side(R,-1)*C(-12,0,0)).Position}) c.say("ЗАРЯД СТОИТ "..cash(Jail.CHARGE),"ВСТАНЬТЕ У ТРЕЩИНЫ В СТЕНЕ СНАРУЖИ",5) end end) end
    K.on=on
    task.spawn(function() net=c.store:WaitForChild("JailNet",120) if net then net.OnClientEvent:Connect(function(op,...) if on[op] then on[op](...) end end) end end)
    -- the prisoner's friends see him on the map
    function K.pins(out) local n=0 for _,p in ipairs(game:GetService("Players"):GetPlayers()) do if p:GetAttribute("Jail") then n+=1 end end out[#out+1]={key="jail",icon="bank",color=n>0 and 0xE07A2C or 0x8D949C,name=n>0 and "BLACKROCK: "..n.." ВНУТРИ" or "BLACKROCK",x=X+x0,z=z0+hz} end
    -- ===== every frame: how far, the lights of the towers, the alarm
    local frame,slow=0,0 local block
    function K.tick(eye,dt)
        frame+=1 slow-=dt local dx,dz=eye.X-X-x0,eye.Z-z0 local far2=dx*dx+dz*dz
        if slow<=0 then slow=.25
            K.paint()
            if not near and far2<1500^2 then build() end if near then local s=far2<1700^2 if (near.Parent~=nil)~=s then near.Parent=s and top or nil end end
            block=block or workspace:FindFirstChild("NYDJail") and workspace.NYDJail:FindFirstChild("Room_jail_block") K.block=block
            if block then local s=far2<(K.shown and 820 or 700)^2 or player:GetAttribute("Jail")~=nil if s~=K.shown then K.shown=s block.Parent=s and workspace.NYDJail or nil far.Parent=not (s and block:GetAttribute("Baked")) and top or nil elseif s and far.Parent and block:GetAttribute("Baked") then far.Parent=nil end elseif not far.Parent then far.Parent=top end
            local jail=workspace:FindFirstChild("NYDJail") if jail and near then for n=1,2 do local w=jail:FindFirstChild("JailWeak"..n) local open=w~=nil and w.Transparency>.5 if K["open"..n]~=open then K["open"..n]=open for _,q in ipairs(near:GetChildren()) do if q.Name=="Crack"..n then q.Transparency=open and 1 or q.Size.Z>1 and .75 or 0 end end end
                local fuse=w and w:GetAttribute("Fuse") if fuse and far2<700^2 then local s_=max(0,fuse-workspace:GetServerTimeNow()) if K.beep~=ceil(s_*2) then K.beep=ceil(s_*2) local b=Instance.new("Sound") b.SoundId="rbxasset://sounds/electronicpingshort.wav" b.Volume=.7 b.RollOffMaxDistance=320 b.PlaybackSpeed=s_<3 and 1.5 or 1 b.PlayOnRemove=true b.Parent=w b:Destroy() end end end end
            local alarm=(workspace:GetAttribute("NYDJailAlarm") or 0)-workspace:GetServerTimeNow() local ring=alarm>0 and far2<1100^2
            if ring and not K.horn_ and c.sound then local h=part(top,O*C(x0,40,z0),V(1,1,1),0,nil,{alpha=1}) K.horn=h K.horn_=c.sound(1,8,.55,h,true) elseif not ring and K.horn_ then K.horn_:Destroy() K.horn_=nil K.horn:Destroy() K.horn=nil end K.red=alarm>0
            local hh=G.light and G.light.hour and G.light.hour() or 12 K.dark=hh>=17.4 or hh<6.6
        end
        if near and near.Parent and far2<1500^2 and (frame%2==0 or (G.quality or 2)>=3) then
            local now=workspace:GetServerTimeNow() local lit=K.dark or K.red
            for _,q in ipairs(beams) do
                local a=now*(K.red and .55 or .24)*(q.i%2==0 and 1 or -1)+q.i*1.7 local reach=K.red and 74 or 60
                local at=O*C(x0+cos(a)*reach*(q.i>2 and 1.2 or .9)+(q.i>2 and 22 or -22),.2,z0+sin(a*1.3)*reach*.9) local from=q.h.Position
                if q.r.Enabled~=lit then q.r.Enabled=lit q.pool.Transparency=lit and (K.dark and .82 or .93) or 1 end
                if lit then q.b.WorldPosition=at.Position q.pool.CFrame=at*C(0,.12,0)*A(0,0,pi/2) if q.red~=K.red then q.red=K.red local col=rgb(K.red and 0xFF6A4A or 0xFFF3CF) q.r.Color=ColorSequence.new(col) q.pool.Color=col end end
            end
        end
    end
    player:GetAttributeChangedSignal("Jail"):Connect(function() K.paint() end) K.paint()
    return K
end
return Jail
