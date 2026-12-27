-- R81: what a blow does to the sheet metal, and how lamps and panes change.
-- One rule stands behind this module. The pieces of a car body hang on skeletons, and the engine draws such a piece anew when its
-- colour, material, transparency or "both sides" is changed: for one frame it, or the whole car, is not there. That was the
-- flicker at every blow and at every touch of the brakes. So nothing here changes the look of a piece that is in the street: a lamp
-- that is off, lit or braking, a pane that is whole or cracked are finished pieces made beforehand which change places (the spare
-- ones wait far below the car), and a blow only moves joints.
-- The body stays closed: nothing is torn off it. The end that was hit is pressed flat, the bonnet rises in a fold, the wings go
-- out, the wheels move with their arches, the cell in the middle keeps its shape. Same formulas as tools/cars/crush/f3.py.
local Dents={}
local V=Vector3.new
local sin,exp,abs,max,min,clamp,sqrt=math.sin,math.exp,math.abs,math.max,math.min,math.clamp,math.sqrt
local DOWN=70
local function smooth(x) x=clamp(x,0,1) return x*x*(3-2*x) end
local function noise(i) local _,f=math.modf(sin(i*12.9898+4.1)*43758.5453) return f end
local function join(a,b) return max(a,b)+.3*min(a,b) end
function Dents.install(G)
    -- how deep a blow folds the sheet, in studs (the same law in Dynamics.depth, which shortens the car by it)
    function G.dentDepth(power,most) return (most or 2.75)*(1-exp(-max(0,power-8)/60)) end
    -- a blow of the physics (Dynamics v.hit) as a dent
    function G.dentFromHit(meta,h)
        local W,H,front,rear=meta.dims.width/2,meta.dims.height,meta.dims.front,meta.dims.rear
        local power,x,f=h.power or 40,h.x or 0,h.f or 1
        if h.kind=="roll" or h.kind=="landing" then power*=.5 end
        if h.side then
            local s,z=x<0 and -1 or 1,-f*(rear-front)*.5
            return {kind="side",x=s,z=z,depth=G.dentDepth(power,1.9),p=V(s*W,H*.42,z),n=V(-s,0,0),r=3}
        end
        local nose,pole,a=f>0,h.kind=="pole",abs(x)
        local t={kind=nose and "nose" or "tail",pole=pole,depth=G.dentDepth(power,nose and 2.75 or 2.1)*(pole and 1.12 or 1),r=3.4}
        if pole then t.x=clamp(x,-.8,.8) t.half=.3
        elseif a<.22 then t.x,t.half=0,.9
        else t.x=(x<0 and -1 or 1)*clamp(a*.75,.2,.65) t.half=clamp(.95-a*.65,.33,.9) end
        t.p=V(t.x*W,H*.38,nose and front or rear) t.n=V(0,0,nose and 1 or -1)
        return t
    end
    -- the six figures another player's device sends (0..1 for the corners of the nose, the sides, the corners of the tail) as dents
    function G.dentsOf(meta,d)
        local out={}
        local function ending(a,b,kind,most)
            local worst=max(a or 0,b or 0)
            if worst>.12 then
                local x=((b or 0)-(a or 0))/max(.01,(a or 0)+(b or 0))
                out[#out+1]={kind=kind,depth=most*worst,x=abs(x)<.25 and 0 or clamp(x*.65,-.65,.65),half=.9-.55*abs(x),p=V(0,2,kind=="nose" and meta.dims.front or meta.dims.rear),n=V(0,0,1),r=3}
            end
        end
        ending(d[1],d[2],"nose",2.5) ending(d[5],d[6],"tail",1.9)
        for i,s in ipairs({-1,1}) do local a=d[2+i] or 0 if a>.15 then out[#out+1]={kind="side",x=s,z=0,depth=1.6*a,p=V(s*3,2,0),n=V(-s,0,0),r=3} end end
        return out
    end
    function G.addDent(list,t)
        for _,o in ipairs(list) do
            if o.kind==t.kind and o.pole==t.pole and (t.kind=="side" and o.x==t.x and abs(o.z-t.z)<1.7 or t.kind~="side" and abs(o.x-t.x)<.3) then
                o.depth=min(join(o.depth,t.depth),t.kind=="side" and 2.3 or 3.1) o.half=t.half and max(o.half or 0,t.half)
                return o
            end
        end
        list[#list+1]=t
        if #list>9 then table.sort(list,function(a,b) return a.depth>b.depth end) table.remove(list) end
        return t
    end
    -- The field on the lattice of the body: for every joint how far it moves (d) and how much it turns (w).
    -- deep: the lining, engine and floor behind the paint go back a little further and as one piece, or their few big faces would
    -- come through the folded paint.
    function G.crushField(meta,dents,roof,deep)
        local gx,gy,gz=meta.grid.x,meta.grid.y,meta.grid.z
        local W,H,F,B=meta.dims.width/2,meta.dims.height,meta.dims.front,meta.dims.rear
        local nx,ny,nz=#gx,#gy,#gz
        roof=roof or 0
        local more=deep and .14 or 0
        local Dx,Dy,Dz={},{},{}
        local function across(t,x)
            local u=x-t.x*W
            if t.pole then return exp(-(u/1.35)^2)+.30*exp(-(u/3.1)^2) end
            return 1-smooth((abs(u)/W-(t.half or .9))/.9)*.86
        end
        local nose,tail={},{}
        local worstN,worstT=0,0
        for i=1,nx do
            local a,b=0,0
            for _,t in ipairs(dents) do
                if t.kind=="nose" then a=join(a,t.depth*across(t,gx[i])) elseif t.kind=="tail" then b=join(b,t.depth*across(t,gx[i])) end
            end
            nose[i],tail[i]=min(a,3.3),min(b,3.3) worstN,worstT=max(worstN,nose[i]),max(worstT,tail[i])
        end
        local left,right={},{}
        for k=1,nz do
            local a,b=0,0
            for _,t in ipairs(dents) do if t.kind=="side" then
                local e=t.depth*exp(-((gz[k]-t.z)/(deep and 4.4 or 2.9))^2)
                if t.x<0 then a=join(a,e) else b=join(b,e) end
            end end
            left[k],right[k]=min(a,2.4),min(b,2.4)
        end
        local n=0
        for i=1,nx do local x=gx[i] local out=smooth((abs(x)/W-.5)/.4) local s=x<0 and -1 or x>0 and 1 or 0
            for j=1,ny do local y=gy[j]
                local hy=1-.22*smooth((y-.62*H)/(.3*H))-.10*smooth((.2*H-y)/(.2*H))
                local top=smooth((y-.40*H)/(.22*H))
                local wy=.72+.28*exp(-((y-.42*H)/(.3*H))^2)-.55*smooth((y-.66*H)/(.3*H))
                for k=1,nz do local z=gz[k]
                    local dx,dy,dz=0,0,0
                    local j1,j2,j3=noise(n*3),noise(n*3+1),noise(n*3+2)
                    local function ending(a,f,face,L)
                        if a<=0 then return end
                        local far=max(0,(z-face)*-f)
                        local g=clamp(1-far/L,0,1)^1.2
                        local q=sin(math.pi*clamp(far/(L*.92),0,1))
                        local full=clamp(a,0,1)
                        dz-=f*(a*g*hy+more*full*g)
                        dy+=a*q*top*.36*(1-.45*(x/W)^2)-more*full*top*(q+g)*.8
                        dx+=s*a*q*.085*out*(1-.5*top)
                        if far<L then local m=a*clamp(g*2,0,1) dx+=j1*.10*m dy+=j2*.13*m dz+=j3*.10*m end
                    end
                    ending(deep and worstN or nose[i],-1,F,5.9)
                    ending(deep and worstT or tail[i],1,B,6)
                    for sd=-1,1,2 do
                        local a=sd<0 and left[k] or right[k]
                        if a>0 then
                            local into=clamp((sd*x/W+.35)/1.35,0,1)^1.3
                            local m=a*into*wy
                            dx-=sd*(m+more*clamp(a,0,1)*into) dy+=.16*m*smooth((y-.5*H)/(.4*H))
                            dx+=j1*.05*m dy+=j2*.09*m dz+=j3*.12*m
                        end
                    end
                    if roof>0 then
                        local t=clamp((y-H*.60)/(H*.40),0,1)
                        dy-=roof*1.55*t*(1-.22*abs(x)/W)+more*t*min(1,roof*3)
                        dx+=j1*.25*roof*t dy+=j2*.22*roof*t
                    end
                    local m=sqrt(dx*dx+dy*dy+dz*dz)
                    local limit=((abs(z)<2.6 and y<H*.7) and 1.05 or 3.3)+more
                    if m>limit then local c=limit/m dx*=c dy*=c dz*=c end
                    if y+dy<.10 then dy=.10-y end
                    n+=1 Dx[n],Dy[n],Dz[n]=dx,dy,dz
                end
            end
        end
        local function idx(i,j,k) return ((i-1)*ny+(j-1))*nz+k end
        local function slope(D,i,j,k,axis)
            local a,b,h
            if axis==1 then local p,q=max(1,i-1),min(nx,i+1) a,b,h=D[idx(p,j,k)],D[idx(q,j,k)],gx[q]-gx[p]
            elseif axis==2 then local p,q=max(1,j-1),min(ny,j+1) a,b,h=D[idx(i,p,k)],D[idx(i,q,k)],gy[q]-gy[p]
            else local p,q=max(1,k-1),min(nz,k+1) a,b,h=D[idx(i,j,p)],D[idx(i,j,q)],gz[q]-gz[p] end
            return abs(h)<1e-6 and 0 or (b-a)/h
        end
        local field={}
        for i=1,nx do field[i]={} for j=1,ny do field[i][j]={} for k=1,nz do
            local c=idx(i,j,k)
            local w=V(.5*(slope(Dz,i,j,k,2)-slope(Dy,i,j,k,3)),.5*(slope(Dx,i,j,k,3)-slope(Dz,i,j,k,1)),.5*(slope(Dy,i,j,k,1)-slope(Dx,i,j,k,2)))
            if w.Magnitude>.55 then w=w.Unit*.55 end
            field[i][j][k]={d=V(Dx[c],Dy[c],Dz[c]),w=w}
        end end end
        return field
    end
    -- which parts lie behind the paint
    Dents.INNER={I=true,N=true,U=true,E=true}
    G.INNER=Dents.INNER
    ------------------------------------------------------------------------------------------------------------------------
    -- finished looks of one piece
    local function twin(p,list)
        local q=p:Clone()
        local bones={}
        if #list>0 then
            local at={}
            for _,b in ipairs(list) do at[b.bone.Name]=b end
            for _,b in ipairs(q:GetDescendants()) do
                local o=b:IsA("Bone") and at[b.Name]
                if o then bones[#bones+1]={bone=b,ix=o.ix,iy=o.iy,iz=o.iz,plain=o.plain} end
            end
        end
        q.CFrame=p.CFrame-V(0,DOWN,0)
        return q,bones
    end
    local function spread(e,set)
        local cf,s=e.cf,e.size
        local half=.5*(abs(cf.RightVector.X)*s.X+abs(cf.UpVector.X)*s.Y+abs(cf.LookVector.X)*s.Z)
        set.l,set.r=cf.X-half<-.05,cf.X+half>.05
        set.mid=set.l and set.r
        return set
    end
    -- the lamp p (dressed, with its joints in list, already in its model): off, lit, and for the tail lamps braking
    function G.lampSet(p,e,list,m)
        local set=spread(e,{kind="lamp",cat=e.cat,tail=e.cat=="R" or e.cat=="V",cur="off",cf=e.cf,parts={off=p},bones={}})
        G.lamp(p,e.cat,false,false)
        for _,state in ipairs(set.tail and {"on","brake"} or {"on"}) do
            local q,bones=twin(p,list)
            G.lamp(q,e.cat,true,state=="brake")
            q.Parent=m set.parts[state]=q
            for _,b in ipairs(bones) do set.bones[#set.bones+1]=b end
        end
        return set
    end
    -- a pane: whole, cracked (only where asked for) or gone
    function G.paneSet(p,e,list,m,crack)
        local set=spread(e,{kind="pane",cur="whole",cf=e.cf,parts={whole=p},bones={},t=p.Transparency})
        local c,w=e.cf.Position,.5
        set.zone=(abs(c.X)<w and c.Z<-.4) and 1 or (abs(c.X)<w and c.Z>.4) and 4 or (c.X<0 and 2 or 3)
        if crack and set.zone==1 and G.damageOverlay then
            local q,bones=twin(p,list)
            q.Parent=m
            G.damageOverlay(q,e.cf,G.GLASS_DIR[1],G.CRACK_A,false)
            set.parts.cracked=q
            for _,b in ipairs(bones) do set.bones[#set.bones+1]=b end
        end
        return set
    end
    function G.turnTo(set,state,m) -- the piece of the wanted look takes the place, the other one goes below
        if set.dead and set.kind=="lamp" then state="off" end
        if set.cur==state then return false end
        local a,b=set.parts[set.cur],set.parts[state]
        if not b and state~="gone" then return false end
        if b then
            b.CFrame=a and a.CFrame or m:GetPivot()*set.cf
            if a and b.LocalTransparencyModifier~=a.LocalTransparencyModifier then b.LocalTransparencyModifier=a.LocalTransparencyModifier end
        end
        if a then a.CFrame=a.CFrame-V(0,DOWN,0) end
        set.cur=state
        G.glideSwap(m,a,b,set.cf)
        return true
    end
    -- the spare pieces straight below, however the car lies (it may be on its roof)
    function G.tuck(sets,m)
        local at=m:GetPivot().Position
        local low=CFrame.new(at.X,max(at.Y-DOWN,-470),at.Z)
        for _,set in ipairs(sets) do for state,p in pairs(set.parts) do if state~=set.cur then p.CFrame=low end end end
    end
    -- the little orange lamps of a turning street car: there or below
    local leds=setmetatable({},{__mode="k"})
    function G.blinker(m,name,on)
        local t=leds[m] if not t then t={} leds[m]=t end
        local q=t[name]
        if not q then
            local p=m:FindFirstChild(name) if not p then return end
            q={p=p,rel=m:GetPivot():ToObjectSpace(p.CFrame),on=true} t[name]=q
            p.Transparency=0
        end
        if q.on==on then return end
        q.on=on
        if on then q.p.CFrame=m:GetPivot()*q.rel G.glideSwap(m,nil,q.p,q.rel) else q.p.CFrame=q.p.CFrame-V(0,DOWN,0) G.glideSwap(m,q.p,nil) end
    end
    ------------------------------------------------------------------------------------------------------------------------
    -- the door in its crushed opening: it follows the four corners and the middle, a sagging roof presses it down
    local function hangDoor(meta,F,side,roof)
        local fit=G.doorFit(meta,F,side)
        if not fit then return nil end
        local h=meta.doors[side]
        local s=side=="L" and -1 or 1
        local y=h.y0+(h.y1-h.y0)*.4
        local mid=G.fieldAt(meta,F,V(h.x,y,(h.z+h.z1)*.5))
        local ends=(G.fieldAt(meta,F,V(h.x,y,h.z))+G.fieldAt(meta,F,V(h.x,y,h.z1)))*.5
        local into=clamp((ends.X-mid.X)*s,0,1.2)*.55
        fit.cf=CFrame.new(-s*into,-roof*.45,0)*fit.cf*CFrame.Angles(0,0,s*roof*.10)
        fit.hinge=fit.cf*CFrame.new(V(h.x,0,h.z)-fit.from)
        return fit
    end
    local function dress(sets,bones) for _,set in ipairs(sets) do for _,b in ipairs(set.bones) do bones[#bones+1]=b end end end
    G.joinBones=dress
    -- which lamps a blow has put out: d are the six figures of the physics
    local function putOut(sets,d,m,shards)
        for _,set in ipairs(sets) do
            if set.kind=="lamp" and not set.dead then
                local a,b=d[set.tail and 5 or 1] or 0,d[set.tail and 6 or 2] or 0
                local hurt=set.mid and min(a,b) or set.l and a or b
                if hurt>.62 then G.turnTo(set,"off",m) set.dead=true if shards then shards(set) end end
            end
        end
    end
    -- the driven car
    function G.ownCrash(skin,rig,v,D)
        skin.struck=true
        local meta=skin.meta
        local body=rig.body
        local frame=body.PrimaryPart.CFrame
        if v.hit and skin.lastHit~=v.serial then
            skin.lastHit=v.serial
            skin.lastDent=G.addDent(skin.dents,G.dentFromHit(meta,v.hit))
        end
        skin.roof=max(skin.roof,min(.3,(v.roofDamage or 0)*.36))
        local F,I=G.crushField(meta,skin.dents,skin.roof),G.crushField(meta,skin.dents,skin.roof,true)
        skin.field=F
        G.bendBones(skin.bones,frame,F) G.bendBones(skin.inner,frame,I)
        if not meta.doorStatic then
            skin.fit=skin.fit or {}
            for _,side in ipairs({"L","R"}) do if #skin.doors[side]>0 then skin.fit[side]=hangDoor(meta,F,side,skin.roof) skin:poseDoor(side) end end
        end
        local velocity=frame.LookVector*(v.speed or 0)
        local power=clamp(v.hit and v.hit.force or .4,0,1.5)
        local broken=false
        putOut(skin.sets,v.damage,body,function(set) broken=true G.shards(frame,set.cf.Position,V(0,.3,set.tail and 1 or -1),velocity,Color3.fromRGB(225,232,238),.3,true) end)
        local hurt={v.front or 0,v.damage[3] or 0,v.damage[4] or 0,v.rear or 0}
        for _,set in ipairs(skin.sets) do
            if set.kind=="pane" and set.cur~="gone" then
                local z=set.zone
                if z==1 then if (hurt[1]>.36 or skin.roof>.05) and set.cur=="whole" and G.turnTo(set,"cracked",body) then set.rec.part=set.parts.cracked skin.dmg.glass[1]=1 end
                elseif hurt[z]>(z==4 and .62 or .5) or skin.roof>.1 then
                    G.turnTo(set,"gone",body) set.rec.gone=true skin.dmg.glass[z]=2 broken=true
                    G.shards(frame,set.cf.Position,V(z==2 and -1 or z==3 and 1 or 0,.4,z==4 and 1 or 0),velocity,skin.paint,.6,true)
                end
            end
        end
        skin:steam(v) skin:airbags(v,frame)
        if v.hit and skin.burst~=v.serial then
            skin.burst=v.serial
            local h=v.hit
            local at=h.side and V((h.x or 0)<0 and -3.2 or 3.2,2,0) or V((h.x or 0)*2.5,1.8,(h.f or 1)>0 and skin.front+.5 or -skin.front-.5)
            G.shards(frame,at,h.side and V(at.X>0 and 1 or -1,.35,0) or V(0,.35,at.Z<0 and -1 or 1),velocity,skin.paint,power,broken)
        end
        G.glideForget(body)
        return #skin.bones+#skin.inner
    end
    function G.ownLamps(skin,rig,on,brake)
        for _,set in ipairs(skin.sets) do if set.kind=="lamp" then
            if G.turnTo(set,set.tail and brake and "brake" or on and "on" or "off",rig.body) then set.rec.part=set.parts[set.cur] end
        end end
    end
    -- street cars, patrol cars, the cars of other players: d the six figures so far, hit the new blow (none: dents from d alone)
    function G.trafficCrush(obj,d,hit)
        local rec=G.trafficSkins[obj]
        if not rec then return false end
        local meta=rec.meta
        if hit then G.addDent(rec.dents,G.dentFromHit(meta,hit)) elseif d then rec.dents=G.dentsOf(meta,d) end
        local roof=rec.roof or 0
        local F,I=G.crushField(meta,rec.dents,roof),G.crushField(meta,rec.dents,roof,true)
        local frame=obj:GetPivot()
        G.bendBones(rec.bones,frame,F) G.bendBones(rec.inner,frame,I)
        if not meta.doorStatic then
            rec.fit={L=hangDoor(meta,F,"L",roof),R=hangDoor(meta,F,"R",roof)}
            for _,side in ipairs({"L","R"}) do if rec.fit[side] then G.trafficDoor(obj,side,rec.angle and rec.angle[side] or 0) end end
        end
        G.wheelPush(obj,function(p) local q=G.fieldAt(meta,F,p) return V(q.X*.8,0,clamp(q.Z,-1.5,1.5)) end)
        if d then
            putOut(rec.sets,d,obj)
            local zones={max(d[1] or 0,d[2] or 0),d[3] or 0,d[4] or 0,max(d[5] or 0,d[6] or 0)}
            for _,set in ipairs(rec.sets) do if set.kind=="pane" and set.zone~=1 and (zones[set.zone]>.55 or roof>.1) then G.turnTo(set,"gone",obj) end end
        end
        rec.bent=true
        G.glideForget(obj)
        if rec.on~=nil then G.trafficLamps(obj,rec.on,rec.brake) end
        return true
    end
    function G.trafficRoof(obj,amount) local rec=G.trafficSkins[obj] if rec then rec.roof=min(.3,(rec.roof or 0)+amount) end end
    -- a bullet has taken the pane out; false where the body has no such pieces (then it is made invisible the old way)
    function G.paneAway(obj,part)
        local rec=G.trafficSkins[obj]
        for _,set in ipairs(rec and rec.sets or {}) do
            if set.kind=="pane" and set.parts.whole==part then G.turnTo(set,"gone",obj) return true end
        end
        return false
    end
    -- whole again: joints, doors, wheels, lamps, panes
    function G.trafficReset(obj)
        local rec=G.trafficSkins[obj]
        if not rec then return end
        local frame=obj:GetPivot()
        if rec.bent then
            G.unbendBones(rec.bones) G.unbendBones(rec.inner)
            G.wheelPush(obj,nil)
        end
        rec.dents={} rec.roof=nil rec.bent=nil rec.fit=nil rec.angle=nil
        for _,side in ipairs({"L","R"}) do for _,k in ipairs(rec.doors[side]) do if k.part.Parent==obj then k.part.CFrame=frame*k.cf end end end
        for _,set in ipairs(rec.sets) do
            set.dead=nil
            if set.kind=="pane" then G.turnTo(set,"whole",obj) else local p=set.parts[set.cur] p.CFrame=frame*set.cf end
        end
        G.tuck(rec.sets,obj)
        G.glideForget(obj)
    end
    function G.lampSets(obj,rec,on,brake)
        rec.on,rec.brake=on==true,brake==true
        local hl,hr,tl,tr=false,false,false,false
        for _,set in ipairs(rec.sets) do if set.kind=="lamp" then
            G.turnTo(set,set.tail and brake and "brake" or on and "on" or "off",obj)
            if not set.dead then
                if set.tail then tl=tl or set.l tr=tr or set.r else hl=hl or set.l hr=hr or set.r end
            end
        end end
        return hl,hr,tl,tr
    end
end
return Dents
