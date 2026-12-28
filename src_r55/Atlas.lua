-- R76. The city map: a picture drawn from the city's own plan (tools/map), signs with drawings instead of letters, a legend
-- that opens like a drawer, a mark anywhere on the map. Used by the big map (module Life) and the small one (module Radar).
local Atlas={}
local U,V2=UDim2.fromOffset,Vector2.new
local floor,ceil,min,max,clamp,sqrt=math.floor,math.ceil,math.min,math.max,math.clamp,math.sqrt
local function id(n) return "rbxassetid://"..string.format("%.0f",n) end
Atlas.X0,Atlas.Z0,Atlas.W,Atlas.H=-3100,-1650,10300,6300 -- what the picture shows, in studs from the city's zero point
Atlas.WATER=0x173A52
Atlas.ICONS=95412304926220
Atlas.ALL=107659307256922
Atlas.TILES={["11"]=127429679792188,["12"]=94856073368332,["13"]=118084101761057,["21"]=139797979117811,["22"]=101490151606517,["23"]=85846748531438,["31"]=116407725075251,["32"]=88572908060387,["33"]=99173603486449,["41"]=137938548586022,["42"]=116848008253679,["43"]=76694492369525,["52"]=93349382480465,["53"]=105922452093097}
Atlas.COLS,Atlas.ROWS=5,3
local names="home dealer arms style bank market coffee burger gems pharmacy fuel bakery shop fence race radar drift jump fish taxi parcel airport heli frame patrol guest cash hide heist market2 mark mycar friend star police eye eyeoff plus minus locate close gear route skull laptop drill bag users lock unlock bomb mask van phone bolt clock check cart chevron down list yacht camera info"
Atlas.CELL={} do local i=0 for n in names:gmatch("%S+") do Atlas.CELL[n]=i i+=1 end end
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
-- what the signs mean: key, name in the legend, drawing, colour, group (the phone opens the map by group), small: a dot from far away
Atlas.KINDS={
    {"home","Дома","home",0x62DC92,"ДОМА"},
    {"heist","Дела","heist",0xFF5E7A,"УГОН"},{"black","Чёрный рынок","market2",0xC9A2FF,"УГОН"},{"burgle","Дома для ограбления","mask",0xFFA24A,"УГОН",true},
    {"bank","Банки","bank",0xF7CB52,"ГОРОД"},{"arms","Оружие","arms",0xFF7A5C,"ГОРОД"},{"dealer","Автосалоны","dealer",0xFFB03A,"ГОРОД"},{"heli","Вертолёты","heli",0x7FDDEC,"ГОРОД"},
    {"airport","Аэропорт","airport",0x7FDDEC,"ГОРОД"},{"park","LUNA SHORE","star",0xFF7FB0,"ГОРОД"},{"food","Рестораны","coffee",0xFFD479,"ГОРОД"},{"style","Одежда и часы","style",0xBE97FF,"ГОРОД"},{"store","Магазины","market",0x57D0A8,"МАГАЗИНЫ"},
    {"shop","Мастерские","shop",0x66B8FF,"УГОН"},{"fence","Скупка машин","fence",0xFF8E62,"УГОН"},
    {"taxi","Такси","taxi",0xFFD04A,"ПОДРАБОТКИ",true},{"parcel","Посылки","parcel",0x5FD3C6,"ПОДРАБОТКИ",true},
    {"race","Гонки","race",0xF2F6FA,"АКТИВНОСТИ"},{"jump","Прыжки с парашютом","jump",0x74DAFF,"АКТИВНОСТИ"},{"drift","Дрифт","drift",0xD998FF,"АКТИВНОСТИ",true},{"radar","Радары","radar",0xFFE06A,"АКТИВНОСТИ",true},{"fish","Рыбалка","fish",0x8CC4FF,"АКТИВНОСТИ",true},
}
local BY={} for i,k in ipairs(Atlas.KINDS) do BY[k[1]]={key=k[1],title=k[2],icon=k[3],color=k[4],group=k[5],small=k[6],order=i} end
Atlas.BY=BY
-- R80: these stay in the city (a camera, signs at a crossing, a bench at the pier) but not on the maps: the owner found the dots confusing
Atlas.QUIET={radar=true,drift=true,fish=true}
local OTHER={story={"star",0xFFC24A},hide={"hide",0x86E58C},frame={"frame",0xE7EDF3},patrol={"patrol",0x74B6FF},guest={"guest",0x62DC92},mark={"mark",0xF06BFF},cash={"cash",0x9BE36C},card={"frame",0xE7EDF3},police={"police",0x74B6FF},car={"mycar",0xFFFFFF}}
local SHOPS={market="market",coffee="coffee",burger="burger",gems="gems",pharmacy="pharmacy",fuel="fuel",bakery="bakery"}
function Atlas.kind(s) return s.kind=="store" and (s.shop=="credit" or s.shop=="trust") and "bank" or s.kind end
function Atlas.look(s) -- drawing and colour of a place
    local k=BY[Atlas.kind(s)]
    if s.house and Atlas.burgle then local n,color=Atlas.burgle(s.house) return n,color,k end
    if k then return k.key=="store" and SHOPS[s.shop] or k.icon,k.color,k end
    local o=OTHER[s.kind] or OTHER.story
    return o[1],o[2]
end
function Atlas.icon(parent,name,size,color)
    local i=Instance.new("ImageLabel") i.BackgroundTransparency=1 i.Image=id(Atlas.ICONS) i.ImageRectSize=V2(128,128)
    local n=Atlas.CELL[name] or Atlas.CELL.star i.ImageRectOffset=V2(n%8*128,floor(n/8)*128)
    i.ImageColor3=rgb(color or 0xFFFFFF) i.AnchorPoint=V2(.5,.5) i.Position=UDim2.fromScale(.5,.5) i.Size=U(size,size) i.Parent=parent
    return i
