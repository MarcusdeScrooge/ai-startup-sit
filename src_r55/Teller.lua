-- Runs in ServerScriptService only. One robber per till, one till per robber.
-- R55: a robbery needs no held button. The weapon on the cashier fills his fear, then he fills the bag; the player only has
-- to stay in the shop and keep facing him. Then the way out, a hiding place, and a bonus for a clean escape.
local Teller={}
local C,V=CFrame.new,Vector3.new
local cooldown=300
Teller.FEAR,Teller.CASH,Teller.PATIENCE,Teller.BONUS=2.2,5.5,4,.25
-- One step of a robbery. on: the weapon points at the cashier right now. Returns "alarm", "done" or "lost" when it happens.
function Teller.step(job,dt,on)
    if on then job.idle=0 else job.idle=(job.idle or 0)+dt end
    job.pause=job.idle>.45
    if job.stage==1 then
        job.fear=math.clamp(job.fear+(job.pause and -dt*.35 or on and dt/Teller.FEAR or 0),0,1)
        if job.fear>=1 then job.stage=2 return "alarm" end
        if job.idle>Teller.PATIENCE then return "lost" end
    else
        if on then job.time=(job.time or 0)+dt end
        -- he counts notes, so the sum grows in visible steps
        job.bag=math.floor(job.total*math.min(1,math.floor((job.time or 0)/.5)*.5/Teller.CASH))
        if (job.time or 0)>=Teller.CASH then job.bag=job.total return "done" end
        if job.idle>Teller.PATIENCE then return "lost" end
    end
