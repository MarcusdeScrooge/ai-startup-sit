-- R149. REDWATER: the quarter that stands where LUNA SHORE lay as an island: the owner did not like the island, so the water between it and
-- the city is filled in and the streets of the city run on west. Brick walk-ups, brownstones, the towers of VERNON HOUSES on the water, an
-- elevated railway over VERNON STREET, the ROYALE, a ball court, yards, docks. What was good stays: TIDE TOWER, the house on the beach, the
-- terminal of SOLITUDE, the strip and the stunt arena (module Luna). Here: the plan of everything solid (Red.deck, like Luna and Coral), where
-- every house stands (Red.HOUSES), the trains (they follow the clock of the server), the ball game. The picture is module RedwaterView.
-- The houses are baked models of our own: tools/rooms/redwater.py; their boxes and lamps: module RedwaterData.
local Red={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,abs,min,max,floor,clamp=math.pi,math.abs,math.min,math.max,math.floor,math.clamp
local Data=require(script.Parent:WaitForChild("RedwaterData")) Red.DATA=Data
Red.LAND={-4520,860,-2936,1964} -- from the zero point of the city; the docks south of it belong to module Luna
Red.NECK={-3402,990,-2934,1962} -- what was water
Red.ROWS={bridge={1100,17.5},vernon={1475,14},avenue={1850,22}}
Red.COLS={{-3110,14},{-3428,13},{-3760,14},{-4090,14},{-4386,13}}
-- across, deep, high of every kind of house
Red.SIZE={walk_red={48,46,58},walk_tan={48,46,58},walk_dark={48,46,69},walk_plum={48,46,58},brown={100,42,48},block_red={74,50,68},block_tan={74,50,68},tower={84,66,143},corner={56,56,58},corner2={56,56,58},royale={84,90,58},store={112,72,42},store2={112,72,42},diner={64,30,23},taco={27,9,12}}
-- ------------------------------------------------------------------------------------------------ where the houses stand
Red.HOUSES={}
local function set(kind,x,z,turn) Red.HOUSES[#Red.HOUSES+1]={kind=kind,x=x,z=z,turn=turn,cf=C(x,0,z)*A(0,turn*pi/2,0)} end
-- a row along a street. turn: 0 looks south (+z), 1 east, 2 north, 3 west; line: the line the fronts stand on; from a to b, gaps of one size.
-- "corner:3" is a corner house: its second front is the next street (turn t looks along t and t+3... see Red.CORNER)
local function row(turn,line,a,b,list)
    local w=0 for _,k in ipairs(list) do w+=Red.SIZE[k:match("^[%w_]+")][1] end
    local gap=#list>1 and (b-a-w)/(#list-1) or 0 local at=#list>1 and a or (a+b-w)/2
    for _,k in ipairs(list) do
        local kind,t=k:match("^([%w_]+):?(%d?)") local s=Red.SIZE[kind] local m=at+s[1]/2 local back=s[2]/2+(kind=="brown" and 9.5 or 0) t=t~="" and tonumber(t) or turn at+=s[1]+gap
        if turn==0 then set(kind,m,line-back,t) elseif turn==2 then set(kind,m,line+back,t) elseif turn==1 then set(kind,line-back,m,t) else set(kind,line+back,m,t) end
    end
end
local N1,S1,N2,S2=1128.5,1450,1500,1817
do -- the blocks from the river walk to the docks. A corner house has its fronts to +z and +x: turned 0 SE, 1 NE, 2 NW, 3 SW
    -- c1: a double row between KEAP STREET and the river walk
    row(3,-3085,N1,1440,{"corner2:2","walk_tan","block_tan","walk_dark","corner:3"}) row(1,-2950,1140,1440,{"brown","block_red","walk_plum"})
    row(3,-3085,1504,S2,{"corner:2","walk_red","brown","walk_tan","corner2:3"}) row(1,-2950,1510,1760,{"block_tan","brown","walk_dark"}) row(0,S2,-3027,-2952,{"walk_plum"})
    -- c2
    row(2,N1,-3404,-3135,{"corner2:2","brown","walk_plum","corner:1"}) row(0,S1,-3404,-3135,{"corner:3","walk_tan","walk_red","walk_dark","corner2:0"}) row(1,-3135,1192,1387,{"block_tan","brown"}) row(3,-3404,1192,1387,{"walk_red","block_red","walk_tan"})
    row(2,N2,-3404,-3135,{"corner:2","walk_plum","walk_tan","walk_red","corner2:1"}) row(0,S2,-3404,-3135,{"corner:3","royale","walk_dark","corner2:0"}) row(1,-3135,1563,1754,{"brown","block_red"}) row(3,-3404,1563,1720,{"block_tan","walk_red"})
    -- c3: the ball court under the railway, below it TIDE TOWER
    row(2,N1,-3735,-3452,{"corner:2","block_tan","walk_red","walk_dark","corner2:1"}) set("corner",-3707,S1-28,3) set("corner",-3480,S1-28,0) row(1,-3452,1192,1387,{"block_red","brown"}) row(3,-3735,1192,1387,{"brown","block_tan"})
    row(2,1504,-3735,-3575,{"corner:2","walk_tan","walk_red"}) set("corner2",-3480,1532,1) row(3,-3735,1567,1754,{"brown","block_tan"}) row(0,S2,-3735,-3575,{"corner2:3","walk_dark","walk_plum"})
    -- c4
    row(2,N1,-4065,-3785,{"corner:2","walk_tan","walk_plum","walk_red","corner:1"}) row(0,S1,-4065,-3785,{"corner2:3","block_red","block_tan","corner:0"}) row(1,-3785,1192,1387,{"walk_dark","brown"}) row(3,-4065,1192,1387,{"brown","walk_red"})
    row(2,N2,-4065,-3785,{"corner2:2","walk_dark","walk_plum","walk_tan","corner:1"}) row(0,S2,-4065,-3785,{"corner:3","block_red","block_tan","corner2:0"}) row(1,-3785,1563,1754,{"walk_red","brown"}) row(3,-4065,1563,1754,{"block_red","walk_tan"})
    -- c5 and south of the avenue: warehouses
    row(2,N1,-4362,-4115,{"store","store2"}) row(0,1446,-4362,-4115,{"store2","store"}) row(2,1504,-4362,-4115,{"store","store2"}) row(0,S2,-4362,-4115,{"store2","store"})
    for i,x in ipairs({-4305,-4185,-4065,-3865,-3748}) do set(i%2==1 and "store" or "store2",x,1919,2) end
    -- along the south shore of the neck, looking at the avenue
    row(2,1883,-3400,-2952,{"corner:2","walk_tan","walk_red","block_tan","brown","walk_dark","corner2:1"})
    -- the north shore: a diner and the towers
    set("diner",-3250,1056.5,0) set("tower",-3640,962,0) set("tower",-3830,938,1) set("tower",-4020,964,0) set("tower",-4215,938,3)
    set("taco",-3588,1282,0) set("taco",-3060,1010,0)
end
-- ------------------------------------------------------------------------------------------------ the elevated railway
Red.EL={z=1475,y=26.3,span=66,first=-3118} -- the middle of field k: first-66k; a station takes two fields
Red.STATIONS={{x=-3019,kind="el_end",name="RIVER WALK"},{x=-3613,kind="el_station",name="VERNON ST"},{x=-4273,kind="el_west",name="HARBOR YARD"}}
Red.SPANS={} for k=-2,19 do local x=Red.EL.first-66*k local free=x>-4340 and x<-2950 for _,s in ipairs(Red.STATIONS) do if abs(x-s.x)<60 then free=false end end if free then Red.SPANS[#Red.SPANS+1]=x end end
-- a train goes from station to station and stands there. leg: {from, to, seconds}, wait: seconds in the station
Red.WAIT=10
do local s=Red.STATIONS Red.LEGS={} local function leg(a,b) Red.LEGS[#Red.LEGS+1]={a=a,b=b,t=abs(s[a].x-s[b].x)/46+4} end leg(1,2) leg(2,3) leg(3,2) leg(2,1) local t=0 for _,l in ipairs(Red.LEGS) do t+=l.t+Red.WAIT end Red.ROUND=t end
-- train i (1, 2) at the time t of the server: x of its middle, speed, the station it stands in (or nil), seconds until it leaves
function Red.train(i,t)
    local u=(t+(i-1)*Red.ROUND/2)%Red.ROUND
    for _,l in ipairs(Red.LEGS) do
        local a,b=Red.STATIONS[l.a].x,Red.STATIONS[l.b].x
        if u<Red.WAIT then return a,0,l.a,Red.WAIT-u,l.b end u-=Red.WAIT
        if u<l.t then local k=u/l.t local s=k*k*k*(k*(k*6-15)+10) return a+(b-a)*s,(b-a)*30*k*k*(k-1)^2/l.t,nil,l.t-u,l.b end u-=l.t
    end
    return Red.STATIONS[1].x,0,1,Red.WAIT,2
end
function Red.trackZ(i) return Red.EL.z+(i==1 and -6.6 or 6.6) end
-- the seats of a train: two carriages, four rows with two on each side. The frame of seat n when the middle of the train is at x
Red.SEATS=16
function Red.seat(i,x,n) local car=(n-1)//8 local k=(n-1)%8 return C(x+(car==0 and -28 or 28)-9+(k//2)*6,Red.EL.y+3.4,Red.trackZ(i)+(k%2==0 and -2.6 or 2.6))*A(0,k%2==0 and pi or 0,0) end
-- ------------------------------------------------------------------------------------------------ the ball court
Red.COURT={x=-3594,z=1372,w=100,d=56} Red.HOOPS={{x=-3639.5,turn=1},{x=-3548.5,turn=3}} -- x of the board; the ring hangs .85 before the pole's frame
function Red.ring(i) local h=Red.HOOPS[i] return C(h.x,0,Red.COURT.z)*A(0,h.turn*pi/2,0)*C(0,11.5,.85) end
-- how a throw ends: d the distance on the ground, power 0..1 of the bar. The best power grows with the distance
function Red.best(d) return clamp(.34+d*.0125,.3,.96) end
function Red.throw(d,power) local e=abs(power-Red.best(d)) return e<=.035,e<=.085 end -- through the ring, close
function Red.points(d) return d>23 and 3 or 2 end
-- ------------------------------------------------------------------------------------------------ the plan of the ground
-- kinds: Land, Road, Walk (pavement, a little higher), Yard, Plaza, Lawn, Wood, Dock (walked and driven on), Rail (a wall), House, Post, Deck (over the street: people only)
function Red.deck(emit)
    local n=Red.NECK emit("Land",C((n[1]+n[3])/2,-4,(n[2]+n[4])/2),V(n[3]-n[1],8,n[4]-n[2])) -- the water is gone
    -- streets, each a hair higher than the last one, so that crossings do not flicker
    emit("Road",C(-3580,-.945,1100),V(1640,2,35)) emit("Road",C(-3754,-.95,1475),V(1290,2,28)) emit("Road",C(-3090,-.94,1850),V(632,2,46))
    for i,c in ipairs(Red.COLS) do if i<5 then local a=i==2 and 905 or 1100 emit("Road",C(c[1],-.955-i*.002,(a+1850)/2),V(c[2]*2,2,1850-a)) end end
    -- blocks: pavement from kerb to kerb, the yard inside of another stuff
    local X={-2938,-3096,-3124,-3415,-3441,-3746,-3774,-4076,-4104,-4373}
    for i=1,9,2 do for j,z in ipairs({{1117.5,1461},{1489,1828}}) do
        local x1,x0=X[i],X[i+1] emit("Walk",C((x0+x1)/2,-.65,(z[1]+z[2])/2),V(x1-x0,2,z[2]-z[1]))
        if i>1 then emit(i==9 and "Dock" or (i==7 and j==1 or i==3 and j==2) and "Yard" or i==5 and j==1 and "Plaza" or "Yard",C((x0+x1)/2,-.63,(z[1]+z[2])/2),V(x1-x0-122,2,z[2]-z[1]-122)) end
    end end
    emit("Walk",C(-3168,-.65,1916),V(462,2,88)) emit("Wood",C(-3168,-.6,1948),V(462,2,26)) -- south of the avenue: houses, behind them the boards over the bay
    emit("Walk",C(-3168,-.65,1077),V(462,2,12)) emit("Lawn",C(-3174,-.62,1041),V(448,2,60)) emit("Wood",C(-3168,-.6,1000),V(462,2,20)) -- the north shore of the neck: a lawn, boards on the water
    emit("Walk",C(-3907,-.65,1077),V(932,2,12)) emit("Lawn",C(-3966,-.62,968),V(814,2,206)) emit("Wood",C(-3930,-.6,871),V(896,2,18)) -- and of the towers
    emit("Dock",C(-4040,-.64,1916),V(720,2,86))
    -- the edge of the water
    emit("Rail",C(-3168,1.2,990.8),V(466,3.4,1.2)) emit("Rail",C(-3168,1.2,1961.4),V(466,3.4,1.2))
    -- houses, the railway
    for _,h in ipairs(Red.HOUSES) do for _,s in ipairs(Data[h.kind].solids) do emit("House",h.cf*Red.frame(s),V(s.s[1],s.s[2],s.s[3])) end end
    local z=Red.EL.z for _,x in ipairs(Red.SPANS) do for _,s in ipairs(Data.el_span.solids) do local q=C(x,0,z)*Red.frame(s) emit(s.s[1]>10 and "Deck" or "Post",q,V(s.s[1],s.s[2],s.s[3])) end end
    for _,t in ipairs(Red.STATIONS) do for _,s in ipairs(Data[t.kind].solids) do emit(s.s[1]<3 and s.s[2]>10 and "Post" or "Deck",C(t.x,0,z)*Red.frame(s),V(s.s[1],s.s[2],s.s[3])) end end
    for i in ipairs(Red.HOOPS) do emit("Post",Red.ring(i)*C(0,-5.5,-4.85),V(.8,12,.8)) end
    emit("Post",C(-3594,6,1318),V(40,12,1.4)) -- the wall for the ball game, a carp on each side
end
function Red.frame(e) local r=e.r if not r then return C(e.p[1],e.p[2],e.p[3])*A(0,e.y or 0,0) end return CFrame.new(e.p[1],e.p[2],e.p[3],r[1],r[2],r[3],r[4],r[5],r[6],r[7],r[8],r[9]) end
-- places for the map and for whoever looks for them
Red.PINS={{"court","БАСКЕТБОЛ",-3594,1420,"Площадка под эстакадой. Кольцо, 30 секунд, деньги за очки"},{"royale","ROYALE",-3308,1840,"Кинотеатр на REDWATER AVENUE"},{"el","ЭСТАКАДА",-3613,1448,"Поезд над VERNON STREET: садитесь и смотрите на район сверху"}}
-- ================================================================================================ the server
-- c: R,store,players(),rootOf(p),earn(p,sum,why),note(p,text),carAt,now(),touch(p),profile
function Red.server(c)
    local X=c.R.origin local S={seat={},ball={}} local clock=c.now or function() return workspace:GetServerTimeNow() end
    local ground=Instance.new("Folder") ground.Name="NYDRedwaterGround" S.ground=ground
    Red.deck(function(kind,cf,size)
        local p=Instance.new("Part") p.Name="RW_"..kind p.Size=size p.CFrame=C(X,0,0)*cf p.Anchored=true p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Parent=ground
    end)
    ground.Parent=c.parent or workspace
    local net=Instance.new("RemoteEvent") net.Name="RedNet" net.Parent=c.store S.net=net
    local function spot(cf,name,action,object,reach)
        local p=Instance.new("Part") p.Name=name p.Size=V(1,1,1) p.CFrame=C(X,0,0)*cf p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Parent=ground
        local q=Instance.new("ProximityPrompt") q.Name=name q.ActionText=action q.ObjectText=object q.MaxActivationDistance=reach q.HoldDuration=.15 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=p return q
    end
    -- ---------- the train: one gets in while it stands, and out where it stands next
    local function free(i) local used={} for _,q in pairs(S.seat) do if q[1]==i then used[q[2]]=true end end for n=1,Red.SEATS do if not used[n] then return n end end end
    function S.leave(p,at)
        local q=S.seat[p] if not q then return end S.seat[p]=nil p:SetAttribute("El",nil)
        local ch=p.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") local h=ch and ch:FindFirstChildOfClass("Humanoid") if h then h.Sit=false end
        if r then local s=Red.STATIONS[at or 2] local d=q[1]==1 and -1 or 1 r.CFrame=C(X+s.x+math.random()*30-15,Red.EL.y+6.6,Red.EL.z+d*18)*A(0,d<0 and pi or 0,0) task.delay(.25,function() if r.Parent and not S.seat[p] then r.Anchored=false end end) end
    end
    function S.board(p,i)
        local r,h=c.rootOf(p) if S.seat[p] or not r or not h or h.Health<=0 or p:GetAttribute("OnFoot")~=true or p:GetAttribute("InStore") or p:GetAttribute("InApartment") or r.Anchored then return false end
        local x,_,st,left=Red.train(i,clock()) if not st or left<.8 or abs(r.Position.X-X-x)>70 or r.Position.Y<20 then c.note(p,"ПОЕЗД ЕЩЁ НЕ НА ПЛАТФОРМЕ") return false end
        local n=free(i) if not n then c.note(p,"ВСЕ МЕСТА ЗАНЯТЫ") return false end
        S.seat[p]={i,n,st} h:UnequipTools() r.AssemblyLinearVelocity=Vector3.zero r.Anchored=true p:SetAttribute("El",i..":"..n) return true
    end
    function S.tick()
        local t=clock() for p,q in pairs(S.seat) do
            local ch=p.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") local x,_,st=Red.train(q[1],t)
            if not p.Parent or not r then S.seat[p]=nil if p.Parent then p:SetAttribute("El",nil) end
            elseif q.out and st and st~=q[3] then S.leave(p,st) elseif st and st~=q[3] then q[3]=st q.out=nil end
        end
    end
    -- R150: hydraulics that dance side by side anywhere in the quarter are paid: every ten seconds $40 for each car that hops here
    function S.party(t)
        if t-(S.beat or -99)<10 then return end S.beat=t
        local L={} for _,p in ipairs(c.players()) do
            if (p:GetAttribute("Hop") or 0)>0 and p:GetAttribute("OnFoot")~=true then local r=c.rootOf(p) local at=c.carAt and c.carAt[p] or r and r.Position if at and at.X-X>-4430 and at.X-X<-2900 and at.Z>870 and at.Z<1990 then L[#L+1]={p=p,at=at} end end
        end
        for _,q in ipairs(L) do
            local n=0 for _,o in ipairs(L) do if (o.at-q.at).Magnitude<70 then n+=1 end end
            local pr=c.profile and c.profile[q.p] local st if pr then pr.life=type(pr.life)=="table" and pr.life or {} pr.life.red=type(pr.life.red)=="table" and pr.life.red or {} st=pr.life.red end
            local day=floor(t/86400) if st and st.hopDay~=day then st.hopDay=day st.hop=0 end
            local sum=min(n,8)*40 if st then sum=min(sum,2400-(st.hop or 0)) end
            if sum>0 then if st then st.hop=(st.hop or 0)+sum end c.earn(q.p,sum,"luna") c.touch(q.p) end
            net:FireClient(q.p,"party",n,max(0,sum))
        end
    end
    for _,s in ipairs(Red.STATIONS) do for i=1,2 do spot(C(s.x,Red.EL.y+5.6,Red.EL.z+(i==1 and -13.6 or 13.6)),"ElBoard"..i,"Сесть в поезд",s.name.."  •  бесплатно",14).Triggered:Connect(function(p) S.board(p,i) end) end end
    -- ---------- the ball: thirty seconds at the basket, the device plays, the server counts what is possible
    spot(C(Red.COURT.x,3.4,Red.COURT.z+24),"BallStart","Бросать в кольцо","БАСКЕТБОЛ  •  30 секунд",11).Triggered:Connect(function(p)
        local r,h=c.rootOf(p) if not r or not h or h.Health<=0 or p:GetAttribute("OnFoot")~=true then return end if (p:GetAttribute("Wanted") or 0)>0 then c.note(p,"С РОЗЫСКОМ НЕ ДО МЯЧА") return end
        S.ball[p]={t=clock(),n=0,sum=0,hits=0,row=0} net:FireClient(p,"ball",30)
    end)
    function S.throw(p,power,which) -- where he stands the server sees itself; the bar was on his screen
        local b=S.ball[p] local t=clock() if not b or t-b.t>31.5 or type(power)~="number" or power~=power or t-(b.last or -9)<.75 or b.n>=34 then return end
        local r=c.rootOf(p) if not r then return end local at=(C(X,0,0)*Red.ring(which==2 and 2 or 1)).Position local d=(V(at.X,0,at.Z)-V(r.Position.X,0,r.Position.Z)).Magnitude if d>62 then return end
        b.last=t b.n+=1 local hit=Red.throw(d,power) local pts=0 if hit then b.row+=1 b.hits+=1 pts=Red.points(d)+(b.row>=3 and 1 or 0) b.sum+=pts else b.row=0 end
        for _,q in ipairs(c.players()) do local o=c.rootOf(q) if o and (o.Position-at).Magnitude<260 then net:FireClient(q,"fly",p.UserId,which==2 and 2 or 1,power,hit,pts,b.row) end end
        return hit,pts
    end
    function S.finish(p)
        local b=S.ball[p] if not b then return end S.ball[p]=nil if clock()-b.t<20 then return end
        local pr=c.profile and c.profile[p] local st if pr then pr.life=type(pr.life)=="table" and pr.life or {} pr.life.red=type(pr.life.red)=="table" and pr.life.red or {} st=pr.life.red end
        local best=st and b.sum>(st.ball or 0) if best then st.ball=b.sum end
        local day=floor(clock()/86400) if st and st.day~=day then st.day=day st.games=0 end if st then st.games=(st.games or 0)+1 end
        local sum=min(b.sum,60)*(st and st.games>12 and 6 or 30) if sum>0 then c.earn(p,sum,"luna") end c.touch(p)
        net:FireClient(p,"score",b.sum,b.hits,b.n,sum,best==true,st and st.ball or b.sum)
    end
    net.OnServerEvent:Connect(function(p,op,a,b) if op=="throw" then S.throw(p,a,b) elseif op=="done" then S.finish(p) elseif op=="out" then local q=S.seat[p] if q then local _,_,st=Red.train(q[1],clock()) if st then S.leave(p,st) else q.out=true c.note(p,"ВЫЙДЕТЕ НА СЛЕДУЮЩЕЙ") end end end end)
    function S.gone(p) S.seat[p]=nil S.ball[p]=nil end
    if not c.still then task.spawn(function() while true do task.wait(.25) local ok,err=pcall(S.tick) if ok then ok,err=pcall(S.party,clock()) end if not ok then warn("[NYD] redwater: "..tostring(err)) task.wait(5) end end end) end
    return S
end
return Red