end
function Atlas.setIcon(i,name,color) local n=Atlas.CELL[name] or Atlas.CELL.star i.ImageRectOffset=V2(n%8*128,floor(n/8)*128) if color then i.ImageColor3=rgb(color) end end
-- The picture on a sheet of K pixels a stud whose left upper corner is x0,z0. near(px a stud on the glass, x0,z0,x1,z1): what
-- is seen now. From far away one picture is enough; near by only the tiles in sight are shown (and fetched).
function Atlas.picture(sheet,K,x0,z0,z)
    local P={tiles={}}
    local ox,oz=(Atlas.X0-x0)*K,(Atlas.Z0-z0)*K
    local function image(a,x,y,w,h,layer)
        local i=Instance.new("ImageLabel") i.BackgroundTransparency=1 i.BorderSizePixel=0 i.Image=id(a) i.ScaleType=Enum.ScaleType.Stretch
        i.Position=U(x,y) i.Size=U(w,h) i.ZIndex=layer i.Parent=sheet return i
    end
    P.all=image(Atlas.ALL,ox,oz,Atlas.W*K,Atlas.H*K,z or 1) P.all.Name="CityPicture"
    local tw,th=Atlas.W/Atlas.COLS,Atlas.H/Atlas.ROWS
    for key,a in pairs(Atlas.TILES) do
        local c,r=tonumber(key:sub(1,1))-1,tonumber(key:sub(2,2))-1
        P.tiles[#P.tiles+1]={a=a,x=Atlas.X0+c*tw,z=Atlas.Z0+r*th,w=tw,h=th}
    end
    function P.near(scale,ax,az,bx,bz)
        local sharp=scale>(P.soft and .1 or .06) -- screens of phones and tablets have two or three real points in one
        for _,t in ipairs(P.tiles) do
            local on=sharp and t.x<bx and t.x+t.w>ax and t.z<bz and t.z+t.h>az
            if on and not t.i then t.i=image(t.a,(t.x-x0)*K,(t.z-z0)*K,t.w*K+.3,t.h*K+.3,(z or 1)+1) end
            if t.i and t.i.Visible~=on then t.i.Visible=on end
        end
    end
    return P
end
-- R97: LUNA SHORE lies west of the picture: drawn with frames in the colours of the map
Atlas.WEST=1650
Atlas.NORTH=2830 Atlas.HILLS={75601527009654,86803495322357} -- R107: the land north of the park: two pictures (tools/map/hills.py), x -2320..0..2320, z -4460..-1570
function Atlas.shore(sheet,K,x0,z0,z)
    local layer=Instance.new("Frame") layer.Name="LunaShore" layer.BackgroundTransparency=1 layer.Size=UDim2.fromScale(1,1) layer.ZIndex=z layer.Parent=sheet
    local function f(ax,az,bx,bz,color,round,order,turn)
        local i=Instance.new("Frame") i.BorderSizePixel=0 i.AnchorPoint=V2(.5,.5) i.Position=U(((ax+bx)/2-x0)*K,((az+bz)/2-z0)*K) i.Size=U((bx-ax)*K,(bz-az)*K) i.BackgroundColor3=rgb(color) i.ZIndex=z+(order or 0) i.Rotation=turn or 0
        if round then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,round*K) u.Parent=i end i.Parent=layer return i
    end
    f(-4545,835,-3375,3145,0xD9C9A0,90) f(-4520,860,-3400,3120,0x86B878,70) f(-3650,2030,-3412,3090,0xE6D3A0,40,1)
    f(-3410,1826,-2930,1874,0xF7F8F9,nil,1) f(-4400,1827,-3400,1873,0xF7F8F9,10,1) f(-4320,2060,-3700,2960,0xC9CDD4,30,1) f(-4463,880,-4417,2980,0x9AA3AF,8,1) f(-4400,900,-4372,3010,0xE4E7EA,8,1)
    local w=f(-3632,1258,-3488,1402,0xF4B6D0,80,2) f(-3622,1268,-3498,1392,0x86B878,70,3) f(-3568,1258,-3552,1402,0xE8486B,nil,4) f(-3632,1322,-3488,1338,0xE8486B,nil,4)
    for i=0,3 do f(-4030,2240+i*120,-3990,2300+i*120,0xFFC24A,6,2) end
    -- R99: the tower, the beach house, the terminal, and SOLITUDE in the sea
    f(-3548,1592,-3452,1688,0xE9ECF0,14,3) f(-3576,2040,-3484,2088,0xE99A86,4,3) f(-3491,916,-3445,944,0xE9ECF0,4,3) f(-3564,931,-3506,989,0x8E98A5,29,2)
    f(-4060-150,4270-156,-4060+150,4270+178,0xE6D3A0,140) f(-4060-112,4270-118,-4060+112,4270+142,0x86B878,105,1) f(-4102,4246,-4018,4294,0xF4F0E6,4,2) f(-4097,4206,-4035,4221,0x4FC3D9,4,2) f(-4087,4337,-4028,4396,0x8E98A5,30,2)
    -- R106: CORAL BAY: the causeway, the beach, the streets, the houses, the villa, the slalom
    f(2935,880,3500,920,0xF7F8F9,nil,1) f(3465,525,5575,1180,0xE6D3A0,60) f(3480,540,5560,956,0xE9DCC6,30,1) f(3480,880,5520,920,0xF7F8F9,10,3) f(3620,672,5320,708,0xF7F8F9,10,3) for _,x in ipairs({3640,4470,5300}) do f(x-17,690,x+17,900,0xF7F8F9,nil,2) end
    f(3540,556,5520,664,0xA9CE8E,20,2) f(3664,716,4444,800,0xA9CE8E,10,2) f(4870,716,5278,864,0xA9CE8E,16,2) for i,x in ipairs({3724,3856,3990,4122,4254,4386}) do f(x-31,814,x+31,858,({0xF2C48E,0xF2DE9E,0x9FD8C4,0xF2A9AE,0xA9CBE8,0xBFA9E2})[i],8,3) end
    f(4510,720,4850,860,0x5B616A,10,3) f(5322,935,5450,1064,0xA9CE8E,16,2) f(5346,987,5422,1033,0xF4F0E6,12,3) f(5366,1040,5414,1058,0x4FC3D9,8,3) f(5483,976,5541,1034,0x8E98A5,29,3) f(4462,955,4478,1307,0xB98D5E,nil,2) f(4438,1263,4502,1307,0xB98D5E,4,2) for _,x in ipairs({3800,3960,4120}) do f(x-4,442,x+4,545,0xB98D5E,nil,2) f(x+7,470,x+19,516,0xF4F6F8,6,2) end
    -- R104: the bridge and the walls of BLACKROCK
    f(-4399,460,-4373,900,0xF7F8F9,nil,1) f(-4480,40,-3980,470,0xA9AE9C,60) f(-4399,94,-4061,386,0xF7F8F9,16,1) f(-4373,120,-4087,360,0xA9AE9C,8,2) f(-4354,136,-4106,344,0x5B616A,4,3) f(-4346,144,-4114,336,0xB9BDBE,2,4) f(-4272,148,-4188,184,0x6E757E,2,5)
    -- R107: the hills
    for i,a in ipairs(Atlas.HILLS) do if a>0 then local p=Instance.new("ImageLabel") p.Name="Hills"..i p.BackgroundTransparency=1 p.BorderSizePixel=0 p.Image=id(a) p.ScaleType=Enum.ScaleType.Stretch p.Position=U((-4640+i*2320-x0)*K,(-4460-z0)*K) p.Size=U(2320*K+.4,2890*K+.4) p.ZIndex=z p.Parent=layer end end
    f(-657,-1574,-623,-1284,0x93A0AD,nil,1) f(883,-1574,917,-1384,0x93A0AD,nil,1)
    return layer
