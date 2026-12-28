local Venues={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local chalk,ink,gold=0xE9E0CE,0x1D2831,0xD4A66B
local function lettering(G,p,name,color)
    local text=G.sign(p,name,color or chalk,nil,math.floor(142*p.Size.X/p.Size.Y))
    text.Parent.LightInfluence=.26 text.Parent.MaxDistance=280
    return text
end
function Venues.front(G,parent,s,w,d,color)
    local function b(x,y,z,a,h,l,c,mat,alpha)
        return G.part(parent,s.frame*C(x,y,z),V(a,h,l),c,mat or M.Concrete,nil,alpha)
    end
    b(0,7.5,(d+35)/2,w,15,d-35,color)
    for _,side in ipairs({-1,1}) do
        b(side*(w+48)/4,7.5,17.5,(w-48)/2,15,35,color)
        b(side*23.6,7.5,17.5,.8,15,35,ink,M.Metal)
        b(side*14,5.6,0,20,10.8,.4,0x6B8890,M.Glass,.62)
        b(side*14,1.1,-.28,20,2,.75,s.tint,M.Metal)
        for k=0,3 do b(side*(4+k*6.5),6,-.36,.34,12,.54,ink,M.Metal) end
        b(side*3.93,6,-.37,.11,11,.16,0xFFE2A6,M.Neon)
        b(side*(w+48)/4,7,-.11,(w-54)/2,10,.37,0x385263,M.Glass,.13)
    end
    b(0,12.8,-1.7,51,3.8,4.7,s.tint,M.Metal)
    b(0,10.85,-3.87,49,.16,.41,0xFFD8A4,M.Neon)
    lettering(G,b(0,12.8,-4.13,39,3.4,.18,s.tint,M.Metal),s.label.."    /    OPEN")
    for _,side in ipairs({-1,1}) do
        local center=side*(w+48)/4
        local width=(w-48)*.5
        b(center,2,-.33,width,3,.8,color,M.Marble)
        b(center,12.6,-.65,width,1.5,1.7,ink,M.Metal)
        for k=0,4 do
            b(side*(24+k*width/4),7.4,-.54,k%2==0 and 1.15 or .39,14,1.03,k%2==0 and color or gold,M.Metal)
        end
        b(side*24,7,-.9,2,14,2,color,M.Marble)
        b(side*24,2.4,-1.34,2.5,4.7,2.4,ink,M.Metal)
        b(side*24,11.67,-1.85,2.4,.28,2.3,gold,M.Metal)
        b(side*18,1.5,-2.16,8,2.8,3.8,ink,M.Concrete)
        b(side*18,3.38,-2.13,7.35,1.2,3.2,0x526847,M.Grass)
        b(side*9.5,7.24,-.41,7.1,3.83,.23,ink,M.Metal)
        lettering(G,b(side*9.5,7.24,-.6,6.6,3.39,.17,s.tint,M.Metal),side==-1 and s.name or "OPEN")
    end
    b(0,14.73,-3.96,51.25,.25,.58,gold,M.Metal)
    for _,side in ipairs({-1,1}) do
        for i=0,3 do b(side*(20.2+i*1.14),12.78,-4.13,.37,2.4,.28,gold,M.Metal) end
        b(side*4.25,5.51,-.69,.55,10.8,.74,ink,M.Metal)
        b(side*4.25,5.58,-1.13,.18,9.78,.13,0xFFDC97,M.Neon)
        b(side*22.87,8.5,-1.4,.73,3.8,.87,0xFFE2A4,M.Neon)
        b(side*22.87,10.43,-1.4,1.04,.26,1.14,ink,M.Metal)
        b(side*22.87,6.53,-1.4,1.04,.26,1.14,ink,M.Metal)
    end
    local blade=b(25.7,12,-4.58,1.05,6.9,7.2,s.tint,M.Metal)
    for _,face in ipairs({Enum.NormalId.Left,Enum.NormalId.Right}) do
        G.sign(blade,s.name:sub(1,1),chalk,face,150)
    end
    if s.kind=="fuel" then
        b(0,14.4,-4.9,48,.75,8.6,s.tint,M.Metal)
        for side=-1,1,2 do
            b(side*16,7,-8,1.2,14,1.2,ink,M.Metal)
            b(side*16,3,-5.6,4,6,2,s.tint,M.Metal)
            lettering(G,b(side*16,4,-6.7,3,1.3,.24,ink,M.Metal),"95   98")
            b(side*16,13.9,-5.6,9,.23,1,0xFFF1C8,M.Neon)
        end
    end
end
local function interior(G,Peds,folder,s)
    local m=G.group(folder,"Open_"..s.name)
    local function b(x,y,z,w,h,d,c,mat,alpha)
        return G.part(m,s.frame*C(x,y,z),V(w,h,d),c,mat or M.SmoothPlastic,nil,alpha)
    end
    local house=s.kind=="credit" or s.kind=="trust" -- R74: a bank branch
    local gem=s.kind=="gems" or house
    local food=s.kind=="burger" or s.kind=="coffee" or s.kind=="bakery"
    local cool=s.kind=="pharmacy"
    local trim=gem and gold or food and 0x996543 or s.tint
    local floor=gem and 0x736D68 or cool and 0xCBD9DA or 0xB9AA98
    b(0,.15,17.5,47,.39,35,floor,food and M.WoodPlanks or M.Marble)
    b(0,14.7,17,47,.5,35,gem and ink or chalk)
    b(0,7.5,34.4,47,14,.62,s.tint,M.Concrete)
    for i=-6,6 do b(i*3.45,7.5,33.95,.36,13,.44,trim,M.Wood) end
    lettering(G,b(0,house and 12.2 or 10,33.25,28,house and 3 or 4,.86,ink),s.name,gold)
    local goods=gem and {gold,0xBBD8F4,0xD9C6D9} or cool and {chalk,0x83BAB1,0x629FB5} or
        food and {0xCA884C,0xF2CB8D,0x966040} or {0xCF5443,0xDDB747,0x91AC6C,0x5886A3}
    for _,side in ipairs({-1,1}) do
        local px=side*31
        if G.quality>=2 then
            b(px,.51,-8.4,6.4,1.48,5.7,ink,M.Concrete)
            G.tree(m,s.frame*C(px,1.2,-8.4),20+s.id%4,40+s.id+side,G.quality)
            b(px,10.5,-1.55,11.8,.61,3.18,trim,M.Metal)
            b(px,10.08,-2.16,10.72,.16,1.12,0xFFEDC4,M.Neon)
            b(px,4.14,-1.21,11.57,1.4,2.31,ink,M.Marble)
            for i=-2,2 do
                local h=1.84+.47*((i+s.id)%3)
                b(px+1.91*i,4.76+h/2,-1.12,1.64,h,1.46,goods[(s.id+i)%#goods+1],gem and M.Metal or M.SmoothPlastic)
            end
            b(px,7.44,-2.64,11.8,5.73,.19,0x7994A5,M.Glass,.82)
        end
        if food then
            for i=1,5 do
                G.part(m,s.frame*C(side*(5+i*3.23),10.02,-1.5)*A(-.28,0,0),V(3.2,.34,4.3),i%2==1 and chalk or s.tint,M.Fabric)
            end
        elseif cool then
            b(side*17,7.31,-.61,4,1.26,.62,0xBEFFDE,M.Neon)
            b(side*17,7.31,-.61,1.26,4,.65,0xBEFFDE,M.Neon)
        end
        local x=side*20
        if house then
            -- deposit boxes behind a stone parapet, a bench, brass posts with a rope to the counter
            b(x,4.5,16,5.8,8.5,24,0xD8CDB9,M.Marble)
            b(x-side*2.95,.9,16,.3,1.8,24.2,ink,M.Marble) b(x-side*2.98,8.62,16,.5,.3,24.2,gold,M.Metal)
            local rows=G.quality>=3 and 3 or 2
            for i=1,G.quality>=2 and 8 or 4 do for k=1,rows do
                local w=22/(G.quality>=2 and 8 or 4)
                b(x-side*2.98,1.9+(k-.5)*6.4/rows,4.9+(i-.5)*w,.16,6.4/rows-.22,w-.22,(i+k)%2==0 and 0x8C9298 or 0x7B8187,M.Metal)
                b(x-side*3.1,1.9+(k-.5)*6.4/rows,4.9+(i-.5)*w+w*.28,.14,.34,.34,gold,M.Metal)
            end end
            for i=0,2 do
                b(side*5.4,1.75,8+i*5.2,.26,2.9,.26,gold,M.Metal) b(side*5.4,.42,8+i*5.2,1.1,.16,1.1,gold,M.Metal)
                if i<2 then b(side*5.4,2.75,10.6+i*5.2,.17,.17,5.1,0x7A1F2B,M.Fabric) end
            end
            b(side*11.5,1.35,31.2,4.4,.5,2.2,s.tint,M.Fabric) b(side*11.5,.7,31.2,4,.9,1.8,ink,M.Metal)
        else
        b(x,4.5,16,5.8,8.5,24,ink,M.Metal)
        for tier=1,3 do
            local y=.6+tier*2.15
            b(x-side*2.8,y-1.42,16,2.4,.22,23,trim,M.Wood)
            b(x-side*3.9,y-.94,16,.07,.07,21,0xFFE3B9,M.Neon)
            local n=G.quality>=3 and 10 or 5
            for j=1,n do
                local z=5+(j-.5)*22/n
                local tint=goods[(j+tier+s.id)%#goods+1]
                b(x-side*3.33,y-.66,z,1.1,1.29,17/n,tint,gem and M.Metal or M.SmoothPlastic)
                if G.quality>=3 then b(x-side*3.91,y-.64,z,.08,.28,14/n,chalk) end
            end
        end
        if not food then
            for j=1,3 do
                b(x-side*4.04,4.44,8*j, .12,7.8,7.5,0x77B7CA,M.Glass,.77)
                b(x-side*4.17,4.5,8*j-3.15,.22,2.43,.22,gold,M.Metal)
            end
        else
            for j=1,2 do
                local px,pz=side*12,6+9*j
                b(px,1.68,pz,.62,3,.62,ink,M.Metal)
                b(px,3.14,pz,5,.31,4,trim,M.Wood)
                b(px,3.9,pz,.79,1.19,.79,chalk)
                b(px,1.18,pz-3,3,1.82,2,s.tint,M.Fabric)
            end
            local menu=b(13*side,6,33,12,4,.25,ink)
            lettering(G,menu,side==1 and "HOUSE SPECIAL   8" or "TODAY   /   06–22")
        end
        end
        local light=b(side*10,14.19,16,1,.17,26,0xFFF2D4,M.Neon)
        if G.quality>=2 or side==1 then
            local l=Instance.new("PointLight") l.Range=31 l.Brightness=1.45
            l.Color=G.color(cool and 0xEAF5FF or 0xFFE2BB) l.Parent=light
        end
    end
    b(0,2.03,24,21,3.6,4,s.tint,gem and M.Glass or M.Wood)
    b(0,3.96,24,21.5,.33,4.5,trim,M.Marble)
    b(0,3.49,21.94,20.8,.13,.2,0xFFDEAB,M.Neon)
    if house then
        -- glass in front of the cashier with an opening for him, and the round door of the strong room behind
        for _,side in ipairs({-1,1}) do
            b(side*6.6,6.5,23,8.2,4.7,.18,0x9FBFCB,M.Glass,.72) b(side*2.4,6.4,23,.22,5,.34,gold,M.Metal) b(side*10.7,6.4,23,.22,5,.34,gold,M.Metal)
        end
        b(0,9,23,21.6,.34,.5,gold,M.Metal)
        for i,q in ipairs({{8.4,.7,0x5B636A},{7.2,1.1,0x9BA2A8},{5.2,1.4,0x7D858B},{1.5,1.9,gold}}) do
            G.part(m,s.frame*C(0,5.4,33.4-q[2]/2)*A(0,math.pi/2,0),V(q[2],q[1],q[1]),q[3],M.Metal,Enum.PartType.Cylinder)
        end
        for i=0,3 do G.part(m,s.frame*C(0,5.4,31.35)*A(0,0,i*math.pi/4),V(4.6,.26,.26),gold,M.Metal) end
    elseif gem then
        for _,side in ipairs({-1,1}) do
            b(6*side,4.89,24,6,1.54,3,0xB2CCDC,M.Glass,.74)
            for i=-1,1 do
                G.part(m,s.frame*C(6*side+i*1.65,4.65,24)*A(.14,.66,.68),V(.7,.82,.71),goods[i+2],M.Metal)
            end
        end
    end
    b(0,.89,21.94,21,1,.29,ink,M.Metal)
    b(0,3.93,24,21.55,.14,4.64,gold,M.Metal)
    b(0,1.91,21.75,5.7,1.82,.22,ink)
    lettering(G,b(0,1.92,21.57,5.3,1.59,.18,ink),s.name,gold)
    for _,side in ipairs({-1,1}) do
        local x=side*9.25
        b(x,4.2,31.7,6.2,6.83,1.67,ink,M.Metal)
        for k=1,3 do
            b(x,1.7*k,30.73,6.1,.21,1.8,gold,M.Metal)
            for n=-1,1 do
                b(x+n*1.63,1.7*k+.66,30.63,1.32,1.18,1.13,goods[(s.id+n+k)%#goods+1])
            end
        end
        if G.quality>=3 then
            for k=1,9 do b(side*(2.5+.84*k),2.39,21.91,.24,1.91,.25,trim,M.Wood) end
        end
        local lightX=side*6.82
        b(lightX,12.7,21,.11,4,.11,ink,M.Metal)
        b(lightX,10.75,21,2.31,.86,1.72,gold,M.Metal)
        b(lightX,10.26,21,2,.16,1.37,0xFFEAC1,M.Neon)
        if not gem then
            local x0=side*7.1
            b(x0,4.47,23.5,4,.61,2.51,ink,M.Metal)
            for j=1,4 do
                local x1=x0-2.36+j*.94
                b(x1,5.25,23.5,.75,.98,1.1,goods[(j+s.id)%#goods+1])
                b(x1,5.79,23.5,.79,.16,1.14,chalk)
            end
        end
    end
    b(-2.95,4.46,23.5,3.3,.63,2.3,ink,M.Metal)
    b(-2.95,5.27,23.2,2.73,1.14,.36,ink)
    local screen=lettering(G,b(-2.95,5.27,22.98,2.38,.83,.11,ink),"OPEN",0x95DEB4)
    local notes={}
    for i=1,4 do
        local p=b(2.94,4.15+i*.14,23.5,1.35,.15,.86,0x7EA37C)
        p.Transparency=1 notes[i]=p
    end
    local doors={}
    for _,side in ipairs({-1,1}) do
        local pane=b(2*side,5.6,-.08,4,10.6,.24,0x51707C,M.Glass,.58)
        local trimPart=b(side*.18,5.5,-.32,.19,10.76,.25,gold,M.Metal)
        doors[#doors+1]={pane,trimPart,side}
    end
    local alarm=Instance.new("Sound")
    alarm.SoundId="rbxasset://sounds/electronicpingshort.wav" alarm.Volume=.55
    alarm.RollOffMaxDistance=68 alarm.PlaybackSpeed=1.34 alarm.Looped=true alarm.Parent=screen.Parent.Parent
    local customers={}
    local slide=0
    local shop={model=m,quality=G.quality}
    function shop.draw(point,dt,elapsed,waitTime,panic)
        if elapsed>=0 and not alarm.IsPlaying then alarm:Play() elseif elapsed<0 then alarm:Stop() end
        local t=workspace:GetServerTimeNow()
        for i=1,(G.quality<3 and 1 or 2) do
            local sign=i==1 and -1 or 1
            local a=customers[i]
            if not a and not panic then
                local start=V(8*sign,.38,10+i*3)
                local actor=Peds.actor(m,s.id+i,s.frame*C(start)*A(0,-sign*math.pi/2,0),"idle")
                if actor then customers[i]={m=actor,start=start} end
            elseif a and a.m.Parent and (a.since or panic) then
                if not a.since then a.since=t Peds.pose(a.m,"run") end
                local d=math.max(0,(t-a.since-(i-1)*.27)*17)
                local pos=d<12 and a.start:Lerp(V(sign*1.25,.38,6),d/12) or V(sign*1.25,.38,18-d)
                if d>=38 then a.m:Destroy() customers[i]=nil
                else
                    local dir=d<12 and V(-sign,0,-1) or V(0,0,-1)
                    a.m:PivotTo(s.frame*CFrame.lookAt(pos,pos+dir)*C(0,a.m:GetAttribute("Lift"),0))
                end
            elseif a and not a.m.Parent then customers[i]=nil end
        end
        for i,p in ipairs(notes) do p.Transparency=elapsed>.4+i*1.1 and 0 or 1 end
        local msg=waitTime>0 and string.format("%d:%02d",math.floor(waitTime/60),waitTime%60) or elapsed>=0 and "ALARM" or "OPEN"
        if screen.Text~=msg then screen.Text=msg end
        local open=panic or (Peds.door and Peds.door(s.id,os.clock())) or math.abs(point.Z)<11 and math.abs(point.X)<8
        slide=math.clamp(slide+(open and 1 or -1)*dt*3,0,1)
        for _,a in ipairs(doors) do
            a[1].CFrame=s.frame*C(a[3]*(2+slide*4),5.6,-.08)
            a[2].CFrame=s.frame*C(a[3]*(.18+slide*4),5.5,-.32)
        end
    end
    return shop
end
Venues.interior=interior
function Venues.connect(G,R,player,folder,store,ui)
    local Peds=require(store:WaitForChild("Peds"))
    local user=game:GetService("UserInputService")
    local remote
    local gui=Instance.new("ScreenGui")
    gui.Name="MidtownShops" gui.ResetOnSpawn=false gui.DisplayOrder=26 gui.Parent=player:WaitForChild("PlayerGui")
    local function caption(class,y,w,h)
        local b=Instance.new(class)
        b.AnchorPoint=Vector2.new(.5,0) b.Size=UDim2.fromOffset(w,h) b.Position=UDim2.new(.5,0,0,y)
        b.BackgroundColor3=G.color(0x162331) b.BackgroundTransparency=.11 b.BorderSizePixel=0
        b.TextColor3=G.color(0xFFF4E4) b.Font=Enum.Font.GothamBold b.TextSize=14 b.Text=""
        b.Visible=false b.Parent=gui
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,9)
        return b
    end
    local info=caption("TextLabel",83,272,32) G.shopLine=info -- R122: Display puts its own line below this one
    local gauge=Instance.new("Frame")
    gauge.AnchorPoint=Vector2.new(0,1) gauge.Position=UDim2.fromScale(0,1)
    gauge.BorderSizePixel=0 gauge.BackgroundColor3=G.color(0xFFB05D) gauge.Parent=info
    local loaded,registers={},nil
    local notice,expiry="",0
    local function show(text,seconds) notice=text expiry=os.clock()+seconds end
    task.spawn(function()
        remote=store:WaitForChild("ShopVisit")
        remote.OnClientEvent:Connect(function(event,amount)
            -- the sum and the way out are shown by module Arms
        end)
        registers=workspace:WaitForChild("MidtownRegisters")
        for _,s in ipairs(R.stores) do
            local counter=registers:WaitForChild("Till"..s.id)
            counter:WaitForChild("Robbery").Enabled=false
        end
    end)
    local elapsed,viewAt=0,0
    return function(v,dt,driving)
        local external=player:GetAttribute("OnFoot")==true
        elapsed+=dt
        if elapsed<.045 then return false end
        dt=elapsed elapsed=0
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local eye=external and root and root.Position or V(v.x,v.y,v.z)
        local t=workspace:GetServerTimeNow()
        if (external or (player:GetAttribute("Wanted") or 0)>0) and t>viewAt then
            local view=store:FindFirstChild("PatrolView")
            if view and workspace.CurrentCamera then view:FireServer(workspace.CurrentCamera.CFrame.LookVector) end
            viewAt=t+.25
        end
        local gun=player.Character and player.Character:FindFirstChildWhichIsA("Tool")
        local pistol=R.holdUp(gun,true)
        local status,amount=nil,0
        for i,s in ipairs(R.stores) do
            local rel=s.frame:PointToObjectSpace(eye)
            local shop=loaded[i]
            local till=registers and registers:FindFirstChild("Till"..i)
            local prompt=till and till:FindFirstChild("Robbery")
            local open=rel.Magnitude<=120 and (driving or external)
            if shop and (not open or (shop.quality~=G.quality)) then shop.model:Destroy() loaded[i]=nil shop=nil end
            if open and not shop then shop=interior(G,Peds,folder,s) loaded[i]=shop end
            local started=till and till:GetAttribute("Started") or 0
            local actor=till and till:GetAttribute("Robber") or 0
            local delayTime=math.max(0,math.ceil((till and till:GetAttribute("NextOpen") or 0)-t))
            local untilTime=till and till:GetAttribute("PanicUntil") or 0
            if untilTime>t and rel.Magnitude<235 then Peds.panic(i,s.frame.Position,untilTime) end
            local staffed=till and till:GetAttribute("Staff")==true
            local allowed=pistol and staffed==true and open and (external) and delayTime==0 and (actor==0 or actor==player.UserId)
            if prompt and prompt.Enabled~=allowed then prompt.Enabled=allowed end
            if open then
                local timer=started>0 and t-started or -1
                shop.draw(rel,dt,timer,delayTime,untilTime>t)
                if not external and math.abs(rel.X)<52 and rel.Z<=0 and rel.Z> -80 and math.abs(v.speed)<4 then
                    status=user.TouchEnabled and "Выйди из машины и войди в магазин" or "H   •   Выйти и пройти к кассе"
                end
                if external and rel.Magnitude<40 then
                    if delayTime>0 then status=string.format("Касса закрыта   •   %d:%02d",math.floor(delayTime/60),delayTime%60)
                    elseif not staffed then status="Касса без обслуживания"
                    elseif not pistol and rel.Z>5 then status="Нужно заряженное оружие"
                    elseif actor~=0 and actor~=player.UserId then status="Касса занята" end -- one's own robbery is shown by module Arms
                end
            end
        end
        local bank=workspace:FindFirstChild("TideBank")
        local rel=R.bank.frame:PointToObjectSpace(eye)
        if bank and rel.Magnitude<108 and (external or driving) then
            local untilTime=bank:GetAttribute("PanicUntil") or 0
            if untilTime>t then Peds.panic(0,R.bank.frame.Position,untilTime) end
            local left=math.ceil((bank:GetAttribute("NextOpen") or 0)-t)
            if math.abs(rel.X)<36 and rel.Z>0 and rel.Z<81 and external then
                if left>0 then status=string.format("TIDE   •   %02d:%02d",math.floor(left/60),left%60)
                elseif (bank:GetAttribute("Stage") or 0)>0 then status=bank:GetAttribute("User")~=player.UserId and "Идёт ограбление" or nil
                elseif player:GetAttribute("Heist") and string.find(player:GetAttribute("Heist"),'"stage"',1,true) then status=nil else status="TIDE BANK берут вдвоём. Тень ждёт на чёрном рынке" end
            end
        end
        if os.clock()<expiry and amount==0 then status=notice end
        info.Visible=(driving or external) and status~=nil and not (external and G.arms and G.arms.goal.frame.Visible) -- one line at a time
        if info.Text~=(status or "") then -- the plate is as wide as its line
            info.Text=status or ""
            local vp=math.max(260,workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 800)
            info.Size=UDim2.fromOffset(math.clamp((utf8.len(info.Text) or 0)*8.6+34,200,vp-24),32) info.TextScaled=info.Size.X.Offset>=vp-25
        end
        local screen_=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize info.Position=UDim2.new(.5,0,0,screen_ and (screen_.Y>screen_.X*1.15 and 178 or screen_.Y>600 and 112) or 83) -- upright: under the map
        gauge.Size=UDim2.new(amount,0,0,3)
        return false
    end
end
return Venues
