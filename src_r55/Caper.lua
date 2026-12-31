-- R163. THE BIG JOBS: long robberies in several parts, each begun and ended by a film. The owner: "missions not of one minute, scenes like pieces of a
-- film, more to steal from the museum". The first one: THE NIGHT IN THE MUSEUM: the van of the electricians out of the port, three switches round the
-- block, over the roof into the dark halls, past the torches to the golden sun, then the long way round through the whole house and out of town.
-- The server owns the steps, the places, the time and the money; whoever stands in the way lives on the device of the player (module Crew).
local Caper={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,min,max,pi,sin,cos,clamp,abs=math.floor,math.min,math.max,math.pi,math.sin,math.cos,math.clamp,math.abs
Caper.DATA=require(script.Parent:WaitForChild("CaperData"))
local function money(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end Caper.money=money
-- ---- the museum. HOUSE is its frame (module Museum): local x along the front, +z the front, the floor at 3.4
local Mu=require(script.Parent:WaitForChild("Museum")) local HOUSE,FY=Mu.HOUSE,Mu.FY
local museum={id="museum",name="НОЧЬ В МУЗЕЕ",who="Blik",whoName="БЛИК",pay=140000,quiet=30000,fine=5000,rest=1200,keep=4,last=7,
    at=V(1392,0,-336),turn=pi/2, -- where she waits: on the path of the garden beside the museum
    van={V(-3530,0,2740),.35},drop=V(1339,0,-482),dropYaw=.05,boxes={{V(1398,0,-362),pi},{V(1548,0,-560),0},{V(1397,0,-580),pi*.5}},time=85,
    rope=V(72,FY,5),sun=V(92,FY,-36),out=V(0,FY,-56),curb=V(1560,0,-484),fast="street_gourami",port=V(-3432,0,2700),bag=5,
    loot={{"«ВЕЧЕР НА РЕКЕ»",9000,V(82,11.8,-59.9),0,11,8.4},{"«БЕЛАЯ ЛОШАДЬ»",12000,V(109.9,11.8,-28),-pi/2,11,8},{"«САД»",6000,V(66,11.8,41.9),pi,11,8},{"«СТАРЫЙ ПИРС»",7000,V(50,11.8,-9.1),0,12,8},
        {"«ЗИМНИЙ МОСТ»",10000,V(-84,11.8,41.9),pi,9,9},{"«ДВЕ СЕСТРЫ»",14000,V(-70,11.8,-9.1),0,12,8},{"«ТИХИЙ ДОМ»",8000,V(-62,11.8,-59.9),0,11,8.4},{"«КРАСНЫЙ СТОЛ»",16000,V(24,11.8,-59.9),0,9,8.4}},
    rounds={{{104,34},{58,34}},{{58,-18},{58,-48}},{{106,-51},{76,-52},{76,-22}}}, -- three torches
    help={{gun="pistol",at={60,26},from={35,20}},{gun="rifle",at={84,30},from={35,20}},{gun="pistol",at={46,2},from={35,20}}}, -- who comes when it gets loud before the sun is taken
    rooms={ -- the way out: a room begins when he crosses the line, and is done when nobody is left in it
        {name="ЦЕНТРАЛЬНЫЙ ЗАЛ",to={20,20},on=function(l) return l.X<44 and l.Z>-9 end,men={{"pistol",-28,22},{"rifle",6,34},{"pistol",-12,34},{"shotgun",14,2},{"pistol",-24,4}}},
        {name="ЗАПАДНЫЙ ЗАЛ",to={-60,20},on=function(l) return l.X<-26 and l.Z>-9 end,men={{"pistol",-60,30},{"rifle",-92,34},{"rifle",-102,0},{"shotgun",-52,0},{"pistol",-84,14}}},
        {name="ДАЛЬНИЙ ЗАЛ",to={-90,-24},on=function(l) return l.X<-36 and l.Z<4 end,men={{"rifle",-62,-20},{"pistol",-92,-50},{"shotgun",-44,-52},{"pistol",-104,-24}}},
        {name="СОКРОВИЩНИЦА",to={-10,-44},on=function(l) return l.X>-42 and l.X<34 and l.Z<-14 end,men={{"rifle",-20,-24},{"rifle",22,-28},{"pistol",26,-52}},boss={"rifle",10,-50}}}}
function museum.house(X) return C(X,0,0)*HOUSE end
museum.falls={[4]=true,[5]=true}
local Flight=require(script.Parent:WaitForChild("Flight")) Caper.Flight=Flight -- R164: the second job
Caper.JOBS={museum,Flight.JOB} Caper.byId={museum=museum,flight=Flight.JOB}
Caper.THUGS={{"pistol",-3520,2700},{"rifle",-3500,2765},{"pistol",-3545,2790},{"shotgun",-3470,2720},{"rifle",-3452,2680},{"pistol",-3556,2690},{"pistol",-3536,2668}}
function Caper.clean(t) t=type(t)=="table" and t or {} local o={} for _,j in ipairs(Caper.JOBS) do local q=type(t[j.id])=="table" and t[j.id] or {} o[j.id]={n=clamp(floor(tonumber(q.n) or 0),0,9999),t=max(0,floor(tonumber(q.t) or 0)),k=tonumber(q.k) or 0} end return o end
function Caper.sum(j,q) -- what the job brings: its price, the bonus of silence, what is in the bag, what every fall costs
    local loot,n=0,0 for i in pairs(q.loot or {}) do loot+=j.loot[i] and j.loot[i][2] or 0 n+=1 end return max(0,j.pay+(q.loud and 0 or j.quiet or 0)+(q.bonus or 0)+loot-min(5,q.downs or 0)*j.fine),loot,n
end
-- ================================================================================================ the server
-- c: R,store,rootOf(p),carAt,leave(p,cf),give(p,id,pos,yaw),arm(p),pay(p,sum,why),stars(p),setStars(p,n),ready(p),life(p),touch(p),event(p,kind),note(p,text),now,time
function Caper.server(c)
    local R=c.R local X=R.origin local now,time=c.now or os.clock,c.time or os.time local S={on=setmetatable({},{__mode="k"}),errors=0} local net=Instance.new("RemoteEvent") net.Name="CaperNet" net.Parent=c.store S.net=net
    local function tell(p,...) if c.tell then c.tell(p,...) else net:FireClient(p,...) end end
    local function book(p,id) local l=c.life(p) if not l then return end l.cap=Caper.clean(l.cap) return l.cap[id] end S.book=book
    local function place(p) local r,h=c.rootOf(p) if not r or not h or h.Health<=0 then return end if p:GetAttribute("OnFoot")==true then return r.Position,true end return c.carAt[p] or r.Position,false end
    local function flat(a,b) return (V(a.X-b.X,0,a.Z-b.Z)).Magnitude end
    function S.show(p) local out={} for _,j in ipairs(Caper.JOBS) do local b=book(p,j.id) out[j.id]={n=b and b.n or 0,left=b and max(0,b.t+j.rest-time()) or 0,k=b and b.k or 0} end tell(p,"book",out) end
    local enter,word,tick={museum={},flight={}},{museum={},flight={}},{museum={},flight={}}
    local function go(p,n) local q=S.on[p] if not q then return end q.step,q.t,q.near=n,now(),nil p:SetAttribute("Caper",q.id..":"..n) local j=Caper.byId[q.id]
        if n==j.keep then local b=book(p,q.id) if b and b.k~=n then b.k=n c.touch(p) end end local f=enter[q.id][n] if f and f(p,q,j)==false then S.lose(p,"off") return end tell(p,"step",q.id,n,q.loot,q.loud==true) end S.go=go
    function S.start(p,id)
        local j=Caper.byId[id] if not j then return false end if S.on[p] then c.note(p,"ВЫ УЖЕ НА ДЕЛЕ") return false end local at,foot=place(p) if not at or not foot or flat(at,V(X+j.at.X,0,j.at.Z))>45 then return false end
        local ok,why=c.ready(p) if not ok then c.note(p,why or "СЕЙЧАС НЕ ВРЕМЯ") return false end local b=book(p,id) if not b then return false end local left=b.t+j.rest-time() if left>0 then c.note(p,"ОБ ЭТОМ ЕЩЁ ПИШУТ В ГАЗЕТАХ  •  "..math.ceil(left/60).." МИН") return false end
        S.on[p]={id=id,step=0,t=now(),loot={},box={},downs=0} if c.event then c.event(p,"caper") end if b.k>=j.keep then go(p,b.k) else tell(p,"film",id) go(p,1) end return true
    end
    function S.lose(p,why) local q=S.on[p] if not q then return false end S.on[p]=nil p:SetAttribute("Caper",nil) p:SetAttribute("InScene",nil) tell(p,"lost",q.id,why) S.show(p) return true end
    function S.word(p,op,a) local q=S.on[p] if op=="start" then return S.start(p,a) elseif op=="book" then return S.show(p) elseif not q then return false elseif op=="quit" then return S.lose(p,"quit") end
        local J=Caper.byId[q.id] if op=="loud" then if J.quiet and q.step==4 then q.loud=true end return true elseif op=="down" then if J.falls[q.step] and now()-(q.fell or -9)>4 then q.fell=now() q.downs+=1 end return true end
        local f=word[q.id][op] if f then return f(p,q,Caper.byId[q.id],a) end return false end
    local function done(p,q,j) local sum,loot,n=Caper.sum(j,q) local b=book(p,q.id) if b then b.n+=1 b.t=time() b.k=0 c.touch(p) end S.on[p]=nil p:SetAttribute("Caper",nil) p:SetAttribute("InScene",nil) c.pay(p,sum,"caper") if c.event then c.event(p,"caper_done") end tell(p,"done",q.id,sum,loot,n,not q.loud,q.downs,b and b.n or 1,q.bonus or 0) S.show(p) end S.done=done
    -- ---------------- the night in the museum
    do local E,W,T=enter.museum,word.museum,tick.museum local function H(v) return (museum.house(X)*C(v)).Position end S.at=H
        local function near(p,v,r) local at,foot=place(p) return at~=nil and foot and (at-v).Magnitude<r end
        E[1]=function(p) c.arm(p) end
        W.van=function(p,q,j) if q.step~=1 or not q.near or now()-q.near<(q.again and 0 or 10) or not near(p,V(X,3,0)+j.van[1],30) then return false end if not c.give(p,"street_sprinter",V(X,.1,0)+j.van[1],j.van[2]) then return false end go(p,2) return true end
        T[1]=function(p,q,j,at) if not q.near and flat(at,V(X,0,0)+j.van[1])<85 then q.near=now() end end
        T[2]=function(p,q,j,at,foot,t) local van=p:GetAttribute("NYDOwnDriving")=="street_sprinter" if van then q.lost=nil if not foot and flat(at,V(X,0,0)+j.drop)<34 then go(p,3) end elseif t-q.t>4 then q.lost=q.lost or t if t-q.lost>25 then q.again=true c.note(p,"ФУРГОН ПОТЕРЯН  •  В ПОРТУ СТОИТ ВТОРОЙ") go(p,1) q.near=t end end end
        W.box=function(p,q,j,i) local b=type(i)=="number" and j.boxes[i] if q.step~=3 or not b or q.box[i] or not near(p,V(X,3,0)+b[1],20) then return false end q.box[i]=true q.first=q.first or now() local n=0 for _ in pairs(q.box) do n+=1 end tell(p,"box",i,n,max(0,j.time-(now()-q.first))) if n>=#j.boxes then go(p,4) end return true end
        E[3]=function(p,q) q.box,q.first={},nil end
        T[3]=function(p,q,j,_,_,t) if q.first and t-q.first>j.time then q.box,q.first={},nil tell(p,"box",0,0,0) end end
        local function inside(p,v,yaw) return c.leave(p,museum.house(X)*C(v.X,FY+3.2,v.Z)*A(0,yaw or 0,0)) end
        E[4]=function(p,q,j) p:SetAttribute("InScene",true) q.loot,q.loud,q.downs={},nil,0 c.setStars(p,0) return inside(p,j.rope,pi) end
        local function back(p,q,j,at,_,t) if at.Y<-20 or flat(at,H(V(0,0,-8)))>150 then q.gone=q.gone or t if t-q.gone>3 then q.gone=nil inside(p,q.step==4 and j.rope or V(80,0,-24),pi) end else q.gone=nil end end T[4]=back T[5]=function(p,q,j,at,foot,t) if q.out then if t-q.out>22 then go(p,6) end return end back(p,q,j,at,foot,t) end
        W.took=function(p,q,j) if q.step~=4 or now()-q.t<14 or not near(p,H(j.sun),16) then return false end go(p,5) return true end
        W.loot=function(p,q,j,i) local l=type(i)=="number" and j.loot[i] if not l or q.loot[i] or q.step~=4 and q.step~=5 or not near(p,H(l[3]),22) then return false end local n=0 for _ in pairs(q.loot) do n+=1 end if n>=j.bag then c.note(p,"СУМКА ПОЛНА") return false end q.loot[i]=true local _,sum,k=Caper.sum(j,q) tell(p,"loot",i,k,sum) return true end
        W.out=function(p,q,j) if q.step~=5 or q.out or now()-q.t<20 or not near(p,H(j.out),26) then return false end q.out=now() tell(p,"leave") return true end
        W.go=function(p,q) if q.step~=5 or not q.out then return false end go(p,6) return true end
        E[6]=function(p,q,j) p:SetAttribute("InScene",nil) if not c.give(p,j.fast,V(X,.1,0)+j.curb,0) then return false end c.setStars(p,4) end
        T[6]=function(p,q,j,at,_,t) if t-q.t>3 and flat(at,V(X,0,0)+j.port)<34 then if c.stars(p)>1 then if t-(q.told or -9)>7 then q.told=t c.note(p,"СНАЧАЛА СБРОСЬТЕ ХВОСТ: НУЖНО НЕ БОЛЬШЕ ОДНОЙ ЗВЕЗДЫ") end return end c.setStars(p,0) c.leave(p,C(X+j.port.X+12,3.4,j.port.Z)) done(p,q,j) end end
    end
    Flight.server({c=c,S=S,X=X,go=go,done=done,tell=tell,place=place,flat=flat,now=now,enter=enter.flight,word=word.flight,tick=tick.flight,sum=Caper.sum})
    function S.tick()
        local t=now() for p,q in pairs(S.on) do if not p.Parent then S.on[p]=nil else local jail=p:GetAttribute("Jail") local at,foot=place(p)
            if jail~=nil and jail~=false then S.lose(p,"jail") elseif q.step==6 and not at then S.lose(p,"down") elseif t-q.t>1500 then S.lose(p,"late") elseif at then local f=tick[q.id][q.step] if f then f(p,q,Caper.byId[q.id],at,foot,t) end end end end
    end
    net.OnServerEvent:Connect(function(p,...) S.word(p,...) end)
    if not c.still then task.spawn(function() while true do task.wait(.4) local ok,err=pcall(S.tick) if not ok then S.errors+=1 warn("[NYD] caper: "..tostring(err)) task.wait(3) end end end) end
    return S
end
-- ================================================================================================ the device
-- c: G,R,Rooms,player,street,store,input,Force,Crew,Scenes,light,say(a,b,sec,color),chime(),go(place),veil(on,text,sec),car(),noise(name,at)
function Caper.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street local X=R.origin local K={book={},errors=0} local net local GOLD,RED,GREEN,BLUE=0xF2C14E,0xFF6A5C,0x9BE36C,0x8FD0FF
    local crew=c.Crew.client({G=G,R=R,player=player,street=street,store=c.store,Force=c.Force,input=c.input}) K.crew=crew local function send(...) if net then net:FireServer(...) end end K.send=send
    local function hx(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end local function body() return crew.body() end local function H() return museum.house(X) end local function world(v) return (H()*C(v)).Position end
    -- ---------- the light of the night
    local sky,old function K.dusk(q) local L=c.light if q then if not sky then old=L.filter end sky=q L.filter=q L.apply(true) elseif sky then if L.filter==sky then L.filter=old end L.apply(true) sky=nil end end
    local film=c.Scenes.client({G=G,R=R,X=X,Rooms=c.Rooms,DATA=Caper.DATA,player=player,Force=c.Force,home=H,dusk=K.dusk}) K.film=film
    -- ---------- the screen: everything stands in the line of the goal (K.goal); only the glass cutter has a plate of its own
    local gui=Instance.new("ScreenGui") gui.Name="NYDCaper" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=9 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui") K.gui=gui
    local function round(o,r) local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,r) u.Parent=o end
    local function plate(parent,name,anchor,pos,size,color,alpha,r) local f=Instance.new("Frame") f.Name=name f.AnchorPoint=anchor f.Position=pos f.Size=size f.BackgroundColor3=hx(color) f.BackgroundTransparency=alpha f.BorderSizePixel=0 round(f,r or 6) f.Parent=parent return f end
    local function text(parent,name,anchor,pos,size,px,color,font) local t=Instance.new("TextLabel") t.Name=name t.AnchorPoint=anchor t.Position=pos t.Size=size t.BackgroundTransparency=1 t.Font=font or Enum.Font.GothamBold t.TextSize=px t.TextColor3=hx(color) t.TextStrokeTransparency=.45 t.Text="" t.Parent=parent return t end
    local cut=nil -- the cutter: hold, but let the glass rest
    local function endCut() if cut then for _,q in ipairs(cut.wires) do q:Disconnect() end cut.box:Destroy() cut=nil K.cutting=nil end end K.endCut=endCut
    local function cutter(done)
        endCut() local b=plate(gui,"Cutter",Vector2.new(.5,1),UDim2.new(.5,0,1,-18),UDim2.fromOffset(330,142),0x0E1218,.12,16) local g={part=0,heat=0,wires={},box=b} cut=g K.cutting=g
        text(b,"Title",Vector2.new(0,0),UDim2.fromOffset(16,8),UDim2.new(1,-32,0,18),13,0xF5FAFC).Text="ДЕРЖИТЕ, НО ДАВАЙТЕ СТЕКЛУ ОТДОХНУТЬ" local r=plate(b,"Cut",Vector2.new(0,0),UDim2.fromOffset(16,32),UDim2.new(1,-32,0,12),0x232A33,0,6) g.f1=plate(r,"F",Vector2.new(0,0),UDim2.new(),UDim2.fromScale(0,1),GREEN,0,6) local q=plate(b,"Ring",Vector2.new(0,0),UDim2.fromOffset(16,50),UDim2.new(1,-32,0,12),0x232A33,0,6) g.f2=plate(q,"F",Vector2.new(0,0),UDim2.new(),UDim2.fromScale(0,1),BLUE,0,6)
        local h=Instance.new("TextButton") h.Name="Hold" h.AutoButtonColor=false h.Position=UDim2.fromOffset(16,72) h.Size=UDim2.new(1,-32,0,56) h.BackgroundColor3=hx(GOLD) h.BorderSizePixel=0 h.Font=Enum.Font.GothamBlack h.TextSize=22 h.TextColor3=hx(0x14181F) h.Text="РЕЗАТЬ" h.Parent=b round(h,12) g.b=h
        local function press(io) local t=io.UserInputType return t==Enum.UserInputType.Touch or t==Enum.UserInputType.MouseButton1 end local E={[Enum.KeyCode.E]=true,[Enum.KeyCode.Space]=true,[Enum.KeyCode.ButtonX]=true}
        g.wires={h.InputBegan:Connect(function(io) if press(io) then g.on=true end end),h.InputEnded:Connect(function(io) if press(io) then g.on=false end end),c.input.InputBegan:Connect(function(io) if E[io.KeyCode] then g.on=true end end),c.input.InputEnded:Connect(function(io) if E[io.KeyCode] then g.on=false end end)}
        function g.tick(dt) if g.lock and g.lock>0 then g.lock-=dt g.on=false end
            if g.on then g.part=min(1,g.part+dt/7.5) g.heat+=dt/2.1 g.click=(g.click or 0)+dt if g.click>.42 then g.click=0 if G.voice and G.voice.hit then G.voice.hit("tick",.9,.8+g.heat*.5) end end else g.heat=max(0,g.heat-dt/1.15) end
            if g.heat>=1 then g.heat=.55 g.on=false g.lock=1 g.cracks=(g.cracks or 0)+1 if c.noise then c.noise("glass",world(museum.sun)+V(0,6,0)) end if not crew.loud then crew.alarm() end end
            g.f1.Size=UDim2.fromScale(g.part,1) g.f2.Size=UDim2.fromScale(clamp(g.heat,0,1),1) g.f2.BackgroundColor3=hx(BLUE):Lerp(hx(RED),clamp(g.heat*1.15,0,1)) h.BackgroundColor3=hx(g.on and 0xFF8A3A or g.lock and g.lock>0 and 0x4A5563 or GOLD) h.Text=g.lock and g.lock>0 and "СТЕКЛО ЗВЕНИТ" or g.heat>.72 and "ОТПУСТИТЕ" or "РЕЗАТЬ" if g.part>=1 then endCut() done() end end
        return g
    end K.cutter=cutter
    -- ---------- things in the world
    local function prop(size,cf,color,mat,o) local p=Instance.new("Part") p.Size=size p.CFrame=cf p.Color=hx(color) p.Material=mat or Enum.Material.SmoothPlastic p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false for k,x in pairs(o or {}) do p[k]=x end p.Parent=crew.folder return p end
    local function ask(at,name,action,object,hold,far,f) local p=prop(V(1,1,1),C(at),0,nil,{Transparency=1,Name=name}) local k=Instance.new("ProximityPrompt") k.Name=name k.ActionText=action k.ObjectText=object k.HoldDuration=hold k.MaxActivationDistance=far k.RequiresLineOfSight=false k.Style=Enum.ProximityPromptStyle.Custom k.Parent=p k.Triggered:Connect(function() f(k) end) return k,p end
    local function kit(kind,cf,scale) film.set=crew.folder local m=kind=="sun" and film.sun(cf) or film.model(kind,cf) return m end
    local function friends(a,b,yaw) for i,q in ipairs({{"БИГ","Big","rifle",a},{"КОСТА","Kosta","shotgun",b}}) do crew.man({name=q[1],look="body",who=q[2],gun=q[3],side="we",n=i},C(q[4])*A(0,yaw or 0,0)) end end K.friends=friends
    local function torch(on) local r=body() if on and r then if not K.torch or K.torch.Parent~=r then K.torch=Instance.new("SpotLight") K.torch.Name="Torch" K.torch.Face=Enum.NormalId.Front K.torch.Angle=66 K.torch.Range=48 K.torch.Brightness=3 K.torch.Color=Color3.fromRGB(214,232,255) K.torch.Shadows=(G.quality or 2)>=3 K.torch.Parent=r end elseif not on and K.torch then K.torch:Destroy() K.torch=nil end end
    local function house(dark,lit) if G.museum then G.museum.still=dark or nil G.museum.lit=lit and 1e12 or nil end end
    local function clean() endCut() crew.close() torch(false) house() K.dusk(nil) K.point=nil K.pin=nil K.scene=nil K.part=nil K.n=nil K.left=nil gui.Enabled=false if G.voice then G.voice.quiet() end end K.clean=clean
    local function later(f) K.wait=f end -- after the film
    local function voice(name,line) crew.talk(name,line) end
    local function flat(a,b) return (V(a.X-b.X,0,a.Z-b.Z)).Magnitude end
    -- ================================================= the steps of the museum
    local begin,step,goals={museum={},flight={}},{museum={},flight={}},{} K.begin,K.steps=begin,step
    begin.museum[1]=function() crew.close() local j=museum K.scene=nil c.go({name="ФУРГОН ЭЛЕКТРИКОВ",p=V(X,0,0)+j.van[1],kind="story",icon="◆"}) later(function() crew.open("NYDCaperPort") c.say("НОЧЬ В МУЗЕЕ","ЧАСТЬ 1: ФУРГОН ЭЛЕКТРИКОВ",5,GOLD) voice("ВИНС","Фургон стоит в порту. Люди рядом с ним вам не обрадуются.") end) end
    step.museum[1]=function(dt,t,pos,root)
        local j=museum local at=V(X,0,0)+j.van[1] local d=flat(pos,at) if not crew.folder then return end
        if not K.scene and d<390 then K.scene={} local v=G.trafficModel3 and (G.trafficModel3("sprinter_v3",0xDDE1E4) or G.trafficModel3("sprinter_t3",0xDDE1E4)) if v then v:PivotTo(C(at)*A(0,-j.van[2],0)) v.Parent=crew.folder end K.scene.van=v crew.bottom=-9 crew.mild=.85
            for _,q in ipairs(Caper.THUGS) do crew.man({look="thug",gun=q[1],side="they",hp=95},CFrame.lookAt(V(X+q[2],3.2,q[3]),V(X-3450,3.2,2400))) end friends(V(X-3447,3.2,2404),V(X-3455,3.2,2404),0) for _,a in ipairs(crew.list) do if a.side=="we" then a.hold=a.post end end crew.armed=true crew.total=crew.count()
        elseif K.scene and not K.scene.free and d>640 then crew.wipe() if K.scene.van then K.scene.van:Destroy() end K.scene=nil crew.loud=nil return end
        if not K.scene then return end if root and street.on then for _,a in ipairs(crew.list) do if a.hold and flat(a.r.Position,pos)<46 then a.hold=nil end end end
        if not crew.loud then for _,a in ipairs(crew.list) do if a.side=="they" and flat(a.r.Position,pos)<58 then crew.alarm() voice("БИГ","Работаем!") break end end
        elseif not K.scene.free and crew.count()==0 then K.scene.free=true crew.point(at+V(0,.1,6),GOLD) c.chime() ask(at+V(0,3.4,0),"CaperVan","СЕСТЬ ЗА РУЛЬ","Фургон электриков",.5,14,function() send("van") end) end
    end
    begin.museum[2]=function() crew.close() crew.open("NYDCaperRoad") K.scene=nil voice("КОСТА","Ключи в замке. Повезло.") c.go({name="К МУЗЕЮ",p=V(X,0,0)+museum.drop,kind="story",icon="◆"}) c.say("ЧАСТЬ 2: ТЕМНОТА","ОТГОНИТЕ ФУРГОН К МУЗЕЮ",5,GOLD) end
    begin.museum[3]=function()
        crew.close() crew.open("NYDCaperLight") c.go(nil) K.scene={box={},done={}} K.left=nil voice("БЛИК","Три щита вокруг музея. Успейте, пока не включился резерв.")
        for i,b in ipairs(museum.boxes) do local g=workspace:Raycast(V(X,9,0)+b[1],V(0,-20,0)) local y=g and g.Position.Y or .25 local f=C(X+b[1].X,y,b[1].Z)*A(0,b[2],0)
            prop(V(4.6,.4,2.6),f*C(0,.2,0),0x8B8C88,Enum.Material.Concrete) prop(V(4,6.4,2),f*C(0,3.6,0),0x4A5A52,Enum.Material.Metal,{CanCollide=true}) for s=-1,1,2 do prop(V(1.86,5.8,.1),f*C(s*.97,3.6,-1.03),0x55675E,Enum.Material.Metal) end prop(V(.9,.9,.06),f*C(-.95,5.2,-1.1),0xF2C14E) prop(V(.18,.7,.08),f*C(-.95,5.2,-1.13)*A(0,0,.5),0x14181F)
            local lamp=prop(V(.4,.4,.2),f*C(.95,5.6,-1.1),0x6CFF8A,Enum.Material.Neon) local arm=prop(V(.24,1.3,.24),f*C(.95,3.9,-1.25)*A(.5,0,0),0xC0392B,Enum.Material.Metal) local k=ask((f*C(0,3.4,-1.6)).Position,"CaperBox","ОПУСТИТЬ РУБИЛЬНИК","Щит "..i.." из 3",1.1,9,function() send("box",i) end)
            local a=prop(V(.12,5,5),C(X+b[1].X,y+.1,b[1].Z)*A(0,0,pi/2),GOLD,Enum.Material.Neon,{Shape=Enum.PartType.Cylinder,Transparency=.55}) K.scene.box[i]={lamp=lamp,arm=arm,k=k,ring=a,at=V(X+b[1].X,y,b[1].Z),f=f} end
    end
    -- ---------- inside
    local function pictures() for i,l in ipairs(museum.loot) do if not (K.taken and K.taken[i]) then local f=H()*C(l[3])*A(0,l[4],0) local k=ask((f*C(0,-4.6,2.4)).Position,"CaperLoot","СНЯТЬ СО СТЕНЫ",l[1].."  •  "..money(l[2]),.9,8,function() send("loot",i) end) K.loot[i]=k end end end
    local function bare(i) local l=museum.loot[i] if crew.folder then prop(V(l[5]-.9,l[6]-.9,.1),H()*C(l[3])*A(0,l[4],0)*C(0,0,.16),0x3A3128,Enum.Material.Fabric) end end
    local function showcase(full) kit("stand",H()*C(92,FY,-36)) if full then K.sunny=kit("sun",H()*C(92,10.5,-36)) K.glass=prop(V(6.2,7.4,6.2),H()*C(92,11,-36),0xCFE6F2,Enum.Material.Glass,{Transparency=.78}) end local s=Instance.new("SpotLight") s.Face=Enum.NormalId.Bottom s.Range=26 s.Angle=44 s.Brightness=full and 4 or 1.2 s.Color=hx(0xFFE6BE) s.Parent=prop(V(1,.3,1),H()*C(92,FY+23,-36),0x202327) local w=prop(V(5.2,8,5.2),H()*C(92,FY+4,-36),0,nil,{Transparency=1,CanCollide=true}) w.Name="Stand" end
    local function inside()
        c.veil(false) crew.close() crew.open("NYDCaperMuseum") crew.bottom=H().Position.Y-8 gui.Enabled=true K.loot={} K.taken=K.taken or {} K.scene={} house(true) K.dusk(film.museum.NIGHT) torch(true) if G.voice then G.voice.amb("hall") G.voice.score("heist") end showcase(true) pictures() for i in pairs(K.taken) do bare(i) end
        for i,q in ipairs(museum.rounds) do local w={} for k,p in ipairs(q) do w[k]=world(V(p[1],FY+3,p[2])) end crew.man({look="body",gun="pistol",side="they",hp=80,rounds=w},CFrame.lookAt(w[1],w[2])) end
        friends(world(V(68,FY+3.2,-2)),world(V(77,FY+3.2,-1)),pi) crew.onAlarm=function() send("loud") voice("БИГ","Заметили! Работаем!") if G.museum then G.museum.lit=1e12 end K.help=os.clock()+3.5 end crew.onDown=function(n) send("down") c.say("БИГ ВАС ПОДНЯЛ","МИНУС "..money(museum.fine).." К ДОЛЕ",3,RED) end
        local root=body() if root then workspace.CurrentCamera.CFrame=CFrame.lookAt(root.Position+V(0,1.5,0),world(V(88,FY+4,20))) end crew.point(world(V(92,FY+.1,-29)),GOLD) voice("БЛИК","Внизу трое с фонарями. Держитесь у них за спиной.") c.say("ЧАСТЬ 3: СОЛНЦЕ","НОЧЬЮ ЕГО СТЕРЕГУТ ЛЮДИ КОРОЛЯ. НЕ ПОПАДИТЕСЬ В СВЕТ",5,GOLD) K.at=os.clock()
        K.case=ask(world(V(92,FY+3.4,-31.6)),"CaperCase","РЕЗАТЬ СТЕКЛО","Солнце инков",.3,9,function() if crew.loud and crew.count()>0 then c.say("СНАЧАЛА ЛЮДИ КОРОЛЯ","ОСТАЛОСЬ "..crew.count(),2.4,RED) return end voice("БЛИК","Вот оно. Режьте стекло, только медленно.") K.case.Enabled=false cutter(function() K.won=true end) end)
    end K.inside=inside
    begin.museum[4]=function() crew.close() K.scene=nil K.taken={} K.won=nil c.go(nil) c.veil(true,"ПОЛНОЧЬ",14) K.shoot("night",inside) end
    step.museum[4]=function(dt,t,pos,root)
        if not K.scene then return end torch(true) local l=H():PointToObjectSpace(pos) if not crew.armed and t-K.at>1.2 then crew.armed=true end
        if K.help and t>K.help then K.help=nil for i,q in ipairs(museum.help) do crew.man({look="body",gun=q.gun,side="they",hp=90,post=world(V(q.at[1],FY+3,q.at[2])),path={world(V(q.from[1]+6,FY+3,q.from[2]))}},C(world(V(q.from[1]-6-i*3,FY+3.2,q.from[2])))) end crew.count() end
        if cut then if flat(pos,world(museum.sun))>15 then endCut() K.case.Enabled=true else cut.tick(dt) end elseif K.case and not K.won and not K.case.Enabled then K.case.Enabled=true end
        if K.won and t>(K.asked or 0) then K.asked=t+1.5 send("took") end
    end
    local function run()
        crew.close() crew.open("NYDCaperOut") crew.bottom=H().Position.Y-8 gui.Enabled=true K.loot={} K.scene={room=1} house(true,true) K.dusk(film.museum.ALARM or film.museum.NIGHT) torch(true) if G.voice then G.voice.amb("hall") G.voice.score("heist") end showcase(false) pictures() for i in pairs(K.taken or {}) do bare(i) end
        for i=0,8 do prop(V(16.4,1.86,.7),H()*C(0,FY+1+i*1.88,41.6),i%2==0 and 0x6C747A or 0x5C646A,Enum.Material.DiamondPlate,{CanCollide=true}) end local root=body() friends(world(V(80,FY+3.2,-20)),world(V(90,FY+3.2,-20)),0) if root then workspace.CurrentCamera.CFrame=CFrame.lookAt(root.Position+V(0,1.5,0),world(V(90,FY+4,0))) end
        crew.onDown=function() send("down") c.say("БИГ ВАС ПОДНЯЛ","МИНУС "..money(museum.fine).." К ДОЛЕ",3,RED) end voice("БИГ","Выход закрыт. Идём кругом, через западные залы!") voice("ВИНС","Я у заднего входа. Двигатель работает.") voice("КОСТА","Картины тоже берём. Раз уж пришли.") c.say("ЧАСТЬ 4: КРУГОМ","ПРОБЕЙТЕСЬ К ЗАДНЕЙ ДВЕРИ",5,RED)
    end K.runOut=run
    begin.museum[5]=function() endCut() K.won=nil torch(false) K.shoot("trap",run) end
    step.museum[5]=function(dt,t,pos,root)
        local s=K.scene if not s or not s.room then return end torch(true) local l=H():PointToObjectSpace(pos) local q=museum.rooms[s.room]
        if q and not s.fight then local w=world(V(q.to[1],FY+.1,q.to[2])) if s.to~=w then s.to=w crew.point(w,GOLD) end
            if q.on(l) then s.fight=t crew.point(nil) s.to=nil local from=({{-41,20},{-90,-15},{-29,-40},{0,-66}})[s.room] local via=({{-31,20},{-90,-6},{-39,-40},{0,-57}})[s.room]
                for i,m in ipairs(q.men) do local a=crew.man({look=s.room>=3 and "dealer" or "body",gun=m[1],side="they",hp=s.room>=3 and 115 or 95,post=world(V(m[2],FY+3,m[3])),path={world(V(via[1],FY+3,via[2]))}},C(world(V(from[1]+((i-1)%3-1)*3*(s.room==1 and 0 or 1),FY+3.2,from[2]+((i-1)%3-1)*3*(s.room==1 and 1 or 0))))) if a then a.late=t+4+i*.5 end end
                if q.boss then crew.man({name="НАЧАЛЬНИК ОХРАНЫ",look="dealer",gun=q.boss[1],side="they",hp=330,boss=true,post=world(V(q.boss[2],FY+3,q.boss[3]))},C(world(V(q.boss[2],FY+3.2,q.boss[3])))) end crew.armed=true crew.loud=t crew.total=crew.count() end
        elseif q and t-s.fight>1 and crew.count()==0 then s.fight=nil s.room+=1 c.chime() if s.room>#museum.rooms then crew.point(world(museum.out+V(0,.1,0)),GREEN) end
        elseif not q and flat(pos,world(museum.out))<9 and t>(K.asked or 0) then K.asked=t+1.5 send("out") end
    end
    begin.museum[6]=function() clean() K.n=6 crew.open("NYDCaperRoad") c.veil(false) voice("ВИНС","Сбрось хвост и вези его в порт.") c.go({name="В ПОРТ",p=V(X,0,0)+museum.port,kind="story",icon="◆"}) c.say("ЧАСТЬ 5: ПОГОНЯ","СБРОСЬТЕ ПОЛИЦИЮ И ДОЕЗЖАЙТЕ ДО ПОРТА",5,RED) if G.voice then G.voice.score("heist") end end
    -- a film, when he stands on his feet; what comes after it always comes
    function K.shoot(name,after,...)
        K.filming=name local arg={...} task.spawn(function() local t0=os.clock() repeat task.wait(.1) until street.on and not (G.story and G.story.playing) and os.clock()-t0>.5 or os.clock()-t0>9 local M=film[K.id or "museum"]
            local ok,err=pcall(function() if #arg>0 then M[name](arg[1],function(why) K.filming=nil K.how=why after(why) end) else M[name](function(why) K.filming=nil K.how=why after(why) end) end end) if not ok then warn("[NYD] caper film: "..tostring(err)) K.errors+=1 K.filming=nil after("error") end end)
    end
    K.flight=Flight.client({c=c,K=K,G=G,R=R,X=X,crew=crew,film=film,send=send,begin=begin.flight,step=step.flight,prop=prop,ask=ask,kit=kit,friends=friends,torch=torch,later=later,voice=voice,flat=flat,body=body,hx=hx,clean=clean,money=money,player=player,street=street,DATA=Caper.DATA})
    -- ================================================= the words of the server
    local on={} K.on=on
    function on.book(b) K.book=b end
    function on.film(id) K.id=id K.shoot("plan",function() if K.wait then local f=K.wait K.wait=nil f() end end) end
    function on.step(id,n,loot,loud) K.id,K.n=id,n if id=="museum" then K.taken=n==5 and loot or n==4 and {} or K.taken end local ok,err=pcall(begin[id][n],loot) if not ok then K.errors+=1 warn("[NYD] caper step "..n..": "..tostring(err)) end end
    function on.box(i,n,left) if K.id~="museum" then return end local s=K.scene if not s or not s.box then return end if i==0 then K.left=nil for _,b in ipairs(s.box) do b.lamp.Color=hx(0x6CFF8A) b.k.Enabled=true b.ring.Transparency=.55 b.done=nil end crew.now("БЛИК","Резерв включился. Всё сначала.") c.say("РЕЗЕРВ ВКЛЮЧИЛСЯ","ТРИ ЩИТА ЕЩЁ РАЗ",4,RED) return end
        local b=s.box[i] b.done=true b.lamp.Color=hx(RED) b.arm.CFrame=b.f*C(.95,3.3,-1.25)*A(-.5,0,0) b.k.Enabled=false b.ring.Transparency=1 K.left=os.clock()+left if G.voice and G.voice.hit then G.voice.hit("boom",.5,1.2) end if n==1 then voice("КОСТА","Первый готов.") elseif n==2 then voice("КОСТА","Второй. Остался один.") end end
    function on.loot(i,n,sum) if K.id=="flight" then return K.flight.loot(i,n,sum) end K.taken=K.taken or {} K.taken[i]=true if K.loot and K.loot[i] then K.loot[i].Parent:Destroy() K.loot[i]=nil end bare(i) c.chime() c.say(museum.loot[i][1],"СУМКА "..n.." ИЗ "..museum.bag.."  •  "..money(sum),2.6,GOLD) end
    function on.leave() if K.id=="flight" then return K.flight.leave() end crew.close() torch(false) gui.Enabled=false K.shoot("leave",function() c.veil(true,"ЗАДНИЙ ДВОР",10) send("go") end) end
    function on.done(id,sum,loot,n,quiet,downs,times,bonus) if id=="flight" then return K.flight.done(sum,loot,n,downs,bonus) end clean() K.id="museum" c.go(nil) K.shoot("last",function() c.say("ДЕЛО СДЕЛАНО  +"..money(sum),(quiet and "ТИХАЯ РАБОТА  +"..money(museum.quiet) or "С ШУМОМ").."  •  КАРТИН: "..n.."  •  "..money(loot),8,GREEN) c.chime() end,money(sum)) end
    function on.lost(id,why) clean() c.veil(false) K.id=nil K.wait=nil c.go(nil) c.say("ДЕЛО СОРВАЛОСЬ",({jail="ДОБЫЧА ВЕРНУЛАСЬ НА МЕСТО. "..Caper.byId[id].whoName.." ЖДЁТ ВАС ТАМ ЖЕ",down="ДОБЫЧА ПОТЕРЯНА. "..Caper.byId[id].whoName.." ЖДЁТ ВАС ТАМ ЖЕ",quit="ВЫ ОТКАЗАЛИСЬ",late="ВРЕМЯ ВЫШЛО"})[why] or "ПОПРОБУЙТЕ ЕЩЁ РАЗ",6,RED) end
    -- ---------- the line of the goal
    function K.goal(pos) if K.id=="flight" then if not K.n or K.filming then return end return K.flight.goal(pos) end
        local n,s=K.n,K.scene if not n or K.filming then return end local j=museum local function far(p) return p and floor(flat(p,pos)*.28+.5).." м" or "" end
        if n==1 then local at=V(X,0,0)+j.van[1] if s and s.free then return "САДИТЕСЬ В ФУРГОН","КЛЮЧИ В ЗАМКЕ",far(at),at,nil,GREEN elseif s and crew.loud then return "РАЗБЕРИТЕСЬ С ОХРАНОЙ","ОСТАЛОСЬ "..(crew.left or 0),"",nil,1-(crew.left or 0)/max(1,crew.total or 1),RED end return "УГОНИТЕ ФУРГОН ЭЛЕКТРИКОВ","ОН СТОИТ В ПОРТУ",far(at),at,nil,GOLD
        elseif n==2 then local at=V(X,0,0)+j.drop return "ОТГОНИТЕ ФУРГОН К МУЗЕЮ","ПЯТАЯ АВЕНЮ, У СТУПЕНЕЙ",far(at),at,nil,GOLD
        elseif n==3 and s and s.box then local best,bd,k=nil,nil,0 for _,b in ipairs(s.box) do if not b.done then k+=1 local d=flat(b.at,pos) if not bd or d<bd then best,bd=b.at,d end end end local left=K.left and max(0,floor(K.left-os.clock())) return "ОПУСТИТЕ РУБИЛЬНИКИ: ОСТАЛОСЬ "..k,left and "РЕЗЕРВ ВКЛЮЧИТСЯ ЧЕРЕЗ "..left.." С" or "ТРИ ЩИТА ВОКРУГ МУЗЕЯ",far(best),best,left and 1-left/j.time or nil,left and RED or GOLD
        elseif n==4 and s then local at=world(j.sun) if crew.loud and (crew.left or 0)>0 then return "ЛЮДИ КОРОЛЯ","ОСТАЛОСЬ "..crew.left,"",nil,nil,RED end local e=crew.sus return "СОЛНЦЕ ИНКОВ",crew.loud and "РЕЖЬТЕ СТЕКЛО" or e>.6 and "ВАС ПОЧТИ ЗАМЕТИЛИ" or e>.15 and "ВАС ИЩУТ ФОНАРЁМ" or "ТИХО. ОБОЙДИТЕ ФОНАРИ",far(at),at,not crew.loud and e>.02 and e or nil,e>.6 and RED or GOLD
        elseif n==5 and s and s.room then local q=j.rooms[s.room] if not q then local at=world(j.out) return "К ЗАДНЕЙ ДВЕРИ","ВИНС ЖДЁТ",far(at),at,nil,GREEN elseif s.fight then return q.name,"ОСТАЛОСЬ "..(crew.left or 0),"",nil,1-(crew.left or 0)/max(1,crew.total or 1),RED end local k,sum=0,0 for i in pairs(K.taken or {}) do k+=1 sum+=j.loot[i][2] end return "ДАЛЬШЕ: "..q.name,k>0 and "СУМКА "..k.." ИЗ "..j.bag.."  •  "..money(sum) or "КАРТИНЫ МОЖНО СНЯТЬ СО СТЕН",far(s.to),s.to,nil,GOLD
        elseif n==6 then local at=V(X,0,0)+j.port local w=player:GetAttribute("Wanted") or 0 return w>1 and "СБРОСЬТЕ ПОЛИЦИЮ" or "ВЕЗИТЕ СОЛНЦЕ В ПОРТ",w>1 and "НУЖНО НЕ БОЛЬШЕ ОДНОЙ ЗВЕЗДЫ" or "ТЕНЬ КРАНА, ПРИЧАЛ",far(at),at,nil,w>1 and RED or GREEN end
    end
    function K.busy() return K.n~=nil or K.filming~=nil end
    function K.pins(out) for _,j in ipairs(Caper.JOBS) do local b=K.book[j.id] local rest=b and (b.left or 0)>0 out[#out+1]={key="caper_"..j.id,icon="heist",color=GOLD,name=j.whoName..": "..j.name:lower()..(rest and " (через "..math.ceil(b.left/60).." мин)" or ""),x=X+j.at.X,z=j.at.Z} end end
    -- ---------- who gives the job waits there
    local wait={} local function contact(eye,t)
        for _,j in ipairs(Caper.JOBS) do local at=V(X+j.at.X,0,j.at.Z) local d=flat(eye,at) local q=wait[j.id]
            if d<150 and not q then local f=Instance.new("Folder") f.Name="NYDContact" f.Parent=workspace q={folder=f} wait[j.id]=q local g=workspace:Raycast(at+V(0,9,0),V(0,-20,0)) q.y=g and g.Position.Y or .3 q.f=film.person(j.who,4) if q.f then for _,p in ipairs(q.f.parts) do p.CanCollide=false end end
                local p=Instance.new("Part") p.Name="CaperAsk" p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Transparency=1 p.Size=V(1,1,1) p.CFrame=C(at+V(0,q.y+3.2,0)) p.Parent=f local k=Instance.new("ProximityPrompt") k.Name="CaperAsk" k.ActionText="ПОГОВОРИТЬ" k.ObjectText=j.whoName k.HoldDuration=.2 k.MaxActivationDistance=11 k.RequiresLineOfSight=false k.Style=Enum.ProximityPromptStyle.Custom k.Parent=p q.k=k k.Triggered:Connect(function() if K.n then send("quit") else send("start",j.id) end end) send("book")
            elseif q and d>210 then if q.f then pcall(function() q.f.model:Destroy() end) end q.folder:Destroy() wait[j.id]=nil q=nil end
            if q then local b=K.book[j.id] local rest=b and (b.left or 0)>0 q.k.ActionText=K.n and "ОТКАЗАТЬСЯ ОТ ДЕЛА" or b and (b.k or 0)>0 and "ПРОДОЛЖИТЬ ДЕЛО" or "НАЧАТЬ ДЕЛО" q.k.ObjectText=rest and "Новый заказ через "..math.ceil(b.left/60).." мин" or j.whoName..": "..j.name.."  •  от "..money(j.pay) if q.f and not (G.story and G.story.playing) and d<90 then film.set=q.folder local face=CFrame.lookAt(at+V(0,q.y,0),d<26 and V(eye.X,at.Y+q.y,eye.Z) or at+V(sin(j.turn)*-9,q.y,cos(j.turn)*-9)) film.act(q.f,face,"cross",t,{}) end end end
    end K.waiting=wait
    local nextLook=0
    function K.tick(dt)
        local t=os.clock() crew.tick(dt) local eye=workspace.CurrentCamera.CFrame.Position if t>nextLook or (G.quality or 2)>=2 and next(wait) then nextLook=t+.2 contact(eye,t) end
        if K.pin then local r=body() if r then r.CFrame=K.pin r.AssemblyLinearVelocity=Vector3.zero end end if not K.n or K.filming then return end local root,hum=body() local pos=street.on and root and root.Position if not pos then local v=c.car() pos=v and V(v.x,0,v.z) end if not pos then return end local f=step[K.id or "museum"][K.n] if f then f(dt,t,pos,root) end
    end
    task.spawn(function() net=c.store:WaitForChild("CaperNet",120) K.net=net if net then net.OnClientEvent:Connect(function(op,...) local f=on[op] if f then local ok,err=pcall(f,...) if not ok then K.errors+=1 warn("[NYD] caper "..tostring(op)..": "..tostring(err)) end end end) net:FireServer("book") end end)
    return K
end
return Caper
