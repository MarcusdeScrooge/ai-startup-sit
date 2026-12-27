local FX={}
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
function FX.new(G,R,parent)
    local f={pieces={},folder=G.group(parent,"Debris")}
    local rng=Random.new(118)
    local function rand(a,b)return rng:NextNumber(a,b) end
    function f:clear()
        self.pieces={}
        self.folder:ClearAllChildren()
    end
    function f:test(D)
        local wall=G.group(self.folder,"Barrier")
        for j=-6,6 do
            local t=C(j*5.5,2.4,D.wallZ-1.6)
            G.part(wall,t,V(5.47,4.8,3.2),0xCFD2CC,Enum.Material.Concrete)
            G.part(wall,t*C(0,0,1.63),V(5.48,2.6,.12),0xFFB32A)
            G.part(wall,t*C(0,0,1.72)*A(0,0,-.52),V(2.36,3.08,.12),0x17202C)
        end
        for j=1,3 do
            for _,q in ipairs({-1,1}) do
                local p=G.part(self.folder,C(q*31,3,D.wallZ+j*100),V(7,4,.36),0x141E27)
                G.sign(p,tostring(j*28).." м",0xFFDB99,Enum.NormalId.Back,240)
            end
        end
    end
    -- R80: a body that rolls or grinds over the road: a burst of sparks and a puff of dust where it touches
    local burst
    function f:ground(at,power,slip)
        if G.effects==false or (G.quality or 2)<1 then return end
        if not burst then
            local p=Instance.new("Part") p.Name="NYDGroundBurst" p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Size=V(1.4,.2,1.4) p.Parent=workspace
            local s=Instance.new("ParticleEmitter") s.Name="Sparks" s.Texture="rbxasset://textures/particles/sparkles_main.dds" s.Rate=0 s.Lifetime=NumberRange.new(.18,.55) s.Speed=NumberRange.new(14,34) s.SpreadAngle=Vector2.new(62,62)
            s.Acceleration=V(0,-70,0) s.Drag=1.2 s.LightEmission=1 s.LightInfluence=0 s.Size=NumberSequence.new(.24,.04) s.Color=ColorSequence.new(Color3.fromRGB(255,226,160),Color3.fromRGB(255,120,30)) s.Parent=p
            local d=Instance.new("ParticleEmitter") d.Name="Dust" d.Texture="rbxasset://textures/particles/smoke_main.dds" d.Rate=0 d.Lifetime=NumberRange.new(.5,1.2) d.Speed=NumberRange.new(3,9) d.SpreadAngle=Vector2.new(80,80) d.Rotation=NumberRange.new(0,360)
            d.Acceleration=V(0,2,0) d.LightInfluence=1 d.Size=NumberSequence.new(1.6,6.5) d.Color=ColorSequence.new(Color3.fromRGB(150,146,138)) d.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.62),NumberSequenceKeypoint.new(1,1)}) d.Parent=p
            burst={p=p,s=s,d=d}
        end
        local k=math.clamp(power/26,0,1.4)
        burst.p.CFrame=C(at.X,at.Y+.1,at.Z)
        local n=(G.quality or 2)*(3+7*k)*(slip>10 and 1 or .35) if n>=1 then burst.s:Emit(math.floor(n)) end
        if k>.2 then burst.d:Emit(math.floor(1+(G.quality or 2)*k*1.6)) end
    end
    local shower
    function f:blow(at,hit,v)
        if G.effects==false then return end
        local q=G.quality or 2 local k=math.clamp(hit.force or .5,.1,1.3)
        if not shower then
            local p=Instance.new("Part") p.Name="NYDBlow" p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Size=V(2.2,1,1.2) p.Parent=workspace
            local function emitter(name,id) local e=Instance.new("ParticleEmitter") e.Name=name e.Texture="rbxassetid://"..id e.Rate=0 e.Parent=p return e end
            local s=emitter("Sparks","121864608191738") s.Orientation=Enum.ParticleOrientation.VelocityParallel s.EmissionDirection=Enum.NormalId.Front s.SpreadAngle=Vector2.new(62,48) s.Lifetime=NumberRange.new(.22,.85) s.Acceleration=V(0,-58,0) s.Drag=1.1
            s.LightEmission=1 s.LightInfluence=0 s.Brightness=2.4 s.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.42,.2),NumberSequenceKeypoint.new(1,.10)})
            local t=emitter("Star","124552061464027") t.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid2x2 t.FlipbookMode=Enum.ParticleFlipbookMode.Random t.FlipbookStartRandom=true t.Speed=NumberRange.new(0) t.Lifetime=NumberRange.new(.05,.09) t.Rotation=NumberRange.new(0,360) t.LightEmission=1 t.LightInfluence=0
            local d=emitter("Dust","126272360167807") d.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid2x2 d.FlipbookMode=Enum.ParticleFlipbookMode.Random d.FlipbookStartRandom=true d.EmissionDirection=Enum.NormalId.Front d.SpreadAngle=Vector2.new(75,40) d.Lifetime=NumberRange.new(.8,2) d.Drag=2.2 d.Acceleration=V(0,1.4,0)
            d.Rotation=NumberRange.new(0,360) d.RotSpeed=NumberRange.new(-30,30) d.LightInfluence=1 d.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.2),NumberSequenceKeypoint.new(1,7)}) d.Color=ColorSequence.new(Color3.fromRGB(178,174,166)) d.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.45),NumberSequenceKeypoint.new(.4,.68),NumberSequenceKeypoint.new(1,1)})
            shower={p=p,s=s,t=t,d=d}
        end
        local heading=hit.heading or v.yaw or 0
        shower.p.CFrame=C(at)*A(0,-heading,0)*A(.32,0,0)
        local pace=math.clamp(math.abs(hit.incident or v.speed or 0),8,150)
        shower.s.Speed=NumberRange.new(8+pace*.16,22+pace*.5) shower.d.Speed=NumberRange.new(4,10+pace*.12)
        shower.s:Emit(math.floor((5+9*q)*k)) shower.d:Emit(math.floor((1+q)*k*1.4))
        if k>.25 then shower.t.Size=NumberSequence.new(1.6+k*2.6,.6) shower.t:Emit(1) end
    end
    function f:strike(rig,v,D)
        local hit=v.hit
        local frame=rig.body.PrimaryPart.CFrame
        if v.crashComplete then
            local w=self.folder:FindFirstChild("Barrier")
            if w then w:Destroy() end
        end
        local function fling(m,center,kind)
            if #self.pieces>=10+G.quality*6 then m:Destroy() return end
            m.Parent=self.folder
            local p=m.PrimaryPart.CFrame*C(center)
            local small=kind=="spark" or kind=="glass"
            local r=small and 1 or .59
            local speed=frame:VectorToWorldSpace(V(rand(-26,26),rand(7,31),rand(-34,16))*r*(hit.force+.33))
            local heading=hit.heading or v.yaw
            local carry=math.clamp(hit.incident or 0,-44,168)*(kind=="wheel" and .68 or small and .08 or .31)
            speed=speed+V(math.sin(heading)*carry,0,-math.cos(heading)*carry)
            table.insert(self.pieces,{rolling=kind=="wheel",m=m,t=p,center=C(-center),vel=speed,spin=rand(5,13),life=small and rand(.18,.83) or 8,
                age=0,floor=kind=="wheel" and 1.07 or small and .05 or .36})
        end
        rig:crush(v,D,fling)
        local contact=V(D.shape(v,hit.x*3.48,1.36,-hit.f*7.9))
        for j=1,math.floor((G.effects==false and 0 or 3+G.quality*2)*hit.force) do -- chips of paint and glass
            local m=G.root(nil,"Flake")
            local cf=frame*C(contact)*A(rand(-2,2),rand(-2,2),0)
            m.PrimaryPart.CFrame=cf
            local glass=j%2==0 G.part(m,cf,glass and V(.10,.19,.30) or V(.07,rand(.2,.5),rand(.3,.8)),glass and 0xB4D3D7 or rig.paintHex or 0x2A2D31,Enum.Material.SmoothPlastic,"W")
            fling(m,V(),"glass")
        end
        -- R96: the blow itself: a shower of sparks along the way of the car, a flash of metal, dust that rolls away
        self:blow((frame*C(contact)).Position,hit,v)
        if not rig.skin.fields.Hood_Paint and hit.side and (rig.scuffs or 0)<6 then
            rig.scuffs=(rig.scuffs or 0)+1
            for k=1,3 do
                local prev
                for j=-6,6 do
                    local z=j*.46
                    local p=V(D.shape(v,(hit.x<0 and -1 or 1)*3.58,1.3+.19*k+j*.024+rand(-.03,.03),z))
                    if prev then G.line(rig.body,frame*prev,frame*p,.032,k==2 and 0xB9AA95 or 0x362F30,Enum.Material.Metal) end
                    prev=p
                end
            end
        end
        if G.effects==false then
            if rig.plume then self:smoke(rig,v) end
            return
        end
        if not rig.plume then
            local a=Instance.new("Attachment")
            a.Parent=rig.body.PrimaryPart
            local e=Instance.new("ParticleEmitter")
            e.Texture="rbxasset://textures/particles/smoke_main.dds"
            e.Size=NumberSequence.new(1.13,3.12)
            e.Transparency=NumberSequence.new(.61,1)
            e.Lifetime=NumberRange.new(1,2.2)
            e.Color=ColorSequence.new(G.color(0x788087))
            e.Speed=NumberRange.new(3,8)
            e.Rate=0 e.Parent=a rig.plume=e
        end
        rig.plume.Parent.Position=contact
        if not rig.plume.Enabled then rig.plume.Enabled=true end
        rig.plume:Emit(math.ceil(8*hit.force))
        self:smoke(rig,v)
    end
    function f:smoke(rig,v)
        local e=rig.plume
        if not e then return end
        if G.effects==false then
            if e.Enabled then e.Rate=0 e.Enabled=false e:Clear() end
            return
        end
        if not e.Enabled then e.Enabled=true end
        local heat=math.clamp(v.heat or 0,0,1)
        local rate=heat>.55 and math.floor(2+G.quality*2*heat) or 0
        if e.Rate~=rate then e.Rate=rate end
        if rate>0 then
            local at=V(0,1.97,(v.front or 0)>(v.rear or 0) and -6.79 or 5.2)
            if e.Parent.Position~=at then e.Parent.Position=at end
        end
    end
    function f:tick(dt)
        for i=#self.pieces,1,-1 do
            local p=self.pieces[i]
            p.age=p.age+dt
            if p.age>p.life then
                p.m:Destroy() table.remove(self.pieces,i)
            elseif p.age<(p.rolling and 7 or 3.6) then
                p.vel=p.vel-V(0,64*dt,0)
                local t=p.t+p.vel*dt
                local a=t.Position
                local e,_,along=R.near(a.X,a.Z)
                local floor=R.space and R.space.sample(a.X,a.Z)+p.floor or e and e.a.y+e.grade*along+p.floor or -60
                if a.Y<floor then
                    t=t+V(0,floor-a.Y,0)
                    local slide=math.exp(-dt*(p.rolling and .65 or 11))
                    p.vel=V(p.vel.X*slide,math.abs(p.vel.Y)*(p.rolling and .42 or .25),p.vel.Z*slide)
                    p.spin=p.rolling and -p.vel.Magnitude/1.26 or p.spin*.53
                end
                p.t=t*A(dt*p.spin,(p.rolling and .008 or .44)*dt*p.spin,0)
                p.m:PivotTo(p.t*p.center)
            end
        end
    end
    return f
end
return FX
