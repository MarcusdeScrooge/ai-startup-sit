-- R70. Own helicopters: SKYLINE HELI on LIBERTY FIELD, buying, flying, landing, crashing (kollega).
-- The device of the pilot flies; the server owns money, what is bought, where a parked helicopter stands, and checks every
-- step of a flight (speed, height, area). Parked helicopters travel in the player attribute "Copter", flights as an unreliable
-- stream to those who are near. While he flies, the character itself is held by the server inside the cabin and hidden.
local Copter={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos,abs,min,max,clamp,floor=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.clamp,math.floor
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
Copter.models={
    {id="sparrow",asset="r72_light",title="SPARROW 2",price=450000,seats=2,top=180,climb=42,turn=1.35,grip=1.25,radius=6,tall=13.2,length=42,eye=V(-1.05,5.2,-6.6),color=4,
        text="Лёгкий и вёрткий. Идеален для первых полётов"},
    {id="meridian",asset="r72_mid",title="MERIDIAN 5",price=1100000,seats=5,top=230,climb=48,turn=1.05,grip=.95,radius=8,tall=12.2,length=44,eye=V(-1.15,5.6,-9.6),color=1,
        text="Спокойный, с панорамной кабиной и дорогим салоном"},
    {id="nocturne",asset="r72_big",title="NOCTURNE 7",price=2400000,seats=7,top=270,climb=56,turn=.95,grip=.85,radius=9,tall=22.4,length=58,eye=V(-1.6,6.4,-14.5),color=2,
        text="Самый быстрый. Тонированные стёкла, места для всей компании"},
}
-- R91: the flying scooter of the special collection (module Perks). Not in the hall: it comes when it is called, wherever he stands
Copter.BIKE={id="skybee",asset="r91_scooter",bike=true,about=true,title="SKYBEE",price=0,seats=1,top=215,fast=1.6,climb=60,turn=2.2,grip=2.1,radius=2.6,tall=5.2,length=12,eye=V(0,6.15,-.35),color=1,spool=.8,text="Летающий мопед"}
-- R106: the jet ski of CORAL BAY (module Coral): lent for nothing at a landing stage. It is one more machine that a player steers from outside,
-- so it uses all that the helicopters have: the wire, the seat, the stick. It moves on the water (Copter.glide).
Copter.SKI={id="bayski",asset="bay_ski",bike=true,ski=true,title="BAY 9",price=0,seats=1,top=126,fast=1.42,climb=0,turn=2.6,grip=1.2,radius=2.6,tall=4,length=12,eye=V(0,5,.4),color=1,spool=.6,text="Гидроцикл"}
Copter.SEA=-6
Copter.stages={{4470,3.6,1292,4470,1316,pi},{3960,3.6,452,3951,440,0}} -- where one stands, where the machine waits, its nose
Copter.assets={{"r91_scooter",86576433161173},{"r72_light",97247192153531},{"r72_mid",102796490621446},{"r72_big",132748759853928},{"r171_jet_honda",96072603107363},{"r171_jet_phenom",129188349275786},{"r171_jet_g650",106572070973179},{"r178_jet_global7",81267661429701},{"r178_wing_honda",76843924907457},{"r178_wing_phenom",83708679996872},{"r178_wing_g650",113144668137589},{"r178_wing_global7",95891642257002},{"r171_palm",72134465751147}}
Copter.colors={{"БЕЛЫЙ",0xE9EDF0},{"ЧЁРНЫЙ",0x121417},{"ГРАФИТ",0x4A5058},{"СИНИЙ",0x16457E},{"БОРДОВЫЙ",0x6E1420},{"ЗЕЛЁНЫЙ",0x1D4A38},{"ПЕСОЧНЫЙ",0xC2A878},{"ОРАНЖЕВЫЙ",0xD9691E}}
-- the second colour: stripe and nose, by the number of the first
Copter.second={0x3A4048,0xB08D4F,0xE4E8EB,0xF0F2F4,0xD8C49A,0xD8C49A,0x4A3A2A,0x1A1C1F}
Copter.CEILING=1500
-- R72: helidecks on the houses that have flats. x, height of the deck, z; foot: the roof its legs stand on; side: a deck held by
-- brackets beside a tower that ends in a needle
Copter.decks={
    studio={-427,203,1181,foot=188},loft={-1025,172,1184,foot=158},penthouse={-110,298,1178,foot=284},hudson={-2370,870,4064,foot=776},
    park432={1420,1060,663,foot=1045},chrysler={1640,632,3102,side={1640,3066}},empire={-71,680,4100,side={-71,4066}},
    parktower={-1015,1205,245,foot=1190},beach={3150,.42,1409,garden=true},
    horizon={-3500,356,1640,foot=345}, -- R99: TIDE TOWER; SOLITUDE and its terminal on LUNA SHORE: round pads on the ground
    isle={-4057.6,.42,4366,garden=true,pad=true},terminal={-3535,.42,960,garden=true,pad=true,of="isle"},
    azur={5512,.42,1005,garden=true,pad=true,name="VILLA AZUR"}, -- R106: beside the villa on the beach of CORAL BAY
    brick={885,162,813,foot=146},kyoto={250,246,2128,foot=230},duplex={-715,302,1978,foot=286}, -- R92 -- R80: the pad in the garden; the platform in the sea is gone
}
Copter.DECK=66
-- R99: the air taxi. SOLITUDE is reached only through the air: who has no machine of his own is flown there and back
Copter.TAXI={there={to="isle",from="terminal",cost=1500,title="SOLITUDE"},back={to="terminal",from="isle",cost=0,title="REDWATER"}}
Copter.FLIGHT=15
Copter.REPAIR=5000
Copter.center=V(6415,0,2905)
Copter.stands={V(6270,1.2,2890),V(6415,1.2,2890),V(6560,1.2,2890)}
Copter.pads={V(6261,.35,3160),V(6415,.35,3160),V(6569,.35,3160),V(6261,.2,3330),V(6415,.2,3330),V(6569,.2,3330)}
local byId={} for i,m in ipairs(Copter.models) do byId[m.id]=m m.index=i end
byId[Copter.BIKE.id]=Copter.BIKE byId[Copter.SKI.id]=Copter.SKI
-- R171: private jets and the far island (modules Jets, Solara)
local Jets,Solara=require(script.Parent:WaitForChild("Jets")),require(script.Parent:WaitForChild("Solara")) Copter.Jets=Jets
for _,m in ipairs(Jets.models) do byId[m.id]=m end Jets.colors=Copter.colors
do local q=Solara.STAGE Copter.stages[3]={Solara.AT.X+q[1],q[2],Solara.AT.Z+q[3],Solara.AT.X+q[4],Solara.AT.Z+q[5],q[6]} end
Copter.TAXI.solara={to="solara",from="liberty",cost=1500,title="CAYO SOLARA",jet=true} Copter.TAXI.liberty={to="liberty",from="solara",cost=0,title="НЬЮ-ЙОРК",jet=true}
Copter.byId=byId
local function finite(n,limit) return type(n)=="number" and n==n and abs(n)<=limit end
-- "sparrow;4;x;y;z;yaw"
function Copter.pack(id,color,x,y,z,yaw) return string.format("%s;%d;%.1f;%.2f;%.1f;%.3f",id,color,x,y,z,yaw) end
function Copter.read(s)
    if type(s)~="string" then return nil end
    local id,color,x,y,z,yaw=string.match(s,"^(%a+);(%d+);(%-?[%d%.]+);(%-?[%d%.]+);(%-?[%d%.]+);(%-?[%d%.]+)$")
    if not byId[id] then return nil end
    return {id=id,m=byId[id],color=tonumber(color),x=tonumber(x),y=tonumber(y),z=tonumber(z),yaw=tonumber(yaw)}
end
-- R98: the rockets of the bike: four in the tubes, a new one every 2.2 seconds. The server fires them like every other rocket.
Copter.ROCKET={title="РАКЕТА SKYBEE",damage=150,arc=330,drop=6,radius=13,range=900,zero=0,agile=2.6} -- R143: agile: it follows its target, so many radians a second
Copter.TUBES,Copter.RELOAD,Copter.PACE=4,2.2,.3
function Copter.tubes(n,since) return min(Copter.TUBES,n+max(0,since)/Copter.RELOAD) end
-- One step of a flight, checked: may it get from a to b in dt seconds?
function Copter.legal(m,a,b,dt)
    local flat=math.sqrt((a.x-b.x)^2+(a.z-b.z)^2)
    return flat<=m.top*(m.fast or 1)*1.12*dt+14 and abs(a.y-b.y)<=(m.climb*1.5+20)*dt+12
end
-- ===================================================================== server
function Copter.server(c)
    local R,X=c.R,c.R.origin
    local players=game:GetService("Players")
    local net=Instance.new("RemoteEvent") net.Name="CopterNet" net.Parent=c.store
    local wire=Instance.new("UnreliableRemoteEvent") wire.Name="CopterFly" wire.Parent=c.store
    local S={fly={},net=net,was={}}
    local function shelf(p)
        local pr=c.profile[p]
        if not pr then return nil end
        pr.life=type(pr.life)=="table" and pr.life or {}
        local h=pr.life.heli
        if type(h)~="table" then h={own={}} pr.life.heli=h end
        if type(h.own)~="table" then h.own={} end
        return h,pr
    end
    local function touch(p) local pr=c.profile[p] if pr then pr.rev=(pr.rev or 0)+1 c.dirty[p]=true end end
    local function tell(p,op,...) net:FireClient(p,op,...) end
    local function show(p)
        local h=shelf(p)
        if not h then return end
        if (h.on==Copter.SKI.id or h.own[Copter.SKI.id]) and not S.was[p] then S.stow(p) return end -- R106: left over from another day
        do -- R80: a machine left on the old platform in the sea waits in the garden now
            local a,d=h.at,Copter.decks.beach
            if type(a)=="table" and finite(a[1],9000) and finite(a[3],9000) and finite(a[2],1600) and (a[1]-3384)^2+(a[3]-1240)^2<42^2 and a[2]<14 then h.at={d[1],d[2]+.05,d[3],0} touch(p) end
        end
        local own={}
        for id,color in pairs(h.own) do if byId[id] then own[#own+1]=id..":"..tostring(color) end end
        table.sort(own)
        p:SetAttribute("Copters",table.concat(own,","))
        local at=h.at
        if h.on and h.own[h.on] and type(at)=="table" and finite(at[1],30000) and finite(at[2],1600) and finite(at[3],9000) and finite(at[4],100) then
            p:SetAttribute("Copter",Copter.pack(h.on,h.own[h.on],X+at[1],at[2],at[3],at[4]))
        else p:SetAttribute("Copter",nil) end
    end
    S.show=show
    local function freePad(p)
        for _,pad in ipairs(Copter.pads) do
            local taken=false
            for _,q in ipairs(players:GetPlayers()) do if q~=p then
                local o=Copter.read(q:GetAttribute("Copter"))
                if o and (o.x-X-pad.X)^2+(o.z-pad.Z)^2<40^2 then taken=true break end
            end end
            if not taken then return pad end
        end
        return Copter.pads[#Copter.pads]
    end
    local function toPad(p,id)
        local h=shelf(p)
        if not h or not h.own[id] then return false end if byId[id].jet then return S.jets.park(p,id) end
        local pad=freePad(p)
        h.on=id h.at={pad.X,pad.Y,pad.Z,0} touch(p) show(p)
        return true
    end
    function S.home(p) return Copter.decks[p:GetAttribute("Home") or "studio"] and (p:GetAttribute("Home") or "studio") or "studio" end
    local function toHome(p,id) -- like the car in the car park: it waits on the roof of the house he lives in
        local h=shelf(p) id=id or h and h.on
        if not h or not id or not h.own[id] or S.fly[p] then return false end if byId[id].jet then return S.jets.park(p,id) end
        local d=Copter.decks[S.home(p)]
        h.on=id h.at={d[1],d[2]+.05,d[3]+(d.side and 0 or 4),0} touch(p) show(p)
        return true
    end
    S.toHome=toHome
    function S.swap(p) -- the next of his machines comes to the deck
        local h=shelf(p) if not h then return end
        local list={} for _,m in ipairs(Copter.models) do if h.own[m.id] then list[#list+1]=m.id end end
        if #list==0 then tell(p,"note","ВЕРТОЛЁТ МОЖНО КУПИТЬ В SKYLINE HELI, В АЭРОПОРТУ") return end
        local at=table.find(list,h.on or "") or 0
        local q=Copter.read(p:GetAttribute("Copter")) local d=Copter.decks[S.home(p)]
        local here=q and (q.x-X-d[1])^2+(q.z-d[3])^2<40^2
        toHome(p,list[here and at%#list+1 or math.max(at,1)])
    end
    function S.lend(p,id) -- his own machine comes to another pad that belongs to his home (the terminal of SOLITUDE)
        local h=shelf(p) local d=Copter.decks[id] if not h or not d or S.fly[p] then return end
        if h.on and byId[h.on] and byId[h.on].jet then h.on=nil for _,m in ipairs(Copter.models) do if h.own[m.id] then h.on=m.id end end end
        if not h.on or not h.own[h.on] or h.on==Copter.BIKE.id then tell(p,"note","ВЕРТОЛЁТ МОЖНО КУПИТЬ В SKYLINE HELI, В АЭРОПОРТУ") return end
        h.at={d[1],d[2]+.05,d[3],0} touch(p) show(p)
    end
    S.taxis={}
    function S.taxi(p,way,free,after)
        local w=Copter.TAXI[way] local root,hum=c.rootOf(p) if not w or S.taxis[p] or S.fly[p] or not root or not hum or hum.Health<=0 or p:GetAttribute("OnFoot")~=true or p:GetAttribute("InScene") or p:GetAttribute("Ride") then return false end
        if c.stars(p)>0 then tell(p,"note","С РОЗЫСКОМ АЭРОТАКСИ НЕ ВЗЛЕТИТ. СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ") return false end
        if not free and w.cost>0 and not c.Economy.spend(p,w.cost,"airtaxi") then tell(p,"note","АЭРОТАКСИ СТОИТ $"..w.cost) return false end
        pcall(function() hum:UnequipTools() end) hum.Sit=false
        local at=S.lifts[w.to] local flight={way=way,t=os.clock()} S.taxis[p]=flight
        for _,k in ipairs({"InApartment","InParking"}) do p:SetAttribute(k,false) end
        root.AssemblyLinearVelocity=Vector3.zero root.Anchored=true root.CFrame=at p:SetAttribute("Taxi",way)
        function flight.done()
            if S.taxis[p]~=flight then return end
            S.taxis[p]=nil if not p.Parent then return end p:SetAttribute("Taxi",nil)
            local r,h2=c.rootOf(p) if r and h2 and h2.Health>0 then r.CFrame=at r.Anchored=false if after then after(p) end end
        end
        task.delay(w.jet and 17 or Copter.FLIGHT,flight.done)
        return true
    end
    function S.skip(p) local f=S.taxis[p] if f and os.clock()-f.t>1.6 then f.done() end end
    local function atCenter(p)
        local root=c.rootOf(p)
        return p:GetAttribute("OnFoot")==true and root and (root.Position-V(X+6415,0,2960)).Magnitude<330
    end
    local function release(p,at) -- the character steps out beside the machine
        S.fly[p]=nil p:SetAttribute("Flying",nil)
        local root,hum=c.rootOf(p)
        if root and at then
            root.CFrame=at root.AssemblyLinearVelocity=Vector3.zero root.Anchored=false
            if hum then hum.Sit=false end
        end
    end
    function S.buy(p,id,color)
        local m=byId[id]
        if not m or not finite(color,99) or not Copter.colors[color] or not (m.jet and S.jets.near(p,Jets.HALL,330) or not m.jet and atCenter(p)) or S.fly[p] then return end
        local h,pr=shelf(p)
        if not h then return end
        if h.own[id] then
            h.own[id]=color touch(p)
            toPad(p,id) tell(p,"pad",id) return
        end
        if pr.readOnly then tell(p,"note","ПОКУПКИ СЕЙЧАС НЕ СОХРАНЯЮТСЯ. ПОПРОБУЙТЕ ПОЗЖЕ") return end
        if c.Economy.get(p)<m.price or not c.Economy.spend(p,m.price,"copter") then tell(p,"note","НЕ ХВАТАЕТ ДЕНЕГ") return end
        h.own[id]=color touch(p) toPad(p,id)
        if c.saveWallet then task.spawn(c.saveWallet,p) end
        tell(p,"bought",id)
    end
    function S.board(p)
        local o=Copter.read(p:GetAttribute("Copter"))
        local root,hum=c.rootOf(p)
        if S.fly[p] or not o or not root or not hum or hum.Health<=0 or p:GetAttribute("OnFoot")~=true then return end
        if (root.Position-V(o.x,o.y+4,o.z)).Magnitude>(o.m.jet and o.m.length*.62+12 or o.m.ski and 42 or 26) then return end
        pcall(function() hum:UnequipTools() end)
        p:SetAttribute("CopterHP",nil) S.fly[p]={m=o.m,id=o.id,color=o.color,x=o.x,y=o.y,z=o.z,yaw=o.yaw,t=os.clock(),bad=0}
        root.Anchored=true root.CFrame=C(o.x,o.y+4,o.z)
        p:SetAttribute("Flying",o.id)
        tell(p,"fly",o.id)
    end
    function S.move(p,x,y,z,yaw,pitch,roll)
        local f=S.fly[p]
        if not f or not (finite(x,60000) and finite(y,2000) and finite(z,9000) and finite(yaw,1e4) and finite(pitch,2) and finite(roll,2)) then return end
        local t=os.clock() local dt=t-f.t
        if dt<.04 then return end
        local b={x=x,y=y,z=z}
        if f.falling then f.x,f.y,f.z,f.yaw,f.t=x,min(y,f.y+1),z,yaw,t local r=c.rootOf(p) if r then r.CFrame=C(x,f.y+4,z) end for _,q in ipairs(players:GetPlayers()) do if q~=p then wire:FireClient(q,p.UserId,x,f.y,z,yaw,pitch,roll) end end return end
        if y<-8 or y>Copter.CEILING+25 or x<X-5700 or x>X+30000 or z<-6000 or z>7800 or not Copter.legal(f.m,f,b,min(dt,2)) then
            f.bad+=1
            if f.bad>=6 then f.bad=0 f.t=t tell(p,"back",f.x,f.y,f.z,f.yaw) end
            return
        end
        if f.m.jet then f.v=(V(x,y,z)-V(f.x,f.y,f.z)).Magnitude/max(dt,.05) f.pitch,f.roll=pitch,roll end
        f.bad=max(0,f.bad-1) f.x,f.y,f.z,f.yaw,f.t=x,y,z,yaw,t
        local root,hum=c.rootOf(p)
        if not root or not hum or hum.Health<=0 then S.cancel(p) return end
        root.CFrame=C(x,y+4,z)*A(0,-yaw,0) if f.m.jet and S.cabin then S.cabin.carry(p) end
        for _,q in ipairs(players:GetPlayers()) do if q~=p then
            local r=c.rootOf(q)
            if r and (r.Position.X-x)^2+(r.Position.Z-z)^2<2600^2 then wire:FireClient(q,p.UserId,x,y,z,yaw,pitch,roll) end
        end end
    end
    function S.land(p,x,y,z,yaw)
        local f=S.fly[p]
        if f and f.m.ski then local q=Copter.stages[1] for _,w in ipairs(Copter.stages) do if (w[1]+X-f.x)^2+(w[3]-f.z)^2<(q[1]+X-f.x)^2+(q[3]-f.z)^2 then q=w end end S.dock(p) release(p,C(X+q[1],q[2],q[3])) return end
        if not f or f.falling or not (finite(x,60000) and finite(y,2000) and finite(z,9000) and finite(yaw,1e4)) then return end
        if (V(x,y,z)-V(f.x,f.y,f.z)).Magnitude>30 then tell(p,"back",f.x,f.y,f.z,f.yaw) return end
        local h=shelf(p)
        if h then h.on=f.id h.at={x-X,y,z,yaw%(2*pi)} touch(p) end
        show(p) if f.m.jet then S.jets.landed(p,f) if S.cabin and S.cabin.of[p] then S.cabin.drop(p) end end
        release(p,C(x,y+3.4,z)*A(0,-yaw,0)*(f.m.out and C(f.m.out) or C(-f.m.radius-3.5,0,-4)))
        if c.landed then c.landed(p,x-X,y,z) end
    end
    function S.rocket(p,aim,n)
        local f=S.fly[p]
        if not f or not f.m.bike or f.m.ski or not c.launch or typeof(aim)~="Vector3" or aim~=aim then return false end
        local t=os.clock() local n=Copter.tubes(f.tubes or Copter.TUBES,t-(f.tubesAt or 0))
        if n<1 or t-(f.shotAt or -9)<Copter.PACE-.1 then return false end
        local from=V(f.x,f.y+2.6,f.z) local d=aim-from
        if d.Magnitude<5 or d.Magnitude>2200 then return false end
        f.tubes,f.tubesAt,f.shotAt=n-1,t,t
        local params=RaycastParams.new() params.FilterDescendantsInstances={p.Character} params.RespectCanCollide=true
        local dir=d.Unit local wall=workspace:Raycast(from,dir*9,params)
        c.launch(p,nil,"rocket",Copter.ROCKET,wall and wall.Position-dir*.6 or from+dir*9,dir,params,type(n)=="number" and n==n and {n=n,at=aim} or nil)
        return true
    end
    function S.cancel(p) -- leaves, dies: the machine goes home
        local f=S.fly[p]
        if not f then return end
        S.fly[p]=nil p:SetAttribute("Flying",nil) if S.cabin and S.cabin.of[p] then S.cabin.drop(p) end
        if f.m.ski then S.dock(p) elseif f.m.bike then S.stow(p) else toHome(p,f.id) end
    end
    function S.ski(p,n) -- R106: a jet ski from stage n
        local w=Copter.stages[n] local root,hum=c.rootOf(p) if not w or S.fly[p] or not root or not hum or hum.Health<=0 or p:GetAttribute("OnFoot")~=true or p:GetAttribute("Jail") then return false end
        if (root.Position-V(X+w[1],w[2],w[3])).Magnitude>30 then return false end
        local h=shelf(p) if not h then return false end if not S.was[p] then S.was[p]={on=h.on,at=h.at} end
        h.own[Copter.SKI.id]=1 h.on=Copter.SKI.id h.at={w[4],Copter.SEA,w[5],w[6]} show(p)
        task.delay(.35,function() if p.Parent and S.was[p] and not S.fly[p] then S.board(p) if not S.fly[p] then S.dock(p) end end end) return true
    end
    function S.dock(p) -- the ski is given back; what he had before is his machine again
        local h=shelf(p) local w=S.was[p] S.was[p]=nil if not h then return end h.own[Copter.SKI.id]=nil h.on=w and w.on or nil h.at=w and w.at or nil touch(p) show(p)
    end
    function S.stow(p) -- the scooter goes away; his helicopter, if there is one, waits at home again
        local h=shelf(p) if not h then return end h.own[Copter.BIKE.id]=nil h.own[Copter.SKI.id]=nil h.at=nil h.on=nil for _,m in ipairs(Copter.models) do if h.own[m.id] then h.on=m.id end end
        if not (h.on and toHome(p,h.on)) then touch(p) show(p) end
    end
    function S.call(p) -- the scooter lands in front of him
        local root,hum=c.rootOf(p) if S.fly[p] or not root or not hum or hum.Health<=0 or p:GetAttribute("OnFoot")~=true then return tell(p,"note","ВЫЙДИТЕ НА УЛИЦУ") end
        for _,k in ipairs({"InApartment","InParking","InStore","InScene","Studio","Ride"}) do if p:GetAttribute(k) then return tell(p,"note","ВЫЙДИТЕ НА УЛИЦУ") end end
        local h=shelf(p) if not h then return end
        local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances={p.Character} rp.RespectCanCollide=true
        local yaw=select(2,root.CFrame:ToOrientation()) local best
        for k=0,7 do local a=yaw+k*pi/4*(k%2==0 and 1 or -1) local d=V(-sin(a),0,-cos(a)) local hit=workspace:Raycast(root.Position,d*11,rp) if not hit then best=root.Position+d*7.5 break end end
        best=best or root.Position local y=root.Position.Y-3
        h.own[Copter.BIKE.id]=1 h.on=Copter.BIKE.id h.at={best.X-X,y+.05,best.Z,-yaw} show(p) tell(p,"note","SKYBEE ЖДЁТ РЯДОМ С ВАМИ")
        return best
    end
    -- R159: a machine in the air can be shot at. Bullets and rockets: from, dir, len, damage, fade(distance), rocket. Answers 1 or 3 and where
    Copter.HP={copter=850,bike=380}
    function S.hit(p,from,dir,len,damage,fade,rocket)
        local best,bd,at_ for q,f in pairs(S.fly) do if q~=p and not f.m.ski and not f.falling then local at=V(f.x,f.y+2.4,f.z) local l=(at-from):Dot(dir) if l>0 and l<len+(rocket and 4 or 0) and (not bd or l<bd) and (from+dir*l-at).Magnitude<(f.m.bike and 4.4 or 8.5)+(rocket and 3 or 0) then best,bd,at_=q,l,from+dir*l end end end
        if not best then return end if p and c.can then local yes,why=c.can(p,best) if not yes then if why then tell(p,"note",why) end return end end
        return S.wound(best,rocket and 1e6 or damage*(fade and fade(bd) or 1),p),at_
    end
    function S.wound(q,damage,by) -- by: a player, or nil (a gun that belongs to a house)
        local f=S.fly[q] if not f or f.falling then return end local full=f.m.bike and Copter.HP.bike or Copter.HP.copter f.hp=(f.hp or full)-damage f.by=by or f.by local k=max(0,f.hp/full)
        if k<=0 then f.falling=os.clock() q:SetAttribute("CopterHP",0) tell(q,"shot") if by then tell(by,"note",(f.m.bike and "SKYBEE" or f.m.jet and "ДЖЕТ" or "ВЕРТОЛЁТ").." ИГРОКА "..(q.DisplayName or q.Name).." СБИТ") if c.felled then pcall(c.felled,by,q) end end
            task.delay(7,function() if S.fly[q]==f then S.crash(q) end end) return 3 end
        k=floor(k*20+.5)/20 if q:GetAttribute("CopterHP")~=k then q:SetAttribute("CopterHP",k) end return 1
    end
    function S.crash(p)
        local f=S.fly[p]
        if not f then return end
        for _,q in ipairs(players:GetPlayers()) do if q~=p then net:FireClient(q,"boom",V(f.x,f.y,f.z)) end end
        S.cancel(p) if f.m.ski then return end if f.m.jet then S.jets.charter[p]=nil p:SetAttribute("Charter",nil) end
        c.Economy.spend(p,min(f.m.bike and 500 or f.m.jet and 12000 or Copter.REPAIR,c.Economy.get(p)),"copter_repair")
        c.bust(p,"blown")
    end
    Jets.server(c,S,{shelf=shelf,touch=touch,show=show,tell=tell,release=release,read=Copter.read}) -- R171
    net.OnServerEvent:Connect(function(p,op,a,b,d,e) if p:GetAttribute("Jail") then return end
        if S.cabin and S.cabin.ops[op] then S.cabin.ops[op](p,a,b) return end -- R178
        if op=="jetput" then S.jets.put(p,a) return elseif op=="jetskip" then S.jets.skip(p) return elseif op=="jetcall" then S.jets.call(p) return elseif op=="jetcharter" then S.jets.take(p) return elseif op=="jetticket" then local port=S.jets.desk(p) if port then S.taxi(p,port.other.id) end return end
        if op=="buy" and type(a)=="string" then S.buy(p,a,b)
        elseif op=="board" then S.board(p)
        elseif op=="land" then S.land(p,a,b,d,e)
        elseif op=="crash" then S.crash(p)
        elseif op=="rocket" then S.rocket(p,a,b)
        elseif op=="seek" and type(a)=="number" and c.steer then c.steer(p,a,b)
        elseif op=="skip" then S.skip(p)
        elseif op=="ready" then show(p) end
    end)
    -- ---------- the decks themselves: real parts, so that a machine, its pilot and his guests stand on them
    local M=Enum.Material
    local site=Instance.new("Folder") site.Name="NYDHelidecks" site.Parent=workspace
    local function part(cf,x,y,z,h,mat,o)
        local q=Instance.new("Part") q.Anchored=true q.Size=V(x,y,z) q.CFrame=cf q.Color=rgb(h) q.Material=mat or M.Metal q.TopSurface=Enum.SurfaceType.Smooth q.BottomSurface=Enum.SurfaceType.Smooth
        if o then q.CanCollide=false q.CanQuery=false q.CastShadow=false end q.CanTouch=false q.Parent=site return q
    end
    local function beam(a,b,w,h) part(CFrame.lookAt((a+b)*.5,b),w,w,(a-b).Magnitude,h or 0x39414A,M.Metal,true) end
    S.lifts={} for id,q in pairs(Jets.ports(R)) do S.lifts[id]=C(X+q.arrive.X,q.arrive.Y,q.arrive.Z)*A(0,q.face,0) end
    for id,d in pairs(Copter.decks) do
        local D=Copter.DECK local at=C(X+d[1],d[2],d[3]) local top=.8
        local function prompt(at_,action,object,key,off)
            local q=part(at_,1,1,1,0,nil,true) q.Transparency=1
            local r=Instance.new("ProximityPrompt") r.Style=Enum.ProximityPromptStyle.Custom r.ActionText=action r.ObjectText=object r.KeyboardKeyCode=key r.HoldDuration=.2 r.MaxActivationDistance=11 r.RequiresLineOfSight=false r.UIOffset=Vector2.new(0,off or 0) r.Parent=q
            return r
        end
        if d.garden then -- the pad is part of the garden (module Villa): only a post to call the machine to
            if d.pad then -- R99: a round pad of its own: rim, circle, letter, lamps, a sock for the wind
                local function disc(y,r,h,x,color,mat,ghost) part(at*C(0,y,0)*A(0,0,pi/2),h,r*2,r*2,color,mat,ghost).Shape=Enum.PartType.Cylinder end
                disc(-.62,29,1.2,0,0xE8B820,M.Metal) disc(-.6,28.2,1.24,0,0x3A4047,M.Concrete)
                for k=0,31 do local a=k*pi/16 part(at*A(0,a,0)*C(0,.05,-21.5),4.3,.06,1.2,0xF4F6F8,M.SmoothPlastic,true) end
                for _,q in ipairs({-1,1}) do part(at*C(q*5.4,.05,0),2.4,.06,17,0xF4F6F8,M.SmoothPlastic,true) end part(at*C(0,.05,0),9,.06,2.4,0xF4F6F8,M.SmoothPlastic,true)
                for k=0,9 do local a=k*pi/5 local p=part(at*A(0,a,0)*C(0,.3,-28.6),.8,.6,.8,0x62F0A0,M.Neon,true) if k%2==0 then local l=Instance.new("PointLight") l.Color=Color3.fromRGB(120,255,190) l.Range=18 l.Brightness=.9 l.Shadows=false l.Parent=p end end
                local pole=at*C(26,0,-26) part(pole*C(0,6,0),.4,12,.4,0xD8DCE0,M.Metal,true) for k=0,2 do part(pole*C(1.4+k*1.7,11.4,0),1.7,1.7-k*.35,1.7-k*.35,k%2==0 and 0xE8642A or 0xF4F6F8,M.Fabric,true) end
            end
            local post=at*C(d.pad and -33 or -29,0,8)
            part(post*C(0,2,0),1.1,4,1.1,0x23282E,M.Metal) part(post*C(0,4.15,0),1.5,.3,1.5,0xE8B820,M.Metal,true)
            local eye=part(post*C(-.58,3,0),.1,.7,.7,0x62F0A0,M.Neon,true) eye.Name="PadLamp"
            S.lifts[id]=post*C(-4,3.4,0)
            local home=d.of or id
            prompt(post*C(-1.5,3,0),"Поставить мой вертолёт",d.pad and "Площадка "..(d.name or "SOLITUDE") or "Площадка в саду",Enum.KeyCode.R).Triggered:Connect(function(p)
                if S.home(p)~=home then tell(p,"note","ВАШ ВЕРТОЛЁТ ЖДЁТ У ВАШЕГО ДОМА") elseif d.of then S.lend(p,id) else S.swap(p) end
            end)
            for way,w in pairs(Copter.TAXI) do if w.from==id then
                local r=prompt(post*C(-1.5,3,-2.4),"Аэротакси  •  "..w.title,w.cost>0 and "$"..w.cost.."  •  хозяину бесплатно" or "Бесплатно",Enum.KeyCode.T,76) r.Name="AirTaxi" r.HoldDuration=.5
                r.Triggered:Connect(function(p) local root=c.rootOf(p) if root and (root.Position-post.Position).Magnitude<20 then S.taxi(p,way,S.home(p)==home) end end)
            end end
            continue
        end
        part(at*C(0,-.8,0),D,1.6,D,0x343A41,M.Concrete).Name="Helideck"
        for _,q in ipairs({-1,1}) do
            part(at*C(q*D/2,-.6,0),1,2.2,D+2,0xE8B820,M.Metal,true) part(at*C(0,-.6,q*D/2),D+2,2.2,1,0xE8B820,M.Metal,true)
            part(at*C(q*(D/2+2.6),-2,0)*A(0,0,q*.5),5,.25,D,0x59636D,M.DiamondPlate,true)
        end
        -- circle and letter
        for k=0,31 do local a=k*pi/16 part(at*A(0,a,0)*C(0,.03,-23),4.6,.08,1.2,0xF4F6F8,M.SmoothPlastic,true) end
        for _,q in ipairs({-1,1}) do part(at*C(q*5.4,.03,0),2.4,.08,17,0xF4F6F8,M.SmoothPlastic,true) end part(at*C(0,.03,0),9,.08,2.4,0xF4F6F8,M.SmoothPlastic,true)
        for k=0,7 do local a=k*pi/4 local p=part(at*A(0,a,0)*C(0,.25,-28),.8,.5,.8,0x62F0A0,M.Neon,true) if k%2==0 then local l=Instance.new("PointLight") l.Color=Color3.fromRGB(120,255,190) l.Range=16 l.Brightness=.8 l.Shadows=false l.Parent=p end end
        if d.side then
            for _,q in ipairs({-22,0,22}) do
                beam(at*V(q,-2,D/2-4),V(X+d.side[1]+q*.8,d[2]-44,d.side[2]),2.4) beam(at*V(q,-2,-D/2),at*V(q,-2,D/2),1.8)
            end
            part(C(X+d[1],d[2]-1.8,(d[3]-D/2+d.side[2])/2-3),14,1,math.max(6,d[3]-D/2-d.side[2]+14),0x39414A,M.DiamondPlate)
        else
            local h=d[2]-d.foot
            for _,a in ipairs({-1,1}) do for _,b in ipairs({-1,1}) do part(at*C(a*24,-1.6-h/2,b*20),2.6,h,2.6,0x39414A,M.Metal,true) beam(at*V(a*24,-2,b*20),at*V(-a*24*.2,-h,b*20),1) end end
        end
        -- the lift down
        local box=at*C(-D/2+6,0,-D/2+6)
        part(box*C(0,5,0),9,10,9,0x23282E,M.Metal) part(box*C(0,10.4,0),10,.8,10,0xE8B820,M.Metal)
        for _,q in ipairs({-1,1}) do part(box*C(q*1.7,4.2,4.6),3.3,8.2,.25,0xC6CCD2,M.Metal,true) end
        local call=part(box*C(0,9.3,4.7),6,1,.2,0x101317,M.SmoothPlastic,true)
        local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Back g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=40 g.LightInfluence=0 g.Parent=call
        local w=Instance.new("TextLabel") w.BackgroundTransparency=1 w.Size=UDim2.fromScale(1,1) w.Text="ЛИФТ  •  ДОМОЙ" w.TextScaled=true w.Font=Enum.Font.GothamBold w.TextColor3=Color3.new(1,1,1) w.Parent=g
        S.lifts[id]=box*C(0,3.4,9)
        prompt(box*C(-1.5,4,5),"Спуститься",Copter.title and Copter.title(id) or "Лифт",Enum.KeyCode.E).Triggered:Connect(function(p) if not S.fly[p] and c.down then c.down(p,id) end end)
        prompt(box*C(1.5,4,5),"Поставить мой вертолёт","Площадка дома",Enum.KeyCode.R,76).Triggered:Connect(function(p) if S.home(p)==id then S.swap(p) else tell(p,"note","ВАШ ВЕРТОЛЁТ ЖДЁТ НА КРЫШЕ ВАШЕГО ДОМА") end end)
        -- a wind sock
        local pole=at*C(D/2-4,0,-D/2+4) part(pole*C(0,6,0),.4,12,.4,0xD8DCE0,M.Metal,true) for k=0,2 do part(pole*C(1.4+k*1.7,11.4,0),1.7,1.7-k*.35,1.7-k*.35,k%2==0 and 0xE8642A or 0xF4F6F8,M.Fabric,true) end
    end
    function S.up(p,id) -- from the flat or the car park to the deck; Estate checks that he is there
        local at=S.lifts[id] local root=c.rootOf(p)
        if at and root then return at end
    end
    Copter.live=S
    wire.OnServerEvent:Connect(function(p,x,y,z,yaw,pitch,roll) S.move(p,x,y,z,yaw,pitch,roll) end)
    local function join(p)
        p.CharacterAdded:Connect(function() if S.fly[p] then S.cancel(p) end end)
        task.spawn(function() for _=1,120 do if c.profile[p] or not p.Parent then break end task.wait(.5) end if p.Parent then local h=shelf(p) if h and h.own[Copter.BIKE.id] then S.stow(p) elseif not toHome(p) then show(p) end end end)
    end
    players.PlayerAdded:Connect(join)
    for _,p in ipairs(players:GetPlayers()) do join(p) end
    players.PlayerRemoving:Connect(function(p)
        local f=S.fly[p]
        if f then local h=shelf(p) if h then h.on=f.id h.at={Copter.pads[2].X,Copter.pads[2].Y,Copter.pads[2].Z,0} touch(p) end S.fly[p]=nil end
    end)
    return S
end
-- ===================================================================== the picture of one machine
local LOOK={Glass={0x0E1418,Enum.Material.Glass,.42,.22},Dark={0x1A1C1F,Enum.Material.SmoothPlastic,0,.04},Metal={0x9AA1A8,Enum.Material.Metal,0,.14},
    Seat={0x7A4A2A,Enum.Material.Leather,0,0},Trim={0x23262A,Enum.Material.Fabric,0,0},Rotor={0x17181A,Enum.Material.Metal,0,.05},Tail={0x17181A,Enum.Material.Metal,0,.05}}
-- R106: the picture of the jet ski: a painted model of tools/rooms/coral.py, spray behind it. Same answer as Copter.visual
function Copter.skiVisual(m,parent)
    local store=script.Parent local Rooms=require(store:WaitForChild("Rooms")) local d=Rooms.DATA[m.asset] local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild(m.asset) if not d or not src then return nil end
    local u={m=m,model=Instance.new("Model"),parts={},rel={},frames={},spin=0,rate=0,color=1,bulbs={}} u.model.Name="Copter_"..m.id
    if Rooms.dress(u.model,src,C())==0 then u.model:Destroy() return nil end
    for _,p in ipairs(u.model:GetChildren()) do p.CastShadow=true p.Reflectance=.05 u.parts[#u.parts+1]=p u.rel[#u.rel+1]=p.CFrame end
    local function ghost(name,size,rel) local p=Instance.new("Part") p.Name=name p.Size=size p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Parent=u.model u.parts[#u.parts+1]=p u.rel[#u.rel+1]=rel return p end
    local hull=ghost("Hull",V(3.4,2.4,9.6),C(0,.8,0)) u.hull=hull
    local function spray(p,speed,spread,size,life,dir) local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/smoke_main.dds" e.Color=ColorSequence.new(Color3.fromRGB(244,250,252)) e.LightInfluence=1 e.LightEmission=.1 e.EmissionDirection=dir e.Speed=NumberRange.new(speed*.7,speed) e.SpreadAngle=Vector2.new(spread,spread) e.Acceleration=V(0,-26,0) e.Lifetime=NumberRange.new(life*.6,life) e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size*.35),NumberSequenceKeypoint.new(1,size)}) e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.45),NumberSequenceKeypoint.new(1,1)}) e.Rate=0 e.Parent=p return e end
    local jet=ghost("Jet",V(1.2,.3,.4),C(0,.1,4.9)) local plume=spray(jet,22,9,2.6,.8,Enum.NormalId.Top) local foam=spray(jet,3,60,6.5,1.7,Enum.NormalId.Back) foam.Acceleration=V(0,0,0) local sides={} for _,q in ipairs({-1,1}) do sides[#sides+1]=spray(ghost("Bow",V(.3,.3,2),C(q*1.5,.1,-2.2)),13,16,1.9,.5,q<0 and Enum.NormalId.Left or Enum.NormalId.Right) end
    local whine=Instance.new("Sound") whine.SoundId="rbxassetid://73189333161462" whine.Looped=true whine.RollOffMode=Enum.RollOffMode.InverseTapered whine.RollOffMinDistance=30 whine.RollOffMaxDistance=420 whine.Volume=0 whine.Parent=hull u.whine=whine u.sound=whine
    function u.tint(n) u.color=n end
    function u.pose(cf) u.cf=cf for i,_ in ipairs(u.parts) do u.frames[i]=cf*u.rel[i] end workspace:BulkMoveTo(u.parts,u.frames,Enum.BulkMoveMode.FireCFrameChanged) end
    function u.engine(rate,dt)
        u.rate=rate>u.rate and min(rate,u.rate+dt/m.spool) or max(rate,u.rate-dt/1.2) local k=u.rate local on=k>.02
        local p=u.cf and u.cf.Position if p and u.last and dt>0 then u.v=(u.v or 0)+(clamp((p-u.last).Magnitude/dt,0,220)-(u.v or 0))*min(1,dt*6) end u.last=p local v=on and u.v or 0
        if on~=u.loud then u.loud=on if on then whine:Play() else whine:Stop() end end if on then whine.Volume=.28+.3*clamp(v/m.top,0,1) whine.PlaybackSpeed=.34+.5*clamp(v/m.top,0,1.5)+.05*(u.push or 0) end
        local wet=p and p.Y<Copter.SEA+1.4 and v>9 plume.Rate=wet and v>45 and v*.45 or 0 foam.Rate=wet and v*.32 or 0 for _,e in ipairs(sides) do e.Rate=wet and v>30 and v*.36 or 0 end return on
    end
    u.pose(C(0,-600,0)) u.model.Parent=parent return u
end
-- how it moves: weight, a slide in the bends, jumps from the ramps (W.ramp: height of a ramp there, or nil)
function Copter.glide(m,s,x,y,dt,W)
    local ease=function(old,new,rate) return old+(new-old)*(1-math.exp(-dt*rate)) end local top=m.top*(s.fast or 1)
    s.sx,s.sy=ease(s.sx or 0,x,6),ease(s.sy or 0,y,4) local fx,fz=sin(s.yaw),-cos(s.yaw) local f,q=s.vx*fx+s.vz*fz,s.vx*-fz+s.vz*fx
    s.turn=ease(s.turn or 0,s.sx*m.turn*clamp(.3+abs(f)/52,0,1)*(1-.42*min(1,abs(f)/top))*(f<-2 and -1 or 1)*(s.air and .35 or 1),s.air and 2 or 6) s.yaw+=s.turn*dt
    if not s.air then fx,fz=sin(s.yaw),-cos(s.yaw) f,q=s.vx*fx+s.vz*fz,s.vx*-fz+s.vz*fx f=ease(f,s.sy*(s.sy<0 and top*.24 or top),abs(s.sy)>.08 and (f>top*.97 and .5 or .95) or .42) q=ease(q,0,2.1) s.vx,s.vz=fx*f-fz*q,fz*f+fx*q end
    local nx,nz=s.x+s.vx*dt,s.z+s.vz*dt local ramp=W.ramp and W.ramp(nx,nz) local n
    if not ramp then n=W.block(V(s.x,s.air and s.y or -5,s.z),V(nx,s.air and s.y or -5,nz),m.radius,3) local floorY,_,bed=W.floor(nx,2,nz) floorY=max(floorY,bed or -99) if floorY>-5.3 and s.y<floorY then n=n or -V(s.vx,0,s.vz).Unit end if n and n.X~=n.X then n=nil nx,nz=s.x,s.z end end
    if n then local speed=-(s.vx*n.X+s.vz*n.Z) if speed>0 then s.vx+=n.X*speed*1.35 s.vz+=n.Z*speed*1.35 s.bump=speed end nx,nz=s.x+n.X*.4,s.z+n.Z*.4 end
    local base=max(Copter.SEA,ramp or -99)
    if s.air then s.vy-=58*dt local ny=s.y+s.vy*dt if ny<=base then s.splash=-s.vy s.flight=(s.air_ or 0) s.air=nil ny=base s.vy=0 else s.air_=(s.air_ or 0)+dt end s.y=ny
    elseif base<s.y-.5 and (s.lift or 0)>4 then s.air,s.air_,s.vy=true,0,s.lift*1.06 s.y+=s.vy*dt
    else s.lift=(base-s.y)/dt s.y=base end
    s.x,s.z=nx,nz s.above=s.y-Copter.SEA s.water=true s.ground=false s.pitch=ease(s.pitch or 0,s.air and clamp(s.vy*.011,-.4,.4) or (s.lift or 0)>4 and .22 or .02+.09*clamp(f/top,0,1)*(s.sy>0 and 1 or .3),5) s.roll=ease(s.roll or 0,-s.turn*(.16+.24*clamp(abs(f)/top,0,1)),6)
    return nil
end
function Copter.visual(m,color,parent,G)
    if m.ski then return Copter.skiVisual(m,parent) end
    local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    local src=shelf and shelf:FindFirstChild(m.asset)
    local ref=src and src:FindFirstChild("REF",true)
    if not ref then return nil end
    local k=.2/ref.Size.Y local about=m.about and A(0,pi,0) or C()
    local u={m=m,model=Instance.new("Model"),parts={},rel={},frames={},spin=0,rate=0,paint={}}
    u.model.Name="Copter_"..m.id
    for _,o in ipairs(src:GetDescendants()) do
        if o:IsA("MeshPart") and o~=ref then
            local p=o:Clone()
            local look=not m.bike and LOOK[p.Name]
            p.Size=o.Size*k p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.DoubleSided=true
            if look then
                p.Color=rgb(look[1]) p.Material=look[2] p.Transparency=look[3] p.Reflectance=look[4]
                if p.Name=="Glass" and m.id=="nocturne" then p.Transparency=.12 p.Reflectance=.24 end
            elseif m.bike then p.Material=Enum.Material.SmoothPlastic p.Color=Color3.new(1,1,1) p.Reflectance=.06
            else
                p.Material=Enum.Material.SmoothPlastic p.Reflectance=.2 u.paint[#u.paint+1]=p
                if G and G.carVariants then p.MaterialVariant="NYDCarPaint" end if m.jet then p.Reflectance=.16 end
            end
            p.CastShadow=m.bike or p.Name=="Paint"
            p.Parent=u.model
            u.parts[#u.parts+1]=p u.rel[#u.rel+1]=about*C((o.Position-ref.Position)*k)*o.CFrame.Rotation
            if p.Name=="Tail" then u.tail=u.rel[#u.rel].Position end
        end
    end
    -- solid for people while it stands
    local hull=Instance.new("Part") hull.Name="Hull" hull.Size=V(m.radius*1.05,m.tall*.62,m.radius*2.6) hull.Transparency=1 hull.Anchored=true hull.CanTouch=false hull.CanQuery=false hull.CastShadow=false hull.Parent=u.model
    u.hull=hull u.parts[#u.parts+1]=hull u.rel[#u.rel+1]=C(0,m.tall*.36,-m.radius*.35)
    if m.jet then local r=C(0,m.low+m.body*.9,0) hull.Size=V(m.body*1.9,m.body*1.9,m.length*.86) u.rel[#u.rel]=r local a=Instance.new("Attachment") a.Name="Door" a.CFrame=r:Inverse()*C(-m.body-1.2,m.low+1.6,m.out.Z) a.Parent=hull u.door=a end
    u.bulbs={} local beam,disc
    if m.bike then -- a lamp in front, two jets behind
        local nose=Instance.new("Attachment") nose.CFrame=C(0,1.6,-3)*A(-.1,0,0) nose.Parent=hull
        beam=Instance.new("SpotLight") beam.Angle=54 beam.Range=60 beam.Brightness=0 beam.Color=Color3.fromRGB(255,240,216) beam.Shadows=false beam.Parent=nose u.beam=beam
        u.jets={}
        for _,q in ipairs({-1,1}) do
            local p=Instance.new("Part") p.Name="Jet" p.Shape=Enum.PartType.Cylinder p.Size=V(.5,.62,.62) p.Color=Color3.fromRGB(120,200,255) p.Material=Enum.Material.Neon p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Parent=u.model
            u.parts[#u.parts+1]=p u.rel[#u.rel+1]=C(q*1.27,.86,4.62)*A(0,pi/2,0)
            local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/fire_main.dds" e.LightEmission=1 e.LightInfluence=0 e.Color=ColorSequence.new(Color3.fromRGB(150,215,255),Color3.fromRGB(255,140,60)) e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.75),NumberSequenceKeypoint.new(1,.1)}) e.Transparency=NumberSequence.new(.25,1) e.Lifetime=NumberRange.new(.12,.22) e.Speed=NumberRange.new(16,24) e.SpreadAngle=Vector2.new(5,5) e.EmissionDirection=Enum.NormalId.Left e.Rate=0 e.Parent=p
            u.jets[#u.jets+1]={p=p,e=e}
        end
    else
    -- lights: red on the left, green on the right, a white flash at the tail, a red beacon, a landing lamp under the nose
    local lo,hi=V(0,0,0),V(0,0,0) for k,p in ipairs(u.parts) do if p.Name~="Rotor" and p~=hull then local r,h=u.rel[k].Position,p.Size*.5 lo=V(min(lo.X,r.X-h.X),0,min(lo.Z,r.Z-h.Z)) hi=V(max(hi.X,r.X+h.X),max(hi.Y,r.Y+h.Y),max(hi.Z,r.Z+h.Z)) end end
    local function bulb(at,color,kind,range)
        local p=Instance.new("Part") p.Name="Bulb" p.Shape=Enum.PartType.Ball p.Size=V(.42,.42,.42) p.Color=color p.Material=Enum.Material.SmoothPlastic p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Parent=u.model
        local l=Instance.new("PointLight") l.Color=color l.Range=range l.Brightness=0 l.Shadows=false l.Parent=p
        u.parts[#u.parts+1]=p u.rel[#u.rel+1]=C(at) u.bulbs[#u.bulbs+1]={p=p,l=l,kind=kind}
    end
    local wide=m.radius*.33
    if m.jet then wide=m.span*.49 end bulb(V(-wide-.1,m.tall*(m.jet and .30 or .36),m.jet and m.length*.10 or -1),Color3.fromRGB(255,48,40),"side",m.jet and 16 or 9) bulb(V(wide+.1,m.tall*(m.jet and .30 or .36),m.jet and m.length*.10 or -1),Color3.fromRGB(60,255,110),"side",m.jet and 16 or 9)
    bulb(V(0,m.tall*.62,hi.Z-.5),Color3.fromRGB(255,255,255),"flash",24) bulb(V(0,m.tall*.2,2),Color3.fromRGB(255,40,32),"beacon",20)
    local nose=Instance.new("Attachment") nose.CFrame=C(0,-m.tall*.12,lo.Z*.55)*A(-.55,0,0) nose.Parent=hull
    beam=Instance.new("SpotLight") beam.Angle=46 beam.Range=60 beam.Brightness=0 beam.Color=Color3.fromRGB(255,240,216) beam.Shadows=false beam.Parent=nose u.beam=beam
    -- the turning disc, seen only when the blades are too fast for the eye
    local reach=0 for k,p in ipairs(u.parts) do if p.Name=="Rotor" then reach=max(reach,p.Size.X*.5,p.Size.Z*.5) u.hub=u.rel[k].Position.Y+p.Size.Y*.25 end end
    disc=Instance.new("Part") disc.Name="Disc" disc.Shape=Enum.PartType.Cylinder disc.Size=V(.06,reach*2,reach*2) disc.Color=Color3.fromRGB(34,36,40) disc.Material=Enum.Material.SmoothPlastic disc.Transparency=1 disc.Anchored=true disc.CanCollide=false disc.CanQuery=false disc.CanTouch=false disc.CastShadow=false disc.Parent=u.model
    if m.jet then disc:Destroy() disc=nil else u.parts[#u.parts+1]=disc u.rel[#u.rel+1]=C(0,u.hub or m.tall*.9,0)*A(0,0,pi/2) u.disc=disc end
    end
    -- two voices: the beat of the blades, that carries over the city, and the whine of the turbine, heard close by
    local function voice(id,near_,far)
        local v=Instance.new("Sound") v.SoundId="rbxassetid://"..id v.Looped=true v.RollOffMode=Enum.RollOffMode.InverseTapered v.RollOffMinDistance=near_ v.RollOffMaxDistance=far v.Volume=0 v.Parent=hull return v
    end
    local beat,whine=voice(139082207160935,70,1100),voice(73189333161462,40,360) u.sound=beat u.whine=whine
    function u.tint(n) u.color=n local q=Copter.colors[n] or Copter.colors[1]
        local a=rgb(q[2]) local b=rgb(Copter.second[n] or 0xE4E8EB)
        for _,p in ipairs(u.paint) do p.Color=p.Name=="Accent" and b or p.Name=="Belly" and a:Lerp(Color3.new(),.45) or a if G and G.dark and G.carVariants then local low=G.dark(p.Color) p.MaterialVariant=low and "" or "NYDCarPaint" p.Reflectance=low and .24 or m.jet and .16 or .2 end end end
    function u.pose(cf)
        u.cf=cf
        local main=A(0,u.spin,0)
        for i,p in ipairs(u.parts) do
            local r=u.rel[i]
            if p.Name=="Rotor" then r=main*r
            elseif p.Name=="Tail" then local t=u.tail r=C(t)*A(u.spin*1.7,0,0)*C(-t)*r end
            u.frames[i]=cf*r
        end
        workspace:BulkMoveTo(u.parts,u.frames,Enum.BulkMoveMode.FireCFrameChanged)
    end
    function u.engine(rate,dt) -- 0 stands, 1 full speed; four seconds up, seven seconds down
        u.rate=rate>u.rate and min(rate,u.rate+dt/(m.spool or 4.2)) or max(rate,u.rate-dt/(m.bike and 1.4 or 7))
        local k=u.rate
        u.spin=(u.spin+(k*k*21+k*5)*dt)%(2*pi*200)
        local on=k>.02
        if on~=u.loud then u.loud=on for _,v in ipairs({beat,whine}) do if on then v:Play() else v:Stop() end end end
        if on then
            beat.Volume=((m.bike or m.jet) and 0 or 1.15)*clamp((k-.12)/.7,0,1) beat.PlaybackSpeed=.32+.68*k+.05*(u.load or 0)
            whine.Volume=(m.jet and .8 or m.bike and .55 or .42)*min(1,k*1.6)*(u.calm or 1) whine.PlaybackSpeed=m.bike and .5+.55*k+.18*abs(u.load or 0)+(u.push or 0)*.25 or .35+.65*k
        end
        if disc then disc.Transparency=1-.2*clamp((k-.55)/.4,0,1) end
        if u.jets then for _,j in ipairs(u.jets) do j.p.Transparency=1-.75*k j.e.Rate=k>.1 and 40+50*(u.push or 0) or 0 end end
        u.blink=(u.blink or 0)+dt
        local state=(on and 1 or 0)+(u.blink%1.2<.09 and 2 or 0)+(u.blink%1<.16 and 4 or 0)
        if state~=u.state then u.state=state
            for _,b in ipairs(u.bulbs) do
                local lit=on and (b.kind=="side" or b.kind=="flash" and u.blink%1.2<.09 or b.kind=="beacon" and u.blink%1<.16)
                b.p.Material=lit and Enum.Material.Neon or Enum.Material.SmoothPlastic b.l.Brightness=lit and (b.kind=="flash" and 3 or 1.4) or 0
            end
        end
        beam.Brightness=on and (workspace:GetAttribute("NYDNight") or game:GetService("Lighting").ClockTime<6.6 or game:GetService("Lighting").ClockTime>18.3) and 4 or 0
        return on
    end
    u.tint(color or m.color) u.pose(C(0,-600,0)) u.model.Parent=parent
    return u
end
-- a figure in the pilot's seat, made from the player's own character
local SIT={RightHip={1.45,0,.08},LeftHip={1.45,0,-.08},RightKnee={-1.25,0,0},LeftKnee={-1.25,0,0},RightShoulder={.95,0,.1},LeftShoulder={.8,0,-.1},RightElbow={.45,0,0},LeftElbow={.55,0,0}}
local RIDE={RightHip={.85,0,.3},LeftHip={.85,0,-.3},RightKnee={-.72,0,0},LeftKnee={-.72,0,0},RightShoulder={1.36,0,.05},LeftShoulder={1.36,0,-.05},RightElbow={.06,0,0},LeftElbow={.06,0,0},Waist={-.5,0,0},Neck={.36,0,0}} -- R91: on the scooter
local SKI={RightHip={1.1,0,.34},LeftHip={1.1,0,-.34},RightKnee={-1.15,0,0},LeftKnee={-1.15,0,0},RightShoulder={.98,0,.1},LeftShoulder={.98,0,-.1},RightElbow={.12,0,0},LeftElbow={.12,0,0},Waist={-.42,0,0},Neck={.34,0,0}} -- R106: on the jet ski
local function pilot(char,parent,bike,ski)
    if not char then return nil end
    local ok,m=pcall(function() local was=char.Archivable char.Archivable=true local q=char:Clone() char.Archivable=was return q end)
    if not ok or not m then return nil end
    for _,d in ipairs(m:GetDescendants()) do
        if d:IsA("Tool") or d:IsA("BaseScript") or d:IsA("IKControl") or d:IsA("Sound") then d:Destroy()
        elseif d:IsA("BasePart") then d.CanCollide=false d.CanTouch=false d.CanQuery=false d.Massless=true d.LocalTransparencyModifier=0 end
    end
    for _,d in ipairs(m:GetDescendants()) do
        local s=d:IsA("Motor6D") and (ski and SKI or bike and RIDE or SIT)[d.Name]
        if s then pcall(function() d.C0=d.C0*A(s[1],s[2],s[3]) end) end
    end
    local root,h=m:FindFirstChild("HumanoidRootPart"),m:FindFirstChildOfClass("Humanoid")
    if not root then m:Destroy() return nil end
    if h then h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None h.PlatformStand=true end
    root.Anchored=true m.Name="Pilot" m.Parent=parent
    return m
end
-- ===================================================================== what is under and around a machine
function Copter.world(G,R,skip)
    local X=R.origin
    local W={}
    local rp=RaycastParams.new() rp.RespectCanCollide=true
    function W.filter() -- the server's invisible walls are for people in the street: their heights are not those of the houses
        local t=skip() if not W.covers then W.covers={} for _,p in ipairs(workspace:GetChildren()) do if p.Name=="PatrolCover" and p:IsA("BasePart") then W.covers[#W.covers+1]=p end end end
        for _,p in ipairs(W.covers) do t[#t+1]=p end
        rp.FilterDescendantsInstances=t
    end
    -- height of the ground or roof below (x,z), looking down from y
    function W.floor(x,y,z)
        local best,water=-6,true
        local hit=workspace:Raycast(V(x,y+5,z),V(0,-min(y+40,900),0),rp)
        if hit then best=hit.Position.Y water=hit.Material==Enum.Material.Water or best<-3 end
        if R.space then local h,kind=R.space.sample(x,z) if h>best and h<=y+5 then best=h water=kind=="water" end end
        G.bodiesAt(x,z,0,function(_,_,top) if top<=y+6 and top>best then best=top water=false end end)
        local bed=best if best<-3 then best=-6 water=true end
        return best,water,bed -- bed: what lies under shallow water
    end
    -- first obstacle on the way: normal and the place beside it, or nil
    function W.block(from,to,r,tall)
        local d=to-from
        if d.Magnitude<.001 then return nil end
        local n,safe
        G.bodiesAt(to.X,to.Z,r,function(p,low,top,lx,lz)
            if n or to.Y>top-1.5 or to.Y+tall<low then return end
            local s,cf=p.Size,p.CFrame
            local ox,oz=abs(lx)-s.X*.5-r,abs(lz)-s.Z*.5-r
            if ox>oz then local q=lx<0 and -1 or 1 n=cf:VectorToWorldSpace(V(q,0,0)) local w=cf:PointToWorldSpace(V(q*(s.X*.5+r+.05),0,lz)) safe=V(w.X,to.Y,w.Z)
            else local q=lz<0 and -1 or 1 n=cf:VectorToWorldSpace(V(0,0,q)) local w=cf:PointToWorldSpace(V(lx,0,q*(s.Z*.5+r+.05))) safe=V(w.X,to.Y,w.Z) end
        end)
        if n then return n,safe end
        local flat=V(d.X,0,d.Z)
        if flat.Magnitude>.02 then
            local mid=V(from.X,from.Y+tall*.45,from.Z)
            local hit=workspace:Spherecast(mid,min(r*.62,5),flat+flat.Unit*r*.45,rp)
            if hit and abs(hit.Normal.Y)<.7 then local q=V(hit.Normal.X,0,hit.Normal.Z) if q.Magnitude>.05 then return q.Unit,from end end
        end
        return nil
    end
    -- On foot high above the street: the houses themselves carry him, and the old invisible walls (too high or too low) step aside.
    local up,held,gone=false,{},{}
    function W.high(at)
        local on=at~=nil and at.Y>24
        if not on and not up then return end
        up=on
        local keep={}
        if on then
            for i=-1,1 do for j=-1,1 do G.bodiesAt(at.X+i*26,at.Z+j*26,14,function(p,_,top) if top<at.Y+60 or true then keep[p]=true end end) end end
            for p in pairs(keep) do if not held[p] and p.Parent then held[p]=p.CanCollide p.CanCollide=true end end
            for _,p in ipairs(W.covers or {}) do local q=p.Position if abs(q.X-at.X)<p.Size.X*.5+70 and abs(q.Z-at.Z)<p.Size.Z*.5+70 and not gone[p] then gone[p]=true p.CanCollide=false end end
        end
        for p,was in pairs(held) do if not keep[p] then held[p]=nil if p.Parent then p.CanCollide=was end end end
        for p in pairs(gone) do local q=p.Position if not on or abs(q.X-at.X)>p.Size.X*.5+90 or abs(q.Z-at.Z)>p.Size.Z*.5+90 then gone[p]=nil p.CanCollide=true end end
    end
    return W
end
-- The motion itself, free of pictures: s holds x,y,z,yaw,vx,vy,vz; stick x,y -1..1, lift -1..1. Returns "crash" or nil.
function Copter.step(m,s,x,y,lift,dt,W)
    local top=m.top*(s.fast or 1)
    -- on the ground nothing happens until the rotor turns fast enough
    if s.ground and s.power<.92 then lift=0 end
    local ease=function(old,new,rate) return old+(new-old)*(1-math.exp(-dt*rate)) end
    s.sx,s.sy=ease(s.sx or 0,s.ground and 0 or x,3.2),ease(s.sy or 0,s.ground and 0 or y,2.2) -- the stick has weight
    local flat=math.sqrt(s.vx^2+s.vz^2)
    s.turn=ease(s.turn or 0,s.sx*m.turn*(1-.38*min(1,flat/top)),4)
    s.yaw+=s.turn*dt
    local fx,fz=sin(s.yaw),-cos(s.yaw)
    -- it goes where the disc leans: forward speed follows the nose, a turn carries it sideways a little
    local f,q=s.vx*fx+s.vz*fz,s.vx*-fz+s.vz*fx
    local want=s.ground and 0 or s.sy*(s.sy<0 and top*.32 or top)
    f=ease(f,want,(abs(s.sy)>.08 and .42 or .5)*m.grip) q=ease(q,0,1.15*m.grip)
    s.vx,s.vz=fx*f-fz*q,fz*f+fx*q
    local near_=clamp((s.above or 0)/26,0,1) -- close to the ground everything is gentle
    s.vy=ease(s.vy,lift*m.climb*(lift>0 and .22+.78*near_ or .75),lift~=0 and 1.15 or 1.9)
    local from=V(s.x,s.y,s.z)
    local floorY,water=W.floor(s.x,s.y,s.z)
    local above=s.y-floorY
    if s.vy<0 then s.vy=max(s.vy,-max(5,above*1.25)) end -- the last metres are always soft
    if s.y>Copter.CEILING-60 and s.vy>0 then s.vy*=clamp((Copter.CEILING-s.y)/60,0,1) end
    local to=V(s.x+s.vx*dt,s.y+s.vy*dt,s.z+s.vz*dt)
    local n,safe=W.block(from,to,m.radius,m.tall)
    if n then
        local speed=-(s.vx*n.X+s.vz*n.Z)
        if speed>(m.bike and 118 or 62) then return "crash" end
        if speed>0 then s.vx+=n.X*speed*1.35 s.vz+=n.Z*speed*1.35 s.bump=speed end
        to=V(safe.X,to.Y,safe.Z)
    end
    floorY,water=W.floor(to.X,max(to.Y,s.y),to.Z)
    local rest=water and floorY+5 or floorY+.05
    if to.Y<=rest then
        local flat=math.sqrt(s.vx^2+s.vz^2)
        if not s.ground and (flat>(m.bike and 210 or 95) or s.vy<(m.bike and -75 or -46)) and not water then return "crash" end
        to=V(to.X,rest,to.Z) s.vy=max(0,s.vy)
        s.ground=not water and lift<=0
        if s.ground then s.vx*=max(0,1-dt*5) s.vz*=max(0,1-dt*5) end
    elseif to.Y>rest+.4 then s.ground=false end
    s.x,s.y,s.z=to.X,to.Y,to.Z s.above=s.y-floorY s.water=water
    if lift>0 and s.ground then s.ground=false end
    local ahead=f/top
    s.pitch=ease(s.pitch or 0,s.ground and 0 or -s.sy*.2-ahead*.07+clamp((f-want)/top,-1,1)*.05,2.4)
    s.roll=ease(s.roll or 0,s.ground and 0 or -s.turn*(.1+.42*abs(ahead))+clamp(q/top,-1,1)*.3,2.4)
    return nil
end
-- ===================================================================== device
function Copter.client(c)
    local G,R,player,input=c.G,c.R,c.player,c.input
    local X=R.origin
    local players=game:GetService("Players")
    local net,wire
    local K={flying=nil,shown={},stands={}}
    local folder=Instance.new("Folder") folder.Name="NYDCopters" folder.Parent=workspace
    local W=Copter.world(G,R,function() local t={folder,player.Character} for _,p in ipairs(players:GetPlayers()) do if p.Character then t[#t+1]=p.Character end end return t end)
    K.world=W
    -- ---------- screen
    local gui=Instance.new("ScreenGui") gui.Name="NYDCopter" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=60 gui.Enabled=false
    local ink,mint,amber,white=rgb(0x10161D),rgb(0x7CF0A8),rgb(0xFFBD59),Color3.new(1,1,1)
    local function box(p,ax,ay,x,y,w,h,color,alpha,round)
        local f=Instance.new("Frame") f.AnchorPoint=Vector2.new(ax,ay) f.Position=UDim2.new(ax,x,ay,y) f.Size=UDim2.fromOffset(w,h) f.BackgroundColor3=color f.BackgroundTransparency=alpha f.BorderSizePixel=0
        local u=Instance.new("UICorner") u.CornerRadius=round and UDim.new(.5,0) or UDim.new(0,14) u.Parent=f f.Parent=p return f
    end
    local function word(p,text,size,color,font)
        local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Size=UDim2.fromScale(1,1) t.Text=text t.TextSize=size t.TextColor3=color or white t.Font=font or Enum.Font.GothamBold t.Parent=p return t
    end
    local function button(p,ax,ay,x,y,w,h,text,size,color,alpha)
        local b=Instance.new("TextButton") b.AnchorPoint=Vector2.new(ax,ay) b.Position=UDim2.new(ax,x,ay,y) b.Size=UDim2.fromOffset(w,h) b.BackgroundColor3=color or ink b.BackgroundTransparency=alpha or .2 b.BorderSizePixel=0 b.AutoButtonColor=true
        b.Text=text b.TextSize=size b.TextColor3=white b.Font=Enum.Font.GothamBold
        local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,16) u.Parent=b b.Parent=p return b
    end
    local dash=box(gui,.5,1,0,-18,300,58,ink,.25) local dashText=word(dash,"",19)
    local toast=box(gui,.5,0,0,64,430,40,ink,.2) local toastText=word(toast,"",15) toast.Visible=false
    local limitText=Instance.new("UISizeConstraint") limitText.MaxSize=Vector2.new(600,60) limitText.Parent=toast
    local pad=box(gui,0,1,34,-30,168,168,ink,.45,true) local nub=box(pad,.5,.5,0,0,66,66,white,.35,true)
    local up=button(gui,1,1,-34,-128,104,88,"▲",30) local dn=button(gui,1,1,-34,-30,104,88,"▼",30)
    local out=button(gui,1,1,-152,-30,116,64,"ВЫЙТИ",16,rgb(0x24303C),.1)
    -- R98: the bike: rockets and turbo, a ring on what the rocket will follow
    local shoot=button(gui,1,1,-152,-108,116,110,"РАКЕТА",17,rgb(0xB23A2E),.05) local turbo=button(gui,1,1,-152,-30,116,72,"ТУРБО",17,rgb(0x2C6FB2),.1) shoot.Visible=false turbo.Visible=false
    local pips={} for i=1,Copter.TUBES do local d=Instance.new("Frame") d.AnchorPoint=Vector2.new(.5,1) d.Position=UDim2.new(0,58+(i-(Copter.TUBES+1)/2)*20,1,-12) d.Size=UDim2.fromOffset(14,8) d.BackgroundColor3=white d.BorderSizePixel=0 d.Parent=shoot local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,3) u.Parent=d pips[i]=d end
    local gas=Instance.new("Frame") gas.AnchorPoint=Vector2.new(0,1) gas.Position=UDim2.new(0,14,1,-10) gas.Size=UDim2.fromOffset(88,6) gas.BackgroundColor3=mint gas.BorderSizePixel=0 gas.Parent=turbo
    local ring=Instance.new("Frame") ring.AnchorPoint=Vector2.new(.5,.5) ring.Size=UDim2.fromOffset(44,44) ring.BackgroundTransparency=1 ring.Visible=false ring.Parent=gui do local u=Instance.new("UICorner") u.CornerRadius=UDim.new(1,0) u.Parent=ring local e=Instance.new("UIStroke") e.Name="Edge" e.Thickness=2.5 e.Color=amber e.Parent=ring end
    local keys=box(gui,0,1,24,-22,430,40,ink,.35) local keysText=word(keys,"W S вперёд и назад   •   A D поворот   •   ПРОБЕЛ вверх   •   CTRL вниз   •   F выйти",12,rgb(0xDCE4EA),Enum.Font.GothamMedium)
    gui.Parent=player:WaitForChild("PlayerGui")
    local toastTill=0
    function K.say(text,seconds) toastText.Text=text toast.Visible=true toastTill=os.clock()+(seconds or 3.2) if not K.flying and c.ui then c.ui:message(text,seconds or 3.2,c.now()) end end
    local stick,touch,held,lifts=Vector2.zero,nil,{},{}
    local yawView,pitchView,viewAt=0,.24,-9
    local lookTouch
    local function setStick(pos)
        local mid=pad.AbsolutePosition+pad.AbsoluteSize/2
        local d=(Vector2.new(pos.X,pos.Y)-mid)/(pad.AbsoluteSize.X*.42)
        if d.Magnitude>1 then d=d.Unit end
        stick=Vector2.new(abs(d.X)<.12 and 0 or d.X,abs(d.Y)<.12 and 0 or -d.Y) nub.Position=UDim2.new(.5,d.X*50,.5,d.Y*50)
    end
    pad.Active=true
    pad.InputBegan:Connect(function(io) if (io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1) and not touch then touch=io setStick(io.Position) end end)
    for b,q in pairs({[up]=1,[dn]=-1}) do
        b.InputBegan:Connect(function(io) if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then lifts[io]=q end end)
    end
    input.InputChanged:Connect(function(io)
        if not K.flying then return end
        if touch and (io==touch or touch.UserInputType==Enum.UserInputType.MouseButton1 and io.UserInputType==Enum.UserInputType.MouseMovement) then setStick(io.Position)
        elseif lookTouch and (io==lookTouch.io or lookTouch.mouse and io.UserInputType==Enum.UserInputType.MouseMovement) then
            local d=Vector2.new(io.Position.X,io.Position.Y)-lookTouch.at lookTouch.at+=d
            yawView-=d.X*.006 pitchView=clamp(pitchView+d.Y*.004,-.35,1.1) viewAt=os.clock()
        end
    end)
    input.InputBegan:Connect(function(io,used)
        if not K.flying then return end
        if io.KeyCode==Enum.KeyCode.F and not used then K.leave() end
        if io.UserInputType==Enum.UserInputType.Keyboard then held[io.KeyCode]=true end
        if not used and not lookTouch and (io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton2) then lookTouch={io=io,at=Vector2.new(io.Position.X,io.Position.Y),mouse=io.UserInputType==Enum.UserInputType.MouseButton2} end
    end)
    input.InputEnded:Connect(function(io)
        held[io.KeyCode]=nil lifts[io]=nil
        if io==touch then touch=nil stick=Vector2.zero nub.Position=UDim2.fromScale(.5,.5) end
        if lookTouch and io==lookTouch.io then lookTouch=nil end
    end)
    local boosting,firing=nil,nil
    turbo.InputBegan:Connect(function(io) if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then boosting=io end end)
    shoot.InputBegan:Connect(function(io) if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then firing=io K.rocket() end end)
    input.InputEnded:Connect(function(io) if io==boosting then boosting=nil end if io==firing then firing=nil end end)
    input.InputBegan:Connect(function(io,used) if K.flying and not used and (io.UserInputType==Enum.UserInputType.MouseButton1 or io.KeyCode==Enum.KeyCode.ButtonX) then firing=io K.rocket() end end)
    -- what the rocket goes for: police, other players and their machines first, then any car, close to the middle of the picture; else the point one looks at
    function K.aim()
        local f=K.flying if not f or f.taxi then return end
        local cam=workspace.CurrentCamera.CFrame local from=V(f.s.x,f.s.y+2.6,f.s.z)
        local nose=A(0,-f.s.yaw,0).LookVector local look=(V(nose.X,0,nose.Z)+V(0,cam.LookVector.Y*.55+.02,0)).Unit
        local best,bk,follow
        local function try(p,vel,wide,worth,get)
            local d=p-from local l=d.Magnitude if l<16 or l>700 then return end
            if vel then p+=vel*(l/Copter.ROCKET.arc) d=p-from end
            local a=math.acos(clamp(d.Unit:Dot(look),-1,1)) if a<wide and (not bk or a*worth<bk) then best,bk,follow=p,a*worth,get end
        end
        local street=c.street or {}
        for _,k in ipairs(street.cops or {}) do if not k.dead and k.v then try(V(k.v.x,(k.v.y or 0)+2.2,k.v.z),k.v.speed and V(sin(k.v.yaw),0,-cos(k.v.yaw))*k.v.speed,.5,.5,function() return not k.dead and k.v and V(k.v.x,(k.v.y or 0)+2.2,k.v.z) end) end end
        local force=street.force for _,n in ipairs({"tank","tank2","air"}) do local u=force and force[n] if u and not u.down and u.frame then try(u.frame.Position+V(0,n=="air" and 0 or 4,0),nil,.5,.45,function() return not u.down and u.frame and u.frame.Position+V(0,n=="air" and 0 or 4,0) end) end end
        local gold=c.G and c.G.gold and c.G.gold.bodies and c.G.gold.bodies[2] if gold and gold.m and gold.m.Parent then try(gold.m:GetPivot().Position+V(0,4,0),nil,.5,.45,function() return gold.m.Parent and gold.m:GetPivot().Position+V(0,4,0) end) end -- R153
        for p,o in pairs(K.shown) do if p~=player and o.goal and p:GetAttribute("Flying") then try(o.goal.Position+V(0,3,0),o.speed,.5,.4,function() return p:GetAttribute("Flying") and o.goal and o.goal.Position+V(0,3,0) end) end end
        for _,a in pairs(c.flow and c.flow.remote or {}) do if a.obj and not a.boomed then try(V(a.x,a.y+2.2,a.z),V(a.vx or 0,0,a.vz or 0),.5,.4,function() return a.obj and not a.boomed and V(a.x,a.y+2.2,a.z) end) end end
        for _,a in ipairs(c.flow and c.flow.cars or {}) do if a.obj and not (a.guns and a.guns.burnt) and a.x then try(V(a.x,(a.y or 0)+2,a.z),V(sin(a.yaw or 0),0,-cos(a.yaw or 0))*(a.velocity or 0),.34,1,function() return a.obj and a.x and V(a.x,(a.y or 0)+2,a.z) end) end end
        -- R143: people in the street who are players, on foot
        for _,q in ipairs(game:GetService("Players"):GetPlayers()) do local r=q~=player and q:GetAttribute("OnFoot") and not q:GetAttribute("InApartment") and q.Character and q.Character:FindFirstChild("HumanoidRootPart") if r then try(r.Position,nil,.4,.6,function() return r.Parent and r.Position end) end end
        if best then return best,true,follow end
        local rp=RaycastParams.new() rp.FilterDescendantsInstances={folder,player.Character} rp.RespectCanCollide=false
        local hit=workspace:Raycast(from+look*10,look*680,rp) return hit and hit.Position or from+look*680,false
    end
    function K.tubes() local f=K.flying return f and Copter.tubes(f.tubes or Copter.TUBES,os.clock()-(f.tubesAt or 0)) or 0 end
    function K.rocket()
        local f=K.flying if not f or not f.m.bike or f.m.ski or f.sent or f.s.ground then return false end
        local t=os.clock() local n=K.tubes() if n<1 or t-(f.shotAt or -9)<Copter.PACE then return false end
        local aim,_,follow=K.aim() if not aim then return false end
        K.shots=(K.shots or 0)+1 f.tubes,f.tubesAt,f.shotAt=n-1,t,t f.kick=1 net:FireServer("rocket",aim,follow and K.shots or nil)
        if follow then local shot=K.shots task.spawn(function() for _=1,55 do task.wait(.1) local ok,at=pcall(follow) if not ok or not at then return end net:FireServer("seek",shot,at) end end) end
        return true
    end
    local axes={x=0,y=0,l=0,r=0}
    input.InputChanged:Connect(function(io)
        local d=function(n) return abs(n)<.14 and 0 or n end
        if io.KeyCode==Enum.KeyCode.Thumbstick1 then axes.x,axes.y=d(io.Position.X),d(io.Position.Y)
        elseif io.KeyCode==Enum.KeyCode.ButtonL2 then axes.l=io.Position.Z elseif io.KeyCode==Enum.KeyCode.ButtonR2 then axes.r=io.Position.Z end
    end)
    local function controls()
        local k=Enum.KeyCode
        local x=stick.X+axes.x+((held[k.D] or held[k.Right]) and 1 or 0)-((held[k.A] or held[k.Left]) and 1 or 0)
        local y=stick.Y+axes.y+((held[k.W] or held[k.Up]) and 1 or 0)-((held[k.S] or held[k.Down]) and 1 or 0)
        local l=axes.r-axes.l+((held[k.Space] or held[k.E]) and 1 or 0)-((held[k.LeftControl] or held[k.Q]) and 1 or 0)
        for _,q in pairs(lifts) do l+=q end
        return clamp(x,-1,1),clamp(y,-1,1),clamp(l,-1,1)
    end
    K.controls=controls
    function K.press(x,y,l) stick=Vector2.new(x,y) lifts.test=l~=0 and l or nil end -- for the test player
    -- ---------- everybody's machines
    local function hide(char,on)
        if not char then return end
        for _,d in ipairs(char:GetDescendants()) do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier=on and 1 or 0 end end
    end
    local function drop(o) if o.u then o.u.model:Destroy() end if o.man then o.man:Destroy() end end
    local function sync(p)
        local q=Copter.read(p:GetAttribute("Copter"))
        local o=K.shown[p]
        local mine=p~=player and Copter.read(player:GetAttribute("Copter"))
        if q and mine and not p:GetAttribute("Flying") and (q.x-mine.x)^2+(q.z-mine.z)^2<34^2 and abs(q.y-mine.y)<30 then q=nil end
        if not q then if o then drop(o) K.shown[p]=nil end return end
        if o and (o.id~=q.id or not o.u) then drop(o) o=nil end
        if not o then o={id=q.id,m=q.m} K.shown[p]=o end
        if not o.u then o.u=Copter.visual(q.m,q.color,folder,G) if not o.u then return end end
        if o.u.color~=q.color then o.u.tint(q.color) end
        if not p:GetAttribute("Flying") then
            o.goal=nil o.at=C(q.x,q.y,q.z)*A(0,-q.yaw,0)
            if not o.u.cf or (o.u.cf.Position-o.at.Position).Magnitude>.05 or o.u.rate>0 then o.u.pose(o.at) end
        end
        if p==player and not o.prompt and not o.m.ski then
            local pr=Instance.new("ProximityPrompt") pr.Name="Fly" pr.Style=Enum.ProximityPromptStyle.Custom pr.ActionText=q.m.bike and "Сесть на мопед" or "Сесть за штурвал" pr.ObjectText=q.m.title pr.HoldDuration=.3 pr.MaxActivationDistance=17 pr.RequiresLineOfSight=false pr.Parent=o.u.door or o.u.hull
            pr.Triggered:Connect(function() K.board() end) o.prompt=pr
        end
        o.u.hull.CanCollide=not p:GetAttribute("Flying")
    end
    K.sync=sync
    function K.picture(id) local m=byId[id] local u=m and Copter.visual(m,m.color,nil,G) if not u then return nil end u.pose(C()) u.hull:Destroy() for _,j in ipairs(u.jets or {}) do j.p:Destroy() end return u.model end -- for a shop window
    local function flight(p) -- somebody took off or landed
        local id=p:GetAttribute("Flying")
        local o=K.shown[p]
        hide(p.Character,id~=nil)
        if not o then return end
        if id then
            if not o.man and o.u then o.man=pilot(p.Character,o.u.model,o.m and o.m.bike,o.m and o.m.ski) end
            if o.u then o.u.hull.CanCollide=false end
        else
            if o.man then o.man:Destroy() o.man=nil end
            sync(p)
        end
        if o.prompt then o.prompt.Enabled=id==nil end
    end
    local watched={}
    local function watch(p)
        if watched[p] then return end
        watched[p]=true
        p:GetAttributeChangedSignal("Copter"):Connect(function() sync(p) end)
        p:GetAttributeChangedSignal("Flying"):Connect(function() flight(p) end)
        p:GetAttributeChangedSignal("CopterHP"):Connect(function() -- R159: smoke from a machine that was hit
            local k=p:GetAttribute("CopterHP") local o=K.shown[p] if not k or not o or not o.u then if o then o.smoking=nil end return end
            if k<.55 and o.smoking~=(k<=0) and G.boom then o.smoking=k<=0 G.boom.burn(o.u.hull,C(0,1.5,3),k<=0 and 12 or 45) end
            if p==player and k>0 and k<1 then K.say("ПО ВАМ СТРЕЛЯЮТ  •  ПРОЧНОСТЬ "..floor(k*100+.5).."%",1.6) end
        end)
        if p==player then p:GetAttributeChangedSignal("Taxi"):Connect(function() local way=p:GetAttribute("Taxi") if way then K.ride(way) end end) end
        p.CharacterAdded:Connect(function(ch) task.wait(.3) if p:GetAttribute("Flying") then hide(ch,true) end end)
        sync(p) flight(p)
    end
    players.PlayerAdded:Connect(watch)
    players.PlayerRemoving:Connect(function(p) watched[p]=nil if K.shown[p] then drop(K.shown[p]) K.shown[p]=nil end end)
    task.defer(function() watch(player) for _,p in ipairs(players:GetPlayers()) do watch(p) end end)
    local function seat(o) if o.man and o.man.Parent and not (K.jets and K.jets.cabin and K.jets.cabin.on and K.jets.cabin.on.o==o) then o.man:PivotTo(o.u.cf*C(o.m.ski and V(0,3.85,1.15) or o.m.bike and V(0,4.55,.55) or o.m.eye+V(0,-1.55,.55))) end end
    player.CharacterAdded:Connect(function() task.defer(W.filter) end)
    -- ---------- own flight
    function K.board() if net and not K.flying and player:GetAttribute("OnFoot") then net:FireServer("board") end end
    function K.start(id)
        local q=Copter.read(player:GetAttribute("Copter"))
        local o=K.shown[player]
        if not q or not o or not o.u then if net then net:FireServer("land",q and q.x or 0,q and q.y or 0,q and q.z or 0,q and q.yaw or 0) end return end
        K.flying={o=o,m=o.m,s={x=q.x,y=q.y,z=q.z,yaw=q.yaw,vx=0,vy=0,vz=0,ground=true,power=0},send=0,t=0}
        yawView,pitchView=0,.24 stick=Vector2.zero table.clear(lifts) table.clear(held)
        W.filter()
        c.freeze(true) gui.Enabled=true
        local isTouch=input.TouchEnabled
        if o.m.jet and not K.jets then K.finish() return end pad.Visible=isTouch up.Visible=isTouch and not o.m.ski dn.Visible=isTouch and not o.m.ski keys.Visible=not isTouch
        local low=workspace.CurrentCamera.ViewportSize.Y<520 -- a phone: the stick stays below the purse
        pad.Size=UDim2.fromOffset(low and 138 or 168,low and 138 or 168) pad.Position=UDim2.new(0,low and 26 or 34,1,low and -12 or -30)
        for i,b in ipairs({dn,up}) do b.Size=UDim2.fromOffset(low and 92 or 104,low and 74 or 88) b.Position=UDim2.new(1,low and -24 or -34,1,low and -14-(i-1)*82 or -30-(i-1)*98) end
        K.put={} for _,n in ipairs({"NYDArms","NYDPhotoButton"}) do local g=player.PlayerGui:FindFirstChild(n) if g and g.Enabled then g.Enabled=false K.put[#K.put+1]=g end end -- no gun, crouch and photo buttons at the stick
        if o.m.jet then keysText.Text="W S нос   •   A D крен   •   ПРОБЕЛ газ   •   CTRL тормоз   •   P автопилот   •   L полоса   •   F выйти" K.jets.start(K.flying) return end
        if o.m.ski then keysText.Text="W S A D ход   •   SHIFT турбо   •   F сойти" K.say("ГИДРОЦИКЛ ВАШ  •  ПЕРВЫЕ ВОРОТА СПРАВА ОТ ПРИСТАНИ",4) return end
        keysText.Text=o.m.bike and "W S A D полёт   •   ПРОБЕЛ и CTRL высота   •   SHIFT турбо   •   ЛКМ ракета   •   F выйти" or keysText.Text K.say(o.m.bike and "ДЕРЖИТЕ ВВЕРХ, ЧТОБЫ ВЗЛЕТЕТЬ  •  РАКЕТЫ НАВОДЯТСЯ САМИ" or "ВИНТ РАСКРУЧИВАЕТСЯ. ПОТОМ ДЕРЖИТЕ ВВЕРХ",4)
    end
    function K.finish()
        if not K.flying then return end
        if K.flying.taxi then if K.flying.u then K.flying.u.model:Destroy() end hide(player.Character,false) out.Text="ВЫЙТИ" end
        if K.jets then K.jets.finish() end K.flying=nil gui.Enabled=false touch=nil lookTouch=nil boosting=nil firing=nil shoot.Visible=false turbo.Visible=false ring.Visible=false
        for _,g in ipairs(K.put or {}) do g.Enabled=true end K.put=nil
        workspace.CurrentCamera.FieldOfView=70
        c.freeze(false)
        if c.street then c.street.menu=false end
    end
    -- R99: the air taxi: four shots of one flight. The character already stands at the goal, held by the server
    function K.ride(way)
        local w=Copter.TAXI[way] if K.flying or not w or w.jet and not K.jets then return end
        local jet=w.jet and K.jets.ride(way,w) or nil local m=jet and jet.m or byId.meridian local u=Copter.visual(m,1,folder,G)
        local a,b=Copter.decks[w.from] or {0,0,0},Copter.decks[w.to] or {1,0,0} local from,to=V(X+a[1],a[2],a[3]),V(X+b[1],b[2],b[3]) local d=to-from
        K.flying={taxi=way,jet=jet,m=m,u=u,from=from,to=to,yaw=math.atan2(d.X,-d.Z),t=0,s={x=from.X,y=from.Y,z=from.Z,yaw=0,ground=false}}
        if u then u.rate=.9 u.hull.CanCollide=false u.hull.CanQuery=false end hide(player.Character,true)
        c.freeze(true) gui.Enabled=true pad.Visible=false up.Visible=false dn.Visible=false keys.Visible=false out.Visible=true out.Text="ПРОПУСТИТЬ" ring.Visible=false
        K.put={} for _,n in ipairs({"NYDArms","NYDPhotoButton"}) do local g=player.PlayerGui:FindFirstChild(n) if g and g.Enabled then g.Enabled=false K.put[#K.put+1]=g end end
        dashText.Text=(jet and "РЕЙС     " or "АЭРОТАКСИ     ")..w.title
    end
    function K.taxiAt(f,t) -- where the machine is
        local function soft(q) q=clamp(q,0,1) return q*q*(3-2*q) end
        local k=clamp((t-1.6)/(Copter.FLIGHT-3.4),0,1) k=k<.5 and 2*k*k or 1-2*(1-k)^2
        local p=f.from:Lerp(f.to,k) local y=p.Y+92*soft((t-.6)/3.6)*(1-soft((t-Copter.FLIGHT+4.4)/4))
        local tilt=(k>.001 and k<.999) and (t<Copter.FLIGHT*.5 and -.13 or .10)*min(1,(t-1.6)/1.5,(Copter.FLIGHT-1.8-t)/1.5) or 0
        return C(p.X,y,p.Z)*A(0,-f.yaw,0)*A(tilt,0,sin(t*.7)*.03)
    end
    function K.film(f,dt)
        if f.jet then K.jets.film(f,dt) return end
        f.t+=dt local t=f.t
        if not player:GetAttribute("Taxi") and t>.6 or t>Copter.FLIGHT+4 then K.finish() return end
        local cf=K.taxiAt(f,min(t,Copter.FLIGHT)) local p=cf.Position f.s.x,f.s.y,f.s.z=p.X,p.Y,p.Z
        if f.u then f.u.engine(1,dt) f.u.pose(cf) end
        local cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable local flat=C(p)*A(0,-f.yaw,0) local east=sin(f.yaw)*0+(math.cos(f.yaw)<0 and 1 or -1) -- which side is the sea: the city lies behind the machine
        local eye,look
        if t<3.3 then eye=(C(f.from)*A(0,-f.yaw,0)*C(-34,7+t*2,-30)).Position look=p+V(0,5,0)
        elseif t<8.4 then eye=(flat*C(9,16,46-(t-3.3)*1.5)).Position look=(flat*C(0,0,-60)).Position
        elseif t<Copter.FLIGHT-3.6 then eye=(flat*C(east*42,6,-14+(t-8.4)*5)).Position look=p+V(0,5,0)
        else eye=(C(f.to)*A(0,-f.yaw,0)*C(-40,10,-44)).Position look=p+V(0,4,0) end
        cam.CFrame=CFrame.lookAt(eye,look) cam.Focus=C(p) cam.FieldOfView=62
    end
    function K.leave()
        local f=K.flying if f and f.aboard then K.jets.cabin.act() return end -- R178
        if f and f.taxi then net:FireServer("skip") return end
        if not f or f.sent then return end
        local s=f.s
        if f.m.ski then if math.sqrt(s.vx^2+s.vz^2)>60 then K.say("СБРОСЬТЕ СКОРОСТЬ") return end f.sent=os.clock() net:FireServer("land",s.x,s.y,s.z,s.yaw) return end
        if f.m.jet then if K.jets.leave() then f.sent=os.clock() wire:FireServer(s.x,s.y,s.z,s.yaw,0,0) net:FireServer("land",s.x,s.y,s.z,s.yaw) end return end
        if not s.ground then K.say(s.water and "НА ВОДУ САДИТЬСЯ НЕЛЬЗЯ" or "СНАЧАЛА ПРИЗЕМЛИТЕСЬ") return end
        if math.sqrt(s.vx^2+s.vz^2)>5 then K.say("СНАЧАЛА ОСТАНОВИТЕСЬ") return end
        f.sent=os.clock()
        wire:FireServer(s.x,s.y,s.z,s.yaw,0,0) net:FireServer("land",s.x,s.y,s.z,s.yaw)
    end
    out.Activated:Connect(function() K.leave() end)
    function K.crash()
        local f=K.flying
        if not f or f.sent then return end
        f.sent=os.clock()
        if G.boom then G.boom.fire(V(f.s.x,f.s.y+3,f.s.z),14,{car=true}) end
        net:FireServer("crash")
    end
    local lastDash
    -- R106: one frame on the jet ski
    function K.surf(f,dt)
        local s,o=f.s,f.o local x,y=controls() if f.sent then x,y=0,0 end if f.t<.9 then s.y=Copter.SEA end
        local fast=math.sqrt(s.vx^2+s.vz^2) local on=(boosting~=nil or held[Enum.KeyCode.LeftShift] or K.testTurbo) and not f.sent and (f.gas or 1)>(f.turbo and 0 or .12)
        f.turbo=on f.gas=clamp((f.gas or 1)+(on and -dt/3.2 or dt/5),0,1) if on then y=1 end s.fast=(s.fast or 1)+((on and f.m.fast or 1)-(s.fast or 1))*min(1,dt*(on and 3 or 1.3))
        local left=dt while left>0 do local h=min(left,1/40) left-=h Copter.glide(f.m,s,x,y,h,W) end
        local x0,x1,z0,z1=X+2950,X+7560,-1520,4150 if s.x>X+16000 then local q=Solara.AT x0,x1,z0,z1=X+q.X-1950,X+q.X+1950,q.Z-1440,q.Z+1440 end
        if s.x<x0 then s.x=x0 s.vx=max(0,s.vx) elseif s.x>x1 then s.x=x1 s.vx=min(0,s.vx) end if s.z<z0 then s.z=z0 s.vz=max(0,s.vz) elseif s.z>z1 then s.z=z1 s.vz=min(0,s.vz) end
        if s.splash then if s.splash>7 and G.splash then pcall(G.splash,V(s.x,Copter.SEA,s.z),s.splash) end f.kick=min(1,s.splash/40) if (s.flight or 0)>.9 then K.say(string.format("ПРЫЖОК   %.1f С",s.flight),1.6) end s.splash=nil s.flight=nil end
        if s.bump then if s.bump>18 and f.t>(f.hit or 0) then f.hit=f.t+1.2 f.kick=.7 end s.bump=nil end f.kick=max(0,(f.kick or 0)-dt*2.4)
        o.u.push=max(0,s.sy or 0) o.u.engine(1,dt) local calm=1-.6*clamp(fast/90,0,1) local bob=s.air and 0 or (sin(f.t*1.9)*.16+sin(f.t*3.1+s.x*.05)*.08)*calm+clamp(fast/126,0,1)*.42+sin(f.t*17)*.05*clamp(fast/126,0,1)
        o.u.pose(C(s.x,s.y+bob,s.z)*A(0,-s.yaw,0)*A((s.pitch or 0)+sin(f.t*1.6)*.02*calm,0,s.roll or 0)) seat(o)
        if os.clock()-viewAt>2.2 and not lookTouch then yawView*=max(0,1-dt*2.4) pitchView+=(.2-pitchView)*min(1,dt*2) end
        local cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable f.camYaw=(f.camYaw or s.yaw)+(((s.yaw-(f.camYaw or s.yaw)+pi)%(2*pi))-pi)*min(1,dt*3.8)
        f.eyeY=(f.eyeY or s.y)+(s.y-(f.eyeY or s.y))*min(1,dt*6) local eye=V(s.x,f.eyeY+4.4,s.z) local dir=A(0,-f.camYaw+yawView,0)*A(-clamp(pitchView,-.02,1.1),0,0) local at=eye+dir:VectorToWorldSpace(V(0,0,17+3.5*clamp(fast/180,0,1))) if at.Y<Copter.SEA+1.6 then at=V(at.X,Copter.SEA+1.6,at.Z) end
        cam.CFrame=CFrame.lookAt(at,eye+V(sin(f.camYaw),0,-cos(f.camYaw))*7+V(0,.6-(f.kick or 0)*.7,0)) cam.Focus=C(eye) cam.FieldOfView=70+13*clamp((fast-60)/120,0,1)
        shoot.Visible=false ring.Visible=false turbo.Visible=input.TouchEnabled gas.Size=UDim2.fromOffset(floor(88*f.gas),6) out.Visible=fast<60 if toast.Visible and os.clock()>toastTill then toast.Visible=false end
        local text=K.race and K.race() or string.format("%d КМ/Ч     ГИДРОЦИКЛ",floor(fast+.5)) if text~=lastDash then lastDash=text dashText.Text=text dashText.TextColor3=white end
        f.send-=dt if f.send<=0 and not f.sent then f.send=.1 wire:FireServer(s.x,s.y,s.z,s.yaw,s.pitch or 0,s.roll or 0) end
    end
    function K.frame(dt) -- instead of the walk while he flies
        local f=K.flying
        if not f then return end
        if f.taxi then K.film(f,dt) return end if f.aboard then K.jets.cabin.frame(f,dt) if toast.Visible and os.clock()>toastTill then toast.Visible=false end return end -- R178
        local s,o=f.s,f.o
        f.t+=dt
        if not player:GetAttribute("OnFoot") or f.sent and os.clock()-f.sent>4 then K.finish() return end
        if f.t%2<dt then W.filter() end if f.m.ski then K.surf(f,dt) return end if f.m.jet then K.jets.frame(f,dt) if K.jets.cabin and K.jets.cabin.on then K.jets.cabin.frame(f,dt) end if toast.Visible and os.clock()>toastTill then toast.Visible=false end return end
        local x,y,l=controls()
        if f.sent then x,y,l=0,0,0 end
        if f.m.bike then -- turbo: three and a half seconds in the tank, six to fill it
            local on=(boosting~=nil or held[Enum.KeyCode.LeftShift] or K.testTurbo) and not s.ground and (f.gas or 1)>(f.turbo and 0 or .12)
            f.turbo=on f.gas=clamp((f.gas or 1)+(on and -dt/3.5 or dt/6),0,1) if on then y=1 end
            s.fast=(s.fast or 1)+((on and f.m.fast or 1)-(s.fast or 1))*min(1,dt*(on and 3.2 or 1.4))
            if firing then K.rocket() end
            gas.Size=UDim2.fromOffset(floor(88*f.gas),6) local n=K.tubes() for i,d in ipairs(pips) do d.BackgroundTransparency=n>=i and 0 or .75 end
            local aim,locked=K.aim() local p,seen=workspace.CurrentCamera:WorldToViewportPoint(aim) ring.Visible=seen and p.Z>0 and not s.ground ring.Position=UDim2.fromOffset(p.X,p.Y) ring.Edge.Color=locked and rgb(0xFF5640) or amber
        end
        s.power=o.u.rate
        if f.down and not f.sent then -- R159: shot down: it turns round itself and falls
            s.vy=max(-95,(s.vy or 0)-46*dt) s.vx*=max(0,1-dt*.5) s.vz*=max(0,1-dt*.5) s.yaw+=f.spin*dt s.pitch=.3 s.roll=sin(f.t*7)*.35 local to=V(s.x+s.vx*dt,s.y+s.vy*dt,s.z+s.vz*dt) local n=W.block(V(s.x,s.y,s.z),to,f.m.radius,f.m.tall) local fl=W.floor(to.X,s.y+2,to.Z) s.x,s.y,s.z=to.X,to.Y,to.Z s.ground=false
            f.kick=.6 if n or to.Y<=fl+.4 or os.clock()-f.down>6.4 then s.y=max(s.y,fl) K.crash() end
        elseif not f.sent then
            local left=dt
            while left>0 do
                local h=min(left,1/40) left-=h
                if Copter.step(f.m,s,x,y,l,h,W)=="crash" then K.crash() break end
            end
        end
        if s.x<X-5600 or s.x>X+28500 or s.z<-5100 or s.z>5900 then -- the edge of the map turns him round
            local home=math.atan2(X+1200-s.x,-(1700-s.z)) local d=(home-s.yaw+pi)%(2*pi)-pi s.yaw+=clamp(d,-dt*.9,dt*.9)
            if f.t>(f.edge or 0) then f.edge=f.t+6 K.say("ДАЛЬШЕ ТОЛЬКО ОКЕАН. ПОВОРАЧИВАЕМ К ГОРОДУ") end
        end
        o.u.load=l*.6 o.u.push=clamp(math.sqrt(s.vx^2+s.vz^2)/f.m.top,0,1) o.u.engine(f.sent and .4 or 1,dt)
        local bob=s.ground and 0 or sin(f.t*1.7)*.12
        o.u.pose(C(s.x,s.y+bob,s.z)*A(0,-s.yaw,0)*A(s.pitch or 0,0,s.roll or 0)) seat(o)
        if s.bump then if s.bump>14 and f.t>(f.hit or 0) then f.hit=f.t+1.5 K.say("ОСТОРОЖНО, ЗДАНИЕ") end s.bump=nil end
        -- camera: behind and above, a finger or the right mouse button looks round, then it swings back
        if os.clock()-viewAt>2.4 and not lookTouch then yawView*=max(0,1-dt*2) pitchView+=(.24-pitchView)*min(1,dt*2) end
        local cam=workspace.CurrentCamera
        cam.CameraType=Enum.CameraType.Scriptable
        local far=f.m.length*.92+12
        f.camYaw=(f.camYaw or s.yaw)+(((s.yaw-(f.camYaw or s.yaw)+pi)%(2*pi))-pi)*min(1,dt*3.4)
        local eye=V(s.x,s.y+f.m.tall*.55,s.z)
        local dir=A(0,-f.camYaw+yawView,0)*A(-pitchView,0,0)
        local at=eye+dir:VectorToWorldSpace(V(0,0,far))
        local floorY=W.floor(at.X,at.Y+30,at.Z) if at.Y<floorY+3 then at=V(at.X,floorY+3,at.Z) end
        cam.CFrame=CFrame.lookAt(at,eye+V(sin(s.yaw),0,-cos(s.yaw))*8) cam.Focus=C(eye)
        cam.FieldOfView=70+9*clamp(math.sqrt(s.vx^2+s.vz^2)/f.m.top,0,1)+(f.m.bike and 11*clamp((s.fast or 1)-1,0,.6)/.6 or 0) shoot.Visible=f.m.bike==true and not s.ground turbo.Visible=shoot.Visible and input.TouchEnabled if not f.m.bike then ring.Visible=false end
        if toast.Visible and os.clock()>toastTill then toast.Visible=false end
        local text=s.ground and s.power<.92 and string.format(f.m.bike and "ЗАПУСК ТУРБИНЫ   %d%%" or "РАСКРУТКА ВИНТА   %d%%",floor(s.power/.92*100)) or string.format("%d КМ/Ч     ВЫСОТА %d М%s",floor(math.sqrt(s.vx^2+s.vz^2)+.5),floor(max(0,s.above or 0)*.28+.5),s.ground and "     ГОТОВ" or s.water and "     ВОДА" or "")
        if text~=lastDash then lastDash=text dashText.Text=text dashText.TextColor3=s.ground and mint or s.water and amber or white end
        out.Visible=s.ground==true
        f.send-=dt
        if f.send<=0 and not f.sent then f.send=.1 wire:FireServer(s.x,s.y,s.z,s.yaw,s.pitch or 0,s.roll or 0) end
    end
    function K.tick(dt) -- every frame, on foot, in a car or in the air
        if not K.shown[player] and player:GetAttribute("Copter") then sync(player) end
        for p,o in pairs(K.shown) do
            if not o.u then sync(p)
            elseif not (p==player and K.flying) then
                local up_=p:GetAttribute("Flying")~=nil
                if up_ and o.goal then
                    o.u.engine(1,dt)
                    local goal=o.goal+(o.speed or Vector3.zero)*clamp(os.clock()-o.stamp,0,.3)
                    o.at=o.at and (o.at.Position-goal.Position).Magnitude<160 and o.at:Lerp(goal,1-math.exp(-dt*7)) or goal
                    o.u.pose(o.at) seat(o)
                elseif o.u.rate>0 then o.u.engine(up_ and 1 or 0,dt) o.u.pose(o.at) end
            end
        end
        K.shop(dt) if K.jets then K.jets.tick(dt) end
        K.climb=(K.climb or 0)-dt
        if K.climb<=0 then K.climb=.25
            local ch=player.Character local root=ch and ch:FindFirstChild("HumanoidRootPart")
            local out_=root and player:GetAttribute("OnFoot") and not K.flying and not player:GetAttribute("InApartment") and not player:GetAttribute("InParking") and not player:GetAttribute("InStore") and not player:GetAttribute("Flying")
            W.high(out_ and root.Position or nil)
        end
    end
    -- ---------- the showroom: three machines stand in a row, the sellers and the card are those of the car dealers (module Showroom)
    local function dots(n) local s=tostring(n):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") return "$"..s end
    local function owned(id) for q in string.gmatch(player:GetAttribute("Copters") or "","[^,]+") do local a,b=string.match(q,"^(%a+):(%d+)$") if a==id then return tonumber(b) end end return nil end
    K.owned=owned
    local floorAt=C(X+6415,.92,2905)*A(0,pi,0)
    local tones={}
    local hall={id="skyline",name="SKYLINE HELI",base=floorAt,W=222,D=113,lane=-25,near=330,pace=12.5,homes={V(-60,0,-6),V(60,0,-6),V(0,0,-52)},tie=0x1F6FA8,items={},colors=Copter.colors,
        mineText="Эта уже ваша. Вывести на площадку?",mineWord="ВАШ ВЕРТОЛЁТ",takeText="ВЫВЕСТИ НА ПЛОЩАДКУ",after="Вертолёт ждёт перед салоном"}
    for i,m in ipairs(Copter.models) do
        local p=Copter.stands[i]
        hall.items[i]={at=floorAt:ToObjectSpace(C(X+p.X,p.Y,p.Z)*A(0,pi+.42,0)),half=V(3.4+m.radius*.12,m.tall/2,m.length*.42),maker="SKYLINE",name=m.title,kind=m.seats..(m.seats<5 and " места" or " мест"),price=m.price,line=m.text..".",
            bars={{"СКОРОСТЬ",m.top.." км/ч",m.top/290},{"НАБОР ВЫСОТЫ",string.format("%.0f м/с",m.climb*.28),m.climb/62},{"МАНЁВРЕННОСТЬ",string.format("%.1f",m.turn*7).." / 10",m.turn/1.43}}}
    end
    function hall.mine(k) return owned(Copter.models[k].id)~=nil end
    function hall.tone(k) return tones[k] or owned(Copter.models[k].id) or Copter.models[k].color end
    function hall.paint(k,i) tones[k]=i K.tone=i local u=K.stands[k] if u then u.tint(i) end end
    function hall.select(k) K.view=Copter.models[k] K.tone=hall.tone(k) end
    function hall.closed() K.view=nil end
    function hall.buy(k) if net then net:FireServer("buy",Copter.models[k].id,hall.tone(k)) end end
    hall.take=hall.buy
    K.hall=hall
    function K.open(i) return G.showroom and G.showroom.open(hall,i) end
    function K.close() if G.showroom and G.showroom.on and G.showroom.on.hall==hall then G.showroom.close() end end
    local near=false
    function K.shop(dt)
        local char=player.Character local hrp=char and char:FindFirstChild("HumanoidRootPart")
        local at=hrp and hrp.Position
        local here=at and (at.X-X-6415)^2+(at.Z-2905)^2<520^2 and at.Y<300 or false
        if here~=near then
            near=here
            if not here then for i,u in pairs(K.stands) do u.model:Destroy() end table.clear(K.stands) K.close() end
        end
        if not here then return end
        for i,m in ipairs(Copter.models) do
            if not K.stands[i] then
                local u=Copter.visual(m,hall.tone(i),folder,G)
                if u then K.stands[i]=u u.hull.CanCollide=true u.pose(floorAt*hall.items[i].at) end
            end
        end
    end
    -- ---------- R171: the jets: they use the stick, the wire and the seat of this module
    do local Park,Rooms=require(script.Parent:WaitForChild("LunaPark")),require(script.Parent:WaitForChild("Rooms"))
        local ok,res=pcall(Jets.client,setmetatable({colors=Copter.colors,Park=Park,Rooms=Rooms,where=function() return workspace.CurrentCamera.CFrame.Position end},{__index=c}),K,{controls=controls,W=W,seat=seat,out=out,dash=dashText,pads=function(on) on=on and c.input.TouchEnabled==true pad.Visible=on up.Visible=on dn.Visible=on end,wire=function() return wire end,net=function() return net end,
            looking=function() return lookTouch~=nil or os.clock()-viewAt<2.4 end,look=function(dt) if os.clock()-viewAt>2.4 and not lookTouch then yawView*=max(0,1-dt*2) pitchView+=(.16-pitchView)*min(1,dt*2) end return yawView,pitchView end,visual=function(m,color) return Copter.visual(m,color,folder,G) end,
            hide=hide,look2=function() return yawView,pitchView end,view=function(a) yawView,pitchView=a,.14 end,stick=function(on) pad.Visible=on and c.input.TouchEnabled==true up.Visible=false dn.Visible=false end, -- R178: the cabin
            guest=function(on) if on then gui.Enabled=true stick=Vector2.zero touch=nil lookTouch=nil table.clear(lifts) table.clear(held) pad.Visible=c.input.TouchEnabled==true up.Visible=false dn.Visible=false out.Visible=false shoot.Visible=false turbo.Visible=false ring.Visible=false keys.Visible=not c.input.TouchEnabled keysText.Text="W S A D ходить   •   E сесть, встать, выйти   •   правая кнопка мыши: смотреть" local low=workspace.CurrentCamera.ViewportSize.Y<520 pad.Size=UDim2.fromOffset(low and 138 or 168,low and 138 or 168) pad.Position=UDim2.new(0,low and 26 or 34,1,low and -12 or -30) K.put={} for _,n in ipairs({"NYDArms","NYDPhotoButton"}) do local g=player.PlayerGui:FindFirstChild(n) if g and g.Enabled then g.Enabled=false K.put[#K.put+1]=g end end end end,
            wing=function(asset,m,color) return Copter.visual({id=m.id,asset=asset,wing=true,jet=true,radius=1,tall=1,body=1,low=0,length=1,span=1,out=V(0,0,0),color=color},color,nil,G) end})
        if ok then K.jets=res else warn("[NYD] jets: "..tostring(res)) end end
    -- ---------- network
    task.spawn(function()
        local root=c.root
        net,wire=root:WaitForChild("CopterNet",60),root:WaitForChild("CopterFly",60)
        if not net or not wire then return end
        K.net,K.wire=net,wire
        net.OnClientEvent:Connect(function(op,a,b,d,e,...)
            if op=="fly" then K.start(a)
            elseif op=="jet" then if K.jets then K.jets.on(a,b,d,e,...) end
            elseif op=="note" then if G.showroom and G.showroom.on and (G.showroom.on.hall==hall or K.jets and G.showroom.on.hall==K.jets.hall) then G.showroom.result("fail",a) else K.say(a,3.6) end
            elseif op=="bought" then if K.view then G.showroom.result("sold") else K.say("ПОЗДРАВЛЯЕМ! "..byId[a].title.." ЖДЁТ НА ПЛОЩАДКЕ ПЕРЕД САЛОНОМ",5) end
            elseif op=="pad" then K.close() if K.jets then K.jets.close() end K.say(byId[a].title.." СТОИТ НА ПЛОЩАДКЕ ПЕРЕД САЛОНОМ",4)
            elseif op=="back" and K.flying then local s=K.flying.s s.x,s.y,s.z,s.yaw,s.vx,s.vy,s.vz=a,b,d,e,0,0,0
            elseif op=="shot" and K.flying then K.flying.down=os.clock() K.flying.spin=(math.random()<.5 and -1 or 1)*4.6 K.say("ВАС СБИЛИ!",3) -- R159
            elseif op=="boom" and G.boom then G.boom.fire(a,14,{car=true}) end
        end)
        wire.OnClientEvent:Connect(function(uid,x,y,z,yaw,pitch,roll)
            local p=players:GetPlayerByUserId(uid) local o=p and K.shown[p]
            if not o then return end
            local t=os.clock() local goal=C(x,y,z)*A(0,-yaw,0)*A(pitch,0,roll)
            if o.goal and o.stamp and t-o.stamp>.02 then o.speed=(goal.Position-o.goal.Position)/max(.05,t-o.stamp) if o.speed.Magnitude>900 then o.speed=Vector3.zero end end
            o.goal,o.stamp=goal,t
        end)
        player:GetAttributeChangedSignal("Flying"):Connect(function() if not player:GetAttribute("Flying") and K.flying then K.finish() end end)
        net:FireServer("ready")
    end)
    return K
end
return Copter
