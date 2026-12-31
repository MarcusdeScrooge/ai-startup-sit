-- R155. THE CONTAINER TERMINAL of REDWATER, and THE LIST. A buyer overseas wants twelve rare cars. They stand in the garage houses behind the
-- mansions of RIVERDALE (module Riverdale), one after another: past the guards, pick the lock, drive out, lose the police, and into the open
-- container under the crane. The crane lifts it aboard the ship before everybody's eyes. The less scratched the car, the better the pay.
-- The server owns every step, the time and the money; the devices draw the door, the car, the crane. Kept in pr.life.list={n=delivered,r=rounds}.
local Quarter=require(script.Parent:WaitForChild("Quarter"))
local P=Quarter.plan({DATA=require(script.Parent:WaitForChild("BoroughData"))})
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,abs,min,max,floor,sin,cos,clamp=math.pi,math.abs,math.min,math.max,math.floor,math.sin,math.cos,math.clamp
P.SIZE={crane={60,220},ship={284,46},stack_a={44,26},stack_b={44,26},can={26,10},can_open={28,12}}
P.LAND={-3660,2340,-3300,3100}
P.EDGE=-3400 -- the quay
P.LANE=-3432 -- the lane under the crane
P.BAY=2720 -- where along the quay the crane stands
P.set("crane",P.LANE,P.BAY,1) P.set("ship",P.EDGE+30,P.BAY+6.8,1,-6)
do local n=0 for _,x in ipairs({-3628,-3582,-3500}) do for z=2530,3040,102 do n+=1 if not (x==-3500 and z<2800 and z>2640) then P.set(n%3==1 and "stack_b" or "stack_a",x,z,n%2==0 and 1 or 3) end end end end
P.CAN={x=P.LANE,z=P.BAY,cf=C(P.LANE,.02,P.BAY)*A(0,-pi/2,0)} -- its open end looks north
P.DROP=V(P.LANE,0,P.BAY) P.IN=V(P.LANE,0,P.BAY-90) -- where to, and from where one drives in
P.BOARD=C(-3486,0,2374)*A(0,pi,0) -- the board with the list looks at who comes in by the gate
P.OUT=C(-3470,3.4,2700)*A(0,-pi/2,0) -- where the driver stands afterwards and watches
P.STACKTOP=16.9 -- the deck of the ship where the container comes down
function P.deck(emit) -- kinds: Apron, Way (flat), Fence, Quay (walls)
    emit("Apron",C(-3527.5,-.97,2715),V(255,2,750)) emit("Way",C(-3450,-.86,2170),V(28,2,360)) emit("Way",C(P.LANE,-.955,2580),V(26,2,420))
    emit("Quay",C(P.EDGE-.8,1.1,2360),V(1.6,2.2,40)) for _,z in ipairs({{2380,2574},{2866,3090}}) do emit("Quay",C(P.EDGE-.8,.7,(z[1]+z[2])/2),V(1.6,1.4,z[2]-z[1])) end emit("Quay",C(P.EDGE-.8,.5,P.BAY),V(1.6,1,292))
    emit("Fence",C(-3563,3.6,2342),V(186,8,.5)) emit("Fence",C(-3417,3.6,2342),V(34,8,.5)) emit("Fence",C(-3527.5,3.6,3090),V(255,8,.5)) emit("Fence",C(-3655,3.6,2716),V(.5,8,748))
    emit("Hut",C(-3500,4.6,2362),V(24,9.2,12)) emit("Hut",C(-3486,4,2376),V(13,8,.8))
    Quarter.solids(P,emit)
