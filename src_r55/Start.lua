-- R105. The first two minutes of somebody new: he sits in his car at once, fetches a debt from Vince, gets his first money within a minute,
-- then the police want him and his own car park is the way out. After that the whole city is open. R135: first the film of the arrival (the owner misses it), which a tap skips, then the car.
local Start={}
local V,C=Vector3.new,CFrame.new
local floor,ceil,min,max=math.floor,math.ceil,math.min,math.max
Start.CAR="kanzo"
Start.FROM={-627,2290,0} -- Sixth Avenue, going north: x, z from the zero point of the city, turn
Start.DROP={-627,1690}
Start.PAY={2000,5500}
Start.STEPS={"in the car","moved off","first money","home"}
Start.CHASE={PAY=2500,STARS=2} -- R139: the way home after the first night (module Night)
local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
-- ------------------------------------------------------------------------------------------------ server
-- c: R,store,fresh(p),mark(p,done),carAt,rootOf(p),give(p,id,pos,yaw),park(p),home(p),gate(p) -> position,pay(p,sum,why),setStars(p,n),funnel(p,n,name),now
function Start.server(c)
    local R=c.R local now=c.now or os.clock local S={on=setmetatable({},{__mode="k"})} local net
    local function tell(p,...) if net then net:FireClient(p,...) end end
    function S.goal(p) local q=S.on[p] if not q then return end if q.step==0 then return end if q.step==1 then return V(R.origin+Start.DROP[1],0,Start.DROP[2]) end return c.gate(p) end
    local function show(p) local q=S.on[p] p:SetAttribute("Start",q and q.step or nil) if q then local g=S.goal(p) tell(p,"step",q.step,g) end end
    S.film=setmetatable({},{__mode="k"})
    function S.arrive(p) -- true: he begins in the street and not at home
        if S.on[p] or not c.fresh(p) then return false end
        if c.film~=false then if not S.film[p] then S.film[p]=now() p:SetAttribute("StartFilm",true) end return false end -- at home, while his device shows him how he came here
        return S.begin(p)
    end
    function S.begin(p)
        S.film[p]=nil p:SetAttribute("StartFilm",nil) if S.on[p] then return false end
        c.mark(p) S.on[p]={step=0,t=now(),first=true} if c.night and c.night(p,true) then show(p) return true end S.on[p]=nil -- R139: the job on the roof first
        local f=Start.FROM if not c.give(p,Start.CAR,V(R.origin+f[1],.1,f[2]),f[3]) then return false end
        S.on[p]={step=1,t=now(),from=V(R.origin+f[1],0,f[2])} show(p) c.funnel(p,1,Start.STEPS[1]) return true
    end
    function S.again(p) -- somebody who has been here for long goes with the crew, Vince has called him
        if S.on[p] or S.film[p] or not c.night then return false end S.on[p]={step=0,t=now()} if not c.night(p,false) then S.on[p]=nil return false end show(p) return true
    end
    function S.getaway(p) -- out of the penthouse, in the car of its owner, the police behind
        local q=S.on[p] if not q then return false end local f=Start.FROM if not c.give(p,c.fast or Start.CAR,V(R.origin+f[1],.1,f[2]),f[3]) then S.done(p,"skip") return false end
        q.step=2 q.t=now() q.night=true q.from=V(R.origin+f[1],0,f[2]) c.setStars(p,Start.CHASE.STARS) show(p) if q.first then c.funnel(p,4,"in the car of Voss") end return true
    end
    function S.done(p,how)
        local q=S.on[p] if not q then return end S.on[p]=nil if q.step==0 and c.dawn then c.dawn(p) end show(p) c.setStars(p,0) if q.first or not c.night then c.mark(p,true) end
        if q.night then
            if q.first then c.funnel(p,how=="home" and 5 or 6,how=="home" and "at the base" or "at the base by another way") end if how=="home" then c.pay(p,Start.CHASE.PAY,"start") end
            c.base(p) tell(p,"done",how=="home" and Start.CHASE.PAY or 0,true) return true
        end
        if how=="home" then c.pay(p,Start.PAY[2],"start") c.funnel(p,4,Start.STEPS[4]) c.park(p) tell(p,"done",Start.PAY[2]) else c.home(p) tell(p,"skip") end return true
    end
    function S.caught(p) -- the first arrest is no arrest: a friend pulls him out
        local q=S.on[p] if not q or q.step==0 then return false end if q.night then S.on[p]=nil show(p) c.setStars(p,0) if q.first then c.mark(p,true) end c.base(p,true) tell(p,"saved",0) return true end S.on[p]=nil show(p) c.setStars(p,0) c.mark(p,true) c.pay(p,Start.PAY[2]/2,"start") tell(p,"saved",Start.PAY[2]/2) return true
    end
    function S.tick()
        local t=now()
        for p,at in pairs(S.film) do if not p.Parent then S.film[p]=nil elseif t-at>240 then S.begin(p) end end -- his device never came back from the film
        for p,q in pairs(S.on) do
            if not p.Parent then S.on[p]=nil else
                local at=c.carAt[p] if p:GetAttribute("OnFoot") then local r=c.rootOf(p) at=r and r.Position end local g=S.goal(p)
                if at and q.from and not q.moved and ((at-q.from)*V(1,0,1)).Magnitude>26 then q.moved=true c.funnel(p,2,Start.STEPS[2]) end
                local d=at and g and ((at-g)*V(1,0,1)).Magnitude or 1e9
                if q.step==0 then if p:GetAttribute("InApartment") and t-q.t>3 or t-q.t>540 then S.done(p,"skip") end
                elseif q.step==1 and d<34 then
                    q.step=2 q.t=t c.pay(p,Start.PAY[1],"start") c.funnel(p,3,Start.STEPS[3]) c.setStars(p,1) show(p) tell(p,"money",Start.PAY[1])
                elseif q.step==2 and d<44 then S.done(p,"home")
                elseif t-q.t>300 then S.done(p,q.night and "skip" or "late") end
            end
        end
    end
    net=Instance.new("RemoteEvent") net.Name="StartNet" net.Parent=c.store S.net=net net.OnServerEvent:Connect(function(p,op) if op=="film" and S.film[p] then S.begin(p) elseif op=="skip" and S.on[p] then S.done(p,"skip") elseif op=="hello" then show(p) end end)
    if not c.still then task.spawn(function() while true do task.wait(.25) local ok,err=pcall(S.tick) if not ok then warn("[NYD] start: "..tostring(err)) task.wait(4) end end end) end
    return S
