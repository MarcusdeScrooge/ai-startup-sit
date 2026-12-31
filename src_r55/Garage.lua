-- R116. EVERY CAR IN EVERY GARAGE. A home garage has two to eight places, a player has forty cars: the rest wait below, a car lift brings any of them up.
-- One menu for all garages (homes one walks into, the beach house, the car parks): the list of own cars, a turning picture, the places of this garage.
-- Which car stands where is kept in pr.life.bays[home]={["1"]=id,…}, the device gets it as the attribute Bays; places nobody chose are filled with the dearest cars.
local Garage={MOST=16}
local V,C=Vector3.new,CFrame.new
local floor,min,max,clamp,abs,ceil=math.floor,math.min,math.max,math.clamp,math.abs,math.ceil
local CLASS={{"all","ВСЕ"},{5,"ГИПЕР"},{2,"СУПЕРКАРЫ"},{1,"ГОРОД"},{3,"ЛЮКС"},{4,"СТАРЫЕ"},{"own","ОСОБЫЕ"}}
-- who stands where. saved: {["1"]=id}, n: places, list: indices of own cars, the dearest first. Every car has at most one place
function Garage.arrange(saved,n,list,Motors)
    local at,q,used={},{},{} for _,i in ipairs(list) do at[Motors[i].id]=i end
    for k=1,n do local i=at[saved and saved[tostring(k)] or ""] if i and not used[i] then q[k]=i used[i]=k end end
    local k=1 for _,i in ipairs(list) do if not used[i] then while q[k] do k+=1 end if k>n then break end q[k]=i used[i]=k end end
    return q,used
end
function Garage.clean(t,owns) -- what a device sends: up to sixteen places, own cars, each once
    if type(t)~="table" then return end local out,seen,n={},{},0
    for k,id in pairs(t) do local i=tonumber(k) n+=1 if n>Garage.MOST or not i or i%1~=0 or i<1 or i>Garage.MOST or type(id)~="string" or #id>32 or seen[id] or not owns(id) then return end seen[id]=true out[tostring(i)]=id end
    return out
