-- R103: the ends of a car come apart like real ones. The bonnet, the boot and both bumpers are pieces of their own in every body
-- (names Q.. of the files), with the engine, the lamp boxes and the walls of the bay behind them. A blow folds the bonnet and lets it
-- spring open, a bumper hangs down on the side that was hit and drags over the road, the next blow (or the wind) tears it off;
-- behind the bumper there are the steel beam, its boxes and the radiators. The look was tuned with tools/cars/crush/f4.py.
-- Same rule as in module Dents: a piece of the body changes neither colour nor transparency; what has flown away waits far below.
local Panels={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local max,min,abs,clamp,sin,cos=math.max,math.min,math.abs,math.clamp,math.sin,math.cos
local AWAY=C(0,-70,0)
Panels.HEAVY={btr=true,btrt=true,bastion=true,bars=true} -- armour does not flap
Panels.LIDLESS={eurovan=true,sprinter=true,lct=true,ambul=true,swat=true,travel=true,ramp=true,gclass=true} -- vans: what is called a bonnet there is their face
local function rgb(n) return Color3.fromRGB(math.floor(n/65536),math.floor(n/256)%256,n%256) end
-- the pieces of the four ends: list of {part,cf,size,code,bones,set}
function Panels.gather(list,name)
    local kind=(name or ""):match("^(%w-)_") or ""
    if Panels.HEAVY[kind] then return nil end
    local P={s={},n=0}
    for _,k in ipairs(list) do
        local q=P[k.code] local c,h=k.cf.Position,k.size*.5
        if not q then q={list={},lo=c-h,hi=c+h} P[k.code]=q P.n+=1 end
        q.lo=V(min(q.lo.X,c.X-h.X),min(q.lo.Y,c.Y-h.Y),min(q.lo.Z,c.Z-h.Z)) q.hi=V(max(q.hi.X,c.X+h.X),max(q.hi.Y,c.Y+h.Y),max(q.hi.Z,c.Z+h.Z))
        q.list[#q.list+1]=k
    end
    if Panels.LIDLESS[kind] and P.HD then P.HD=nil P.n-=1 end
    if P.TK then -- a lid flies up and off; one that carries its window frame only gapes; a whole tail gate stays shut
        local tall=P.TK.hi.Y-P.TK.lo.Y
        if Panels.LIDLESS[kind] or tall>3.25 then P.TK=nil P.n-=1 elseif tall>2.6 then P.TK.most,P.TK.holds=.17,true end
    end
    return P.n>0 and P or nil
end
-- a blow: what it does to the ends. h: {kind,x,z,power}, speed in studs a second. Returns the pieces that fly off now
function Panels.hit(P,h,speed)
    local s,off=P.s,{}
    local p=h.power or 40
    local side=h.x<0 and -1 or 1
    local function bumper(code,power)
        if not P[code] then return end
        local b=s[code]
        if b and b.off then return end
        if power>64 or b and power>28 then s[code]={off=true} off[#off+1]=code
        elseif power>27 then s[code]={side=side,a=clamp(.10+(power-27)*.0055,.10,.30)} end
    end
    local function lid(code,power,most,tear)
        if not P[code] then return end
        local b=s[code]
        if b and b.off then return end
        most=P[code].most or most
        local a=clamp(.05+(power-32)*.0088,.05,most)
        if not P[code].holds and (power>tear or b and b.a>.30 and power>58) then s[code]={off=true} off[#off+1]=code
        elseif power>32 then s[code]={side=side,a=max(b and b.a or 0,a)} end
    end
    if h.kind=="nose" then bumper("BF",p) lid("HD",h.pole and p*1.1 or p,.60,112)
    elseif h.kind=="tail" then bumper("BR",p) lid("TK",p,.42,122)
    elseif h.kind=="side" and abs(h.z or 0)>3.6 and p>46 then bumper((h.z or 0)<0 and "BF" or "BR",min(p,60)) end
    return off
end
-- the same out of the six figures of another player's car: no pieces fly, the state is enough
function Panels.fromFigures(P,d)
    local s=P.s
    local function set(code,v,lid)
        if not P[code] or s[code] and s[code].off then return end
        if v>(lid and .92 or .5) and not P[code].holds then s[code]={off=true}
        elseif v>.24 then s[code]={side=0,a=lid and clamp(v*.6,.08,P[code].most or .5) or .2} end
    end
    local a,b=max(d[1] or 0,d[2] or 0),max(d[5] or 0,d[6] or 0)
    local x1=(d[1] or 0)>(d[2] or 0) and -1 or 1 local x2=(d[5] or 0)>(d[6] or 0) and -1 or 1
    set("BF",a) set("HD",a,true) set("BR",b) set("TK",b,true)
    for code,x in pairs({BF=x1,HD=x1,BR=x2,TK=x2}) do if s[code] and s[code].side==0 then s[code].side=x end end
end
-- the field of a bonnet that folds along one line across: two flat halves. sh: by how much it became shorter
local function foldField(meta,box,sh)
    local L=box.hi.Z-box.lo.Z
    local ph=math.acos(clamp(1-sh/max(L,.5),.5,1))
    local pivot,crease=V(0,box.hi.Y-.05,box.hi.Z-.1),box.lo.Z+L*.46
    local rear,front=A(ph,0,0),A(-ph,0,0)
    local knee=rear*(V(0,pivot.Y,crease)-pivot)+pivot
    local g,F=meta.grid,{}
    for i,x in ipairs(g.x) do F[i]={} for j,y in ipairs(g.y) do F[i][j]={} for k,z in ipairs(g.z) do
        local c=V(x,y,z) local at,w
        if z>=crease then at=rear*(c-pivot)+pivot w=V(ph,0,0) else at=front*(c-V(0,pivot.Y,crease))+knee w=V(-ph,0,0) end
        F[i][j][k]={d=at-c,w=w}
    end end end
    return F
end
local function softField(meta,field,k)
    local g,F=meta.grid,{}
    for i=1,#g.x do F[i]={} for j=1,#g.y do F[i][j]={} for z=1,#g.z do local q=field[i][j][z] F[i][j][z]={d=q.d*k,w=q.w*k} end end end
    return F
end
function Panels.install(G)
    G.panelsOf,G.panelsHit,G.panelsFrom=Panels.gather,Panels.hit,Panels.fromFigures
    local kits={} -- [model]={parts,rel,at}
    local shelf
    local function box() if not shelf or not shelf.Parent then shelf=Instance.new("Folder") shelf.Name="NYDInnards" shelf.Parent=workspace end return shelf end
    -- bends and places the pieces of the ends; called after the body was bent with `field` (the same lattice)
    function G.panelsPlace(P,host,frame,meta,field,dents)
        local nose,tail=0,0
        for _,t in ipairs(dents or {}) do if t.kind=="nose" then nose=max(nose,t.depth) elseif t.kind=="tail" then tail=max(tail,t.depth) end end
        for code,s in pairs(P.s) do
            local q=P[code]
            local turn=AWAY
            if not s.off then
                local sd=s.side or 1
                if code=="HD" then
                    local L=q.hi.Z-q.lo.Z
                    local F=foldField(meta,q,min(nose*.8,L*.30))
                    for _,k in ipairs(q.list) do if #k.bones>0 then G.bendBones(k.bones,frame,F) end end
                    local pivot=V(0,q.hi.Y-.05,q.hi.Z-.1) local move=G.fieldAt(meta,field,V(0,q.hi.Y-.1,q.hi.Z))
                    turn=C(pivot+move)*A(s.a,0,0)*A(0,0,.03*sd)*A(0,-.035*sd,0)*C(-pivot)
                elseif code=="TK" then
                    local F=softField(meta,field,.25)
                    for _,k in ipairs(q.list) do if #k.bones>0 then G.bendBones(k.bones,frame,F) end end
                    local pivot=V(0,q.hi.Y-.05,q.lo.Z+.1) local move=G.fieldAt(meta,field,V(0,q.hi.Y-.1,q.lo.Z))
                    turn=C(pivot+move)*A(-s.a,0,0)*A(0,0,.03*sd)*C(-pivot)
                else
                    local f=code=="BF" and -1 or 1 local W=meta.dims.width/2
                    local pivot=V(-sd*W*.8,(q.lo.Y+q.hi.Y)/2,(q.lo.Z+q.hi.Z)/2-f*.3)
                    local low=G.fieldAt(meta,field,V(sd*W*.8,q.lo.Y,(q.lo.Z+q.hi.Z)/2))
                    local drop=max(0,q.lo.Y+low.Y-.10)
                    local ang=min(s.a,math.asin(min(.5,drop/(W*1.7))))
                    turn=C(pivot)*A(0,f*sd*s.a*.75,0)*A(0,0,-sd*ang)*C(-pivot)
                    s.corner=turn*V(sd*W*.8,q.lo.Y+low.Y,(q.lo.Z+q.hi.Z)/2)
                end
            end
            s.turn=turn
            for _,k in ipairs(q.list) do
                local set=k.set
                local p=set and set.parts[set.cur] or not set and k.part or nil
                if set then set.turn=turn end
                if p and p.Parent==host then p.CFrame=frame*turn*k.cf end
            end
        end
        if next(P.s) or P.back then G.innards(P,host,frame,meta,field,nose,tail) end
    end
    -- what one sees where a bumper or a bonnet is gone: beam, crush boxes, radiators with their ribs, a hose and a wire that hang,
    -- and the walls of the bay: the sheets of many bodies have no back, without these one looked through the wing at the street
    function G.innards(P,host,frame,meta,field,nose,tail)
        if not workspace or G.effects==false then return end
        local q=G.quality or 2
        local kit=kits[host]
        if kit then for _,p in ipairs(kit.parts) do p:Destroy() end end
        local parts,rel={},{}
        local W,H,F,B=meta.dims.width/2,meta.dims.height,meta.dims.front,meta.dims.rear
        local M=Enum.Material
        local function put(size,cf,color,mat,shape)
            local p=Instance.new("Part") p.Name="Innard" p.Size=size p.Color=rgb(color) p.Material=mat or M.Metal p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
            p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth if shape then p.Shape=shape end
            p.CFrame=frame*cf p.Parent=box() parts[#parts+1]=p rel[#rel+1]=cf return p
        end
        local function at(x,y,z) local c=V(x,y,z) return c+G.fieldAt(meta,field,c) end
        local BLACK,SMOOTH=0x16181B,M.SmoothPlastic
        local function wall(a,b,thick,high) local d=b-a put(V(thick,high,d.Magnitude+.14),CFrame.lookAt((a+b)/2,b),BLACK,SMOOTH) end
        local function beam(y,z,mid,s)
            for sd=-1,1,2 do
                local a,b=at(sd*W*.70,y,z),at(0,y,mid) local d=a-b
                put(V(d.Magnitude+.12,.36,.26),CFrame.lookAt((a+b)/2,(a+b)/2+d:Cross(V(0,1,0)).Unit),0x9AA0A6)
                put(V(.34,.34,.95),C(at(sd*W*.52,y,z+s*.45))*A(0,sd*.1,0),0x6B7076)
            end
        end
        if P.s.BF or P.s.HD then
            local hood=P.HD
            local hy=hood and min(hood.hi.Y,H*.72) or H*.55 local top=min(hy*.92,3.4)
            local cabin=hood and hood.hi.Z-.35 or F+4.2
            beam(top*.38,F+1.05,F+.85,1)
            local crush=min(1,nose)
            for sd=-1,1,2 do
                local cf=C(at(sd*W*.27,top*.62,F+1.35))*A(0,sd*.12*crush,0)*A(-.18*crush,0,0)
                put(V(W*.53,top*.42,.14),cf,0x1E2226,M.DiamondPlate)
                if q>=2 then local n=q>=3 and 5 or 3 for i=1,n do put(V(W*.50,.05,.05),cf*C(0,((i-1)/(n-1)-.5)*top*.33,-.09),0x8D949B) end end
            end
            put(V(W*1.24,.14,.26),C(at(0,top*.86,F+1.25))*A(0,0,.03),0x34383E)
            if q>=2 then
                local sd=(P.s.BF or P.s.HD).side or 1
                put(V(.95,.13,.13),C(at(sd*W*.12,top*.52,F+1.1))*A(0,0,1.25),0x15171A,SMOOTH,Enum.PartType.Cylinder)
                put(V(1.1,.05,.05),C(at(-sd*W*.38,top*.44,F+.95))*A(.3,0,1.45),0xC4471E,SMOOTH,Enum.PartType.Cylinder)
            end
            local z0=F+1.62
            put(V(W*1.52,top*.62,.1),C(at(0,top*.58,z0)),BLACK,SMOOTH)
            put(V(W*1.62,hy*.80,.1),C(at(0,hy*.53,cabin)),BLACK,SMOOTH)
            for sd=-1,1,2 do
                local m=at(sd*W*.72,hy*.52,(z0+cabin)/2)
                wall(at(sd*W*.70,hy*.52,z0),m,.1,hy*.70) wall(m,at(sd*W*.74,hy*.52,cabin),.1,hy*.70)
            end
            wall(at(0,hy*.17,z0),at(0,hy*.17,cabin),W*1.46,.1)
        end
        if P.s.BR or P.s.TK then
            local lid=P.TK
            local ty=min(lid and lid.hi.Y or H*.6,H*.66) local cabin=max(lid and lid.lo.Z or B-3.6,B-5)+.3 local z1=B-1.32
            beam(min(H*.26,1.6),B-1.0,B-.85,-1)
            put(V(W*1.62,H*.38,.1),C(at(0,H*.33,z1)),BLACK,SMOOTH)
            put(V(W*1.56,ty*.74,.1),C(at(0,ty*.57,cabin)),BLACK,SMOOTH)
            for sd=-1,1,2 do wall(at(sd*W*.74,ty*.55,cabin),at(sd*W*.70,ty*.55,z1),.1,ty*.70) end
            wall(at(0,H*.30,cabin),at(0,H*.28,z1),W*1.44,.1)
        end
        -- R119: a side pressed in opens a gap beside the door, and through a van one saw the street: a dark sheet stands behind it
        if P.back and meta.doors then for side in pairs(P.back) do
            local h=meta.doors[side] local van=Panels.LIDLESS[((host:GetAttribute("Kit") or ""):match("^(%w-)_")) or ""]
            if h and h.z1 and h.y1 and (van or not (P.lost and P.lost[side])) then
                local z0,z9=min(h.z,h.z1),max(h.z,h.z1) local high=(h.y1-h.y0)*(van and .94 or .56) local y=h.y0+high/2+.1
                if van then z0+=(z9-z0)*.5 z9+=1.1 end
                local mid=at(h.x*.80,y,(z0+z9)/2) wall(at(h.x*.80,y,z0),mid,.08,high) wall(mid,at(h.x*.80,y,z9),.08,high)
            end
        end end
        kits[host]={parts=parts,rel=rel,at=frame,t=os.clock()}
        -- not more than eight wrecks with their insides at a time: the oldest one loses its own
        local n,old,when=0,nil,1e9
        for m,k in pairs(kits) do n+=1 if k.t<when then old,when=m,k.t end end
        if n>8 and old~=host then G.innardsDrop(old) end
    end
    function G.innardsDrop(host) local k=kits[host] if k then kits[host]=nil for _,p in ipairs(k.parts) do p:Destroy() end end end
    -- every frame: they follow their car
    function G.innardsTick()
        for m,k in pairs(kits) do
            if not m.Parent or not m.PrimaryPart then G.innardsDrop(m)
            else
                local cf=m.PrimaryPart.CFrame
                if cf~=k.at then
                    k.at=cf local list=k.cfs or {} k.cfs=list
                    for i,r in ipairs(k.rel) do list[i]=cf*r end
                    workspace:BulkMoveTo(k.parts,list,Enum.BulkMoveMode.FireCFrameChanged)
                end
            end
        end
    end
    function G.innardsCount() local n,p=0,0 for _,k in pairs(kits) do n+=1 p+=#k.parts end return n,p end
    -- a piece of an end flies away: its copy with the joints as they are bent now
    function G.panelFlies(P,code,host,frame,meta,velocity,push,spin)
        local q=P[code] if not q or not workspace or G.effects==false or not G.toss then return end
        if code=="HD" then local F=foldField(meta,q,(q.hi.Z-q.lo.Z)*(.10+math.random()*.16)) for _,k in ipairs(q.list) do if #k.bones>0 then G.bendBones(k.bones,frame,F) end end end
        local out={}
        for _,k in ipairs(q.list) do
            local p=k.set and k.set.parts[k.set.cur] or not k.set and k.part or nil
            if p and p.Parent==host and p.Transparency<.98 and k.size.Magnitude>.5 then
                local c=p:Clone() c.Anchored=true c.CastShadow=false c.CanCollide=false c.CanQuery=false c.CanTouch=false
                local bent={} for _,b in ipairs(k.bones) do if b.bent then bent[b.bone.Name]=b.bone.Transform end end
                for _,d in ipairs(c:GetDescendants()) do
                    if d:IsA("Bone") then local t=bent[d.Name] if t then d.Transform=t end elseif not d:IsA("SurfaceAppearance") then d:Destroy() end
                end
                out[#out+1]=c
            end
        end
        if #out==0 then return end
        local mid=frame*C((q.lo+q.hi)*.5) local size=q.hi-q.lo
        G.toss(out,mid,size,velocity,push,code=="HD" and A(0,0,0) or code=="TK" and A(0,0,0) or A((code=="BF" and -1 or 1)*math.pi/2,0,0),spin)
    end
    function G.panelsBlast(P,host,frame,meta,field,dents,power) -- blown up: the bonnet goes up into the air, the rest to its side
        if not P then return end
        for code,up in pairs({HD=74,TK=52,BF=20,BR=20}) do
            if P[code] and not P[code].holds and not (P.s[code] and P.s[code].off) then
                local f=(code=="HD" or code=="BF") and -1 or 1
                G.panelFlies(P,code,host,frame,meta,Vector3.zero,frame:VectorToWorldSpace(V((math.random()-.5)*22,up*(power or 1)*(.8+math.random()*.4),f*(9+math.random()*14))),V(math.random()-.5,math.random()-.5,math.random()-.5)*13)
                P.s[code]={off=true}
            end
        end
        G.panelsPlace(P,host,frame,meta,field,dents)
        if G.glideForget then G.glideForget(host) end
    end
    function G.panelsReset(P,host,frame)
        G.innardsDrop(host)
        if not P then return end
        for code,s in pairs(P.s) do for _,k in ipairs(P[code].list) do
            if k.set then k.set.turn=nil end
            local p=k.set and k.set.parts[k.set.cur] or k.part
            if p and p.Parent==host then p.CFrame=frame*k.cf end
        end end
        P.s={} P.back=nil P.lost=nil
    end
    -- the driven car: the wind lifts an open bonnet and tears it off; a hanging bumper drags with sparks and is lost after a while
    local drag
    function G.panelsDrive(skin,rig,v,dt)
        local P=skin and skin.panels if not P or not next(P.s) or not rig.body.PrimaryPart then if drag then drag.e.Rate=0 end v.dragging=nil return end
        local frame=rig.body.PrimaryPart.CFrame local speed=abs(v.speed or 0)
        local again=false
        local h=P.s.HD
        if h and not h.off and h.a>.16 and (v.speed or 0)>78 then
            h.wind=(h.wind or 0)+dt*(speed/78)^2*(h.a/.4)
            if h.wind>1.4 then
                G.panelFlies(P,"HD",rig.body,frame,skin.meta,frame.LookVector*(v.speed or 0)*.45,frame:VectorToWorldSpace(V((h.side or 1)*5,34,10)),frame:VectorToWorldSpace(V(-7,1.5,1)))
                P.s.HD={off=true} again=true if G.panelSound then G.panelSound(frame.Position,"tear") end
            end
        end
        local rate,spot=0,nil
        for _,code in ipairs({"BF","BR"}) do
            local b=P.s[code]
            if b and not b.off and speed>6 and not v.airborne then
                b.far=(b.far or 0)+speed*dt
                rate,spot=min(90,speed*1.3),b.corner
                if b.far>700 or speed>150 and b.far>160 then
                    G.panelFlies(P,code,rig.body,frame,skin.meta,frame.LookVector*(v.speed or 0)*.5,frame:VectorToWorldSpace(V((b.side or 1)*6,9,code=="BF" and 2 or 6)),frame:VectorToWorldSpace(V(3,2,2)))
                    P.s[code]={off=true} again=true rate=0 if G.panelSound then G.panelSound(frame.Position,"drop") end
                end
            end
        end
        if spot and rate>0 and G.effects~=false and (G.quality or 2)>1 then
            if not drag or not drag.p.Parent then
                local p=Instance.new("Part") p.Name="Drag" p.Size=V(.3,.1,.3) p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Parent=box()
                local e=Instance.new("ParticleEmitter") e.Texture="rbxassetid://121864608191738" e.Orientation=Enum.ParticleOrientation.VelocityParallel e.LightEmission=1 e.LightInfluence=0 e.Brightness=4
                e.Color=ColorSequence.new(rgb(0xFFE6A8),rgb(0xFF6A1E)) e.Size=NumberSequence.new(.42,0) e.Lifetime=NumberRange.new(.16,.42) e.Speed=NumberRange.new(9,24) e.SpreadAngle=Vector2.new(24,24) e.EmissionDirection=Enum.NormalId.Back e.Acceleration=V(0,-46,0) e.Drag=1 e.Rate=0 e.Parent=p
                drag={p=p,e=e}
            end
            local at=frame*spot drag.p.CFrame=C(at.X,frame.Position.Y+.12,at.Z)*frame.Rotation drag.e.Rate=rate
        elseif drag then drag.e.Rate=0 end
        v.dragging=rate>0 and clamp(speed/70,.12,.6) or nil -- module Mix: the scraping loop
        if again then G.panelsPlace(P,rig.body,frame,skin.meta,skin.field,skin.dents) G.glideForget(rig.body) end
    end
end
return Panels
