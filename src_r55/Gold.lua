-- R105. THE GOLDEN CONVOY: every quarter of an hour an armoured truck full of gold drives through the whole city, for everybody at once.
-- Some rob it together, others bring it home: the squad and whoever is not wanted. The way is one line (Gold.path) that every device
-- knows; the server only says when the truck started, how fast it goes and how much of its armour is left.
local Gold={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,ceil,min,max,clamp,abs,sqrt=math.floor,math.ceil,math.min,math.max,math.clamp,math.abs,math.sqrt
Gold.EVERY,Gold.SHIFT=900,600 -- the events of module Trade begin at 0 and 1800, last 600: the gold comes in between
Gold.WARN=60 -- the city is told so long before
Gold.SPEED=44
Gold.OPEN=75 -- seconds the open truck stands there
Gold.BAR=4500 -- dollars, one bar
Gold.GUARD=2600 -- for a citizen who saw it home
Gold.SQUAD=6500 -- for an officer
Gold.NEAR=240
Gold.LINES={{text="ЗОЛОТО",y=0,h=.6,color=Color3.fromRGB(58,40,8)},{text="РЕЗЕРВ ГОРОДА",y=.66,h=.3,font=Enum.Font.GothamBold,color=Color3.fromRGB(74,52,12)}}
-- the corners of the way, from the zero point of the city: Third Avenue, Rockefeller Plaza, Sixth Avenue, the bridge, the airport
Gold.WAY={{1840,4080},{1840,1100},{-640,1100},{-640,2600},{4600,2600},{4600,3180}}
local LANE,ROUND=9,34
-- the line of the right lane with round corners, a point every four studs
do
    local w=Gold.WAY local pts={} local function push(x,z) local q=pts[#pts] if not q or (q[1]-x)^2+(q[2]-z)^2>.01 then pts[#pts+1]={x,z} end end
    local dir={} for i=1,#w-1 do local dx,dz=w[i+1][1]-w[i][1],w[i+1][2]-w[i][2] local l=sqrt(dx*dx+dz*dz) dir[i]={dx/l,dz/l} end
    local function side(i,x,z) return x-dir[i][2]*LANE,z+dir[i][1]*LANE end -- right of the way
    local corner={} do local x,z=side(1,w[1][1],w[1][2]) corner[1]={x,z} end
    for i=2,#w-1 do local a,b=dir[i-1],dir[i] corner[i]={w[i][1]+(-a[2]-b[2])*LANE,w[i][2]+(a[1]+b[1])*LANE} end -- the streets meet at right angles
    do local n=#w local x,z=side(n-1,w[n][1],w[n][2]) corner[n]={x,z} end
    push(corner[1][1],corner[1][2])
    for i=2,#w-1 do local a,b,p=dir[i-1],dir[i],corner[i] local x0,z0,x1,z1=p[1]-a[1]*ROUND,p[2]-a[2]*ROUND,p[1]+b[1]*ROUND,p[2]+b[2]*ROUND for k=0,10 do local t=k/10 local u=1-t push(u*u*x0+2*u*t*p[1]+t*t*x1,u*u*z0+2*u*t*p[2]+t*t*z1) end end
    push(corner[#w][1],corner[#w][2]) local len={0} for i=2,#pts do len[i]=len[i-1]+sqrt((pts[i][1]-pts[i-1][1])^2+(pts[i][2]-pts[i-1][2])^2) end
    Gold.points,Gold.len,Gold.LENGTH=pts,len,len[#len]
end
function Gold.at(R,s) -- where the truck is after s studs
    s=clamp(s,0,Gold.LENGTH) local L,P=Gold.len,Gold.points local lo,hi=1,#L while hi-lo>1 do local m=floor((lo+hi)/2) if L[m]<=s then lo=m else hi=m end end
    local a,b=P[lo],P[hi] local t=(s-L[lo])/max(L[hi]-L[lo],1e-3) local x,z=R.origin+a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t local y,grade=0,0 if abs(z-2600)<40 then y,grade=R.viaduct(x) end
    -- the turn of the nose: between the pieces, so that it does not jump
    local c=P[min(hi+1,#P)] local ya,yb=math.atan2(b[1]-a[1],-(b[2]-a[2])),math.atan2(c[1]-b[1],-(c[2]-b[2])) if hi==#P then yb=ya end local l=L[hi]-L[lo] local k=l>30 and clamp((s-(L[hi]-15))/15,0,1) or t local d=(yb-ya+math.pi)%(2*math.pi)-math.pi local yaw=ya+d*k*.5 if hi>2 and not (l>30) then local z_=P[lo-1] if z_ then local y0=math.atan2(a[1]-z_[1],-(a[2]-z_[2])) local e=(ya-y0+math.pi)%(2*math.pi)-math.pi yaw=ya-e*(1-t)*.5+d*t*.5 end end
    return C(x,y,z)*A(0,-yaw,0)*A(math.atan(grade or 0),0,0),yaw
end
function Gold.next(t) -- seconds until the next one
    return Gold.EVERY-((t-Gold.SHIFT)%Gold.EVERY)
end
function Gold.read(s) local t={} for k,x in string.gmatch(s or "","(%w+)=([^;]+)") do t[k]=tonumber(x) or x end return t.t0 and t or nil end
function Gold.dist(g,t) return min(Gold.LENGTH,(g.s0 or 0)+max(0,t-g.t0)*(g.v or 0)) end
local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
-- ------------------------------------------------------------------------------------------------ server
-- c: R,store,players(),place(p) -> position,humanoid,pay(p,sum,why),stars(p),wanted(p,n,why),officer(p),xp(p,n),shoot(p,from,at,h),escape(p,sum,cf),event(p,kind),clock()
function Gold.server(c)
    local R=c.R local clock=c.clock or function() return workspace:GetServerTimeNow() end
    local S={n=0} local net local rnd=c.rnd or Random.new()
    local function tell(p,...) if net then net:FireClient(p,...) end end
    local function all(...) for _,p in ipairs(c.players()) do tell(p,...) end end
    local hull=Instance.new("Part") hull.Name="GoldHull" hull.Size=V(7.6,8.6,24) hull.Anchored=true hull.CanCollide=false hull.CanTouch=false hull.CastShadow=false hull.Transparency=1 hull.CFrame=C(0,-900,0) S.hull=hull
    local function show() local g=S.g workspace:SetAttribute("NYDGold",g and string.format("t0=%.3f;s0=%.2f;v=%.1f;hp=%.3f;st=%s;bars=%d;n=%d",g.t0,g.s0,g.v,max(0,g.hp/g.max),g.st,g.bars or 0,g.n) or nil) end S.show=show
    function S.start(t)
        S.n+=1 local people=#c.players() local life=min(52000,9000+5500*max(0,people-1)) S.g={n=S.n,t0=t,s0=0,v=Gold.SPEED,hp=life,max=life,st="ride",hits={},near={},ticks=0,foes={},fireAt=0} show() all("go") return S.g
    end
    function S.cf(t) return Gold.at(R,Gold.dist(S.g,t or clock())) end
    -- somebody hurts the truck: bullets, blasts, a car that rams it
    function S.hit(p,damage)
        local g=S.g if not g or g.st~="ride" or type(damage)~="number" or damage~=damage or damage<=0 then return false end if c.officer(p) then return false end
        local t=clock() if not g.hits[p] and (c.stars(p) or 0)<3 then c.wanted(p,3-(c.stars(p) or 0),"gold") end
        g.hits[p]=(g.hits[p] or 0)+damage g.foes[p]=t+11 g.hp-=damage
        if g.hp<=0 then S.open(t) return "open" end
        if not g.hot then g.hot=true g.s0=Gold.dist(g,t) g.t0=t g.v=Gold.SPEED*1.45 all("attack",p.DisplayName) show() elseif t-(g.shownAt or 0)>.4 then g.shownAt=t show() end return true
    end
    function S.open(t)
        local g=S.g g.s0=Gold.dist(g,t) g.t0=t g.v=0 g.hp=0 g.st="open" g.till=t+Gold.OPEN local n=0 for p in pairs(g.hits) do if p.Parent then n+=1 end end g.bars=clamp(n+1,2,8) g.got={} show() all("open",g.bars) return g.bars
    end
    function S.finish(t,why)
        local g=S.g if not g then return end g.st=why g.v=0 S.g=nil hull.CFrame=C(0,-900,0)
        if why=="safe" then local n=0 for p,k in pairs(g.near) do if p.Parent and not g.hits[p] and k>=g.ticks*.3 and k>=20 then n+=1 local o=c.officer(p) local sum=o and Gold.SQUAD or Gold.GUARD c.pay(p,sum,"gold") if o then c.xp(p,60) end if c.event then c.event(p,"gold") end tell(p,"saved",sum) end end all("safe",n) else all("over") end show() return g
    end
    -- a bar: stand at the open doors
    function S.take(p,t)
        local g=S.g if not g or g.st~="open" or g.bars<=0 or g.got[p] or c.officer(p) then return end local at,h=c.place(p) if not at or not h then g.reach=nil return end
        local rear=(S.cf(t)*C(0,3,15)).Position if (at-rear).Magnitude>9 then return end
        g.got[p]=true g.bars-=1 c.pay(p,Gold.BAR,"gold") if (c.stars(p) or 0)<4 then c.wanted(p,4-(c.stars(p) or 0),"gold") end tell(p,"bar",Gold.BAR,g.bars) all("took",p.DisplayName,g.bars) if c.escape then pcall(c.escape,p,Gold.BAR,S.cf(t)) end if c.event then c.event(p,"goldbar") end show() return Gold.BAR
    end
    local told
    function S.tick(t)
        t=t or clock() local left=Gold.next(t) local g=S.g
        if not g then
            if left<=Gold.WARN and told~=floor((t+left)/10) then told=floor((t+left)/10) S.due=t+left workspace:SetAttribute("NYDGoldAt",t+left) all("soon",ceil(left)) end
            if S.due and t>=S.due then S.due=nil workspace:SetAttribute("NYDGoldAt",nil) if #c.players()>0 then S.start(t) end end return
        end
        local cf=S.cf(t) hull.CFrame=cf*C(0,4.6,.4)
        if g.st=="ride" then
            g.ticks+=1 for _,p in ipairs(c.players()) do local at=c.place(p) if at and (at-cf.Position).Magnitude<Gold.NEAR then g.near[p]=(g.near[p] or 0)+1 end end
            -- the guards inside shoot back at whoever has hurt it
            if t>=g.fireAt then g.fireAt=t+.42 local best,bh,bp,bd for p,till in pairs(g.foes) do if till>t and p.Parent then local at,h=c.place(p) if at then local d=(at-cf.Position).Magnitude if d<150 and (not bd or d<bd) then best,bh,bp,bd=at,h,p,d end end end end if bp then pcall(c.shoot,bp,cf*V(0,8.8,-1),best,bh) end end
            if Gold.dist(g,t)>=Gold.LENGTH then S.finish(t,"safe") end
        elseif g.st=="open" then
            for _,p in ipairs(c.players()) do S.take(p,t) end if g.bars<=0 or t>=g.till then g.till=min(g.till,t+9) if t>=g.till or g.bars<=0 and t>=(g.emptyAt or t+8) then S.finish(t,"empty") elseif g.bars<=0 then g.emptyAt=g.emptyAt or t+8 end end
        end
    end
    function S.blast(p,pos,power) if S.g and S.g.st=="ride" and pos and (hull.Position-pos).Magnitude<19 then return S.hit(p,power) end end
    local rams=setmetatable({},{__mode="k"})
    function S.ram(p,power) -- the device of the driver has felt the blow
        local g=S.g if not g or type(power)~="number" or power~=power or p:GetAttribute("OnFoot") then return end local at=c.place(p) local t=clock() if not at or (at-hull.Position).Magnitude>34 or t-(rams[p] or 0)<.9 then return end rams[p]=t return S.hit(p,clamp(power,0,1.6)*520)
    end
    hull.Parent=workspace net=Instance.new("RemoteEvent") net.Name="GoldNet" net.Parent=c.store S.net=net net.OnServerEvent:Connect(function(p,op,a) if op=="ram" then S.ram(p,a) end end)
    if not c.still then task.spawn(function() while true do task.wait(.12) local ok,err=pcall(S.tick) if not ok then warn("[NYD] gold: "..tostring(err)) task.wait(5) end end end) end
    return S
end
-- ------------------------------------------------------------------------------------------------ client
-- c: G,R,player,street,store,scene,Chase,say(title,sub,sec,color),row(text),chime(),sound(start,len,vol,parent,loop),officer()
function Gold.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street local K={bodies={}} local net local X=R.origin
    local function now() return workspace:GetServerTimeNow() end
    local AMBER,RED,GREEN=0xFFD05A,0xFF7A5C,0x9BE36C
    function K.state() local s=workspace:GetAttribute("NYDGold") if s~=K.raw then K.raw=s K.g=Gold.read(s) end return K.g end
    local boxes={} for i=1,3 do boxes[i]={kind=0,extra=i==2 and 3 or 0,half=i==2 and 3.9 or nil,mass=i==2 and 14000 or 2600,cool=0,velocity=0,x=0,y=-900,z=0,yaw=0} end K.boxes=boxes
    local function solids(on) c.flow.convoy=on and boxes or nil end -- the street cars keep their distance
    local function clear() K.epoch=(K.epoch or 0)+1 for _,b in pairs(K.bodies) do if b.m then G.raze(b.m) end end K.bodies={} solids(false) if K.dust then K.dust:Destroy() K.dust=nil end end
    -- R119: one body after another and in small bites; all three in one frame cost 8 to 13 ms when the convoy came near
    local function build(i)
        local t0=os.clock() local function rest() if os.clock()-t0>.002 then task.wait() t0=os.clock() end return true end
        local m if i==2 then m=G.truck and G.truck("cash",0xD9A92F,Gold.LINES) else m=G.trafficModel3 and G.trafficModel3("gclass_t3",0x15181F,nil,nil,rest) end if not m then return end
        m.Name=i==2 and "GoldTruck" or "GoldGuard" for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false p.CanQuery=false p.CanTouch=false if i==2 and p.Name~="Glass" and p.Color==Color3.fromRGB(217,169,47) then p.Reflectance=.16 end end end
        local b={m=m} if i~=2 then b.bar=c.Chase.bar(m,"gclass_t3",m:GetPivot()) end m.Parent=c.scene return b
    end
    local GAP={-30,0,31}
    local function metres(d) return tostring(floor(d*.28+.5)).." м" end
    function K.goal(at)
        local g=K.state() if g then
            local p=Gold.at(R,Gold.dist(g,now())).Position+V(0,3,0) local d=(p-at).Magnitude if d>1500 and not K.want then return end local cop=c.officer()
            if g.st=="open" then if cop then return "КОНВОЙ ВСКРЫТ","ЗАДЕРЖИТЕ ГРАБИТЕЛЕЙ",metres(d),p,nil,RED end return "ЗАБЕРИТЕ СЛИТОК","СЗАДИ ГРУЗОВИКА, ОСТАЛОСЬ: "..(g.bars or 0),metres(d),p,nil,AMBER end
            return "ЗОЛОТОЙ КОНВОЙ",cop and "ДОВЕДИТЕ ДО АЭРОПОРТА: +"..cash(Gold.SQUAD) or "ГРАБЬТЕ ВМЕСТЕ ИЛИ ОХРАНЯЙТЕ",metres(d),p,g.hp,AMBER
        end
        local t=workspace:GetAttribute("NYDGoldAt") if t and t>now() then local p=Gold.at(R,0).Position return "ЗОЛОТОЙ КОНВОЙ","ВЫЕДЕТ ЧЕРЕЗ "..ceil(t-now()).." С",metres((p-at).Magnitude),p,nil,AMBER end
    end
    function K.pins(out) local g=K.state() local p if g then p=Gold.at(R,Gold.dist(g,now())).Position elseif workspace:GetAttribute("NYDGoldAt") then p=Gold.at(R,0).Position end if p then out[#out+1]={key="gold",icon="cash",color=AMBER,name="ЗОЛОТОЙ КОНВОЙ",x=p.X,z=p.Z} end end
    function K.line() local g=K.state() if g then return "ЗОЛОТОЙ КОНВОЙ УЖЕ В ГОРОДЕ",true end local s=Gold.next(now()) return "ЗОЛОТОЙ КОНВОЙ: через "..(s>60 and ceil(s/60).." мин" or ceil(s).." с"),false end
    local on={} K.words=on
    function on.soon(s) c.say("ЗОЛОТОЙ КОНВОЙ ЧЕРЕЗ "..s.." С",c.officer() and "СБОР НА ТРЕТЬЕЙ АВЕНЮ: ОХРАНЯЙТЕ ЕГО" or "ТРЕТЬЯ АВЕНЮ  •  СЛИТКИ ПО "..cash(Gold.BAR),6,AMBER) c.chime() end
    function on.go() c.say("ЗОЛОТОЙ КОНВОЙ ВЫЕХАЛ","ГРАБЬТЕ ВМЕСТЕ ИЛИ ДОВЕДИТЕ ДО АЭРОПОРТА",5,AMBER) c.chime() end
    function on.attack(who) if who~=player.DisplayName then c.row(who.." напал на золотой конвой") else c.say("ВЫ НАПАЛИ НА КОНВОЙ","БРОНЯ ТОЛСТАЯ: ЗОВИТЕ ДРУЗЕЙ",4,RED) end end
    function on.open(n) c.say("КОНВОЙ ВСКРЫТ!","СЛИТКОВ: "..n.."  •  ПОДОЙДИТЕ К ЗАДНИМ ДВЕРЯМ",5,AMBER) c.chime() end
    function on.bar(sum) c.say("СЛИТОК ВАШ","+"..cash(sum).."  •  ТЕПЕРЬ УХОДИТЕ",4,GREEN) c.chime() end
    function on.took(who,left) if who~=player.DisplayName then c.row(who.." забрал слиток, осталось "..left) end end
    function on.saved(sum) c.say("ЗОЛОТО ДОЕХАЛО","ЗА ОХРАНУ: +"..cash(sum),5,GREEN) c.chime() end
    function on.safe(n) if n==0 then c.row("Золотой конвой доехал до аэропорта") end end
    function on.over() end
    task.spawn(function() net=c.store:WaitForChild("GoldNet",120) if net then net.OnClientEvent:Connect(function(op,...) if on[op] then on[op](...) end end) end end)
    function K.tick(eye,dt)
        local g=K.state() if not g then if next(K.bodies) or K.solid then clear() K.solid=nil end return end
        local t=now() local s=Gold.dist(g,t) local cf=Gold.at(R,s) local d=(cf.Position-eye).Magnitude local moving=g.st=="ride"
        if not K.solid then K.solid=true solids(true) end
        for i,b in ipairs(boxes) do local f,yaw=Gold.at(R,s-GAP[i]) b.x,b.y,b.z,b.yaw,b.velocity=f.X,f.Y,f.Z,yaw,moving and s<Gold.LENGTH and g.v or 0 b.wreck=not moving b.out=nil end
        local v=c.car() if v and not v.tumble then
            for _,b in ipairs(boxes) do if b.px and (b.x-v.x)^2+(b.z-v.z)^2<44^2 and abs((v.y or 0)-b.y)<6 then local hit=c.D.contact(v,b,b.x-b.px-v.x+(K.vx or v.x),b.z-b.pz-v.z+(K.vz or v.z)) if hit then K.rammed(b,v.hit and v.hit.force or .3) end end end
            K.vx,K.vz=v.x,v.z else K.vx,K.vz=nil,nil end
        for _,b in ipairs(boxes) do b.px,b.pz=b.x,b.z end
        if d>1100 then if next(K.bodies) then K.epoch=(K.epoch or 0)+1 for _,b in pairs(K.bodies) do if b.m then G.raze(b.m) end end K.bodies={} end return end
        for i=1,3 do local b=K.bodies[i] if not b and not K.making then K.making=true local e=K.epoch task.spawn(function() local ok,made=pcall(build,i) K.making=nil if not ok then warn("[NYD] gold body: "..tostring(made)) elseif made then if e==K.epoch then K.bodies[i]=made else made.m:Destroy() end end end) end
            if b then local f=Gold.at(R,s-GAP[i]) b.m:PivotTo(f*C(0,.055,0)) if b.bar then local k=c.Chase.beat(t) if b.lit~=k then b.lit=k c.Chase.flash(b.bar,k) end end end end
        local truck=K.bodies[2] if truck and g.st=="open" and not K.dust then local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Transparency=1 p.Size=V(4,1,1) p.CFrame=cf*C(0,3,12) p.Parent=c.scene local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/sparkles_main.dds" e.Rate=26 e.Lifetime=NumberRange.new(.8,1.6) e.Speed=NumberRange.new(3,9) e.SpreadAngle=Vector2.new(60,60) e.LightEmission=.7 e.Color=ColorSequence.new(Color3.fromRGB(255,214,110)) e.Size=NumberSequence.new(.35) e.Parent=p local l=Instance.new("PointLight") l.Color=Color3.fromRGB(255,206,96) l.Range=26 l.Brightness=2.4 l.Parent=p K.dust=p elseif g.st~="open" and K.dust then K.dust:Destroy() K.dust=nil end
    end
    task.delay(48,function() local g,s=K.state(),Gold.next(now()) if not g and s>70 and not (G.story and G.story.playing) and not player:GetAttribute("Jail") then c.say("СКОРО: ЗОЛОТОЙ КОНВОЙ","ЧЕРЕЗ "..ceil(s/60).." МИН  •  СЛИТКИ ПО "..cash(Gold.BAR).." НА ВСЕХ",5,AMBER) end end) -- a reason to stay
    function K.rammed(b,force) if b==boxes[2] and net and (K.ramAt or 0)<os.clock() then K.ramAt=os.clock()+1 net:FireServer("ram",force) return true end end
    return K
end
return Gold
