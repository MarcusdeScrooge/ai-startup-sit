-- R171. Private jets: JETLINE at LIBERTY FIELD sells four of them, one flies them oneself or leaves it to the autopilot, from NEW YORK to CAYO SOLARA (module Solara)
-- and back. A jet is one more machine of module Copter (bought, parked, boarded, seen by the others in the same way); here lie how it rolls, flies and lands, the
-- autopilot, the two airports, the hall, the charter flights and the tickets for those who have no jet.
local Jets={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos,abs,min,max,clamp,floor,exp,sqrt=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.clamp,math.floor,math.exp,math.sqrt
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
-- top: studs a second (the figure on the instruments), lift: speed at which it leaves the ground, push: how it gathers speed, body: half the width of the fuselage
Jets.models={
    {id="honzajet",asset="r171_jet_honda",title="HONZA HJ-4",price=2900000,seats=4,top=430,lift=128,push=52,turn=.60,radius=4,body=3.4,span=47,tall=16,length=50,low=3.4,eye=V(-1.1,7.3,-15.5),out=V(-8.5,0,-13),color=5,
        text="Самый маленький и самый послушный. Двигатели стоят над крылом"},
    {id="phenix",asset="r171_jet_phenom",title="EMBRAVO PHENIX 300",price=5500000,seats=7,top=500,lift=136,push=56,turn=.54,radius=4.4,body=3.6,span=57,tall=17.4,length=60,low=3.6,eye=V(-1.1,7.4,-17.6),out=V(-9,0,-13),color=1,
        text="Салон с креслами друг напротив друга и большими окнами"},
    {id="gulf",asset="r171_jet_g650",title="GULFSTORM G65",price=9800000,seats=14,top=580,lift=150,push=60,turn=.44,radius=5.6,body=5,span=105,tall=27.4,length=104,low=7,eye=V(-1.5,13,-40),out=V(-12,0,-30),color=2,
        text="Чёрный, с золотой полосой. На таких прилетают те, кого встречают"},
    {id="globe",asset="r178_jet_global7",title="BOMBARDO GLOBE 75",price=14500000,seats=17,top=650,lift=156,push=64,turn=.40,radius=6,body=5.4,span=111,tall=28.7,length=116,low=5.6,eye=V(-1.6,12.9,-46),out=V(-13,0,-34),color=1,
        text="Самый большой и самый быстрый. До острова меньше минуты"},
}
Jets.byId={} for i,m in ipairs(Jets.models) do m.jet=true m.index=i m.climb=m.top*.5 m.grip=1 m.spool=3 Jets.byId[m.id]=m end
Jets.PAY={honzajet=4200,phenix=5600,gulf=7600,globe=9000} Jets.WAIT=150 -- a charter flight, seconds between two of them
Jets.colors={} -- those of the helicopters
Jets.HALL=V(6560,0,2510)
-- the two airports: the strip (x0..x1 at z), where a jet waits, where a passenger stands. All strips run along x
function Jets.ports(R)
    if Jets.PORT then return Jets.PORT end local S=require(script.Parent:WaitForChild("Solara")) local a,b=S.AT.X,S.AT.Z
    Jets.PORT={liberty={id="liberty",name="LIBERTY FIELD",x0=4480,x1=6840,z=1755,y=.2,half=58,stands={{6420,2250},{6560,2250},{6700,2250}},arrive=V(6560,3.6,2404),face=0},
        solara={id="solara",name="CAYO SOLARA",x0=a-1000,x1=a+1000,z=b-250,y=.25,half=55,stands={{a-70,b-132},{a+70,b-132},{a+210,b-132}},arrive=V(a+40,4,b-34),face=pi}}
    Jets.PORT.liberty.other,Jets.PORT.solara.other=Jets.PORT.solara,Jets.PORT.liberty return Jets.PORT
end
function Jets.at(R,x,z,reach) local P=Jets.ports(R) for _,p in pairs(P) do local lx=x-R.origin if lx>p.x0-(reach or 500) and lx<p.x1+(reach or 500) and z>p.z-420-(reach or 0)*.3 and z<p.z+760+(reach or 0)*.3 then return p end end end
-- where one stands at the beginning of the strip, and which way the nose looks: always to the other airport
function Jets.line(p,m) local east=p.other.x0>p.x0 return east and p.x0+40+m.length*.5 or p.x1-40-m.length*.5,p.z,east and pi/2 or -pi/2,east and 1 or -1 end
-- one step of a flight by hand. s: x,y,z,yaw,speed,gas(0..1),pitch,roll,ground; x,y: the stick (right, up), l: throttle. W: module Copter's world. Answers "crash","sea","touch","off"
function Jets.step(m,s,x,y,l,dt,W)
    local function ease(a,b,r) return a+(b-a)*(1-exp(-dt*r)) end s.sx,s.sy=ease(s.sx or 0,x,5.5),ease(s.sy or 0,y,4) s.speed=s.speed or 0 s.gas=clamp((s.gas or 0)+l*dt*.6,0,1)
    local event if s.ground then
        local goal=s.gas<.03 and 0 or s.gas<.34 and 26+s.gas*120 or m.top*(.3+.7*s.gas) local braking=l<-.1
        if s.speed<goal and not braking then s.speed=min(goal,s.speed+m.push*(.35+.65*s.gas)*dt) else s.speed=max(goal<s.speed and not braking and goal or 0,s.speed-(braking and 78 or 20)*dt) end
        s.yaw+=s.sx*dt*clamp(s.speed/34,0,1)*(s.speed<90 and .85 or .85-.62*clamp((s.speed-90)/70,0,1)) s.roll=ease(s.roll or 0,0,6)
        local go=s.speed>m.lift and s.sy>.22 or s.speed>m.lift*1.32 s.pitch=ease(s.pitch or 0,s.speed>m.lift*.86 and max(0,s.sy)*.13 or 0,3)
        local fx,fz=sin(s.yaw),-cos(s.yaw) local nx,nz=s.x+fx*s.speed*dt,s.z+fz*s.speed*dt local n=s.speed>1 and W.block(V(s.x,s.y,s.z),V(nx,s.y,nz),m.radius*1.5,m.tall*.5)
        if n then if s.speed>62 then return "crash" end s.speed=0 s.gas=0 s.bump=8 else s.x,s.z=nx,nz end
        local fl,water=W.floor(s.x,s.y+3,s.z) if water then return "sea" end if fl<s.y-3 then s.ground=false s.vy=0 else s.y=fl end
        if go then s.ground=false s.pitch=max(s.pitch,.10) s.vy=8 event="off" end s.above=0 s.water=false return event
    end
    local goal=m.top*(.30+.70*s.gas) goal=max(goal,m.lift*.9)-m.top*.30*max(0,sin(s.pitch or 0)) s.speed=ease(s.speed,goal,s.speed<goal and .42 or .30)
    s.yaw+=s.sx*m.turn*dt*(1.15-.35*clamp(s.speed/m.top,0,1)) s.roll=ease(s.roll or 0,-s.sx*.92,2.6)
    local want=s.sy*.46 if s.y>1250 then want=min(want,(1400-s.y)/1400) end s.pitch=ease(s.pitch or 0,want,1.9) local vy=s.speed*sin(s.pitch)
    local weak=clamp((m.lift*.96-s.speed)/40,0,1) vy-=weak*46 local fl,water=W.floor(s.x,s.y+6,s.z) local h=s.y-fl
    if h<130 and vy<0 and abs(s.roll)<.7 then vy=max(vy,-(7+h*.42)) end -- near the ground it holds itself: one need not be an ace to land
    s.vy=ease(s.vy or 0,vy,4.5) local flat=s.speed*cos(s.pitch) local fx,fz=sin(s.yaw),-cos(s.yaw) local to=V(s.x+fx*flat*dt,s.y+s.vy*dt,s.z+fz*flat*dt)
    if h<420 then local n=W.block(V(s.x,s.y,s.z),to,m.radius*1.2,m.tall*.6) if n then return "crash" end end
    s.x,s.y,s.z=to.X,to.Y,to.Z s.above=s.y-fl s.water=water
    if s.y<=fl+.02 then if water then return "sea" end if abs(s.roll)>.62 or s.pitch<-.34 or fl>9 then return "crash" end s.sink=-(s.vy or 0) s.y=fl s.ground=true s.vy=0 s.speed*=.96 s.gas=min(s.gas,.3) return "touch" end
end
-- the autopilot: where it is after u studs along the way (0: the beginning of the strip). Answers y, z, and how fast it may be there
function Jets.route(R,m,from)
    local to=from.other local x,z,yaw,dir=Jets.line(from,m) local touch=dir>0 and to.x0+260 or to.x1-260 local far=abs(touch-x) local q={from=from,to=to,x=x,z=z,dir=dir,yaw=yaw,far=far,all=far+1250,up=m.lift^2/(2*m.push)+40,high=640}
    local function S(u) u=clamp(u,0,1) return u*u*u*(u*(u*6-15)+10) end
    function q.at(u)
        local y=from.y+(to.y-from.y)*S(u/far) local climb=S((u-q.up)/4200) local fall=S((far-u)/5200) y+=q.high*min(climb,1)*fall if u>=far then y=to.y end
        return y,z+(to.z-z)*S((u-3200)/max(1,far-9000)),u<far and min(m.top,max(m.lift*1.08,m.lift*1.08+(far-u)*.085)) or max(0,sqrt(max(0,2*46*(q.all-u))))
    end
    return q
end
-- ===================================================================== the server: called by Copter.server with its own state
-- c: as Copter; S: its state; X; shelf,touch,show,tell,release
function Jets.server(c,S,h)
    local R,X=c.R,c.R.origin local P=Jets.ports(R) local J={charter={},paid={},filmed={}} S.jets=J local players=game:GetService("Players")
    local function free(p,port) for i,w in ipairs(port.stands) do local taken=false for _,q in ipairs(players:GetPlayers()) do if q~=p then local o=Jets.read(q:GetAttribute("Copter")) if o and not q:GetAttribute("Flying") and (o.x-X-w[1])^2+(o.z-w[2])^2<70^2 then taken=true break end end end if not taken then return w,i end end return port.stands[1],1 end J.free=free
    -- on a stand of an airport: after the sale, when it is called, when it comes home
    function J.park(p,id,port) local s=h.shelf(p) if not s or not s.own[id] or S.fly[p] then return false end port=port or P.liberty local w=free(p,port) s.on=id s.at={w[1],port.y,w[2],0} h.touch(p) h.show(p) return true end
    function J.mine(s) local best for _,m in ipairs(Jets.models) do if s.own[m.id] then best=m.id end end return s.on and Jets.byId[s.on] and s.own[s.on] and s.on or best end
    local function near(p,v,d) local r=c.rootOf(p) return p:GetAttribute("OnFoot")==true and r and ((r.Position-V(X+v.X,0,v.Z))*V(1,0,1)).Magnitude<d end J.near=near
    function J.desk(p) for _,port in pairs(P) do if near(p,port.arrive,300) then return port end end end
    function J.call(p) -- at a desk: his jet comes to this airport
        local port=J.desk(p) local s=h.shelf(p) if not port or not s then return end local id=J.mine(s) if not id then h.tell(p,"note","ДЖЕТ МОЖНО КУПИТЬ В JETLINE, В АЭРОПОРТУ НЬЮ-ЙОРКА") return end if J.park(p,id,port) then h.tell(p,"jet","here",id) return true end
    end
    function J.put(p,what) -- in the jet, standing or rolling on an airport: to the beginning of the strip, or to a stand
        local f=S.fly[p] if not f or not f.m.jet then return end local port=Jets.at(R,f.x,f.z,300) if not port or f.y>port.y+12 then return end local x,z,yaw
        if what=="line" then x,z,yaw=Jets.line(port,f.m) f.lined=os.clock() f.from=port.id else local w=free(p,port) x,z,yaw=w[1],w[2],0 end
        f.x,f.y,f.z,f.yaw,f.t,f.bad=X+x,port.y,z,yaw,os.clock(),0 h.tell(p,"jet","put",what,f.x,f.y,f.z,f.yaw) return true
    end
    function J.skip(p) -- the rest of an automatic flight is left out
        local f=S.fly[p] if not f or not f.m.jet or not f.lined or not f.from or os.clock()-f.lined<7 or J.charter[p] then return end local port=P[f.from].other f.lined=nil local w=free(p,port) f.x,f.y,f.z,f.yaw,f.t,f.bad=X+w[1],port.y,w[2],0,os.clock(),0 h.tell(p,"jet","put","stand",f.x,f.y,f.z,f.yaw) return true
    end
    -- charter: one takes a flight at a desk, brings the guests to the other airport and is paid there
    function J.take(p)
        local port=J.desk(p) local s=h.shelf(p) if not port or not s then return end local id=J.mine(s) if not id then h.tell(p,"note","ДЛЯ ЧАРТЕРА НУЖЕН СВОЙ ДЖЕТ") return end if c.stars(p)>0 then h.tell(p,"note","С РОЗЫСКОМ ПАССАЖИРЫ НЕ ПОЛЕТЯТ") return end
        local t=os.clock() if t-(J.paid[p] or -999)<Jets.WAIT then h.tell(p,"note","СЛЕДУЮЩИЙ РЕЙС ЧЕРЕЗ "..math.ceil(Jets.WAIT-(t-J.paid[p])).." С") return end
        local o=Jets.read(p:GetAttribute("Copter")) if not o or not o.m.jet or Jets.at(R,o.x,o.z,0)~=port then if not J.park(p,id,port) then return end end J.charter[p]={from=port.id,to=port.other.id} p:SetAttribute("Charter",port.other.id) h.tell(p,"jet","charter",port.other.id,Jets.PAY[id] or 4000) return true
    end
    function J.landed(p,f) local q=J.charter[p] if not q or not f.m.jet then return end local port=Jets.at(R,f.x,f.z,0) if not port or port.id~=q.to then return end J.charter[p]=nil J.paid[p]=os.clock() p:SetAttribute("Charter",nil) local sum=Jets.PAY[f.id] or 4000 c.Economy.add(p,sum,"charter") h.tell(p,"jet","paid",sum) return sum end
    function J.gone(p) J.charter[p]=nil J.paid[p]=nil end players.PlayerRemoving:Connect(J.gone)
    J.cabin=require(script.Parent:WaitForChild("JetCabin")).server(c,S,h,J,Jets) -- R178: the cabin and the friends in it
    return J
end
-- ===================================================================== on the device: called by Copter.client
-- K: its table, k: what it lends (controls, W, seat, wire(), net(), gui, pad, up, dn, out, dash, look(dt) -> yaw and pitch of the view, sent(f))
function Jets.client(c,K,k)
    local G,R,player=c.G,c.R,c.player local X=R.origin local P=Jets.ports(R) local J={K=K} local input=c.input
    local ink,mint,amber,white,red=rgb(0x10161D),rgb(0x7CF0A8),rgb(0xFFBD59),Color3.new(1,1,1),rgb(0xFF6A55)
    local gui=Instance.new("ScreenGui") gui.Name="NYDJet" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=61 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui") J.gui=gui
    local function button(name,text,color) local b=Instance.new("TextButton") b.Name=name b.AnchorPoint=Vector2.new(1,0) b.BackgroundColor3=rgb(color) b.BackgroundTransparency=.08 b.BorderSizePixel=0 b.Text=text b.TextSize=14 b.Font=Enum.Font.GothamBlack b.TextColor3=white b.Selectable=false b.Parent=gui local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,12) u.Parent=b return b end
    local auto,place=button("Auto","АВТОПИЛОТ",0x1F5FB4),button("Place","НА ПОЛОСУ",0x24303C)
    local dark=Instance.new("Frame") dark.Name="Dark" dark.Size=UDim2.fromScale(1,1) dark.BorderSizePixel=0 dark.BackgroundColor3=Color3.new(0,0,0) dark.BackgroundTransparency=1 dark.ZIndex=5 dark.Parent=gui
    local gas=Instance.new("Frame") gas.Name="Gas" gas.AnchorPoint=Vector2.new(1,1) gas.Size=UDim2.fromOffset(8,150) gas.BackgroundColor3=ink gas.BackgroundTransparency=.3 gas.BorderSizePixel=0 gas.Parent=gui local fill=Instance.new("Frame") fill.Name="Fill" fill.AnchorPoint=Vector2.new(0,1) fill.Position=UDim2.fromScale(0,1) fill.Size=UDim2.fromScale(1,0) fill.BackgroundColor3=mint fill.BorderSizePixel=0 fill.Parent=gas
    function J.layout() local v=workspace.CurrentCamera.ViewportSize local low=v.Y<520 local w,h=low and 138 or 160,low and 38 or 44 auto.Size=UDim2.fromOffset(w,h) auto.Position=UDim2.new(1,low and -24 or -34,0,low and 62 or 84) place.Size=UDim2.fromOffset(w,h) place.Position=UDim2.new(1,low and -24 or -34,0,(low and 62 or 84)+h+8) gas.Position=UDim2.new(1,low and -6 or -12,1,low and -14 or -30) end
    local lastDash local function dash(text,color) if text~=lastDash then lastDash=text k.dash.Text=text k.dash.TextColor3=color end end
    local function fade(f,act) f.fade={t=0,act=act} end
    function J.start(f) local s=f.s s.ground,s.speed,s.gas,s.pitch,s.roll=true,0,0,0,0 gui.Enabled=true J.layout() dark.BackgroundTransparency=1 K.say(input.TouchEnabled and "ЖМИТЕ «АВТОПИЛОТ» ИЛИ ВЫЕЗЖАЙТЕ НА ПОЛОСУ САМИ: ▲ ГАЗ, ▼ ТОРМОЗ" or "P АВТОПИЛОТ   •   L НА ПОЛОСУ   •   ПРОБЕЛ ГАЗ, CTRL ТОРМОЗ, W НОС ВВЕРХ",6) end
    function J.finish() gui.Enabled=false dark.BackgroundTransparency=1 if J.film_ then J.film_=nil end end
    function J.auto() -- by hand <-> by itself; from a stand it first goes to the strip
        local f=K.flying if not f or not f.m.jet or f.fade or f.sent or J.cabin and J.cabin.on then return end
        if f.auto then if f.auto.u and f.auto.u>f.auto.q.far or f.s.ground then return end f.auto=nil f.s.gas=clamp((f.s.speed/f.m.top-.3)/.7,.2,1) K.say("УПРАВЛЕНИЕ ВАШЕ",2.5) return true end
        if f.s.ground then f.want="auto" fade(f,function() k.net():FireServer("jetput","line") end) return true end
        K.say("АВТОПИЛОТ ВКЛЮЧАЕТСЯ НА ЗЕМЛЕ",2.5)
    end
    function J.place() local f=K.flying if not f or not f.m.jet or f.fade or f.sent then return end if f.auto then if f.auto.u and f.auto.u>900 and os.clock()-f.auto.t0>7 and not player:GetAttribute("Charter") then fade(f,function() k.net():FireServer("jetskip") end) return true end return end if not f.s.ground or f.s.speed>70 then K.say("СНАЧАЛА ОСТАНОВИТЕСЬ",2) return end local port=Jets.at(R,f.s.x,f.s.z,300) if not port then return end f.want=nil local x,z=Jets.line(port,f.m) local lined=abs(f.s.x-X-x)<30 and abs(f.s.z-z)<20 fade(f,function() k.net():FireServer("jetput",lined and "stand" or "line") end) return true end
    auto.Activated:Connect(J.auto) place.Activated:Connect(J.place) input.InputBegan:Connect(function(io,used) if used or not K.flying or not K.flying.m.jet or J.cabin and J.cabin.on then return end if io.KeyCode==Enum.KeyCode.P then J.auto() elseif io.KeyCode==Enum.KeyCode.L then J.place() end end)
    function J.put(what,x,y,z,yaw) -- the server has set the jet down somewhere
        local f=K.flying if not f or not f.m.jet then return end local s=f.s s.x,s.y,s.z,s.yaw=x,y,z,yaw s.ground,s.speed,s.gas,s.pitch,s.roll,s.vy=true,0,0,0,0,0 f.camYaw=yaw f.auto=nil if f.fade then f.fade.back=true end
        if what=="line" and f.want=="auto" then local port=Jets.at(R,x,z,300) if port then f.auto={q=Jets.route(R,f.m,port),u=0,v=0,t0=os.clock()} K.say("КУРС НА "..port.other.name,3) end elseif what=="line" then K.say("ПОЛОСА ВАША. ДЕРЖИТЕ ▲ И ПОДНИМАЙТЕ НОС",3.5) elseif what=="stand" then K.say("СТОЯНКА. МОЖНО ВЫХОДИТЬ",3) if f.arrived then f.arrived=nil task.delay(.9,function() if K.flying==f and not f.sent and not (J.cabin and J.cabin.on) then K.leave() end end) end end f.want=nil
    end
    local function smoke(s,m) if G.puff then pcall(G.puff,V(s.x,s.y+.6,s.z)) end end
    -- one frame of the own flight
    function J.frame(f,dt)
        local s,m,o=f.s,f.m,f.o local x,y,l=k.controls() if f.sent or f.fade or J.cabin and J.cabin.on then x,y,l=0,0,-1 end
        if f.fade then local q=f.fade q.t+=dt if not q.did and q.t>.32 then q.did=true q.act() end if q.did and (q.back or q.t>3) then q.out=(q.out or 0)+dt dark.BackgroundTransparency=clamp(q.out/.45,0,1) if q.out>.45 then f.fade=nil end else dark.BackgroundTransparency=1-clamp(q.t/.3,0,1) end end
        if f.down and not f.sent then s.pitch,s.roll=-.45,(s.roll or 0)+dt*1.2 s.speed=max(150,s.speed) s.y-=s.speed*.45*dt s.x+=sin(s.yaw)*s.speed*.8*dt s.z-=cos(s.yaw)*s.speed*.8*dt local fl=k.W.floor(s.x,s.y+4,s.z) if s.y<=fl+1 then s.y=fl K.crash() end
        elseif f.auto and not f.sent then local a=f.auto local q=a.q local left=dt while left>0 do local d=min(left,1/30) left-=d local _,_,top=q.at(a.u) a.v=a.v<top and min(top,a.v+m.push*(a.v>m.lift and .8 or 1)*d) or max(top,a.v-90*d) if a.u<q.far then a.v=max(a.v,14) end a.u=min(q.all,a.u+a.v*d) end
            local y1,z1=q.at(a.u) local y2,z2=q.at(min(q.all,a.u+12)) local nx=X+q.x+q.dir*a.u local yaw=math.atan2(q.dir*12,-(z2-z1)) local bend=((yaw-s.yaw+pi)%(2*pi)-pi)/max(dt,.001) s.x,s.y,s.z,s.yaw=nx,y1,z1,yaw s.speed=a.v local up=a.u<q.far and math.atan2(y2-y1,12) or 0
            local nose=a.u>q.up*.9 and a.u<q.far and .05+up or 0 if a.u>q.far-700 and a.u<q.far then nose=.07 end s.pitch=(s.pitch or 0)+(nose-(s.pitch or 0))*min(1,dt*2.4) s.roll=(s.roll or 0)+(clamp(-bend*3.2,-.5,.5)-(s.roll or 0))*min(1,dt*2) local was=s.ground s.ground=a.u<q.up or a.u>=q.far if s.ground and not was then f.kick=.5 smoke(s,m) end s.above=y1-q.to.y s.water=false s.gas=.8
            if a.v<2 and a.u>=q.far then f.auto=nil s.speed,s.gas=0,0 f.arrived=true K.say("ДОБРО ПОЖАЛОВАТЬ: "..q.to.name,4) fade(f,function() k.net():FireServer("jetput","stand") end) end
        elseif not f.sent then local left=dt while left>0 do local d=min(left,1/40) left-=d local e=Jets.step(m,s,x,y,l,d,k.W) if e=="crash" or e=="sea" then if e=="sea" and G.splash then pcall(G.splash,V(s.x,-6,s.z),60) end K.crash() break elseif e=="touch" then f.kick=clamp((s.sink or 0)/30,.15,1) smoke(s,m) local port=Jets.at(R,s.x,s.z,0) K.say(port and "ПОСАДКА: "..port.name or "ПОСАДКА",2.5) f.home=port~=nil elseif e=="off" then K.say("ВЗЛЁТ",1.6) end end
            if s.x<X-5600 or s.x>X+28500 or s.z<-5600 or s.z>7400 then if not s.ground then local cx=clamp(s.x-X,1200,25000) local home=math.atan2(X+cx-s.x+(s.x<X and 3000 or 0),-(1700-s.z)) local d=(home-s.yaw+pi)%(2*pi)-pi s.yaw+=clamp(d,-dt*.9,dt*.9) if f.t>(f.edge or 0) then f.edge=f.t+6 K.say("ДАЛЬШЕ ТОЛЬКО ОКЕАН. ПОВОРАЧИВАЕМ") end end end
        end
        o.u.load=s.gas*.5 o.u.push=clamp(s.speed/m.top,0,1) o.u.engine(f.sent and .3 or .45+.55*s.gas,dt) o.u.pose(C(s.x,s.y,s.z)*A(0,-s.yaw,0)*A(s.pitch or 0,0,s.roll or 0)) k.seat(o)
        -- the camera: behind, further away the faster it goes; the first seconds of an automatic flight and the landing are seen from the side
        local cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable f.kick=max(0,(f.kick or 0)-dt*2) local yawV,pitchV=k.look(dt) f.camYaw=(f.camYaw or s.yaw)+(((s.yaw-(f.camYaw or s.yaw)+pi)%(2*pi))-pi)*min(1,dt*2.6) local eye=V(s.x,s.y+m.tall*.42,s.z) local a=f.auto local shot
        if a and not k.looking() then local q=a.q if a.u<q.up+900 then shot={V(q.x+q.dir*(q.up*.55),9,q.z+74),60} elseif a.u>q.far-1500 and a.u<q.far+260 then shot={V(q.dir>0 and q.to.x0+120 or q.to.x1-120,12,q.to.z+92),58} elseif a.u>q.up+900 and a.u<q.up+5200 then local cf=C(s.x,s.y,s.z)*A(0,-s.yaw,0) shot={cf*V(-m.span*.62,m.tall*.5,-m.length*.75),62,true} end end
        if shot then local at=shot[3] and shot[1] or V(X+shot[1].X,shot[1].Y,shot[1].Z) cam.CFrame=CFrame.lookAt(at,eye) cam.FieldOfView=shot[2] else
            local far=m.length*1.02+16+10*clamp(s.speed/m.top,0,1) local dir=A(0,-f.camYaw+yawV,0)*A(-pitchV+.06,0,0) local at=eye+dir:VectorToWorldSpace(V(0,0,far)) local fl=k.W.floor(at.X,at.Y+30,at.Z) if at.Y<fl+3 then at=V(at.X,fl+3,at.Z) end
            cam.CFrame=CFrame.lookAt(at,eye+V(sin(s.yaw),0,-cos(s.yaw))*14)*C(sin(f.t*47)*f.kick*.5,cos(f.t*41)*f.kick*.5,0) cam.FieldOfView=68+12*clamp(s.speed/m.top,0,1) end cam.Focus=C(eye)
        fill.Size=UDim2.fromScale(1,s.gas) local port=Jets.at(R,s.x,s.z,300) local goal=f.auto and f.auto.q.to or port and port.other or (s.x-X>15000 and P.liberty or P.solara) local km=max(0,sqrt((s.x-X-(goal.x0+goal.x1)/2)^2+(s.z-goal.z)^2)-900)*.28/1000
        auto.Visible=not f.fade and not f.sent and (f.auto~=nil and not s.ground or f.auto==nil and s.ground and port~=nil) auto.Text=f.auto and "ВЕСТИ САМОМУ" or "АВТОПИЛОТ" k.pads(not f.auto and not f.sent) gas.Visible=not f.auto place.Visible=not f.fade and not f.sent and (f.auto and f.auto.u>900 and f.auto.u<f.auto.q.far and os.clock()-f.auto.t0>7 and not player:GetAttribute("Charter") or not f.auto and s.ground and port~=nil and s.speed<70) or false place.Text=f.auto and "ПРОПУСТИТЬ" or port and abs(s.z-port.z)<30 and "НА СТОЯНКУ" or "НА ПОЛОСУ"
        k.out.Visible=s.ground==true and s.speed<4 and not f.auto and not f.fade
        dash(s.ground and s.speed<2 and m.title or string.format("%d КМ/Ч     %d М     %.1f КМ",floor(s.speed+.5),floor(max(0,s.above or 0)*.28+.5),km),s.ground and mint or s.water and (s.above or 99)<70 and red or white)
        f.send-=dt if f.send<=0 and not f.sent and not f.fade then f.send=.1 k.wire():FireServer(s.x,s.y,s.z,s.yaw,s.pitch or 0,s.roll or 0) end
    end
    function J.leave() local f=K.flying local s=f.s if not s.ground then K.say("СНАЧАЛА ПРИЗЕМЛИТЕСЬ") return false end if s.speed>5 then K.say("СНАЧАЛА ОСТАНОВИТЕСЬ") return false end return not f.fade end
    -- ---------- the ticket: a flight as a passenger, four shots
    J.FILM=17
    function J.ride(way,w) -- f of module Copter: {taxi,m,u,t,s}
        local from=P[w.from] local m=Jets.byId.phenix local q=Jets.route(R,m,from) return {q=q,m=m}
    end
    function J.film(f,dt)
        f.t+=dt local t=f.t if not player:GetAttribute("Taxi") and t>.6 or t>J.FILM+4 then K.finish() return end local q=f.jet.q local m=f.jet.m
        local u if t<4.6 then u=40+m.lift*.9*t+18*t*t elseif t<9 then u=q.up+5200+(t-4.6)*m.top elseif t<12.5 then u=q.far*.55+(t-9)*m.top else local r=t-12.5 u=min(q.all,q.far-900+r*330-r*r*18) end
        local y,z=q.at(u) local y2,z2=q.at(min(q.all,u+12)) local yaw=math.atan2(q.dir*12,-(z2-z)) local nose=u>q.up*.9 and u<q.far and .05+math.atan2(y2-y,12) or 0 if t<4.6 and u<q.up*1.1 then nose=max(0,(u-q.up*.75)/(q.up*.35))*.12 end local cf=C(X+q.x+q.dir*u,y,z)*A(0,-yaw,0)*A(nose,0,sin(t*.6)*.03) local p=cf.Position f.s.x,f.s.y,f.s.z=p.X,p.Y,p.Z
        if f.u then f.u.engine(.95,dt) f.u.pose(cf) end local cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable local eye,look
        if t<4.6 then eye=V(X+q.x+q.dir*(q.up*.72),8,q.z+66) look=p+V(0,5,0) elseif t<9 then eye=(cf*C(-46,9,-52+(t-4.6)*3)).Position look=p+V(0,6,0) elseif t<12.5 then eye=(cf*C(5.5,12,34)).Position look=(cf*C(0,2,-120)).Position else eye=V(X+(q.dir>0 and q.to.x0+40 or q.to.x1-40),11,q.to.z+84) look=p+V(0,6,0) end
        cam.CFrame=CFrame.lookAt(eye,look) cam.Focus=C(p) cam.FieldOfView=t>=9 and t<12.5 and 70 or 58
    end
    -- ---------- the hall: module Showroom brings the sellers and the card
    local base=C(X+Jets.HALL.X,.62,Jets.HALL.Z) local tones={} local stands={} J.stands=stands local AT={{170,-4},{88,-2},{-24,2},{-154,2}}
    local hall={id="jetline",name="JETLINE",base=base,W=440,D=130,lane=-66,near=330,pace=14,homes={V(126,0,-60),V(36,0,-60),V(0,0,44)},tie=0xC9A860,items={},colors=c.colors,mineText="Этот уже ваш. Подать на стоянку?",mineWord="ВАШ ДЖЕТ",takeText="ПОДАТЬ НА СТОЯНКУ",after="Джет ждёт перед ангаром"}
    for i,m in ipairs(Jets.models) do hall.items[i]={at=C(AT[i][1],0,AT[i][2]),half=V(m.body+1.2,m.tall/2,m.length*.46),maker="JETLINE",name=m.title,kind=m.seats.." мест",price=m.price,line=m.text..".",bars={{"СКОРОСТЬ",m.top.." км/ч",m.top/680},{"РАЗГОН",string.format("%.1f",m.push/6.6).." / 10",m.push/66},{"МАНЁВРЕННОСТЬ",string.format("%.1f",m.turn*15).." / 10",m.turn/.66}}} end
    function hall.mine(i) return K.owned(Jets.models[i].id)~=nil end function hall.tone(i) return tones[i] or K.owned(Jets.models[i].id) or Jets.models[i].color end function hall.paint(i,n) tones[i]=n K.tone=n local u=stands[i] if u then u.tint(n) end end
    function hall.select(i) K.view=Jets.models[i] K.tone=hall.tone(i) end function hall.closed() K.view=nil end function hall.buy(i) if k.net() then k.net():FireServer("buy",Jets.models[i].id,hall.tone(i)) end end hall.take=hall.buy J.hall=hall
    function J.close() if G.showroom and G.showroom.on and G.showroom.on.hall==hall then G.showroom.close() end end function J.open(i) return G.showroom and G.showroom.open(hall,i) end
    -- ---------- the building, the desks
    local host=Instance.new("Folder") host.Name="NYDJetline" host.Parent=workspace local built local part=c.Park.part local N=Enum.Material
    local function desk(name,action,object,cf,op,hold) local p=part(host,cf,V(1,1,1),0,nil,{alpha=1}) p.Name=name local q=Instance.new("ProximityPrompt") q.Name=name q.ActionText=action q.ObjectText=object q.MaxActivationDistance=11 q.HoldDuration=hold or .25 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=p q.Triggered:Connect(function() if k.net() then k.net():FireServer(op) end end) return q end J.desk=desk
    local function build()
        local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild("jet_hall") local d=c.Rooms.DATA.jet_hall if not src or not d then return false end local cf=C(X+Jets.HALL.X,.02,Jets.HALL.Z)*A(0,pi,0) local m=Instance.new("Model") m.Name="Hall" if c.Rooms.dress(m,src,cf)==0 then m:Destroy() return false end m.Parent=host
        for _,q in ipairs(d.solids) do local at=cf*(q.r and CFrame.new(q.p[1],q.p[2],q.p[3],table.unpack(q.r)) or C(q.p[1],q.p[2],q.p[3])) local p=part(m,at,V(q.s[1],q.s[2],q.s[3]),0x222222,nil,{alpha=1}) p.CanCollide=true p.CanQuery=true p.Name="Solid" if q.s[2]>2 and R.space then R.space.add(at,p.Size,N.Concrete,nil,nil,true) end end
        for _,l in ipairs(d.live or {}) do local p=part(m,cf*C(l.p[1],l.p[2],l.p[3]),V(.2,.2,.2),0,nil,{alpha=1}) local q=Instance.new("PointLight") q.Color=rgb(tonumber(l.c,16)) q.Range=l.r q.Brightness=l.b q.Shadows=false q.Enabled=false q.Parent=p game:GetService("CollectionService"):AddTag(q,"NYDNight") end
        G.roofs=G.roofs or {} G.roofs[#G.roofs+1]={X+Jets.HALL.X-231,Jets.HALL.Z-71,X+Jets.HALL.X+231,Jets.HALL.Z+71,0,46}
        part(host,C(X+6560,-.28,2270),V(460,.7,330),0x8C9094,N.Concrete).CanCollide=true for _,w in ipairs(P.liberty.stands) do part(host,C(X+w[1],.09,w[2]+10),V(.7,.04,150),0xF2C14A) part(host,C(X+w[1],.09,w[2]-62),V(18,.04,.7),0xF2C14A) end
        desk("JetCall","Подать свой джет","JETLINE",C(X+6552,4,2468),"jetcall") desk("JetCharter","Взять чартерный рейс","Гости летят на CAYO SOLARA",C(X+6560,4,2468),"jetcharter") desk("JetTicket","Купить билет за $1,500","CAYO SOLARA",C(X+6568,4,2468),"jetticket",.5) return true
    end
    local frame=0
    function J.tick(dt) -- the hall comes and goes with the one who is near
        if J.cabin then J.cabin.tick(dt) end
        frame+=1 if frame%20~=1 then return end local ch=player.Character local hrp=ch and ch:FindFirstChild("HumanoidRootPart") local at=c.street and c.street.on and hrp and hrp.Position or c.where and c.where() or hrp and hrp.Position if not at then return end
        local d=((at-V(X+Jets.HALL.X,at.Y,Jets.HALL.Z))*V(1,0,1)).Magnitude if d<1500 and not built then built=build() end
        local here=d<430 and at.Y<300 if here then for i,m in ipairs(Jets.models) do if not stands[i] then local u=k.visual(m,hall.tone(i)) if u then stands[i]=u u.hull.CanCollide=true u.pose(base*hall.items[i].at) end break end end elseif next(stands) then for i,u in pairs(stands) do u.model:Destroy() end table.clear(stands) J.close() end
    end
    function J.on(op,a,b,d,e,f,g) -- what the server says
        if (op=="ask" or op=="guest" or op=="crew") and J.cabin then J.cabin.say(op,a,b) elseif op=="put" then J.put(a,b,d,e,f) elseif op=="here" then K.say(Jets.byId[a].title.." НА СТОЯНКЕ",4) elseif op=="charter" then K.say("ГОСТИ НА БОРТУ: ЛЕТИМ В "..P[a].name..". ОПЛАТА $"..b,6) elseif op=="paid" then K.say("РЕЙС ВЫПОЛНЕН   +$"..a,5) end
    end
    do local ok,res=pcall(require(script.Parent:WaitForChild("JetCabin")).client,c,K,J,k,Jets) if ok then J.cabin=res else warn("[NYD] jet cabin: "..tostring(res)) end end -- R178
    G.jets=J return J
end
function Jets.read(s) local id,color,x,y,z,yaw=string.match(type(s)=="string" and s or "","^(%a+);(%d+);(%-?[%d%.]+);(%-?[%d%.]+);(%-?[%d%.]+);(%-?[%d%.]+)$") local m=id and Jets.byId[id] return x and {id=id,m=m or {},x=tonumber(x),y=tonumber(y),z=tonumber(z)} or nil end
return Jets
