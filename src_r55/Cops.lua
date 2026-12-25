-- Server-side foot patrol. Camera samples affect spawn placement only.
local Cops={}
local V,C=Vector3.new,CFrame.new
function Cops.count(stars) return math.clamp(stars*2,0,6) end
-- R55 (guns): how dangerous an officer is. Accuracy falls with distance and with the speed of the target.
Cops.DAMAGE={6,9}
function Cops.chance(distance,speed,crouch) return math.clamp((.5-distance*.0048)*(1-.55*math.min(speed or 0,22)/22)*(crouch and .8 or 1),.05,.46) end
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

-- R67: shots from the window of a moving patrol car. Pursuit cars live on the player's device, so it reports the bullet that
-- struck his own car; the pace, the stars and the harm are decided here.
local volley=setmetatable({},{__mode="k"})
function Cops.window(p,q,dir,stars,store)
    if typeof(q)~="Vector3" or typeof(dir)~="Vector3" or q~=q or dir~=dir or dir.Magnitude<.5 or stars<3 then return end
    if p:GetAttribute("OnFoot") or p:GetAttribute("NoCar") or p:GetAttribute("InParking") or p:GetAttribute("InApartment") or p:GetAttribute("SearchFrom") then return end
    local t=os.clock() local w=volley[p]
    if not w or t-w.t>10 then w={t=t,n=0} volley[p]=w end
    if w.n>=16 then return end
    w.n+=1
    q=V(math.clamp(q.X,-1,1),math.clamp(q.Y,-1,1),math.clamp(q.Z,-1,1))
    local code,kind,wheel=Cops.vehicleHit(p:GetAttribute("PatrolDamage") or 0,q,p:GetAttribute("PatrolMid")==true)
    if kind=="tyre" and math.random()<.6 then code,kind,wheel=Cops.vehicleHit(p:GetAttribute("PatrolDamage") or 0,V(q.X,.05,q.Z*.5),false) end
    local health=math.max(0,(p:GetAttribute("CarHealth") or 100)-(kind=="motor" and 3 or 2))
    p:SetAttribute("PatrolDamage",code) p:SetAttribute("CarHealth",health)
    local event=store:FindFirstChild("Foot")
    if event then event:FireClient(p,"patrolImpact",q,dir.Unit,{code,kind,wheel}) end
    return health
end
function Cops.accuracy(dist,speed,car,stars,settle,hurried)
    if not car then return Cops.chance(dist,speed,hurried) end
    return math.clamp(.89-.0038*dist-.0029*math.min(speed,150)+.035*(stars-3)
        -.15*math.max(0,1-settle/1.5)-(hurried and .13 or 0),.20,.91)
end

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

function Cops.mayFire(stars,foot,hands,calm,visible,dist,blocked)
    if blocked or calm or not visible then return false end
    if foot then return (stars>=3 or stars==2 and not hands) and dist<94 end
    return stars>=3 and dist<126
end
function Cops.trigger(a,s,t,hot,stars)
    if a.aims~=hot then a.aims=hot if not a.arm then a.m:SetAttribute("Aim",hot or nil) end end
    if not hot then
        if t-(a.seen or 0)>.55 then a.aimAt=nil a.burst=0 a.turn=nil end
        return false
    end
    a.seen=t
    if not a.aimAt then a.aimStart=t a.aimAt=t+.74+math.random()*.36 a.sure=0 a.burst=0 end
    if t<a.aimAt or t<a.fire then return false end
    if (a.burst or 0)==0 then
        local busy=0 for _,o in ipairs(s) do if o~=a and (o.turn or 0)>t then busy+=1 end end
        if busy>=math.clamp(stars-1,1,3) then return false end
        a.turn=t+1.1
    end
    a.burst=(a.burst or 0)+1 a.sure=(a.sure or 0)+1
    a.fire=t+(a.burst==1 and .26 or 1.55+math.random()*.78)
    if a.burst>=2 then a.burst=0 end
    return true