end
-- a round sign with a drawing
function Atlas.sign(parent,name,color,size,class)
    local b=Instance.new(class or "Frame") b.BorderSizePixel=0 b.AnchorPoint=V2(.5,.5) b.Size=U(size,size) b.BackgroundColor3=rgb(color)
    if class then b.Text="" b.AutoButtonColor=false b.Selectable=false end
    local u=Instance.new("UICorner") u.CornerRadius=UDim.new(.5,0) u.Parent=b
    local g=Instance.new("UIGradient") g.Rotation=90 g.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(206,206,214)) g.Parent=b
    local s=Instance.new("UIStroke") s.Color=rgb(0x0B0F15) s.Thickness=max(1.5,size*.075) s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=b
    local i=Atlas.icon(b,name,size*.78,0x10151C) i.Name="Drawing" i.ZIndex=2
    b.Parent=parent
    return b,i,s
end
-- ===================================================================== the big map
-- c: G,R,L,ui helpers box/text/button,base,W,H,scale,spots,byId,player,street,input,where,starsOf,owned,cash,mapWhere,trace,orders,settings
function Atlas.open(c)
    local G,R,L=c.G,c.R,c.L
    local box,text,button=c.box,c.text,c.button
    local W,H,q=c.W,c.H,c.scale.Scale
    local ink,panel,line,paper,dim,amber=0x0C1118,0x18202B,0x2B3645,0xF4F8FC,0x9DB0C2,0xFFB03A
    local mid=Enum.TextXAlignment.Center
    local black=Enum.Font.GothamBlack
    local vert=W<H
    local M={links={},icons={},rows={}}
    local K=.2
    local pad=max(12,ceil(10/q))
    local touch=max(44,ceil(40/q))
    local big,small=max(17,ceil(15/q)),max(13,ceil(11.5/q))
    local function px(x,z) return (x-R.origin-Atlas.X0)*K,(z-Atlas.Z0)*K end
    local root=box(c.base,0,0,W,H,Atlas.WATER,0) root.Name="CityMap" root.Active=true root.ZIndex=5 M.root=root
    -- the picture fills the screen; in the upright position the legend lies under it
    local sideW=vert and W or max(300,min(ceil(262/q),floor(W*.36)))
    local viewH=vert and floor(H*.58) or H
    local seeW=vert and W or W-sideW-pad -- the part of the picture that no panel covers
    local view=box(root,0,0,W,viewH,Atlas.WATER,0) view.Name="MapView" view.ClipsDescendants=true view.Active=true
    local sheet=box(view,0,0,Atlas.W*K,Atlas.H*K,Atlas.WATER,1) sheet.Name="MapSheet"
    local zoomer=Instance.new("UIScale") zoomer.Parent=sheet
    local pic=Atlas.picture(sheet,K,Atlas.X0,Atlas.Z0,1) pic.soft=G.quality<=2 Atlas.shore(sheet,K,Atlas.X0,Atlas.Z0,1)
    -- names of the quarters, the same size at every zoom
    local quarters={}
    for _,n in ipairs({{"ЦЕНТРАЛЬНЫЙ ПАРК",-500,-700},{"МИДТАУН",-240,1480},{"ВЕСТ-САЙД",-2380,1480},{"LUNA SHORE",-3960,1500},{"MAPLE HILLS",380,-1980},{"SKYLINE DRIVE",-1000,-3080},{"BLACKROCK",-4230,560},{"CORAL BAY",4490,800},{"ИСТ-САЙД",2280,2230},{"ТАЙМС-СКВЕР",-1010,2230},{"ПЛЯЖ",3230,1090},{"LIBERTY FIELD",5600,3480},{"ИСТ-РИВЕР",3620,2350}}) do
        local a,b=(n[2]-Atlas.X0)*K,(n[3]-Atlas.Z0)*K
        local t=text(sheet,a,b,260,24,n[1],max(13,ceil(12/q)),0xEAF2F8,mid,black) t.AnchorPoint=V2(.5,.5) t.ZIndex=3 t.TextTransparency=.12 t.TextTruncate=Enum.TextTruncate.None
        local s=Instance.new("UIStroke") s.Color=rgb(0x16202B) s.Thickness=2 s.Transparency=.35 s.Parent=t
        local k=Instance.new("UIScale") k.Parent=t quarters[#quarters+1]=k
    end
    -- the way
    local way=box(sheet,0,0,1,1,ink,1) way.Name="MapWay" way.ZIndex=4
    local wayLines={}
    local signSize=max(26,ceil(23/q))
    local zoom,ox,oy=1,0,0
    local goal -- {x,y,zoom}: the camera of the map glides there
    local fit=min(seeW/(6150*K),viewH/(6250*K))*.98
    local west,north=Atlas.WEST,Atlas.NORTH local far=min(seeW/((Atlas.W+west)*K),viewH/((Atlas.H+north)*K))
    fit=min(fit,far*2.4)
    local least,most=far*.96,2.7
    local flat,lastZoom=nil,nil
    local function apply()
        zoom=clamp(zoom,least,most)
        local w,h=Atlas.W*K*zoom,Atlas.H*K*zoom
        local m=40 local e=west*K*zoom
        ox=w+e<=seeW and (seeW-w-e)/2+e or clamp(ox,seeW-w-m,m+e) local e2=north*K*zoom oy=h+e2<=viewH and (viewH-h-e2)/2+e2 or clamp(oy,viewH-h-m,m+e2)
        zoomer.Scale=zoom sheet.Position=U(ox,oy)
        local s=zoom*K
        pic.near(s*q,-ox/s+Atlas.X0,-oy/s+Atlas.Z0,(W-ox)/s+Atlas.X0,(viewH-oy)/s+Atlas.Z0)
        if lastZoom~=zoom then
            lastZoom=zoom
            for _,i in ipairs(M.icons) do i.scale.Scale=1/zoom*(i.s==M.chosen and 1.32 or 1) end
            for _,k in ipairs(quarters) do k.Scale=1/zoom end
            for _,f in ipairs(wayLines) do f.Size=U(f.Size.X.Offset,6/zoom) end
            if M.you then M.you.scale.Scale=1/zoom end if M.pin then M.pin.scale.Scale=1/zoom end
            for _,o in pairs(M.others or {}) do o.scale.Scale=1/zoom end
            local f=zoom*q<.95 if f~=flat then flat=f M.refresh() end
        end
    end
    local function glide(x,z,k) -- the place comes to the middle of the free part
        local a,b=px(x,z) k=clamp(k or max(zoom,1.05),least,most)
        goal={x=seeW/2-a*k,y=viewH/2-b*k,k=k}
    end
    M.glide=glide
    -- ---------- signs ----------
    local hidden=L.hiddenKinds or {} L.hiddenKinds=hidden
    local function shown(i)
        if i.s==L.nav or i.s==M.chosen then return true end
        local k=i.kind
        if M.near then return M.near[i.s]==true end
        if L.mapFilter~="all" and L.mapFilter~="near" then return k.group==L.mapFilter and not hidden[k.key] end
        return not hidden[k.key]
    end
    function M.refresh()
        for _,i in ipairs(M.icons) do
            local on=shown(i) if i.kind.key=="burgle" and i.s~=L.nav and i.s~=M.chosen then if flat then on=on and i.s.hub==true elseif i.s.hub then on=false end end if i.b.Visible~=on then i.b.Visible=on end
            local dot=flat and i.kind.small and not i.s.hub and i.s~=L.nav and i.s~=M.chosen and M.openKind~=i.kind.key and L.mapFilter=="all" and not M.near
            if i.dot~=dot then i.dot=dot i.face.Visible=not dot i.b.Size=dot and U(ceil(signSize*.36),ceil(signSize*.36)) or U(signSize,signSize) i.rim.Thickness=dot and 1.4 or max(1.6,signSize*.075) end
            i.b.ZIndex=i.s==M.chosen and 9 or i.s==L.nav and 8 or i.kind.key==M.openKind and 7 or dot and 5 or 6
            i.rim.Color=rgb(i.s==M.chosen and 0xFFFFFF or i.s==L.nav and amber or i.mine and 0xFFE9A8 or 0x0B0F15)
        end
    end
    for _,s in ipairs(c.spots) do if not Atlas.QUIET[s.kind] or s==L.nav then
        local name,color,kind=Atlas.look(s)
        local x,y=px(s.p.X,s.p.Z)
        local b,face,rim=Atlas.sign(sheet,name,color,signSize,"TextButton")
        b.Name="MapIcon_"..s.id b.Position=U(x,y) b.ZIndex=6
        local sc=Instance.new("UIScale") sc.Parent=b
        local i={b=b,scale=sc,s=s,face=face,rim=rim,kind=kind,mine=s.kind=="home" and s.flat and c.owned(s.flat.id)}
        if i.mine then local t=Atlas.sign(b,"check",0xFFD24A,ceil(signSize*.46)) t.Position=UDim2.fromScale(.9,.12) t.ZIndex=3 end
        M.icons[#M.icons+1]=i
        b.Activated:Connect(function() if M.moved then return end L.pick(s) end)
    end end
    -- a goal that is no place of the list (a mission, a hiding place, a mark)
    do
        local b,face=Atlas.sign(sheet,"mark",0xF06BFF,signSize) b.Name="MapRoutePin" b.ZIndex=8 b.Visible=false
        local sc=Instance.new("UIScale") sc.Parent=b M.pin={b=b,face=face,scale=sc}
        local y=box(sheet,0,0,34,34,ink,1) y.AnchorPoint=V2(.5,.5) y.ZIndex=10
        local see=c.Radar.fan(y,58,5) see.Position=UDim2.fromScale(.5,.5)
        local a=c.Radar.arrow(y,max(34,ceil(30/q)),0xFFFFFF,6) a.Position=UDim2.fromScale(.5,.5)
        local s2=Instance.new("UIScale") s2.Parent=y M.you={b=y,t=a,see=see,scale=s2}
        M.others={}
    end
    local function route()
        for _,f in ipairs(wayLines) do f:Destroy() end table.clear(wayLines)
        M.pin.b.Visible=false
        local n=L.nav if not n then return end
        local name,color=Atlas.look(n)
        if c.byId[n.id]~=n then
            local x,y=px(n.p.X,n.p.Z) M.pin.b.Position=U(x,y) M.pin.b.BackgroundColor3=rgb(color) Atlas.setIcon(M.pin.face,name) M.pin.b:SetAttribute("Icon",name) M.pin.b.Visible=true
        end
        local x,z=c.mapWhere()
        local pts=c.trace(x,z,n.p.X,n.p.Z)
        for layer=1,2 do for i=1,#pts-1 do
            local x0,y0=px(pts[i][1],pts[i][2]) local x1,y1=px(pts[i+1][1],pts[i+1][2])
            local len=sqrt((x1-x0)^2+(y1-y0)^2)
            -- R92: off the road (a yard, a park) only dots show where the street is: a solid line went straight through the houses
            local off=i==1 and pts.lead or i==#pts-1 and pts.tail
            if off then if layer==2 then local step=13/zoom for k=1,floor(len/step) do local t=k*step/len local f=box(sheet,x0+(x1-x0)*t,y0+(y1-y0)*t,5/zoom,5/zoom,n.kind=="mark" and 0xF06BFF or amber,.15,99) f.AnchorPoint=V2(.5,.5) f.ZIndex=4 f.Name="MapWayDot" wayLines[#wayLines+1]=f end end
            elseif layer==2 then
                local f=box(sheet,(x0+x1)/2,(y0+y1)/2,len+3,6/zoom,n.kind=="mark" and 0xF06BFF or amber,0,4) f.AnchorPoint=V2(.5,.5) f.ZIndex=4 f.Name="MapWayPart"
                f.Rotation=math.deg(math.atan2(y1-y0,x1-x0)) wayLines[#wayLines+1]=f
                local k=Instance.new("UIStroke") k.Color=rgb(0x2A1D08) k.Thickness=1.5 k.Transparency=.35 k.Parent=f
            end
        end end
    end
    M.route=route
    -- ---------- the chosen place ----------
    local cardW=vert and W-2*pad or min(seeW-3*pad-touch,max(400,ceil(330/q)))
    local cardH=max(104,ceil(92/q))
    local card=box(view,pad,viewH-cardH-pad,cardW,cardH,ink,.05,16) card.Name="MapPlaceCard" card.ZIndex=12 card.Active=true card.Visible=false
    local bar=box(card,0,0,6,cardH,amber,0,3) bar.Size=UDim2.new(0,5,1,-24) bar.Position=U(8,12)
    local iconD=max(44,ceil(38/q))
    local cs,cface=Atlas.sign(card,"home",amber,iconD) cs.Position=U(22+iconD/2,cardH/2)
    local tx=34+iconD
    local goW=max(124,ceil(104/q))
    local nameT=text(card,tx,9,cardW-tx-16,big+6,"",big,paper,nil,black)
    local kindT=text(card,tx,13+big,cardW-tx-goW-22,small+5,"",small,amber,nil,Enum.Font.GothamBold)
    local infoT=text(card,tx,20+big+small,cardW-tx-goW-22,cardH-28-big-small,"",small,dim) infoT.TextWrapped=true infoT.TextYAlignment=Enum.TextYAlignment.Top
    local go=button(card,cardW-goW-10,cardH-touch-10,goW,touch,"",small+1,amber,0x14181F,function()
        local s=M.chosen if not s then return end
        if L.job and L.job.phase=="ride" and s==L.jobNav then L.cancelJob()
        elseif L.nav==s then L.go(nil) if s.kind=="mark" then L.pick(nil) return end else L.go(s,true) end
        L.pick(s)
    end) go.Name="MapRoute"
    function L.pick(s)
        M.chosen=s card.Visible=s~=nil lastZoom=nil
        if not s then M.refresh() apply() route() return end
        local x,z=c.mapWhere() local d=sqrt((s.p.X-x)^2+(s.p.Z-z)^2)*.28
        local name,color,kind=Atlas.look(s)
        cs.BackgroundColor3=rgb(color) Atlas.setIcon(cface,name) bar.BackgroundColor3=rgb(color)
        nameT.Text=s.name or "МАРШРУТ"
        local extra=kind and kind.title or s.kind=="mark" and "Ваша метка" or "Цель"
        if s.kind=="home" and s.flat then extra=c.owned(s.flat.id) and "Ваш дом" or s.price>0 and "Дом  •  "..c.cash(s.price) or s.flat.perk and "Дом  •  особая коллекция" or "Дом  •  бесплатно"
        elseif L.saved[s.kind] then extra..="  "..c.starsOf(s) end
        kindT.Text=string.format("%s  •  %s",extra,d>=1000 and string.format("%.1f км",d/1000) or math.floor(d+.5).." м") kindT.TextColor3=rgb(color)
        infoT.Text=(s.house and Atlas.burgle and select(3,Atlas.burgle(s.house))..". " or "")..(s.desc or "")
        local cancel=L.job and L.job.phase=="ride" and s==L.jobNav
        go.Text=cancel and "ОТМЕНИТЬ" or L.nav==s and "УБРАТЬ" or "МАРШРУТ" go.BackgroundColor3=rgb((cancel or L.nav==s) and line or amber) go.TextColor3=rgb((cancel or L.nav==s) and paper or 0x14181F)
        M.lastNav=L.nav route() M.refresh() apply()
    end
    -- ---------- the legend ----------
    local lx,ly=vert and 0 or W-sideW-pad,vert and viewH or pad
    local sideH=H-ly-(vert and 0 or pad)
    local side=box(root,lx,ly,sideW,sideH,ink,vert and 0 or .07,vert and nil or 18) side.Name="MapPanel" side.ZIndex=11 side.Active=true
    local function round(parent,x,y,name,act,label)
        local b=button(parent,x,y,touch,touch,"",big,line,paper,act) b.Name=label
        Atlas.icon(b,name,touch*.52,paper) return b
    end
    text(side,16,8,sideW-3*touch-50,touch,"КАРТА",big+3,paper,nil,black)
    round(side,sideW-touch-10,8,"close",function() L.close() end,"MapClose")
    round(side,sideW-2*touch-18,8,"gear",function() L.close() if G.estate then G.estate.settings() end end,"MapSettings")
    local nearB=button(side,12,touch+16,floor((sideW-32)*.5),touch,"РЯДОМ",small,line,paper,function() M.filter(L.mapFilter=="near" and "all" or "near") end) nearB.Name="MapNearby"
    local allB=button(side,20+floor((sideW-32)*.5),touch+16,ceil((sideW-32)*.5),touch,"ВСЕ МЕСТА",small,line,paper,function() table.clear(hidden) M.openKind=nil M.filter("all") end) allB.Name="MapCategory"
    local top=2*touch+26
    local list=box(side,6,top,sideW-12,sideH-top-8,ink,1,nil,"ScrollingFrame") list.Name="MapPlaces"
    list.ScrollBarThickness=4 list.ScrollingDirection=Enum.ScrollingDirection.Y list.ScrollBarImageColor3=rgb(0x5A6B7F)
    local counts={} for _,i in ipairs(M.icons) do counts[i.kind.key]=(counts[i.kind.key] or 0)+1 end
    local listW=sideW-24
    local function placeRow(s,y,x0,z0)
        local r=button(list,14,y,listW-14,touch,"",small,0x141B25,paper,function() M.openKind=Atlas.kind(s) L.pick(s) glide(s.p.X,s.p.Z) end) r.Name="MapRow_"..s.id
        local name,color=Atlas.look(s)
        local d=ceil(touch*.52) local g=Atlas.sign(r,name,color,d) g.Position=U(12+d/2,touch/2)
        local dw=max(54,ceil(46/q))
        local note=s.kind=="home" and s.flat and (c.owned(s.flat.id) and "ваш" or s.price>0 and c.cash(s.price) or s.flat.perk and "коллекция" or "бесплатно") or L.saved[s.kind] and c.starsOf(s) or nil
        local nw=listW-14-d-24-dw-6
        text(r,22+d,note and 2 or 0,nw,note and touch/2 or touch,s.name,small,paper)
        if note then text(r,22+d,touch/2-1,nw,touch/2-2,note,small-1,s.kind=="home" and c.owned(s.flat.id) and 0xFFD24A or dim) end
        local m=sqrt((s.p.X-x0)^2+(s.p.Z-z0)^2)*.28
        text(r,listW-14-dw-10,0,dw,touch,m>=1000 and string.format("%.1f км",m/1000) or floor(m).." м",small-1,dim,Enum.TextXAlignment.Right)
    end
    function M.rebuild()
        local at=list.CanvasPosition
        list:ClearAllChildren()
        local x0,z0=c.mapWhere()
        local function dist(s) return (s.p.X-x0)^2+(s.p.Z-z0)^2 end
        local function sorted(t) table.sort(t,function(a,b) local p,r=dist(a),dist(b) return p==r and a.id<b.id or p<r end) return t end
        local y=2
        M.near=nil
        nearB.BackgroundColor3=rgb(L.mapFilter=="near" and amber or line) nearB.TextColor3=rgb(L.mapFilter=="near" and ink or paper)
        allB.BackgroundColor3=rgb(L.mapFilter=="all" and next(hidden)==nil and amber or line) allB.TextColor3=rgb(L.mapFilter=="all" and next(hidden)==nil and ink or paper)
        if L.mapFilter=="near" then
            local t={} for _,s in ipairs(c.spots) do if not Atlas.QUIET[s.kind] then t[#t+1]=s end end sorted(t) M.near={}
            for i=1,min(12,#t) do M.near[t[i]]=true placeRow(t[i],y,x0,z0) y+=touch+5 end
        else
            local want=c.orders()
            if #want>0 and (L.mapFilter=="all" or L.mapFilter=="УГОН") then
                local o=box(list,2,y,listW,small*3+20,0x2A1B12,0,12) o.Name="MapOrderBanner"
                text(o,12,5,listW-20,small+4,"СКУПЩИК ДАЁТ НА 60% БОЛЬШЕ ЗА:",small-1,0xFFB66B,nil,black)
                local t=text(o,12,small+10,listW-20,small*2+8,table.concat(want,"  •  "),small-1,paper) t.TextWrapped=true t.TextYAlignment=Enum.TextYAlignment.Top
                y+=small*3+26
            end
            for _,k in ipairs(Atlas.KINDS) do
                local key=k[1] local n=counts[key]
                if n and (L.mapFilter=="all" or k[5]==L.mapFilter) then
                    local open=M.openKind==key
                    local r=button(list,2,y,listW,touch,"",small,open and 0x27323F or 0x18202B,paper,function()
                        if M.openKind==key then M.openKind=nil else
                            M.openKind=key hidden[key]=nil
                            local t={} for _,i in ipairs(M.icons) do if i.kind.key==key then t[#t+1]=i.s end end sorted(t)
                            L.pick(t[1]) glide(t[1].p.X,t[1].p.Z)
                        end
                        M.rebuild()
                    end) r.Name="MapKind_"..key
                    local d=ceil(touch*.62) local g=Atlas.sign(r,k[3],k[4],d) g.Position=U(10+d/2,touch/2)
                    local off=hidden[key]
                    if off then g.BackgroundTransparency=.6 end
                    text(r,20+d,0,listW-d-20-touch-34,touch,k[2],small+1,off and dim or paper)
                    text(r,listW-touch-36,0,30,touch,tostring(n),small,dim,Enum.TextXAlignment.Right)
                    local e=button(r,listW-touch,0,touch,touch,"",small,ink,paper,function() hidden[key]=not hidden[key] or nil M.rebuild() end) e.Name="MapEye_"..key e.BackgroundTransparency=1
                    Atlas.icon(e,off and "eyeoff" or "eye",touch*.42,off and 0x5A6B7F or 0xC4D2DF)
                    y+=touch+5
                    if open then
                        local t={} for _,i in ipairs(M.icons) do if i.kind.key==key then t[#t+1]=i.s end end
                        for _,s in ipairs(sorted(t)) do placeRow(s,y,x0,z0) y+=touch+4 end
                        y+=4
                    end
                end
            end
        end
        list.CanvasSize=U(0,y+6) list.CanvasPosition=V2(0,min(at.Y,max(0,y+6-list.Size.Y.Offset)))
        M.refresh()
    end
    function M.filter(key)
        local ok=key=="all" or key=="near" for _,k in ipairs(Atlas.KINDS) do ok=ok or k[5]==key end
        if not ok then return end
        L.mapFilter=key
        if M.chosen and M.chosen~=L.nav then M.chosen=nil card.Visible=false end
        M.openKind=nil list.CanvasPosition=V2(0,0) M.rebuild()
    end
    -- ---------- hands ----------
    local function zoomBy(k,at)
        goal=nil at=at or V2(seeW/2,viewH/2)
        local cx,cy=(at.X-ox)/zoom,(at.Y-oy)/zoom
        zoom=clamp(zoom*k,least,most) ox,oy=at.X-cx*zoom,at.Y-cy*zoom apply()
    end
    M.zoomBy=zoomBy
    local bx=seeW-touch-pad
    for i,b in ipairs({{"plus",function() zoomBy(1.4) end},{"minus",function() zoomBy(1/1.4) end},{"locate",function() local x,z=c.mapWhere() glide(x,z,max(zoom,1.25)) end}}) do
        local r=round(view,bx,pad+(i-1)*(touch+8),b[1],b[2],"MapZoom_"..i) r.BackgroundColor3=rgb(ink) r.BackgroundTransparency=.08 r.ZIndex=12
    end
    local exit=text(view,pad,pad,min(seeW-touch-3*pad,ceil(250/q)),max(34,small+16),"ВЫ В ЗДАНИИ: ПОКАЗАН ВЫХОД",small,0xFFD98A,mid,black) exit.Name="MapExitHint" exit.BackgroundTransparency=.12 exit.ZIndex=12 exit.Visible=false
    Instance.new("UICorner",exit).CornerRadius=UDim.new(0,10)
    local hint=text(view,pad,vert and pad or viewH-pad-30,ceil(330/q),30,"НАЖМИТЕ НА КАРТУ, ЧТОБЫ ПОСТАВИТЬ МЕТКУ",max(12,ceil(10.5/q)),0xD5E1EB,nil,Enum.Font.GothamBold) hint.Name="MapHint" hint.ZIndex=11 hint.TextTransparency=.15 hint.TextTruncate=Enum.TextTruncate.None
    local function spot(io) -- where on the map a finger is
        local p=c.input_at and c.input_at(io) or V2(io.Position.X,io.Position.Y)/c.scale.Scale
        return p,(p.X-ox)/zoom/K+Atlas.X0+R.origin,(p.Y-oy)/zoom/K+Atlas.Z0
    end
    function M.mark(x,z) -- a mark of one's own: the way leads there at once
        if L.job and L.job.phase=="ride" then L.say("СНАЧАЛА ЗАВЕРШИТЕ ИЛИ ОТМЕНИТЕ ПОЕЗДКУ  ×",3) return end
        local s={kind="mark",icon="◆",name="МЕТКА",desc="Маршрут проложен. Нажмите в другом месте, чтобы перенести",p=Vector3.new(x,0,z)}
        L.go(s,true) L.pick(s)
    end
    local drag,from,start,speed,lastAt,lastT,downT=nil,nil,nil,V2(),nil,0,0
    local links=M.links
    links[#links+1]=view.InputBegan:Connect(function(io)
        if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then
            if drag and io.UserInputType==Enum.UserInputType.Touch then return end
            goal=nil speed=V2() drag=io from=V2(io.Position.X,io.Position.Y) start=V2(ox,oy) lastAt,lastT,downT=from,os.clock(),os.clock() M.moved=false M.pinched=false
        end
    end)
    links[#links+1]=c.input.InputChanged:Connect(function(io)
        if not drag then return end
        if io==drag or drag.UserInputType==Enum.UserInputType.MouseButton1 and io.UserInputType==Enum.UserInputType.MouseMovement then
            local p=V2(io.Position.X,io.Position.Y) local d=(p-from)/c.scale.Scale
            if d.Magnitude>9 then M.moved=true end
            local t=os.clock() if t>lastT then speed=speed:Lerp((p-lastAt)/c.scale.Scale/max(t-lastT,.004),.5) end lastAt,lastT=p,t
            ox,oy=start.X+d.X,start.Y+d.Y apply()
        end
    end)
    links[#links+1]=c.input.InputEnded:Connect(function(io)
        if io~=drag then return end
        drag=nil
        if not M.moved and not M.pinched and os.clock()-downT<.45 then
            local _,x,z=spot(io) M.tap={x=x,z=z,t=os.clock()+.05} -- a sign under the finger answers first
        end
        if os.clock()-lastT>.08 then speed=V2() end
        task.delay(.08,function() M.moved=false end)
    end)
    links[#links+1]=view.InputChanged:Connect(function(io) if io.UserInputType==Enum.UserInputType.MouseWheel then zoomBy(io.Position.Z>0 and 1.2 or 1/1.2,V2(io.Position.X,io.Position.Y)/c.scale.Scale) end end)
    local pinch
    links[#links+1]=c.input.TouchPinch:Connect(function(at,k,_,state)
        if state==Enum.UserInputState.Begin then pinch=zoom elseif pinch then
            drag=nil M.pinched=true M.tap=nil local m=V2() for _,p in ipairs(at) do m+=V2(p.X,p.Y)/#at end zoomBy(pinch*k/zoom,m/c.scale.Scale)
        end
        if state==Enum.UserInputState.End then pinch=nil end
    end)
    local pick0=L.pick
    L.pick=function(s) M.tap=nil return pick0(s) end
    local clock=os.clock()
    function M.tick()
        local now=os.clock() local dt=clamp(now-clock,0,.1) clock=now
        if M.tap and now>M.tap.t then local p=M.tap M.tap=nil
            local X=p.x-R.origin if X>Atlas.X0-Atlas.WEST and X<Atlas.X0+Atlas.W and p.z>Atlas.Z0-Atlas.NORTH and p.z<Atlas.Z0+Atlas.H then M.mark(p.x,p.z) end
        end
        if L.nav~=M.lastNav then M.lastNav=L.nav route() M.refresh() end
        if goal then
            local k=1-math.exp(-dt*9) zoom+=(goal.k-zoom)*k ox+=(goal.x-ox)*k oy+=(goal.y-oy)*k
            if math.abs(goal.k-zoom)<.002 and math.abs(goal.x-ox)+math.abs(goal.y-oy)<.6 then zoom,ox,oy=goal.k,goal.x,goal.y goal=nil end
            apply()
        elseif not drag and speed.Magnitude>8 then ox+=speed.X*dt oy+=speed.Y*dt speed*=math.exp(-dt*5) apply() end
        local x,z,yaw,inside=c.mapWhere()
        local a,b=px(x,z) M.you.b.Position=U(a,b) M.you.t.Rotation=math.deg(yaw)
        exit.Visible=inside hint.Visible=not card.Visible and not (vert and inside)
        local eye=not inside and c.street.on and workspace.CurrentCamera.CFrame.LookVector M.you.see.Visible=eye and true or false if eye then M.you.see.Rotation=math.deg(math.atan2(eye.X,-eye.Z)) end
        -- the others in the city and the cash truck
        for _,p in ipairs(c.others and c.others() or {}) do
            local o=M.others[p.key]
            if not o then
                local s=Atlas.sign(sheet,p.icon,p.color,ceil(signSize*.86)) s.ZIndex=9 local k=Instance.new("UIScale") k.Scale=1/zoom k.Parent=s
                if p.name then local t=text(s,-60,signSize*.9,signSize+100,small+4,p.name,small,paper,mid) t.TextStrokeTransparency=.3 t.TextTruncate=Enum.TextTruncate.None end
                o={b=s,scale=k} M.others[p.key]=o
            end
            local u,v=px(p.x,p.z) o.b.Position=U(u,v) o.seen=now
        end
        for key,o in pairs(M.others) do if o.seen~=now then o.b:Destroy() M.others[key]=nil end end
    end
    function M.close() L.pick=nil for _,l in ipairs(links) do l:Disconnect() end root:Destroy() end
    zoom=max(fit,vert and 1 or .95) flat=zoom*q<.95
    M.rebuild()
    local x,z=c.mapWhere() local a,b=px(x,z) ox,oy=seeW/2-a*zoom,viewH/2-b*zoom apply() M.lastNav=L.nav route() M.tick()
    if L.nav then L.pick(L.nav) end
    return M
end
return Atlas
