
-- ===== ALDERMONT MOTORS: car dealership (Claude R41) =====
-- Street front with a glass facade on the same block as Liberty Arms; inside, a bright showroom with every car you
-- can buy on turntables (the cars themselves are drawn by each client). Buy on the spot; owned cars drive out of
-- the front door straight onto the street.
do
    local M=Enum.Material
    local okM,Motors=pcall(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Motors")) end)
    local model=Instance.new("Model") model.Name="NYDShowroom" model.Parent=workspace
    local doorCF=CFrame.new(-10060,0,1127.4)
    local base=CFrame.new(-10060,420,1196)
    local curb=Vector3.new(-10060,0,1104)
    local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
    local function part(cf,size,color,mat,o)
        local p=Instance.new("Part")
        p.Anchored=true p.CanTouch=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
        p.Size=size p.CFrame=cf p.Color=color p.Material=mat or M.SmoothPlastic
        if o then
            if o.shape then p.Shape=o.shape end
            if o.alpha then p.Transparency=o.alpha end
            if o.ghost then p.CanCollide=false p.CanQuery=false end
            if o.refl then p.Reflectance=o.refl end
        end
        p.Parent=model
        return p
    end
    local function at(x,y,z) return base*CFrame.new(x,y,z) end
    local function sign(p,face,text,color,font)
        local g=Instance.new("SurfaceGui") g.Face=face g.LightInfluence=0 g.Brightness=2 g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=40
        local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.TextScaled=true
        t.Font=font or Enum.Font.GothamBlack t.Text=text t.TextColor3=color t.Parent=g
        g.Parent=p
        return t
    end
    local function prompt(p,action,object,dist)
        local pr=Instance.new("ProximityPrompt") pr.ActionText=action pr.ObjectText=object pr.HoldDuration=.35
        pr.MaxActivationDistance=dist or 8 pr.RequiresLineOfSight=false pr.Parent=p
        return pr
    end
    local function note(p,text) footRemote:FireClient(p,"note",text) end
    local function move(p,cf) local root=rootOf(p) if root and not root.Anchored then root.AssemblyLinearVelocity=Vector3.zero root.CFrame=cf end end
    -- Street front: tall glass, brushed steel frame, white light box and a warm neon script.
    local steel,ink,warm=rgb(176,182,190),rgb(18,20,26),rgb(255,214,150)
    part(doorCF*CFrame.new(0,8,-.2),Vector3.new(40,16,.5),rgb(150,190,215),M.Glass,{alpha=.35,refl=.25})
    for _,x in ipairs({-20,-10,0,10,20}) do part(doorCF*CFrame.new(x,8,-.5),Vector3.new(.6,16,.6),steel,M.Metal) end
    part(doorCF*CFrame.new(0,16.3,-.5),Vector3.new(41,.8,.8),steel,M.Metal)
    part(doorCF*CFrame.new(0,.15,-.5),Vector3.new(41,.3,.8),steel,M.Metal)
    local box=part(doorCF*CFrame.new(0,19,-.6),Vector3.new(30,4,.6),ink,M.Metal)
    sign(box,Enum.NormalId.Front,"ALDERMONT  MOTORS",rgb(255,255,255))
    local script=part(doorCF*CFrame.new(0,13.6,-.9),Vector3.new(16,2.2,.2),ink,M.Metal,{ghost=true,alpha=1})
    sign(script,Enum.NormalId.Front,"А В Т О С А Л О Н",warm,Enum.Font.GothamBold)
    local glow=Instance.new("PointLight") glow.Color=warm glow.Range=26 glow.Brightness=1.6 glow.Parent=box
    -- A teaser car stand behind the glass: a lit plinth visible from the street.
    local tease=part(doorCF*CFrame.new(-9,.4,5),Vector3.new(.8,13,13),rgb(235,237,240),M.Marble,{shape=Enum.PartType.Cylinder})
    tease.CFrame=doorCF*CFrame.new(-9,.4,5)*CFrame.Angles(0,0,math.pi/2)
    tease:SetAttribute("ShowCar",5) tease:SetAttribute("Teaser",true)
    local door=part(doorCF*CFrame.new(11,5,-.7),Vector3.new(7,10,.3),rgb(120,150,170),M.Glass,{alpha=.25})
    local ring=part(doorCF*CFrame.new(11,.08,-6)*CFrame.Angles(0,0,math.pi/2),Vector3.new(.15,6,6),warm,M.Neon,{shape=Enum.PartType.Cylinder,alpha=.35,ghost=true})
    local bb=Instance.new("BillboardGui") bb.Size=UDim2.fromOffset(230,52) bb.StudsOffset=Vector3.new(0,6,0) bb.MaxDistance=280 bb.AlwaysOnTop=true
    local bt=Instance.new("TextLabel") bt.Size=UDim2.fromScale(1,1) bt.BackgroundColor3=rgb(20,22,30) bt.BackgroundTransparency=.15
    bt.TextColor3=warm bt.Font=Enum.Font.GothamBlack bt.TextScaled=true bt.Text="🚗  АВТОСАЛОН" bt.Parent=bb
    local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(0,12) corner.Parent=bt
    bb.Parent=ring
    local enter=prompt(door,"Войти","ALDERMONT MOTORS  •  автосалон",9)
    -- Showroom 96 x 60, 17 high: white marble floor, light walls, glass ceiling panels, six turntables.
    local W,D,H=96,60,17
    part(at(0,-.5,0),Vector3.new(W,1,D),rgb(232,232,228),M.Marble,{refl=.08})
    part(at(0,H+.5,0),Vector3.new(W,1,D),rgb(245,245,245),M.SmoothPlastic)
    part(at(0,H/2,D/2+.5),Vector3.new(W,H,1),rgb(214,216,220),M.SmoothPlastic)
    part(at(0,H/2,-D/2-.5),Vector3.new(W,H,1),rgb(40,44,52),M.Glass,{alpha=.1,refl=.3})
    part(at(-W/2-.5,H/2,0),Vector3.new(1,H,D),rgb(226,228,232),M.SmoothPlastic)
    part(at(W/2+.5,H/2,0),Vector3.new(1,H,D),rgb(226,228,232),M.SmoothPlastic)
    local wall=part(at(0,11,D/2-.1),Vector3.new(60,4,.2),ink,M.Metal,{ghost=true})
    sign(wall,Enum.NormalId.Back,"ALDERMONT MOTORS  •  NEW YORK",rgb(30,32,38))
    for _,x in ipairs({-34,-12,12,34}) do
        local strip=part(at(x,H-.15,0),Vector3.new(2,.25,D-8),rgb(255,252,240),M.Neon,{ghost=true})
        local l=Instance.new("SurfaceLight") l.Face=Enum.NormalId.Bottom l.Range=24 l.Brightness=2.2 l.Color=rgb(255,250,236) l.Parent=strip
    end
    local inner=part(at(0,3.5,-D/2+2),Vector3.new(8,7,.4),rgb(90,100,110),M.Glass,{alpha=.6})
    local leave=prompt(inner,"Выйти на улицу","ALDERMONT MOTORS")
    -- Turntables with price boards. Motors order: owned or not, every car sold here.
    local stands={{-30,-8},{0,-8},{30,-8},{-30,16},{0,16},{30,16}}
    local list={}
    if okM and Motors then for i,s in ipairs(Motors) do if not s.hidden then list[#list+1]=i end end end
    for k,i in ipairs(list) do
        local pos=stands[k]
        if not pos then break end
        local s=Motors[i]
        local plinth=part(at(pos[1],.35,pos[2])*CFrame.Angles(0,0,math.pi/2),Vector3.new(.7,22,22),rgb(242,242,244),M.Marble,{shape=Enum.PartType.Cylinder,refl=.1})
        plinth:SetAttribute("ShowCar",i)
        local rim=part(at(pos[1],.12,pos[2])*CFrame.Angles(0,0,math.pi/2),Vector3.new(.25,23.2,23.2),rgb(255,214,150),M.Neon,{shape=Enum.PartType.Cylinder,ghost=true})
        local board=part(at(pos[1],2.2,pos[2]-12.6)*CFrame.Angles(-.35,0,0),Vector3.new(8,3,.3),ink,M.Metal)
        local price=s.price and s.price>0 and ("$"..tostring(s.price):reverse():gsub("(%d%d%d)","%1 "):reverse():gsub("^ ","")) or "БЕСПЛАТНО"
        sign(board,Enum.NormalId.Front,(s.title or s.name).." "..(s.series or "").."\n"..price,rgb(255,255,255),Enum.Font.GothamBold)
        local pr=prompt(board,"Купить или выехать",(s.title or s.name).." "..(s.series or ""),10)
        pr.Triggered:Connect(function(p)
            if not p:GetAttribute("Showroom") then return end
            local r=rootOf(p)
            if not r or (r.Position-board.Position).Magnitude>14 then return end
            local pr2=profile[p]
            if not pr2 then return end
            local owned=(PRICES[s.id] or 0)==0 or pr2.owned[s.id]
            if not owned then
                local res=Economy.buy(p,s.id)
                if res==true then note(p,"КУПЛЕНО: "..(s.title or s.name).." "..(s.series or "").."  •  ещё раз — выехать")
                elseif res=="cash" then note(p,"НЕ ХВАТАЕТ ДЕНЕГ: нужно "..price)
                else note(p,"ПОКУПКА НЕ УДАЛАСЬ") end
                return
            end
            p:SetAttribute("InStore",false) p:SetAttribute("Showroom",false)
            move(p,CFrame.new(curb+Vector3.new(-4,3.5,6)))
            footRemote:FireClient(p,"takecar",i,curb)
        end)
    end
    enter.Triggered:Connect(function(p)
        if not p:GetAttribute("OnFoot") then return end
        local root=rootOf(p)
        if not root or (root.Position-door.Position).Magnitude>14 then return end
        if stars(p)>0 then note(p,"С РОЗЫСКОМ НЕ ОБСЛУЖИВАЕМ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ") return end
        local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        if human then human:UnequipTools() end
        p:SetAttribute("InStore",true) p:SetAttribute("Showroom",true)
        move(p,at(0,3.5,-D/2+6)*CFrame.Angles(0,math.pi,0))
    end)
    leave.Triggered:Connect(function(p)
        if not p:GetAttribute("Showroom") then return end
        p:SetAttribute("InStore",false) p:SetAttribute("Showroom",false)
        move(p,doorCF*CFrame.new(11,3.5,-5))
    end)
end