end
function P.free(x,z) return not (x>-3664 and x<-3396 and z>2100 and z<3110) end
-- ------------------------------------------------------------------------------------------------ the list
P.LIST={{"spirit","МАРТА"},{"suprema","АКИКО"},{"impera","РОЗА"},{"miravo","БЬЯНКА"},{"carib","ДОЛОРЕС"},{"skyr","ЮКИ"},{"zuffen","ХАННА"},{"gelande","ГРЕТА"},{"aervelto","ЛУЧИЯ"},{"torvane","СОФИЯ"},{"falke","ИНГРИД"},{"flugel","БЕАТРИС"}}
P.PRIZE="skyr" P.TIME=420 P.REST=70
function P.pay(price,shape) return floor(min(26000,3500+price*.055)*(.4+.6*clamp(shape,0,100)/100)/50)*50 end
function P.lock(n) return n<=4 and 1 or n<=8 and 2 or 3 end
function P.stars(n) return n<=3 and 2 or n<=9 and 3 or 4 end
function P.men(n) return n<=2 and 2 or n<=7 and 3 or 4 end
function P.clean(t) t=type(t)=="table" and t or {} return {n=clamp(floor(tonumber(t.n) or 0),0,#P.LIST-1),r=clamp(floor(tonumber(t.r) or 0),0,999)} end
-- where the container hangs, t seconds after the doors were shut: position, and whether the closed one is there at all
P.SHOW=34
function P.crane(t) -- hook height, trolley x, container's own position or nil
    local ground,high,deck=9.8,64,P.STACKTOP+9.6 local far=P.EDGE+30 local function s(a,b) local k=clamp((t-a)/(b-a),0,1) return k*k*(3-2*k) end
    local y=high+(ground-high)*s(1.5,6) y=y+(high-y)*s(7,13) y=y+(deck-y)*s(18.5,24.5) y=y+(high-y)*s(26,31) local x=P.LANE+(far-P.LANE)*s(12,19)-(far-P.LANE)*s(28,34)
    local box if t<6.6 then box=V(P.LANE,.02,P.BAY) elseif t<25.4 then box=V(x,y-9.8,P.BAY) else box=V(far,P.STACKTOP,P.BAY) end return y,x,box
end
-- ================================================================================================ the server
-- c: R,store,players(),rootOf(p),life(p),touch(p),earn(p,sum,why),stars(p),setStars(p,n),carAt,give(p,id,pos,yaw),leave(p,cf),guard(o),unguard(g),alarm(g,p),own(p,id),busy(p),officer(p),event(p,kind),note(p,text),motors
function P.server(c)
    local X=c.R.origin local Est=require(script.Parent:WaitForChild("Riverdale")) local S={job={},rest={},used={},last={},guards={}} local clock=c.now or function() return workspace:GetServerTimeNow() end
    local net=Instance.new("RemoteEvent") net.Name="ListNet" net.Parent=c.store S.net=net local function tell(p,...) if c.tell then c.tell(p,...) else net:FireClient(p,...) end end
    local byId={} for i,m in ipairs(c.motors) do byId[m.id]=m end
    local group=Instance.new("Folder") group.Name="NYDPortSpots" group.Parent=workspace
    local function spot(cf,name,action,object,reach,hold) local p=Instance.new("Part") p.Name=name p.Size=V(1,1,1) p.CFrame=C(X,0,0)*cf p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Parent=group
        local q=Instance.new("ProximityPrompt") q.Name=name q.ActionText=action q.ObjectText=object q.MaxActivationDistance=reach q.HoldDuration=hold or .2 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=p return q end
    local function state(p) local l=c.life(p) if not l then return end l.list=P.clean(l.list) return l.list end S.state=state
    local function send(p) local t=state(p) local j=S.job[p] tell(p,"state",t and t.n or 0,t and t.r or 0,j and {n=j.n,g=j.g,st=j.st,till=j.till} or nil,S.rest[p] and max(0,S.rest[p]-clock()) or 0) end S.send=send
    local function drop(p,why) local j=S.job[p] if not j then return end S.job[p]=nil if S.used[j.g]==p then S.used[j.g]=nil end local g=S.guards[j.g] if g then S.guards[j.g]=nil task.delay(30,function() c.unguard(g) end) end
        S.rest[p]=clock()+(why=="won" and 25 or P.REST) if why~="won" then tell(p,"lost",why) end if j.open then task.delay(12,function() net:FireAllClients("door",j.g,false) end) end send(p) end S.drop=drop
    function S.take(p)
        local t=state(p) if not t or S.job[p] or c.busy(p) then return false end if c.officer(p) then c.note(p,"ОФИЦЕРУ SWAT ТАКОЕ НЕ ПРЕДЛАГАЮТ") return false end
        if (S.rest[p] or 0)>clock() then c.note(p,"ПОКУПАТЕЛЬ: ДАЙТЕ МНЕ МИНУТУ, ИЩУ СЛЕДУЮЩУЮ") return false end
        local free={} for i=1,#Est.GARAGES do if not S.used[i] and i~=S.last[p] then free[#free+1]=i end end if #free==0 then c.note(p,"ВСЕ ГАРАЖИ СЕЙЧАС ЗАНЯТЫ, ЗАЙДИТЕ ПОЗЖЕ") return false end
        local g=free[(c.pick or math.random)(#free)] S.used[g]=p S.last[p]=g S.job[p]={n=t.n+1,id=P.LIST[t.n+1][1],g=g,st="go",t=clock()} send(p) return true
    end
    local function near(p,at,r) local q=c.rootOf(p) return q and ((q.Position-at)*V(1,0,1)).Magnitude<r and abs(q.Position.Y-at.Y)<14 end
    local O=V(X,0,0)
    local function post(j,p) -- the guards come to life when the thief is near
        if S.guards[j.g] then return end local g=Est.GARAGES[j.g] local f=C(X,0,0)*g.cf local L={{-9,24,0},{13,27,.4},{-20,38,-.5},{21,12,1.2}} local posts={} for i=1,P.men(j.n) do local q=L[i] posts[i]={cf=f*C(q[1],3.4,q[2])*A(0,pi+q[3],0),gun=j.n<=4 and "pistol" or i%2==0 and "shotgun" or j.n>8 and "rifle" or "pistol",look="body"} end
        S.guards[j.g]=c.guard({at=(f*C(0,3,24)).Position,posts=posts,reach=11,hear=34,cap=2,stars=0,near=420,once=true,tag="ОХРАНА ОСОБНЯКА",look="body"}) end
    function S.lock(p) local j=S.job[p] if not j or j.st~="go" then return end if not near(p,O+Est.GARAGES[j.g].pad,13) then return end j.lockAt=clock() tell(p,"lock",P.lock(j.n)) end
    function S.picked(p,ok)
        local j=S.job[p] if not j or j.st~="go" or not j.lockAt or not near(p,O+Est.GARAGES[j.g].pad,17) then return end
        if ok then if clock()-j.lockAt<1.2 then return end j.st="open" j.open=true net:FireAllClients("door",j.g,true) tell(p,"open") else j.lockAt=nil local g=S.guards[j.g] if g then c.alarm(g,p) end c.setStars(p,max(c.stars(p),1)) tell(p,"noise") end send(p)
    end
    function S.sit(p)
        local j=S.job[p] if not j or j.st~="open" then return end local g=Est.GARAGES[j.g] local cf=C(X,0,0)*g.car if not near(p,cf.Position,17) then return end
        local look=cf.LookVector if not c.give(p,j.id,cf.Position*V(1,0,1),math.atan2(look.X,-look.Z)) then return end
        j.st="drive" j.at=clock() j.till=clock()+P.TIME j.foot=0 c.setStars(p,max(c.stars(p),P.stars(j.n))) local q=S.guards[j.g] if q then c.alarm(q,p) end net:FireAllClients("gone",j.g) tell(p,"drive",j.n,P.TIME) send(p)
    end
    function S.busyCrane() local a=workspace:GetAttribute("NYDCrane") return a~=nil and clock()-a<P.SHOW-3 end
    local function deliver(p,j)
        local shape=clamp(p:GetAttribute("CarHealth") or 100,0,100) local m=byId[j.id] local sum=P.pay(m and m.price or 60000,shape) local t=state(p) c.leave(p,C(X,0,0)*P.OUT)
        workspace:SetAttribute("NYDCrane",clock()) c.earn(p,sum,"list") if c.event then c.event(p,"list") end local prize=nil
        t.n+=1 if t.n>=#P.LIST then t.n=0 t.r+=1 prize=c.own(p,P.PRIZE) and "car" or "cash" if prize=="cash" then c.earn(p,60000,"list") end end c.touch(p) tell(p,"won",j.n,sum,floor(shape),prize) drop(p,"won")
    end S.deliver=deliver
    function S.tick()
        local now=clock() for p,j in pairs(S.job) do if not p.Parent then S.job[p]=nil if S.used[j.g]==p then S.used[j.g]=nil end continue end
            local g=Est.GARAGES[j.g] local r=c.rootOf(p) local car=not p:GetAttribute("OnFoot") and c.carAt[p] or nil local at=car or r and r.Position
            if j.st=="go" or j.st=="open" then if at and ((at-O-g.front)*V(1,0,1)).Magnitude<330 then post(j,p) end if now-j.t>1500 then drop(p,"late") end
            else
                if p:GetAttribute("OnFoot") then j.foot+=.5 if j.foot>30 then drop(p,"left") continue end else j.foot=0 end
                if now>j.till then drop(p,"late") continue end if (p:GetAttribute("CarHealth") or 100)<=0 and now-j.at>4 then drop(p,"wreck") continue end
                if car then local d=((car-O-P.DROP)*V(1,0,1)) if d.Magnitude<150 and c.stars(p)>0 then if now-(j.told or 0)>12 then j.told=now tell(p,"tail") end
                    elseif abs(d.X)<4.6 and abs(d.Z)<8.5 and c.stars(p)==0 then if S.busyCrane() then if now-(j.told or 0)>8 then j.told=now tell(p,"wait") end else j.still=(j.still or 0)+.5 if j.still>=1 then deliver(p,j) end end else j.still=0 end end
            end end
    end
    function S.lose(p,why) local j=S.job[p] if j and (j.st=="drive" or why=="bust") then drop(p,why) end end
    function S.gone(p) if S.job[p] then drop(p,"left") end S.rest[p]=nil S.last[p]=nil end
    spot(P.BOARD*C(0,4,-2),"ListTake","ВЗЯТЬ ЗАКАЗ","СПИСОК ПОКУПАТЕЛЯ",13).Triggered:Connect(S.take)
    for i,g in ipairs(Est.GARAGES) do local q=spot(C(g.pad)*g.cf.Rotation*C(0,0,2),"ListLock","ВСКРЫТЬ ЗАМОК","ГАРАЖ",9,.3) q:SetAttribute("Garage",i) q.Triggered:Connect(function(p) local j=S.job[p] if j and j.g==i then S.lock(p) end end)
        local s=spot(g.car*C(5.4,3,0),"ListSit","СЕСТЬ ЗА РУЛЬ","МАШИНА ИЗ СПИСКА",11,.3) s:SetAttribute("Garage",i) s.Triggered:Connect(function(p) local j=S.job[p] if j and j.g==i then S.sit(p) end end) end
    net.OnServerEvent:Connect(function(p,what,a) if what=="hello" then send(p) elseif what=="pick" then S.picked(p,a==true) elseif what=="take" then S.take(p) elseif what=="stop" then drop(p,"left") end end)
    if not c.still then task.spawn(function() while true do task.wait(.5) local ok,err=pcall(S.tick) if not ok then warn("[NYD] the list: "..tostring(err)) task.wait(2) end end end) end
    return S
end
-- ================================================================================================ the device
-- c: G,R,Park,Rooms,breathe(),player,street,store,Motors,palette,estate (view of Riverdale),say(a,b,sec,color),chime(),go(place)
function P.client(c)
    local M,N=Enum.Material,Enum.NormalId local G,R,player=c.G,c.R,c.player local X=R.origin local O=C(X,0,0) local part,text=c.Park.part,c.Park.text local Est=require(script.Parent:WaitForChild("Riverdale"))
    local K=Quarter.client({G=G,R=R,Park=c.Park,Rooms=c.Rooms,breathe=c.breathe,P=P,name="NYDPort",beat=10,reach=1.5,look={Apron={0x7C7F81,M.Concrete},Way={0x44484C,M.Asphalt},Quay={0xC9A02C,M.Concrete,wall=true},Fence={0x6A7278,M.DiamondPlate,wall=true},Hut={0x4E6472,M.Metal,wall=true}}})
    local clock=c.now or function() return workspace:GetServerTimeNow() end local base,top=K.base,K.top local byId={} for i,m in ipairs(c.Motors) do byId[m.id]=m end
    for _,p in ipairs(base:GetChildren()) do if p.Name=="Q_Fence" then p.Transparency=.35 end end
    local function name(n) local q=P.LIST[n] local m=q and byId[q[1]] return q and q[2] or "?",m and ((m.title or m.name or "").." "..(m.series or "")) or "?" end K.name=name
    -- the gate, the hut with a window, the lines on the ground, the light masts
    for _,s in ipairs({-1,1}) do part(base,O*C(-3450+s*18,9,2342),V(2,18,2),0xC9A02C,M.Metal) end local b=part(base,O*C(-3450,19.4,2342),V(40,5,1.4),0x22384A,M.Metal) for _,f in ipairs({N.Front,N.Back}) do text(b,f,"REDWATER CONTAINER TERMINAL",0xF4F1E6,Enum.Font.GothamBlack,{ppu=22,far=900}) end
    part(base,O*C(-3500,5.4,2368.2),V(16,4,.3),0xFFE2A8,M.Neon) part(base,O*C(-3500,9.5,2362),V(26,.8,14),0xC9CCC8,M.Metal) for z=2390,3060,48 do part(base,O*C(P.LANE-13,.06,z),V(.6,.05,30),0xF2C83C) part(base,O*C(P.LANE+13,.06,z),V(.6,.05,30),0xF2C83C) end
    for _,x in ipairs({-3458,-3408}) do part(base,O*C(x,.1,2715),V(1.1,.16,740),0x4A4F54,M.Metal) end for _,z in ipairs({2470,2880,3060}) do local f=O*C(-3540,0,z) part(base,f*C(0,27,0),V(1.4,54,1.4),0x9AA2A8,M.Metal) local l=part(base,f*C(0,54,0),V(12,1.6,3),0xFFF3D6,M.Neon) K.night(l,60,1.6) end
    -- the board: twelve names, those that are done are crossed out
    local bf=O*P.BOARD part(base,bf*C(0,8.2,0),V(13,10.4,.8),0x2B2622,M.Wood) local paper=part(base,bf*C(0,8.2,-.45),V(12,9.6,.1),0xF1EAD6,M.SmoothPlastic) local gui=Instance.new("SurfaceGui") gui.Face=N.Front gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud gui.PixelsPerStud=34 gui.MaxDistance=160 gui.LightInfluence=1 gui.Parent=paper
    local head=Instance.new("TextLabel") head.BackgroundTransparency=1 head.Size=UDim2.new(1,0,0,42) head.Position=UDim2.fromOffset(0,4) head.Font=Enum.Font.SpecialElite head.TextScaled=true head.TextColor3=Color3.fromRGB(120,28,22) head.Text="СПИСОК" head.Parent=gui
    local rows={} for i=1,#P.LIST do local l=Instance.new("TextLabel") l.BackgroundTransparency=1 l.Size=UDim2.fromOffset(196,42) l.Position=UDim2.fromOffset(8+(i>6 and 200 or 0),50+(i-1)%6*45) l.Font=Enum.Font.SpecialElite l.TextSize=19 l.TextXAlignment=Enum.TextXAlignment.Left l.RichText=true l.TextColor3=Color3.fromRGB(36,32,30) l.Parent=gui rows[i]=l end
    K.done,K.round,K.job,K.wait=0,0,nil,0
    local function board() for i,l in ipairs(rows) do local a,m=name(i) local s=i..". "..a.."\n<font size=\"13\">"..m.."</font>" l.Text=i<=K.done and "<s>"..s.."</s>" or s l.TextTransparency=i<=K.done and .45 or 0 end end board()
    -- ---------- the crane: a trolley, four ropes, the spreader, the container
    local yel,dark=0xD9992A,0x3A4046 local trolley=part(base,O*C(P.LANE,92,P.BAY),V(9,3,11),dark,M.Metal) local cabin=part(base,O*C(P.LANE,86,P.BAY-10),V(6,6,6),0xDDE6EA,M.Glass) local spread=part(base,O*C(P.LANE,64,P.BAY),V(8,1.4,22),yel,M.Metal) local ropes={} for i=1,4 do ropes[i]=part(base,O*C(P.LANE,75,P.BAY),V(.2,20,.2),0x22262A,M.Metal) end
    local boxes={} local function box(kind) -- the models of the open and of the closed container, far bodies until they have come
        local e=boxes[kind] if e then return e end e={} boxes[kind]=e e.far=part(base,O*P.CAN.cf*C(0,4.8,0),V(24,9.6,9.4),0x7D2F26,M.CorrodedMetal) e.far.Name="Can_"..kind return e end
    local function put(kind,cf) local e=box(kind) if e.on~=(cf~=nil) or cf and e.at~=cf then e.on=cf~=nil e.at=cf local away=C(0,-600,0) local w=cf and O*cf or away e.far.CFrame=w*C(0,4.8,0) if e.m then for p,rel in pairs(e.rel) do p.CFrame=w*rel end end end end
    local function dress(kind) local e=box(kind) if e.m or e.busy then return end local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild(P.DATA[kind].model) if not src then return end e.busy=true
        local m=Instance.new("Model") m.Name="Port_"..kind local w=e.at and O*e.at or C(0,-600,0) if c.Rooms.dress(m,src,w)==0 then e.busy=nil m:Destroy() return end e.rel={} for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then e.rel[p]=w:ToObjectSpace(p.CFrame) end end m.Parent=top e.m=m e.far.Transparency=1 end
    local walls={} local function solid(open) if K.canOpen==open then return end K.canOpen=open R.space.clear(walls) walls={} for _,s in ipairs(P.DATA[open and "can_open" or "can"].solids) do R.space.add(O*P.CAN.cf*Quarter.frame(s),V(s.s[1],s.s[2],s.s[3]),M.Metal,nil,walls,true) end end solid(true)
    if K.solidParts==nil then K.solidParts={} for _,s in ipairs(P.DATA.can_open.solids) do local p=part(base,O*P.CAN.cf*Quarter.frame(s),V(s.s[1],s.s[2],s.s[3]),0,nil,{alpha=1}) p.CanCollide=true K.solidParts[#K.solidParts+1]=p end end
    function K.pose(t) -- t: seconds since the doors were shut, nil: nothing going on
        local y,x,at=64,P.LANE,nil if t and t<P.SHOW then y,x,at=P.crane(t) end
        trolley.CFrame=O*C(x,92.6,P.BAY) cabin.CFrame=O*C(x,87.6,P.BAY-9) spread.CFrame=O*C(x,y+.7,P.BAY) for i,r in ipairs(ropes) do local a,b=i%2==0 and 3 or -3,i>2 and 5 or -5 local len=91-y-1.4 r.Size=V(.2,len,.2) r.CFrame=O*C(x+a,y+1.4+len/2,P.BAY+b) end
        local gone=t~=nil and t<P.SHOW solid(not gone) put("can_open",(not gone) and P.CAN.cf or nil) if at then put("can",C(at)*P.CAN.cf.Rotation) elseif K.loaded then put("can",C(P.EDGE+30,P.STACKTOP,P.BAY)*P.CAN.cf.Rotation) else put("can",nil) end
        for _,p in ipairs(K.solidParts) do p.CanCollide=not gone or t<6.6 end
    end
    K.pose(nil)
    -- ---------- the car in the garage: only for whom it is meant
    local shown=nil local function hide() if shown then shown:Destroy() shown=nil K.shown=nil end end
    local function show(j) local id=P.LIST[j.n][1] local m=byId[id] if not m or not G.trafficModel3 then return end local ok,car=pcall(G.trafficModel3,m.asset.."_v3",c.palette[m.color or 1]) if ok and car then local pp=car.PrimaryPart car:PivotTo(O*Est.GARAGES[j.g].car) car.Name="ListCar" car.Parent=top shown=car K.shown=j.g end end
    local net=c.store:WaitForChild("ListNet",40) local on={}
    local function way() local j=K.job if not j then return end if j.st=="drive" then c.go({kind="mark",icon="●",name="ТЕРМИНАЛ REDWATER",p=V(X+P.IN.X,0,P.IN.Z)}) else local g=Est.GARAGES[j.g] c.go({kind="mark",icon="●",name="ГАРАЖ КОЛЛЕКЦИОНЕРА",p=V(X+g.street,0,g.z)}) end end K.way=way
    function on.state(n,r,j,wait) local was=K.job K.done,K.round,K.job,K.wait=n,r,j,clock()+(wait or 0) board() if not j then hide() end if j and (not was or was.st~=j.st) then way() end end
    function on.lock(level) if G.lock then G.lock.open({level=level,title="ГАРАЖ КОЛЛЕКЦИОНЕРА",done=function(ok) net:FireServer("pick",ok==true) end}) end end
    function on.open() c.say("ЗАМОК ОТКРЫТ","Садитесь за руль, пока охрана не проснулась",3.5,0x9BE36C) c.chime() end
    function on.noise() c.say("ОТМЫЧКА СЛОМАЛАСЬ","Вас услышали",3,0xFF6A4A) end
    function on.drive(n) hide() local a=name(n) c.say(a.." ВАША","Оторвитесь от полиции и загоните её в контейнер под краном. За царапины вычтут",5,0xFFC24A) end
    function on.tail() c.say("С ХВОСТОМ НЕЛЬЗЯ","Сначала оторвитесь от полиции",3,0xFF6A4A) end
    function on.wait() c.say("КРАН ЗАНЯТ","Подождите, пока он поставит контейнер",3,0xF1F5FB) end
    function on.lost(why) hide() c.say(why=="wreck" and "МАШИНА РАЗБИТА" or why=="late" and "ВРЕМЯ ВЫШЛО" or why=="bust" and "ВАС ВЗЯЛИ" or "МАШИНА ПОТЕРЯНА","Покупатель найдёт её снова. Заказ возьмите у доски в порту",4,0xFF6A4A) c.go(nil) end
    function on.won(n,sum,shape,prize) c.go(nil) local a=name(n) c.say(a.." УШЛА В МОРЕ","Состояние "..shape.."%   •   +$"..tostring(sum):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""),6,0x9BE36C) c.chime()
        if prize then task.delay(7,function() c.say("СПИСОК ЗАКРЫТ",prize=="car" and "Одну машину покупатель оставил вам: "..(byId[P.PRIZE] and byId[P.PRIZE].title or "").." "..(byId[P.PRIZE] and byId[P.PRIZE].series or "").." уже в гараже" or "Премия $60,000",7,0xFFC24A) end) end end
    function on.door(i,open) if c.estate then c.estate.door(i,open) end end
    function on.gone(i) if K.shown==i then hide() end end
    K.on=on if net then net.OnClientEvent:Connect(function(what,...) local f=on[what] if f then local ok,err=pcall(f,...) if not ok then warn("[NYD] the list: "..tostring(err)) end end end) net:FireServer("hello") end
    function K.pins(out) -- for the maps
        local j=K.job if j and j.st=="drive" then out[#out+1]={key="list",icon="mycar",color=0xFFC24A,name="КОНТЕЙНЕР ПОД КРАНОМ",x=X+P.DROP.X,z=P.DROP.Z} elseif j then local g=Est.GARAGES[j.g] local a=name(j.n) out[#out+1]={key="list",icon="mycar",color=0xFFC24A,name="СПИСОК: "..a,x=X+g.x,z=g.z}
        else local b_=P.BOARD.Position out[#out+1]={key="list",icon="star",color=0xFFC24A,name="СПИСОК: УГОН ИЗ КОЛЛЕКЦИЙ",x=X+b_.X,z=b_.Z} end end
    function K.prompt(q) -- which of the spots this player may use now
        local j=K.job if q.Name=="ListTake" then return j==nil elseif q.Name=="ListLock" then return j~=nil and j.st=="go" and j.g==q:GetAttribute("Garage") elseif q.Name=="ListSit" then return j~=nil and j.st=="open" and j.g==q:GetAttribute("Garage") end return true end
    local frame=0 local spots
    function K.step(eye,dt)
        frame+=1 K.tick(eye) local x,z=eye.X-X,eye.Z local j=K.job local close=(x-P.LANE)^2+(z-P.BAY)^2<1500^2
        if close then local t0=workspace:GetAttribute("NYDCrane") local t=t0 and clock()-t0 or nil if t and t>=P.SHOW then t=nil K.loaded=true end if t or K.moving~=(t~=nil) or frame%40==0 then K.moving=t~=nil K.pose(t) end if frame%30==7 then dress("can_open") elseif frame%30==17 then dress("can") end end
        if frame%20==5 then
            if j and j.st~="drive" then local g=Est.GARAGES[j.g] local d=(x-g.x)^2+(z-g.z)^2 if d<300^2 and not shown then show(j) elseif d>420^2 and shown then hide() end end
            spots=spots or workspace:FindFirstChild("NYDPortSpots") if spots then for _,p in ipairs(spots:GetChildren()) do local q=p:FindFirstChildOfClass("ProximityPrompt") if q then local ok=K.prompt(q) if q.Enabled~=ok then q.Enabled=ok end end end end
        end
    end
    return K
end
return P
