-- R109. HOMES ONE WALKS INTO: a house that stands in the open world with a real front door, many rooms, stairs and a garage whose shutters open to
-- the road. No button carries anybody inside: where one stands decides whether he is at home (Walk.inside, asked by Estate three times a second).
-- The model comes from tools/rooms (plan.py): house_X is the outside with every solid box, room_X the inside with its painted light. Places are marks:
-- leaf (the hinge of the front door), door, zoneN/sizeN (the rooms), carN (bays), shutN (shutters), lift, pool, fire, scope.
local Walk={}
local Rooms=require(script.Parent:WaitForChild("Rooms"))
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local pi,sin,cos,abs,min,max,floor,clamp=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.clamp
local function data(f) return Rooms.DATA[f.outer] end
-- far: what stands for the house when it is far away; dim: the dark inside behind the glass while the rooms are not drawn. x,y,z,w,h,d,colour
Walk.SHAPE={
    ridge={far={{0,6.6,0,88,13.8,44,0x8E8F8D},{9,20.6,-5,70,12.6,34,0xE4E1DA},{9,20.4,12.2,60,9,.6,0x2A3138},{-26.3,20.4,-3,.6,9,24,0x2A3138},{9,27.3,-3,74,1.2,40,0xF0EEE8},{19,33.6,-7,50,11,30,0xE4E1DA},{12,33.6,8.2,34,8,.6,0x2A3138},{35,24,11,18,33,22,0x8A5A33},{35,25,22.2,13,26,.6,0x2A3138},{19,41.6,-3,56,1.4,44,0xF4F2EC},{-35.5,14.4,-4,16,1.6,28,0x49BFD0}},
        dim={{0,6.4,-.5,86,12.4,42},{9,20.4,-5.2,68.6,12,32.6},{19,33.4,-7.2,48.6,11,28.6},{35,20,16.6,16.4,24,9}}},
}
function Walk.mark(f,key,room) local d=Rooms.DATA[room and f.room or f.outer] local m=d and d.marks[key] return m and f.base*C(m[1],m[2],m[3])*A(0,m[4] or 0,0),m end
function Walk.inside(f,pos,room) -- in one of its rooms (the terraces are the street)
    local z=f.zones if not z then z={} local d=data(f) for i=1,12 do local a,b=d.marks["zone"..i],d.marks["size"..i] if a then z[#z+1]={a[1],a[2],a[3],b[1]/2,b[2]/2,b[3]/2} end end f.zones=z end
    local p=f.base:PointToObjectSpace(pos) for i,q in ipairs(z) do if abs(p.X-q[1])<q[4] and abs(p.Y-q[2])<q[5] and abs(p.Z-q[3])<q[6] then return true,i end end return false
end
function Walk.bays(f) local t=f.bays if t then return t end t={} f.bays=t for i=1,12 do local cf=Walk.mark(f,"car"..i,true) if cf then local q=cf*A(0,0,0) local look=f.base:VectorToWorldSpace(V(0,0,1)) t[i]={cf=C(q.Position)*(f.base-f.base.Position)*A(0,pi,0),p=q.Position,yaw=math.atan2(look.X,-look.Z)} end end return t end
function Walk.garage(f,pos) local g=f.garage local p=f.base:PointToObjectSpace(pos) return g~=nil and p.X>g[1] and p.X<g[3] and p.Z>g[2] and p.Z<g[4] and p.Y>-3 and p.Y<9 end
-- ===================================================================== server: the house as Estate expects a home
-- K: tools(model),money
function Walk.build(K,f)
    local model=Instance.new("Model") model.Name="NYDApartment_"..f.id model.Parent=workspace local T=K.tools(model) local base=f.base local d=data(f)
    Rooms.raise(f.room,base,{parent=model}):SetAttribute("Suite",true)
    local portal=Instance.new("Model") portal.Name="NYDPortal_"..f.id portal.Parent=workspace local O=K.tools(portal).outside() Rooms.raise(f.outer,base,{parent=portal})
    local dm=Walk.mark(f,"door") local door=O.part(C(dm.Position)*(base-base.Position),4,6,.6,0,nil,{alpha=1,ghost=true,soft=true})
    if f.plate then local b=O.part(base*f.plate,5.4,2.3,.24,0x14181E,M.SmoothPlastic) O.sign(b,Enum.NormalId.Back,f.title..(f.price>0 and "\n"..K.money(f.price) or ""),0xF4E9D2,Enum.Font.GothamBold) end
    local pm,ps=Walk.mark(f,"pool"),d.marks.poolsize if pm then local w=O.part(pm,ps[1],ps[2],ps[3],0x4FC4D4,M.Glass,{alpha=.42,ghost=true,soft=true}) w.Reflectance=.12 w.Name="PoolWater" end
    local fm=Walk.mark(f,"fire") if fm then local p=O.part(fm,1,1,1,0,nil,{alpha=1,ghost=true,soft=true}) local flame=Instance.new("Fire") flame.Size=5 flame.Heat=7 flame.Parent=p end
    local lm=Walk.mark(f,"lift",true) or base*C(-42.6,3.4,2) local lift=T.part(lm,1,1,1,0,nil,{alpha=1,ghost=true,soft=true})
    local down=T.prompt(lift,"Все ваши машины","Нижний гараж",{key=Enum.KeyCode.E,dist=9}) local leave=T.prompt(lift,"Выйти","",{key=Enum.KeyCode.G,dist=1}) leave.Enabled=false
    local function eye(key) local cf=Walk.mark(f,key,true) return cf and C(cf.Position)*(base-base.Position) end
    return {model=model,door=door,leave=leave,down=down,inside=eye("in"),byLift=C(lm.Position)*(base-base.Position)*C(3,0,0),porch=C(dm.Position)*(base-base.Position)*C(0,0,2),furnish=function() end}
end
-- ===================================================================== the device
-- c: G,R,player,street,Park (LunaPark),say,owned(id),net() -> EstateNet,car() -> the car he drives or nil,carKind
function Walk.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street local K={homes={}} local part=c.Park.part local top=Instance.new("Folder") top.Name="NYDWalkin" top.Parent=workspace K.top=top
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
    for _,f in ipairs(R.flats) do if f.walk then
        local h={f=f,open=0,shut=0} K.homes[#K.homes+1]=h local d=data(f) local base=f.base
        for _,s in ipairs(d.solids) do local r=s.r local cf=base*C(s.p[1],s.p[2],s.p[3],r[1],r[2],r[3],r[4],r[5],r[6],r[7],r[8],r[9]) local e=abs(r[4])*s.s[1]/2+abs(r[5])*s.s[2]/2+abs(r[6])*s.s[3]/2 local lo,hi=s.p[2]-e,s.p[2]+e if hi>1.2 and lo<8 and s.s[1]*s.s[3]>.2 then R.space.add(cf,V(s.s[1],s.s[2],s.s[3]),M.Concrete,nil,nil,true) end end
        local l,q=d.marks.leaf,d.marks.leafsize local w,t=q and q[1] or 4.4,q and q[2] or 8.8 local fo=Instance.new("Folder") fo.Name=f.id fo.Parent=top h.fo=fo
        h.hinge=base*C(l[1],l[2],l[3])*A(0,l[4] or 0,0) h.w,h.t=w,t h.door={} local f0=h.hinge*C(w/2,t/2,0) local tone=f.leaf or 0x7A4A2C
        local function on(p) h.door[#h.door+1]={p=p,rel=f0:ToObjectSpace(p.CFrame)} return p end h.leaf=on(part(fo,f0,V(w-.1,t-.1,.34),tone,M.WoodPlanks)) h.leaf.CanCollide=true h.leaf.Name="Leaf" for _,s in ipairs({-1,1}) do on(part(fo,f0*C(w/2-.7,0,s*.34),V(.22,t*.42,.22),0xC9A052,M.Metal)) for i=-1,1 do on(part(fo,f0*C(-.3,i*t*.29,s*.2),V(w*.62,t*.2,.06),tone,M.Wood)) end end
        -- shutters of the garage: slats that run up under the ceiling
        h.shutters={} for i=1,6 do local m,sz=d.marks["shut"..i],d.marks["shutsize"..i] if m then local sh={at=base*C(m[1],m[2],m[3]),w=sz[1],h=sz[2],p={}} for k=0,4 do local p=part(fo,sh.at*C(0,-sz[2]/2+sz[2]*(k+.5)/5,0),V(sz[1],sz[2]/5-.08,.4),k%2==0 and 0x3A4048 or 0x434A53,M.Metal) p.CanCollide=true p.Name="Shutter" sh.p[#sh.p+1]=p end h.shutters[#h.shutters+1]=sh end end
        h.list={} for _,sh in ipairs(h.shutters) do R.space.add(sh.at,V(sh.w,sh.h,.8),M.Concrete,nil,h.list,true) end
    end end
    local function mine(f) return f.price==0 or c.owned(f.id) end K.mine=mine
    -- far away: a few boxes; between far and near: the shell of the house with darkness behind its glass
    local stand,shade={},{} local function boxes(f,list,name) local fo=Instance.new("Folder") fo.Name=name..f.id for _,q in ipairs(list or {}) do part(fo,f.base*C(q[1],q[2],q[3]),V(q[4],q[5],q[6]),q[7] or 0x262A2E,M.SmoothPlastic) end return fo end
    local function put(t,id,key,on) local f=R.flatBy[id] local s=f and f.walk and Walk.SHAPE[id] if not s then return false end if on and not t[id] then t[id]=boxes(f,s[key],key=="far" and "Far_" or "Dim_") end local q=t[id] if q and (q.Parent~=nil)~=on then q.Parent=on and top or nil end return true end
    local old=G.farHouse function G.farHouse(id,on) if not put(stand,id,"far",on) and old then old(id,on) end end
    function K.dim(id,on) put(shade,id,"dim",on) end
    local function wanted() return (player:GetAttribute("Wanted") or 0)>0 end
    local function door(h,k) h.open=k local s=k*k*(3-2*k) local cf=h.hinge*A(0,1.52*s,0)*C(h.w/2,h.t/2,0) for _,q in ipairs(h.door) do q.p.CFrame=cf*q.rel end h.leaf.CanCollide=k<.2 end K.door=door
    local function shut(h,k) -- 0 closed, 1 open
        local was=h.shut h.shut=k for _,s in ipairs(h.shutters) do for i,p in ipairs(s.p) do local y=-s.h/2+s.h*(i-.5)/5+s.h*k local over=y-(s.h/2-s.h/10) if over>0 then p.CFrame=s.at*C(0,s.h/2+.5,-over)*A(pi/2,0,0) else p.CFrame=s.at*C(0,y,0) end p.CanCollide=k<.35 end end
        local free=k>.5 if free~=(was>.5) then if free then R.space.clear(h.list) table.clear(h.list) else for _,s in ipairs(h.shutters) do R.space.add(s.at,V(s.w,s.h,.8),M.Concrete,nil,h.list,true) end end end
    end K.shut=shut
    function K.near(pos,reach) local best,bd for _,h in ipairs(K.homes) do local d=(h.f.base.Position-pos).Magnitude if d<(reach or 1e9) and (not bd or d<bd) then best,bd=h,d end end return best,bd end
    -- what the driver is offered in his own garage; the car stays on the place where he left it
    function K.offer(x,y,z)
        if player:GetAttribute("OnFoot") then return end local h=K.near(V(x,y,z),160) if not h or not h.f.garage or not Walk.garage(h.f,V(x,y+1,z)) or not mine(h.f) then return end
        return "🅿  ПОСТАВИТЬ В ГАРАЖ  •  "..h.f.title,function() if wanted() then c.say("СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ",nil,2.4) return end local best,bd for k,b in ipairs(Walk.bays(h.f)) do local d=(b.p-V(x,y,z)).Magnitude if not bd or d<bd then best,bd=k,d end end h.at=h.at or {} for k in pairs(h.at) do if h.at[k]==c.model() then h.at[k]=nil end end if best then h.at[best]=c.model() end c.net():FireServer("stow",h.f.id) end
    end
    -- cars that stand in the garages: his own (first where he left them, then the dearest), two of the house for a visitor
    local demo function K.cars(want,pos,list)
        local driven=not player:GetAttribute("NoCar") and player:GetAttribute("NYDOwnDriving") or nil
        for _,h in ipairs(K.homes) do local f=h.f if (f.base.Position-pos).Magnitude<(G.quality<=2 and 210 or 340) then
            local own=mine(f) local bays=Walk.bays(f) local q={}
            if own then local used={} local has={} for _,i in ipairs(list) do has[i]=true end for k,i in pairs(h.at or {}) do if bays[k] and has[i] and not used[i] and c.Motors[i].id~=driven then q[k]=i used[i]=true end end
                local n=1 for _,i in ipairs(list) do if not used[i] and c.Motors[i].id~=driven then while q[n] do n+=1 end if not bays[n] then break end q[n]=i used[i]=true end end
            else if not demo then demo={} for _,id in ipairs({"spectra","serafina"}) do for i,m in ipairs(c.Motors) do if m.id==id then demo[#demo+1]=i end end end end q[2],q[4]=demo[1],demo[2] end
            for k,i in pairs(q) do local b=bays[k] want[(own and "villa_" or "guest_")..f.id..k]={i=i,cf=b.cf*C(0,.08,0),mine=own} end
        end end
    end
    -- at the door: to look at it, to buy it, or, for its owner, to make it the home he starts from
    local function signs(h) local f=h.f local own=mine(f) local q=h.prompts if not q then local m=workspace:FindFirstChild("NYDPortal_"..f.id) if not m then return end q={} for _,x in ipairs(m:GetDescendants()) do if x:IsA("ProximityPrompt") then q[#q+1]=x end end if #q==0 then return end h.prompts=q end
        for _,x in ipairs(q) do local e=x.KeyboardKeyCode==Enum.KeyCode.E local on if e then on=own and player:GetAttribute("Home")~=f.id or not own and player:GetAttribute("Viewing")~=f.id local text=own and "Жить здесь" or "Осмотреть дом" if x.ActionText~=text then x.ActionText=text end else on=not own end if x.Enabled~=on then x.Enabled=on end end
    end K.signs=signs
    for _,h in ipairs(K.homes) do local cf=Walk.mark(h.f,"scope") if cf then local p=part(top,C(cf.Position),V(1,1,1),0,nil,{alpha=1}) local q=Instance.new("ProximityPrompt") q.Name="HomeScope" q.ActionText="Смотреть на город" q.ObjectText="Подзорная труба" q.MaxActivationDistance=7 q.HoldDuration=.15 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=p h.scope=p q.Triggered:Connect(function() if G.hills and G.hills.gaze then G.hills.gaze(p) end end) end end
    function K.tick(dt)
        local ch=player.Character local root=ch and ch:FindFirstChild("HumanoidRootPart") local foot=player:GetAttribute("OnFoot")==true local car=c.car() local pos=foot and root and root.Position or car and V(car.x,car.y or 0,car.z) if not pos then return end
        for _,h in ipairs(K.homes) do local f=h.f local d=(f.base.Position-pos).Magnitude if d<220 then
            signs(h) local wanted_=wanted() local own=(mine(f) or player:GetAttribute("Viewing")==f.id) and not wanted_ local p=f.base:PointToObjectSpace(pos) local at=h.hinge.Position local close=foot and ((pos-at)*V(1,0,1)).Magnitude<12 and abs(pos.Y-at.Y)<9 local inside=foot and Walk.inside(f,pos)
            if close and wanted_ and not inside and mine(f) and os.clock()-(h.told or -9)>6 then h.told=os.clock() c.say("ДОМОЙ НЕЛЬЗЯ, ПОКА ВАС ИЩУТ","СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ",3) end
            local want=close and (own or inside) and 1 or 0 if h.open~=want then door(h,want>h.open and min(1,h.open+dt*1.9) or max(0,h.open-dt*1.5)) end
            local g=f.garage local up=0 if g and #h.shutters>0 then local x=clamp(p.X,g[1],g[3]) local z=clamp(p.Z,foot and g[4]-8 or g[2],g[4]+(foot and 7 or 34)) local free=own or not foot and Walk.garage(f,pos) if free and (p.X-x)^2+(p.Z-z)^2<(foot and 5 or 12)^2 and p.Y>-4 and p.Y<9 then up=1 end if h.shut~=up then shut(h,up>h.shut and min(1,h.shut+dt*.85) or max(0,h.shut-dt*.6)) end end
            if inside and not street.scripted then local cam=workspace.CurrentCamera local head=pos+V(0,1.6,0) local q=cam.CFrame.Position-head if q.Magnitude>1 and cam.CameraType==Enum.CameraType.Custom then if not h.rp then local m=workspace:FindFirstChild("NYDPortal_"..f.id) if m then h.rp=RaycastParams.new() h.rp.FilterType=Enum.RaycastFilterType.Include h.rp.FilterDescendantsInstances={m,h.fo} h.rp.RespectCanCollide=true end end local hit=h.rp and workspace:Raycast(head,q,h.rp) if hit then cam.CFrame=CFrame.new(head+q.Unit*max(.6,hit.Distance-.45))*cam.CFrame.Rotation end end end
        end end
    end
    return K
end
return Walk
