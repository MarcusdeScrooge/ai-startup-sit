-- R175. WATER IN THE POOLS. The owner: a pool in a house is only a picture. The rooms of tools/rooms have a real basin now (or at least a surface): a sheet of water
-- with running glints, the net of light that wanders over the tiles, hot tubs that bubble, and one swims: the body lies in the water, a jump or a step against the rim lifts
-- it out. An aquarium has fish that swim. Module Rooms leaves a mark (tag NYDPool) wherever it puts such a model, here the water comes on the device that is near.
local Pools={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M,N=Enum.Material,Enum.NormalId
local pi,sin,cos,abs,min,max,floor,clamp=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.clamp
Pools.CAUSTIC,Pools.RIPPLE,Pools.FISH=123220050659978,90723013663262,122896535322368
Pools.TAG="NYDPool"
-- models whose water is painted (kind paint: only the light moves over it) and round tubs (kind tub); c: middle of the surface, s: width and depth
Pools.MORE={
    house_isle2={{c={-6,-.14,-56.6},s={62,15},kind="paint"},{c={39,1.34,-38},s={8.6,8.6},kind="tub"}},
    house_cedar2={{c={-4,-.64,-43.4},s={40,10},kind="paint"}},
    house_azur2={{c={-8,.1,-39},s={44,12},kind="paint"}},
    house_dunehouse={{c={-30,15.72,-20},s={9,9},kind="tub"}},
    house_ridge={{c={-16,29.44,-4},s={5.8,5.8},kind="tub"}},
    house_alden={{c={-20,29.32,-13},s={8.8,8.8},kind="tub"}},
    house_larkin={{c={-20,29.32,-13},s={8.8,8.8},kind="tub"}},
}
-- every water of a model: {c,s,h: depth,kind}; d: its row in Rooms.DATA
function Pools.of(name,d)
    local t={} local m=d and d.marks
    if m and m.pool and m.poolsize then local p,s=m.pool,m.poolsize t[1]={c={p[1],p[2]+s[2]/2,p[3]},s={s[1],s[3]},h=s[2],kind="water",turn=p[4] or 0} end
    if m and m.tank and m.tanksize then local p,s=m.tank,m.tanksize t[#t+1]={c={p[1],p[2],p[3]},s={s[1],s[3]},h=s[2],kind="tank",turn=p[4] or 0} end
    for _,q in ipairs(Pools.MORE[name] or {}) do t[#t+1]={c=q.c,s=q.s,h=q.h or .1,kind=q.kind,turn=q.turn or 0} end
    return t
end
-- called by module Rooms when the model stands at cf
function Pools.mark(model,name,cf,d)
    for _,q in ipairs(Pools.of(name,d)) do
        local p=Instance.new("Part") p.Name="PoolAt" p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Size=V(.2,.2,.2) p.CFrame=cf*C(q.c[1],q.c[2],q.c[3])*A(0,q.turn,0)
        p:SetAttribute("W",q.s[1]) p:SetAttribute("D",q.s[2]) p:SetAttribute("H",q.h) p:SetAttribute("Kind",q.kind) p.Parent=model game:GetService("CollectionService"):AddTag(p,Pools.TAG)
    end
end
-- ===================================================================== on the device
-- c: G,player,street,character(),sound(id,volume,rate)
function Pools.client(c)
    local G,player,street=c.G,c.player,c.street local K={list={},errors=0} local tags=game:GetService("CollectionService")
    local function id(n) return "rbxassetid://"..string.format("%.0f",n) end
    local function part(parent,cf,size,o) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth p.Size=size p.CFrame=cf p.Transparency=1 for k,v in pairs(o or {}) do p[k]=v end p.Parent=parent return p end
    local function sheet(p,pic,studs,alpha) local t=Instance.new("Texture") t.Face=N.Top t.Texture=id(pic) t.StudsPerTileU=studs t.StudsPerTileV=studs t.Transparency=alpha t.Parent=p return t end
    local function swimmable(e) return e.kind=="water" and e.h>=1.1 end
    local function fill(e)
        local f=Instance.new("Folder") f.Name="Water" e.f=f local at,w,d=e.at,e.w,e.d
        if e.kind=="tank" then
            e.fish,e.bubbles,e.faces={},{},{} local rnd=Random.new(7)
            for i=1,11 do local big=i<=4 e.fish[i]={k=(i-1)%8,x=rnd:NextNumber(.1,.9),y=rnd:NextNumber(.12,.66),v=rnd:NextNumber(.035,.075)*(big and .8 or 1.25),dir=rnd:NextInteger(0,1)*2-1,size=big and rnd:NextNumber(.17,.22) or rnd:NextNumber(.08,.12),p=rnd:NextNumber(0,6)} end
            for i=1,12 do e.bubbles[i]={x=rnd:NextNumber(.06,.94),y=rnd:NextNumber(),v=rnd:NextNumber(.08,.2),s=rnd:NextNumber(.006,.016)} end
            for _,s in ipairs({1,-1}) do
                local p=part(f,at*C(0,0,s*(d/2+.05))*A(0,s>0 and pi or 0,0),V(w,e.h,.04)) local g=Instance.new("SurfaceGui") g.Face=N.Front g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=34 g.LightInfluence=0 g.Brightness=1.1 g.MaxDistance=170 g.ClipsDescendants=true g.Parent=p
                local r={m=s,fish={},bubbles={}} e.faces[#e.faces+1]=r
                for i,q in ipairs(e.bubbles) do local b=Instance.new("Frame") b.BackgroundColor3=Color3.fromRGB(226,250,255) b.BackgroundTransparency=.45 b.BorderSizePixel=0 b.AnchorPoint=Vector2.new(.5,.5) b.Size=UDim2.fromScale(q.s,q.s) b.SizeConstraint=Enum.SizeConstraint.RelativeXX local u=Instance.new("UICorner") u.CornerRadius=UDim.new(1,0) u.Parent=b b.Parent=g r.bubbles[i]=b end
                for i,q in ipairs(e.fish) do local l=Instance.new("ImageLabel") l.BackgroundTransparency=1 l.Image=id(Pools.FISH) l.AnchorPoint=Vector2.new(.5,.5) l.ImageRectSize=Vector2.new(256,128) l.ImageRectOffset=Vector2.new(q.k%2*256,floor(q.k/2)*128) l.ZIndex=2+i l.Parent=g r.fish[i]=l end
            end
        else
            local round=e.kind=="tub" local lift=e.kind=="water" and -.05 or .05
            if e.kind=="water" then
                local s=part(f,at*C(0,-.06,0),V(w,.12,d),{Name="PoolWater",Material=M.Glass,Color=Color3.fromRGB(70,196,214),Transparency=.46,Reflectance=.14}) e.top=s
                local b=part(f,at*C(0,-e.h+.05,0),V(w,.06,d)) e.net={sheet(b,Pools.CAUSTIC,12,.3),sheet(b,Pools.CAUSTIC,8.5,.5)}
            end
            local g=part(f,at*C(0,lift,0),V(round and w*.72 or w,.05,round and d*.72 or d)) e.glint={sheet(g,Pools.RIPPLE,11,.3),sheet(g,Pools.RIPPLE,7,.45)}
            if e.kind~="water" then e.net={sheet(g,Pools.CAUSTIC,13,.5),sheet(g,Pools.CAUSTIC,9,.6)} end
            if round then
                local p=Instance.new("ParticleEmitter") p.Texture="rbxasset://textures/particles/smoke_main.dds" p.Rate=5 p.Lifetime=NumberRange.new(2,3.4) p.Speed=NumberRange.new(.8,1.6) p.SpreadAngle=Vector2.new(14,14) p.EmissionDirection=N.Top p.LightInfluence=1 p.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,3.4)}) p.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.25,.86),NumberSequenceKeypoint.new(1,1)}) p.Parent=g
                local b=Instance.new("ParticleEmitter") b.Texture="rbxasset://textures/particles/sparkles_main.dds" b.Rate=26 b.Lifetime=NumberRange.new(.3,.7) b.Speed=NumberRange.new(.2,.7) b.EmissionDirection=N.Top b.LightInfluence=1 b.Color=ColorSequence.new(Color3.fromRGB(240,252,255)) b.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.1),NumberSequenceKeypoint.new(.5,.34),NumberSequenceKeypoint.new(1,0)}) b.Transparency=NumberSequence.new(.35) b.Parent=g e.foam={p,b}
            end
        end
        f.Parent=e.p.Parent
    end
    local function empty(e) if e.f then e.f:Destroy() e.f,e.top,e.net,e.glint,e.foam,e.faces=nil,nil,nil,nil,nil,nil end end
    local function add(p)
        if not p:IsDescendantOf(workspace) then return end
        for _,e in ipairs(K.list) do if e.p==p or (e.at.Position-p.Position).Magnitude<1.2 then return end end
        K.list[#K.list+1]={p=p,at=p.CFrame,w=p:GetAttribute("W") or 10,d=p:GetAttribute("D") or 10,h=p:GetAttribute("H") or 1,kind=p:GetAttribute("Kind") or "paint"}
    end
    local function drop(p) for i,e in ipairs(K.list) do if e.p==p then empty(e) table.remove(K.list,i) if K.now==e then K.leave() end return end end end
    tags:GetInstanceAddedSignal(Pools.TAG):Connect(function(p) task.defer(add,p) end) tags:GetInstanceRemovedSignal(Pools.TAG):Connect(drop) for _,p in ipairs(tags:GetTagged(Pools.TAG)) do add(p) end
    -- ---------- to swim
    local OFF={} for _,n in ipairs({"Running","RunningNoPhysics","Climbing","FallingDown","Ragdoll","GettingUp","Jumping","Freefall","Landed","Flying","StrafingNoPhysics"}) do OFF[#OFF+1]=Enum.HumanoidStateType[n] end
    local swim
    function K.leave(hop) -- hop: Vector3, where he stands afterwards
        if not swim then K.now=nil return end local s=swim swim=nil K.now=nil K.restAt=os.clock()+.5 if s.force then s.force:Destroy() end
        for st,was in pairs(s.was) do pcall(function() s.hum:SetStateEnabled(st,was) end) end
        if s.root.Parent then if hop then s.root.CFrame=C(hop)*s.root.CFrame.Rotation s.root.AssemblyLinearVelocity=V(0,-2,0) pcall(function() s.hum:ChangeState(Enum.HumanoidStateType.Landed) end) else pcall(function() s.hum:ChangeState(Enum.HumanoidStateType.Freefall) end) end end
    end
    function K.enter(e,hum,root)
        local s={e=e,hum=hum,root=root,was={}} for _,st in ipairs(OFF) do local ok,on=pcall(function() return hum:GetStateEnabled(st) end) if ok then s.was[st]=on pcall(function() hum:SetStateEnabled(st,false) end) end end
        local a=root:FindFirstChild("RootAttachment") or root:FindFirstChild("RootRigAttachment") if a then local f=Instance.new("VectorForce") f.Name="NYDFloat" f.Attachment0=a f.RelativeTo=Enum.ActuatorRelativeTo.World f.ApplyAtCenterOfMass=true f.Force=V(0,root.AssemblyMass*workspace.Gravity,0) f.Parent=root s.force=f end
        swim=s K.now=e pcall(function() hum:ChangeState(Enum.HumanoidStateType.Swimming) end) if c.sound then pcall(c.sound,"rbxasset://sounds/impact_water.mp3",.5,1.1) end
    end
    function K.swimming() return swim~=nil end
    local function out(dir) -- over the nearest rim in this direction; only where there is room to stand
        local e,root=swim.e,swim.root local l=e.at:PointToObjectSpace(root.Position) local d=e.at:VectorToObjectSpace(dir) local best
        for _,q in ipairs({{d.X>0 and 1 or -1,0,e.w/2},{0,d.Z>0 and 1 or -1,e.d/2}}) do
            local along=q[1]~=0 and d.X*q[1] or d.Z*q[2] local left=q[3]-(q[1]~=0 and l.X*q[1] or l.Z*q[2]) if along>.35 and left<2.6 and (not best or left<best[2]) then best={q,left} end end
        if not best then return false end local q=best[1] local stand=V(q[1]~=0 and q[1]*(q[3]+1.1) or l.X,3.25,q[2]~=0 and q[2]*(q[3]+1.1) or l.Z) local at=e.at*stand
        local rp=RaycastParams.new() rp.FilterDescendantsInstances={player.Character} rp.RespectCanCollide=true local from=e.at*V(l.X,3.25,l.Z) local hit=workspace:Raycast(from,at-from+(at-from).Unit*.6,rp) if hit then return false end
        K.leave(at) return true
    end
    K.out=out
    local function water(dt)
        local root,hum do local ch=player.Character root=ch and ch:FindFirstChild("HumanoidRootPart") hum=ch and ch:FindFirstChildOfClass("Humanoid") end
        if swim and (swim.root~=root or not hum or hum.Health<=0 or not street.on or hum.Sit) then K.leave() end
        if not root or not hum then return end
        if not swim then
            if not street.on or hum.Sit or hum.Health<=0 or root.Anchored or os.clock()<(K.restAt or 0) then return end
            for _,e in ipairs(K.list) do if swimmable(e) then local l=e.at:PointToObjectSpace(root.Position) if abs(l.X)<e.w/2-.35 and abs(l.Z)<e.d/2-.35 and l.Y<2.2 and l.Y>-e.h-1 then K.enter(e,hum,root) break end end end
            return
        end
        local e=swim.e local l=e.at:PointToObjectSpace(root.Position)
        if abs(l.X)>e.w/2+1 or abs(l.Z)>e.d/2+1 or l.Y>5 or l.Y<-e.h-3 then K.leave() return end
        local deep=max(-.5,-e.h+1.05) local y=e.at.Position.Y+deep+.06*sin(os.clock()*1.8) local v=root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity=V(v.X,clamp((y-root.Position.Y)*8,-16,16),v.Z) if hum:GetState()~=Enum.HumanoidStateType.Swimming then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Swimming) end) end
        local go=hum.MoveDirection if go.Magnitude>.4 then swim.push=(swim.push or 0)+dt if swim.push>.35 and out(go.Unit) then return end else swim.push=0 end
    end
    local hopping=game:GetService("UserInputService").JumpRequest if hopping then hopping:Connect(function() if swim then local go=swim.hum.MoveDirection if go.Magnitude<.2 then go=swim.root.CFrame.LookVector*V(1,0,1) end if go.Magnitude>.05 and out(go.Unit) then return end for _,q in ipairs({V(1,0,0),V(-1,0,0),V(0,0,1),V(0,0,-1)}) do if swim and out(swim.e.at:VectorToWorldSpace(q)) then return end end end end) end
    -- ---------- every frame
    local frame=0 local REACH={90,170,240,320}
    function K.tick(eye,dt)
        frame+=1 water(dt) local q=G.quality or 2 local t=os.clock()
        for i,e in ipairs(K.list) do
            if (frame+i)%14==0 then local d=(eye-e.at.Position).Magnitude-max(e.w,e.d)/2 e.near=d local on=d<REACH[q]+(e.f and 30 or 0) if on~=(e.f~=nil) then if on then fill(e) else empty(e) end end if e.foam then for _,p in ipairs(e.foam) do p.Enabled=d<90 and q>=2 end end end
            if e.f and (e.near or 999)<(q>=3 and 150 or 90) and (q>=2 or frame%2==0) then
                if e.glint then local a,b=e.glint[1],e.glint[2] a.OffsetStudsU,a.OffsetStudsV=t*.95%11,t*.5%11 b.OffsetStudsU,b.OffsetStudsV=-t*.6%7,t*.85%7
                    a,b=e.net[1],e.net[2] a.OffsetStudsU,a.OffsetStudsV=t*.42%a.StudsPerTileU,-t*.3%a.StudsPerTileU b.OffsetStudsU,b.OffsetStudsV=-t*.33%b.StudsPerTileU,t*.47%b.StudsPerTileU local k=e.kind=="water" and 0 or .22 a.Transparency=.28+k+.13*sin(t*1.7) b.Transparency=.44+k+.13*sin(t*1.3+2)
                elseif e.faces then
                    for _,f in ipairs(e.fish) do f.x+=f.dir*f.v*dt*(1+.5*sin(t*.7+f.p)) if f.x>1+f.size*.2 then f.dir=-1 elseif f.x<-f.size*.2 then f.dir=1 end f.y_=f.y+.035*sin(t*.55+f.p)+.012*sin(t*1.9+f.p*2) end
                    for _,b in ipairs(e.bubbles) do b.y-=b.v*dt if b.y<-.03 then b.y=1.02 b.x=math.random()*.88+.06 end end
                    for _,r in ipairs(e.faces) do
                        for j,f in ipairs(e.fish) do local l=r.fish[j] local dir=f.dir*r.m l.Position=UDim2.fromScale(r.m>0 and f.x or 1-f.x,f.y_) local wag=1-.07*(1+sin(t*9*f.v/.05+f.p)) l.Size=UDim2.new(f.size*wag,0,f.size*.5*e.w/e.h,0) l.Rotation=dir*3*sin(t*1.1+f.p) if l:GetAttribute("D")~=dir then l:SetAttribute("D",dir) l.ImageRectSize=Vector2.new(dir>0 and 256 or -256,128) l.ImageRectOffset=Vector2.new(f.k%2*256+(dir>0 and 0 or 256),floor(f.k/2)*128) end end
                        for j,b in ipairs(e.bubbles) do r.bubbles[j].Position=UDim2.fromScale((r.m>0 and b.x or 1-b.x)+.006*sin(t*3+j),b.y) end
                    end
                end
            end
        end
    end
    if not c.still then game:GetService("RunService").Heartbeat:Connect(function(dt) local ok,err=pcall(K.tick,workspace.CurrentCamera.CFrame.Position,min(dt,.1)) if not ok then K.errors+=1 if K.errors<4 then warn("[NYD] pools: "..tostring(err)) end end end) end
    return K
end
return Pools
