-- R52 (Claude): light that plays on the cars. For every shiny spot of a body (bonnet, roof, glass, shoulder line) the
-- mirror direction of the sun, or at night of the nearest street lamps, is worked out each frame: when it meets the
-- camera a glint appears there, slides along the panel as the car turns and dies away. Cheap: no light sources at all.
-- R55 (look): no starbursts. At most two small round glints, only from the real sun and only while something moves (the car
-- or the camera round it): a parked car in a still picture has clean paint. After dark one soft gleam on the shoulder line.
local Shine={GLINT="rbxassetid://112338912329081",STREAK="rbxassetid://72552044961639"}
local V,C=Vector3.new,CFrame.new
local clamp,max,min=math.clamp,math.max,math.min
-- place on the body (shares of half width, height, front or rear length), normal, sharpness, size
local SPOTS={
    {.24,.60,-.66,V(.16,.96,-.22),34,2.3},{-.24,.60,-.66,V(-.16,.96,-.22),34,2.3},{0,.80,-.27,V(0,.66,-.75),70,2.7},
    {.26,.985,.08,V(.2,.98,0),38,2.2},{-.26,.985,.08,V(-.2,.98,0),38,2.2},{0,.82,.5,V(0,.6,.8),70,2.3},
    {.26,.66,.82,V(.12,.97,.2),34,1.9},{-.26,.66,.82,V(-.12,.97,.2),34,1.9},
    {.94,.56,-.55,V(.84,.52,-.12),26,1.7},{-.94,.56,-.55,V(-.84,.52,-.12),26,1.7},{.94,.57,.5,V(.84,.52,.12),26,1.7},{-.94,.57,.5,V(-.84,.52,.12),26,1.7},
}
local FAR={{0,.80,-.27,V(0,.66,-.75),44,2.6},{0,.82,.5,V(0,.6,.8),44,2.4},{0,.985,.08,V(0,1,0),40,2.2}}
function Shine.new(G,R)
    local lighting=game:GetService("Lighting")
    local host=Instance.new("Part")
    host.Name="NYDShine" host.Anchored=true host.CanCollide=false host.CanQuery=false host.CanTouch=false host.Transparency=1 host.Size=V(1,1,1)
    host.CFrame=C(R.origin,-60,1500) host.Parent=workspace
    local function beam(texture)
        local a,b=Instance.new("Attachment"),Instance.new("Attachment") a.Parent=host b.Parent=host
        local q=Instance.new("Beam")
        q.Attachment0=a q.Attachment1=b q.Texture=texture q.TextureMode=Enum.TextureMode.Stretch q.TextureLength=1 q.TextureSpeed=0
        q.LightEmission=1 q.LightInfluence=0 q.FaceCamera=true q.Segments=1 q.CurveSize0=0 q.CurveSize1=0 q.ZOffset=.7 q.Enabled=false q.Parent=host
        return {q=q,a=a,b=b,k=0}
    end
    local stars,streaks,far={},{},{}
    for i=1,2 do stars[i]=beam(Shine.GLINT) end
    for i=1,2 do streaks[i]=beam(Shine.STREAK) end
    for i=1,3 do far[i]=beam(Shine.GLINT) end
    local lit,checkAt,sunAt,lampsAt,near=0,0,0,0,{}
    local shade=setmetatable({},{__mode="k"})
    local walls=RaycastParams.new() walls.FilterType=Enum.RaycastFilterType.Include walls.FilterDescendantsInstances={}
    local function free(pos,dir) return workspace:Raycast(pos,dir*1100,walls)==nil end
    local function draw(s,power,pos,right,size,color,dt)
        s.k+=(power-s.k)*min(1,dt*(power>s.k and 22 or 9)) -- flashes at once, fades a little slower
        if s.k<.03 then if s.on then s.on=false s.q.Enabled=false end return end
        local r=size*(.8+.3*min(1.2,s.k))
        s.a.WorldPosition=pos-right*r s.b.WorldPosition=pos+right*r
        s.q.Width0=r*2 s.q.Width1=r*2
        s.q.Brightness=1+1.5*s.k
        s.q.Transparency=NumberSequence.new(clamp(1-s.k*.8,.12,1))
        if s.color~=color then s.color=color s.q.Color=ColorSequence.new(color) end
        if not s.on then s.on=true s.q.Enabled=true end
    end
    local self={}
    -- cf: the body, dims: its measures; cars: street cars; on: whether to show anything
    function self.tick(dt,cf,dims,cars,on)
        local cam=workspace.CurrentCamera
        local eye,right=cam.CFrame.Position,cam.CFrame.RightVector
        local now=os.clock()
        if now>checkAt then
            checkAt=now+.16
            if not self.ready or now>self.ready then
                self.ready=now+20
                local list={} for _,p in ipairs(workspace:GetChildren()) do if p.Name=="PatrolCover" then list[#list+1]=p end end
                walls.FilterDescendantsInstances=list
            end
            local sun=lighting:GetSunDirection()
            self.sun=sun
            self.day=clamp((sun.Y-.015)*9,0,1)
            self.gain=1.25-.6*clamp((sun.Y-.35)*1.6,0,1) -- strongest when the sun is low
            self.color=Color3.new(1,.66,.36):Lerp(Color3.new(1,.96,.88),clamp(sun.Y*2.2,0,1))
            self.free=on and cf and self.day>0 and free(cf.Position+V(0,6,0),sun) or false
            -- the four nearest burning lamps
            table.clear(near)
            if self.day<.35 and cf and G.lampHeads and G.lightsOn then
                local p=cf.Position
                for _,h in ipairs(G.lampHeads) do
                    local q=h[2]
                    local d=(q.X-p.X)^2+(q.Z-p.Z)^2
                    if d<110^2 and not h.off then
                        if #near<4 then near[#near+1]={q,d} else
                            local w=1 for i=2,4 do if near[i][2]>near[w][2] then w=i end end
                            if d<near[w][2] then near[w]={q,d} end
                        end
                    end
                end
            end
        end
        lit+=((self.free and 1 or 0)-lit)*min(1,dt*5)
        local sun,day=self.sun,self.day
        local show=on and cf~=nil and dims~=nil and (G.quality or 2)>=2 and G.effects~=false
        -- how much the light can wander: the car drives or the camera walks round it
        if cf then
            local d=cf:VectorToObjectSpace(eye-cf.Position) d=d.Magnitude>.1 and d.Unit or V(0,0,1)
            local turn=self.eye and (d-self.eye).Magnitude/max(dt,.001) or 0
            local go=self.at and (cf.Position-self.at).Magnitude/max(dt,.001) or 0
            self.eye,self.at=d,cf.Position
            self.move=(self.move or 0)+((clamp(go/14+turn*3-.12,0,1))-(self.move or 0))*min(1,dt*2.2)
        end
        local first,second
        if show and day>0 and lit>.02 and (self.move or 0)>.03 then
            for i,s in ipairs(SPOTS) do
                local z=s[3]<0 and -dims.front*s[3] or dims.rear*s[3]
                local at=V(s[1]*dims.width*.5,s[2]*dims.height,z)
                local n=cf:VectorToWorldSpace(s[4])
                local view=(eye-cf*at).Unit
                if n:Dot(view)>.08 then
                    local half=(sun+view).Unit
                    local k=max(0,n:Dot(half))^(s[5]*1.1)*lit*day*self.gain*self.move
                    if k>.06 then
                        -- the reflection wanders over the panel
                        local l=cf:VectorToObjectSpace(half)-s[4]
                        local c={k=k,i=i,size=s[6]*.34,pos=cf*(at+V(clamp(l.X*1.6,-.9,.9),0,clamp(l.Z*3.4,-2.2,2.2)))}
                        if not first or k>first.k then first,second=c,first elseif not second or k>second.k then second=c end
                    end
                end
            end
        end
        for q=1,2 do
            local c=q==1 and first or q==2 and second or nil
            local b=stars[q]
            if c and b.i~=c.i then b.i=c.i b.k=min(b.k,.1) end -- another panel: it fades in there
            if c then b.pos,b.size=c.pos,c.size end
            draw(b,c and c.k or 0,b.pos or V(),right,b.size or .6,self.color,dt)
        end
        -- a gleam running along the shoulder line of the side that faces the camera
        for i,q in ipairs({-1,1}) do
            local s=streaks[i]
            local k=0
            if show then
                local n=cf:VectorToWorldSpace(V(q*.93,.36,0))
                local mid=cf*V(q*dims.width*.47,dims.height*.55,(dims.front+dims.rear)*.5)
                local view=(eye-mid).Unit
                if n:Dot(view)>.1 then
                    if day>0 then k=max(0,n:Dot((sun+view).Unit))^11*lit*day*.3*(self.move or 0) end
                    for _,l in ipairs(near) do
                        local to=l[1]-mid local d=to.Magnitude
                        k=max(k,max(0,n:Dot((to/d+view).Unit))^7*700/(700+d*d)*.5)
                    end
                    s.a.WorldPosition=cf*V(q*dims.width*.476,dims.height*.555,dims.front*.74)
                    s.b.WorldPosition=cf*V(q*dims.width*.476,dims.height*.565,dims.rear*.8)
                end
            end
            s.k+=(k-s.k)*min(1,dt*10)
            local vis=s.k>.03
            if vis~=s.on then s.on=vis s.q.Enabled=vis end
            if vis then
                s.q.Width0=.34 s.q.Width1=.34 s.q.Brightness=1+.7*s.k s.q.Transparency=NumberSequence.new(clamp(1-s.k*.7,.4,1))
                s.q.Color=ColorSequence.new(day>.2 and self.color or Color3.new(1,.86,.64))
            end
        end
        -- street cars: glass and roofs flash in the sun
        local used=0
        if on and day>.1 and (G.quality or 2)>=3 and G.effects~=false then
            local budget=2
            for _,a in ipairs(cars) do
                if used>=3 then break end
                if a.obj and a.obj.PrimaryPart and a.x then
                    local dx,dz=a.x-eye.X,a.z-eye.Z
                    local d2=dx*dx+dz*dz
                    if d2<300^2 and d2>20^2 then
                        local key=shade[a]
                        if (not key or now>key.t) and budget>0 then
                            budget-=1 key={t=now+.5+math.random()*.4,free=free(V(a.x,a.y+6,a.z),sun)} shade[a]=key
                        end
                        if key and key.free then
                            local meta=G.V3 and G.V3[a.kit or ""]
                            if a.kitOf~=a.obj then a.kitOf=a.obj a.kit=a.obj:GetAttribute("Kit") or "" end
                            meta=G.V3 and G.V3[a.kit]
                            if meta then
                                local dm=meta.dims
                                local f=a.obj.PrimaryPart.CFrame
                                for _,s in ipairs(FAR) do
                                    local z=s[3]<0 and -dm.front*s[3] or dm.rear*s[3]
                                    local pos=f*V(s[1],s[2]*dm.height,z)
                                    local n=f:VectorToWorldSpace(s[4])
                                    local view=(eye-pos).Unit
                                    local p=n:Dot(view)>0 and max(0,n:Dot((sun+view).Unit))^s[5]*day or 0
                                    if p>.35 and used<3 then
                                        used+=1
                                        local b=far[used] b.k=p
                                        draw(b,p,pos,right,s[6]*.42*(1+math.sqrt(d2)*.004),self.color,dt)
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        for i=used+1,#far do local b=far[i] if b.on then b.on=false b.k=0 b.q.Enabled=false end end
    end
    return self
end
return Shine
