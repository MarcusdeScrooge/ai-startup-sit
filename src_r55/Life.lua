-- R52 (Claude): city life. Shared data (places on the map, race tracks, prices) and the client part: the big map with a
-- route, the stolen car panel, races against three rivals, speed cameras, drift zones, parachute and fishing.
-- Money is decided by the server (module Hustle).
local Radar=require(script.Parent:WaitForChild("Radar"))
local Life={PLATES=400,RESPRAY=600,ENTRY=500,SPEED={150,210,265},DRIFT={900,2400,5200}}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
Life.tracks={
    {name="ТАЙМС-СКВЕР",laps=2,nodes={{-640,1850},{-640,2600},{170,2600},{170,1850}},cars={"asti_v3","tozzo_v3","zhiga_v3"},level=1},
    {name="ИСТ-САЙД",laps=2,nodes={{1840,1100},{1840,1850},{810,1850},{810,1100}},cars={"kirir_v3","phoenix_v3","tozzo_v3"},level=2},
    {name="БОЛЬШОЙ КРУГ",laps=1,nodes={{-2010,4250},{-2010,1100},{1840,1100},{1840,4250}},cars={"saba_v3","coupe_v3","porsche911_v3"},level=3,trim=.925},
    {name="БРОДВЕЙ",laps=1,nodes={{-1380,1100},{-1380,4250},{-640,4250},{-640,1100}},cars={"kirir_v3","iron_v3","coupe_v3"},level=2,trim=.95},
    {name="БЕЛТ-ПАРКВЕЙ",laps=1,nodes={{5900,900},{6274,914},{6477,961},{6636,1035},{6770,1130},{6873,1244},{6943,1369},{6986,1528},{7015,1790},{7026,2450},{7023,3110},{7002,3451},{6956,3643},{6900,3762},{6828,3845},{6727,3910},{6602,3952},{6317,3978},{5657,3987},{4997,3986},{4558,3970},{4374,3934},{4244,3875},{4140,3795},{4066,3700},{4008,3569},{3970,3386},{3953,2991},{3950,2408},{3926,2267},{3873,2147},{3806,2060},{3653,1953},{3591,1863},{3561,1758},{3560,1098},{3560,900}},cars={"saba_v3","r63_velaro_v3","valor_v3"},level=4,trim=.95}, -- R156: once round the airport and over the bridge
}
for _,t in ipairs(Life.tracks) do
    local n,sum=#t.nodes,0
    for i,a in ipairs(t.nodes) do local b=t.nodes[i%n+1] sum+=math.sqrt((a[1]-b[1])^2+(a[2]-b[2])^2) end
    for i,a in ipairs(t.nodes) do local o,b=t.nodes[(i-2)%n+1],t.nodes[i%n+1] local ux,uz,vx,vz=a[1]-o[1],a[2]-o[2],b[1]-a[1],b[2]-a[2] local c=math.clamp((ux*vx+uz*vz)/math.sqrt((ux*ux+uz*uz)*(vx*vx+vz*vz)),-1,1) sum-=(2-pi/2)*42*(1-c) end -- R156: what a rounded corner saves
    t.length=sum
