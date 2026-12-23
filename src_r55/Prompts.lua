-- R55: quiet entrances. From afar only the architecture tells where a door is; from 14 studs a thin ring fades in on the
-- ground, from 7 studs a small card with the action. One place at a time. Nothing glows for a driver except the goal of his
-- route and the drive-in right in front of him. Lamps with the tag NYDNight burn from dusk to dawn only.
local Prompts={NEAR=14,CARD=7}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local INK,PAPER,DIM,WARM=Color3.fromRGB(14,18,24),Color3.fromRGB(246,248,250),Color3.fromRGB(164,178,192),Color3.fromRGB(255,214,150)
local FOOT={home=true,arms=true,style=true,jump=true,fish=true} -- shops, the bank and the car dealers have open doors: nothing to press outside
local DRIVE={shop=8,fence=8,race=7}
function Prompts.client(c)
    local G,R,player,input,street=c.G,c.R,c.player,c.input,c.street
    local Service=game:GetService("ProximityPromptService")
    local Tags=game:GetService("CollectionService")
    local P={live={},rows={},count=0}
    -- ---------- the card
    local gui=Instance.new("BillboardGui") gui.Name="NYDPrompt" gui.AlwaysOnTop=true gui.LightInfluence=0 gui.ResetOnSpawn=false gui.Active=true gui.Enabled=false
    gui.StudsOffsetWorldSpace=V(0,1,0) gui.MaxDistance=60 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.Parent=player:WaitForChild("PlayerGui")
    local size=Instance.new("UIScale") size.Parent=gui
    local function round(o,r) local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,r) u.Parent=o end
    local function row(i)
        local b=Instance.new("TextButton") b.Name="Row"..i b.Text="" b.AutoButtonColor=false b.BorderSizePixel=0 b.BackgroundColor3=INK b.BackgroundTransparency=.16 b.Selectable=false b.ClipsDescendants=true
        b.Position=UDim2.fromOffset(0,(i-1)*54) b.Size=UDim2.new(1,0,0,48) b.Visible=false b.Parent=gui round(b,14)
        local edge=Instance.new("UIStroke") edge.Color=Color3.new(1,1,1) edge.Transparency=.86 edge.Thickness=1 edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border edge.Parent=b
        local fill=Instance.new("Frame") fill.BorderSizePixel=0 fill.BackgroundColor3=WARM fill.BackgroundTransparency=.72 fill.Size=UDim2.fromScale(0,1) fill.Parent=b round(fill,14)
        local key=Instance.new("TextLabel") key.BackgroundColor3=PAPER key.BackgroundTransparency=.88 key.BorderSizePixel=0 key.Position=UDim2.fromOffset(8,8) key.Size=UDim2.fromOffset(32,32) key.ZIndex=2
        key.Font=Enum.Font.GothamBold key.TextSize=16 key.TextColor3=PAPER key.Text="" key.Parent=b round(key,9)
        local dot=Instance.new("Frame") dot.AnchorPoint=Vector2.new(.5,.5) dot.Position=UDim2.fromScale(.5,.5) dot.Size=UDim2.fromOffset(12,12) dot.BackgroundColor3=PAPER dot.BorderSizePixel=0 dot.ZIndex=2 dot.Parent=key round(dot,6)
        local function text(y,h,s,color,font) local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(50,y) t.Size=UDim2.new(1,-60,0,h) t.Font=font t.TextSize=s t.TextColor3=color t.TextXAlignment=Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd t.ZIndex=2 t.Parent=b return t end
        local r={b=b,fill=fill,key=key,dot=dot,action=text(7,19,15,PAPER,Enum.Font.GothamBold),object=text(26,15,11,DIM,Enum.Font.GothamMedium)}
        b.InputBegan:Connect(function(io)
            local t=io.UserInputType
            local q=r.prompt
            if q and q.ClickablePrompt and (t==Enum.UserInputType.Touch or t==Enum.UserInputType.MouseButton1) then
                q:InputHoldBegin()
                r.since=os.clock() r.down=io
                -- a short press is enough where the hold is short: a tap must not fail because the finger was quick
                if q.HoldDuration<=.6 then r.down=nil task.delay(q.HoldDuration+.08,function() q:InputHoldEnd() if r.prompt==q then r.since=nil end end) end
            end
        end)
        b.InputEnded:Connect(function(io) if r.down==io and r.prompt then r.down=nil r.since=nil r.prompt:InputHoldEnd() end end)
        return r
    end
    for i=1,3 do P.rows[i]=row(i) end
    local NAMES={ButtonX="X",ButtonY="Y",ButtonA="A",ButtonB="B",DPadUp="↑",DPadDown="↓",DPadLeft="←",DPadRight="→",Return="⏎",LeftShift="⇧",Space="␣"}
    local function place(q)
        local p=q.Parent
        if not p then return end
        if p:IsA("Attachment") then return p.WorldPosition elseif p:IsA("BasePart") then return p.Position elseif p:IsA("Model") then return p:GetPivot().Position end
    end
    local function here()
        if street.on then local ch=player.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") if r then return r.Position,r.CFrame.LookVector end end
        local v=c.car() return V(v.x,v.y or 0,v.z),V(math.sin(v.yaw),0,-math.cos(v.yaw))
    end
    -- of all prompts in reach only the nearest place is offered (with all its actions)
    local function draw()
        local pos=here()
        local best,bd
        for q in pairs(P.live) do
            local at=q.Parent and place(q)
            if not at then P.live[q]=nil else local d=(at-pos).Magnitude if not bd or d<bd then best,bd=at,d P.host=q.Parent end end
        end
        local list={}
        if best and street.on and not street.menu then for q,how in pairs(P.live) do if (place(q)-best).Magnitude<2.6 then list[#list+1]={q=q,how=how} end end end
        table.sort(list,function(a,b) if a.q.UIOffset.Y~=b.q.UIOffset.Y then return a.q.UIOffset.Y<b.q.UIOffset.Y end return a.q.ActionText<b.q.ActionText end)
        local w=150
        P.count=math.min(#list,3)
        for i,r in ipairs(P.rows) do
            local e=list[i]
            if r.prompt~=(e and e.q) then r.prompt=e and e.q r.since=nil r.down=nil r.fill.Size=UDim2.fromScale(0,1) end
            r.b.Visible=e~=nil
            if e then
                local q,how=e.q,e.how
                r.action.Text=q.ActionText r.object.Text=q.ObjectText
                r.action.Position=UDim2.fromOffset(50,q.ObjectText=="" and 14 or 7)
                local touch=how==Enum.ProximityPromptInputType.Touch
                local k=how==Enum.ProximityPromptInputType.Gamepad and q.GamepadKeyCode or q.KeyboardKeyCode
                r.dot.Visible=touch r.key.Text=touch and "" or NAMES[k.Name] or #k.Name==1 and k.Name or string.sub(k.Name,1,3)
                w=math.max(w,math.min(300,74+math.max((utf8.len(q.ActionText) or 0)*9.4,(utf8.len(q.ObjectText) or 0)*6.9)))
            end
        end
        gui.Enabled=P.count>0
        if P.count>0 then gui.Adornee=P.host:IsA("Attachment") and P.host or P.host gui.Size=UDim2.fromOffset(w,P.count*54) end
        return P.count
    end
    function P.show(q,how)
        if q.Style~=Enum.ProximityPromptStyle.Custom then q.Style=Enum.ProximityPromptStyle.Custom end
        P.live[q]=how or Enum.ProximityPromptInputType.Touch
        draw()
    end
    function P.hide(q) P.live[q]=nil draw() end
    Service.PromptShown:Connect(P.show)
    Service.PromptHidden:Connect(P.hide)
    Service.PromptButtonHoldBegan:Connect(function(q) for _,r in ipairs(P.rows) do if r.prompt==q then r.since=os.clock() end end end)
    Service.PromptButtonHoldEnded:Connect(function(q) for _,r in ipairs(P.rows) do if r.prompt==q then r.since=nil end end end)
    -- ---------- the ring on the ground, the light over the goal
    local world=Instance.new("Folder") world.Name="NYDHints"
    local function ring(r)
        local p=Instance.new("Part") p.Name="Ring" p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Size=V(r*2,.05,r*2)
        local s=Instance.new("SurfaceGui") s.Face=Enum.NormalId.Top s.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud s.PixelsPerStud=22 s.LightInfluence=.35 s.Brightness=1 s.MaxDistance=140 s.Enabled=false s.Parent=p
        local f=Instance.new("Frame") f.AnchorPoint=Vector2.new(.5,.5) f.Position=UDim2.fromScale(.5,.5) f.Size=UDim2.new(1,-10,1,-10) f.BackgroundTransparency=1 f.Parent=s local u=Instance.new("UICorner") u.CornerRadius=UDim.new(.5,0) u.Parent=f
        local k=Instance.new("UIStroke") k.Thickness=2.4 k.Color=Color3.fromRGB(250,240,222) k.Transparency=1 k.Parent=f
        p.Parent=world
        local o={p=p,s=s,k=k,a=0}
        function o.set(at,alpha,color) -- alpha 0 (nothing) .. 1
            if alpha>.01 then
                if at and o.at~=at then o.at=at p.CFrame=C(at) end
                if color and o.color~=color then o.color=color k.Color=color end
                if math.abs(alpha-o.a)>.02 then o.a=alpha k.Transparency=1-alpha*.7 end
                if not s.Enabled then s.Enabled=true end
            elseif s.Enabled then s.Enabled=false o.a=0 end
        end
        return o
    end
    local door,gate,goal=ring(2.6),ring(7),ring(5)
    P.door,P.gate,P.goal=door,gate,goal
    local host=Instance.new("Part") host.Name="Goal" host.Anchored=true host.CanCollide=false host.CanQuery=false host.CanTouch=false host.Transparency=1 host.Size=V(.2,.2,.2) host.Parent=world
    local a0,a1=Instance.new("Attachment"),Instance.new("Attachment") a0.Parent=host a1.Position=V(0,78,0) a1.Parent=host
    local beam=Instance.new("Beam") beam.Attachment0=a0 beam.Attachment1=a1 beam.FaceCamera=true beam.Segments=1 beam.Width0=1.5 beam.Width1=1.1 beam.LightEmission=.45 beam.LightInfluence=0 beam.Brightness=1 beam.Enabled=false beam.Parent=host
    P.beam=beam
    local level=-1
    local function shine(k) -- 0..1, in ten steps: a new sequence only when the step changes
        local n=math.floor(k*10+.5)
        if n==level then return end
        level=n
        beam.Enabled=n>0
        if n>0 then local t=1-n/10*.55 beam.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,t),NumberSequenceKeypoint.new(.45,1-(1-t)*.6),NumberSequenceKeypoint.new(1,1)}) end
    end
    function P.target(at,color) -- the goal of the route, or nothing
        P.at=at
        if at then
            P.color=color
            host.CFrame=C(at+V(0,.3,0)) beam.Color=ColorSequence.new(color or WARM)
        else shine(0) goal.set(nil,0) end
    end
    world.Parent=workspace
    -- ---------- places with a door or a drive-in
    local spots={}
    for _,s in ipairs(R.extra or {}) do if FOOT[s.kind] or DRIVE[s.kind] then spots[#spots+1]={p=s.p+V(0,.22,0),foot=FOOT[s.kind],drive=DRIVE[s.kind],s=s} end end
    P.spots=spots
    local function look(pos,dir)
        local on=street.on
        local best,bd
        local quiet=player:GetAttribute("InApartment") or player:GetAttribute("InParking") or player:GetAttribute("InStore") or not on and G.limbo
        if not quiet or quiet=="beach" and on then
            for _,s in ipairs(spots) do
                if on and s.foot or not on and s.drive then
                    local dx,dz=s.p.X-pos.X,s.p.Z-pos.Z
                    local d=math.sqrt(dx*dx+dz*dz)
                    if d<(on and Prompts.NEAR or 34) and math.abs(s.p.Y-pos.Y)<9 and (not bd or d<bd) and (on or d<9 or (dx*dir.X+dz*dir.Z)/d>.8) then best,bd=s,d end
                end
            end
            if not on and G.estate then for _,g in ipairs(G.estate.gates) do
                local dx,dz=g.p.X-pos.X,g.p.Z-pos.Z local d=math.sqrt(dx*dx+dz*dz)
                if d<34 and (not bd or d<bd) and (d<9 or (dx*dir.X+dz*dir.Z)/d>.8) then best,bd=g,d end
            end end
        end
        local k=best and math.clamp(((on and Prompts.NEAR or 34)-bd)/(on and 6 or 14),0,1) or 0
        local at=best and (best.f and V(best.p.X,.24,best.p.Z) or best.p)
        door.set(at,on and k or 0) gate.set(at,on and 0 or k*.8)
        return best and k>0 and 1 or 0
    end
    -- ---------- lamps from dusk to dawn
    local function lampSet(o,on)
        if o:IsA("Light") then o.Enabled=on
        elseif o:IsA("BasePart") then
            local h=o:GetAttribute("Night") or 0
            if not o:GetAttribute("Day") then o:SetAttribute("Day",o.Color) end
            o.Material=on and Enum.Material.Neon or Enum.Material.SmoothPlastic
            o.Color=on and h>0 and Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256) or o:GetAttribute("Day")
        end
    end
    local lit
    Tags:GetInstanceAddedSignal("NYDNight"):Connect(function(o) if lit~=nil then lampSet(o,lit) end end)
    function P.lamps(on) lit=on for _,o in ipairs(Tags:GetTagged("NYDNight")) do lampSet(o,on) end end
    -- ---------- the tick: 10 times a second, the bar of a long press every frame
    local slow=0
    function P.tick(dt)
        for _,r in ipairs(P.rows) do
            if r.prompt and r.since then r.fill.Size=UDim2.fromScale(math.clamp((os.clock()-r.since)/math.max(.05,r.prompt.HoldDuration),0,1),1)
            elseif r.prompt and r.fill.Size.X.Scale>0 then r.fill.Size=UDim2.fromScale(0,1) end
        end
        slow-=dt
        if slow>0 then return end
        slow=.1
        if (G.lightsOn==true)~=lit then P.lamps(G.lightsOn==true) end
        if next(P.live) or P.count>0 then
            draw()
            local cam=workspace.CurrentCamera local vp=cam and cam.ViewportSize
            if vp and vp.Y>2 then size.Scale=math.clamp(math.min(vp.X,vp.Y)/760,.92,1.15) end
        end
        local pos,dir=here()
        P.hints=look(pos,dir)
        if P.at then
            local d=math.sqrt((P.at.X-pos.X)^2+(P.at.Z-pos.Z)^2)
            shine(math.clamp((d-22)/70,0,1)) goal.set(P.at+V(0,.26,0),math.clamp((64-d)/30,0,1)*math.clamp((d-4)/8,0,1),P.color)
        end
    end
    G.prompts=P
    return P
end
return Prompts
