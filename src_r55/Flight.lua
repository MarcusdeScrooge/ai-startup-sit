-- R164. BORT 407, the second big job (module Caper): the King flies the gold of three banks out of the city. The general HOLT knows how to get at it: the men
-- on the field, the control of the ramp, then by car behind the rolling plane and up its ramp, a fight in the hold over the clouds, and down to Central Park by parachute.
-- The plane is drawn on the device of the player alone (tools/rooms/caper.py: cargo, ramp, chute); the server knows where he may be and when.
local Flight={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,min,max,pi,sin,cos,clamp,abs=math.floor,math.min,math.max,math.pi,math.sin,math.cos,math.clamp,math.abs
local J={id="flight",name="БОРТ 407",who="Holt",whoName="ХОЛТ",pay=150000,fine=5000,rest=1200,keep=2,last=4,at=V(5440,0,2536),turn=pi,falls={[1]=true,[3]=true},bag=3,car="gelande",
    park=C(5120,0,1950)*A(0,-pi/2,0),desk=V(5012,0,1978),start=V(4440,0,1755),yaw=pi/2,strip={4400,6880,1755,60},
    sky=C(-780,1150,-430)*A(0,pi/2,0),target=V(20,0,-460),rings={{20,25000},{50,12000}},
    loot={{"СЛИТКИ  •  ТАЙД БАНК",30000,V(-6.6,6,-30)},{"СЛИТКИ  •  НОМЕР ДВА",22000,V(6.6,6,-24)},{"СЛИТКИ  •  НОМЕР ТРИ",34000,V(6.8,6,-37)},{"МОНЕТЫ",18000,V(-6.8,6,-14)},{"СЛИТКИ БЕЗ КЛЕЙМА",26000,V(6.6,6,-8)}}}
Flight.JOB=J
Flight.FIELD={{"rifle",5040,1925},{"pistol",5030,1985},{"shotgun",5075,2000},{"rifle",5150,2010},{"pistol",5190,1965},{"rifle",5100,1890},{"pistol",5000,1900},{"pistol",5215,1920}}
Flight.HOLD={{{"rifle",-4,-26},{"pistol",5,-16},{"shotgun",0,-34},{"pistol",-7,-40},{"rifle",7,-41}},{{"rifle",-3,-20},{"pistol",4,-30},{"rifle",-6,-36},{"shotgun",6,-12}}}
-- how the plane rolls: v wanted speed (studs a second), far: how far the car is behind the end of the ramp
function Flight.roll(v,t,far) local want=t<1.2 and 0 or min(90,8+t*8) if far>240 then want=min(want,58) elseif far>150 then want=min(want,86) end return want end
Flight.LIFT=6660 -- here the plane leaves the ground: too late
Flight.ON,Flight.NEED={-10,40,12},2.4 -- the place behind the ramp: from, to, half the width; how long he has to keep it
function Flight.on(gap,side) return gap>Flight.ON[1] and gap<Flight.ON[2] and abs(side)<Flight.ON[3] end
function Flight.bonus(d) for _,r in ipairs(J.rings) do if d<=r[1] then return r[2] end end return 0 end
-- ================================================================================================ the server
-- k: c,S,X,go,done,tell,place,flat,now,enter,word,tick,sum
function Flight.server(k)
    local c,X,go,E,W,T,now,flat,place=k.c,k.X,k.go,k.enter,k.word,k.tick,k.now,k.flat,k.place local O=C(X,0,0) local function near(p,v,r) local at,foot=place(p) return at~=nil and foot and (at-v).Magnitude<r end local SKY=O*J.sky
    local function ride(p,q) p:SetAttribute("InScene",nil) c.setStars(p,0) if not c.give(p,J.car,V(X,.1,0)+J.start,J.yaw) then return false end q.t=now() return true end
    E[1]=function(p,q) c.arm(p) c.setStars(p,0) q.loot,q.downs,q.bonus={},0,0 end
    T[1]=function(p,q,_,at,_,t) if not q.near and flat(at,V(X,0,0)+J.desk)<150 then q.near=t end if q.out and t-q.out>24 then go(p,2) end end
    W.desk=function(p,q) if q.step~=1 or q.out or not q.near or now()-q.near<12 or not near(p,V(X,3,0)+J.desk,22) then return false end q.out=now() p:SetAttribute("InScene",true) k.tell(p,"leave") return true end
    W.go=function(p,q) if not q.out or now()-q.out<1 then return false end if q.step==1 then q.out=nil go(p,2) return true elseif q.step==3 then q.out=nil go(p,4) return true end return false end
    E[2]=function(p,q) q.out=nil q.loot,q.downs,q.bonus=q.loot or {},q.downs or 0,0 return ride(p,q) end
    W.miss=function(p,q) if q.step~=2 or now()-q.t<9 then return false end return ride(p,q) end -- the plane was quicker: once more from the beginning of the runway
    T[2]=function(p,q,_,at,_,t) if t-q.t>8 and (flat(at,V(X+5600,0,2000))>2200) then q.far=q.far or t if t-q.far>40 then q.far=nil ride(p,q) end else q.far=nil end end
    W.ramp=function(p,q) local at,foot=place(p) local s=J.strip if q.step~=2 or not at or foot or now()-q.t<7 or at.X-X<s[1]+150 or at.X-X>s[2] or abs(at.Z-s[3])>s[4] then return false end go(p,3) return true end
    local function aboard(p) return c.leave(p,SKY*C(0,9.4,30)) end
    E[3]=function(p,q) p:SetAttribute("InScene",true) q.loot,q.out={},nil return aboard(p) end
    T[3]=function(p,q,_,at,_,t) if q.out then if t-q.out>24 then q.out=nil go(p,4) end return end local l=SKY:PointToObjectSpace(at) if abs(l.X)>40 or l.Y<-30 or l.Y>60 or abs(l.Z)>110 then q.gone=q.gone or t if t-q.gone>3 then q.gone=nil aboard(p) end else q.gone=nil end end
    W.loot=function(p,q,_,i) local l=type(i)=="number" and J.loot[i] if not l or q.loot[i] or q.step~=3 or not near(p,(SKY*C(l[3]+V(0,3,0))).Position,16) then return false end local n=0 for _ in pairs(q.loot) do n+=1 end if n>=J.bag then c.note(p,"БОЛЬШЕ НЕ УНЕСТИ") return false end q.loot[i]=true local _,sum,m=k.sum(J,q) k.tell(p,"loot",i,m,sum) return true end
    W.chute=function(p,q) if q.step~=3 or q.out or now()-q.t<30 or not near(p,(SKY*C(0,9,40)).Position,26) then return false end q.out=now() k.tell(p,"leave") return true end
    E[4]=function(p,q) return c.leave(p,SKY*C(0,8,84)) end
    W.land=function(p,q) local r=c.rootOf(p) if q.step~=4 or now()-q.t<8 or not r or r.Position.Y>420 then return false end local d=flat(r.Position,V(X,0,0)+J.target) if d>2600 then return false end q.bonus=r.Position.Y<30 and Flight.bonus(d) or 0 k.done(p,q,J) return true end
    T[4]=function(p,q,_,at,_,t) if t-q.t>75 then q.bonus=0 c.leave(p,O*C(J.target.X,4,J.target.Z)) k.done(p,q,J) end end
end
-- ================================================================================================ the device
-- k: c,K,G,R,X,crew,film,send,begin,step,prop,ask,kit,friends,torch,later,voice,flat,body,hx,clean,money,player,street,DATA
function Flight.client(k)
    local c,K,G,X,crew,film,send,begin,step,prop,ask,voice,flat,body,hx,money,player,street=k.c,k.K,k.G,k.X,k.crew,k.film,k.send,k.begin,k.step,k.prop,k.ask,k.voice,k.flat,k.body,k.hx,k.money,k.player,k.street
    local F={} local GOLD,RED,GREEN=0xF2C14E,0xFF6A5C,0x9BE36C local O=C(X,0,0) local SKY=O*J.sky local act,eye,look=film.act,film.eye,CFrame.lookAt
    local EVE={hour=5.15,con=.05} local FIRST={hour=5.75,con=.05} local SUN={hour=6.55,con=.05} F.lights={EVE,FIRST,SUN}
    -- ---------- the plane: body, ramp, four propellers, its lamps. set(cf, how far the ramp is open 0..1, how fast the propellers turn, clock)
    local function plane(parent)
        film.set=parent local P={m=film.model("cargo",C()),r=film.model("ramp",C()),props={},on=0} local function bit(size,col,mat,o) local p=Instance.new("Part") p.Size=size p.Color=hx(col) p.Material=mat or Enum.Material.SmoothPlastic p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false for a,x in pairs(o or {}) do p[a]=x end p.Parent=parent return p end
        for _,m in ipairs({P.m,P.r}) do for _,p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then p.CastShadow=true end end end
        for _,q in ipairs({{-57,28.88},{-29,27.9},{29,27.9},{57,28.88}}) do local e={at=V(q[1],q[2],-37.6),disc=bit(V(.14,13.4,13.4),0x20262B,nil,{Shape=Enum.PartType.Cylinder,Transparency=.72}),b={}} for i=1,2 do e.b[i]=bit(V(1.1,13.2,.3),0x1A1E22,Enum.Material.Metal) end P.props[#P.props+1]=e end
        P.lamps={} for i,q in ipairs({{V(-92,31.5,-9),0xFF3030},{V(92,31.5,-9),0x35FF6A},{V(0,52,100),0xFFFFFF},{V(0,3,-60),0xFF4030}}) do local p=bit(V(.7,.7,.7),q[2],Enum.Material.Neon) local l=Instance.new("PointLight") l.Color=hx(q[2]) l.Range=18 l.Brightness=1.4 l.Parent=p P.lamps[i]={p=p,l=l,at=q[1]} end
        local g=bit(V(1,1,1),0,nil,{Transparency=1}) local l=Instance.new("SpotLight") l.Face=Enum.NormalId.Front l.Angle=70 l.Range=60 l.Brightness=5 l.Color=hx(0xFFE9C4) l.Parent=g P.glow=g local h=bit(V(1,1,1),0,nil,{Transparency=1}) local l2=Instance.new("PointLight") l2.Range=34 l2.Brightness=1.7 l2.Color=hx(0xFFE2B4) l2.Parent=h P.warm=h
        P.parts={} for _,e in ipairs(P.props) do P.parts[#P.parts+1]=e.disc end
        function P.set(cf,open,spin,t) P.cf=cf local a=clamp(open or 0,0,1) if P.m then P.m:PivotTo(cf) end if P.r then P.r:PivotTo(cf*C(0,6,50)*A((1-a)*-.95+.232*a,0,0)) end P.open=a
            for i,e in ipairs(P.props) do local u=(t or 0)*(spin or 0)*7+i e.disc.CFrame=cf*C(e.at)*A(0,pi/2,0) e.disc.Transparency=spin and spin>.4 and .7 or 1 for n,b in ipairs(e.b) do b.CFrame=cf*C(e.at)*A(0,0,u+n*pi/2) b.Transparency=spin and spin>.4 and .6 or 0 end end
            for i,q in ipairs(P.lamps) do q.p.CFrame=cf*C(q.at) local on=i==3 or (t or 0)%1.1<(i==4 and .14 or .9) q.l.Enabled=on q.p.Transparency=on and 0 or .8 end P.glow.CFrame=cf*C(0,20,34)*A(-.5,pi,0) P.warm.CFrame=cf*C(0,20,0) end
        return P
    end F.plane=plane
    local function solids(cf,ramp) for _,q in ipairs(k.DATA.cargo.solids) do local p=prop(V(q.s[1],q.s[2],q.s[3]),cf*C(q.p[1],q.p[2],q.p[3])*A(0,q.y or 0,0),0,nil,{Transparency=1,CanCollide=true,CanQuery=true}) p.Name="Hold" end if ramp then local p=prop(V(20.4,.7,26.4),cf*C(0,6,50)*A(ramp,0,0)*C(0,-.35,13),0,nil,{Transparency=1,CanCollide=true,CanQuery=true}) p.Name="Ramp" end end
    -- clouds that fly past below and beside (dir: where to, in the world)
    local function clouds(parent,at,dir,rate,low) local out={} for _,q in ipairs({{V(260,2,260),V(0,low or -110,0),95,rate or 26,.55},{V(300,60,40),V(0,-10,-150),60,5,.8},{V(300,60,40),V(0,-10,150),60,5,.8}}) do local p=Instance.new("Part") p.Name="Clouds" p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Transparency=1 p.Size=q[1] p.CFrame=C(at+q[2]-dir*170) p.Parent=parent
            local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/smoke_main.dds" e.Rate=(G.quality or 2)>=2 and q[4] or q[4]*.4 e.Lifetime=NumberRange.new(2.4,3) e.Speed=NumberRange.new(120,150) e.EmissionDirection=Enum.NormalId.Top e.Acceleration=Vector3.zero e.Size=NumberSequence.new(q[3],q[3]*1.2) e.Rotation=NumberRange.new(0,360) e.RotSpeed=NumberRange.new(-6,6) e.LightInfluence=.7 e.LightEmission=.12 e.Color=ColorSequence.new(hx(0xFFF1E6)) e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.2,q[5]),NumberSequenceKeypoint.new(.8,q[5]),NumberSequenceKeypoint.new(1,1)})
            p.CFrame=CFrame.lookAt(p.Position,p.Position+dir)*A(-pi/2,0,0) p.Size=V(q[1].X,2,q[1].Z>100 and 200 or q[1].Y) e.Parent=p out[#out+1]=e pcall(function() e:Emit(q[4]) end) end return out end F.clouds=clouds
    local function gold(cf) film.set=crew.folder or film.set return film.model("crate",cf) end
    -- ---------- the gelande of the crew, for the films
    local function jeep(parent) local m=G.trafficModel3 and (G.trafficModel3("gclass_v3",0x14171C) or G.trafficModel3("gclass_t3",0x14171C)) if m then m.Parent=parent end return m end
    -- ================================================= the steps
    begin[1]=function() crew.close() K.scene=nil c.go({name="САМОЛЁТ",p=V(X,0,0)+J.desk,kind="story",icon="✈"}) K.dusk(EVE) k.later(function() K.dusk(EVE) crew.open("NYDCaperField") c.say("БОРТ 407","ЧАСТЬ 1: ЛЮДИ КОРОЛЯ НА ПОЛЕ",5,GOLD) voice("ХОЛТ","Ангар на краю поля. Уберите охрану и заберите пульт от рампы.") end) end
    step[1]=function(dt,t,pos,root)
        if not crew.folder then return end local at=V(X,0,0)+J.desk local d=flat(pos,at)
        if not K.scene and d<420 then K.scene={} crew.bottom=-9 crew.mild=.85 local P=plane(crew.folder) local base=O*J.park P.set(base,1,0,0) K.scene.plane,K.scene.base=P,base solids(base,.232)
            for _,q in ipairs({{5010,1930,.4},{5052,2010,1.2},{5165,2025,.1},{5215,1950,.8},{5085,1872,.3},{4985,1960,1.5}}) do gold(O*C(q[1],0,q[2])*A(0,q[3],0)) local w=prop(V(4.4,2.4,3),O*C(q[1],1.2,q[2])*A(0,q[3],0),0,nil,{Transparency=1,CanCollide=true,CanQuery=true}) w.Name="Crate" end
            for _,q in ipairs({{4975,1990},{5235,2000}}) do prop(V(1,22,1),O*C(q[1],11,q[2]),0x3A3F44,Enum.Material.Metal,{CanCollide=true}) local h=prop(V(7,3,1),CFrame.lookAt((O*C(q[1],22,q[2])).Position,(O*C(5110,0,1950)).Position),0xFFF3D8,Enum.Material.Neon) local l=Instance.new("SpotLight") l.Face=Enum.NormalId.Front l.Angle=80 l.Range=60 l.Brightness=6 l.Color=hx(0xFFEFD0) l.Parent=h end
            for _,q in ipairs(Flight.FIELD) do crew.man({look=q[1]=="pistol" and "body" or "dealer",gun=q[1],side="they",hp=100},look(V(X+q[2],3.2,q[3]),V(X+5120,3.2,2200))) end crew.man({name="БРИГАДИР",look="dealer",gun="rifle",side="they",hp=240,boss=true},look(V(X+5025,3.2,1950),V(X+5120,3.2,2200)))
            k.friends(V(X+5136,3.2,2110),V(X+5128,3.2,2112),0) for _,a in ipairs(crew.list) do if a.side=="we" then a.hold=a.post end end crew.armed=true crew.total=crew.count() crew.onDown=function() send("down") c.say("БИГ ВАС ПОДНЯЛ","МИНУС "..money(J.fine).." К ДОЛЕ",3,RED) end
        elseif K.scene and not K.scene.free and d>760 then crew.open("NYDCaperField") crew.wipe() K.scene=nil return end
        if not K.scene then return end K.scene.plane.set(K.scene.base,1,0,t) if root and street.on then for _,a in ipairs(crew.list) do if a.hold and flat(a.r.Position,pos)<60 then a.hold=nil end end end
        if not crew.loud then for _,a in ipairs(crew.list) do if a.side=="they" and flat(a.r.Position,pos)<72 then crew.alarm() voice("БИГ","Работаем!") break end end
        elseif not K.scene.free and crew.count()==0 then K.scene.free=true c.chime() crew.point(at+V(0,.1,0),GOLD) prop(V(2.4,3,1.6),C(at+V(0,1.5,0)),0x3A3F44,Enum.Material.Metal,{CanCollide=true}) prop(V(1.5,.16,1),C(at+V(0,3.1,0))*A(.2,0,0),0x101418) prop(V(1.2,.05,.7),C(at+V(0,3.2,0))*A(.2,0,0),0x6CFF8A,Enum.Material.Neon) ask(at+V(0,3.6,1.6),"CaperDesk","ЗАБРАТЬ ПУЛЬТ","Пульт от рампы",.6,12,function() send("desk") end) end
    end
    function F.leave() if K.n==1 then voice("КОСТА","Пульт у меня. А самолёт уже выруливает!") crew.close() K.shoot("taxi",function() c.veil(true,"НАЧАЛО ПОЛОСЫ",10) send("go") end) elseif K.n==3 then crew.close() K.shoot("jump",function() c.veil(true,"ВЫСОТА 4000 МЕТРОВ",6) K.dropping=true send("go") end) end end
    -- ---------- behind the plane
    begin[2]=function() crew.close() crew.open("NYDCaperRunway") K.scene={} K.dusk(FIRST) c.veil(false) if G.airport and G.airport.setClock then G.airport.setClock(48) end c.go(nil) local P=plane(crew.folder) K.scene={plane=P,x=4720,v=0,t=0,hold=0,boxes={},tries=(K.tries or 0)} P.set(O*C(4720,0,1755)*A(0,-pi/2,0),1,1,0)
        if G.voice then G.voice.amb("road") G.voice.score("heist") end if K.scene.tries==0 then voice("ХОЛТ","Полоса короткая. Минута, и он уйдёт.") end voice("ХОЛТ","Держись за хвостом! Ближе!") c.say("ЧАСТЬ 2: ПОЛОСА","ВЪЕЗЖАЙТЕ В САМОЛЁТ ПО РАМПЕ",5,GOLD) end
    step[2]=function(dt,t,pos)
        local s=K.scene if not s or not s.plane then return end local v=c.car() if street.on or not v then return end s.t+=dt local gap=(s.x-76)-(pos.X-X) local side=pos.Z-1755 local want=Flight.roll(s.v,s.t,gap) s.v+=clamp(want-s.v,-40*dt,26*dt) s.x+=s.v*dt s.gap=gap
        local rise=max(0,s.x-Flight.LIFT) s.plane.set(O*C(s.x,rise*rise*.0009+rise*.05,1755)*A(0,-pi/2,0)*A(min(.16,rise*.0011),0,0),1,1.5,t)
        if Flight.on(gap,side) then s.hold=min(Flight.NEED,s.hold+dt) else s.hold=max(0,s.hold-dt*.5) end
        -- crates roll out of the hold
        if gap<230 and gap>20 and s.v>40 and t>(s.throw or 0) then s.throw=t+1.5+math.random() local b=prop(V(3.6,3.6,3.6),O*C(s.x-60,8,1755+(math.random()-.5)*14),0x7A5A38,Enum.Material.WoodPlanks,{CastShadow=true}) s.boxes[#s.boxes+1]={p=b,x=s.x-60,y=7,z=1755+(math.random()-.5)*16,vx=s.v*.42,vy=6,r=math.random()*6} end
        for i=#s.boxes,1,-1 do local b=s.boxes[i] b.vy-=90*dt b.y+=b.vy*dt b.x+=b.vx*dt b.vx*=1-.7*dt if b.y<1.8 then b.y=1.8 b.vy=abs(b.vy)*.42 end b.r+=dt*5 b.p.CFrame=O*C(b.x,b.y,b.z)*A(b.r,b.r*.3,0) local dx,dz=pos.X-X-b.x,pos.Z-b.z
            if not b.hit and abs(dx)<8 and abs(dz)<5.4 and b.y<7 then b.hit=true v.speed*=.6 crew.smoke(b.p.Position,8) if c.noise then c.noise("crate",b.p.Position) end b.p:Destroy() table.remove(s.boxes,i) elseif dx>60 or b.x-(pos.X-X)>400 then b.p:Destroy() table.remove(s.boxes,i) end end
        if s.hold>=Flight.NEED then if t>(K.asked or 0) then K.asked=t+1 send("ramp") end s.hold=Flight.NEED if not s.yes then s.yes=true crew.now("БИГ","Давай! Прямо внутрь!") end end
        if s.x>Flight.LIFT+260 and not s.lost then s.lost=true K.tries=(K.tries or 0)+1 c.veil(true,"ОН УШЁЛ НА ВТОРОЙ КРУГ",5) c.say("ОН УШЁЛ НА ВТОРОЙ КРУГ","ЕЩЁ ОДНА ПОПЫТКА",4,RED) send("miss") task.delay(1.6,function() if K.n==2 and K.scene==s then begin[2]() end end) end
    end
    -- ---------- in the hold, over the clouds
    local function hold()
        c.veil(false) K.pin=nil crew.close() crew.open("NYDCaperHold") crew.bottom=SKY.Position.Y-6 crew.mild=.9 local P=plane(crew.folder) P.set(SKY,1,1.5,0) solids(SKY,-.05) K.scene={plane=P,wave=0,t=os.clock()} K.loot={} K.dusk(SUN) clouds(crew.folder,SKY.Position,SKY.LookVector*-1) if G.voice then G.voice.amb("cabin") G.voice.score("heist") end
        for _,z in ipairs({2,-13,-27}) do for _,x in ipairs({-3.4,3.8}) do local w=prop(V(5,5,5),SKY*C(x*(z==-13 and -1 or 1),8.6,z+x),0x5A6350,Enum.Material.DiamondPlate,{CanCollide=true,CanQuery=true}) prop(V(5.1,.4,5.1),w.CFrame*C(0,1.2,0),0xE0B020,Enum.Material.Metal) end end
        local j=jeep(crew.folder) if j then j:PivotTo(SKY*C(0,6.1,24)) end local w=prop(V(7.6,5,16),SKY*C(0,8.6,24),0,nil,{Transparency=1,CanCollide=true,CanQuery=true}) w.Name="Jeep"
        for i,l in ipairs(J.loot) do gold(SKY*C(l[3])*A(0,l[3].X>0 and -pi/2 or pi/2,0)) local b=prop(V(3,2,4.4),SKY*C(l[3]+V(0,1,0)),0,nil,{Transparency=1,CanCollide=true}) b.Name="Gold" end
        for _,s in ipairs({-1,1}) do prop(V(.8,2.6,1.8),SKY*C(s*10.4,10,41),0xE2562C,Enum.Material.Fabric) prop(V(.8,2.6,1.8),SKY*C(s*10.4,10,44),0xE2562C,Enum.Material.Fabric) end
        k.friends((SKY*C(-6.4,9.4,33)).Position,(SKY*C(6.4,9.4,33)).Position,(select(2,SKY:ToOrientation()))) local root=body() if root then root.CFrame=SKY*C(-6.2,9.4,26) root.AssemblyLinearVelocity=Vector3.zero workspace.CurrentCamera.CFrame=look(root.Position+V(0,1.5,0),(SKY*C(0,9,-20)).Position) end
        crew.onDown=function() send("down") c.say("БИГ ВАС ПОДНЯЛ","МИНУС "..money(J.fine).." К ДОЛЕ",3,RED) end voice("ПИЛОТ","Посторонние на борту! Охрана, в хвост!") c.say("ЧАСТЬ 3: ГРУЗОВОЙ ОТСЕК","ОЧИСТИТЕ САМОЛЁТ",5,RED)
    end F.hold=hold
    begin[3]=function() K.tries=nil crew.close() K.pin=SKY*C(0,9.4,30) K.shoot("inside",hold) end
    step[3]=function(dt,t,pos,root)
        local s=K.scene if not s or not s.wave then return end s.plane.set(SKY,1,1.5,t) local W=Flight.HOLD
        if not s.fight and s.wave<#W and t-s.t>1.4 then s.wave+=1 s.fight=t for i,q in ipairs(W[s.wave]) do local a=crew.man({look=s.wave==1 and "body" or "dealer",gun=q[1],side="they",hp=s.wave==1 and 95 or 120,post=(SKY*C(q[2],9.2,q[3])).Position,path={(SKY*C(0,9.2,-40)).Position}},SKY*C(((i-1)%3-1)*3,9.4,-43)*A(0,pi,0)) if a then a.late=t+3+i*.5 end end
            if s.wave==#W then crew.man({name="НАЧАЛЬНИК ОХРАНЫ",look="dealer",gun="rifle",side="they",hp=300,boss=true,post=(SKY*C(0,9.2,-32)).Position},SKY*C(0,9.4,-43)*A(0,pi,0)) end crew.armed=true crew.loud=t crew.total=crew.count()
        elseif s.fight and t-s.fight>1 and crew.count()==0 then s.fight=nil s.t=t c.chime() if s.wave>=#W then s.free=true voice("ХОЛТ","Берите золото. Больше трёх ящиков не унесёте.") voice("ХОЛТ","Парашюты на стене. Город прямо под вами.") c.say("ОТСЕК ВАШ","ВОЗЬМИТЕ ТРИ ЯЩИКА И НАДЕНЬТЕ ПАРАШЮТ",5,GREEN)
                for i,l in ipairs(J.loot) do K.loot[i]=ask((SKY*C(l[3]+V(l[3].X>0 and -2.6 or 2.6,2.6,0))).Position,"CaperGold","ЗАБРАТЬ",l[1].."  •  "..money(l[2]),.9,8,function() send("loot",i) end) end
                for _,x in ipairs({-8.6,8.6}) do ask((SKY*C(x,9.6,42)).Position,"CaperChute","НАДЕТЬ ПАРАШЮТ","И прыгать",.5,9,function() send("chute") end) end crew.point((SKY*C(0,6.2,42)).Position,GREEN) end end
    end
    function F.loot(i,n,sum) K.taken=K.taken or {} K.count,K.sumn=n,sum if K.loot and K.loot[i] then K.loot[i].Parent:Destroy() K.loot[i]=nil end if crew.folder then prop(V(4.6,2.6,3.2),SKY*C(J.loot[i][3]+V(0,1.3,0))*A(0,pi/2,0),0x2F342E,Enum.Material.Metal) end c.chime() c.say(J.loot[i][1],n.." ИЗ "..J.bag.."  •  "..money(sum),2.6,GOLD) end
    -- ---------- the fall and the parachute
    begin[4]=function() crew.close() crew.open("NYDCaperSky") K.count,K.sumn=nil,nil K.dusk(SUN) local s={fall=true,t=os.clock(),v=V(0,-30,0),people={}} K.scene=s film.set=crew.folder clouds(crew.folder,SKY.Position+V(120,-20,0),V(1,0,0),14,-150)
        for i,q in ipairs({{"Big",9},{"Kosta",5}}) do local ok,f=pcall(film.person,q[1],q[2]) if ok and f then s.people[i]={f=f} end end local at=O*C(J.target) for i=1,3 do prop(V(.4,i*17,i*17),at*C(0,.45,0)*A(0,0,pi/2),({0xE2562C,0xF6EFE0,0xE2562C})[i],Enum.Material.Neon,{Shape=Enum.PartType.Cylinder,Transparency=.25+.18*i}) end
        local p=prop(V(3,1,3),at*C(0,.8,0),0,nil,{Transparency=1}) local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/smoke_main.dds" e.Rate=22 e.Lifetime=NumberRange.new(7,9) e.Speed=NumberRange.new(12,18) e.EmissionDirection=Enum.NormalId.Top e.SpreadAngle=Vector2.new(7,7) e.Size=NumberSequence.new(5,34) e.Color=ColorSequence.new(hx(0xFF7A2C)) e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.25),NumberSequenceKeypoint.new(1,1)}) e.LightInfluence=.4 e.Parent=p
        local r=body() if r then r.CFrame=look((SKY*C(0,2,92)).Position,V(X+J.target.X,SKY.Position.Y-300,J.target.Z)) workspace.CurrentCamera.CFrame=look(r.Position+V(-14,8,0),V(X+J.target.X,300,J.target.Z)) end c.veil(false) K.dropping=nil if G.voice then G.voice.amb("gust") G.voice.score("sky") end c.say("ЧАСТЬ 4: ВНИЗ","САДИТЕСЬ НА ОРАНЖЕВЫЙ ДЫМ В ПАРКЕ",6,GOLD) end
    function F.open() local s=K.scene if s and s.fall and not s.chute and os.clock()-s.t>1.2 then film.set=crew.folder s.chute=film.model("chute",C(0,-900,0)) s.opened=os.clock() if G.voice then G.voice.hit("whoosh",1,.8) end if s.button then s.button:Destroy() s.button=nil end for i,q in ipairs(s.people) do q.c=film.model("chute",C(0,-900,0)) end return true end end
    step[4]=function(dt,t,pos,root)
        local s=K.scene if not s or not s.fall or s.down or not root then return end local h=root.Position.Y local hum=root.Parent and root.Parent:FindFirstChildOfClass("Humanoid") local mv=hum and hum.MoveDirection or Vector3.zero
        if not s.chute and not s.button and t-s.t>1.2 then local b=Instance.new("TextButton") b.Name="Chute" b.AnchorPoint=Vector2.new(.5,1) b.Position=UDim2.new(.5,0,1,-26) b.Size=UDim2.fromOffset(270,58) b.BackgroundColor3=hx(0xE2562C) b.BorderSizePixel=0 b.Font=Enum.Font.GothamBlack b.TextSize=20 b.TextColor3=hx(0xFFFFFF) b.Text="РАСКРЫТЬ ПАРАШЮТ" b.Parent=K.gui K.gui.Enabled=true local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,16) u.Parent=b b.Activated:Connect(F.open) s.button=b end
        if not s.chute and h<360 then F.open() end local open=s.chute and clamp((t-s.opened)/1.1,0,1) or 0 local want=V(mv.X*(s.chute and 46 or 74),s.chute and -25 or -118,mv.Z*(s.chute and 46 or 74)) if s.chute and mv.Magnitude<.1 then local f=root.CFrame.LookVector want=V(f.X*18,-25,f.Z*18) end
        s.v=s.v:Lerp(want,min(1,dt*(s.chute and 2.6 or 1.1))) root.AssemblyLinearVelocity=s.v if s.chute then s.chute:PivotTo(C(root.Position+V(0,1.2-(1-open)*3,0))*root.CFrame.Rotation*A(clamp(s.v.Magnitude*.002,0,.12)*-1,0,sin(t*1.7)*.05)) pcall(s.chute.ScaleTo,s.chute,.25+.75*open) end
        for i,q in ipairs(s.people) do local side=i==1 and -17 or 19 q.p=(q.p or root.Position+V(side,8,side*.4)):Lerp(root.Position+V(side+sin(t*.6+i)*4,6+sin(t*.8+i*2)*4,side*.5+cos(t*.5+i)*4),min(1,dt*2)) film.set=crew.folder local y=select(2,root.CFrame:ToOrientation()) act(q.f,C(q.p-V(0,3,0))*A(0,y+sin(t*.4+i)*.2,0)*(s.chute and C() or A(-1.1,0,sin(t*1.3+i)*.2)),s.chute and "hang" or "spread",t+i,{}) if q.c then q.c:PivotTo(C(q.p+V(0,1.2,0))*A(0,y,0)) end end
        local rp=RaycastParams.new() rp.FilterDescendantsInstances={crew.folder,root.Parent} local g=workspace:Raycast(root.Position,V(0,-max(6,abs(s.v.Y)*dt*2+4),0),rp) if g or h<4.2 and t-s.t>4 then s.down=t root.AssemblyLinearVelocity=Vector3.zero if s.chute then s.chute:Destroy() end if s.button then s.button:Destroy() end for _,q in ipairs(s.people) do if q.c then q.c:Destroy() end end send("land") task.delay(2,function() if K.n==4 and K.scene==s then send("land") end end) end
    end
    function F.done(sum,loot,n,downs,bonus) k.clean() K.dropping=nil K.shoot("last",function() c.say("ДЕЛО СДЕЛАНО  +"..money(sum),"ЗОЛОТО  "..money(loot)..((bonus or 0)>0 and "  •  ТОЧНАЯ ПОСАДКА  +"..money(bonus) or ""),8,GREEN) c.chime() end,money(sum)) end
    function F.goal(pos)
        local n,s=K.n,K.scene local function far(p) return p and floor(flat(p,pos)*.28+.5).." м" or "" end
        if n==1 then local at=V(X,0,0)+J.desk if s and s.free then return "ЗАБЕРИТЕ ПУЛЬТ","ОН ОТКРЫВАЕТ РАМПУ",far(at),at,nil,GREEN elseif s and crew.loud then return "ЛЮДИ КОРОЛЯ","ОСТАЛОСЬ "..(crew.left or 0),"",nil,1-(crew.left or 0)/max(1,crew.total or 1),RED end return "САМОЛЁТ КОРОЛЯ","ОН ГРУЗИТСЯ НА КРАЮ ПОЛЯ",far(at),at,nil,GOLD
        elseif n==2 and s and s.plane then local at=(s.plane.cf*C(0,2,78)).Position local ok=Flight.on(s.gap or 999,pos.Z-1755) return ok and "ДЕРЖИТЕСЬ ЗА РАМПОЙ" or "ДОГОНИТЕ САМОЛЁТ",ok and "ЕЩЁ НЕМНОГО" or (s.gap or 0)<-10 and "ПРИТОРМОЗИТЕ" or "И ЗАЕЗЖАЙТЕ ПО РАМПЕ",far(at),at,(s.hold or 0)/Flight.NEED,ok and GREEN or GOLD
        elseif n==3 and s and s.wave then if s.free then local at=(SKY*C(0,8,42)).Position return K.count and "ЗОЛОТО: "..K.count.." ИЗ "..J.bag or "ЗАБЕРИТЕ ЗОЛОТО",K.count and K.count>=J.bag and "НАДЕВАЙТЕ ПАРАШЮТ" or "ПОТОМ К ПАРАШЮТАМ У РАМПЫ",far(at),at,nil,K.count and K.count>=J.bag and GREEN or GOLD end return "ОЧИСТИТЕ ОТСЕК","ОСТАЛОСЬ "..(crew.left or 0),"",nil,1-(crew.left or 0)/max(1,crew.total or 1),RED
        elseif n==4 and s then local at=V(X,0,0)+J.target local r=body() return s.chute and "САДИТЕСЬ НА ДЫМ" or "ЛЕТИТЕ К ДЫМУ","ВЫСОТА "..floor(max(0,(r and r.Position.Y or 0)-3)*.28*3.4).." М",far(at),at,nil,GOLD end
    end
    -- ================================================= the films
    local M={} film.flight=M local FIELD_=O*C(5400,0,1755) local D=FIELD_*C(0,900,0) -- the back room hangs over the field, out of sight
    local function strip(x,y,pitch) return O*C(x,y or 0,1755)*A(0,-pi/2,0)*A(pitch or 0,0,0) end
    local PEOPLE={hero=film.hero,holt=function() return film.person("Holt",6) end,big=function() return film.person("Big",9) end,kosta=function() return film.person("Kosta",5) end}
    function M.plan(after)
        local P,crates local f,d=FIELD_.Position,D.Position
        local list={
            {id="come",at=f,len=6.2,light=EVE,amb="field",who="БОРТ 407",title="БОРТ 407",hits={{.6,"boom",.9}},hand=.6,cam=eye(O,V(5120,5,1700),V(5130,5.6,1702),V(5480,60,1755),V(5190,22,1755),44,58),say={{2.4,"Башня, борт четыреста семь, захожу на посадку."}}},
            {id="holt",at=d,len=6.4,who="ХОЛТ",hits={{0,"boom",.6}},dof={at=(D*C(.6,4.6,-3.4)).Position,r=3,far=.6,near=.4},cam=eye(D,V(6.8,4.7,1.8),V(5.7,4.9,1.1),V(.6,4.9,-3.4),V(.8,5,-3.4),44,38),say={{.5,"Борт четыреста семь. Каждую пятницу он вывозит золото трёх банков."}}},
            {id="gold",at=d,len=4.6,light=EVE,amb="cabin",who="ХОЛТ",hits={{0,"whoosh",.5}},dof={at=9,r=5,far=.5},cam=eye(D*C(0,300,0),V(-2.6,10.4,20),V(-1.4,9.6,-2),V(4,7,-14),V(6,7,-26),50),say={{.4,"На земле его стережёт рота. В воздухе никто."}}},
            {id="kosta",at=d,len=3,who="КОСТА",dof={at=(D*C(8,4.6,3)).Position,r=2.6,far=.75,near=.5},cam=eye(D,V(1.2,5.1,-1.6),V(1.8,5.1,-1.1),V(8,4.9,3),V(8,5.,3),37,34),say={{.4,"Мы что, полетим?"}}},
            {id="toy",at=d,len=4.4,who="ХОЛТ",hits={{2.9,"tick",1.4,.6}},dof={at=(D*C(1,3.6,1)).Position,r=2.4,far=.7,near=.6},cam=eye(D,V(-3.6,5,3.8),V(-2.8,4.8,3.4),V(1,3.5,.8),V(1.6,3.6,.6),40,36),say={{.4,"Нет. Вы поедете. Прямо в самолёт."}}},
            {id="big",at=d,len=4,who="БИГ",hits={{3.1,"fall",.8}},dof={at=(D*C(-3.2,4.6,5.4)).Position,r=2.6,far=.7,near=.4},cam=eye(D,V(-.4,4.3,-3.2),V(-.9,4.5,-2.7),V(-3.2,4.3,5.6),V(-3.1,4.4,5.6),40,36),say={{.4,"Генерал, вы мне уже нравитесь."}}},
        }
        local toy,car,cab=nil,nil,nil film.film(list,PEOPLE,function(s,t,q,f_)
            local talk=film.says(s,t) if s.id=="come" then local u=t/6.2 P.set(strip(5760-u*560,max(1.6,64-u*66),-.05)*A(0,pi,0),.0,1.4,t) return end if s.id=="gold" then P.set(D*C(0,300,0),0,1.2,t) return end if P.m then P.set(C(0,-3000,0),0,0,t) end
            act(f_.hero,D*look(V(.6,0,5.9),V(.4,0,0)),"stand",t+2) act(f_.big,D*look(V(-3.2,0,5.7),V(-1.6,0,0)),"lean",t,{talk=s.id=="big" and talk}) act(f_.kosta,D*look(V(8,0,3),V(1,0,0)),"cross",t+1,{talk=s.id=="kosta" and talk}) if s.id~="big" then act(f_.holt,D*look(V(.8,0,s.id=="toy" and -2.9 or -3.5),V(.6,0,3)),s.id=="toy" and "lean" or "stand",t,{talk=(s.id=="holt" or s.id=="toy") and talk}) end
            if s.id=="toy" then local u=film.smoothed((t-1.6)/1.4) if toy then toy:PivotTo(D*C(2.6,3.24,.4)*A(0,-pi/2,0)) end car.CFrame=D*C(-1.4+2.9*u,3.36,.9-.5*u)*A(0,-pi/2,0) cab.CFrame=car.CFrame*C(0,.2,.05) end
        end,{light=film.DEN,amb="hall",score="heist",begin=function() film.den(D) P=plane(film.set) film.set=film.set for i,l in ipairs(J.loot) do film.model("crate",D*C(0,300,0)*C(l[3])*A(0,l[3].X>0 and -pi/2 or pi/2,0)) end toy=film.model("cargo",C(0,-3000,0)) if toy then pcall(toy.ScaleTo,toy,.014) end car=film.part(V(.4,.2,.84),0x14171C) cab=film.part(V(.36,.18,.46),0x0D1014) end,after=after})
    end
    function M.taxi(after)
        local P,j,tail local f=(O*C(5000,0,1755)).Position
        local list={
            {id="props",at=f,len=3.4,light=FIRST,amb="field",hits={{0,"boom",.6}},hand=.8,cam=eye(strip(4790),V(44,9,-70),V(40,10,-66),V(20,24,-36),V(12,22,-34),50,44)},
            {id="ramp",at=f,len=4.4,light=FIRST,amb="field",who="КОСТА",hits={{.8,"fall",.7},{3.2,"boom",.5}},jolt={{3.2,.6}},hand=.7,cam=eye(strip(4790),V(-15,5,112),V(-12,4.6,106),V(0,12,56),V(0,9,56),52,46),say={{.6,"Открываю рампу!"}}},
            {id="lights",at=f,len=3.2,light=FIRST,amb="road",hits={{0,"whoosh",.8}},hand=1.4,cam=eye(O,V(4506,2.2,1761.5),V(4500,2.6,1761),V(4440,3.6,1755),V(4476,3.4,1755),50,58)},
        }
        film.film(list,{},function(s,t) local x=s.id=="props" and 4790+t*t*1.2 or 4790 P.set(strip(x),s.id=="ramp" and film.smoothed((t-.7)/2.4) or s.id=="props" and 0 or 1,.5+t*.4,t) if j then j:PivotTo(O*C(s.id=="lights" and 4418+t*t*22 or 4400,.1,1755)*A(0,-pi/2,0)) end end,{light=FIRST,back=FIRST,score="heist",begin=function() P=plane(film.set) j=jeep(film.set) end,after=after})
    end
    function M.inside(after)
        local P,j,fly,cl local f=(O*C(5900,0,1755)).Position local a=SKY.Position local spark
        local list={
            {id="chase",at=f,len=3.6,light=FIRST,amb="road",who="БИГ",say={{.5,"Давай! Прямо внутрь!"}},hits={{2.5,"whoosh",1},{3.2,"boom",.8}},hand=1.8,jolt={{2.6,.8}},raw=true,cam=function(q,t) t=t or q*3.6 local x=5700+t*100 return look(V(X+x-154+q*40,3.6+q*5,1755+15-q*7),V(X+x-72+q*14,7+q*2,1755)),56 end},
            {id="brake",at=a,len=3.6,light=FIRST,amb="cabin",who="КОСТА",hits={{.5,"boom",.9}},jolt={{.5,1.2},{1.5,.6}},hand=1.2,cam=eye(SKY,V(-7,8.4,-24),V(-6,9.4,-28),V(0,9,40),V(0,8.6,14),62,54),say={{.7,"Тормози! Тормози!"}}},
            {id="lift",at=f,len=5,light=SUN,amb="jet",fade=true,hits={{0,"boom",.7}},hand=.5,cam=eye(O,V(6200,9,1560),V(6216,14,1566),V(5960,14,1755),V(6300,70,1755),40,46)},
            {id="big",at=a,len=4.4,light=SUN,amb="cabin",who="БИГ",dof={at=(SKY*C(-5.6,11,22)).Position,r=3,far=.5,near=.5},cam=eye(SKY,V(-7.6,10.6,8.5),V(-7.9,11,11),V(-5.8,10.6,22),V(-5.6,10.9,22),46,40),say={{.4,"Мы в самолёте. На машине. В самолёте!"}}},
        }
        film.film(list,PEOPLE,function(s,t,q,f_) spark.Enabled=s.id=="brake" and t>.4 and t<1.9
            if s.id=="chase" then local x=5700+t*100 P.set(strip(x),1,1.6,t) local u=film.smoothed((t-1.6)/1.7) if j then local a=-118+u*74 local up=clamp((a+76)/26,0,1) j:PivotTo(O*C(x+a,.1+up*6,1755)*A(0,-pi/2,0)*A(up>0 and up<1 and .22 or 0,0,0)) end
            elseif s.id=="brake" then P.set(SKY,1,1.6,t) local u=clamp((t-.3)/1.5,0,1) if j then j:PivotTo(SKY*C(sin(u*5)*.8*(1-u),6.1,74-58*(1-(1-u)^2))*A(0,sin(u*4)*.16*(1-u),0)) end
            elseif s.id=="lift" then local u=t/5 local x=5930+u*430 P.set(strip(x,max(0,u-.25)^2*150,min(.16,max(0,u-.18)*.5)),1-u*.4,1.8,t) if j then j:PivotTo(C(0,-3000,0)) end
            else P.set(SKY,1,1.6,t) if j then j:PivotTo(SKY*C(0,6.1,24)) end act(f_.big,SKY*look(V(-5.6,6,22),V(-2,6,8)),"explain",t,{talk=film.says(s,t)}) act(f_.kosta,SKY*look(V(6,6,27),V(0,6,8)),"cross",t+1,{look=.4}) act(f_.hero,SKY*look(V(-6.8,6,29),V(-3,6,8)),"stand",t+2) end
        end,{light=FIRST,back=SUN,score="heist",begin=function() P=plane(film.set) j=jeep(film.set) clouds(film.set,SKY.Position,SKY.LookVector*-1) local p=film.part(V(6,.4,1),0,nil,{Transparency=1,CFrame=SKY*C(0,6.4,22)}) spark=Instance.new("ParticleEmitter") spark.Texture="rbxasset://textures/particles/sparkles_main.dds" spark.Rate=160 spark.Lifetime=NumberRange.new(.2,.5) spark.Speed=NumberRange.new(10,26) spark.SpreadAngle=Vector2.new(40,40) spark.Size=NumberSequence.new(.22,0) spark.LightEmission=1 spark.Color=ColorSequence.new(hx(0xFFC25A)) spark.Enabled=false spark.Parent=p film.lamp(SKY*C(0,22,10),0xFFE2B4,46,2) end,after=after})
    end
    function M.jump(after)
        local P local a=SKY.Position
        local list={
            {id="edge",at=a,len=4.2,light=SUN,amb="gust",who="БИГ",hits={{0,"boom",.5}},hand=.8,cam=eye(SKY,V(-3.4,10.6,24),V(-1.6,10.4,30),V(0,10,60),V(0,9.6,70),54,48),say={{.5,"Я говорил, что боюсь высоты?"}}},
            {id="push",at=a,len=2.6,light=SUN,amb="gust",who="КОСТА",hits={{1.1,"whoosh",1}},hand=1,cam=eye(SKY,V(15,7,86),V(16,5,90),V(0,8.5,68),V(0,3,84),52,58),say={{.2,"Поздно!"}}},
            {id="fall",at=a,len=3.4,light=SUN,amb="gust",hits={{0,"whoosh",.8},{.4,"boom",.6}},hand=1.2,cam=eye(SKY,V(-4,-26,112),V(-10,-62,138),V(0,2,84),V(4,-24,100),64,56)},
        }
        film.film(list,PEOPLE,function(s,t,q,f_) P.set(SKY,1,1.6,t) local N={"big","hero","kosta"}
            for i,n in ipairs(N) do local x=({-4.6,0,4.6})[i]
                if s.id=="edge" then act(f_[n],SKY*look(V(x,5.4,62+i%2*2),V(x*.6,5.4,99)),n=="kosta" and "stand" or "stand",t+i,{talk=n=="big" and film.says(s,t),look=n=="big" and -.5 or 0})
                elseif s.id=="push" then local u=max(0,t-1-i%3*.18) act(f_[n],SKY*C(x,1.5-u*u*30,74+u*20)*A(0,pi,0)*A(-min(1.2,u*2),0,0),u>0 and "spread" or n=="kosta" and "point" or "stand",t+i,{talk=n=="kosta" and film.says(s,t)})
                else act(f_[n],SKY*C(x*(1.6+t*.8),-4-t*17-i*2,92+t*12)*A(0,pi,0)*A(-1.2,0,sin(t*2+i)*.3),"spread",t+i,{}) end
                if f_[n] then f_[n].extra=f_[n].extra or {} if not f_[n].pack then f_[n].pack=true local b=f_[n].model:FindFirstChild("UpperTorso") if b then local p=film.part(V(1.9,2.1,.9),0xE2562C,Enum.Material.Fabric) p.Parent=f_[n].model f_[n].extra[#f_[n].extra+1]={p,b,C(0,-.1,.95)} end end end end
        end,{light=SUN,back=SUN,score="sky",begin=function() P=plane(film.set) clouds(film.set,SKY.Position,SKY.LookVector*-1) film.lamp(SKY*C(0,20,40),0xFFE2B4,40,1.6) end,after=after})
    end
    function M.last(sum,after)
        local P local f,d=FIELD_.Position,D.Position
        local list={
            {id="gold",at=d,len=5.2,who="ХОЛТ",hits={{0,"boom",.6}},dof={at=(D*C(0,4.4,1.5)).Position,r=3.4,far=.6,near=.4},cam=eye(D,V(-2.3,5.2,9.4),V(-1.4,5.2,7),V(.4,4.4,1.5),V(.9,4.8,-1.6),44,40),say={{.6,"Тридцать лет службы, и ни разу так красиво."}}},
            {id="vince",at=d,len=4.4,who="ВИНС",dof={at=(D*C(5.8,4.6,5.2)).Position,r=3.4,far=.55,near=.5},cam=eye(D,V(-1.8,5.2,-2.6),V(-2.6,5.4,-3.6),V(5.4,4.8,5),V(4.6,4.8,4.6),42,46),say={{.4,"Самолёт сел вовремя. Просто пустой."}}},
            {id="empty",at=f,len=6,fade=true,light={hour=6.9,con=.05},amb="field",title="ДЕЛО СДЕЛАНО",caption="ВАША ДОЛЯ  "..sum,hits={{.4,"boom",.9}},hand=.2,cam=eye(strip(5400),V(-34,5,120),V(-14,7,104),V(0,14,40),V(0,12,0),50,44)},
        }
        local people=table.clone(PEOPLE) people.vince=function() return film.person("Vince",7) end film.film(list,people,function(s,t,q,f_)
            if s.id=="empty" then P.set(strip(5400),1,0,t) return end P.set(C(0,-3000,0),0,0,t)
            act(f_.holt,D*look(V(1.4,0,-3.2),V(0,0,1.5)),"stand",t,{talk=s.id=="gold" and film.says(s,t)}) act(f_.big,D*look(V(-4.4,0,5.3),V(0,0,1.5)),"lean",t+1) act(f_.kosta,D*look(V(-7.2,0,-.4),V(0,0,1.5)),"cross",t+2) act(f_.hero,D*look(V(1.8,0,6.2),V(0,0,1.5)),"stand",t+3) act(f_.vince,D*look(V(5.8,0,5.4),V(0,0,1.5)),"stand",t,{talk=s.id=="vince" and film.says(s,t)})
        end,{light=film.DEN,amb="hall",score="warm",goes=false,begin=function() film.den(D) for i,x in ipairs({-2.6,1.9}) do local m=film.model("crate",D*C(x,3.22,1.6)*A(0,i==1 and .25 or -.2,0)) if m then pcall(m.ScaleTo,m,.5) end end film.lamp(D*C(0,6.4,3),0xFFC14E,13,1.8) P=plane(film.set) end,after=after})
    end
    return F
end
return Flight
