-- R170. The look out of the boot: one stands behind the car, the lid goes up, the light falls in, the bag (the safe, the crate) is laid to the others, the
-- lid shuts. Two seconds, seen from inside. The bodies of the cars have no clean boot of their own, so the car steps aside for that time. With the police
-- behind him nobody looks: the thing is thrown in at once.
local Boot={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,sin,cos,min,max,clamp,exp,floor=math.pi,math.sin,math.cos,math.min,math.max,math.clamp,math.exp,math.floor
Boot.LAST=2.15
-- where the things lie on the floor of the boot (model boot_well: x to the right of who looks out, +z to the street), and how they are turned
Boot.SLOT={{1.75,0,-1.45,.1},{1.7,0,.15,-.12},{.15,0,.75,.2},{-1.55,0,1.1,-.1},{1.75,1.0,-1.35,-.15},{1.65,1.0,.3,.1},{.1,1.0,.9,-.2},{-1.5,1.0,1.2,.15}}
Boot.SIZE={bag=.72,safe=1,tv=.5,tech=.72,shoes=.66,watch=.72,art=.52,tools=.64}
Boot.EYE={V(-1.95,1.42,-2.05),V(.75,1.75,4.2)}
local function ease(u) u=clamp(u,0,1) return u*u*(3-2*u) end
function Boot.lid(t) return 1.28*(t<1.55 and ease((t-.10)/.42) or 1-ease((t-1.62)/.26)) end -- how far the lid is open at a time
-- c: G,player,street,Rooms,Park,freeze(on),camera(),car() -> body model, its CFrame, dims
function Boot.client(c)
    local G,player=c.G,c.player local K={on=nil} local part=c.Park.part
    local function shelf() return game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") end
    local function baked(host,asset,scale) local s=shelf() local src=s and s:FindFirstChild(asset) if not src then return end local m=Instance.new("Model") m.Name=asset if c.Rooms.dress(m,src,C())==0 then m:Destroy() return end m.WorldPivot=C() if scale and scale~=1 then m:ScaleTo(scale) end m.Parent=host return m end
    local function thing(host,kind) -- a bag, a crate, or the safe (made of parts, as in the arms)
        if kind~="safe" then return baked(host,kind=="bag" and "loot_bag" or "crate_"..kind,Boot.SIZE[kind] or .6) end
        local m=Instance.new("Model") m.Name="safe" for _,q in ipairs({{V(1.5,1.4,1.3),C(0,.7,0),0x3C444E},{V(1.2,1.1,.08),C(0,.7,.67),0x555F6B},{V(.4,.4,.12),C(.2,.7,.74),0xC9A052}}) do part(m,q[2],q[1],q[3],Enum.Material.Metal) end m.WorldPivot=C() m.Parent=host return m
    end
    -- the one who lays it in: his own double with the arms before him
    local function double(host,cf)
        local ch=player.Character if not ch or not ch:FindFirstChild("HumanoidRootPart") then return end local was=ch.Archivable ch.Archivable=true local ok,d=pcall(function() return ch:Clone() end) ch.Archivable=was if not ok or not d then return end
        d.Name="BootDouble" for _,x in ipairs(d:GetDescendants()) do if x:IsA("LuaSourceContainer") or x:IsA("Sound") or x:IsA("ProximityPrompt") or x:IsA("BillboardGui") then x:Destroy() end end
        for _,n in ipairs({"BurglarSafe","LootBag"}) do local x=d:FindFirstChild(n) if x then x:Destroy() end end
        local root=d:FindFirstChild("HumanoidRootPart") local h=d:FindFirstChildOfClass("Humanoid") if h then h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None pcall(function() h.EvaluateStateMachine=false end) end
        for _,p in ipairs(d:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Anchored=p==root p.LocalTransparencyModifier=0 end end
        local arms={} for _,n in ipairs({"LeftShoulder","RightShoulder","Waist","Left Shoulder","Right Shoulder"}) do local j=d:FindFirstChild(n,true) if j and j:IsA("Motor6D") then arms[#arms+1]={j,j.C0,n} end end
        root.CFrame=cf d.Parent=host return {m=d,root=root,at=cf,arms=arms}
    end
    -- kind: what goes in; list: what lies there then, the new one last ("bag,safe,tv"); done(): when the lid is shut
    function K.play(kind,list,done)
        if K.on or not c.street.on or c.street.menu or (player:GetAttribute("Wanted") or 0)>0 or G.photoOn or G.scene then return false end
        local body,cf,dims,whole=c.car() if not body then return false end local host=Instance.new("Folder") host.Name="NYDBootScene" host.Parent=workspace
        local well=baked(host,"boot_well") local lid=well and baked(host,"boot_lid") if not lid then host:Destroy() return false end
        local base=cf*C(0,max(1.0,dims.height*.24),(dims.rear or 7)-2.6) well:PivotTo(base) local things={} local names=string.split(list or "",",") if names[1]=="" then names={kind} end
        for i,n in ipairs(names) do local s=Boot.SLOT[i] local m=s and thing(host,n) if m then local at=base*C(s[1],s[2],s[3])*A(0,s[4],0) m:PivotTo(at) things[#things+1]={m=m,at=at} end end
        local ground=cf.Position.Y local q={t0=os.clock(),host=host,lid=lid,base=base,things=things,new=things[#things],done=done,hidden={},shake=0,man=double(host,CFrame.lookAt(V(0,0,0),-cf.ZVector)+(base*V(.35,0,4.3))*V(1,0,1)+V(0,ground+3.05,0))} K.on=q
        for _,p in ipairs((whole or body):GetDescendants()) do if p:IsA("BasePart") then q.hidden[#q.hidden+1]={p,p.LocalTransparencyModifier} p.LocalTransparencyModifier=1 end end
        local cam=c.camera() q.fov=cam.FieldOfView q.was=cam.CFrame c.freeze(true) G.photoOn=true if G.photo and G.photo.veil then local g=Instance.new("ScreenGui") g.Name="NYDBootVeil" g.IgnoreGuiInset=true g.DisplayOrder=80 g.ResetOnSpawn=false g.Parent=player:WaitForChild("PlayerGui") local b=Instance.new("Frame") b.Size=UDim2.fromScale(1,1) b.BorderSizePixel=0 b.BackgroundColor3=Color3.new(0,0,0) b.Parent=g q.gui,q.dark=g,b G.photo.veil(g) end
        G.scene=K.frame if G.work then G.work("boot",lid:FindFirstChildWhichIsA("BasePart"),.6) end K.frame(cam,0) return true
    end
    function K.stop()
        local q=K.on if not q then return end K.on=nil G.scene=nil q.host:Destroy() for _,h in ipairs(q.hidden) do if h[1].Parent then h[1].LocalTransparencyModifier=h[2] end end if q.ch then for _,h in ipairs(q.ch) do if h[1].Parent then h[1].LocalTransparencyModifier=h[2] end end end
        G.photoOn=nil if G.photo and G.photo.veil then G.photo.veil(nil) end if q.gui then q.gui:Destroy() end c.camera().FieldOfView=q.fov c.freeze(false) if q.done then q.done() end
    end
    function K.frame(camera,dt)
        local q=K.on if not q then return end local t=os.clock()-q.t0
        local ch=player.Character if ch then if not q.ch then q.ch={} for _,p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then q.ch[#q.ch+1]={p,p.LocalTransparencyModifier} end end end for _,h in ipairs(q.ch) do h[1].LocalTransparencyModifier=1 end end for _,h in ipairs(q.hidden) do h[1].LocalTransparencyModifier=1 end
        q.lid:PivotTo(q.base*C(0,2.3,-2.4)*A(-Boot.lid(t),0,0)) -- hinge at the front edge, over the heads of the things
        local u=ease((t-.62)/.42) local n=q.new if n then local from=q.base*C(.35,2.5,4.0) local at=from:Lerp(n.at,u)+V(0,sin(u*pi)*.7,0) local b=clamp((t-1.04)/.16,0,1) if b<1 and u>=1 then at=n.at+V(0,sin(b*pi)*.10,0) end n.m:PivotTo(at) if t>1.02 and not q.fell then q.fell=true q.shake=.09 if G.work then G.work("bag",n.m:FindFirstChildWhichIsA("BasePart"),.7) end end end
        if t>1.60 and not q.shut then q.shut=true q.quiet=true if G.work then G.work("lid",q.lid:FindFirstChildWhichIsA("BasePart"),.7) end end
        if q.man then local lean=ease((t-.5)/.4)*(1-ease((t-1.15)/.3)) q.man.root.CFrame=q.man.at*A(-.20*lean,0,0) for _,j in ipairs(q.man.arms) do local up=1.15+.25*lean if t>1.25 then up=1.15+1.2*ease((t-1.25)/.28) end j[1].C0=j[3]=="Waist" and j[2]*A(-.22*lean,0,0) or j[2]*(j[3]:find(" ") and A(0,0,j[3]:sub(1,1)=="L" and -up or up) or A(up,0,0)) end end
        q.shake*=exp(-dt*9) local e=q.base*Boot.EYE[1] camera.CameraType=Enum.CameraType.Scriptable camera.FieldOfView=82 camera.CFrame=CFrame.lookAt(e,q.base*Boot.EYE[2])*C(sin(t*71)*q.shake,cos(t*63)*q.shake,0)
        if q.dark then local d=t<.22 and 0 or t<.5 and (t-.22)/.28 or t>1.72 and 1-clamp((t-1.72)/.14,0,1) or 1 q.dark.BackgroundTransparency=d end
        if t>=Boot.LAST or player:GetAttribute("Down") or player:GetAttribute("Jail") then K.stop() end
    end
    G.boot=K return K
end
return Boot
