-- R106. CORAL BAY: a beach district in the East River; its causeway leaves the east quay at z=900. Here: the plan of everything solid
-- (Coral.deck, like Luna), the slalom of the jet skis, the car meet every half hour, treasures in the sand, the bar.
-- The picture on the player's device is module CoralView, the baked houses come from tools/rooms/coral.py and azur.py.
local Coral={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M=Enum.Material
local pi,sin,cos,abs,min,max,floor,ceil,clamp,sqrt=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.ceil,math.clamp,math.sqrt
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
Coral.LAND={3480,540,5560,1080} -- from the zero point of the city
Coral.DRIVE,Coral.LAGOON,Coral.CROSS=900,690,{3640,4470,5300}
Coral.HOTELS={{"deco_palmetto",3724},{"deco_seabreeze",3856},{"deco_pelican",3990,home=true},{"deco_flamingo",4122},{"deco_coralie",4254},{"deco_moonlight",4386}}
Coral.GUARDS={3700,4060,4620,5040}
Coral.TIKI={4230,996}
Coral.LOT={x=4680,z=790,hx=170,hz=70} -- the place of the car meet
Coral.PIERS={3800,3960,4120}
Coral.YACHTS={{3813,494,0},{3947,496,pi},{4133,492,0},{4107,498,pi}}
-- the slalom: gates one after another, two rounds. dir: where one goes through
Coral.GATES={{4580,1334},{4790,1286},{4990,1330},{5190,1284},{5385,1262},{5515,1350},{5385,1444},{5130,1404},{4900,1444},{4680,1404},{4440,1440},{4210,1540},{4010,1660},{3800,1580},{3860,1390},{4090,1310},{4340,1372}} -- the airport begins at z=1500 east of x=4300
Coral.LAPS,Coral.WIDE=2,25
Coral.RAMPS={{x=4842,z=1345,yaw=0,w=20,l=34,h=8},{x=5092,z=1664,yaw=0,w=20,l=34,h=8}}
Coral.MEDALS={{"ЗОЛОТО",68,3200},{"СЕРЕБРО",76,2000},{"БРОНЗА",88,1200}}
do -- the direction of every gate and of the ramps between two of them
    local g=Coral.GATES for i,q in ipairs(g) do local a,b=g[(i-2)%#g+1],g[i%#g+1] local dx,dz=b[1]-a[1],b[2]-a[2] local l=sqrt(dx*dx+dz*dz) q.dx,q.dz=dx/l,dz/l end
    for i,k in ipairs({2,12}) do local a,b=g[k],g[k+1] local r=Coral.RAMPS[i] r.x,r.z=(a[1]+b[1])/2,(a[2]+b[2])/2 r.yaw=math.atan2(b[1]-a[1],-(b[2]-a[2])) end
end
function Coral.ramp(x,z) -- the height of a jump there, or nil
    for _,r in ipairs(Coral.RAMPS) do local dx,dz=x-r.x,z-r.z local fx,fz=sin(r.yaw),-cos(r.yaw) local u,v=dx*fx+dz*fz+r.l/2,dx*-fz+dz*fx if u>0 and u<r.l and abs(v)<r.w/2 then return -6.5+r.h*(u/r.l) end end
end
function Coral.crossed(i,ax,az,bx,bz) -- does the way from a to b go through gate i
    local g=Coral.GATES[i] local sa,sb=(ax-g[1])*g.dx+(az-g[2])*g.dz,(bx-g[1])*g.dx+(bz-g[2])*g.dz if sa>0 or sb<=0 then return false end
    local t=sa/(sa-sb) local x,z=ax+(bx-ax)*t-g[1],az+(bz-az)*t-g[2] return abs(x*-g.dz+z*g.dx)<=Coral.WIDE+2
end
-- ------------------------------------------------------------------------------------------------ the plan of the ground
-- kinds: Ground, Sand, Shore, Lawn, Road, Lot, Wood (walked and driven on), Rail, Block (walls), Fence (low, for people), Stop, House (only for cars)
function Coral.deck(emit)
    local L=Coral.LAND
    for i=0,3 do emit("Ground",C(L[1]+260+i*520,-4,748),V(520,8,416)) emit("Sand",C(L[1]+260+i*520,-4,1018),V(520,8,124)) emit("Shore",C(L[1]+260+i*520,0,1080)*A(.085,0,0)*C(0,-2,52),V(520,4,105)) end
    emit("Road",C(3208,-1,900),V(546,2,64)) for _,s in ipairs({-1,1}) do emit("Rail",C(3210,1.6,900+s*31.4),V(540,3.4,1.2)) end
    emit("Road",C(4490,-.94,900),V(2020,2,46)) emit("Road",C(5470,-.935,900),V(76,2,84)) emit("Road",C(4470,-.945,690),V(1706,2,46)) for _,x in ipairs(Coral.CROSS) do emit("Road",C(x,-.95,795),V(46,2,166)) end
    local q=Coral.LOT emit("Lot",C(q.x,-.93,q.z),V(q.hx*2,2,q.hz*2)) for _,s in ipairs({-1,1}) do emit("Lot",C(q.x+s*110,-.935,869),V(28,2,20)) end
    emit("Lawn",C(5386,-.35,1000),V(136,1.3,132))
    local at=L[1] for _,x in ipairs(Coral.PIERS) do emit("Rail",C((at+x-4)/2,1.5,541),V(x-4-at,4,2)) at=x+4 emit("Wood",C(x,-.1,492),V(8,1.2,102)) end emit("Rail",C((at+L[3])/2,1.5,541),V(L[3]-at,4,2))
    emit("Rail",C(L[1]+1,1.5,704),V(2,4,328)) emit("Rail",C(L[1]+1,1.5,1006),V(2,4,148)) emit("Rail",C(L[3]-1,1.5,704),V(2,4,328)) emit("Rail",C(L[3]-1,1.5,1006),V(2,4,148)) --[[R154: OCEAN DRIVE goes on]]
    emit("Wood",C(4470,-.1,1110),V(16,1.2,310)) emit("Wood",C(4470,-.1,1285),V(64,1.2,44)) for _,s in ipairs({-1,1}) do emit("Fence",C(4470+s*7.8,1.9,1174),V(.4,3,178)) emit("Fence",C(4470+s*31.8,1.9,1285),V(.4,3,44)) emit("Fence",C(4470+s*20,1.9,1263.2),V(24,3,.4)) end
    emit("Stop",C(3510.5,1.5,929),V(61,3,1)) emit("Stop",C(4449.5,1.5,929),V(1741,3,1)) --[[R154: the bridge over the bay begins at x=3560]] emit("Stop",C(5320,1.5,1004),V(1,3,150)) emit("Stop",C(5440,1.5,1078),V(240,3,1))
    for _,h in ipairs(Coral.HOTELS) do if not h.home then emit("House",C(h[2],14,836),V(56,28,42)) end end emit("Block",C(4038,6.6,848),V(19,13.2,20)) emit("Block",C(5455,6.6,949.4),V(19,13.2,13)) emit("Block",C(q.x,9,q.z-67),V(84,18,3)) -- the car parks' gates, the stage
end
-- ------------------------------------------------------------------------------------------------ the car meet
Coral.EVERY,Coral.SHIFT,Coral.OPEN,Coral.VOTE=1800,1140,150,40 -- the gold comes at 600 and 1500, the hours of module Trade at 0
Coral.SPOTS={} for r=0,1 do for i=0,5 do Coral.SPOTS[#Coral.SPOTS+1]={x=Coral.LOT.x-120+i*48,z=Coral.LOT.z+(r==0 and -30 or 32),yaw=r==0 and pi or 0} end end
Coral.LOCALS={{name="ТЁМА",car="corolla_t3",paint=0xE8E9E6,s=34},{name="ЛИЯ",car="funfer_t3",paint=0xF08FA8,s=47},{name="ДЖО",car="evo30_t3",paint=0x2F9FA8,s=58},{name="САНТИ",car="sek_t3",paint=0xE8B23A,s=69}}
Coral.PRIZE={8000,4500,2500} Coral.CAME,Coral.VOTED=1200,400
function Coral.next(t) return Coral.EVERY-((t-Coral.SHIFT)%Coral.EVERY) end
function Coral.points(price,mods,health,votes) -- what the jury sees: the class of the car, the work put into it, dents
    return floor(20+clamp((math.log10(max(price or 5000,5000))-3.7)*21.6,0,66)+min(18,(mods or 0)*3)-(100-clamp(health or 100,0,100))*.3+(votes or 0)*12+.5)
end
-- ------------------------------------------------------------------------------------------------ treasures
Coral.FINDS={{"СТАРАЯ МОНЕТА",160,36},{"СЕРЕБРЯНАЯ ЛОЖКА",320,20},{"ЧАСЫ БЕЗ СТРЕЛОК",650,14},{"КОЛЬЦО",1200,10},{"ЛАТУННЫЙ КОМПАС",1900,8},{"ФОНАРЬ МАЯКА",2600,6},{"ШКАТУЛКА С КЛЮЧОМ",4200,4},{"ЗОЛОТОЙ ДУБЛОН",12000,2}}
Coral.SET=25000 -- for the whole collection
function Coral.find(u) local sum=0 for _,f in ipairs(Coral.FINDS) do sum+=f[3] end local k=u*sum for i,f in ipairs(Coral.FINDS) do k-=f[3] if k<0 then return i end end return 1 end
function Coral.sand(rnd) while true do local x,z=rnd:NextNumber(3520,5290),rnd:NextNumber(962,1072) if abs(x-4470)>14 and (x-Coral.TIKI[1])^2+(z-Coral.TIKI[2])^2>22^2 then local ok=true for _,g in ipairs(Coral.GUARDS) do if (x-g)^2+(z-1036)^2<17^2 then ok=false end end if ok then return x,z end end end end

-- ================================================================================================ the server
-- c: R,store,players(),rootOf(p),profile,touch(p),earn(p,sum,why),spend(p,sum),note(p,text),carAt,carOf(p) -> title,price,mods, copter(),event(p,kind),clock(),still
function Coral.server(c)
    local R,X=c.R,c.R.origin local clock=c.clock or function() return workspace:GetServerTimeNow() end local S={race={},seek={},rnd=c.rnd or Random.new(),n=0}
    local ground=Instance.new("Folder") ground.Name="NYDCoralGround" S.ground=ground
    Coral.deck(function(kind,cf,size) if kind=="Stop" or kind=="House" then return end local p=Instance.new("Part") p.Name="CB_"..kind p.Size=size p.CFrame=C(X,0,0)*cf p.Anchored=true p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Parent=ground end)
    ground.Parent=workspace
    local Rooms=require(script.Parent:WaitForChild("Rooms"))
    local function frame(e) local r=e.r return C(e.p[1],e.p[2],e.p[3],r[1],r[2],r[3],r[4],r[5],r[6],r[7],r[8],r[9]) end
    for _,t in ipairs(Coral.things()) do local d=Rooms.DATA[t.model] if d and t.solid then for _,s in ipairs(d.solids) do local p=Instance.new("Part") p.Name="Solid" p.Size=V(s.s[1],s.s[2],s.s[3]) p.CFrame=C(X,0,0)*t.cf*frame(s) p.Anchored=true p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Parent=ground end end end
    local net=Instance.new("RemoteEvent") net.Name="CoralNet" net.Parent=c.store S.net=net local function tell(p,...) if c.tell then c.tell(p,...) else net:FireClient(p,...) end end
    local function spot(x,y,z,name,action,object,reach,o)
        local p=Instance.new("Part") p.Name=name p.Size=V(1,1,1) p.CFrame=C(X+x,y,z) p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Parent=ground
        local q=Instance.new("ProximityPrompt") q.Name=name q.ActionText=action q.ObjectText=object q.MaxActivationDistance=reach q.HoldDuration=o and o.hold or .2 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom if o and o.key then q.KeyboardKeyCode=o.key q.UIOffset=o.offset end q.Parent=p return q,p
    end
    local function beach(p) local pr=c.profile[p] if not pr then return end if type(pr.life)~="table" then pr.life={} end if type(pr.life.bay)~="table" then pr.life.bay={} end return pr.life.bay end S.state=beach
    local function where(p) local r=c.rootOf(p) return r and r.Position.X-X,r and r.Position.Z,r end
    -- ===== jet skis
    local Copter=require(script.Parent:WaitForChild("Copter"))
    for i,w in ipairs(Copter.stages) do spot(w[4]+(w[1]-w[4])*.4,1.6,w[3]+(w[5]-w[3])*.55,"CoralSki"..i,"Взять гидроцикл",i==1 and "Бесплатно  •  слалом на время" or "Бесплатно",13).Triggered:Connect(function(p) local s=c.copter() if s then s.ski(p,i) end end) end
    function S.best(p) local b=beach(p) return b and tonumber(b.ski) or nil end
    local function board() workspace:SetAttribute("NYDSki",S.top and string.format("%s;%.2f",S.top.name,S.top.t) or nil) end
    function S.finish(p,t)
        local b=beach(p) if not b then return end local medal for i,m in ipairs(Coral.MEDALS) do if t<=m[2] then medal=i break end end
        local sum=medal and Coral.MEDALS[medal][3] or 500 local now=clock() local n=S.race[p] and S.race[p].count or 0 if n>=5 then sum=floor(sum*.5) end -- the sixth round in a row is worth half
        local new=not b.ski or t<b.ski-.005 if new then b.ski=floor(t*100+.5)/100 sum+=1000 c.touch(p) end sum=c.earn(p,sum,"ski") or sum
        local top=not S.top or t<S.top.t if top then S.top={name=p.DisplayName,t=t} board() end if c.event then c.event(p,"ski") end tell(p,"ski","done",t,medal or 0,sum,new,top) if top and #c.players()>1 then for _,q in ipairs(c.players()) do if q~=p then tell(q,"row","Рекорд слалома: "..p.DisplayName.."  •  "..Coral.time(t)) end end end return sum,medal
    end
    function S.skiTick(now)
        local s=c.copter() if not s then return end
        for p,f in pairs(s.fly) do if f.m.ski then
            local r=S.race[p] or {i=0,count=0} S.race[p]=r local x,z=f.x-X,f.z local ax,az=r.x or x,r.z or z r.x,r.z=x,z
            if x~=ax or z~=az then
                if r.i==0 or r.i>1 and (r.lap or 1)==1 and r.i<=3 then if Coral.crossed(1,ax,az,x,z) then r.i=2 r.lap=1 r.t0=now tell(p,"ski","go",now) end end
                if r.i>0 and r.t0~=now and Coral.crossed(r.i,ax,az,x,z) then
                    r.i+=1 if r.i>#Coral.GATES then r.i=1 r.lap+=1 end
                    if r.lap>Coral.LAPS and r.i==2 then local t=now-r.t0 r.i=0 r.count+=1 S.finish(p,t) else tell(p,"ski","gate",r.i,r.lap) end
                end
            end
            if r.i>0 then local g=Coral.GATES[r.i] if now-r.t0>240 or (x-g[1])^2+(z-g[2])^2>780^2 then r.i=0 tell(p,"ski","off") end end
        end end
        for p,r in pairs(S.race) do if not s.fly[p] or not s.fly[p].m.ski then if r.i>0 then tell(p,"ski","off") end S.race[p]=nil end end
    end
    -- ===== the car meet
    local function show() local m=S.meet workspace:SetAttribute("NYDMeet",m and string.format("st=%s;t=%.1f;n=%d",m.st,m.till,m.n) or nil) end
    local function list() local t={} for i,e in ipairs(S.meet.cars) do t[i]={n=e.name,c=e.title,u=e.p and e.p.UserId or 0,s=S.meet.st=="over" and e.sum or nil,v=e.votes} end return t end
    function S.parked(p) -- his own car stands still on the lot
        local at=c.carAt[p] if not at or not c.carOf(p) then return false end local q=Coral.LOT return abs(at.X-X-q.x)<q.hx+4 and abs(at.Z-q.z)<q.hz+4
    end
    function S.openMeet(now) S.n+=1 S.meet={st="open",till=now+Coral.OPEN,n=S.n,cars={},last={},votes={}} show() for _,p in ipairs(c.players()) do tell(p,"meet","open",Coral.OPEN) end end
    function S.enter(p) local m=S.meet for _,e in ipairs(m.cars) do if e.p==p then return end end if #m.cars>=8 then return end
        local title,price,mods=c.carOf(p) if not title then return end m.cars[#m.cars+1]={p=p,name=p.DisplayName,title=title,price=price,mods=mods,votes=0} tell(p,"meet","in",title) for _,q in ipairs(c.players()) do if q~=p then tell(q,"row",p.DisplayName.." на автосходке: "..title) end end S.cast() end
    function S.cast() local l=list() for _,p in ipairs(c.players()) do tell(p,"meet","cars",l) end end
    function S.vote(p,i) local m=S.meet if not m or m.st~="vote" or type(i)~="number" or i%1~=0 or m.votes[p] then return false end local e=m.cars[i] if not e or e.p==p then return false end m.votes[p]=i e.votes+=1 c.earn(p,Coral.VOTED,"meet") tell(p,"meet","voted",e.name) return true end
    function S.judge()
        local m=S.meet m.st="over" for i=#m.cars,1,-1 do local e=m.cars[i] if e.p then if not e.p.Parent then table.remove(m.cars,i) else e.sum=Coral.points(e.price,e.mods,e.p:GetAttribute("CarHealth"),e.votes) end else e.sum=e.s+e.votes*12 end end
        table.sort(m.cars,function(a,b) return a.sum>b.sum end) for i,e in ipairs(m.cars) do e.place=i if e.p then local sum=Coral.PRIZE[i] or Coral.CAME sum=c.earn(e.p,sum,"meet") or sum if c.event then c.event(e.p,"meet") end e.p:SetAttribute("MeetKing",i==1 and true or nil) tell(e.p,"meet","place",i,#m.cars,sum,e.sum) end end
        local w=m.cars[1] if w then S.champ={name=w.name,title=w.title,sum=w.sum} workspace:SetAttribute("NYDMeetBest",w.name..";"..w.title..";"..w.sum) for _,q in ipairs(c.players()) do if q~=w.p then tell(q,"row","Автосходка: победа "..w.name.."  •  "..w.title) end end end
        m.till=clock()+16 show() S.cast()
    end
    function S.meetTick(now)
        local m=S.meet
        if not m then local left=Coral.next(now) if left<=60 and not S.warned then S.warned=true for _,p in ipairs(c.players()) do p:SetAttribute("MeetKing",nil) tell(p,"meet","soon",ceil(left)) end elseif left>Coral.EVERY-3 and S.warned then S.warned=nil S.openMeet(now) end return end
        if m.st=="open" then
            for _,p in ipairs(c.players()) do local at=c.carAt[p] local was=m.last[p] m.last[p]=at if at and was and (at-was).Magnitude<1.2 and S.parked(p) then S.enter(p) end end
            if now>=m.till then local any=false for _,e in ipairs(m.cars) do if e.p.Parent then any=true end end if not any then S.meet=nil show() return end
                for _,q in ipairs(Coral.LOCALS) do if #m.cars<8 then m.cars[#m.cars+1]={name=q.name,title="",s=q.s,votes=0,npc=q} end end m.st="vote" m.till=now+Coral.VOTE show() S.cast() for _,p in ipairs(c.players()) do tell(p,"meet","vote",Coral.VOTE) end end
        elseif m.st=="vote" then if now>=m.till then S.judge() end elseif now>=m.till then S.meet=nil show() end
    end
    -- ===== treasures: every seeker has his own, only the heat goes to his device
    local function gear(p,on) local ch=p.Character local old=ch and ch:FindFirstChild("BayDetector") if old then old:Destroy() end if not on or not ch then return end
        local hand=ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm") if not hand then return end local m=Instance.new("Model") m.Name="BayDetector" local base=hand.CFrame*C(0,-.1,0)*A(-.75,0,0)
        local function bit(name,cf,size,color,mat,shape) local q=Instance.new("Part") q.Name=name q.Size=size q.Color=rgb(color) q.Material=mat or M.SmoothPlastic if shape then q.Shape=shape end q.CanCollide=false q.CanTouch=false q.CanQuery=false q.Massless=true q.CFrame=base*cf q.Parent=m local w=Instance.new("WeldConstraint") w.Part0=hand w.Part1=q w.Parent=q return q end
        bit("Rod",C(0,-1.7,0),V(.14,4.2,.14),0x2B3138,M.Metal) bit("Grip",C(0,.3,.05),V(.24,.8,.24),0x15181C) bit("Box",C(0,.1,-.24),V(.5,.7,.3),0xF2B233) bit("Disc",C(0,-3.8,-.1)*A(0,0,pi/2)*A(0,.75,0),V(.16,1.7,1.7),0xF2B233,nil,Enum.PartType.Cylinder) m.Parent=ch end
    S.gear=gear
    function S.hide(p) local x,z local px,pz=where(p) for _=1,12 do x,z=Coral.sand(S.rnd) if px and (x-px)^2+(z-pz)^2>70^2 and (x-px)^2+(z-pz)^2<420^2 then break end end S.seek[p]={x=x,z=z} return S.seek[p] end
    function S.start(p) if S.seek[p] then S.stop(p) c.note(p,"МЕТАЛЛОИСКАТЕЛЬ ВЕРНУЛИ НА СТОЙКУ") return end S.hide(p) p:SetAttribute("BayHeat",0) gear(p,true) tell(p,"seek","on") end
    function S.stop(p) if S.seek[p] then local d=S.seek[p].dig if d then d.Parent:Destroy() end end S.seek[p]=nil p:SetAttribute("BayHeat",nil) gear(p,false) end
    function S.dig(p)
        local q=S.seek[p] local x,z=where(p) if not q or not x or (x-q.x)^2+(z-q.z)^2>9^2 then return end if q.dig then q.dig.Parent:Destroy() q.dig=nil end
        local i=Coral.find(S.rnd:NextNumber()) local f=Coral.FINDS[i] local b=beach(p) if not b then return end if type(b.found)~="table" then b.found={} end local key="k"..i local first=not b.found[key] b.found[key]=(b.found[key] or 0)+1 local n=0 for k=1,#Coral.FINDS do if b.found["k"..k] then n+=1 end end
        local sum=c.earn(p,f[2],"treasure") or f[2] if n==#Coral.FINDS and not b.set then b.set=true c.earn(p,Coral.SET,"treasure") tell(p,"seek","set",Coral.SET) end c.touch(p) if c.event then c.event(p,"treasure") end tell(p,"seek","found",f[1],sum,first,n,C(X+q.x,0,q.z)) S.hide(p) return i,sum
    end
    function S.seekTick()
        for p,q in pairs(S.seek) do local x,z,r=where(p) if not p.Parent then S.seek[p]=nil elseif not r or p:GetAttribute("OnFoot")~=true or p:GetAttribute("Flying") or z<925 or z>1100 or x<3470 or x>5330 then q.away=(q.away or 0)+1 if q.away>24 or p:GetAttribute("OnFoot")~=true then S.stop(p) c.note(p,"МЕТАЛЛОИСКАТЕЛЬ ОСТАЛСЯ НА ПЛЯЖЕ") end
            else q.away=0 local d=sqrt((x-q.x)^2+(z-q.z)^2) local heat=clamp(1-(d-4)/230,0,1)^1.6 heat=floor(heat*50+.5)/50 if p:GetAttribute("BayHeat")~=heat then p:SetAttribute("BayHeat",heat) end if not (p.Character and p.Character:FindFirstChild("BayDetector")) then gear(p,true) end
                if d<8 and not q.dig then local pr=spot(q.x,1.2,q.z,"CoralDig","Копать","Здесь что-то есть",9,{hold=1.4}) pr:SetAttribute("Only",p.UserId) pr.Triggered:Connect(function(who) if who==p then S.dig(p) end end) q.dig=pr elseif d>14 and q.dig then q.dig.Parent:Destroy() q.dig=nil end end
        end
    end
    for i,g in ipairs(Coral.GUARDS) do spot(g+7,2.4,1024,"CoralSeek"..i,"Взять металлоискатель","Клады на пляже  •  бесплатно",9).Triggered:Connect(function(p) S.start(p) end) end
    -- ===== the bar
    for i,d in ipairs({{"Кокосовый лимонад",12},{"Манговый смузи",18}}) do spot(Coral.TIKI[1]+(i==1 and -3 or 3),3.4,Coral.TIKI[2]+9.4,"CoralBar"..i,d[1].."  •  $"..d[2],"TIKI",7,i==2 and {key=Enum.KeyCode.F,offset=Vector2.new(0,76)} or nil).Triggered:Connect(function(p) local r,h=c.rootOf(p) if r and h and h.Health>0 and c.spend(p,d[2]) then h.Health=h.MaxHealth c.note(p,string.upper(d[1]).."  •  СИЛЫ ВОССТАНОВЛЕНЫ") end end) end
    for _,t in ipairs(Coral.seats()) do local q=Instance.new("Seat") q.Name="CoralSeat" q.Anchored=true q.CanCollide=false q.Transparency=1 q.Size=V(2.6,.3,2.6) q.CFrame=C(X,0,0)*t q.Parent=ground end
    net.OnServerEvent:Connect(function(p,op,a) if op=="vote" then S.vote(p,a) elseif op=="hello" then local b=beach(p) if b and b.ski then p:SetAttribute("SkiBest",b.ski) end if S.meet then tell(p,"meet","cars",list()) end end end)
    function S.gone(p) S.race[p]=nil S.seek[p]=nil end
    if not c.still then
        task.spawn(function() while true do task.wait(.1) local ok,err=pcall(S.skiTick,clock()) if not ok then warn("[NYD] slalom: "..tostring(err)) task.wait(5) end end end)
        task.spawn(function() while true do task.wait(.25) local ok,err=pcall(S.seekTick) if not ok then warn("[NYD] beach: "..tostring(err)) task.wait(5) end end end)
        task.spawn(function() while true do task.wait(1) local ok,err=pcall(S.meetTick,clock()) if not ok then warn("[NYD] meet: "..tostring(err)) task.wait(5) end end end)
    end
    return S
end
function Coral.time(t) return string.format("%d:%05.2f",floor(t/60),t%60) end
-- what stands there as a baked model. solid: the server makes its boxes; far: from how far it is seen
function Coral.things()
    local t={} for _,h in ipairs(Coral.HOTELS) do if not h.home then t[#t+1]={model=h[1],cf=C(h[2],0,836),solid=true,far=900,hotel=true} end end
    for _,x in ipairs(Coral.GUARDS) do t[#t+1]={model="bay_guard",cf=C(x,0,1036),solid=true,far=620} end t[#t+1]={model="bay_tiki",cf=C(Coral.TIKI[1],0,Coral.TIKI[2]),solid=true,far=620}
    for _,y in ipairs(Coral.YACHTS) do t[#t+1]={model="bay_yacht",cf=C(y[1],-6,y[2])*A(0,y[3],0),solid=true,far=760} end return t
end
Coral.SHADES={} for i=0,40 do for r=0,1 do local x,z=3552+i*43,984+r*38+(i%2)*6 if abs(x-4470)>26 and x<5292 and (x-Coral.TIKI[1])^2+(z-Coral.TIKI[2])^2>40^2 then local ok=true for _,g in ipairs(Coral.GUARDS) do if abs(x-g)<20 and z>1005 then ok=false end end if ok then Coral.SHADES[#Coral.SHADES+1]={x,z,(i*7+r*3)%5*.12-.24} end end end end
function Coral.seats() -- where one lies or sits: loungers next to the towers, the stools of the bar
    local t={} for i,s in ipairs(Coral.SHADES) do if i%4==1 then for _,q in ipairs({-1,1}) do t[#t+1]=C(s[1],0,s[2])*A(0,s[3]+pi,0)*C(q*3.1,1.5,1) end end end for i=0,4 do t[#t+1]=C(Coral.TIKI[1]-4.8+i*2.4,3.2,Coral.TIKI[2]+7.6) end return t
end
return Coral
