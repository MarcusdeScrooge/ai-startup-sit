-- R70. LIBERTY FIELD: the bridge, the island, the terminal and its life (written by GPT Astra as R69, recovered and finished by kollega).
-- A.deck is the one plan of everything solid; the server makes the floor for people from it, the client the picture and the index
-- of floors and walls for cars. Pictures are built in zones near the player: base (always), bridge, plaza, field, hall.
local A={}
local Liberty=require(script.Parent:WaitForChild("Liberty"))
local C,V,T=CFrame.new,Vector3.new,CFrame.Angles
local M=Enum.Material
local white,ink,amber,ice,steel,glass,wood=0xE6ECEA,0x132839,0xFFBD49,0x9DEDF9,0x51677A,0x5395A4,0xAF7043
local pi=math.pi
local function rgb(h)return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256)end
function A.deck(R,emit)
local function slab(x,y,z,w,h,d,kind)
emit(kind or "Ground",C(x,y,z),V(w,h,d))
end
for i=0,1 do for j=0,1 do slab(4950+1300*i,-4,2050+1100*j,1300,8,1100)end end
slab(2800,-1,2600,102,2,70,"Road")
for x=2850,4380,30 do
local y=R.viaduct(R.origin+x)
local dy=R.viaduct(R.origin+x+30)-y
local cf=C(x+15,y+dy*.5,2600)*T(0,0,math.atan(dy/30))
emit("Road",cf*C(0,-1,0),V(math.sqrt(900+dy*dy)+.12,2,70))
if x>=2940 and x<4290 then
for _,side in ipairs({-1,1})do emit("Rail",cf*C(0,2,34*side),V(30.2,4,1.35))end
end
end
for _,s in ipairs({-1,1})do
for _,z in ipairs({1502,3698})do slab(5600+s*650,3,z,1300,6,3,"Rail")end
slab(4302,3,2034,3,6,1068,"Rail")
slab(4302,3,3166,3,6,1068,"Rail")
slab(6898,3,2050+s*550+550,3,6,1100,"Rail")
slab(5600+s*111,16,2510,198,32,1,"Window")
slab(5600+s*210,16,2450,1,32,120,"Window")
end
Liberty.deck(emit)
slab(5600,16,2390,420,32,1,"Window")
-- SKYLINE HELI: a hall one can walk into, open to the pads in the middle of the glass front
slab(6415,.4,2905,450,.8,230,"Hall")
slab(6415,18,2791,450,36,2,"Rail")
for _,s in ipairs({-1,1})do
slab(6415+s*224,18,2905,2,36,230,"Window")
slab(6415+s*129,18,3019,192,36,1.4,"Window")
end
slab(6415,37,2905,452,2,232,"Roof")
for _,s in ipairs({-1,1})do slab(6415+s*72,2.7,2909,16,3.6,3.4,"Rail")end
slab(6340,45,2230,38,90,38,"Tower")
for _,x in ipairs({4800,5040})do slab(x,20,2228,196,40,230,"Hangar")end
end
local function solid(kind,cf,size,parent)
local p=Instance.new("Part")
p.Name="LF_"..kind p.Size=size p.CFrame=cf p.Anchored=true p.CanTouch=false
p.Transparency=1 p.Parent=parent
end
function A.server(R)
local group=Instance.new("Folder")group.Name="LibertyGround"
A.deck(R,function(k,cf,size)solid(k,C(R.origin,0,0)*cf,size,group)end)
group.Parent=workspace
end
function A.draw(R,zone,put)
local function box(x,y,z,w,h,d,c,mat,tag,angle)
put(C(x,y,z)*T(0,angle or 0,0),V(w,h,d),c,mat or M.Metal,tag)
end
local function sign(x,y,z,w,h,text,color,angle)
box(x,y,z,w,h,.32,ink,M.SmoothPlastic,{text=text,color=color or white},angle)
end
local function line(a,b,width,color,mat)
put(CFrame.lookAt((a+b)*.5,b),V(width,width,(a-b).Magnitude),color,mat or M.Metal)
end
if zone=="base"then
A.deck(R,function(k,cf,size)
local ground=k=="Ground"or k=="Road"
if k=="Hidden"or k=="High"then put(cf,size,ink,M.Metal,{shell=k,none=true})return end
put(cf,size,k=="Hall"and 0xD9DCDD or k=="Ground"and 0x66704A or k=="Road"and 0x39464F or k=="Window"and glass or k=="Fence"and steel or white,
k=="Hall"and M.Marble or k=="Ground"and M.Grass or ground and M.Asphalt or k=="Window"and M.Glass or M.Concrete,{shell=k})
end)
box(6340,98,2230,79,18,79,glass,M.Glass)
box(6340,110,2230,88,6,88,white)
for _,x in ipairs({3200,4050})do
for _,s in ipairs({-1,1})do
local z=2600+s*39
box(x,59,z,7,143,8,white)
box(x,133,z,5,3,5,0xFF5633,M.Neon)
for k=-3,3 do if k~=0 then
local dx=k*98
line(V(x,125-4*math.abs(k),z),V(x+dx,R.viaduct(R.origin+x+dx),z-s*6),.83,0xBFD5D9)
end end
end
box(x,104,2600,8,6,88,white)
end
for x=2980,4280,130 do
local y=R.viaduct(R.origin+x)
box(x,(y-16)*.5,2600,11,y+12,39,steel,M.Concrete)
box(x,y-3,2600,17,3,70,steel)
end
elseif zone=="bridge"then
for x=2850,4380,30 do
local y=R.viaduct(R.origin+x)
local dy=R.viaduct(R.origin+x+30)-y
local cf=C(x+15,y+dy/2,2600)*T(0,0,math.atan(dy/30))
for _,z in ipairs({-30,-15,0,15,30})do
put(cf*C(0,.055,z),V(math.abs(z)==15 and 14 or 30,.065,.47),z==0 and amber or white,M.SmoothPlastic)
end
if(x-2850)%90==0 then
for _,s in ipairs({-1,1})do
box(x,y+13,2600+s*33,.62,26,.62,ink)
box(x,y+26,2600+s*29,.66,.48,9,steel)
box(x,y+25.6,2600+s*26,2,.48,5,0xFFEAC1,M.Neon,{light=29})
end
end
end
sign(3090,34,2600,47,7,"LIBERTY FIELD   ↑",white,-pi/2)
for _,z in ipairs({2570,2630})do box(3090,22,z,.8,25,.8,steel)end
box(3090,34,2600,.8,.8,64,ink)
elseif zone=="field"then
box(5600,.02,1755,2000,.1,150,0x303C48,M.Asphalt)
box(5600,.02,1973,2000,.1,54,steel,M.Asphalt)
box(5600,.02,2185,800,.1,410,0x879497,M.Concrete)
for _,x in ipairs({4643,5573,6553})do
box(x,.04,1897,46,.1,142,steel,M.Asphalt)
box(x,.12,1897,.6,.05,142,amber)
end
for x=4620,6580,40 do
box(x,.12,1755,20,.05,2,white)
for _,z in ipairs({1684,1826})do box(x,.35,z,1.8,.65,1.8,ice,M.Neon)end
end
for _,s in ipairs({-1,1})do
box(5600,.11,1755+s*65,1980,.07,1,white)
for j=-5,5 do box(5600+s*962,.13,1755+j*10,50,.08,4,white)end
put(C(5600+s*882,.15,1755)*T(0,s*pi/2,0),V(56,.1,40),0x303C48,M.Asphalt,{top=true,text=s<0 and "09"or "27"})
end
box(5600,.12,1973,2000,.06,.65,amber)
for _,x in ipairs({5350,5600,5850})do
box(x,.15,2100,1,.08,255,amber)
box(x,.15,2230,40,.08,1.5,amber)
for _,s in ipairs({-1,1})do box(x+s*107,.15,2190,.8,.08,271,white)end
end
for _,x in ipairs({4800,5040,6415})do
local sky=x==6415
local w,z=sky and 450 or 196,sky and 2905 or 2228
box(x,41,z,w+9,3,239,ink)
for j=-4,4 do
if not sky then box(x+j*w/9,17,z+115.7,w/9-1,33,1,steel,M.Glass)end
box(x+j*w/9,34,z+116,w/9-1,.6,1,ice,M.Neon)
if sky and math.abs(j)>0 then box(x+j*w/9+(j>0 and-25 or 25),18,z+115,.9,36,1.6,ink)end
end
sign(x,38,z+117,sky and 180 or 106,8,sky and "SKYLINE HELI"or "АНГАР   "..(x==4800 and "01"or "02"),ice)
if sky then
sign(x,30,z+118,64,5,"САЛОН ВЕРТОЛЁТОВ   •   ОТКРЫТО",amber)
for j=-1,1 do
local cx=x+j*154
box(cx,.1,3160,114,.25,114,steel,M.Asphalt)
for k=0,23 do
local a=k*pi/12
box(cx+42*math.sin(a),.3,3160+42*math.cos(a),11.2,.1,2.1,amber,nil,nil,a)
end
for _,s in ipairs({-1,1})do box(cx+s*12,.3,3160,6,.1,46,white)end
box(cx,.3,3160,24,.1,6,white)
end
end
end
for j=-1,1 do box(6610+j*60,21,2220,42,50,50,white,M.Metal,{tank=true})end
for _,s in ipairs({-1,1})do
for j=-2,2 do box(6340+j*17,98,2230+s*40,1.5,19,1.5,ink)end
box(6340,107,2230+s*41,86,.7,1,ice,M.Neon)
end
box(6340,124,2230,1,28,1,steel)
box(6340,139,2230,2,2,2,0xFF6344,M.Neon)
for _,x in ipairs({5230,5970,6080})do
box(x,32,2320,1,64,1,steel)
box(x,64,2320,14,2,4,white,M.Neon,{light=60})
end
elseif zone=="plaza"then
box(5240,.01,2600,1720,.1,58,0x39464F,M.Asphalt)
box(5340,.01,3260,1540,.1,56,0x39464F,M.Asphalt)
for _,x in ipairs({4600,6080})do box(x,.01,2930,56,.1,668,0x39464F,M.Asphalt)end
box(5600,.04,2541,590,.15,62,0x838C91,M.Concrete)
box(5600,.15,2559,590,.08,24,0x465059,M.Asphalt)
box(5600,.04,2795,540,.15,330,steel,M.Asphalt)
for row=1,2 do
for i=0,15 do box(5420+i*24,.16,2690+row*80,.42,.1,40,white)end
end
for i=-6,6 do box(5600+i*3,.2,2600,1.35,.1,60,white)end
for x=4450,6050,40 do if math.abs(x-5600)>32 then box(x,.14,2600,21,.08,.56,amber)end end
sign(5850,9,2544,42,6,"ТАКСИ",amber)
sign(5320,9,2544,51,6,"←   ГОРОД",white)
sign(6050,10,2550,72,6,"ВЕРТОЛЁТЫ   →",ice)
for _,x in ipairs({5320,5850,6050})do box(x,4,x==6050 and 2550 or 2544,.7,9,.7,steel)end
end
end
-- inside SKYLINE HELI: three round stages under light rings, a counter, seats, planting
function A.heli(put)
local X,Z=6415,2905
local function p(x,y,z,w,h,d,c,mat,tag)put(C(X+x,y,Z+z),V(w,h,d),c,mat or M.Metal,tag)end
p(0,.86,0,446,.12,226,0xE4E6E6,M.Marble)
for x=-210,210,30 do p(x,.94,0,.12,.03,226,0x9AA3A8)end
for z=-90,90,30 do p(0,.94,z,446,.03,.12,0x9AA3A8)end
for x=-210,210,42 do p(x,34.6,0,1.4,2.4,228,wood,M.Wood)p(x+21,33.2,0,1,.3,200,0xFFF1D6,M.Neon)end
for _,x in ipairs({-145,0,145})do
for k=0,23 do
local a=k*pi/12
put(C(X+x+31*math.cos(a),1,Z-15+31*math.sin(a))*T(0,-a,0),V(.7,.5,8.3),0xBFE9F2,M.Neon)
put(C(X+x+19*math.cos(a),1,Z-15+19*math.sin(a))*T(0,-a,0),V(24,.35,8.6),0xF1F2F1,M.SmoothPlastic)
end
p(x,1,-15,20,.36,20,0xF1F2F1,M.SmoothPlastic)
for k=0,11 do
local a=k*pi/6
put(C(X+x+24*math.cos(a),29,Z-15+24*math.sin(a))*T(0,-a,0),V(1.1,.7,12.8),0xFFF6E4,M.Neon,k%3==0 and{light=46}or nil)
end
for _,s in ipairs({-1,1})do p(x+s*17,31.6,-15,.2,5.4,.2,steel)end
end
p(0,17,-112.4,300,30,1,ink,M.Slate)
p(0,21,-111.6,150,12,.3,ink,M.SmoothPlastic,{text="S K Y L I N E    H E L I",color=white})
p(0,12,-111.6,120,3.4,.3,ink,M.SmoothPlastic,{text="НЕБО НАД МАНХЭТТЕНОМ ТЕПЕРЬ ВАШЕ",color=amber})
p(0,3,-88,52,4.4,8,wood,M.Wood)
p(0,5.4,-88,54,.5,10,0xF4F4F2,M.Marble)
p(0,1.4,-83.8,52,.3,.3,ice,M.Neon)
for _,s in ipairs({-1,1})do
p(s*72,2.6,4,16,3.4,3.2,wood,M.Wood)p(s*72,4.45,4,17,.3,4.2,0xF4F4F2,M.Marble)p(s*72,1.3,5.7,15.4,.2,.12,ice,M.Neon)p(s*72,2.9,5.65,9,1.5,.06,ink,M.SmoothPlastic,{text="ПРОДАЖА",color=ice})
for j=0,2 do
local x=s*(78+j*17)
p(x,2,78,12,2.2,6,0x23303B,M.Fabric)p(x,4.4,80.6,12,4.2,1.6,0x23303B,M.Fabric)
end
p(s*95,1.9,66,30,.4,7,wood,M.Wood)p(s*95,1.3,66,24,.8,4,ink)
for j=0,3 do
local x=s*(212-j*0)local z=-80+j*50
p(x,2.4,z,6,3.4,6,0xE9E7E2,M.Marble)
for q=0,4 do put(C(X+x,7,Z+z)*T(.35*math.cos(q*1.26),q*1.26,.35*math.sin(q*1.26)),V(3.2,8,3.2),q%2==0 and 0x2F6B45 or 0x3C7D50,M.Grass)end
end
end
end
function A.hall(put)
local function p(x,y,z,w,h,d,c,mat,tag)
put(C(x+5600,y,z+2450),V(w,h,d),c,mat or M.Metal,tag)
end
local function board(x,y,z,w,h,t,color)
p(x,y,z,w,h,.28,ink,M.SmoothPlastic,{text=t,color=color or white})
end
p(0,.01,0,419,.16,119,0xCCCECB,M.Marble)
board(0,16,61,24,4,"ВХОД   ↑",amber)
for x=-210,210,14 do
if math.abs(x)>11 then p(x,16,60.9,.75,32,1,ink)end
p(x,16,-59,.8,32,1,steel)
if x%28==0 then
p(x,29,0,1.6,4,117,wood,M.Wood)
p(x,26.8,0,.7,.25,102,0xFFEECA,M.Neon)
end
p(x,.11,0,.08,.04,118,0x858C8F)
end
for z=-56,56,14 do p(0,.115,z,419,.05,.09,0x858C8F)end
for _,x in ipairs({-161,-105,-49,49,105,161})do
p(x,23,3,6,.45,6,white,M.Neon,{light=36})
end
for _,x in ipairs({-11.9,11.9})do p(x,7,60,1,14,2,ink)end
p(0,22.9,60,24,17,1,glass,M.Glass,{shell="Window"})
board(0,22,-52,93,13,"ВЫЛЕТЫ      /      ВЫХОДЫ\n08:40     АВРОРА     03     ПОСАДКА\n09:15     БРИЗ          01     ПО ПЛАНУ\n09:50     ОРИОН       02     ПО ПЛАНУ",amber)
put(C(5600,13,2499)*T(0,pi,0),V(43,5,.3),ink,M.SmoothPlastic,{text="ТАКСИ    /    ВЫХОД   ↑",color=amber})
board(-120,14,-15,75,6,"01    ВЫДАЧА БАГАЖА",ice)
p(-120,1,0,116,2,23,steel)
p(-120,2,0,113,.42,21,ink)
p(-120,2.4,0,98,1,8,white)
for j=0,15 do p(-120,2.23,-7.2,5.7,.18,5,0x4C575C,nil,{belt=j})end
for j=0,5 do p(-120,3.55,7,4.6,2.6,3,({ink,amber,0x8B3F2B})[j%3+1],nil,{bag=j})end
for row=1,3 do for j=1,10 do
local x,z=34+j*6,34-row*14
p(x,1,z,4.9,2,1.5,steel)
p(x,2.1,z,5.5,.65,4.5,0x22566B,M.Fabric)
p(x,4.1,z-2,5.5,4,.65,0x22566B,M.Fabric)
p(x+2.7,3,z,.32,.4,4,white)
end end
board(155,12,-27,64,7,"КОФЕ    •    ВЫПЕЧКА",0xFFDA99)
p(155,2,-12,71,4,10,wood,M.Wood)
p(155,4.2,-12,72,.5,11,white,M.Marble)
for i=-16,16 do p(155+i*2,2,-6.9,.7,3.9,.45,0x794936,M.Wood)end
for i=0,6 do
p(133+i*7,5.1,-12,1.1,1.4,1.1,white)
p(133+i*7,5.85,-12,1.2,.15,1.2,ink)
end
end
function A.green(G,R,f,put,rest,stand)
local function box(x,y,z,w,h,d,c,mat,tag)put(C(x,y,z),V(w,h,d),c,mat or M.SmoothPlastic,tag)end
local rich=(G.quality or 2)>=3
-- pavements
box(5600,.06,2520,700,.24,58,0xB4B1A9,M.Pavement)
box(6250,.06,2950,340-330+20,.2,700,0xB4B1A9,M.Pavement)
box(6415,.06,3052,470,.22,64,0xB4B1A9,M.Pavement)
box(6415,.05,3240,470,.18,230,0x8C9296,M.Concrete)
box(6180,.06,3052,180,.2,18,0xB4B1A9,M.Pavement)
for _,x in ipairs({6261,6415,6569})do
box(x,.2,3330,54,.12,54,0x4A5660,M.Asphalt)
for _,s in ipairs({-1,1})do box(x+s*9,.3,3330,3,.06,26,white)end box(x,.3,3330,18,.06,3,white)
end
-- lamps along the roads
local lamps=0
local function lamp(x,z,s)
box(x,9,z,.55,18,.55,0x2B333A,M.Metal)box(x+s*3,18,z,6.4,.4,.7,0x2B333A,M.Metal)
lamps+=1 box(x+s*5.6,17.75,z,2.6,.24,.9,0xFFEFD2,M.Neon,lamps%(rich and 2 or 4)==0 and{light=34}or nil)
end
for x=4460,6040,120 do if math.abs(x-5600)>250 then lamp(x,2566,1)end lamp(x,2636,-1)end
for z=2700,3200,125 do lamp(4566,z,1)lamp(6112,z,-1)end
for x=4660,6020,136 do lamp(x,3294,-1)end
for _,x in ipairs({6200,6340,6490,6630})do lamp(x,3086,1)end
-- trees: avenues, the park inside the ring, a green edge on the water
local n=0
local function tree(x,z,h)n+=1 if math.abs(x-Liberty.GATE.x)<24 and z<2600 or math.abs(x-5600)<48 and math.abs(z-3090)<44 then return end if G.tree and(rich or n%2==0)then G.tree(f,C(R.origin+x,0,z),h or 24+(n*7)%11,n,1)end end
for x=4480,6040,60 do if math.abs(x-5600)>330 then tree(x,2548)end if math.abs(x-5600)>300 then tree(x,2662)end end
for z=2690,3220,56 do tree(4650,z)tree(6030,z)end
for x=4700,5980,64 do tree(x,3212)end
for i=0,17 do local a=i*2.399 local r=50+i*13 tree(4980+r*math.cos(a),2990+r*.6*math.sin(a),26+i%5*3)end
for i=0,17 do local a=i*2.399+1 local r=50+i*10 tree(5760+r*math.cos(a),3080+r*.42*math.sin(a),26+i%5*3)end
for x=4340,6860,90 do tree(x,3655,30)end
for z=2720,3620,90 do tree(4345,z,30)tree(6860,z,30)end
-- hedges and benches at the terminal
for _,s in ipairs({-1,1})do
for j=0,4 do
box(5600+s*(60+j*50),1.3,2536,30,2.4,4,0x566238,M.Grass)
box(5600+s*(85+j*50),1.1,2536,9,.4,2.6,wood,M.Wood)box(5600+s*(85+j*50),.5,2536,7,.9,1.6,0x2B333A,M.Metal)
end
end
-- the car park is in use
if G.trafficModel3 then
local kinds={"corolla_t3","evo30_t3","funfer_t3","kiri_t3","sek_t3","gclass_t3","lord_t3","treff_t3","stamm_t3"}
local paints={0xD8DBDD,0x1C1F23,0x5B636B,0x274566,0x6E1C22,0x8D9499}
local k=0
for row=1,2 do for i=0,14 do
if(i*7+row*5)%11<(rich and 6 or 3)then
k+=1
local kind=kinds[1+k%#kinds]if kind=="police97_t3"then kind="civic_t3"end
local car=G.trafficModel3(kind,paints[1+(k*5)%#paints],nil,nil,rest)
if car then car:PivotTo(C(R.origin+5432+i*24,.2,2690+row*80)*T(0,row==1 and 0 or pi,0))stand(car,f)end
end
end end
end
end
local function part(parent,cf,size,color,material,tag)
local p=Instance.new("Part")
p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
p.Size=size p.CFrame=cf p.Color=rgb(color)p.Material=material
if size.X*size.Y*size.Z<70 or math.min(size.X,size.Y,size.Z)<.5 then p.CastShadow=false end
if tag then
if tag.shell=="Window"then p.Transparency=.63 end
if tag.none or tag.clear then p.Transparency=1 end
if tag.shell=="Fence"then p.Transparency=.73 end
if tag.tank then p.Shape=Enum.PartType.Cylinder p.CFrame=cf*T(0,0,pi/2)end
if tag.tankz then p.Shape=Enum.PartType.Cylinder p.Size=V(size.Z,size.X,size.Y)p.CFrame=cf*T(0,pi/2,0)end
if tag.light then
local l=Instance.new("PointLight",p)l.Color=p.Color l.Range=tag.light l.Brightness=1.65 l.Shadows=false
end
if tag.text then
local g=Instance.new("SurfaceGui",p)
g.Face=tag.top and Enum.NormalId.Top or Enum.NormalId.Back
g.CanvasSize=Vector2.new(900,900*(tag.top and size.Z or size.Y)/size.X)
g.MaxDistance=640
local label=Instance.new("TextLabel",g)
label.Size=UDim2.fromScale(1,1)label.BackgroundTransparency=1
label.Font=Enum.Font.GothamBold label.TextColor3=rgb(tag.color or white)
label.TextScaled=true label.Text=tag.text
end
end
p.Parent=parent
return p
end
local colors={Body=white,Wings=0xBCCAD2,Cockpit=ink,Windows=ink,Gear=0x20262D}
local function jet(parent,cf,color,rest)
local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
local src=shelf and shelf:FindFirstChild("r69_jet")
local ref=src and src:FindFirstChild("REF",true)
if not ref then return end
local k=.2/ref.Size.Y
local parts,offsets,frames={},{},{}
for _,p in ipairs(src:GetDescendants())do
if p:IsA("MeshPart")and p~=ref then
if rest then rest()end
local c=p:Clone()
c.Size=p.Size*k c.Color=rgb(colors[p.Name]or color)
c.CanCollide=false c.CanTouch=false c.CanQuery=false c.Anchored=true
local rel=C((p.Position-ref.Position)*k)*p.CFrame.Rotation
c.CFrame=cf*rel c.Parent=parent
table.insert(parts,c)table.insert(offsets,rel)
end
end
return function(frame)
for i,rel in ipairs(offsets)do frames[i]=frame*rel end
workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged)
end
end
local function audio(p,id,loop,range)
local s=Instance.new("Sound")
s.SoundId="rbxassetid://"..id s.Looped=loop s.RollOffMaxDistance=range
s.RollOffMinDistance=range*.27 s.Volume=loop and .4 or .85 s.Parent=p
if loop then s:Play()end
return s
end
function A.flight(x,t)
local u=t%210
if u<20 then
local rise=math.max(0,u-14)
return C(x+4660+4.4*u*u,.22+rise*rise*.95,1755)*T(0,-pi/2,0)*T(math.min(.19,rise*.05),0,0)
elseif u<45 then
return C(x+6420+(u-20)*176,34.42+(u-20)*31,1755)*T(0,-pi/2,0)*T(.17,0,0)
elseif u<175 then return C(x+11000,950,1755)
elseif u<190 then
local a=190-u
return C(x+6460+a*180,.22+a*a*.96,1755)*T(0,pi/2,0)*T(-math.min(.14,a*.015),0,0)
end
return C(x+4660+.45*(210-u)^2*10,.22,1755)*T(0,pi/2,0)
end
function A.client(G,R,parent,Peds)
local X=R.origin
local m={zones={},active=false,clock=0,next=0,bags={},tiles={},people={}}
local offset=C(X,0,0)
-- R119: a zone used to be drawn in the frame in which it came near: up to 59 ms on a tablet. Now it is drawn in small bites in the
-- background, as the blocks of the city are (Midtown), and what is solid is put into the index of walls once, not at every visit.
local job,laid=nil,{}
local function rest()
if job and coroutine.running()==job.co and os.clock()>job.till then coroutine.yield()end
return true
end
-- the cars of the car park: sixty pieces each, 700 drawing calls from the other side of the island; now they are there for whoever is
-- within 500 studs. They never drive: their spare lamps (lit, braking) are not needed.
m.lot={}
local function stand(car,home)
local rec=G.trafficSkins and G.trafficSkins[car]
for _,set in ipairs(rec and rec.sets or {})do for state,p in pairs(set.parts)do if state~=set.cur then p:Destroy()set.parts[state]=nil end end end
m.lot[#m.lot+1]={m=car,home=home,x=car:GetPivot().X-X,z=car:GetPivot().Z}
end
local function build(name)
local f=Instance.new("Folder")f.Name="Liberty_"..name
if name~="base"then f.Parent=parent end
local function put(cf,size,c,material,tag)
rest()
local w=offset*cf
local shell=tag and not tag.free and tag.shell
if shell then
local floor=shell=="Ground"or shell=="Road"or shell=="Hall"
if not laid[name]and shell~="Roof"and shell~="High"then R.space.add(w,size,material,nil,nil,not floor)end
end
if tag and tag.none then return end
local p=part(f,w,size,c,material,tag)
if tag and tag.bag then m.bags[tag.bag+1]=p end
if tag and tag.belt then m.tiles[tag.belt+1]=p end
end
if name=="heli"then A.heli(put)
elseif name=="green"then A.green(G,R,f,put,rest,stand)
elseif name=="post"then Liberty.checkpoint(put)
elseif name=="front"then Liberty.terminal(put)
elseif name=="life"then Liberty.field(put)
elseif name=="hall"then
A.hall(put)Liberty.hall(put)
local speaker=part(f,C(X+5600,20,2450),V(1,1,1),ink,M.Metal)
m.pa=audio(speaker,125726191955006,false,245)
m.announce=m.clock+2
else A.draw(R,name,put)end
if name=="field"then
m.a=jet(f,C(X+5350,.2,2190)*T(0,pi,0),0x197E8E,rest)
m.b=jet(f,C(X+5850,.2,2190)*T(0,pi,0),0xBD5037,rest)
if(G.quality or 2)>=2 then m.c=jet(f,C(X+5600,.2,2190)*T(0,pi,0),0xE0B23C,rest)end
local fly=jet(f,A.flight(X,m.clock),0x166480,rest)m.fly=fly
local hum=part(f,C(X+5520,1,2170),V(1,1,1),ink,M.Metal)
audio(hum,98052388345900,true,700)
elseif name=="plaza"and G.trafficModel3 then
for i=1,3 do
local taxi=G.trafficModel3("taxi_t3",0xF2B30C,nil,nil,rest)
if taxi then taxi:PivotTo(C(X+5710+i*26,.2,2557)*T(0,pi/2,0))stand(taxi,f)end
end
end
f.Parent=parent m.zones[name]=f laid[name]=true
end
local function work(t)
local j=job j.till=os.clock()+t G.breathFor,G.breathTill=j.co,j.till
local ok,why=coroutine.resume(j.co)G.breathFor=nil
if coroutine.status(j.co)=="dead"then job=nil if not ok then warn("[NYD] airport "..j.name..": "..tostring(why))end end
end
build("base")
-- R71: for the arrival scene
m.jet=jet
function m.setClock(u)m.clock=math.floor(m.clock/210)*210+u m.next=0 m.announce=math.max(m.announce or 0,m.clock+30)end
function m.flying()return m.fly and A.flight(X,m.clock)end
local function zone(name,visible)
if visible then
if not m.zones[name]and not job then job={name=name,co=coroutine.create(function()build(name)end),till=0}return true end
elseif m.zones[name]and not job then
for i=#m.lot,1,-1 do local q=m.lot[i]if q.home==m.zones[name]then G.raze(q.m)table.remove(m.lot,i)end end
G.raze(m.zones[name])m.zones[name]=nil
if name=="hall"then m.pa=nil m.people={}m.tiles={}m.bags={}end
if name=="field"then m.fly=nil m.a=nil m.b=nil m.c=nil end
end
return false
end
function m.tick(v,dt,up) -- up: from the air it is seen from farther away (R174: it was an empty green field there)
local x,z=v.x-X,v.z
m.clock+=dt
m.active=x>1700 or job~=nil -- R119: earlier than before, the building is spread over many frames
if m.clock>=m.next or not m.active then
m.next=m.clock+.25
local island=x>2900 and x<7900 and z>500 and z<4530
local seen=island or up and x>1700 and x<10200 and z>-1400 and z<6400
local close=island and z>(m.zones.green and 1150 or 1300)-- seen from CORAL BAY its trees and lamps are dots
local hall=island and(x-5600)^2+(z-2450)^2<850^2
if not job and(zone("bridge",x>1700 and x<5100 and math.abs(z-2600)<1200)
or zone("post",x>2500 and z>500 and z<4530)or zone("plaza",seen)or zone("front",seen)or zone("field",seen)or zone("green",close)or zone("life",close and(G.quality or 2)>=2)or zone("hall",hall)or zone("heli",island and(x-6415)^2+(z-2960)^2<700^2))then m.next=0 end
end
for _,q in ipairs(m.lot)do
local on=(x-q.x)^2+(z-q.z)^2<((G.quality or 2)>=3 and 500 or 360)^2+(q.on and 5e4 or 0)
if on~=(q.on==true)then q.on=on q.m.Parent=on and q.home or nil break end
end
if job then work((x-5600)^2+(z-2450)^2<850^2 and(not m.zones.front or not m.zones.plaza)and .008 or(G.quality or 2)>=3 and .0028 or .002)if not job then m.next=0 end end
if m.fly then m.fly(A.flight(X,m.clock))end
if not m.pa then return end
if m.clock>=m.announce then m.pa:Play()m.announce=m.clock+56 end
if(x-5600)^2+(z-2450)^2>320^2 or m.clock<(m.refresh or 0)then return end
m.refresh=m.clock+.05
for i,p in ipairs(m.tiles)do p.CFrame=C(X+5552+(i*6+m.clock*7)%96,2.25,2442.8)end
for i,p in ipairs(m.bags)do
local u=(i*37+m.clock*7)%224
local dx=math.clamp(48-math.abs(u-112),-48,48)
local dz=u<112 and -7 or 7
if u<16 then dz=7-u*.875 elseif u>96 and u<112 then dz=-7+(u-96)*.875 end
p.CFrame=C(X+5480+dx,3.68,2450+dz)
end
if#m.people<10 then
local i=#m.people+1
local actor=Peds.actor(m.zones.hall,50+i,C(X+5600,0,2450),"walk")
if actor then
local bag=part(m.zones.hall,C(),V(1.6,2.6,1),i%2==0 and steel or wood,M.Fabric)
table.insert(m.people,{actor,bag,actor:GetAttribute("Lift")})
end
end
for i,p in ipairs(m.people)do
local phase=(m.clock*4+i*31)%206
local walk=C(X+5500+((i-1)%5)*45,.15,2450+(i>5 and 1 or -1)*(30+math.sin(phase*.06)*9))
walk*=T(0,math.cos(phase*.06)*(i>5 and 1 or -1)>0 and pi or 0,0)
p[1]:PivotTo(walk*C(0,p[3],0))p[2].CFrame=walk*C(2,1.3,1)
end
end
return m
end
return A
