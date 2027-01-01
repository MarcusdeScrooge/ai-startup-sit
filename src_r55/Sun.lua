-- R167. The sun one can feel: a warm glow and long rays round the disc, over roofs and through the crowns of the trees, and an eye that closes a little when one looks
-- into it. The engine's own SunRays stay underneath (they are off on weak phones; this glow is two beams and works everywhere). What stands nearer than the glow cuts
-- it by itself; a thin veil close to the eye lets the light spill over edges. Called by module Skies every frame.
local Sun={HALO=94513764053568,RAYS=131306444045187}
local V,C=Vector3.new,CFrame.new
local clamp,max,min,exp=math.clamp,math.max,math.min,math.exp
Sun.FAR=520
-- how strong the day lets it be: height of the sun, clouds, mist, snow in the air
function Sun.power(y,over,mist,snow) return clamp((y+.03)*11,0,1)*(1-.97*clamp(over or 0,0,1))*(1-.25*clamp(mist or 0,0,1))*(1-.35*clamp(snow or 0,0,1)) end
function Sun.colour(y) return Color3.fromRGB(255,166,88):Lerp(Color3.fromRGB(255,214,154),clamp((y-.05)*3.2,0,1)) end
-- how much the eye is dazzled: 1 straight into the sun, 0 from some fifty degrees on
function Sun.facing(look,dir) local d=look:Dot(dir) return clamp((d-.64)/.34,0,1)^1.5 end
function Sun.new(S,G)
    local lighting=game:GetService("Lighting") local K={vis=0,glare=0,at=0,aim=0}
    local host=Instance.new("Part") host.Name="NYDSun" host.Anchored=true host.CanCollide=false host.CanQuery=false host.CanTouch=false host.CastShadow=false host.Transparency=1 host.Size=V(1,1,1) host.CFrame=C(0,-80,0) host.Parent=workspace
    local function beam(id,z) local a,b=Instance.new("Attachment"),Instance.new("Attachment") a.Parent=host b.Parent=host local q=Instance.new("Beam") q.Name="SunGlow"
        q.Attachment0=a q.Attachment1=b q.Texture="rbxassetid://"..string.format("%.0f",id) q.TextureMode=Enum.TextureMode.Stretch q.TextureLength=1 q.TextureSpeed=0 q.LightEmission=1 q.LightInfluence=0 q.FaceCamera=true q.Segments=1 q.CurveSize0=0 q.CurveSize1=0 q.ZOffset=z q.Enabled=false q.Parent=host
        return {q=q,a=a,b=b,t=-1} end
    local halo,rays,veil=beam(Sun.HALO,0),beam(Sun.RAYS,1),beam(Sun.HALO,0) K.beams={halo,rays,veil}
    local walls=RaycastParams.new() walls.FilterType=Enum.RaycastFilterType.Include walls.FilterDescendantsInstances={}
    local function show(s,at,right,size,alpha,bright) -- alpha: how much of it is seen
        if alpha<.012 then if s.q.Enabled then s.q.Enabled=false end return end
        s.a.WorldPosition=at-right*size*.5 s.b.WorldPosition=at+right*size*.5 s.q.Width0=size s.q.Width1=size
        local t=math.floor(clamp(1-alpha,0,1)*80+.5)/80 if t~=s.t then s.t=t s.q.Transparency=NumberSequence.new(t) end s.q.Brightness=bright if not s.q.Enabled then s.q.Enabled=true end
    end
    -- hidden: under a roof, in a shop, in a film without a sky
    function K.step(camera,hidden)
        local now=os.clock() local dt=clamp(now-(K.last or now),0,.1) K.last=now
        local cf=camera.CFrame local eye=cf.Position local dir=lighting:GetSunDirection() K.dir=dir
        local quality=G.quality or 2 local power=(hidden or S.presentation or S.roomOn or S.viewOn or Sun.HALO==0) and 0 or Sun.power(dir.Y,S.over,S.mist,S.snow)
        if now>K.at then K.at=now+.12
            if not K.ready or now>K.ready then K.ready=now+17 local l={} for _,p in ipairs(workspace:GetChildren()) do if p.Name=="PatrolCover" then l[#l+1]=p end end walls.FilterDescendantsInstances=l end
            if power>0 then local n,free=quality>=3 and 5 or 3,0 local r=cf.RightVector for i=1,n do local o=(i-(n+1)/2)*.028 if not workspace:Raycast(eye,(dir+r*o+V(0,(i%2)*.014,0)).Unit*1400,walls) then free+=1 end end K.aim=free/n else K.aim=0 end
        end
        K.vis+=(K.aim-K.vis)*(1-exp(-dt*6))
        local face=Sun.facing(cf.LookVector,dir) local glare=power*K.vis*face K.glare+=(glare-K.glare)*(1-exp(-dt*(glare>K.glare and 5 or 2.4)))
        if power<=.01 or cf.LookVector:Dot(dir)<.05 then for _,s in ipairs(K.beams) do if s.q.Enabled then s.q.Enabled=false end end
        else
            local tone=Sun.colour(dir.Y) if not K.tone or math.abs(K.tone.G-tone.G)+math.abs(K.tone.B-tone.B)>.02 then K.tone=tone for _,s in ipairs(K.beams) do s.q.Color=ColorSequence.new(tone) end end
            local right=cf.RightVector local low=1-clamp((dir.Y-.12)*2.4,0,1) local D=Sun.FAR
            show(halo,eye+dir*D,right,D*(1.35+.35*low),power*(.50+.20*low)*(.55+.45*K.vis),1.5)
            show(rays,eye+dir*D*.985,right,D*(1.75+.45*low),quality>=2 and power*(.26+.20*low)*(.35+.65*K.vis) or 0,1.3)
            show(veil,eye+dir*11,right,11*2.1,K.glare*(.13+.06*low),1)
        end
        local g=math.floor(K.glare*50+.5)/50 if g~=S.glare then S.glare=g if S.again then S.again() end end
    end
    return K
end
return Sun
