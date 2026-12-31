-- Server-side foot patrol. Camera samples affect spawn placement only.
local Cops={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local Force=require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Force"))
function Cops.count(stars) return Force.tier(stars).count end
-- Only server rays can advance these counters. LF, LR, RF, RR are bits 0..3;
-- powertrain, general damage and glass hits have independent saturation limits.
function Cops.vehicleHit(code,q,mid)
    local wheels=code%16
    local power=math.floor(code/16)%16
    local hull=math.floor(code/256)%64
    local glass=math.floor(code/16384)
    local x,y,z=q.X,q.Y,q.Z
    local wheel=0
    local kind="body"
    if math.abs(x)>.64 and y<-.10 and math.abs(math.abs(z)-.62)<.24 then
        wheel=(x<0 and 0 or 2)+(z<0 and 1 or 2)
        wheels=bit32.bor(wheels,bit32.lshift(1,wheel-1))
        kind="tyre"
    elseif y>.24 and math.abs(z)<.68 then
        glass=math.min(15,glass+1) kind="glass"
    elseif (mid and z>.55 or not mid and z<-.55) and y<.38 then
        power=math.min(12,power+1) kind="motor"
    end
    return wheels+16*power+256*math.min(63,hull+1)+16384*glass,kind,wheel
end

Cops.window=Force.window
Cops.accuracy=Force.accuracy
-- Officers choose an exposed part of the near side. Even a well aimed round
-- must actually reach the server hull before it can have any effect.
function Cops.vehicleAim(a,rel,t)
    local side=rel.X<0 and -1 or 1
    local endZ=rel.Z<0 and -1 or 1
    local pass=(a.slot+(a.sure or 0))%5
    local broad=math.abs(rel.X)*2>math.abs(rel.Z)
    local x,z,y
    if broad then
        x=side*3.68
        z=(pass==0 and -5.15 or pass==1 and 5.15 or pass==2 and -6.4 or pass==3 and 1 or -1.6)
        y=pass<2 and -1.08 or pass==3 and 1.03 or -.16
    else
        x=(pass%2==0 and side or -side)*(pass<2 and 2.48 or 1.31)
        z=endZ*7.84 y=pass==2 and -.97 or -.12
    end
    return V(x,y,z)
end

Cops.mayFire=Force.mayFire
Cops.trigger=Force.trigger
-- An arrest: the officer stands next to a suspect without a weapon who keeps still (at one star it is enough to be caught
-- up with). `calm`: no weapon in the hand and not running.
function Cops.contact(a,t,stars,onFoot,visible,distance,stopped,calm)
    if a.foot~=onFoot then a.foot=onFoot a.since=nil end
    if (stars~=1 and not calm) or not visible or (not onFoot and not stopped) or distance>(onFoot and 6 or 11) then
        a.since=nil return false
    end
    a.since=a.since or t
    return t-a.since>=(onFoot and 2 or 3)
end
function Cops.door(stars) return stars>=4 and 1.5 or stars>=2 and 1.9 or 2.4 end -- seconds an officer needs at the door
function Cops.dispatch(s,stamp,t)
    if stamp and stamp>(s.stamp or 0) then
        s.stamp=stamp s.arrived=true
        return 2
    end
    if not s.arrived and not s.hidden and t-s.start>=60 and t>=(s.nextFoot or 0) then
        s.nextFoot=t+2
        return 1
    end
    return 0
end
local function part(parent,name,size,cf,color)
    local p=Instance.new("Part")
    p.Name=name p.Size=size p.CFrame=cf p.Color=color p.Massless=true
    p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Parent=parent
    return p
end
local function mount(model,limb,offset,size,color)
    local p=part(model,"Uniform",size,limb.CFrame*offset,color)
    local w=Instance.new("WeldConstraint")
    w.Part0=limb w.Part1=p w.Parent=p
    return p
end
local function officer(players)
    local d=Instance.new("HumanoidDescription")
    local navy=Color3.fromRGB(28,48,81)
    local dark=Color3.fromRGB(23,29,44)
    d.HeadColor=Color3.fromRGB(191,139,99)
    d.LeftArmColor=navy d.RightArmColor=navy d.TorsoColor=navy
    d.LeftLegColor=dark d.RightLegColor=dark
    local m=players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
    d:Destroy()
    m.Name="Midtown Patrol" m:SetAttribute("Police",true)
    local h=m.Humanoid h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    h.WalkSpeed=10 h.BreakJointsOnDeath=false
    m.PrimaryPart=m.HumanoidRootPart
    mount(m,m.Head,C(0,.54,0),V(1.31,.37,1.24),navy).Name="Cap"
    mount(m,m.Head,C(0,.4,-.64),V(1.24,.08,.56),dark).Name="Brim"
    mount(m,m.UpperTorso,C(.46,.22,-.54),V(.23,.29,.085),Color3.fromRGB(248,191,73)).Name="Badge"
    mount(m,m.LowerTorso,C(),V(2.14,.28,1.13),dark).Name="Belt"
    local tag=mount(m,m.UpperTorso,C(0,.19,.53),V(1.64,.53,.08),dark) tag.Name="Tag"
    local gui=Instance.new("SurfaceGui",tag) gui.Face=Enum.NormalId.Back gui.MaxDistance=85
    local label=Instance.new("TextLabel",gui)
    label.Text="ПОЛИЦИЯ" label.TextScaled=true label.Font=Enum.Font.GothamBold
    label.BackgroundTransparency=1 label.Size=UDim2.fromScale(1,1) label.TextColor3=Color3.new(1,1,1)
    local pistol=mount(m,m.RightHand,C(0,-.2,-.39),V(.24,.28,1.15),dark)
    pistol.Name="Sidearm" pistol.Transparency=1
    return m
end
-- a body that walks, and falls like one: joints become ball sockets. For officers and for guards (module Guards).
-- R102: nobody stays lying: he falls, and a second later there is a puff of smoke instead of him
function Cops.puff(at)
    local spot=Instance.new("Attachment") spot.Name="Puff" spot.Parent=workspace.Terrain spot.WorldPosition=at
    local e=Instance.new("ParticleEmitter") e.Texture="rbxassetid://126272360167807" e.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid2x2 e.FlipbookMode=Enum.ParticleFlipbookMode.Random e.FlipbookStartRandom=true
    e.Rate=70 e.Lifetime=NumberRange.new(.45,.9) e.Speed=NumberRange.new(2,5) e.SpreadAngle=Vector2.new(180,180) e.Rotation=NumberRange.new(0,360) e.RotSpeed=NumberRange.new(-50,50) e.Drag=2.5 e.Acceleration=V(0,2.5,0) e.LightInfluence=1
    e.Color=ColorSequence.new(Color3.fromRGB(236,238,242)) e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.1),NumberSequenceKeypoint.new(1,3.6)}) e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.25),NumberSequenceKeypoint.new(1,1)}) e.Parent=spot
    task.delay(.24,function() e.Enabled=false end)
    game:GetService("Debris"):AddItem(spot,1.6)
