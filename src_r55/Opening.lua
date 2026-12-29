-- R55 (Claude, look): the first picture of the game. Manhattan at dusk, drawn with plain frames (nothing to download);
-- the windows light up as the city is built, so the skyline itself is the progress bar. No technical texts.
local Opening={}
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
    gui.Parent=player:WaitForChild("PlayerGui")
    local O={gui=gui}
    function O.say(t) if not O.done then status.Text=t end end
    local lit,at=0,0
    function O.progress(f)
        if O.done then return end
        at=math.max(at,math.clamp(f,0,1))
        fill.Size=UDim2.fromScale(at,1)
        local n=math.floor(#windows*at)
        while lit<n do lit+=1 windows[lit].BackgroundTransparency=.08 end
        if f>=1 then
            O.done=true
            task.spawn(function()
                task.wait(.35)
                local t0=os.clock()
                repeat local k=math.clamp((os.clock()-t0)/1.1,0,1) root.GroupTransparency=k*k*(3-2*k) task.wait() until k>=1
                gui:Destroy() if G.opening==O then G.opening=nil end
            end)
        end
    end
    return O
end
-- R135: what the player will see first is fetched before he is let in: the shapes and pictures around the given places, nearest first.
-- Never longer than cap seconds: on a slow line the rest comes while he plays. said(share) is called as it goes.
function Opening.warm(places,reach,cap,said)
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
