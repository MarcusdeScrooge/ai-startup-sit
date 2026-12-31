-- R74. The cash truck. It drives among the street cars of every device (Traffic lends it one of its cars), so it obeys the
-- lights and the queue. Shot at, rammed or pulled open it stops, and from that moment on it belongs to the server: three
-- guards, a locked door, three bags of money, the same for everybody who is there.
local Convoy={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
Convoy.LOW,Convoy.HIGH=9000,18000 -- what one truck carries, in three bags
Convoy.FIRST,Convoy.NEXT={25,50},{130,220} -- seconds until a truck is on the road: after arriving in the city, after the last one
Convoy.PAINT=0x27463F
Convoy.LINES={{text="IRONSIDE",y=0,h=.6,color=Color3.fromRGB(240,226,188)},{text="ИНКАССАЦИЯ",y=.66,h=.3,font=Enum.Font.GothamBold,color=Color3.fromRGB(205,214,206)}}
Convoy.POSTS={{-7,-3,"rifle"},{7,-2,"rifle"},{3.4,14.5,"pistol"}} -- three guards: three pistols, three vests, two M4A1 (a rifleman has his pistol on the belt)
Convoy.REAR=V(0,3,14.2)
local function lerp(q) return q[1]+math.random()*(q[2]-q[1]) end
function Convoy.split(total) -- three bags that are not alike
    local a=math.floor(total*(.28+math.random()*.1)) local b=math.floor(total*(.28+math.random()*.1))
    return {a,b,total-a-b}
end
-- ===================================================================== server
-- c: R,store,wallet(player,sum,reason) -> number,wanted(op,p,...),Guards,teller,players
function Convoy.server(c)
    local R,Guards=c.R,c.Guards
    local players=c.players or game:GetService("Players")
    local remote=Instance.new("RemoteEvent") remote.Name="ConvoyNet"
    local folder=Instance.new("Folder") folder.Name="NYDConvoy" folder.Parent=workspace
    local M={due={},scenes={},serial=0,ask={}}
    local function now() return os.clock() end
    local function level(x,z) local e,_,along=R.near(x,z) return e and e.a.y+e.grade*along or 0,e and (select(2,R.near(x,z)) or 1e9)<=e.curb+9 end
    function M.offer(p) M.serial+=1 M.due[p]=nil p:SetAttribute("CashTruck",M.serial) return M.serial end
    function M.stage(s,name) s.stage=name s.model:SetAttribute("Stage",name) end
    function M.open(p,x,z,yaw) -- the truck stands here from now on
        local y,road=level(x,z)
        if not road then return end
        M.serial+=1
        local cf=C(x,y,z)*A(0,-yaw,0)
        local m=Instance.new("Model") m.Name="CashTruck"
        m:SetAttribute("At",cf) m:SetAttribute("Owner",p.UserId) m:SetAttribute("Left",3) m:SetAttribute("Guards",3) m:SetAttribute("Serial",p:GetAttribute("CashTruck"))
        for _,b in ipairs({{V(7.4,6.4,13.4),V(0,4.9,4)},{V(7.2,3.6,8),V(0,3.6,-7.2)},{V(7,3.4,4.6),V(0,6.6,-3.4)}}) do
            local q=Instance.new("Part") q.Name="Armour" q.Size=b[1] q.CFrame=cf*C(b[2]) q.Transparency=1 q.Anchored=true q.CanTouch=false q.CastShadow=false q.Material=Enum.Material.Metal q.Parent=m
        end
        local door=Instance.new("Part") door.Name="Door" door.Size=V(1,1,1) door.Transparency=1 door.Anchored=true door.CanCollide=false door.CanTouch=false door.CanQuery=false door.CFrame=cf*C(0,4.6,11.2) door.Parent=m
        local q=Instance.new("ProximityPrompt") q.Name="Open" q.Style=Enum.ProximityPromptStyle.Custom q.ObjectText="Инкассаторская машина" q.ActionText="Вскрыть двери" q.HoldDuration=4
        q.MaxActivationDistance=9 q.RequiresLineOfSight=false q.KeyboardKeyCode=Enum.KeyCode.E q.GamepadKeyCode=Enum.KeyCode.ButtonY q.Enabled=false q.Parent=door
        local s={model=m,cf=cf,owner=p,left=3,bags=Convoy.split(math.random(Convoy.LOW,Convoy.HIGH)),born=now(),got={},near={},prompt=q}
        M.stage(s,"guards") m.Parent=folder
        local posts={}
        for i,o in ipairs(Convoy.POSTS) do
            local at=cf*V(o[1],3.2,o[2])
            for _,shift in ipairs({0,4,-4,8,-8}) do local try=cf*V(o[1],3.2,o[2]+(i==3 and math.abs(shift) or shift)) if #workspace:GetPartBoundsInBox(C(try),V(2.6,4.4,2.6))==0 then at=try break end end
            posts[i]={cf=CFrame.lookAt(at,at+cf:VectorToWorldSpace(V(o[1],0,i==3 and 8 or 0)).Unit),gun=o[3]}
        end
        s.group=Guards.group({at=cf.Position+V(0,3,0),posts=posts,reach=17,hear=90,cap=4,stars=2,near=420,barrels=2,sight=150,tag="ОХРАНА",once=true,
            onDown=function(g) m:SetAttribute("Guards",Guards.alive(g)) end,
            onCleared=function() if s.stage=="guards" then M.stage(s,"locked") q.Enabled=true end end})
        Guards.tick(s.group,now()) Guards.alarm(s.group,p,30)
        q.Triggered:Connect(function(who)
            local root=who.Character and who.Character:FindFirstChild("HumanoidRootPart")
            if s.stage~="locked" or who:GetAttribute("OnFoot")~=true or not root or (root.Position-door.Position).Magnitude>13 then return end
            M.stage(s,"open") q.Enabled=false s.opened=now()
            if (who:GetAttribute("Wanted") or 0)<4 then c.wanted("add",who,1,"cash_truck") end
        end)
        M.scenes[#M.scenes+1]=s
        return s
    end
    function M.hit(p,serial,x,z,yaw)
        local function num(q) return type(q)=="number" and q==q and math.abs(q)<1e6 end
        if serial~=p:GetAttribute("CashTruck") or type(serial)~="number" or not (num(x) and num(z) and num(yaw)) or now()<(M.ask[p] or 0) then return end
        M.ask[p]=now()+1
        local at=Guards.place(p)
        if not at or (at.X-x)^2+(at.Z-z)^2>260^2 then return end
        local s=M.open(p,x,z,yaw)
        if s then p:SetAttribute("CashTruck",nil) M.due[p]=now()+lerp(Convoy.NEXT) if c.robbed then c.robbed(p) end end
        return s
    end
    -- R145: somebody drives the truck away. What was still in the hold is his; the police know him now
    function M.take(p,pos)
        for i,s in ipairs(M.scenes) do
            if s.stage~="guards" and (s.cf.Position-pos).Magnitude<24 then
                local rest=0 for k=4-s.left,3 do rest+=s.bags[k] end s.left=0 s.got={}
                M.stage(s,"taken") Guards.remove(s.group) s.model:Destroy() table.remove(M.scenes,i)
                if rest>0 then c.wallet(p,rest,"cash_truck") end c.wanted("add",p,rest>0 and 2 or 1,"cash_truck")
                local net=c.store:FindFirstChild("ShopVisit") if net and rest>0 then net:FireClient(p,"bag",rest,3) end
                return true,rest
            end
        end
        return false
    end
    remote.OnServerEvent:Connect(function(p,op,a,b,d,e) if op=="hit" then M.hit(p,a,b,d,e) end end)
    local function leave(s,p,sum) -- he goes away with what he has
        s.got[p]=nil
        if not p.Parent or sum<=0 then return end
        local net=c.store:FindFirstChild("ShopVisit")
        local spot=c.teller.hide(s.cf*V(0,0,24))
        if c.teller.escape then c.teller.escape(p,sum,spot) end
        if net then net:FireClient(p,"paid",sum,spot,"all") end
    end
    function M.close(s)
        for p,sum in pairs(s.got) do leave(s,p,sum) end
        Guards.remove(s.group) s.model:Destroy()
        local i=table.find(M.scenes,s) if i then table.remove(M.scenes,i) end
    end
    function M.step(t)
        for _,p in ipairs(players:GetPlayers()) do
            if p:GetAttribute("CashTruck")==nil then
                -- R143: whoever has had a truck lately and joins again waits as long as he would have waited here
                if p:GetAttribute("Cash")~=nil then M.due[p]=M.due[p] or t+lerp(Convoy.FIRST)+(c.rest and c.rest(p) or 0) if t>=M.due[p] then M.offer(p) end end
            end
        end
        for i=#M.scenes,1,-1 do
            local s=M.scenes[i]
            local rear=s.cf*Convoy.REAR
            local crowd=false
            for _,p in ipairs(players:GetPlayers()) do
                local at,h=Guards.place(p)
                if at then
                    local d=(at-s.cf.Position).Magnitude
                    if d<150 then crowd=true end
                    local by=h~=nil and (at-rear).Magnitude<7.5
                    if s.stage=="open" and by and s.left>0 and t>=(s.near[p] or t+.9) then
                        s.near[p]=t+1.15
                        local k=4-s.left s.left-=1 s.model:SetAttribute("Left",s.left)
                        local paid=c.wallet(p,s.bags[k],"cash_truck")
                        if type(paid)=="number" then
                            s.got[p]=(s.got[p] or 0)+s.bags[k]
                            local net=c.store:FindFirstChild("ShopVisit") if net then net:FireClient(p,"bag",s.bags[k],k) end
                        end
                        if s.left==0 then M.stage(s,"empty") s.empty=t end
                    elseif s.stage=="open" and by and not s.near[p] then s.near[p]=t+.7
                    elseif not by then s.near[p]=nil end
                    if s.got[p] and (s.left==0 or d>45) then leave(s,p,s.got[p]) end
                elseif s.got[p] then s.got[p]=nil end -- caught or dead: no bonus
            end
            local age=t-s.born
            if not crowd and (s.empty and t-s.empty>12 or age>75) or age>420 then M.close(s) end
        end
    end
    players.PlayerRemoving:Connect(function(p) M.due[p]=nil M.ask[p]=nil for _,s in ipairs(M.scenes) do s.got[p]=nil s.near[p]=nil end end)
    task.spawn(function()
        while remote.Parent or not M.ready do
            task.wait(.2)
            local ok,err=pcall(M.step,os.clock())
            if not ok and not M.bad then M.bad=true warn("[NYD] cash trucks: "..tostring(err)) end
        end
    end)
    M.remote=remote M.folder=folder remote.Parent=c.store M.ready=true
    return M
end
-- ===================================================================== the player's device
-- c: G,R,D,flow,street,player,store,parent,ui
function Convoy.client(c)
    local G,flow,street,player=c.G,c.flow,c.street,c.player
    local M={drawn={},boxes={}}
    local me=player.UserId
    local remote,folder
    task.spawn(function() remote=c.store:WaitForChild("ConvoyNet",60) folder=workspace:WaitForChild("NYDConvoy",60) end)
    local pin={p=V(0,-9e3,0),kind="cash",name="ИНКАССАТОРЫ"} M.pin=pin
    if c.ui and c.ui.pins then table.insert(c.ui.pins,pin) end
    local function part(parent,cf,size,color,material,o)
        local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
        p.Size=size p.CFrame=cf p.Color=G.color(color) p.Material=material or Enum.Material.Metal
        if o then for k,q in pairs(o) do p[k]=q end end
        p.Parent=parent return p
    end
    -- the standing truck: the same body, two leaves at the back, the bags in the hold
    local function draw(m)
        local cf=m:GetAttribute("At") if typeof(cf)~="CFrame" then return end
        local body=G.truck and G.truck("cash",Convoy.PAINT,Convoy.LINES)
        local s={m=m,cf=cf,body=body,open=0,bags={},leaf={}}
        s.box={kind=0,extra=3,half=3.9,mass=9000,cool=0,wreck=true,velocity=0,x=cf.X,y=cf.Y,z=cf.Z,yaw=math.atan2(cf.LookVector.X,-cf.LookVector.Z)}
        if body then
            body:PivotTo(cf*C(0,.055,0)) body.Name="CashTruckBody"
            for _,p in ipairs(body:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false p.CanQuery=false end end
            part(body,cf*C(0,4.9,11.07),V(6.3,5.6,.12),0x08090B,Enum.Material.SmoothPlastic)
            for _,side in ipairs({-1,1}) do s.leaf[#s.leaf+1]={p=part(body,cf,V(3.2,5.7,.2),Convoy.PAINT,Enum.Material.SmoothPlastic,{Reflectance=.08}),side=side} end
            for i=1,3 do
                local b=part(body,cf*C((i-2)*1.9,3.1,11.5),V(1.8,1.7,1.7),0x756748,Enum.Material.Fabric,{Shape=Enum.PartType.Ball,Transparency=1})
                local tie=part(body,cf*C((i-2)*1.9,4.05,11.5),V(.6,.35,.6),0xC99857,Enum.Material.Fabric,{Transparency=1})
                s.bags[i]={b,tie}
            end
            body.Parent=c.parent
        end
        M.drawn[m]=s M.boxes[#M.boxes+1]=s.box
        return s
    end
    local function erase(m)
        local s=M.drawn[m] if not s then return end
        M.drawn[m]=nil if s.door then s.door:Destroy() end if s.body then s.body:Destroy() end
        local i=table.find(M.boxes,s.box) if i then table.remove(M.boxes,i) end
    end
    street.solid=M.boxes -- module Chase: street cars drive round it, the police and the player's car hit it
    local function pose(s,dt)
        local stage=s.m:GetAttribute("Stage") local want=(stage=="open" or stage=="empty") and 1 or 0
        if s.open~=want or not s.set then
            s.set=true s.open+=math.clamp(want-s.open,-dt*1.6,dt*1.6)
            for _,l in ipairs(s.leaf) do l.p.CFrame=s.cf*C(l.side*3.25,4.95,11.2)*A(0,l.side*1.95*s.open,0)*C(-l.side*1.6,0,0) end
        end
        local left=s.m:GetAttribute("Left") or 0
        for i,b in ipairs(s.bags) do local a=(want==1 and i>3-left) and 0 or 1 if b[1].Transparency~=a then b[1].Transparency=a b[2].Transparency=a end end
    end
    -- R145: the door of the driver: the truck itself is worth something
    local pick for i,m in ipairs(c.Motors or {}) do if m.id=="street_cash" then pick=i end end
    function M.drive(s)
        if not pick or not street.on or street.menu or not s.m.Parent then return false end local cf=s.cf local l=cf.LookVector
        local rest=s.m:GetAttribute("Left") or 0 s.gone=true if s.pr then s.pr.Enabled=false end if s.body then s.body.Parent=nil end local i=table.find(M.boxes,s.box) if i then table.remove(M.boxes,i) end for _,q in ipairs(s.m:GetChildren()) do if q:IsA("BasePart") then q.CanCollide=false end end
        local stub=Instance.new("Model") street.seize({x=cf.X,y=cf.Y,z=cf.Z,yaw=math.atan2(l.X,-l.Z)},stub,pick,"cash") stub:Destroy()
        if c.ui and c.ui.message then c.ui:message(rest>0 and "ФУРГОН ВАШ ВМЕСТЕ С ДЕНЬГАМИ  •  СБЫТ: АВТОРАЗБОР" or "ФУРГОН ВАШ  •  СБЫТ: АВТОРАЗБОР",5,c.now and c.now() or 0) end return true
    end
    local function wheel(s)
        local stage=s.m:GetAttribute("Stage") local on=pick~=nil and not s.gone and (stage=="locked" or stage=="open" or stage=="empty") and street.on and not (G.swat and G.swat.on and G.swat.on())
        if on and not s.pr then
            local p=part(c.parent,s.cf*C(-4.6,4.4,-3.4),V(1,1,1),0,nil,{Transparency=1,Name="VanDoor"}) s.door=p
            local q=Instance.new("ProximityPrompt") q.Name="DriveVan" q.ActionText="Угнать фургон" q.ObjectText="IRONSIDE" q.HoldDuration=1.4 q.MaxActivationDistance=10 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=p q.Triggered:Connect(function() M.drive(s) end) s.pr=q
        end
        if s.pr and s.pr.Enabled~=on then s.pr.Enabled=on end
    end
    -- which robbery is it about, for the line at the top (module Arms)
    function M.goal(pos)
        local best,bd=nil,110
        for _,s in pairs(M.drawn) do if s.gone then continue end local d=(s.cf.Position-pos).Magnitude if d<bd then best,bd=s,d end end
        if not best then return end
        local stage=best.m:GetAttribute("Stage")
        local door=best.cf*V(0,4,13)
        if stage=="guards" then return "ИНКАССАТОРЫ","УБЕРИТЕ ОХРАНУ, ОСТАЛОСЬ:",tostring(best.m:GetAttribute("Guards") or 0),best.cf.Position
        elseif stage=="locked" then return "ВСКРОЙТЕ ДВЕРИ","СЗАДИ МАШИНЫ. ИЛИ УГОНИТЕ ЕЁ ЦЕЛИКОМ",nil,door
        elseif stage=="open" then return "ЗАБЕРИТЕ МЕШКИ","СТОЙТЕ У ДВЕРЕЙ, ОСТАЛОСЬ:",tostring(best.m:GetAttribute("Left") or 0),door end
    end
    function M.alarm() if M.car and M.car.cash then M.car.cash.hit=true end end
    function M.tick(dt,here,busy)
        local t=os.clock()
        if folder then
            for _,m in ipairs(folder:GetChildren()) do
                if not M.drawn[m] and m:GetAttribute("At") and (G.truckReady==nil or G.truckReady("cash")) then
                    if m:GetAttribute("Owner")==me and M.car then flow:uncash(M.car,here) M.car=nil end
                    draw(m)
                end
            end
            for m,s in pairs(M.drawn) do if not m.Parent then erase(m) elseif not s.gone then pose(s,dt) wheel(s) end end
        end
        local serial=player:GetAttribute("CashTruck")
        local a=M.car
        if a and (not a.cash or not table.find(flow.cars,a)) then M.car=nil a=nil end
        if not serial then
            if a and not a.cash.sent then flow:uncash(a,here) M.car=nil end
            pin.p=V(0,-9e3,0) return
        end
        if not a then
            pin.p=V(0,-9e3,0)
            if not busy and t>=(M.tryAt or 0) then
                M.tryAt=t+1.5
                M.car=flow:cash(here,Convoy.PAINT,Convoy.LINES)
            end
            return
        end
        pin.p=V(a.x or 0,a.x and 0 or -9e3,a.z or 0)
        if a.cash.serial and a.cash.serial~=serial then flow:uncash(a,here) M.car=nil return end
        a.cash.serial=serial
        if a.obj and not M.told and a.x and (a.x-here.x)^2+(a.z-here.z)^2<130^2 and c.ui and c.ui.message then M.told=true c.ui:message("ИНКАССАТОРСКАЯ МАШИНА: ВНУТРИ ДЕНЬГИ",4,c.now and c.now() or 0) end
        if a.wreck and not a.cash.hit then a.cash.hit=true end
        if a.cash.hit then
            a.cash.at=a.cash.at or t
            a.wreck=true a.wreckUntil=flow.time+60
            if not a.cash.sent and remote and (a.velocity<1 and not a.free or t-a.cash.at>2.6) then
                a.cash.sent=t remote:FireServer("hit",serial,a.x,a.z,a.yaw)
            elseif a.cash.sent and t-a.cash.sent>4 then flow:uncash(a,here) M.car=nil end -- the server did not take it
        end
    end
    return M
end
return Convoy