end
-- R102: the net of the net gun. He sits down on the ground under it, struggles, and after `sec` seconds he is free again
function Cops.net(m,h,sec)
    local r=m:FindFirstChild("HumanoidRootPart") if not r or h.Health<=0 then return false end
    m:SetAttribute("Tased",os.clock()+sec)
    if m:GetAttribute("Netted") then return true end -- the net that lies on him holds longer
    m:SetAttribute("Netted",true)
    local cf=r.CFrame local floorY=cf.Y-h.HipHeight-r.Size.Y*.5
    local look=V(cf.LookVector.X,0,cf.LookVector.Z) look=look.Magnitude>.05 and look.Unit or V(0,0,-1)
    -- the seated clip of the avatars bends his legs whatever joints the figure has
    local sit=nil
    pcall(function()
        local clip=Instance.new("Animation") clip.AnimationId="rbxassetid://2506281703"
        sit=(h:FindFirstChildOfClass("Animator") or Instance.new("Animator",h)):LoadAnimation(clip) clip:Destroy()
        sit.Priority=Enum.AnimationPriority.Action4 sit.Looped=true sit:Play(.12)
    end)
    r.AssemblyLinearVelocity=Vector3.zero r.Anchored=true
    local low=V(cf.X,floorY+r.Size.Y*.5+.34,cf.Z) local seat=CFrame.lookAt(low,low+look)
    r.CFrame=seat
    local list=require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Guns")).net(CFrame.lookAt(V(cf.X,floorY,cf.Z),V(cf.X,floorY,cf.Z)+look),m)
    local free=false
    local function release()
        if free then return end free=true
        for _,p in ipairs(list) do p:Destroy() end
        m:SetAttribute("Netted",nil) m:SetAttribute("Tased",nil)
        if sit then pcall(function() sit:Stop(.15) end) end
        if not r.Parent then return end
        r.Anchored=false
        if h.Health>0 then local up=V(cf.X,floorY+h.HipHeight+r.Size.Y*.5+.1,cf.Z) r.CFrame=CFrame.lookAt(up,up+look) end
        pcall(function() r:SetNetworkOwner(nil) end)
    end
    h.HealthChanged:Connect(function(hp) if hp<=0 then release() end end)
    task.spawn(function()
        local k=0
        while not free and m.Parent and os.clock()<(m:GetAttribute("Tased") or 0) do
            k+=1 r.CFrame=seat*A(0,(k%2==0 and 1 or -1)*.11,(k%4<2 and 1 or -1)*.05) -- he turns to and fro in it
            task.wait(.3)
        end
        release()
    end)
    return true
end
function Cops.rig(m,h,r)
    local debris=game:GetService("Debris")
    local fallen=false
    local function fall()
        if fallen then return end fallen=true
        debris:AddItem(m,4)
        task.delay(1.05,function()
            if not m.Parent then return end
            local at=m:FindFirstChild("UpperTorso") or r if at and at.Parent then Cops.puff(at.Position) end
            m:Destroy()
        end)
        -- Ragdoll: joints become ball sockets and the body takes the last hit's push. No blood.
        pcall(function()
            for _,j in ipairs(m:GetDescendants()) do
                if j:IsA("Motor6D") and j.Part0 and j.Part1 then
                    local a0=Instance.new("Attachment") a0.CFrame=j.C0 a0.Parent=j.Part0
                    local a1=Instance.new("Attachment") a1.CFrame=j.C1 a1.Parent=j.Part1
                    local b=Instance.new("BallSocketConstraint") b.Attachment0=a0 b.Attachment1=a1
                    b.LimitsEnabled=true b.UpperAngle=55 b.TwistLimitsEnabled=true b.TwistLowerAngle=-40 b.TwistUpperAngle=40 b.Parent=j.Part0
                    j.Enabled=false
                end
            end
            local root=m:FindFirstChild("HumanoidRootPart")
            if root then root.CanCollide=false end
            for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p~=root then p.CanCollide=true end end
            local push=m:GetAttribute("LastHit")
            local torso=m:FindFirstChild("UpperTorso")
            if torso and typeof(push)=="Vector3" then torso:ApplyImpulse(push*torso.AssemblyMass*28) end
            h:ChangeState(Enum.HumanoidStateType.Physics)
        end)
    end
    h.Died:Connect(fall) h.HealthChanged:Connect(function(hp) if hp<=0 then fall() end end)
    local anim=h:FindFirstChildOfClass("Animator") or Instance.new("Animator",h)
    local tracks,current={}
    for i,id in ipairs({507777826,507767714}) do
        local clip=Instance.new("Animation")
        clip.AnimationId="rbxassetid://"..id
        local ok,track=pcall(anim.LoadAnimation,anim,clip)
        if ok then track.Looped=true tracks[i]=track end
        clip:Destroy()
    end
    h.Running:Connect(function(speed)
        local nextTrack=speed>1 and tracks[speed>12 and 2 or 1] or nil
        if nextTrack~=current then
            if current then current:Stop(.15) end
            current=nextTrack
            if current then current:Play(.14) end
        end
        if current then current:AdjustSpeed(math.clamp(speed/(speed>12 and 16 or 10),.5,1.3)) end
    end)
    m:GetAttributeChangedSignal("Netted"):Connect(function() if current then current:Stop(.1) current=nil end end)
