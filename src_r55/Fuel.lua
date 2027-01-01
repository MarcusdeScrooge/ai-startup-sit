-- R169. GASLIGHT: petrol stations one drives into. The pump is worked with one's own hands: choose the octane, take the nozzle, unscrew the cap, hold the
-- trigger and watch the figures run. 93 makes the engine stronger for five minutes. Nobody is ever left without petrol: the gauge is there for the eye.
local Fuel={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,floor,min,max,clamp,abs,sin,cos,exp=math.pi,math.floor,math.min,math.max,math.clamp,math.abs,math.sin,math.cos,math.exp
local M=Enum.Material
Fuel.ROOM="gas_station"
Fuel.LOTS={{lot=83,name="GASLIGHT",yaw=0,kerb=26.5,side=true},{lot=57,name="GASLIGHT WEST",yaw=pi/2,kerb=30}} -- the front of the model (+z) looks to the street
Fuel.PUMPS={{-46,4},{-6,4},{-46,30},{-6,30}} -- as in tools/rooms/gasstation.py
Fuel.GRADES={{id=87,name="REGULAR",price=3.19,k=1,color=0x1F5FB4},{id=89,name="PLUS",price=3.49,k=1.03,color=0x1F5FB4},{id=93,name="PREMIUM",price=3.99,k=1.07,color=0xC2281F}}
Fuel.LAST=300 Fuel.TANK=18
Fuel.byGrade={} for _,g in ipairs(Fuel.GRADES) do Fuel.byGrade[g.id]=g end
function Fuel.frame(R,s) local g=R.greens[s.lot] return C(R.origin+(g[1]+g[3])/2,.30,(g[2]+g[4])/2)*A(0,s.yaw,0) end
function Fuel.pumps(R) local t={} for i,s in ipairs(Fuel.LOTS) do local f=Fuel.frame(R,s) for k,p in ipairs(Fuel.PUMPS) do t[#t+1]={cf=f*C(p[1],0,p[2]),s=s,i=i,k=k} end end return t end
function Fuel.sum(grade,gallons) local g=Fuel.byGrade[grade] return g and max(1,floor(g.price*gallons+.5)) or nil end
-- ===================================================================== server
-- c: R,store,players(),rootOf(p),carAt,spend(p,sum,why) -> ok,note(p,text),Rooms
function Fuel.server(c)
    local R=c.R local S={done={}} local net=Instance.new("RemoteEvent") net.Name="FuelNet" net.Parent=c.store S.net=net
    local folder=Instance.new("Folder") folder.Name="NYDFuel" folder.Parent=workspace S.folder=folder
    for i,s in ipairs(Fuel.LOTS) do c.Rooms.raise(Fuel.ROOM,Fuel.frame(R,s),{parent=folder}).Name="Station"..i end
    local pumps=Fuel.pumps(R)
    function S.near(p) local at=p:GetAttribute("OnFoot")==true and c.rootOf(p) and c.rootOf(p).Position or c.carAt[p] if not at then return end for _,q in ipairs(pumps) do if ((q.cf.Position-at)*V(1,0,1)).Magnitude<26 then return q end end end
    function S.pay(p,grade,gallons)
        if type(grade)~="number" or type(gallons)~="number" or gallons~=gallons then return false end local g=Fuel.byGrade[grade] if not g then return false end
        gallons=clamp(gallons,0,Fuel.TANK) if gallons<.2 or not S.near(p) then return false end local now=os.clock() if now-(S.done[p] or -9)<3 then return false end S.done[p]=now
        local sum=Fuel.sum(grade,gallons) if not c.spend(p,sum,"fuel") then net:FireClient(p,"poor",sum) return false end
        p:SetAttribute("Octane",grade) p:SetAttribute("OctaneTill",g.k>1 and workspace:GetServerTimeNow()+Fuel.LAST or 0) net:FireClient(p,"paid",sum,grade) return true,sum
    end
    net.OnServerEvent:Connect(function(p,op,a,b) if op=="pay" then S.pay(p,a,b) end end)
    game:GetService("Players").PlayerRemoving:Connect(function(p) S.done[p]=nil end)
    return S
end
-- ===================================================================== on the device
-- c: G,R,player,street,store,Hands,Rooms,ui say(a,b,sec),car() -> v,body CFrame,dims,model,freeze(on),camera(),chime()
function Fuel.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street local K={} local net local X=R.origin
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
    local folder=Instance.new("Folder") folder.Name="NYDFuelView" folder.Parent=workspace K.folder=folder
    local function part(parent,cf,size,color,mat,o) o=o or {} local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth p.Size=size p.CFrame=cf p.Color=rgb(color) p.Material=mat or M.SmoothPlastic if o.shape then p.Shape=o.shape end p.Transparency=o.alpha or 0 p.Name=o.name or "Fuel" p.Parent=parent return p end
    -- ---------- the ground of the lots: the baked model stands on it
    local pumps=Fuel.pumps(R) K.pumps=pumps
    for i,s in ipairs(Fuel.LOTS) do
        local f=Fuel.frame(R,s) local g=R.greens[s.lot] local m=Instance.new("Model") m.Name="Lot"..i m.Parent=folder
        local w,d=g[3]-g[1],g[4]-g[2] if abs(s.yaw)>1 then w,d=d,w end
        part(m,f*C(0,-.25,0),V(w,.6,d),0x4A4D50,M.Asphalt)
        part(m,f*C(-26,.08,17),V(100,.1,52),0x9A9C9E,M.Concrete) for k=0,8 do part(m,f*C(-76+k*12.5,.135,17),V(.12,.02,52),0x5F6266) end for k=0,4 do part(m,f*C(-26,.135,-9+k*13),V(100,.02,.12),0x5F6266) end
        local out=s.side and {{-w/2-15,12,31,58}} or {} out[#out+1]={18,d/2+s.kerb/2+.5,92,s.kerb+1} for _,q in ipairs(out) do part(m,f*C(q[1],-.24,q[2]),V(q[3],.6,q[4]),0x4A4D50,M.Asphalt) end -- the ways over the pavement
        for k=0,5 do part(m,f*C(20+k*11,.07,-7),V(.3,.03,17),0xE6E1D2) end
        for _,a in ipairs({{-60,-9,1},{14,17,-1},{-60,43,1}}) do part(m,f*C(a[1],.15,a[2]),V(5,.03,.4),0xE6E1D2) for e=-1,1,2 do part(m,f*C(a[1]+a[3]*2.1,.15,a[2])*A(0,e*.7*a[3],0)*C(-a[3]*.9,0,0),V(2.2,.03,.4),0xE6E1D2) end end
        local data=c.Rooms.DATA[Fuel.ROOM] if data and R.space then for _,q in ipairs(data.solids) do if q.p[2]-q.s[2]/2<5 then R.space.add(f*(q.r and CFrame.new(q.p[1],q.p[2],q.p[3],table.unpack(q.r)) or C(q.p[1],q.p[2],q.p[3])),V(q.s[1],q.s[2],q.s[3]),M.Concrete,nil,nil,true) end end end
    end
    -- ---------- the button of a driver, the prompt of one on foot
    local gui=Instance.new("ScreenGui") gui.Name="NYDFuelUI" gui.ResetOnSpawn=false gui.DisplayOrder=60 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui") K.gui=gui
    local function corner(o,r) local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,r) u.Parent=o end
    local function button(parent,name,msg,color,ink) local b=Instance.new("TextButton") b.Name=name b.AutoButtonColor=true b.BorderSizePixel=0 b.BackgroundColor3=rgb(color) b.TextColor3=rgb(ink) b.Font=Enum.Font.GothamBlack b.TextSize=17 b.Text=msg b.Selectable=false b.Parent=parent corner(b,12) return b end
    local go=button(gui,"Go","ЗАПРАВИТЬ МАШИНУ",0xF2A32C,0x16264A) go.AnchorPoint=Vector2.new(.5,1) go.Position=UDim2.new(.5,0,1,-118) go.Size=UDim2.fromOffset(250,46)
    local spot=part(folder,C(0,-900,0),V(1,1,1),0,nil,{alpha=1,name="PumpSpot"}) local prompt=Instance.new("ProximityPrompt") prompt.Name="Fuel" prompt.ActionText="Заправить" prompt.ObjectText="Колонка" prompt.MaxActivationDistance=10 prompt.HoldDuration=.2 prompt.RequiresLineOfSight=false prompt.Style=Enum.ProximityPromptStyle.Custom prompt.Enabled=false prompt.Parent=spot K.prompt=prompt
    -- ---------- the scene
    local scene=nil K.scene=function() return scene end
    local function lcd(q,z) -- the running figures on the face of the pump
        local p=part(folder,q.cf*A(0,z<0 and pi or 0,0)*C(0,5.95,1.05),V(2.2,1.45,.02),0xB9C7A4,nil,{name="LCD"}) local s=Instance.new("SurfaceGui") s.Face=Enum.NormalId.Back s.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud s.PixelsPerStud=150 s.LightInfluence=.25 s.Brightness=1.2 s.Parent=p
        local t={p=p} local bg=Instance.new("Frame") bg.Size=UDim2.fromScale(1,1) bg.BorderSizePixel=0 bg.BackgroundColor3=rgb(0xB4C49C) bg.Parent=s
        local function line(y,h,name,cap) local a=Instance.new("TextLabel") a.BackgroundTransparency=1 a.Position=UDim2.fromOffset(12,y) a.Size=UDim2.fromOffset(306,h) a.Font=Enum.Font.Code a.TextSize=h*.95 a.TextColor3=rgb(0x141A12) a.TextXAlignment=Enum.TextXAlignment.Right a.Text="0.00" a.Name=name a.Parent=bg
            local b=Instance.new("TextLabel") b.BackgroundTransparency=1 b.Position=UDim2.fromOffset(12,y) b.Size=UDim2.fromOffset(160,20) b.Font=Enum.Font.GothamBold b.TextSize=17 b.TextColor3=rgb(0x3C4634) b.TextXAlignment=Enum.TextXAlignment.Left b.Text=cap b.Parent=bg return a end
        t.sum=line(6,78,"Sum","ДОЛЛАРЫ") t.gal=line(86,64,"Gal","ГАЛЛОНЫ") t.price=line(152,54,"Price","ЗА ГАЛЛОН") return t
    end
    local function nozzle(f) local m=Instance.new("Model") m.Name="Nozzle" m.Parent=f local list={} local function b(cf,s,col,mat,shape) list[#list+1]={part(m,C(),s,col,mat,{shape=shape}),cf} end
        b(C(0,.02,-.25),V(.30,.34,.95),0xC2281F) b(C(0,.0,-1.05)*A(0,pi/2,0),V(.85,.17,.17),0xB9BDC2,M.Metal,Enum.PartType.Cylinder) b(C(0,-.12,-1.55)*A(0,pi/2,0)*A(0,0,.35),V(.45,.15,.15),0xB9BDC2,M.Metal,Enum.PartType.Cylinder) b(C(0,-.38,.22)*A(.35,0,0),V(.22,.75,.28),0x1B1D21) b(C(0,-.42,-.28),V(.07,.07,.75),0xB9BDC2,M.Metal) b(C(0,-.26,-.20)*A(.5,0,0),V(.09,.34,.10),0x8D9196,M.Metal) b(C(0,.0,.42)*A(0,pi/2,0),V(.5,.24,.24),0x1B1D21,nil,Enum.PartType.Cylinder)
        return {m=m,list=list,set=function(s,cf) s.cf=cf for _,q in ipairs(list) do q[1].CFrame=cf*q[2] end end} end
    local function hose(f) local l={} for i=1,14 do l[i]=part(f,C(0,-900,0),V(.5,.2,.2),0x17181B,nil,{shape=Enum.PartType.Cylinder}) end
        return function(a,b) local d=(b-a).Magnitude local low=(a+b)/2-V(0,min(3.4,1.2+d*.16),0) local q=a for i,p in ipairs(l) do local t=i/#l local n=a:Lerp(low,t):Lerp(low:Lerp(b,t),t) local e=n-q p.Size=V(e.Magnitude+.06,.2,.2) if e.Magnitude>.01 then p.CFrame=CFrame.lookAt((q+n)/2,n)*A(0,pi/2,0) end q=n end end end
    local function wanted(v) return clamp(1-Fuel.level(v),.08,1)*Fuel.TANK end K.wanted=wanted
    local function sound(name,vol,loop) return scene and G.work and G.work(name,scene.lcd.p,vol,loop) or nil end
    function K.start(q)
        if scene or not q then return false end local v,body,dims,model=c.car() if not v or not body or abs(v.speed or 0)>7 then return false end
        local side=(q.cf:PointToObjectSpace(body.Position)).Z>=0 and 1 or -1 -- the face of the pump that looks at the car
        local f=Instance.new("Folder") f.Name="FuelScene" f.Parent=folder
        local face=q.cf*A(0,side<0 and pi or 0,0) local l=body:PointToObjectSpace(q.cf.Position) local sx=l.X>=0 and 1 or -1 -- the flank of the car next to the pump
        local w,h=dims.width/2,dims.height local z=(dims.rear or 7)-3.5 local y=max(h*.62,min(3.3,h*.76)) local from=body*C(sx*(w+4),y,z).Position local out=body:VectorToWorldSpace(V(sx,0,0)) local at=body*C(sx*(w-.1),y,z).Position local n=out
        do local p=RaycastParams.new() p.FilterType=Enum.RaycastFilterType.Include p.FilterDescendantsInstances={model} for _,dy in ipairs({0,-.3,.3,-.6,-1}) do local hit=model and workspace:Raycast(from+V(0,dy,0),-out*(w+4),p) if hit then at=hit.Position n=(hit.Normal+out).Unit break end end end
        local cap=CFrame.lookAt(at,at+n) -- -z looks out of the car
        local ring=part(f,cap*C(0,0,.02)*A(0,pi/2,0),V(.12,.78,.78),0x15171A,nil,{shape=Enum.PartType.Cylinder}) local hole=part(f,cap*C(0,0,-.05)*A(0,pi/2,0),V(.1,.44,.44),0x050506,nil,{shape=Enum.PartType.Cylinder}) local lid=part(f,cap*C(0,0,-.16)*A(0,pi/2,0),V(.2,.56,.56),0x23262B,nil,{shape=Enum.PartType.Cylinder}) local grip=part(f,cap*C(0,0,-.33),V(.44,.12,.14),0x3A3E45) local strap=part(f,cap,V(.05,.5,.02),0x15171A)
        scene={q=q,f=f,face=face,side=side,cap=cap,lid=lid,grip=grip,strap=strap,n=n,phase="choose",t0=os.clock(),want=wanted(v),gal=0,v=v,lcd=lcd(q,side),nozzle=nozzle(f),hose=hose(f),cradle=face*C(1.72,3.72,.45)*A(.35,pi,0),out=face*C(1.62,6.6,.3).Position,cam=nil,turn=0}
        for _,o in ipairs({scene.lcd.p}) do o.Parent=f end scene.nozzle:set(scene.cradle) scene.lcd.price.Text="0.00"
        c.freeze(true) G.photoOn=true if G.photo and G.photo.veil then G.photo.veil(gui) end local cam=c.camera() cam.CameraType=Enum.CameraType.Scriptable scene.fov=cam.FieldOfView scene.from=cam.CFrame
        gui.Enabled=true go.Visible=false K.panel() return true
    end
    function K.stop(how)
        if not scene then return end local s=scene scene=nil s.f:Destroy() c.Hands.drop() G.photoOn=nil if G.photo and G.photo.veil then G.photo.veil(nil) end c.camera().FieldOfView=s.fov c.freeze(false) for _,x in ipairs(gui:GetChildren()) do if x~=go then x:Destroy() end end gui.Enabled=false go.Visible=true K.again=os.clock()+2.5
        if how=="left" and c.say then c.say("ЗАПРАВКА ОТМЕНЕНА",nil,2) end
    end
    function K.choose(id) local g=Fuel.byGrade[id] if not scene or scene.phase~="choose" or not g then return end scene.grade=g scene.phase="press" scene.t0=os.clock() scene.index=table.find({87,89,93},id) scene.lcd.price.Text=string.format("%.2f",g.price) sound("key",.35) K.panel() end
    function K.press(on) if scene and scene.phase=="pour" then scene.hold=on end end
    function K.panel()
        for _,x in ipairs(gui:GetChildren()) do if x~=go then x:Destroy() end end if not scene then return end
        local vp=c.camera().ViewportSize local U=clamp(min(vp.X,vp.Y)/390,.8,1.5)
        local foot=Instance.new("Frame") foot.Name="Foot" foot.BackgroundTransparency=1 foot.AnchorPoint=Vector2.new(.5,1) foot.Position=UDim2.new(.5,0,1,-22*U) foot.Size=UDim2.fromOffset(min(vp.X-32,360*U),96*U) foot.Parent=gui
        local x=button(gui,"Leave","×",0x1B222B,0xFFFFFF) x.TextSize=26*U x.Position=UDim2.new(1,-62*U,0,16*U) x.Size=UDim2.fromOffset(44*U,44*U) x.Activated:Connect(function() K.stop("left") end)
        local w=foot.Size.X.Offset
        if scene.phase=="choose" then for i,g in ipairs(Fuel.GRADES) do local b=button(foot,"G"..g.id,"",g.color,0xFFFFFF) local bw=(w-16*U)/3 b.Position=UDim2.fromOffset((i-1)*(bw+8*U),0) b.Size=UDim2.fromOffset(bw,88*U)
                local function t(y,h,msg,size,col) local l=Instance.new("TextLabel") l.BackgroundTransparency=1 l.Position=UDim2.fromOffset(0,y*U) l.Size=UDim2.new(1,0,0,h*U) l.Font=Enum.Font.GothamBlack l.TextSize=size*U l.TextColor3=rgb(col or 0xFFFFFF) l.Text=msg l.Parent=b end
                t(6,34,tostring(g.id),30) t(40,18,string.format("$%.2f",g.price),14) t(60,18,g.k>1 and "+"..floor((g.k-1)*100+.5).."% тяги" or "обычный",12,g.k>1 and 0xFFE08A or 0xD5E2F5) b.Activated:Connect(function() K.choose(g.id) end) end
        elseif scene.phase=="pour" then local b=button(foot,"Hold","ДЕРЖИТЕ, ЧТОБЫ ЗАЛИВАТЬ",0xF2A32C,0x16264A) b.TextSize=17*U b.Position=UDim2.fromOffset(0,38*U) b.Size=UDim2.fromOffset(w,58*U)
            local bar=Instance.new("Frame") bar.Name="Bar" bar.BorderSizePixel=0 bar.BackgroundColor3=rgb(0x1B222B) bar.Position=UDim2.fromOffset(0,4*U) bar.Size=UDim2.fromOffset(w,10*U) bar.Parent=foot corner(bar,5) local fill=Instance.new("Frame") fill.Name="Fill" fill.BorderSizePixel=0 fill.BackgroundColor3=rgb(0x86E58C) fill.Size=UDim2.fromScale(scene.gal/scene.want,1) fill.Parent=bar corner(fill,5) scene.fill=fill local l=Instance.new("TextLabel") l.Name="Figures" l.BackgroundTransparency=1 l.Position=UDim2.fromOffset(0,-26*U) l.Size=UDim2.fromOffset(w,26*U) l.Font=Enum.Font.GothamBlack l.TextSize=20*U l.TextColor3=Color3.new(1,1,1) l.TextStrokeTransparency=.5 l.Text="$0.00   •   0.00 ГАЛ" l.Parent=foot scene.figures=l
            b.InputBegan:Connect(function(o) if o.UserInputType==Enum.UserInputType.Touch or o.UserInputType==Enum.UserInputType.MouseButton1 then K.press(true) end end) b.InputEnded:Connect(function(o) if o.UserInputType==Enum.UserInputType.Touch or o.UserInputType==Enum.UserInputType.MouseButton1 then K.press(false) end end)
        end
    end
    local function ease(u) u=clamp(u,0,1) return u*u*(3-2*u) end
    local NEXT={press="take",take="carry",carry="open",open="insert",insert="pour",done="back",back="end"} local TIME={press=.7,take=.6,carry=1.15,open=.95,insert=.5,done=.7,back=1.0}
    -- every frame, after the camera of the game: the eyes, the hands, the nozzle
    function K.frame(camera,dt)
        local s=scene if not s then return end local now=os.clock() local u=TIME[s.phase] and clamp((now-s.t0)/TIME[s.phase],0,1) or 0 local e=ease(u)
        local v=s.v v.speed=0
        local atPump=CFrame.lookAt(s.face*V(.55,6.15,5.1),s.face*V(.35,4.9,.9)) local away=s.cap.Position+s.n*3.7+V(0,1.5,0)+s.n:Cross(V(0,1,0))*(-.9) local atCar=CFrame.lookAt(away,s.cap.Position+V(0,.05,0))
        local eye=(s.phase=="choose" or s.phase=="press" or s.phase=="take") and atPump or s.phase=="carry" and atPump:Lerp(atCar,e) or s.phase=="back" and atCar:Lerp(atPump,e) or atCar
        s.eye=s.eye and s.eye:Lerp(eye,1-exp(-min(dt,.1)*11)) or s.from:Lerp(eye,.5) camera.CameraType=Enum.CameraType.Scriptable camera.FieldOfView=62 camera.CFrame=s.eye*C(sin(now*1.1)*.012,sin(now*1.7)*.014,0)
        local cam=camera.CFrame local tip=C(0,0,1.62) -- from the end of the spout to the hand
        local plug=CFrame.lookAt(s.cap.Position-s.n*-.25,s.cap.Position-s.n*2,V(0,1,0))*A(.12,0,0) -- the nozzle in the neck of the tank: -z goes into the car
        local seat=plug*C(0,0,.95)
        local function hand(cf,roll,k) c.Hands.hold("R",cam,cf*V(0,-.42,.28),roll or 0,k) end
        if s.phase=="choose" then s.nozzle:set(s.cradle) c.Hands.hold("R",cam,cam*V(.85,-.95,-2.2),.2,.9)
        elseif s.phase=="press" then local b=s.face*V(-.82+(s.index-1)*.82,3.72,1.12) local k=sin(u*pi) local from=cam*V(.85,-.95,-2.2) c.Hands.hold("R",cam,from:Lerp(b+s.face.ZVector*.45,k),.2,.95) s.nozzle:set(s.cradle)
        elseif s.phase=="take" then s.nozzle:set(s.cradle) local p=s.cradle*V(0,-.42,.28) c.Hands.hold("R",cam,(cam*V(.85,-.95,-2.2)):Lerp(p,e),0,.95)
        elseif s.phase=="carry" then local w=cam*C(.55,-.62,-2.3)*A(.1,.25,0) local cf=s.cradle:Lerp(w,ease(u*1.8)) s.nozzle:set(cf) hand(cf)
        elseif s.phase=="open" then local w=cam*C(.62,-.72,-2.2)*A(.1,.25,0) s.nozzle:set(w) hand(w) local a=ease((u-.15)/.6) s.turn=a*pi*1.6 local off=ease((u-.72)/.28) local l=Fuel.cap(s,off,s.turn) s.lid.CFrame=l*A(0,pi/2,0) s.grip.CFrame=l*C(0,0,-.17) c.Hands.hold("L",cam,l*V(0,0,-.42),-s.turn*.5,ease(u/.2))
        elseif s.phase=="insert" then local w=cam*C(.62,-.72,-2.2)*A(.1,.25,0) local cf=w:Lerp(seat,e) s.nozzle:set(cf) hand(cf) c.Hands.hold("L",cam,s.cap*V(.62,-.5,-.8),-2.4,1-e)
        elseif s.phase=="pour" then if s.left==nil then s.left=true c.Hands.drop("L") end local shake=s.hold and V(sin(now*61),cos(now*53),0)*.004 or V() local cf=seat+shake s.nozzle:set(cf) hand(cf)
            if s.hold then s.gal=min(s.want,s.gal+dt*s.want/4.2) end s.lcd.gal.Text=string.format("%.3f",s.gal) s.lcd.sum.Text=string.format("%.2f",s.gal*s.grade.price) if s.fill then s.fill.Size=UDim2.fromScale(s.gal/s.want,1) end
            if s.hold and not s.hum then s.hum=sound("pump",.4,true) elseif not s.hold and s.hum then s.hum:Destroy() s.hum=nil end if s.figures then s.figures.Text=string.format("$%.2f   •   %.2f ГАЛ",s.gal*s.grade.price,s.gal) end
            if s.gal>=s.want-.0005 then s.hold=false if s.hum then s.hum:Destroy() s.hum=nil end sound("clack",.6) s.phase="done" s.t0=now K.panel() v.fuelAt=v.distance or 0 if net then net:FireServer("pay",s.grade.id,s.gal) end end
        elseif s.phase=="done" then local cf=seat:Lerp(cam*C(.55,-.62,-2.3)*A(.1,.25,0),e) s.nozzle:set(cf) hand(cf) local l=Fuel.cap(s,1-e,(1-e)*pi*1.6) s.lid.CFrame=l*A(0,pi/2,0) s.grip.CFrame=l*C(0,0,-.17)
        elseif s.phase=="back" then local w=cam*C(.55,-.62,-2.3)*A(.1,.25,0) local cf=w:Lerp(s.cradle,ease((u-.35)/.6)) s.nozzle:set(cf) hand(cf,0,1) end
        s.hose(s.out,s.nozzle.cf*V(0,0,.66))
        if u>=1 and NEXT[s.phase] then s.phase=NEXT[s.phase] s.t0=now if s.phase=="take" or s.phase=="insert" or s.phase=="back" then sound("lift",.4) elseif s.phase=="open" then sound("cap",.5) end if s.phase=="end" then K.stop() elseif s.phase=="pour" then K.panel() end end
    end
    -- the figures on the screen while one pours: read from the scene by the test too
    function K.reading() return scene and scene.gal,scene and scene.grade and scene.gal*scene.grade.price end
    -- ---------- a few times a second: is a pump near, how strong is the petrol in the tank
    local tick=0
    function K.tick(at,dt)
        tick-=dt if tick>0 then return end tick=.16 local v,body=c.car() if v then local till=player:GetAttribute("OctaneTill") or 0 local g=Fuel.byGrade[player:GetAttribute("Octane")] v.octane=g and till>workspace:GetServerTimeNow() and g.k or nil end
        if scene then if player:GetAttribute("Jail") then K.stop() end return end
        local best,bd if body and not (G.limbo or G.purchase or G.photoOn) and os.clock()>(K.again or 0) then for _,q in ipairs(pumps) do local d=((q.cf.Position-body.Position)*V(1,0,1)).Magnitude if d<15 and (not bd or d<bd) then best,bd=q,d end end end K.near=best
        local foot=street.on local show=best~=nil and not foot and abs(v.speed or 0)<6 if gui.Enabled~=show then gui.Enabled=show end go.Visible=true
        local on=best~=nil and foot and not street.menu and ((best.cf.Position-at)*V(1,0,1)).Magnitude<16 if on then spot.CFrame=best.cf*C(0,4,0) end if prompt.Enabled~=on then prompt.Enabled=on end
    end
    go.Activated:Connect(function() K.start(K.near) end) prompt.Triggered:Connect(function() K.start(K.near) end)
    task.spawn(function() net=c.store:WaitForChild("FuelNet",60) if net then net.OnClientEvent:Connect(function(op,a,b) if op=="paid" then local g=Fuel.byGrade[b] c.say("ПОЛНЫЙ БАК  •  $"..a,g and g.k>1 and g.id.."-й: +"..floor((g.k-1)*100+.5).."% ТЯГИ НА 5 МИНУТ" or nil,4) elseif op=="poor" then c.say("НЕ ХВАТАЕТ ДЕНЕГ",nil,3) end end) end end)
    G.fuel=K return K
end
-- where the lid is: off 0 on the neck .. 1 hanging beside it on its strap
function Fuel.cap(s,off,turn)
    local l=s.cap*C(off*.62,-off*.5,-.16-sin(off*pi)*.3+off*.02)*A(0,0,turn) local a,b=s.cap.Position,l.Position local d=b-a
    if d.Magnitude>.3 then s.strap.Size=V(.06,.02,d.Magnitude) s.strap.CFrame=CFrame.lookAt((a+b)/2+s.n*.08,b+s.n*.08) s.strap.Transparency=0 else s.strap.Transparency=1 end return l
end
function Fuel.level(v) return max(.1,1-.9*min(1,((v.distance or 0)-(v.fuelAt or -70000))/170000)) end
return Fuel
