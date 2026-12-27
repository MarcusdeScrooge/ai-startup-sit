-- R80: the light of the headlamps. The beams that used to hang in the air are gone (from behind they looked like two bent
-- horns). What a driver really sees at night is the lit road: two soft patches of light per lamp lie on the asphalt before
-- the car, follow its slopes, end at a crest and fade away with the distance. That works on every device. The real lamps
-- (SpotLight) light houses, people and cars, and the glare on a lens is full from the front and gone from behind.
local Lamps={TEXTURE="rbxassetid://110059544742412"}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local clamp,max,min,abs=math.clamp,math.max,math.min,math.abs
local FLAT=A(0,0,math.pi/2) -- a beam is spread along the Y axis of its ends: here it lies across the road
local WARM=Color3.fromRGB(255,243,222)
Lamps.WARM=WARM
-- from and to (studs before the bumper), width at both ends, how far the patch drifts outwards, strength, how it fades
local NEAR={.3,34,4.6,19,0,1.8,.17,{{0,1},{.3,1},{.6,.62},{1,.3}}}
local FAR={5,110,7.5,56,.2,6.8,.19,{{0,1},{.2,1},{.4,.45},{.7,.14},{1,0}}}
local LOOK={5,20,34,62,110} -- where the height of the road is measured
local function fade(power,list)
    local t={}
    for i,q in ipairs(list) do t[i]=NumberSequenceKeypoint.new(q[1],clamp(1-power*q[2],0,1)) end
    return NumberSequence.new(t)
end
local function patch(host,p,segments)
    local a,b=Instance.new("Attachment"),Instance.new("Attachment")
    local q=Instance.new("Beam")
    q.Name="RoadLight" q.Attachment0=a q.Attachment1=b q.Texture=Lamps.TEXTURE q.TextureMode=Enum.TextureMode.Stretch q.TextureLength=1 q.TextureSpeed=0
    q.FaceCamera=false q.LightEmission=1 q.LightInfluence=0 q.CurveSize0=0 q.CurveSize1=0 q.Segments=segments
    q.Width0=p[3] q.Width1=p[4] q.Color=ColorSequence.new(WARM) q.Transparency=fade(p[7],p[8]) q.Enabled=false
    a.Parent=host b.Parent=host q.Parent=host
    return {q=q,a=a,b=b,p=p}
end
-- ---------- the driven car
function Lamps.new(G,R)
    local self={on=false}
    local host,list
    local front,half,color,power=-7.8,2.2,WARM,1
    local dy={0,0,0,0,0}
    local reach=110
    local function build()
        host=Instance.new("Part")
        host.Name="NYDRoadLight" host.Anchored=true host.CanCollide=false host.CanQuery=false host.CanTouch=false host.CastShadow=false
        host.Transparency=1 host.Size=V(.2,.2,.2) host.CFrame=C(0,-300,0)
        list={}
        for i,side in ipairs({-1,1}) do
            local n=(G.quality or 2)>=2 and 16 or 10
            list[i]={side=side,near=patch(host,NEAR,n),far=patch(host,FAR,n)}
        end
        host.Parent=workspace
    end
    function self.fit(dims,lamps,tone)
        front=dims and dims.front or -7.8 half=clamp(lamps and lamps.h and abs(lamps.h[1]) or 2.2,1.2,3.1)
        color=tone or WARM self.color=nil
    end
    local function hide() if self.on then self.on=false for _,l in ipairs(list) do l.near.q.Enabled=false l.far.q.Enabled=false end end end
    self.hide=hide
    local function height(l,d) -- of the straight line from..to at the distance d
        return l[2]+(l[4]-l[2])*(d-l[1])/(l[3]-l[1])
    end
    -- frame: the car on the road without the lean of its body; left, right: is that lamp whole
    function self.tick(dt,frame,show,left,right,night)
        if not show or not (left or right) or not frame then hide() return end
        if not host or not host.Parent then build() end
        host.CFrame=frame
        -- the road ahead: a crest cuts the light off, a dip carries it on
        local space=R and R.space
        local last,ld=0,0
        for i,d in ipairs(LOOK) do
            local p=frame*V(0,0,front-d)
            local h,kind if space then h,kind=space.sample(p.X,p.Z) end
            local q=last -- no road known there (a hole, a bridge above): as before
            if kind and h and abs(h-p.Y-last)<1.1+.2*(d-ld) then q=h-p.Y end
            dy[i]=q last,ld=q,d
        end
        local want=110
        for k=5,3,-1 do -- the longest patch the road does not hide
            local line={LOOK[1],dy[1],LOOK[k],dy[k]} local deep=0
            for i=2,k-1 do deep=max(deep,dy[i]-height(line,LOOK[i])) end
            want=LOOK[k]
            if deep<.7 then break end
        end
        reach+=(want-reach)*min(1,dt*5)
        local yn=dy[3] if reach<110 then local i=reach<34 and 3 or reach<62 and 4 or 5 local a,b=LOOK[i-1],LOOK[i] yn=dy[i-1]+(dy[i]-dy[i-1])*clamp((reach-a)/(b-a),0,1) else yn=dy[5] end
        local function lift(d0,y0,d1,y1) -- up to the highest bump in between, half a stud at most
            local up=0
            for i,d in ipairs(LOOK) do if d>d0 and d<d1 then up=max(up,dy[i]-(y0+(y1-y0)*(d-d0)/(d1-d0))) end end
            return .11+min(up,.5)
        end
        local ln,lf=lift(NEAR[1],0,NEAR[2],dy[3]),lift(FAR[1],dy[1],reach,yn)
        if not night then hide() return end -- R96: by day the patch lay on the road like brown smoke
        local strong=1
        if self.color~=color or power~=strong then
            self.color=color power=strong
            for _,l in ipairs(list) do for _,s in ipairs({l.near,l.far}) do s.q.Color=ColorSequence.new(color) s.q.Transparency=fade(s.p[7]*power,s.p[8]) end end
        end
        for _,l in ipairs(list) do
            local ok=l.side<0 and left or l.side>0 and right or false
            local n,f=l.near,l.far
            if ok then
                n.a.CFrame=C(l.side*(half+NEAR[5]),ln,front-NEAR[1])*FLAT
                n.b.CFrame=C(l.side*(half+NEAR[6]),dy[3]+ln,front-NEAR[2])*FLAT
                f.a.CFrame=C(l.side*(half+FAR[5]),dy[1]+lf,front-FAR[1])*FLAT
                f.b.CFrame=C(l.side*(half+FAR[6]*reach/110),yn+lf,front-reach)*FLAT
                f.q.Width1=FAR[4]*reach/110
            end
            if n.q.Enabled~=ok then n.q.Enabled=ok f.q.Enabled=ok end
        end
        self.on=true
    end
    function self.parts() return host,list end
    return self
