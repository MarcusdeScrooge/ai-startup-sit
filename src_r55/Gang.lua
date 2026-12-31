-- R90. Gangs of players: a name and a colour of their own, five districts to take and to keep, a till in each of them that somebody
-- has to fetch, raids of the locals, fights between players. Everything that counts is decided by the server.
-- Peace: nobody is hurt at home, in a shop, in the first minutes of the game, by his own gang, or when he has chosen the peaceful mode.
local Gang={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,ceil,min,max,clamp,abs=math.floor,math.ceil,math.min,math.max,math.clamp,math.abs
Gang.MAX=8
Gang.NAMES={"НОЧНЫЕ ВОЛКИ","ЗОЛОТЫЕ КОБРЫ","БЕТОННЫЕ ТИГРЫ","ПРИЗРАКИ","ШТОРМ","СТАЛЬНЫЕ АКУЛЫ","ЧЁРНЫЕ ВОРОНЫ","ДИКИЕ КОТЫ","КОРОЛИ ПЯТОЙ","БЕЗ ТОРМОЗОВ","ЮЖНЫЕ ПСЫ","НЕОН","СЕВЕРНЫЙ ДВОР","КРАСНЫЕ КЕПКИ","ЛИХИЕ","БРОДЯГИ"}
Gang.COLORS={0xE8493F,0xF58A2C,0xF6CB3C,0x43C071,0x2DB9B4,0x4A90FF,0xA072FF,0xFF72B4}
Gang.LOCALS=0x8D949C -- the colour of the locals
-- the districts: lawns that a car can reach from the street (R.greens), way: from the middle to that street
Gang.ZONES={{id="west",name="ЗАПАД",lot=24,way=-math.pi/2},{id="north",name="СЕВЕР",lot=49,way=0},{id="east",name="ВОСТОК",lot=61,way=0},{id="center",name="ЦЕНТР",lot=19,way=-math.pi/2},{id="south",name="ЮГ",lot=36,way=0}}
Gang.R=36 -- so near one holds the district
Gang.TAKE=38 -- seconds alone in it to take it
Gang.RATE,Gang.TILL=150,2400 -- dollars a minute into the till, and how much it holds
Gang.RAID={420,660,150} -- a raid comes after so many seconds (from, to), and lasts so long
Gang.HURT=.55 -- how much of a bullet reaches another player
Gang.FRESH=300 -- seconds in the city without anybody's bullets, for whoever is really new
function Gang.frame(R,z) local g=R.greens[z.lot] return C(R.origin+(g[1]+g[3])/2,.42,(g[2]+g[4])/2)*A(0,z.way,0)*C(34,0,-34) end
function Gang.name(n) return Gang.NAMES[n] or Gang.NAMES[1] end
function Gang.color(n) return Gang.COLORS[n] or Gang.COLORS[1] end
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
-- ===================================================================== the camp of a district: module Rooms brings the model
-- (tools/rooms/camp.py: container, sofa, safe, crates, sandbags), here stands what changes: name, flag, ring, till, fire
function Gang.build(R,z,folder)
    local f=Gang.frame(R,z) local M=Enum.Material local Rooms=require(script.Parent:WaitForChild("Rooms"))
    local m=Instance.new("Model") m.Name="NYDTurf_"..z.id
    local function part(cf,x,y,d,color,mat,name)
        local p=Instance.new("Part") p.Anchored=true p.CanTouch=false p.CanCollide=false p.CanQuery=false p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
        p.Size=V(x,y,d) p.CFrame=cf p.Color=rgb(color) p.Material=mat or M.SmoothPlastic if name then p.Name=name end p.Parent=m return p
    end
    Rooms.raise("camp",f,{parent=m,ready=function(q) for _,p in ipairs(q:GetDescendants()) do if p.Name=="Baked" then p.CastShadow=true end end end})
    -- the ring on the ground: a band of flat pieces, so that nothing lies on top of something else
    for i=1,28 do local a=(i-.5)/28*math.pi*2 part(f*C(math.sin(a)*4.6,.118,math.cos(a)*4.6-4.4)*A(0,a,0),1.06,.03,.5,Gang.LOCALS,nil,"Ring") end
    -- the name, sprayed on the container
    local wall=part(f*C(0,6.35,7.02),17,3.5,.05,0xFFFFFF,nil,"Wall") wall.Transparency=1
    local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Front g.LightInfluence=.6 g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=34 g.Parent=wall
    local function line(n,y,h,s,font,c) local t=Instance.new("TextLabel") t.Name=n t.BackgroundTransparency=1 t.Position=UDim2.fromScale(.02,y) t.Size=UDim2.fromScale(.96,h) t.Text=s t.TextScaled=true t.Font=font t.TextColor3=rgb(c) t.Parent=g return t end
    line("Name",0,.7,"МЕСТНЫЕ",Enum.Font.PermanentMarker,0xE9EDF1) line("Sub",.74,.24,"РАЙОН "..z.name,Enum.Font.PermanentMarker,0xD8D2C4)
    -- the flag: ten strips along one wave, edge to edge
    local pole=f*C(-12.4,0,8) local x,q=.2,0 local w,h=1.02,5 local at=pole*C(.2,18.6,0)
    for i=1,10 do local a=math.sin(i*.78)*.42 at=at*A(0,a-q,0) q=a part(at*C(w/2,-.035*i,0),w+.03,h,.07,Gang.LOCALS,M.Fabric,"Flag") at=at*C(w,0,0) end
    -- the till: the safe of the model, a part for the prompt
    local till=part(f*C(-6.4,2.1,5.4),3,3.2,2.6,0x3A4048,nil,"Till") till.Transparency=1
    local pr=Instance.new("ProximityPrompt") pr.Name="Take" pr.ActionText="Забрать кассу" pr.ObjectText="Касса района" pr.HoldDuration=1.2 pr.MaxActivationDistance=9 pr.RequiresLineOfSight=false pr.Style=Enum.ProximityPromptStyle.Custom pr.Parent=till
    -- the fire in the barrel
    local coal=part(f*C(5.4,3.1,-.6)*A(0,0,math.pi/2),.12,1.5,1.5,0xFF8A3C,M.Neon,"Coal") coal.Shape=Enum.PartType.Cylinder local L=Instance.new("PointLight") L.Color=rgb(0xFF9A4A) L.Range=16 L.Brightness=.9 L.Shadows=false L.Parent=coal
    local e=Instance.new("Fire") e.Size=3 e.Heat=5 e.Color=rgb(0xFFA548) e.SecondaryColor=rgb(0xC8441C) e.Parent=coal
    m.Parent=folder
    return m
end
-- ===================================================================== server
-- c: R,store,players(),profile,touch(p),Economy,note(p,text),Guards,wanted(p,n,why),place(p) -> position,mates(p,q),hurt(p,h,damage,from),now,rnd,event(p,kind)
function Gang.server(c)
    local S={gangs={},of={},ask={},zones={},last={},pairs={},known={},since={},fight={}} local R=c.R local now=c.now or os.clock local rnd=c.rnd or Random.new()
    local Http=game:GetService("HttpService") local remote,feed
    local function weak() return setmetatable({},{__mode="k"}) end S.of,S.last,S.known,S.since,S.fight,S.ask,S.pairs=weak(),weak(),weak(),weak(),weak(),weak(),weak()
    local function life(p) local pr=c.profile[p] if not pr then return end pr.life=type(pr.life)=="table" and pr.life or {} return pr.life end
    local function tell(p,...) if feed then feed:FireClient(p,...) end end
    local function all(...) for _,p in ipairs(c.players()) do tell(p,...) end end
    function S.here(g) local t={} for p,q in pairs(S.of) do if q==g and p.Parent then t[#t+1]=p end end table.sort(t,function(a,b) return a.UserId<b.UserId end) return t end
    local function save(p) local l=life(p) if not l then return end local g=S.of[p] l.gang=g and {id=g.id,n=g.n,c=g.c,b=g.boss==p.UserId or nil} or nil c.touch(p) end
    local function sign(p) local g=S.of[p] p:SetAttribute("Gang",g and g.id or nil) p:SetAttribute("GangN",g and g.n or nil) p:SetAttribute("GangC",g and g.c or nil) p:SetAttribute("GangBoss",g and g.boss==p.UserId or nil) end
    local function put(p,g) S.of[p]=g sign(p) save(p) end
    local function lead(g) -- somebody has to be the boss as long as people are here
        local t=S.here(g) for _,p in ipairs(t) do if p.UserId==g.boss then return end end
        if t[1] and not g.away then g.boss=t[1].UserId for _,p in ipairs(t) do sign(p) save(p) end end
    end
    local function used(n,but) for _,g in pairs(S.gangs) do if g~=but and g.n==n and #S.here(g)>0 then return true end end end
    local function face(p,ok,why) local t=S.view(p) t.ok,t.why=ok,why return t end
    -- ---------- what one player sees in his phone
    function S.view(p)
        local g=S.of[p] local t={members={},asks={},gangs={},people={},turf={}} local t0=now()
        if g then t.me={id=g.id,n=g.n,c=g.c,boss=g.boss==p.UserId,closed=g.closed} for _,q in ipairs(S.here(g)) do t.members[#t.members+1]={u=q.UserId,n=q.DisplayName,boss=q.UserId==g.boss or nil} end end
        for id,till in pairs(S.ask[p] or {}) do local q=S.gangs[id] if q and till>t0 and #S.here(q)>0 then t.asks[#t.asks+1]={id=id,n=q.n,c=q.c,k=#S.here(q)} end end
        if not g then for id,q in pairs(S.gangs) do local k=#S.here(q) if k>0 and k<Gang.MAX and not q.closed then t.gangs[#t.gangs+1]={id=id,n=q.n,c=q.c,k=k} end end table.sort(t.gangs,function(a,b) return a.k==b.k and a.id<b.id or a.k>b.k end)
        else for _,q in ipairs(c.players()) do if q~=p and not S.of[q] then t.people[#t.people+1]={u=q.UserId,n=q.DisplayName} end end end
        for _,z in ipairs(S.zones) do t.turf[#t.turf+1]={id=z.def.id,mine=g~=nil and z.owner==g,cash=z.owner==g and floor(z.cash) or nil} end
        t.peace=p:GetAttribute("Peace")==true t.fresh=S.young(p) and max(0,floor(Gang.FRESH-(t0-(S.since[p] or t0)))) or nil t.price=p:GetAttribute("Bounty") or 0
        return t
    end
    local function find(uid) for _,q in ipairs(c.players()) do if q.UserId==uid then return q end end end
    local ops={}
    function ops.view(p) return face(p) end
    function ops.make(p,n,k)
        if S.of[p] then return face(p,false,"Вы уже в банде") end
        if type(n)~="number" or not Gang.NAMES[n] or type(k)~="number" or not Gang.COLORS[k] then return face(p,false,"Выберите имя и цвет") end
        if used(n) then return face(p,false,"Это имя уже занято в вашем городе") end
        local id=tostring(p.UserId) if S.gangs[id] and #S.here(S.gangs[id])>0 then id=id.."_"..floor(now()) end
        local g={id=id,n=n,c=k,boss=p.UserId} S.gangs[id]=g put(p,g) all("made",p.DisplayName,n,k) return face(p,true,"Зовите друзей, берите районы")
    end
    function ops.join(p,id)
        if S.of[p] then return face(p,false,"Сначала выйдите из своей банды") end
        local g=type(id)=="string" and S.gangs[id] if not g or #S.here(g)==0 then return face(p,false,"Этой банды больше нет") end
        local asked=S.ask[p] and (S.ask[p][id] or 0)>now() if g.closed and not asked then return face(p,false,"Банда закрыта. Попросите пригласить вас") end
        if g.out and g.out[p.UserId] and not asked then return face(p,false,"Вас выгнали из этой банды") end
        if #S.here(g)>=Gang.MAX then return face(p,false,"В банде нет мест") end
        if S.ask[p] then S.ask[p][id]=nil end put(p,g) for _,q in ipairs(S.here(g)) do if q~=p then tell(q,"note","В БАНДЕ НОВЫЙ: "..p.DisplayName,g.c) end end return face(p,true,"Вы в банде "..Gang.name(g.n))
    end
    function ops.leave(p) local g=S.of[p] if not g then return face(p,false,"Вы не в банде") end put(p,nil) lead(g) for _,q in ipairs(S.here(g)) do tell(q,"note",p.DisplayName.." УШЁЛ ИЗ БАНДЫ",g.c) end return face(p,true,"Вы вышли из банды") end
    function ops.ask(p,uid)
        local g=S.of[p] if not g then return face(p,false,"Сначала создайте банду") end local q=type(uid)=="number" and find(uid) if not q or q==p then return face(p,false,"Игрок уже вышел") end
        if S.of[q] then return face(p,false,"Этот игрок уже в банде") end if g.closed and g.boss~=p.UserId then return face(p,false,"Приглашает только главный") end
        S.ask[q]=S.ask[q] or {} if (S.ask[q][g.id] or 0)>now()+90 then return face(p,false,"Приглашение уже отправлено") end
        S.ask[q][g.id]=now()+120 tell(q,"ask",p.DisplayName,g.n,g.c,g.id) return face(p,true,"Приглашение отправлено")
    end
    function ops.kick(p,uid) local g=S.of[p] local q=type(uid)=="number" and find(uid) if not g or g.boss~=p.UserId or not q or q==p or S.of[q]~=g then return face(p,false,"Нельзя") end put(q,nil) g.out=g.out or {} g.out[uid]=true tell(q,"note","ВАС ВЫГНАЛИ ИЗ БАНДЫ",g.c) return face(p,true,q.DisplayName.." больше не с вами") end
    function ops.close(p,on) local g=S.of[p] if not g or g.boss~=p.UserId then return face(p,false,"Это решает главный") end g.closed=on==true or nil return face(p,true,g.closed and "Вход только по приглашению" or "Вступить может любой") end
    function ops.paint(p,k) local g=S.of[p] if not g or g.boss~=p.UserId or type(k)~="number" or not Gang.COLORS[k] then return face(p,false,"Это решает главный") end g.c=k for _,q in ipairs(S.here(g)) do sign(q) save(q) end S.show() return face(p,true) end
    function ops.peace(p,on)
        if now()-(S.fight[p] or -99)<30 then return face(p,false,"Сначала закончите бой: 30 секунд без выстрелов") end
        p:SetAttribute("Peace",on==true or nil) local l=life(p) if l then l.peace=on==true or nil c.touch(p) end return face(p,true,on==true and "Мирный режим: вас не ранят, и вы никого" or "Мирный режим выключен")
    end
    local clock=weak()
    function S.call(p,op,a,b) if type(op)~="string" or not ops[op] then return end local t=now() if op~="view" and t-(clock[p] or -9)<.35 then return face(p,false,"Секунду…") end clock[p]=t return ops[op](p,a,b) end
    -- ---------- who may hurt whom
    function S.young(p) if p:GetAttribute("Bold") then return false end return now()-(S.since[p] or now())<Gang.FRESH and (p:GetAttribute("Level") or 1)<3 end
    function S.mates(p,q) return p==q or S.of[p]~=nil and S.of[p]==S.of[q] or c.mates~=nil and c.mates(p,q)==true end
    function S.can(p,q) -- yes or no, and why not
        if p~=q and S.of[p]~=nil and S.of[p]==S.of[q] then return false,"ЭТО СВОЙ" end -- R146: one's own gang before anything else, an officer among them too
        if c.law and p~=q then local yes,why=c.law(p,q) if yes~=nil then if yes and S.young(p) then p:SetAttribute("Bold",true) end return yes,why end end -- R104: the squad and whoever it hunts
        if S.mates(p,q) then return false,p~=q and "ЭТО СВОЙ" or nil end
        if p:GetAttribute("Peace") then return false,"У ВАС МИРНЫЙ РЕЖИМ" end if q:GetAttribute("Peace") then return false,"ИГРОК В МИРНОМ РЕЖИМЕ" end
        if q:GetAttribute("InApartment") or q:GetAttribute("InParking") or q:GetAttribute("InStore") or q:GetAttribute("InScene") or q:GetAttribute("GuestVisit") then return false end
        if S.young(q) then return false,"НОВИЧОК ПОД ЗАЩИТОЙ" end
        if S.young(p) then p:SetAttribute("Bold",true) end -- who begins, is no longer protected
        return true
    end
    local said=weak()
    function S.strike(p,q,h,damage,from) -- true: it hurt; h: the body of q
        if not h or h.Health<=0 then return false end
        local t=now() local yes,why=S.can(p,q) if not yes then if why and t-(said[p] or -9)>6 then said[p]=t tell(p,"note",why) end return false end
        S.last[q]={p=p,t=t} S.fight[p]=t S.fight[q]=t if c.struck then c.struck(p,q) end c.hurt(q,h,damage*Gang.HURT*(c.weight and c.weight(p,q) or 1),from) return true
    end
    function S.fell(q) -- q died on foot: was it somebody?
        local k=S.last[q] S.last[q]=nil if not k or now()-k.t>12 or not k.p.Parent then return end
        local p=k.p local stars=q:GetAttribute("Wanted") or 0
        if c.felled and c.felled(p,q) then if c.fell then c.fell(p,q,false,true) end return p,0 end
        local seen=S.pairs[p] or {} S.pairs[p]=seen local again=(seen[q.UserId] or -1e9)>now()-300 seen[q.UserId]=now()
        local price=q:GetAttribute("Bounty") or 0 local sum=0
        local head,more=0,0 if c.fell then head,more=c.fell(p,q,again) end if head+more>0 then sum=head+more c.Economy.add(p,sum,"bounty") end -- R146: who has stars has a price, for anybody
        if not again then local own=200+price sum+=own q:SetAttribute("Bounty",nil) p:SetAttribute("Bounty",min(5000,(p:GetAttribute("Bounty") or 0)+300)) c.Economy.add(p,own,"bounty") if c.event then c.event(p,"duel") end end
        if stars<2 then c.wanted(p,1,"murder") end -- whoever takes a wanted man off the street has done the city a service
        local a,b=S.of[p],S.of[q] all("kill",p.DisplayName,a and a.c,q.DisplayName,b and b.c,(price>0 or head>0) and sum or nil) tell(p,"won",q.DisplayName,sum,head) return p,sum
    end
    -- ---------- the districts
    local shown
    function S.show()
        local t={} for i,z in ipairs(S.zones) do local g=z.owner t[i]={o=g and g.id or nil,n=g and g.n or nil,c=g and g.c or nil,p=floor(z.p*100),b=z.by and z.by.c or nil,bi=z.by and z.by.id or nil,l=z.guard and c.Guards.alive(z.guard) or nil,r=z.raid and c.Guards.alive(z.raid.g) or nil,x=z.x or nil,k=floor(z.cash/50)*50} end
        local s=Http:JSONEncode(t) if s==shown then return end shown=s workspace:SetAttribute("NYDTurf",s)
        for _,z in ipairs(S.zones) do if z.model then local g=z.owner local col=rgb(g and Gang.color(g.c) or Gang.LOCALS) for _,q in ipairs(z.paint) do if q.Color~=col then q.Color=col end end
            local n=g and Gang.name(g.n) or "МЕСТНЫЕ" if z.text.Text~=n then z.text.Text=n end z.text.TextColor3=g and col or rgb(0xE9EDF1) local o=g and "Касса района  •  "..cash(z.cash) or "Касса района" if z.prompt.ObjectText~=o then z.prompt.ObjectText=o end end end
    end
    local function posts(z,ring,n,guns) local t={} for i=1,n do local a=(i-1)/n*math.pi*2+.6 local at=z.at*C(math.sin(a)*ring,3.1,-15-math.abs(math.cos(a))*9) t[i]={cf=C(at.Position)*(z.at.Rotation*A(0,a+math.pi,0)),gun=guns[(i-1)%#guns+1]} end return t end
    local function locals(z) if not c.Guards or z.guard then return end z.guard=c.Guards.group({at=z.at.Position,posts={{cf=z.at*C(-3.4,3.2,-1.5),gun="shotgun"},{cf=z.at*C(4.6,3.2,-6.6)*A(0,-.5,0),gun="pistol"},{cf=z.at*C(-8.4,3.2,-6.4)*A(0,.6,0),gun="pistol"}},reach=15,hear=44,cap=1,stars=0,respawn=600,near=280,tag="",look="thug"}) end
    local function clear(z) if z.guard then c.Guards.remove(z.guard) z.guard=nil end end
    local function give(z,g)
        z.owner=g z.p=0 z.by=nil z.safe=now()+75 z.next=now()+rnd:NextInteger(Gang.RAID[1],Gang.RAID[2]) clear(z)
        for _,p in ipairs(S.here(g)) do local at=c.place(p) if at and (at-z.at.Position).Magnitude<Gang.R*1.6 then c.Economy.add(p,600,"turf") if c.event then c.event(p,"turf") end end end
        all("taken",z.def.name,g.n,g.c)
    end
    local function free(z,why) local g=z.owner z.owner=nil z.p=0 z.by=nil z.cash=0 z.empty=nil if z.raid then c.Guards.remove(z.raid.g) z.raid=nil end if g then for _,p in ipairs(S.here(g)) do tell(p,"lost",z.def.name,why,g.c) end end locals(z) end
    S.free,S.give=free,give
    function S.fetch(p,z) -- the till
        local g=S.of[p] local at=c.place(p) if not at or (at-z.at.Position).Magnitude>26 or not p:GetAttribute("OnFoot") then return end
        if not g then tell(p,"note","КАССА ПРИНАДЛЕЖИТ БАНДЕ  •  СОЗДАЙТЕ СВОЮ В ТЕЛЕФОНЕ") return end
        if z.owner~=g then tell(p,"note",z.owner and "ЭТО КАССА ЧУЖОЙ БАНДЫ  •  ЗАХВАТИТЕ РАЙОН" or "СНАЧАЛА ЗАХВАТИТЕ РАЙОН") return end
        if z.raid then tell(p,"note","СНАЧАЛА ОТБЕЙТЕ НАЛЁТ") return end
        local t=S.here(g) local sum=floor(z.cash) if sum<100 then tell(p,"note","В КАССЕ ПОКА ПУСТО  •  +"..cash(Gang.RATE).." В МИНУТУ") return end
        z.cash=0 local each=floor(sum/#t) for _,q in ipairs(t) do c.Economy.add(q,each,"turf") tell(q,"till",z.def.name,each,#t,p.DisplayName,g.c) end S.show() return each
    end
    function S.tick(dt)
        local t=now() local who={}
        for _,p in ipairs(c.players()) do
            if not S.since[p] and c.profile[p] then S.since[p]=t end
            local l=not S.known[p] and life(p) if l then -- he comes back: to his gang, if it is here, or he opens it again
                S.known[p]=true if l.peace then p:SetAttribute("Peace",true) end local q=l.gang
                if type(q)=="table" and type(q.id)=="string" and #q.id<40 and Gang.NAMES[q.n] and Gang.COLORS[q.c] then
                    local g=S.gangs[q.id] if not g or #S.here(g)==0 then g={id=q.id,n=q.n,c=q.c,boss=p.UserId} S.gangs[q.id]=g end
                    if #S.here(g)<Gang.MAX then S.of[p]=g if q.b then g.boss=p.UserId end lead(g) for _,m in ipairs(S.here(g)) do sign(m) end save(p) else l.gang=nil end
                end
            end
            local at=c.place(p) if at and at.Y<34 then who[#who+1]={p=p,at=at,g=S.of[p]} end
        end
        for _,z in ipairs(S.zones) do
            local n,one,count={},nil,0 local mid=z.at.Position
            for _,w in ipairs(who) do if (w.at.X-mid.X)^2+(w.at.Z-mid.Z)^2<Gang.R^2 then
                if w.g and not w.p:GetAttribute("Peace") then if not n[w.g] then n[w.g]=0 count+=1 one=w.g end n[w.g]+=1 end
                -- the locals do not like strangers who stay
                if z.guard and w.g and not w.p:GetAttribute("Peace") then z.wait=z.wait or {} z.wait[w.p]=(z.wait[w.p] or 0)+dt if z.wait[w.p]>5 then z.wait[w.p]=0 c.Guards.alarm(z.guard,w.p,14) end end
            elseif z.wait then z.wait[w.p]=nil end end
            z.x=count>1 or nil
            local alive=z.guard and c.Guards.alive(z.guard) or 0
            if z.guard and #z.guard.men==0 then alive=3 end
            if count==1 and one~=z.owner and t>(z.safe or 0) and alive==0 then
                if z.by~=one then if z.p>0 then z.p=max(0,z.p-dt/12) else z.by=one if z.owner then for _,p in ipairs(S.here(z.owner)) do tell(p,"attack",z.def.name,one.n,one.c) end end end
                else z.p=min(1,z.p+dt/Gang.TAKE*(1+.3*(n[one]-1))) if z.p>=1 then give(z,one) end end
            elseif count<2 and z.p>0 then z.p=max(0,z.p-dt/20) if z.p==0 then z.by=nil end end
            local g=z.owner
            if g then
                if #S.here(g)==0 then z.empty=z.empty or t if t-z.empty>180 then free(z,"empty") end
                else z.empty=nil z.cash=min(Gang.TILL,z.cash+Gang.RATE/60*dt)
                    if not z.raid and t>z.next and c.Guards then
                        z.raid={till=t+Gang.RAID[3],g=c.Guards.group({at=mid,posts=posts(z,17,4,{"rifle","shotgun","pistol","rifle"}),reach=24,hear=70,cap=1,stars=0,near=900,once=true,tag="",look="thug"})}
                        for _,p in ipairs(S.here(g)) do tell(p,"raid",z.def.name,Gang.RAID[3],g.c) end
                    elseif z.raid then
                        for _,w in ipairs(who) do if (w.at-mid).Magnitude<70 and w.g then c.Guards.alarm(z.raid.g,w.p,8) end end
                        if #z.raid.g.men>0 and c.Guards.alive(z.raid.g)==0 then z.raid=nil z.next=t+rnd:NextInteger(Gang.RAID[1],Gang.RAID[2]) for _,p in ipairs(S.here(g)) do local at=c.place(p) if at and (at-mid).Magnitude<90 then c.Economy.add(p,500,"turf") tell(p,"saved",z.def.name,500,g.c) end end
                        elseif t>z.raid.till then free(z,"raid") end
                    end
                end
            end
        end
        S.show()
    end
    function S.gone(p) local g=S.of[p] S.of[p]=nil if g then lead(g) end end
    -- ---------- the start
    local folder=Instance.new("Folder") folder.Name="NYDTurf"
    for i,def in ipairs(Gang.ZONES) do
        local z={def=def,at=Gang.frame(R,def),cash=0,p=0,next=0} S.zones[i]=z
        if c.store then z.model=Gang.build(R,def,folder) z.paint={} for _,q in ipairs(z.model:GetChildren()) do if q.Name=="Flag" or q.Name=="Ring" then z.paint[#z.paint+1]=q end end z.text=z.model.Wall:FindFirstChild("Name",true) z.prompt=z.model.Till.Take z.prompt.Triggered:Connect(function(p) S.fetch(p,z) end) end
        locals(z)
    end
    if c.store then
        folder.Parent=workspace
        local f=Instance.new("RemoteFunction") f.Name="GangNet" f.OnServerInvoke=S.call f.Parent=c.store
        feed=Instance.new("RemoteEvent") feed.Name="GangFeed" feed.Parent=c.store
        task.spawn(function() local t0=os.clock() while true do task.wait(1) local t=os.clock() local ok,err=pcall(S.tick,min(3,t-t0)) if not ok then warn("[NYD] gangs: "..tostring(err)) end t0=t end end)
    end
    S.show()
    return S
end
-- ===================================================================== client: names over the heads, flags on the map, the line of the district, the page in the phone
-- c: G,R,player,street,say(title,sub,sec,color),chime(),cash(n)
function Gang.client(c)
    local K={zones={},data=nil,pick={n=nil,c=1},feed={}} local G,R,player,street=c.G,c.R,c.player,c.street
    local Http=game:GetService("HttpService") local Players=game:GetService("Players") local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
    for i,z in ipairs(Gang.ZONES) do K.zones[i]={def=z,at=Gang.frame(R,z)} end
    local function read() local ok,t=pcall(function() return Http:JSONDecode(workspace:GetAttribute("NYDTurf") or "[]") end) if ok and type(t)=="table" then for i,z in ipairs(K.zones) do z.now=type(t[i])=="table" and t[i] or nil end end end
    workspace:GetAttributeChangedSignal("NYDTurf"):Connect(read) read()
    local function mine() return player:GetAttribute("Gang") end
    -- ---------- the flags on the map (module Life asks)
    function K.pins(out)
        for i,z in ipairs(K.zones) do local s=z.now if s then
            local own=s.o~=nil and s.o==mine() out[#out+1]={key="turf"..i,icon="race",color=s.c and Gang.color(s.c) or Gang.LOCALS,name=(own and "НАШ: " or "")..z.def.name..((s.r or s.bi and s.p>0) and "  !" or ""),x=z.at.Position.X,z=z.at.Position.Z} end end
    end
    -- ---------- the line at the top while one stands in a district
    function K.near(pos,r) for _,z in ipairs(K.zones) do local d=((pos.X-z.at.Position.X)^2+(pos.Z-z.at.Position.Z)^2)^.5 if d<(r or Gang.R) then return z,d end end end
    function K.goal(pos)
        local z=K.near(pos,Gang.R+16) local s=z and z.now if not s then return end
        local id=mine() local col=s.c and Gang.color(s.c) or 0xE9EDF1 local title="РАЙОН "..z.def.name.."  •  "..(s.n and Gang.name(s.n) or "МЕСТНЫЕ")
        local inside=K.near(pos) if not id then return title,"СОЗДАЙТЕ БАНДУ В ТЕЛЕФОНЕ",nil,nil,nil,col end
        if s.o==id then
            if (s.r or 0)>0 then return "ОТБЕЙТЕ НАЛЁТ","ОСТАЛОСЬ: "..s.r,nil,nil,nil,0xFF7A5C end
            if s.bi and s.p>0 then return "РАЙОН ОТНИМАЮТ","ВЫБЕЙТЕ ЧУЖИХ",nil,nil,s.p/100,Gang.color(s.b) end
            return title,"В КАССЕ "..cash(s.k or 0),nil,nil,nil,col
        end
        if player:GetAttribute("Peace") then return title,"В МИРНОМ РЕЖИМЕ РАЙОНЫ НЕ БЕРУТ",nil,nil,nil,col end
        if not inside then return title,"ПОДОЙДИТЕ К ФЛАГУ",nil,z.at.Position,nil,col end
        if (s.l or 0)>0 then return "ВЫБЕЙТЕ МЕСТНЫХ","ОСТАЛОСЬ: "..s.l,nil,nil,nil,col end
        if s.x then return title,"ЗДЕСЬ ЧУЖАЯ БАНДА",nil,nil,s.p/100,col end
        return "ЗАХВАТ РАЙОНА "..z.def.name,"НЕ УХОДИТЕ",nil,nil,s.p/100,Gang.color(player:GetAttribute("GangC"))
    end
    -- ---------- names over the heads
    local plates={} K.plates=plates
    local function plate(p,ch)
        local head=ch and ch:FindFirstChild("Head") local n,k,b=p:GetAttribute("GangN"),p:GetAttribute("GangC"),p:GetAttribute("Price") or p:GetAttribute("Bounty") or 0
        local o=plates[p] if o and (o.head~=head or not o.g.Parent) then o.g:Destroy() plates[p]=nil o=nil end
        local show=head and p:GetAttribute("OnFoot") and (n or b>0) if not show then if o then o.g:Destroy() plates[p]=nil end return end
        if not o then
            local g=Instance.new("BillboardGui") g.Name="NYDGangPlate" g.Size=UDim2.fromOffset(170,34) g.StudsOffset=V(0,2.9,0) g.MaxDistance=110 g.LightInfluence=0 g.Adornee=head
            local function row(y,h,s) local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(0,y) t.Size=UDim2.new(1,0,0,h) t.Font=Enum.Font.GothamBlack t.TextSize=s t.TextStrokeTransparency=.35 t.Text="" t.Parent=g return t end
            o={g=g,head=head,a=row(16,17,14),b=row(0,16,13)} g.Parent=player:FindFirstChild("PlayerGui") plates[p]=o
        end
        local key=tostring(n)..tostring(k)..b if o.key~=key then o.key=key o.a.Text=n and Gang.name(n) or "" o.a.TextColor3=rgb(Gang.color(k)) o.b.Text=b>0 and "ЗА ГОЛОВУ "..cash(b) or "" o.b.TextColor3=rgb(0xFFC24A) end
    end
    -- ---------- words from the server
    local function hexed(n) return string.format("#%06X",n) end
    local function names(n,k) return '<font color="'..hexed(k and Gang.color(k) or 0xFFFFFF)..'">'..n:gsub("[<>&]","")..'</font>' end
    local list function K.row(t) -- who shot whom: three lines under the map, for some seconds
        K.feed[#K.feed+1]={t=t,at=os.clock()} while #K.feed>3 do table.remove(K.feed,1) end K.paint()
    end
    function K.paint()
        if #K.feed==0 then if list then list:Destroy() list=nil end return end
        if not list then list=Instance.new("ScreenGui") list.Name="NYDFeed" list.ResetOnSpawn=false list.IgnoreGuiInset=true list.DisplayOrder=4 list.Parent=player:WaitForChild("PlayerGui") end
        for _,q in ipairs(list:GetChildren()) do q:Destroy() end
        local vp=workspace.CurrentCamera.ViewportSize local tall=vp.X<vp.Y
        for i,q in ipairs(K.feed) do local t=Instance.new("TextLabel") t.Name="Row"..i t.AnchorPoint=Vector2.new(.5,0) t.Position=UDim2.new(.5,0,0,(tall and 236 or 118)+(i-1)*19) t.Size=UDim2.fromOffset(min(420,vp.X-24),18) t.BackgroundTransparency=1 t.RichText=true t.Text=q.t t.TextSize=14 t.Font=Enum.Font.GothamBold t.TextColor3=rgb(0xE9EDF1) t.TextStrokeTransparency=.45 t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=list end
    end
    local on={}
    function on.note(t,k) c.say(t,nil,3.2,k and Gang.color(k)) K.stale() end
    function on.made(who,n,k) if who~=player.DisplayName then K.row("Новая банда: "..names(Gang.name(n),k)) end end
    function on.ask(who,n,k,id) K.asked={id=id,n=n,c=k,who=who,till=os.clock()+20} K.card() K.stale() end
    function on.kill(a,ka,b,kb,sum) K.row(names(a,ka).."  вывел из боя  "..names(b,kb)..(sum and "   +"..cash(sum) or "")) end
    function on.won(who,sum,head) c.say("ВЫ ПОБЕДИЛИ: "..who,sum>0 and "+"..cash(sum)..((head or 0)>0 and "  •  НАГРАДА ЗА ГОЛОВУ" or "") or nil,3.2,0x9BE36C) end
    function on.taken(z,n,k) local m=player:GetAttribute("GangN")==n if m then c.say("РАЙОН "..z.." ВАШ","КАССА КОПИТ "..cash(Gang.RATE).." В МИНУТУ",4,Gang.color(k)) c.chime() else K.row("Район "..z..": "..names(Gang.name(n),k)) end end
    function on.lost(z,why,k) c.say("РАЙОН "..z.." ПОТЕРЯН",why=="raid" and "НАЛЁТ НЕ ОТБИЛИ" or nil,3.6,0xFF7A5C) end
    function on.attack(z,n,k) c.say("РАЙОН "..z.." ОТНИМАЮТ",Gang.name(n),4,Gang.color(k)) K.call(z) end
    function on.raid(z,s,k) c.say("НАЛЁТ НА РАЙОН "..z,"ОТБЕЙТЕ ЗА "..ceil(s/60).." МИН, ИНАЧЕ ПОТЕРЯЕТЕ",5,0xFF7A5C) K.call(z) end
    function on.saved(z,sum) c.say("РАЙОН "..z.." ОТБИТ","+"..cash(sum),3.6,0x9BE36C) c.chime() end
    function on.till(z,each,n,who) c.say("КАССА РАЙОНА "..z,"+"..cash(each)..(n>1 and " КАЖДОМУ  •  ЗАБРАЛ "..who or ""),3.4,0x9BE36C) c.chime() K.stale() end
    task.spawn(function() local e=store:WaitForChild("GangFeed",90) if e then e.OnClientEvent:Connect(function(op,...) if on[op] then on[op](...) end end) end end)
    function K.call(name) -- the way to a district in need, if nothing else leads the player
        local L=G.life if not L or L.nav and L.manual then return end
        for _,z in ipairs(K.zones) do if z.def.name==name then L.go({kind="mark",icon="●",name="РАЙОН "..name,p=z.at.Position},true) end end
    end
    -- ---------- an invitation: a card with two buttons
    local card
    function K.card()
        if card then card:Destroy() card=nil end local q=K.asked if not q then return end
        card=Instance.new("ScreenGui") card.Name="NYDGangAsk" card.ResetOnSpawn=false card.IgnoreGuiInset=true card.DisplayOrder=40 card.Parent=player:WaitForChild("PlayerGui")
        local vp=workspace.CurrentCamera.ViewportSize local tall=vp.X<vp.Y local k=clamp(tall and vp.X/390 or vp.Y/390,.8,1.4)
        local f=Instance.new("Frame") f.Name="Card" f.AnchorPoint=Vector2.new(.5,0) f.Position=UDim2.new(.5,0,0,(tall and 345 or 86)*k) f.Size=UDim2.fromOffset(300,98) f.BackgroundColor3=rgb(0x141A22) f.BorderSizePixel=0 f.Parent=card
        local s=Instance.new("UIScale") s.Scale=k s.Parent=f local r=Instance.new("UICorner") r.CornerRadius=UDim.new(0,14) r.Parent=f local e=Instance.new("UIStroke") e.Color=rgb(Gang.color(q.c)) e.Thickness=2 e.Parent=f
        local function t(n,s_,y,h,z,col,font) local l=Instance.new("TextLabel") l.Name=n l.BackgroundTransparency=1 l.Position=UDim2.fromOffset(12,y) l.Size=UDim2.fromOffset(276,h) l.Text=s_ l.TextSize=z l.Font=font l.TextColor3=rgb(col) l.TextTruncate=Enum.TextTruncate.AtEnd l.Parent=f end
        t("Name",Gang.name(q.n),8,20,17,Gang.color(q.c),Enum.Font.GothamBlack) t("Who",q.who.." зовёт вас в банду",29,18,13,0xDCE1E7,Enum.Font.GothamMedium)
        for i,b in ipairs({{"Yes","ВСТУПИТЬ",Gang.color(q.c),0x14171B,function() K.ask("join",q.id) end},{"No","НЕТ",0x2C3642,0xF1F4F7,function() end}}) do
            local x=Instance.new("TextButton") x.Name=b[1] x.Position=UDim2.fromOffset(12+(i-1)*142,52) x.Size=UDim2.fromOffset(134,36) x.BackgroundColor3=rgb(b[3]) x.TextColor3=rgb(b[4]) x.Text=b[2] x.TextSize=14 x.Font=Enum.Font.GothamBlack x.BorderSizePixel=0 x.Selectable=false x.Parent=f
            local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,10) u.Parent=x local fn=function() K.asked=nil K.card() b[5]() end x.Activated:Connect(fn) K["press"..b[1]]=fn
        end
    end
    -- ---------- the page in the phone
    local redraw function K.stale() K.fresh=nil if redraw then redraw() end end
    function K.ask(op,a,b)
        if K.busy then return end K.busy=true
        task.spawn(function()
            local net=store:FindFirstChild("GangNet") local ok,r=pcall(function() return net and net:InvokeServer(op,a,b) end) K.busy=nil
            if ok and type(r)=="table" then K.data=r K.fresh=os.clock() if r.why then K.notice=r.why K.good=r.ok K.noticeAt=os.clock() if not redraw then c.say(r.why,nil,3) end end else K.notice="Нет связи. Попробуйте ещё раз" K.good=false K.noticeAt=os.clock() K.fresh=os.clock() end
            if redraw then redraw() end
        end)
    end
    -- u: the tools of the phone: box,text,para,button,scroll,cash,tall,draw,colours
    function K.page(p,w,h,u)
        redraw=u.draw local box,text,para,button,scroll=u.box,u.text,u.para,u.button,u.scroll local P=u.colors
        if not K.fresh or os.clock()-K.fresh>12 then if not K.busy then K.fresh=os.clock() K.ask("view") end end
        local d=K.data if not d then para(p,6,10,w-12,40,"Узнаём, кто держит город…",14,P.dim) return end
        local note=K.noticeAt and os.clock()-K.noticeAt<6 and K.notice or nil
        local y=0
        local function peace(yy) -- the switch at the end of the page
            local r=box(p,0,yy,w,44,P.panel,0,12) r.Name="PeaceCard" text(r,12,5,w-150,18,d.peace and "МИРНЫЙ РЕЖИМ ВКЛЮЧЁН" or "СТРЕЛЬБА МЕЖДУ ИГРОКАМИ",12,d.peace and P.mint or P.paper,u.left,u.heavy)
            text(r,12,23,w-150,16,d.fresh and "Новичков не трогают ещё "..ceil(d.fresh/60).." мин" or d.peace and "Вас не ранят, и вы никого" or "Вас могут ранить, и вы можете",11,P.dim)
            button(r,w-128,6,120,32,d.peace and "ВЫКЛЮЧИТЬ" or "МИРНЫЙ РЕЖИМ",11,P.line,P.paper,function() K.ask("peace",not d.peace) end).Name="PeaceToggle"
        end
        if not d.me then
            text(p,0,y,w,20,note or "СОБЕРИТЕ СВОЮ БАНДУ",note and 13 or 15,note and (K.good and P.mint or P.amber) or P.paper,u.left,u.heavy).Name="GangTitle" y+=24
            local rows={} for _,q in ipairs(d.asks) do rows[#rows+1]={q=q,asked=true} end for _,q in ipairs(d.gangs) do local seen for _,o in ipairs(d.asks) do seen=seen or o.id==q.id end if not seen then rows[#rows+1]={q=q} end end
            if not K.pick.n then K.pick.n=1+(player.UserId%#Gang.NAMES) K.pick.c=1+(player.UserId%#Gang.COLORS) end
            local a=box(p,0,y,w,132,P.panel,0,14) a.Name="GangMake" local col=Gang.color(K.pick.c)
            local flag=box(a,12,12,w-24,42,col,0,10) text(flag,46,0,w-24-92,42,Gang.name(K.pick.n),17,0x14171B,u.mid,u.heavy).Name="GangName"
            local function step(q) K.pick.n=(K.pick.n-1+q)%#Gang.NAMES+1 u.draw() end
            button(flag,3,3,40,36,"‹",22,0x14171B,0xFFFFFF,function() step(-1) end).Name="GangPrev" button(flag,w-24-43,3,40,36,"›",22,0x14171B,0xFFFFFF,function() step(1) end).Name="GangNext"
            local n=#Gang.COLORS local s=min(36,floor((w-24-138-(n-1)*4)/n)) if u.tall then s=min(34,floor((w-24-(n-1)*6)/n)) end
            local gap=u.tall and (w-24-n*s)/(n-1) or 4
            for i,k in ipairs(Gang.COLORS) do local b=button(a,12+(i-1)*(s+gap),62+(u.tall and 0 or (62-s)/2),s,s,i==K.pick.c and "✓" or "",16,k,0x14171B,function() K.pick.c=i u.draw() end) b.Name="GangColor"..i end
            if u.tall then a.Size=UDim2.fromOffset(w,158) button(a,12,108,w-24,42,"СОЗДАТЬ БАНДУ",14,P.amber,P.ink,function() K.ask("make",K.pick.n,K.pick.c) end).Name="GangCreate" y+=26
            else button(a,w-138,70,126,46,"СОЗДАТЬ",14,P.amber,P.ink,function() K.ask("make",K.pick.n,K.pick.c) end).Name="GangCreate" end
            y+=140 local lh=max(40,h-y-50) local list=scroll(p,0,y,w,lh,max(1,#rows)*50) list.Name="GangList"
            if #rows==0 then para(list,6,4,w-24,60,"Банда держит районы: касса копит деньги, свои не ранят друг друга, на карте ваши флаги. Берите друзей или начните один.",13,P.dim) end
            for i,o in ipairs(rows) do local r=box(list,0,(i-1)*50,w-12,45,o.asked and 0x2A2114 or P.panel,0,12) box(r,10,10,25,25,Gang.color(o.q.c),0,7) text(r,46,5,w-190,18,Gang.name(o.q.n),14,P.paper,u.left,u.heavy) text(r,46,24,w-190,16,(o.asked and "Вас зовут  •  " or "").."В банде "..o.q.k.." из "..Gang.MAX,11,P.dim)
                button(r,w-126,5,106,35,"ВСТУПИТЬ",12,o.asked and P.amber or P.line,o.asked and P.ink or P.paper,function() K.ask("join",o.q.id) end).Name="GangJoin"..i end
            peace(h-46) return
        end
        local me=d.me local col=Gang.color(me.c)
        local a=box(p,0,0,w,54,col,0,14) a.Name="GangHead" text(a,14,6,w-130,24,Gang.name(me.n),18,0x14171B,u.left,u.heavy) local own,till=0,0 for _,z in ipairs(d.turf) do if z.mine then own+=1 till+=z.cash or 0 end end
        text(a,14,30,w-130,18,note or "Районов "..own.." из "..#Gang.ZONES.."  •  в кассах "..cash(till),12,0x14171B,u.left).Name="GangNote" button(a,w-104,9,94,36,"ВЫЙТИ",12,0x14171B,0xFFFFFF,function() if K.sure and os.clock()-K.sure<4 then K.sure=nil K.ask("leave") else K.sure=os.clock() K.notice="Нажмите ещё раз, чтобы выйти" K.noticeAt=os.clock() u.draw() end end).Name="GangLeave"
        y=62
        -- the five districts: whose they are, a tap leads there
        local zw=(w-4*6)/5 for i,z in ipairs(K.zones) do local s=z.now or {} local ours=s.o==me.id local b=button(p,(i-1)*(zw+6),y,zw,46,"",11,ours and col or s.c and Gang.color(s.c) or P.panel,P.paper,function() local L=G.life if L then L.go({kind="mark",icon="●",name="РАЙОН "..z.def.name,p=z.at.Position},true) u.close() end end) b.Name="Turf"..i
            local inkOn=s.c and 0x14171B or P.paper text(b,2,6,zw-4,17,z.def.name,u.tall and 11 or 13,inkOn,u.mid,u.heavy) text(b,2,24,zw-4,15,ours and cash(s.k or 0) or s.o and "ЧУЖОЙ" or "ВЗЯТЬ",u.tall and 10 or 11,s.c and 0x14171B or P.dim,u.mid) end
        y+=54
        local rows={} for _,q in ipairs(d.members) do rows[#rows+1]={q=q} end for _,q in ipairs(d.people) do rows[#rows+1]={q=q,out=true} end
        local list=scroll(p,0,y,w,max(40,h-y-(me.boss and 100 or 52)),#rows*48) list.Name="GangList"
        for i,o in ipairs(rows) do local r=box(list,0,(i-1)*48,w-12,43,P.panel,0,12) box(r,10,12,19,19,o.out and P.line or col,0,9) text(r,40,4,w-180,19,o.q.n,14,P.paper) text(r,40,23,w-180,16,o.out and "Без банды" or o.q.boss and "Главный" or "В банде",11,o.q.boss and P.amber or P.dim)
            if o.out then button(r,w-126,5,106,33,"ПОЗВАТЬ",12,P.amber,P.ink,function() K.ask("ask",o.q.u) end).Name="GangAsk"..o.q.u elseif me.boss and not o.q.boss then button(r,w-126,5,106,33,"ВЫГНАТЬ",11,P.line,P.paper,function() K.ask("kick",o.q.u) end).Name="GangKick"..o.q.u end end
        if me.boss then local yy=h-94 local n=#Gang.COLORS local bw=min(150,w*.42) local s=min(34,floor((w-bw-8-(n-1)*4)/n))
            button(p,0,yy,bw,40,me.closed and "ВХОД: ПО ЗОВУ" or "ВХОД: ДЛЯ ВСЕХ",11,P.line,P.paper,function() K.ask("close",not me.closed) end).Name="GangClose"
            for i,k in ipairs(Gang.COLORS) do button(p,w-(n-i+1)*(s+4)+4,yy+(40-s)/2,s,s,i==me.c and "✓" or "",13,k,0x14171B,function() K.ask("paint",i) end).Name="GangPaint"..i end end
        peace(h-46)
    end
    function K.closed() redraw=nil end K.color=Gang.color
    local wait_=0
    function K.tick(dt)
        if K.asked and os.clock()>K.asked.till then K.asked=nil K.card() end
        if #K.feed>0 and os.clock()-K.feed[1].at>7 then table.remove(K.feed,1) K.paint() end
        wait_-=dt if wait_>0 then return end wait_=.4
        for _,p in ipairs(Players:GetPlayers()) do if p~=player then plate(p,p.Character) end end
        for p,o in pairs(plates) do if not p.Parent then o.g:Destroy() plates[p]=nil end end
    end
    return K
end
return Gang
