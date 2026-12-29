-- R59: explosions. One place for every blast of the game: rockets, grenades, shot cars, cars of other players. All pictures
-- are drawn for this game (tools_guns/fx.c). Everything lives in small pools; the number of particles follows G.quality.
local Boom={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local clamp,sin,cos,exp,pi,min,max,floor,rnd=math.clamp,math.sin,math.cos,math.exp,math.pi,math.min,math.max,math.floor,math.random
Boom.TEX={fire="rbxassetid://137056431881449",smoke="rbxassetid://85551789190989",ring="rbxassetid://106742930163456",scorch="rbxassetid://113008931681826",spark="rbxassetid://92365100826623"}
Boom.CLIPS={big=138533090376585,small={134825578212679,139210252225248,97393808540165,81147616496078,140615626179933}}
-- A car thrown up by a blast: height, turn and the last tilt over time. seed 0..1 makes every flight different but equal on
-- every device. Returns the offset in the frame of the car and true when it lies still.
function Boom.toss(t,seed,power)
    local up=(26+10*seed)*(power or 1) local g=92
    local t1=2*up/g local t2=t1*.36 local t3=t2*.4
    local y,phase=0,1
    if t<t1 then y=up*t-g*t*t/2 phase=t/t1
    elseif t<t1+t2 then local q=t-t1 y=up*.36*q-g*q*q/2
    elseif t<t1+t2+t3 then local q=t-t1-t2 y=up*.144*q-g*q*q/2 end
    local side=seed*7919%1>.5 and 1 or -1
    local flip=seed*104729%1<.3
    local k=phase*phase*(3-2*phase)
    local wob=t>t1 and exp(-(t-t1)*7)*sin((t-t1)*26) or 0
    local roll=side*(flip and 2*pi*k or .55*sin(phase*pi)*(1-.2*seed))+.045*side*k+wob*.10*side
    local pitch=(.30-.6*(seed*31%1))*sin(phase*pi)+.03*k+wob*.05
    local yaw=side*(.35+.5*(seed*17%1))*k
    local sink=.34*k
    return C(0,max(0,y)+1.9-sink,0)*A(pitch,yaw,roll)*C(0,-1.9,0),t>t1+t2+t3+.7
end
-- R134: a car that is blown up flies, bursts just past the top of its flight and is gone; only pieces come down. When it is gone:
Boom.LIFT=1.6
function Boom.flight(seed,power) return 2*(26+10*seed)*power/92*.6 end
function Boom.client(c)
local G,sound=c.G,c.sound
local B={live={},quake=0,tossed={},embers={}}
local bag=Instance.new("Folder") bag.Name="NYDBoom" bag.Parent=workspace
local FAR=C(0,-420,0)
local function N(...) local k={} for i,p in ipairs({...}) do k[i]=NumberSequenceKeypoint.new(p[1],p[2],p[3] or 0) end return NumberSequence.new(k) end
local function rgb(n) return Color3.fromRGB(floor(n/65536),floor(n/256)%256,n%256) end
local function ghost(size,mat) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Size=size p.Material=mat or Enum.Material.SmoothPlastic p.CFrame=FAR p.Parent=bag return p end
local function emit(parent,name,tex)
    local e=Instance.new("ParticleEmitter") e.Name=name e.Texture=tex e.Rate=0 e.Enabled=true e.EmissionDirection=Enum.NormalId.Top e.LockedToPart=false e.Parent=parent
    return e
end
local function flames(e,k,life)
    e.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid8x8 e.FlipbookMode=Enum.ParticleFlipbookMode.OneShot
    e.Lifetime=NumberRange.new(life*.7,life) e.Size=N({0,k*.35},{.14,k*.85},{1,k*1.3}) e.Rotation=NumberRange.new(-45,45) e.RotSpeed=NumberRange.new(-22,22)
    e.LightEmission=.5 e.LightInfluence=0 e.Brightness=2.4 e.Transparency=N({0,0},{.8,.05},{1,1})
end
local function clouds(e,from,to)
    e.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid4x4 e.FlipbookMode=Enum.ParticleFlipbookMode.Loop e.FlipbookFramerate=NumberRange.new(0) e.FlipbookStartRandom=true
    e.Color=ColorSequence.new(rgb(from),rgb(to)) e.LightInfluence=1 e.LightEmission=0 e.Rotation=NumberRange.new(-60,60) e.RotSpeed=NumberRange.new(-16,16)
end
-- ---------- one explosion set: a holder with all its emitters
local sets,turn={},0
local function make()
    local p=ghost(V(1,1,1)) p.Transparency=1
    local s={p=p}
    s.flash=emit(p,"Flash","rbxasset://textures/particles/sparkles_main.dds") s.flash.LightEmission=1 s.flash.LightInfluence=0 s.flash.Brightness=9 s.flash.Color=ColorSequence.new(rgb(0xFFF3D2),rgb(0xFFB45A)) s.flash.Lifetime=NumberRange.new(.10,.17) s.flash.Speed=NumberRange.new(0) s.flash.ZOffset=3
    s.fire=emit(p,"Fire",Boom.TEX.fire) s.fire.SpreadAngle=Vector2.new(180,180) s.fire.Drag=5 s.fire.Acceleration=V(0,7,0) s.fire.ZOffset=1.5
    s.smoke=emit(p,"Smoke",Boom.TEX.smoke) clouds(s.smoke,0x2E2B29,0x7A7773) s.smoke.SpreadAngle=Vector2.new(65,65) s.smoke.Drag=1.5 s.smoke.Acceleration=V(1.4,3.4,0) s.smoke.Lifetime=NumberRange.new(3.2,6.4)
    s.spark=emit(p,"Sparks",Boom.TEX.spark) s.spark.Orientation=Enum.ParticleOrientation.VelocityParallel s.spark.SpreadAngle=Vector2.new(82,82) s.spark.LightEmission=1 s.spark.LightInfluence=0 s.spark.Brightness=6 s.spark.Drag=1.3 s.spark.Acceleration=V(0,-78,0)
    s.spark.Color=ColorSequence.new(rgb(0xFFE2A0),rgb(0xFF5A16)) s.spark.Lifetime=NumberRange.new(.45,1.35) s.spark.Size=N({0,1.1},{.6,.6},{1,0})
    s.ring=emit(p,"Ring",Boom.TEX.ring) s.ring.Orientation=Enum.ParticleOrientation.VelocityPerpendicular s.ring.SpreadAngle=Vector2.zero s.ring.Speed=NumberRange.new(.02) s.ring.Lifetime=NumberRange.new(.36) s.ring.LightEmission=.75 s.ring.LightInfluence=0 s.ring.Transparency=N({0,.25},{.5,.6},{1,1}) s.ring.Color=ColorSequence.new(rgb(0xFFEBCB))
    s.dust={}
    for i=1,6 do
        local a=Instance.new("Attachment") a.CFrame=A(0,i*pi/3,0)*C(0,0,-1) a.Parent=p
        local e=emit(a,"Dust",Boom.TEX.smoke) clouds(e,0x8C8377,0xB4ADA2) e.EmissionDirection=Enum.NormalId.Front e.SpreadAngle=Vector2.new(4,30) e.Drag=4.6 e.Lifetime=NumberRange.new(1,2) s.dust[i]=e
    end
    local l=Instance.new("PointLight") l.Color=rgb(0xFF9A45) l.Brightness=0 l.Shadows=false l.Parent=p s.light=l
    return s
end
local function take()
    local n=(G.quality or 3)>=3 and 6 or 4
    turn=turn%n+1
    local s=sets[turn] if not s then s=make() sets[turn]=s end
    return s
end
-- ---------- burnt ground
local marks,markAt={},0
local rays=RaycastParams.new() rays.FilterType=Enum.RaycastFilterType.Exclude
local function ground(pos)
    local skip={bag} for _,q in ipairs(c.ignore and c.ignore() or {}) do skip[#skip+1]=q end
    rays.FilterDescendantsInstances=skip
    return workspace:Raycast(pos+V(0,1.5,0),V(0,-26,0),rays)
end
local function scorch(pos,d,hit)
    if not hit or (pos-hit.Position).Magnitude>d*.75 then return end
    markAt=markAt%8+1
    local m=marks[markAt]
    if not m then
        m={p=ghost(V(1,.05,1))} m.p.Transparency=1
        m.d=Instance.new("Decal") m.d.Face=Enum.NormalId.Top m.d.Texture=Boom.TEX.scorch m.d.Parent=m.p marks[markAt]=m
    end
    m.p.Size=V(d,.05,d) m.d.Transparency=.08 m.t=os.clock()+26
    local n=hit.Normal local side=math.abs(n.Y)>.95 and V(1,0,0) or n:Cross(V(0,1,0)).Unit
    m.p.CFrame=CFrame.fromMatrix(hit.Position+n*(.02+markAt*.002),side,n)*A(0,rnd()*6.28,0)
end
-- ---------- burning pieces that fly in an arc and leave a trail
local bits,bitAt={},0
local function scrap(pos,floorY,power,wheel,stay)
    bitAt=bitAt%48+1
    local b=bits[bitAt]
    if not b then
        b={p=ghost(V(1,1,1),Enum.Material.CorrodedMetal)} b.a=Instance.new("Attachment") b.a.Parent=b.p
        b.f=emit(b.a,"Trail",Boom.TEX.fire) flames(b.f,1.7,.55) b.f.Speed=NumberRange.new(0,1.5) b.f.SpreadAngle=Vector2.new(180,180) b.f.LockedToPart=false
        b.s=emit(b.a,"Trace",Boom.TEX.smoke) clouds(b.s,0x3A3633,0x8A8683) b.s.Lifetime=NumberRange.new(.8,1.5) b.s.Size=N({0,.5},{1,2.6}) b.s.Transparency=N({0,.45},{1,1}) b.s.Speed=NumberRange.new(0,1)
        bits[bitAt]=b
    end
    b.p.Shape=wheel and Enum.PartType.Cylinder or Enum.PartType.Block
    b.p.Size=wheel and V(.8,2.3,2.3) or V(.3+rnd()*1.1,.12+rnd()*.3,.4+rnd()*1.3) b.p.Color=wheel and rgb(0x141416) or rgb(rnd()<.5 and 0x26231F or 0x3B352E) b.p.Material=wheel and Enum.Material.SmoothPlastic or Enum.Material.CorrodedMetal
    local a=rnd()*2*pi local out=(16+rnd()*34)*power
    b.v=V(cos(a)*out,(30+rnd()*38)*power,sin(a)*out) b.w=V(rnd()-.5,rnd()-.5,rnd()-.5)*22 b.at=pos b.r=A(rnd()*6,rnd()*6,0) b.floor=floorY+(wheel and .5 or .12) b.t=os.clock()+(stay or 2.6)+rnd()*1.6 b.cold=os.clock()+2.4+rnd()*1.4 b.hop=0 b.p.Transparency=0
    b.f.Rate=(G.quality or 3)>=3 and 26 or 13 b.s.Rate=(G.quality or 3)>=3 and 16 or 6
    B.live[b]=true
end
-- how long the pieces of a car lie on the road
local function STAY() return (G.quality or 3)>=3 and 11 or 6 end
-- ---------- the blast itself. size: about the radius of the damage; o.car: a car blew up, o.quiet: no sound (a second bang)
function B.fire(pos,size,o)
    o=o or {}
    local cam=c.camera().CFrame.Position local far=(cam-pos).Magnitude
    if far>900 then return end
    if G.trafficAlert and not o.quiet then G.trafficAlert(pos) end
    local q=({.35,.6,1,1.45})[clamp(G.quality or 3,1,4)]*(far>320 and .5 or 1)
    if G.effects==false then q=min(q,.35) end
    local k=size
    local hit=ground(pos) local low=hit and pos.Y-hit.Position.Y or 99
    local s=take()
    s.p.CFrame=C(pos+V(0,low<1.2 and 1.2-low or 0,0))
    s.flash.Size=N({0,k*2.2},{1,k*.4}) s.flash:Emit(2)
    flames(s.fire,k*.95,1.55) s.fire.Speed=NumberRange.new(k*.25,k*1.7) s.fire:Emit(floor(3+7*q))
    s.smoke.Size=N({0,k*.5},{.3,k*1.0},{1,k*1.9}) s.smoke.Speed=NumberRange.new(k*.35,k*1.25) s.smoke.Transparency=N({0,1},{.07,.22},{.5,.5},{1,1}) s.smoke:Emit(floor(3+9*q))
    s.spark.Speed=NumberRange.new(34,72+k*3) s.spark:Emit(floor(8+30*q))
    if low<k*.8 then
        s.ring.Size=N({0,2},{1,k*4.4}) s.ring:Emit(1)
        if q>=.6 then for _,e in ipairs(s.dust) do e.Speed=NumberRange.new(k*1.6,k*3.1) e.Size=N({0,k*.18},{1,k*.75}) e.Transparency=N({0,.35},{1,1}) e:Emit(q>=1 and 3 or 1) end end
        if not o.air then scorch(pos,k*1.7,hit) end
    end
    s.light.Range=min(60,k*4.2) s.on=os.clock() s.bright=13
    local floorY=hit and hit.Position.Y or pos.Y-30
    for i=1,floor((o.car and 5 or 3)*q+.5) do scrap(pos+V(0,.8,0),floorY,.75+k*.018,o.car and i<=2 and not o.whole,o.car and STAY() or nil) end
    if o.pieces then for i=1,4+floor(5*q+.5) do scrap(pos,floorY,.62,i<=4,STAY()) end end
    -- the picture shakes: near and big more, sound arrives later
    if G.shake~=false then B.quake=max(B.quake,clamp(k/14,.4,1.3)*clamp(1-far/(k*11),0,1)) end
    if not o.quiet and sound then
        local id=k>=15 and Boom.CLIPS.big or Boom.CLIPS.small[rnd(#Boom.CLIPS.small)]
        local vol=k>=15 and 2.6 or 2.1
        if far>90 then task.delay(far/1230,sound,id,pos,vol,(.92+rnd()*.12)*(far>400 and .8 or 1),1800) else sound(id,pos,vol,.92+rnd()*.12,1800) end
    end
end
-- ---------- fire that stays on a wreck; "WreckSmoke" is what G.mendTraffic removes again
function B.burn(part,offset,time)
    if not part then return end
    local a=part:FindFirstChild("WreckSmoke") if a then a:Destroy() end
    a=Instance.new("Attachment") a.Name="WreckSmoke" a.CFrame=offset or C(0,1.6,0) a.Parent=part
    local rich=(G.quality or 3)>=3
    local f=emit(a,"Fire",Boom.TEX.fire) flames(f,4.6,1) f.Speed=NumberRange.new(3,7) f.SpreadAngle=Vector2.new(38,38) f.Acceleration=V(0,6,0) f.Rate=rich and 13 or 6
    local s=emit(a,"Smoke",Boom.TEX.smoke) clouds(s,0x1F1D1C,0x6E6B69) s.Lifetime=NumberRange.new(3,5.5) s.Size=N({0,2.2},{1,11}) s.Transparency=N({0,1},{.1,.35},{1,1}) s.Speed=NumberRange.new(5,9) s.SpreadAngle=Vector2.new(14,14) s.Acceleration=V(1.6,2.6,0) s.Rate=rich and 7 or 3
    local l=Instance.new("PointLight") l.Name="Burn" l.Color=rgb(0xFF8C3C) l.Range=26 l.Brightness=3 l.Shadows=false l.Parent=a
    B.embers[#B.embers+1]={a=a,f=f,s=s,l=l,t=os.clock()+(time or 16)}
end
-- ---------- R85: a burning puddle on the road
function B.pool(pos,radius,time)
    if (c.camera().CFrame.Position-pos).Magnitude>700 then return end
    local rp=RaycastParams.new() rp.FilterDescendantsInstances={bag} rp.RespectCanCollide=true
    local hit=workspace:Raycast(pos+V(0,2,0),V(0,-14,0),rp) local at=hit and hit.Position or pos
    local p=ghost(V(radius*1.5,.3,radius*1.5)) p.Transparency=1 p.CFrame=C(at+V(0,.25,0)) p.Name="Pool"
    local q=G.quality or 3 local rate=G.effects==false and 9 or ({12,24,40,56})[clamp(q,1,4)]
    local f=emit(p,"Fire",Boom.TEX.fire) flames(f,3.4,.95) f.Speed=NumberRange.new(2,6) f.SpreadAngle=Vector2.new(16,16) f.Acceleration=V(0,7,0) f.Rate=rate f:Emit(q>=3 and 26 or 10)
    local s=emit(p,"Smoke",Boom.TEX.smoke) clouds(s,0x1F1D1C,0x5E5B59) s.Lifetime=NumberRange.new(2,4) s.Size=N({0,2.5},{1,9}) s.Transparency=N({0,1},{.15,.5},{1,1}) s.Speed=NumberRange.new(5,9) s.SpreadAngle=Vector2.new(14,14) s.Acceleration=V(1.4,2.6,0) s.Rate=q>=3 and 7 or 3
    local l=Instance.new("PointLight") l.Name="Burn" l.Color=rgb(0xFF8C3C) l.Range=30 l.Brightness=4 l.Shadows=false l.Parent=p
    scorch(at,radius*1.2,hit)
    B.embers[#B.embers+1]={a=p,f=f,s=s,l=l,t=os.clock()+time} game:GetService("Debris"):AddItem(p,time+14)
    return p
end
-- ---------- the car leaves the ground, turns and falls back; two smaller bangs follow
function B.throw(obj,o)
    -- R69: the next blast found the car in the air and took that place for the ground: it hung there. While it flies it is
    -- left alone, and the ground is the height it stood on before the first blast.
    if B.tossed[obj] then return end
    local at=obj:GetPivot()
    local ground=obj:GetAttribute("BlastGround")
    if ground then at=C(0,ground-at.Position.Y,0)*at else obj:SetAttribute("BlastGround",at.Position.Y) end
    local seed=o and o.seed or (math.abs(at.X*12.9898+at.Z*78.233)*43.7585)%1
    local power=o and o.power or 1
    B.tossed[obj]={at=at,t=os.clock(),seed=seed,power=power,gone=o and o.gone and os.clock()+Boom.flight(seed,power) or nil}
end
-- R134: the car bursts in the air and nothing of it is left but the pieces. G.vanished tells its owner (street, kerb, police, passenger)
function B.gone(obj,at)
    at=at or obj:GetPivot()
    B.fire(at.Position+V(0,1.2,0),10,{car=true,air=true,pieces=true})
    if obj then B.tossed[obj]=nil if G.vanished then G.vanished(obj) else obj:PivotTo(FAR) end end
end
function B.car(obj,o)
    o=o or {}
    local at=obj and obj:GetPivot() or o.at
    if not at then return end
    B.fire(at.Position+V(0,2.4,0),o.size or 12,{car=true,whole=obj~=nil})
    if obj then
        if not o.still then B.throw(obj,{seed=o.seed,power=max(.9,o.power or 1)*Boom.LIFT,gone=true}) end
        return
    end
    for i,t in ipairs({.42,1.05}) do task.delay(t,function()
        if (c.camera().CFrame.Position-at.Position).Magnitude>420 then return end
        B.fire(at*V(i==1 and 1.2 or -.8,2.6,i==1 and -5 or 5.5),i==1 and 6.5 or 5,{air=true,quiet=i==2})
    end) end
end
-- ---------- a rocket in the air: flame, thick trail, whistle. Returns move(cframe) and stop()
function B.trail(kind)
    local p=ghost(V(.3,.3,.3)) p.Transparency=1
    local a=Instance.new("Attachment") a.CFrame=C(0,0,.9) a.Parent=p
    if kind=="rocket" then
        local f=emit(a,"Jet",Boom.TEX.fire) flames(f,2.2,.28) f.EmissionDirection=Enum.NormalId.Back f.Speed=NumberRange.new(10,18) f.Rate=60
        local l=Instance.new("PointLight") l.Color=rgb(0xFFA455) l.Range=22 l.Brightness=5 l.Parent=p
    end
    if kind=="molotov" then
        local f=emit(a,"Rag",Boom.TEX.fire) flames(f,.8,.3) f.Speed=NumberRange.new(0,2) f.SpreadAngle=Vector2.new(60,60) f.Rate=40
        local l=Instance.new("PointLight") l.Color=rgb(0xFFA455) l.Range=12 l.Brightness=2.4 l.Parent=p
    end
    local s=emit(a,"Smoke",Boom.TEX.smoke) clouds(s,0xCFCAC4,0x9A9692) s.Lifetime=NumberRange.new(kind=="rocket" and 1.3 or .5,kind=="rocket" and 2.4 or .9) s.Size=N({0,kind=="rocket" and .8 or .3},{1,kind=="rocket" and 4.2 or 1.4}) s.Transparency=N({0,.25},{1,1}) s.Speed=NumberRange.new(0,2) s.SpreadAngle=Vector2.new(180,180)
    s.Rate=kind=="rocket" and ((G.quality or 3)>=3 and 110 or 50) or 24
    return p,function() for _,e in ipairs(p:GetDescendants()) do if e:IsA("ParticleEmitter") then e.Rate=0 elseif e:IsA("PointLight") then e.Brightness=0 end end game:GetService("Debris"):AddItem(p,2.6) end
end
-- the flame and the cloud behind the tube when a rocket leaves
local back
function B.backblast(cf)
    if not back then
        local p=ghost(V(1,1,1)) p.Transparency=1 back={p=p}
        back.f=emit(p,"Fire",Boom.TEX.fire) flames(back.f,3.4,.5) back.f.EmissionDirection=Enum.NormalId.Back back.f.SpreadAngle=Vector2.new(13,13) back.f.Speed=NumberRange.new(18,46) back.f.Drag=5
        back.s=emit(p,"Smoke",Boom.TEX.smoke) clouds(back.s,0xBDB8B1,0x8F8B86) back.s.EmissionDirection=Enum.NormalId.Back back.s.SpreadAngle=Vector2.new(24,24) back.s.Speed=NumberRange.new(12,44) back.s.Drag=4 back.s.Lifetime=NumberRange.new(1.2,2.6) back.s.Size=N({0,1.2},{1,7}) back.s.Transparency=N({0,.3},{1,1})
    end
    back.p.CFrame=cf*C(0,0,4.4) back.f:Emit(6) back.s:Emit((G.quality or 3)>=3 and 14 or 6)
end
function B.tick(dt)
    local now=os.clock()
    for _,s in ipairs(sets) do if s.on then local t=now-s.on s.light.Brightness=t<.7 and s.bright*(1-t/.7)^2 or 0 if t>=.7 then s.on=nil end end end
    for b in pairs(B.live) do
        if b.cold and now>b.cold then b.cold=nil b.f.Rate=0 b.s.Rate=0 end
        if now>b.t then B.live[b]=nil b.p.CFrame=FAR b.f.Rate=0 b.s.Rate=0
        elseif now>b.t-.8 then b.p.Transparency=1-(b.t-now)/.8
        elseif b.v then
            b.v-=V(0,74*dt,0) b.at+=b.v*dt
            if b.at.Y<b.floor then b.at=V(b.at.X,b.floor,b.at.Z) b.hop+=1 if b.hop>2 then b.v=nil if b.cold then b.f.Rate=5 b.s.Rate=3 end else b.v=V(b.v.X*.5,-b.v.Y*.36,b.v.Z*.5) b.w*=.6 end end
            if b.v then b.r=A(b.w.X*dt,b.w.Y*dt,b.w.Z*dt)*b.r end
            b.p.CFrame=C(b.at)*b.r
        end
    end
    for obj,o in pairs(B.tossed) do
        if not obj.Parent then B.tossed[obj]=nil
        else
            local off,done=Boom.toss(now-o.t,o.seed,o.power)
            obj:PivotTo(o.at*off)
            if o.gone and now>=o.gone then B.gone(obj)
            elseif done then B.tossed[obj]=nil end
        end
    end
    for i=#B.embers,1,-1 do
        local e=B.embers[i]
        if not e.a.Parent then table.remove(B.embers,i)
        elseif now>e.t then e.f.Rate=0 e.l.Brightness=0 e.s.Rate=2.5 if now>e.t+9 then e.s.Rate=0 table.remove(B.embers,i) end
        else e.l.Brightness=2.6+1.1*sin(now*17+i)*sin(now*7.3) end
    end
    for _,m in ipairs(marks) do if m.t and now>m.t then local k=(now-m.t)/4 if k>=1 then m.t=nil m.p.CFrame=FAR else m.d.Transparency=.08+.92*k end end end
    if B.quake>.004 then
        local cam=c.camera() local q=B.quake*B.quake
        cam.CFrame=cam.CFrame*C(sin(now*53)*.32*q,sin(now*61+1)*.32*q,0)*A(sin(now*47)*.028*q,sin(now*41+2)*.024*q,sin(now*37)*.034*q)
        B.quake*=exp(-dt*3.4)
    end
end
G.boom=B
return B
end
return Boom