end
-- The driven line of a track: from the middle of its first side, corners rounded, a point every 12 studs with the speed
-- a good driver can carry there (corners first, then braking distances worked backwards).
function Life.path(R,t)
    if t.path then return t.path end
    local n,r=#t.nodes,42
    local pts={}
    local function put(x,z) local l=pts[#pts] if not l or (l.x-x)^2+(l.z-z)^2>1 then pts[#pts+1]={x=R.origin+x,z=z} end end
    local a,b=t.nodes[1],t.nodes[2]
    put((a[1]+b[1])/2,(a[2]+b[2])/2)
    for k=1,n do
        local p,q,w=t.nodes[k],t.nodes[k%n+1],t.nodes[(k+1)%n+1]
        local ux,uz=q[1]-p[1],q[2]-p[2] local ul=math.sqrt(ux*ux+uz*uz) ux,uz=ux/ul,uz/ul
        local vx,vz=w[1]-q[1],w[2]-q[2] local vl=math.sqrt(vx*vx+vz*vz) vx,vz=vx/vl,vz/vl
        for i=0,10 do
            local g=i/10*pi/2
            put(q[1]-ux*r*(1-math.sin(g))+vx*r*(1-math.cos(g)),q[2]-uz*r*(1-math.sin(g))+vz*r*(1-math.cos(g)))
        end
    end
    pts[#pts+1]={x=pts[1].x,z=pts[1].z}
    -- even spacing
    local out,len={},0
    local seg={}
    for i=1,#pts-1 do local d=math.sqrt((pts[i+1].x-pts[i].x)^2+(pts[i+1].z-pts[i].z)^2) seg[i]={s=len,d=d} len+=d end
    local count=math.floor(len/12) local step=len/count
    local j=1
    for i=0,count-1 do
        local s=i*step
        while j<#seg and seg[j].s+seg[j].d<=s do j+=1 end
        local f=(s-seg[j].s)/seg[j].d
        out[i+1]={x=pts[j].x+(pts[j+1].x-pts[j].x)*f,z=pts[j].z+(pts[j+1].z-pts[j].z)*f}
    end
    for i,p in ipairs(out) do
        local q=out[i%count+1]
        p.yaw=math.atan2(q.x-p.x,-(q.z-p.z))
    end
    for i,p in ipairs(out) do
        local q=out[(i+1)%count+1]
        local bend=math.abs((q.yaw-p.yaw+pi)%(2*pi)-pi)/(step*2)
        p.top=bend>.002 and math.min(300,math.sqrt(118/bend)) or 300
    end
    for _=1,2 do for i=count,1,-1 do local q=out[i%count+1] out[i].top=math.min(out[i].top,math.sqrt(q.top^2+2*62*step)) end end
    t.path={pts=out,len=len,step=step,count=count}
    return t.path
end
function Life.at(path,s)
    s=s%path.len
    local k=s/path.step
    local i=math.floor(k)%path.count
    local p,q=path.pts[i+1],path.pts[(i+1)%path.count+1]
    local f=k-math.floor(k)
    local turn=(q.yaw-p.yaw+pi)%(2*pi)-pi
    return p.x+(q.x-p.x)*f,p.z+(q.z-p.z)*f,p.yaw+turn*f,p.top+(q.top-p.top)*f
end
-- What the fence pays for a car in one piece with new plates.
function Life.value(m)
    if m.fence then return m.fence end
    if (m.price or 0)<=0 then return 2600 end
    return math.clamp(math.floor(m.price*.11/100+.5)*100,3000,26000)
end
local KIND={ -- icon, colour, group
    food={"🍽",0xFFD479,"ГОРОД"},
    airport={"✈",0x6CE1E6,"ГОРОД"},park={"🎡",0xFF7FB0,"ГОРОД"},heli={"🚁",0x9FE0FF,"ГОРОД"},
    black={"◆",0xC9A2FF,"УГОН"},home={"🏠",0x7CF0A8,"ДОМА"},dealer={"🚗",0xFFD696,"ГОРОД"},arms={"🔫",0xFF956F,"ГОРОД"},style={"👕",0xC6A7FE,"ГОРОД"},bank={"🏦",0xFFD476,"ГОРОД"},store={"🛒",0x79DDA9,"МАГАЗИНЫ"},
    shop={"🔧",0x6FD0FF,"УГОН"},fence={"⚓",0xFF7D6B,"УГОН"},race={"🏁",0xFFFFFF,"АКТИВНОСТИ"},radar={"📷",0xFFE46B,"АКТИВНОСТИ"},drift={"🌀",0xD59BFF,"АКТИВНОСТИ"},
    burgle={"🎭",0xFFA24A,"УГОН"},cargo={"🚚",0xFFA24A,"УГОН"},jump={"🪂",0x7FE3FF,"АКТИВНОСТИ"},fish={"🎣",0x8FD0FF,"АКТИВНОСТИ"},taxi={"🚕",0xFFD476,"ПОДРАБОТКИ"},parcel={"📦",0x80DFD5,"ПОДРАБОТКИ"},
}
Life.KIND=KIND
-- R129 (the owner: fewer things, clearer): fares, parcels and fishing are closed: no sign, no prompt, no task. The code stays; empty this table and they are back
Life.CLOSED={taxi=true,parcel=true,fish=true}
function Life.spots(R)
    if Life.list then return Life.list end
    local list={}
    local X=R.origin
    local function add(id,kind,name,desc,p,more)
        local s=more or {}
        s.id,s.kind,s.name,s.desc,s.p=id,kind,name,desc,p
        s.icon,s.color,s.group=KIND[kind][1],KIND[kind][2],KIND[kind][3]
        list[#list+1]=s
    end
    for _,f in ipairs(R.flats) do
        add("home_"..f.id,"home",f.title,f.desc or "Квартира с видом и подземным паркингом. Пешком — в парадную, на машине — к воротам P рядом",f.door*V(0,0,-6),{flat=f,price=f.price})
    end
    for _,poi in ipairs(R.points) do
        if poi.icon=="О" then add("arms","arms","LIBERTY ARMS","Оружие и броня. Вход пешком",poi.p+V(0,0,-6))
        elseif poi.icon=="Т" and poi.name:find("PALISADE",1,true) then add("style","style","PALISADE","Уличная одежда, кепки, очки. Вход пешком",poi.p+V(0,0,-6))
        elseif poi.icon=="Б" then add("bank","bank","TIDE BANK","Дело для двоих. Начните у Тени на чёрном рынке",poi.p) end
    end
    add("aurora","food","AURORA","Ресторан в башне: столики у окна, аквариум, рояль. Место, где собираются. Вход пешком",R.aurora.door*V(0,0,-6))
    for _,site in ipairs(R.boutiques) do add("boutique_"..site.boutique,"style",site.name,site.boutique=="relic" and "Готика, кожа и серебро. Вход пешком" or site.boutique=="crowe" and "Костюмы, смокинги, шляпы. Как у боссов. Вход пешком" or "Часы: от стальных до золотых. Вход пешком",site.frame*V(0,0,-6)) end
    for _,d in ipairs(R.dealers) do local g=R.greens[d.lot] add("dealer_"..d.id,"dealer",d.name,d.desc,V(X+g[1]+34,0,(g[2]+g[4])/2),{dealer=d}) end
    for _,site in ipairs(R.stores) do add("store"..site.id,"store",site.name,(site.kind=="credit" or site.kind=="trust") and (site.kind=="trust" and "Крупный банк: четыре охранника" or "Небольшой банк: двое охранников") or site.label..". Касса, перекус",site.frame*V(0,0,-6),{shop=site.kind}) end
    for i,s in ipairs(require(script.Parent:WaitForChild("Cargo")).SITES) do local g=R.greens[s.lot] add("cargo"..i,"cargo",s.name,"Здесь стоят фуры NIGHT OWL. Вскройте замок, вынесите ящики в багажник и везите скупщику",V(X+(g[1]+g[3])/2,0,(g[2]+g[4])/2),{cargo=i}) end
    for i in pairs(R.fuel) do local g=R.greens[i] add("gas"..i,"store","GASLIGHT","Заправка: девяносто третий прибавляет тяги на пять минут. Заезжайте под навес",V(X+(g[1]+g[3])/2,0,(g[2]+g[4])/2),{shop="fuel"}) end
    local function wall(x,z,turn) return C(X+x,0,z)*A(0,turn*pi/2,0) end
    for i,w in ipairs({{-1983.2,1510,1,"VINNY’S GARAGE"},{1813.2,2250,-1,"ROCCO & SONS"},{-1351.2,2870,1,"DOUBLE L MOTORS"}}) do
        local f=wall(w[1],w[2],w[3])
        add("shop"..i,"shop",w[4],"Мастерская: новые номера за $"..Life.PLATES.." на угнанную машину. Заезжайте на машине",(f*C(0,0,-6)).Position,{front=f})
    end
    add("black","black","ЧЁРНЫЙ РЫНОК","Тень и его фургон. Снаряжение и дело: TIDE BANK вдвоём",V(X-1980,0,3890))
    add("luna","park","REDWATER","Кирпичный район у воды: эстакада с поездом, ROYALE, доки. По 42-й улице на запад",V(X-3200,0,1850))
    add("court","park","БАСКЕТБОЛ","Площадка под эстакадой: 30 секунд, кольцо и деньги за очки",V(X-3594,0,1440)) add("hop","park","ЛОУРАЙДЕР-ПАРТИ","Прыгайте подвеской в REDWATER рядом с друзьями: платят каждые десять секунд",V(X-3428,0,1475)) add("el","park","ПОЕЗД НАД УЛИЦЕЙ","Станция VERNON ST: садитесь бесплатно и смотрите на район сверху",V(X-3720,0,1452))
    add("coral","park","CORAL BAY","Пляжный район: отели, бар, клады в песке. Через Ист-Ривер по OCEAN DRIVE",V(X+3560,0,893))
    add("arena","park","СТАНТ-АРЕНА","Трамплины и горящее кольцо: $250 за пролёт",V(X-3960,0,2090))
    add("strip","park","ДРАГ 402 МЕТРА","Пять соперников по очереди: от $1,200 до $14,000. Встаньте на линию старта",V(X-4440,0,2975))
    add("liberty","airport","Аэропорт","LIBERTY FIELD  ·  Высадка у терминала",V(X+5600,0,2588))
    add("jetline","airport","JETLINE","Частные джеты, чартерные рейсы и билеты на остров CAYO SOLARA. Вход пешком",V(X+6560,0,2400))
    add("solara","airport","CAYO SOLARA","Остров в открытом море: пляж, бунгало, бар, свой аэропорт. На джете, по билету JETLINE или на вертолёте",V(X+25040,0,1630)) add("solarabar","park","БАР НА ПЛЯЖЕ","CAYO SOLARA: кокосовый сок и шезлонги у воды",V(X+25118,0,1962)) add("solaraski","park","ПИРС SOLARA","Водный мотоцикл у конца пирса",V(X+25330,0,2355))
    add("highway","park","HARBOR EXPRESSWAY","Восемь полос по морю вокруг всего острова. Въезды: BATTERY PARK, REDWATER, RIVERDALE, RIVER ROAD, THE HAMPTONS, QUEENS и аэропорт",V(X+170,0,4992))
    add("skyline","heli","SKYLINE HELI","Салон вертолётов в аэропорту. Вход пешком",V(X+6415,0,3075))
    add("fence1","fence","ПОРТ • ПИРС 36","Скупка угнанных машин. Без розыска и лучше с новыми номерами",V(X+3010,0,1990),{pier=true})
    -- R115: the houses that can be burgled; far away one sign stands for all of them
    if R.hills then add("house0","burgle","MAPLE HILLS: ДОМА ДЛЯ ОГРАБЛЕНИЯ","Пригород на севере. Приблизьте карту: у каждого дома свой знак. Зелёная маска: никого нет, оранжевая: спят, мешок: наводка, замок: под охраной",V(X+20,0,-1985),{hub=true})
        for _,h in ipairs(R.hills.HOUSES) do add("house"..h.id,"burgle","ДОМ "..(h.id*2+(h.row%2==0 and 1 or 0)),"Вскрыть замок, найти пульт у двери, унести четыре вещи и сейф. Продать скупщику",(C(X+h.x,0,h.z)*A(0,h.yaw,0)*C(0,0,24)).Position,{house=h.id}) end
        for _,h in ipairs(require(script.Parent:WaitForChild("Stoops")).list(R)) do add("house"..h.id,"burgle",h.title,h.west and "UPPER WEST SIDE: два этажа, восемь вещей. Можно через дверь, а можно с крыши через люк, мимо сигнализации" or "UPPER EAST SIDE: самые дорогие вещи в городе. Вокруг квартала ходит охрана: ждите, пока она отвернётся",(C(X+h.x,0,h.z)*A(0,h.yaw,0)*C(5.4,0,24)).Position,{house=h.id}) end
        do local h=require(script.Parent:WaitForChild("Stoops")).list(R) local q for _,e in ipairs(h) do if e.west and e.street==-698 and e.turn==0 and not q then q=e end end if q then add("pigeon","park","PIGEON POST: КРЫШИ","Письма между голубятнями по тросам, на время. Каждое следующее подряд дороже. Лестница на крышу сбоку дома",(C(X+q.x,0,q.z)*A(0,q.yaw,0)*C(53,0,14)).Position) end end end
    local yard=wall(836.8,1572,1)
    add("fence2","fence","АВТОРАЗБОР МЭДИСОН","Скупка угнанных машин. Без розыска и лучше с новыми номерами",(yard*C(0,0,-6)).Position,{front=yard})
    for i,t in ipairs(Life.tracks) do
        local path=Life.path(R,t)
        local x,z,yaw=Life.at(path,18)
        add("race"..i,"race","ГОНКА: "..t.name,string.format("%s, трое соперников, %.1f км. Взнос $%d",t.laps>1 and t.laps.." круга" or "1 круг",t.length*t.laps*.00028,Life.ENTRY),
            V(x+math.cos(yaw)*20.8,0,z+math.sin(yaw)*20.8),{track=i,yaw=yaw})
    end
    for i,r in ipairs({{-640,3300,"ШЕСТАЯ АВЕНЮ"},{170,900,"ПЯТАЯ АВЕНЮ"},{810,2350,"МЭДИСОН"},{1200,3700,"ПАРК-АВЕНЮ"},{1840,3500,"ТРЕТЬЯ АВЕНЮ"},{-2010,2350,"ВЕСТ-САЙД"},{-1380,3650,"БРОДВЕЙ"},{600,4250,"34-я УЛИЦА",true}}) do
        add("radar"..i,"radar","РАДАР: "..r[3],"Пролетите мимо камеры как можно быстрее: "..table.concat(Life.SPEED," / ").." км/ч",V(X+r[1],0,r[2]),{cross=r[4]})
    end
    for i,r in ipairs({{170,1850,"ПЯТАЯ И 42-я"},{-1380,2600,"БРОДВЕЙ"},{1200,1100,"ПАРК-АВЕНЮ"},{-2010,2600,"ВЕСТ-САЙД"}}) do
        add("drift"..i,"drift","ДРИФТ: "..r[3],"Ручник и занос на перекрёстке: "..table.concat(Life.DRIFT," / ").." очков за один занос",V(X+r[1],0,r[2]),{radius=125})
    end
    for i,j in ipairs({
        {"CENTRAL PARK TOWER",C(X-952,0,188.2),C(X-985,860,166),V(X-985,0,-560),"Высота 240 м. Цель — круг в Центральном парке"},
        {"EMPIRE STATE",C(X-38,0,3918.8),C(X-71,520,3896),V(X+19,0,4380),"Высота 145 м. Цель — двор за 34-й улицей"},
    }) do
        add("jump"..i,"jump","ПРЫЖОК: "..j[1],j[5],j[2]*V(0,0,-6),{door=j[2],platform=j[3],target=j[4]})
    end
    for i,r in ipairs(R.piers) do
        if i==2 or i==5 then
            local x=X+2936+r[2]-7
            add("fish"..i,"fish","РЫБАЛКА: ПИРС "..r[4],"Забросьте удочку и ждите поклёвки. Улов продаётся сразу",V(x,0,r[1]),{rail=X+2936+r[2]})
        end
    end
    -- R64: short curbside rides on existing avenues, away from junctions. No extra rigs or fixtures.
    for i,t in ipairs({{-640,1450,"ТАЙМС-СКВЕР"},{170,735,"РОКФЕЛЛЕР-ЦЕНТР"},{810,2210,"МЭДИСОН"},{1200,2990,"ПАРК-АВЕНЮ"},{1840,1490,"ИСТ-САЙД"},{-2010,2950,"ВЕСТ-САЙД"},{-1380,2220,"БРОДВЕЙ"},{170,3850,"ЭМПАЙР-СТЕЙТ"}}) do
        local e,d,u=R.near(X+t[1],t[2])
        if e and e.k==4 and d<1 and u>100 and e.len-u>100 then
            local at=V(e.a.x+e.dx*u,0,e.a.z+e.dz*u)
            local side=V(-e.dz,0,e.dx)
            add("taxi"..i,"taxi",t[3],"Частный извоз — короткие поездки по городу. Остановитесь у тротуара, чтобы выбрать заказ.",at+side*(e.curb-5),{curb=at+side*(e.curb+5),axis=V(e.dx,0,e.dz)})
        end
    end
    -- Local delivery orders belong to the eight existing storefronts. Their curb pickup is
    -- on the shop's side of the road, not at an invented warehouse or inside a building.
    for _,site in ipairs(R.stores) do
        local front=site.frame.Position local toward=site.frame.LookVector
        local e,d,u=R.near(front.X+toward.X*28,front.Z+toward.Z*28)
        if e and e.k==4 and d<4 then
            local at=V(e.a.x+e.dx*u,0,e.a.z+e.dz*u)
            local side=V(-e.dz,0,e.dx) if (front-at):Dot(side)<0 then side=-side end
            -- Keep the loading bay a short walk from the shop and separate from map icons,
            -- taxi queues and the crossing itself. This runs once, not in the frame loop.
            for _,offset in ipairs({105,-105,145,-145,185,-185,225,-225}) do
                local a=u+offset
                if a<90 or e.len-a<90 then continue end
                local center=V(e.a.x+e.dx*a,0,e.a.z+e.dz*a)
                local safe=true
                for _,road in ipairs(R.links) do
                    if math.abs(road.dx*e.dx+road.dz*e.dz)<.5 then
                        local x,z=center.X-road.a.x,center.Z-road.a.z
                        local along=math.clamp(x*road.dx+z*road.dz,0,road.len)
                        if (x-along*road.dx)^2+(z-along*road.dz)^2<90^2 then safe=false break end
                    end
                end
                if not safe then continue end
                local p=center+side*(e.curb-5)
                for _,q in ipairs(list) do if (p-q.p).Magnitude<90 then safe=false break end end
                if safe then
                    add("parcel"..site.id,"parcel",site.name,"Доставьте заказ к другому магазину. Фиксированная оплата; бонус за спокойную езду. Без таймера.",p)
                    break
                end
            end
        end
    end
    Life.curbs={} for _,s in ipairs(list) do if s.kind=="taxi" or s.kind=="parcel" then Life.curbs[#Life.curbs+1]=s.p end end -- the golden case is laid down at one of these
    for i=#list,1,-1 do if Life.CLOSED[list[i].kind] then table.remove(list,i) end end
    Life.list=list
    return list
end
-- ===================================================================== client
function Life.client(c)
    local G,R,ui,player,input,street,Motors,flow,mix=c.G,c.R,c.ui,c.player,c.input,c.street,c.Motors,c.flow,c.mix
    local net=c.net
    local spots=Life.spots(R)
    local byId={} for _,s in ipairs(spots) do byId[s.id]=s end
    local L={nav=nil,hot=nil,mapFilter="all",saved={radar={},drift={},race={},jump={}}}
    local function rgb(h) return G.color(h) end
    local function cash(n) return "$"..tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    local function owned(id)
        local s=player:GetAttribute("Owned") or ""
        return string.find(s,'"'..id..'"',1,true)~=nil
    end
    local function tell(text,sec) L.say(text,sec or 3) end
    -- ---------- interface ----------
    local gui=Instance.new("ScreenGui")
    gui.Name="NYDLife" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=40 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    gui.Parent=player:WaitForChild("PlayerGui")
    local base=Instance.new("Frame") base.BackgroundTransparency=1 base.Size=UDim2.fromScale(1,1) base.Parent=gui
    local scale=Instance.new("UIScale") scale.Parent=base
    local W,H=1280,720
    local ink,panel,line,paper,dim=0x0C1118,0x18202B,0x2B3645,0xF4F8FC,0x9DB0C2
    local function box(parent,x,y,w,h,color,alpha,round,class)
        local f=Instance.new(class or "Frame")
        f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h)
        f.BackgroundColor3=rgb(color or ink) f.BackgroundTransparency=alpha or 0
        if round then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,round) u.Parent=f end
        f.Parent=parent
        return f
    end
    local function text(parent,x,y,w,h,msg,size,color,align,font,class)
        local t=box(parent,x,y,w,h,ink,1,nil,class or "TextLabel")
        t.Font=font or Enum.Font.GothamBold t.Text=msg t.TextSize=size or 15 t.TextColor3=rgb(color or paper)
        t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd
        return t
    end
    local mid=Enum.TextXAlignment.Center
    local function button(parent,x,y,w,h,msg,size,bg,fg,act)
        local b=text(parent,x,y,w,h,msg,size,fg or paper,mid,Enum.Font.GothamBlack,"TextButton")
        b.BackgroundColor3=rgb(bg or panel) b.BackgroundTransparency=.04 b.AutoButtonColor=true b.Selectable=false
        local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,12) u.Parent=b
        b.Activated:Connect(function() act(b) end)
        return b
    end
    -- line that tells where to go
    local chip=box(base,0,12,360,44,ink,.2,14)
    local chipText=text(chip,14,0,300,44,"",16,paper)
    local chipOff=button(chip,322,6,32,32,"×",22,line,dim,function()
        if L.job then L.cancelJob() else L.go(nil) end
    end)
    chip.Name="NavigationChip" chipText.Name="NavigationText" chipOff.Name="NavigationCancel"
    chip.Visible=false
    -- one big action button for places one drives or walks up to
    local act=button(base,0,0,430,62,"",19,0xFFB03A,0x14181F,function() if L.action then L.action() end end)
    local act2=button(base,0,0,430,44,"",15,panel,paper,function() if L.action2 then L.action2() end end)
    act.Name="PlaceAction" act2.Name="PlaceSecondary"
    act.Visible=false act2.Visible=false
    local count=text(base,0,0,600,120,"",92,paper,mid,Enum.Font.GothamBlack) count.TextStrokeTransparency=.4 count.Visible=false
    -- stolen car
    local hotBox=box(base,0,0,248,128,0x1A1013,.1,14)
    local edge=box(hotBox,0,10,5,108,0xFF5247,0,3)
    text(hotBox,16,7,190,20,"МАШИНА В УГОНЕ",14,0xFF7D6B,nil,Enum.Font.GothamBlack)
    button(hotBox,212,7,28,24,"?",14,line,paper,function() L.rules() end)
    local hotName=text(hotBox,16,28,226,20,"",14,paper)
    local hotSteps={} for i=1,3 do hotSteps[i]=text(hotBox,16,29+i*19,226,18,"",13,dim) end
    local hotPay=text(hotBox,16,106,226,18,"",13,0xFFD98A,nil,Enum.Font.GothamBlack)
    hotBox.Visible=false
    local toast=box(base,0,0,560,58,ink,.12,16) toast.Visible=false
    local toastText=text(toast,10,0,540,58,"",19,paper,mid,Enum.Font.GothamBlack) toastText.TextWrapped=true
    local toastEnd=0
    local words=game:GetService("TextService")
    function L.say(msg,sec) -- R80: as high as its text needs
        toastText.Text=msg toast.Visible=true toastEnd=os.clock()+(sec or 3)
        local h=math.max(58,math.ceil(words:GetTextSize(msg,19,toastText.Font,Vector2.new(536,400)).Y)+22)
        toast.Size=UDim2.fromOffset(560,h) toastText.Size=UDim2.fromOffset(540,h)
    end
    -- ---------- big map ----------
    local map
    local function open() return map~=nil end
    local function trace(x,z,tx,tz) -- the way along the streets, for the line on the map
        local a,b=x-R.origin>14000,tx-R.origin>14000 -- R174: to the far island: by road to the jets, then over the water (dots)
        if a or b then if a then return {{x,z},{tx,tz},tail=true} end local w=L.trace(x,z,R.origin+6560,2330) w=table.clone(w) w[#w+1]={tx,tz} w.tail=true return w end
        if street.way then local ok,w=pcall(street.way,x,z,tx,tz) if ok and w then return w end end
        local pts={{x,z}}
        for _=1,8 do
            if (tx-x)^2+(tz-z)^2<130^2 then break end
            local nx,nz=street.waypoint(x,z,tx,tz)
            if (nx-x)^2+(nz-z)^2<20^2 then break end
            x,z=nx,nz pts[#pts+1]={x,z}
        end
        pts[#pts+1]={tx,tz}
        return pts
    end
    L.trace=trace
    local function where()
        if player:GetAttribute("OnFoot") then
            local _,r=c.character() if r then return r.Position.X,r.Position.Z,math.atan2(r.CFrame.LookVector.X,-r.CFrame.LookVector.Z),r.Position.Y end
        end
        local v=c.state()
        return v.x,v.z,v.yaw,v.y
    end
    local function starsOf(s)
        local t=L.saved[s.kind]
        if not t then return "" end
        local n=t[s.id] or 0
        return string.rep("★",n)..string.rep("☆",3-n)
    end
    L.isOpen=open
    local Atlas=require(script.Parent:WaitForChild("Atlas"))
    local function nothing() end L.pick=nothing
    function L.close() if map then local m=map map=nil m.close() L.pick=nothing street.menu=false end end
    -- Apartment and parking scenes are built away from the city: on the map one stands at the door of that building.
    local roomKey,roomGate
    local function mapWhere()
        local id=player:GetAttribute("InParking") or player:GetAttribute("InApartment")
        if id~=roomKey or id and not roomGate and G.estate then
            roomKey,roomGate=id,nil
            for _,g in ipairs(G.estate and G.estate.gates or {}) do if g.f.id==id then roomGate=g break end end
        end
        if roomGate then return roomGate.p.X,roomGate.p.Z,roomGate.yaw,true end
        local x,z,yaw=where() return x,z,yaw,false
    end
    -- other players, one's own car while on foot, the cash truck, the police
    -- R146: where everybody is, for both maps: friends green, one's own gang in its colour, officers blue, the wanted red, others white
    local folk,folkAt,pals={},-1,{}
    function G.folk()
        local now=os.clock() if now-folkAt<.1 then return folk end folkAt=now table.clear(folk)
        for _,p in ipairs(game:GetService("Players"):GetPlayers()) do
            if p~=player and not p:GetAttribute("InParking") then
                local uid=p.UserId local a=flow.remote and flow.remote[uid] local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                local at=p:GetAttribute("OnFoot") and r and r.Position or a and a.x and a.obj and V(a.x,0,a.z) or p:GetAttribute("CarPos") or r and r.Position
                if typeof(at)=="Vector3" then
                    if pals[uid]==nil then pals[uid]=false task.spawn(function() local ok,yes=pcall(function() return player:IsFriendsWithAsync(uid) end) if not ok then ok,yes=pcall(function() return player:IsFriendsWith(uid) end) end pals[uid]=ok and yes==true end) end
                    local gang=player:GetAttribute("Gang") local mate=gang~=nil and p:GetAttribute("Gang")==gang local stars=p:GetAttribute("Wanted") or 0
                    folk[#folk+1]={uid=uid,p=p,name=p.DisplayName,x=at.X,z=at.Z,stars=stars,near=mate or pals[uid] or G.fight and G.fight.foe()==uid,mate=mate,pal=pals[uid],
                        color=mate and G.gangs and G.gangs.color(p:GetAttribute("GangC")) or G.fight and G.fight.foe()==uid and 0xFF3A2C or pals[uid] and 0x7CF0A8 or p:GetAttribute("Swat") and 0x4C8DFF or stars>0 and 0xFF6A4C or 0xF1F5FB}
                end
            end
        end
        table.sort(folk,function(a,b) return (a.near and 1 or 0)>(b.near and 1 or 0) end) return folk
    end
    local seen={}
    local function others()
        table.clear(seen)
        for _,p in ipairs(G.folk()) do seen[#seen+1]={key="p"..p.uid,icon="friend",color=p.color,name=p.name..(p.stars>0 and "  "..string.rep("★",p.stars) or ""),x=p.x,z=p.z} end
        if player:GetAttribute("OnFoot") and not player:GetAttribute("NoCar") then local v=c.state() if v and v.x then seen[#seen+1]={key="car",icon="mycar",color=0xFFFFFF,x=v.x,z=v.z} end end
        local cash_=G.convoy and G.convoy.pin if cash_ and cash_.p.Y> -100 then seen[#seen+1]={key="cash",icon="cash",color=0x9BE36C,x=cash_.p.X,z=cash_.p.Z} end
        if G.port then G.port.pins(seen) end if G.scrap then G.scrap.pins(seen) end if G.spray then G.spray.pins(seen) end if G.museum then G.museum.pins(seen) end if G.fort then G.fort.pins(seen) end if G.caper then G.caper.pins(seen) end if G.hamptons then G.hamptons.pins(seen) end if G.gangs then G.gangs.pins(seen) end if G.swat then G.swat.pins(seen) end if G.jail then G.jail.pins(seen) end if G.gold then G.gold.pins(seen) end if G.coral then G.coral.pins(seen) end if G.fight then G.fight.pins(seen) end if G.party then G.party.pins(seen) end if G.plates then G.plates.pins(seen) end if G.hills then G.hills.pins(seen) end if G.burglar then G.burglar.pins(seen) end
        for i,k in ipairs(street.cops or {}) do if not k.dead and k.v then seen[#seen+1]={key="cop"..i,icon="police",color=0x6FA8FF,x=k.v.x,z=k.v.z} end end
        return seen
    end
    function L.open()
        if map then L.close() return end
        local _,_,_,garage,visiting=c.state()
        if garage or visiting or player:GetAttribute("InStore") then return end
        if street.on then street.menu=true street.clearInput() end
        map=Atlas.open({G=G,R=R,L=L,Radar=Radar,box=box,text=text,button=button,base=base,W=W,H=H,scale=scale,spots=spots,byId=byId,player=player,street=street,input=input,
            starsOf=starsOf,owned=owned,cash=cash,mapWhere=mapWhere,trace=trace,others=others,
            orders=function() local t={} for _,i in ipairs(L.orders()) do t[#t+1]=(Motors[i].title or "").." "..(Motors[i].series or "") end return t end})
    end
    function L.filterMap(key) if map then map.filter(key) end end
    L.byId=byId
    function L.mapObject() return map end
    function L.orders()
        local out={}
        for n in string.gmatch(workspace:GetAttribute("NYDOrders") or "","%d+") do local i=tonumber(n) if Motors[i] then out[#out+1]=i end end
        return out
    end
    -- ---------- the way to a chosen place ----------
    function L.go(s,manual)
        if L.job and L.job.phase=="ride" and L.jobNav and s~=L.jobNav then
            if manual then L.say("СНАЧАЛА ЗАВЕРШИТЕ ИЛИ ОТМЕНИТЕ ПОЕЗДКУ  ×",3) end
            return
        end
        L.nav=s L.manual=s and manual or nil
        if G.prompts then G.prompts.target(s and s.p,s and rgb((s.kind=="home" or s.kind=="guest") and 0xBFE8CC or s.kind=="fence" and 0xFFB4A4 or s.kind=="shop" and 0xB6DFF5 or 0xFFD79A)) end
        if not s then chip.Visible=false end
    end
    function L.black() L.go(byId.black,true) L.say("ЧЁРНЫЙ РЫНОК ОТМЕЧЕН НА КАРТЕ",3) end -- R85
    -- The order belongs to the server; navigation and the one already existing pedestrian are presentation only.
    function L.cancelJob()
        if L.job then net:FireServer(L.job.kind.."Cancel",L.job.id) end
    end
    function L.jobRoute()
        local j=L.job
        return j and byId[j.phase=="offer" and j.pick or j.drop]
    end
    function L.jobHint(at)
        if L.job then return L.jobRoute() end
        local x,z=where() local best,bd
        -- The phone can choose the nearest real stop from an apartment's public entry, not its off-map interior.
        if typeof(at)=="Vector3" then x,z=at.X,at.Z end
        for _,s in ipairs(spots) do if s.kind=="taxi" or s.kind=="parcel" or Life.CLOSED.taxi and s.kind=="race" then
            local d=(s.p.X-x)^2+(s.p.Z-z)^2
            if not bd or d<bd then best,bd=s,d end
        end end
        return best
    end
    local function taxiDoor(v,stop)
        local right=V(math.cos(v.yaw),0,math.sin(v.yaw))
        local a=V(v.x,.32,v.z)+right*3 local b=V(v.x,.32,v.z)-right*3
        local side=(a-stop.curb).Magnitude<(b-stop.curb).Magnitude and "R" or "L"
        local door=side=="R" and a or b
        local cabin=V(v.x,-.55,v.z)+right*(side=="R" and 1 or -1)
        return door,side,cabin
    end
    local function stopVisual(key)
        local ticket=L[key] L[key]=nil
        if ticket and G.taxiCancel then G.taxiCancel(ticket) end
    end
    local function jobUpdate(j,message,paid)
        local old=L.job
        if old and j and old.id~=j.id then
            stopVisual("jobTicket") L.job=nil
            if L.nav==L.jobNav then L.go(L.jobPrevious,L.jobManual) end
            L.jobNav,L.jobPrevious,L.jobManual=nil,nil,nil old=nil
        end
        if old and not j then
            L.job=nil
            local ticket=L.jobTicket local stop=byId[old.drop]
            local v,_,_,garage,visiting=c.state()
            if paid and old.kind=="taxi" and stop and ticket and G.taxiExit and not garage and not visiting and not street.on
                and math.abs(v.speed)<12 and (V(v.x,0,v.z)-stop.p).Magnitude<25 then
                local door,side,cabin=taxiDoor(v,stop)
                if G.taxiExit(ticket,door,stop.curb+V(0,.32,0),c.taxiDoor and function() c.taxiDoor(side) end,cabin) then
                    L.jobExit=ticket L.jobTicket=nil
                end
            end
            stopVisual("jobTicket")
            if L.nav==L.jobNav then L.go(L.jobPrevious,L.jobManual) end
            L.jobNav,L.jobPrevious,L.jobManual=nil,nil,nil
        end
        if j and j.phase=="ride" and (not old or old.phase~="ride") then
            L.jobPrevious,L.jobManual=L.nav,L.manual
            L.jobNav=byId[j.drop] L.go(L.jobNav,false)
            local stop=byId[j.pick]
            local v=c.state()
            if j.kind=="taxi" and stop and G.taxiReserve and G.taxiBoard and (V(v.x,0,v.z)-stop.p).Magnitude<19 then
                local door,side,cabin=taxiDoor(v,stop)
                L.jobTicket=G.taxiReserve(stop.curb+V(0,.32,0),door,stop.axis,0,true)
                if L.jobTicket then G.taxiBoard(L.jobTicket,door,c.taxiDoor and function() c.taxiDoor(side) end,cabin) end
            end
        end
        L.job=j
        if message then L.say(message..(paid and "   +"..cash(paid) or ""),4) if paid then mix:chime() end end
    end
    local function nearest(kind)
        local x,z=where() local best,bd
        for _,s in ipairs(spots) do if s.kind==kind then local d=(s.p.X-x)^2+(s.p.Z-z)^2 if not bd or d<bd then best,bd=s,d end end end
        return best
    end
    -- ---------- stolen car ----------
    function L.rules()
        if L.sheet then L.sheet:Destroy() L.sheet=nil return end
        local w,h=math.min(560,W-30),386
        local f=box(base,(W-w)/2,(H-h)/2,w,h,ink,.03,20) f.Active=true f.ZIndex=8 L.sheet=f
        text(f,26,18,w-60,30,"ЭТА МАШИНА В УГОНЕ",23,0xFF7D6B,nil,Enum.Font.GothamBlack)
        local lines={
            "1.  Хозяин уже звонит в полицию: сначала оторвитесь от погони.",
            "2.  Пока номера старые, патрули могут узнать машину.",
            "3.  В мастерской 🔧 поставят новые номера за $"..Life.PLATES..".",
            "4.  Сдайте машину скупщику ⚓. С розыском он не примет, со старыми номерами даст половину.",
            "5.  Мятая машина стоит дешевле. Одинаковые машины подряд — тоже.",
            "6.  Заказ скупщика (он на карте) дороже на 60%.",
            "7.  Оставить её себе нельзя: свои машины покупают в автосалонах и ставят в паркинг дома.",
        }
        local t=text(f,26,58,w-52,250,table.concat(lines,"\n"),15,paper,nil,Enum.Font.GothamMedium)
        t.TextWrapped=true t.TextYAlignment=Enum.TextYAlignment.Top t.LineHeight=1.22 t.TextTruncate=Enum.TextTruncate.None
        button(f,26,h-66,w-52,48,"ПОНЯТНО",17,0xFFB03A,0x14181F,function() L.rules() end)
    end
    local function hotPanel()
        local h=L.hot
        local v,spec,index,garage=c.state()
        hotBox.Visible=h~=nil and not (G.guideOn and W>H and H<500) and not garage and not L.race and not open() and not player:GetAttribute("InApartment") and not player:GetAttribute("InStore") -- R96: not in the living room
        if not h then G.hotLow=nil return end
        -- on foot the round map is not scaled: keep clear of it on small screens
        if W>H then -- R96: where there is room (a tablet) it stands under the money; beside the map it covered the messages in the middle
            local low=H>=800 and not street.on
            hotBox.Position=low and UDim2.fromOffset(24,L.hotY or 318) or UDim2.fromOffset(street.on and math.max(204,146/scale.Scale) or 204,92)
            G.hotLow=low
        else G.hotLow=nil end
        local m=Motors[h.i]
        local star=player:GetAttribute("Wanted") or 0
        hotName.Text=(m.title or m.name).." "..(m.series or "").."   •   "..h.plate
        local step=star>0 and 1 or not h.clean and 2 or 3
        for i,s in ipairs({star>0 and "ОТОРВИТЕСЬ ОТ ПОЛИЦИИ" or "ПОГОНИ НЕТ",h.clean and "НОМЕРА НОВЫЕ" or "СМЕНИТЕ НОМЕРА  🔧","СДАЙТЕ СКУПЩИКУ  ⚓"}) do
            local done=i==1 and star==0 or i==2 and h.clean
            hotSteps[i].Text=(done and "✓  " or i==step and "►  " or "     ")..s
            hotSteps[i].TextColor3=rgb(done and 0x7CF0A8 or i==step and paper or dim)
        end
        hotPay.Text="ДАДУТ СЕЙЧАС  "..cash(h.price)..(h.order and "   ЗАКАЗ!" or "")
        if not L.manual and not L.race then
            local want=star==0 and (h.clean and nearest("fence") or nearest("shop")) or nil
            if want~=L.nav then L.go(want) end
        end
    end
    -- ---------- races ----------
    local function raceEnd(quiet)
        local r=L.race
        if not r then return end
        L.race=nil G.hold=nil count.Visible=false
        flow:ungrid()
        if not quiet then flow.protect=flow.time+1.2 end
    end
    local function raceBegin(id)
        if L.hunt then return end
        local s=byId[id]
        local t=Life.tracks[s.track]
        local path=Life.path(R,t)
        local gates={}
        local total=path.len*t.laps+30
        local n=math.max(6,math.floor(total/235))
        for i=1,n do local x,z,yaw=Life.at(path,total*i/n) local _,up=R.land.road(x-R.origin,z) gates[i]={x=x,y=up or 0,z=z,yaw=yaw} end
        local x,z,yaw=Life.at(path,0)
        local start={x=x-math.cos(yaw)*12,y=0,z=z-math.sin(yaw)*12,yaw=yaw}
        c.begin(start,gates)
        L.go(nil)
        local rivals={}
        local r={id=id,t=t,path=path,total=total,rivals=rivals,s=0,last=0,go=false,finished=0,at=os.clock()}
        L.race=r
        -- R55: how they drive is in module Rivals; the class of the player's car and his last results set their level
        local _,mine=c.state()
        local field=c.rivals.field({path=path,total=total,level=t.level,trim=t.trim,spec=mine,form=L.saved.form and L.saved.form.n or 0,at=Life.at,lane=c.lane})
        r.field=field
        for i,kit in ipairs(t.cars) do
            local who=field.cars[i]
            local a a=flow:grid(path,kit,({{27,-6},{12,6},{42,6}})[i],({0xD41F42,0xDBE4E6,0x1265E0})[i],function(a)
                if not r.go then return 0 end
                return field.think(who,a,os.clock()-r.at,flow.cars)
            end)
            a.onHit=function() field.hit(who,os.clock()-r.at) end
            rivals[i]=a
        end
        G.hold=true
        task.spawn(function()
            task.wait(1.1)
            for k=3,1,-1 do
                if L.race~=r then return end
                count.Text=tostring(k) count.Visible=true mix:chime() task.wait(.85)
            end
            if L.race~=r then return end
            count.Text="ПОЕХАЛИ!" r.go=true r.at=os.clock() G.hold=nil task.wait(.8) count.Visible=false
        end)
    end
    -- R145: a hunt. Somebody runs from the player along the line of a course; he is stopped by ramming and by shots, not by being first.
    -- o: track (number), kit, color, speed, at (Vector3 he starts from), ended(ok,why)
    function L.huntBegin(o)
        if L.race or L.hunt then return false end
        local t=Life.tracks[o.track] local path=Life.path(R,t) local best,bd=0,1e18 for i=0,path.count-1 do local p=path.pts[i+1] local d=(p.x-o.at.X)^2+(p.z-o.at.Z)^2 if d<bd then best,bd=i,d end end
        local h={hp=100,o=o,path=path,born=os.clock(),far=0} L.hunt=h
        local spec for _,m in ipairs(c.Motors or {}) do if m.asset and o.kit==m.asset.."_v3" then spec=m end end local _,mine=c.state()
        local field=c.rivals.field({path=path,total=1e9,level=2,trim=1,spec=spec and spec.top and spec or mine,form=0,at=Life.at,lane=c.lane,count=1}) h.field=field
        local a=flow:grid(path,o.kit,{best*path.step+46,0},o.color,function(a)
            if not h.go or h.down then return 0 end
            local want=field.think(field.cars[1],a,os.clock()-h.go,flow.cars) local d=h.d or 0
            local cap=o.speed*(d<70 and 1.08 or d<190 and 1 or d<330 and .82 or .6)*(.5+.5*h.hp/100) -- he waits for nobody, but he does not vanish either
            return math.min(want,cap)
        end)
        h.a=a a.guns={hp=1e9}
        local function hurt(n,how) if h.down or n<=0 then return end h.hp=math.max(0,h.hp-n) h.last=how if h.hp<=0 then h.down=os.clock() a.wreck=true a.wreckUntil=flow.time+60 a.onHit,a.onShot=nil,nil mix:chime() end end h.hurt=hurt
        a.onHit=function() local t_=os.clock() if t_-(h.hitAt or 0)<.35 then return end h.hitAt=t_ hurt(9+27*math.min(1.2,a.struck and a.struck.power or .4),"ram") field.hit(field.cars[1],t_-(h.go or t_)) end
        a.onShot=function(harm) hurt(math.min(9,harm*.11),"shot") end
        return true
    end
    function L.huntEnd(quiet) local h=L.hunt if not h then return end L.hunt=nil flow:ungrid() if not quiet then flow.protect=flow.time+1 end end
    local function huntTick(x,z,foot,garage)
        local h=L.hunt if not h then return end local now=os.clock() local a=h.a local dt=math.clamp(now-(h.tick or now),0,.2) h.tick=now
        if garage then L.huntEnd(true) h.o.ended(false,"left") return end
        local v=c.state() h.d=math.sqrt((a.x-x)^2+(a.z-z)^2)
        if not h.go and (not foot and now-h.born>1.5 or now-h.born>16) then h.go=now end
        h.field.player(a.s-h.d,foot and 0 or math.abs(v.speed),0,dt)
        if h.down then if now-h.down>2.4 and not h.told then h.told=true h.o.ended(true) end if now-h.down>9 then L.huntEnd() end return end
        h.far=h.d>640 and h.go and h.far+dt or 0 if h.far>24 then L.huntEnd() h.o.ended(false,"fled") end
    end
    local function raceTick()
        local r=L.race
        if not r then return end
        local v,_,_,garage,_,trial=c.state()
        if garage or not trial.race then raceEnd(true) return end
        -- progress of the player along the line of the track
        local path=r.path
        local best,bd=r.last,1e18
        for k=-6,22 do
            local i=(r.last+k)%path.count
            local p=path.pts[i+1]
            local d=(p.x-v.x)^2+(p.z-v.z)^2
            if d<bd then best,bd=r.last+k,d end
        end
        r.last=best r.s=math.max(r.s,best*path.step)
        local now=os.clock()
        do
            local p=path.pts[best%path.count+1]
            r.field.player(r.s,math.abs(v.speed),(v.x-p.x)*math.cos(p.yaw)+(v.z-p.z)*math.sin(p.yaw),math.clamp(now-(r.tickAt or now),0,.1))
            r.tickAt=now
        end
        local place=1
        local front,back -- the nearest one ahead and the nearest one behind
        for _,a in ipairs(r.rivals) do
            if a.s>=r.total and not a.done then a.done=true r.finished+=1 end
            if a.done or a.s>r.s then place+=1 if not a.done and (not front or a.s<front.s) then front=a end
            elseif not back or a.s>back.s then back=a end
        end
        r.place=place
        -- the gap in seconds: to the car ahead, or, when leading, to the next one behind
        local other=front or place==1 and back or nil
        r.gap=other and (r.s-other.s)/math.max(45,front and math.abs(v.speed) or other.velocity) or nil
        if trial.done then
            local at=r.finished+1
            net:FireServer("finish",r.id,at,os.clock()-r.at)
            L.say(({"ПЕРВОЕ МЕСТО!","ВТОРОЕ МЕСТО","ТРЕТЬЕ МЕСТО","ЧЕТВЁРТОЕ МЕСТО"})[at],4)
            raceEnd() c.over()
        end
    end
    -- ---------- parachute ----------
    local chute
    local function pack()
        if not chute then return end
        chute.model:Destroy() chute=nil
        local _,r,h=c.character()
        if h then h.AutoRotate=true end
    end
    local function unfold()
        local _,r,h=c.character()
        if not r or not h or chute then return end
        local m=Instance.new("Model") m.Name="NYDChute"
        local cells={}
        for i=-4,4 do
            local p=Instance.new("Part")
            p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Size=V(2.9,.3,9) p.Material=Enum.Material.Fabric
            p.Color=rgb(i%2==0 and 0xFF7A2E or 0xF6F2E8) p.Parent=m
            cells[#cells+1]={p=p,cf=A(0,0,-i*.2)*C(0,13.5,0)}
        end
        local root0=Instance.new("Attachment") root0.Position=V(0,1.2,.3) root0.Parent=r
        for _,k in ipairs({1,3,5,7,9}) do for _,z in ipairs({-4,4}) do
            local a=Instance.new("Attachment") a.Position=V(0,-.15,z) a.Parent=cells[k].p
            local b=Instance.new("Beam") b.Attachment0=root0 b.Attachment1=a b.Width0=.05 b.Width1=.05 b.FaceCamera=true b.Segments=1
            b.Color=ColorSequence.new(Color3.fromRGB(230,230,225)) b.LightInfluence=1 b.Transparency=NumberSequence.new(.2) b.Parent=cells[k].p
        end end
        m.Parent=workspace
        local look=r.CFrame.LookVector
        chute={model=m,cells=cells,yaw=math.atan2(look.X,-look.Z),bank=0,root0=root0,speed=r.AssemblyLinearVelocity.Y,t=0}
        h.AutoRotate=false
        tell("ДЖОЙСТИК ВЛЕВО-ВПРАВО — ПОВОРОТ,  НАЗАД — ТОРМОЗ",4)
    end
    local function chuteTick(dt)
        local _,r,h=c.character()
        if not street.on or not r or not h then pack() return end
        local ray=RaycastParams.new() ray.RespectCanCollide=true ray.FilterDescendantsInstances={player.Character,chute and chute.model}
        local hit=workspace:Raycast(r.Position,V(0,-900,0),ray)
        local high=hit and hit.Distance or 900
        local fall=-r.AssemblyLinearVelocity.Y
        if not chute then
            L.canOpen=fall>42 and high>55
            if fall>60 and high<78 and high>30 then unfold() end
            return
        end
        L.canOpen=false
        chute.t+=dt
        local cam=workspace.CurrentCamera.CFrame.LookVector
        local flat=V(cam.X,0,cam.Z) flat=flat.Magnitude>.05 and flat.Unit or V(0,0,-1)
        local mv=h.MoveDirection
        local fwd=V(math.sin(chute.yaw),0,-math.cos(chute.yaw))
        local side=mv.Magnitude>.1 and (fwd.X*mv.Z-fwd.Z*mv.X) or 0
        local pull=mv.Magnitude>.1 and fwd:Dot(mv) or 0
        chute.bank+=(math.clamp(side,-1,1)-chute.bank)*math.min(1,dt*3)
        chute.yaw+=chute.bank*dt*1.25
        fwd=V(math.sin(chute.yaw),0,-math.cos(chute.yaw))
        local go,down=36+math.max(0,pull)*10+math.min(0,pull)*20,21+math.max(0,pull)*9+math.min(0,pull)*6
        chute.speed+=(-down-chute.speed)*math.min(1,dt*2.4)
        r.AssemblyLinearVelocity=fwd*go*math.min(1,chute.t*1.2)+V(0,chute.speed,0)
        r.CFrame=C(r.Position)*A(0,-chute.yaw,0)*A(-.12,0,-chute.bank*.25)
        local base0=C(r.Position+V(0,1,0))*A(0,-chute.yaw,0)*A(-.1,0,-chute.bank*.42)
        for i,x in ipairs(chute.cells) do x.p.CFrame=base0*x.cf*A(.04*math.sin(os.clock()*5+i),0,0) end
        if high<4.6 or h.FloorMaterial~=Enum.Material.Air then
            pack()
            r.AssemblyLinearVelocity=fwd*8
            if L.jump then local id=L.jump L.jump=nil task.delay(9,function() if L.jump~=id and byId[id].aim then byId[id].aim.Parent=nil end end) task.delay(.4,function() net:FireServer("landed",id) end) end
        end
    end
    -- ---------- fishing ----------
    local rod
    local function reel(quiet) if rod then rod.model:Destroy() rod=nil if not quiet then net:FireServer("reel") end end end
    local function cast(s)
        local _,r=c.character()
        if not r or rod then return end
        local m=Instance.new("Model") m.Name="NYDRod"
        local function p(size,color,shape)
            local q=Instance.new("Part") q.Anchored=true q.CanCollide=false q.CanQuery=false q.CanTouch=false q.Size=size q.Color=rgb(color) q.CastShadow=false
            if shape then q.Shape=shape end q.Material=Enum.Material.SmoothPlastic q.Parent=m return q
        end
        local pole,grip,bob=p(V(.1,.1,8),0x2C2018),p(V(.22,.22,1.6),0x8A5A34),p(V(.8,.8,.8),0xFF4436,Enum.PartType.Ball)
        local a,b=Instance.new("Attachment"),Instance.new("Attachment") a.Position=V(0,0,-4) a.Parent=pole b.Parent=bob
        local wire=Instance.new("Beam") wire.Attachment0=a wire.Attachment1=b wire.Width0=.05 wire.Width1=.05 wire.FaceCamera=true wire.CurveSize0=0 wire.CurveSize1=0
        wire.Color=ColorSequence.new(Color3.new(1,1,1)) wire.Transparency=NumberSequence.new(.25) wire.Parent=pole
        m.Parent=workspace
        rod={model=m,pole=pole,grip=grip,bob=bob,s=s,at=r.Position,t=os.clock(),water=V(s.rail+24,-5.9,s.p.Z+math.random(-8,8))}
        net:FireServer("cast",s.id)
        tell("ЖДИТЕ ПОКЛЁВКИ…",2)
    end
    local function rodTick()
        if not rod then return end
        local _,r=c.character()
        if not street.on or not r or (r.Position-rod.at).Magnitude>9 then reel() return end
        local t=os.clock()-rod.t
        local swing=t<.5 and math.sin(t/.5*pi)*1.1 or 0
        local hand=C(r.Position)*CFrame.lookAt(V(),V(1,0,0)).Rotation*C(.9,.3,-1.2)
        rod.grip.CFrame=hand*A(.5+swing,0,0) rod.pole.CFrame=hand*A(.5+swing,0,0)*C(0,0,-3.6)
        local tip=rod.pole.CFrame*V(0,0,-4)
        local k=math.clamp((t-.3)/.7,0,1)
        local dip=rod.bite and -1.1+.5*math.sin(os.clock()*22) or .18*math.sin(os.clock()*2.2)
        rod.bob.CFrame=C(tip:Lerp(rod.water,k)+V(0,k<1 and math.sin(k*pi)*9 or dip,0))
    end
    -- ---------- speed cameras and drift ----------
    local radarLast={}
    local slide={pts=0,idle=0}
    local function cameras(v,x,z)
        for _,s in ipairs(spots) do
            if s.kind=="radar" then
                local a,b=x-s.p.X,z-s.p.Z
                local along,off=s.cross and a or b,s.cross and b or a
                local old=radarLast[s.id]
                radarLast[s.id]=math.abs(off)<26 and math.abs(along)<200 and along or nil
                if old and radarLast[s.id] and old*along<0 and math.abs(v.speed)>70 then
                    local speed=math.abs(v.speed)
                    if s.flash then s.flash.Transparency=0 task.delay(.12,function() s.flash.Transparency=1 end) end
                    local n=0 for i=1,3 do if speed>=Life.SPEED[i] then n=i end end
                    L.say(string.format("📷  %d КМ/Ч    %s",speed,string.rep("★",n)..string.rep("☆",3-n)),2.4)
                    if n>0 then net:FireServer("radar",s.id,speed) end -- the server pays only for a new star, the tasks count every pass
                end
            end
        end
    end
    local function drifting(v,x,z,dt)
        local zone
        for _,s in ipairs(spots) do if s.kind=="drift" and (s.p.X-x)^2+(s.p.Z-z)^2<s.radius^2 then zone=s break end end
        if zone and v.slide>.3 and math.abs(v.speed)>36 then
            slide.zone=zone slide.pts+=v.slide*math.abs(v.speed)*dt*6.5 slide.idle=0
        elseif slide.pts>0 then
            slide.idle+=dt
            if slide.idle>1.1 or not zone then
                local pts,s=math.floor(slide.pts),slide.zone
                slide.pts=0 slide.idle=0
                if pts>=250 then
                    local n=0 for i=1,3 do if pts>=Life.DRIFT[i] then n=i end end
                    L.say(string.format("🌀  %d ОЧКОВ    %s",pts,string.rep("★",n)..string.rep("☆",3-n)),2.6)
                    if n>0 then net:FireServer("drift",s.id,pts) end
                end
            end
        end
        return zone
    end
    -- ---------- things to see at the places ----------
    local scene=Instance.new("Model") scene.Name="NYDPlaces"
    local M=Enum.Material
    local function part(cf,size,color,mat,shape,alpha) local p=G.part(scene,cf,size,color,mat or M.Metal,shape,alpha) return p end
    local function board(p,face,msg,color,bright)
        local g=Instance.new("SurfaceGui") g.Face=face or Enum.NormalId.Front g.LightInfluence=0 g.Brightness=bright or 2 g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=32
        local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.TextScaled=true t.Font=Enum.Font.GothamBlack t.Text=msg t.TextColor3=rgb(color) t.Parent=g
        g.Parent=p
    end
    local flat=A(0,0,pi/2)
    local function lamp(p,color,range,bright) local l=Instance.new("PointLight") l.Color=rgb(color) l.Range=range l.Brightness=bright l.Shadows=false l.Parent=p end
    local function tyres(cf,n) for i=1,n do part(cf*C(0,i*.95-.45,0)*flat,V(.92,2.9,2.9),0x16181B,M.Rubber,Enum.PartType.Cylinder) end end
    local function garageFront(s,trade)
        local f=s.front
        part(f*C(0,7,.4),V(30,14,.8),trade and 0x4A3B34 or 0x39424C,M.Brick)
        part(f*C(0,14.4,-.5),V(31,.9,2.2),0x20262D,M.Metal)
        part(f*C(-4,5.4,-.15),V(17,10.8,.5),0x0B0D10,M.SmoothPlastic)
        for i=0,4 do part(f*C(-4,10.4-i*1.05,-.5),V(17,.98,.3),i%2==0 and 0x8D98A3 or 0x7C8791,M.Metal) end -- roller door, half open
        for _,x in ipairs({-12.9,4.9}) do part(f*C(x,5.6,-.6),V(.8,11.2,.9),0xFFB238,M.Metal) end
        local inside=part(f*C(-4,4.9,-.42),V(15,.3,.2),0xFFE9C4,M.Neon)
        lamp(inside,0xFFDFAE,24,1.6)
        part(f*C(9.8,4.4,-.4),V(5,8.8,.4),0x2B343D,M.Metal)
        local sg=part(f*C(0,17,-.7),V(28,4,.6),0x10151B,M.Metal)
        board(sg,nil,s.name,trade and 0xFFB59E or 0x9FE2FF)
        local sub=part(f*C(0,13,-.8),V(24,1.7,.3),0x10151B,M.Metal)
        board(sub,nil,trade and "ПОКУПАЕМ МАШИНЫ  •  БЕЗ ВОПРОСОВ" or "НОМЕРА  •  ДОКУМЕНТЫ  •  КРУГЛОСУТОЧНО",0xFFD98A)
        lamp(sg,trade and 0xFF9A7A or 0x8FD8FF,30,1.4)
        tyres(f*C(13.4,0,-2.2),4) tyres(f*C(11.2,0,-2.6),2)
        part(f*C(-14.6,1.6,-2),V(2.2,3.2,1.6),0xB22A24,M.Metal) -- tool cabinet
        for i=0,2 do part(f*C(-14.6,.8+i,-2.85),V(1.9,.08,.1),0xE4E8EC,M.Metal) end
    end
    local function port(s)
        local at=C(s.p)
        local cols={0xB5482F,0x2F6E8F,0x4C7A4A,0xC79A3A,0x7A3E5C}
        local function container(cf,color)
            part(cf*C(0,4.3,0),V(20,8.4,8),color,M.CorrodedMetal)
            for i=-4,4 do for _,z in ipairs({-4.05,4.05}) do part(cf*C(i*2.2,4.3,z),V(.5,8,.12),color,M.Metal) end end
            part(cf*C(-10.05,4.3,0),V(.12,8,7.6),0xC9CED3,M.Metal)
        end
        for i=-2,1 do
            container(at*C(i*22+6,0,-20.5),cols[(i+3)%5+1])
            container(at*C(i*22+2,0,20.5),cols[(i+5)%5+1])
            if i%2==0 then container(at*C(i*22+5,8.5,-20.5),cols[(i+4)%5+1]) end
            for _,z in ipairs({-20.5,20.5}) do if R.space then R.space.add(at*C(i*22+4,4.3,z),V(20,8.4,8),M.Metal) end end
        end
        -- a small freighter at the end of the pier
        local ship=C(R.origin+2936+152+26,-4,1990)
        part(ship*C(0,5,0),V(40,14,150),0x23303D,M.Metal) part(ship*C(0,12.4,0),V(41,.9,151),0x8C2F28,M.Metal)
        part(ship*C(0,20,56),V(30,16,20),0xE9ECEE,M.SmoothPlastic) part(ship*C(0,24,45.8),V(27,3,.4),0x1B2A38,M.Glass) part(ship*C(0,33,58),V(9,12,9),0xB5482F,M.Metal)
        for i=0,3 do container(ship*C(-8,12.6,-52+i*22)*A(0,pi/2,0),cols[i%5+1]) container(ship*C(9,12.6,-52+i*22)*A(0,pi/2,0),cols[(i+2)%5+1]) end
        local head=part(at*C(-62,16,0),V(2,3.4,30),0x10151B,M.Metal) board(head,Enum.NormalId.Left,"PIER 36  •  ПОРТ",0xFFB59E)
        for _,z in ipairs({-15,15}) do part(at*C(-62,8,z),V(1.4,16,1.4),0x39424C,M.Metal) end
        for _,q in ipairs({{-30,-16},{34,16}}) do
            part(at*C(q[1],11,q[2]),V(.8,22,.8),0x39424C,M.Metal)
            local l=part(at*C(q[1],22,q[2]),V(4,1.2,1.4),0xFFF1D4,M.Neon) lamp(l,0xFFEBC8,46,2)
        end
    end
    local function build()
        for _,s in ipairs(spots) do
            if s.kind=="taxi" or s.kind=="parcel" then continue end -- markers only, no more world objects or build yields
            if s.kind=="shop" then garageFront(s,false)
            elseif s.kind=="fence" then if s.pier then port(s) else garageFront(s,true) end
            elseif s.kind=="race" then
                local f=C(s.p)*A(0,-s.yaw,0)
                for i=0,5 do part(f*C(8.4+i%2*.9,1.6+math.floor(i/2)*.9+5,-2),V(.9,.9,.1),i%4<2 and 0x15181C or 0xF4F4F4,M.SmoothPlastic) end
                part(f*C(8,4.6,-2),V(.25,9.2,.25),0xC9CED3,M.Metal)
            elseif s.kind=="radar" then
                local side=s.cross and V(0,0,20.5) or V(20.5,0,0)
                local face=s.cross and C(s.p+side) or C(s.p+side)*A(0,pi/2,0)
                part(face*C(0,6.5,0),V(.7,13,.7),0x4A5560,M.Metal)
                part(face*C(0,13,2),V(.5,.5,4.6),0x4A5560,M.Metal)
                for _,x in ipairs({-1.3,1.3}) do part(face*C(x,12.6,4),V(1.5,1.6,2),0xF2F4F6,M.SmoothPlastic) part(face*C(x*1.62,12.6,4),V(.2,1,1),0x10151B,M.Glass) end
                for i=0,3 do part(face*C(0,1+i*1.2,0),V(.8,.6,.8),i%2==0 and 0xFFC73A or 0x15181C,M.SmoothPlastic) end
                s.flash=part(face*C(0,12.6,4),V(5,2.6,3),0xFFFFFF,M.Neon,Enum.PartType.Ball,1)
            elseif s.kind=="drift" then
                for i,o in ipairs({{31,31},{-31,31},{31,-31},{-31,-31}}) do
                    local q=C(s.p+V(o[1],0,o[2]))*A(0,math.atan2(o[1],o[2]),0)
                    part(q*C(0,4,0),V(.4,8,.4),0x4A5560,M.Metal)
                    local b=part(q*C(0,8.4,0),V(6,3,.3),0x2A1840,M.Metal) board(b,Enum.NormalId.Front,"🌀 ДРИФТ",0xE4C2FF)
                end
            elseif s.kind=="jump" then
                s.aim=Instance.new("Model") -- in the world only during a jump
                for _,r in ipairs({{46,.9,0x7FE3FF},{20,.8,0xFFB03A},{9,.55,0xFF5247}}) do
                    part(C(s.target+V(0,.3+(46-r[1])*.004,0))*flat,V(.12,r[1]*2,r[1]*2),r[3],M.Neon,Enum.PartType.Cylinder,r[2]).Parent=s.aim
                end
            elseif s.kind=="fish" then
                local f=C(s.p)
                part(f*C(3,1.5,-7),V(5,.4,2),0x7A5A3C,M.Wood) for _,x in ipairs({1,5}) do part(f*C(x,.7,-7),V(.3,1.4,1.8),0x39424C,M.Metal) end
                part(f*C(4.6,.9,6)*A(0,0,pi/2),V(1.7,1.8,1.8),0x5C86A8,M.Metal,Enum.PartType.Cylinder)
            end
            task.wait()
        end
        scene.Parent=workspace
    end
    task.spawn(build)
    -- ---------- layout and the tick ----------
    local laidW,laidH,laidJob
    local function layout()
        local cam=workspace.CurrentCamera local vp=cam and cam.ViewportSize
        if not vp or vp.X<2 then return end
        local job=not not (L.job or L.jobPrompt)
        local resized=laidW~=vp.X or laidH~=vp.Y
        if not resized and laidJob==job then return end
        laidW,laidH,laidJob=vp.X,vp.Y,job
        local vert=vp.X/vp.Y<1.17
        local f=math.min(vp.X/(vert and 680 or 1240),vp.Y/(vert and 1160 or 736))
        scale.Scale=f W,H=vp.X/f,vp.Y/f base.Size=UDim2.fromOffset(W,H)
        -- The job controls keep comfortable physical targets on phones; keep the existing
        -- HUD gutters and restore the old dimensions when there is no nearby job/contract.
        local cw=job and math.min(W-24,math.max(360,math.ceil(248/f))) or 360
        local cancel=job and math.max(32,math.ceil(36/f)) or 32
        local ch=math.max(44,cancel+12)
        local cy=vert and (job and math.max(0,math.max(61/f,109)-ch-8) or 58) or 14
        chip.Size=UDim2.fromOffset(cw,ch)
        chip.Position=UDim2.fromOffset(vert and W-cw-12 or (W-cw)/2,cy)
        chipText.Size=UDim2.fromOffset(cw-cancel-28,ch)
        chipText.TextSize=job and math.max(16,math.ceil(11/f)) or 16
        chipOff.Size=UDim2.fromOffset(cancel,cancel) chipOff.Position=UDim2.fromOffset(cw-cancel-6,6)
        local aw=job and math.min(W-24,math.max(430,math.ceil(268/f))) or 430
        local ah=job and math.max(62,math.ceil(40/f)) or 62
        local bh=job and math.max(44,math.ceil(36/f)) or 44
        local by=H-(vert and 524 or 106)
        act.Size=UDim2.fromOffset(aw,ah) act2.Size=UDim2.fromOffset(aw,bh)
        act.TextSize=job and math.max(19,math.ceil(13/f)) or 19
        act2.TextSize=job and math.max(15,math.ceil(12/f)) or 15
        act.Position=UDim2.fromOffset((W-aw)/2,by-ah-8) act2.Position=UDim2.fromOffset((W-aw)/2,by)
        count.Position=UDim2.fromOffset((W-600)/2,H*.3)
        toast.Position=UDim2.fromOffset((W-560)/2,vert and 600 or 232)
        hotBox.Position=UDim2.fromOffset(vert and 27 or 204,vert and 452 or 92)
        if resized then L.close() end
    end
    local slow,hotAt=0,0
    local function arrow(bearing)
        local g=math.atan2(math.sin(bearing),math.cos(bearing))
        return math.abs(g)>2.3 and "↓" or g<-1.1 and "←" or g<-.35 and "↖" or g>1.1 and "→" or g>.35 and "↗" or "↑"
    end
    function L.air() layout() if map then map.tick() end chip.Visible=false act.Visible=false act2.Visible=false if toast.Visible and os.clock()>toastEnd then toast.Visible=false end end -- in a helicopter: only the big map
    function L.tick(dt)
        layout()
        local now=os.clock()
        if toast.Visible and now>toastEnd then toast.Visible=false end
        local v,spec,index,garage,visiting,trial=c.state()
        gui.Enabled=not garage
        if garage or visiting or G.limbo or trial.bench then stopVisual("jobTicket") stopVisual("jobExit") end
        if garage then if L.race then raceEnd(true) end if L.hunt then huntTick(0,0,false,true) end if map then L.close() end return end
        local x,z,yaw,y=where()
        local foot=street.on
        raceTick() huntTick(x,z,foot)
        if L.jobTicket then
            local ticket=L.jobTicket local stop=L.job and byId[L.job.pick]
            if not ticket.valid or ticket.done and not ticket.model then L.jobTicket=nil
            elseif foot or not stop then stopVisual("jobTicket")
            elseif not ticket.done and ((stop.p.X-x)^2+(stop.p.Z-z)^2>25^2 or math.abs(v.speed)>12) then stopVisual("jobTicket") end
        end
        if L.jobExit and not L.jobExit.valid then L.jobExit=nil end
        if map then map.tick() end
        if foot then chuteTick(dt) rodTick() elseif chute then pack() elseif rod then reel() end
        if not foot and not L.race and not trial.active and not trial.bench then cameras(v,x,z) L.zone=drifting(v,x,z,dt) else L.zone=nil end
        if L.nav then
        end
        if now<slow then return end
        slow=now+.09
        if now>hotAt then hotAt=now+.3 hotPanel() end
        -- the line at the top
        local r=L.race
        if r then
            chip.Visible=true chipOff.Visible=false
            local lap=math.clamp(math.floor(r.s/r.path.len)+1,1,r.t.laps)
            local gap=r.gap and math.abs(r.gap)<99 and string.format("%s%.1f с",r.gap>=0 and "+" or "−",math.abs(r.gap)):gsub("%.",",") or ""
            chipText.Text=string.format("%d / %d    %s     КРУГ  %d / %d     %d%%",r.place or #r.rivals+1,#r.rivals+1,gap,lap,r.t.laps,math.clamp(r.s/r.total*100,0,100))
        elseif slide.pts>30 then
            chip.Visible=true chipOff.Visible=false
            chipText.Text=string.format("🌀  ЗАНОС   %d",slide.pts)
        elseif L.job then
            local j=L.job local s=byId[j.drop]
            local icon=KIND[j.kind][1]
            local d=s and math.sqrt((s.p.X-x)^2+(s.p.Z-z)^2) or 0
            chip.Visible=true chipOff.Visible=true
            if j.phase=="offer" then chipText.Text=icon.."  ДО "..(s and s.name or "ТОЧКИ")..(j.kind=="taxi" and "   "..cash(j.fare) or "")
            elseif s then
                local tx,tz=s.p.X,s.p.Z if d>150 then tx,tz=street.waypoint(x,z,tx,tz) end
                if d<24 and math.abs(y or 0)<10 then
                    chipText.Text=icon..(math.abs(v.speed)>=9 and "  ОСТАНОВИТЕСЬ У ТРОТУАРА" or "  ПРИБЫЛИ  •  "..s.name)
                else
                    chipText.Text=string.format("%s %s %d м  •  %s",icon,d<26 and "●" or arrow(math.atan2(tx-x,-(tz-z))-yaw),d*.28,s.name)
                end
            end
        elseif L.nav and L.nav.kind~="hide" then -- the way to a hiding place is the goal line of module Arms
            local s=L.nav
            local d=math.sqrt((s.p.X-x)^2+(s.p.Z-z)^2)
            chip.Visible=true chipOff.Visible=true
            local tx,tz=s.p.X,s.p.Z
            if d>150 then tx,tz=street.waypoint(x,z,s.p.X,s.p.Z) end
            local head=yaw
            if foot then local lk=workspace.CurrentCamera.CFrame.LookVector head=math.atan2(lk.X,-lk.Z) end
            chipText.Text=string.format("%s  %d м    %s %s",d<26 and "●" or arrow(math.atan2(tx-x,-(tz-z))-head),d*.28,s.icon,s.name)
            -- Invitations end only at the actual public door / server cancellation. Reaching
            -- its horizontal marker must not erase the guest route (or the prior route it holds).
            if d<(foot and 9 or 15) and L.manual and s.kind~="patrol" and s.kind~="guest" then L.go(nil) end
        else chip.Visible=false end
        -- the action at this place
        L.action,L.action2=nil,nil
        local label,label2
        L.jobPrompt=false
        if L.canOpen then label="🪂  РАСКРЫТЬ ПАРАШЮТ" L.action=unfold
        elseif rod then
            label=rod.bite and "ТЯНИ!!!" or "🎣  ЖДЁМ ПОКЛЁВКУ…" L.action=function() if rod and rod.bite then net:FireServer("hook") else tell("РАНО",1) end end
        elseif L.job and not open() and not r and not visiting and not chute and not foot and math.abs(v.speed)<9 then
            local j=L.job local stop=byId[j.phase=="offer" and j.pick or j.drop]
            if stop and (stop.p.X-x)^2+(stop.p.Z-z)^2<24^2 and math.abs(y or 0)<10 then
                if j.kind=="parcel" then
                    label=j.phase=="offer" and "📦  "..cash(j.fare).."  + до "..cash(j.bonus or 0).."  •  ВЗЯТЬ" or "📦  ОТДАТЬ ЗАКАЗ"
                else label=j.phase=="offer" and "🚕  ВЗЯТЬ ЗАКАЗ  •  "..cash(j.fare) or "🚕  ВЫСАДИТЬ ПАССАЖИРА" end
                L.action=function() net:FireServer(j.kind..(j.phase=="offer" and "Accept" or "Finish"),j.id) end
                label2="ОТМЕНИТЬ ЗАКАЗ" L.action2=L.cancelJob
            end
        elseif not open() and not r and not visiting and not chute then
            local s
            for _,q in ipairs(spots) do
                local dx,dz=q.p.X-x,q.p.Z-z
                if (q.kind=="shop" or q.kind=="fence" or q.kind=="race" or q.kind=="fish" or (q.kind=="taxi" or q.kind=="parcel") and not foot and not L.job and not L.hot and not trial.active and not trial.bench and (player:GetAttribute("Wanted") or 0)==0) and dx*dx+dz*dz<(q.kind=="fish" and 12 or (q.kind=="taxi" or q.kind=="parcel") and 22 or 17)^2 and math.abs(y or 0)<14 then s=q break end
            end
            if s and s.kind=="fish" then
                if foot then label="🎣  ЗАБРОСИТЬ УДОЧКУ" L.action=function() cast(s) end else label="ВЫЙДИТЕ ИЗ МАШИНЫ, ЧТОБЫ РЫБАЧИТЬ" end
            elseif s and not foot and math.abs(v.speed)<9 then
                local h=L.hot
                if s.kind=="taxi" or s.kind=="parcel" then
                    L.jobPrompt=true
                    if player:GetAttribute("WalletTemporary") then label="КОШЕЛЁК ВРЕМЕННО НЕДОСТУПЕН"
                    else label=s.kind=="parcel" and "📦  ПОСМОТРЕТЬ ЗАКАЗ  •  ДОСТАВКА" or "🚕  ПОСМОТРЕТЬ ЗАКАЗ  •  ТАКСИ"
                        L.action=function() net:FireServer(s.kind.."Offer",s.id) end end
                elseif s.kind=="race" then
                    label="🏁  УЧАСТВОВАТЬ  •  "..cash(Life.ENTRY) L.action=function() net:FireServer("race",s.id) end
                elseif s.kind=="shop" then
                    if (player:GetAttribute("Wanted") or 0)>0 and (not h or h.clean) then
                        if spec.fixedLivery then label="ЗАВОДСКАЯ ЛИВРЕЯ  •  ПЕРЕКРАСКА НЕДОСТУПНА"
                        elseif player:GetAttribute("SearchFrom") then label="ПЕРЕКРАСИТЬ МАШИНУ  •  "..cash(Life.RESPRAY) L.action=function() net:FireServer("respray",s.id) end
                        else label="МАСТЕР НЕ ОТКРОЕТ, ПОКА ПОЛИЦИЯ ВАС ВИДИТ" end
                    elseif not h then label="СЮДА ПРИВОЗЯТ УГНАННЫЕ МАШИНЫ"
                    elseif not h.clean then label="🔧  НОВЫЕ НОМЕРА  •  "..cash(Life.PLATES) L.action=function() net:FireServer("plates",s.id) end
                    else label="НОМЕРА УЖЕ ЧИСТЫЕ  •  ВЕЗИТЕ СКУПЩИКУ" end
                else
                    if not h then label="СКУПЩИК: ПРИВОЗИ МАШИНУ — ПОГОВОРИМ"
                    else label="⚓  СДАТЬ МАШИНУ  •  "..cash(h.price) L.action=function() net:FireServer("sell",s.id) end end
                end
            end
        end
        -- R53: the gate of the car park at home
        if not label and G.estate and not open() and not r and not visiting then
            local text,fn=G.estate.offer(x,z,y)
            if text then label=text L.action=fn end
        end
        if not label and G.career and not open() and not r and not visiting then -- R55: the people of the stories
            local text,fn,service=G.career.offer(x,z,y,v)
            if text then label=text L.action=fn if service then L.jobPrompt=true end end
        end
        if not label and foot and G.garage and not open() and not r then local text,fn=G.garage.offer() if text then label=text L.action=fn end end -- R116
        layout() -- also handles entering/leaving the prompt without a viewport resize.
        act.Visible=label~=nil act2.Visible=label2~=nil
        if label then act.Text=label act.BackgroundColor3=rgb(rod and rod.bite and 0xFF4436 or L.action and 0xFFB03A or 0x2B3645) act.TextColor3=rgb(L.action and 0x14181F or paper) end
        if label2 then act2.Text=label2 end
    end
    net.OnClientEvent:Connect(function(op,a,b,d,e)
        if op=="say" then L.say(a..(b and "   +"..cash(b) or ""),3.4) if b then mix:chime() end
        elseif op=="saved" then if type(a)=="table" then for k,t in pairs(a) do if type(t)=="table" then L.saved[k]=t end end end
        elseif op=="cityJob" then jobUpdate(a,b,d)
        elseif op=="hot" then
            local first=a and not L.hot
            L.hot=a hotPanel()
            if first and not L.taught then L.taught=true task.delay(1.2,function() if L.hot and not L.sheet then L.rules() end end) end
            if not a and L.nav and not L.manual then L.go(nil) end
        elseif op=="plates" then
            G.hold=true L.say("МЕНЯЕМ НОМЕРА…",2.2)
            task.delay(2.2,function() G.hold=nil mix:chime() L.say("НОВЫЙ НОМЕР  "..tostring(a).."  •  ПАТРУЛИ БОЛЬШЕ НЕ УЗНАЮТ",3.6) end)
        elseif op=="respray" then
            G.hold=true L.say("ПЕРЕКРАШИВАЕМ…",2.2)
            task.delay(2.2,function() G.hold=nil mix:chime() if c.repaint then c.repaint() end L.say("ДРУГОЙ ЦВЕТ  •  ПОЛИЦИЯ ВАС ПОТЕРЯЛА",3.4) end)
        elseif op=="sold" then mix:chime() L.say("МАШИНА ПРОДАНА   +"..cash(a),4) c.home(false)
        elseif op=="race" then raceBegin(a)
        elseif op=="raced" then if b and b>0 then mix:chime() L.say(({"ПЕРВОЕ МЕСТО!","ВТОРОЕ МЕСТО","ТРЕТЬЕ МЕСТО","ФИНИШ"})[a].."   +"..cash(b),4.5) end
        elseif op=="star" then mix:chime() L.say((a=="radar" and "📷" or "🌀").."  "..string.rep("★",d)..string.rep("☆",3-d).."   +"..cash(e),3.6)
        elseif op=="jump" then L.jump=a if byId[a] and byId[a].aim then byId[a].aim.Parent=workspace task.delay(75,function() if L.jump~=a then byId[a].aim.Parent=nil end end) end L.say("РАЗБЕГАЙТЕСЬ И ПРЫГАЙТЕ  •  ЦЕЛЬ — ЦВЕТНОЙ КРУГ ВНИЗУ",5)
        elseif op=="bite" then if rod then rod.bite=true mix:chime() end
        elseif op=="catch" then
            reel(true)
            if a then mix:chime() L.say("🎣  "..a..(b and "  "..b or "").."   +"..cash(d),3.4) else L.say(b,2.4) end
        end
    end)
    -- the map is also opened by touching the round radar
    G.openMap=L.open
    function L.biting() return rod~=nil and rod.bite==true end
    function L.busy() return map~=nil,chip.Visible,toast.Visible end
    net:FireServer("hello")
    G.life=L
    return L
end
return Life
