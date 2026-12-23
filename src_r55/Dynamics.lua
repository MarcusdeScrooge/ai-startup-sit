-- Fixed-step planar vehicle with grade, steering rack, longitudinal drag,
-- lateral grip relaxation and a separate body roll / heave response.
local D={}
local clamp,sin,cos,abs,min,max=math.clamp,math.sin,math.cos,math.abs,math.min,math.max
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
function D.start(point)
    return {x=point.x,y=point.y,z=point.z,yaw=point.yaw,travel=point.yaw,speed=0,grade=0,
        pitch=0,roll=0,bob=0,rack=0,spin=0,rpm=.115,gear=1,shift=0,rev=0,brake=false,
        slide=0,impact=0,cool=0,front=0,rear=0,distance=0,throttle=0,steer=0,
        suspension={0,0,0,0},damping={0,0,0,0},damage={0,0,0,0,0,0},corners={0,0,0,0},serial=0,worst=0,heat=0,
        toe=0,drag=0,shake=0,twist=0,limp=0,rollRate=0}
end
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
    if lateral and power>119 and object~="bench" and not v.tumble and not v.inverted then
        v.tumble={angle=0,omega=clamp((power-91)*.136,3.8,13),dir=x<0 and 1 or -1}
    end
    v.hit={incident=v.speed,heading=v.travel,id=v.serial,power=power,x=x,f=f,side=lateral,kind=object,force=v.impact,
        zone=lateral and 2+lr or (f>0 and 0 or 4)+lr}
    local c=v.corners
    local sideBias=(x<0 and -1 or 1)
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
        c[i]=max(c[i],clamp(field,0,1))
    end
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
function D.step(R,s,v,gas,steering,lock,h)
    v.design=s v.mid=s.name=="VETRA" or s.name=="ORBIT"
    v.temp=clamp((v.temp or 0)+h*((v.radiator or 0)*math.abs(gas)*.047-.009),0,1)
    if v.temp>=1 then v.failed=true end
    if v.crashComplete or v.failed then
        gas=0 steering=0 lock=true
    end
    if v.tumble then
        local t=v.tumble
        if t.stop then
            t.angle=mix(t.angle,t.stop,h*10)
        else
            t.omega=t.omega-h*(2.3+1.6*abs(sin(t.angle*2)))
            t.angle=t.angle+t.omega*h
            if t.omega<=0 then t.stop=math.floor(t.angle/math.pi+.5)*math.pi end
        end
        if t.angle>=math.pi*2 or t.stop and abs(t.stop-t.angle)<.012 then
            if t.angle>math.pi*.5 and t.angle<math.pi*1.5 then
                v.inverted=true v.failed=true
            end
            v.tumble=nil
            v.roofDamage=max(v.roofDamage or 0,clamp(t.angle/math.pi,0,1))
        end
        gas=0 lock=true
    end
    local speed=abs(v.speed)
    local sign=v.speed<0 and -1 or 1
    v.cool=max(0,v.cool-h)
    v.impact=max(0,v.impact-h*2.65)
    v.rack=mix(v.rack,steering,h*(steering==0 and 11.6 or 7.7))
    local slipping=lock and speed>19
    local rack=clamp(v.rack+v.toe*min(1,speed/28),-1,1)
    local grip=s.grip*(v.surface=="grass" and .56 or v.surface=="dirt" and .71 or v.surface=="paving" and .9 or 1)*max(.52,1-.085*v.limp-.15*v.worst)
    if v.patch then
        local sum,front,rear=0,0,0
        local transfer=clamp(v.pitch*1.88,-.24,.24)
        for i=1,4 do
            local mu=({grass=.56,dirt=.71,paving=.90})[v.patch[i]] or 1
            local forward=i%2==1
            local load=clamp(1+(forward and -transfer or transfer)+(i<=2 and -1 or 1)*v.roll*1.16+v.suspension[i]*1.3,.32,1.63)
            local traction=mu*load*(v.corners[i]>=.92 and .06 or 1-.52*v.corners[i]^2)
            if forward then front=front+traction else rear=rear+traction end
            sum=sum+traction
        end
        grip=s.grip*max(.16,sum*.25)
        rack=rack*clamp(1+.108*(front-rear),.72,1.14)
    end
    local maxTurn=min(speed*.067,2.01,122*grip/max(1,speed))
    local rate=rack*maxTurn*sign*(slipping and 1.53*s.slide or 1)
    v.steer=rack*min(.595,math.atan2(s.axle*2*maxTurn,max(1,speed))+.068)
    v.yaw=turn(v.yaw+(rate+v.twist)*h)
    v.twist=v.twist*math.exp(-h*4.28)
    local diff=turn(v.yaw-v.travel)
    local flex=slipping and .91 or .56
    v.travel=turn(v.yaw-clamp(diff,-flex,flex)*math.exp(-h*(slipping and 2.26 or 10.7*grip)))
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
        if v.gear~=g then v.shift=.145 end
    elseif v.speed<=0 then v.gear=1 end
    local torque=(1-.57*clamp(speed/s.top,0,1))*(1-.52*(v.engine or 0)-.26*v.temp)*(1-.095*v.limp)
    local push=s.accel*torque*(v.shift>0 and .24 or 1)
    if gas<0 then push=31 end
    v.abs=braking and speed>18 and math.abs(gas)>.91 and not lock
    v.tc=not braking and gas>.91 and speed<29 and s.accel>=44 and not lock
    if v.tc then push=push*(s.name=="ORBIT" and .97 or .85) end
    local force=gas*push
    if braking then force=gas*(v.abs and 88 or 91)*(1-(v.brakeLoss or 0))*grip end -- worn brakes hurt at any pedal depth
    local drag=2.65+(v.surface=="grass" and 12 or v.surface=="dirt" and 7 or 0)*min(1,speed/20)+v.drag*min(1,speed/36)+speed*.017+9.3*(speed/s.top)^2+speed*slip*.37+(lock and 43 or 0)
    local pull=force-clamp(v.grade,-.21,.21)*34
    if abs(gas)<.025 and speed<.6 then pull=0 end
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
    local slope=0
    if R.space then slope=R.space.resolve(v,D,h,x0,z0,s) end
    local e,gap,t=R.near(v.x,v.z)
    if e and gap>e.w then e=nil end
    if not R.space and e then
        slope=e.grade*(e.dx*sin(v.yaw)-e.dz*cos(v.yaw))
        v.y=e.a.y+e.grade*t
    end
    local accel=clamp((v.speed-prev)/h,-110,90)
    v.grade=mix(v.grade,slope,h*17)
    -- R53: the body hangs on springs: it squats on the gas, dives on the brakes, leans in the corners and settles with one
    -- soft swing instead of sliding into place (the load on the tyres still uses the old, calmer figures).
    v.pitchVel=(v.pitchVel or 0)+((clamp(accel*.00066,-.054,.036)-v.pitch)*88-(v.pitchVel or 0)*11)*h
    v.pitch=v.pitch+v.pitchVel*h
    v.rollRate=v.rollRate*math.exp(-h*9.5)
    v.rollVel=(v.rollVel or 0)+((clamp(rate*prev*.00076,-.098,.098)+(v.camber or 0)-v.roll)*76-(v.rollVel or 0)*10.5)*h
    v.roll=v.roll+(v.rollVel+v.rollRate)*h
    v.distance=v.distance+speed*h
    v.bob=mix(v.bob,(.021*math.sin(v.distance*.151)+.013*math.sin(v.distance*.047+1.3))*min(1,speed/90),h*10.2)
    for i=1,4 do
        local rear=i%2==0
        local phase=v.distance+(rear and -s.axle or s.axle)
        local bump=sin(phase*.15+i%3)*.016+sin(phase*.49)*.012
        local ride=(v.contacts and clamp(v.contacts[i]-v.y,-.16,.16) or 0)+bump*min(1,speed/90)+v.roll*(i<3 and 1 or -1)*.92+v.pitch*(rear and 1 or -1)*1.12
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
function D.contact(v,a,dx,dz)
    local ox,oz=a.x-v.x,a.z-v.z
    if abs(a.y-v.y)>5 then return false end
    local u,w=sin(v.yaw),cos(v.yaw)
    local x,z=ox*w+oz*u,ox*u-oz*w
    local sx,sz=(dx or 0)*w+(dz or 0)*u,(dx or 0)*u-(dz or 0)*w
    local sa=abs(sin(v.yaw-a.yaw))
    local width,length=6.83+sa*(3.8+(a.extra or 0)),15.44-sa*3.95+(1-sa)*(a.extra or 0)
    local first,last,side=0,1,false
    local function slab(p,d,k,edge)
        if abs(d)<.00001 then return abs(p)<=k end
        local a0,b0=(p-k)/d,(p+k)/d
        local entry=min(a0,b0)
        first=max(first,entry)
        if max(a0,b0)<last then last=max(a0,b0) side=edge end
        return first<=last
    end
    if not slab(x,sx,width,true) or not slab(z,sz,length,false) then return false end
    x,z=x-sx*last,z-sz*last
    local dv=v.speed*cos(v.travel-v.yaw)-(v.twist or 0)*x-a.velocity*cos(v.yaw-a.yaw)
    local lat=v.speed*sin(v.travel-v.yaw)+(v.twist or 0)*z-a.velocity*sin(a.yaw-v.yaw)
    if last==1 then side=abs(x)/width>abs(z)/length and abs(lat)>abs(dv)*.42 end
    local closing=side and lat*x>0 or not side and dv*z>0
    if not closing then return false end
    local power=side and abs(lat)*.9+abs(dv)*.16 or abs(dv)*.81+abs(lat)*.18
    local mass=a.mass or 1550
    power=power*2*mass/(mass+(v.mass or 1550))
    local lever=side and z/length or x/width
    power=power/(1+.24*lever*lever)
    local hit=D.impact(v,power,side and (x<0 and -1 or 1) or x/width,
        side and clamp(z/length,-.56,.56) or (z>0 and 1 or -1),"traffic")
    if hit then
        v.speed=clamp(v.speed-dv*(side and .23 or .59)*2*mass/(mass+(v.mass or 1550)),-38,max(41,abs(v.speed)))
        v.travel=turn(v.yaw+(x<0 and .14 or -.14)*v.impact*(side and 1.6 or 1))
        D.separate(v,a)
        return true
    end
    return false
end
return D