end
function Teller.start(store)
    local players=game:GetService("Players")
    local R=require(store:WaitForChild("Region"))
    local wallet=game:GetService("ServerStorage"):WaitForChild("NYD_Economy")
    local Economy={add=function(player,amount,reason)
        return wallet:Invoke("add",player,amount,reason)
    end}
    local storage=game:GetService("ServerStorage")
    local wanted=storage:WaitForChild("NYD_Wanted")
    local shot=storage:WaitForChild("NYD_Shot")
    local limits={market={300,620},coffee={200,390},burger={285,480},gems={1100,1500},
        pharmacy={575,870},fuel={650,980},bakery={215,430}}
    local staff,alerted={},{}
    local jobs,busy,openAt,away={},{},{},{} -- player → robbery, till → robber, till → time, player → getaway
    local remote=Instance.new("RemoteEvent")
    remote.Name="ShopVisit"
    local counters,firstStar={},{}
    local function now()return workspace:GetServerTimeNow() end
    local function free(p) -- the robbery is over, whatever the reason
        local job=jobs[p]
        if not job then return end
        jobs[p]=nil busy[job.id]=nil
        if job.patrol then pcall(wanted.Invoke,wanted,"patrolClose",p,"store"..job.id,job.start) end
        local counter=counters[job.id]
        for k,v in pairs({Started=0,Robber=0,Stage=0,Fear=0,Bag=0,Pause=false}) do counter:SetAttribute(k,v) end
        return job
    end
    local function activeRoot(p)
        local c=p.Character
        local h=c and c:FindFirstChildOfClass("Humanoid")
        local root=c and c:FindFirstChild("HumanoidRootPart")
        if root and h and h.Health>0 and not h.SeatPart and not root.Anchored then return root end
    end
    local function gunOf(p) return p.Character and p.Character:FindFirstChildWhichIsA("Tool") end
    local function inside(id,root)
        local q=R.stores[id].frame:PointToObjectSpace(root.Position)
        return math.abs(q.X)<23 and q.Z>0 and q.Z<23 and q.Y>-1 and q.Y<9
    end
    -- the cashier is threatened: a loaded weapon in the hand, the body turned to him
    local function threat(p,id,root)
        if not R.holdUp(gunOf(p),true) then return false end
        local at=R.stores[id].frame*V(0,3,27)-root.Position local flat=V(at.X,0,at.Z)
        if flat.Magnitude<.5 then return true end
        local look=root.CFrame.LookVector
        return V(look.X,0,look.Z).Unit:Dot(flat.Unit)>.72
    end
    local function begin(p,id)
        if type(id)~="number" or not R.stores[id] or jobs[p] or busy[id] or (openAt[id] or 0)>now() then return end
        local root,employee=activeRoot(p),staff[id]
        if not root or p:GetAttribute("OnFoot")~=true or type(p:GetAttribute("Cash"))~="number" or not employee or employee.Health<=0 or not inside(id,root) or not R.holdUp(gunOf(p),true) then return end
        local range=limits[R.stores[id].kind]
        local job={id=id,stage=1,fear=0,bag=0,total=math.random(range[1],range[2]),start=now()}
        jobs[p]=job busy[id]=p
        local counter=counters[id]
        counter:SetAttribute("Total",job.total) counter:SetAttribute("Robber",p.UserId) counter:SetAttribute("Stage",1) counter:SetAttribute("PanicUntil",now()+14)
        return job
    end
    -- the hiding place: up or down the same pavement, four short blocks away; all of these were checked to be free of walls
    function Teller.hide(front,side)
        side=side or (math.random()<.5 and 280 or -280)
        local _,d=R.near(front.X,front.Z+side)
        return front+V(0,0,(d or 0)<18 and -side or side) -- not in the middle of a crossing
    end
    local function escape(p,sum,spot)
        away[p]={sum=(away[p] and away[p].sum or 0)+sum,spot=spot,t=now()} p:SetAttribute("Getaway",1)
    end
    Teller.escape=escape
    local function pay(p,job,part)
        openAt[job.id]=now()+cooldown counters[job.id]:SetAttribute("NextOpen",openAt[job.id])
        if job.bag<=0 then return end
        local ok,paid=pcall(Economy.add,p,job.bag,"robbery")
        if not ok or type(paid)~="number" then warn("Cash register credit failed",job.id) return end
        if not p.Parent then return end
        wanted:Invoke("add",p,1,"robbery")
        local spot=Teller.hide(R.stores[job.id].frame*V(0,0,-6))
        escape(p,job.bag,spot)
        remote:FireClient(p,"paid",job.bag,spot,part and "part" or "all")
    end
    remote.OnServerEvent:Connect(function(p,op,id) if op=="threat" then begin(p,id) end end)
    local function tick(p,dt)
        local job=jobs[p]
        if job then
            local root,employee=activeRoot(p),staff[job.id]
            local counter=counters[job.id]
            if not root or p:GetAttribute("OnFoot")~=true then free(p) -- dead or gone: nothing
            elseif not employee or employee.Health<=0 then free(p) pay(p,job,true) remote:FireClient(p,"say","КАССИР БОЛЬШЕ НЕ ПОМОЖЕТ")
            elseif not inside(job.id,root) then free(p) if job.stage==2 then pay(p,job,true) end
            else
                local what=Teller.step(job,dt,threat(p,job.id,root))
                if what=="alarm" then
                    counter:SetAttribute("Started",now())
                    if (p:GetAttribute("Wanted") or 0)<1 then wanted:Invoke("add",p,1,"alarm") else wanted:Invoke("seen",p) end
                    job.patrol=true pcall(wanted.Invoke,wanted,"patrolOpen",p,"store"..job.id,job.start)
                end
                if what=="done" then free(p) pay(p,job)
                elseif what=="lost" then
                    free(p)
                    if job.stage==2 then pay(p,job,true) else openAt[job.id]=now()+8 counter:SetAttribute("NextOpen",openAt[job.id]) remote:FireClient(p,"say","КАССИР ПРИШЁЛ В СЕБЯ","ПОПРОБУЙТЕ ЕЩЁ РАЗ") end
                else
                    counter:SetAttribute("Stage",job.stage) counter:SetAttribute("Fear",math.floor(job.fear*20)/20) counter:SetAttribute("Bag",job.bag) counter:SetAttribute("Pause",job.pause)
                    counter:SetAttribute("PanicUntil",now()+6)
                end
            end
        end
        local run=away[p]
        if run then
            local root=activeRoot(p)
            local at=p:GetAttribute("OnFoot") and root and root.Position or p:GetAttribute("CarPos")
            if not p:GetAttribute("Getaway") then away[p]=nil remote:FireClient(p,"over") -- caught or dead
            elseif now()-run.t>300 then away[p]=nil p:SetAttribute("Getaway",nil) remote:FireClient(p,"over","СЛЕД ОСТЫЛ")
            else
                local calm=(p:GetAttribute("Wanted") or 0)==0
                -- hidden: two and a half seconds in the hiding place with no officer near (patrol cars alone do not find him)
                if not calm then
                    local here=typeof(at)=="Vector3" and V(at.X-run.spot.X,0,at.Z-run.spot.Z).Magnitude<14
                    local near=false
                    if here and not p:GetAttribute("Lost") then
                        local patrol=workspace:FindFirstChild("MidtownPatrol")
                        for _,m in ipairs(patrol and patrol:GetChildren() or {}) do
                            local h,r=m:FindFirstChildOfClass("Humanoid"),m:FindFirstChild("HumanoidRootPart")
                            if h and r and h.Health>0 and (r.Position-at).Magnitude<45 then near=true break end
                        end
                    end
                    run.hid=here and (near and 0 or (run.hid or 0)+dt) or 0
                    p:SetAttribute("Getaway",here and near and .5 or 1+math.min(.99,math.floor(run.hid/2.5*20)/20))
                    if run.hid>=2.5 then wanted:Invoke("clear",p) calm=true end
                end
                if calm and now()-run.t>1 then
                    away[p]=nil p:SetAttribute("Getaway",nil)
                    local bonus=math.floor(run.sum*Teller.BONUS)
                    pcall(Economy.add,p,bonus,"getaway") remote:FireClient(p,"clean",run.sum,bonus)
                end
            end
        end
    end
    Teller.tick=tick
    local group=Instance.new("Model")
    group.Name="MidtownRegisters"
    group.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
    for id,site in ipairs(R.stores) do
        -- Only collision guides and the prompt replicate. Shop furniture is streamed locally.
        local function guide(x,y,z,w,h,d)
            local p=Instance.new("Part")
            p.Name="ShopBoundary" p.Anchored=true p.Transparency=1 p.CastShadow=false
            p.CanTouch=false p.Size=V(w,h,d) p.CFrame=site.frame*C(x,y,z)
            p.Parent=group return p
        end
        guide(0,-.17,7,48,1,58)
        guide(0,6,35,48,12,1)
        for _,sign in ipairs({-1,1}) do
            guide(sign*23.5,6,7,1,12,58)
            guide(sign*14,6,0,20,12,.8)
            guide(sign*19,3,16,6,6,25)
            if site.kind=="coffee" or site.kind=="burger" or site.kind=="bakery" then
                for _,z in ipairs({15,24}) do guide(sign*12,1.7,z-.7,5.2,3.15,5.4) end
            elseif site.kind=="fuel" then guide(sign*16,3,-15,4,6,3) end
        end
        guide(0,2,24,21,3.7,4)
        local counter=guide(0,4.4,22,1,1,1)
        counter.Name="Till"..id counter.CanCollide=false counter.CanQuery=false
        for _,k in ipairs({"Started","Robber","NextOpen","Stage","Fear","Bag","Total"}) do counter:SetAttribute(k,0) end
        counters[id]=counter
        -- A real server Humanoid lets NYD_Shot resolve the same cashier for every player.
        task.spawn(function()
            local bank=game:GetService("ReplicatedStorage"):WaitForChild("MidtownPeople")
            while true do
                local pool=bank:GetChildren()
                if #pool==0 then task.wait(1) continue end
                local model=pool[1+(id+1)%#pool]:Clone()
                model.Name="Clerk_"..id
                model:SetAttribute("Cashier",id)
                local h=model:FindFirstChildOfClass("Humanoid")
                local root=model.PrimaryPart
                game:GetService("CollectionService"):AddTag(model,"NYDActor") -- gestures are drawn on the devices (module Arms)
                model:PivotTo(site.frame*C(0,.37+model:GetAttribute("Lift"),27))
                model.Parent=workspace
                staff[id]=h
                counter:SetAttribute("Staff",true)
                local idle=Instance.new("Animation") idle.AnimationId="rbxassetid://507766666"
                local anim=h:FindFirstChildOfClass("Animator") or Instance.new("Animator",h)
                local ok,track=pcall(anim.LoadAnimation,anim,idle)
                if ok then track.Looped=true track:Play() end
                local last
                while h.Health>0 and model.Parent do
                    local t=now()
                    local job=busy[id] and jobs[busy[id]]
                    local stage=job and (job.pause and 1 or job.stage) or (counter:GetAttribute("PanicUntil") or 0)>t and 1 or 0
                    if stage~=last then
                        model:SetAttribute("Hands",stage)
                        last=stage
                    end
                    task.wait(.15)
                end
                staff[id]=nil counter:SetAttribute("Staff",false)
                if model.Parent then
                    root.CFrame=root.CFrame*C(0,-2.14,0)*CFrame.Angles(1.47,0,0)
                    task.wait(8) model:Destroy()
                end
                task.wait(35)
            end
        end)
        local prompt=Instance.new("ProximityPrompt")
        prompt.Name="Robbery" prompt.Style=Enum.ProximityPromptStyle.Custom prompt.ObjectText=site.name prompt.ActionText="Ограбить"
        prompt.MaxActivationDistance=8 prompt.HoldDuration=.15 prompt.RequiresLineOfSight=false
        prompt.KeyboardKeyCode=Enum.KeyCode.E prompt.GamepadKeyCode=Enum.KeyCode.ButtonY
        prompt.Enabled=true prompt.Parent=counter
        -- Enable locally for walkers. Treat every prompt event as untrusted.
        prompt.Triggered:Connect(function(p) begin(p,id) end)
    end
    -- Server already awards the first star before firing NYD_Shot. Do not
    -- count that same incident twice. Further shop incidents add one.
    local function watch(p)
        local before=p:GetAttribute("Wanted") or 0
        p:GetAttributeChangedSignal("Wanted"):Connect(function()
            local value=p:GetAttribute("Wanted") or 0
            if value==1 and before==0 then firstStar[p]=now() end
            before=value
        end)
    end
    players.PlayerAdded:Connect(watch)
    for _,p in ipairs(players:GetPlayers()) do watch(p) end
    shot.Event:Connect(function(p,origin)
        local root=activeRoot(p)
        if not root or typeof(origin)~="Vector3" or (origin-root.Position).Magnitude>14 then return end
        for id,site in ipairs(R.stores) do
            local q=site.frame:PointToObjectSpace(root.Position)
            if math.abs(q.X)<24 and q.Z>0 and q.Z<35 and q.Y>0 and q.Y<14 then
                local t=now()
                counters[id]:SetAttribute("PanicUntil",t+6)
                if jobs[p] and jobs[p].stage==1 then jobs[p].fear=1 end -- a shot settles the question
                if not jobs[p] and t>=(alerted[p] or 0) then
                    alerted[p]=t+6
                    if (p:GetAttribute("Wanted") or 0)~=1 or t-(firstStar[p] or 0)>.35 then
                        wanted:Invoke("add",p,1,"shop_shot")
                    end
                end
                break
            end
        end
    end)
    group.Parent=workspace
    remote.Parent=store
    task.spawn(Teller.bank,store,R,wallet,wanted,shot,remote)
    players.PlayerRemoving:Connect(function(p) free(p) away[p]=nil alerted[p]=nil firstStar[p]=nil end)
    task.spawn(function()
        local last=os.clock()
        while remote.Parent do
            task.wait(.1)
            local t=os.clock() local dt=math.min(t-last,.3) last=t
            for _,p in ipairs(players:GetPlayers()) do
                local ok,err=pcall(tick,p,dt)
                if not ok then warn("[NYD] robbery: "..tostring(err)) free(p) end
            end
        end
    end)
end
-- One vault per server. Time, custody and reward are all server-side: the lock is broken in DRILL seconds while the robber is
-- near (he may shoot back meanwhile), then he walks to the three bags.
Teller.DRILL,Teller.LEAVE=14,8
function Teller.vault()
    local state={closed=0}
    function state.begin(p,t)
        if state.job or t<state.closed then return end
        state.job={p=p,t=t,part=0,out=0,stage=1,left=3,taken={}}
        return state.job
    end
    function state.cancel(job) if state.job==job then state.job=nil end end
    function state.work(job,dt,near) -- "open" once, "lost" when he has been away for too long
        if near then job.out=0 job.part=math.min(1,job.part+dt/Teller.DRILL) else job.out+=dt end
        if job.part>=1 then job.stage=2 return "open" end
        if job.out>Teller.LEAVE then return "lost" end
    end
    return state
end
function Teller.bank(store,R,wallet,wanted,shots,remote)
    local f=R.bank.frame
    local bank=Instance.new("Model")
    bank.Name="TideBank"
    bank.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
    local M=Enum.Material
    local dark,cream,brass,cyan,white=0x142932,0xC9BDA9,0xC99857,0x159A95,0xFFEDD3
    local function color(n)return Color3.fromRGB(math.floor(n/65536),math.floor(n/256)%256,n%256)end
    local function b(x,y,z,w,h,d,c,mat,ghost,rot)
        local p=Instance.new("Part")
        p.Size=V(w,h,d) p.CFrame=f*C(x,y,z)*(rot or C())
        p.Anchored=true p.Color=color(c) p.Material=mat or M.Metal
        p.CanTouch=false p.CanCollide=not ghost p.CanQuery=not ghost
        p.Parent=bank
        return p
    end
    local function sign(p,name,tint)
        local g=Instance.new("SurfaceGui",p)
        g.LightInfluence=.1 g.MaxDistance=325
        g.CanvasSize=Vector2.new(900,170)
        local t=Instance.new("TextLabel",g)
        t.BackgroundTransparency=1 t.Size=UDim2.fromScale(1,1) t.Font=Enum.Font.GothamBold
        t.TextColor3=color(tint) t.TextScaled=true t.Text=name
        return t
    end
    b(0,0,52,112,.54,104,cream,M.Marble)
    b(0,18,52,112,1,104,dark)
    b(0,9,92,112,18,24,cream,M.Concrete)
    for _,side in ipairs({-1,1}) do
        b(45*side,9,40,22,18,80,cream,M.Marble)
        b(20*side,8,0,28,16,.6,0x496975,M.Glass).Transparency=.45
        for j=0,3 do b((6+j*9)*side,8,-.4,.68,16,1.2,brass) end
        for j=0,1 do
            local x=(37+j*14)*side
            b(x,8.5,-1.7,3,17,3,cream,M.Marble)
            b(x,8.5,-3.3,.51,16,.29,brass)
        end
        b(side*20,7.5,59,28,16,2,0x515C61,M.DiamondPlate)
        for k=1,5 do
            b(side*9,17.33,10*k,14,.18,.65,white,M.Neon,true)
            b(side*24,9,10*k,2.1,17,2.1,cream,M.Marble)
        end
        for j=0,2 do
            local z=17+j*11
            b(side*18,2,z,4,4,10.8,dark)
            b(side*18,4,z,4.6,.4,10.8,brass)
            b(side*18,7.4,z, .36,6.4,10.3,0x5D96A5,M.Glass).Transparency=.65
            b(side*19,5,z,1.3,1.4,2.5,dark)
            b(side*16,4,z-5.3,.4,8,.4,brass)
        end
        for k=1,3 do
            local x=side*18
            local z=17+(k-1)*11
            sign(b(x,10.8,z,1.3,1.8,9,dark,nil,true,CFrame.Angles(0,side*math.pi/2,0)),"TELLER   0"..(k+(side==1 and 3 or 0)),cream)
            b(side*22.6,2.4,z,6,4.7,.3,dark)
            local t=b(side*20,16,17*k,3,.3,3,white,M.Neon,true)
            local l=Instance.new("PointLight",t) l.Range=31 l.Brightness=1.1 l.Color=color(white)
        end
        for j=0,4 do b(side*11,2+j*2.9,77,18,2.65,4,0x71777A,M.DiamondPlate) end
    end
    b(0,.29,29,14,.08,58,0x165555,M.Fabric,true)
    b(0,13,-2,34,4,4,dark)
    sign(b(0,13,-4.1,26,3.8,.24,dark),"T I D E    B A N K",white)
    b(0,10.84,-2,34,.18,4,cyan,M.Neon,true)
    sign(b(0,14,57,28,3,.8,dark),"PRIVATE   /   VAULT",brass)
    local door=Instance.new("Model",bank)
    local function slab(p)p.Parent=door return p end
    slab(b(0,6.1,59,12,12,1.6,0x364146))
    for j=1,3 do
        local d=12-j*1.8
        slab(b(0,6,58-j*.42,.62,d,d,j==2 and brass or 0x859198,M.Metal,false,CFrame.Angles(0,math.pi/2,0))).Shape=Enum.PartType.Cylinder
    end
    for j=0,3 do slab(b(0,6,56.2,.36,5,.44,dark,M.Metal,true,CFrame.Angles(0,0,j*.7854))) end
    local shut=door:GetPivot()
    local panel=b(7.7,4.7,56.7,2.8,3.5,1.6,dark)
    local lamp=b(7.7,5.55,55.8,2.3,.45,.2,cyan,M.Neon,true)
    for i=-1,1 do for j=1,3 do b(7.7+i*.57,5-j*.45,55.8,.35,.29,.2,white,M.Metal,true) end end
    local pad=Instance.new("ProximityPrompt",panel)
    pad.ActionText="Взломать хранилище" pad.ObjectText="TIDE BANK" pad.HoldDuration=.3
    pad.Style=Enum.ProximityPromptStyle.Custom pad.MaxActivationDistance=8 pad.RequiresLineOfSight=false pad.GamepadKeyCode=Enum.KeyCode.ButtonY
    local clock=sign(b(8,9,57,7,2,.61,dark),"LOCKED",white)
    local alarm=Instance.new("Sound",panel)
    alarm.SoundId="rbxasset://sounds/electronicpingshort.wav" alarm.Volume=.76 alarm.Looped=true alarm.RollOffMaxDistance=135
    local bags={}
    for i=-1,1 do
        local bag=b(i*3.5,1.5,64,3,2.83,2.5,0x756748,M.Fabric,true)
        bag.Shape=Enum.PartType.Ball
        local tie=b(i*3.5,2.87,64,1,.48,1,brass,M.Fabric,true)
        sign(bag,"$",white)
        table.insert(bags,{bag,tie})
    end
    bank.Parent=workspace
    local state=Teller.vault()
    local function now()return workspace:GetServerTimeNow() end
    local function root(p)
        if not p.Parent then return end
        local c=p.Character
        local h=c and c:FindFirstChildOfClass("Humanoid")
        if p:GetAttribute("OnFoot") and h and h.Health>0 and not h.SeatPart then return c:FindFirstChild("HumanoidRootPart") end
    end
    local function valid(p)
        local r=root(p)
        if not r or r.Anchored or (r.Position-panel.Position).Magnitude>8.6 then return false end
        local q=f:PointToObjectSpace(r.Position)
        local gun=p.Character:FindFirstChildWhichIsA("Tool")
        return q.Z<57 and q.Y>0 and q.Y<10 and R.holdUp(gun,true) and p:GetAttribute("Cash")~=nil
    end
    local citizens={}
    local guard,threat,panic,nextShot=nil,nil,0,0
    local warned,warned0=0,nil
    local function alert(p)
        threat=p panic=now()+14
        bank:SetAttribute("PanicUntil",panic)
        if not alarm.IsPlaying then alarm:Play() end
    end
    shots.Event:Connect(function(p)
        local r=root(p)
        if not r then return end
        local q=f:PointToObjectSpace(r.Position)
        if math.abs(q.X)<34 and q.Y>0 and q.Y<17 and q.Z>0 and q.Z<80 then alert(p) end
    end)
    local function reset(job)
        if job then pcall(wanted.Invoke,wanted,"patrolClose",job.p,"bank",job.t) end
        for k,v in pairs({StartTime=0,User=0,Stage=0,Part=0,Left=0,Pause=false}) do bank:SetAttribute(k,v) end
    end
    pad.Triggered:Connect(function(p)
        local t=now()
        if valid(p) and state.begin(p,t) then
            bank:SetAttribute("StartTime",t) bank:SetAttribute("User",p.UserId) bank:SetAttribute("Stage",1) bank:SetAttribute("Part",0)
            alert(p) pcall(wanted.Invoke,wanted,"add",p,2,"tide_alarm")
            pcall(wanted.Invoke,wanted,"patrolOpen",p,"bank",t)
        end
    end)
    task.spawn(function()
        local pool=game:GetService("ReplicatedStorage"):WaitForChild("MidtownPeople")
        repeat task.wait(.5) until #pool:GetChildren()>0
        local function actor(x,z,angle,id)
            local models=pool:GetChildren()
            local m=models[1+id%#models]:Clone()
            local cf=f*C(x,m:GetAttribute("Lift")+.28,z)*CFrame.Angles(0,angle,0)
            m:PivotTo(cf) m.Parent=workspace
            return m,cf
        end
        for i=1,4 do
            local m,cf=actor(i%2==0 and 11 or -11,10+i*7,i%2==0 and -1.57 or 1.57,i)
            table.insert(citizens,{m,cf})
        end
        for _,side in ipairs({-1,1}) do actor(side*21,28,side*1.57,0) end
        while bank.Parent do
            guard=actor(-12,48,0,4)
            guard.Name="Tide Security"
            local badge=Instance.new("BillboardGui",guard.Head)
            badge.Size=UDim2.fromOffset(85,18) badge.StudsOffset=V(0,1.6,0) badge.MaxDistance=47
            local tag=Instance.new("TextLabel",badge) tag.Size=UDim2.fromScale(1,1)
            tag.Text="ОХРАНА" tag.TextColor3=color(cream) tag.BackgroundColor3=color(dark)
            guard:SetAttribute("Guard",true) guard:SetAttribute("Aim",true) game:GetService("CollectionService"):AddTag(guard,"NYDActor")
            local gun=Instance.new("Part")
            gun.Size=V(.25,.33,1.26) gun.Color=color(dark) gun.CanCollide=false gun.CanQuery=false gun.Massless=true
            gun.CFrame=guard.RightHand.CFrame*C(0,-.12,-.41) gun.Parent=guard
            local weld=Instance.new("WeldConstraint",gun) weld.Part0=guard.RightHand weld.Part1=gun
            repeat task.wait(.4) until guard.Humanoid.Health<=0
            guard:PivotTo(guard:GetPivot()*C(0,-2.1,0)*CFrame.Angles(1.56,0,0))
            task.wait(9) guard:Destroy() guard=nil
            task.wait(90)
        end
    end)
    local down,step=false,0
    while bank.Parent do
        task.wait(.12)
        local t=now()
        local job=state.job
        if job then
            local r=root(job.p)
            local q=r and f:PointToObjectSpace(r.Position)
            if not r then state.cancel(job) reset(job) if job.stage==2 then state.closed=t+900 end -- dead or gone
            elseif job.stage==1 then
                local near=(r.Position-panel.Position).Magnitude<24 and q.Z>30
                local what=state.work(job,.12,near)
                bank:SetAttribute("Part",math.floor(job.part*50)/50) bank:SetAttribute("Pause",not near) panic=math.max(panic,t+8)
                if what=="lost" then state.cancel(job) reset(job) remote:FireClient(job.p,"say","ВЗЛОМ СОРВАН")
                elseif what=="open" then
                    state.closed=t+900 bank:SetAttribute("NextOpen",state.closed) job.sum=math.random(15000,30000) job.limit=t+60 job.got=0
                    bank:SetAttribute("Stage",2) bank:SetAttribute("Left",3) pad.Enabled=false
                    pcall(wanted.Invoke,wanted,"add",job.p,2,"tide_vault")
                end
            else
                for i=1,3 do
                    if not job.taken[i] and t-(state.closed-900)>1.2 and V(q.X-(i-2)*3.5,0,q.Z-64).Magnitude<2.9 then
                        job.taken[i]=true job.left-=1
                        local sum=i==3 and job.sum-2*math.floor(job.sum/3) or math.floor(job.sum/3)
                        local ok,balance=pcall(wallet.Invoke,wallet,"add",job.p,sum,"tide_vault")
                        if ok and type(balance)=="number" then job.got+=sum remote:FireClient(job.p,"bag",sum,3-job.left) else warn("Vault credit unavailable") end
                        bank:SetAttribute("Left",job.left)
                    end
                end
                if job.left<=0 or t>job.limit or (q.Z<-8 and job.got>0) then
                    if job.got>0 then local spot=Teller.hide(f*V(0,0,-6)) Teller.escape(job.p,job.got,spot) remote:FireClient(job.p,"paid",job.got,spot,"all") end
                    bags.taken=job.taken state.cancel(job) reset(job)
                end
            end
        end
        local hot=t<panic
        if down~=hot then
            down=hot
            if not hot then alarm:Stop() end
            for _,a in ipairs(citizens) do
                a[1]:PivotTo(hot and a[2]*C(0,-2.1,0)*CFrame.Angles(-1.56,0,0) or a[2])
            end
        end
        if hot and threat and t>=nextShot and guard and guard.Humanoid.Health>0 and (guard:GetAttribute("Tased") or 0)<=os.clock() then
            nextShot=t+1.8
            local r=root(threat)
            if r and (r.Position-guard.Head.Position).Magnitude<68 then
                local delta=r.Position-guard.Head.Position
                local flat=V(delta.X,0,delta.Z)
                local at=guard:GetPivot().Position
                if flat.Magnitude>.1 then guard:PivotTo(CFrame.lookAt(at,at+flat)) end
                local filter=RaycastParams.new() filter.FilterDescendantsInstances={guard}
                local hit=workspace:Raycast(guard.Head.Position,delta+delta.Unit*2,filter)
                if hit and hit.Instance:IsDescendantOf(threat.Character) then
                    local snd=Instance.new("Sound",guard.RightHand)
                    snd.SoundId="rbxassetid://126947639420129" snd.PlaybackRegionsEnabled=true
                    snd.PlaybackRegion=NumberRange.new(0,.7) snd.RollOffMaxDistance=90 snd:Play()
                    game:GetService("Debris"):AddItem(snd,1)
                    warned=(t-(warned0 or -99)>6) and 0 or warned warned0=t warned+=1
                    -- the first two shots go wide; a robber who keeps moving is harder to hit
                    if warned>2 and math.random()<.42-.012*math.min(r.AssemblyLinearVelocity.Magnitude,20) then R.damagePlayer(threat,threat.Character.Humanoid,math.random(6,9),guard.Head.Position) end
                end
            end
        end
        local left=math.ceil(state.closed-t)
        local occupied=false
        if step>0 then
            for _,p in ipairs(game:GetService("Players"):GetPlayers()) do
                local r=root(p)
                if r then
                    local q=f:PointToObjectSpace(r.Position)
                    if q.Z>=55 and q.Z<81 and math.abs(q.X)<34 and q.Y>0 and q.Y<18 then occupied=true break end
                end
            end
        end
        local nextStep=math.clamp(step+((left>880 or occupied or state.job and state.job.stage==2) and .1 or -.1),0,1)
        if nextStep~=step then
            step=nextStep
            door:PivotTo(shut+f.RightVector*(-12.5*step))
        end
        for i,pair in ipairs(bags) do
            local gone=state.job and state.job.taken[i] or not state.job and bags.taken and bags.taken[i]
            local alpha=gone and left>0 and 1 or 0
            pair[1].Transparency=alpha pair[2].Transparency=alpha
            pair[1].SurfaceGui.Enabled=alpha==0
        end
        pad.Enabled=left<=0 and not state.job
        clock.Text=left>0 and string.format("%02d:%02d",math.floor(left/60),left%60) or state.job and "ALARM" or "LOCKED"
        lamp.Color=color(hot and math.floor(t*4)%2==0 and 0xEF4E34 or cyan)
    end
end
return Teller