end
-- ---------- the real lamps of the driven car: a little in front of everything that could cut their light
function Lamps.aim(G,holder,root,at,front)
    holder.CFrame=root.CFrame*C(at.X,at.Y+1.35,min(at.Z-.4,front-.55))*A(-.035,0,0)
    for _,l in ipairs(holder:GetChildren()) do
        if l:IsA("SpotLight") then
            l.Range=112 l.Angle=56 l.Brightness=2.7 l.Shadows=(G.quality or 2)>=4 l.Color=G.beamColor and G.beamColor(G.mods) or WARM
        end
    end
end
-- ---------- cars of the street: one patch for both lamps
local STREET={.3,64,8.2,38,0,0,.17,{{0,1},{.22,1},{.45,.5},{.75,.17},{1,0}}}
function Lamps.street(G,obj,rec,on,meta)
    local pool=rec.pool
    if not on then if pool and pool.q.Enabled then pool.q.Enabled=false end return end
    local root=obj.PrimaryPart
    if not root or (G.quality or 2)<2 then if pool then pool.q.Enabled=false end return end
    if not pool or pool.a.Parent~=root then
        pool=patch(root,STREET,10) rec.pool=pool
        local rel=root.CFrame:ToObjectSpace(obj:GetPivot())
        local front=meta and meta.dims and meta.dims.front or -7.8
        pool.a.CFrame=rel*C(0,.1,front-STREET[1])*FLAT pool.b.CFrame=rel*C(0,.1,front-STREET[2])*FLAT
    end
    if not pool.q.Enabled then pool.q.Enabled=true end
end
-- ---------- the glare: one's own car and every street car that has one (Geometry.lampGlow)
local glows=setmetatable({},{__mode="k"})
function Lamps.glow(out,root) glows[out]=root end
local due=0
function Lamps.tick(G,dt,eye)
    due-=dt
    if due>0 then return end
    due=(G.quality or 2)>=3 and .05 or .1
    for g,root in pairs(glows) do
        if not root.Parent then glows[g]=nil
        else
            local cf=root.CFrame
            local to=eye-cf.Position
            local far=to.Magnitude
            if far<420 and far>.1 then
                local k=cf.LookVector:Dot(to/far)
                -- a lens shines forward: full within about forty degrees, nothing from behind
                local h=clamp((k+.06)/.8,0,1)^.85 local t=clamp((.1-k)/.8,0,1)^.7
                if abs(h-(g.h or -1))>.03 or abs(far-(g.far or -99))>6 or g.braked~=g.was then
                    g.h,g.far,g.was=h,far,g.braked
                    local size=2.5+2.6*clamp(far/150,0,1)
                    for _,s in ipairs(g.head) do s.gui.Size=UDim2.fromScale(size*(.55+.45*h),size*(.55+.45*h)) s.img.ImageTransparency=1-.86*h end
                    local b=g.braked and 1 or .6
                    for _,s in ipairs(g.tail) do s.gui.Size=UDim2.fromScale((g.braked and 3.4 or 2.1)*(.6+.4*t),(g.braked and 3.4 or 2.1)*(.6+.4*t)) s.img.ImageTransparency=1-b*t end
                end
            end
        end
    end
end
return Lamps
