-- R81: what a blow does to the sheet metal, and how lamps and panes change.
-- One rule stands behind this module. The pieces of a car body hang on skeletons, and the engine draws such a piece anew when its
-- colour, material, transparency or "both sides" is changed: for one frame it, or the whole car, is not there. That was the
-- flicker at every blow and at every touch of the brakes. So nothing here changes the look of a piece that is in the street: a lamp
-- that is off, lit or braking, a pane that is whole or cracked are finished pieces made beforehand which change places (the spare
-- ones wait far below the car), and a blow only moves joints.
-- The body stays closed: nothing is torn off it but a door (R96: it goes with its lining and leaves the real cabin open). The end that was hit is pressed flat, the bonnet rises in a fold, the wings go
-- out, the wheels move with their arches, the cell in the middle keeps its shape. Same formulas as tools/cars/crush/f3.py.
local Dents={}
local Panels=require(script.Parent:WaitForChild("Panels"))
local V=Vector3.new
local sin,exp,abs,max,min,clamp,sqrt=math.sin,math.exp,math.abs,math.max,math.min,math.clamp,math.sqrt
local DOWN=70
local function smooth(x) x=clamp(x,0,1) return x*x*(3-2*x) end
local function noise(i) local _,f=math.modf(sin(i*12.9898+4.1)*43758.5453) return f end
local function join(a,b) return max(a,b)+.3*min(a,b) end
function Dents.install(G)
    -- how deep a blow folds the sheet, in studs (the same law in Dynamics.depth, which shortens the car by it)
    function G.dentDepth(power,most) return (most or 2.75)*(1-exp(-max(0,power-6)/46)) end
    -- a blow of the physics (Dynamics v.hit) as a dent
    function G.dentFromHit(meta,h)
        local W,H,front,rear=meta.dims.width/2,meta.dims.height,meta.dims.front,meta.dims.rear
        local power,x,f=h.power or 40,h.x or 0,h.f or 1
        if h.kind=="roll" or h.kind=="landing" then power*=.5 end
        if h.side then
            local s,z=x<0 and -1 or 1,-f*(rear-front)*.5
            return {kind="side",x=s,z=z,depth=G.dentDepth(power,2.4),p=V(s*W,H*.42,z),n=V(-s,0,0),r=3}
        end
        local nose,pole,a=f>0,h.kind=="pole",abs(x)
        local t={kind=nose and "nose" or "tail",pole=pole,depth=G.dentDepth(power,nose and 2.75 or 2.1)*(pole and 1.12 or 1),r=3.4}
        if pole then t.x=clamp(x,-.8,.8) t.half=.3
        elseif a<.22 then t.x,t.half=0,.9
        else t.x=(x<0 and -1 or 1)*clamp(a*.75,.2,.65) t.half=clamp(.95-a*.65,.33,.9) end
        t.p=V(t.x*W,H*.38,nose and front or rear) t.n=V(0,0,nose and 1 or -1)
        return t
    end
    -- R119: a street car that is hit. Into its side the metal of the cell gave way by one stud at most, whatever the speed, and the
    -- door is a stiff piece: 40 and 170 km/h looked the same. Now the cell gives way with the blow (cell), and the whole car folds
    -- round what has hit it (wrap): that is what one sees from the driver's seat.
    function G.streetMore(power,nose) return 1+(nose and .12 or .34)*clamp((power-60)/100,0,1) end -- a hard blow folds an end further than the driven car allows
    function G.streetDent(meta,h)
        local t=G.dentFromHit(meta,h)
        if t.kind=="side" then
            local power=h.power or 40 local k=clamp((power-20)/110,0,1)
            t.depth=2.9*(1-exp(-max(0,power-6)/52)) t.cell=1.05+k t.wrap=1.15*k+.75*max(0,k-.3)
        elseif not t.pole then t.depth*=G.streetMore(h.power or 40,t.kind=="nose") end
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
                o.depth=min(join(o.depth,t.depth),t.kind=="side" and (t.cell and 2.9 or 2.3) or 3.1) o.half=t.half and max(o.half or 0,t.half)
                if t.cell then o.cell,o.wrap=max(o.cell or 1.05,t.cell),min(1.75,join(o.wrap or 0,t.wrap)) end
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
    function G.crushField(meta,dents,roof,deep,flat)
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
        -- R96: a blow on one corner also pushes the whole end aside, like a real frame that bends
        local bendN,bendT=0,0
        for _,t in ipairs(dents) do if t.kind=="nose" then bendN-=t.x*t.depth*.34 elseif t.kind=="tail" then bendT-=t.x*t.depth*.30 end end
        bendN,bendT=clamp(bendN,-.75,.75),clamp(bendT,-.65,.65)
        local tiltN,tiltT=0,0 -- and the struck corner sinks: the grille and the bumper sit crooked
        for _,t in ipairs(dents) do if t.kind~="side" then
            local q=t.depth*(t.x~=0 and -t.x*.5 or (math.floor(t.depth*97)%2==1 and .16 or -.16))
            if t.kind=="nose" then tiltN+=q else tiltT+=q end
        end end
        tiltN,tiltT=clamp(tiltN,-.6,.6),clamp(tiltT,-.6,.6)
        local left,right={},{}
        local cell,wraps=1.05,nil
        for _,t in ipairs(dents) do if t.cell then cell=max(cell,t.cell) if t.wrap>.02 then wraps=wraps or {} wraps[#wraps+1]=t end end end
        local rough,most=cell-1.05,cell>1.05 and 2.9 or 2.4
        for k=1,nz do
            local a,b=0,0
            for _,t in ipairs(dents) do if t.kind=="side" then
                local e=t.depth*exp(-((gz[k]-t.z)/(deep and 4 or 2.5))^2)
                if t.x<0 then a=join(a,e) else b=join(b,e) end
            end end
            left[k],right[k]=min(a,most),min(b,most)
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
                    local function ending(a,f,face,L,bend,tilt)
                        if a<=0 then return end
                        local far=max(0,(z-face)*-f)
                        local g=clamp(1-far/L,0,1)^1.2
                        local q=sin(math.pi*clamp(far/(L*.92),0,1))
                        local full=clamp(a,0,1)
                        dz-=f*(a*g*hy+more*full*g)
                        dy+=a*q^1.5*top*.66*(1-.45*(x/W)^2)-a*g*(1-top)*.20+tilt*x/W*g-more*full*top*(q+g)*.8
                        dx+=s*a*q*.20*out*(1-.5*top)+bend*g
                        if far<L then local m=a*clamp(g*2,0,1) dx+=j1*.17*m dy+=j2*.22*m+j1*top*q*.20*m dz+=j3*.24*m end
                    end
                    ending(deep and worstN or nose[i],-1,F,5.9,bendN,tiltN)
                    ending(deep and worstT or tail[i],1,B,6,bendT,tiltT)
                    for sd=-1,1,2 do
                        local a=sd<0 and left[k] or right[k]
                        if a>0 then
                            local into=clamp((sd*x/W+.35)/1.35,0,1)^1.3
                            local m=a*into*wy
                            dx-=sd*(m+more*clamp(a,0,1)*into) dy+=.16*m*smooth((y-.5*H)/(.4*H))
                            dx+=j1*(.05+.09*rough)*m dy+=j2*(.09+.09*rough)*m dz+=j3*(.12+.07*rough)*m
                        end
                    end
                    if wraps then for _,t in ipairs(wraps) do
                        local far=abs(z-t.z)
                        dx+=(t.x<0 and -1 or 1)*t.wrap*(clamp(far/9,0,1.6)^1.5-.18)*(.7+.3*clamp(y/H,0,1))
                        dy+=t.wrap*.22*exp(-(far/3)^2)*smooth((y-.6*H)/(.3*H))
                    end end
                    if roof>0 then
                        local t=clamp((y-H*.60)/(H*.40),0,1)
                        dy-=roof*1.55*t*(1-.22*abs(x)/W)+more*t*min(1,roof*3)
                        dx+=j1*.25*roof*t dy+=j2*.22*roof*t
                    end
                    local m=sqrt(dx*dx+dy*dy+dz*dz)
                    local limit=((abs(z)<2.6 and y<H*.7) and cell or 3.3)+more
                    if m>limit then local c=limit/m dx*=c dy*=c dz*=c end
                    if flat and flat>0 then -- R150: pressed flat by the big truck
                        local top=y+dy if top>1 then dy-=(top-1)*flat*(1+.22*j1)+more*min(1,top-1)*.6 end
                        dx+=s*flat*.55*smooth((abs(x)/W-.4)/.5)*clamp(1-abs(y-.45*H)/(.6*H),0,1)
                    end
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
            b.CFrame=a and a.CFrame or m:GetPivot()*(set.turn and set.turn*set.cf or set.cf)
            if a and b.LocalTransparencyModifier~=a.LocalTransparencyModifier then b.LocalTransparencyModifier=a.LocalTransparencyModifier end
        end
        if a then a.CFrame=a.CFrame-V(0,DOWN,0) end
        set.cur=state
        G.glideSwap(m,a,b,set.turn and set.turn*set.cf or set.cf)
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
    ------------------------------------------------------------------------------------------------------------------------
    -- R96: what flies off. Doors are pieces of their own, so a hard blow into one really tears it away: its copy with glass and
    -- lining tumbles over the road, the door itself waits under the car until the repair. Bumper skin, grille, lamp shells, a
    -- mirror, a sill are made on the spot in the paint of the car.
    local A=CFrame.Angles
    local C=CFrame.new
    local thrown=0
    local function piece(size,cf,color,material,class)
        local p=Instance.new(class or "Part") p.Size=size p.CFrame=cf p.Color=color p.Material=material or Enum.Material.SmoothPlastic p.CastShadow=false
        p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
        return p
    end
    local rnd=math.random
    local function spin(k) return V(rnd()-.5,rnd()-.5,rnd()-.5)*(k or 9) end
    local LIFE=16
    local function throw(parts,at,size,vel,push,lay,turn)
        if thrown>14 then for _,p in ipairs(parts) do p:Destroy() end return end
        thrown+=1 task.delay(LIFE,function() thrown-=1 end)
        G.throw(parts,at,size,vel,push,LIFE,lay,turn)
    end
    G.toss=throw -- R103: module Panels throws the real bonnets and bumpers
    local DARK,STEEL=Color3.fromRGB(24,25,28),Color3.fromRGB(118,121,126)
    -- frame: the car, t: the dent, power: 0..160
    function G.loosen(frame,meta,t,paint,velocity,power,real) -- real: the bumper of that end is a piece of its own (R103)
        if not workspace or G.effects==false or (G.quality or 2)<1 or power<30 then return end
        local W,H,F,B=meta.dims.width/2,meta.dims.height,meta.dims.front,meta.dims.rear
        local q=G.quality or 2
        local strong=clamp((power-30)/70,0,1)
        if t.kind=="side" then
            local s=t.x
            local out=frame:VectorToWorldSpace(V(s,.55,.1))
            if power>48 then -- a sill strip and the mirror of that side
                local at=frame*C(s*(W+.2),H*.16,t.z)
                throw({piece(V(.12,.34,4.6),at,DARK),piece(V(.06,.12,4.5),at*C(s*.08,.14,0),paint)},at,V(.2,.4,4.6),velocity*.6,out*(8+14*strong),A(0,0,math.pi/2),spin(7))
            end
            if q>=2 then
                local at=frame*C(s*(W+.45),H*.62,-1.9)
                throw({piece(V(.86,.52,.34),at,paint),piece(V(.76,.42,.06),at*C(0,0,.19),Color3.fromRGB(196,208,216),Enum.Material.Glass),piece(V(.4,.16,.2),at*C(-s*.55,-.2,0),DARK)},at,V(1,.6,.5),velocity*.7,out*(12+18*strong),A(math.pi/2,0,0),spin(14))
            end
            return
        end
        local nose=t.kind=="nose"
        local f=nose and -1 or 1
        local z=nose and F or B
        local out=frame:VectorToWorldSpace(V(t.x*.5,.55,f))
        local x=t.x*W*.4
        if power>44 and not real then -- the bumper skin with its foam: three folds
            local at=frame*C(x,H*.2,z+f*.35)
            local w=W*(.55+.3*rnd()) local parts={}
            for i=-1,1 do
                local k=at*C(i*w*.92,0,-f*abs(i)*w*.16)*A(rnd()*.3-.15,-f*i*.34,rnd()*.24-.12)
                parts[#parts+1]=piece(V(w,.74,.12),k,paint)
                parts[#parts+1]=piece(V(w*.94,.5,.16),k*C(0,-.02,-f*.13),DARK)
            end
            throw(parts,at,V(w*2.8,.8,1.2),velocity*(nose and .62 or .3),out*(7+13*strong),A(f*math.pi/2,0,0),spin(6))
        end
        if power>62 and nose then -- the grille with a bent slat
            local at=frame*C(x*.3,H*.38,z-.3)
            local parts={piece(V(2.5,.66,.12),at,DARK)}
            for i=-1,1 do parts[#parts+1]=piece(V(2.4,.06,.1),at*C(0,i*.2,-.1)*A(0,0,(rnd()-.5)*.16),STEEL,Enum.Material.Metal) end
            throw(parts,at,V(2.5,.7,.3),velocity*.7,out*(10+16*strong),A(math.pi/2,0,0),spin(12))
        end
        if q>=2 then -- a lamp shell of the struck corner
            local s=t.x==0 and (rnd()<.5 and -1 or 1) or (t.x<0 and -1 or 1)
            local at=frame*C(s*W*.68,H*.4,z+f*.2)
            throw({piece(V(1.05,.5,.42),at,DARK),piece(V(.9,.4,.1),at*C(0,0,f*.24),nose and Color3.fromRGB(214,224,230) or Color3.fromRGB(150,18,20),Enum.Material.Glass)},at,V(1.1,.5,.6),velocity*.75,out*(13+18*strong)+frame:VectorToWorldSpace(V(s*8,0,0)),A(math.pi/2,0,0),spin(15))
        end
        if power>58 and not nose then -- the end pipe
            local at=frame*C(W*.42,.5,z+.3)
            local p=piece(V(2.6,.3,.3),at*A(0,math.pi/2,0),STEEL,Enum.Material.Metal) p.Shape=Enum.PartType.Cylinder
            throw({p},at,V(.4,.4,2.6),velocity*.4,out*(8+12*strong),nil,spin(8))
        end
    end
    function G.wheelFlies(obj,key,push) -- a copy of that wheel rolls away, the wheel itself is put below by wheelPush
        local w=G.rolling and G.rolling[obj] if not w or not workspace or G.effects==false then return end
        local out,at={},nil
        for _,q in ipairs(w.list) do
            local p=(q.home or q.hub).Position
            if (p.Z<0 and "F" or "R")..(p.X<0 and "L" or "R")==key and q.part.Parent==obj and not q.fixed then
                local c=q.part:Clone() c.Anchored=true c.CanCollide=false c.CanQuery=false c.CanTouch=false c.CastShadow=false for _,d in ipairs(c:GetChildren()) do if not d:IsA("SurfaceAppearance") and not d:IsA("SpecialMesh") then d:Destroy() end end
                out[#out+1]=c at=at or obj:GetPivot()*(q.home or q.hub)
            end
        end
        if at then throw(out,at,V(.9,w.rad*2,w.rad*2),V(),push,A(0,0,math.pi/2),V(rnd()*4-2,0,0)+obj:GetPivot():VectorToWorldSpace(V(-9,0,2))) end
    end
    -- a blow into the side: 0 the door holds, "hang" it springs open, "off" it flies. t: the new dent with all blows added up
    local function doorState(meta,t,power,old)
        if not t or t.kind~="side" or meta.doorStatic or not meta.doors then return nil end
        local side=t.x<0 and "L" or "R" local h=meta.doors[side]
        if not h or t.z<min(h.z,h.z1)-1.2 or t.z>max(h.z,h.z1)+1.2 then return nil end
        if power>66 or old and power>34 then return side,"off" end
        if power>30 then return side,"hang",clamp(.16+(power-30)*.012,.16,.55) end
    end
    local function doorFlies(list,frame,meta,side,velocity,host)
        local h=meta.doors[side] local s=side=="L" and -1 or 1
        if not workspace or G.effects==false then return end
        local parts={}
        local n=0 for _,k in ipairs(list) do if k.part.Parent==host and k.part.Transparency<.98 then n+=1 end end
        for _,k in ipairs(list) do
            local p=k.part
            if p.Parent==host and p.Transparency<.98 and (n<26 or p.Size.Magnitude>.7) and (frame:PointToObjectSpace(p.Position)).Y>-20 then
                local c=p:Clone() c.Anchored=true c.CastShadow=false for _,d in ipairs(c:GetChildren()) do if not d:IsA("SurfaceAppearance") then d:Destroy() end end
                parts[#parts+1]=c
            end
        end
        local at=frame*C(s*meta.dims.width/2,(h.y0+h.y1)*.5,(h.z+h.z1)*.5)
        throw(parts,at,V(.5,h.y1-h.y0,abs(h.z1-h.z)),velocity*.7,frame:VectorToWorldSpace(V(s*14,13,4)),A(0,0,s*math.pi/2),frame:VectorToWorldSpace(V(1.5,2.5*s,-s*4)))
    end
    -- the driven car
    function G.ownCrash(skin,rig,v,D)
        skin.struck=true
        local meta=skin.meta
        local body=rig.body
        local frame=body.PrimaryPart.CFrame
        if v.hit and skin.lastHit~=v.serial then
            skin.lastHit=v.serial
            local fresh=G.dentFromHit(meta,v.hit)
            skin.lastDent=G.addDent(skin.dents,fresh)
            local power=v.hit.power or 40
            local vel=frame.LookVector*(v.speed or 0)
            local side,what,angle=doorState(meta,fresh,power,skin.hang[fresh.x<0 and "L" or "R"]>.2)
            if side and #skin.doors[side]>0 and not skin.torn["D"..side] then
                if what=="off" then doorFlies(skin.doors[side],frame,meta,side,vel,body) skin.torn["D"..side]=true skin.hang[side]=0
                else skin.hang[side]=max(skin.hang[side],angle) end
            end
            local P=skin.panels
            if P then
                fresh.power=power
                for _,code in ipairs(G.panelsHit(P,fresh,v.speed or 0)) do
                    local f=(code=="BF" or code=="HD") and -1 or 1 local up=code=="HD" and 26 or code=="TK" and 20 or 8
                    G.panelFlies(P,code,body,frame,meta,vel*(f<0 and .5 or .25),frame:VectorToWorldSpace(V((fresh.x or 0)*4+(rnd()-.5)*8,up+power*.05,f*(7+power*.06))),frame:VectorToWorldSpace(V((rnd()*3+2)*-f,(rnd()-.5)*4,(rnd()-.5)*4)))
                    if G.panelSound then G.panelSound(frame.Position,code=="HD" and "tear" or "drop") end
                end
            end
            G.loosen(frame,meta,fresh,skin.paint,vel,power,P and P[fresh.kind=="nose" and "BF" or "BR"]~=nil)
            if fresh.kind=="nose" and skin.lastDent.depth>1.05 and G.leak and (skin.leaks or 0)<4 then -- what ran out of the radiator and the sump stays on the road where the car stops
                skin.leaks=(skin.leaks or 0)+1
                task.spawn(function()
                    for _=1,24 do
                        task.wait(.5)
                        if not skin.alive or not body.PrimaryPart then return end
                        if abs(v.speed or 0)<2.5 then G.leak(body.PrimaryPart.CFrame,meta.dims.front,"coolant") if skin.lastDent.depth>1.9 then G.leak(body.PrimaryPart.CFrame,meta.dims.front+1.6,"oil") end return end
                    end
                end)
            end
        end
        skin.roof=max(skin.roof,min(.3,(v.roofDamage or 0)*.36))
        local F,I=G.crushField(meta,skin.dents,skin.roof),G.crushField(meta,skin.dents,skin.roof,true)
        skin.field=F
        G.bendBones(skin.bones,frame,F) G.bendBones(skin.inner,frame,I)
        if not meta.doorStatic then
            skin.fit=skin.fit or {}
            for _,side in ipairs({"L","R"}) do if #skin.doors[side]>0 then skin.fit[side]=hangDoor(meta,F,side,skin.roof) skin:poseDoor(side) end end
        end
        if skin.panels then
            G.panelsPlace(skin.panels,body,frame,meta,F,skin.dents)
            for code,s in pairs(skin.panels.s) do -- the damage list has had these words since R44
                if s.off then skin.torn[code]=true skin.dmg.hangP[code]=nil else skin.dmg.hangP[code]=s.a end
            end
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
        if hit then
            local fresh=G.streetDent(meta,hit)
            G.addDent(rec.dents,fresh)
            if fresh.kind=="side" and rec.panels and (hit.power or 0)>34 then rec.panels.back=rec.panels.back or {} rec.panels.back[fresh.x<0 and "L" or "R"]=true end
            local near=G.lodEye and (G.lodEye.x-obj:GetPivot().X)^2+(G.lodEye.z-obj:GetPivot().Z)^2<150^2
            if near then
                local pivot=obj:GetPivot() local vel=hit.vel or V()
                rec.lost=rec.lost or {} rec.sprung=rec.sprung or {}
                local side,what,angle=doorState(meta,fresh,hit.power or 40,(rec.sprung[fresh.x<0 and "L" or "R"] or 0)>.2)
                if side and not rec.lost[side] then
                    if what=="off" then doorFlies(rec.doors[side],pivot,meta,side,vel,obj) rec.lost[side]=true
                    else rec.sprung[side]=max(rec.sprung[side] or 0,angle) rec.angle=rec.angle or {} rec.angle[side]=max(rec.angle[side] or 0,angle) end
                end
                local P=rec.panels
                if P then
                    fresh.power=hit.power or 40
                    for _,code in ipairs(G.panelsHit(P,fresh,vel.Magnitude)) do
                        local f=(code=="BF" or code=="HD") and -1 or 1 local up=code=="HD" and 24 or code=="TK" and 18 or 7
                        G.panelFlies(P,code,obj,pivot,meta,vel*.4,pivot:VectorToWorldSpace(V((fresh.x or 0)*4+(rnd()-.5)*8,up+fresh.power*.05,f*(6+fresh.power*.06))),pivot:VectorToWorldSpace(V((rnd()*3+2)*-f,(rnd()-.5)*4,(rnd()-.5)*4)))
                    end
                end
                G.loosen(pivot,meta,fresh,rec.paint or Color3.fromRGB(150,152,156),vel,hit.power or 40,P and P[fresh.kind=="nose" and "BF" or "BR"]~=nil)
            elseif rec.panels then fresh.power=hit.power or 40 G.panelsHit(rec.panels,fresh,0) end
        elseif d then rec.dents=G.dentsOf(meta,d) if rec.panels then G.panelsFrom(rec.panels,d) end end
        local roof=rec.roof or 0
        local F,I=G.crushField(meta,rec.dents,roof,nil,rec.flat),G.crushField(meta,rec.dents,roof,true,rec.flat)
        local frame=obj:GetPivot()
        rec.field=F
        G.bendBones(rec.bones,frame,F) G.bendBones(rec.inner,frame,I)
        if not meta.doorStatic then
            rec.fit={L=hangDoor(meta,F,"L",roof),R=hangDoor(meta,F,"R",roof)}
            for _,side in ipairs({"L","R"}) do if rec.fit[side] then G.trafficDoor(obj,side,rec.angle and rec.angle[side] or 0) end end
        end
        if rec.panels then rec.panels.lost=rec.lost G.panelsPlace(rec.panels,obj,frame,meta,F,rec.dents) end
        -- R103: the wheel of a struck corner stands askew; a very hard blow into a corner takes it away
        if hit and rec.dents[1] then
            local t=G.dentFromHit(meta,hit)
            local axle=t.kind=="side" and (abs(abs(t.z)-(meta.dims.axle or 4.8))<2.3 and 1 or 0) or nil -- R119: a blow into the side beside a wheel bends it as well
            if (axle==1 or not axle and abs(t.x)>.12) and not Panels.HEAVY[(obj:GetAttribute("Kit") or ""):match("^(%w-)_") or ""] then
                local ahead=t.kind=="nose" or axle and t.z<0
                local key=(ahead and "F" or "R")..(t.x<0 and "L" or "R")
                rec.askew=rec.askew or {} rec.askew[key]=max(rec.askew[key] or 0,clamp(((hit.power or 40)-46)/90,0,1))
                if (hit.power or 0)>124 and G.wheelFlies and rec.askew[key]~=2 then
                    local near=G.lodEye and (G.lodEye.x-frame.X)^2+(G.lodEye.z-frame.Z)^2<150^2
                    if near then G.wheelFlies(obj,key,(hit.vel or V())*.6+frame:VectorToWorldSpace(V((t.x<0 and -1 or 1)*13,11,ahead and -9 or 9))) end
                    rec.askew[key]=2
                end
            end
        end
        G.wheelPush(obj,function(p)
            local q=G.fieldAt(meta,F,p) local k=rec.askew and rec.askew[(p.Z<0 and "F" or "R")..(p.X<0 and "L" or "R")] or 0
            if k==2 then return V(0,-70,0) end
            local s=p.X<0 and -1 or 1
            return V(q.X*.8+s*k*.18,k*.10,clamp(q.Z,-1.5,1.5)),k>0 and A(0,-s*k*(p.Z<0 and .42 or .2),0)*A(0,0,s*k*.24) or nil
        end)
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
    -- R150: the big truck stands on it: f 0..1, how flat. Doors come off, the glass is gone
    function G.trafficFlat(obj,f,vel)
        local rec=G.trafficSkins[obj] if not rec then return false end
        rec.flat=max(rec.flat or 0,f) rec.lost=rec.lost or {}
        local pivot=obj:GetPivot() vel=vel or V()
        for _,side in ipairs({"L","R"}) do if not rec.lost[side] and #rec.doors[side]>0 then doorFlies(rec.doors[side],pivot,rec.meta,side,vel,obj) rec.lost[side]=true end end
        for _,set in ipairs(rec.sets) do if set.kind=="pane" then G.turnTo(set,"gone",obj) end end
        if #rec.dents==0 then G.addDent(rec.dents,G.streetDent(rec.meta,{power=34,x=.1,f=1,kind="traffic"})) end
        return G.trafficCrush(obj)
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
        if G.panelsReset then G.panelsReset(rec.panels,obj,frame) end
        rec.dents={} rec.roof=nil rec.flat=nil rec.bent=nil rec.fit=nil rec.angle=nil rec.lost=nil rec.sprung=nil rec.field=nil rec.askew=nil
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
