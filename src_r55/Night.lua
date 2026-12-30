-- R139. THE FIRST NIGHT. The owner: "he comes in, a film is shown and then he is left alone; he does not know what to do and why".
-- So the game begins with a job and not with advice: a roof, a crew, a rope down the wall of a tower, a fight in the penthouse of Voss.
-- Then out of there in his car with the police behind (module Start), and the penthouse is the home and the base of the player.
-- The guards, the crew and the bag live only on the device of the player: ten newcomers can storm the same rooms at once. The server puts
-- him on the roof, waits for the word that it is done, pays once and gives the flat once. Nobody bleeds: who is beaten goes up in smoke.
local Night={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,min,max,pi,sin,cos=math.floor,math.min,math.max,math.pi,math.sin,math.cos
Night.HOME="penthouse"
Night.PAY=5000
Night.CAR="aervelto" -- the car of Voss
Night.LEAST=14 -- seconds: nobody is through with it sooner
Night.UP=37 -- from the floor of the flat to the roof over its front (measured: night139)
Night.CREW={{name="БИГ",look="body",who="Big",gun="rifle"},{name="КОСТА",look="body",who="Kosta",gun="shotgun"}}
-- places in the frame of the flat (x along the glass, z to the back wall); several for each: the first that is free is taken
Night.GUARDS={{gun="pistol",at={{0,-13},{4,-12},{-6,-14}}},{gun="pistol",at={{8,0},{7,4},{4,-2}}},{gun="shotgun",at={{-15,12},{-13,14},{-18,13}}},{gun="rifle",at={{4,12},{0,10},{8,12}}},{gun="rifle",at={{34,4},{33,8},{33,0}}}}
Night.BOSS={gun="pistol",at={{40,14},{37,12},{36,15},{42,17},{38,-17}}}
function Night.frame(R) for _,f in ipairs(R.flats) do if f.id==Night.HOME then return f.base,f end end end
function Night.roof(R) return Night.frame(R)*C(3,Night.UP+3.2,-7.5) end -- looking to the edge
-- ================================================================================================ server
-- c: R,store,rootOf,leave(p,cf) (out of everything, on his feet there),arm(p),own(p) (the flat, once),pay(p,sum,why),ready(p),funnel(p,n,name),away(p) (what comes next: the car),now
function Night.server(c)
    local R=c.R local now=c.now or os.clock local S={on=setmetatable({},{__mode="k"})} local net
    local function tell(p,...) if net then net:FireClient(p,...) end end
    function S.begin(p,first)
        if S.off or S.on[p] or c.ready(p)==false then return false end
        if not c.leave(p,Night.roof(R)) then return false end
        S.on[p]={t=now(),first=first==true} p:SetAttribute("InScene",true) p:SetAttribute("Night",1) c.arm(p) if first then c.funnel(p,1,"on the roof") end tell(p,"go",first==true) return true
    end
    function S.stop(p) if not S.on[p] then return false end S.on[p]=nil p:SetAttribute("InScene",nil) p:SetAttribute("Night",nil) tell(p,"off") return true end
    function S.word(p,op)
        local q=S.on[p] if not q then return end
        if op=="down" and not q.down then q.down=now() if q.first then c.funnel(p,2,"down the rope") end
        elseif op=="won" and q.down and not q.won and now()-q.t>=Night.LEAST then
            q.won=true if q.first then c.funnel(p,3,"the penthouse is ours") end
            local new=c.own(p) if new then c.pay(p,Night.PAY,"start") end tell(p,"paid",new and Night.PAY or 0)
            task.delay(c.wait or 4.6,function() if S.on[p]==q and p.Parent then S.stop(p) c.away(p,q.first) end end)
        end
    end
    net=Instance.new("RemoteEvent") net.Name="NightNet" net.Parent=c.store S.net=net
    net.OnServerEvent:Connect(function(p,op) if op=="again" then if c.again then c.again(p) end else S.word(p,op) end end)
    return S
end
-- ================================================================================================ client
-- c: G,R,player,street,store,ui,input,Force,Motors,say(title,sub,sec,color),chime(),veil(on,text,sec),light,siren(),glass(at)
function Night.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street local K={list={}} local net local GOLD,RED,GREEN=0xF2C14E,0xFF6A5C,0x9BE36C
    local base=Night.frame(R) local rs=game:GetService("ReplicatedStorage") local floorY=base.Position.Y
    local function hx(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
    local function at(x,y,z) return (base*C(x,y,z)).Position end
    local function body() local ch=player.Character return ch and ch:FindFirstChild("HumanoidRootPart"),ch and ch:FindFirstChildOfClass("Humanoid"),ch end
    -- ---------- the words of the crew at the foot of the screen, while one plays
    local gui=Instance.new("ScreenGui") gui.Name="NYDNight" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=8 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui") K.gui=gui
    local function label(y,size,color,font) local t=Instance.new("TextLabel") t.AnchorPoint=Vector2.new(.5,.5) t.BackgroundTransparency=1 t.Position=UDim2.fromScale(.5,y) t.Size=UDim2.new(.62,0,0,size*2.5) t.Font=font t.TextSize=size t.TextWrapped=true t.TextColor3=hx(color) t.TextStrokeTransparency=.3 t.Text="" t.Parent=gui return t end
    local who,words,hint,small=label(.7,14,GOLD,Enum.Font.GothamBlack),label(.755,19,0xF5FAFC,Enum.Font.GothamBold),label(.4,38,0xFFFFFF,Enum.Font.GothamBlack),label(.47,17,GOLD,Enum.Font.GothamBold)
    local talk={}
    function K.talk(name,text,sec) talk[#talk+1]={name,text,sec or max(2.2,utf8.len(text)*.062)} end
    local function speak(t)
        if K.line and t<K.line.till then return end if K.line==nil and not talk[1] then return end
        local q=table.remove(talk,1) local d=q and G.voice and G.voice.say(q[2]) or 0 K.line=q and {till=t+(d>0 and d+.35 or q[3])} or nil who.Text=q and q[1] or "" words.Text=q and q[2] or ""
    end
    -- ---------- people
    local folder
    local function free(x,z)
        local rp=OverlapParams.new() rp.FilterDescendantsInstances={folder,player.Character}
        for _,p in ipairs(workspace:GetPartBoundsInBox(base*C(x,3.3,z),V(2.6,4.8,2.6),rp)) do if p.CanCollide then return false end end
        return workspace:Raycast(at(x,3,z),V(0,-5,0))~=nil
    end
    K.free=free
    local function spot(list) for _,q in ipairs(list) do if free(q[1],q[2]) then return q end end return list[1] end
    local function smoke(p)
        local a=Instance.new("Attachment") a.Parent=workspace.Terrain a.WorldPosition=p local e=Instance.new("ParticleEmitter") e.Texture="rbxassetid://126272360167807" e.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid2x2 e.FlipbookMode=Enum.ParticleFlipbookMode.Random e.FlipbookStartRandom=true
        e.Enabled=false e.Lifetime=NumberRange.new(.45,.9) e.Speed=NumberRange.new(2,5) e.SpreadAngle=Vector2.new(180,180) e.Rotation=NumberRange.new(0,360) e.Drag=2.5 e.Color=ColorSequence.new(hx(0xECEEF2)) e.Size=NumberSequence.new(1.1,3.6) e.Transparency=NumberSequence.new(.25,1) e.Parent=a e:Emit(16) game:GetService("Debris"):AddItem(a,1.6)
    end
    local function man(o,cf) -- o: name,look,gun,hp,side ("they" or "we")
        local src=rs:FindFirstChild("R68Officer") if not src then return end
        local m=src:Clone() m.Name="Night_"..o.side c.Force.outfit(m,o.look,o.who)
        for _,d in ipairs(m:GetDescendants()) do if d:IsA("BillboardGui") then d:Destroy() end end
        local h,r=m:FindFirstChildOfClass("Humanoid"),m.HumanoidRootPart h.BreakJointsOnDeath=false h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None h.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff h.MaxHealth=1e6 h.Health=1e6 h.AutoRotate=false h.WalkSpeed=15
        r.Anchored=false m:PivotTo(cf) m.Parent=folder
        local a={m=m,h=h,r=r,side=o.side,gun=o.gun,hp=o.hp or 100,full=o.hp or 100,post=cf.Position,fire=0,move=0,name=o.name,boss=o.boss,arm=m:FindFirstChild("RightShoulder",true)}
        if a.arm and not a.arm:IsA("Motor6D") then a.arm=nil end if a.arm then a.rest=a.arm.C0 end
        pcall(c.Force.equip,a,o.gun,c.store) local side=m:FindFirstChild("Sidearm") if side then side.Transparency=a.kit and 1 or 0 end a.barrel=side or r
        local w=Instance.new("Attachment") w.Parent=r local f=Instance.new("AlignOrientation") f.Mode=Enum.OrientationAlignmentMode.OneAttachment f.Attachment0=w f.MaxTorque=1e6 f.Responsiveness=24 f.CFrame=cf.Rotation f.Parent=r a.face=f
        local an=h:FindFirstChildOfClass("Animator") or Instance.new("Animator",h) local tracks={} for i,id in ipairs({507777826,507767714}) do local clip=Instance.new("Animation") clip.AnimationId="rbxassetid://"..id local ok,t=pcall(an.LoadAnimation,an,clip) if ok then t.Looped=true tracks[i]=t end clip:Destroy() end
        local cur=nil h.Running:Connect(function(s) local n=s>1 and tracks[s>12 and 2 or 1] or nil if n~=cur then if cur then cur:Stop(.15) end cur=n if n then n:Play(.14) end end end)
        if o.side=="they" then local g=Instance.new("Highlight") g.FillTransparency=1 g.OutlineColor=hx(o.boss and GOLD or RED) g.OutlineTransparency=.35 g.DepthMode=Enum.HighlightDepthMode.Occluded g.Parent=m
        else local b=Instance.new("BillboardGui") b.Size=UDim2.fromOffset(120,18) b.StudsOffsetWorldSpace=V(0,3.4,0) b.MaxDistance=70 b.Adornee=m:FindFirstChild("Head") or r b.Parent=m local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Font=Enum.Font.GothamBold t.TextSize=12 t.TextColor3=hx(GREEN) t.TextStrokeTransparency=.5 t.Text=o.name t.Parent=b end
        K.list[#K.list+1]=a return a
    end
    local function aim(a,up) if a.arm then pcall(function() a.arm.C0=a.rest*A(up and 1.51 or 0,0,0) end) end end
    local function fall(a,push)
        if a.dead then return end a.dead=true a.face:Destroy()
        pcall(function()
            for _,j in ipairs(a.m:GetDescendants()) do if j:IsA("Motor6D") and j.Part0 and j.Part1 then
                local x,y=Instance.new("Attachment"),Instance.new("Attachment") x.CFrame=j.C0 x.Parent=j.Part0 y.CFrame=j.C1 y.Parent=j.Part1 local b=Instance.new("BallSocketConstraint") b.Attachment0=x b.Attachment1=y b.LimitsEnabled=true b.UpperAngle=55 b.Parent=j.Part0 j.Enabled=false end end
            for _,p in ipairs(a.m:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=p~=a.r and p.Transparency<1 end end
            a.h:ChangeState(Enum.HumanoidStateType.Physics) local t=a.m:FindFirstChild("UpperTorso") if t and push then t:ApplyImpulse(push*t.AssemblyMass*26) end
        end)
        task.delay(1.05,function() local t=a.m:FindFirstChild("UpperTorso") if t then smoke(t.Position) end a.m:Destroy() end)
        if a.boss then K.fallen(a) else K.left=0 for _,q in ipairs(K.list) do if q.side=="they" and not q.dead and not q.boss then K.left+=1 end end end
    end
    -- a shot of the player struck something: was it one of them (called by the weapon, module Arms). true: the server need not look for it
    function K.shot(part,dir,tool)
        if not K.stage then return false end
        for _,a in ipairs(K.list) do if part:IsDescendantOf(a.m) then
            if a.dead or a.side=="we" then return true end
            local d=max(26,tonumber(tool:GetAttribute("Damage")) or 30) local pellets=tool:GetAttribute("Pellets") or 1 if pellets>1 then d=max(d,64) end local head=part.Name=="Head" if head then d*=2.2 end
            a.hp-=d a.flinch=os.clock()+.3 K.alarm() local over=a.hp<=0 if G.arms and G.arms.hitMark then G.arms.hitMark((over and 3 or 1)+(head and 1 or 0)) end if over then fall(a,dir) end return true
        end end
        K.alarm() return false
    end
    function K.alarm() if K.stage=="fight" and not K.loud then K.loud=os.clock() end end
    local function clear(a,b,skip) local rp=RaycastParams.new() rp.FilterDescendantsInstances={folder,player.Character,skip} rp.RespectCanCollide=true return not workspace:Raycast(a,b-a,rp) end
    local RULE={pistol={.36,3,1.4,5},shotgun={.9,1,1.9,10},rifle={.14,4,1.6,3.5}} -- between shots, shots in a burst, pause, what it costs the player
    local function think(a,t)
        if a.dead or not a.m.Parent then return end
        local root,hum=body() if not root then return end local here=a.r.Position
        if a.r.Position.Y<floorY-6 and K.stage~="roof" then a.m:PivotTo(C(a.post)) a.r.AssemblyLinearVelocity=Vector3.zero end
        local foe,fp,own,bd=nil,nil,false,1e9
        if a.side=="they" then
            if not K.loud then a.face.CFrame=base.Rotation return end if t<K.loud+(a.boss and 1.6 or .9) then return end
            for _,q in ipairs(K.list) do if q.side=="we" then local d=(q.r.Position-here).Magnitude*1.5 if d<bd then bd,foe,fp=d,q,q.r.Position end end end
            local d=(root.Position-here).Magnitude if d<bd then bd,foe,fp,own=d,nil,root.Position,true end
        else for _,q in ipairs(K.list) do if q.side=="they" and not q.dead and K.loud then local d=(q.r.Position-here).Magnitude if d<bd then bd,foe,fp=d,q,q.r.Position end end end end
        -- where to
        if t>a.move then
            a.move=t+.8+math.random()
            if a.side=="we" then
                local look=root.CFrame.LookVector look=V(look.X,0,look.Z) look=look.Magnitude>.1 and look.Unit or V(0,0,-1) local side=look:Cross(V(0,1,0))*(a.n==1 and 4.6 or -4.6) local to=root.Position+side-look*(K.stage=="fight" and 1.5 or 0)
                if K.stage=="roof" then to=a.post elseif (root.Position-here).Magnitude>34 then a.m:PivotTo(C(root.Position-look*5+V(0,.4,0))) end a.h.WalkSpeed=(to-here).Magnitude>12 and 21 or 14 a.h:MoveTo(to)
            elseif fp then local off=V(math.random()*9-4.5,0,math.random()*9-4.5) a.h.WalkSpeed=t<(a.flinch or 0) and 4 or 11 a.h:MoveTo(a.post+off) end
        end
        if not fp then aim(a,false) local v=a.r.AssemblyLinearVelocity*V(1,0,1) local f=K.stage=="roof" and base.Rotation or v.Magnitude>2 and CFrame.lookAt(Vector3.zero,v) if f then a.face.CFrame=f end return end
        local d=V(fp.X-here.X,0,fp.Z-here.Z) if d.Magnitude>.5 then a.face.CFrame=CFrame.lookAt(Vector3.zero,d) end
        local see=clear(here+V(0,1.4,0),fp+V(0,1,0)) aim(a,see) if not see or t<a.fire or t<(a.flinch or 0) then return end
        local q=RULE[a.gun] a.burst=(a.burst or 0)+1 a.fire=t+q[1] if a.burst>=q[2] then a.burst=0 a.fire=t+q[3]+math.random()*.6 end
        local far=(fp-here).Magnitude local hit=math.random()<(a.side=="we" and .5 or math.clamp(.62-far*.006,.22,.56)) local from=(a.barrel.CFrame*C(0,0,-.8)).Position local to=hit and fp+V(0,.6,0) or fp+V(math.random()*7-3.5,math.random()*4-1,math.random()*7-3.5)
        if street.windowShot then street.windowShot(from,to,a.gun,not hit) end
        if hit and foe and a.side=="we" then foe.hp-=a.gun=="shotgun" and 22 or 9 foe.flinch=t+.2 if foe.hp<=0 then if foe.boss then foe.hp=1 else fall(foe,(to-from).Unit) end end -- the last word belongs to the player
        elseif hit and own and hum then hum.Health=max(24,hum.Health-q[4]) player:SetAttribute("HurtFrom",from) player:SetAttribute("HurtN",(player:GetAttribute("HurtN") or 0)%1e6+1) K.hurt=t end
    end
    -- ---------- a mark in the world: where to go now
    local mark
    local function point(p,color)
        if not p then if mark then mark:Destroy() mark=nil end K.to=nil return end K.to=p
        if not mark then mark=Instance.new("Part") mark.Name="Mark" mark.Anchored=true mark.CanCollide=false mark.CanQuery=false mark.CanTouch=false mark.CastShadow=false mark.Shape=Enum.PartType.Cylinder mark.Material=Enum.Material.Neon mark.Size=V(.12,5,5) mark.Transparency=.45 mark.Parent=folder
            local b=Instance.new("BillboardGui") b.Size=UDim2.fromOffset(46,46) b.StudsOffsetWorldSpace=V(0,5,0) b.AlwaysOnTop=true b.Parent=mark local t=Instance.new("TextLabel") t.Name="T" t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Text="▼" t.Font=Enum.Font.GothamBlack t.TextScaled=true t.TextStrokeTransparency=.4 t.Parent=b end
        mark.Color=hx(color or GOLD) mark:FindFirstChild("T",true).TextColor3=hx(color or GOLD) mark.CFrame=C(p)*A(0,0,pi/2)
    end
    -- ---------- the glass towards the terrace: it goes to pieces when they come in, and is whole again afterwards
    local panes={}
    local function shatter(on)
        if not on then for p,q in pairs(panes) do if p.Parent then p.Transparency=q[1] p.CanCollide=q[2] p.CanQuery=q[3] end end table.clear(panes) return end
        local m=workspace:FindFirstChild("NYDApartment_"..Night.HOME) if not m then return end
        for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p.Material==Enum.Material.Glass then local q=base:PointToObjectSpace(p.Position) if math.abs(q.Z+20.4)<.6 and q.Y<14 then
            panes[p]={p.Transparency,p.CanCollide,p.CanQuery} p.Transparency=1 p.CanCollide=false p.CanQuery=false
            if q.X<34 then for i=1,(G.quality or 2)>=2 and 16 or 8 do local s=Instance.new("Part") s.Size=V(.3+math.random()*1.1,.3+math.random()*1.4,.06) s.Material=Enum.Material.Glass s.Transparency=.45 s.Color=hx(0xCFE6F2) s.CanCollide=false s.CanQuery=false s.CanTouch=false s.CastShadow=false s.CFrame=p.CFrame*C((math.random()-.5)*p.Size.X,(math.random()-.5)*p.Size.Y,0)*A(math.random()*3,math.random()*3,0) s.Parent=folder s.AssemblyLinearVelocity=base:VectorToWorldSpace(V(math.random()*8-4,math.random()*7,8+math.random()*12)) s.AssemblyAngularVelocity=V(math.random()*16,math.random()*16,math.random()*16) game:GetService("Debris"):AddItem(s,1.5) end end
        end end end
        if c.glass then c.glass(at(-3,6,-20.4)) end
    end
    -- who lives here already is not seen while the player storms the place
    local gone={}
    local function guests(hide)
        if hide then for _,p in ipairs(game:GetService("Players"):GetPlayers()) do if p~=player and p:GetAttribute("InApartment")==Night.HOME and p.Character then for _,d in ipairs(p.Character:GetDescendants()) do if (d:IsA("BasePart") or d:IsA("Decal")) and d.LocalTransparencyModifier<1 then gone[d]=true d.LocalTransparencyModifier=1 end end end end
        else for d in pairs(gone) do if d.Parent then d.LocalTransparencyModifier=0 end end table.clear(gone) end
    end
    -- ---------- the sky of this night
    local sky,old
    local function hour(h) if h then if not sky then old=c.light.filter end sky={hour=h} c.light.filter=sky c.light.apply(true) elseif sky then if c.light.filter==sky then c.light.filter=old c.light.apply(true) end sky=nil end end
    local function out() -- everything as it was
        if K.stage and G.voice then G.voice.quiet() end K.stage=nil K.loud=nil point(nil) shatter(false) guests(false) hour(nil) for _,a in ipairs(K.list) do pcall(function() a.m:Destroy() end) end table.clear(K.list) table.clear(talk) K.line=nil if G.voice then G.voice.hush() end if folder then folder:ClearAllChildren() mark=nil end gui.Enabled=false
        local _,h=body() if h and h.Health>0 then h.Health=h.MaxHealth end
    end
    K.out=out
    -- ================================================= the scenes: down the rope; the morning after
    local function person(ch) -- a still copy of an avatar for a film
        if not ch then return end local was=ch.Archivable ch.Archivable=true local ok,q=pcall(function() return ch:Clone() end) ch.Archivable=was if not ok or not q then return end
        for _,d in ipairs(q:GetDescendants()) do if d:IsA("Tool") or d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ForceField") then d:Destroy() elseif d:IsA("BasePart") then d.LocalTransparencyModifier=0 end end
        local f=G.driverPool:figure(q) q:Destroy() return f
    end
    local function extra(i) local f=rs:FindFirstChild("MidtownPeople") local l=f and f:GetChildren() or {} local m=l[(i-1)%max(1,#l)+1] return m and G.driverPool:figure(m) end
    local function cast(id,i) local f=rs:FindFirstChild("NYDCast") local m=f and f:FindFirstChild(id) return m and G.driverPool:figure(m) or extra(i) end -- R144
    local function vince() local f=rs:FindFirstChild("NYDCast") local m=f and f:FindFirstChild("Vince") return m and G.driverPool:figure(m) end
    local function film(list,cast,frame,after,h,amb,score,goes)
        local figs,over={},false local o={amb=amb,score=score,after=goes}
        local function finish() if over then return end over=true for _,f in pairs(figs) do pcall(function() f.model:Destroy() end) end task.defer(after) end
        if not (G.story and G.story.film) then finish() return end
        o.start=function(set) o.set=set for k,make in pairs(cast) do local ok,f=pcall(make) if ok then figs[k]=f end end if h then hour(h) end end
        o.frame=function(s,t,k) frame(s,t,k,figs,o.set) end o.hide=function() for _,f in pairs(figs) do f.model.Parent=nil end end o.done=function() finish() end
        if not G.story.film(list,o) then finish() end
    end
    local function eye(a1,a2,l1,l2,fov) return function(k) return CFrame.lookAt(at(a1.X+(a2.X-a1.X)*k,a1.Y+(a2.Y-a1.Y)*k,a1.Z+(a2.Z-a1.Z)*k),at(l1.X+(l2.X-l1.X)*k,l1.Y+(l2.Y-l1.Y)*k,l1.Z+(l2.Z-l1.Z)*k)),fov end end
    local U=Night.UP
    function K.ropeShots() local p=at(0,0,-20) return {
        {id="edge",at=p,len=2.8,who="БИГ",cam=eye(V(-13,U+7,-12),V(-12,U+7.5,-15),V(3,U-3,-31),V(1,U-14,-31),66),say={{.2,"Не смотри вниз. Пошли!"}}},
        {id="wall",at=p,len=3.4,cam=eye(V(-30,U-4,-64),V(-20,U-22,-58),V(-3,U-10,-22),V(-3,U-26,-22),54)},
        {id="glass",at=p,len=1.7,cam=eye(V(-4,4.2,6),V(-4,4.4,3),V(-3,8,-24),V(-3,5,-24),68)},
    } end
    local ropes={}
    local function hang(f,cf,t,i,set) -- on the rope: hands over the head, feet against the wall
        if not f then return end local s=sin(t*5+i*1.7)
        G.driverPool:turn(f,{Root=A(0,0,0),Waist=A(.12,0,0),Neck=A(-.35,0,0),LeftHip=A(1.05+s*.18,0,0),RightHip=A(.85-s*.18,0,0),LeftKnee=A(-.75-s*.2,0,0),RightKnee=A(-.55+s*.2,0,0),LeftAnkle=A(0,0,0),RightAnkle=A(0,0,0),LeftShoulder=A(2.55,0,-.12),RightShoulder=A(1.2,0,.1),LeftElbow=A(.35,0,0),RightElbow=A(.9,0,0),LeftWrist=A(0,0,0),RightWrist=A(0,0,0)})
        if f.model.Parent~=set then f.model.Parent=set end G.driverPool:set(f,cf)
    end
    function K.rope(after)
        film(K.ropeShots(),{function() return person(player.Character) or extra(2) end,function() return cast("Big",9) end,function() return cast("Kosta",4) end},function(s,t,k,figs,set)
            for i,x in ipairs({-3,-10,4}) do local f=figs[i]
                local r=ropes[i] if not r or not r.Parent then r=Instance.new("Part") r.Name="Rope" r.Anchored=true r.CanCollide=false r.CanQuery=false r.CastShadow=false r.Color=hx(0x1B1D21) r.Material=Enum.Material.Fabric ropes[i]=r end r.Parent=set r.Size=V(.14,U+2,.14) r.CFrame=base*C(x,(U+2)/2,-24.4)
                if s.id=="edge" then local z=min(-19-t*3.4,-19) local y=t<.9 and U+.2 or U+.2-(t-.9)^2*2.6 if t<.9 then G.story.stand(f,base*C(x,U+.2,-18.6-t),"walk",t*8+i,t) else hang(f,base*C(x,y+3,max(z,-24))*A(0,pi,0),t,i,set) end
                elseif s.id=="wall" then local y=(U-6)*(1-k*.82)+i*1.6 hang(f,base*C(x,y,-24-max(0,sin(t*4.2+i))*2.6)*A(0,pi,0),t,i,set)
                else hang(f,base*C(x,8.5-k*4.4,-27+k*k*4)*A(0,pi,0),t,i,set) end
            end
        end,function() table.clear(ropes) after() end,nil,"gust","dread",true)
    end
    function K.baseShots() local p=at(0,0,0) return {
        {id="view",at=p,len=8.4,who="ВИНС",cam=eye(V(-8,5.4,-24),V(-7,5.2,-26),V(-2,4.4,-60),V(-1,4.6,-60),58),say={{.6,"Вчера с этой террасы на город смотрел Восс."},{3.4,"Сегодня смотришь ты."},{5.6,"Живи здесь. Это теперь твоя хата."}}},
        {id="crew",at=p,len=7.2,who="БИГ",cam=eye(V(8,5.6,-13),V(6,5.4,-11),V(-6,3.2,6),V(-6,3.4,6),62),say={{.4,"Места хватит всем. Зови своих, соберём банду."},{4,"Внизу гараж. Пустой гараж меня расстраивает."}}},
        {id="city",at=p,len=6.4,who="ВИНС",cam=eye(V(-70,30,-150),V(-96,46,-190),V(-3,4,-20),V(-3,10,0),50),say={{.5,"Восс был мелкой рыбой. Над ним ещё десять человек."},{3.6,"Отдохни. Я позвоню."}}},
        {id="title",at=p,len=3.4,title="ЭТО ВАША БАЗА",caption="SKYLINE PENTHOUSE",cam=eye(V(-96,46,-190),V(-104,50,-202),V(-3,10,0),V(-3,12,0),50)},
    } end
    function K.morning(after)
        film(K.baseShots(),{hero=function() return person(player.Character) or extra(2) end,vince=vince,a=function() return cast("Big",9) end,b=function() return cast("Kosta",4) end},function(s,t,k,figs)
            local st=G.story.stand
            if s.id=="view" or s.id=="city" or s.id=="title" then st(figs.hero,base*C(-1.2,0,-31.5),"stand",nil,t) st(figs.vince,s.id=="view" and t>5.4 and CFrame.lookAt(at(-5,0,-31),at(-1.2,0,-31.5)) or base*C(-5,0,-31),"stand",nil,t+.7) end
            if s.id=="crew" then st(figs.a,CFrame.lookAt(at(0,0,3),at(6,0,-12)),t>1 and t<3 and "wave" or "stand",nil,t) st(figs.b,CFrame.lookAt(at(3.4,0,6),at(6,0,-12)),"stand",nil,t+1.3) end
        end,function() hour(nil) after() end,6.5,"dawn","warm")
    end
    -- ================================================= how it goes
    local function start(first)
        out() K.first=first folder=folder or Instance.new("Folder") folder.Name="NYDNight" folder.Parent=workspace gui.Enabled=true K.stage="load" K.at=os.clock() K.kill=0 hour(22.4)
        c.veil(true,"КРЫША SKYLINE. 23:40",20)
        -- the roof of the city is made on the device and may be late: a floor of our own under his feet
        for _,q in ipairs({{0,U-.3,-9,70,.6,26},{0,U+4,-21.8,70,9,.6}}) do local p=Instance.new("Part") p.Name="Floor" p.Anchored=true p.Transparency=1 p.CanQuery=q[5]<1 p.CastShadow=false p.Size=V(q[4],q[5],q[6]) p.CFrame=base*C(q[1],q[2],q[3]) p.Parent=folder end
    end
    local function crew(y,z) for i,q in ipairs(Night.CREW) do local a=man({name=q.name,look=q.look,who=q.who,gun=q.gun,side="we"},base*C(i==1 and -8 or 3,y+3.2,z)) if a then a.n=i end end end
    local function storm() -- they stand on the terrace, the glass is gone
        for _,a in ipairs(K.list) do pcall(function() a.m:Destroy() end) end table.clear(K.list) for _,p in ipairs(folder:GetChildren()) do if p.Name=="Floor" then p:Destroy() end end
        local root,hum=body() if not root then return end root.Anchored=false root.CFrame=base*C(-3,3.4,-27)*A(0,pi,0) root.AssemblyLinearVelocity=Vector3.zero workspace.CurrentCamera.CFrame=CFrame.lookAt(root.Position+V(0,1.5,0),at(0,4,-10))
        crew(0,-28) if G.voice then G.voice.amb("roof") G.voice.score("dread") end shatter(true) K.stage="fight" K.at=os.clock() K.loud=nil K.left=0 K.total=0
        for _,g in ipairs(Night.GUARDS) do local q=spot(g.at) if man({name="",look="guard",gun=g.gun,side="they",hp=90},base*C(q[1],3.2,q[2])) then K.left+=1 K.total+=1 end end
        local q=spot(Night.BOSS.at) K.boss=man({name="ВОСС",look="body",who="Voss",gun=Night.BOSS.gun,side="they",hp=230,boss=true},base*C(q[1],3.2,q[2]))
        if net then net:FireServer("down") end if G.arms and G.arms.arsenal then local l=G.arms.arsenal() pcall(G.arms.equip,l.rifle and "rifle" or l.pistol and "pistol") end
        K.talk("БИГ","Работаем!",1.4) K.talk("ВИНС","Восс в дальней комнате. Сначала охрана.") task.delay(.9,function() K.alarm() end)
    end
    function K.fallen(a)
        K.stage="bag" K.at=os.clock() K.kill=1 for _,q in ipairs(K.list) do if q.side=="they" and not q.dead then fall(q,V(0,0,0)) end end
        local p=a.r.Position local hit=workspace:Raycast(p+V(0,1,0),V(0,-12,0)) p=hit and hit.Position or V(p.X,floorY+.1,p.Z)
        local b=Instance.new("Part") b.Name="Bag" b.Anchored=true b.CanCollide=false b.CanQuery=false b.Size=V(2.6,1.3,1.4) b.Color=hx(0x3A2C22) b.Material=Enum.Material.Leather b.CFrame=C(p+V(0,.65,0))*A(0,.5,0) b.Parent=folder
        for i=1,7 do local n=Instance.new("Part") n.Name="Notes" n.Anchored=true n.CanCollide=false n.CanQuery=false n.Size=V(.62,.16,.3) n.Color=hx(0x6FA36C) n.Material=Enum.Material.SmoothPlastic n.CFrame=b.CFrame*C((i-4)*.3,.72,(i%3-1)*.25)*A(0,i,.1) n.Parent=folder end
        K.bag=p point(p+V(0,.1,0),GOLD) table.clear(talk) K.line=nil if G.voice then G.voice.hush() end K.talk("ВИНС","Всё. Восс больше никому не должен.") K.talk("БИГ","Сумку забирай. Это наше.")
    end
    function K.goal(pos) -- title, line, how far, where, part, colour
        if not K.stage or K.stage=="load" or K.stage=="film" then return end local function far(p) return p and floor(((p-pos)*V(1,0,1)).Magnitude*.28+.5).." м" or "" end
        if K.stage=="roof" then return "ИДИТЕ К ТРОСУ","ПОД ВАМИ ПЕНТХАУС ВОССА",far(K.to),K.to,nil,GOLD end
        if K.stage=="fight" then if K.left>0 then return "УБЕРИТЕ ОХРАНУ","ОСТАЛОСЬ "..K.left,"",nil,1-K.left/max(1,K.total),RED end local p=K.boss and not K.boss.dead and K.boss.r.Position return "ВОСС","ОН ОДИН. ДОБЕРИТЕСЬ ДО НЕГО",far(p),p or nil,K.boss and 1-max(0,K.boss.hp)/K.boss.full or nil,RED end
        if K.stage=="bag" then return "ЗАБЕРИТЕ СУМКУ","ТАМ ДОЛЯ КАЖДОГО",far(K.bag),K.bag,nil,GOLD end
        if K.stage=="out" then return "УХОДИМ","ВНИЗУ МАШИНА ВОССА","",nil,nil,RED end
    end
    function K.busy() return K.stage~=nil end
    local nextThink,nextLook=0,0
    function K.tick(dt)
        if not K.stage then return end local t=os.clock() local root,hum,ch=body() if not root or not hum or hum.Health<=0 then return end speak(t)
        local vp=workspace.CurrentCamera.ViewportSize local k=math.clamp(min(vp.X/900,vp.Y/560),.62,1.25) who.TextSize=14*k words.TextSize=19*k hint.TextSize=36*k small.TextSize=17*k local touch=c.input.TouchEnabled local h1,h2="",""
        if K.stage=="load" then
            root.CFrame=Night.roof(R) root.AssemblyLinearVelocity=Vector3.zero
            if t-K.at>1.2 and (not (G.cityLeft and G.cityLeft()>0) and rs:FindFirstChild("R68Officer") or t-K.at>9) and street.on then
                K.stage="roof" K.at=t c.veil(false) if G.voice then G.voice.amb("roof") G.voice.score("dread") end crew(U,-13) workspace.CurrentCamera.CFrame=CFrame.lookAt(root.Position+V(0,1.5,0),at(-3,U+2,-22)) point(at(-3,U+.2,-17.5),GOLD)
                K.talk("ВИНС","Слышишь меня? Под вами квартира Восса.") K.talk("ВИНС","Три года он забирал нашу долю. Сегодня забираем мы.") K.talk("БИГ","Цепляйся к тросу. Дальше просто держись.")
            end
        elseif K.stage=="roof" then
            if t-K.at<14 and (root.Position-Night.roof(R).Position).Magnitude<3 and t-K.at>1.2 then h1=touch and "ЛЕВЫЙ ПАЛЕЦ: ИДТИ" or "W A S D: ИДТИ" h2=touch and "ПРАВЫЙ ПАЛЕЦ: СМОТРЕТЬ" or "МЫШЬ: СМОТРЕТЬ" end
            if root.Position.Y<floorY+U-8 then root.CFrame=Night.roof(R) root.AssemblyLinearVelocity=Vector3.zero end
            if K.to and ((root.Position-K.to)*V(1,0,1)).Magnitude<5 then K.stage="film" point(nil) table.clear(talk) K.line=nil if G.voice then G.voice.hush() end who.Text="" words.Text="" K.rope(function() if K.stage=="film" then storm() end end) end
        elseif K.stage=="fight" or K.stage=="bag" then
            if t>nextThink then nextThink=t+.1 for _,a in ipairs(K.list) do local ok,err=pcall(think,a,t) if not ok and not K.bad then K.bad=true warn("[NYD] night: "..tostring(err)) end end end
            if hum.Health<hum.MaxHealth and t-(K.hurt or 0)>3.5 then hum.Health=min(hum.MaxHealth,hum.Health+dt*22) end
            if t>nextLook then nextLook=t+1 guests(true) end
            if root.Position.Y<floorY-5 then root.CFrame=base*C(-3,3.4,-27) root.AssemblyLinearVelocity=Vector3.zero end
            if K.stage=="fight" then
                if K.kill==0 and t-K.at>1.6 and K.left==K.total then local held=G.arms and G.arms.held and G.arms.held() h1=not held and (touch and "НАЖМИТЕ НА ОРУЖИЕ" or "1, 2, 3: ОРУЖИЕ") or touch and "КНОПКА С ПУЛЕЙ: ОГОНЬ" or "ЛЕВАЯ КНОПКА: ОГОНЬ" h2=held and "НАВЕДИТЕ ПЕРЕКРЕСТИЕ НА ОХРАНУ" or "" end
                if K.left==0 and not K.told then K.told=true K.talk("ВОСС","Кто вас послал? Винс?!",2.4) K.talk("ВИНС","Скажи ему, что да.") end
                if K.boss and not K.boss.dead and K.left==0 then point(V(K.boss.r.Position.X,floorY+.12,K.boss.r.Position.Z),RED) end
                if t-K.at>150 and K.boss and not K.boss.dead then K.boss.hp=min(K.boss.hp,30) for _,a in ipairs(K.list) do if a.side=="they" and not a.boss then a.hp=min(a.hp,20) end end end
            elseif K.bag and ((root.Position-K.bag)*V(1,0,1)).Magnitude<6 then
                K.stage="out" K.at=t point(nil) for _,p in ipairs(folder:GetChildren()) do if p:IsA("BasePart") and (p.Name=="Bag" or p.Name=="Notes") then p:Destroy() end end c.chime() if net then net:FireServer("won") end if c.siren then c.siren() end
                K.talk("БИГ","Копы внизу! Бери его машину, уходим.",3.4)
            end
        elseif K.stage=="out" and t-K.at>3.4 and not K.dark then K.dark=true c.veil(true,"ЧЕРЕЗ ПЯТЬ МИНУТ",14) end
        if hint.Text~=h1 then hint.Text=h1 small.Text=h2 end hint.TextTransparency=.1+.12*sin(t*6)
    end
    local on={} K.words=on
    function on.go(first) K.told=nil K.dark=nil K.bad=nil start(first) end
    function on.paid(sum) if sum>0 then c.say("ДОЛЯ: +$"..sum,"ПЕНТХАУС ТЕПЕРЬ ВАШ",5,GREEN) else c.say("ЧИСТО","УХОДИМ",4,GREEN) end end
    function on.off() out() end
    function on.base(first) -- he has shaken them off and is at home
        task.spawn(function()
            local t0=os.clock() repeat task.wait(.2) until street.on and not street.menu and player:GetAttribute("InApartment")==Night.HOME and not (G.estate and G.estate.veiled and G.estate.veiled()) and os.clock()-t0>1.4 or os.clock()-t0>16
            if player:GetAttribute("InApartment")~=Night.HOME then return end K.scene=true
            K.morning(function() K.scene=false K.settled=os.clock() c.say("ВЫ ДОМА","ДРУЗЕЙ ЗОВИТЕ ЧЕРЕЗ ТЕЛЕФОН: ЛЮДИ  •  ГАРАЖ ВНИЗУ",7,GOLD) end)
        end)
    end
    task.spawn(function() net=c.store:WaitForChild("NightNet",120) K.net=net if net then net.OnClientEvent:Connect(function(op,...) if on[op] then on[op](...) end end) end end)
    player.CharacterAdded:Connect(function() if K.stage then out() end end)
    return K
end
return Night
