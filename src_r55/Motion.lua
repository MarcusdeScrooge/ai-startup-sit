-- R55 (Claude, look): how driving feels to the eye. The rules, so that speed is felt and the head does not ache:
-- the horizon never tilts; nothing shakes faster than about two times a second; the view widens and narrows slowly while
-- the camera moves in, so the car keeps its size on the screen (a fixed point to rest the eyes on); the camera sinks and
-- looks into the corner; streaks and a faint vignette live only at the edges, the middle of the picture stays clean.
-- Three levels (G.motion): 0 calm, 1 normal, 2 vivid.
local Motion={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,abs,min,max,exp,pi=math.sin,math.cos,math.abs,math.min,math.max,math.exp,math.pi
local clamp=math.clamp
local LEVEL={
    [0]={fov=3,push=0,look=.35,drop=.4,feel=0,lines=0,vig=.10,kick=.22,pulse=0},
    [1]={fov=11.5,push=1.6,look=1,drop=1.1,feel=.02,lines=.7,vig=.15,kick=.7,pulse=1.2,smear=.7},
    [2]={fov=16,push=2.4,look=1.35,drop=1.35,feel=.05,lines=1,vig=.2,kick=1,pulse=2.2,smear=1},
}
Motion.LEVEL=LEVEL
Motion.NAMES={[0]="СПОКОЙНО",[1]="ОБЫЧНО",[2]="ЯРКО"}
function Motion.new(c)
    local G,R,D,player,ui=c.G,c.R,c.D,c.player,c.ui
    local M={names=Motion.NAMES}
    local m
    -- Manual look is independent of steering and belongs only to the chase/panorama camera.
    local o={yaw=0,pitch=0,w=0,goalYaw=0,goalPitch=0,hold=0,sx=0,sy=0}
    M.orbit=o
    function M.orbitCancel()
        o.drag=nil o.sx,o.sy,o.hold,o.yaw,o.pitch,o.w,o.goalYaw,o.goalPitch=0,0,0,0,0,0,0,0
    end
    local function orbitDelta(yaw,pitch)
        if abs(yaw)+abs(pitch)<.00001 then return end
        o.goalYaw=D.turn(o.goalYaw+yaw) o.goalPitch=clamp(o.goalPitch+pitch,-.48,.9)
        o.hold=1.6 M.sweepAt=nil
    end
    function M.orbitBegin(io)
        local typ=io.UserInputType
        if o.drag or (typ~=Enum.UserInputType.Touch and typ~=Enum.UserInputType.MouseButton1 and typ~=Enum.UserInputType.MouseButton2) then return end
        o.drag=io o.x,o.y=io.Position.X,io.Position.Y
    end
    function M.orbitMove(io)
        if not o.drag then return end
        local typ=o.drag.UserInputType
        if typ==Enum.UserInputType.Touch and io~=o.drag or typ~=Enum.UserInputType.Touch and io.UserInputType~=Enum.UserInputType.MouseMovement then return end
        local size=max(160,min(ui.w,ui.h))
        orbitDelta((io.Position.X-o.x)*pi/size,(io.Position.Y-o.y)*1.8/size)
        o.x,o.y=io.Position.X,io.Position.Y
    end
    function M.orbitEnd(io)
        if o.drag and (io==o.drag or o.drag.UserInputType~=Enum.UserInputType.Touch and io.UserInputType==o.drag.UserInputType) then o.drag=nil end
    end
    function M.peek(dt) -- R117: the head of the driver: turns with the finger, comes back when the road goes on
        if o.sx~=0 or o.sy~=0 then orbitDelta(-o.sx*2.6*dt,-o.sy*1.4*dt) end
        if not o.drag and o.sx==0 and o.sy==0 then o.hold=max(0,o.hold-dt*1.5) if o.hold<=0 then local k=exp(-dt*3.4) o.goalYaw*=k o.goalPitch*=k end end
        o.goalYaw=clamp(o.goalYaw,-2.3,2.3) o.goalPitch=clamp(o.goalPitch,-.48,.5) local k=1-exp(-dt*14) o.yaw+=(o.goalYaw-o.yaw)*k o.pitch+=(o.goalPitch-o.pitch)*k
        local side=o.drag and o.drag.UserInputType~=Enum.UserInputType.Touch and -1 or o.side or 1 if o.drag then o.side=side end return o.yaw*side,o.pitch*side
    end
    function M.orbitStick(x,y)
        local r=math.sqrt(x*x+y*y)
        local a=r>.16 and (min(1,r)-.16)/(.84*r) or 0
        o.sx,o.sy=x*a,y*a
    end
    local function level() return LEVEL[G.motion or 1] or LEVEL[1] end
    local function start(v)
        m={serial=v.serial,speed=v.speed,acc=0,push=0,rate=0,yaw=v.yaw,look=v.yaw,pitch=math.atan(v.grade or 0),vel=min(1,abs(v.speed)/245),y=v.y,
            off=V(),kick=V(),kv=V(),hold=0,pulse=0,pulseTo=0,t=0}
        M.m=m
    end
    function M.reset(v) M.orbitCancel() start(v) end
    -- the camera behind the car: position, point it looks at, field of view
    function M.chase(dt,v,spec,far)
        local k=level()
        if not m or abs(v.x-(m.x or v.x))+abs(v.z-(m.z or v.z))>60 then M.reset(v) end
        dt=clamp(dt,.001,.1)
        m.t+=dt
        local vel=min(1,abs(v.speed)/245)
        local acc=clamp((v.speed-m.speed)/dt/46,-1.5,1) m.speed=v.speed
        m.acc+=(acc-m.acc)*(1-exp(-dt*4))
        m.push+=(m.acc-m.push)*(1-exp(-dt*(m.acc>m.push and 2 or 2.6)))
        local yaw=v.tumble and v.tumble.look or v.yaw -- R80: while the car rolls the camera keeps its own direction
        m.rate+=(clamp(D.turn(yaw-m.yaw)/dt,-1.6,1.6)*min(1,abs(v.speed)/60)*(v.tumble and 0 or 1)-m.rate)*(1-exp(-dt*3)) m.yaw=yaw
        m.roll=(m.roll or 0)+((v.tumble and 1 or 0)-(m.roll or 0))*(1-exp(-dt*(v.tumble and 4 or 1.6)))
        m.vel+=(vel-m.vel)*(1-exp(-dt*(vel>m.vel and 1.2 or .8)))
        m.look=D.turn(m.look+D.turn(yaw+(v.tumble and 0 or D.turn(v.travel-v.yaw)*.25)-m.look)*(1-exp(-dt*(10-3*min(1,k.look)*min(1,abs(v.speed)/160)-6*m.roll))))
        m.pitch+=(math.atan(v.grade)-m.pitch)*(1-exp(-dt*5))
        m.y=clamp(m.y+(v.y-m.y)*(1-exp(-dt*12)),v.y-1.2,v.y+1.2)
        -- a hit: the picture hangs back for .15 s, then one soft swing (1.4 Hz), no rattling
        local base=V(v.x,m.y,v.z)
        if v.serial>m.serial then
            local f=v.hit and v.hit.force or .3
            if f>.12 then
                m.hold=.15*min(1,k.kick*1.4)
                m.kv+=V(clamp((v.hit and v.hit.x or 0),-1,1)*(v.hit and v.hit.side and 7 or 2),-1.6,(v.hit and v.hit.f or 1)>0 and -9 or 7)*f*k.kick
            end
            m.serial=v.serial
        elseif v.serial<m.serial then m.serial=v.serial end
        if m.hold>0 then m.hold-=dt if m.last then m.off+=(m.last-base)*.65 end else m.off*=exp(-dt*6) end
        if m.off.Magnitude>2.6 then m.off=m.off.Unit*2.6 end
        m.last,m.x,m.z=base,v.x,v.z
        m.kv+=(-m.kick*81-m.kv*13.5)*dt m.kick+=m.kv*dt
        m.pulseTo=max(0,m.pulseTo-dt*2.6) m.pulse+=(min(1,m.pulseTo)-m.pulse)*(1-exp(-dt*7))
        local rough=(v.surface=="grass" or v.surface=="dirt") and 2.4 or 1
        local feel=k.feel*vel*rough
        local sway=V(math.noise(m.t*1.5,3.1)*feel,math.noise(m.t*1.9,8.7)*feel,0)
        local aspect=clamp(ui.w/ui.h,.42,2.8)
        local fov=far and 62 or clamp(53+max(0,1.14-aspect)*45,52,84)
        fov=min(90,fov+(far and .5 or 1)*k.fov*m.vel^1.5+k.pulse*m.pulse)
        local width=({.299,.25,.216})[G.distance]
        local range=far and 33.2-2*k.drop*m.vel or 7.72+7.34/(2*aspect*math.tan(math.rad(fov*.5))*width)
        range=max(15.2,range+k.push*m.push)+7*m.roll
        local extra=((spec.name=="GELANDE" or spec.name=="VAN" or spec.name=="BOX") and 1.65 or 0)+(spec.name=="NORD" and .47 or 0)
        local height=(far and 12.7 or 5.84-1.05*k.drop*m.vel)+extra+2.4*m.roll
        local frame=C(base+m.off)*A(0,-m.look,0)*A(m.pitch,0,0)
        local at=V(-m.rate*.7*k.look,height,range)+m.kick+sway
        local to=V(m.rate*4.2*k.look,1.08+.7*k.drop*m.vel,-31)+sway
        -- Look around a stable pivot instead of translating through the car at 180 degrees.
        -- Keep a parked view; on the road gently return after a brief pause.
        if o.sx~=0 or o.sy~=0 then orbitDelta(o.sx*2.35*dt,o.sy*1.35*dt) end
        if not o.drag and o.sx==0 and o.sy==0 and abs(v.speed)>3 then o.hold=max(0,o.hold-dt) end
        if o.hold<=0 then
            o.goalYaw=D.turn(o.goalYaw*(exp(-dt*2.8))) o.goalPitch*=exp(-dt*2.8)
        end
        if o.hold>0 or o.w>.001 then
            local ease=1-exp(-dt*16)
            o.yaw=D.turn(o.yaw+D.turn(o.goalYaw-o.yaw)*ease)
            o.pitch+=(o.goalPitch-o.pitch)*ease
            o.w+=((o.hold>0 and 1 or 0)-o.w)*(1-exp(-dt*(o.hold>0 and 13 or 1.8)))
            local pivot=V(0,2.1,0)
            local r=(at-pivot).Magnitude
            local tilt=clamp(math.atan2(at.Y-pivot.Y,max(.1,at.Z))+o.pitch,-.035,1.12)
            local flat=r*cos(tilt)
            at=V(sin(o.yaw)*flat+at.X*(1-o.w),max(1.7,pivot.Y+r*sin(tilt)),cos(o.yaw)*flat)
            to=to:Lerp(pivot,o.w)
        end
        -- the first look at one's own car: from the headlamps round to the driver's place, ends exactly in the normal view
        local s=M.sweepAt
        if s then
            s.t+=dt*((abs(v.speed)>5 or c.busy and c.busy()) and 4 or 1)
            local e=clamp(s.t/s.len,0,1) e=e*e*e*(e*(6*e-15)+10)
            if s.t>=s.len then M.sweepAt=nil end
            local a=2.55*(1-e)*s.side
            local r,h=19+(at.Z-19)*e,2.5+(at.Y-2.5)*e
            at=V(sin(a)*r+at.X*e,h,cos(a)*r)
            to=V(0,1.7,0):Lerp(to,e*e)
            fov=(ui.w<ui.h and 58 or 40)+(fov-(ui.w<ui.h and 58 or 40))*e
        end
        return frame*at,frame*to,fov
    end
    function M.sweep(len) if (G.motion or 1)>0 then M.sweepAt={t=0,len=len or 3.2,side=math.random()<.5 and -1 or 1} end end
    -- ---------- at the edges of the screen
    local gui=Instance.new("ScreenGui") gui.Name="NYDSpeed" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=0 gui.Enabled=false
    local edges={}
    for i,e in ipairs({{0,0,.24,1,0},{.76,0,.24,1,180},{0,0,1,.2,90},{0,.78,1,.22,270}}) do
        local f=Instance.new("Frame") f.Name="Edge" f.BorderSizePixel=0 f.BackgroundColor3=Color3.new() f.Position=UDim2.fromScale(e[1],e[2]) f.Size=UDim2.fromScale(e[3],e[4]) f.BackgroundTransparency=1
        local g=Instance.new("UIGradient") g.Rotation=e[5] g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.45,.62),NumberSequenceKeypoint.new(1,1)}) g.Parent=f
        f.Parent=gui edges[i]=f
    end
    -- R58: the smear of the big games. Roblox cannot blur the edges of a picture, so it is done in two ways that do not tire the
    -- eye: the lens is focused on the car, whatever rushes past nearer than the car (asphalt, posts, parked cars: all of
    -- it at the sides and at the bottom) melts away, and long soft veils in the colour of the light flow outwards at the
    -- very edges. The car and the road ahead stay sharp and nothing flickers.
    local lens=c.lens
    local haze=0
    local function focus(dt,on,vel,car)
        if not lens then return end
        if c.photo and c.photo() then haze=-1 return end
        local want=on and (level().smear or 0)*clamp((vel-.22)/.6,0,1)^1.3 or 0
        if haze<0 then haze=0 end
        haze+=(want-haze)*(1-exp(-dt*1.8))
        local live=haze>.03 and (G.quality or 2)>=2
        if live then
            lens.FocusDistance=100 lens.InFocusRadius=92.4 -- sharp from the tail of the car to two hundred studs ahead
            lens.NearIntensity=.8*haze lens.FarIntensity=.10*haze
            if not M.lensOn then M.lensOn=true lens.Enabled=true end
        elseif M.lensOn then M.lensOn=nil c.lensBack() end
    end
    local lines={}
    gui.Parent=player:WaitForChild("PlayerGui")
    local shade=0
    local function screen(dt,on,vel)
        local k=level()
        local want=on and k.vig*clamp((vel-.25)/.6,0,1) or 0
        shade+=(want-shade)*(1-exp(-dt*2.2))
        local show=shade>.006
        if gui.Enabled~=show then gui.Enabled=show end
        if not show then return end
        if abs(shade-(M.shade or 0))>.004 then M.shade=shade for i,f in ipairs(edges) do f.BackgroundTransparency=1-shade*(i<3 and 1 or .75) end end
        local power=clamp((vel-.58)/.34,0,1)*k.lines*(on and 1 or 0)
        local n=power>.02 and ({8,12,16,20})[G.quality or 2] or 0
        for i=#lines,n+1,-1 do lines[i].f:Destroy() lines[i]=nil end
        local tone=G.lightsOn and Color3.fromRGB(255,214,168) or Color3.fromRGB(232,238,244)
        for i=1,n do
            local l=lines[i]
            if not l then
                local f=Instance.new("Frame") f.Name="Air" f.BorderSizePixel=0 f.AnchorPoint=Vector2.new(.5,.5) f.BackgroundColor3=Color3.fromRGB(236,242,250) f.BackgroundTransparency=1
                local g=Instance.new("UIGradient") g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.35,.62),NumberSequenceKeypoint.new(.72,.3),NumberSequenceKeypoint.new(1,1)}) g.Parent=f
                f.Parent=gui
                l={f=f,p=(i*.618)%1,a=i*2.399,s=.8+(i*.37)%.5} lines[i]=l
            end
            l.p+=dt*l.s*(.75+.9*vel)
            if l.p>=1 then l.p-=1 l.a+=2.399+l.s end
            -- only outside an ellipse of two thirds of the screen
            local r=.40+.26*l.p
            local x,y=cos(l.a),sin(l.a)
            l.f.Position=UDim2.fromScale(.5+x*r,.5+y*r)
            local fat=i%3==0 -- every third is a broad soft veil, the others are thin
            l.f.Size=UDim2.fromOffset(ui.w*((fat and .16 or .09)+.12*l.p),max(1,ui.h*(fat and .011+.02*l.p or .0022+.002*l.p)))
            l.f.Rotation=math.deg(math.atan2(y*ui.h,x*ui.w))
            if l.tone~=tone then l.tone=tone l.f.BackgroundColor3=tone end
            l.f.BackgroundTransparency=1-(fat and .085 or .2)*power*min(1,l.p*3)*min(1,(1-l.p)*3)
        end
    end
    -- ---------- in the world behind the car
    local trails
    local litter={}
    local function light(on,cf,dims)
        if on and not trails then
            trails={}
            for q=-1,1,2 do
                local h=G.part(workspace,C(),V(.1,.1,.1),0xFF2A1C,Enum.Material.SmoothPlastic,nil,1) h.CanCollide=false h.CanQuery=false h.CanTouch=false h.CastShadow=false
                local a,b=Instance.new("Attachment"),Instance.new("Attachment") a.Position=V(-.5,0,0) b.Position=V(.5,0,0) a.Parent=h b.Parent=h
                local t=Instance.new("Trail") t.Attachment0=a t.Attachment1=b t.FaceCamera=false t.LightEmission=1 t.LightInfluence=0 t.Lifetime=.22 t.MinLength=.05
                t.Color=ColorSequence.new(G.color(0xFF3322),G.color(0xB0102A)) t.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.68),NumberSequenceKeypoint.new(1,1)}) t.WidthScale=NumberSequence.new(1,.35) t.Parent=h
                trails[#trails+1]={h=h,t=t,q=q}
            end
        end
        for _,t in ipairs(trails or {}) do
            if t.on~=on then t.on=on t.t.Enabled=on end
            if on then t.h.CFrame=cf*C(t.q*dims.width*.36,dims.height*.55,dims.rear*.99) end
        end
    end
    local LEAF={0xC98A3A,0xA8632B,0xD9B24A,0x7C8B3F,0x8E4A2A}
    local function park(x,z) for _,g in ipairs(R.greens or {}) do if x-R.origin>g[1]-26 and x-R.origin<g[3]+26 and z>g[2]-26 and z<g[4]+26 then return true end end return false end
    local nextLeaf,parkAt,inPark=0,0,false
    local function leaves(dt,on,v,cf,dims)
        local n=on and ({0,5,8,11})[G.quality or 2] or 0
        if on and m and m.t>parkAt then parkAt=m.t+.6 inPark=park(v.x,v.z) elseif m and m.t<parkAt-1 then parkAt=0 end
        nextLeaf-=dt
        for i=1,max(n,#litter) do
            local l=litter[i]
            if not l and i<=n then
                local p=G.part(workspace,C(0,-90,0),V(.36,.03,.25),0xC98A3A,Enum.Material.SmoothPlastic) p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Transparency=1
                l={p=p,life=0} litter[i]=l
            end
            if l and l.life>0 then
                l.life-=dt
                local w=V(sin(l.life*7+i)*5,0,cos(l.life*5.3+i)*5)
                l.v+=(w-l.v*V(1.3,1.6,1.3)+V(0,-7,0))*dt
                l.at+=l.v*dt
                if l.at.Y<l.floor then l.at=V(l.at.X,l.floor,l.at.Z) l.v*=V(.6,-.2,.6) end
                l.p.CFrame=C(l.at)*A(l.life*6+i,l.life*4,i)
                l.p.Transparency=l.life<.5 and 1-l.life*2 or 0
                if l.life<=0 then l.p.Transparency=1 l.p.CFrame=C(0,-90,0) end
            elseif l and i<=n and nextLeaf<=0 and dims then
                nextLeaf=inPark and .1 or .55
                local paper=not inPark and math.random()<.5
                l.p.Color=paper and Color3.fromRGB(226,222,212) or G.color(LEAF[math.random(#LEAF)])
                l.p.Size=paper and V(.62,.03,.44) or V(.36,.03,.25)
                l.at=(cf*C((math.random()-.5)*dims.width*1.5,.25,dims.rear+.6)).Position l.floor=v.y+.1
                local fwd=cf.LookVector*v.speed
                l.v=fwd*(.22+math.random()*.2)+V((math.random()-.5)*14,8+math.random()*7,(math.random()-.5)*14)
                l.life=1.5+math.random()*.7
            end
        end
    end
    local function wheels(rig,on,v,vel)
        if not rig or not rig.smoke then return end
        local wet=G.wet
        if not rig.spray and on and (wet or v.surface=="grass" or v.surface=="dirt") then
            rig.spray={}
            for _,s in ipairs(rig.smoke) do
                if s.Parent then
                    local e=Instance.new("ParticleEmitter") e.Name="Spray" e.Texture="rbxasset://textures/particles/smoke_main.dds" e.Rate=0
                    e.Lifetime=NumberRange.new(.35,.7) e.Speed=NumberRange.new(5,11) e.SpreadAngle=Vector2.new(24,24) e.EmissionDirection=Enum.NormalId.Back e.Acceleration=V(0,3,0)
                    e.Size=NumberSequence.new(.7,3.8) e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.78),NumberSequenceKeypoint.new(1,1)}) e.LightInfluence=1 e.Parent=s.Parent
                    rig.spray[#rig.spray+1]=e
                end
            end
        end
        if rig.spray then
            local loose=v.surface=="grass" or v.surface=="dirt"
            local rate=on and vel>.12 and (loose and 26 or G.wet and 34 or wet and 9 or 0)*min(1,vel*1.8)*(({0,.6,1,1.3})[G.quality or 2]) or 0
            rate=math.floor(rate)
            if rig.sprayRate~=rate or rig.sprayLoose~=loose then
                rig.sprayRate,rig.sprayLoose=rate,loose
                for _,e in ipairs(rig.spray) do e.Rate=rate e.Color=ColorSequence.new(loose and Color3.fromRGB(170,150,122) or Color3.fromRGB(206,214,222)) end
            end
        end
        -- R58: flames come only with a shot that is heard (Mix: pops)
    end
    -- ---------- near misses: a breath of air and a slow widening, never at the calm level
    local whoosh
    function M.near()
        if m then m.pulseTo=1.25 end
        if c.mix.muted then return end
        if not whoosh then
            whoosh=Instance.new("Sound") whoosh.Name="Near miss" whoosh.SoundId="rbxassetid://9114373678" whoosh.Volume=.34 whoosh.Parent=game:GetService("SoundService") -- Pro Sound Effects, checked to load
        end
        whoosh.PlaybackSpeed=.92+math.random()*.2 whoosh.TimePosition=0 whoosh:Play()
    end
    -- on: the player drives and looks at the car from outside
    function M.tick(dt,on,v,rig,cf)
        local vel=min(1,abs(v.speed)/245)
        local fx=on and G.effects
        local dims=rig and rig.skin and rig.skin.meta and rig.skin.meta.dims
        screen(dt,fx and not M.sweepAt,vel)
        focus(dt,fx and not M.sweepAt or false,vel)
        local shine=fx and (G.motion or 1)==2 and G.lightsOn and vel>.28 and (G.quality or 2)>=2 and dims~=nil and cf~=nil or false
        if shine or trails then light(shine,cf,dims) end
        leaves(dt,fx and vel>.24 and v.serial==0 and cf~=nil or false,v,cf,dims)
        wheels(rig,fx,v,vel)
    end
    return M
end
return Motion
