-- Fixed-step planar vehicle with grade, steering rack, longitudinal drag,
-- lateral grip relaxation and a separate body roll / heave response.
local D={}
local Roll=require(script.Parent:WaitForChild("Roll"))
D.Roll=Roll
local clamp,sin,cos,abs,min,max,sqrt=math.clamp,math.sin,math.cos,math.abs,math.min,math.max,math.sqrt
local function mix(a,b,h) return a+(b-a)*clamp(h,0,1) end
local function turn(a) return math.atan2(sin(a),cos(a)) end
D.turn=turn
-- Local-space positional constraints. Only awake during an impact.
local V=Vector3.new
local function cage(spec)
    local c={nodes={},links={},sleep=true}
    local function join(i,j)
        local a,b=c.nodes[i],c.nodes[j]
        local l=(a.rest-b.rest).Magnitude
        local stiff=a.cell and b.cell
        table.insert(c.links,{a=a,b=b,length=l,rest=l,k=stiff and .63 or .24,damp=.17,yield=stiff and .12 or .047,limit=stiff and .16 or .45,breakAt=stiff and .64 or .46})
    end
    for i,z in ipairs({-8,-4.8,-2.36,0,2.36,4.8,8}) do
        for j=1,4 do
            local top=j>2
            local cell=i>=3 and i<=5
            local p=V((j%2==1 and -1 or 1)*(cell and top and 2.26 or 2.91),top and (cell and 4 or 2.38) or .76,z)
            local n=#c.nodes+1
            c.nodes[n]={rest=p,p=p,velocity=V(),cell=cell,mass=cell and 65 or 32,cap=cell and .67 or 2.03,damage=0,zone=(i<3 and 0 or i>5 and 4 or 2)+(j%2==1 and 1 or 2)}
            for k=1,j-1 do join(n,n-k) end
            if i>1 then join(n,n-4) join(n,n-4+(j%2==1 and 1 or -1)) join(n,n-4+(top and -2 or 2)) end
        end
    end
    if spec then
        local width,axle=spec.track/3.09,spec.axle/4.62
        local mid=spec.name=="VETRA" or spec.name=="ORBIT"
        local hard=spec.name=="ORBIT" and 1.24 or spec.name=="NORD" and 1.1 or 1
        for i,a in ipairs(c.nodes) do
            local r=a.rest
            local motor=(mid and r.Z>4 or not mid and r.Z< -4) and math.abs(r.Z)<6
            a.rest=V(r.X*width,r.Y*(a.cell and spec.eye/3.64 or spec.rad/1.32),r.Z*axle)
            a.p=a.rest
            a.mass=a.mass+(motor and 19 or 0)
            a.cap=a.cap*(motor and .79 or a.cell and 1/hard or 1.12)
        end
        for _,b in ipairs(c.links) do
            b.length=(b.a.rest-b.b.rest).Magnitude b.rest=b.length
            b.k=b.k*hard
        end
    end
    return c
end
local function solve(v,power,x,f,object)
    local c=v.frame or cage(v.design)
    v.frame=c c.sleep=false
    local h=1/180
    local side=abs(f)<.59
    local at=V(x*3,1.58,-f*8)
    local dir=V(-x*(side and 1 or .29),.105,f).Unit
    for _,a in ipairs(c.nodes) do
        local r=(a.rest-at).Magnitude
        local weight=math.exp(-r*r/(object=="pole" and 7 or side and 13 or 27))
        a.velocity=dir*(min(power,250)*weight*33/a.mass)
    end
    for step=1,16 do
        for _,a in ipairs(c.nodes) do a.old=a.p a.p=a.p+a.velocity*h end
        for _,b in ipairs(c.links) do
            if not b.broken then
                local a,d=b.a,b.b
                local u=d.p-a.p
                local l=max(.00001,u.Magnitude)
                local strain=(l-b.rest)/b.length
                if abs(strain)>b.yield then
                    b.rest=clamp(b.rest+strain*b.length*.21,b.length*(1-b.limit),b.length*(1+b.limit))
                end
                b.broken=abs(l/b.length-1)>b.breakAt
                local shift=u*((l-b.rest)*b.k/l/(a.mass+d.mass))
                a.p=a.p+shift*d.mass d.p=d.p-shift*a.mass
            end
        end
        for _,a in ipairs(c.nodes) do
            local offset=a.p-a.rest
            local len=offset.Magnitude
            if len>a.cap then a.p=a.rest+offset.Unit*a.cap end
            a.damage=max(a.damage,min(1,len/a.cap))
            a.velocity=(a.p-a.old)*((1-c.links[1].damp)/h)
        end
    end
    for _,a in ipairs(c.nodes) do
        a.velocity=V()
        a.p=a.rest+(a.p-a.rest)*(.63+.37*a.damage)
    end
    c.sleep=true
end
function D.offset(c,p)
    if not c then return V() end
    local z=p.Z
    local row=0
    while row<5 and z>c.nodes[row*4+5].rest.Z do row=row+1 end
    local dz=c.nodes[row*4+1].rest.Z
    local t=clamp((z-dz)/(c.nodes[row*4+5].rest.Z-dz),0,1)
    local x=clamp(.5+p.X*.17,0,1)
    local y=clamp((p.Y-.8)*.46,0,1)
    local out=V()
    for j=0,7 do
        local a=c.nodes[row*4+1+j]
        out=out+(a.p-a.rest)*((j<4 and 1-t or t)*(j%2==0 and 1-x or x)*(j%4<2 and 1-y or y))
    end
    return out
end
D.cage=cage
-- Isolated from crash serials. A bullet must not manufacture a collision,
-- trigger an airbag, overwrite v.hit or reset the force of a real accident.
function D.patrolState(v,code)
    if not code or code==0 then v.ballistic=nil return end
    if v.ballistic and v.ballistic.code==code then return end
    local b={code=code,wheel={},count=0,bias=0,motor=math.floor(code/16)%16,
        hits=math.floor(code/256)%64,glass=math.floor(code/16384)}
    for i=1,4 do
        if bit32.btest(code,bit32.lshift(1,i-1)) then
            b.wheel[i]=true b.count+=1
            b.bias+=(i<=2 and -1 or 1)*(i%2==1 and .032 or .015)
        end
    end
    b.loss=min(.65,.071*b.motor+.009*b.hits+.036*b.count)
    b.drag=min(14,b.count*3.1+.19*b.hits)
    v.ballistic=b
end