end
-- c: G,R,player,street,Motors,palette,look(id),mods(id),garage() -> own cars,net(),Walk,freeze(on),chime(),veil(on,text),beach() -> its places
function Garage.client(c)
    local G,R,player,street,Motors=c.G,c.R,c.player,c.street,c.Motors local K={fresh={},wish={}} local Http=game:GetService("HttpService")
    local ink,panel,line,paper,dim,amber,mint,deep=0x0C1118,0x161D27,0x2B3645,0xF4F8FC,0x9DB0C2,0xFFAE54,0x7CF0A8,0x10161F local bold,heavy,plain=Enum.Font.GothamBold,Enum.Font.GothamBlack,Enum.Font.GothamMedium
    local left,mid,right=Enum.TextXAlignment.Left,Enum.TextXAlignment.Center,Enum.TextXAlignment.Right
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
    local function box(p,x,y,w,h,color,r,class) local f=Instance.new(class or "Frame") f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h) if color then f.BackgroundColor3=rgb(color) else f.BackgroundTransparency=1 end if r then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,r) u.Parent=f end f.Parent=p return f end
    local function text(p,x,y,w,h,msg,size,color,align,font) local t=box(p,x,y,w,h,nil,nil,"TextLabel") t.Text=msg t.TextSize=size t.TextColor3=rgb(color or paper) t.TextXAlignment=align or left t.Font=font or bold t.TextTruncate=Enum.TextTruncate.AtEnd return t end
    local function button(p,x,y,w,h,msg,size,bg,fg,fn,name) local b=box(p,x,y,w,h,bg,10,"TextButton") b.Text=msg b.TextSize=size b.TextColor3=rgb(fg) b.Font=heavy b.Selectable=false b.AutoButtonColor=true if name then b.Name=name end b.Activated:Connect(fn) return b end
    local function edge(q,color,t) local s=Instance.new("UIStroke") s.Color=rgb(color) s.Thickness=t s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=q return s end
    local flats={} for _,f in ipairs(R.flats) do flats[f.id]=f end
    local saved={} local function read() local ok,t=pcall(function() return Http:JSONDecode(player:GetAttribute("Bays") or "{}") end) saved=ok and type(t)=="table" and t or {} table.clear(K.wish) if K.on then K.draw() end end player:GetAttributeChangedSignal("Bays"):Connect(read) read()
    function K.of(home) return K.wish[home] or saved[home] end
    function K.arrange(home,n,list) return Garage.arrange(K.of(home),n,list or c.garage(),Motors) end
    local function title(m) return (m.title or m.name).." "..(m.series or "") end
    function K.put(home,n,k,id) -- the car comes to place k; whoever stood there goes to its old place or below
        local q=K.arrange(home,n) local t={} for i,m in pairs(q) do t[tostring(i)]=Motors[m].id end local was for i,x in pairs(t) do if x==id then was=i end end
        if was==tostring(k) then return false end local old=t[tostring(k)] t[tostring(k)]=id if was then t[was]=old K.fresh[home..was]=os.clock() end K.fresh[home..k]=os.clock() K.wish[home]=t c.net():FireServer("bays",home,t) return true
    end
    function K.rising(home,k) local t=K.fresh[home..k] return t~=nil and os.clock()-t<14 end -- a car that has just been called comes up from below
    -- where he stands: home, places, the nearest of them
    function K.here()
        if not player:GetAttribute("OnFoot") or street.menu and not K.on or player:GetAttribute("GuestVisit") then return end local ch=player.Character local root=ch and ch:FindFirstChild("HumanoidRootPart") if not root then return end local pos=root.Position
        local park=player:GetAttribute("InParking") if park and flats[park] then local best,bd for k=1,Garage.MOST do local d=(c.bay(flats[park],k).Position-pos).Magnitude if not bd or d<bd then best,bd=k,d end end return flats[park],Garage.MOST,best,"park" end
        local h=G.walkin and G.walkin.near(pos,170) if h and h.f.garage and c.Walk.garage(h.f,pos) and G.walkin.mine(h.f) then local best,bd local list=c.Walk.bays(h.f) for k,b in ipairs(list) do local d=(b.p-pos).Magnitude if not bd or d<bd then best,bd=k,d end end return h.f,#list,best or 1,"home" end
        local b=c.beach() if b and b.own and (b.at-pos).Magnitude<34 then local best,bd for k,p in ipairs(b.list) do local d=(p-pos).Magnitude if not bd or d<bd then best,bd=k,d end end return flats.beach,#b.list,best or 1,"beach" end
    end
    function K.offer() if K.on then return end local f=K.here() if f then return "🚗  МОИ МАШИНЫ  •  "..#c.garage(),function() K.open() end end end
    -- ===== the menu
    local gui,view,orbit
    local function show(p,x,y,w,h,i) -- the picture
        local m=Motors[i] local f=box(p,x,y,w,h,0x1A222D,14,"ViewportFrame") f.Name="Picture" f.Ambient=rgb(0xB9C2CC) f.LightColor=rgb(0xFFF3E0) f.LightDirection=V(-.5,-1,-.7) f.ClipsDescendants=true local g=Instance.new("UIGradient") g.Rotation=90 g.Color=ColorSequence.new(rgb(0xFFFFFF),rgb(0x6E7A88)) g.Parent=f
        local cam=Instance.new("Camera") cam.FieldOfView=28 cam.Parent=f f.CurrentCamera=cam local paint=c.look(m.id) local key=m.id..tostring(paint) orbit={f=f,cam=cam,w=w,h=h,a=orbit and orbit.key==key and orbit.a or -.75,key=key} local mine=orbit
        if K.car and K.carKey==key then K.car.Parent=f return end if K.car then K.car:Destroy() K.car=nil end
        task.spawn(function() local ok,car=pcall(function() return G.trafficModel3 and (G.trafficModel3(m.asset.."_v3",c.palette[paint] or 0xDDDDDD,false,c.mods(m.id)) or G.trafficModel3(m.asset.."_t3",c.palette[paint] or 0xDDDDDD,false)) end)
            if not ok or not car then if f.Parent then text(f,0,h/2-10,w,20,"Фото загружается…",13,dim,mid,plain) end return end if orbit~=mine or not f.Parent then car:Destroy() return end
            for _,q in ipairs(car:GetDescendants()) do if q:IsA("BasePart") and q.Size.Magnitude>30 or q:IsA("Light") or q:IsA("ParticleEmitter") then q:Destroy() end end car:PivotTo(C()) car.Parent=f K.car,K.carKey=car,key end)
    end
    function K.draw()
        if not K.on then return end local f,n=K.on.f,K.on.n if not gui then gui=Instance.new("ScreenGui") gui.Name="NYDGarage" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=58 gui.Parent=player:WaitForChild("PlayerGui") end
        local keep=view and view:FindFirstChild("Cars",true) keep=keep and K.listKey==K.class and keep.CanvasPosition or nil K.listKey=K.class if K.car then K.car.Parent=nil end if view then view:Destroy() end
        local vp=workspace.CurrentCamera.ViewportSize K.vp=vp local tall=vp.X<vp.Y*1.05 local W,H=tall and 400 or 960,tall and 760 or 520 local k=min((vp.X-12)/W,(vp.Y-(tall and 70 or 12))/H,1.4)
        view=box(gui,0,0,vp.X,vp.Y,0x05070A) view.BackgroundTransparency=.4 view.Active=true local p=box(view,(vp.X-W*k)/2,(vp.Y-H*k)/2+(tall and 24 or 0),W,H,ink,24) p.Name="Panel" local sc=Instance.new("UIScale") sc.Scale=k sc.Parent=p edge(p,0x3A4656,2)
        local list=c.garage() local q,used=K.arrange(f.id,n,list) K.place=clamp(K.place or 1,1,n)
        text(p,22,12,W-100,22,"МОИ МАШИНЫ  •  "..#list,18,paper,left,heavy) text(p,22,35,W-96,16,f.title..": "..n.." "..(n%10==1 and n~=11 and "МЕСТО" or n%10>1 and n%10<5 and (n<12 or n>14) and "МЕСТА" or "МЕСТ")..(tall and ", прочие внизу" or ", остальные поднимает лифт"),12,dim) button(p,W-62,10,48,40,"×",24,line,paper,function() K.close() end,"GarageClose")
        -- kinds
        local x=18 local kinds={} for _,g in ipairs(CLASS) do local m=0 for _,i in ipairs(list) do if K.fits(Motors[i],g[1]) then m+=1 end end if m>0 then kinds[#kinds+1]={g[1],g[2],m} end end local lw=tall and W-28 or 372 local cw=(lw-(#kinds-1)*5)/#kinds
        for _,g in ipairs(kinds) do local on=K.class==g[1] local b=button(p,x-4,60,cw,34,g[2],#kinds>5 and 9 or 10,on and amber or line,on and ink or paper,function() K.class=g[1] K.draw() end,"GarageKind_"..tostring(g[1])) b.TextTruncate=Enum.TextTruncate.AtEnd x+=cw+5 end
        local rows={} for _,i in ipairs(list) do if K.fits(Motors[i],K.class) then rows[#rows+1]=i end end local sel for _,i in ipairs(rows) do if i==K.pick then sel=i end end sel=sel or q[K.place] or rows[1] or list[1] K.pick=sel
        local ly,lh=102,tall and 214 or H-116 local s=box(p,14,ly,lw,lh,nil,nil,"ScrollingFrame") s.Name="Cars" s.ScrollBarThickness=4 s.ScrollBarImageColor3=rgb(dim) s.ScrollingDirection=Enum.ScrollingDirection.Y s.CanvasSize=UDim2.fromOffset(0,#rows*50)
        for j,i in ipairs(rows) do local m=Motors[i] local on=i==sel local b=button(s,0,(j-1)*50,lw-10,46,"",12,on and 0x33270F or panel,paper,function() K.pick=i K.draw() end,"GarageCar_"..m.id) if on then edge(b,amber,2) end
            local d=box(b,12,12,22,22,c.palette[c.look(m.id)] or 0xCCCCCC,11) edge(d,0xFFFFFF,1.5) text(b,44,5,lw-150,20,title(m),13,on and amber or paper,left,heavy) text(b,44,24,lw-150,16,m.top.." км/ч",11,dim,left,plain)
            local at=used[i] local t=box(b,lw-98,11,78,24,at and 0x1D3B2A or 0x1B2430,12) text(t,0,0,78,24,at and "МЕСТО "..at or "ВНИЗУ",10,at and mint or dim,mid,heavy) end
        if keep then s.CanvasPosition=keep end
        -- the chosen one
        local cx,cy,cw2=tall and 14 or lw+32,tall and ly+lh+10 or 60,tall and W-28 or W-lw-46 local ph=tall and (n>8 and 176 or 214) or 214 if sel then show(p,cx,cy,cw2,ph,sel) local m=Motors[sel] text(p,cx+12,cy+8,cw2-24,20,title(m),16,paper,left,heavy).ZIndex=3
            for j,z in ipairs({{"СКОРОСТЬ",m.top/470},{"РАЗГОН",m.accel/95},{"СЦЕПЛЕНИЕ",(m.grip-.7)/.7}}) do local w=(cw2-24)/3 local bx=cx+(j-1)*(w+12) text(p,bx,cy+ph+6,w,14,z[1],10,dim) box(p,bx,cy+ph+22,w,6,line,3) box(p,bx,cy+ph+22,max(6,w*clamp(z[2],.04,1)),6,amber,3) end
        end
        -- the places of this garage: touch one, the car comes there
        local by=cy+ph+38 text(p,cx,by,cw2,16,"КУДА ПОСТАВИТЬ",11,dim,left,heavy) local per=n>8 and 8 or max(n,tall and 4 or 5) if tall and n>5 then per=min(per,n>8 and 8 or 4) end local bw=(cw2-(per-1)*6)/per local bh=n>8 and 34 or 46
        for i=1,n do local r=floor((i-1)/per) local on=i==K.place local m=q[i] and Motors[q[i]] local b=button(p,cx+(i-1)%per*(bw+6),by+20+r*(bh+6),bw,bh,"",10,on and 0x33270F or panel,paper,function() K.place=i K.draw() end,"GaragePlace_"..i) if on then edge(b,amber,2) end
            if n>8 then text(b,0,0,bw,bh,tostring(i),13,m and q[i]==sel and mint or on and amber or paper,mid,heavy) if m then box(b,bw/2-8,bh-7,16,4,c.palette[c.look(m.id)] or 0xCCCCCC,2) end
            else text(b,0,3,bw,18,tostring(i),13,on and amber or dim,mid,heavy) local t=text(b,3,20,bw-6,22,m and (m.series or m.name) or "пусто",9,m and q[i]==sel and mint or paper,mid) t.TextWrapped=true end end
        local ey=H-62 local here=sel and used[sel]==K.place local w3=(cw2-16)/3
        if sel then local driving=not player:GetAttribute("NoCar") and player:GetAttribute("NYDOwnDriving")==Motors[sel].id
            button(p,cx,ey,w3*1.35,48,here and "СТОИТ ЗДЕСЬ" or "НА МЕСТО "..K.place,13,here and line or paper,here and dim or ink,function() if not here and K.put(f.id,n,K.place,Motors[sel].id) then c.chime() K.draw() end end,"GaragePut")
            button(p,cx+w3*1.35+8,ey,w3*.75,48,"ТЮНИНГ",11,line,paper,function() local id=Motors[sel].id K.close() c.veil(true,"СТУДИЯ") task.delay(4,function() c.veil(false) end) c.net():FireServer("tune",id) end,"GarageTune")
            button(p,cx+w3*2.1+16,ey,w3*.9,48,"ВЫЕХАТЬ",13,amber,ink,function() K.drive(sel) end,"GarageDrive") end
    end
    function K.fits(m,g) if g=="all" then return true elseif g=="own" then return m.auctionOnly==true end return not m.auctionOnly and (m.class or 1)==g end
    function K.drive(i) if not K.on then return end local f,n,kind=K.on.f,K.on.n,K.on.kind local id=Motors[i].id local q,used=K.arrange(f.id,n) local k=used[i] or K.place if not used[i] then K.put(f.id,n,k,id) end K.close() c.veil(true,title(Motors[i])) task.delay(5,function() c.veil(false) end) c.net():FireServer("drive",id,kind=="home" and k or nil) end
    function K.open(place,home) if K.on or street.menu then return false end local f,n,near,kind=K.here() if not f and home then f,n,near,kind=home,#c.Walk.bays(home),1,"home" end if not f then return false end K.on={f=f,n=n,kind=kind} K.class="all" K.place=place or near or 1 K.pick=nil c.freeze(true) street.menu=true K.draw() return true end
    function K.close() if not K.on then return end K.on=nil if K.car then K.car:Destroy() K.car=nil K.carKey=nil end if view then view:Destroy() view=nil end if gui then gui:Destroy() gui=nil end orbit=nil street.menu=false c.freeze(false) end
    -- the lift in the garage of a home brings cars, not people
    local taught,again={},0
    function K.tick(dt)
        if orbit and orbit.f.Parent then orbit.a+=dt*.35 local r=orbit.w/orbit.h<1.9 and 47 or 37 orbit.cam.CFrame=CFrame.lookAt(V(math.sin(orbit.a)*r,r*.26,-math.cos(orbit.a)*r),V(0,1.4,0)) end
        again-=dt if again>0 then return end again=.5
        if K.on then local ch=player.Character local h=ch and ch:FindFirstChildOfClass("Humanoid") if not player:GetAttribute("OnFoot") or h and h.Health<=0 or (player:GetAttribute("Wanted") or 0)>0 and not K.here() then K.close() elseif workspace.CurrentCamera.ViewportSize~=K.vp then K.draw() end return end
        for _,h in ipairs(G.walkin and G.walkin.homes or {}) do if h.f.garage and not taught[h.f.id] then local m=workspace:FindFirstChild("NYDApartment_"..h.f.id) for _,q in ipairs(m and m:GetDescendants() or {}) do if q:IsA("ProximityPrompt") and q.ActionText=="Все ваши машины" then taught[h.f.id]=true q.Triggered:Connect(function() if G.walkin.mine(h.f) then K.open(nil,h.f) end end) end end end end
    end
    return K
end
return Garage
