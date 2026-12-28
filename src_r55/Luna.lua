-- R97. LUNA SHORE: an island in the Hudson west of 42nd Street with an amusement park, a stunt arena and a drag strip.
-- Luna.deck is the one plan of everything solid (like Airport): the server makes the floor for people from it, the client the picture
-- and the index of floors and walls for cars. The far silhouettes (wheel, coaster, tower, gate) stand always, all the rest is built
-- when somebody comes near. The rides need no network: where every seat is follows from the clock of the server (Luna.pose), and
-- every device puts the riders there by itself. Models: tools/luna.
local Luna={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M=Enum.Material
local pi,sin,cos,abs,min,max,floor=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor
local Data=require(script.Parent:WaitForChild("LunaData"))
Luna.LAND={-4520,860,-3400,3120} -- from the zero point of the city
Luna.GATE=1850 -- the street that runs on over the water
Luna.WHEEL={x=-3560,y=84,z=1330,r=70,period=110,n=16}
Luna.COASTER={x=-4060,z=1290}
Luna.TOWER={x=-3690,z=1080}
Luna.SWING={x=-3700,z=1545,h=44}
Luna.STRIP={x=-4440,start=2960,finish=1524,lane=10.5,wall=-4414}
Luna.RAMPS={ -- x, z of the foot, turn, width, length, angle: the big jump, its landing, two kickers, the table
    {x=-4010,z=2600,turn=0,w=30,l=62,a=.29},{x=-4010,z=2349,turn=2,w=36,l=74,a=.24},
    {x=-4200,z=2700,turn=0,w=24,l=30,a=.2},{x=-4200,z=2576.6,turn=2,w=26,l=34,a=.17},
    {x=-3830,z=2640,turn=0,w=30,l=46,a=.2},{x=-3830,z=2469.8,turn=2,w=30,l=46,a=.2},
}
Luna.TABLE={x=-3830,z=2554.9,w=30,l=80.2,y=9.14} -- the flat top between the last two
-- R120: the owner asked what the amusement park was for. Its rides are gone (RIDES brings them back): in their place lies a circuit against
-- the clock. Luna.LAP: the middle of the track every 24 studs, starts at the line, clockwise round the island from the straight at the tower.
Luna.RIDES=false
Luna.TRACKW=38
do
    local P={{-3690,1660},{-3690,1420},{-3690,1180},{-3740,1010},{-3890,955},{-4020,1030},{-4010,1170},{-3890,1255},{-3850,1370},{-3930,1470},{-4070,1440},{-4120,1290},{-4120,1110},{-4190,975},{-4290,1010},{-4312,1150},{-4312,1420},{-4300,1610},{-4215,1720},{-4070,1735},{-3900,1735},{-3770,1745}}
    local n=#P local raw,len={},0 local function at(i) return P[(i-1)%n+1] end
    for i=1,n do local a,b,c_,d=at(i-1),at(i),at(i+1),at(i+2) for k=0,31 do local t=k/32 local o={} for q=1,2 do o[q]=.5*(2*b[q]+(c_[q]-a[q])*t+(2*a[q]-5*b[q]+4*c_[q]-d[q])*t*t+(3*b[q]-a[q]-3*c_[q]+d[q])*t^3) end raw[#raw+1]=o end end
    raw[#raw+1]=raw[1] local far={0} for i=2,#raw do len+=math.sqrt((raw[i][1]-raw[i-1][1])^2+(raw[i][2]-raw[i-1][2])^2) far[i]=len end
    local m=floor(len/24+.5) local L,j={},1 for i=0,m-1 do local w=i*len/m while far[j+1]<w do j+=1 end local u=(w-far[j])/max(1e-4,far[j+1]-far[j]) L[#L+1]={x=raw[j][1]+(raw[j+1][1]-raw[j][1])*u,z=raw[j][2]+(raw[j+1][2]-raw[j][2])*u} end
    for i,p in ipairs(L) do local a,b=L[(i-2)%m+1],L[i%m+1] local dx,dz=b.x-a.x,b.z-a.z local l=math.sqrt(dx*dx+dz*dz) p.fx,p.fz=dx/l,dz/l end
    for i,p in ipairs(L) do local b=L[i%m+1] p.bend=math.atan2(p.fx*b.fz-p.fz*b.fx,p.fx*b.fx+p.fz*b.fz) end
    Luna.LAP,Luna.LONG=L,len
end
Luna.GATES={} for i=0,9 do Luna.GATES[i+1]=1+floor(i*#Luna.LAP/10) end -- the first one is the line
Luna.MEDALS={{"ЗОЛОТО",27,4000},{"СЕРЕБРО",32,2500},{"БРОНЗА",40,1200}} Luna.LAPPAY=300 Luna.FULL,Luna.LAPLESS,Luna.FASTEST=5,60,18
function Luna.through(i,ax,az,bx,bz) -- does the way from a to b go through gate i
    local p=Luna.LAP[Luna.GATES[i]] local sa,sb=(ax-p.x)*p.fx+(az-p.z)*p.fz,(bx-p.x)*p.fx+(bz-p.z)*p.fz if sa>0 or sb<=0 or sb-sa>60 then return false end
    local t=sa/(sa-sb) local x,z=ax+(bx-ax)*t-p.x,az+(bz-az)*t-p.z return abs(x*-p.fz+z*p.fx)<Luna.TRACKW/2+7
end
Luna.HOOP={x=-4010,z=2482,y=28}
Luna.ASSETS={{"r97_wheel",71907364598521},{"r97_track1",114069024798604},{"r97_track2",95874192705873},{"r97_track3",121410036871702},{"r97_track4",70552450233050},{"r97_train",126277944727571},{"r97_tower",114609283091158},{"r97_swing",106665519075158},{"r97_gate",91413372717432},{"r97_kiosk",107098579769693},{"r97_lamp",77895589063631},{"r97_garland",78405072288855},{"r97_duck",80794566310411},{"r97_ring",101655665895800},{"r99_tide",109444661716366},{"r99_isle",98868611021767},{"r99_palm",107446987899524},{"r99_terminal",125117012352463}}
if not Luna.RIDES then local rides={r97_wheel=1,r97_track1=1,r97_track2=1,r97_track3=1,r97_track4=1,r97_train=1,r97_tower=1,r97_swing=1,r97_gate=1,r97_garland=1,r97_duck=1} for i=#Luna.ASSETS,1,-1 do if rides[Luna.ASSETS[i][1]] then table.remove(Luna.ASSETS,i) end end end -- R120: eleven models less to load
Luna.NAMES={coaster="LUNA EXPRESS",tower="СВОБОДНОЕ ПАДЕНИЕ",swing="ЦЕПОЧНАЯ КАРУСЕЛЬ",wheel="КОЛЕСО ОБОЗРЕНИЯ"}
-- the ladder of the strip: beat one rival to meet the next. et: his time over 402 metres
Luna.RIVALS={{name="ТИМ",car="corolla_t3",paint=0xD8DBDD,et=16.2,prize=1200},{name="МЭЙ",car="funfer_t3",paint=0x274566,et=13.9,prize=2500},{name="РЭЙ",car="evo30_t3",paint=0xB3261E,et=12.2,prize=4500},{name="НИКО",car="sek_t3",paint=0x1C1F23,et=10.9,prize=8000},{name="ВЕРА",car="bolide_t3",paint=0xE2B65A,et=9.8,prize=14000}}
Luna.AGAIN=300
-- R99: homes. TIDE TOWER at the gate of the park (96 x 96, two of its storeys are flats), BOARDWALK HOUSE on the beach, the private terminal
-- of SOLITUDE at the north-east corner, and SOLITUDE itself: an island in the sea south of LUNA SHORE that only a helicopter reaches.
Luna.TIDE={x=-3500,z=1640,top=345}
Luna.BOARDWALK={x=-3530,z=2064}
Luna.TERMINAL={x=-3468,z=930,pad={-3535,960}}
Luna.ISLE={x=-4060,z=4270,pad={-4057.6,4366}}
function Luna.shore(a) -- how far the lawn of SOLITUDE goes; the same line as in tools/luna/shore.py. a: 0 east, pi/2 south
    local c,s=cos(a),sin(a) local rz=s>0 and 142 or 118
    return 1/math.sqrt((c/112)^2+(s/rz)^2)+5*sin(3*a+.6)+3.5*sin(5*a+2)
end
-- ------------------------------------------------------------------------------------------------ the plan of the ground
local function rampFrame(r) return C(r.x,0,r.z)*A(0,r.turn*pi/2,0) end
function Luna.deck(emit) -- kinds: Ground, Road (asphalt), Sand, Rail (a wall)
    local L=Luna.LAND
    for i=0,1 do for j=0,1 do emit("Ground",C(L[1]+280+i*560,-4,L[2]+565+j*1130),V(560,8,1130)) end end
    for i=0,1 do emit("Road",C(-3048-i*236,-1,Luna.GATE),V(236,2,64)) end -- the causeway
    for _,s in ipairs({-1,1}) do emit("Rail",C(-3168,1.6,Luna.GATE+s*31.4),V(464,3.4,1.2)) end
    emit("Road",C(-3890,-.94,Luna.GATE),V(980,2,46)) -- the avenue
    emit("Road",C(Luna.STRIP.x,-.92,1930),V(46,2,2100)) -- the strip
    emit("Road",C(-4386,-.95,1955),V(28,2,2110)) emit("Road",C(-4414,-.96,2996),V(84,2,50)) emit("Road",C(-4414,-.96,916),V(84,2,60)) -- and the way back
    emit("Road",C(-4010,-.95,2510),V(620,2,900)) emit("Road",C(-3960,-.955,1965),V(70,2,200)) -- the arena and its gate
    emit("Road",C(-3530,-.95,1950),V(150,2,120)) -- the car park
    emit("Sand",C(-3530,-.6,2560),V(240,1.4,1060))
    if not Luna.RIDES then -- R120: the circuit and the way to it from the avenue
        local L=Luna.LAP for i,p in ipairs(L) do local q=L[i%#L+1] local a,b=V(p.x,0,p.z),V(q.x,0,q.z) emit("Track",CFrame.lookAt((a+b)/2,b)*C(0,-.93+i%2*.004,0),V(Luna.TRACKW,2,(b-a).Magnitude+math.abs(p.bend)*Luna.TRACKW*.5+.6)) end
        emit("Road",C(-3985,-.945,1790),V(60,2,84))
    end
    emit("Rail",C(-4460.3,1.5,L[2]+1),V(119.4,4,2)) emit("Rail",C(-3885.7,1.5,L[2]+1),V(971.4,4,2)) --[[R104: the way to BLACKROCK]] emit("Rail",C(-3960,1.5,L[4]-1),V(1120,4,2)) emit("Rail",C(L[1]+1,1.5,1990),V(2,4,2258))
    emit("Rail",C(L[3]-1,1.5,1340),V(2,4,956)) emit("Rail",C(L[3]-1,1.5,1985),V(2,4,206))
    emit("Rail",C(Luna.STRIP.wall,1.4,1958),V(1.4,3,1930))
    for _,r in ipairs(Luna.RAMPS) do
        local f=rampFrame(r) local flat=r.l*cos(r.a)
        emit("Road",f*A(r.a,0,0)*C(0,-1.5,-r.l/2),V(r.w,3,r.l))
        local n=floor(flat/7) -- what stands under it: from the side and from behind it is a wall
        for i=2,n do local z=(i-.5)*flat/n local top=(z-flat/n/2)*math.tan(r.a)-4.2 if top>1.3 then emit("Rail",f*C(0,top/2,-z),V(r.w-1,top,flat/n)) end end
        local lip=max(1.3,r.l*sin(r.a)-3.6) emit("Rail",f*C(0,lip/2,-flat-.5),V(r.w-.6,lip,.9))
    end
    emit("Rail",C(-4010,3.6,2478.5),V(34,7.2,96)) -- the row of containers one jumps over
    local t=Luna.TABLE emit("Road",C(t.x,t.y-1.02,t.z),V(t.w,2,t.l))
    if Luna.RIDES then
    -- people walk round the rides, not through them
    local w=Luna.WHEEL for _,s in ipairs({-1,1}) do for _,q in ipairs({-1,1}) do emit("Rail",C(w.x+s*15,3,w.z+q*36),V(8,6,8)) end end
    emit("Rail",C(Luna.TOWER.x,5,Luna.TOWER.z),V(8,10,8)) emit("Rail",C(Luna.SWING.x,8,Luna.SWING.z),V(8,16,8))
    end
    for _,s in ipairs({-1,1}) do emit("Rail",C(-3424,15,Luna.GATE+s*(Luna.RIDES and 38 or 27.5)),Luna.RIDES and V(12,30,12) or V(3,30,3)) end
    if Luna.RIDES then for i=1,#Data.POSTS,2 do emit("Rail",C(Luna.COASTER.x+Data.POSTS[i],3.5,Luna.COASTER.z+Data.POSTS[i+1]),V(3.1,7,3.1)) end end
    for i,k in ipairs(Luna.KIOSKS) do emit("Rail",C(k.x,6,k.z),V(16,12,10)) end
    if Luna.RIDES then emit("Rail",C(Luna.TIR.x,7,Luna.TIR.z-9),V(38,14,16)) end
    -- R99: the tower: solid round its two open storeys (flats of R.flats), the ways to the gates of the car parks, the terminal
    local t=C(Luna.TIDE.x,0,Luna.TIDE.z) local function core(x0,x1,y0,y1,z0,z1) emit("Core",t*C((x0+x1)/2,(y0+y1)/2,(z0+z1)/2),V(x1-x0,y1-y0,z1-z0)) end
    core(-48,48,0,130.4,-48,48) core(-48,48,130.4,148.5,-4.4,48) core(-48,-34.6,130.4,148.5,-48,-4.4) core(34.6,48,130.4,148.5,-48,-4.4)
    core(-48,48,148.5,298.4,-48,48) core(-48,4.4,298.4,333,-48,48) core(4.4,48,298.4,333,-48,-34.6) core(4.4,48,298.4,333,34.6,48) core(-48,48,333,Luna.TIDE.top,-48,48)
    emit("Road",C(-3466,-.93,1757),V(22,2,142)) emit("Road",C(-3444,-.935,1740),V(56,2,24)) emit("Road",C(-3428,-.94,1328),V(24,2,846))
    local q=Luna.TERMINAL emit("Rail",C(q.x,7,q.z),V(40,14,28))
    -- SOLITUDE: 24 slices of flat land, under them the beach that runs into the sea
    local o=C(Luna.ISLE.x,0,Luna.ISLE.z) for i=0,23 do
        local a=i*pi/12 local r=Luna.shore(a) local f=o*A(0,-a,0)
        emit("Isle",f*C(r/2,-5.7,0),V(r,12,r*.268+2)) local w=(r+52)*.268+3
        emit("Shore",f*C(r,.2,0)*A(0,0,-.183)*C(15.4,-2,0),V(31,4,w)) emit("Shore",f*C(r+30,-5.5,0)*A(0,0,-.245)*C(11.5,-2,0),V(23,4,w))
    end
    -- platforms where one gets on: walked on by people, too high for a car
    if not Luna.RIDES then return end local w=Luna.WHEEL local s=Luna.COASTER emit("Step",C(s.x-14,3.6,s.z+309),V(64,7.2,12)) for i=1,6 do emit("Step",C(s.x+18+i*1.8,3.6-i*.55,s.z+309),V(1.8,max(.6,7.2-i*1.1),12)) end
    emit("Step",C(w.x,1.6,w.z),V(12,3.2,24)) for i=1,3 do emit("Step",C(w.x+6+i*1.4,1.6-i*.45,w.z),V(1.4,3.2-i*.9,14)) end
end
Luna.KIOSKS={
    {x=-3500,z=1800,name="ХОТ-ДОГИ",tint=0xE8486B,item="Хот-дог",cost=12},{x=-3530,z=1800,name="ЛИМОНАД",tint=0xF2B632,item="Лимонад",cost=8},
    {x=-3560,z=1800,name="СЛАДКАЯ ВАТА",tint=0xE07BC0,item="Сладкая вата",cost=10},{x=-3620,z=1800,name="МОРОЖЕНОЕ",tint=0x3FA7D6,item="Мороженое",cost=10},
    {x=-3650,z=1800,name="ПОПКОРН",tint=0xE8486B,item="Попкорн",cost=9},{x=-3780,z=1800,name="ПИЦЦА",tint=0x3E9B5F,item="Кусок пиццы",cost=14},{x=-3810,z=1800,name="ВАФЛИ",tint=0xF2B632,item="Вафля",cost=11},
}
Luna.TIR={x=-3880,z=1802}
if not Luna.RIDES then for i=#Luna.KIOSKS,3,-1 do Luna.KIOSKS[i]=nil end end
-- ------------------------------------------------------------------------------------------------ where the seats are
local NP=#Data.P/3
local STEP=2607/NP
do local s=0 for i=1,NP do local j=i%NP local a,b=(i-1)*3,j*3 s+=(V(Data.P[a+1],Data.P[a+2],Data.P[a+3])-V(Data.P[b+1],Data.P[b+2],Data.P[b+3])).Magnitude end STEP=s/NP end
Luna.LENGTH=STEP*NP
Luna.TIME={coaster=Data.T[#Data.T],tower=36,swing=64}
Luna.WAIT=7 -- between the first passenger and the start
Luna.SEATS={coaster=16,tower=12,swing=16,wheel=64}
local function track(s) -- a frame on the rails at the distance s, looking along them
    local u=(s/STEP)%NP local i=floor(u) local f=u-i
    local function p(k) k=(k%NP)*3 return V(Data.P[k+1],Data.P[k+2],Data.P[k+3]) end
    local function q(k) k=(k%NP)*3 return V(Data.U[k+1],Data.U[k+2],Data.U[k+3]) end
    local a,b,c,d=p(i-1),p(i),p(i+1),p(i+2)
    local at=.5*(2*b+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f*f*f)
    local dir=.5*((c-a)+2*(2*a-5*b+4*c-d)*f+3*(3*b-a-3*c+d)*f*f)
    return CFrame.lookAt(at,at+dir,q(i):Lerp(q(i+1),f))
end
Luna.track=track
local function ran(t) -- how far the train has come t seconds after the start
    local T=Data.T
    if t<=0 or t>=T[#T] then return 0 end
    local lo,hi=1,#T while hi-lo>1 do local m=floor((lo+hi)/2) if T[m]<=t then lo=m else hi=m end end
    return (lo-1+(t-T[lo])/max(T[hi]-T[lo],1e-3))*STEP
end
Luna.ran=ran
local function towerY(t)
    if t<=0 or t>=36 then return 4.4 end
    local function up(k,a,b) k=math.clamp(k,0,1) return a+(b-a)*k*k*(3-2*k) end
    if t<15 then return up(t/15,4.4,127) elseif t<18.4 then return 127
    elseif t<19.7 then local q=t-18.4 return 127-47.5*q*q elseif t<20.4 then local q=(t-19.7)/.7 return 46.7-(123.5*.7)*q+(123.5*.7*.5)*q*q
    elseif t<21.4 then return 3.5+up((t-20.4)/1,0,.9) elseif t<27 then return up((t-21.4)/5.6,4.4,74)
    elseif t<28 then local q=t-27 return 74-42*q*q elseif t<28.66 then local q=(t-28)/.66 return 32-(84*.66)*q+(84*.66*.5)*q*q
    else return up((t-28.66)/2,4.28,4.4) end
end
Luna.towerY=towerY
local function spin(t) -- the chain ride: angle, speed
    if t<=0 or t>=64 then return 0,0 end
    local W=1.12 local k=min(t,64-t,10)/10 local w=W*k*k*(3-2*k)
    local function sum(q) q=math.clamp(q,0,10) local u=q/10 return W*10*(u^3-u^4/2) end
    local a=t<=10 and sum(t) or t<=54 and sum(10)+W*(t-10) or sum(10)*2+W*44-sum(64-t)
    return a,w
end
Luna.spin=spin
function Luna.gondola(i,now) local w=Luna.WHEEL local a=(now%(w.period))/w.period*2*pi+(i-1)*2*pi/w.n return C(w.x,w.y+w.r*sin(a),w.z+w.r*cos(a)),a end
function Luna.car(k,t) return C(Luna.COASTER.x,0,Luna.COASTER.z)*track(ran(t)-(k-1)*9.3) end
function Luna.lift(t) -- the roof with the chains stands low while one gets on, then it climbs the mast
    local k=t>0 and t<64 and math.clamp(min(t,64-t)/8,0,1) or 0 return 24.6+14.8*k*k*(3-2*k)
end
function Luna.chair(i,t)
    local s=Luna.SWING local a,w=spin(t) local tilt=math.atan(w*w*.72) local q=a+(i-1)*pi/8
    return C(s.x,Luna.lift(t),s.z)*A(0,-q,0)*C(19.4,0,0)*A(0,0,tilt)*A(0,pi,0)
end
-- the root of a sitting man, from the zero point of the city. t: seconds since the start of the ride (the wheel: the clock itself)
function Luna.pose(ride,seat,t)
    if ride=="wheel" then
        local g=floor((seat-1)/4)+1 local k=(seat-1)%4 local at=Luna.gondola(g,t)
        return at*A(0,k*pi/2+pi/4,0)*C(0,-5.6,2.75) -- the back to the rim, the face to the friends
    elseif ride=="coaster" then
        local car=floor((seat-1)/4)+1 local k=(seat-1)%4 return Luna.car(car,t)*C(k%2==0 and -1.02 or 1.02,4.15,k<2 and -1.5 or 2.1)
    elseif ride=="tower" then
        local a=(seat-1)*pi/6 return C(Luna.TOWER.x,towerY(t)+1.6,Luna.TOWER.z)*A(0,-a,0)*C(8.95,0,0)*A(0,-pi/2,0)
    else return Luna.chair(seat,t)*C(0,-18.2,-.05) end
end
Luna.EXITS={coaster=C(-4076,10.4,1601),tower=C(-3690,3.4,1112),swing=C(-3700,3.4,1602),wheel=C(-3538,3.4,1330)*A(0,-pi/2,0)}
Luna.BOARD={coaster={-4060,8.2,1597,12},tower={-3690,2.5,1093,9},swing={-3700,2.5,1576,11},wheel={-3560,4,1338,10}}

-- ------------------------------------------------------------------------------------------------ the server
-- c: R,store,players(),rootOf(p),profile,touch(p),earn(p,sum,reason),spend(p,sum),note(p,text),carAt,now()
function Luna.server(c)
    local X=c.R.origin local S={seat={},runs={},laps=setmetatable({},{__mode="k"}),last={},carAt=c.carAt}
    local clock=c.now or function() return workspace:GetServerTimeNow() end
    local ground=Instance.new("Folder") ground.Name="NYDLunaGround"
    Luna.deck(function(kind,cf,size)
        local p=Instance.new("Part") p.Name="LS_"..kind p.Size=size p.CFrame=C(X,0,0)*cf p.Anchored=true p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Parent=ground
    end)
    ground.Parent=workspace S.ground=ground
    local function spot(x,y,z,name,action,object,reach,o)
        local p=Instance.new("Part") p.Name=name p.Size=V(1,1,1) p.CFrame=C(X+x,y,z) p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Parent=ground
        local q=Instance.new("ProximityPrompt") q.Name=name q.ActionText=action q.ObjectText=object q.MaxActivationDistance=reach q.HoldDuration=.2 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom
        if o and o.key then q.KeyboardKeyCode=o.key q.UIOffset=o.offset end q.Parent=p return q,p
    end
    local net=Instance.new("RemoteEvent") net.Name="LunaNet" net.Parent=c.store S.net=net
    local function state(p) local pr=c.profile[p] if not pr then return end if type(pr.life)~="table" then pr.life={} end if type(pr.life.luna)~="table" then pr.life.luna={step=0} end return pr.life.luna end
    S.state=state
    local function near(p,x,z,far) local r=c.rootOf(p) return r and (r.Position.X-X-x)^2+(r.Position.Z-z)^2<far*far end
    -- ===== rides
    local function dep(ride) return ride~="wheel" and workspace:GetAttribute("Luna_"..ride) or nil end
    local function free(ride,from,to) local used={} for _,q in pairs(S.seat) do if q[1]==ride then used[q[2]]=true end end for i=from,to do if not used[i] then return i end end end
    function S.leave(p,quiet)
        local q=S.seat[p] if not q then return end S.seat[p]=nil p:SetAttribute("Luna",nil)
        local ch=p.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") local h=ch and ch:FindFirstChildOfClass("Humanoid")
        if h then h.Sit=false end
        if r then r.CFrame=C(X,0,0)*Luna.EXITS[q[1]]*C(math.random()*6-3,0,0) task.delay(.25,function() if r.Parent and not S.seat[p] then r.Anchored=false end end) end
    end
    function S.board(p,ride)
        if S.seat[p] then return false end
        local r,h=c.rootOf(p) if not r or not h or h.Health<=0 or p:GetAttribute("OnFoot")~=true or p:GetAttribute("InStore") or p:GetAttribute("InApartment") or r.Anchored then return false end
        local b=Luna.BOARD[ride] if (r.Position-V(X+b[1],b[2],b[3])).Magnitude>b[4]+14 then return false end
        if (p:GetAttribute("Wanted") or 0)>0 then c.note(p,"С РОЗЫСКОМ НЕ КАТАЮТ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ") return false end
        local now=clock() local seat
        if ride=="wheel" then
            local best,low=1,2 for i=1,Luna.WHEEL.n do local _,a=Luna.gondola(i,now+.4) if sin(a)<low and free("wheel",i*4-3,i*4) then best,low=i,sin(a) end end
            if low>-.7 then c.note(p,"СЕЙЧАС ПОДЪЕДЕТ СВОБОДНАЯ КАБИНА") return false end seat=free("wheel",best*4-3,best*4)
        else
            local t=dep(ride) t=t and now-t
            if t and t>-.6 and t<Luna.TIME[ride]+1.5 then c.note(p,Luna.NAMES[ride].."  •  ВЕРНЁТСЯ ЧЕРЕЗ "..math.ceil(Luna.TIME[ride]+1.5-t).." С") return false end
            seat=free(ride,1,Luna.SEATS[ride]) if not seat then c.note(p,"ВСЕ МЕСТА ЗАНЯТЫ") return false end
            if not t or t>=0 then workspace:SetAttribute("Luna_"..ride,now+Luna.WAIT) end
        end
        S.seat[p]={ride,seat} h:UnequipTools() r.AssemblyLinearVelocity=Vector3.zero r.Anchored=true p:SetAttribute("Luna",ride..":"..seat)
        c.touch(p) return true
    end
    function S.tick()
        local now=clock()
        for p,q in pairs(S.seat) do
            local ch=p.Character local r=ch and ch:FindFirstChild("HumanoidRootPart")
            if not p.Parent or not r then S.seat[p]=nil if p.Parent then p:SetAttribute("Luna",nil) end
            elseif q[1]~="wheel" then local t=dep(q[1]) if not t or now-t>Luna.TIME[q[1]]+.4 then S.leave(p) end end
        end
        for _,ride in ipairs({"coaster","tower","swing"}) do local t=dep(ride) if t and now-t>Luna.TIME[ride]+1 then workspace:SetAttribute("Luna_"..ride,nil) end end
    end
    if Luna.RIDES then for ride,b in pairs(Luna.BOARD) do spot(b[1],b[2],b[3],"LunaRide_"..ride,"Прокатиться",Luna.NAMES[ride],b[4]).Triggered:Connect(function(p) S.board(p,ride) end) end end
    -- ===== the stalls
    for i,k in ipairs(Luna.KIOSKS) do
        spot(k.x,3.4,k.z+7.6,"LunaFood_"..i,k.item.."  •  $"..k.cost,k.name,8).Triggered:Connect(function(p)
            local r,h=c.rootOf(p) if not h or h.Health<=0 or not near(p,k.x,k.z+7,16) then return end
            if h.Health>=h.MaxHealth then c.note(p,"ВЫ СЫТЫ И ЗДОРОВЫ  •  ОСТАВЬТЕ НА ПОТОМ") return end
            if not c.spend(p,k.cost) then c.note(p,"НЕ ХВАТАЕТ ДЕНЕГ") return end
            h.Health=min(h.MaxHealth,h.Health+45) c.note(p,k.item:upper().."  •  ЗДОРОВЬЕ +45")
        end)
    end
    if Luna.RIDES then spot(Luna.TIR.x,3.4,Luna.TIR.z+4,"LunaTir","Стрелять по уткам","ТИР  •  30 секунд, бесплатно",9).Triggered:Connect(function(p) if near(p,Luna.TIR.x,Luna.TIR.z+4,18) and not S.seat[p] then S.last[p]=S.last[p] or {} S.last[p].tir=clock() net:FireClient(p,"tir") end end) end
    -- ===== what the devices report: a score of the gallery, a flight through the hoop, a run on the strip
    local function pay(p,sum,text) c.earn(p,sum,"luna") net:FireClient(p,"won",sum,text) end
    function S.report(p,what,a)
        local st=state(p) if not st then return end
        local now=clock() local l=S.last[p] or {} S.last[p]=l
        if what=="leave" then S.leave(p) return
        elseif what=="tir" then
            if type(a)~="number" or a~=a or a%1~=0 or a<0 or a>90 or not l.tir or now-l.tir<24 or now-l.tir>70 or now-(l.tirPaid or 0)<40 then return end
            l.tir=nil l.tirPaid=now local best=a>(st.tir or 0) if best then st.tir=a end
            if a>0 then pay(p,min(a,45)*8,"ТИР  •  "..a.." УТОК"..(best and "  •  ВАШ РЕКОРД" or "")) end c.touch(p)
        elseif what=="hoop" then
            local at=c.carAt[p] local h=Luna.HOOP if not at or p:GetAttribute("OnFoot") or (at.X-X-h.x)^2+(at.Z-h.z)^2>170^2 or now-(l.hoop or 0)<30 then return end
            l.hoop=now st.hoops=(st.hoops or 0)+1 pay(p,250,"СКВОЗЬ КОЛЬЦО") c.touch(p)
        elseif what=="lap" then -- R120: he crossed the line
            local at=c.carAt[p] local g=Luna.LAP[1] if at and not p:GetAttribute("OnFoot") and (at.X-X-g.x)^2+(at.Z-g.z)^2<110^2 then S.laps[p]={t=now,n=0,last=now} else S.laps[p]=nil end
        elseif what=="gate" then -- R121 (igor): the third, the sixth and the ninth one, in this order and not faster than a car can be
            local q=S.laps[p] local at=c.carAt[p] local i=q and (q.n+1)*3 if not q or a~=i or i>9 or not at then return end
            local g=Luna.LAP[Luna.GATES[i]] if (at.X-X-g.x)^2+(at.Z-g.z)^2<130^2 and now-q.last>Luna.LONG*(q.n==0 and .2 or .3)/250-.6 then q.n+=1 q.last=now end
        elseif what=="lapped" then
            local q=S.laps[p] S.laps[p]=nil local at=c.carAt[p] local g=Luna.LAP[1]
            if not q or q.n<3 or not at or type(a)~="number" or a~=a or a>240 or abs(now-q.t-a)>1.5 or (at.X-X-g.x)^2+(at.Z-g.z)^2>110^2 or p:GetAttribute("OnFoot") then return end
            a=max(a,now-q.t-.4) if a<Luna.FASTEST then return end -- the clock of the server decides
            a=floor(a*1000+.5)/1000 local old=st.lap local best=a<(old or 999) if best then st.lap=a end
            local day=floor(now/86400) if st.lapDay~=day then st.lapDay=day st.laps=0 end st.laps=(st.laps or 0)+1 -- full money for the first laps of a day, then a little
            local sum,words=st.laps<=Luna.FULL and Luna.LAPPAY or Luna.LAPLESS,string.format("КРУГ %.2f С",a) for i,m in ipairs(Luna.MEDALS) do if a<=m[2] and (st.medal or 9)>i then st.medal=i sum+=m[3] words=m[1].."  •  "..words break end end
            local top=workspace:GetAttribute("LunaTop") if a<(top or 999) then workspace:SetAttribute("LunaTop",a) workspace:SetAttribute("LunaTopName",p.DisplayName) if top then words..="  •  РЕКОРД СЕРВЕРА" end end
            pay(p,sum,words..(best and old and "  •  ВАШ РЕКОРД" or "")) c.touch(p) S.tell(p)
        elseif what=="stage" then -- the lights are green for him
            local at=c.carAt[p] local s=Luna.STRIP if at and not p:GetAttribute("OnFoot") and abs(at.X-X-s.x)<26 and abs(at.Z-s.start)<40 then S.runs[p]=now else S.runs[p]=nil end
        elseif what=="finish" then
            local from=S.runs[p] S.runs[p]=nil local at=c.carAt[p] local s=Luna.STRIP
            if not from or not at or type(a)~="number" or a~=a or a<5.5 or a>60 or abs(now-from-a)>1.3 or abs(at.X-X-s.x)>30 or at.Z>s.finish+190 or at.Z<s.finish-260 then return end
            local best=a<(st.best or 99) if best then st.best=floor(a*1000+.5)/1000 end
            local step=min(#Luna.RIVALS,(st.step or 0)+1) local rival=Luna.RIVALS[step]
            if a<rival.et then
                if (st.step or 0)<step then st.step=step pay(p,rival.prize,"ПОБЕДА НАД: "..rival.name) else pay(p,Luna.AGAIN,"ПОБЕДА  •  "..string.format("%.2f",a).." С") end
            else net:FireClient(p,"won",0,rival.name.." БЫСТРЕЕ НА "..string.format("%.2f",a-rival.et).." С") end
            c.touch(p) S.tell(p)
        end
    end
    function S.tell(p) local st=state(p) if st then p:SetAttribute("LunaStep",st.step or 0) p:SetAttribute("LunaBest",st.best) p:SetAttribute("LunaLap",st.lap) end end
    net.OnServerEvent:Connect(function(p,what,a) if what=="hello" then S.tell(p) return end S.report(p,what,a) end)
    if not c.still then task.spawn(function() while true do task.wait(.4) local ok,err=pcall(S.tick) if not ok then warn("[NYD] luna: "..tostring(err)) task.wait(5) end end end) end
    return S
end
return Luna
