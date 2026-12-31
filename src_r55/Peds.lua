-- Shared R15 wardrobe. Clients own the walking actors and short-lived ragdolls.
local Peds={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local actors=setmetatable({},{__mode="k"})
local function bank()
    return game:GetService("ReplicatedStorage"):FindFirstChild("MidtownPeople")
end
function Peds.prepare()
    if bank() then return end
    local templates=Instance.new("Folder")
    templates.Name="MidtownPeople"
    templates.Parent=game:GetService("ReplicatedStorage")
    local rng=Random.new()
    local skin={0xEAB98D,0xC58D68,0x89543E,0xEACAA8,0xA3684A,0x754533}
    local shirts={0x314251,0x775D4D,0x375850,0x8B4143,0xBDC5BC,0x515C78,0xC69B68}
    local accessories={}
    -- R70: people of a city, not a fancy dress party (the free list also has a duck's face), and no hair made for a tiny head
    local plain={Hat={"cap","fedora","beanie","hat"},HairAccessory={"hair"},FaceAccessory={"shades","glasses","visor"}}
    local function fits(kind,name)
        local words=plain[kind] if not words then return true end
        name=string.lower(tostring(name or ""))
        if string.find(name,"^hair%-") or string.find(name,"duck") or string.find(name,"mask") then return false end
        for _,w in ipairs(words) do if string.find(name,w,1,true) then return true end end
        return false
    end
    for _,kind in ipairs({"Hat","HairAccessory","Shirt","Pants","FaceAccessory"}) do
        task.spawn(function()
            pcall(function()
                local p=CatalogSearchParams.new()
                p.CreatorName="Roblox" p.MaxPrice=0 p.IncludeOffSale=false
                p.AssetTypes={Enum.AvatarAssetType[kind]}
                local list=game:GetService("AvatarEditorService"):SearchCatalogAsync(p):GetCurrentPage()
                local ids={}
                for _,item in ipairs(list) do
                    if item.Price==0 and item.CreatorName=="Roblox" and item.Id and fits(kind,item.Name) then table.insert(ids,item.Id) end
                end
                if #ids>0 then accessories[kind]=ids end
            end)
        end)
    end
    local function pick(key,default)
        local a=accessories[key] or default
        if a then return a[rng:NextInteger(1,#a)] end
    end
    local function rgb(c) return Color3.fromRGB(math.floor(c/65536),math.floor(c/256)%256,c%256) end
    local players=game:GetService("Players")
    task.spawn(function() -- R78: the sellers of the showrooms (module Showroom): dark suits, plain hair
        local cast=Instance.new("Folder") cast.Name="NYDSellerCast" cast.Parent=game:GetService("ReplicatedStorage")
        for i,q in ipairs({{0x20262F,0x1B2027,0xE0B08C,"376526888",1.02,1},{0x343A46,0x22262E,0xC99672,"48474294",.97,.92},{0x2B2A33,0x1E1D24,0x8A583F,"63690008",1.04,1}}) do
            local d=Instance.new("HumanoidDescription") local coat,face=rgb(q[1]),rgb(q[3])
            d.HeadColor=face d.TorsoColor=coat d.LeftArmColor=coat d.RightArmColor=coat d.LeftLegColor=rgb(q[2]) d.RightLegColor=d.LeftLegColor d.HeightScale=q[5] d.WidthScale=q[6] d.HairAccessory=q[4]
            local ok,m=pcall(function() return players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15) end)
            if not ok then d.HairAccessory="" ok,m=pcall(function() return players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15) end) end
            d:Destroy()
            if ok and m and m:FindFirstChild("HumanoidRootPart") then
                for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored=p.Name=="HumanoidRootPart" p.CanCollide=false p.CanTouch=false elseif p:IsA("LuaSourceContainer") then p:Destroy() end end
                for _,n in ipairs({"LeftHand","RightHand"}) do local p=m:FindFirstChild(n) if p then p:SetAttribute("Skin",face) end end
                m.PrimaryPart=m.HumanoidRootPart m.Name="Seller"..i require(script.Parent.Cast).dress(m,({"graphite","midnight","tux"})[i]) m.Parent=cast
            else warn("[NYD] showrooms: no figure "..i) end
        end
    end)
    for i=1,10 do
        local d=Instance.new("HumanoidDescription")
        local face=rgb(pick("",skin))
        d.HeadColor=face d.LeftArmColor=face d.RightArmColor=face
        d.TorsoColor=rgb(shirts[1+i%#shirts])
        d.LeftLegColor=rgb(i%2==0 and 0x304353 or 0x322F36) d.RightLegColor=d.LeftLegColor
        d.HeightScale=rng:NextNumber(.96,1.05) d.WidthScale=rng:NextNumber(.88,1)
        if i%4==0 and accessories.Hat then d.HatAccessory=tostring(pick("Hat"))
        else d.HairAccessory=tostring(pick("HairAccessory",{63690008,48474294,376526888,62241601})) end
        if i%3==0 and accessories.FaceAccessory then d.FaceAccessory=tostring(pick("FaceAccessory")) end
        d.Shirt=pick("Shirt",{382538503,398633812,144076358})
        d.Pants=pick("Pants",{398633584,382537569})
        local function create()
            return players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
        end
        local ok,model=pcall(create)
        if not ok then
            d.HatAccessory="" d.HairAccessory="" d.FaceAccessory="" d.Shirt=0 d.Pants=0
            ok,model=pcall(create)
        end
        d:Destroy()
        if ok and model and model:FindFirstChild("HumanoidRootPart") then
            local root=model.HumanoidRootPart
            model.PrimaryPart=root
            local h=model:FindFirstChildOfClass("Humanoid")
            h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
            h.BreakJointsOnDeath=false h.RequiresNeck=false h.EvaluateStateMachine=false h.AutoRotate=false
            for _,p in ipairs(model:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.Anchored=p==root p.CanCollide=false p.CanTouch=false p.CanQuery=true
                    p.Massless=p~=root p.CastShadow=i%2==0
                elseif p:IsA("LuaSourceContainer") then p:Destroy() end
            end
            model:SetAttribute("Lift",math.max(2.65,h.HipHeight+root.Size.Y*.5))
            model.Name="Walker"..i model.Parent=templates
        else warn("Midtown: R15 template unavailable",i) end
        task.wait(.36)
    end
end
local anims={talk=507766666,duck=507766666,walk=507777826,idle=507766666,sit=2506281703,run=507767714,phone=507777826,paper=507766666,stroll=507777826}
-- Playback rates matched to the real ground speed (default R15 clips are authored for ~16 studs/s).
local rates={walk=.36,phone=.3,stroll=.3,run=.78,idle=1,paper=.6,sit=1}
local function prop(model,kind)
    local hand=model:FindFirstChild("RightHand")
    if not hand then return end
    local p=Instance.new("Part")
    p.Name="Prop" p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Massless=true p.CastShadow=false
    if kind=="phone" then
        p.Size=Vector3.new(.32,.62,.06) p.Color=Color3.fromRGB(20,22,26) p.Material=Enum.Material.Glass
        p.CFrame=hand.CFrame*C(0,-.25,-.12)*A(-.4,0,0)
        local screen=Instance.new("Part") screen.Size=Vector3.new(.26,.5,.02) screen.Material=Enum.Material.Neon
        screen.Color=Color3.fromRGB(150,200,255) screen.CanCollide=false screen.CanQuery=false screen.Massless=true
        screen.CFrame=p.CFrame*C(0,0,-.035) screen.Parent=p
        local w=Instance.new("WeldConstraint") w.Part0=p w.Part1=screen w.Parent=screen
    else
        p.Size=Vector3.new(1.7,1.15,.04) p.Color=Color3.fromRGB(226,222,210) p.Material=Enum.Material.SmoothPlastic
        p.CFrame=hand.CFrame*C(-.75,-.1,-.45)*A(-.25,0,0)
    end
    local w=Instance.new("WeldConstraint") w.Part0=hand w.Part1=p w.Parent=p
    p.Parent=model
    return p
end
function Peds.pose(model,action,rate)
    local a=actors[model]
if not a or a.down and not a.up or a.driver then return end
    local speed=rate or rates[action] or 1
    if action==a.current then
        -- A wet-weather walker keeps the same existing animation track. Rate changes
        -- are quantized, and the original authored rate is restored exactly on clear weather.
        local track=a.tracks[action]
        if track and a.rate~=speed and (not rate or math.abs((a.rate or speed)-speed)>.025) then
            track:AdjustSpeed(speed) a.rate=speed
        end
        return
    end
    if a.current and a.tracks[a.current] then a.tracks[a.current]:Stop(.16) end
    a.current=action
    for _,joint in ipairs(a.arms) do
        joint[1].C0=joint[2]*(action=="talk" and joint[3]==1 and A(.9,-.26,.42) or
            action=="duck" and A(2.58,0,-joint[3]*.27) or
            action=="hands" and A(math.rad(150),0,joint[3]*.28) or
            action=="cash" and A(1.42,0,joint[3]*.19) or
            action=="phone" and joint[3]==1 and A(1.75,.15,.55) or
            action=="paper" and A(1.25,0,joint[3]*-.32) or C())
    end
    if (action=="phone" or action=="paper") and not a.prop then a.prop=prop(model,action) end
    if a.prop and action~="phone" and action~="paper" then a.prop:Destroy() a.prop=nil end
    if not anims[action] then return end
    if not a.tracks[action] then
        local clip=Instance.new("Animation")
        clip.AnimationId="rbxassetid://"..anims[action]
        local ok,track=pcall(function() return a.animator:LoadAnimation(clip) end)
        clip:Destroy()
        if not ok then return end
        track.Looped=true a.tracks[action]=track
    end
    a.rate=speed a.tracks[action]:Play(.18,1,speed)
end
function Peds.actor(parent,id,cf,action)
    local shelf=bank()
    if not shelf then return end
    local options=shelf:GetChildren()
    if #options==0 then return end
    local model=options[1+(id-1)%#options]:Clone()
    local h=model:FindFirstChildOfClass("Humanoid")
    local root=model:FindFirstChild("HumanoidRootPart")
    if not h or not root or not model:GetAttribute("Lift") then model:Destroy() return end
    model.PrimaryPart=root
    local anim=h:FindFirstChildOfClass("Animator") or Instance.new("Animator",h)
    local a={animator=anim,arms={},tracks={}}
    for _,part in ipairs(model:GetDescendants()) do
        if part:IsA("Motor6D") and (part.Name=="LeftShoulder" or part.Name=="RightShoulder") then
            table.insert(a.arms,{part,part.C0,part.Name=="LeftShoulder" and -1 or 1})
        end
    end
    local neck=model:FindFirstChild("Neck",true)
    if neck and neck:IsA("Motor6D") then a.neck=neck a.neutral=neck.C0 end
    actors[model]=a
    model:SetAttribute("Pedestrian",true)
    model:PivotTo(cf*C(0,model:GetAttribute("Lift"),0))
    model.Parent=parent
    Peds.pose(model,action)
    return model
end
-- R102: nobody in this city dies. Whoever is hit falls, gets up and runs; the driver of a shot or burning car gets out and runs too.
-- The way of a runner: onto the pavement if he stands on the road, then along whatever is free, away from the danger.
local function way(from,away,length)
    local clear=Peds.clear or function() return true end
    local pts={from}
    local function dot(d) return away and d:Dot(away) or 0 end
    if not clear(from,.4) then
        local best,score
        for _,r in ipairs({7,12,18,26,36}) do
            for i=0,11 do
                local a=i*math.pi/6 local d=V(math.sin(a),0,math.cos(a)) local q=from+d*r
                if clear(q,1) then local k=dot(d)*8-r*.2 if not score or k>score then best,score=q,k end end
            end
            if best then break end
        end
        if best then pts[2]=best from=best end
    end
    local best,score
    for i=0,15 do
        local a=i*math.pi/8 local d=V(math.sin(a),0,math.cos(a)) local free=0
        for k=1,7 do if not clear(from+d*(k*length/7),.8) then break end free=k end
        local k=free+dot(d)*1.7
        if free>0 and (not score or k>score) then best,score=from+d*(free*length/7),k end
    end
    pts[#pts+1]=best or from+(away and away.Magnitude>.1 and away.Unit or V(0,0,1))*8
    return pts
end
-- one step along the way: place on the ground, direction, and whether he has arrived
local function follow(w,dt,speed)
    local go=dt*speed
    while go>0 do
        local to=w[w.i+1] if not to then return w.at,w.dir,true end
        local d=V(to.X-w.at.X,0,to.Z-w.at.Z) local l=d.Magnitude
        if l>.05 then w.dir=d.Unit end
        if l>go then w.at+=w.dir*go go=0 else w.at=V(to.X,w.at.Y,to.Z) w.i+=1 go-=l end
    end
    return w.at,w.dir,false
end
Peds.way,Peds.follow=way,follow
function Peds.driverPool(G,parent)
local folder=Instance.new("Folder")folder.Name="TrafficPeople"folder.Parent=parent
local pool,live={},{}local total=0
local wardrobeCache=setmetatable({},{__mode="k"})
local P={folder=folder}
local roles={LowerTorso={"Root","HumanoidRootPart"},UpperTorso={"Waist","LowerTorso"},Head={"Neck","UpperTorso"},
LeftUpperArm={"LeftShoulder","UpperTorso"},RightUpperArm={"RightShoulder","UpperTorso"},
LeftLowerArm={"LeftElbow","LeftUpperArm"},RightLowerArm={"RightElbow","RightUpperArm"},
LeftHand={"LeftWrist","LeftLowerArm"},RightHand={"RightWrist","RightLowerArm"},
LeftUpperLeg={"LeftHip","LowerTorso"},RightUpperLeg={"RightHip","LowerTorso"},
LeftLowerLeg={"LeftKnee","LeftUpperLeg"},RightLowerLeg={"RightKnee","RightUpperLeg"},
LeftFoot={"LeftAnkle","LeftLowerLeg"},RightFoot={"RightAnkle","RightLowerLeg"}}
local function applyJoint(j,turn)
j.turn=turn
if j.constraint then j.motor.Transform=turn else j.motor.C0=j.c0*turn end
end
local function visualOnly(rec)
for _,p in ipairs(rec.model:GetDescendants())do if p:IsA("BasePart")then
p.Anchored=true p.CanCollide=false p.CanTouch=false p.CastShadow=false p.Massless=p~=rec.root
end end
end
local function neutral(rec)
for _,j in pairs(rec.joints)do
if not j.constraint then j.motor.Transform=CFrame.identity end
applyJoint(j,CFrame.identity)
end
end
-- R124: `rest` lets the builder stop for a frame between two steps; a person put together at once took up to 6 ms of the frame he was needed in
local function rig(source,rest)
rest=rest or function()end
local m=source:Clone()rest()local h=m:FindFirstChildOfClass("Humanoid")local root=m:FindFirstChild("HumanoidRootPart")
if not h or h.RigType~=Enum.HumanoidRigType.R15 or not root then m:Destroy()return end
local joints={}local meshN=0 local parts={}local connected={[root]=true}
for _,p in ipairs(m:GetDescendants())do
if p:IsA("MeshPart")then meshN+=1 end
if p:IsA("Motor6D")and p.Part0 and p.Part1 then
local role=roles[p.Part1.Name]
if role and p.Part0.Name==role[2]then p.Enabled=false joints[role[1]]={motor=p,p0=p.Part0,p1=p.Part1,c0=p.C0,c1=p.C1,turn=CFrame.identity}connected[p.Part1]=true end
elseif p:IsA("AnimationConstraint")and p.Attachment0 and p.Attachment1 then
local a0,a1=p.Attachment0,p.Attachment1 local b0,b1=a0.Parent,a1.Parent
local role=b1 and roles[b1.Name]
if role and b0 and b0.Name==role[2]then
p.IsKinematic=true p.Enabled=false
joints[role[1]]={motor=p,constraint=true,p0=b0,p1=b1,a0=a0,a1=a1,c0=a0.CFrame,c1=a1.CFrame,turn=CFrame.identity}connected[b1]=true
end
end
if p:IsA("BasePart")then
p.Anchored=true p.CanCollide=false p.CanTouch=false p.CastShadow=false p.Massless=p~=root parts[#parts+1]=p
end
end
for _,name in ipairs({"Root","Waist","Neck","LeftShoulder","RightShoulder","LeftElbow","RightElbow","LeftWrist","RightWrist","LeftHip","RightHip","LeftKnee","RightKnee","LeftAnkle","RightAnkle"})do
if not joints[name]then m:Destroy()return end
end
if meshN<10 then m:Destroy()return end
rest()
local links={}
-- A moment in the world: only there the engine gives an accessory its real size and place (on the shelf it lies up to 28 studs away).
m:PivotTo(C(0,3000,0))m.Parent=workspace
-- R70: the engine makes a new weld for an accessory each time its owner enters the world, and the place of a hat in a model that
-- was never there is unknown: hats, hair and glasses hung in the air over the cars. Here they stop being accessories: a plain
-- part of the figure, set on its attachment.
for _,acc in ipairs(m:GetDescendants())do if acc:IsA("Accoutrement")then
local handle=acc:FindFirstChild("Handle")
if handle and handle:IsA("BasePart")and not handle:FindFirstChildWhichIsA("BaseWrap")then
local at,spot,body
for _,k in ipairs(handle:GetChildren())do if not body and k:IsA("Attachment")then
for p in pairs(connected)do local s=p~=handle and p:FindFirstChild(k.Name)if s and s:IsA("Attachment")then at=k spot=s body=p break end end
end end
local offset=body and spot.CFrame*at.CFrame:Inverse()
if offset and offset.Position.Magnitude>1.9 then body=nil end -- never a hat in the air: rather none
if body then links[#links+1]={part=handle,body=body,offset=offset}
for _,w in ipairs(handle:GetDescendants())do if w:IsA("JointInstance")or w:IsA("WeldConstraint")then w:Destroy()end end
handle.Name="Worn"handle.Parent=m connected[handle]=true
else local i=table.find(parts,handle)if i then table.remove(parts,i)end end
else for i=#parts,1,-1 do if parts[i]:IsDescendantOf(acc)then table.remove(parts,i)end end end
acc:Destroy()
end end
m.Parent=nil
rest()
local welds={}for _,w in ipairs(m:GetDescendants())do if w:IsA("Weld")or w:IsA("WeldConstraint")then welds[#welds+1]=w end end
for _,p in ipairs(parts)do if not connected[p]then
local body,weld,reverse
for _,w in ipairs(welds)do
do
if w.Part0==p and connected[w.Part1]then body=w.Part1 weld=w reverse=false break
elseif w.Part1==p and connected[w.Part0]then body=w.Part0 weld=w reverse=true break end
end
end
if not body then m:Destroy()return end
links[#links+1]={part=p,body=body,weld=weld:IsA("Weld")and weld or nil,reverse=reverse,offset=body.CFrame:ToObjectSpace(p.CFrame)}
weld.Enabled=false -- R67: hair and hats are placed like every other part; a live weld could leave them hanging in the air
end end
local animator=h:FindFirstChildOfClass("Animator")if animator then animator:Destroy()end
h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None h.BreakJointsOnDeath=false h.RequiresNeck=false
h.EvaluateStateMachine=false h.AutoRotate=false
m.PrimaryPart=root m.Name="TrafficDriver"m:SetAttribute("NYDTrafficDriver",true)
return{model=m,root=root,joints=joints,parts=parts,links=links,frames={},source=source.Name,meshN=meshN,scale=1}
end
local function retarget(rec,s)
neutral(rec)
if math.abs(s-rec.scale)>.001 then
rec.model:ScaleTo(s)rec.scale=s
for _,j in pairs(rec.joints)do
j.c0=j.constraint and j.a0.CFrame or j.motor.C0
j.c1=j.constraint and j.a1.CFrame or j.motor.C1
end
end
end
local function poseJoint(rec,name,turn)
applyJoint(rec.joints[name],turn)
end
local function child(cf,j)return cf*j.c0*j.turn*j.c1:Inverse()end
local order={"Root","Waist","Neck","LeftShoulder","RightShoulder","LeftElbow","RightElbow","LeftWrist","RightWrist","LeftHip","RightHip","LeftKnee","RightKnee","LeftAnkle","RightAnkle"}
local function poseFrames(rec)
local by={[rec.root]=CFrame.identity}
for _,name in ipairs(order)do local j=rec.joints[name]by[j.p1]=child(assert(by[j.p0]),j)end
for _,link in ipairs(rec.links)do
local cf=link.offset
if link.weld and link.weld.Parent then
local w=link.weld
cf=link.reverse and w.C0*w.C1:Inverse()or w.C1*w.C0:Inverse()
else cf=C(cf.Position*rec.scale)*cf.Rotation end
by[link.part]=assert(by[link.body])*cf
end
for i,p in ipairs(rec.parts)do rec.frames[i]=assert(by[p])end
end
local function driverFrame(rec,cf,initial)
if initial then
for i,p in ipairs(rec.parts)do p.CFrame=cf*rec.frames[i]end
else G.glideDriverParts(rec.parts,rec.frames,cf)end
end
local function fromTo(a,b)
if a.Magnitude<.001 or b.Magnitude<.001 then return C()end
a,b=a.Unit,b.Unit local dot=math.clamp(a:Dot(b),-1,1)local axis=a:Cross(b)
if axis.Magnitude<.001 then
if dot>0 then return C()end
axis=a:Cross(math.abs(a.X)<.8 and V(1,0,0)or V(0,0,1))
end
return CFrame.fromAxisAngle(axis.Unit,math.acos(dot))
end
local function aimJoint(cf,j,next,target)
local at=cf*j.c0
local off=(j.c1:Inverse()*next.c0).Position
applyJoint(j,fromTo(off,at:PointToObjectSpace(target)))
return child(cf,j)
end
-- one arm: the hand comes to `target` (in the frame of the root), the elbow bends down and out
local function reach(rec,side,target,down)
local j=rec.joints local torso=child(child(C(),j.Root),j.Waist)
local sign=side=="Left"and -1 or 1
local shoulder,elbow,wrist=j[side.."Shoulder"],j[side.."Elbow"],j[side.."Wrist"]
local shoulderAt=(torso*shoulder.c0).Position
if type(target)=="function"then target=target(shoulderAt)end
local len1=(shoulder.c1:Inverse()*elbow.c0).Position.Magnitude
local len2=(elbow.c1:Inverse()*wrist.c0).Position.Magnitude
local wristTarget=target
for _=1,2 do
local d=wristTarget-shoulderAt
if d.Magnitude<.001 then d=V(0,-1,0)end
local direction=d.Unit
local distance=math.clamp(d.Magnitude,math.abs(len1-len2)+.01,math.max(math.abs(len1-len2)+.011,len1+len2-.015))
local along=(len1*len1-len2*len2+distance*distance)/(2*distance)
local bend=V(sign*.32,-1,.10)local perpendicular=bend-direction*bend:Dot(direction)
if perpendicular.Magnitude<.001 then perpendicular=V(sign,0,0)end
local elbowAt=shoulderAt+direction*along+perpendicular.Unit*math.sqrt(math.max(0,len1*len1-along*along))
local upper=aimJoint(torso,shoulder,elbow,elbowAt)
local lower=aimJoint(upper,elbow,wrist,shoulderAt+direction*distance)
applyJoint(wrist,A(-.08*(1-down),0,-sign*.10*(1-down)))
wristTarget-=child(lower,wrist).Position-target
end
end
local function arms(rec,angle,down)
local center=rec.at:PointToObjectSpace(rec.wheel)
for _,side in ipairs({"Left","Right"})do
local sign=side=="Left"and -1 or 1
local across=V(math.cos(angle),math.sin(angle),0)
local desired=center+across*(rec.radius*.87*sign)+V(0,rec.radius*.22,.08)
reach(rec,side,function(shoulderAt)return desired:Lerp(shoulderAt+V(sign*.15,-.82*rec.scale,-.25*rec.scale),down)end,down)
end
end
-- R102: startled: he leans back and holds his hands before his face (k 0..1), instead of falling on the wheel
local function startle(rec,k)
if k<=0 then return end
for _,side in ipairs({"Left","Right"})do
local sign=side=="Left"and -1 or 1
local s,e=rec.joints[side.."Shoulder"],rec.joints[side.."Elbow"]
applyJoint(s,s.turn:Lerp(A(1.5,0,sign*.12),k))applyJoint(e,e.turn:Lerp(A(1.5,0,0),k))
end
end
-- running on his own feet: phase in radians, k 0 standing .. 1 running
local function stride(rec,phase,k)
local s,c=math.sin(phase),math.cos(phase)
poseJoint(rec,"Root",A(-.1*k,0,0))poseJoint(rec,"Waist",A(-.1*k,s*.12*k,0))poseJoint(rec,"Neck",A(.16*k,-s*.1*k,0))
poseJoint(rec,"LeftHip",A((.18+s*.92)*k,0,0))poseJoint(rec,"RightHip",A((.18-s*.92)*k,0,0))
poseJoint(rec,"LeftKnee",A(-(.28+1.15*math.max(0,c))*k,0,0))poseJoint(rec,"RightKnee",A(-(.28+1.15*math.max(0,-c))*k,0,0))
poseJoint(rec,"LeftAnkle",A(.1*k,0,0))poseJoint(rec,"RightAnkle",A(.1*k,0,0))
poseJoint(rec,"LeftShoulder",A((.1-s*.95)*k,0,-.06))poseJoint(rec,"RightShoulder",A((.1+s*.95)*k,0,.06))
poseJoint(rec,"LeftElbow",A(1.45*k,0,0))poseJoint(rec,"RightElbow",A(1.45*k,0,0))
poseJoint(rec,"LeftWrist",A(0,0,0))poseJoint(rec,"RightWrist",A(0,0,0))
end
local function seat(rec,a,obj)
local dims=obj:GetAttribute("NYDDriverDims")or V(7,4.7,16)
local wheel=obj:GetAttribute("NYDDriverWheel")or V(-1.3,2.7,-1.7)
local radius=obj:GetAttribute("NYDDriverRadius")or .64
local seatZ=obj:GetAttribute("NYDDriverSeatZ")or wheel.Z+1.55
local s=math.clamp(math.min(dims.Y*.19,(dims.X*.5-math.abs(wheel.X)-.28)/1.95),.6,1.0) -- R96: the shoulder of a big man stuck out through the door
retarget(rec,s)
local rootY=math.max(.65,math.min(wheel.Y-.92*s,dims.Y-2.40*s))
local j=rec.joints
local reach=(j.LeftShoulder.c1:Inverse()*j.LeftElbow.c0).Position.Magnitude+(j.LeftElbow.c1:Inverse()*j.LeftWrist.c0).Position.Magnitude
seatZ=wheel.Z+math.min(seatZ-wheel.Z,math.max(.65,reach*.84))
-- Fit the actual scaled legs once at entry. Taller walkers used to put
-- both feet below the underbody in the smaller cars. Preserve ankle pitch
-- and solve at the native joints rather than moving the foot meshes.
local pelvis=child(C(),j.Root)
local function legs(bend)
    local minimum=math.huge
    for _,side in ipairs({"Left","Right"}) do
        local sign=side=="Left" and -1 or 1
        local hip,knee,ankle=j[side.."Hip"],j[side.."Knee"],j[side.."Ankle"]
        applyJoint(hip,A(math.rad(88+bend*.24),0,-sign*.035))
        applyJoint(knee,A(math.rad(-82+bend*.76),0,0))
        applyJoint(ankle,A(math.rad(-6-bend),0,0))
        local foot=child(child(child(pelvis,hip),knee),ankle)
        local size=ankle.p1.Size
        local half=(math.abs(foot.RightVector.Y)*size.X+math.abs(foot.UpVector.Y)*size.Y+math.abs(foot.LookVector.Y)*size.Z)*.5
        minimum=math.min(minimum,foot.Y-half)
    end
    return minimum
end
local floorY=math.clamp(dims.Y*.062,.19,.39)
local bottom=legs(0)
if bottom+rootY<floorY then
    local low,high=0,51
    for pass=1,5 do
        local bend=(low+high)*.5
        if legs(bend)+rootY<floorY then low=bend else high=bend end
    end
    bottom=legs(high)
    rootY+=math.clamp(floorY-rootY-bottom,0,.26*s)
end
rec.at=C(wheel.X,rootY,seatZ)rec.wheel=wheel rec.radius=radius
rec.sourceWheel=obj:GetAttribute("NYDDriverWheelMeasured")==true
rec.slump=a.driverState=="incapacitated"and 1 or 0 rec.angle=0 rec.phase=0 rec.elapsed=1
rec.lastAngle=0 rec.lastGlance=0 rec.lastSlump=rec.slump
poseJoint(rec,"Waist",A(-.06+.08*rec.slump,0,0))
poseJoint(rec,"Neck",A(.05-.12*rec.slump,0,0))
arms(rec,0,0)startle(rec,rec.slump)poseFrames(rec)
end
local function sources()
local shelf=bank()if not shelf then return{}end
local all,complete={},{}
for _,m in ipairs(shelf:GetChildren())do if m:IsA("Model")and m.PrimaryPart then
all[#all+1]=m
local good=wardrobeCache[m]
if good==nil then
local shirt,pants=false,false
for _,p in ipairs(m:GetDescendants())do
if p:IsA("Shirt")and p.ShirtTemplate~=""then shirt=true
elseif p:IsA("Pants")and p.PantsTemplate~=""then pants=true end
end
good=shirt and pants wardrobeCache[m]=good
end
if good then complete[#complete+1]=m end
end end
table.sort(all,function(a,b)return a.Name<b.Name end)
table.sort(complete,function(a,b)return a.Name<b.Name end)
return#complete>0 and complete or all,all
end
-- R124: people are put together ahead of time, a little every frame, and wait here; `want` are those a car has asked for
local want={}local epoch=0
local function most()return 16+(G.quality or 1)*7+4 end
local function room()
if total<most()then return true end
for _,spare in pairs(pool)do if#spare>0 then local old=table.remove(spare)old.model:Destroy()total-=1 return true end end
return false
end
local function spare(options)
for _,m in ipairs(options)do local bin=pool[m.Name]if bin and#bin>0 then return m end end
end
local function background(work)
local t=os.clock()
return work(function()if os.clock()-t>.0012 then task.wait()t=os.clock()end end)
end
task.spawn(function()
local turn=0
while true do
task.wait(.12)
local ok,why=pcall(function()
local options,all=sources()if#options==0 then return end
local source local name=table.remove(want,1)
if name then for _,m in ipairs(all)do if m.Name==name then source=m end end
else
local waiting=0 for _,bin in pairs(pool)do waiting+=#bin end
if waiting<5 and total<most()then turn+=1 source=options[1+(turn-1)%#options]end
end
if not source or not room()then return end
local era=epoch total+=1 -- his place is taken while he is being put together
local good,rec=pcall(background,function(rest)return rig(source,rest)end)
if era~=epoch then if good and rec then rec.model:Destroy()end -- the quality was changed meanwhile, everybody was sent home
elseif good and rec then local bin=pool[rec.source]or{}pool[rec.source]=bin bin[#bin+1]=rec
else total-=1 if not good then error(rec,0)end end
end)
if not ok and not P.warned then P.warned=true warn("[NYD] driver builder:",why)end
end
end)
function P:attach(a,obj,flow,patient)
if not obj or a.kind==9 or a.spilled then return false end
if a.driverActor and live[a]then return true end
a.driverVisualObj=obj a.driverVisualFlow=flow
local options,all=sources()if#options==0 then return false end
local source
if a.driverSourceEpoch==a.driverEpoch and a.driverSourceName then
for _,m in ipairs(all or options)do if m.Name==a.driverSourceName then source=m break end end
end
local known=source~=nil
source=source or options[1+((a.id or 1)-1)%#options]
if not known and not(pool[source.Name]and#pool[source.Name]>0)then source=spare(options)or source end -- whoever is ready gets behind the wheel
if patient and not(pool[source.Name]and#pool[source.Name]>0)then
if#want<4 and not table.find(want,source.Name)then want[#want+1]=source.Name end
return false
end
local key=source.Name a.driverSourceName=key a.driverSourceEpoch=a.driverEpoch
local bin=pool[key]local rec=bin and table.remove(bin)
if not rec then
if not room()then return false end
rec=rig(source)if not rec then return false end total+=1
end
seat(rec,a,obj)
rec.model:SetAttribute("Pedestrian",true)
rec.model:SetAttribute("NYDDriverId",a.id or 0)
rec.model:SetAttribute("NYDDriverState",a.driverState or "alive")
rec.model:SetAttribute("NYDDriverSource",rec.source)
rec.model:SetAttribute("NYDDriverSeat",rec.at)
rec.model:SetAttribute("NYDDriverWheel",rec.wheel)
rec.model:SetAttribute("NYDDriverWheelMeasured",rec.sourceWheel)
local epoch=a.driverEpoch
driverFrame(rec,(a.driverFrame or obj:GetPivot())*rec.at,true)
rec.model.Parent=folder visualOnly(rec)a.driverActor=rec.model live[a]=rec
actors[rec.model]={driver=true,down=a.driverState=="incapacitated",unavailable=function()
if a.driverActor~=rec.model or a.driverEpoch~=epoch or rec.model.Parent~=folder then return false end
return flow:driverUnavailable(a,rec.model)==true
end}
return true
end
-- R67: only the drivers one can see have a body: the nearest cars, one new body a frame.
local NEAR,MOST={62,85,115,140},{4,6,9,12}
local falls,made={},0
local function hide(rec)
local s=rec.spill rec.spill=nil
rec.model.Parent=nil neutral(rec)
if rec.faint then rec.faint=nil for _,p in ipairs(rec.parts)do p.LocalTransparencyModifier=0 end end
local bin=pool[rec.source]or{}pool[rec.source]=bin bin[#bin+1]=rec
return s
end
-- The driver was hit or his car burns (R102): he is startled, the car rolls out, the door opens, he gets out and runs to the pavement.
-- quick: the car has blown up, he is out of it already.
function P:spill(a,quick)
local rec=live[a]
if not rec then return false end
live[a]=nil a.driverActor=nil a.spilled=true
actors[rec.model]=nil rec.model:SetAttribute("Pedestrian",nil)
local dims=a.obj and a.obj:GetAttribute("NYDDriverDims")or V(7,4.7,16)
rec.spill={t=quick and 9 or 0,a=a,obj=a.obj,car=a.driverFrame or a.obj:GetPivot(),half=dims.X*.5,seat=rec.at,from=rec.slump,quick=quick}
rec.stand=rec.model:FindFirstChildOfClass("Humanoid").HipHeight+rec.root.Size.Y*.5
falls[#falls+1]=rec
if #falls>7 then hide(table.remove(falls,1))end
return true
end
function P:tick(dt,v)
made=0
for i=#falls,1,-1 do
local rec=falls[i]local s=rec.spill
s.t+=dt
local a=s.a local same=a.obj==s.obj and a.obj~=nil and a.obj.Parent~=nil
if s.way then -- on his feet
local at,dir,there=follow(s.way,dt,16.5*(.72+.28*rec.scale))
s.run+=dt
s.face=s.face:Lerp(dir,math.min(1,dt*9))if s.face.Magnitude<.05 then s.face=dir end
stride(rec,s.run*10.4,1)poseFrames(rec)
driverFrame(rec,CFrame.lookAt(at,at+s.face)*C(0,rec.stand+math.abs(math.sin(s.run*10.4))*.14,0),true)
if there or s.run>9 then
s.gone=(s.gone or 0)+dt*2.4 rec.faint=true
for _,p in ipairs(rec.parts)do p.LocalTransparencyModifier=math.min(1,s.gone)end
end
if (s.gone or 0)>=1 or (at.X-v.x)^2+(at.Z-v.z)^2>330^2 then table.remove(falls,i)hide(rec)end
elseif s.out then
s.u=math.min(1,s.u+dt/.62)
local u=s.u local e=u*u*(3-2*u)
stride(rec,0,.4*e)
for name,j in pairs(rec.joints)do applyJoint(j,s.turn[name]:Lerp(j.turn,e))end
poseFrames(rec)
local x0,y0=s.seat.X,s.seat.Y
local side=x0>0 and 1 or -1
local x=x0+(side*(s.half+1.9)-x0)*(1-(1-u)^1.5)
local y=y0+(rec.stand-y0)*e
driverFrame(rec,s.car*C(x,y,s.seat.Z+.4*u)*A(0,-side*1.35*e,0),true)
if same and G.trafficDoor then G.trafficDoor(s.obj,side<0 and"L"or"R",math.min(1.05,u*2.6))end
if u>=1 then
local p=s.car*V(x,0,s.seat.Z+.4)local out=s.car:VectorToWorldSpace(V(side,0,0))
local flee=V(p.X-v.x,0,p.Z-v.z)flee=flee.Magnitude>.5 and flee.Unit or out
local away=out*.8+flee
s.way=way(p,away.Magnitude>.1 and away.Unit or out,46)s.way.i=1 s.way.at=p s.way.dir=out s.face=out s.run=0
end
else
if same and a.driverFrame then s.car=a.driverFrame end
local k=math.min(1,s.t/.2)
rec.slump=math.max(rec.slump,k)
poseJoint(rec,"Waist",A(-.06+.08*rec.slump,0,0))
poseJoint(rec,"Neck",A(.05-.12*rec.slump,0,0))
arms(rec,0,0)startle(rec,rec.slump)poseFrames(rec)
driverFrame(rec,s.car*s.seat,true)
if not same then table.remove(falls,i)hide(rec)
elseif s.t>.45 and(a.velocity<2.5 or s.t>2.2)then
s.out=true s.u=s.quick and .96 or 0 s.turn={}
for name,j in pairs(rec.joints)do s.turn[name]=j.turn end
end
end
end
end
function P:bodies()return falls end
function P:pose(a,at,dt,quality,move,dist)
if not at then return end
local rec=live[a]
local q=math.clamp(quality or 2,1,4)local reach=NEAR[q]
if rec and type(dist)=="number"and dist>(reach+22)^2 then
local obj,flow=a.driverVisualObj,a.driverVisualFlow
self:release(a)a.driverVisualObj=obj a.driverVisualFlow=flow
return
end
if not rec then
if a.spilled or made>0 or not a.driverVisualObj or type(dist)~="number"or dist>reach^2 then return end
local n=0 for _ in pairs(live)do n+=1 end
if n>=MOST[q]then return end
made+=1
self:attach(a,a.driverVisualObj,a.driverVisualFlow,true)rec=live[a]
if not rec then return end
end
local down=a.driverState=="incapacitated"and 1 or 0
local delta=math.min(dt or 0,.1)
local previous=rec.slump rec.slump=math.clamp(rec.slump+(down-rec.slump)*math.min(1,delta*4.5),0,1)
if math.abs(rec.slump-down)<.003 then rec.slump=down end
if previous~=rec.slump then rec.model:SetAttribute("NYDDriverState",a.driverState or "alive")end
rec.elapsed+=delta rec.phase+=delta
local far=type(dist)=="number"and dist>190^2
local interval=far and(quality>=3 and .55 or .85)or quality>=3 and .12 or .23
if rec.elapsed<interval and previous==rec.slump then if move then driverFrame(rec,at*rec.at,false)end return end
rec.elapsed=0
local desired=down==1 and 0 or math.clamp((a.way or 0)*(a.curve and .25 or .07)+(a.desired and a.lane and(a.desired-a.lane)*.025 or 0),-.35,.35)
local angle=rec.angle+(desired-rec.angle)*.35 rec.angle=angle
local glance=(quality>=3 and not far and math.sin(rec.phase*.7+(a.id or 0))*.045 or 0)*(1-rec.slump)
if math.abs(angle-rec.lastAngle)<.004 and math.abs(glance-rec.lastGlance)<.004 and math.abs(rec.slump-rec.lastSlump)<.002 then if move then driverFrame(rec,at*rec.at,false)end return end
rec.lastAngle=angle rec.lastGlance=glance rec.lastSlump=rec.slump
poseJoint(rec,"Waist",A(-.06+.08*rec.slump,0,0))
poseJoint(rec,"Neck",A(.05-.12*rec.slump,glance+angle*.18,0))
arms(rec,angle,0)startle(rec,rec.slump)poseFrames(rec)driverFrame(rec,at*rec.at,false)
end
function P:release(a)
local rec=live[a]live[a]=nil a.driverActor=nil a.driverVisualObj=nil a.driverVisualFlow=nil a.driverVisualRetry=nil
if not rec then return end
actors[rec.model]=nil rec.model:SetAttribute("Pedestrian",nil)rec.model:SetAttribute("NYDDriverId",nil)
rec.model.Parent=nil neutral(rec)
local bin=pool[rec.source]or{}pool[rec.source]=bin bin[#bin+1]=rec
end
-- R71: figures of a scene (module Story): the same people of plain parts, posed by hand
function P:figure(source,rest) -- rest: from a thread of its own, a little every frame (P.background)
local rec=rig(source,rest)if not rec then return end
local h=rec.model:FindFirstChildOfClass("Humanoid")
rec.lift=h.HipHeight+rec.root.Size.Y*.5
for _,p in ipairs(rec.parts)do
local skin=p:GetAttribute("Skin")
p.CastShadow=true
if typeof(skin)=="Color3"then local b=rec.model:FindFirstChildOfClass("BodyColors")
if b then local paint={}for _,q in ipairs(rec.parts)do paint[q]=q.Color end b:Destroy()for q,k in pairs(paint)do q.Color=k end end
p.Color=skin end
end
return rec
end
P.background=background
function P:turn(rec,turns)retarget(rec,1)for name,turn in pairs(turns)do poseJoint(rec,name,turn)end end
function P:reach(rec,side,target)reach(rec,side,target,0)end
function P:set(rec,cf)poseFrames(rec)for i,p in ipairs(rec.parts)do p.CFrame=cf*rec.frames[i]end end
local spots={}
function P:place(rec,cf) local n=#rec.parts for i=1,n do spots[i]=cf*rec.frames[i] end for i=#spots,n+1,-1 do spots[i]=nil end workspace:BulkMoveTo(rec.parts,spots,Enum.BulkMoveMode.FireCFrameChanged) end -- R146
function P:steer(rec,angle) poseJoint(rec,"Waist",A(-.06,0,angle*.05)) poseJoint(rec,"Neck",A(.05,angle*.16,0)) arms(rec,angle,0) poseFrames(rec) end -- the hands go with the wheel
function P:sit(rec,car,passenger) -- the driver, or the seat beside him
local obj=car
if passenger then obj={GetAttribute=function(_,n)local x=car:GetAttribute(n)if n=="NYDDriverWheel"then x=x or V(-1.3,2.7,-1.7)return V(-x.X,x.Y,x.Z)end return x end}end
seat(rec,{},obj)
if passenger then arms(rec,0,1)end
end
function P:clear()
for i=#falls,1,-1 do hide(table.remove(falls,i))end
for a in pairs(live)do self:release(a)end
for _,bin in pairs(pool)do for _,rec in ipairs(bin)do rec.model:Destroy()end end
table.clear(pool)table.clear(want)total=0 epoch+=1
end
function P:counts()
local n=0 for _ in pairs(live)do n+=1 end return n,total
end
return P
end
local fallen=0
-- people on their feet within r of a point (R59, blasts)
function Peds.near(at,r)
    local o={}
    for m,a in pairs(actors) do
        local root=not a.down and m.Parent and m.PrimaryPart
        if root and (root.Position-at).Magnitude<r then o[#o+1]=m end
    end
    return o
end
-- R102: a hit throws him down for a moment; then he gets up and runs away, and at the end of his way he is gone from sight
local LIE,RISE=1.25,.7
local risers={}
local function let(rec) -- the ragdoll ends: joints instead of ball sockets
    for _,o in ipairs(rec.made) do o:Destroy() end table.clear(rec.made)
    if rec.floor then rec.floor:Destroy() rec.floor=nil fallen-=1 end
end
local function remove(rec) let(rec) actors[rec.model]=nil if rec.model.Parent then rec.model:Destroy() end end
function Peds.hit(model,impulse)
    local a=actors[model]
    if not a or a.down and not a.up or not model.Parent then return false end
if a.driver then
if a.unavailable and a.unavailable()then a.down=true return true end
return false
end
    local root=model.PrimaryPart
    local lift=model:GetAttribute("Lift") or 2.9
    local ground=root.Position.Y-lift+(a.current=="sit" and .64 or 0)
    for i=#risers,1,-1 do if risers[i].model==model then ground=risers[i].ground table.remove(risers,i) end end
    a.down=true a.up=nil
    if fallen>=9 then actors[model]=nil model:Destroy() return true end
    fallen+=1
    local floor=Instance.new("Part")
    floor.Name="RagdollFloor" floor.Anchored=true floor.Transparency=1
    floor.CanQuery=false floor.CanTouch=false floor.Size=V(124,.35,124)
    floor.CFrame=C(root.Position.X,ground-.2,root.Position.Z)
    floor.Parent=model
    local velocity=typeof(impulse)=="Vector3" and impulse or V(0,5,0)
    if velocity.Magnitude>50 then velocity=velocity.Unit*50 end
    local flat=V(velocity.X,0,velocity.Z)
    local rec={model=model,a=a,root=root,floor=floor,ground=ground,lift=lift,t=0,links={},made={},away=flat.Magnitude>1 and flat.Unit or root.CFrame.LookVector}
    for _,track in pairs(a.tracks) do track:Stop(0) end
    a.current=nil
    if a.neck and a.neutral then a.neck.C0=a.neutral end
    for _,joint in ipairs(a.arms) do joint[1].C0=joint[2] end
    for _,j in ipairs(model:GetDescendants()) do
        if j:IsA("Motor6D") and j.Part0 and j.Part1 and j.Part0~=root and j.Part1~=root then
            local u,v=Instance.new("Attachment"),Instance.new("Attachment")
            u.CFrame=j.C0 v.CFrame=j.C1 u.Parent=j.Part0 v.Parent=j.Part1
            local joint=Instance.new("BallSocketConstraint")
            joint.Attachment0=u joint.Attachment1=v joint.LimitsEnabled=true joint.UpperAngle=49
            joint.TwistLimitsEnabled=true joint.TwistLowerAngle=-27 joint.TwistUpperAngle=27
            joint.Parent=j.Part0
            local no=Instance.new("NoCollisionConstraint")
            no.Part0=j.Part0 no.Part1=j.Part1 no.Parent=j.Part0
            j.Enabled=false
            rec.links[#rec.links+1]={j=j,c0=j.C0}
            for _,o in ipairs({u,v,joint,no}) do rec.made[#rec.made+1]=o end
        end
    end
    for _,p in ipairs(model:GetChildren()) do
        if p:IsA("BasePart") and p~=floor then
            p.Anchored=false p.Massless=false p.CanCollide=p~=root
            p.AssemblyLinearVelocity=velocity
        end
    end
    risers[#risers+1]=rec
    return true
end
function Peds.risen(dt)
    for i=#risers,1,-1 do
        local rec=risers[i] local a,root=rec.a,rec.root
        rec.t+=dt
        if not rec.model.Parent or not root.Parent then remove(rec) table.remove(risers,i)
        elseif not rec.from then
            if rec.t>=LIE then
                for _,l in ipairs(rec.links) do local p,q=l.j.Part0,l.j.Part1 l.bent=p and q and p.CFrame:ToObjectSpace(q.CFrame)*l.j.C1 or l.c0 end
                rec.from=root.CFrame
                let(rec)
                for _,p in ipairs(rec.model:GetChildren()) do if p:IsA("BasePart") then p.CanCollide=false p.Massless=p~=root p.AssemblyLinearVelocity=Vector3.zero p.AssemblyAngularVelocity=Vector3.zero end end
                root.Anchored=true
                for _,l in ipairs(rec.links) do l.j.C0=l.bent l.j.Enabled=true end
                local at=V(rec.from.X,rec.ground,rec.from.Z)
                rec.way=way(at,rec.away,60) rec.way.i=1 rec.way.at=at
                local to=rec.way[2] or at+rec.away local d=V(to.X-at.X,0,to.Z-at.Z) rec.way.dir=d.Magnitude>.05 and d.Unit or rec.away rec.face=rec.way.dir
                rec.to=CFrame.lookAt(at,at+rec.face)*C(0,rec.lift,0)
            end
        elseif not a.up then
            local u=math.min(1,(rec.t-LIE)/RISE) local e=u*u*(3-2*u)
            for _,l in ipairs(rec.links) do l.j.C0=l.bent:Lerp(l.c0,e) end
            root.CFrame=rec.from:Lerp(rec.to,e)
            if u>=1 then a.up=true Peds.pose(rec.model,"run") end
        else
            local at,dir,there=follow(rec.way,dt,15.5)
            rec.face=rec.face:Lerp(dir,math.min(1,dt*9)) if rec.face.Magnitude<.05 then rec.face=dir end
            root.CFrame=CFrame.lookAt(at,at+rec.face)*C(0,rec.lift,0)
            if there or rec.t>9 then
                rec.gone=(rec.gone or 0)+dt*2.4
                for _,p in ipairs(rec.model:GetDescendants()) do if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier=math.min(1,rec.gone) end end
                if rec.gone>=1 then remove(rec) table.remove(risers,i) end
            end
        end
    end
end
function Peds.fallen() return risers end
local panic={}
local driverAlert
function Peds.panic(id,center,expires)
    local old=panic[id]
    panic[id]={point=center,untilTime=expires}
    -- Existing local/replicated sound notifications, not a second damage or network system.
    if driverAlert and type(id)=="string" and (not old or old.untilTime~=expires) then driverAlert(center) end
end
local doors={}
function Peds.door(id,t)
    return (doors[id] or 0)>t
end
local function sidewalkStyle(i)
    local k=i%23
    local action=k==0 and "run" or k%8==1 and "phone" or k==3 and "paper" or k==4 and "idle" or k%6==5 and "stroll" or "walk"
    local speed=action=="run" and 10 or (action=="idle" or action=="paper") and 0 or 4+(i%9)*.25
    return action,speed
end
-- Some ordinary walkers quicken their pace in rain. Track IDs keep the response
-- individual and stable; don't make crowds uniformly run or change any other activity.
local function wetStride(t,mood)
    if mood<=0 or t.phase or t.seat or t.chat or t.shop then return end
    local k=t.id%5 if k>1 then return end
    local action=sidewalkStyle(t.id)
    if action=="walk" or action=="stroll" then return 1+mood*(k==0 and .62 or .34),action end
end
-- Explicit paths keep gait independent of frame rate. A valid crossing
-- starts only in the pedestrian phase and clears the lane before red.
function Peds.route(track,time,signalClock)
    local i=track.id
    local yaw=math.pi
    if track.seat then
        local phase=(time+i*4)%30
        local u=math.clamp(math.min(phase,30-phase)/3,0,1)
        if u==1 then return track.cf*C(0,-.64,0),"sit" end
        return track.cf*C((1-u)*13,0,-5*(1-u))*A(0,phase<15 and 1.94 or -1.2,0),"walk"
    elseif track.chat then
        local wave=math.sin(time*.91+i*.3)
        return track.cf*A(0,.09*wave,0),wave*track.chat>.26 and "talk" or "idle"
    elseif track.shop then
        local phase=(time+i*2.7)%32
        local u=math.min(phase,32-phase)
        local side=track.flank
        if u>12 then return track.cf,"idle",true end
        local x=side*math.max(0,40-u*5)
        local z=-(track.inset or 14)+math.max(0,u-8)*((track.inset or 14)+6)/4
        local angle=u<8 and side*yaw/2 or yaw
        if phase>16 then angle+=yaw end
        return track.cf*C(x,0,z)*A(0,angle,0),"walk",false,u>9
    elseif track.phase then
        local phase=signalClock+track.phase
        local u=math.clamp((phase%24-12)/11,0,1)
        local way=math.floor(phase/24)%2==0 and 1 or -1
        return track.cf*C(0,0,(.5-u)*way*(track.len or 66))*A(0,way==1 and 0 or yaw,0),u>0 and u<1 and "walk" or "idle"
    end
    local action,speed=sidewalkStyle(i)
    local u=(time*speed/track.len+i*.618)%2
    return track.cf*C(0,0,(math.abs(1-u)-.5)*track.len)*A(0,u>1 and yaw or 0,0),action
end
-- The one retained passenger takes a normal sidewalk walk. Do not change the ambient
-- track's own idle/paper/phone/run assignment just because this actor is visiting it.
function Peds.exitWalk(track,time)
    local speed=4+track.id%9*.25
    local u=(time*speed/track.len+track.id*.618)%2
    return track.cf*C(0,0,(math.abs(1-u)-.5)*track.len)*A(0,u>1 and math.pi or 0,0),u>1
end
local function trackPhase(t,z,positive,speed)
    local f=math.clamp(z/t.len+.5,0,1)
    local u=positive and 1+f or 1-f
    return (u-t.id*.618)*t.len/speed
end
function Peds.crowd(G,R,parent)
    local X=R.origin
    local tracks={}
    local function path(t,length,phase,seat)
        local track={cf=t,len=length,phase=phase,seat=seat,id=#tracks+1}
        table.insert(tracks,track)
        return track
    end
    for _,z in ipairs({0,445,1100,1850,2600,3370,4250}) do
        for j=-11,11 do
            local x=j*176
            if (z>0 or math.abs(x)<1190) and (z~=445 or x> -1150) then
                for _,side in ipairs({-1,1}) do
                    local center=z+side*(z==3370 and 30 or 24)
                    local free=true
                    for _,axis in ipairs({-2010,-1380,-640,170,810,1200,1840}) do
                        if math.abs(x-axis)<113 then free=false end
                    end
                    if free then path(C(X+x,.32,center)*A(0,math.pi/2,0),124) end
                end
            end
        end
    end
    for _,x in ipairs({-2010,-1380,-640,170,810,1200,1840}) do
        for _,z in ipairs({768,1260,1490,1680,2020,2250,2440,2770,3005,3200,3550,3760,4050}) do
            if x~=-1380 or z>1100 then
                for _,side in ipairs({-1,1}) do path(C(X+x+side*(x==-1380 and 24 or 21),.36,z),157) end
            end
        end
    end
    for i=0,64,4 do
        path(C(X-1380+i*40,.08,-158-46*math.sin(i*.27))*A(0,.28*math.cos(i*.27),0)*C(0,0,13),0,nil,true)
    end
    for z=-1410,4390,145 do
        path(C(X+2908,.02,z),138)
        if z%2==0 then path(C(X+2842,.02,z),127) end
    end
    for _,pier in ipairs(R.piers) do
        path(C(X+2937+pier[2]*.42,.02,pier[1])*A(0,-math.pi/2,0),pier[2]*.96)
    end
    -- R55: over the zebras, while the cars of that road have red (Traffic: a street stops from 10 to 24 of its cycle, an avenue
    -- twelve seconds later), from kerb to kerb and always finished before they start
    for i,signal in ipairs(G.crossings) do
        if signal.z>900 then
            local wide=math.abs(signal.x-X+1380)<1 and 31 or 17.5
            for k=0,1 do
                local turned=(i+k)%2*2
                if not (wide==31 and signal.z<1200) then
                    local avenue=k==0 -- across the avenue, on the arm north or south of the junction
                    local half=avenue and wide or 17.5
                    local away=(avenue and 17.5 or wide)+6
                    local arm=C(signal.x,.34,signal.z)*A(0,(k+turned)*math.pi/2,0)*C(0,0,away)*A(0,math.pi/2,0)
                    local track=path(arm,(half+4)*2,signal.phase+(avenue and 12 or 0)) track.zebra=half
                end
            end
        end
    end
    for _,shop in ipairs(R.stores) do
        for _,sign in ipairs({1,-1}) do
            local track=path(shop.frame*C(0,.33,0),60)
            track.shop=shop.id track.flank=sign
        end
    end
    for _,corner in ipairs({{-1037,1147},{-430,1146},{-1418,2150},{-1342,1960},{210,721},{-681,1292},{121,133},{270,40},{-470,-51},{-690,2820},{-591,1468},{1880,1950}}) do
        local t=C(X+corner[1],.32,corner[2])
        for _,sign in ipairs({-1,1}) do
            local track=path(t*C(0,0,sign*2.6)*A(0,sign==1 and 0 or math.pi,0),0)
            track.chat=sign track.center=t.Position
        end
    end
    -- R151: REDWATER: both pavements of every street of the quarter, and some who stand and talk (the crossings are left out below)
    local Red=require(script.Parent:WaitForChild("Redwater")) local solid={}
    Red.deck(function(kind,cf,size)
        if (kind=="House" or kind=="Post" or kind=="Rail") and cf.Y-size.Y/2<5 then
            local l,r=cf.LookVector,cf.RightVector solid[#solid+1]={cf.X,cf.Z,math.abs(r.X)*size.X+math.abs(l.X)*size.Z,math.abs(r.Z)*size.X+math.abs(l.Z)*size.Z,0}
        end
    end)
    for _,q in pairs(Red.ROWS) do for x=-4300,-2990,131 do for _,side in ipairs({-1,1}) do path(C(X+x,.36,q[1]+side*(q[2]+5))*A(0,math.pi/2,0),124) end end end
    for _,q in ipairs(Red.COLS) do for z=1180,1800,124 do for _,side in ipairs({-1,1}) do path(C(X+q[1]+side*(q[2]+5),.36,z),118) end end end
    for x=-1470,1290,131 do path(C(X+x,.17,-1427)*A(0,math.pi/2,0),124) end -- R153: Central Park North
    for _,q in ipairs({{-3262,1823},{-3354,1823},{-3560,1452},{-3700,1128},{-3860,1497},{-4180,1823}}) do for _,sign in ipairs({-1,1}) do
        local t=C(X+q[1],.36,q[2])*A(0,q[1]*.7,0) local track=path(t*C(0,0,sign*2.3)*A(0,sign==1 and 0 or math.pi,0),0) track.chat=sign track.center=t.Position
    end end
    for _,q in ipairs(R.land.STREETS) do local v=q[1]==q[3] local m=v and q[1] or q[2] local a,b=v and math.min(q[2],q[4]) or math.min(q[1],q[3]),v and math.max(q[2],q[4]) or math.max(q[1],q[3]) -- R158: the pavements of UPTOWN, QUEENS and RIVERDALE
        for s=a+70,b-60,131 do for _,side in ipairs({-1,1}) do local x,z=v and m+side*22.5 or s,v and s or m+side*22.5 local city=x>-2936 and x<2936 and z>-1572 path(C(X+x,city and .17 or .41,z)*A(0,v and 0 or math.pi/2,0),124) end end end
    -- lawns behind the buildings (R49): a stroll along each gravel walk
    for i,g in ipairs(R.greens or {}) do
        if R.greenUse(i)=="park" then
            local w,d=g[3]-g[1],g[4]-g[2]
            local mid=C(X+(g[1]+g[3])/2,.4,(g[2]+g[4])/2)
            path(mid*C(0,0,2)*A(0,math.pi/2,0),w-6)
        end
    end
    -- R49: everybody stays on the pavements. The kerb (e.curb) is the real edge of the carriageway; walking tracks are laid
    -- 5 studs behind it and trimmed to the longest stretch free of roads and of buildings (R.walls). Nobody crosses a road.
    do
        local bins={}
        for i=1,#(R.walls or {})+#solid do local b=i>#solid and R.walls[i-#solid] or solid[i]
            if b[5]<8 then
                for i=math.floor((b[1]-b[3]/2)/160),math.floor((b[1]+b[3]/2)/160) do
                    for j=math.floor((b[2]-b[4]/2)/160),math.floor((b[2]+b[4]/2)/160) do
                        local k=i*1000+j
                        bins[k]=bins[k] or {} table.insert(bins[k],b)
                    end
                end
            end
        end
        local function clear(pos,margin)
            local x,z=pos.X,pos.Z
            for _,e in ipairs(R.cells[math.floor(x/160)*1000+math.floor(z/160)] or {}) do
                local u,v=x-e.a.x,z-e.a.z
                local s=math.clamp(u*e.dx+v*e.dz,0,e.len)
                local ox,oz=u-s*e.dx,v-s*e.dz
                if ox*ox+oz*oz<(e.curb+margin)^2 then return false end
            end
            x-=X
            for _,b in ipairs(bins[math.floor(x/160)*1000+math.floor(z/160)] or {}) do
                if math.abs(x-b[1])<b[3]/2+1.4 and math.abs(z-b[2])<b[4]/2+1.4 then return false end
            end
            return true
        end
        Peds.clear=clear
        local kept={}
        for _,t in ipairs(tracks) do
            local ok=true
            if t.phase then
                ok=clear((t.cf*C(0,0,t.len/2)).Position,.8) and clear((t.cf*C(0,0,-t.len/2)).Position,.8)
            elseif t.shop then
                -- walk in along the pavement in front of the shop, never on the carriageway
                t.inset=5.6
                ok=clear((t.cf*C(0,0,-5.6)).Position,.6)
            elseif t.seat then
                for u=0,1,.25 do if not clear((t.cf*C((1-u)*13,0,-5*(1-u))).Position,1.2) then ok=false break end end
            elseif t.chat then
                ok=clear(t.cf.Position,3)
            elseif (t.len or 0)>0 then
                local p=t.cf.Position
                local e,d,along,nx,nz=R.near(p.X,p.Z)
                if e and d>.5 and d<e.curb+24 then
                    local side=Vector3.new(nx,0,nz)/d
                    local base=Vector3.new(e.a.x+e.dx*along,p.Y,e.a.z+e.dz*along)+side*(e.curb+5)
                    t.cf=CFrame.lookAt(base,base+Vector3.new(e.dx,0,e.dz))
                end
                local n=24
                local best,bestFrom,run,from=0,0,0,0
                for i=0,n do
                    if clear((t.cf*C(0,0,(i/n-.5)*t.len)).Position,1.6) then
                        if run==0 then from=i end
                        run+=1
                        if run>best then best,bestFrom=run,from end
                    else run=0 end
                end
                local span=(best-1)/n*t.len
                if best>=2 and span>=26 then
                    local mid=((bestFrom+(best-1)/2)/n-.5)*t.len
                    t.cf=t.cf*C(0,0,mid) t.len=span
                else ok=false end
            end
            if ok then kept[#kept+1]=t t.id=#kept end
        end
        tracks=kept
    end
    -- R64: the track centres are immutable after pavement trimming. Keep the
    -- exact original order for equal-weight actors (including paired chat walkers).
    local bins={}
    for _,t in ipairs(tracks) do
        local p=t.center or t.cf.Position
        local i,j=math.floor(p.X/160),math.floor(p.Z/160)
        local row=bins[i] if not row then row={} bins[i]=row end
        local cell=row[j] if not cell then cell={} row[j]=cell end
        cell[#cell+1]=t
    end
    local candidates={}
    local ai,aj,bi,bj
    local function byId(a,b) return a.id<b.id end
    local function localTracks(v,r)
        local x,z=v.x,v.z
        -- Pathological camera/position inputs must retain the old finite scan.
        if not (math.abs(x)<1e8 and math.abs(z)<1e8) then return tracks end
        local i,j,u,w=math.floor((x-r)/160),math.floor((z-r)/160),math.floor((x+r)/160),math.floor((z+r)/160)
        if ai==i and aj==j and bi==u and bj==w then return candidates end
        ai,aj,bi,bj=i,j,u,w
        table.clear(candidates)
        for a=i,u do
            local row=bins[a]
            if row then for b=j,w do
                local cell=row[b]
                if cell then for _,t in ipairs(cell) do candidates[#candidates+1]=t end end
            end end
        end
        table.sort(candidates,byId)
        return candidates
    end
    local near={}
    local live,clock,refresh={},0,0
    local rainMood=0
    driverAlert=function(center) if G.trafficAlert then G.trafficAlert(center) end end
    -- A taxi uses a walker already in the quality-tier budget. No new rig, clone, or geometry.
    -- Only the player's confirmed job may retain ONE boarded actor; ambient taxis use the old pool path.
    local spare,retained={},nil
    local function recycle(m,preserveDown)
        if not m then return end
        local a=actors[m]
        if a and not a.down and m.Parent and #spare<10 then
            m:PivotTo(C(X,-420,0)) spare[#spare+1]=m
        elseif preserveDown and a and a.down then return -- existing ragdoll owns teardown
        else actors[m]=nil m:Destroy() end
    end
    local function releasePassenger(ticket)
        if retained~=ticket then return end
        retained=nil local m=ticket.model ticket.model=nil ticket.valid=false
        if m then Peds.pose(m,"stowed") end
        recycle(m,true)
    end
    G.taxiReserve=function(curb,door,axis,span,keep)
        axis=axis or V(0,0,0) span=span or 0
        local best,dist
        for t in pairs(live) do
            local m=t.model
            local actor=m and actors[m]
            if actor and not actor.down and m.Parent and not t.phase and not t.seat and not t.shop and not t.flee and not t.watch and not t.taxi then
                local cf=m:GetPivot()*C(0,-m:GetAttribute("Lift"),0)
                local at=cf.Position
                local offset=math.clamp((at-curb):Dot(axis),0,span)
                local stop=curb+axis*offset
                local d=(at-stop).Magnitude
                -- A player job may use a nearby walker across the same pavement, not across a building or road.
                -- Ambient taxi reservation remains exactly the original radius and sampling.
                if d<(keep and 22 or 14) and (not dist or d<dist) then
                    local ok=true local samples=keep and 7 or 4
                    for i=0,samples do if not Peds.clear(at:Lerp(stop,i/samples),.6) then ok=false break end end
                    if ok then best,dist={track=t,from=cf,curb=stop,door=door+axis*offset,offset=offset,valid=true},d end
                end
            end
        end
        if best then best.own=keep==true best.keep=best.own and not retained best.track.taxi=best end
        return best
    end
    G.taxiBoard=function(ticket,door,doorCue,cabin)
        if ticket.valid and not ticket.boardAt and ticket.track.taxi==ticket then
            ticket.door=door ticket.boardAt=clock ticket.doorCue=doorCue ticket.cabin=ticket.keep and cabin or nil
        end
    end
    G.taxiCancel=function(ticket)
        if not ticket or not ticket.valid then return end
        if retained==ticket then releasePassenger(ticket) return end
        ticket.valid=false
        local t=ticket.track
        if t.taxi~=ticket then return end
        if ticket.boardAt and t.model and t.model.Parent then
            ticket.returnFrom=t.model:GetPivot()*C(0,-t.model:GetAttribute("Lift"),0)
            ticket.returnAt=clock
        else t.taxi=nil end
    end
    -- Find a genuine clear walking track close to the exact destination curb, once on paid arrival.
    -- Matching the route's phase lets the same actor join normal foot traffic without a spatial jump.
    local function exitTrack(curb)
        local best,score,at,phase
        for _,t in ipairs(localTracks({x=curb.X,z=curb.Z},115)) do
            if t.len>0 and not t.phase and not t.shop and not t.seat and not t.chat then
                local z=math.clamp(t.cf:PointToObjectSpace(curb).Z,-t.len*.5,t.len*.5)
                local point=t.cf*V(0,0,z) local d=(point-curb).Magnitude
                local weight=d+(t.model and 7 or 0) -- favor a free sidewalk slot without extending the 22-stud path
                if d<=22 and (not score or weight<score) then
                    local ok=true for i=0,6 do if not Peds.clear(curb:Lerp(point,i/6),.6) then ok=false break end end
                    if ok then
                        best,score,at,phase=t,weight,point,trackPhase(t,z,z<0,4+t.id%9*.25)
                    end
                end
            end
        end
        return best,at,phase
    end
    G.taxiExitPath=exitTrack
    G.taxiExit=function(ticket,door,curb,doorCue,cabin)
        if retained~=ticket or not ticket.valid or not ticket.done or ticket.exitAt then return false end
        local m=ticket.model local actor=m and actors[m]
        if not actor or actor.down or not m.Parent or (door-curb).Magnitude>22 then releasePassenger(ticket) return false end
        local track,at,phase=G.taxiExitPath(curb)
        if not track then releasePassenger(ticket) return false end
        ticket.exitAt=clock ticket.exitDoor=door ticket.exitCurb=curb ticket.exitTrack=track ticket.exitPoint=at
        ticket.exitCab=cabin or door ticket.stepTime=cabin and .45 or 0
        ticket.crossTime=math.max(.65,(door-curb).Magnitude/5.5)
        ticket.walkTime=math.max(.12,(at-curb).Magnitude/4.5)
        -- The door can use the existing car animation when the source model actually has it.
        if doorCue then doorCue() end
        ticket.exitShift=clock+ticket.stepTime+ticket.crossTime+ticket.walkTime-phase
        local cf=(curb-ticket.exitCab).Magnitude>.05 and CFrame.lookAt(ticket.exitCab,curb) or C(door)
        Peds.pose(m,"walk") m:PivotTo(cf*C(0,m:GetAttribute("Lift"),0))
        return true
    end
    -- R52: people who drop out of range are used again for the next pavement instead of being destroyed and cloned anew.
    local function rest(t)
        if t.taxi then t.taxi.valid=false t.taxi=nil end
        local m=t.model t.model=nil recycle(m)
    end
    local sirens={}
    -- R55: people on the carriageway (the street cars stop for them), things worth looking at, and a word now and then
    local people={} G.people=people
    local serial,scenePoint,sceneAt=nil,nil,-99
    local bubble,bubbleAt
    local WORDS={crash={"Все целы?","Надо позвонить в службу спасения","Вот это удар…","Осторожнее!"},
        near={"Осторожнее, здесь люди!","Эй, это тротуар!","Потише, пожалуйста!"},
        foot={"Добрый день!","Хорошего дня!","Отличная погода, правда?","Здравствуйте!"},
        footRain={"Вот это дождь!","Скорее под крышу…","Осторожнее, лужи!","Берегите себя!"}}
    local lastWord
    local function speak(model,kind)
        local head=model:FindFirstChild("Head")
        if not head or clock<(bubbleAt or 0) then return end
        bubbleAt=clock+(kind=="foot" and 14 or 7)
        if not bubble or not bubble.Parent then
            bubble=Instance.new("BillboardGui") bubble.Name="NYDWord" bubble.Size=UDim2.fromOffset(210,30) bubble.StudsOffset=V(0,2.4,0) bubble.MaxDistance=70 bubble.AlwaysOnTop=false
            local l=Instance.new("TextLabel") l.Size=UDim2.fromScale(1,1) l.BackgroundColor3=Color3.fromRGB(24,29,38) l.BackgroundTransparency=.2 l.TextColor3=Color3.fromRGB(240,243,247)
            l.Font=Enum.Font.GothamMedium l.TextSize=14 l.Name="Text" l.Parent=bubble
            local r=Instance.new("UICorner") r.CornerRadius=UDim.new(0,9) r.Parent=l
        end
        local wet=kind=="foot" and (G.light and G.light.rain or 0)>.18
        local list=WORDS[wet and "footRain" or kind] local k=math.random(#list) if list[k]==lastWord then k=k%#list+1 end lastWord=list[k]
        bubble["Text"].Text=lastWord bubble.Size=UDim2.fromOffset(28+utf8.len(lastWord)*8,28) bubble.Adornee=head bubble.Enabled=true bubble.Parent=parent
        local mine=bubbleAt
        task.delay(3,function() if bubbleAt==mine then bubble.Enabled=false bubble.Adornee=nil end end)
    end
    local scene=workspace:FindFirstChild("ApexWorld")
    return function(v,dt,driving)
        clock+=dt
        Peds.risen(dt)
        local drizzle=G.light and G.light.rain or 0
        local target=math.clamp((drizzle-.20)/.65,0,1)
        rainMood+=(target-rainMood)*math.min(1,dt*1.6)
        if rainMood<.001 then rainMood=0 end
        local q=G.quality or 2
        local fast=driving and math.clamp((math.abs(v.speed)-110)/120,0,1) or 0
        local budget=math.floor(({5,11,21,32})[q]*math.clamp(tonumber(G.pedestrians) or 1,0,1)*(1-.45*fast)+.5)
        if retained then
            local m=retained.model local a=m and actors[m]
            if budget==0 or not a or a.down or not m.Parent then releasePassenger(retained)
            else budget-=1 end -- retained hidden/exit actor is part of, never additional to, the tier's crowd budget
        end
        if clock>=refresh then
            refresh=clock+.38
            table.clear(sirens)
            if scene then
                for _,obj in ipairs(scene:GetChildren()) do
                    if obj.Name=="PoliceCar" and obj:IsA("Model") then
                        local sound=obj:FindFirstChildWhichIsA("Sound",true)
                        if sound and sound.Playing and sound.Looped then table.insert(sirens,obj:GetPivot().Position) end
                    end
                end
            end
            table.clear(near)
            local radius=150+q*63
            for _,t in ipairs(localTracks(v,radius)) do
                local p=t.center or t.cf.Position
                local d=(p.X-v.x)^2+(p.Z-v.z)^2
                if d<radius^2 and (t.ready or 0)<clock then
                    t.weight=d*(t.model and .78 or 1)*(t.zebra and .6 or t.seat and .53 or t.shop and .42 or t.chat and .75 or 1)
                    near[#near+1]=t
                end
            end
            table.sort(near,function(a,b)return a.weight<b.weight end)
            local nextLive={}
            for i=1,math.min(#near,budget) do nextLive[near[i]]=true end
            for t in pairs(live) do
                if not nextLive[t] and t.model then rest(t) t.flee=nil end
            end
            live=nextLive
        end
        local signalClock=os.clock()+(G.skew or 0)
        for key,event in pairs(panic) do
            if workspace:GetServerTimeNow()>event.untilTime then panic[key]=nil end
        end
        local new=0 local joinedTrack
        table.clear(people) people.watching=0
        if retained and retained.exitAt then
            local ticket=retained local m=ticket.model
            local elapsed=clock-ticket.exitAt local cf,action
            if elapsed<ticket.stepTime+ticket.crossTime+ticket.walkTime then
                local from,to,u
                if elapsed<ticket.stepTime then
                    from,to,u=ticket.exitCab,ticket.exitDoor,elapsed/ticket.stepTime
                elseif elapsed<ticket.stepTime+ticket.crossTime then
                    from,to,u=ticket.exitDoor,ticket.exitCurb,(elapsed-ticket.stepTime)/ticket.crossTime
                else from,to,u=ticket.exitCurb,ticket.exitPoint,(elapsed-ticket.stepTime-ticket.crossTime)/ticket.walkTime end
                local at=from:Lerp(to,math.clamp(u,0,1))
                local facing=V(to.X-from.X,0,to.Z-from.Z)
                cf=facing.Magnitude>.05 and CFrame.lookAt(at,at+facing) or C(at) action="walk"
                if elapsed>=ticket.stepTime and elapsed<ticket.stepTime+ticket.crossTime then people[#people+1]=cf.Position end
            else
                local t=ticket.exitTrack local positive
                cf,positive=Peds.exitWalk(t,clock-ticket.exitShift) action="walk"
                -- Transfer only to a free selected slot without changing the existing ambient route/animation.
                -- An idle/paper route is stationary: keep walking until we actually pass its original position.
                if live[t] and not t.model and not t.taxi and not t.flee and not t.watch then
                    local natural,kind=Peds.route(t,0,signalClock)
                    local shift
                    if kind=="idle" or kind=="paper" then
                        if (natural.Position-cf.Position).Magnitude<.21 and natural.LookVector:Dot(cf.LookVector)>.9 then shift=clock end
                    else
                        local speed=kind=="run" and 10 or 4+t.id%9*.25
                        shift=clock-trackPhase(t,t.cf:PointToObjectSpace(cf.Position).Z,positive,speed)
                    end
                    if shift then t.shift=shift t.model=m joinedTrack=t retained=nil ticket.model=nil ticket.valid=false ticket.joined=true end
                end
            end
            if retained==ticket then
                local dx,dz=cf.Position.X-v.x,cf.Position.Z-v.z
                if dx*dx+dz*dz>(150+q*63)^2 then releasePassenger(ticket)
                else
                    Peds.pose(m,action) m:PivotTo(cf*C(0,m:GetAttribute("Lift"),0))
                end
            end
        end
        -- a crash of the player's car: who stands near looks, some film it with the phone
        if v.serial~=serial then
            if serial and v.serial and v.serial>serial and v.hit and (v.hit.force or 0)>.3 then scenePoint,sceneAt=V(v.x,0,v.z),clock end
            serial=v.serial
        end
        for t in pairs(live) do
            -- Keep the underlying sidewalk clock paused while a walker waits/boards.
            local ticket=t.taxi
            if ticket then
                local model=t.model
                local actor=model and actors[model]
                if not actor or actor.down or not model.Parent then
                    ticket.valid=false t.taxi=nil
                else
                    t.shift=(t.shift or 0)+dt
                    local cf,action=ticket.from,"idle"
                    if ticket.returnAt then
                        local u=math.clamp((clock-ticket.returnAt)/2,0,1)
                        cf=ticket.returnFrom:Lerp(ticket.from,u) action="walk"
                        if u>=1 then t.taxi=nil end
                    elseif ticket.boardAt then
                        local elapsed=clock-ticket.boardAt
                        local from=ticket.from.Position
                        local curb=ticket.curb
                        local first=math.min(ticket.own and 3.8 or 2.1,math.max(.55,(from-curb).Magnitude/6))
                        local start,finish,u
                        local enter=ticket.cabin and .45 or 0
                        if elapsed<first then start,finish,u=from,curb,elapsed/first
                        elseif elapsed<first+1.4 or enter==0 then
                            start,finish,u=curb,ticket.door,math.clamp((elapsed-first)/1.4,0,1)
                            if ticket.doorCue and u>=.6 then local cue=ticket.doorCue ticket.doorCue=nil cue() end
                        else start,finish,u=ticket.door,ticket.cabin,math.clamp((elapsed-first-1.4)/enter,0,1) end
                        local at=start:Lerp(finish,u)
                        local facing=V(finish.X-start.X,0,finish.Z-start.Z)
                        cf=facing.Magnitude>.05 and CFrame.lookAt(at,at+facing) or C(at)
                        action="walk"
                        if elapsed>=first+1.4+enter then
                            -- The same actual player-job passenger is kept offstage; ambient taxis recycle as before.
                            t.taxi=nil ticket.done=true
                            if ticket.keep and not retained then
                                retained=ticket ticket.model=model t.model=nil
                                Peds.pose(model,"stowed") model:PivotTo(C(X,-420,0))
                            else rest(t) end
                            t.ready=clock+20
                            continue
                        end
                        -- Visible passenger crossing the kerb is included in the existing pedestrian right of way.
                        if elapsed>=first then people[#people+1]=cf.Position end
                    end
                    Peds.pose(model,action)
                    model:PivotTo(cf*C(0,model:GetAttribute("Lift"),0))
                    continue
                end
            end
            -- Integrate the extra wet stride into the existing sidewalk phase, never
            -- multiply absolute time (which would jump positions on a weather change).
            -- Boarding/exit handoff, stationary/other activities, panic and onlookers keep
            -- their original paths and timing. A newly pooled walker starts naturally.
            local pace,paceAction
            if rainMood>0 and t.model and t~=joinedTrack and not t.watch and not t.flee then
                local factor,style=wetStride(t,rainMood)
                if factor then t.shift=(t.shift or 0)-dt*(factor-1) pace=rates[style]*factor paceAction=style end
            end
            -- a walker who stopped to look goes on from where he stood
            local cf,action,hidden,entering=Peds.route(t,clock-(t.shift or 0),signalClock)
            if t.watch then
                if clock<t.watch and not t.flee then
                    cf=t.stand action=t.film and "phone" or "idle" people.watching+=1
                    if not t.phase then t.shift=(t.shift or 0)+dt end
                else t.watch=nil end
            elseif scenePoint and clock-sceneAt<1 and t.model and not t.flee and not t.seat and not t.shop and (not t.phase or action=="idle") then
                local at=cf.Position
                local far=(V(at.X,0,at.Z)-scenePoint).Magnitude
                if far>9 and far<115 then
                    t.watch=clock+5+(t.id*7%5) t.stand=CFrame.lookAt(at,V(scenePoint.X,at.Y,scenePoint.Z)) t.film=t.id%3==0
                    speak(t.model,"crash")
                end
            end
            if t.phase and action=="walk" or t.flee and t.jump then people[#people+1]=cf.Position end
            if entering and not t.flee then doors[t.shop]=signalClock+.6 end
            if hidden and not t.flee then
                rest(t)
                continue
            end
            if t.flee then
                local d=clock-t.flee
                if d>=3 then
                    t.flee=nil t.ready=clock+5
                    rest(t)
                    continue
                elseif t.jump then
                    local u=math.min(d/.58,1)
                    if d<=.58 or not t.escape2 then
                        cf=t.escape*C(0,2.1*math.sin(math.pi*u),-u*4)
                    else
                        -- landed: run on along the pavement, away from the car, not out into the road
                        cf=t.escape2*C(0,0,-(d-.58)*9)
                    end
                    action="run"
                elseif d<.44 then
                    cf=t.escape*C(0,-.9,0)*A(-.57,0,0)
                    action="duck"
                else
                    cf=t.escape*C(0,0,-(d-.44)*14)
                    action="run"
                end
            end
            if not t.model and (t.ready or 0)<clock and new<(fast>0 and 1 or 2) then
                local m=table.remove(spare)
                if m and m.Parent and actors[m] then t.model=m
                else new+=1 t.model=Peds.actor(parent,t.id,cf,action) end
            end
            if t.model then
                local actor=actors[t.model]
                if not actor or actor.down then t.model=nil t.ready=clock+10 t.flee=nil
                else
                    local p=cf.Position
                    if not t.flee then
                        for _,event in pairs(panic) do
                            local delta=p-event.point
                            if delta.Magnitude<108 then
                                local away=V(delta.X,0,delta.Z)
                                -- flee along the pavement (the track axis), whichever way leads away from the danger
                                local axis=t.shop and t.cf.RightVector or t.cf.LookVector
                                axis=V(axis.X,0,axis.Z)
                                axis=axis.Magnitude>.1 and axis.Unit or V(1,0,0)
                                local dir=(away:Dot(axis)>=0) and axis or -axis
                                t.escape=CFrame.lookAt(p,p+dir)
                                t.jump=false
                                t.flee=clock
                                break
                            end
                        end
                    end
                    local rel=V(p.X-v.x,0,p.Z-v.z)
                    if driving and math.abs(v.speed)>7 and rel.Magnitude<54 then
                        local dir=V(math.sin(v.yaw),0,-math.cos(v.yaw))*math.sign(v.speed)
                        local along=dir:Dot(rel)
                        local side=rel-dir*along
                        if math.abs(along)<8.6 and side.Magnitude<4.2 then
                            Peds.hit(t.model,dir*math.min(39,math.abs(v.speed)*.43)+V(0,10,0))
                            t.model=nil t.ready=clock+10 t.flee=nil
                        elseif along>0 and along<math.clamp(math.abs(v.speed)*.72,13,48) and side.Magnitude<8.5 and not t.flee and not t.seat then
                            t.jump=true speak(t.model,"near")
                            t.flee=clock t.escape=CFrame.lookAt(p,p+(side.Magnitude>.2 and side or V(-dir.Z,0,dir.X)))
                            local axis=t.shop and t.cf.RightVector or t.cf.LookVector
                            axis=V(axis.X,0,axis.Z)
                            axis=axis.Magnitude>.1 and axis.Unit or V(1,0,0)
                            local landed=t.escape*C(0,0,-4)
                            t.escape2=CFrame.lookAt(landed.Position,landed.Position+((dir:Dot(axis)>=0) and axis or -axis))
                        end
                    end
                    if t.model and not driving and not t.flee and rel.Magnitude<9 and t.id%3==0 and (t.greeted or -99)<clock-60 then t.greeted=clock speak(t.model,"foot") end
                    if t.model then
                        if actor.neck then
                            local yaw=0
                            if not t.flee then
                                for _,source in ipairs(sirens) do
                                    local rel=cf:PointToObjectSpace(source)
                                    if rel.Magnitude<88 then yaw=math.clamp(math.atan2(-rel.X,-rel.Z),-.92,.92) break end
                                end
                            end
                            actor.look=(actor.look or 0)+(yaw-(actor.look or 0))*math.min(1,dt*6)
                            if yaw~=0 or math.abs(actor.look)>.002 then actor.neck.C0=actor.neutral*A(0,actor.look,0) end
                        end
                        Peds.pose(t.model,action,not t.flee and not t.watch and action==paceAction and pace or nil)
                        t.model:PivotTo(cf*C(0,t.model:GetAttribute("Lift"),0))
                    end
                end
            end
        end
    end
end
return Peds