function D.start(point)
    return {x=point.x,y=point.y,z=point.z,yaw=point.yaw,travel=point.yaw,speed=0,grade=0,
        pitch=0,roll=0,bob=0,rack=0,spin=0,rpm=.115,gear=1,shift=0,rev=0,brake=false,
        slide=0,impact=0,cool=0,front=0,rear=0,distance=0,throttle=0,steer=0,
        suspension={0,0,0,0},damping={0,0,0,0},damage={0,0,0,0,0,0},corners={0,0,0,0},serial=0,worst=0,heat=0,
        toe=0,drag=0,shake=0,twist=0,limp=0,rollRate=0}
end
-- R81: how deep a blow folds the sheet, in studs (the same law as in Geometry, which bends the body)
function D.depth(power,most) return (most or 2.75)*(1-math.exp(-max(0,power-6)/46)) end
-- Local contact patch. +x is right, +f is the nose. Six irreversible
-- deformation fields, plus the four unsprung masses in LF, LR, RF, RR order.
function D.impact(v,power,x,f,object)
    if power<5 or (v.cool>0 and power<(v.hit and v.hit.power or 0)*1.3) then return false end
    x,f=clamp(x,-1,1),clamp(f,-1,1)
    solve(v,power,x,f,object)
    if object=="pole" and f>.6 then
        local depth=clamp((power-13)/152,0,1)
        v.notches=v.notches or {}
        local slot=math.floor(x*3+.5)
        v.notches[slot]=math.min(1,(v.notches[slot] or 0)+depth)
    end
    local d=v.damage
    local energy=clamp((power-4)/104,.045,1.12)
    local lateral=abs(f)<.59
    local lr=x<0 and 1 or 2
    local function crush(i,n)
        d[i]=clamp(d[i]+energy*n*(1-.37*d[i]),0,1)
    end
    local pole=object=="pole" and f>.6
    if pole then
        local bias=clamp(abs(x),0,1)
        v.center=clamp((v.center or 0)+energy*(1-.72*bias),0,1)
        crush(lr,.48+.53*bias)
        crush(3-lr,.38*(1-bias))
        crush(2+lr,.065+.2*bias)
    elseif lateral then
        crush(2+lr,1)
        crush(lr,.20+max(f,0)*1.1)
        crush(4+lr,.20+max(-f,0)*1.1)
    else
        local row=f>0 and 0 or 4
        crush(row+lr,1)
        crush(row+3-lr,max(.046,1-abs(x)*1.16))
        crush(2+lr,.115+.34*abs(x))
        crush(5-lr,.078*(1-abs(x)))
    end
    -- R81: the car gets shorter by what is folded, and during the blow it goes on by just that much (v.sink): the bumper stays at
    -- the wall, the rest of the car moves up to it. Before, a gap opened between a crushed nose and what it had hit.
    if not lateral and object~="roll" and object~="landing" then
        local key,most=f>0 and "cutF" or "cutR",f>0 and 2.75 or 2.1
        local was=v[key] or 0
        local now=max(was,D.depth(power,most)*(object=="pole" and .5 or 1-.45*abs(x)))
        v[key]=now v.sunk=now-was
    else v.sunk=0 end
    v.peaks=v.peaks or {0,0,0,0,0,0}
    local row=lateral and 2 or f>0 and 0 or 4
    v.peaks[row+lr]=max(v.peaks[row+lr],power)
    if not lateral then v.peaks[row+3-lr]=max(v.peaks[row+3-lr],power*(1-abs(x))) end
    v.front=max(d[1],d[2],v.center or 0)
    v.rear=max(d[5],d[6])
    v.worst=max(v.front,v.rear,d[3],d[4])
    v.heat=max(v.front*.98,v.rear*.71)
    v.radiator=clamp(max((d[1]+d[2])*.48,v.center or 0),0,1)
    v.brakeLoss=.27*(d[1]+d[2])*.5+.09*(d[3]+d[4])
    v.jam={d[3]>.49,d[4]>.49}
    v.engine=math.max(v.front*(v.mid and .34 or .79),v.rear*(v.mid and .85 or .45),math.min(1,(v.engine or 0)+energy*energy*(lateral and .14 or .55)))
    v.serial=v.serial+1
    v.impact=clamp(power/105,.09,1)
    v.cool=.215
    v.hit={incident=v.speed,heading=v.travel,id=v.serial,power=power,x=x,f=f,side=lateral,kind=object,force=v.impact,
        zone=lateral and 2+lr or (f>0 and 0 or 4)+lr}
    local c=v.corners
    local sideBias=(x<0 and -1 or 1)
    -- R81: a wheel is torn off only by a really hard blow, and one blow never takes more than one
    local fields,most,lead={},0,0
    for i=1,4 do
        local side=i<=2 and 1 or 2
        local front=i%2==1
        local localDamage=d[side+(front and 0 or 4)]
        local field=.78*localDamage+.35*d[2+side]
        if lateral and side==lr then
            local axleWeight=clamp(.19+(front and f or -f)*1.86,0,1)
            field=field+axleWeight*(pole and abs(x) or 1)*energy*(.31+(power>=120 and .28 or 0))
        elseif not lateral and (f>0)==front then
            local axleWeight=clamp(1-abs(x)*(side==lr and 0 or 1.65),0,1)
            field=field+axleWeight*(pole and abs(x) or 1)*energy*(abs(x)*.27+(power>=120 and .24 or 0))
        end
        fields[i]=clamp(field,0,1)
        if fields[i]>most and c[i]<.92 then most,lead=fields[i],i end
    end
    for i=1,4 do c[i]=max(c[i],i==lead and power>=175 and object~="roll" and fields[i] or min(.88,fields[i])) end
    v.limp=0
    for i=1,4 do if c[i]>=.92 then v.limp=v.limp+1 end end
    v.failed=v.failed or v.engine>=.995 or v.limp>=2 or (power>=195 and object~="traffic" and not lateral)
    v.toe=(c[3]-c[1])*.125+(c[4]-c[2])*.044
    v.drag=(c[1]^2+c[2]^2+c[3]^2+c[4]^2)*2.12+v.limp*4.8
    v.bob=.197*v.impact
    v.rollRate=-sideBias*v.impact*(lateral and 2.71 or 1.22)
    v.twist=(x*(f>0 and 1 or -1)+(lateral and .61 or 0))*v.impact*1.17
    return true
