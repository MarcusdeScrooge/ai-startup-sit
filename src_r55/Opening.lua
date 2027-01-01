-- R55 (Claude, look): the first picture of the game. Manhattan at dusk, drawn with plain frames (nothing to download);
-- the windows light up as the city is built, so the skyline itself is the progress bar. No technical texts.
-- R174: over it pictures of the game itself (photographs of its owner), slowly moving, as soon as they have come. This module stands in ReplicatedFirst
-- as well (.github/build-place.luau): the script First shows it in the first second, the game takes it over, and at the end the camera comes down from the sky.
local Opening={}
Opening.PICTURES={87780064181740,95648116018842,100366409984843,117821372146647,125802703969484}
Opening.TIPS={"Сумки с добычей складывайте в багажник: помещается восемь","Круглый радар слева открывает карту всего города","На остров CAYO SOLARA летают джеты из аэропорта LIBERTY FIELD","Фура стоит без водителя? Вскройте замок и зайдите в кузов","На крышах у Центрального парка натянуты тросы: по ним можно съехать","Награда за день, задания и друзья живут в телефоне","Дом у Центрального парка можно купить вместе с гаражом на четыре машины"}
function Opening.new(G,player)
    local gui=Instance.new("ScreenGui") gui.Name="NYDOpening" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=300 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    local root=Instance.new("CanvasGroup") root.Size=UDim2.fromScale(1,1) root.BorderSizePixel=0 root.BackgroundColor3=Color3.new(1,1,1) root.Parent=gui
    pcall(function() gui.ScreenInsets=Enum.ScreenInsets.None end) -- R135: on a phone with a notch the room behind showed at both sides
    local rgb=Color3.fromRGB
    local sky=Instance.new("UIGradient") sky.Rotation=90
    sky.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,rgb(18,24,48)),ColorSequenceKeypoint.new(.34,rgb(58,56,98)),ColorSequenceKeypoint.new(.58,rgb(164,98,104)),ColorSequenceKeypoint.new(.76,rgb(240,164,106)),ColorSequenceKeypoint.new(1,rgb(255,206,142))})
    -- R135: a gradient on the group colours everything in it: the title had the colour of the sky and could not be read
    local back=Instance.new("Frame") back.Size=UDim2.fromScale(1,1) back.BorderSizePixel=0 back.BackgroundColor3=Color3.new(1,1,1) back.ZIndex=0 back.Parent=root sky.Parent=back
    local function box(parent,x,y,w,h,color,z,round)
        local f=Instance.new("Frame") f.BorderSizePixel=0 f.Position=UDim2.fromScale(x,y) f.Size=UDim2.fromScale(w,h) f.BackgroundColor3=color f.ZIndex=z or 1
        if round then local c=Instance.new("UICorner") c.CornerRadius=UDim.new(1,0) c.Parent=f end
        f.Parent=parent return f
    end
    local sun=box(root,.655,.69,.13,.13,rgb(255,232,190),1,true) sun.AnchorPoint=Vector2.new(.5,.5) sun.SizeConstraint=Enum.SizeConstraint.RelativeYY
    local rnd=Random.new(1931)
    -- far towers in the haze, near towers in front of them; x, width, height as shares of the screen
    local far,near=rgb(142,92,108),rgb(24,22,38)
    local x=-.01
    while x<1.01 do local w=rnd:NextNumber(.018,.045) box(root,x,.86-rnd:NextNumber(.05,.2),w,.4,far,2) x+=w*rnd:NextNumber(.86,1.3) end
    local windows={}
    local function tower(x_,w,h,cols,rows)
        local f=box(root,x_,.9-h,w,h+.2,near,4)
        for r=1,rows do for c=1,cols do
            if rnd:NextNumber()<.72 then
                local p=box(f,(c-.72)/cols,(r-.55)/rows*(h/(h+.2)),.44/cols,.34/rows*(h/(h+.2)),rnd:NextNumber()<.8 and rgb(255,214,142) or rgb(206,226,255),5)
                p.BackgroundTransparency=1 windows[#windows+1]=p
            end
        end end
        return f
    end
    local plan={{-.01,.075,.2,4,6},{.06,.05,.31,3,9},{.118,.072,.17,4,5},{.2,.045,.27,3,8},{.25,.07,.36,4,10},{.33,.055,.2,3,6},{.468,.06,.24,3,7},{.535,.05,.33,3,9},{.59,.03,.15,2,4},{.735,.06,.25,3,7},{.8,.05,.39,3,11},{.856,.07,.22,4,6},{.93,.085,.3,4,8}}
    for _,t in ipairs(plan) do tower(table.unpack(t)) end
    -- the stepped tower with a needle in the middle
    tower(.39,.074,.33,4,9) box(root,.4,.9-.4,.054,.1,near,4) box(root,.411,.9-.45,.032,.07,near,4) box(root,.4255,.9-.53,.003,.1,near,4)
    box(root,.8245,.9-.47,.002,.1,near,4) box(root,.277,.9-.39,.016,.05,near,4)
    box(root,0,.895,1,.12,rgb(15,14,25),6)
    local function text(y,h,msg,font,size,alpha)
        local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.AnchorPoint=Vector2.new(.5,.5) t.Position=UDim2.fromScale(.5,y) t.Size=UDim2.fromScale(.9,h) t.Font=font t.Text=msg t.TextColor3=rgb(255,250,240) t.TextTransparency=alpha or 0 t.TextScaled=true t.ZIndex=8 t.Parent=root
        local k=Instance.new("UITextSizeConstraint") k.MaxTextSize=size k.MinTextSize=9 k.Parent=t
        return t
    end
    text(.235,.12,"NEW YORK: NO RULES",Enum.Font.GothamBlack,72)
    text(.325,.04,"М А Н Х Э Т Т Е Н",Enum.Font.GothamMedium,20,.18)
    local status=text(.975,.035,"СТРОИМ ГОРОД",Enum.Font.GothamMedium,15,.2)
    local rail=box(root,.5,.95,.22,.004,rgb(255,255,255),8) rail.AnchorPoint=Vector2.new(.5,.5) rail.BackgroundTransparency=.82
    local fill=box(rail,0,0,0,1,rgb(255,214,142),9)
    for i=#windows,2,-1 do local j=rnd:NextInteger(1,i) windows[i],windows[j]=windows[j],windows[i] end
    -- R174: the pictures: two holders that change places, each one drifting and growing a little; a shade below for the words
    local show=Instance.new("Frame") show.Size=UDim2.fromScale(1,1) show.BackgroundTransparency=1 show.BorderSizePixel=0 show.ClipsDescendants=true show.ZIndex=20 show.Parent=root
    local holders={} for i=1,2 do local p=Instance.new("ImageLabel") p.BackgroundTransparency=1 p.BorderSizePixel=0 p.AnchorPoint=Vector2.new(.5,.5) p.Position=UDim2.fromScale(.5,.5) p.ScaleType=Enum.ScaleType.Stretch p.ImageTransparency=1 p.ZIndex=20+i p.Parent=show holders[i]=p end
    local shade=Instance.new("Frame") shade.Size=UDim2.fromScale(1,.46) shade.Position=UDim2.fromScale(0,.54) shade.BorderSizePixel=0 shade.BackgroundColor3=rgb(6,8,14) shade.BackgroundTransparency=1 shade.ZIndex=24 shade.Parent=root
    local dusk=Instance.new("UIGradient") dusk.Rotation=90 dusk.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.6,.45),NumberSequenceKeypoint.new(1,.08)}) dusk.Parent=shade
    local function line(y,h,size,font,msg) local t=text(y,h,msg,font,size) t.AnchorPoint=Vector2.new(0,.5) t.Position=UDim2.fromScale(.045,y) t.Size=UDim2.fromScale(.88,h) t.TextXAlignment=Enum.TextXAlignment.Left t.ZIndex=30 t.TextTransparency=1 return t end
    local name=line(.8,.1,64,Enum.Font.GothamBlack,"NEW YORK: NO RULES") local tip=line(.872,.04,20,Enum.Font.GothamMedium,"") local word=line(.93,.03,14,Enum.Font.GothamMedium,status.Text)
    local track=box(root,.5,.962,.91,.005,rgb(255,255,255),30) track.AnchorPoint=Vector2.new(.5,.5) track.BackgroundTransparency=1 local run_=box(track,0,0,0,1,rgb(255,196,92),31) run_.BackgroundTransparency=1
    gui.Parent=player:WaitForChild("PlayerGui")
    local O={gui=gui,seen=0,born=os.clock()}
    function O.say(t) if not O.done then status.Text=t word.Text=t end end
    local provider=game:GetService("ContentProvider") local turn,front,since,ready=0,0,-99,{}
    local order={} for i,id in ipairs(Opening.PICTURES) do order[i]=id end for i=#order,3,-1 do local j=rnd:NextInteger(2,i) order[i],order[j]=order[j],order[i] end
    local tips={} do local r=Random.new() for i,t in ipairs(Opening.TIPS) do tips[i]=t end for i=#tips,2,-1 do local j=r:NextInteger(1,i) tips[i],tips[j]=tips[j],tips[i] end end
    task.spawn(function() for _,id in ipairs(order) do if O.done then return end local probe=Instance.new("ImageLabel") probe.Image="rbxassetid://"..string.format("%.0f",id) local good=false
        pcall(function() provider:PreloadAsync({probe},function(_,st) good=st==Enum.AssetFetchStatus.Success end) end) if good then ready[#ready+1]=probe.Image end end end)
    local STAY,FADE=5.2,1.1 local shown=0
    local frame=game:GetService("RunService").Heartbeat:Connect(function(dt)
        local now=os.clock() local age=now-since
        if #ready>0 and (front==0 or age>STAY and (#ready>1 or turn==0)) then front=front==1 and 2 or 1 turn+=1 O.seen=turn since=now age=0 local p=holders[front] p.Image=ready[(turn-1)%#ready+1] p.ZIndex=22 p.ImageTransparency=1 p:SetAttribute("Born",now) local q=holders[3-front] q.ZIndex=21 tip.Text=tips[(turn-1)%#tips+1] end
        if front==0 then return end
        local k=math.clamp(age/FADE,0,1) k=k*k*(3-2*k) holders[front].ImageTransparency=1-k if k>=1 then holders[3-front].ImageTransparency=1 end
        if shown<1 then shown=math.min(1,shown+dt/FADE) shade.BackgroundTransparency=1-shown name.TextTransparency=1-shown word.TextTransparency=1-shown*.7 track.BackgroundTransparency=1-shown*.2 run_.BackgroundTransparency=1-shown end
        tip.TextTransparency=1-math.clamp(age/.8,0,1)*.9
        local w,h=root.AbsoluteSize.X,root.AbsoluteSize.Y local base=math.max(h,w/1.5) -- the pictures are 3 : 2, the screen is always full
        for i,p in ipairs(holders) do if p.ImageTransparency<1 then local a=now-(p:GetAttribute("Born") or now) local z=1.03+a*.014 local side=i==1 and 1 or -1 p.Size=UDim2.fromOffset(base*1.5*z,base*z) p.Position=UDim2.new(.5,side*(a*.0016-.004)*w,.5,0) end end
    end)
    local lit,at,goal,from=0,0,0,0
    -- what is drawn runs after what is known, and never stands quite still
    local bar=game:GetService("RunService").Heartbeat:Connect(function(dt) at=math.min(goal>=1 and 1 or .985,math.max(at,at+(goal-at)*(1-math.exp(-dt*(goal>=1 and 14 or 3)))+(goal<1 and dt*.0035*(1-at) or 0))) fill.Size=UDim2.fromScale(at,1) run_.Size=UDim2.fromScale(at,1) end)
    local song=Instance.new("Sound") song.Name="Song" song.SoundId="rbxassetid://130290909802551" song.Volume=0 song.Looped=true song.Parent=gui -- the theme of the drive from the films (module Voice, AMB.ride)
    task.spawn(function() local t0=os.clock() while not song.IsLoaded and os.clock()-t0<20 and not O.done do task.wait(.1) end if not song.IsLoaded or O.done then return end
        pcall(function() song.PlaybackRegionsEnabled=true song.PlaybackRegion=NumberRange.new(331.5,363.5) song.LoopRegion=NumberRange.new(331.5,363.5) song.TimePosition=331.5 end) song:Play()
        while not O.done do song.Volume=math.min(.3,song.Volume+.02) task.wait(.1) end end)
    O.song=song
    function O.span(f) from=f end -- the part before the game's own scripts: the place itself is coming
    function O.early(f) goal=math.max(goal,math.clamp(f,0,1)*from) end
    function O.progress(f)
        if O.done then return end
        goal=math.max(goal,from+(1-from)*math.clamp(f,0,1)) local at=goal
        local n=math.floor(#windows*at)
        while lit<n do lit+=1 windows[lit].BackgroundTransparency=.08 end
        if f>=1 then
            O.done=true
            task.spawn(function()
                local loud=song.Volume task.wait(.25) bar:Disconnect() fill.Size=UDim2.fromScale(1,1) run_.Size=UDim2.fromScale(1,1)
                local t0=os.clock()
                repeat local k=math.clamp((os.clock()-t0)/.8,0,1) root.GroupTransparency=k*k*(3-2*k) song.Volume=loud*(1-k) task.wait() until k>=1
                frame:Disconnect() gui:Destroy() if O.G and O.G.opening==O then O.G.opening=nil end if G.opening==O then G.opening=nil end
            end)
        end
    end
    return O
end
-- R174: the last thing of loading: from high above the city down to the place where he stands. The camera of the game goes on working under it: before its turn
-- it gets its own picture back, after its turn ours is laid over it, and at the end both are the same.
function Opening.dive(len,indoor,after)
    local run=game:GetService("RunService") local t0,own=os.clock(),nil len=len or 2.7 local P=Enum.RenderPriority.Camera.Value
    local D={on=true} local function stop() if not D.on then return end D.on=false run:UnbindFromRenderStep("NYDDiveA") run:UnbindFromRenderStep("NYDDiveB") if own then workspace.CurrentCamera.CFrame=own end if after then after() end end D.stop=stop
    function D.at(n,u) -- n: the camera of the game, u: 0 above the city ... 1 there
        local e=u*u*u*(u*(u*6-15)+10) local back=n.LookVector*Vector3.new(1,0,1) back=back.Magnitude>.05 and back.Unit or Vector3.new(0,0,-1)
        local r=1-e local p=n.Position-back*(250*r^3.2)+Vector3.new(0,390*r^1.7,0) local look=CFrame.lookAt(p,n.Position+back*(12+120*r)) return look:Lerp(n.Rotation+p,math.clamp((e-.55)/.45,0,1)^1.6)
    end
    run:BindToRenderStep("NYDDiveA",P-2,function() if own then workspace.CurrentCamera.CFrame=own end end)
    run:BindToRenderStep("NYDDiveB",P+12,function() local c=workspace.CurrentCamera own=c.CFrame local u=(os.clock()-t0)/len if u>=(indoor and .8 or 1) then stop() return end local cf=D.at(own,u) c.CFrame=cf end)
    return D
end
-- R135: what the player will see first is fetched before he is let in: the shapes and pictures around the given places, nearest first.
-- Never longer than cap seconds: on a slow line the rest comes while he plays. said(share) is called as it goes.
function Opening.warm(places,reach,cap,said,more) -- more: models from the shelf that he will meet at once (R174: the cars of the street, his own car, his weapons), fetched after what stands around him
    local t0=os.clock() local found,seen={},{}
    local function add(p,key,d) if key~="" and key~="|" then local o=seen[key] if not o then o={p=p,d=d} seen[key]=o found[#found+1]=o elseif d<o.d then o.p,o.d=p,d end end end
    local n=0
    for _,p in ipairs(workspace:GetDescendants()) do
        n+=1 if n%4000==0 then task.wait() if os.clock()-t0>cap*.4 then break end end
        if p:IsA("MeshPart") and p.Transparency<1 then
            local d=1e9 for i,at in ipairs(places) do d=math.min(d,(p.Position-at).Magnitude-p.Size.Magnitude*.5+(i-1)*60) end
            if d<reach then add(p,p.MeshId.."|"..p.TextureID,d) end -- its SurfaceAppearance comes with it
        elseif p:IsA("Decal") and p.Transparency<1 then
            local h=p.Parent if h and h:IsA("BasePart") then local d=1e9 for _,at in ipairs(places) do d=math.min(d,(h.Position-at).Magnitude) end if d<reach*.7 then add(p,p.Texture,d) end end
        end
    end
    table.sort(found,function(a,b) return a.d<b.d end)
    while #found>420 do table.remove(found) end
    for i,m in ipairs(more or {}) do for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") then local key=p.MeshId.."|"..p.TextureID if not seen[key] and #found<1100 then local o={p=p,d=1e6+i} seen[key]=o found[#found+1]=o end end end end
    local total,done,turn,open=#found,0,0,0 local provider=game:GetService("ContentProvider")
    for _=1,6 do open+=1 task.spawn(function()
        while turn<total and os.clock()-t0<cap do
            local list={} for _=1,6 do turn+=1 if found[turn] then list[#list+1]=found[turn].p end end
            pcall(function() provider:PreloadAsync(list) end) done+=#list
        end
        open-=1
    end) end
    while open>0 and os.clock()-t0<cap do if said then said(total>0 and done/total or 1) end task.wait(.1) end
    if said then said(1) end
    return done,total,os.clock()-t0
end
return Opening