end
-- ------------------------------------------------------------------------------------------------ client
-- c: G,R,player,street,ui,store,input,say(title,sub,sec,color),chime(),go(place),ask(o,done),car() -> v or nil
function Start.client(c)
    local G,player,street,input=c.G,c.player,c.street,c.input local K={} local net local AMBER,RED,GREEN=0xFFC24A,0xFF6A5C,0x9BE36C
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
    function K.on() return player:GetAttribute("Start")~=nil end
    local gui=Instance.new("ScreenGui") gui.Name="NYDStart" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=9 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui") K.gui=gui
    local function label(y,size,color) local t=Instance.new("TextLabel") t.AnchorPoint=Vector2.new(.5,.5) t.BackgroundTransparency=1 t.Position=UDim2.fromScale(.5,y) t.Size=UDim2.new(.9,0,0,size*1.3) t.Font=Enum.Font.GothamBlack t.TextSize=size t.TextColor3=rgb(color) t.TextStrokeTransparency=.35 t.Text="" t.Parent=gui return t end
    local big,small=label(.4,44,0xFFFFFF),label(.47,20,AMBER)
    local skip=Instance.new("TextButton") skip.Name="StartSkip" skip.AnchorPoint=Vector2.new(1,0) skip.Size=UDim2.fromOffset(148,40) skip.BackgroundColor3=rgb(0x18202B) skip.BackgroundTransparency=.2 skip.BorderSizePixel=0 skip.Font=Enum.Font.GothamBold skip.TextSize=14 skip.TextColor3=rgb(0xC9D4DF) skip.Text="ПРОПУСТИТЬ  ›" skip.Selectable=false skip.Parent=gui local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,11) u.Parent=skip
    skip.Activated:Connect(function() if K.sure and os.clock()-K.sure<4 then if net then net:FireServer("skip") end else K.sure=os.clock() end end)
    function K.goal(at)
        if not K.on() or not K.at then return end local d=((K.at-at)*V(1,0,1)).Magnitude local far=tostring(floor(d*.28+.5)).." м"
        if player:GetAttribute("Start")==1 then return "ЗАБЕРИТЕ СВОЮ ДОЛЮ У ВИНСА","ВАША ДОЛЯ "..cash(Start.PAY[1]),far,K.at,nil,AMBER end if G.firstNight and G.firstNight.first~=nil then return "НА БАЗУ, В ПАРКИНГ","ТАМ ВАС НЕ НАЙДУТ",far,K.at,nil,RED end return "ПОЛИЦИЯ! К СЕБЕ В ПАРКИНГ","ТАМ ВАС НЕ НАЙДУТ: "..cash(Start.PAY[2]),far,K.at,nil,RED
    end
    local on={} K.words=on
    function on.step(n,at) K.at=typeof(at)=="Vector3" and at or nil K.since=os.clock() if K.at then c.go({kind="mark",icon="●",name=n==1 and "ВИНС" or "ВАШ ПАРКИНГ",p=K.at}) end end
    function on.money(sum) c.chime() c.say("ПЕРВЫЕ ДЕНЬГИ: +"..cash(sum),"КУПЮРЫ МЕЧЕНЫЕ  •  ЗА ВАМИ ПОЛИЦИЯ",5,GREEN) end
    local function free() c.go(nil) K.at=nil end
    function on.done(sum,night) free() c.chime() if night then if sum>0 then c.say("ОТОРВАЛИСЬ!  +"..cash(sum),"ПОДНИМАЙТЕСЬ, ВАС ЖДУТ",4,GREEN) end return end c.say("УШЛИ!  +"..cash(sum),"ЭТО ВАШ ПАРКИНГ, НАВЕРХУ ВАША КВАРТИРА",6,GREEN)
        task.delay(9,function() if not G.ten then c.say("ГОРОД ОТКРЫТ","МАШИНЫ У ДЯДЮШКИ МО ОТ $9,000  •  ВСЁ НА КАРТЕ",6,AMBER) end end) -- R138: now a scene follows: who owns this city
        task.delay(G.ten and 75 or 18,function() if G.story and not K.saw and player:GetAttribute("OnFoot") and (player:GetAttribute("Wanted") or 0)==0 and not street.menu then c.ask({name="StartFilm",title="Как вы попали в этот город?",sub="Фильм о прилёте, полторы минуты",yes="СМОТРЕТЬ",no="ПОТОМ",sec=16},function(yes) if yes then G.story.play(false) end end) end end)
    end
    function on.saved(sum) free() c.say("ВИНС ВАС ВЫТАЩИЛ",(sum>0 and "+"..cash(sum).."  •  " or "").."В СЛЕДУЮЩИЙ РАЗ ЖМИТЕ БЫСТРЕЕ",6,AMBER) end
    function on.skip() free() c.say("ВЫ ДОМА","ГОРОД ОТКРЫТ  •  ВСЁ НА КАРТЕ И В ТЕЛЕФОНЕ",5,AMBER) end
    task.spawn(function() net=c.store:WaitForChild("StartNet",120) if net then net.OnClientEvent:Connect(function(op,...) if on[op] then on[op](...) end end) net:FireServer("hello") end end)
    -- R135: called under the opening picture: black until the film runs, then the film, then his car
    function K.film()
        if K.filmed then return end K.filmed=true
        task.spawn(function()
            local t0=os.clock() c.veil(true,"",30)
            repeat task.wait(.05) until G.story and G.story.can() or os.clock()-t0>14
            local ran=G.story~=nil and player:GetAttribute("StartFilm")==true and G.story.play(false,true) if ran then G.story.shown=true K.saw=true c.veil(false) while G.story.playing do task.wait(.1) end end
            c.veil(true,"",12) while not net do task.wait(.1) end net:FireServer("film")
        end)
    end
    function K.tick(dt)
        local yes=K.on() if gui.Enabled~=yes then gui.Enabled=yes c.ui:lean(yes) end if not yes then return end
        local vp=workspace.CurrentCamera.ViewportSize local k=math.clamp(min(vp.X/900,vp.Y/560),.6,1.3) local v=c.car() local n=player:GetAttribute("Start") local slow=v~=nil and math.abs(v.speed)<14
        skip.Size=UDim2.fromOffset(148*k,40*k) skip.TextSize=14*k skip.Position=UDim2.new(1,-14*k,0,vp.X<vp.Y and 96 or (n==2 and 62 or 16)*k) skip.Text=K.sure and os.clock()-K.sure<4 and "ТОЧНО?  ›" or "ПРОПУСТИТЬ  ›"
        big.TextSize=(vp.X<vp.Y and 32 or 44)*k small.TextSize=(vp.X<vp.Y and 16 or 20)*k local words="" local more=""
        if (n==1 or n==2) and slow and os.clock()-(K.since or 0)>.6 then words=input.TouchEnabled and "ЖМИТЕ «ГАЗ»" or "ЖМИТЕ  W" more=input.TouchEnabled and "РУЛЬ: СТРЕЛКИ СЛЕВА" or "РУЛЬ: A И D,  ТОРМОЗ: S" elseif n==2 and os.clock()-(K.since or 0)<4 then words="ОТРЫВАЙТЕСЬ!" more="ПАРКИНГ СОВСЕМ РЯДОМ" end
        if big.Text~=words then big.Text=words small.Text=more end big.TextTransparency=.12+.12*math.sin(os.clock()*6)
    end
    return K
end
return Start