end
-- Transform the actual skin vertices, not just a bumper's pivot. The folding
-- wave moves from the ends toward the strut towers, protecting the cockpit.
function D.shape(v,x,y,z)
    local d=v.damage
    local blend=clamp(.5+x*.154,0,1)
    local forward=z<0
    local i=forward and 1 or 5
    local force=d[i]*(1-blend)+d[i+1]*blend
    local side=x<0 and -1 or 1
    local sign=forward and 1 or -1
    local t=clamp((abs(z)-2.34)/5.96,0,1.15)
    local middle=d[side<0 and 3 or 4]*clamp(1-(z/5.86)^2,0,1)*clamp((abs(x)-.54)/2.37,0,1)
    local dent=force*t
    local ripple=sin(abs(z)*4.28+1.93*x+.8*y)
    local crease=sin(t*math.pi)*clamp((y-1.11)/1.4,0,1)
    local dz=sign*force*(t*t*2.35+t*.83+.26*ripple*sin(t*3.1))
    local dy=force*(crease*(.82+.59*force)+.29*t*(ripple-.35))+.18*middle*sin(z*3+y*2)
    local dx=(d[i]-d[i+1])*t*.55+side*dent*(ripple*.184+.15)
    dx=dx-side*middle*(1.17+.28*cos(z*2)+.18*sin(y*5))
    return x+dx,max(.105,y+dy*.82),z+dz
end
-- Stationary panel test. Values are nominal impact speeds, distinct from the driving speed.
D.loads={20,50,90,150,220,100,250,300,350}
D.patches={
    {"ЛОБОВОЙ",0,1,-.52},
    {"ЛЕВЫЙ УГОЛ",-.84,.92,-.81},
    {"ПРАВЫЙ УГОЛ",.84,.92,.81},
    {"ЛЕВЫЙ БОК",-1,0,-1.58},
    {"ПРАВЫЙ БОК",1,0,1.58},
    {"СЗАДИ",0,-1,2.65},
    {"СТОЛБ",-.19,1,-.35},
    {"СКОЛЬЖЕНИЕ",-1,.18,-1.14}
}
function D.loadTest(v,kind,level)
    local point,speed=D.patches[kind],D.loads[level]
    if not point or not speed or abs(v.speed)>.5 or v.cool>0 then return false end
    local load=kind==8 and speed*.16+4 or speed
    if not D.impact(v,load,point[2],point[3],kind==7 and "pole" or "bench") then return false end
    v.hit.nominal=speed
    v.hit.view=point[4]
    v.crashComplete=true
    v.speed=0
    v.twist=0
    return true
end
D.wallZ=-493
function D.barrier(v)
    if v.crashComplete or v.z>D.wallZ+8.54 then return false end
    local speed=max(0,v.speed*cos(v.travel))
    if speed<5 then v.z=D.wallZ+8.55 v.speed=0 return false end
    local side=clamp((10-v.x)/13-sin(v.yaw)*.4,-1,1)
    v.cool=0
    D.impact(v,speed,side,1,"barrier")
    v.crashComplete=true
    v.z=D.wallZ+8.55
    v.speed=-min(12,speed*.081)
    v.pitch=-.11*v.impact
    return true
end
-- R80/R81: does the car lose its footing? A car turns over its SIDE, never over its bonnet: it must be shoved sideways so fast
-- that the tyres trip it, or slide sideways into soft ground or over a kerb. A blow on the nose or the tail only makes the
-- far end jump up for a moment (D.jolt) and fall back. The rest (rocks, lies down, rolls) is worked out by the body itself (Roll).
D.SIDE=74 -- studs a second across the body from which the tyres trip on asphalt
D.TRIP=47 -- the same where the wheels dig in: grass, earth, a kerb
local function digs(v,side) -- the wheels on the leading side stand on something else than the road, or against a step
    local p,h=v.patch,v.contacts if not p or not h then return false end
    local a,b=side>0 and 3 or 1,side>0 and 4 or 2
    local c,d=side>0 and 1 or 3,side>0 and 2 or 4
    if (p[a]=="grass" or p[a]=="dirt") or (p[b]=="grass" or p[b]=="dirt") then return true end
    return abs((h[a]+h[b]-h[c]-h[d])*.5)>.17
end
function D.jolt(v,dv,f,s) -- f>0: hit on the nose, the tail comes up
    local k=clamp(dv*.0105,0,1.9)
    if k<.25 or v.tumble or v.airborne then return end
    local q=v.hop
    if q and q.f==f and q.w>k then return end
    v.hop={f=f,a=q and q.f==f and q.a or 0,w=k,axle=s and s.axle or 4.6}
end
local function hop(v,h)
    local q=v.hop if not q then return end
    q.w-=9.8*h q.a+=q.w*h
    if q.a<=0 then
        if q.w<-.5 then v.dy=(v.dy or 0)-2.4 v.bob=(v.bob or 0)-.05 end -- it drops on its springs
        v.hop=nil
    elseif q.a>.13 then q.a=.13 q.w=min(q.w,0) end
end
-- the frame of the whole car (wheels too) while one end is off the ground: it turns about the axle that stays down
function D.hopped(v,cf)
    local q=v.hop if not q or q.a<=0 then return cf end
    local z=q.f>0 and -q.axle or q.axle
    return cf*CFrame.new(0,0,z)*CFrame.Angles(q.f>0 and -q.a or q.a,0,0)*CFrame.new(0,0,-z)
end
function D.tips(v,s,h)
    local hit=v.hit
    if not hit or v.crashComplete or v.airborne or hit.kind=="bench" or hit.kind=="landing" then return end
    if v.tipSerial~=v.serial then
        v.tipSerial=v.serial v.tipTime=1.1
        if not hit.side and hit.kind~="roll" then D.jolt(v,hit.power*(hit.kind=="traffic" and .8 or 1),hit.f>0 and 1 or -1,s) end
    end
    if (v.tipTime or 0)<=0 then return end
    v.tipTime-=h
    local vx,vz=D.velocity(v)
    local across=vx*cos(v.yaw)+vz*sin(v.yaw)
    local slide=abs(across)
    if slide<D.TRIP then return end
    local side=across<0 and -1 or 1
    local soft=digs(v,side)
    if slide>D.SIDE or soft then
        local e=slide-(soft and D.TRIP or D.SIDE)
        D.tumble(v,s,{vx=vx,vz=vz,trip=.9,roll=side*clamp(2.2+e*.04,2.2,4.6),vy=clamp(e*.03,0,2)})
    end
