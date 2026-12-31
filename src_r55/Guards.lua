-- R74. Armed people who keep a place: the guards of a bank, of a cash truck, of the airport gate. And the weapon that a
-- fallen man leaves on the ground. Server only: positions, shots and money are decided here, the devices only draw.
local Guards={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local rs=game:GetService("ReplicatedStorage")
local Force=require(rs:WaitForChild("Apex"):WaitForChild("Force"))
local groups,loot={},{}
local S -- what the server gave us: R,store,wanted,cops,give,players
Guards.groups=groups
Guards.TITLE={pistol="Glock 17",rifle="M4A1",shotgun="Remington 870"}
Guards.HARD={guard=1.7,body=1.7,swat=1.7,army=1.8,thug=1.2,dealer=1.2} -- R159: how much harder than a policeman with the same weapon they hit
Guards.KEEP=75 -- a weapon on the ground is there for so long
local function hx(n) return Color3.fromRGB(math.floor(n/65536)%256,math.floor(n/256)%256,n%256) end
local function rootOf(p)
    local c=p.Character local h=c and c:FindFirstChildOfClass("Humanoid")
    return c and c:FindFirstChild("HumanoidRootPart"),h
end
-- where the suspect is, whatever he does: on foot his body, in the car the car
function Guards.place(p)
    if p:GetAttribute("InApartment") or p:GetAttribute("InParking") or p:GetAttribute("Studio") or p:GetAttribute("InScene") then return end
    local root,h=rootOf(p)
    if p:GetAttribute("OnFoot") then
        if root and h and h.Health>0 then return root.Position,h end
        return
    end
    local car=p:GetAttribute("CarPos")
    if typeof(car)=="Vector3" and not p:GetAttribute("NoCar") then return car+V(0,2,0) end
end
-- ===================================================================== one guard
local function man(g,post,i)
    local src=rs:FindFirstChild("R68Officer") if not src then return end
    local m=src:Clone() m.Name="Guard" m:SetAttribute("Guard",true) m:SetAttribute("Cap",g.cap)
    local look=Force.outfit(m,post.look or g.look or "guard",post.who)
    if g.tag then local t=m:FindFirstChild("Tag") t=t and t:FindFirstChildWhichIsA("TextLabel",true) if t then t.Text=g.tag end end
    local h,r=m:FindFirstChildOfClass("Humanoid"),m.HumanoidRootPart
    h.BreakJointsOnDeath=false h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    r.Anchored=false m:PivotTo(post.cf) m.Parent=S.folder
    pcall(function() r:SetNetworkOwner(nil) end)
    local a={hard=g.hard or Guards.HARD[post.look or g.look or "guard"] or 1.4,m=m,h=h,r=r,vest=look.vest,gun=post.gun,spare=post.gun~="pistol" and "pistol" or nil,post=post.cf,i=i,slot=i,fire=0,goalAt=0,arm=m:FindFirstChild("RightShoulder",true)}
    if a.arm and not a.arm:IsA("Motor6D") then a.arm=nil end
    if a.arm then a.rest=a.arm.C0 end
    Force.equip(a,a.gun,S.store)
    m.Sidearm.Transparency=a.kit and 1 or 0
    local at=Instance.new("Attachment") at.Name="Face" at.Parent=r
    local face=Instance.new("AlignOrientation") face.Mode=Enum.OrientationAlignmentMode.OneAttachment face.Attachment0=at
    face.MaxTorque=1e6 face.Responsiveness=24 face.CFrame=post.cf.Rotation face.Parent=r a.face=face h.AutoRotate=false
    local last=h.Health
    h.HealthChanged:Connect(function(hp)
        if hp<last and hp>0 then a.flinch=os.clock()+.3 end
        last=hp
    end)
    S.cops.rig(m,h,r)
    function a.fall() -- once, whoever notices it first
        if a.dead then return end
        a.dead=true face:Destroy()
        local at=r.Position
        Guards.drop(a.first or a.gun,at,a)
        if a.spare then Guards.drop(a.spare,at+V(1.6,0,1.2)) end
        if g.onDown then pcall(g.onDown,g,a) end
    end
    h.Died:Connect(a.fall)
    return a
end
local function bubble(a,text,color)
    local b=Instance.new("BillboardGui") b.Size=UDim2.fromOffset(172,28) b.StudsOffset=V(0,2.1,0) b.MaxDistance=90 b.Parent=a.m.Head
    local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundColor3=hx(color or 0x1F2B3D) t.BackgroundTransparency=.12
    t.Text=text t.TextSize=16 t.Font=Enum.Font.GothamBold t.TextColor3=Color3.new(1,1,1) t.Parent=b
    game:GetService("Debris"):AddItem(b,2.4)
end
-- ===================================================================== a group
-- o: at (middle), posts={{cf=,gun=,look=}}, reach (they stay that near to their posts), hear (shots that near alarm them),
-- cap (their deaths and the alarm never give more stars than this), stars (what the alarm gives), respawn (seconds after the
-- last fight), warn (a drawn weapon that near is a threat), tag, look, once (never come back)
function Guards.group(o)
    local g=o g.men={} g.foes={} g.clocks={} g.fresh=0
    g.reach=g.reach or 16 g.hear=g.hear or 70 g.cap=g.cap or 4 g.stars=g.stars or 2 g.respawn=g.respawn or 150 g.near=g.near or 300 g.sight=g.sight or 110
    groups[#groups+1]=g
    return g
end
function Guards.remove(g)
    local i=table.find(groups,g) if i then table.remove(groups,i) end
    for _,a in ipairs(g.men) do if not a.dead then a.m:Destroy() end end
    g.men={} g.gone=true
end
function Guards.alive(g) local n=0 for _,a in ipairs(g.men) do if not a.dead and a.h.Health>0 then n+=1 end end return n end
function Guards.alarm(g,p,seconds)
    if not S or g.trust and g.trust(p) then return end -- R162: the garrison of SOLITUDE knows its own people
    local t=os.clock()
    local new=not g.foes[p] or g.foes[p]<t
    g.foes[p]=math.max(g.foes[p] or 0,t+(seconds or 20)) g.last=t
    if new then
        local n=p:GetAttribute("Wanted") or 0
        if n<g.stars then pcall(S.wanted.Invoke,S.wanted,"add",p,g.stars-n,"guards") else pcall(S.wanted.Invoke,S.wanted,"seen",p) end
        for _,a in ipairs(g.men) do a.react=t+(a.hard>1.5 and .1 or .25)+math.random()*(a.hard>1.5 and .3 or .6) a.aimAt=nil end
        if g.onAlarm then pcall(g.onAlarm,g,p) end
    end
end
local function sees(a,p,at,owner)
    local rp=RaycastParams.new() rp.FilterDescendantsInstances={S.folder,typeof(p)=="Instance" and p:IsA("Model") and p or p.Character} rp:AddToFilter(S.R.glass) if owner and owner.Character then rp:AddToFilter(owner.Character) end rp.RespectCanCollide=true
    local from=a.m.Head.Position
    return not workspace:Raycast(from,at-from,rp)
end
local function step(g,a,t,foe,at,h)
    if a.dead or a.h.Health<=0 or not a.m.Parent then return end
    if (a.m:GetAttribute("Tased") or 0)>t then a.fire=t+.7 a.face.Enabled=false return end
    a.face.Enabled=true
    local here=a.r.Position
    if here.Y<-20 then a.r.CFrame=a.post return end
    local function arm(up) if a.arm and not pcall(function() a.arm.C0=a.rest*A(up and 1.51 or 0,0,0) end) then a.arm=nil end if not a.arm then a.m:SetAttribute("Aim",up or nil) end end
    if not foe then
        a.sight=nil a.aimAt=nil arm(false)
        local d=V(a.post.X-here.X,0,a.post.Z-here.Z)
        if d.Magnitude>(g.escort and 2.6 or 2) then a.h.WalkSpeed=g.escort and math.clamp(d.Magnitude*2.4,8,27) or 9 a.h:MoveTo(a.post.Position) a.face.CFrame=CFrame.lookAt(Vector3.zero,d)
        else a.face.CFrame=a.post.Rotation end
        return
    end
    local flat=V(at.X-here.X,0,at.Z-here.Z) local dist=(at-here).Magnitude
    if flat.Magnitude>.5 then a.face.CFrame=CFrame.lookAt(Vector3.zero,flat) end
    if t<(a.react or 0) then return end
    -- a rifle at arm's length or with an empty magazine: the pistol comes out
    a.first=a.first or a.gun
    if a.spare then a.close=dist<(a.close and 13 or 8) end -- not to and fro at the border
    local want=a.close and a.spare or a.first
    if want~=a.weapon then a.gun=want Force.equip(a,want,S.store) a.fire=t+.45 end
    local visible=dist<g.sight and sees(a,foe,at,g.escort)
    if visible and not g.escort then g.foes[foe]=math.max(g.foes[foe] or 0,t+14) g.last=t if t>=(g.seenAt or 0) then g.seenAt=t+1 pcall(S.wanted.Invoke,S.wanted,"seen",foe) end end
    -- a step aside every second or two, never away from the post
    if t>=a.goalAt then
        a.goalAt=t+.9+math.random()*1.3 a.way=(a.way or (a.i%2==0 and 1 or -1))*(math.random()<.6 and -1 or 1)
        local dir=flat.Magnitude>1 and flat.Unit or V(0,0,-1)
        local goal=here+dir:Cross(V(0,1,0))*a.way*(3+math.random()*4)+dir*(visible and (dist>45 and 4 or dist<14 and -4 or 0) or 7)
        local off=V(goal.X-a.post.X,0,goal.Z-a.post.Z)
        if off.Magnitude>g.reach then goal=a.post.Position+off.Unit*g.reach end
        local rp=RaycastParams.new() rp.FilterDescendantsInstances={S.folder} rp.RespectCanCollide=true
        local go=V(goal.X-here.X,0,goal.Z-here.Z)
        a.goal=go.Magnitude>1 and not workspace:Blockcast(C(here),V(2.4,3.4,2.4),go,rp) and goal or nil
    end
    a.h.WalkSpeed=t<(a.flinch or 0) and 3 or 11
    a.h:MoveTo(a.goal or here)
    local rule=Force.armed(3,a.gun)
    local range=h and rule.foot+14 or rule.range
    local hot=visible and dist<range and t>=(a.flinch or 0)
    arm(visible)
    if not hot then a.aimAt=nil return end
    if not a.aimAt then a.aimStart=t a.aimAt=t+(a.hard>1.5 and .3 or .55)+math.random()*(a.hard>1.5 and .25 or .4) end
    if t<a.aimAt or t<a.fire then return end
    local clock=g.clocks[(a.i-1)%(g.barrels or 1)+1] or {} g.clocks[(a.i-1)%(g.barrels or 1)+1]=clock
    if not Force.round(clock,rule,t,math.random,a) then return end
    a.shots=(a.shots or 0)+1 a.fired=(a.fired or 0)+1
    if a.shots>=(a.gun=="shotgun" and 6 or a.gun=="rifle" and 24 or 12) then a.shots=0 a.fire=t+2.3 end
    local pace=h and h.RootPart and h.RootPart.AssemblyLinearVelocity.Magnitude or not h and (g.pace or 0) or 0
    local power=Force.power(rule,dist)
    if g.escort and typeof(foe)=="Instance" and foe:IsA("Model") then -- R91: a bodyguard fires at somebody who is no player
        local from=a.m.Sidearm.CFrame*V(0,0,-.8) local hit=h and math.random()<Force.accuracy(dist,pace,false,3,t-(a.aimStart or t),false,a.gun)*.9 local to=hit and at or at+V(math.random()*6-3,math.random()*3-2.4,math.random()*6-3)
        if Force.remote then for _,q in ipairs(S.players:GetPlayers()) do local w=Guards.place(q) if w and (w-here).Magnitude<320 then Force.remote:FireClient(q,"force","shot",{from,to,a.gun,true}) end end end
        if hit then foe:SetAttribute("LastHit",(at-from).Unit) h:TakeDamage(({rifle=17,pistol=15,shotgun=30})[a.gun] or 15) end
        return
    end
    power*=g.escort and 1 or a.hard local r={gun=a.gun,body=(rule.body or 7)*power,damage=(rule.damage or 2)*power}
    Force.volley(foe,r,a.m.Sidearm.CFrame*V(0,0,-.8),at,h,Force.accuracy(dist,pace,not h,a.hard>1.5 and 5 or 3,t-(a.aimStart or t),foe:GetAttribute("Crouch")==true,a.gun))
end
-- R91: two men who walk beside a player: on foot they are there, in a car, at home and in the air they are not. They answer whoever
-- fights him: policemen as long as he is wanted, guards that he has angered, a player who has hit him
Guards.STAY=360
function Guards.escort(p)
    for _,g in ipairs(groups) do if g.escort==p then return nil end end
    local g=Guards.group({at=V(0,-500,0),posts={{cf=C(),gun="rifle",look="body"},{cf=C(),gun="pistol",look="body"}},reach=10,hear=0,cap=0,stars=0,near=1e9,sight=95,once=true,tag="",look="body"})
    g.escort=p g.till=os.clock()+Guards.STAY g.life={240,240} return g
end
function Guards.escorted(p) for _,g in ipairs(groups) do if g.escort==p then return g end end end
local function walk(g,t)
    local p=g.escort local root,h=rootOf(p)
    if not p.Parent or t>g.till then Guards.remove(g) if p.Parent and S.say then S.say(p,"СМЕНА ОХРАНЫ ЗАКОНЧИЛАСЬ") end return end
    local out=root and h and h.Health>0 and p:GetAttribute("OnFoot")==true for _,k in ipairs({"InApartment","InParking","InStore","InScene","Studio","Flying"}) do if p:GetAttribute(k) then out=false end end
    for i,a in pairs(g.men) do if a.h.Health<=0 and not a.dead then a.fall() end g.life[i]=a.dead and 0 or a.h.Health end
    if not out then for _,a in pairs(g.men) do if not a.dead then a.m:Destroy() end end g.men={} g.wait=t+1 return end
    if g.life[1]<=0 and g.life[2]<=0 then Guards.remove(g) if S.say then S.say(p,"ОХРАНА ВЫБЫЛА") end return end
    if t<(g.wait or 0) then return end
    local look=V(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z) look=look.Magnitude>.1 and look.Unit or V(0,0,-1)
    local mid=CFrame.lookAt(root.Position,root.Position+look) g.at=root.Position
    if #g.men==0 then if not rs:FindFirstChild("R68Officer") then return end for i,post in ipairs(g.posts) do post.cf=mid*C(i==1 and -4.4 or 4.4,.2,3.6) local a=man(g,post,i) if not a then g.men={} return end a.h.MaxHealth=240 a.h.Health=math.max(1,g.life[i]) if g.life[i]<=0 then a.dead=true a.m:Destroy() end g.men[i]=a end end
    -- who is against him
    local foe,at,hum,best,many=nil,nil,nil,80,0 local wanted=(p:GetAttribute("Wanted") or 0)>0
    local function consider(m,hh,pos,who) local d=(pos-g.at).Magnitude if d<80 then many+=1 if d<best then best,foe,at,hum=d,who or m,pos,hh end end end
    if wanted then for _,m in ipairs(S.folder:GetChildren()) do if m:GetAttribute("Police") and not m:GetAttribute("Guard") then local hh,r=m:FindFirstChildOfClass("Humanoid"),m:FindFirstChild("HumanoidRootPart") if hh and r and hh.Health>0 then consider(m,hh,r.Position) end end end end
    for _,o in ipairs(groups) do if o~=g and not o.escort and (o.foes[p] or 0)>t then for _,a in ipairs(o.men) do if not a.dead and a.h.Health>0 then consider(a.m,a.h,a.r.Position) end end end end
    local enemy=S.against and S.against(p) if enemy then local pos,hh=Guards.place(enemy) if pos and hh then consider(nil,hh,pos,enemy) end end
    for i,a in ipairs(g.men) do if not a.dead then
        a.post=mid*C(i==1 and -4.4 or 4.4,0,3.6) local off=a.r.Position-a.post.Position
        if off.Magnitude>46 or math.abs(off.Y)>13 then a.r.CFrame=a.post a.r.AssemblyLinearVelocity=Vector3.zero end
        if many>0 and foe and t>(a.wearAt or 0) then a.wearAt=t+1.6 a.h:TakeDamage(math.min(many,4)*4.5) end -- they are shot at as well
        step(g,a,t,foe,at,hum)
    end end
end
function Guards.tick(g,t)
    if g.escort then return walk(g,t) end
    local close,foe,at,h,best=false,nil,nil,nil,1e9
    for _,p in ipairs(S.players:GetPlayers()) do
        local pos,hum=Guards.place(p)
        if pos and not p:GetAttribute("Down") then
            local d=(pos-g.at).Magnitude
            if d<g.near then close=true end
            local hostile=(g.foes[p] or 0)>t
            if d<g.near*1.3 and hostile and d<best then best,foe,at,h=d,p,pos,hum end
            -- a drawn weapon next to a guard: a word first
            if g.warn and not hostile and hum and #g.men>0 then
                local tool=p.Character:FindFirstChildOfClass("Tool") local near
                if tool and tool:GetAttribute("Kind") then for _,a in ipairs(g.men) do if not a.dead and (a.r.Position-pos).Magnitude<g.warn then near=a break end end end
                g.told=g.told or {}
                if near then
                    local q=g.told[p] or {t=t,n=0} g.told[p]=q
                    if q.n==0 then q.n=1 bubble(near,"УБЕРИТЕ ОРУЖИЕ!",0x7A2A1E) elseif q.n==1 and t-q.t>2.2 then q.n=2 bubble(near,"ПОСЛЕДНЕЕ ПРЕДУПРЕЖДЕНИЕ",0x9A2418) elseif t-q.t>4.4 then g.told[p]=nil Guards.alarm(g,p) end
                    near.face.CFrame=CFrame.lookAt(Vector3.zero,V(pos.X-near.r.Position.X,0,pos.Z-near.r.Position.Z)+V(0,0,1e-3))
                elseif g.told[p] and t-g.told[p].t>7 then g.told[p]=nil end
            end
        else g.foes[p]=nil end
    end
    for p,till in pairs(g.foes) do if till<t or not p.Parent then g.foes[p]=nil end end
    local quiet=not foe and t-(g.last or -1e9)>12
    if #g.men==0 then
        if close and not g.empty and t>=(g.back or 0) and rs:FindFirstChild("R68Officer") then
            for i,post in ipairs(g.posts) do g.men[i]=man(g,post,i) end
        end
        return
    end
    if quiet and not close and not g.once then for _,a in ipairs(g.men) do if not a.dead then a.m:Destroy() end end g.men={} return end
    for _,a in ipairs(g.men) do if a.h.Health<=0 and not a.dead then a.fall() end end
    if Guards.alive(g)==0 then
        if not g.cleared then g.cleared=true if g.onCleared then pcall(g.onCleared,g) end end
        if not g.once and t-(g.last or t)>g.respawn then g.men={} g.cleared=nil g.back=0 end
        return
    end
    if foe and not h then
        local q=g.track if q and q.p==foe and t-q.t<1 then g.pace=(at-q.at).Magnitude/math.max(t-q.t,.05) end g.track={p=foe,at=at,t=t}
    end
    for _,a in ipairs(g.men) do step(g,a,t,foe,at,h) end
end
-- ===================================================================== a weapon on the ground
function Guards.drop(kind,pos,who)
    if not S or not Guards.TITLE[kind] then return end
    if who then if who.left then return end who.left=true end
    local rp=RaycastParams.new() rp.FilterDescendantsInstances={S.folder,S.loot} rp.RespectCanCollide=true
    local hit=workspace:Raycast(pos+V(0,1.5,0),V(0,-14,0),rp)
    local floor=hit and hit.Position or pos-V(0,2.8,0)
    local m=Instance.new("Model") m.Name="Loot_"..kind
    local h=Instance.new("Part") h.Name="Handle" h.Size=V(.6,.3,.6) h.Transparency=1 h.Anchored=true h.CanCollide=false h.CanTouch=false h.CanQuery=false h.CastShadow=false
    h.CFrame=C(floor+V(0,.22,0))*A(0,math.random()*6.28,0)*A(0,0,math.pi/2) h.Parent=m m.PrimaryPart=h
    local shelf=rs:FindFirstChild("NYDAssets")
    local ok,done=pcall(function() return shelf and require(S.store.Guns).dress(m,h,shelf,kind,{}) end)
    if not ok or not done then h.Transparency=0 h.Color=Color3.fromRGB(26,27,30) h.Size=V(.28,.6,kind=="pistol" and 1.2 or 3) end
    for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true end end
    local glow=Instance.new("Highlight") glow.FillTransparency=.82 glow.FillColor=Color3.fromRGB(255,190,90) glow.OutlineColor=Color3.fromRGB(255,196,96) glow.OutlineTransparency=.25 glow.DepthMode=Enum.HighlightDepthMode.Occluded glow.Parent=m
    local q=Instance.new("ProximityPrompt") q.Name="Take" q.Style=Enum.ProximityPromptStyle.Custom q.ObjectText=Guards.TITLE[kind] q.ActionText="Подобрать"
    q.HoldDuration=0 q.MaxActivationDistance=7.5 q.RequiresLineOfSight=false q.KeyboardKeyCode=Enum.KeyCode.E q.GamepadKeyCode=Enum.KeyCode.ButtonY q.Parent=h
    m.Parent=S.loot
    local rec={m=m,kind=kind,till=os.clock()+Guards.KEEP} loot[#loot+1]=rec
    while #loot>16 do local old=table.remove(loot,1) old.m:Destroy() end
    q.Triggered:Connect(function(p)
        local root,hum=rootOf(p)
        if rec.taken or not root or not hum or hum.Health<=0 or p:GetAttribute("OnFoot")~=true or (root.Position-h.Position).Magnitude>12 then return end
        local got=S.give(p,kind)
        if got then rec.taken=true local i=table.find(loot,rec) if i then table.remove(loot,i) end m:Destroy() end
    end)
    return rec
end
function Guards.start(o) -- o: R,store,cops,players,give(p,kind)
    S=o S.players=S.players or game:GetService("Players")
    local storage=game:GetService("ServerStorage")
    S.wanted=storage:WaitForChild("NYD_Wanted")
    local shots=storage:WaitForChild("NYD_Shot")
    S.folder=workspace:FindFirstChild("MidtownPatrol") or Instance.new("Folder") S.folder.Name="MidtownPatrol" S.folder.Parent=workspace
    S.loot=Instance.new("Folder") S.loot.Name="NYDLoot" S.loot.Parent=workspace
    Force.drop=function(kind,pos,a) return Guards.drop(kind,pos,a) end
    shots.Event:Connect(function(p,origin,part,hit)
        if typeof(origin)~="Vector3" then return end
        for _,g in ipairs(groups) do if g.escort==p then continue end
            local struck=false
            if part then for _,a in ipairs(g.men) do if part:IsDescendantOf(a.m) then struck=true break end end end
            if struck or #g.men>0 and Guards.alive(g)>0 and ((origin-g.at).Magnitude<g.hear or typeof(hit)=="Vector3" and (hit-g.at).Magnitude<18) then Guards.alarm(g,p) end
        end
    end)
    S.players.PlayerRemoving:Connect(function(p) for _,g in ipairs(groups) do g.foes[p]=nil if g.told then g.told[p]=nil end end end)
    task.spawn(function()
        while true do
            task.wait(.15)
            local t=os.clock()
            for i=#groups,1,-1 do
                local g=groups[i]
                local ok,err=pcall(Guards.tick,g,t)
                if not ok and not g.bad then g.bad=true warn("[NYD] guards: "..tostring(err)) end
            end
            for i=#loot,1,-1 do if t>loot[i].till then loot[i].m:Destroy() table.remove(loot,i) end end
        end
    end)
    return Guards
end
return Guards
