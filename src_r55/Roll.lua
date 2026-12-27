-- R80: a car that loses its footing in a crash is a real body in space. Until now it was turned about its long axis by a
-- formula, floated a little above the road and was dead on its roof. Here it has weight, a centre of gravity and two dozen
-- points that touch the ground: tyres that bite sideways, sills, corners, roof. Whether it only rocks, falls on its side or rolls
-- three times follows from the blow. The same body serves the driven car, street cars and patrol cars.
-- R81, after the owner's recording: a free body in space stood on its nose, hung in the air and leaned on its tail against a
-- house. A real car weighs a ton and a half and is long: it turns over its SIDE, never over its bonnet, and hardly leaves the
-- ground. So the long axis stays level (only roll and turn are free), gravity is that of a heavy thing, metal does not bounce.
local Roll={}
local V,C=Vector3.new,CFrame.new
local clamp,max,min,abs,sqrt,sin,cos=math.clamp,math.max,math.min,math.abs,math.sqrt,math.sin,math.cos
local UP=V(0,1,0)
Roll.GRAVITY=92 -- 3.6 studs are a metre: real weight would be 35; the camera is far away and people jump at 196, so it looked like the moon
-- squared radii of gyration of a car of 15.5 x 6.7 studs: about the cross axis, the upright axis and the long axis
local KX,KY,KZ=20,21.5,5
-- o: x,y,z,yaw (wheels on the ground), vx,vz,vy, w (turn to the right +), dims {width,height,front,rear}, track, axle, extra (long bodies)
-- kick: roll (right side down +); trip: how much more the tyres bite sideways
function Roll.new(o)
    local d=o.dims or {}
    local hw,h=(d.width or 6.7)*.5,d.height or 4.9
    local f,r=(d.front or -7.8)-(o.extra or 0),(d.rear or 7.8)+(o.extra or 0)
    local c=clamp(h*.40,1.75,4)
    local big=((r-f)/15.5)^2
    local b={c=c,h=h,wheels=0,ix=KX*big,iy=KY*big,iz=KZ*(hw/3.35)^2,t=0,still=0,n=0,trip=o.trip or 0,hits={},ground=o.y or 0,turned=0}
    local track,axle=o.track or hw*.8,o.axle or 4.6
    b.p=V(o.x,(o.y or 0)+c,o.z)
    b.r=CFrame.Angles(0,-o.yaw,0)
    if o.tilt then b.r=b.r*o.tilt end
    b.v=V(o.vx or 0,o.vy or 0,o.vz or 0)
    local look,right=b.r.LookVector,b.r.RightVector
    b.w=UP*-(o.w or 0)+look*(o.roll or 0)
    local pts={}
    local function put(x,y,z,kind) pts[#pts+1]={p=V(x,y-c,z),kind=kind,x=0,y=0,z=0} end
    for _,q in ipairs({-1,1}) do
        for _,z in ipairs({-axle,axle}) do put(q*track,0,z,"wheel") end
        put(q*hw*.94,h*.20,f+.35,"body") put(q*hw*.94,h*.20,r-.35,"body")
        put(q*hw,h*.46,f*.62,"side") put(q*hw,h*.46,0,"side") put(q*hw,h*.46,r*.62,"side")
        put(q*hw*.80,h*.55,f+.9,"body") put(q*hw*.80,h*.62,r-.9,"body")
        put(q*hw*.70,h,f*.12,"roof") put(q*hw*.70,h,r*.45,"roof")
        put(q*hw*.93,h*.74,f*.10,"side") put(q*hw*.93,h*.74,r*.48,"side")
    end
    b.pts=pts
    return b
end
-- the car's own frame: its middle on the ground, wheels at height 0 (as every body in the game is built)
function Roll.frame(b) return C(b.p)*b.r*C(0,-b.c,0) end
function Roll.up(b) return b.r.UpVector.Y end
-- the direction the nose points to, as the driving model counts it; `was` where the nose points at the sky
function Roll.yaw(b,was)
    local l=b.r.LookVector
    if l.X*l.X+l.Z*l.Z<.12 then return was or 0 end
    -- on its back the nose still points forward: the heading is that of the nose
    return math.atan2(l.X,-l.Z)
end
local live={}
-- one small step. height(x,z,y): the ground there; hold: brakes on
function Roll.step(b,h,height,hold)
    local r,p=b.r,b.p
    local v,w=b.v-V(0,Roll.GRAVITY*h,0),b.w*(1-.45*h)
    local X,Y,Z=r.XVector,r.YVector,r.ZVector
    local ix,iy,iz=1/b.ix,1/b.iy,1/b.iz
    local look=r.LookVector
    local flat=sqrt(look.X*look.X+look.Z*look.Z)
    local along=flat>.3 and V(look.X/flat,0,look.Z/flat) or V(1,0,0)
    local across=V(-along.Z,0,along.X)
    w-=across*w:Dot(across)
    local function turn(t) -- no blow lifts the nose or the tail
        t-=across*t:Dot(across)
        t=X*(t:Dot(X)*ix)+Y*(t:Dot(Y)*iy)+Z*(t:Dot(Z)*iz)
        return t-across*t:Dot(across)
    end
    local n=0
    for _,q in ipairs(b.pts) do
        local at=r:VectorToWorldSpace(q.p)
        local y=p.Y+at.Y
        if y<b.ground+4 then
            local g=height(p.X+at.X,p.Z+at.Z,p.Y) or b.ground
            local deep=g-y
            if deep>-.03 then
                n+=1 q.at=at live[n]=q
                local u=v+w:Cross(at)
                q.fall=-u.Y
                local bounce=u.Y<-14 and (q.kind=="wheel" and .05 or .08) or 0
                q.want=max(-u.Y*bounce,min(max(0,deep-.05)*13,10))
                q.mn=1/(1+turn(at:Cross(UP)):Cross(at).Y)
                q.ma=1/(1+turn(at:Cross(along)):Cross(at):Dot(along))
                q.mc=1/(1+turn(at:Cross(across)):Cross(at):Dot(across))
                q.x,q.y,q.z=0,0,0
                if q.kind=="wheel" and Y.Y>.25 then q.fa,q.fc=hold and .42 or .03,.46+b.trip else q.fa,q.fc=.40,.46 end
                q.slip=sqrt(u.X*u.X+u.Z*u.Z)
            end
        end
    end
    for k=1,n>0 and 5 or 0 do
        for i=1,n do
            local q=live[i] local at=q.at
            local u=v+w:Cross(at)
            local new=max(0,q.y+(q.want-u.Y)*q.mn)
            local d=new-q.y q.y=new
            if d~=0 then local J=V(0,d,0) v+=J w+=turn(at:Cross(J)) u=v+w:Cross(at) end
            local a,s=q.fa*q.y,q.fc*q.y
            local na=clamp(q.x-u:Dot(along)*q.ma,-a,a) d=na-q.x q.x=na
            if d~=0 then local J=along*d v+=J w+=turn(at:Cross(J)) u=v+w:Cross(at) end
            local nc=clamp(q.z-u:Dot(across)*q.mc,-s,s) d=nc-q.z q.z=nc
            if d~=0 then local J=across*d v+=J w+=turn(at:Cross(J)) end
        end
    end
    for i=1,n do -- what is worth a sound, a spark, a dent
        local q=live[i]
        if q.kind~="wheel" and (q.fall>7 or q.slip>26 and q.y>.01) then
            local hits=b.hits
            local last=hits[#hits]
            if last and last.t==b.t and last.fall>=q.fall then else hits[#hits+1]={t=b.t,at=p+q.at,body=q.p+V(0,b.c,0),fall=q.fall,slip=q.slip,kind=q.kind} end
            if #hits>12 then table.remove(hits,1) end
        end
    end
    local s=w.Magnitude
    if s>7 then w=w*(7/s) s=7 end
    local most=b.fly and 72 or 11 if v.Y>most then v=V(v.X,most,v.Z) end -- a ton and a half does not fly
    b.v,b.w=v,w
    b.p=p+v*h
    if s>1e-5 then b.r=(CFrame.fromAxisAngle(w/s,s*h)*r):Orthonormalize() end
    local tilt=b.r.LookVector.Y -- what is left of nose up or down sinks away
    if abs(tilt)>.0005 then b.r=(CFrame.fromAxisAngle(across,-math.asin(clamp(tilt,-1,1))*min(1,h*10))*b.r):Orthonormalize() end
    local wheels=0 for i=1,n do if live[i].kind=="wheel" then wheels+=1 end end
    b.t+=h b.n=n b.wheels=wheels
    b.turned+=(w:Dot(look))*h
    b.trip=max(0,b.trip-h*3)
    -- at rest; a body that only trembles against a wall counts as well
    local slow=v.X*v.X+v.Z*v.Z
    if n>=3 and slow<5 and s<.5 then b.still+=h elseif n>=2 and b.t>1.6 and slow<34 and s<1.5 then b.still+=h*.6 else b.still=max(0,b.still-h*2) end
    return b
end
-- a wall, a post, a parked car: push depth, normal and place of the touch (module Region: space.push)
function Roll.wall(b,push,nx,nz,cx,cz)
    b.p+=V(nx*push,0,nz*push)
    local N=V(nx,0,nz)
    local at=V(cx-nx*3.3-b.p.X,clamp(1.9-(b.p.Y-b.ground),-1.6,.8),cz-nz*3.3-b.p.Z)
    local r=b.r local X,Y,Z=r.XVector,r.YVector,r.ZVector
    local function turn(t) return X*(t:Dot(X)/b.ix)+Y*(t:Dot(Y)/b.iy)+Z*(t:Dot(Z)/b.iz) end
    local u=b.v+b.w:Cross(at)
    local into=-u:Dot(N)
    if into<=0 then return 0 end
    local j=(1+.22)*into/(1+turn(at:Cross(N)):Cross(at):Dot(N))
    local T=u+N*into local s=T.Magnitude
    local J=N*j if s>.5 then J-=T/s*min(.35*j,s*.5) end
    b.v+=J b.w+=turn(at:Cross(J))
    return into
end
-- it lies on its side or on its back: a hand that lays it on its wheels again, over the side that is nearer. f(k), k from 0 to 1
function Roll.lift(b)
    local yaw=Roll.yaw(b,b.yaw0)
    local r0=b.r
    local axis=V(sin(yaw),0,-cos(yaw))
    local right=V(cos(yaw),0,sin(yaw))
    local up=r0.UpVector
    local angle=math.atan2(up:Dot(right),up.Y) -- how far it leans to the right
    local rest=CFrame.fromAxisAngle(axis,-angle)*r0 -- what remains of pitch and turn
    local goal=CFrame.Angles(0,-yaw,0)
    local x,z=b.p.X,b.p.Z
    return function(k,height)
        local e=k*k*(3-2*k)
        local r=CFrame.fromAxisAngle(axis,angle*(1-e))*rest:Lerp(goal,e)
        local low=1e9
        for _,q in ipairs(b.pts) do low=min(low,r:VectorToWorldSpace(q.p).Y) end
        b.r=r.Rotation b.p=V(x,(height and height(x,z,b.p.Y) or b.ground)-low+.02,z)
        b.v,b.w=Vector3.zero,Vector3.zero
        return Roll.frame(b)
    end,yaw
end
-- three angles of the body against its heading in one number, for the other players (Traffic, Server)
function Roll.pack(frame,yaw)
    local x,y,z=(CFrame.Angles(0,-yaw,0):Inverse()*frame.Rotation):ToEulerAnglesXYZ()
    local function q(a) return math.floor((a+math.pi)/(2*math.pi)*255+.5)%256 end
    return q(x)*65536+q(y)*256+q(z)
end
function Roll.unpack(n)
    local function a(k) return (k/255)*2*math.pi-math.pi end
    return CFrame.Angles(a(math.floor(n/65536)%256),a(math.floor(n/256)%256),a(n%256))
end
return Roll
