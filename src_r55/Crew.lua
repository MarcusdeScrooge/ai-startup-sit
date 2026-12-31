-- R163. THE CREW of a big job (module Caper): friends and opponents who live only on the device of one player, as in the first night (module Night), with
-- what a long job needs besides: guards who walk their rounds with a torch and can be passed or put to sleep from behind, men who come in by a door,
-- the words of the friends, a mark in the world, and a player who is lifted up again when he goes down. Nobody bleeds: who is beaten goes up in smoke.
local Crew={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,min,max,pi,sin,cos,clamp=math.floor,math.min,math.max,math.pi,math.sin,math.cos,math.clamp
Crew.SEE,Crew.WIDE=40,.80 -- how far the light of a torch shows somebody, and how wide (cosine)
Crew.RULE={pistol={.36,3,1.4,6},shotgun={.95,1,1.9,12},rifle={.14,4,1.5,4.2}} -- between shots, shots in a burst, pause, what it costs the player
-- how fast a guard grows sure: distance, the angle as a cosine, crouching, speed of the player. 0: he sees and hears nothing
function Crew.notice(d,angle,low,speed)
    local k=0 if d<Crew.SEE and angle>Crew.WIDE then k=(d<13 and 2.6 or d<25 and 1.25 or .7)*(low and .55 or 1) end
    if d<15 and speed>17 then k=max(k,1.1) elseif d<5.5 and speed>3 and not low then k=max(k,.8) end return k
end
-- c: G,R,player,street,store,Force,input
function Crew.client(c)
    local G,player,street=c.G,c.player,c.street local rs=game:GetService("ReplicatedStorage") local K={list={},sus=0} local GOLD,RED,GREEN=0xF2C14E,0xFF6A5C,0x9BE36C
    local function hx(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end K.hx=hx
    local function body() local ch=player.Character return ch and ch:FindFirstChild("HumanoidRootPart"),ch and ch:FindFirstChildOfClass("Humanoid"),ch end K.body=body
    -- ---------- the words of the friends at the foot of the screen, while one plays
    local gui=Instance.new("ScreenGui") gui.Name="NYDCrew" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=8 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui") K.gui=gui
    local function label(y,size,color,font) local t=Instance.new("TextLabel") t.AnchorPoint=Vector2.new(.5,.5) t.BackgroundTransparency=1 t.Position=UDim2.fromScale(.5,y) t.Size=UDim2.new(.62,0,0,size*2.5) t.Font=font t.TextSize=size t.TextWrapped=true t.TextColor3=hx(color) t.TextStrokeTransparency=.3 t.Text="" t.Parent=gui return t end
    local who,words=label(.7,14,GOLD,Enum.Font.GothamBlack),label(.755,19,0xF5FAFC,Enum.Font.GothamBold) local talk={} K.who,K.words=who,words
    function K.talk(name,text,sec) talk[#talk+1]={name,text,sec or max(2.2,utf8.len(text)*.062)} end
    function K.hush() table.clear(talk) K.line=nil who.Text="" words.Text="" if G.voice then G.voice.hush() end end
    function K.now(name,text,sec) K.hush() K.talk(name,text,sec) end -- it cannot wait
    function K.speak(t)
        if K.line and t<K.line.till then return end if K.line==nil and not talk[1] then return end
        local q=table.remove(talk,1) local d=q and G.voice and G.voice.say(q[2]) or 0 K.line=q and {till=t+(d>0 and d+.35 or q[3])} or nil who.Text=q and q[1] or "" words.Text=q and q[2] or ""
    end
    -- ---------- people
    local folder
    function K.open(name) if folder then folder:Destroy() end folder=Instance.new("Folder") folder.Name=name or "NYDCrew" folder.Parent=workspace K.folder=folder gui.Enabled=true K.loud=nil K.sus=0 return folder end
    function K.smoke(p,n)
        local a=Instance.new("Attachment") a.Parent=workspace.Terrain a.WorldPosition=p local e=Instance.new("ParticleEmitter") e.Texture="rbxassetid://126272360167807" e.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid2x2 e.FlipbookMode=Enum.ParticleFlipbookMode.Random e.FlipbookStartRandom=true
        e.Enabled=false e.Lifetime=NumberRange.new(.45,.9) e.Speed=NumberRange.new(2,5) e.SpreadAngle=Vector2.new(180,180) e.Rotation=NumberRange.new(0,360) e.Drag=2.5 e.Color=ColorSequence.new(hx(0xECEEF2)) e.Size=NumberSequence.new(1.1,3.6) e.Transparency=NumberSequence.new(.25,1) e.Parent=a e:Emit(n or 16) game:GetService("Debris"):AddItem(a,1.6)
    end
    -- o: name,look,who,gun,hp,side ("they" or "we"),boss, rounds={points of the world}: he walks from one to the next with his torch, path: the way in before he fights
    function K.man(o,cf)
        local src=rs:FindFirstChild("R68Officer") if not src or not folder then return end
        local m=src:Clone() m.Name="Crew_"..o.side c.Force.outfit(m,o.look or "body",o.who) for _,d in ipairs(m:GetDescendants()) do if d:IsA("BillboardGui") then d:Destroy() end end
        local h,r=m:FindFirstChildOfClass("Humanoid"),m.HumanoidRootPart h.BreakJointsOnDeath=false h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None h.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff h.MaxHealth=1e6 h.Health=1e6 h.AutoRotate=false h.WalkSpeed=15
        r.Anchored=false m:PivotTo(cf) m.Parent=folder
        local a={m=m,h=h,r=r,side=o.side,gun=o.gun or "pistol",hp=o.hp or 100,full=o.hp or 100,post=o.post or cf.Position,fire=0,move=0,name=o.name or "",boss=o.boss,arm=m:FindFirstChild("RightShoulder",true),rounds=o.rounds,leg=1,path=o.path and table.clone(o.path),sus=0,n=o.n}
        if a.arm and not a.arm:IsA("Motor6D") then a.arm=nil end if a.arm then a.rest=a.arm.C0 end
        pcall(c.Force.equip,a,a.gun,c.store) local side=m:FindFirstChild("Sidearm") if side then side.Transparency=a.kit and 1 or 0 end a.barrel=side or r
        local w=Instance.new("Attachment") w.Parent=r local f=Instance.new("AlignOrientation") f.Mode=Enum.OrientationAlignmentMode.OneAttachment f.Attachment0=w f.MaxTorque=1e6 f.Responsiveness=o.rounds and 9 or 24 f.CFrame=cf.Rotation f.Parent=r a.face=f
        local an=h:FindFirstChildOfClass("Animator") or Instance.new("Animator",h) local tracks={} for i,id in ipairs({507777826,507767714}) do local clip=Instance.new("Animation") clip.AnimationId="rbxassetid://"..id local ok,t=pcall(an.LoadAnimation,an,clip) if ok then t.Looped=true tracks[i]=t end clip:Destroy() end
        local cur=nil h.Running:Connect(function(s) local n=s>1 and tracks[s>12 and 2 or 1] or nil if n~=cur then if cur then cur:Stop(.15) end cur=n if n then n:Play(.14) end end end)
        if o.side=="they" then local g=Instance.new("Highlight") g.FillTransparency=1 g.OutlineColor=hx(o.boss and GOLD or RED) g.OutlineTransparency=.35 g.DepthMode=Enum.HighlightDepthMode.Occluded g.Parent=m a.edge=g
        else local b=Instance.new("BillboardGui") b.Size=UDim2.fromOffset(120,18) b.StudsOffsetWorldSpace=V(0,3.4,0) b.MaxDistance=70 b.Adornee=m:FindFirstChild("Head") or r b.Parent=m local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Font=Enum.Font.GothamBold t.TextSize=12 t.TextColor3=hx(GREEN) t.TextStrokeTransparency=.5 t.Text=a.name t.Parent=b end
        if o.rounds then -- the torch: a real light and a beam one can see and keep out of
            local s=Instance.new("SpotLight") s.Face=Enum.NormalId.Front s.Angle=62 s.Range=46 s.Brightness=4.5 s.Color=Color3.fromRGB(255,240,210) s.Shadows=(G.quality or 2)>=3 s.Parent=r a.torch=s
            local p,q=Instance.new("Attachment"),Instance.new("Attachment") p.Position=V(.8,.4,-1.2) q.Position=V(0,-2.6,-34) p.Parent=r q.Parent=r local b=Instance.new("Beam") b.Attachment0=p b.Attachment1=q b.Width0=.5 b.Width1=19 b.FaceCamera=true b.LightEmission=1 b.LightInfluence=0 b.Color=ColorSequence.new(Color3.fromRGB(255,238,200)) b.Transparency=NumberSequence.new(.80,1) b.Segments=6 b.Parent=r a.beam=b
            local g=Instance.new("BillboardGui") g.Size=UDim2.fromOffset(30,30) g.StudsOffsetWorldSpace=V(0,4.1,0) g.AlwaysOnTop=true g.MaxDistance=120 g.Enabled=false g.Parent=m local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Font=Enum.Font.GothamBlack t.TextScaled=true t.TextColor3=hx(GOLD) t.TextStrokeTransparency=.2 t.Text="?" t.Parent=g a.doubt=g a.mark=t
            local k=Instance.new("ProximityPrompt") k.Name="Sleep" k.ActionText="УСЫПИТЬ" k.ObjectText="Человек Короля вас не видит" k.HoldDuration=.35 k.MaxActivationDistance=8 k.RequiresLineOfSight=false k.Style=Enum.ProximityPromptStyle.Custom k.Enabled=false k.Parent=r k.Triggered:Connect(function() K.sleep(a) end) a.nap=k
        end
        K.list[#K.list+1]=a return a
    end
    local function aim(a,up) if a.arm then pcall(function() a.arm.C0=a.rest*A(up and 1.51 or 0,0,0) end) end end
    local function left() local n=0 for _,q in ipairs(K.list) do if q.side=="they" and not q.dead then n+=1 end end K.left=n return n end K.count=left
    local function fall(a,push,soft)
        if a.dead then return end a.dead=true a.face:Destroy() if a.torch then a.torch.Enabled=false a.beam.Enabled=false a.nap.Enabled=false a.doubt.Enabled=false end
        pcall(function()
            for _,j in ipairs(a.m:GetDescendants()) do if j:IsA("Motor6D") and j.Part0 and j.Part1 then
                local x,y=Instance.new("Attachment"),Instance.new("Attachment") x.CFrame=j.C0 x.Parent=j.Part0 y.CFrame=j.C1 y.Parent=j.Part1 local b=Instance.new("BallSocketConstraint") b.Attachment0=x b.Attachment1=y b.LimitsEnabled=true b.UpperAngle=55 b.Parent=j.Part0 j.Enabled=false end end
            for _,p in ipairs(a.m:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=p~=a.r and p.Transparency<1 end end
            a.h:ChangeState(Enum.HumanoidStateType.Physics) local t=a.m:FindFirstChild("UpperTorso") if t and push then t:ApplyImpulse(push*t.AssemblyMass*(soft and 5 or 26)) end
        end)
        local f=folder task.delay(1.05,function() if folder~=f then return end local t=a.m:FindFirstChild("UpperTorso") if t then K.smoke(t.Position) end a.m:Destroy() local i=table.find(K.list,a) if i then table.remove(K.list,i) end end)
        left() if a.boss and K.fallen then K.fallen(a) end
    end
    K.fall=fall
    function K.sleep(a) if a.dead or K.loud then return false end fall(a,a.r.CFrame.LookVector,true) K.slept=(K.slept or 0)+1 if G.arms and G.arms.hitMark then G.arms.hitMark(3) end if K.onSleep then K.onSleep(a) end return true end
    -- a shot of the player struck something: was it one of them (called by module Arms). true: the server need not look for it
    function K.shot(part,dir,tool)
        if not folder then return false end
        for _,a in ipairs(K.list) do if part:IsDescendantOf(a.m) then
            if a.dead or a.side=="we" then return true end
            local d=max(26,tonumber(tool:GetAttribute("Damage")) or 30) local pellets=tool:GetAttribute("Pellets") or 1 if pellets>1 then d=max(d,64) end local head=part.Name=="Head" if head then d*=2.2 end
            a.hp-=d a.flinch=os.clock()+.3 if not (tool:GetAttribute("Suppressed") and a.hp<=0 and not K.loud) then K.alarm() end local over=a.hp<=0 if G.arms and G.arms.hitMark then G.arms.hitMark((over and 3 or 1)+(head and 1 or 0)) end if over then fall(a,dir) end return true
        end end
        if not tool:GetAttribute("Suppressed") then K.alarm() end return false
    end
    function K.alarm(a)
        if K.loud or not K.armed then return false end K.loud=os.clock() K.sus=1
        for _,q in ipairs(K.list) do if q.side=="they" and not q.dead then if q.nap then q.nap.Enabled=false end if q.doubt then q.mark.Text="!" q.mark.TextColor3=hx(RED) q.doubt.Enabled=q==a end if q.face then q.face.Responsiveness=24 end end end
        if K.onAlarm then K.onAlarm(a) end return true
    end
    local function clear(a,b,skip) local rp=RaycastParams.new() rp.FilterDescendantsInstances={folder,player.Character,skip} rp.RespectCanCollide=true return not workspace:Raycast(a,b-a,rp) end K.clear=clear
    local function hurt(sum,from,t) -- the player goes down and is lifted up again: a job is not lost by one bullet
        local root,hum=body() if not hum then return end K.hurt=t local h=hum.Health-sum if h>4 then hum.Health=h else hum.Health=hum.MaxHealth K.downs=(K.downs or 0)+1 if K.onDown then K.onDown(K.downs) end end
        player:SetAttribute("HurtFrom",from) player:SetAttribute("HurtN",(player:GetAttribute("HurtN") or 0)%1e6+1)
    end
    K.hit=hurt
    local function calm(a,t,root) -- his round, and what he notices on it
        local here=a.r.Position local to=a.rounds[a.leg] local d=V(to.X-here.X,0,to.Z-here.Z)
        if a.sus<.3 then if d.Magnitude<2.2 then if not a.rest_ then a.rest_=t+1.2+math.random()*1.6 elseif t>a.rest_ then a.rest_=nil a.leg=a.leg%#a.rounds+1 end else a.h.WalkSpeed=6.5 a.h:MoveTo(V(to.X,here.Y,to.Z)) a.face.CFrame=CFrame.lookAt(Vector3.zero,d) end
        else a.h:MoveTo(here) end
        local q=root.Position-here local flat=V(q.X,0,q.Z) local dist=q.Magnitude local see=0
        if dist<Crew.SEE+4 and math.abs(q.Y)<9 then
            local ang=flat.Magnitude>.1 and a.r.CFrame.LookVector:Dot(flat.Unit) or 1 local v=root.AssemblyLinearVelocity local low=G.arms and G.arms.state and G.arms.state.crouch
            see=Crew.notice(dist,ang,low==true,V(v.X,0,v.Z).Magnitude) if see>0 and not clear(here+V(0,1.4,0),root.Position+V(0,.8,0)) then see=0 end
            a.nap.Enabled=dist<9 and ang<.25 and a.sus<.75 else a.nap.Enabled=false end
        a.sus=clamp(a.sus+(see>0 and see or -.42)*K.step,0,1) if a.sus>.3 and see>0 and flat.Magnitude>.5 then a.face.CFrame=CFrame.lookAt(Vector3.zero,flat) end
        a.doubt.Enabled=a.sus>.18 K.sus=max(K.sus,a.sus) if a.sus>=1 then K.alarm(a) end
    end
    local function think(a,t)
        if a.dead or not a.m.Parent then return end local root,hum=body() if not root then return end local here=a.r.Position
        if K.bottom and here.Y<K.bottom then a.m:PivotTo(C(a.side=="we" and root.Position+V(0,1,0) or a.post+V(0,1,0))) a.r.AssemblyLinearVelocity=Vector3.zero end
        if a.side=="they" and not K.loud then if a.rounds then calm(a,t,root) end return end
        if a.path and a.path[1] then -- on his way in
            local to=a.path[1] local d=V(to.X-here.X,0,to.Z-here.Z) if d.Magnitude<3.2 or t>(a.late or t+1) then table.remove(a.path,1) a.late=nil else a.late=a.late or t+d.Magnitude/16+1.5 a.h.WalkSpeed=20 a.h:MoveTo(V(to.X,here.Y,to.Z)) a.face.CFrame=CFrame.lookAt(Vector3.zero,d) end if a.path[1] then return end a.path=nil
        end
        local foe,fp,own,bd=nil,nil,false,1e9
        if a.side=="they" then
            if t<K.loud+(a.boss and 1.4 or .7) then return end
            for _,q in ipairs(K.list) do if q.side=="we" then local d=(q.r.Position-here).Magnitude*1.5 if d<bd then bd,foe,fp=d,q,q.r.Position end end end
            local d=(root.Position-here).Magnitude if d<bd then bd,foe,fp,own=d,nil,root.Position,true end
        else for _,q in ipairs(K.list) do if q.side=="they" and not q.dead and K.loud then local d=(q.r.Position-here).Magnitude if d<bd and d<150 then bd,foe,fp=d,q,q.r.Position end end end end
        if t>a.move then
            a.move=t+.7+math.random()*.8
            if a.side=="we" then
                local look=root.CFrame.LookVector look=V(look.X,0,look.Z) look=look.Magnitude>.1 and look.Unit or V(0,0,-1) local side=look:Cross(V(0,1,0))*(a.n==1 and 4.6 or -4.6) local to=root.Position+side*(K.loud and 1 or .55)-look*(K.loud and 1.5 or 7+(a.n or 1)*2.5)
                if a.hold then to=a.hold elseif (root.Position-here).Magnitude>38 then a.m:PivotTo(C(root.Position-look*5+V(0,.4,0))) end a.h.WalkSpeed=(to-here).Magnitude>12 and 22 or 14 a.h:MoveTo(to)
            elseif fp then local off=V(math.random()*9-4.5,0,math.random()*9-4.5) local far=(a.post-here).Magnitude a.h.WalkSpeed=t<(a.flinch or 0) and 4 or far>14 and 17 or 11 a.h:MoveTo(a.post+off) end
        end
        if not fp then aim(a,false) local v=a.r.AssemblyLinearVelocity*V(1,0,1) if v.Magnitude>2 then a.face.CFrame=CFrame.lookAt(Vector3.zero,v) end return end
        local d=V(fp.X-here.X,0,fp.Z-here.Z) if d.Magnitude>.5 then a.face.CFrame=CFrame.lookAt(Vector3.zero,d) end
        local see=clear(here+V(0,1.4,0),fp+V(0,1,0)) aim(a,see) if not see or t<a.fire or t<(a.flinch or 0) then return end
        local q=Crew.RULE[a.gun] or Crew.RULE.pistol a.burst=(a.burst or 0)+1 a.fire=t+q[1] if a.burst>=q[2] then a.burst=0 a.fire=t+q[3]+math.random()*.6 end
        local far=(fp-here).Magnitude local hit=math.random()<(a.side=="we" and .46 or clamp(.62-far*.006,.2,.54)*(K.mild or 1)) local from=(a.barrel.CFrame*C(0,0,-.8)).Position local to=hit and fp+V(0,.6,0) or fp+V(math.random()*7-3.5,math.random()*4-1,math.random()*7-3.5)
        if street.windowShot then street.windowShot(from,to,a.gun,not hit) end
        if hit and foe and a.side=="we" then foe.hp-=a.gun=="shotgun" and 22 or 9 foe.flinch=t+.2 if foe.hp<=0 then if foe.boss then foe.hp=1 else fall(foe,(to-from).Unit) end end -- the last word belongs to the player
        elseif hit and own then hurt(q[4],from,t) end
    end
    -- ---------- a mark in the world: where to go now
    local mark
    function K.point(p,color)
        K.to=p if not p then if mark then mark:Destroy() mark=nil end return end if not folder then return end
        if not mark or not mark.Parent then mark=Instance.new("Part") mark.Name="Mark" mark.Anchored=true mark.CanCollide=false mark.CanQuery=false mark.CanTouch=false mark.CastShadow=false mark.Shape=Enum.PartType.Cylinder mark.Material=Enum.Material.Neon mark.Size=V(.12,5,5) mark.Transparency=.45 mark.Parent=folder
            local b=Instance.new("BillboardGui") b.Size=UDim2.fromOffset(46,46) b.StudsOffsetWorldSpace=V(0,5,0) b.AlwaysOnTop=true b.Parent=mark local t=Instance.new("TextLabel") t.Name="T" t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Text="▼" t.Font=Enum.Font.GothamBlack t.TextScaled=true t.TextStrokeTransparency=.4 t.Parent=b end
        mark.Color=hx(color or GOLD) mark:FindFirstChild("T",true).TextColor3=hx(color or GOLD) mark.CFrame=C(p)*A(0,0,pi/2)
    end
    function K.wipe(side) for i=#K.list,1,-1 do local a=K.list[i] if not side or a.side==side then pcall(function() a.m:Destroy() end) table.remove(K.list,i) end end left() end
    function K.close() K.wipe() K.point(nil) K.hush() K.loud=nil K.armed=nil K.sus=0 K.onAlarm,K.onSleep,K.onDown,K.fallen,K.bottom,K.mild,K.downs=nil,nil,nil,nil,nil,nil,nil if folder then folder:Destroy() folder=nil K.folder=nil mark=nil end gui.Enabled=false end
    local nextThink=0
    function K.tick(dt)
        if not folder then return end local t=os.clock() K.speak(t) local vp=workspace.CurrentCamera.ViewportSize local k=clamp(min(vp.X/900,vp.Y/560),.62,1.25) who.TextSize=14*k words.TextSize=19*k
        if t>nextThink then K.step=min(.2,t-(K.stepAt or t-.1)) K.stepAt=t nextThink=t+.1 if not K.loud then K.sus=0 end for _,a in ipairs(K.list) do local ok,err=pcall(think,a,t) if not ok and not K.bad then K.bad=true warn("[NYD] crew: "..tostring(err)) end end end
        local _,hum=body() if hum and hum.Health>0 and hum.Health<hum.MaxHealth and t-(K.hurt or 0)>3.5 then hum.Health=min(hum.MaxHealth,hum.Health+dt*20) end
    end
    return K
end
return Crew