end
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
function Cops.dispatch(s,stamp,t)
    if stamp and stamp>(s.stamp or 0) then
        s.stamp=stamp s.arrived=true
        return 2
    end
    if not s.arrived and not s.hidden and t-s.start>=40 and t>=(s.nextFoot or 0) then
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
    mount(m,m.Head,C(0,.54,0),V(1.31,.37,1.24),navy)
    mount(m,m.Head,C(0,.4,-.64),V(1.24,.08,.56),dark)
    mount(m,m.UpperTorso,C(.46,.22,-.54),V(.23,.29,.085),Color3.fromRGB(248,191,73))
    mount(m,m.LowerTorso,C(),V(2.14,.28,1.13),dark)
    local tag=mount(m,m.UpperTorso,C(0,.19,.53),V(1.64,.53,.08),dark)
    local gui=Instance.new("SurfaceGui",tag) gui.Face=Enum.NormalId.Back gui.MaxDistance=85
    local label=Instance.new("TextLabel",gui)
    label.Text="POLICE" label.TextScaled=true label.Font=Enum.Font.GothamBold
    label.BackgroundTransparency=1 label.Size=UDim2.fromScale(1,1) label.TextColor3=Color3.new(1,1,1)
    local pistol=mount(m,m.RightHand,C(0,-.2,-.39),V(.24,.28,1.15),dark)
    pistol.Name="Sidearm" pistol.Transparency=1
    return m
