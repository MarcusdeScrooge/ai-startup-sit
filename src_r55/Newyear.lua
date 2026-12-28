-- R113. TIMES SQUARE in the New Year weeks: a bridge of steel over Broadway, on its mast a ball of light. Every full hour it comes down, for the last
-- sixty seconds everybody counts; whoever stands in the square gets a present. In the night itself every hour is the New Year of another city of the Earth.
local Newyear={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos,abs,min,max,floor,clamp=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.clamp
local M=Enum.Material
Newyear.AT={-1380,2185} Newyear.REACH=250 Newyear.FALL=60 Newyear.ASK=300
Newyear.GIFT,Newyear.NIGHT=2000,10000
Newyear.HIGH,Newyear.LOW=172,131 -- the ball: where it waits, where it lands
-- whose New Year begins when it is that hour in London: hours after ten in the morning of the thirty-first
Newyear.CITIES={"КИРИБАТИ","САМОА","КАМЧАТКА","МАГАДАН","ВЛАДИВОСТОК","ТОКИО","ПЕКИН","БАНГКОК","ОМСК","ЕКАТЕРИНБУРГ","ДУБАЙ","МОСКВА","КАИР","ПАРИЖ","ЛОНДОН","АЗОРСКИЕ ОСТРОВА","СЕРЕДИНА АТЛАНТИКИ","РИО-ДЕ-ЖАНЕЙРО","ПУЭРТО-РИКО","НЬЮ-ЙОРК","ЧИКАГО","ДЕНВЕР","ЛОС-АНДЖЕЛЕС","АЛЯСКА","ГАВАЙИ","ОСТРОВА ТИХОГО ОКЕАНА"}
-- the next fall at or after t: its moment, the year that begins (nil: a rehearsal), the city
function Newyear.next(t)
    local at=math.ceil(t/3600)*3600 local d=os.date("!*t",at) local n
    if d.month==12 and d.day==31 and d.hour>=10 then n=d.hour-9 elseif d.month==1 and d.day==1 and d.hour<=11 then n=d.hour+15 end
    if n then return at,d.month==12 and d.year+1 or d.year,Newyear.CITIES[n] end return at
end
function Newyear.year(t) local d=os.date("!*t",math.floor(t)) return d.month==12 and d.year+1 or d.year end -- the number on the board
function Newyear.place(R) return C(R.origin+Newyear.AT[1],0,Newyear.AT[2]) end
-- c: R,store,players(),rootOf(p),life(p) -> table or nil,touch(p),pay(p,sum),note(p,text)
function Newyear.server(c)
    local S={shift=0} local at=Newyear.place(c.R).Position local function now() return workspace:GetServerTimeNow()+S.shift end
    local net=Instance.new("RemoteEvent") net.Name="NewyearNet" net.Parent=c.store S.net=net
    function S.fall(t) -- the moment has come: presents for everybody in the square
        local year,city=select(2,Newyear.next(t)) local sum=year and Newyear.NIGHT or Newyear.GIFT local n=0 local hour=floor(t/3600+.5)
        for _,p in ipairs(c.players()) do local r=c.rootOf(p) local l=c.life(p) local car=c.carAt and c.carAt(p) local pos=car and p:GetAttribute("OnFoot")~=true and car or r and r.Position
            if pos and l and l.ny~=hour and ((pos-at)*V(1,0,1)).Magnitude<Newyear.REACH and not p:GetAttribute("InApartment") and not p:GetAttribute("InStore") and not p:GetAttribute("Jail") then
                l.ny=hour c.touch(p) c.pay(p,sum) n+=1 c.note(p,(year and "С НОВЫМ "..year.." ГОДОМ!" or "ШАР УПАЛ!").."  •  ПОДАРОК ГОРОДА +$"..sum) end end
        net:FireAllClients("fall",year,city,n) return n
    end
    S.due=Newyear.next(now()+1)
    function S.beat() local t=now() if t>=S.due then if t-S.due<30 then S.fall(S.due) end S.due=Newyear.next(t+1) end end
    task.spawn(function() while true do task.wait(.25) local ok,err=pcall(S.beat) if not ok then warn("[NYD] newyear: "..tostring(err)) task.wait(5) end end end)
    return S
end
-- c: G,R,player,street,Park (LunaPark),store,say(a,b,sec,color),chime(),go(place),ask(o,done)
function Newyear.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street local K={shift=0} local function now() return workspace:GetServerTimeNow()+K.shift end local part,text=c.Park.part,c.Park.text local O=Newyear.place(R) K.at=O.Position
    local model=Instance.new("Folder") model.Name="NYDNewyear" K.model=model local STEEL,GOLD=0x2B3138,0xC9A052
    local function bar(a,b,w,color) local d=b-a return part(model,CFrame.lookAt((a+b)/2,b,abs(d.Unit.Y)>.98 and V(1,0,0) or V(0,1,0)),V(w,w,d.Magnitude),color or STEEL,M.Metal) end
    -- two legs of lattice on the pavements, the bridge between them
    for _,s in ipairs({-1,1}) do local x=s*50
        for _,a in ipairs({-3,3}) do for _,b in ipairs({-3,3}) do bar(O*V(x+a,0,b),O*V(x+a,96,b),.8) end end
        for i=0,7 do local y0,y1=i*12,(i+1)*12 for _,q in ipairs({{-3,-3,3,-3},{3,-3,3,3},{3,3,-3,3},{-3,3,-3,-3}}) do bar(O*V(x+q[1],y0,q[2]),O*V(x+q[3],y1,q[4]),.34) end end
        local foot=part(model,O*C(x,1.2,0),V(9,2.4,9),0x8E8F8D,M.Concrete) foot.CanCollide=true foot.CanQuery=true part(model,O*C(x,2.6,0),V(9.6,.5,9.6),GOLD,M.Metal) local solid=part(model,O*C(x,48,0),V(7,96,7),0,nil,{alpha=1}) solid.CanCollide=true if R.space then R.space.add(O*C(x,4,0),V(9,8,9),M.Concrete,nil,nil,"gate") end
    end
    for _,y in ipairs({90,98}) do for _,z in ipairs({-3,3}) do bar(O*V(-54,y,z),O*V(54,y,z),.8) end end
    for i=0,8 do local x0=-54+i*12 for _,z in ipairs({-3,3}) do bar(O*V(x0,90,z),O*V(x0+12,98,z),.34) bar(O*V(x0,98,z),O*V(x0,90,z),.34) end bar(O*V(x0,98,-3),O*V(x0+12,98,3),.3) end
    bar(O*V(0,98,0),O*V(0,188,0),1.5,0xD7DADD) part(model,O*C(0,189,0),V(3,3,3),0xFFE39A,M.Neon,{shape=Enum.PartType.Ball,light=40,power=1.4})
    -- the boards: the year above, the clock under the bridge, both sides
    K.digits,K.clocks,K.names={},{},{}
    for _,s in ipairs({1,-1}) do local f=O*A(0,s>0 and 0 or pi,0)
        local b=part(model,f*C(0,79.4,3.6),V(46,18,.8),0x11151B,M.SmoothPlastic) K.clocks[#K.clocks+1]=text(b,Enum.NormalId.Back,"",0xFFD98A,Enum.Font.GothamBlack,{ppu=10,far=900}) K.clocks[#K.clocks].Size=UDim2.fromScale(.94,.62) K.clocks[#K.clocks].Position=UDim2.fromScale(.03,.33)
        local l=K.clocks[#K.clocks]:Clone() l.Name="Title" l.Size=UDim2.fromScale(.94,.26) l.Position=UDim2.fromScale(.03,.06) l.TextColor3=Color3.fromRGB(235,240,246) l.Parent=K.clocks[#K.clocks].Parent K.names[#K.names+1]=l
        part(model,f*C(0,79.4,3.1),V(48,20,.6),GOLD,M.Metal) for _,q in ipairs({-18,18}) do bar(f*V(q,88,3.2),f*V(q,90,3.2),.5) end
        for i=1,4 do local w=part(model,f*C(-33+(i-1)*22,108,3.4),V(18,22,.8),0x171B22,M.SmoothPlastic) local t=text(w,Enum.NormalId.Back,"",0xFFFFFF,Enum.Font.GothamBlack,{ppu=8,far=1400}) K.digits[#K.digits+1]={w=w,t=t,i=i} end
    end
    for i=0,3 do part(model,O*C(-33+i*22,97.4,0),V(1,2.4,5),STEEL,M.Metal) end
    -- the ball: a white core, twelve facets that turn, rings
    K.ball={} local function on(size,rel,color,mat,o) local p=part(model,O*C(0,Newyear.HIGH,0)*rel,size,color,mat,o) K.ball[#K.ball+1]={p=p,rel=rel} return p end
    K.core=on(V(16,16,16),C(),0xFFF3D6,M.Neon,{shape=Enum.PartType.Ball,light=60,power=2.4})
    for i=1,32 do local y=1-2*(i-.5)/32 local r=math.sqrt(1-y*y) local a=i*2.39996 local d=V(cos(a)*r,y,sin(a)*r) on(V(3.9,3.9,.6),CFrame.lookAt(d*8.5,d*20)*A(0,0,i),({0x9FD8FF,0xFFC65C,0xFF7A9A,0xFFFFFF})[i%4+1],i%2==0 and M.Neon or M.Glass,{alpha=i%2==0 and .1 or .35}) end
    on(V(.9,20,20),A(0,0,pi/2),GOLD,M.Metal,{shape=Enum.PartType.Cylinder})
    local gui=Instance.new("ScreenGui") gui.Name="NYDNewyear" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=7 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui")
    local big=Instance.new("TextLabel") big.BackgroundTransparency=1 big.AnchorPoint=Vector2.new(.5,.5) big.Position=UDim2.fromScale(.5,.3) big.Size=UDim2.fromScale(.4,.24) big.Font=Enum.Font.GothamBlack big.TextScaled=true big.TextColor3=Color3.fromRGB(255,233,184) big.TextStrokeTransparency=.6 big.Text="" big.Parent=gui K.big=big
    local shown,beat,spin,lastSec=false,0,0,nil
    local function where() local cam=workspace.CurrentCamera.CFrame.Position return ((cam-O.Position)*V(1,0,1)).Magnitude,cam end
    local function light(year,on_) local s=tostring(year) for _,d in ipairs(K.digits) do d.t.Text=on_ and s:sub(d.i,d.i) or "" d.w.Color=on_ and Color3.fromRGB(176,32,44) or Color3.fromRGB(23,27,34) d.w.Material=on_ and M.Neon or M.SmoothPlastic end end
    local function set(k) local y=Newyear.HIGH-(Newyear.HIGH-Newyear.LOW)*k local cf=O*C(0,y,0)*A(0,spin,0) for _,q in ipairs(K.ball) do q.p.CFrame=cf*q.rel end end K.set=set
    function K.show(year,city) -- fireworks, the number, the words
        K.party=now()+90 K.year=year light(year or Newyear.year(now()),true) c.chime()
        c.say(year and "С НОВЫМ "..year.." ГОДОМ, "..city.."!" or "ШАР УПАЛ, С НАСТУПАЮЩИМ!",year and "СЛЕДУЮЩИЙ ГОРОД ЧЕРЕЗ ЧАС" or "КАЖДЫЙ ЧАС НА ТАЙМС-СКВЕР",6)
        if G.rise and G.rise.salute and where()<2600 then task.spawn(function() for i=1,6 do G.rise.salute({mid=O*C(((i%3)-1)*70,0,(i%2)*60-30),y=70+(i%3)*30}) task.wait(3.4) end end) end
    end
    c.store:WaitForChild("NewyearNet",60).OnClientEvent:Connect(function(what,year,city) if what=="fall" then K.show(year,city) end end)
    local function ask(at,year,city) if K.asked==at then return end K.asked=at if (player:GetAttribute("Wanted") or 0)>0 or player:GetAttribute("Jail") or street.menu or where()<500 then return end
        c.ask({name="NYDBallAsk",title=year and "Через 5 минут Новый год: "..city or "Через 5 минут на ТАЙМС-СКВЕР упадёт шар",sub="Кто будет на площади, получит $"..(year and Newyear.NIGHT or Newyear.GIFT),yes="ЕХАТЬ",no="НЕ СЕЙЧАС",sec=18},function(yes) if yes then c.go({kind="newyear",icon="🎆",name="ТАЙМС-СКВЕР",p=(O*C(0,0,-60)).Position}) end end) end
    function K.tick(dt)
        local t=now() local at,year,city=Newyear.next(t) local left=at-t K.left=left local d=where()
        if left<Newyear.ASK and left>Newyear.ASK-40 then ask(at,year,city) end
        local near=d<(({620,820,1100,1400})[G.quality or 2]) and not G.limbo if near~=shown then shown=near model.Parent=near and workspace or nil end
        local close=d<520 and left<=10.05 and not G.limbo and not street.menu if gui.Enabled~=close then gui.Enabled=close end
        if close then local s=max(1,math.ceil(left)) if s~=lastSec then lastSec=s big.Text=tostring(s) c.chime() end local k=1-(left%1) big.Size=UDim2.fromScale(.4,.24*(1.15-.15*k)) big.TextTransparency=clamp((k-.6)*1.6,0,.7) else lastSec=nil end
        if not near then return end
        spin+=dt*(left<Newyear.FALL and 1.6 or .35) local party=K.party and t<K.party local k=party and 1 or left<Newyear.FALL and 1-left/Newyear.FALL or 0 set(k)
        beat+=dt if beat<.2 then return end beat=0
        if not party and K.party then K.party=nil light(0,false) end
        local words=party and (K.year and "С НОВЫМ ГОДОМ!" or "С НАСТУПАЮЩИМ!") or string.format("%02d:%02d",floor(left/60),floor(left%60)) for _,q in ipairs(K.clocks) do if q.Text~=words then q.Text=words end end
        local name=year and "НОВЫЙ ГОД  •  "..city or "ШАР УПАДЁТ ЧЕРЕЗ" for _,q in ipairs(K.names) do if q.Text~=name then q.Text=name end end
        K.pulse=(K.pulse or 0)+1 K.core.Color=party and Color3.fromHSV((K.pulse*.07)%1,.45,1) or Color3.fromRGB(255,243,214)
    end
    return K
end
return Newyear