end
function Cops.start(store)
    local R=require(store:WaitForChild("Region"))
    local players=game:GetService("Players")
    local storage=game:GetService("ServerStorage")
    local pathfinding=game:GetService("PathfindingService")
    local debris=game:GetService("Debris")
    local group=workspace:FindFirstChild("MidtownPatrol") or Instance.new("Folder",workspace) group.Name="MidtownPatrol"
    local squads,camera={},{}
    local function clearCars(s)
        for _,vehicle in ipairs(s.cars) do vehicle:Destroy() end
    end
    local function vehicle(s,cf)
        local box=part(group,"PatrolVehicle",V(7.5,4.6,16),cf,Color3.new())
        box.Transparency=1 box.Anchored=true box.CanQuery=true
        table.insert(s.cars,box)
        return box
    end
    local view=Instance.new("RemoteEvent") view.Name="PatrolView"
    view.OnServerEvent:Connect(function(p,look)
        if typeof(look)=="Vector3" and look.Magnitude<1.01 and look.Magnitude>.98 then
            Force.view(p,look) camera[p]={at=os.clock(),look=look}
        end
    end)
    view.Parent=store
    local wanted=storage:WaitForChild("NYD_Wanted")
    local function signal(op,p,a)
        local ok,err=pcall(wanted.Invoke,wanted,op,p,a)
        if not ok then warn("Patrol",err) end return ok and err
    end
    local function cleanup(p)
        for _,a in ipairs(squads[p] or {}) do if a.h.Health>0 then a.m:Destroy() end end
        if squads[p] then clearCars(squads[p]) end
        squads[p]=nil camera[p]=nil if p.Parent and p:GetAttribute("Pulling") then p:SetAttribute("Pulling",nil) end
        if p.Parent then p:SetAttribute("PatrolAt",nil) end
    end
    players.PlayerRemoving:Connect(cleanup)
    local prototype
    repeat
        local ok,obj=pcall(officer,players)
        if ok then prototype=obj else warn("R15 patrol",obj) task.wait(7) end
    until prototype
    Force.gunner(prototype)
    local function spawnAt(p,target,root)
        if R.sea and R.sea(target.X,target.Z) then -- R159: no road leads to the island: only who has just come down the rope of a helicopter
            local q=Force.ladder[p] if not q or os.clock()-q.t>3 then return end Force.ladder[p]=nil local at=q.at+V(0,3.4,0) return at end
        local sample=camera[p]
        local aim=sample and os.clock()-sample.at<2 and sample.look or root.CFrame.LookVector
        local base=math.atan2(-aim.Z,-aim.X)
        local filter=RaycastParams.new()
        filter.FilterDescendantsInstances={group,p.Character}
        filter.RespectCanCollide=true
        for i=1,14 do
            local angle=base+(math.random()-.5)*2.34
            local point=target+V(math.cos(angle),0,math.sin(angle))*math.random(62,117)
            local hit=workspace:Raycast(point+V(0,14,0),V(0,-26,0),filter)
            if hit and hit.Normal.Y>.82 and math.abs(hit.Position.Y-target.Y)<7 then
                local at=hit.Position+V(0,3.3,0)
                if #workspace:GetPartBoundsInBox(C(at),V(3,5,3))==0 then return at end
            end
        end
    end
    local function deploy(p,s,at,t,slot)
        local m=prototype:Clone()
        m:SetAttribute("Target",p.UserId)
        local look=Force.outfit(m,Force.tier(p:GetAttribute("Wanted") or 0).look) -- R73: a patrol officer, a vest, SWAT or the army
        m:PivotTo(C(at)) m.Parent=group
        local h,r=m.Humanoid,m.PrimaryPart
        r:SetNetworkOwner(nil)
        local a={m=m,h=h,r=r,vest=look.vest,out=t,fire=t+.3+math.random()*.5,repath=0,slot=slot,arm=m:FindFirstChild("RightShoulder",true)}
        if a.arm and not a.arm:IsA("Motor6D") then a.arm=nil end   -- newer rigs: no writable shoulder joint
        if a.arm then a.rest=a.arm.C0 end
        local last=h.Health
        h.HealthChanged:Connect(function(hp)
            if hp<last and hp>0 then
                a.flinch=os.clock()+.33
                local push=m:GetAttribute("LastHit")
                if typeof(push)=="Vector3" then r:ApplyImpulse(push*r.AssemblyMass*5) end
            end
            last=hp
        end)
        table.insert(s,a)
        Cops.rig(m,h,r)
        h.Died:Connect(function() if Force.drop then Force.drop(a.weapon or "pistol",r.Position,a) end end)
    end
    local function pursue(a,target,t,filter,s)
        local origin=a.r.Position
        local delta=target-origin
        local flat=V(delta.X,0,delta.Z)
        if flat.Magnitude<1.6 then a.h:MoveTo(origin) return end
        -- Unstick: an officer who has not moved for 3 s while far from the goal goes straight for it.
        if not a.lastPos or (origin-a.lastPos).Magnitude>2 then a.lastPos=origin a.stuckT=t end
        if t-(a.stuckT or t)>3 and flat.Magnitude>8 then
            a.route=nil a.goal=nil
            a.h:MoveTo(target)
            if t-a.stuckT>6 then a.stuckT=t a.lastPos=nil end
            return
        end
        -- Low and wide probe catches bonnets, posts and door frames below eye level.
        local obstacle=workspace:Blockcast(C(origin),V(3,3.8,3),flat,filter)
        if obstacle and obstacle.Instance.Name=="PatrolVehicle" then
            local car=obstacle.Instance.CFrame
            local p=car:PointToObjectSpace(origin)
            local dest=car:PointToObjectSpace(target)
            local x,z=p.X>=0 and 6.7 or -6.7,p.Z>=0 and 11 or -11
            if math.abs(p.X)<6 and math.abs(p.Z)>9 then x=dest.X>=0 and 6.7 or -6.7 end
            if math.abs(p.X)>=6 and math.abs(p.Z)<10 then z=dest.Z>=0 and 11 or -11 end
            a.h:MoveTo(car*V(x,1,z))
            return
        end
        if not obstacle then a.goal=nil a.route=nil a.h:MoveTo(target) return end
        if not a.busy and t>=a.repath and t>=s.pathAt then
            s.pathAt=t+.15 a.repath=t+1.12 a.busy=true
            task.spawn(function()
                local path=pathfinding:CreatePath({AgentRadius=1.85,AgentHeight=5,AgentCanJump=false,WaypointSpacing=5})
                local ok=pcall(path.ComputeAsync,path,origin,target)
                if ok and path.Status==Enum.PathStatus.Success then a.route=path:GetWaypoints() a.goal=2 end
                path:Destroy() a.busy=false
            end)
        end
        local node=a.route and a.route[a.goal]
        if node and (node.Position-origin).Magnitude<3.8 then a.goal+=1 node=a.route[a.goal] end
        a.h:MoveTo(node and node.Position or origin)
    end
    local function shot(a,from,to)
        local mid=(from+to)/2
        if (from-to).Magnitude<.1 then return end
        local beam=part(group,"Tracer",V(.046,.046,(from-to).Magnitude),CFrame.lookAt(mid,to),Color3.fromRGB(255,215,137))
        beam.Anchored=true beam.Material=Enum.Material.Neon
        debris:AddItem(beam,.085)
        local s=Instance.new("Sound",a.r)
        s.SoundId=a.weapon=="rifle" and "rbxassetid://9113180776" or a.weapon=="shotgun" and "rbxassetid://115097223835358" or "rbxassetid://131047803039358" s.Volume=1.5 s.PlaybackSpeed=.97+math.random()*.06 s.RollOffMaxDistance=650 s.RollOffMinDistance=16
        s:Play() debris:AddItem(s,4)
    end
    -- R80: a place to fight from: a free line to the suspect, a floor under the feet, not on top of a colleague. In a hall as well
    -- as in a street; kept for some seconds, given up as soon as something stands in the line.
    local free=OverlapParams.new() free.RespectCanCollide=true free.FilterDescendantsInstances={group} free.FilterType=Enum.RaycastFilterType.Exclude
    local function post(a,target,t,s,filter)
        if a.post and t<(a.postTill or 0) then return a.post end
        local p=a.r.Position local best,score
        local base=a.gun=="shotgun" and 8 or 12
        for i=0,11 do
            local ang=(i/12+a.slot*.137)*2*math.pi local d=base+(i*5+a.slot*4)%11
            local q=V(target.X+math.cos(ang)*d,p.Y,target.Z+math.sin(ang)*d)
            local cost=(q-p).Magnitude
            local line=V(target.X-q.X,0,target.Z-q.Z) local len=line.Magnitude
            for _,o in ipairs(s) do if o~=a then
                if o.post and (o.post-q).Magnitude<6 then cost+=22 end
                local w=V((o.post or o.r.Position).X-q.X,0,(o.post or o.r.Position).Z-q.Z) local along=w:Dot(line)/math.max(len,.1) -- a colleague between him and the suspect
                if along>1 and along<len and (w-line.Unit*along).Magnitude<2.8 then cost+=26 end
            end end
            if not score or cost<score then
                local head=q+V(0,1.7,0) local hit=workspace:Raycast(head,target-head,filter)
                if (not hit or (hit.Position-target).Magnitude<3.2) and workspace:Raycast(q,V(0,-6,0),filter) and #workspace:GetPartBoundsInBox(C(q),V(2.6,3.6,2.6),free)==0 then best,score=q,cost end
            end
        end
        a.post=best a.postTill=t+(best and 2.4+math.random()*1.8 or .6)
        return best
    end
    local ORDERS={{"Стоять!","Руки на виду!"},{"Стоять! Полиция!","Брось оружие!"},{"Брось оружие!","На землю!"},{"SWAT! На пол!","Последнее предупреждение!"},{"Огонь на поражение!","Обходи слева!"}}
    local function shout(a,stars)
        if a.called then return end a.called=true
        local list=ORDERS[math.clamp(stars,1,5)]
        local bubble=Instance.new("BillboardGui") bubble.Name="Order" bubble.Size=UDim2.fromOffset(190,30) bubble.StudsOffset=V(0,2.2,0) bubble.MaxDistance=90 bubble.LightInfluence=0
        local text=Instance.new("TextLabel",bubble)
        text.AnchorPoint=Vector2.new(.5,0) text.Position=UDim2.fromScale(.5,0) text.Size=UDim2.fromScale(0,1) text.AutomaticSize=Enum.AutomaticSize.X text.BackgroundColor3=Color3.fromRGB(14,20,30)
        text.BackgroundTransparency=.12 text.Text=list[1+a.slot%#list] text.TextSize=17 text.Font=Enum.Font.GothamBold text.TextColor3=Color3.new(1,1,1)
        local pad=Instance.new("UIPadding",text) pad.PaddingLeft=UDim.new(0,10) pad.PaddingRight=UDim.new(0,10) Instance.new("UICorner",text).CornerRadius=UDim.new(0,9)
        bubble.Parent=a.m.Head debris:AddItem(bubble,2.4)
    end
    local function flank(a,target,t,s,filter)
        local better=post(a,target,t,s,filter) if better then return better end
        local p=a.r.Position
        local axis=V(target.X-p.X,0,target.Z-p.Z)
        if axis.Magnitude<.1 then return p end
        local side=axis.Unit:Cross(V(0,1,0))*(a.slot%2==0 and 1 or -1)
        if t>=(a.change or 0) then
            a.change=t+3.1+math.random()*1.7
            a.hide=t+1.35 a.corner=nil
            local score=48
            for _,wall in ipairs(workspace:GetPartBoundsInBox(C(p),V(78,9,78))) do
                if wall.Name=="PatrolCover" or wall.Name=="PatrolVehicle" then
                    for _,sx in ipairs({1,-1}) do for _,sz in ipairs({1,-1}) do
                        local vertex=wall.CFrame*V(sx*(wall.Size.X/2+2.6),0,sz*(wall.Size.Z/2+2.6))
                        local v=V(vertex.X,p.Y,vertex.Z)
                        local cost=(v-p).Magnitude+math.max(0,-(v-p):Dot(side))
                        if cost<score and (target-v).Magnitude<74 then
                            local blocked=workspace:Raycast(v,target-v,filter)
                            if blocked and blocked.Instance==wall then score=cost a.corner=v end
                        end
                    end end
                end
            end
        end
        if a.corner and t<a.hide then return a.corner end
        local angle=(a.slot-1)*2.39996
        local offset=V(math.sin(angle),0,math.cos(angle))*(6+a.slot%5)
        return target-axis.Unit*21+offset+side*4
    end
    local function tick(p,t)
        local stars=p:GetAttribute("Wanted") or 0
        local foot=p:GetAttribute("OnFoot")==true
        local char=p.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local human=char and char:FindFirstChildOfClass("Humanoid")
        local car=p:GetAttribute("CarPos")
        local target=foot and root and root.Position or car
        local stale=not foot and (not car or p:GetAttribute("NoCar")==true or t-(p:GetAttribute("PatrolSample") or -100)>.95)
        if stars<1 or not root or not human or human.Health<=0 or typeof(target)~="Vector3" then
            if squads[p] then cleanup(p) end
            return
        end
        local s=squads[p] or {start=t,seen=0,cars={},pathAt=0}
        squads[p]=s
        if p:GetAttribute("InApartment") or p:GetAttribute("InStore") or p:GetAttribute("InParking") or p:GetAttribute("Studio") or target.Y>100 then
            if next(s.cars) or #s>0 then cleanup(p) end
            return
        end
        if typeof(car)=="Vector3" then
            if not s.park then s.park=vehicle(s,C(car+V(0,2,0))) end
            local drift=car-(s.last or car)
            -- how fast he drives, smoothed: tells a stop from a drive-off
            if t>(s.paceAt or 0) then s.pace=(car-(s.paceFrom or car)).Magnitude/math.max(.1,t-(s.paceT or t-1)) s.paceFrom=car s.paceT=t s.paceAt=t+.6 end
            if drift.Magnitude>.55 or not s.still then
                s.still=t s.last=car
                if drift.Magnitude>.55 then s.yaw=math.atan2(-drift.X,-drift.Z) end
            end
            local heading=p:GetAttribute("PatrolHeading")
            s.park.CFrame=C(car+V(0,2,0))*CFrame.Angles(0,heading and -heading or s.yaw or 0,0)
                *CFrame.Angles(p:GetAttribute("PatrolGrade") or 0,0,0)
            if not foot then target=s.park.Position end
        end
        local count=Cops.count(stars) if R.sea and R.sea(target.X,target.Z) then count=stars>=2 and 4 or 0 end
        -- no weapon in the hand; standing still for a moment (on foot) or a car that does not move
        local hands=char:FindFirstChildOfClass("Tool")==nil
        if foot then
            local v=root.AssemblyLinearVelocity
            if v.X*v.X+v.Z*v.Z>9 or not hands then s.quiet=nil else s.quiet=s.quiet or t end
        else s.quiet=s.still and t-s.still>.6 and s.still or nil end
        local calm=hands and s.quiet~=nil and t-s.quiet>(stars>=3 and 1.1 or .5) and stars<4
        if calm then s.calmAt=s.calmAt or t elseif not s.quiet then s.calmAt=nil end
        if calm and stars>=2 and s.calmAt and t-s.calmAt>7 then -- nobody has reached him: enough of standing about
            local close=false for _,a in ipairs(s) do if (a.r.Position-target).Magnitude<9 then close=true end end
            if not close then calm=false end
        end
        -- R146: a car that stands is no shelter: the nearest officer goes to the door, opens it and pulls the driver out (Cops.door, the time)
        local door=s.pull
        if foot or stale or not s.park or not s.still or t-s.still<.7 or p:GetAttribute("Swat") or (p:GetAttribute("Plated") or 0)>=3 then
            if door then if door.at and not foot and door.a and door.a.h.Health>0 then door.a.flinch=t+1.1 end s.pull=nil door=nil s.pullAfter=t+1 end
        elseif not door and t>(s.pullAfter or 0) then
            local best for _,a in ipairs(s) do local d=(a.r.Position-target).Magnitude if a.h.Health>30 and not a.leaving and d<42 and (a.m:GetAttribute("Tased") or 0)<t and (not best or d<best) then best=d door={a=a,t=t} end end
            if door then door.side=s.park.CFrame:PointToObjectSpace(door.a.r.Position).X>0 and 1 or -1 end s.pull=door
        elseif door and (door.a.h.Health<=0 or not door.a.m.Parent or t-door.t>14 or (door.a.m:GetAttribute("Tased") or 0)>t) then s.pull=nil door=nil s.pullAfter=t+1.5 end
        if _G.NYDDoorTrace then _G.NYDDoorTrace(p,s,door,foot,stale,t) end -- for the engine tests
        do local n=door and door.at and door.at+workspace:GetServerTimeNow()-t or nil local was=p:GetAttribute("Pulling") if (was==nil)~=(n==nil) then p:SetAttribute("Pulling",n) end end
        local tier=Force.tier(stars)
        local hot=0 for _,a in ipairs(s) do if a.eyes and t-a.eyes<.7 then hot+=1 end end s.hot=hot
        local shoot=tier.gun and not (foot and hands and tier.mercy)
        -- he drives off: back into the patrol car, which joins the chase again
        local gone=not foot and (s.pace or 0)>22
        local saw=false
        local crowd=RaycastParams.new() do local list={} for _,m in ipairs(group:GetChildren()) do if m:IsA("Model") then list[#list+1]=m end end for _,g in ipairs(R.glass) do list[#list+1]=g end crowd.FilterDescendantsInstances=list end
        for i=#s,1,-1 do
            local a=s[i]
            local dist=(a.r.Position-target).Magnitude
            if not a.m.Parent or a.h.Health<=0 or dist>204 or i>count or a.r.Position.Y< -30 then
                if a.h.Health>0 then a.m:Destroy() elseif Force.drop then Force.drop(a.weapon or "pistol",a.r.Position,a) end
                table.remove(s,i)
                continue
            end
            local filter=RaycastParams.new()
            filter.FilterDescendantsInstances={a.m} filter:AddToFilter(R.glass)
            if (a.m:GetAttribute("Tased") or 0)>t then
                a.h.AutoRotate=true a.since=nil a.burst=0 a.fire=t+.65 if a.face then a.face.Enabled=false end
                a.m.Sidearm.Transparency=1
                continue
            end
            local from=a.m.Head.Position
            local delta=target-from
            local ray=workspace:Raycast(from,delta,crowd) -- R80: a colleague in the line is not a wall: he is seen, but not shot through
            local visible=not stale and dist<135 and (not ray or ray.Instance:IsDescendantOf(char) or (not foot and ray.Instance==s.park) )
            saw=saw or visible if visible then a.eyes=t end
            local homeRange=a.home and (target-a.home.Position).Magnitude or 0
            local receding=homeRange>(a.homeRange or homeRange)+.6
            a.homeRange=homeRange
            if gone and a.home and receding and homeRange>(stars>=3 and 120 or 62) then a.leaving=a.leaving or t elseif a.leaving and (foot or (not gone and dist<62)) then a.leaving=nil end
            if a.leaving then
                -- run to the door; whoever has reached it (or is out of time) gets in
                a.h.AutoRotate=true a.since=nil a.burst=0 a.fire=t+2 if a.face then a.face.Enabled=false end
                a.m.Sidearm.Transparency=1 a.h.WalkSpeed=20
                local door=a.home*V(a.slot%2==0 and -4.6 or 4.6,1,-1)
                if (door-a.r.Position).Magnitude<4.5 or t-a.leaving>4.5 or (a.r.Position-target).Magnitude>190 then
                    if a.box and a.box.Parent then local i=table.find(s.cars,a.box) if i then table.remove(s.cars,i) end a.box:Destroy() end
                    a.m:Destroy() table.remove(s,i)
                else pursue(a,door,t,filter,s) end
                continue
            end
            local armed=tier.gun~=nil
            a.gun=armed and Force.pick(stars,a.slot) or nil
            Force.equip(a,a.gun,store)
            local hurt=a.h.Health<55
            local flinch=t<(a.flinch or 0)
            a.h.WalkSpeed=flinch and 3 or (dist>28 and 16 or 10)*(hurt and (.58+.15*math.sin(9*t)) or 1)
            a.m.Sidearm.Transparency=armed and not a.kit and 0 or 1
            if a.arm and not pcall(function() a.arm.C0=a.rest*CFrame.Angles(flinch and -.58 or armed and visible and t>=(a.reload or 0) and 1.51 or 0,0,0) end) then a.arm=nil end
            if visible and dist<60 then shout(a,stars) end
            if door and door.a==a then
                local spot=s.park.CFrame*V(door.side*6.6,1,-.6) local gap=((spot.X-a.r.Position.X)^2+(spot.Z-a.r.Position.Z)^2)^.5
                a.since=nil a.burst=0 a.fire=t+.5 a.h.AutoRotate=true a.h.WalkSpeed=flinch and 3 or 18 if a.face then a.face.Enabled=false end
                if gap<4.2 then
                    door.at=door.at or t a.h:MoveTo(a.r.Position) if a.arm and not pcall(function() a.arm.C0=a.rest*CFrame.Angles(1.35,0,0) end) then a.arm=nil end
                    if t-door.at>=Cops.door(stars) then s.pull=nil s.pullAfter=t+6 p:SetAttribute("Pulling",nil) if signal("pull",p,door.side)==true then s.still=nil s.quiet=nil for _,b in ipairs(s) do b.fire=math.max(b.fire,t+(stars>=4 and 1.1 or 2)) b.since=nil end return elseif calm then cleanup(p) signal("bust",p) return end end
                else door.at=nil pursue(a,spot,t,filter,s) end
                continue
            end
            if foot and Cops.contact(a,t,stars,foot,visible,dist,s.still and t-s.still>.6,calm) then
                cleanup(p) signal("bust",p) return
            end
            local goal=target
            if not foot and s.park then
                local rel=s.park.CFrame:PointToObjectSpace(a.r.Position)
                goal=s.park.CFrame*V(rel.X>0 and 6.8 or -6.8,1,math.clamp(rel.Z,-6,6))
            end
            -- behind the open door first, then round the flank; a suspect who gives up is approached and cuffed
            if armed and visible and shoot and not calm then
                if a.home and t-a.out<2.2 and dist>22 and (a.r.Position-a.home.Position).Magnitude<24 then goal=a.home*V(a.slot%2==0 and -5.6 or 5.6,1,.6)
                elseif dist<57 then goal=flank(a,target,t,s,filter) end
            elseif calm and armed and dist<16 then a.h.WalkSpeed=9
            elseif not hands or not foot then
            elseif dist>5 and dist<60 then a.h.WalkSpeed=math.max(a.h.WalkSpeed,hurt and 10 or 17.5) end
            if a.since then goal=a.r.Position end
            if not foot and visible and s.park and not calm and (s.pace or 0)>12 then
                local rel=s.park.CFrame:PointToObjectSpace(a.r.Position)
                if math.abs(rel.X)<6.8 and math.abs(rel.Z)<32 then
                    local sign=rel.X<0 and -1 or 1
                    goal=s.park.CFrame*V(sign*11,1,rel.Z)
                    a.h.WalkSpeed=flinch and 3 or 19
                    a.dodge=t+.38
                end
            end
            local canFire=Cops.mayFire(stars,foot,hands,calm,visible,dist,flinch or t<(a.dodge or 0) or (not foot and (not s.park or stale)),a.gun)
            local firing=canFire and t>=(a.reload or 0) and not (a.corner and t<(a.hide or 0))
            -- Stop walking for the aimed part of the burst. Face the actual
            -- suspect, not the next path waypoint. Release rotation on pursuit.
            -- R69: they fire on the run. Only behind the open door of the patrol car does an officer stand still; everywhere
            -- else the legs keep going while a physical constraint turns the body to the suspect.
            local stand=firing and a.home and t-a.out<2.2 and (a.r.Position-goal).Magnitude<2.4
            local face=a.face
            if not face then
                local at=Instance.new("Attachment") at.Name="Face" at.Parent=a.r
                face=Instance.new("AlignOrientation") face.Mode=Enum.OrientationAlignmentMode.OneAttachment face.Attachment0=at
                face.MaxTorque=1e6 face.Responsiveness=32 face.Enabled=false face.Parent=a.r a.face=face
            end
            a.h.AutoRotate=not firing
            if firing then
                local at=a.r.Position
                local flat=V(target.X-at.X,0,target.Z-at.Z)
                if flat.Magnitude>.5 then face.CFrame=CFrame.lookAt(Vector3.zero,flat) end
                if not stand then a.h.WalkSpeed=flinch and 3 or (hurt and 8 or dist>34 and 15 or 12.5) end
            end
            if face.Enabled~=(firing==true) then face.Enabled=firing==true end
            if stand then a.h:MoveTo(a.r.Position)
            else
                -- reached his place: on to the next one, never a target standing in the open
                if firing and (goal-a.r.Position).Magnitude<3.5 then
                    if t>=(a.sideAt or 0) then a.sideAt=t+1.1+math.random()*.8 a.sideWay=(a.sideWay or (a.slot%2==0 and 1 or -1))*-1 end
                    local flat=V(target.X-a.r.Position.X,0,target.Z-a.r.Position.Z)
                    if flat.Magnitude>1 then goal=a.r.Position+flat.Unit:Cross(V(0,1,0))*a.sideWay*9+flat.Unit*(dist>20 and 3 or -3) end
                end
                pursue(a,goal,t,filter,s)
            end
            local facing=dist>.1 and a.r.CFrame.LookVector:Dot((target-a.r.Position).Unit)>.42
            if _G.NYDCopTrace then _G.NYDCopTrace(a,visible,calm,canFire,firing,facing,dist,hands,t-(a.reload or 0),a.aimAt and t-a.aimAt,t-a.fire,s,ray) end -- for the engine tests
            -- a colleague in the line of fire: he steps aside first, the burst is not spent on it
            if firing and facing and a.aimAt and t>=a.aimAt and t>=a.fire and not p:GetAttribute("Down") then
                local at=from+delta.Unit*1.9-V(0,.3,0) local r=workspace:Raycast(at,target-at,filter) local m=r and not r.Instance:IsDescendantOf(char) and r.Instance:FindFirstAncestorOfClass("Model")
                if m and m:FindFirstChildOfClass("Humanoid") then if t>=(a.shy or 0) then a.shy=t+1.2 a.postTill=0 end continue end
            end
            if Cops.trigger(p,a,t,firing and facing,stars) then
                local muzzle=from+delta.Unit*1.9-V(0,.3,0) -- from the shoulder: the arm itself is raised only on the devices
                local aim=target
                local pace=foot and root.AssemblyLinearVelocity.Magnitude or (s.pace or 0)
                if not foot then
                    aim=s.park.CFrame*Cops.vehicleAim(a,s.park.CFrame:PointToObjectSpace(muzzle),t)
                end
                local chance=Cops.accuracy(dist,pace,not foot,stars,t-(a.aimStart or t),
                    (foot and p:GetAttribute("Crouch")==true) or (not foot and hurt),a.gun)*math.clamp(1.15/math.max(1,s.hot or 1),.22,1)
                local accurate=math.random()<chance
                if accurate then
                    local scale=.07+.002*dist
                    aim+=V(math.random()-.5,math.random()-.5,math.random()-.5)*scale
                else
                    aim+=V(math.random(-5,5),foot and 4.8 or 6.1,math.random(-3,3))
                end
                local direction=aim-muzzle
                if direction.Magnitude<.1 then continue end
                -- A protruding weapon may not bypass cover. Never intentionally
                -- fire through another officer or bystander.
                local lip=workspace:Raycast(from,muzzle-from,filter)
                if lip and lip.Instance~=s.park and lip.Instance~=a.box and not lip.Instance:IsDescendantOf(char) then continue end
                local result=workspace:Raycast(muzzle,direction+direction.Unit*2,filter)
                local hit=result and result.Instance
                if hit and hit~=s.park and not hit:IsDescendantOf(char) then
                    local m=hit:FindFirstAncestorOfClass("Model")
                    if m and m:FindFirstChildOfClass("Humanoid") then a.postTill=0 a.fire=t+.12 continue end -- somebody is in the way: another place
                end
                shot(a,muzzle,result and result.Position or aim)
                a.rounds=(a.rounds or 0)+1
                if a.rounds>=(a.gun=="shotgun" and 6 or a.gun=="rifle" and 24 or 12) then a.rounds=0 a.reload=t+2.55 a.fire=a.reload a.burst=0 end
                local arm=Force.armed(stars,a.gun) local power=Force.power(arm,dist)
                if accurate and hit then
                    if foot and hit:IsDescendantOf(char) then
                        R.damagePlayer(p,human,arm.body*power,muzzle)
                    elseif not foot and hit==s.park then
                        local q=s.park.CFrame:PointToObjectSpace(result.Position)
                        q=V(q.X/3.75,q.Y/2.3,q.Z/8)
                        local health=Force.hit(p,q,s.park.CFrame:VectorToObjectSpace(direction.Unit),arm.damage*power)
                        if health==0 then cleanup(p) pcall(wanted.Invoke,wanted,"bust",p,"wasted") return end
                    end
                end
            end
        end
        if saw and t>=s.seen then s.seen=t+.8 signal("seen",p) end
        local arrived=p:GetAttribute("PatrolAt")
        local stamp=p:GetAttribute("PatrolTime")
        if not stamp or typeof(arrived)~="Vector3" or workspace:GetServerTimeNow()-stamp>6 or (arrived-target).Magnitude>170 then stamp=nil end
        s.hidden=p:GetAttribute("SearchFrom")~=nil -- nobody comes on foot to a man whom nobody can find
        local crew=Force.crew(p)
        local n=crew and 2 or Cops.dispatch(s,stamp,t)
        if crew then arrived=crew end
        if n==2 then
            local vector=V(target.X-arrived.X,0,target.Z-arrived.Z)
            local yaw=p:GetAttribute("PatrolYaw")
            local cf=C(arrived+V(0,2,0))*CFrame.Angles(0,type(yaw)=="number" and -yaw or math.atan2(-vector.X,-vector.Z),0)
            local box=vehicle(s,cf)
            if #s.cars>5 then table.remove(s.cars,2):Destroy() end
            while #s>count-2 do table.remove(s,1).m:Destroy() end
            for _,side in ipairs({1,-1}) do
                local pos=cf*V(side*6.4,1.4,0)
                for _,shift in ipairs({0,5,-5,10,-10}) do
                    local candidate=cf*V(side*6.4,1.4,shift)
                    if #workspace:GetPartBoundsInBox(C(candidate),V(3,5,3))==0 then pos=candidate break end
                end
                deploy(p,s,pos,t,#s+1)
                local a=s[#s] a.home=cf a.box=box
            end
        elseif n==1 and #s<count then
            local at=spawnAt(p,target,root)
            if at then deploy(p,s,at,t,#s+1) end
        end
    end
    while group.Parent do
        for _,p in ipairs(players:GetPlayers()) do
            local ok,err=pcall(tick,p,os.clock())
            if not ok then warn("Midtown patrol",err) end
        end
        task.wait(.15)
    end
end
return Cops
