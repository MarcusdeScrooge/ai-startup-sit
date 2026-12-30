-- R138. CASH MACHINES beside the shops: a job for one person and half a minute. On foot with a crowbar (hold the button) or with a car: a hard blow
-- into the machine tears it open at once and pays a little more. An alarm, a star, notes in the wind; after some minutes the machine is mended.
-- The machines belong to the server; what one sees and hears when one breaks is made on every device.
local Atm={PRY=4.5,CLOSED=480,MIN=420,MAX=880,RAM=1.3,SPEED=42}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
Atm.SIDE={-17.5,17.5,-14,14}
function Atm.server(c) -- c: R,store,rootOf,carAt,pay(p,sum,why),crime(p),note(p,text),now
    local R=c.R local now=c.now or os.clock local S={list={}} local rnd=Random.new()
    local folder=Instance.new("Folder") folder.Name="NYDAtm"
    local function part(m,name,size,cf,color,mat,more) local p=Instance.new("Part") p.Name=name p.Anchored=true p.Size=size p.CFrame=cf p.Color=Color3.fromRGB(color[1],color[2],color[3]) p.Material=mat or Enum.Material.Metal p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth p.CanTouch=false for k,x in pairs(more or {}) do p[k]=x end p.Parent=m return p end
    local function build(cf,i)
        local m=Instance.new("Model") m.Name="Atm"..i
        local body=part(m,"Body",V(3,6.4,1.7),cf*C(0,3.2,0),{38,46,58})
        part(m,"Face",V(2.7,3.2,.12),cf*C(0,3.9,-.86),{58,68,82},Enum.Material.SmoothPlastic,{CanCollide=false,CastShadow=false})
        part(m,"Screen",V(1.6,1.1,.08),cf*C(0,4.7,-.94)*A(-.1,0,0),{88,214,190},Enum.Material.Neon,{CanCollide=false,CastShadow=false})
        part(m,"Keys",V(1.1,.12,.7),cf*C(0,3.35,-1.1)*A(-.25,0,0),{150,158,168},Enum.Material.Metal,{CanCollide=false,CastShadow=false})
        part(m,"Slot",V(1.5,.14,.1),cf*C(0,2.6,-.94),{12,14,18},Enum.Material.SmoothPlastic,{CanCollide=false,CastShadow=false})
        local sign=part(m,"Sign",V(3.2,1,1.9),cf*C(0,6.9,0),{20,98,150},Enum.Material.SmoothPlastic,{CanCollide=false})
        local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Front g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=40 g.MaxDistance=140 g.LightInfluence=.25 local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Font=Enum.Font.GothamBlack t.TextScaled=true t.TextColor3=Color3.new(1,1,1) t.Text="CASH 24" t.Parent=g g.Parent=sign
        local pr=Instance.new("ProximityPrompt") pr.Name="Pry" pr.ActionText="Вскрыть" pr.ObjectText="Банкомат" pr.HoldDuration=Atm.PRY pr.MaxActivationDistance=8 pr.RequiresLineOfSight=false pr.Style=Enum.ProximityPromptStyle.Custom pr.KeyboardKeyCode=Enum.KeyCode.E pr.Parent=body
        m.PrimaryPart=body m:SetAttribute("Till",0) m.Parent=folder return m,pr
    end
    function S.open(p,q,how)
        if q.till>now() then return false end q.till=now()+Atm.CLOSED q.m:SetAttribute("Till",workspace:GetServerTimeNow()+Atm.CLOSED) q.m:SetAttribute("How",how) q.pr.Enabled=false
        task.delay(Atm.CLOSED,function() if q.till<=now()+1 then q.pr.Enabled=true end end)
        local sum=rnd:NextInteger(Atm.MIN,Atm.MAX) if how=="ram" then sum=sum*Atm.RAM end sum=math.floor(sum/10)*10
        c.pay(p,sum,"atm") c.crime(p) c.note(p,(how=="ram" and "ТАРАН!  +$" or "БАНКОМАТ ВСКРЫТ  +$")..sum.."  •  СИГНАЛИЗАЦИЯ") return true
    end
    -- free places beside the shops: nothing solid in the way, not before a door
    local function free(cf)
        local rp=OverlapParams.new() rp.FilterDescendantsInstances={folder} local n=0
        for _,p in ipairs(workspace:GetPartBoundsInBox(cf*C(0,3.6,-2.6),V(3.4,5.6,3.6),rp)) do if p.CanCollide and p.Transparency<1 then n+=1 end end return n==0
    end
    function S.fill()
        for i,s in ipairs(R.stores) do
            local n=0 for _,x in ipairs(Atm.SIDE) do if n<1 then local cf=s.frame*C(x,.12,-1.35) if free(cf) then local m,pr=build(cf,#S.list+1) local q={m=m,pr=pr,cf=cf,till=0,shop=i} S.list[#S.list+1]=q n+=1
                pr.Triggered:Connect(function(p) local r,h=c.rootOf(p) if p:GetAttribute("OnFoot") and r and h and h.Health>0 and (r.Position-cf.Position).Magnitude<13 then S.open(p,q,"pry") end end) end end end
        end
    end
    local net=Instance.new("RemoteEvent") net.Name="AtmNet" net.Parent=c.store local last=setmetatable({},{__mode="k"})
    net.OnServerEvent:Connect(function(p,op,i) if op~="ram" or type(i)~="number" or i~=i then return end if now()-(last[p] or -9)<1 then return end last[p]=now()
        local q=S.list[i] local at=c.carAt[p] if not q or p:GetAttribute("OnFoot") or not at or ((at-q.cf.Position)*V(1,0,1)).Magnitude>30 then return end S.open(p,q,"ram") end)
    folder.Parent=workspace S.folder=folder if not c.still then task.spawn(function() task.wait(4) local ok,err=pcall(S.fill) if not ok then warn("[NYD] cash machines: "..tostring(err)) end folder:SetAttribute("Ready",#S.list) end) end
    return S
end
function Atm.client(c) -- c: G,R,store,player,sound(at,kind),shake
    local G=c.G local K={list={}} local net,folder
    local function look(m)
        local open=(m:GetAttribute("Till") or 0)>workspace:GetServerTimeNow() local s,f=m:FindFirstChild("Screen"),m:FindFirstChild("Face") if not s or not f then return end
        s.Color=open and Color3.fromRGB(196,44,36) or Color3.fromRGB(88,214,190) if not m:GetAttribute("Home") then m:SetAttribute("Home",f.CFrame) end local h=m:GetAttribute("Home")
        f.CFrame=open and h*C(-1.35,0,0)*A(0,-1.9,0)*C(1.35,0,0) or h return open
    end
    local function burst(m)
        local b=m.PrimaryPart if not b or (b.Position-workspace.CurrentCamera.CFrame.Position).Magnitude>260 then return end
        local at=Instance.new("Attachment") at.Position=V(0,-.5,-1) at.Parent=b
        local function emit(tex,n,life,speed,size,color,acc,spread,light) local e=Instance.new("ParticleEmitter") e.Enabled=false e.Texture=tex e.Lifetime=NumberRange.new(life*.6,life) e.Speed=NumberRange.new(speed*.4,speed) e.Size=NumberSequence.new(size) e.Color=ColorSequence.new(color) e.Acceleration=acc e.SpreadAngle=Vector2.new(spread,spread) e.Rotation=NumberRange.new(0,360) e.RotSpeed=NumberRange.new(-220,220) e.LightEmission=light or 0 e.EmissionDirection=Enum.NormalId.Front e.Drag=1.2 e.Parent=at e:Emit(n) end
        emit("rbxasset://textures/particles/sparkles_main.dds",26,.6,26,.35,Color3.fromRGB(255,206,120),V(0,-30,0),50,1)
        for i=1,(G.quality or 2)>=2 and 16 or 8 do -- notes in the wind
            local p=Instance.new("Part") p.Name="Note" p.Size=V(.62,.03,.3) p.Color=Color3.fromRGB(122+math.random(0,30),166,118) p.Material=Enum.Material.SmoothPlastic p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Anchored=false p.Massless=true
            p.CFrame=b.CFrame*C(0,-.6,-1.4)*A(math.random()*3,math.random()*3,0) p.Parent=workspace p.AssemblyLinearVelocity=(b.CFrame.LookVector*(9+math.random()*9)+V(math.random()-.5,1.1+math.random(),math.random()-.5)*9) p.AssemblyAngularVelocity=V(math.random()-.5,math.random()-.5,math.random()-.5)*30
            local f=Instance.new("BodyForce") f.Force=V(0,p:GetMass()*workspace.Gravity*.9,0) f.Parent=p game:GetService("Debris"):AddItem(p,3.4)
        end
        c.sound(b.Position,m:GetAttribute("How")) game:GetService("Debris"):AddItem(at,3)
    end
    local function add(m) local i=tonumber(m.Name:match("%d+")) if not i then return end task.spawn(function() local t0=os.clock() while not m:FindFirstChild("Keys") and os.clock()-t0<20 do task.wait(.2) end look(m) end)
        K.list[i]=m m:GetAttributeChangedSignal("Till"):Connect(function() if look(m) then burst(m) task.delay(math.max(1,(m:GetAttribute("Till") or 0)-workspace:GetServerTimeNow()+1),function() look(m) end) end end) end
    task.spawn(function() net=c.store:WaitForChild("AtmNet",120) folder=workspace:WaitForChild("NYDAtm",120) if not folder then return end K.folder=folder for _,m in ipairs(folder:GetChildren()) do add(m) end folder.ChildAdded:Connect(add) end)
    function K.near(at) local best,bd for _,m in pairs(K.list) do local b=m.PrimaryPart if b and (m:GetAttribute("Till") or 0)<=workspace:GetServerTimeNow() then local d=((b.Position-at)*V(1,0,1)).Magnitude if not bd or d<bd then best,bd=b.Position,d end end end return best end
    -- the driven car met something hard: was it a machine
    function K.ram(v,force) if not net or os.clock()-(K.at or -9)<1 or (v.was or math.abs(v.speed))<Atm.SPEED*.5 and (force or 0)<.25 then return end
        for i,m in pairs(K.list) do local b=m.PrimaryPart if b and (m:GetAttribute("Till") or 0)<=workspace:GetServerTimeNow() then local x,z=b.Position.X-v.x,b.Position.Z-v.z if x*x+z*z<14.5^2 then K.at=os.clock() net:FireServer("ram",i) return true end end end end
    return K
end
return Atm
