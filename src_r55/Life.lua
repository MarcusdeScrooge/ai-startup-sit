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
}
for _,t in ipairs(Life.tracks) do
    local n,sum=#t.nodes,0
    for i,a in ipairs(t.nodes) do local b=t.nodes[i%n+1] sum+=math.abs(a[1]-b[1])+math.abs(a[2]-b[2]) end
    t.length=sum-n*(2-pi/2)*42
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
    airport={"✈",0x6CE1E6,"ГОРОД"},heli={"🚁",0x9FE0FF,"ГОРОД"},
    home={"🏠",0x7CF0A8,"ДОМА"},dealer={"🚗",0xFFD696,"ГОРОД"},arms={"🔫",0xFF956F,"ГОРОД"},style={"👕",0xC6A7FE,"ГОРОД"},bank={"🏦",0xFFD476,"ГОРОД"},store={"🛒",0x79DDA9,"МАГАЗИНЫ"},
    shop={"🔧",0x6FD0FF,"УГОН"},fence={"⚓",0xFF7D6B,"УГОН"},race={"🏁",0xFFFFFF,"АКТИВНОСТИ"},radar={"📷",0xFFE46B,"АКТИВНОСТИ"},drift={"🌀",0xD59BFF,"АКТИВНОСТИ"},
    jump={"🪂",0x7FE3FF,"АКТИВНОСТИ"},fish={"🎣",0x8FD0FF,"АКТИВНОСТИ"},taxi={"🚕",0xFFD476,"ПОДРАБОТКИ"},parcel={"📦",0x80DFD5,"ПОДРАБОТКИ"},
}
Life.KIND=KIND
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
        elseif poi.icon=="Т" and poi.name:find("ORVELLE",1,true) then add("style","style","ORVELLE","Одежда. Вход пешком",poi.p+V(0,0,-6))
        elseif poi.icon=="Б" then add("bank","bank","TIDE BANK","Банк. Хранилище можно ограбить",poi.p) end
    end
    for _,site in ipairs(R.boutiques) do add("boutique_"..site.boutique,"style",site.name,site.boutique=="relic" and "Одежда и гардероб. Вход пешком" or "Коллекционные часы. Вход пешком",site.frame*V(0,0,-6)) end
    for _,d in ipairs(R.dealers) do local g=R.greens[d.lot] add("dealer_"..d.id,"dealer",d.name,d.desc,V(X+g[1]+34,0,(g[2]+g[4])/2),{dealer=d}) end
    for _,site in ipairs(R.stores) do add("store"..site.id,"store",site.name,(site.kind=="credit" or site.kind=="trust") and (site.kind=="trust" and "Крупный банк: четыре охранника" or "Небольшой банк: двое охранников") or site.label..". Касса, перекус",site.frame*V(0,0,-6)) end
    local function wall(x,z,turn) return C(X+x,0,z)*A(0,turn*pi/2,0) end
    for i,w in ipairs({{-1983.2,1510,1,"VINNY’S GARAGE"},{1813.2,2250,-1,"ROCCO & SONS"},{-1351.2,2870,1,"DOUBLE L MOTORS"}}) do
        local f=wall(w[1],w[2],w[3])
        add("shop"..i,"shop",w[4],"Мастерская: новые номера за $"..Life.PLATES.." на угнанную машину. Заезжайте на машине",(f*C(0,0,-6)).Position,{front=f})
    end
    add("liberty","airport","Аэропорт","LIBERTY FIELD  ·  Высадка у терминала",V(X+5600,0,2588))
    add("skyline","heli","SKYLINE HELI","Салон вертолётов в аэропорту. Вход пешком",V(X+6415,0,3075))
    add("fence1","fence","ПОРТ • ПИРС 36","Скупка угнанных машин. Без розыска и лучше с новыми номерами",V(X+3010,0,1990),{pier=true})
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
    function L.say(msg,sec) toastText.Text=msg toast.Visible=true toastEnd=os.clock()+(sec or 3) end
    -- ---------- big map ----------
    local K=.2
    local map
    local function place(x,z) return (x-R.origin+3100)*K,(z+1650)*K end
    local function open() return map~=nil end
    local function trace(x,z,tx,tz) -- the way along the streets, for the line on the map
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
    function L.close() if map then for _,x in ipairs(map.links) do x:Disconnect() end map.root:Destroy() map=nil street.menu=false end end
    function L.open()
        if map then L.close() return end
        local _,_,_,garage,visiting=c.state()
        if garage or visiting or player:GetAttribute("InStore") then return end
        local vert=W<H
        map={links={},icons={}}
        if street.on then street.menu=true street.clearInput() end
        local m=box(base,0,0,W,H,0x05080C,.18) m.Name="CityMap" m.Active=true map.root=m m.ZIndex=5
        local pad=14
        local listW=vert and W-2*pad or math.max(318,math.ceil(240/scale.Scale))
        local viewW=vert and W-2*pad or W-listW-3*pad
        local viewH=vert and math.floor(H*.52) or H-2*pad
        local view=box(m,pad,pad,viewW,viewH,0x14324A,0,18) view.ClipsDescendants=true view.Active=true
        local sheet=box(view,0,0,10300*K,6300*K,0x14324A,0)
        local z=Instance.new("UIScale") z.Parent=sheet
        local function rect(x0,z0,x1,z1,color,alpha,parent)
            local a,b=place(R.origin+x0,z0)
            return box(parent or sheet,a,b,(x1-x0)*K,(z1-z0)*K,color,alpha)
        end
        rect(-2940,-1570,2936,4520,0x202935)
        rect(-1500,-1360,1290,-34,0x27513F)
        for _,p in ipairs(R.piers) do rect(2936,p[1]-p[3]/2,2936+p[2],p[1]+p[3]/2,0x3A4552) end
        if R.beach then local b=R.beach rect(b[1],b[2],b[1]+290,b[4],0x35624A) rect(b[1]+284,b[2],b[3],b[4],0xC9B27C) end
        rect(4300,1500,6900,3700,0x283D40) rect(4600,1680,6600,1830,0x70818A) rect(5390,2390,5810,2510,0x59CCD4) -- LIBERTY FIELD
        local function road(e,w,color)
            local x,y=place(e.a.x,e.a.z) local u,v=place(e.b.x,e.b.z)
            local len=math.sqrt((u-x)^2+(v-y)^2)
            local f=box(sheet,(x+u)/2,(y+v)/2,len+w*.6,w,color) f.AnchorPoint=Vector2.new(.5,.5)
            f.Rotation=math.deg(math.atan2(v-y,u-x))
        end
        if G.quality>=2 then
            for _,b in ipairs(R.walls) do if b[5]<4 and b[3]>30 and b[4]>30 then rect(b[1]-b[3]/2,b[2]-b[4]/2,b[1]+b[3]/2,b[2]+b[4]/2,b[6]>300 and 0x4A5C70 or b[6]>130 and 0x3C4B5C or 0x323F4E) end end
        end
        for i,g in ipairs(R.greens) do local use=R.greenUse(i) if use=="dealer" then rect(g[1],g[2],g[3],g[4],0x6B5630) elseif use~="parking" then rect(g[1],g[2],g[3],g[4],0x2C5C45) end end
        for _,e in ipairs(R.edges) do road(e,e.k==4 and 7.5 or 8.5,0x8394A5) end
        -- Apartment/parking scenes are deliberately built away from the city coordinates.
        -- On this map only, anchor the player and route preview to that building's actual public exit.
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
        local exitHint=text(view,pad,pad,math.min(math.max(240,math.ceil(160/scale.Scale)),viewW-2*pad-math.max(44,math.ceil(40/scale.Scale))),math.max(36,math.ceil(22/scale.Scale)),"У ВЫХОДА ИЗ ЗДАНИЯ",math.max(16,math.ceil(11/scale.Scale)),0xF4F8FC,nil,Enum.Font.GothamBlack)
        exitHint.Name="MapExitHint" exitHint.ZIndex=9 exitHint.Visible=false
        -- Compact text glyphs keep map markers readable on devices without the same emoji font.
        local marks={home="Д",dealer="А",arms="О",style="СТ",bank="Б",store="М",shop="Г",fence="СК",race="ГН",radar="Р",drift="ДР",jump="П",fish="РБ",taxi="Т",parcel="ДО",frame="К",patrol="С",guest="ВГ"}
        local function mark(s) return marks[s.kind] or "●" end
        local function markSize(s) local n=utf8.len(mark(s)) or 1 return math.max(n>1 and 12 or 16,math.ceil((n>1 and 10 or 15)/scale.Scale)) end
        local pinSize=math.max(30,math.ceil(27/scale.Scale))
        local routePin=text(sheet,0,0,pinSize,pinSize,"",math.max(16,math.ceil(15/scale.Scale)),0xFFB03A,mid,Enum.Font.GothamBlack)
        routePin.Name="MapRoutePin" routePin.AnchorPoint=Vector2.new(.5,.5) routePin.ZIndex=5
        routePin.BackgroundColor3=rgb(ink) routePin.BackgroundTransparency=.05 routePin.Visible=false
        local pinCorner=Instance.new("UICorner") pinCorner.CornerRadius=UDim.new(.5,0) pinCorner.Parent=routePin
        local pinRim=Instance.new("UIStroke") pinRim.Color=rgb(0xFFB03A) pinRim.Thickness=2 pinRim.ApplyStrokeMode=Enum.ApplyStrokeMode.Border pinRim.Parent=routePin
        local routeScale=Instance.new("UIScale") routeScale.Parent=routePin
        local wayLines={}
        local function route()
            for _,f in ipairs(wayLines) do f:Destroy() end table.clear(wayLines)
            routePin.Visible=false
            if not L.nav then return end
            if byId[L.nav.id]~=L.nav then
                local px,py=place(L.nav.p.X,L.nav.p.Z)
                routePin.Position=UDim2.fromOffset(px,py) routePin.Text=mark(L.nav) routePin.TextSize=markSize(L.nav) routePin.Visible=true
            end
            local x,zz=mapWhere()
            local pts=trace(x,zz,L.nav.p.X,L.nav.p.Z)
            for i=1,#pts-1 do
                local x0,y0=place(pts[i][1],pts[i][2]) local x1,y1=place(pts[i+1][1],pts[i+1][2])
                local len=math.sqrt((x1-x0)^2+(y1-y0)^2)
                local f=box(sheet,(x0+x1)/2,(y0+y1)/2,len+5,5,0xFFB03A,0,3) f.AnchorPoint=Vector2.new(.5,.5) f.ZIndex=3
                f.Rotation=math.deg(math.atan2(y1-y0,x1-x0)) wayLines[#wayLines+1]=f
            end
        end
        local fit=math.min(viewW/(10300*K),viewH/(6300*K))
        local zoom,ox,oy=math.max(fit,vert and .75 or .95),0,0
        local you
        local function apply()
            zoom=math.clamp(zoom,fit,2.6)
            local w,h=10300*K*zoom,6300*K*zoom
            ox=w<=viewW and (viewW-w)/2 or math.clamp(ox,viewW-w,0)
            oy=h<=viewH and (viewH-h)/2 or math.clamp(oy,viewH-h,0)
            z.Scale=zoom sheet.Position=UDim2.fromOffset(ox,oy)
            for _,i in ipairs(map.icons) do i.scale.Scale=1/zoom end
            routeScale.Scale=1/zoom
            if you then you.scale.Scale=1/zoom end
        end
        local function focus(x,zz) local a,b=place(x,zz) ox,oy=viewW/2-a*zoom,viewH/2-b*zoom apply() end
        -- details of the chosen place
        local touch=math.max(44,math.ceil(40/scale.Scale))
        local titleSize=math.max(17,math.ceil(14/scale.Scale))
        local smallSize=math.max(13,math.ceil(11/scale.Scale))
        local cardW=math.min(viewW-2*pad,math.max(470,math.ceil(300/scale.Scale)))
        local cardH=math.max(112,math.ceil(98/scale.Scale))
        local goW=math.max(114,math.ceil(92/scale.Scale))
        local card=box(view,pad,viewH-cardH-pad,cardW,cardH,ink,.06,16) card.Name="MapPlaceCard" card.ZIndex=9 card.Visible=false card.Active=true
        local cardName=text(card,16,8,cardW-32,titleSize+8,"",titleSize,paper,nil,Enum.Font.GothamBlack)
        local infoY=titleSize+18
        local cardInfo=text(card,16,infoY,cardW-goW-44,cardH-infoY-8,"",smallSize,dim) cardInfo.TextWrapped=true cardInfo.TextYAlignment=Enum.TextYAlignment.Top cardInfo.TextTruncate=Enum.TextTruncate.None
        local chosen,visibility
        local cardGo=button(card,cardW-goW-12,math.max(infoY,cardH-touch-12),goW,touch,"МАРШРУТ",smallSize,0xFFB03A,0x14181F,function()
            if L.job and L.job.phase=="ride" and chosen==L.jobNav then L.cancelJob()
            elseif L.nav==chosen then L.go(nil) else L.go(chosen,true) end
            L.pick(chosen)
        end) cardGo.Name="MapRoute"
        function L.pick(s)
            chosen=s
            card.Visible=s~=nil
            if not s then return end
            local x,zz=mapWhere()
            local d=math.sqrt((s.p.X-x)^2+(s.p.Z-zz)^2)*.28
            cardName.Text=mark(s).."  ·  "..(s.name or "МАРШРУТ")
            local extra=""
            if s.kind=="home" and s.flat then extra=owned(s.flat.id) and "ВАША. " or s.price>0 and "Цена "..cash(s.price)..". " or "Бесплатно. "
            elseif s.kind=="home" then extra="ДОМОЙ. "
            elseif s.kind=="guest" then extra="В ГОСТИ. "
            elseif L.saved[s.kind] then extra=starsOf(s).."  " end
            cardInfo.Text=string.format("%s%s  •  %d м",extra,s.desc or "",d)
            cardGo.Text=L.job and L.job.phase=="ride" and s==L.jobNav and "ОТМЕНИТЬ" or L.nav==s and "УБРАТЬ" or "МАРШРУТ"
            route() map.lastNav=L.nav if visibility then visibility() end
        end
        for _,s in ipairs(spots) do
            local x,y=place(s.p.X,s.p.Z)
            local iconSize=math.max(30,math.ceil(27/scale.Scale))
            local b=box(sheet,x,y,iconSize,iconSize,0x0E141C,.05,99,"TextButton") b.AnchorPoint=Vector2.new(.5,.5) b.ZIndex=4
            b.Name="MapIcon_"..s.id b.Text=mark(s) b.TextSize=markSize(s) b.Font=Enum.Font.GothamBold b.TextColor3=rgb(paper) b.Selectable=false
            local st=Instance.new("UIStroke") st.Color=rgb(s.kind=="home" and owned(s.flat.id) and 0xFFD24A or s.color) st.Thickness=2 st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border st.Parent=b
            local sc=Instance.new("UIScale") sc.Parent=b
            map.icons[#map.icons+1]={b=b,scale=sc,s=s}
            b.Activated:Connect(function() if not map or map.moved then return end L.pick(s) end)
        end
        do
            local b=box(sheet,0,0,34,34,ink,1) b.AnchorPoint=Vector2.new(.5,.5) b.ZIndex=6
            local see=Radar.fan(b,52,5) see.Position=UDim2.fromScale(.5,.5)
            local t=Radar.arrow(b,36,0xFFFFFF,6) t.Position=UDim2.fromScale(.5,.5)
            local sc=Instance.new("UIScale") sc.Parent=b
            you={b=b,t=t,scale=sc,see=see}
        end
        -- Filter on demand, not in the frame loop: all original points remain in the catalog.
        -- Nearby is a 12-place snapshot (distance sorted, stable id tie-break). The active route
        -- is always visible even when the selected category excludes its destination.
        local lx,ly=vert and pad or viewW+2*pad,vert and viewH+2*pad or pad
        local sideH=H-ly-pad
        local side=box(m,lx,ly,listW,sideH,ink,.05,18) side.Name="MapPanel"
        local closeW=math.max(100,math.ceil(64/scale.Scale))
        local gearW=touch
        text(side,14,10,listW-closeW-gearW-44,touch,(listW-closeW-gearW-44)*scale.Scale>=145 and "КАРТА ГОРОДА" or "КАРТА",titleSize,paper,nil,Enum.Font.GothamBlack)
        button(side,listW-closeW-10,10,closeW,touch,"ЗАКРЫТЬ",smallSize,line,paper,function() L.close() end).Name="MapClose"
        button(side,listW-closeW-gearW-18,10,gearW,touch,"⚙",titleSize,line,paper,function() L.close() if G.estate then G.estate.settings() end end).Name="MapSettings"
        local top=touch+18
        local nearW=math.floor((listW-32)*.43)
        local filterW=listW-nearW-32
        local filterButton,nearButton,chooseFilter
        filterButton=button(side,12,top,filterW,touch,"",smallSize,line,paper,function() L.toggleMapFilters() end)
        filterButton.Name="MapCategory"
        nearButton=button(side,20+filterW,top,nearW,touch,"РЯДОМ",smallSize,line,paper,function() chooseFilter(L.mapFilter=="near" and "all" or "near") end)
        nearButton.Name="MapNearby"
        top+=touch+8
        local listTop=top
        local wanted=L.orders() local orderBanner
        if #wanted>0 then
            local o=box(side,12,top,listW-24,58,0x2A1B12,0,12) o.Name="MapOrderBanner" orderBanner=o
            text(o,12,5,listW-50,20,"СКУПЩИК ИЩЕТ  •  +60% К ЦЕНЕ",12,0xFFB66B,nil,Enum.Font.GothamBlack)
            local names={} for _,i in ipairs(wanted) do names[#names+1]=(Motors[i].title or "").." "..(Motors[i].series or "") end
            local t=text(o,12,24,listW-48,32,table.concat(names,"  •  "),12,paper) t.TextWrapped=true t.TextYAlignment=Enum.TextYAlignment.Top t.TextTruncate=Enum.TextTruncate.None
            top+=66
        end
        local list=box(side,8,top,listW-16,sideH-top-10,ink,1,nil,"ScrollingFrame") list.Name="MapPlaces"
        list.ScrollBarThickness=4 list.ScrollingDirection=Enum.ScrollingDirection.Y
        local menu=box(side,8,top,listW-16,sideH-top-10,panel,0,12,"ScrollingFrame") menu.Name="MapFilters"
        menu.Visible=false menu.ScrollBarThickness=4 menu.ScrollingDirection=Enum.ScrollingDirection.Y
        local groups={"ДОМА","ПОДРАБОТКИ","УГОН","АКТИВНОСТИ","ГОРОД","МАГАЗИНЫ"}
        local categories={{"all","ВСЕ МЕСТА"},{"ДОМА","ДОМА"},{"ПОДРАБОТКИ","РАБОТА"},{"УГОН","УГОН"},{"АКТИВНОСТИ","ДОСУГ"},{"ГОРОД","ГОРОД"},{"МАГАЗИНЫ","МАГАЗИНЫ"}}
        local filters={}
        local labels={near="РЯДОМ"} for _,f in ipairs(categories) do labels[f[1]]=f[2] end
        local chosenSet={}
        visibility=function()
            for _,i in ipairs(map.icons) do
                local active=i.s==L.nav
                i.b.Visible=chosenSet[i.s] or active i.b.ZIndex=active and 5 or 4
            end
        end
        local function closeFilters()
            menu.Visible=false list.Visible=true
        end
        function map.toggleFilters()
            menu.Visible=not menu.Visible list.Visible=not menu.Visible
            if menu.Visible then menu.CanvasPosition=Vector2.zero end
        end
        local function refreshRows()
            list:ClearAllChildren() list.CanvasPosition=Vector2.zero
            table.clear(chosenSet)
            local x0,z0=mapWhere()
            local y=0
            local rowH=touch
            local function dist(s) return (s.p.X-x0)^2+(s.p.Z-z0)^2 end
            local function row(s)
                chosenSet[s]=true
                local r=button(list,4,y,listW-34,rowH,"",smallSize,panel,paper,function() focus(s.p.X,s.p.Z) L.pick(s) end)
                r.Name="MapRow_"..s.id
                local iw=math.max(26,math.ceil(23/scale.Scale))
                local dw=math.max(50,math.ceil(42/scale.Scale))
                text(r,8,0,iw,rowH,mark(s),markSize(s),s.color,mid)
                local nameX=iw+13 local rowW=listW-34
                local nameW=math.max(8,rowW-nameX-dw-8)
                local note=s.kind=="home" and (owned(s.flat.id) and "ваша" or s.price>0 and cash(s.price) or "бесплатно") or L.saved[s.kind] and starsOf(s) or s.group=="УГОН" and (s.kind=="shop" and "смена номеров" or "скупка") or s.kind=="taxi" and "такси" or s.kind=="parcel" and "доставка" or ""
                local textH=note~="" and rowH/2 or rowH
                text(r,nameX,0,nameW,textH,s.name,smallSize,paper)
                if note~="" then text(r,nameX,textH,nameW,rowH-textH,note,smallSize-1,s.kind=="home" and owned(s.flat.id) and 0xFFD24A or dim) end
                text(r,rowW-dw-4,0,dw,rowH,math.floor(math.sqrt(dist(s))*.28).." м",smallSize-1,dim,Enum.TextXAlignment.Right)
                y+=rowH+4
            end
            local function heading(g)
                text(list,12,y,listW-48,smallSize+12,g,smallSize,0xFFB03A,nil,Enum.Font.GothamBlack)
                y+=smallSize+12
            end
            if L.mapFilter=="near" then
                local nearest=table.clone(spots)
                table.sort(nearest,function(a,b) local da,db=dist(a),dist(b) return da==db and a.id<b.id or da<db end)
                heading("БЛИЖАЙШИЕ МЕСТА")
                for i=1,math.min(12,#nearest) do row(nearest[i]) end
            else
                for _,group in ipairs(groups) do if L.mapFilter=="all" or L.mapFilter==group then
                    heading(group)
                    for _,s in ipairs(spots) do if s.group==group then row(s) end end
                    y+=6
                end end
            end
            list.CanvasSize=UDim2.fromOffset(0,y+8)
            visibility()
            if chosen and not chosenSet[chosen] and chosen~=L.nav then chosen=nil card.Visible=false end
        end
        chooseFilter=function(key)
            if not labels[key] then return end
            L.mapFilter=key
            filterButton.Text=(key=="near" and labels.all or labels[key]).."  ▾"
            filterButton.BackgroundColor3=rgb(key~="all" and key~="near" and 0xFFB03A or line)
            filterButton.TextColor3=rgb(key~="all" and key~="near" and ink or paper)
            nearButton.BackgroundColor3=rgb(key=="near" and 0xFFB03A or line)
            nearButton.TextColor3=rgb(key=="near" and ink or paper)
            local banner=orderBanner and (key=="all" or key=="УГОН")
            if orderBanner then orderBanner.Visible=not not banner end
            local at=listTop+(banner and 66 or 0)
            for _,pane in ipairs({list,menu}) do pane.Position=UDim2.fromOffset(8,at) pane.Size=UDim2.fromOffset(listW-16,sideH-at-10) end
            for k,b in pairs(filters) do b.BackgroundColor3=rgb(k==key and 0xFFB03A or line) b.TextColor3=rgb(k==key and ink or paper) end
            closeFilters() refreshRows()
        end
        local menuW=listW-16 local tileW=math.floor((menuW-20)/2)
        for i,f in ipairs(categories) do
            local col=(i-1)%2 local ry=math.floor((i-1)/2)
            local b=button(menu,6+col*(tileW+8),6+ry*(touch+8),tileW,touch,f[2],smallSize,line,paper,function() chooseFilter(f[1]) end)
            b.Name="MapFilter_"..f[1] filters[f[1]]=b
        end
        menu.CanvasSize=UDim2.fromOffset(0,math.ceil(#categories/2)*(touch+8)+12)
        chooseFilter(L.mapFilter)
        map.filter=chooseFilter
        local function zoomBy(k)
            local cx,cy=(viewW/2-ox)/zoom,(viewH/2-oy)/zoom
            zoom=math.clamp(zoom*k,fit,2.6) ox,oy=viewW/2-cx*zoom,viewH/2-cy*zoom apply()
        end
        for i,b in ipairs({{"+",function() zoomBy(1.35) end},{"–",function() zoomBy(1/1.35) end},{"◎",function() local x,zz=mapWhere() focus(x,zz) end}}) do
            local q=button(view,viewW-touch-pad,pad+(i-1)*(touch+8),touch,touch,b[1],math.max(22,titleSize),ink,paper,b[2]) q.ZIndex=9 q.Name="MapZoom_"..i
        end
        local drag,from,start
        map.links[#map.links+1]=view.InputBegan:Connect(function(io)
            if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then
                if drag and io.UserInputType==Enum.UserInputType.Touch then return end
                drag=io from=Vector2.new(io.Position.X,io.Position.Y) start=Vector2.new(ox,oy) map.moved=false
            end
        end)
        map.links[#map.links+1]=input.InputChanged:Connect(function(io)
            if not drag then return end
            if io==drag or drag.UserInputType==Enum.UserInputType.MouseButton1 and io.UserInputType==Enum.UserInputType.MouseMovement then
                local d=(Vector2.new(io.Position.X,io.Position.Y)-from)/scale.Scale
                if d.Magnitude>9 then map.moved=true end
                ox,oy=start.X+d.X,start.Y+d.Y apply()
            end
        end)
        map.links[#map.links+1]=input.InputEnded:Connect(function(io) if io==drag then drag=nil local mm=map task.delay(.08,function() mm.moved=false end) end end)
        map.links[#map.links+1]=view.InputChanged:Connect(function(io) if io.UserInputType==Enum.UserInputType.MouseWheel then zoomBy(io.Position.Z>0 and 1.18 or 1/1.18) end end)
        local pinch
        map.links[#map.links+1]=input.TouchPinch:Connect(function(_,k,_,state)
            if state==Enum.UserInputState.Begin then pinch=zoom elseif pinch then drag=nil zoomBy(pinch*k/zoom) end
            if state==Enum.UserInputState.End then pinch=nil end
        end)
        function map.tick()
            if L.nav~=map.lastNav then map.lastNav=L.nav visibility() route() end
            local x,zz,yaw,inside=mapWhere()
            local a,b=place(x,zz)
            you.b.Position=UDim2.fromOffset(a,b) you.t.Rotation=math.deg(yaw)
            exitHint.Visible=inside
            local eye=not inside and street.on and workspace.CurrentCamera.CFrame.LookVector you.see.Visible=eye and true or false if eye then you.see.Rotation=math.deg(math.atan2(eye.X,-eye.Z)) end
        end
        map.tick() apply() local x,zz=mapWhere() focus(x,zz) route()
        if L.nav then L.pick(L.nav) end
    end
    function L.filterMap(key) if map then map.filter(key) end end
    function L.toggleMapFilters() if map then map.toggleFilters() end end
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
        for _,s in ipairs(spots) do if s.kind=="taxi" or s.kind=="parcel" then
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
        hotBox.Visible=h~=nil and not garage and not L.race and not open()
        if not h then return end
        -- on foot the round map is not scaled: keep clear of it on small screens
        if W>H then hotBox.Position=UDim2.fromOffset(street.on and math.max(204,146/scale.Scale) or 204,92) end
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
        local s=byId[id]
        local t=Life.tracks[s.track]
        local path=Life.path(R,t)
        local gates={}
        local total=path.len*t.laps+30
        local n=math.max(6,math.floor(total/235))
        for i=1,n do local x,z,yaw=Life.at(path,total*i/n) gates[i]={x=x,y=0,z=z,yaw=yaw} end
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
        if garage then if L.race then raceEnd(true) end if map then L.close() end return end
        local x,z,yaw,y=where()
        local foot=street.on
        raceTick()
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
            local text,fn=G.estate.offer(x,z)
            if text then label=text L.action=fn end
        end
        if not label and G.career and not open() and not r and not visiting then -- R55: the people of the stories
            local text,fn,service=G.career.offer(x,z,y,v)
            if text then label=text L.action=fn if service then L.jobPrompt=true end end
        end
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
