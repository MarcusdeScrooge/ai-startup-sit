-- R157. GRAFFITI: what one comes to REDWATER for. Twelve big walls, on each of them a piece of the locals to begin with. Who holds the can for four
-- seconds paints it over: his colour, his piece, everybody sees it grow. Every wall of his pays by the minute as long as he plays, all twelve
-- at once make him the king of the quarter. Anybody may paint anything over; what is old the locals take back. A carriage of the elevated line can be
-- painted too, but only while the train stands: then it rides round with the piece for ten minutes, in REDWATER and in QUEENS.
-- The server decides who painted what (attributes of workspace: NYDWall1.. and NYDCar1..: "time;owner;colour;piece;name"), the devices draw.
local P={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,abs,min,max,floor,clamp=math.pi,math.abs,math.min,math.max,math.floor,math.clamp
P.TIME=3.8 -- how long a piece takes
P.PAY,P.RATE,P.CROWN,P.CAR=300,40,15000,1500 -- a wall painted, a wall for a minute, all walls, a carriage
P.AGAIN,P.REIGN,P.RIDE,P.OLD=480,1800,600,600 -- the same wall is paid again after, the crown after, how long a carriage stays painted, when the locals come back
P.COLORS={0xE8493F,0xF58A2C,0xF6CB3C,0x43C071,0x2DB9B4,0x4A90FF,0xA072FF,0xFF72B4} -- the same as those of the gangs
P.PIECES={{111986001396218,94025429259362},{81633468857909,100813706607183},{98232134747241,88188522185548},{97952612807813,74694580817407},{129288906544649,72577243828788},{114159140125903,118304284294745},{95438686134752,101358232933139}} -- fill (takes the colour), lines
P.HISS=108434273926359
-- x, z on the wall, where it looks, width of the piece
P.WALLS={{-4362,1164.5,-1,0,46},{-4362,1410,-1,0,46},{-4362,1540,-1,0,46},{-4362,1781,-1,0,46},{-4115,1164.5,1,0,46},{-4115,1410,1,0,46},{-4115,1540,1,0,46},{-4115,1781,1,0,46},
    {-3575,1527,1,0,38},{-3575,1794,1,0,38},{-2965.5,1794,1,0,38},{-2975,1510,0,-1,40}}
for i,w in ipairs(P.WALLS) do local at=V(w[1]+w[3]*.4,w[5]/4+3.2,w[2]+w[4]*.4) P.WALLS[i]={at=at,n=V(w[3],0,w[4]),w=w[5],h=w[5]/2,cf=CFrame.lookAt(at,at+V(w[3],0,w[4]))} end
-- the trains: 1, 2 those of REDWATER, 3 that of QUEENS. x of the middle, the stop it stands at (or nil), how long it will stand
local Red,Queens
local function lines() if not Red then Red=require(script.Parent:WaitForChild("Redwater")) Queens=require(script.Parent:WaitForChild("Queens")) end return Red,Queens end
function P.train(j,t)
    local R_,Q=lines() if j<3 then local x,_,st,left=R_.train(j,t) return x,st,st and left or 0 end
    local x=Q.train(t) local half=Q.RUN+Q.STAND local u=t%(2*half) local back=u>=half if back then u-=half end if u<=Q.RUN then return x,nil,0 end return x,back and 1 or 2,half-u
end
-- a side of carriage k (1, 2) of the train j when its middle is at x; s: -1 north, 1 south
function P.side(j,k,s,x) local R_,Q=lines() local y,z,off=R_.EL.y,0,28 if j<3 then z=R_.trackZ(j) else y,z,off=Q.EL.y+1.1,Q.EL.z,28.5 end return C(x+(k==1 and -off or off),y+6.9,z+s*4.95)*A(0,s>0 and pi or 0,0) end
-- where one stands to paint it: frame, train, stop
P.SPOTS={}
do local R_,Q=lines() for s,q in ipairs(R_.STATIONS) do for j=1,2 do P.SPOTS[#P.SPOTS+1]={cf=C(q.x+26,R_.EL.y+5.6,R_.EL.z+(j==1 and -13.6 or 13.6)),j=j,stop=s} end end
    for s,q in ipairs(Q.EL.stops) do for _,e in ipairs({-1,1}) do P.SPOTS[#P.SPOTS+1]={cf=C(q[1]+26,Q.EL.y+5.6,Q.EL.z+e*13.6),j=3,stop=s} end end end
P.CENTER=V(-3660,0,1475)
function P.pack(w) return string.format("%.2f;%d;%d;%d;%s",w.t,w.u,w.c,w.k,(tostring(w.n):gsub(";",","))) end
function P.read(a) if type(a)~="string" then return nil end local t,u,c,k,n=a:match("^([%-%d%.]+);(%-?%d+);(%d+);(%d+);(.*)$") if not t then return nil end return {t=tonumber(t),u=tonumber(u),c=clamp(tonumber(c),1,#P.COLORS),k=clamp(tonumber(k),1,#P.PIECES),n=n} end
function P.local_(i) return {t=0,u=0,c=(i*5)%#P.COLORS+1,k=(i*3)%#P.PIECES+1,n="МЕСТНЫЕ"} end
-- ================================================================================================ the server
-- c: R,store,players(),rootOf(p),life(p),touch(p),earn(p,sum,why),stars(p),setStars(p,n),officer(p),busy(p),event(p,kind),note(p,text)
function P.server(c)
    local X=c.R.origin local S={walls={},cars={},job={},paid={},king={},errors=0} local clock=c.now or function() return workspace:GetServerTimeNow() end local rnd=c.rnd or math.random
    local net=Instance.new("RemoteEvent") net.Name="SprayNet" net.Parent=c.store S.net=net local function tell(p,...) if c.tell then c.tell(p,...) else net:FireClient(p,...) end end
    local group=Instance.new("Folder") group.Name="NYDSpraySpots" group.Parent=workspace
    local function show(i) workspace:SetAttribute("NYDWall"..i,P.pack(S.walls[i])) end local function showCar(j) workspace:SetAttribute("NYDCar"..j,S.cars[j] and P.pack(S.cars[j]) or nil) end
    for i in ipairs(P.WALLS) do S.walls[i]=P.local_(i) show(i) end
    local function color(p) local g=p:GetAttribute("GangC") return type(g)=="number" and clamp(floor(g),1,#P.COLORS) or (p.UserId or 1)%#P.COLORS+1 end
    local function named(u) for _,p in ipairs(c.players()) do if p.UserId==u then return p end end end
    function S.count(u) local n=0 for _,w in ipairs(S.walls) do if w.u==u and not w.wet then n+=1 end end return n end
    local function fit(p) -- may he paint now
        local r,h=c.rootOf(p) if not r or not h or h.Health<=0 or p:GetAttribute("OnFoot")~=true or p:GetAttribute("InStore") or p:GetAttribute("InApartment") or p:GetAttribute("El") or S.job[p] or c.busy and c.busy(p) then return end
        if c.officer and c.officer(p) then c.note(p,"ВЫ НА СЛУЖБЕ: СТЕНЫ НЕ ДЛЯ ВАС") return end return r end
    local function fresh(p,old) local k=rnd(1,#P.PIECES-1) if old and k>=old then k+=1 end return {t=clock(),u=p.UserId or 0,c=color(p),k=k,n=p.DisplayName or p.Name,wet=true} end
    function S.paint(p,i)
        local w,q=S.walls[i],P.WALLS[i] if not w then return false end local r=fit(p) if not r then return false end if (r.Position-(V(X,0,0)+q.at)).Magnitude>40 then return false end
        if w.wet then c.note(p,"ЗДЕСЬ УЖЕ РИСУЮТ") return false end if w.u==p.UserId then c.note(p,"ЭТО УЖЕ ВАША РАБОТА") return false end
        local n=fresh(p,w.k) n.was=w S.walls[i]=n S.job[p]={wall=i,t=clock(),at=V(X,0,0)+q.at,reach=44} show(i) return true
    end
    function S.ride(p,j)
        local r=fit(p) if not r or not (j==1 or j==2 or j==3) then return false end local x,st,left=P.train(j,clock()) local y=P.side(j,1,1,x).Position
        if not st or abs(r.Position.X-X-x)>75 or abs(r.Position.Z-y.Z)>30 or abs(r.Position.Y-y.Y)>12 then c.note(p,"ПОЕЗД ЕЩЁ НЕ НА ПЛАТФОРМЕ") return false end if left<P.TIME+.4 then c.note(p,"НЕ УСПЕТЬ: ПОЕЗД УЖЕ ТРОГАЕТСЯ") return false end
        local w=S.cars[j] if w and w.wet then c.note(p,"ЗДЕСЬ УЖЕ РИСУЮТ") return false end if w and w.u==p.UserId and clock()-w.t<P.RIDE*.5 then c.note(p,"ЭТО УЖЕ ВАШ ВАГОН") return false end
        local n=fresh(p,w and w.k) n.was=w S.cars[j]=n S.job[p]={car=j,t=clock(),at=r.Position,reach=22} showCar(j) return true
    end
    local function due(p,key,wait) local L=S.paid[p.UserId] if not L then L={} S.paid[p.UserId]=L end if L[key] and clock()-L[key]<wait then return false end L[key]=clock() return true end
    local function done(p,job)
        local w=job.wall and S.walls[job.wall] or S.cars[job.car] w.wet=nil local was=w.was w.was=nil local pay=0 local l=c.life(p) local st if l then l.spray=type(l.spray)=="table" and l.spray or {} st=l.spray st.n=(tonumber(st.n) or 0)+1 c.touch(p) end
        if due(p,job.wall or "car"..job.car,P.AGAIN) then pay=job.wall and P.PAY or P.CAR c.earn(p,pay,"spray") end if c.event then c.event(p,"spray") end
        local seen=false if (c.stars(p) or 0)<1 and (job.car or rnd(1,100)<=30) then seen=true c.setStars(p,1) end
        local n=S.count(p.UserId) tell(p,job.wall and "wall" or "car",n,pay,seen) local o=was and was.u~=0 and was.u~=p.UserId and named(was.u) if o then tell(o,"over",p.DisplayName or p.Name,job.car~=nil,S.count(was.u)) end
        if job.wall and n>=#P.WALLS and clock()-(S.king[p.UserId] or -1e9)>P.REIGN then S.king[p.UserId]=clock() if st then st.k=(tonumber(st.k) or 0)+1 end c.earn(p,P.CROWN,"spray") if c.event then c.event(p,"king") end for _,q in ipairs(c.players()) do tell(q,"king",p.DisplayName or p.Name,q==p,P.CROWN) end end
    end
    local function undo(job) if job.wall then local w=S.walls[job.wall] S.walls[job.wall]=w.was or P.local_(job.wall) show(job.wall) else S.cars[job.car]=S.cars[job.car] and S.cars[job.car].was or nil showCar(job.car) end end
    function S.tick()
        local t=clock()
        for p,job in pairs(S.job) do local r,h=c.rootOf(p) local ok=p.Parent~=nil and r and h and h.Health>0 and p:GetAttribute("OnFoot")==true and (r.Position-job.at).Magnitude<job.reach
            if not ok then S.job[p]=nil undo(job) if p.Parent then tell(p,"left") end elseif t-job.t>=P.TIME then S.job[p]=nil done(p,job) end end
        for j=1,3 do local w=S.cars[j] if w and not w.wet and t-w.t>P.RIDE then S.cars[j]=nil showCar(j) end end
        if t-(S.beat or t)>=60 then S.beat=t for _,p in ipairs(c.players()) do local n=S.count(p.UserId) if n>0 then c.earn(p,n*P.RATE,"spray") tell(p,"rent",n,n*P.RATE) end end elseif not S.beat then S.beat=t end
        if t-(S.round or t)>=45 then S.round=t -- the locals come back at night and in between: one wall that is old and where nobody stands
            local old,at for i,w in ipairs(S.walls) do if w.u~=0 and not w.wet and t-w.t>P.OLD and (not at or w.t<at) then local free=true for _,p in ipairs(c.players()) do local r=c.rootOf(p) if r and (r.Position-V(X,0,0)-P.WALLS[i].at).Magnitude<140 then free=false end end if free then old,at=i,w.t end end end
            if old then local w=S.walls[old] local n=P.local_(old) n.t=t S.walls[old]=n show(old) local o=named(w.u) if o then tell(o,"over","МЕСТНЫЕ",false,S.count(w.u)) end end elseif not S.round then S.round=t end
    end
    function S.gone(p) local job=S.job[p] if job then S.job[p]=nil undo(job) end S.paid[p.UserId]=nil end
    local function prompt(cf,name,action,object,reach,hold) local a=Instance.new("Part") a.Name=name a.Size=V(1,1,1) a.CFrame=C(X,0,0)*cf a.Transparency=1 a.Anchored=true a.CanCollide=false a.CanTouch=false a.CanQuery=false a.Parent=group
        local q=Instance.new("ProximityPrompt") q.Name=name q.ActionText=action q.ObjectText=object q.MaxActivationDistance=reach q.HoldDuration=hold q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=a return q end
    for i,w in ipairs(P.WALLS) do local q=prompt(C(w.at.X+w.n.X*3,3.4,w.at.Z+w.n.Z*3),"SprayWall"..i,"РИСОВАТЬ","СТЕНА",16,.35) q.Triggered:Connect(function(p) S.paint(p,i) end) end
    for i,s in ipairs(P.SPOTS) do local q=prompt(s.cf,"SprayCar"..i,"РАСКРАСИТЬ ВАГОН","ПОКА ПОЕЗД СТОИТ",13,.25) q.Triggered:Connect(function(p) S.ride(p,s.j) end) end
    if not c.still then task.spawn(function() while true do task.wait(.25) local ok,err=pcall(S.tick) if not ok then S.errors+=1 warn("[NYD] graffiti: "..tostring(err)) task.wait(3) end end end) end
    return S
end
-- ================================================================================================ the device
-- c: G,R,Park,player,store,say(a,b,sec,color),chime()
function P.client(c)
    local G,R=c.G,c.R local X=R.origin local O=C(X,0,0) local part=c.Park.part local K={errors=0,walls={},cars={}} local clock=c.now or function() return workspace:GetServerTimeNow() end
    local top=Instance.new("Folder") top.Name="NYDSpray" top.Parent=workspace K.top=top
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end local function id(n) return "rbxassetid://"..string.format("%.0f",n) end
    local function sheet(gui,x,w,h) -- a layer of paint: a frame that lets one see only what is painted already
        local f=Instance.new("Frame") f.BackgroundTransparency=1 f.BorderSizePixel=0 f.ClipsDescendants=true f.Position=UDim2.fromOffset(x,0) f.Size=UDim2.fromOffset(w,h) f.Visible=false f.Parent=gui local L={f=f,w=w,h=h}
        for i=1,2 do local m=Instance.new("ImageLabel") m.BackgroundTransparency=1 m.BorderSizePixel=0 m.Size=UDim2.fromOffset(w,h) m.ZIndex=i m.Parent=f L[i]=m end
        function L.set(d,shift) if not d then f.Visible=false return end local k=(d.k+(shift or 0)-1)%#P.PIECES+1 local q=P.PIECES[k] L[1].Image=id(q[1]) L[2].Image=id(q[2]) L[1].ImageColor3=rgb(P.COLORS[d.c]) f.Visible=true end
        function L.cut(k) f.Size=UDim2.fromOffset(floor(w*k),h) end return L
    end
    local function panel(cf,w,h,pw,ph,n,far) -- a thin plate in front of the wall with n pieces side by side
        local p=part(top,cf,V(w,h,.06),0,nil,{alpha=1}) p.Name="Piece" p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
        local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Front g.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize g.CanvasSize=Vector2.new(pw,ph) g.LightInfluence=.85 g.Brightness=1 g.MaxDistance=far g.ClipsDescendants=true g.Parent=p
        local e={part=p,gui=g,a={},b={},n=n} for i=1,n do local x=(i-1)*floor(pw/n) e.a[i]=sheet(g,x,floor(pw/n),ph) e.b[i]=sheet(g,x,floor(pw/n),ph) end return e
    end
    local function spray(e) -- mist and hiss while it is painted
        if not e.mist then local q=part(top,C(0,-900,0),V(.2,.2,.2),0,nil,{alpha=1}) q.Name="Can" q.CanCollide=false q.CanQuery=false local m=Instance.new("ParticleEmitter") m.Texture="rbxasset://textures/particles/smoke_main.dds" m.Rate=26 m.Lifetime=NumberRange.new(.35,.7) m.Speed=NumberRange.new(1,3) m.SpreadAngle=Vector2.new(70,70) m.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.8),NumberSequenceKeypoint.new(1,3)}) m.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.55),NumberSequenceKeypoint.new(1,1)}) m.LightInfluence=1 m.Enabled=false m.Parent=q
            local s=Instance.new("Sound") s.SoundId=id(P.HISS) s.Volume=.7 s.RollOffMode=Enum.RollOffMode.InverseTapered s.RollOffMinDistance=14 s.RollOffMaxDistance=150 s.Parent=q e.can,e.mist,e.hiss=q,m,s end
        return e.can end
    local function put(e,d) for i=1,e.n do e.a[i].set(d,i-1) e.a[i].cut(1) e.b[i].set(nil) end end
    local function take(e,d,t) -- a new word from the server
        e.d=d if not d then put(e,nil) e.old=nil e.from=nil return end
        if t-d.t<P.TIME-.2 then e.from=d.t for i=1,e.n do e.b[i].set(d,i-1) e.b[i].cut(0) end e.first=true else put(e,d) e.from=nil end end
    local function grow(e,t,cf,w,h) -- answers true while it grows
        local k=clamp((t-e.from)/P.TIME,0,1) for i=1,e.n do e.b[i].cut(k) end if e.main~=false then local can=spray(e) can.CFrame=cf*C(w/2-w*k,math.sin(t*9)*h*.36,-.7) if e.first then e.first=nil e.mist.Color=ColorSequence.new(rgb(P.COLORS[e.d.c])) e.mist.Enabled=true if not G.muted and P.HISS>0 then pcall(function() e.hiss.TimePosition=0 e.hiss:Play() end) end end end
        if k>=1 then e.from=nil put(e,e.d) if e.mist then e.mist.Enabled=false end return false end return true end
    for i,w in ipairs(P.WALLS) do local e=panel(O*w.cf,w.w,w.h,1024,512,1,700) e.w=w K.walls[i]=e end
    local me=c.player.UserId
    -- the carriages: two sides, two pieces on each
    local function carriage(j) local L=K.cars[j] if L then return L end L={} for k=1,2 do for _,s in ipairs({-1,1}) do local e=panel(C(0,-900,0),40,10,2048,512,2,500) e.k,e.s=k,s e.main=k==1 L[#L+1]=e end end K.cars[j]=L return L end
    local prompts local function hints(t) -- the prompts say whose it is; one's own walls and absent trains have none
        prompts=prompts or workspace:FindFirstChild("NYDSpraySpots") if not prompts then return end
        for i,e in ipairs(K.walls) do local a=prompts:FindFirstChild("SprayWall"..i) local q=a and a:FindFirstChildOfClass("ProximityPrompt") if q and e.d then local mine=e.d.u==me local on=not mine and e.from==nil if q.Enabled~=on then q.Enabled=on end local s="СТЕНА: "..e.d.n if q.ObjectText~=s then q.ObjectText=s end end end
        for i,s in ipairs(P.SPOTS) do local a=prompts:FindFirstChild("SprayCar"..i) local q=a and a:FindFirstChildOfClass("ProximityPrompt") if q then local _,st,left=P.train(s.j,t) local on=st==s.stop and left>P.TIME+.6 if q.Enabled~=on then q.Enabled=on end end end
    end
    function K.count() local n=0 for _,e in ipairs(K.walls) do if e.d and e.d.u==me then n+=1 end end return n end
    function K.pins(out)
        out[#out+1]={key="spray",icon="star",color=0xFF72B4,name="ГРАФФИТИ: ваших стен "..K.count().." из "..#P.WALLS,x=X+P.WALLS[7].at.X+30,z=P.WALLS[7].at.Z}
        if K.close then for i,e in ipairs(K.walls) do if e.d then out[#out+1]={key="spraywall"..i,icon="star",color=e.d.u==0 and 0x8D949C or P.COLORS[e.d.c],small=true,name=(e.d.u==me and "ВАША СТЕНА" or "СТЕНА: "..e.d.n),x=X+e.w.at.X+e.w.n.X*8,z=e.w.at.Z+e.w.n.Z*8} end end end
    end
    local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    local on={} K.on=on
    function on.wall(n,pay,seen) c.say("СТЕНА ВАША  •  "..n.." / "..#P.WALLS,(pay>0 and "+"..cash(pay).."   •   " or "").."каждую минуту "..cash(n*P.RATE)..(seen and "   •   вас заметили!" or ""),4,0xFF72B4) c.chime() end
    function on.car(_,pay,seen) c.say("ВАГОН РАСКРАШЕН",(pay>0 and "+"..cash(pay).."   •   " or "").."десять минут его увидит весь город"..(seen and "   •   вас сняла камера!" or ""),4.5,0xFF72B4) c.chime() end
    function on.over(who,car,n) c.say(car and "ВАШ ВАГОН ПЕРЕКРАСИЛИ" or "ВАШУ СТЕНУ ЗАКРАСИЛИ",who..(car and "" or "   •   осталось стен: "..n),4,0xFFA24A) end
    function on.left() c.say("НЕ ЗАКОНЧЕНО","Стойте рядом, пока рисуете",3,0xFFA24A) end
    function on.king(who,mine,sum) c.say(mine and "ВЫ КОРОЛЬ REDWATER" or who.." — КОРОЛЬ REDWATER",mine and "Все двенадцать стен ваши   •   +"..cash(sum) or "Все двенадцать стен одного цвета. Закрасьте хоть одну!",6,0xF6CB3C) if mine then c.chime() end end
    function on.rent(n,sum) K.rent=(K.rent or 0)+sum end -- the money comes quietly
    local net=c.store:WaitForChild("SprayNet",40) if net then net.OnClientEvent:Connect(function(what,...) local f=on[what] if f then local ok,err=pcall(f,...) if not ok then warn("[NYD] graffiti: "..tostring(err)) end end end) end
    local frame=0
    function K.step(eye)
        frame+=1 local x,z=eye.X-X,eye.Z local t=clock() local d2=(x-P.CENTER.X)^2+(z-P.CENTER.Z)^2 K.close=d2<1000^2
        if K.close then
            if frame%15==2 then for i,e in ipairs(K.walls) do local a=workspace:GetAttribute("NYDWall"..i) if a~=e.raw then e.raw=a take(e,P.read(a),t) end end hints(t) end
            for _,e in ipairs(K.walls) do if e.from then grow(e,t,O*e.w.cf,e.w.w,e.w.h) end end
        elseif frame%60==2 then for _,e in ipairs(K.walls) do if e.from then e.raw=nil e.from=nil if e.mist then e.mist.Enabled=false end end end end
        local _,Q=lines() local dq=max(0,abs(x-4326)-900)^2+(z-Q.EL.z)^2
        if dq<700^2 and frame%15==9 and not K.close then hints(t) end
        for j=1,3 do local near=j<3 and K.close or j==3 and dq<700^2
            if near and frame%15==5 then local a=workspace:GetAttribute("NYDCar"..j) if a~=nil or K.cars[j] then for _,e in ipairs(carriage(j)) do if a~=e.raw then e.raw=a take(e,P.read(a),t) end end end end
            local L=K.cars[j] if L then if near and (L[1].d~=nil) then local tx=P.train(j,t) L.away=nil for _,e in ipairs(L) do local cf=O*P.side(j,e.k,e.s,tx) e.part.CFrame=cf if e.from then grow(e,t,cf,40,10) end end elseif not L.away then L.away=true for _,e in ipairs(L) do e.part.CFrame=C(0,-900,0) if e.mist then e.mist.Enabled=false end end end end end
    end
    return K
end
return P