end
function Cops.start(store)
    local R=require(store:WaitForChild("Region"))
    local players=game:GetService("Players")
    local storage=game:GetService("ServerStorage")
    local pathfinding=game:GetService("PathfindingService")
    local debris=game:GetService("Debris")
    local group=Instance.new("Folder",workspace) group.Name="MidtownPatrol"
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
            camera[p]={at=os.clock(),look=look}
        end
    end)
    view.Parent=store
    local wanted=storage:WaitForChild("NYD_Wanted")
    local function signal(op,p)
        local ok,err=pcall(wanted.Invoke,wanted,op,p)
        if not ok then warn("Patrol",err) end
    end
    local function cleanup(p)
        for _,a in ipairs(squads[p] or {}) do if a.h.Health>0 then a.m:Destroy() end end
        if squads[p] then clearCars(squads[p]) end
        squads[p]=nil camera[p]=nil
        if p.Parent then p:SetAttribute("PatrolAt",nil) end
    end
    players.PlayerRemoving:Connect(cleanup)
    local prototype
    repeat
        local ok,obj=pcall(officer,players)
        if ok then prototype=obj else warn("R15 patrol",obj) task.wait(7) end
    until prototype
    local function spawnAt(p,target,root)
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
        m:PivotTo(C(at)) m.Parent=group
        local h,r=m.Humanoid,m.PrimaryPart
        r:SetNetworkOwner(nil)
        local a={m=m,h=h,r=r,out=t,fire=t+1.2+math.random(),repath=0,slot=slot,arm=m:FindFirstChild("RightShoulder",true)}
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
        h.Died:Connect(function()
            debris:AddItem(m,12)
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
        end)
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
        -- police service pistol: a recorded gunshot (R48)
        s.SoundId="rbxassetid://131047803039358" s.Volume=1.5 s.PlaybackSpeed=.97+math.random()*.06 s.RollOffMaxDistance=650 s.RollOffMinDistance=16
        s:Play() debris:AddItem(s,4)
    end
    local function flank(a,target,t,s,filter)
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
        local count=Cops.count(stars)
        -- no weapon in the hand; standing still for a moment (on foot) or a car that does not move
        local hands=char:FindFirstChildOfClass("Tool")==nil
        if foot then
            local v=root.AssemblyLinearVelocity
            if v.X*v.X+v.Z*v.Z>9 or not hands then s.quiet=nil else s.quiet=s.quiet or t end
        else s.quiet=s.still and t-s.still>.6 and s.still or nil end
        local calm=hands and s.quiet~=nil and t-s.quiet>.5
        -- with one or two stars nobody shoots at an unarmed man on foot: they run after him
        local shoot=stars>=3 or stars==2 and foot and not hands
        -- he drives off: back into the patrol car, which joins the chase again
        local gone=not foot and (s.pace or 0)>22
        local saw=false
        for i=#s,1,-1 do
            local a=s[i]
            local dist=(a.r.Position-target).Magnitude
            if not a.m.Parent or a.h.Health<=0 or dist>204 or i>count or a.r.Position.Y< -30 then
                if a.h.Health>0 then a.m:Destroy() end
                table.remove(s,i)
                continue
            end
            local filter=RaycastParams.new()
            filter.FilterDescendantsInstances={a.m}
            if (a.m:GetAttribute("Tased") or 0)>t then
                a.h.AutoRotate=true a.since=nil a.burst=0 a.fire=t+.65
                a.m.Sidearm.Transparency=1
                continue
            end
            local from=a.m.Head.Position
            local delta=target-from
            local ray=workspace:Raycast(from,delta,filter)
            local visible=not stale and dist<135 and (not ray or ray.Instance:IsDescendantOf(char) or (not foot and ray.Instance==s.park) )
            saw=saw or visible
            local homeRange=a.home and (target-a.home.Position).Magnitude or 0
            local receding=homeRange>(a.homeRange or homeRange)+.6
            a.homeRange=homeRange
            if gone and a.home and receding and homeRange>(stars>=3 and 120 or 62) then a.leaving=a.leaving or t elseif a.leaving and (foot or (not gone and dist<62)) then a.leaving=nil end
            if a.leaving then
                -- run to the door; whoever has reached it (or is out of time) gets in
                a.h.AutoRotate=true a.since=nil a.burst=0 a.fire=t+2
                a.m.Sidearm.Transparency=1 a.h.WalkSpeed=20
                local door=a.home*V(a.slot%2==0 and -4.6 or 4.6,1,-1)
                if (door-a.r.Position).Magnitude<4.5 or t-a.leaving>4.5 or (a.r.Position-target).Magnitude>190 then
                    if a.box and a.box.Parent then local i=table.find(s.cars,a.box) if i then table.remove(s.cars,i) end a.box:Destroy() end
                    a.m:Destroy() table.remove(s,i)
                else pursue(a,door,t,filter,s) end
                continue
            end
            local armed=stars>=2
            local hurt=a.h.Health<55
            local flinch=t<(a.flinch or 0)
            a.h.WalkSpeed=flinch and 3 or (dist>28 and 16 or 10)*(hurt and (.58+.15*math.sin(9*t)) or 1)
            a.m.Sidearm.Transparency=armed and 0 or 1
            if a.arm and not pcall(function() a.arm.C0=a.rest*CFrame.Angles(flinch and -.58 or armed and visible and not calm and t>=(a.reload or 0) and 1.51 or 0,0,0) end) then a.arm=nil end
            if not armed and visible and dist<42 and not a.called then
                a.called=true
                local bubble=Instance.new("BillboardGui",a.m.Head)
                bubble.Size=UDim2.fromOffset(115,28) bubble.StudsOffset=V(0,2,0)
                local text=Instance.new("TextLabel",bubble)
                text.Size=UDim2.fromScale(1,1) text.BackgroundColor3=Color3.fromRGB(31,43,61)
                text.BackgroundTransparency=.15 text.Text="Стоять!" text.TextSize=19 text.Font=Enum.Font.GothamBold
                text.TextColor3=Color3.new(1,1,1) debris:AddItem(bubble,2)
            end
            if Cops.contact(a,t,stars,foot,visible,dist,s.still and t-s.still>.6,calm) then
                cleanup(p) signal("bust",p) return
            end
            local goal=target
            if not foot and s.park then
                local rel=s.park.CFrame:PointToObjectSpace(a.r.Position)
                goal=s.park.CFrame*V(rel.X>0 and 6.8 or -6.8,1,math.clamp(rel.Z,-6,6))
            end
            -- behind the open door first, then round the flank; a suspect who gives up is approached and cuffed
            if armed and visible and shoot and not calm then
                if a.home and t-a.out<4.6 and dist>13 and (a.r.Position-a.home.Position).Magnitude<24 then goal=a.home*V(a.slot%2==0 and -5.6 or 5.6,1,.6)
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
            local canFire=Cops.mayFire(stars,foot,hands,calm,visible,dist,flinch or t<(a.dodge or 0) or (not foot and (not s.park or stale)))
            local firing=canFire and t>=(a.reload or 0) and not (a.corner and t<(a.hide or 0))
            -- Stop walking for the aimed part of the burst. Face the actual
            -- suspect, not the next path waypoint. Release rotation on pursuit.
            local stand=firing and dist>12 and (not foot or dist>18) and
                (t<(a.holdUntil or 0) or (t>=a.fire-.55 and t>=(a.nextHold or 0)))
            if stand and t>=(a.holdUntil or 0) then
                a.holdUntil=t+1.05 a.nextHold=t+1.58
            end
            a.h.AutoRotate=not stand
            if stand then
                local at=a.r.Position
                local flat=V(target.X-at.X,0,target.Z-at.Z)
                a.h:MoveTo(at)
                if flat.Magnitude>.5 then
                    a.r.CFrame=a.r.CFrame:Lerp(CFrame.lookAt(at,at+flat),.74)
                end
            else
                pursue(a,goal,t,filter,s)
            end
            local facing=dist>.1 and a.r.CFrame.LookVector:Dot((target-a.r.Position).Unit)>.42
            if Cops.trigger(a,s,t,firing and facing,stars) then
                local muzzle=a.m.Sidearm.CFrame*V(0,0,-.55)
                local aim=target
                local pace=foot and root.AssemblyLinearVelocity.Magnitude or (s.pace or 0)
                if not foot then
                    aim=s.park.CFrame*Cops.vehicleAim(a,s.park.CFrame:PointToObjectSpace(muzzle),t)
                end
                local chance=Cops.accuracy(dist,pace,not foot,stars,t-(a.aimStart or t),
                    (foot and p:GetAttribute("Crouch")==true) or (not foot and (hurt or not stand)))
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
                if lip and lip.Instance~=s.park and not lip.Instance:IsDescendantOf(char) then continue end
                local result=workspace:Raycast(muzzle,direction+direction.Unit*2,filter)
                local hit=result and result.Instance
                if hit and hit~=s.park and not hit:IsDescendantOf(char) then
                    local m=hit:FindFirstAncestorOfClass("Model")
                    if m and m:FindFirstChildOfClass("Humanoid") then continue end
                end
                shot(a,muzzle,result and result.Position or aim)
                a.rounds=(a.rounds or 0)+1
                if a.rounds>=10 then a.rounds=0 a.reload=t+2.55 a.fire=a.reload a.burst=0 end
                if accurate and hit then
                    if foot and hit:IsDescendantOf(char) then
                        R.damagePlayer(p,human,math.random(Cops.DAMAGE[1],Cops.DAMAGE[2]),muzzle)
                    elseif not foot and hit==s.park then
                        local q=s.park.CFrame:PointToObjectSpace(result.Position)
                        q=V(q.X/3.75,q.Y/2.3,q.Z/8)
                        local code,kind,wheel=Cops.vehicleHit(p:GetAttribute("PatrolDamage") or 0,q,p:GetAttribute("PatrolMid")==true)
                        local health=math.max(0,(p:GetAttribute("CarHealth") or 100)-(kind=="motor" and 6 or 4))
                        p:SetAttribute("PatrolDamage",code)
                        p:SetAttribute("CarHealth",health)
                        local event=store:FindFirstChild("Foot")
                        if event then event:FireClient(p,"patrolImpact",q,s.park.CFrame:VectorToObjectSpace(direction.Unit),{code,kind,wheel}) end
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
        local n=Cops.dispatch(s,stamp,t)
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
