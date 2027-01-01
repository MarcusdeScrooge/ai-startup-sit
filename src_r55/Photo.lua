-- R55 (Claude, look): photo mode. The player's own car or character stands still, the city goes on; a free camera flies
-- round it (never further than 60 studs, never through walls or under the ground), with lens, tilt, focus, looks, frame
-- and signature. Pictures are taken with Roblox' CaptureService; where that is missing a short text says what to press.
local Photo={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local clamp,max,min,abs,exp=math.clamp,math.max,math.min,math.abs,math.exp
local REACH=60
local rgb=Color3.fromRGB
-- looks: a grade over the light of the moment; with an hour the city is lit for that hour on this screen only
Photo.LOOKS={
    {"КАК ЕСТЬ"},
    {"КИНО",{con=.10,sat=-.05,exp=-.06,tint=rgb(255,246,232)}},
    {"ЗАКАТ",{hour=17.05,con=.02,sat=.03}},
    {"РАССВЕТ",{hour=6.7,con=.02}},
    {"НОЧЬ",{hour=21.4,con=.05}},
    {"ДОЖДЬ",{hour=15.2,rain=.8,con=.03,sat=-.05}},
    {"ПЛЁНКА",{con=-.05,sat=-.17,bri=.025,tint=rgb(255,241,222)}},
    {"НУАР",{con=.24,sat=-1,exp=.05}},
}
function Photo.new(c)
    local G,player,input,ui=c.G,c.player,c.input,c.ui
    local P={active=false}
    local pg=player:WaitForChild("PlayerGui")
    local gui=Instance.new("ScreenGui") gui.Name="NYDPhoto" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=200 gui.Enabled=false gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.Parent=pg
    local door=Instance.new("ScreenGui") door.Name="NYDPhotoButton" door.IgnoreGuiInset=true door.ResetOnSpawn=false door.DisplayOrder=21 door.Parent=pg
    local ink,paper,line,accent=rgb(12,16,22),rgb(240,243,247),rgb(58,69,84),rgb(255,174,84)
    local function make(class,parent,x,y,w,h,bg,alpha,r)
        local o=Instance.new(class) o.BorderSizePixel=0 o.Position=UDim2.fromOffset(x,y) o.Size=UDim2.fromOffset(w,h) o.BackgroundColor3=bg or ink o.BackgroundTransparency=alpha or 0
        if r then local k=Instance.new("UICorner") k.CornerRadius=UDim.new(0,r) k.Parent=o end
        o.Parent=parent return o
    end
    local function word(o,msg,size,col,font) o.Text=msg o.TextSize=size o.TextColor3=col or paper o.Font=font or Enum.Font.GothamBold return o end
    local function button(parent,x,y,w,h,msg,size,fn,bg,col)
        local b=word(make("TextButton",parent,x,y,w,h,bg or line,.12,12),msg,size,col) b.Selectable=false b.Activated:Connect(fn) return b
    end
    -- ---------- the way in
    local open=button(door,0,0,110,46,"ФОТО",16,function() P.open() end,rgb(20,26,34)) open.Name="Photo" open.Visible=false
    do local s=Instance.new("UIStroke") s.Color=paper s.Thickness=1.3 s.Transparency=.6 open.BackgroundTransparency=.4 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=open end
    function P.why() -- nil when a picture may be taken now
        local v,garage,visiting,trial=c.state()
        local street=c.street
        if P.active then return "" end
        if garage or visiting or player:GetAttribute("InStore") or player:GetAttribute("OnFoot") and street.menu then return "" end
        if (player:GetAttribute("Wanted") or 0)>0 then return "СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ" end
        if trial.active or trial.bench or G.life and G.life.race then return "СНАЧАЛА ЗАКОНЧИТЕ ГОНКУ" end
        if G.hold then return "" end
        if street.on then
            local _,root,hum=c.character()
            if not root or not hum or hum.Health<=0 or abs(root.AssemblyLinearVelocity.Y)>9 or hum.SeatPart then return "" end
        elseif G.limbo or v.tumble or v.crashComplete then return "" end
        return nil
    end
    local nextLook=0
    function P.door() -- the button: beside ВЫЙТИ at a standstill, under the money on foot
        local now=os.clock()
        if now<nextLook and P.walked==c.street.on then return end
        nextLook=now+.2 P.walked=c.street.on -- R123: at once when one gets in or out, or the button stands a moment on the map
        local v=c.state()
        local why=P.why()
        local on=why==nil and (c.street.on or abs(v.speed)<4)
        if open.Visible~=on then open.Visible=on end
        if not on then return end
        local small=min(ui.w/(ui.portrait and 680 or 1240),ui.h/(ui.portrait and 1160 or 736))<.82
        local e=c.street.on and c.cash or c.exit
        local ex,ey=e.Position.X.Scale*ui.w+e.Position.X.Offset,e.Position.Y.Scale*ui.h+e.Position.Y.Offset+c.inset(e)
        if c.street.on then
            open.AnchorPoint=Vector2.zero open.Size=UDim2.fromOffset(small and 92 or 110,44)
            open.Position=UDim2.fromOffset(ex,ey+e.Size.Y.Offset+8)
        else
            local h=max(44,e.Size.Y.Offset)
            open.AnchorPoint=Vector2.new(1,0) open.Size=UDim2.fromOffset(small and 84 or 110,h)
            local f=min(ui.w/1240,ui.h/736)
            local x=ex-e.Size.X.Offset-8 if x-open.Size.X.Offset<8 then open.Position=UDim2.fromOffset(ex,ey+e.Size.Y.Offset+8) else open.Position=UDim2.fromOffset(x,ey) end -- R122: no room on the left: below it
        end
        open.TextSize=small and 14 or 16
    end
    -- ---------- the screen
    local root=make("Frame",gui,0,0,100,100,ink,1)
    local scale=Instance.new("UIScale") scale.Parent=root
    local catch=make("TextButton",gui,0,0,0,0,ink,1) catch.Text="" catch.AutoButtonColor=false catch.Selectable=false catch.Size=UDim2.fromScale(1,1) catch.ZIndex=0 catch.Name="Catch"
    local bars={} for i=1,2 do bars[i]=make("Frame",gui,0,0,0,0,Color3.new(),0) bars[i].Visible=false bars[i].ZIndex=1 end
    local border=make("Frame",gui,0,0,0,0,ink,1) border.Visible=false border.ZIndex=1
    local stroke=Instance.new("UIStroke") stroke.Color=rgb(246,244,238) stroke.LineJoinMode=Enum.LineJoinMode.Miter stroke.Parent=border
    local sign=word(make("TextLabel",gui,0,0,10,10,ink,1),"N E W   Y O R K   D R I V E",14,rgb(250,248,242),Enum.Font.GothamMedium) sign.TextXAlignment=Enum.TextXAlignment.Right sign.TextTransparency=.12 sign.ZIndex=2 sign.Name="Signature"
    local tools=make("Frame",root,0,0,100,100,ink,1) tools.Size=UDim2.fromScale(1,1) tools.ZIndex=5
    local title=word(make("TextLabel",tools,16,12,170,30,ink,.35,10),"ФОТОРЕЖИМ",15,accent,Enum.Font.GothamBlack)
    local hint=word(make("TextLabel",tools,16,46,330,22,ink,1),"",13) hint.TextXAlignment=Enum.TextXAlignment.Left hint.TextStrokeTransparency=.6 hint.TextWrapped=true hint.TextYAlignment=Enum.TextYAlignment.Top
    local clean=button(tools,0,12,136,50,"БЕЗ КНОПОК",14,function() P.bare(true) end)
    local leave=button(tools,0,12,112,50,"ГОТОВО",16,function() P.close() end,accent,ink)
    local shot=button(tools,0,0,84,84,"СНЯТЬ",15,function() P.shoot() end,rgb(250,250,248),ink) shot.UICorner.CornerRadius=UDim.new(1,0)
    do local s=Instance.new("UIStroke") s.Color=accent s.Thickness=3 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=shot end
    local share=button(tools,0,0,140,50,"ПОДЕЛИТЬСЯ",14,function() P.share() end) share.Visible=false
    local panel=make("Frame",tools,0,0,100,122,ink,.34,16)
    local strip=make("ScrollingFrame",panel,8,8,100,50,ink,1) strip.ScrollBarThickness=0 strip.ScrollingDirection=Enum.ScrollingDirection.X strip.CanvasSize=UDim2.fromOffset(#Photo.LOOKS*112-8,0)
    local looks={}
    local S -- the state of the picture
    local function paintLooks() for i,b in ipairs(looks) do local on=S and S.look==i b.BackgroundColor3=on and accent or line b.TextColor3=on and ink or paper end end
    local function choose(i)
        S.look=i c.light.filter=Photo.LOOKS[i][2] c.light.apply(true) paintLooks()
    end
    for i,l in ipairs(Photo.LOOKS) do looks[i]=button(strip,(i-1)*112,0,104,50,l[1],13,function() choose(i) end) end
    local sliders={}
    local function slider(name,lo,hi,show,key)
        local b=make("TextButton",panel,0,0,100,50,ink,1) b.Text="" b.AutoButtonColor=false b.Selectable=false b.Name="Slider"
        local t=word(make("TextLabel",b,0,2,100,18,ink,1),name,12) t.TextXAlignment=Enum.TextXAlignment.Left t.Size=UDim2.new(1,0,0,18)
        local rail=make("Frame",b,0,32,100,4,rgb(92,102,115),.2,2) rail.Size=UDim2.new(1,0,0,4)
        local knob=make("Frame",rail,0,0,20,20,paper,0,10) knob.AnchorPoint=Vector2.new(.5,.5)
        local q={b=b,key=key,lo=lo,hi=hi}
        function q.draw() local x=S[key] t.Text=name.."   "..show(x) knob.Position=UDim2.fromScale((x-lo)/(hi-lo),.5) end
        function q.set(px) S[key]=lo+(hi-lo)*clamp((px-b.AbsolutePosition.X)/max(1,b.AbsoluteSize.X),0,1) if key=="roll" and abs(S.roll)<2 then S.roll=0 end q.draw() end
        sliders[#sliders+1]=q
        b.InputBegan:Connect(function(io) if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then P.slide={io=io,q=q} q.set(io.Position.X) end end)
        return q
    end
    slider("ОБЪЕКТИВ",16,85,function(x) return math.floor(x+.5).."°" end,"fov")
    slider("НАКЛОН",-30,30,function(x) return math.floor(x+.5).."°" end,"roll")
    slider("РАЗМЫТИЕ",0,1,function(x) return x<.03 and "НЕТ" or math.floor(x*100+.5).."%" end,"soft")
    local frameName={[0]="БЕЗ РАМКИ",[1]="КИНОКАДР",[2]="РАМКА"}
    local frameButton=button(panel,0,0,104,50,"",13,function() S.frame=(S.frame+1)%3 P.layout() end)
    local signButton=button(panel,0,0,104,50,"",13,function() S.sign=not S.sign P.layout() end)
    function P.layout()
        local cam=workspace.CurrentCamera.ViewportSize
        local w,h=cam.X,cam.Y
        P.w,P.h=w,h
        local tall=w<h
        local f=clamp(min(w/(tall and 430 or 900),h/(tall and 800 or 415)),.7,1.35)
        local W,H=w/f,h/f
        scale.Scale=f root.Size=UDim2.fromOffset(W,H)
        leave.Position=UDim2.fromOffset(W-128,12) clean.Position=UDim2.fromOffset(tall and W-140 or W-274,tall and 70 or 12)
        clean.Size=UDim2.fromOffset(tall and 124 or 136,50) hint.Size=UDim2.fromOffset(tall and W-164 or 460,40)
        if tall then
            panel.Size=UDim2.fromOffset(W-24,180) panel.Position=UDim2.fromOffset(12,H-200)
            strip.Size=UDim2.fromOffset(W-40,50)
            for i,q in ipairs(sliders) do q.b.Size=UDim2.fromOffset((W-24-60)/3,50) q.b.Position=UDim2.fromOffset(16+(i-1)*((W-24-60)/3+14),64) end
            frameButton.Size=UDim2.fromOffset((W-48)/2,50) frameButton.Position=UDim2.fromOffset(8,122) signButton.Size=frameButton.Size signButton.Position=UDim2.fromOffset(16+(W-48)/2,122)
            shot.Position=UDim2.fromOffset(W/2-42,H-296) share.Position=UDim2.fromOffset(W-152,H-279)
        else
            panel.Size=UDim2.fromOffset(W-32,122) panel.Position=UDim2.fromOffset(16,H-134)
            strip.Size=UDim2.fromOffset(W-48,50)
            local sw=(W-32-16-224-60)/3
            for i,q in ipairs(sliders) do q.b.Size=UDim2.fromOffset(sw,50) q.b.Position=UDim2.fromOffset(16+(i-1)*(sw+18),64) end
            frameButton.Size=UDim2.fromOffset(104,50) frameButton.Position=UDim2.fromOffset(W-32-224,64) signButton.Size=frameButton.Size signButton.Position=UDim2.fromOffset(W-32-112,64)
            shot.Position=UDim2.fromOffset(W-108,max(70,(H-134)/2-10)) share.Position=UDim2.fromOffset(W-260,max(70,(H-134)/2-10)+17)
        end
        frameButton.Text=frameName[S.frame] signButton.Text=S.sign and "ПОДПИСЬ ✓" or "ПОДПИСЬ"
        for _,q in ipairs(sliders) do q.draw() end
        -- frame and signature, in real pixels
        local bar=S.frame==1 and max(h*.06,(h-w/2.39)/2) or 0
        if tall and S.frame==1 then bar=h*.09 end
        bars[1].Visible,bars[2].Visible=S.frame==1,S.frame==1
        bars[1].Position=UDim2.fromOffset(0,0) bars[1].Size=UDim2.fromOffset(w,bar) bars[2].Position=UDim2.fromOffset(0,h-bar) bars[2].Size=UDim2.fromOffset(w,bar+1)
        local edge=math.floor(min(w,h)*.035)
        border.Visible=S.frame==2 stroke.Thickness=edge border.Position=UDim2.fromOffset(edge,edge) border.Size=UDim2.fromOffset(w-edge*2,h-edge*2)
        local size=clamp(min(w,h)*.02,11,20)
        sign.TextSize=size sign.Size=UDim2.fromOffset(size*22,size*1.6)
        local pad=S.frame==2 and edge*1.6 or size*1.4
        sign.Position=UDim2.fromOffset(w-size*22-pad,S.frame==1 and h-bar/2-size*.8 or h-pad-size*1.6)
        sign.Visible=S.sign and P.naked==true
    end
    function P.bare(on) -- only the picture: a touch brings the buttons back
        P.naked=on tools.Visible=not on sign.Visible=S~=nil and S.sign and on
        P.nakedAt=os.clock()
    end
    -- ---------- everything else on the screen steps aside and comes back exactly as it was
    local hidden={}
    local function hide(g)
        if g==gui or g==P.keep or not g:IsA("ScreenGui") or hidden[g] then return end
        local rec={want=g.Enabled} hidden[g]=rec
        g.Enabled=false
        rec.con=g:GetPropertyChangedSignal("Enabled"):Connect(function() if (P.active or P.keep) and g.Enabled then rec.want=true g.Enabled=false end end)
    end
    local core={}
    local function others(off)
        local prompts=game:GetService("ProximityPromptService")
        local starter=game:GetService("StarterGui")
        if off then
            for _,g in ipairs(pg:GetChildren()) do hide(g) end
            P.added=pg.ChildAdded:Connect(hide)
            P.prompts=prompts.Enabled prompts.Enabled=false
            pcall(function() for _,t in ipairs({Enum.CoreGuiType.Chat,Enum.CoreGuiType.EmotesMenu}) do core[t]=starter:GetCoreGuiEnabled(t)==true starter:SetCoreGuiEnabled(t,false) end end)
            pcall(function() starter:SetCore("TopbarEnabled",false) end)
        else
            if P.added then P.added:Disconnect() P.added=nil end
            for g,rec in pairs(hidden) do rec.con:Disconnect() if g.Parent then g.Enabled=rec.want end end
            table.clear(hidden)
            if P.prompts~=nil then prompts.Enabled=P.prompts end
            pcall(function() for t,on in pairs(core) do starter:SetCoreGuiEnabled(t,on) end end) table.clear(core)
            pcall(function() starter:SetCore("TopbarEnabled",true) end)
        end
        for _,p in ipairs(c.marks()) do p.LocalTransparencyModifier=off and 1 or 0 end
    end
    function P.veil(keep) if keep then P.keep=keep others(true) elseif P.keep then P.keep=nil others(false) c.prefs() end end -- R169: a scene with its own window (module Fuel)
    -- ---------- the flying camera
    local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Exclude params.RespectCanCollide=true
    local near=OverlapParams.new() near.FilterType=Enum.RaycastFilterType.Exclude near.RespectCanCollide=true near.MaxParts=1
    local function indoors() local a=player:GetAttribute("InApartment") return c.street.on and (a and a~="beach" or player:GetAttribute("InParking") and true) or false end
    local function subject()
        if c.street.on then local _,r=c.character() return r and r.Position+V(0,1.3,0) end
        local cf=c.frame() return cf and (cf*C(0,2,0)).Position
    end
    -- the furthest free point on the way from a to b
    local function free(a,b)
        local way=b-a
        if way.Magnitude<.05 then return b end
        if not indoors() and c.R.space then b=c.R.space.clip(a,b) way=b-a end
        if way.Magnitude<.05 then return b end
        local hit=workspace:Spherecast(a,.65,way,params)
        if hit then return a+way.Unit*max(0,hit.Distance-.15) end
        hit=workspace:Raycast(a,way,params)
        if hit then return a+way.Unit*max(0,hit.Distance-.7) end
        return b
    end
    function P.place(s) -- where the camera may stand for a state
        local at=subject()
        if not at then return end
        local rot=A(0,s.yaw,0)*A(s.pitch,0,0)
        local focus=free(at,at+s.off)
        local p=focus+rot.LookVector*-s.dist
        if (p-at).Magnitude>REACH then p=at+(p-at).Unit*REACH end
        p=free(focus,p)
        local down=workspace:Raycast(p+V(0,.4,0),V(0,-3,0),params)
        local floor=down and down.Position.Y+.55 or -1e9
        if not indoors() and c.R.space and p.Y<at.Y+3 and at.Y>-20 then local y=c.R.space.sample(p.X,p.Z) if y then floor=max(floor,y+.55) end end
        if p.Y<floor then p=V(p.X,floor,p.Z) end
        near.FilterDescendantsInstances=params.FilterDescendantsInstances
        for _=1,8 do if #workspace:GetPartBoundsInRadius(p,.3,near)==0 then break end p=p:Lerp(at,.14) end -- a ledge the sphere slipped past
        return p,focus,at
    end
    local touches,mouse={},nil
    local function orbit(d) S.yaw-=d.X*.0052 S.pitch=clamp(S.pitch-d.Y*.0042,-1.35,.62) end
    local function pan(d)
        local rot=A(0,S.yaw,0)*A(S.pitch,0,0)
        local k=S.dist*math.tan(math.rad(S.fov/2))*2/max(1,P.h or 800)
        local o=S.off-rot.RightVector*d.X*k+rot.UpVector*d.Y*k
        S.off=o.Magnitude>34 and o.Unit*34 or o
    end
    local function two() local a,b for _,t in pairs(touches) do if not a then a=t elseif not b then b=t end end return a,b end
    catch.InputBegan:Connect(function(io)
        if not P.active then return end
        local kind=io.UserInputType
        if P.naked and not P.busy and (kind==Enum.UserInputType.Touch or kind==Enum.UserInputType.MouseButton1) and os.clock()-(P.nakedAt or 0)>.3 then P.bare(false) end
        if kind==Enum.UserInputType.Touch then touches[io]=Vector2.new(io.Position.X,io.Position.Y)
        elseif kind==Enum.UserInputType.MouseButton1 or kind==Enum.UserInputType.MouseButton2 then mouse={at=Vector2.new(io.Position.X,io.Position.Y),pan=kind==Enum.UserInputType.MouseButton2} end
    end)
    input.InputChanged:Connect(function(io)
        if not P.active or not S then return end
        local kind=io.UserInputType
        local pos=Vector2.new(io.Position.X,io.Position.Y)
        if P.slide and (P.slide.io==io or kind==Enum.UserInputType.MouseMovement) then P.slide.q.set(pos.X) return end
        if touches[io] then
            local a,b=two()
            if b then
                local mid,gap=(a+b)/2,(a-b).Magnitude
                touches[io]=pos a,b=two()
                pan((a+b)/2-mid)
                S.dist=clamp(S.dist*gap/max(8,(a-b).Magnitude),3.2,REACH)
            else orbit(pos-touches[io]) touches[io]=pos end
        elseif kind==Enum.UserInputType.MouseMovement and mouse then
            local d=pos-mouse.at mouse.at=pos
            if mouse.pan then pan(d) else orbit(d) end
        elseif kind==Enum.UserInputType.MouseWheel then S.dist=clamp(S.dist*(1-io.Position.Z*.1),3.2,REACH) end
    end)
    input.InputEnded:Connect(function(io)
        touches[io]=nil
        if P.slide and (P.slide.io==io or io.UserInputType==Enum.UserInputType.MouseButton1) then P.slide=nil end
        if io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.MouseButton2 then mouse=nil end
    end)
    input.InputBegan:Connect(function(io,used)
        if used or io.KeyCode~=Enum.KeyCode.O or input:GetFocusedTextBox() then return end
        if P.active then P.close() else P.open() end
    end)
    -- ---------- in, out, every frame
    function P.open()
        local why=P.why()
        if why then if why~="" then ui:message(why,2.4,c.now()) end return false end
        local at=subject()
        if not at then return false end
        local cam=workspace.CurrentCamera
        local d=cam.CFrame.Position-at
        local flat=math.sqrt(d.X*d.X+d.Z*d.Z)
        S={yaw=math.atan2(d.X,d.Z),pitch=clamp(-math.atan2(d.Y,max(.1,flat)),-1.2,.3),dist=clamp(d.Magnitude,c.street.on and 7 or 13,24),off=V(),fov=c.street.on and 50 or 42,roll=0,soft=0,frame=0,sign=true,look=1,from=cam.CFrame,fromFov=cam.FieldOfView,t=0}
        P.state=S
        P.frameSerial=(P.frameSerial or 0)%1e9+1 P.frameTicket=nil P.frameResult=nil
        P.framePending=false P.frameOffered=false P.frameSent=false
        P.active=true G.photoOn=true
        local list={c.vehicles} if player.Character then list[2]=player.Character end
        params.FilterDescendantsInstances=list
        c.freeze(true)
        others(true)
        P.speed=nil
        local v=c.state() if not c.street.on then P.speed=v.speed v.speed=0 end
        local _,_,hum=c.character() P.health=c.street.on and hum and hum.Health or nil
        P.foot=c.street.on
        table.clear(touches) mouse,P.slide,P.busy=nil,nil,false
        cam.CameraType=Enum.CameraType.Scriptable
        hint.Text=input.TouchEnabled and "ОДИН ПАЛЕЦ — ВОКРУГ,  ДВА — СДВИГ И МАСШТАБ" or "МЫШЬ — ВОКРУГ,  ПРАВАЯ КНОПКА — СДВИГ,  КОЛЕСО — МАСШТАБ"
        P.hintUntil=os.clock()+6 share.Visible=false P.taken=nil
        gui.Enabled=true P.bare(false) P.layout() paintLooks()
        if G.career and G.career.frameOpen then G.career.frameOpen(P.frameSerial) end
        return true
    end
    function P.close()
        if not P.active then return end
        if G.career and G.career.frameClose then G.career.frameClose(P.frameSerial) end
        P.frameTicket=nil P.frameResult=nil P.framePending=false P.busy=false
        P.active=false G.photoOn=nil
        gui.Enabled=false
        c.light.filter=nil c.light.apply(true)
        others(false)
        c.prefs()
        local v=c.state() if P.speed and not c.street.on then v.speed=P.speed end
        c.freeze(false)
        S=nil P.state=nil
    end
    local seen
    function P.tick(dt)
        if not P.active then return end
        local street=c.street
        local _,_,hum=c.character()
        -- something happened to the player: the pictures end at once
        if street.on~=P.foot or (player:GetAttribute("Wanted") or 0)>0 or P.health and hum and hum.Health<P.health-.5 or not subject() then P.close() return end
        local cam=workspace.CurrentCamera
        if cam.ViewportSize.X~=P.w or cam.ViewportSize.Y~=P.h then P.layout() end
        if hint.Text~="" and os.clock()>P.hintUntil then hint.Text="" end
        S.t=min(1,S.t+dt/.7)
        -- the hand has weight: the camera follows the fingers softly
        seen=(S.t<=dt/.7+1e-6 or not seen) and {yaw=S.yaw,pitch=S.pitch,dist=S.dist,off=S.off,fov=S.fov,roll=S.roll} or seen
        local k=1-exp(-dt*13)
        for _,n in ipairs({"yaw","pitch","dist","off","fov","roll"}) do seen[n]+=(S[n]-seen[n])*k end
        local p,focus,at=P.place(seen)
        if not p then P.close() return end
        local cf=(p-focus).Magnitude>.05 and CFrame.lookAt(p,focus) or C(p)*A(0,seen.yaw,0)*A(seen.pitch,0,0)
        cf*=A(0,0,math.rad(-seen.roll))
        local e=S.t*S.t*(3-2*S.t)
        if e<1 then cf=S.from:Lerp(cf,e) end
        if cam.CameraType~=Enum.CameraType.Scriptable then cam.CameraType=Enum.CameraType.Scriptable end
        cam.CFrame=cf cam.Focus=C(focus)
        cam.FieldOfView=S.fromFov+(seen.fov-S.fromFov)*e
        local blur=c.light.blur
        local soft=S.soft
        blur.Enabled=soft>.03
        if soft>.03 then blur.FocusDistance=(p-at).Magnitude blur.InFocusRadius=26-22*soft blur.FarIntensity=.9*soft blur.NearIntensity=.45*soft end
    end
    -- ---------- the shutter
    local function say(msg) hint.Text=msg P.hintUntil=os.clock()+5 end
    function P.frameOffer(nonce,token,site,reward)
        if not P.active or P.frameSerial~=nonce or P.frameOffered then return end
        P.frameOffered=true
        if token and site then
            -- A quick shutter can precede this round trip. It is still an explicit click;
            -- defer only the album check-in, never the existing capture or camera controls.
            if P.framePending and not P.frameSent and G.career and G.career.frameShutter then
                P.framePending=false P.frameSent=true G.career.frameShutter(nonce,token)
            else P.frameTicket=token end
            say("📷  "..site.name..(reward>0 and "  •  +$"..reward or "  •  СВОБОДНЫЙ КАДР"))
        else P.framePending=false if type(reward)=="string" then say(reward) end end
    end
    function P.frameDone(nonce,paid,first)
        if not P.active or P.frameSerial~=nonce then return end
        P.frameResult=paid>0 and "КАДР В АЛЬБОМЕ  •  +$"..paid or first and "МЕСТО ДОБАВЛЕНО В АЛЬБОМ" or "КАДР УЖЕ ОТМЕЧЕН"
        if not P.busy then say(P.frameResult) P.frameResult=nil end
    end
    function P.share()
        local item=P.taken
        if not item then return end
        local ok=pcall(function()
            local policy=game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(player)
            if policy.IsContentSharingAllowed==false then error("policy") end
            local S_=game:GetService("CaptureService")
            S_:PromptShareCapture(item,"photo",function() end,function() end)
        end)
        if not ok then say("ПОДЕЛИТЬСЯ ЗДЕСЬ НЕЛЬЗЯ — СНИМОК В ГАЛЕРЕЕ ROBLOX") end
    end
    function P.shoot()
        if P.busy or not P.active then return end
        P.busy=true
        local nonce,ticket=P.frameSerial,P.frameTicket P.frameTicket=nil
        if not P.frameSent and G.career and G.career.frameShutter then
            if ticket then P.frameSent=true G.career.frameShutter(nonce,ticket)
            elseif not P.frameOffered then P.framePending=true end
        end
        share.Visible=false P.taken=nil
        P.bare(true)
        local service
        local done=false
        local function finish(msg)
            if done then return end
            done=true
            -- A previous capture callback must not reveal/modify a later photo session.
            if not P.active or P.frameSerial~=nonce then return end
            P.busy=false P.bare(false)
            if msg then say(msg) end
            local stamp=P.frameResult P.frameResult=nil
            if stamp then
                if msg then task.delay(2.4,function() if P.active and P.frameSerial==nonce and not P.busy then say(stamp) end end)
                else say(stamp) end
            end
        end
        local function save(item)
            if not P.active or P.frameSerial~=nonce then finish(nil) return end
            P.taken=item
            P.bare(false)
            local ok=pcall(function() service:PromptSaveCapturesToGallery({item},function(result)
                local kept=false for _,v in pairs(result or {}) do kept=kept or v end
                finish(kept and "СНИМОК СОХРАНЁН" or "СНИМОК НЕ СОХРАНЁН")
                if P.active and P.frameSerial==nonce and kept then share.Visible=true end
            end) end)
            if not ok then finish("СНИМОК НЕ СОХРАНИЛСЯ") end
        end
        task.spawn(function()
            task.wait(.12) -- the buttons are gone from the picture
            if not P.active or P.frameSerial~=nonce then finish(nil) return end
            local ok=pcall(function()
                service=game:GetService("CaptureService")
                service:TakeScreenshotCaptureAsync(function(result,capture)
                    if capture then save(capture) else finish("СНИМОК НЕ ПОЛУЧИЛСЯ, ПОПРОБУЙТЕ ЕЩЁ РАЗ") end
                end,{UICaptureMode=Enum.UICaptureMode.All})
            end)
            if not ok then
                ok=pcall(function() service:CaptureScreenshot(function(id) if id then save(id) else finish("СНИМОК НЕ ПОЛУЧИЛСЯ, ПОПРОБУЙТЕ ЕЩЁ РАЗ") end end) end)
            end
            if not ok then
                -- no captures on this device: the clean picture stays for a moment, the player presses the device's own keys
                task.wait(4) finish("ЗДЕСЬ СНИМАЙТЕ КНОПКАМИ УСТРОЙСТВА:  «БЕЗ КНОПОК»  И СНИМОК ЭКРАНА") return
            end
            task.wait(12) finish(nil)
        end)
    end
    return P
end
return Photo
