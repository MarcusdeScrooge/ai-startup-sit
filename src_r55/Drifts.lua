-- R167. Snowdrifts: what the ploughs of New York leave along the kerbs in the winter weeks. A car runs through one in a cloud of snow and loses a little speed, the drift
-- lies flat for a while; snowmen stand in the park, at the plaza and in front yards, and they do not survive a bumper either. Everything here lives on the device of the player.
local D={ASSET={"r167_snow",78656094420656}}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local abs,floor,pi,min,max,clamp=math.abs,math.floor,math.pi,math.min,math.max,math.clamp
-- length along the kerb, height, width; the road is on +z of the model
D.SIZE={a={19,2.3,4.6},b={13,1.8,4.3},c={8,1.4,3.8},man={2.6,7,2.6}}
D.REST=80 -- seconds until a flattened one is whole again
D.MEN={{-905,-318},{-430,-655},{250,-470},{820,-880},{-60,-240},{-256,1052},{-150,1054}}
function D.new(G,R)
    local K={list={},cells={},waiting={},men={},hits=0} local X=R.origin local kit
    local function load()
        if kit then return kit end
        local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local m=shelf and shelf:FindFirstChild(D.ASSET[1]) if not m then return end
        local want=m:GetAttribute("MeshParts") local n,ref=0,nil
        for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") then n+=1 if p.Name=="REF" then ref=p end end end
        if not ref or type(want)~="number" or n<want then return end
        local k=.2/ref.Size.X local inv=ref.CFrame:Inverse() local turn=A(0,pi,0) local t={}
        for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") and p~=ref then local r=inv*p.CFrame local c=p:Clone()
            c.Anchored=true c.CanCollide=false c.CanTouch=false c.CanQuery=false c.CastShadow=false c.Material=Enum.Material.SmoothPlastic c.Color=Color3.new(1,1,1) c.Size=p.Size*k t[p.Name]={part=c,cf=turn*C(r.Position*k)*r.Rotation} end end
        kit=t K.kit=t return t
    end
    local function key(x,z) return floor(x/120)*4096+floor(z/120) end
    local function stand(m,kind,f,s)
        local e=kit[kind] if not e then return end
        local p=e.part:Clone() p.Name="Drift" local r=e.cf p.Size=V(p.Size.X*s.X,p.Size.Y*s.Y,p.Size.Z*s.Z) p.CFrame=f*C(r.Position*s)*r.Rotation p.Parent=m G.count=(G.count or 0)+1
        local q={p=p,f=f,kind=kind,s=s,size=p.Size,cf=p.CFrame,L=D.SIZE[kind][1]*s.X/2,W=D.SIZE[kind][3]*s.Z/2} K.list[#K.list+1]=q
        local x,z=f.Position.X-X,f.Position.Z local c=K.cells[key(x,z)] if not c then c={} K.cells[key(x,z)]=c end c[#c+1]=q return q
    end
    -- f: a place on the pavement, x along the kerb, +z towards the road; n: any number, it varies the shape
    function K.put(m,kind,f,n)
        local a=(n*7.31)%1 local b=(n*3.77)%1 local s=V(.86+.3*a,.72+.56*b,.85+.25*((n*5.13)%1)) if b>.5 then f=f*A(0,(a-.5)*.10,0) end
        if load() then stand(m,kind,f,s) else K.waiting[#K.waiting+1]={m,kind,f,s} end
    end
    -- both kerbs of a stretch of street, like Kerb.line: drifts round the trees, free in front of doors, gates and crossings
    function K.line(m,t,h,curb,q,clear,noise)
        local STEP=85/6 local kerb=G.kerb
        for _,side in ipairs({1,-1}) do for base=-h/2+42-85,h/2-42+.1,85 do for s=1,5 do
            local z=base+s*STEP
            if abs(z)<h/2-9 and (s==2 or s==4 or q>=3 and s==1) then
                local at=t*C(side*(curb+1.5),.12,z) local p=at.Position local n=noise(p.X,p.Z,s+20)
                if n>(q>=3 and .12 or q==2 and .24 or .46) then
                    local kind=s==1 and "c" or n>.68 and "a" or "b" local half=D.SIZE[kind][1]/2+1.5 local ok=true
                    for _,d in ipairs({-half,-half/2,0,half/2,half}) do local o=(t*C(side*(curb+2.3),.16,z+d)).Position if not kerb or not kerb.paved(o) or kerb.kept(o) or not clear(o,1.2) then ok=false break end end
                    if ok then K.put(m,kind,at*A(0,-side*pi/2,0),n) end
                end
            end
        end end end
    end
    -- a cloud of snow
    local host,cloud,crumbs
    local function puff(at,power)
        if not host then host=Instance.new("Part") host.Name="NYDPuff" host.Anchored=true host.CanCollide=false host.CanQuery=false host.CanTouch=false host.CastShadow=false host.Transparency=1 host.Size=V(5,1.2,5) host.Parent=workspace
            local function em(t,size,life,speed,drag,g,tr) local e=Instance.new("ParticleEmitter") e.Texture=t e.Rate=0 e.Size=size e.Lifetime=life e.Speed=speed e.Drag=drag e.Acceleration=V(0,g,0) e.Transparency=tr e.SpreadAngle=Vector2.new(70,70) e.EmissionDirection=Enum.NormalId.Top e.Rotation=NumberRange.new(0,360) e.RotSpeed=NumberRange.new(-60,60) e.LightInfluence=1 e.Color=ColorSequence.new(Color3.fromRGB(244,248,255)) e.Parent=host return e end
            local N,P=NumberSequence.new,NumberSequenceKeypoint.new
            cloud=em("rbxasset://textures/particles/smoke_main.dds",N({P(0,1.6),P(.4,5),P(1,8)}),NumberRange.new(.7,1.3),NumberRange.new(8,20),3.2,-5,N({P(0,.45),P(.35,.62),P(1,1)}))
            crumbs=em("rbxassetid://112322268855262",N({P(0,.5),P(1,.25)}),NumberRange.new(.6,1.2),NumberRange.new(16,34),.6,-52,N({P(0,0),P(.8,.1),P(1,1)})) end
        host.CFrame=C(at) cloud:Emit(floor((G.quality or 2)*4*power)) crumbs:Emit(floor((G.quality or 2)*9*power))
    end K.puff=puff
    local thump
    local function sound(at,power) if G.muted then return end if not thump then thump=Instance.new("Sound") thump.Name="Snow" thump.SoundId="rbxassetid://86232469908143" thump.Volume=.5 thump.RollOffMaxDistance=90 thump.Parent=host end thump.PlaybackSpeed=.8+.3*math.random() thump.Volume=clamp(.25+.4*power,0,.7) thump:Play() end
    local function flat(q,at,power)
        q.down=os.clock()+D.REST K.hits+=1 puff(at+V(0,1.2,0),power) sound(at,power)
        if q.kind=="man" then q.p.Transparency=1 return end
        q.p.Size=V(q.size.X,q.size.Y*.30,q.size.Z*1.08) q.p.CFrame=q.cf*C(0,-q.size.Y*.35+.06,0)
    end
    -- snowmen: only where nothing else stands
    local function men(at)
        for i,m in ipairs(K.places) do local x,z=m[1]+X,m[2] local d=(x-at.X)^2+(z-at.Z)^2
            if d<260^2 and not K.men[i] and load() then local y=workspace:Raycast(V(x,at.Y+30,z),V(0,-60,0)) local free=y and #workspace:GetPartBoundsInBox(C(x,y.Position.Y+4,z),V(4,4,4))==0
                K.men[i]=free and stand(workspace,"man",C(x,y.Position.Y-.05,z)*A(0,(i*2.3)%6.28,0),V(1,1,1)) or false
            elseif d>420^2 and K.men[i]~=nil then local q=K.men[i] K.men[i]=nil if q and q.p then q.p:Destroy() end end end
    end
    K.places={} for _,m in ipairs(D.MEN) do K.places[#K.places+1]=m end
    do local P=R.land and nil local ok,H=pcall(function() return require(script.Parent:WaitForChild("Hamptons")) end) if ok and H.spot then for _,q in ipairs({{700,1,58},{1640,-1,54},{2660,1,60}}) do local x,z=H.spot(q[1],q[2],q[3]) if H.free(x,z) then K.places[#K.places+1]={x,z} end end end end
    local nextMen,slow=0,0
    -- pos: the eye of the player (car or person); v: his car when he drives it
    function K.step(pos,v)
        if not kit and not load() then return end
        if #K.waiting>0 then local l=K.waiting K.waiting={} task.spawn(function() for i,w in ipairs(l) do if w[1].Parent then stand(w[1],w[2],w[3],w[4]) end if i%12==0 then task.wait() end end end) end
        local now=os.clock() if now>nextMen then nextMen=now+1.1 men(pos) end
        local x,z=pos.X-X,pos.Z local fast=v and abs(v.speed or 0) or 0
        if now>slow or fast>6 then slow=now+.5
            for i=-1,1 do for j=-1,1 do local c=K.cells[key(x+i*120,z+j*120)] if c then for n=#c,1,-1 do local q=c[n]
                if not q.p.Parent then table.remove(c,n)
                elseif q.down then if now>q.down and (q.f.Position-pos).Magnitude>70 then q.down=nil q.p.Transparency=0 q.p.Size=q.size q.p.CFrame=q.cf end
                elseif fast>6 and abs(pos.Y-q.f.Position.Y)<9 then local o=q.f:PointToObjectSpace(pos) if abs(o.X)<q.L+4.5 and abs(o.Z)<q.W+2.6 then flat(q,q.f*V(clamp(o.X,-q.L,q.L),0,0),clamp(fast/70,.35,1.3)) if v then v.speed*=.965 end end end
            end end end end
        end
    end
    return K
end
return D