end
function D.tumble(v,s,o)
    if v.tumble then return end
    local d=v.dims
    o.x,o.y,o.z,o.yaw,o.w,o.dims=v.x,v.y,v.z,v.yaw,clamp(v.twist or 0,-3.4,3.4),d
    o.track,o.axle=s.track,s.axle
    local b=Roll.new(o) b.yaw0=v.yaw
    v.tumble={b=b,look=v.yaw,frame=Roll.frame(b),x=v.x,z=v.z,vx=b.v.X,vz=b.v.Z,w=o.w,wait=0,push=0,dent=0,knocks={}}
    v.tipTime=0 v.inverted=nil v.hop=nil v.sink=nil
end
function D.rolling(R,s,v,gas,steering,h)
    local t=v.tumble local b=t.b
    v.cool=max(0,v.cool-h) v.impact=max(0,v.impact-h*2.65) v.brake=true v.slide=0 v.steer=mix(v.steer,0,h*6) v.throttle=0 v.rpm=mix(v.rpm,.12,h*4)
    if t.dead then v.speed=0 return true end
    v.pitch,v.roll,v.bob=mix(v.pitch,0,h*9),mix(v.roll,0,h*9),mix(v.bob,0,h*9)
    for i=1,4 do v.suspension[i]=mix(v.suspension[i],b.wheels>0 and 0 or -.11,h*8) end
    local space=R.space
    local function height(x,z,y)
        if not space then return b.ground end
        local g,kind=space.sample(x,z)
        if not kind or kind=="water" or g>y+2.8 then return b.ground end -- the edge of the quay, a bridge overhead
        return g
    end
    if t.lift then
        t.k=min(1,t.k+h/.95)
        t.frame=t.lift(t.k,height)
        v.x,v.z,v.y=b.p.X,b.p.Z,b.ground
        v.speed=0 v.kx,v.kz=nil,nil v.twist=0
        t.x,t.z,t.vx,t.vz,t.w=v.x,v.z,0,0,0
        if t.k>=1 then D.upright(v,b) end
        return true
    end
    -- another car has run into it meanwhile (D.contact changed the plane figures): the body takes that over
    local cx,cz=D.velocity(v)
    if abs(cx-t.vx)+abs(cz-t.vz)>.6 or abs((v.twist or 0)-t.w)>.05 then
        local k=sqrt((cx-t.vx)^2+(cz-t.vz)^2)
        b.v=V(cx,b.v.Y+min(2.5,k*.03),cz) b.w-=V(0,(v.twist or 0)-t.w,0) b.still=0
    end
    if v.x~=t.x or v.z~=t.z then b.p+=V(v.x-t.x,0,v.z-t.z) end
    local px,pz=b.p.X,b.p.Z
    Roll.step(b,h,height,true)
    if space then
        local _,kind=space.sample(b.p.X,b.p.Z)
        if not kind or kind=="water" then b.p=V(px,b.p.Y,pz) b.v=V(b.v.X*-.2,b.v.Y,b.v.Z*-.2)
        else b.ground=height(b.p.X,b.p.Z,b.p.Y) end
        t.wall=(t.wall or 0)-h
        if t.wall<=0 then
            t.wall=1/60
            local push,nx,nz,wx,wz=space.push(b.p.X,b.p.Z,b.ground,Roll.yaw(b,v.yaw),7.7)
            if push>0 then
                local into=Roll.wall(b,push,nx,nz,wx,wz)
                if into>16 then t.knocks[#t.knocks+1]={at=V(wx-nx*3.3,b.p.Y,wz-nz*3.3),power=into,kind="body"} end
            end
        end
    end
    v.yaw=turn(Roll.yaw(b,v.yaw))
    v.x,v.z,v.y=b.p.X,b.p.Z,b.ground
    D.setVelocity(v,b.v.X,b.v.Z) v.twist=clamp(-b.w.Y,-3.4,3.4) v.grade=0
    t.x,t.z,t.w=v.x,v.z,v.twist t.vx,t.vz=D.velocity(v)
    t.frame=Roll.frame(b)
    t.look=turn(t.look+turn((b.v.X*b.v.X+b.v.Z*b.v.Z>140 and math.atan2(b.v.X,-b.v.Z) or t.look)-t.look)*min(1,h*.55))
    -- every hard touch of the ground is heard and leaves a dent; the roof comes down with it
    t.dent=max(0,t.dent-h)
    for _,q in ipairs(b.hits) do
        t.knocks[#t.knocks+1]={at=q.at,power=q.fall,kind=q.kind,slip=q.slip}
        if q.kind=="roof" then v.roofDamage=min(.85,(v.roofDamage or 0)+max(0,q.fall-5)*.016) end
        if q.fall>12 and t.dent<=0 then
            t.dent=.34
            local x,z=clamp(q.body.X/3.3,-1,1),clamp(-q.body.Z/7.7,-1,1)
            v.cool=0
            D.impact(v,clamp(q.fall*2.1,10,74),x,abs(z)<.55 and z*.9 or z,"roll")
            v.tipSerial=v.serial v.tipTime=0
        end
    end
    table.clear(b.hits)
    for i=#t.knocks,7,-1 do table.remove(t.knocks,1) end
    local up=Roll.up(b)
    if up>.86 and b.wheels>=3 and b.t>.3 and b.w.X*b.w.X+b.w.Z*b.w.Z<.8 then D.upright(v,b) return true end
    if b.still>.3 or b.t>5.5 then
        if up>.86 then D.upright(v,b) return true end
        t.down=true
        if v.noLift then t.dead=true v.failed=true return true end -- a patrol car stays on its back
        t.wait+=h
        if abs(gas)>.3 or abs(steering)>.3 then t.push+=h end
        if t.wait>.45 and t.push>.15 or t.wait>1.7 then t.k=0 t.lift=Roll.lift(b) end
    end
    return true
end
-- back on its wheels: the driving model takes over with the same speed, turn and lean
function D.upright(v,b)
    local x,_,z=(CFrame.Angles(0,-Roll.yaw(b,v.yaw),0):Inverse()*b.r):ToEulerAnglesXYZ()
    v.yaw=turn(Roll.yaw(b,v.yaw)) v.x,v.z,v.y=b.p.X,b.p.Z,b.ground
    D.setVelocity(v,b.v.X,b.v.Z) v.twist=clamp(-b.w.Y,-3,3)
    v.pitch,v.roll=clamp(x,-.09,.09),clamp(z,-.14,.14) v.pitchVel,v.rollVel,v.rollRate=0,0,0
    v.dy=0 v.airborne=false v.grade=0 v.obstacle=nil v.gear=1 v.shift=0
    v.tumble=nil v.tipTime=0
end
D.WEIGHT=38 -- 3.6 studs are a metre
function D.step(R,s,v,gas,steering,lock,h)
    v.design=s v.mid=s.name=="VETRA" or s.name=="ORBIT"
    v.temp=clamp((v.temp or 0)+h*((v.radiator or 0)*math.abs(gas)*.047-.009),0,1)
    if v.temp>=1 then v.failed=true end
    if v.crashComplete or v.failed then
        gas=0 steering=0 lock=true
    end
    if v.tumble then return D.rolling(R,s,v,gas,steering,h) end
    D.tips(v,s,h)
    if v.tumble then return D.rolling(R,s,v,gas,steering,h) end
    hop(v,h)
    local q=v.sink
    if q then
        local d=min(q.left,max(.6,q.left)*h*22) q.left-=d
        v.x+=q.x*d v.z+=q.z*d
        if q.left<.03 then v.sink=nil end
    end
    local speed=abs(v.speed)
    local sign=v.speed<0 and -1 or 1
    v.cool=max(0,v.cool-h)
    v.impact=max(0,v.impact-h*2.65)
    v.rack=mix(v.rack,steering,h*(steering==0 and 11.6 or 7.7*(s.agile or 1)))
    local slipping=lock and speed>19
    local b=v.ballistic
    local soft,agile=1-(s.soft or 0),s.agile or 1 -- R148: big tyres on soft ground; a sharper suspension
    local rack=clamp(v.rack+(v.toe+(b and b.bias or 0))*min(1,speed/28),-1,1)
    local grip=s.grip*(v.surface=="grass" and .56 or v.surface=="sea" and .4 or v.surface=="dirt" and .71 or v.surface=="paving" and .9 or 1)*max(.52,1-.085*v.limp-.15*v.worst)
    if v.patch then
        local sum,front,rear=0,0,0
        local transfer=clamp(v.pitch*1.88,-.24,.24)
        for i=1,4 do
            local mu=({grass=.56,dirt=.71,paving=.90})[v.patch[i]] or 1 mu=1-(1-mu)*soft
            local forward=i%2==1
            local load=clamp(1+(forward and -transfer or transfer)+(i<=2 and -1 or 1)*v.roll*1.16+v.suspension[i]*1.3,.32,1.63)
            local traction=mu*load*(v.corners[i]>=.92 and .06 or 1-.52*v.corners[i]^2)
            if forward then front=front+traction else rear=rear+traction end
            sum=sum+traction
        end
        grip=s.grip*max(.16,sum*.25)
        rack=rack*clamp(1+.108*(front-rear),.72,1.14)
    end
    if b then grip*=max(.52,1-.115*b.count) end
    if s.press then grip*=1+s.press*min(1,speed/300) end
    local maxTurn=min(speed*.067,2.01*agile,122*grip*agile/max(1,speed))
    local rate=v.airborne and 0 or rack*maxTurn*sign*(slipping and 1.53*s.slide or 1)
    v.steer=rack*min(.595,math.atan2(s.axle*2*maxTurn,max(1,speed))+.068)
    v.yaw=turn(v.yaw+(rate+v.twist)*h)
    v.twist=v.twist*math.exp(-h*4.28*(s.calm or 1))
    local diff=turn(v.yaw-v.travel)
    -- R58: a car that has been spun round goes on in its old direction, it does not follow its nose; in the air nothing steers
    local loose=v.airborne and 1 or clamp((abs(v.twist)-.45)*.9,0,.92)
    local flex=max(slipping and .91 or .56,loose*1.5)
    v.travel=turn(v.yaw-clamp(diff,-flex,flex)*math.exp(-h*(slipping and 2.26 or 10.7*grip)*(1-loose)))
    local slip=abs(turn(v.yaw-v.travel))
    v.slide=clamp((slip-.124)*3.95+((lock and .62) or 0),0,1)*clamp(speed/36,0,1)
    local prev=v.speed
    local braking=v.speed*gas<-.64
    v.brake=braking or lock
    v.shift=max(0,v.shift-h)
    if v.speed>0 and v.shift==0 then
        local g=v.gear
        if g<#s.gears and speed>s.gears[g]*.965 then v.gear=g+1
        elseif g>1 and speed<s.gears[g-1]*.735 then v.gear=g-1 end
        if v.gear~=g then v.shift=s.shift or .145 end
    elseif v.speed<=0 then v.gear=1 end
    local torque=(1-.57*clamp(speed/s.top,0,1))*(1-.52*(v.engine or 0)-.26*v.temp)*(1-.095*v.limp)
    local push=s.accel*(v.octane or 1)*torque*(v.shift>0 and .24 or 1)
    if gas<0 then push=31 end
    if b then push*=1-b.loss end
    v.abs=braking and speed>18 and math.abs(gas)>.91 and not lock
    v.tc=not braking and gas>.91 and speed<29 and s.accel>=44 and not lock
    if v.tc then push=push*(s.name=="ORBIT" and .97 or .85) end
    local force=gas*push
    if braking then force=gas*(v.abs and 88 or 91)*(s.brake or 1)*(1-(v.brakeLoss or 0))*grip end -- worn brakes hurt at any pedal depth
    local drag=2.65+(v.surface=="grass" and 12 or v.surface=="dirt" and 7 or 0)*soft*min(1,speed/20)+(v.drag+(b and b.drag or 0))*min(1,speed/36)+speed*.017+9.3*(speed/s.top)^2+speed*slip*.37+(lock and 43 or 0)
    -- R124: on the hills a car has weight. Uphill it pulls the car back, downhill it pushes; the wheels push no harder than the soil holds
    -- (about 32 degrees on grass, nothing climbs steeper), soft ground eats the speed of a racing car. It used to climb at 370 km/h.
    local pull
    if v.hill then
        local a=math.atan(v.grade) local mu=v.surface=="grass" and .62 or v.surface=="dirt" and .72 or v.surface=="sea" and .3 or 1.6
        if not braking and v.surface~="asphalt" and v.surface~="paving" then
            local hold=58*mu*math.cos(a)*min(1.15,s.grip or 1)
            if s.soft then hold*=1+.5*s.soft end
            if abs(force)>hold then if speed<34 and abs(gas)>.5 then v.slide=max(v.slide,.34) end force=clamp(force,-hold,hold) end
            drag+=speed*.10+speed*speed*.0011
        end
        pull=force-D.WEIGHT*sin(a)
        if lock and abs(v.speed)<2 and D.WEIGHT*abs(sin(a))<58*mu then pull=0 end -- the hand brake holds a parked car
    else pull=force-clamp(v.grade,-.21,.21)*34 end
    if abs(gas)<.025 and speed<.6 and not (v.hill and abs(v.grade)>.16) then pull=0 end
    if v.airborne then pull=0 drag=1+speed*.01 end -- no wheel touches the road
    v.speed=v.speed+pull*h
    if abs(v.speed)<=h*drag or (braking and prev*v.speed<0) then v.speed=0
    else v.speed=v.speed-(v.speed<0 and -1 or 1)*h*drag end
    v.speed=clamp(v.speed,-48,s.top)
    v.throttle=mix(v.throttle,braking and 0 or abs(gas),h*9)
    local rpm=max(.107,abs(v.speed)/(v.speed<0 and 53 or s.gears[v.gear]))
    v.rpm=mix(v.rpm,clamp(rpm+.097*v.throttle,.11,1),h*13)
    local dx,dz=sin(v.travel),-cos(v.travel)
    local x0,z0=v.x,v.z
    v.x,v.z=v.x+dx*v.speed*h,v.z+dz*v.speed*h
    if v.kx then
        local k=sqrt(v.kx*v.kx+v.kz*v.kz)
        local less=k-h*(v.airborne and 1 or 46*min(1.1,grip))
        if less<=.2 or v.obstacle then v.kx,v.kz=nil,nil
        else
            v.kx,v.kz=v.kx*less/k,v.kz*less/k
            v.x,v.z=v.x+v.kx*h,v.z+v.kz*h
            v.slide=max(v.slide,clamp(k/40,0,1))
        end
    end
    if v.hill and not v.airborne then -- R124: across a slope the weight pulls sideways: tyres hold it up to a point, then the car slides down and, steeper still, rolls
        local c=math.atan(v.camber or 0) local mu=v.surface=="grass" and .50 or v.surface=="dirt" and .58 or v.surface=="sea" and .4 or 1.25
        local over=D.WEIGHT*abs(sin(c))-46*mu*math.cos(c)*(slipping and .7 or 1)
        if over>0 then local q=(c>0 and -1 or 1)*(over+48)*h v.kx,v.kz=(v.kx or 0)+cos(v.yaw)*q,(v.kz or 0)+sin(v.yaw)*q end
        v.lean=abs(c)>.80 and (v.lean or 0)+h or 0
        if v.lean>.22 then local side=c>0 and -1 or 1 local vx,vz=D.velocity(v) v.lean=0 D.tumble(v,s,{vx=vx+cos(v.yaw)*side*6,vz=vz+sin(v.yaw)*side*6,trip=.5,roll=side*2.4,vy=0}) return true end
    end
    local slope=0
    if R.space then slope=R.space.resolve(v,D,h,x0,z0,s) end
    local e,gap,t=R.near(v.x,v.z)
    if e and gap>e.w then e=nil end
    if not R.space and e then
        slope=e.grade*(e.dx*sin(v.yaw)-e.dz*cos(v.yaw))
        v.y=e.a.y+e.grade*t
    end
    local accel=clamp((v.speed-prev)/h,-110,90)
    v.grade=mix(v.grade,slope,h*(v.hill and v.airborne and 2.4 or 17)) -- R124: in the air the nose sinks slowly
    local bank=v.hill and math.atan(v.camber or 0) or v.camber or 0
    -- R53: the body hangs on springs: it squats on the gas, dives on the brakes, leans in the corners and settles with one
    -- soft swing instead of sliding into place (the load on the tyres still uses the old, calmer figures).
    v.pitchVel=(v.pitchVel or 0)+((clamp(accel*.00066,-.054,.036)-v.pitch)*88-(v.pitchVel or 0)*11)*h
    v.pitch=v.pitch+v.pitchVel*h
    v.rollRate=v.rollRate*math.exp(-h*9.5)
    v.rollVel=(v.rollVel or 0)+((clamp(rate*prev*.00076,-.098,.098)+bank-v.roll)*76-(v.rollVel or 0)*10.5)*h
    v.roll=v.roll+(v.rollVel+v.rollRate)*h
    v.distance=v.distance+speed*h
    v.bob=mix(v.bob,(.021*math.sin(v.distance*.151)+.013*math.sin(v.distance*.047+1.3))*min(1,speed/90),h*10.2)
    for i=1,4 do
        local rear=i%2==0
        local phase=v.distance+(rear and -s.axle or s.axle)
        local bump=sin(phase*.15+i%3)*.016+sin(phase*.49)*.012
        local ride=(v.contacts and clamp(v.contacts[i]-v.y,-.16,.16) or 0)+bump*min(1,speed/90)+(v.roll-(v.hill and bank or 0))*(i<3 and 1 or -1)*.92+v.pitch*(rear and 1 or -1)*1.12
        local a=(ride-v.suspension[i])*184-v.damping[i]*21
        v.damping[i]=v.damping[i]+a*h
        v.suspension[i]=clamp(v.suspension[i]+v.damping[i]*h,-.13,.13)
    end
    v.spin=(v.spin+v.speed*h/s.rad)%(math.pi*2)
    v.edge,v.at=e,t
    return true
end
-- Swept overlap test in car space prevents tunnelling on slower devices.
-- Inputs are the traffic car at the end of the frame and relative displacement.
-- Keep the player's car outside another car's box (the other car runs on rails), and drop closing speed.
function D.separate(v,a)
    if abs(a.y-v.y)>5 then return false end
    local ox,oz=a.x-v.x,a.z-v.z
    local u,w=sin(v.yaw),cos(v.yaw)
    local x,z=ox*w+oz*u,ox*u-oz*w
    local sa=abs(sin(v.yaw-a.yaw))
    local width,length=6.83+sa*(3.8+(a.extra or 0)),15.44-sa*3.95+(1-sa)*(a.extra or 0)
    local px,pz=width-abs(x),length-abs(z)
    if px<=0 or pz<=0 then return false end
    local along=a.velocity*cos(v.yaw-a.yaw)
    if px/width<pz/length then
        local s=(x>0 and 1 or -1)*(px+.06)
        v.x,v.z=v.x-s*w,v.z-s*u
    else
        local s=(z>0 and 1 or -1)*(pz+.06)
        v.x,v.z=v.x-s*u,v.z+s*w
        if z>0 and v.speed>along then v.speed=along*.92 end
        if z<0 and v.speed<along then v.speed=along end
    end
    return true
end
-- R58: crashes between cars are two rigid bodies in the plane. Scale of the game: 3.6 studs are one metre and the speed in
-- km/h is the speed in studs per second, so weight, grip and stopping distances can be taken from real life.
D.GRAVITY=35.3
local HW,HL=3.4,7.7
-- half width and half length of a car as it is now, and how far the middle of that box lies in front of the middle of the car
local function box(a,other)
    local d=a.dims
    if not d then return a.half or HW+(other and (a.extra or 0)>0 and .5 or 0),HL+(a.extra or 0),0 end
    local f,r=-d.front-(a.cutF or 0),d.rear-(a.cutR or 0)
    return d.width*.47,(f+r)*.5,(f-r)*.5
end
D.box=box
local K2=((HW*2)^2+(HL*2)^2)/12 -- squared radius of gyration: a car turns about its middle like a box of its size
function D.velocity(v)
    return sin(v.travel)*v.speed+(v.kx or 0),-cos(v.travel)*v.speed+(v.kz or 0)
end
-- along the body the car rolls, across it it is shoved sideways until the tyres have eaten that part up
function D.setVelocity(v,x,z)
    local s,c=sin(v.yaw),cos(v.yaw)
    local f=x*s-z*c
    v.speed=clamp(f,-70,400) v.travel=v.yaw
    v.kx,v.kz=x-s*f,z+c*f
end
-- swept test of two oriented boxes: normal from v to a, depth, point of contact
-- Read-only swept lane corridor for two actual traffic bodies (both may be long).
-- Same oriented widths/lengths as the contact solver; no impulse or pose change.
-- The full lateral segment and short relative motion are independent sweeps:
-- do not assume a slow detour completes before a fast approaching car arrives.
function D.trafficCorridor(a,b,lx,lz,ax,az,bx,bz,margin)
    if abs((a.y or 0)-(b.y or 0))>5 then return false end
    local ae,be=max(0,a.extra or 0),max(0,b.extra or 0)
    margin=margin or 0
    local aw,al=HW+(ae>0 and .5 or 0)+margin,HL+ae+margin
    local bw,bl=HW+(be>0 and .5 or 0),HL+be
    local as,ac,bs,bc=sin(a.yaw),cos(a.yaw),sin(b.yaw),cos(b.yaw)
    local dx,dz=bx-ax,bz-az
    local x,z=b.x-a.x+.5*(dx-lx),b.z-a.z+.5*(dz-lz)
    -- Exact separating axes of the two rectangles plus their swept segments.
    -- The lateral segment is already parallel to the first body's right axis.
    local d=sqrt(dx*dx+dz*dz)
    for i=1,d>.00001 and 5 or 4 do
        local ux,uz
        if i==1 then ux,uz=ac,as elseif i==2 then ux,uz=as,-ac elseif i==3 then ux,uz=bc,bs elseif i==4 then ux,uz=bs,-bc else ux,uz=-dz/d,dx/d end
        local reach=aw*abs(ux*ac+uz*as)+al*abs(ux*as-uz*ac)+bw*abs(ux*bc+uz*bs)+bl*abs(ux*bs-uz*bc)
            +.5*abs(lx*ux+lz*uz)+.5*abs(dx*ux+dz*uz)
        if abs(x*ux+z*uz)>=reach then return false end
    end
    return true
end
function D.meet(v,a,dx,dz)
    if abs(a.y-v.y)>5 then return nil end
    local vs,vc,as,ac=sin(v.yaw),cos(v.yaw),sin(a.yaw),cos(a.yaw)
    local HW,HL,vm=box(v)
    local wide,long,am=box(a,true)
    local X,Z,x2,z2=v.x+vs*vm,v.z-vc*vm,a.x+as*am,a.z-ac*am
    local ox,oz=x2-X,z2-Z
    dx,dz=dx or 0,dz or 0
    if ox*ox+oz*oz>(HL+long+6+abs(dx)+abs(dz))^2 then return nil end
    local best,nx,nz,pen=-1e9,0,0,0
    local shallow,mx,mz
    local leave,apart=1e9,false
    for i=1,4 do
        local ux,uz
        if i==1 then ux,uz=vc,vs elseif i==2 then ux,uz=vs,-vc elseif i==3 then ux,uz=ac,as else ux,uz=as,-ac end
        local reach=HW*abs(ux*vc+uz*vs)+HL*abs(ux*vs-uz*vc)+wide*abs(ux*ac+uz*as)+long*abs(ux*as-uz*ac)
        local d1=ox*ux+oz*uz
        local step=dx*ux+dz*uz
        local d0=d1-step
        if abs(step)<.0001 then if abs(d1)>=reach then return nil end
        else leave=min(leave,(reach*(step>0 and 1 or -1)-d0)/step) end
        if abs(d1)>=reach then apart=true end
        local sign=d0<0 and -1 or 1
        local depth=reach-d1*sign
        if abs(d0)>=reach and abs(step)>.0001 then
            if d0*step>0 then return nil end
            local t=(abs(d0)-reach)/abs(step)
            if t>1 then return nil end
            if t>best then best,nx,nz,pen=t,ux*sign,uz*sign,depth end
        end
        if not shallow or depth<shallow then shallow,mx,mz=depth,ux*sign,uz*sign end
    end
    if best>leave or best<0 and apart then return nil end -- in one slow frame a car may pass right through: that counts as well
    if best<0 then nx,nz,pen=mx,mz,shallow end
    local cx,cz,n=0,0,0
    for i=0,3 do
        local p,q=i%2==0 and 1 or -1,i<2 and 1 or -1
        local x,z=X+vc*HW*p+vs*HL*q,Z+vs*HW*p-vc*HL*q
        local rx,rz=x-x2,z-z2
        if abs(rx*ac+rz*as)<wide+.45 and abs(rx*as-rz*ac)<long+.45 then cx,cz,n=cx+x,cz+z,n+1 end
        x,z=x2+ac*wide*p+as*long*q,z2+as*wide*p-ac*long*q
        rx,rz=x-X,z-Z
        if abs(rx*vc+rz*vs)<HW+.45 and abs(rx*vs-rz*vc)<HL+.45 then cx,cz,n=cx+x,cz+z,n+1 end
    end
    if n>0 then cx,cz=cx/n,cz/n else local t=HL/(HL+long) cx,cz=X+ox*t,Z+oz*t end
    return nx,nz,pen,cx,cz
end
-- one blow between two bodies {x,z,vx,vz,w,m,i}: momentum is kept, little of the closing speed comes back
function D.blow(A,B,nx,nz,cx,cz)
    local ax,az,bx,bz=cx-A.x,cz-A.z,cx-B.x,cz-B.z
    local rx=B.vx-B.w*bz-A.vx+A.w*az
    local rz=B.vz+B.w*bx-A.vz-A.w*ax
    local closing=-(rx*nx+rz*nz)
    if closing<=0 then return 0,0 end
    local bounce=closing<6 and 0 or .07+.2*math.exp(-closing/22)
    local ta,tb=ax*nz-az*nx,bx*nz-bz*nx
    local j=(1+bounce)*closing/(1/A.m+1/B.m+ta*ta/A.i+tb*tb/B.i)
    local ux,uz=-nz,nx
    local rub=rx*ux+rz*uz
    local sa,sb=ax*uz-az*ux,bx*uz-bz*ux
    local f=clamp(-rub/(1/A.m+1/B.m+sa*sa/A.i+sb*sb/B.i),-.42*j,.42*j)
    local fx,fz=nx*j+ux*f,nz*j+uz*f
    A.vx,A.vz,A.w=A.vx-fx/A.m,A.vz-fz/A.m,A.w-(ax*fz-az*fx)/A.i
    B.vx,B.vz,B.w=B.vx+fx/B.m,B.vz+fz/B.m,B.w+(bx*fz-bz*fx)/B.i
    return closing,rub
end
local function inertia(m,extra) return m*(K2+(extra or 0)*(extra or 0)*.34+(extra or 0)*5) end
function D.body(a)
    local m=a.mass or 1550
    local f=a.free
    if f then return {x=a.x,z=a.z,vx=f.vx,vz=f.vz,w=f.w,m=m,i=inertia(m,a.extra)} end
    return {x=a.x,z=a.z,vx=sin(a.yaw)*(a.velocity or 0),vz=-cos(a.yaw)*(a.velocity or 0),w=0,m=m,i=inertia(m,a.extra)}
end
-- the driven car v meets a: both get the motion that follows from their weights; a.out carries that of the other car.
-- ram: weight of a car that must not be dented (a patrol car pushing through traffic)
function D.contact(v,a,dx,dz,ram)
    local r=a.roll if r and r.p and r.p.Y-(r.ground or 0)>(r.c or 2)+2.6 then return false,0 end -- R91: it flies overhead
    local nx,nz,pen,cx,cz=D.meet(v,a,dx,dz)
    if not nx then return false,0 end
    if v.ramp and not ram then -- R91: the car with a ramp: who meets its front, goes up into the air over it
        local s,c=sin(v.yaw),cos(v.yaw) local ox,oz=cx-v.x,cz-v.z local ahead,off=ox*s-oz*c,ox*c+oz*s
        local ux,uz=D.velocity(v) local B=D.body(a) local meet=(ux-B.vx)*s-(uz-B.vz)*c
        if ahead>2.4 and abs(off)<4.6 and meet>24 then
            local light=clamp(1700/B.m,.3,1.15)
            a.out={vx=B.vx*.45+ux*.38,vz=B.vz*.45+uz*.38,w=clamp(off*.45,-2.4,2.4),x=0,z=0,nx=nx,nz=nz,cx=cx,cz=cz,lift=clamp(26+meet*.34,30,66)*light^.5,roll=(off>=0 and 1 or -1)*(1.1+abs(off)*.45)}
            D.setVelocity(v,ux*.965,uz*.965) v.flips=(v.flips or 0)+1
            return false,meet -- no blow for the car itself
        end
    end
    if pen>4 then -- far inside or already behind it: back to the moment of the touch
        v.x,v.z=v.x-nx*(pen-.5),v.z-nz*(pen-.5)
        nx,nz,pen,cx,cz=D.meet(v,a)
        if not nx then return false,0 end
    end
    local m=ram or v.mass or 1550
    local A={x=v.x,z=v.z,w=v.twist or 0,m=m,i=inertia(m)}
    A.vx,A.vz=D.velocity(v)
    local B=D.body(a)
    local share=a.free and B.m/(A.m+B.m) or 1
    local bvx,bvz=B.vx,B.vz
    local closing,rub=D.blow(A,B,nx,nz,cx,cz)
    if closing>0 then
        local s,c=sin(v.yaw),cos(v.yaw)
        local ox,oz=cx-v.x,cz-v.z
        local wide,long,mid=box(v)
        local px,pz=clamp((ox*c+oz*s)/wide,-1,1),clamp((ox*s-oz*c-mid)/long,-1,1)
        local side=abs(nx*c+nz*s)>abs(nx*s-nz*c)
        local lever=side and pz or px
        local power=(.81*closing+.06*abs(rub))*2*B.m/(B.m+(v.mass or 1550))/(1+.24*lever*lever)
        local hit=not ram and closing>7 and D.impact(v,power,side and (px<0 and -1 or 1) or px,side and clamp(pz,-.56,.56) or (pz>0 and 1 or -1),"traffic")
        if hit then v.sink={x=nx,z=nz,left=min(3.6,(v.sunk or 0)*(side and .4 or 1.7)+(side and D.depth(power,1.6) or 0))} end
        if closing>4 or a.free then
            D.setVelocity(v,A.vx,A.vz)
            v.twist=clamp(A.w,-3.4,3.4)
            -- R81: what the one car loses the other one gets, to the last kilogram: a heavy car ploughs on, a light one bounces off
            a.out={vx=B.vx,vz=B.vz,w=clamp(B.w,-4.2,4.2),x=nx*(pen+.03)*(1-share),z=nz*(pen+.03)*(1-share),nx=nx,nz=nz,cx=cx,cz=cz}
        else
            -- a touch at walking pace: the driven car simply does not get further
            local vx,vz=D.velocity(v)
            local into=(vx-bvx)*nx+(vz-bvz)*nz
            if into>0 then D.setVelocity(v,vx-into*nx,vz-into*nz) end
            closing=0 share=1
        end
        v.x,v.z=v.x-nx*(pen+.03)*share,v.z-nz*(pen+.03)*share
        return hit and true or false,closing
    end
    v.x,v.z=v.x-nx*(pen+.03)*share,v.z-nz*(pen+.03)*share
    return false,0
end
return D
