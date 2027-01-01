-- R57 (Claude): the workshop in the car park and the air suspension.
-- One list of upgrades for server and device: finish, carbon on bonnet, boot lid and lower trim, black chrome, rims, calipers,
-- tinted glass, ride height, active suspension. Every step was chosen so that no combination spoils a car: no neon, no wings,
-- no stickers. Bought steps stay bought: they can be put on and taken off for free. Saved in pr.life.mods, shown to everybody
-- through the player's attribute "Mods"; the hopping of the suspension through "Hop".
local Works={}
local sin,cos,pi,abs,max,min=math.sin,math.cos,math.pi,math.abs,math.max,math.min
Works.FORGED="rbxassetid://78788706059130" Works.TWILL="rbxassetid://86080358433627" Works.AIR="rbxassetid://106987916868964"
Works.SLOTS={
    -- R58: what cannot be seen but is felt. The last engine step costs as much as a car and drives like another one.
    {id="engine",name="ДВИГАТЕЛЬ",note="Разгон и максимальная скорость",view=-.42,power=true,opts={{"ЗАВОДСКОЙ",0},{"STAGE 1  •  ПРОШИВКА",8000},{"STAGE 2  •  ТУРБИНЫ",26000},{"STAGE 3  •  КОВАНЫЙ МОТОР",80000},{"МОНСТР  •  ГОНОЧНЫЙ МОТОР",420000}}},
    {id="gear",name="КОРОБКА ПЕРЕДАЧ",note="Быстрее переключается, тяга почти не прерывается",view=-1.2,power=true,opts={{"ЗАВОДСКАЯ",0},{"СПОРТИВНАЯ",7000},{"ГОНОЧНАЯ",24000}}},
    {id="exhaust",name="ВЫХЛОП",note="Громче голос, отстрелы с пламенем при сбросе газа",view=2.75,power=true,opts={{"ЗАВОДСКОЙ",0},{"СПОРТИВНЫЙ",6000},{"ПРЯМОТОК С ОТСТРЕЛАМИ",15000}}},
    {id="brake",name="ТОРМОЗА",note="Короче тормозной путь",view=-1.32,power=true,opts={{"ЗАВОДСКИЕ",0},{"СПОРТИВНЫЕ",5500},{"КАРБОН-КЕРАМИКА",18000}}},
    {id="tyre",name="ШИНЫ",note="Лучше держат в поворотах",view=-1.32,power=true,opts={{"ЗАВОДСКИЕ",0},{"СПОРТИВНЫЕ",4500},{"ПОЛУСЛИКИ",13000}}},
    {id="armour",name="БРОНЯ",note="Пули, взрывы и тараны наносят меньше вреда. Машина становится тяжелее",view=-1.1,power=true,opts={{"БЕЗ БРОНИ",0},{"ПРОТИВООСКОЛЬЧАТАЯ",22000},{"КЛАСС B6",55000},{"КЛАСС B7  •  ПОЛНАЯ",120000}}},
    {id="hand",name="УПРАВЛЕНИЕ",note="Острее руль, меньше сноса на высокой скорости",view=-1.2,power=true,opts={{"ЗАВОДСКОЕ",0},{"СПОРТИВНАЯ ПОДВЕСКА",12000},{"ГОНОЧНАЯ ГЕОМЕТРИЯ",38000}}}, -- R148
    {id="finish",name="ПОКРЫТИЕ",note="Лак по всему кузову, цвет остаётся вашим",view=-.8,opts={{"ГЛЯНЕЦ",0},{"МЕТАЛЛИК",3500},{"САТИН",6500},{"ПЕРЛАМУТР",9000},{"МАТОВЫЙ",12000},{"КЭНДИ",16000}}},
    {id="hood",name="КАПОТ",note="Лёгкий капот, рисунок карбона под лаком",view=-.42,high=true,carbon=true,opts={{"В ЦВЕТ КУЗОВА",0},{"КАРБОН",8000},{"КОВАНЫЙ КАРБОН",14000}}},
    {id="boot",name="КРЫШКА БАГАЖНИКА",note="Хорошо смотрится вместе с капотом",view=2.62,high=true,carbon=true,opts={{"В ЦВЕТ КУЗОВА",0},{"КАРБОН",6000},{"КОВАНЫЙ КАРБОН",11000}}},
    {id="trim",name="СПЛИТТЕР И ДИФФУЗОР",note="Отделка штатных деталей, форма прежняя",view=-.55,carbon=true,opts={{"ЗАВОДСКОЙ",0},{"КАРБОН",9000},{"КОВАНЫЙ КАРБОН",16000},{"САТИНОВЫЙ ГРАФИТ",7500},{"ЧЁРНЫЙ ГЛЯНЕЦ",8500}}},
    {id="chrome",name="ХРОМ",note="Решётка, эмблемы, рамки окон",view=-.6,opts={{"ЗАВОДСКОЙ",0},{"ЧЁРНЫЙ ГЛЯНЕЦ",5000},{"ТЁМНЫЙ ХРОМ",6500},{"ШАМПАНЬ",9000}}},
    {id="rims",name="ДИСКИ",note="Форма остаётся заводской, меняется цвет",view=-1.32,opts={{"ЗАВОДСКИЕ",0},{"ЧЁРНЫЕ",4000},{"ГРАФИТ",4000},{"БРОНЗА",5500},{"СЕРЕБРО",4000},{"ШАМПАНЬ",7000}}},
    {id="cal",name="СУППОРТЫ",note="Видны за спицами",view=-1.32,opts={{"ЗАВОДСКИЕ",0},{"КРАСНЫЕ",2500},{"ЖЁЛТЫЕ",2500},{"СИНИЕ",2500},{"ЧЁРНЫЕ",2500},{"ЗОЛОТЫЕ",4500}}},
    {id="glass",name="СТЁКЛА",note="Из салона видно как раньше",view=-1.1,opts={{"ЗАВОДСКИЕ",0},{"ЛЁГКАЯ ТОНИРОВКА",1500},{"СРЕДНЯЯ",2500},{"ТЁМНАЯ",4000}}},
    {id="light",name="СВЕТ ФАР",note="Видно вечером и ночью",view=-.3,opts={{"ЗАВОДСКОЙ",0},{"ХОЛОДНЫЙ БЕЛЫЙ",2500},{"ТЁПЛЫЙ РЕТРО",2500}}},
    {id="low",name="ПОСАДКА",note="Только внешний вид, управление не меняется",view=-1.57,opts={{"ЗАВОДСКАЯ",0},{"НИЖЕ НА 2 СМ",3000},{"НИЖЕ НА 4 СМ",5500}}},
    -- R148
    {id="run",name="ЗАЩИТА ШИН",note="От пуль и полицейских шипов",view=-1.32,power=true,opts={{"ОБЫЧНЫЕ ШИНЫ",0},{"RUN-FLAT",14000},{"БРОНИРОВАННЫЕ",48000}}},
    {id="size",name="РАЗМЕР КОЛЁС",note="Внедорожные едут по траве и песку как по дороге",view=-1.45,opts={{"ЗАВОДСКОЙ",0},{"+1 ДЮЙМ",4000},{"+2 ДЮЙМА",8500},{"ВНЕДОРОЖНЫЕ",24000},{"МОНСТР-ТРАК",70000}}},
    {id="wing",name="АНТИКРЫЛО",note="Прижимает машину к дороге на скорости",view=2.55,opts={{"БЕЗ КРЫЛА",0},{"СПОЙЛЕР НА КРОМКЕ",7000},{"СПОРТИВНОЕ КРЫЛО",15000},{"КРЫЛО GT",32000}}},
    {id="neon",name="СВЕТ ПОД ДНИЩЕМ",note="Лучше всего видно ночью",view=-1.0,opts={{"НЕТ",0},{"БЕЛЫЙ",9000},{"СИНИЙ",9000},{"БИРЮЗОВЫЙ",9000},{"ФИОЛЕТОВЫЙ",9000},{"КРАСНЫЙ",9000}}},
    {id="upholstery",name="ОБИВКА САЛОНА",note="Цвет обивки, фактура и швы сохраняются",cabin=true,opts={{"ЗАВОДСКАЯ",0},{"ДЫМЧАТЫЙ ГРАФИТ",6000},{"ТЁПЛЫЙ КОНЬЯК",8500},{"ВИННЫЙ ТОН",8500},{"ХОЛОДНЫЙ СЛАНЕЦ",8500}}},
    {id="cabintrim",name="ВСТАВКИ САЛОНА",note="Тон исходных вставок, рисунок сохраняется",cabin=true,opts={{"ЗАВОДСКИЕ",0},{"ДЫМЧАТЫЕ",4000},{"ТЁПЛАЯ БРОНЗА",6500},{"СТАЛЬНОЙ ТОН",6500}}},
    {id="air",name="АКТИВНАЯ ПОДВЕСКА",note="Машина прыгает и танцует: кнопка на экране или клавиша H",view=-1.2,opts={{"ЗАВОДСКАЯ",0},{"ПРЫГАЕТ И ТАНЦУЕТ",35000}}},
}
-- factors on the figures of the car; the gears grow with the top speed
Works.POWER={engine={{1,1},{1.10,1.03},{1.23,1.07},{1.40,1.12},{1.74,1.21}},gear={.145,.095,.05},exhaust={{1,1,0},{1.18,1.2,.2},{1.42,1.35,.55}},brake={1,1.13,1.28},tyre={1,1.045,1.09},
    -- R98: armour: the share of harm that gets through, weight, pull, top speed, how many bullets a side window holds
    -- R148: B6 stands one rocket, B7 two; both can be seen (module Bodykit)
    armour={{1,1,1,1,1},{.7,1.05,.975,.99,2},{.36,1.13,.93,.96,5},{.2,1.24,.86,.91,16}},
    -- R148: grip, how sharply it turns, how fast a skid dies; grip at full speed; grip, pull, top speed, weight, how little soft ground matters
    hand={{1,1,1},{1.035,1.1,1.35},{1.075,1.2,1.8}},wing={0,.02,.04,.07},size={{1,1,1,1,0},{1.01,1,1,1,0},{1.02,.99,1,1.01,.1},{.98,.96,.95,1.06,.55},{.93,.92,.86,1.18,.9}}}
-- saloons, estates and big off-roaders carry plates; light sports cars and convertibles do not
Works.PLATES={sovereign=true,kohinoor=true,regent=true,gelande=true,ironvale=true,braunhof=true,rampart=true,miravo=true,kaban=true,maywald=true,sek=true,stamm=true,lord=true,funfer=true,evo30=true,treff=true,kanzo=true,haul85=true,kyber=true,skyr=true,flugel=true}
-- R148: every body that was measured for them can carry plates; open cars and the army's own armour cannot
local Bodykit=require(script.Parent:WaitForChild("Bodykit")) Works.Bodykit=Bodykit
for _,m in ipairs(require(script.Parent:WaitForChild("Motors"))) do if m.id and m.asset and not m.cannon and not m.armour and Bodykit.fits(m.asset,"armour") then Works.PLATES[m.id]=true end end
function Works.shield(mods) local a=mods and Works.POWER.armour[mods.armour or 1] or Works.POWER.armour[1] return a[1],a[5] end
function Works.tune(m,mods)
    if not m or not mods then return m end
    local P=Works.POWER
    local e,g,x,b,t,a=mods.engine or 1,mods.gear or 1,mods.exhaust or 1,mods.brake or 1,mods.tyre or 1,mods.armour or 1
    local h,w,z=mods.hand or 1,mods.wing or 1,mods.size or 1
    if e==1 and g==1 and x==1 and b==1 and t==1 and a==1 and h==1 and w==1 and z==1 and not mods.run then return m end
    local s=setmetatable({base=m},{__index=m})
    local k=P.engine[e] or P.engine[1]
    s.accel=math.min(m.accel*k[1],math.max(m.accel,126))
    s.top=math.floor(math.min(m.top*k[2],math.max(m.top,412))+.5)
    local q=s.top/m.top
    s.gears={} for i,v in ipairs(m.gears) do s.gears[i]=v*q end
    s.shift=P.gear[g] s.brake=P.brake[b] or 1 s.grip=m.grip*(P.tyre[t] or 1)
    local l=P.exhaust[x] or P.exhaust[1]
    if a>1 then local q=P.armour[a] or P.armour[1] s.mass=math.floor((m.mass or 1550)*q[2]+.5) s.accel*=q[3] s.top=math.floor(s.top*q[4]+.5) end
    s.run=mods.run -- R148
    if h>1 then local q=P.hand[h] or P.hand[1] s.grip*=q[1] s.agile=q[2] s.calm=q[3] end
    if w>1 and Bodykit.fits(m.asset,"wing") then s.press=P.wing[w] end
    if z>1 then local q=P.size[z] or P.size[1] s.grip*=q[1] s.accel*=q[2] s.top=math.floor(s.top*q[3]+.5) s.mass=math.floor((s.mass or 1550)*q[4]+.5) s.soft=q[5] end
    s.loud=l[1]*(1+.05*(e-1)) s.popsK=l[2]*(1+.06*(e-1)) s.popsAdd=l[3]+(e==5 and .15 or 0)
    return s
end
function Works.beam(mods) return mods and (mods.light==2 and Color3.fromRGB(214,230,255) or mods.light==3 and Color3.fromRGB(255,208,142)) or nil end
-- what a step gives, for the panel
function Works.gain(m,slot,opt)
    local a=Works.tune(m,{[slot]=opt})
    if slot=="engine" then return opt>1 and string.format("+%d%% тяги   •   %d км/ч",math.floor((a.accel/m.accel-1)*100+.5),a.top) or m.top.." км/ч"
    elseif slot=="armour" then return opt>1 and string.format("−%d%% урона   •   +%d%% веса",math.floor((1-Works.POWER.armour[opt][1])*100+.5),math.floor((Works.POWER.armour[opt][2]-1)*100+.5)) or ""
    elseif slot=="gear" then return string.format("%.2f с на передачу",Works.POWER.gear[opt])
    elseif slot=="brake" then return opt>1 and string.format("+%d%% к торможению",math.floor((Works.POWER.brake[opt]-1)*100+.5)) or ""
    elseif slot=="hand" then return opt>1 and string.format("+%d%% к остроте руля",math.floor((Works.POWER.hand[opt][2]-1)*100+.5)) or ""
    elseif slot=="run" then return opt==3 and "шипы и пули не страшны" or opt==2 and "половина попаданий мимо" or ""
    elseif slot=="tyre" then return opt>1 and string.format("+%.0f%% к сцеплению",(Works.POWER.tyre[opt]-1)*100) or "" end
end
local GROUP={hand=1,run=3,size=3,wing=2,neon=2,armour=1,engine=1,gear=1,exhaust=1,finish=2,hood=2,boot=2,trim=2,chrome=2,glass=2,light=2,brake=3,tyre=3,rims=3,cal=3,low=3,air=3,upholstery=4,cabintrim=4}
local bySlot={} for _,s in ipairs(Works.SLOTS) do bySlot[s.id]=s s.group=GROUP[s.id] end
Works.slot=bySlot
-- A precolored source UV atlas supports only truthful visible tones, not a new material.
-- Reviewed VXR original source roles use a stronger direct Color multiplier. Keep stable
-- paid option IDs/prices and compact UI rows; omit visually ineffective choices entirely.
local VXR_NAMES={rims={[1]="ЗАВОДСКИЕ",[2]="ЧЁРНЫЙ ТОН",[4]="БРОНЗОВЫЙ ТОН"},
    upholstery={[1]="ЗАВОДСКАЯ",[3]="ТЁПЛЫЙ ТОН",[4]="ВИННЫЙ ТОН",[5]="ХОЛОДНЫЙ СИНИЙ ТОН"},
    cabintrim={[1]="ЗАВОДСКИЕ",[3]="МЕДНЫЙ ТОН",[4]="ХОЛОДНЫЙ ТОН"}}
local VXR_COLORS={rims={[2]={48,48,48},[4]={255,105,24}},
    upholstery={[3]={255,125,55},[4]={235,45,95},[5]={60,160,255}},
    cabintrim={[3]={255,135,55},[4]={100,190,255}}}
local VXR_OPTS,VXR_IDS,SLOT_IDS={},{},{}
for slot,s in pairs(bySlot) do
    local ids={} for i in ipairs(s.opts) do ids[#ids+1]=i end SLOT_IDS[slot]=ids
end
for slot,names in pairs(VXR_NAMES) do
    local opts,ids={},{}
    for i,name in pairs(names) do opts[i]={name,bySlot[slot].opts[i][2]} ids[#ids+1]=i end
    table.sort(ids) VXR_OPTS[slot]=opts VXR_IDS[slot]=ids
end
function Works.options(m,slot)
    local s=bySlot[slot]
    return m and m.asset=="r64_vxr" and VXR_OPTS[slot] or s and s.opts
end
function Works.optionIds(m,slot)
    return m and m.asset=="r64_vxr" and VXR_IDS[slot] or SLOT_IDS[slot]
end
-- carbon only where the model has the panel along its real seam: a torn edge would spoil the whole idea
local CARBON={hood={maywald=true,hai=true,sonder=true,suprema=true,gelande=true,vantor=true,torvane=true,kaveria=true,kanzo=true,miravo=true},
    boot={maywald=true,hai=true,sonder=true,suprema=true,vantor=true,torvane=true,miravo=true}}
local PLAIN={ironvale=true,valor=true,kaban=true,puck=true,kasten=true,stamm=true,lord=true,treff=true,funfer=true,sek=true,evo30=true,carib=true,flugel=true,haul85=true} -- classics keep their metal
-- which meshes of a wheel are the rim and which the brake caliper (measured on the models; names carry the colour)
Works.WHEELS={
 civic={rim={["cccccc"]=true}},
 e46={rim={["a19e82"]=true,["727272"]=true},cal={["0f0f0f"]=true}},
 challenger={rim={["5d5d5d"]=true},cal={["550000"]=true}},
 porsche911={rim={["6d6d6d"]=true}},
 gclass={rim={["cccccc"]=true,["040404"]=true},cal={["ff0000"]=true,["060606"]=true}},
 wraith={rim={["0c0c0c"]=true}},
 coupe={rim={["9ba5ad"]=true}},
 iron={rim={["6f7174"]=true}},
 vantor={rim={["0f0f0f"]=true,["151515"]=true},cal={["111111"]=true}},
 kaveria={rim={["4d5156"]=true,["8d9196"]=true},cal={["1d3f8f"]=true}},
 regent={rim={["45474b"]=true}},
 spectra={rim={["2d2524"]=true}},
 aervelto={rim={["737f8d"]=true,["040506"]=true,["0d1117"]=true}},
 serafina={rim={["3b3b3b"]=true,["000000"]=true},cal={["6c0000"]=true}},
 valor={rim={["dadbd6"]=true},cal={["333334"]=true}},
 torvane={rim={["141417"]=true,["a1846c"]=true}},
 saba={rim={["545353"]=true,["9ea0a8"]=true}},
 phoenix={rim={["9ea0a8"]=true}},
 asti={rim={["545252"]=true,["9ea0a8"]=true}},
 tozzo={rim={["9ea0a8"]=true}},
 kirir={rim={["9ea0a8"]=true}},
 rod={rim={["484545"]=true}},
 canyon={rim={["9ea0a8"]=true}},
 zhiga={rim={["c9ccd0"]=true}},
 maywald={rim={["c9ccd0"]=true},cal={["1b1c1f"]=true}},
 hai={rim={["2a2c30"]=true}},
 sonder={rim={["a9adb3"]=true},cal={["8e1512"]=true}},
 kaban={rim={["b9bdc3"]=true}},
 suprema={rim={["4d5156"]=true,["2a2d32"]=true},cal={["a01412"]=true}},
 -- R88
 puck={rim={["c9ccd0"]=true}},kasten={rim={["9a9ea4"]=true}},stamm={rim={["a4a8ad"]=true}},lord={rim={["b4b9bf"]=true}},
 -- R101
 agerra={rim={["2a2c30"]=true},cal={["9c1512"]=true}},skyr={rim={["a9adb2"]=true}},flugel={rim={["b4b8bd"]=true}},haul85={rim={["b4b8bd"]=true}},bars={rim={["3a3d3a"]=true}},kyber={rim={["3a3c40"]=true}},carib={rim={["c9ccd1"]=true}},
 -- R150
 spirit={rim={["b4b8bd"]=true,["2b2d31"]=true}},impera={rim={["d4b05a"]=true}},wagon71={rim={["e6e2d8"]=true}},pico={rim={["c9ccd0"]=true}},falke={rim={["b4b8bd"]=true},cal={["9c1512"]=true}},titan={rim={["c4c8cd"]=true}},
 -- R161
 roadster={rim={["2b2d31"]=true}},nevara={rim={["b08a4e"]=true},cal={["d8c21c"]=true}},rivolto={rim={["26282c"]=true},cal={["e8a21c"]=true}},tempesta={rim={["1f2124"]=true},cal={["e8a21c"]=true}},kohinoor={rim={["c6cace"]=true}},uno={rim={["1c1d20"]=true},cal={["c8661c"]=true}},
 treff={rim={["b0b4b9"]=true},cal={["2a2c30"]=true}},funfer={rim={["a7abb1"]=true}},sek={rim={["c9ccd1"]=true}},evo30={rim={["a9adb3"]=true}},
}
-- Measured from the existing detailed cabin catalog: never sell a tint for a missing mesh.
local LEGACY_UPHOLSTERY={regent=true,sovereign=true,spectra=true,vantor=true,gelande=true,torvane=true,zuffen=true,kaveria=true,miravo=true,rampart=true,ironvale=true,valor=true,kanzo=true,braunhof=true,aervelto=true,serafina=true,maywald=true,hai=true,sonder=true,kaban=true,suprema=true,
    puck=true,kasten=true,stamm=true,lord=true,treff=true,funfer=true,sek=true,evo30=true,
    agerra=true,skyr=true,flugel=true,haul85=true,bars=true,kyber=true,carib=true,
    spirit=true,impera=true,wagon71=true,pico=true,falke=true,titan=true,r150_titan=true,
    roadster=true,nevara=true,rivolto=true,uno=true,
    tempesta=true,kohinoor=true}
local LEGACY_TRIM={regent=true,sovereign=true,spectra=true,gelande=true,torvane=true,miravo=true,ironvale=true,braunhof=true,serafina=true,maywald=true,hai=true,sonder=true,kaban=true,suprema=true,stamm=true,lord=true,funfer=true,sek=true}
local ROLE_FOR_SLOT={hood="hood",boot="boot",trim="aerotrim",rims="rim",cal="caliper",upholstery="upholstery",cabintrim="cabintrim"}
-- Exact existing imported metal groups (source GLB/atlas reviewed); never recolour the fixed brake backings.
-- The Sirocco group contains bright exhaust outer tips and dark inner tubes in one source atlas.
local SOURCE_CHROME={r63_sirocco={QBRC01_ffffff=true},r63_velaro={SC02_ffffff=true,OLC01_ffffff=true,ORC01_ffffff=true}}
local function sourceChrome(asset,name) local group=SOURCE_CHROME[asset] return group~=nil and group[name]==true end
function Works.fits(m,slot)
    if not m or m.hidden or m.street then return false end
    local s=bySlot[slot]
    if not s then return false end
    if m.fixedLivery and slot=="finish" then return false end
    if m.workshop and ROLE_FOR_SLOT[slot] then return m.workshop[ROLE_FOR_SLOT[slot]]==true end
    if m.workshop and slot=="chrome" then return SOURCE_CHROME[m.asset]~=nil end
    if slot=="upholstery" then return LEGACY_UPHOLSTERY[m.id]==true end
    if slot=="cabintrim" then return LEGACY_TRIM[m.id]==true end
    if CARBON[slot] then return CARBON[slot][m.id]==true end
    if s.carbon then return not PLAIN[m.id] end
    if slot=="exhaust" then return not m.electric end
    if slot=="cal" then local w=Works.WHEELS[m.asset] return w~=nil and w.cal~=nil end
    if slot=="rims" then local w=Works.WHEELS[m.asset] return w~=nil and w.rim~=nil end
    if slot=="armour" then return Works.PLATES[m.id]==true end
    if slot=="wing" then return Bodykit.fits(m.asset,"wing") end
    if slot=="size" or slot=="neon" then return m.asset~=nil and not m.cannon and m.asset~="bastion" and m.asset~="ramp" end
    if slot=="air" then return m.air~=true and m.class==3 end
    return true
end
function Works.price(m,slot,opt)
    local opts=Works.options(m,slot)
    local o=opts and opts[opt]
    if not o then return nil end
    if o[2]==0 then return 0 end
    local k=slot=="air" and 1 or math.clamp((m.price or 0)/120000,.35,2.5)
    return math.max(500,math.floor(o[2]*k/100+.5)*100)
end
function Works.has(m,mods) return m~=nil and (m.air==true or mods~=nil and mods.air==2) end
-- ===================================================================== suspension: height of the body, pitch, roll; wheels leave the ground a little
Works.MODES={"ПРЫГАЕТ","ТАНЦУЕТ"}
local STEPS={{0,1,0},{0,-1,0},{0,1,0},{0,-1,0},{1,0,0},{1,0,0},{0,0,1},{0,0,-1},{0,0,1},{0,0,-1},{.5,1,0},{1.15,0,0}}
function Works.pose(mode,t,power)
    power=power or 1
    if mode==1 then
        local T=.74
        local p=(t/T)%1
        local y=p<.64 and .66*sin(pi*p/.64)^.85 or -.11*sin(pi*(p-.64)/.36)
        return y*power,.018*sin(2*pi*p)*power,0,max(0,y-.46)*power,math.floor(t/T)
    end
    local T=.44
    local n=math.floor(t/T)
    local p=(t/T)%1
    local s=STEPS[n%#STEPS+1]
    local w=sin(pi*p)^.75
    local y=(.62*s[1]+.27*abs(s[2])+.20*abs(s[3]))*w-.07*sin(pi*p*2)*(1-w)
    return y*power,s[2]*.062*w*power,s[3]*.075*w*power,s[1]>1 and max(0,y-.46)*power or 0,n
end
-- ===================================================================== how a part looks
local function strip(p) pcall(function() if p.TextureID~="" then p.TextureID="" end end) end
local function carbon(G,p,opt)
    strip(p)
    local a=p:FindFirstChildOfClass("SurfaceAppearance") if a then a:Destroy() end
    local M=Enum.Material
    p.Material=M.SmoothPlastic p.Transparency=0
    if G.carbonVariants then p.Color=Color3.new(1,1,1) p.MaterialVariant=opt==3 and "NYDForged" or "NYDTwill" p.Reflectance=.1
    else p.Color=opt==3 and Color3.fromRGB(38,40,44) or Color3.fromRGB(27,29,32) p.MaterialVariant="" p.Reflectance=.16 end
end
local RIM={nil,{18,19,22},{74,78,84},{150,108,62},{206,210,216},{196,176,142}}
local CAL={nil,{176,18,20},{224,170,18},{24,74,170},{20,21,24},{184,146,74}}
local TINT={nil,{.18,14,18,24},{.09,9,12,16},{.03,5,6,8}}
-- Source glazing starts much clearer than the legacy showroom glass. Preserve the source tint and
-- offer three genuine, gradual opacity levels rather than jumping to the old almost-black values.
local SOURCE_TINT={nil,{.82,.15},{.60,.32},{.36,.55}}
local SOURCE_METAL={nil,{42,44,48},{136,142,150},{232,203,159}}
local SOURCE_REFLECT={nil,.12,.20,.28}
local function rgb(t,i) return Color3.fromRGB(t[i or 1],t[(i or 1)+1],t[(i or 1)+2]) end
local UP={nil,{64,66,70},{152,106,77},{107,49,59},{74,93,110}}
local CT={nil,{62,62,64},{141,106,76},{93,103,114}}
local AERO={nil,nil,nil,{48,51,55},{15,17,20}}
-- Preserve material, texture ID, normal map and stitching; an image-backed mesh uses a multiplier.
local function tone(p,c)
    if not c then return end
    local a=p:FindFirstChildOfClass("SurfaceAppearance")
    local textured=p:IsA("MeshPart") and p.TextureID~=""
    local color=rgb(c)
    if a or textured then color=color:Lerp(Color3.new(1,1,1),.43) end
    if a then a.Color=color else p.Color=color end
end
-- Paid repaint of a proven SINGLE-COLOR source UV swatch. Retain the original native
-- map instance below the same part; only its direct rendering association is removed.
-- Factory uses the original direct SurfaceAppearance and exact stock texture again.
local FLAT_STOCK="NYDFlatStockAppearance"
local function flatTone(p,e,c)
    if not e.sourceFlatTone or not c then return false end
    local a=p:FindFirstChildOfClass("SurfaceAppearance")
    if a then
        local f=p:FindFirstChild(FLAT_STOCK)
        if not f then f=Instance.new("Folder") f.Name=FLAT_STOCK f.Parent=p end
        if not f:IsA("Folder") then return false end
        a.Parent=f
    end
    strip(p) p.Color=rgb(c)
    return true
end
-- Strong source-only multiplier of the exact reviewed VXR role; never remove its
-- actual texture, normals, roughness, metalness, or stitching. Factory/invalid stays stock.
local function vxrTone(p,slot,opt)
    local t=VXR_COLORS[slot][opt] if not t then return end
    local a=p:FindFirstChildOfClass("SurfaceAppearance")
    if a then a.Color=rgb(t) elseif p:IsA("MeshPart") and p.TextureID~="" then p.Color=rgb(t) end
end
-- All source atlas texels remain: applying a multiplier keeps black inner faces dark while the
-- exposed polished metal changes tone. A uniform replacement would erase those real details.
local function sourceMetal(p,opt)
    local t=SOURCE_METAL[opt] if not t then return end
    local c=rgb(t)
    local a=p:FindFirstChildOfClass("SurfaceAppearance")
    local old=a and a.Color or p.Color
    local tint=Color3.new(old.R*c.R,old.G*c.G,old.B*c.B)
    if a then a.Color=tint else p.Color=tint end
    p.Reflectance=SOURCE_REFLECT[opt]
end
function Works.cabinDress(p,e,m)
    if not m or e.group~="C" then return end
    if e.mat=="leather" or e.mat=="soft" or e.mat=="fabric" then tone(p,UP[m.upholstery or 1])
    elseif e.mat=="wood" or e.mat=="carbon" then
        if e.mat=="carbon" and (m.cabintrim or 1)~=1 then p.MaterialVariant="" p.Reflectance=.08 end -- R94: tinted carbon looks the same on the fitting stand and after the purchase (Cabin:build)
        tone(p,CT[m.cabintrim or 1])
    end
end
local function aero(G,p,opt)
    if opt==2 or opt==3 then carbon(G,p,opt)
    elseif AERO[opt] then tone(p,AERO[opt]) p.MaterialVariant="" p.Material=Enum.Material.SmoothPlastic p.Reflectance=opt==5 and .19 or .02 end
end
function Works.dress(G,p,e,m,asset)
    if not m then return end
    local cat,M=e.cat,Enum.Material
    -- Only explicit source-role suffixes may color the new imported parts.
    local role=p.Name:match("_(%a+)$")
    if role=="upholstery" and cat=="I" then
        local opt=m.upholstery or 1
        if asset=="r64_vxr" then vxrTone(p,"upholstery",opt)
        elseif not flatTone(p,e,UP[opt]) then tone(p,UP[opt]) end
        return
    elseif role=="cabintrim" and cat=="I" then
        local opt=m.cabintrim or 1
        if asset=="r64_vxr" then vxrTone(p,"cabintrim",opt) else tone(p,CT[opt]) end
        return
    elseif role=="aerotrim" and cat=="K" then if (m.trim or 1)>1 then aero(G,p,m.trim) end return
    elseif e.kind=="wheel" and cat=="M" and role=="rim" then
        local opt=m.rims or 1
        if asset=="r64_vxr" then vxrTone(p,"rims",opt)
        elseif not flatTone(p,e,RIM[opt]) then tone(p,RIM[opt]) end
        return
    elseif role=="caliper" and (e.kind=="shell" and cat=="C" or e.kind=="wheel" and cat=="M") then
        -- Measured imported calipers are fixed shell pieces, not rotating spokes.
        if e.sourceCaliper then
            -- VXR's actual housing source atlas is already neutralized. Use the genuine
            -- selected color directly; the separate original pads/backings stay black.
            local t=CAL[m.cal or 1] if t then
                local a=p:FindFirstChildOfClass("SurfaceAppearance") if a then a.Color=rgb(t) else p.Color=rgb(t) end
            end
        else
            local t=CAL[m.cal or 1]
            if not flatTone(p,e,t) then tone(p,t) end
        end
        return
    end
    if e.kind=="wheel" then
        if cat~="M" then return end
        local roles=Works.WHEELS[asset]
        local hex=p.Name:match("_(%x%x%x%x%x%x)")
        if not roles or not hex then return end
        local c=roles.rim[hex] and RIM[m.rims or 1] or roles.cal and roles.cal[hex] and CAL[m.cal or 1]
        if not c then return end
        strip(p) p.Color=rgb(c)
        if roles.rim[hex] then p.Material=M.Metal if G.carVariants then p.MaterialVariant="NYDRim" end p.Reflectance=m.rims==2 and .06 or .04
        else p.Material=M.SmoothPlastic p.MaterialVariant="" p.Reflectance=.1 end
    elseif cat=="P" then
        if e.sourceLivery then return end
        if e.panel=="HD" and (m.hood or 1)>1 then carbon(G,p,m.hood) return end
        if e.panel=="TK" and (m.boot or 1)>1 then carbon(G,p,m.boot) return end
        local f=m.finish or 1
        if f==2 then p.Reflectance=.3
        elseif f==3 then p.MaterialVariant="" p.Material=M.SmoothPlastic p.Reflectance=.02 p.Color=p.Color:Lerp(Color3.new(0,0,0),.08)
        elseif f==4 then p.Color=p.Color:Lerp(Color3.fromRGB(226,232,255),.13) p.Reflectance=.36
        elseif f==5 then p.MaterialVariant="" p.Material=M.Plastic p.Reflectance=0 p.Color=p.Color:Lerp(Color3.new(.09,.09,.1),.16)
        elseif f==6 then local h,s,v=p.Color:ToHSV() p.Color=Color3.fromHSV(h,math.min(1,s*1.28),v*.8) p.Reflectance=.24 end
    elseif cat=="K" then
        if not e.sourceAtlas and not (asset and asset:match("^r63_")) and (e.panel=="BF" or e.panel=="BR") and (m.trim or 1)>1 then aero(G,p,m.trim) end
    elseif cat=="C" and (m.chrome or 1)>1 then
        if e.sourceAtlas then
            if sourceChrome(asset,p.Name) then sourceMetal(p,m.chrome) end
            return
        end
        strip(p) p.Material=M.Metal
        p.Color=m.chrome==2 and Color3.fromRGB(16,17,20) or m.chrome==4 and Color3.fromRGB(205,186,152) or Color3.fromRGB(92,97,104)
        if m.chrome==2 then p.Material=M.SmoothPlastic p.MaterialVariant="" p.Reflectance=.24 else p.Reflectance=.3 end
    elseif cat=="G" and (m.glass or 1)>1 then
        if e.sourceGauge or e.sourceAtlas and not e.sourceGlass then return end
        if e.sourceGlass then
            local t=SOURCE_TINT[m.glass] if not t then return end
            p.Transparency=e.sourceGlass.transparency*t[1]
            p.Color=G.color(e.color):Lerp(Color3.fromRGB(5,6,8),t[2])
        else
            local t=TINT[m.glass] if not t then return end
            strip(p) p.Transparency=t[1] p.Color=rgb(t,2)
        end
    end
end
-- R64 showroom preview: capture the *stock* appearance before any modification on a freshly built rig.
-- Neither mesh geometry nor a PBR map is copied. A lost/replaced SurfaceAppearance forces the old rebuild path.
local function capture(p,e,asset,slot,other,cabin)
    local sa=p:FindFirstChildOfClass("SurfaceAppearance")
    return {p=p,e=e,asset=asset,slot=slot,other=other,cabin=cabin,color=p.Color,material=p.Material,variant=p.MaterialVariant,
        reflect=p.Reflectance,alpha=p.Transparency,texture=p:IsA("MeshPart") and p.TextureID or nil,sa=sa,tint=sa and sa.Color or nil}
end
function Works.capture(p,e,asset)
    local cat,kind,role=e.cat,e.kind,p.Name:match("_(%a+)$")
    local slot,other
    if role=="upholstery" and cat=="I" then slot="upholstery"
    elseif role=="cabintrim" and cat=="I" then slot="cabintrim"
    elseif role=="aerotrim" and cat=="K" then slot="trim"
    elseif kind=="wheel" and cat=="M" and role=="rim" then slot="rims"
    elseif role=="caliper" and (kind=="shell" and cat=="C" or kind=="wheel" and cat=="M") then slot="cal"
    elseif kind=="wheel" and cat=="M" then
        local roles=Works.WHEELS[asset] local hex=p.Name:match("_(%x%x%x%x%x%x)")
        if roles and hex then
            if roles.rim[hex] then slot="rims" end
            if roles.cal and roles.cal[hex] then if slot then other="cal" else slot="cal" end end
        end
    elseif kind~="wheel" and cat=="P" and not e.sourceLivery then
        slot="finish"
        if e.panel=="HD" then other="hood" elseif e.panel=="TK" then other="boot" end
    elseif kind~="wheel" and cat=="K" and not e.sourceAtlas and not (asset and asset:match("^r63_")) and (e.panel=="BF" or e.panel=="BR") then slot="trim"
    elseif kind~="wheel" and cat=="C" and (not e.sourceAtlas or sourceChrome(asset,p.Name)) then slot="chrome"
    elseif kind~="wheel" and cat=="G" then slot="glass" end
    if slot then return capture(p,e,asset,slot,other,false) end
end
function Works.captureCabin(p,e)
    if e.group~="C" then return end
    local slot
    if e.mat=="leather" or e.mat=="soft" or e.mat=="fabric" then slot="upholstery"
    elseif e.mat=="wood" or e.mat=="carbon" then slot="cabintrim" end
    if slot then return capture(p,e,nil,slot,nil,true) end
end
local function restorable(r)
    local p=r.p if not p.Parent then return false end
    local a=p:FindFirstChildOfClass("SurfaceAppearance")
    if a==r.sa then return true end
    -- Only a proven uniform source role may park its exact original map while painted.
    -- Detailed source or legacy maps still must match their original direct instance.
    local f=r.e and r.e.sourceFlatTone and p:FindFirstChild(FLAT_STOCK)
    return a==nil and r.sa~=nil and f~=nil and f:IsA("Folder") and r.sa.Parent==f
end
local function restore(r)
    local p=r.p
    if r.sa and r.sa.Parent~=p then r.sa.Parent=p end
    -- Avoid invalidating unchanged properties and preserve the original texture/normal/roughness maps.
    if p.Material~=r.material then p.Material=r.material end
    if p.MaterialVariant~=r.variant then p.MaterialVariant=r.variant end
    if p.Color~=r.color then p.Color=r.color end
    if p.Reflectance~=r.reflect then p.Reflectance=r.reflect end
    if p.Transparency~=r.alpha then p.Transparency=r.alpha end
    if r.texture~=nil and p.TextureID~=r.texture then p.TextureID=r.texture end
    if r.sa and r.sa.Color~=r.tint then r.sa.Color=r.tint end
end
local COSMETIC={upholstery=true,cabintrim=true,rims=true,cal=true,finish=true,chrome=true,glass=true,trim=true}
local function isCarbon(opt) return opt==2 or opt==3 end
function Works.previewRig(G,rig,motor,old,new)
    -- Only a fresh workshop build provides trustworthy stock snapshots; never operate on a road car.
    if not rig or not rig.kit or not rig.kit.v3 or rig.workshopID~=motor.id or not rig.workshopRecords then return false end
    old=old or {} new=new or {}
    local changed={}
    for k,v in pairs(old) do if v~=new[k] then changed[k]=true end end
    for k,v in pairs(new) do if v~=old[k] then changed[k]=true end end
    local bolted=changed.wing or changed.neon or changed.armour changed.wing,changed.neon,changed.armour=nil,nil,nil -- R148: only what is bolted on changes: the car itself stays
    if bolted and not next(changed) then if not G.kitOwn then return false end G.kitOwn(rig,motor,new) return true end
    for k in pairs(changed) do
        if not COSMETIC[k] or k=="trim" and (isCarbon(old.trim) or isCarbon(new.trim)) then return false end
    end
    local selected,covered={},{}
    local function collect(records)
        for _,r in ipairs(records or {}) do
            if changed[r.slot] or r.other and changed[r.other] then
                if not restorable(r) then return false end
                selected[#selected+1]=r covered[r.slot]=true
                if r.other then covered[r.other]=true end
            end
        end
        return true
    end
    if not collect(rig.workshopRecords) then return false end
    local cabin=rig.cabin
    if (changed.upholstery and not covered.upholstery or changed.cabintrim and not covered.cabintrim) then
        -- Legacy dedicated cockpit: build only its real cabin once, not the whole automobile.
        if not cabin or not cabin:build() or not collect(cabin.workshopRecords) then return false end
    end
    for slot in pairs(changed) do if not covered[slot] then return false end end
    -- No mutations were made until the complete delta was checked. Replay existing dress logic
    -- against the original appearance, not against the last preview, so repeated choices cannot accumulate.
    for _,r in ipairs(selected) do
        restore(r)
        if r.cabin then Works.cabinDress(r.p,r.e,new) else Works.dress(G,r.p,r.e,new,r.asset) end
    end
    if cabin then cabin.mods=new end if bolted and G.kitOwn then G.kitOwn(rig,motor,new) end
    if changed.glass and rig.skin and rig.skin.meta and rig.skin.meta.glazing then rig.skin:camera(rig.skin.inside) end
    return true
end
function Works.lower(m) return m and -.1*((m.low or 1)-1) or 0 end
-- ===================================================================== server: c = {life,byId,owns,Economy,touch,share,note,net,money}
function Works.server(c)
    local W={}
    local function shelf(p,id,make)
        local l=c.life(p)
        if not l then return end
        if type(l.mods)~="table" then if not make then return end l.mods={} end
        if type(l.mods[id])~="table" then if not make then return end l.mods[id]={} end
        local q=l.mods[id]
        q.on=type(q.on)=="table" and q.on or {} q.own=type(q.own)=="table" and q.own or {}
        return q
    end
    -- what the devices are told: only steps that differ from the factory and that the car can carry
    function W.list(p)
        local l,out=c.life(p),{}
        if l and type(l.mods)=="table" then
            for id,q in pairs(l.mods) do
                local _,m=c.byId(id)
                if m and type(q)=="table" and type(q.on)=="table" then
                    local t
                    for slot,opt in pairs(q.on) do
                        if type(opt)=="number" and opt>1 and Works.fits(m,slot) and Works.options(m,slot)[opt] then t=t or {} t[slot]=opt end
                    end
                    if type(q.tag)=="string" and #q.tag<40 then t=t or {} t.tag=q.tag end -- R147: the number plate
                    out[id]=t
                end
            end
        end
        return out
    end
    function W.fit(p,id,slot,opt)
        local _,m=c.byId(id)
        if not m or type(slot)~="string" or type(opt)~="number" or opt%1~=0 or not c.owns(p,id) then return end
        if type(p:GetAttribute("Studio"))~="string" or p:GetAttribute("WorkshopCar")~=id or not Works.fits(m,slot) or not c.canFit(p,id,m) then return end
        if not c.writable(p) then c.net:FireClient(p,"works","temporary",slot,opt,id) return end
        local price=Works.price(m,slot,opt)
        if not price then return end
        local q=shelf(p,id,true)
        if not q then return end
        local key=slot..":"..opt
        if price>0 and not q.own[key] then
            if not c.Economy.spend(p,price,"workshop") then c.net:FireClient(p,"works","cash",slot,opt,id) return end
            q.own[key]=true
        end
        q.on[slot]=opt>1 and opt or nil
        c.touch(p) c.share(p)
        c.net:FireClient(p,"works","done",slot,opt,id)
    end
    function W.owned(p,id) -- for the panel: which steps are paid
        local q=shelf(p,id)
        local out={}
        for k,v in pairs(q and q.own or {}) do if v==true and type(k)=="string" then out[#out+1]=k end end
        c.net:FireClient(p,"works","owned",id,out)
    end
    function W.hop(p,mode)
        local l=c.life(p)
        local id=l and l.car or "kanzo"
        local _,m=c.byId(id)
        local all=W.list(p)
        if mode~=1 and mode~=2 or not c.owns(p,id) or not Works.has(m,all[id]) or p:GetAttribute("OnFoot") then mode=0 end
        if (p:GetAttribute("Hop") or 0)~=mode then p:SetAttribute("HopAt",workspace:GetServerTimeNow()) p:SetAttribute("Hop",mode) end
    end
    return W
end
-- ===================================================================== device: c = {G,ui,player,net,Motors,now,money}
function Works.client(c)
    local G,ui,player,net,Motors=c.G,c.ui,c.player,c.net,c.Motors
    local Http=game:GetService("HttpService") local Market=require(script.Parent:WaitForChild("Market"))
    local K={open=false}
    local memo,made={},{}
    -- look of any player's car, decoded once per change
    function K.of(who,id)
        if who and who~=player and who:GetAttribute("Stolen") then return nil end
        local lent=G.loanOf and G.loanOf(who,id) if lent then return type(lent.mods)=="table" and next(lent.mods) and lent.mods or nil end -- R147: a borrowed car keeps the upgrades of its owner
        local raw=who and who:GetAttribute("Mods")
        if type(raw)~="string" or raw=="" then return nil end
        if memo[who]~=raw then
            memo[who]=raw
            local ok,t=pcall(function() return Http:JSONDecode(raw) end)
            made[who]=ok and type(t)=="table" and t or {}
        end
        local t=made[who][id]
        return type(t)=="table" and t or nil
    end
    game:GetService("Players").PlayerRemoving:Connect(function(p) memo[p]=nil made[p]=nil end)
    function K.mine(id) if G.stolen then return nil end return K.of(player,id) end
    -- ---------- hopping of the own car
    local hop={mode=0,t0=0,power=0,beat=-1}
    K.hop=hop
    local air
    local function sound(vol)
        if not air then
            air=Instance.new("Sound") air.Name="Air suspension" air.SoundId=Works.AIR air.Parent=game:GetService("SoundService")
        end
        if c.muted() then return end
        air.Volume=vol air.PlaybackSpeed=.92+math.random()*.2 air.TimePosition=0 air:Play()
    end
    function K.can(m) return Works.has(m,K.mine(m.id)) end
    function K.cycle(m,speed)
        if not K.can(m) then return end
        if hop.mode==0 and abs(speed or 0)>36 then ui:message("ПОДВЕСКА ПРЫГАЕТ НА МЕСТЕ И ДО 35 КМ/Ч",2.2,c.now()) return end
        K.set((hop.mode+1)%3)
        ui:message(hop.mode==0 and "ПОДВЕСКА   •   КАК ОБЫЧНО" or "ПОДВЕСКА   •   "..Works.MODES[hop.mode],1.6,c.now())
    end
    function K.set(mode,quiet)
        if hop.mode==mode then return end
        if mode>0 then hop.t0=os.clock() hop.beat=-1 end
        hop.last=mode>0 and mode or hop.last
        hop.mode=mode
        if not quiet then net:FireServer("hop",mode) end
    end
    -- every frame: offsets for rig:pose, or nil when the car stands still on its springs
    function K.frame(m,speed,dt,showroom)
        if hop.mode>0 and not showroom and (not K.can(m) or abs(speed)>46) then K.set(0) end
        hop.power+=((hop.mode>0 and 1 or 0)-hop.power)*min(1,dt*(hop.mode>0 and 6 or 5))
        if hop.power<.012 then hop.power=0 hop.air=nil return nil end
        local y,pitch,roll,up,beat=Works.pose(hop.mode>0 and hop.mode or hop.last or 1,os.clock()-hop.t0,hop.power)
        if beat~=hop.beat and hop.mode>0 then hop.beat=beat sound(showroom and .22 or .34) end
        local a=hop.air or {}
        a[1],a[2],a[3],a[4]=y,pitch,roll,up
        hop.air=a
        return a
    end
    -- the same for the cars of other players
    local Players=game:GetService("Players")
    function K.other(uid)
        local p=Players:GetPlayerByUserId(uid)
        local mode=p and p:GetAttribute("Hop") or 0
        if mode~=1 and mode~=2 then return nil end
        local y,pitch,roll,up=Works.pose(mode,max(0,workspace:GetServerTimeNow()-(p:GetAttribute("HopAt") or 0)),1)
        return y,pitch,roll,up
    end
    -- ---------- the panel in the studio, in place of the menu
    local menu=ui.menuFrame
    if not menu then return K end
    local bold,heavy=Enum.Font.GothamBold,Enum.Font.GothamBlack
    local ink,line,paper,dim,ice=Color3.fromRGB(9,13,19),Color3.fromRGB(42,49,60),Color3.fromRGB(245,250,252),Color3.fromRGB(171,189,205),Color3.fromRGB(255,174,84)
    local panel=Instance.new("Frame") panel.Name="Workshop" panel.BackgroundTransparency=1 panel.Size=UDim2.fromOffset(402,567) panel.Visible=false panel.Parent=menu
    local function box(class,parent,x,y,w,h,color,alpha,round)
        local f=Instance.new(class) f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h) f.BackgroundColor3=color or ink f.BackgroundTransparency=alpha or 0 f.Parent=parent
        if round then local r=Instance.new("UICorner") r.CornerRadius=UDim.new(0,round) r.Parent=f end
        return f
    end
    local function text(class,parent,x,y,w,h,msg,size,color,align,font,bg,alpha,round)
        local t=box(class,parent,x,y,w,h,bg or ink,alpha or 1,round)
        t.Font=font or bold t.Text=msg t.TextSize=size t.TextColor3=color or paper t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd
        if class=="TextButton" then t.Selectable=false t.AutoButtonColor=true end
        return t
    end
    local mid=Enum.TextXAlignment.Center
    text("TextLabel",panel,0,44,402,22,"МАСТЕРСКАЯ",14,ice)
    local carName=text("TextLabel",panel,0,62,402,34,"",25,paper,nil,heavy)
    local tabs={}
    for i,name in ipairs({"МОТОР","КУЗОВ","КОЛЁСА","САЛОН"}) do
        tabs[i]=text("TextButton",panel,(i-1)*100,102,97,35,name,14,dim,mid,bold,line,.06,8)
    end
    local prev=text("TextButton",panel,0,142,60,51,"‹",34,paper,mid,heavy,line,.06,12)
    local nextB=text("TextButton",panel,337,142,60,51,"›",34,paper,mid,heavy,line,.06,12)
    local head=text("TextLabel",panel,66,141,265,29,"",18,paper,mid,heavy)
    local count=text("TextLabel",panel,66,171,265,20,"",12,dim,mid)
    local note=text("TextLabel",panel,0,198,397,20,"",12,dim)
    local rows={}
    for i=1,6 do
        local b=text("TextButton",panel,0,222+(i-1)*42,397,39,"",15,paper,nil,bold,line,.12,12)
        local sw=box("ImageLabel",b,9,6,27,27,line,0,8)
        local name=text("TextLabel",b,48,0,216,39,"",14,paper)
        local tag=text("TextLabel",b,268,0,117,39,"",14,dim,Enum.TextXAlignment.Right)
        local edge=Instance.new("UIStroke") edge.Thickness=2 edge.Color=ice edge.Enabled=false edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border edge.Parent=b
        rows[i]={b=b,sw=sw,name=name,tag=tag,edge=edge}
    end
    local buy=text("TextButton",panel,130,480,267,56,"",18,ink,mid,heavy,ice,0,12)
    local back=text("TextButton",panel,0,480,122,56,"НАЗАД",15,paper,mid,bold,line,.06,12)
    local cash=text("TextLabel",panel,0,541,397,22,"",13,dim)
    local m,slots,at,pick,paid,hidden,waiting
    local function on(slot)
        local t=K.mine(m.id) local opt=t and t[slot] or 1
        local opts=Works.options(m,slot)
        return opts and opts[opt] and opt or 1
    end
    local function money(n) return "$"..tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    local SW={
        light={{235,238,240},{214,230,255},{255,208,142}},finish={{60,90,130},{72,108,156},{70,86,108},{150,170,210},{44,52,62},{24,66,132}},chrome={{214,218,224},{18,19,22},{92,97,104},{205,186,152}},rims={{150,154,160},{18,19,22},{74,78,84},{150,108,62},{206,210,216},{196,176,142}},
        upholstery={{132,123,111},UP[2],UP[3],UP[4],UP[5]},cabintrim={{132,123,111},CT[2],CT[3],CT[4]},trim={{96,98,102},nil,nil,AERO[4],AERO[5]},
        neon={{44,52,62},{238,244,255},{47,123,255},{24,224,208},{164,60,255},{255,42,60}},
        cal={{110,114,120},{176,18,20},{224,170,18},{24,74,170},{20,21,24},{184,146,74}},glass={{120,136,150},{70,82,94},{38,45,52},{10,12,14}}}
    -- Representative RGB from area-weighted actual source UV texel samples after the reviewed
    -- strong palette. Swatches remain descriptive, not a claim of exact native PBR pixels.
    local VXR_SW={rims={[1]={80,80,80},[2]={15,15,15},[4]={80,33,8}},
        upholstery={[1]={38,43,50},[3]={38,21,11},[4]={35,8,19},[5]={9,27,50}},
        cabintrim={[1]={79,67,51},[3]={79,36,11},[4]={31,50,51}}}
    local FLAT_SW={r63_sirocco={rims={128,131,135},cal={253,30,0},upholstery={61,30,1}},
        r63_velaro={rims={135,138,140},cal={180,35,27},upholstery={40,40,43}}}
    local function owns(slot,opt) return Works.price(m,slot,opt)==0 or paid[slot..":"..opt]==true end
    local function preview() -- the car shows the step under the finger before it is paid
        local s=slots[at]
        local t={} for k,v in pairs(K.mine(m.id) or {}) do t[k]=v end
        t[s.id]=pick>1 and pick or nil
        local previous=G.mods
        G.mods=t G.workshopCabin=s.cabin==true
        if not c.preview(t,previous) then c.respawn(true) end
        if c.engineView then c.engineView(s.id=="engine" and m.asset=="r63_sirocco") end
        if s.id=="exhaust" and pick>1 and c.shot then c.shot(pick) end
        if s.id=="air" and pick==2 then K.set(2,true) else K.set(0,true) end
    end
    local function draw()
        local s=slots[at]
        carName.Text=(m.title or m.name).." "..m.series
        head.Text=m.asset=="r64_vxr" and s.id=="cabintrim" and "АКЦЕНТЫ САЛОНА" or s.name
        do local t={} for k,o in pairs(K.mine(m.id) or {}) do t[k]=o end t[s.id]=pick local q,n=Market.style(t) -- R148: how far the car is finished: on the yard it sells dearer
            count.Text=at.." / "..#slots.."   •   "..(q.name~="" and q.name or "СТИЛЬ").."  "..n.." ИЗ "..(n>=10 and 15 or n>=7 and 10 or n>=4 and 7 or 4) end note.Text=s.power and pick>1 and Works.gain(m,s.id,pick) or s.note
        if s.id=="engine" and G.workshopEngine and pick==1 then note.Text=G.workshopEngineDetailed and "Осмотр V10  •  задняя крышка" or "Осмотр V10  •  исходная геометрия"
        elseif s.id=="chrome" and SOURCE_CHROME[m.asset] then note.Text="Насадки выхлопа, фактура остаётся"
        elseif s.id=="glass" and (m.asset=="r63_sirocco" or m.asset=="r63_velaro" or m.asset=="r64_vxr") then note.Text="Три оттенка снаружи и из салона"
        elseif m.asset=="r64_vxr" and VXR_OPTS[s.id] then
            note.Text=s.id=="cabintrim" and "Тон небольших заводских деталей • фактура остаётся" or "Тон родного материала • фактура остаётся"
        end
        for i,tab in ipairs(tabs) do
            local available=false for _,q in ipairs(slots) do if q.group==i then available=true break end end
            tab.Visible=available tab.BackgroundColor3=i==s.group and ice or line tab.TextColor3=i==s.group and ink or dim
        end
        local cur=on(s.id)
        local opts,ids=Works.options(m,s.id),Works.optionIds(m,s.id)
        for i,r in ipairs(rows) do
            local opt=ids[i] local o=opt and opts[opt] r.opt=opt
            r.b.Visible=o~=nil
            if o then
                r.name.Text=o[1]
                r.tag.Text=opt==cur and "УСТАНОВЛЕНО" or owns(s.id,opt) and (o[2]==0 and "" or "ВАШЕ") or money(Works.price(m,s.id,opt))
                r.tag.TextColor3=opt==cur and ice or dim
                r.edge.Enabled=opt==pick
                local q=SW[s.id] and SW[s.id][opt]
                if m.asset=="r64_vxr" and VXR_SW[s.id] then q=VXR_SW[s.id][opt] end
                if opt==1 and FLAT_SW[m.asset] and FLAT_SW[m.asset][s.id] then q=FLAT_SW[m.asset][s.id] end
                if s.id=="chrome" and SOURCE_CHROME[m.asset] and SOURCE_METAL[opt] then q=SOURCE_METAL[opt] end
                r.sw.Image=s.carbon and opt==2 and Works.TWILL or s.carbon and opt==3 and Works.FORGED or ""
                r.sw.Visible=q~=nil or s.carbon==true
                r.sw.BackgroundColor3=q and rgb(q) or s.carbon and opt==1 and c.paint() or line
                r.name.Position=UDim2.fromOffset(r.sw.Visible and 48 or 14,0) r.name.Size=UDim2.fromOffset(r.sw.Visible and 216 or 250,39)
            end
        end
        local price=Works.price(m,s.id,pick)
        local have=player:GetAttribute("Cash")
        local short=not owns(s.id,pick) and type(have)=="number" and have<price
        local temporary=player:GetAttribute("WalletTemporary")==true
        buy.Text=waiting and "..." or pick==cur and "УСТАНОВЛЕНО" or temporary and "СОХРАНЕНИЕ НЕДОСТУПНО" or owns(s.id,pick) and "ПОСТАВИТЬ" or short and "НЕ ХВАТАЕТ  "..money(price-have) or "КУПИТЬ  "..money(price)
        buy.BackgroundColor3=(pick==cur or short or temporary) and line or ice buy.TextColor3=(pick==cur or short or temporary) and dim or ink
        cash.Text=type(have)=="number" and "У ВАС  "..money(have).."   •   купленное меняйте бесплатно" or "Купленное меняйте бесплатно"
    end
    local function go(i)
        at=(i-1)%#slots+1 pick=on(slots[at].id)
        local s=slots[at]
        -- Imported chrome is the actual rear exhaust hardware, not the legacy front grille.
        preview() draw() c.look(s.id=="chrome" and SOURCE_CHROME[m.asset] and 2.62 or s.view,s.high,s.cabin)
    end
    local function pickOption(opt)
        if not K.open or not opt or not Works.options(m,slots[at].id)[opt] then return false end
        pick=opt preview() draw() return true
    end
    for _,r in ipairs(rows) do r.b.Activated:Connect(function() pickOption(r.opt) end) end
    for i,tab in ipairs(tabs) do tab.Activated:Connect(function()
        if K.open then for j,s in ipairs(slots) do if s.group==i then go(j) break end end end
    end) end
    prev.Activated:Connect(function() if K.open then go(at-1) end end)
    nextB.Activated:Connect(function() if K.open then go(at+1) end end)
    local function request()
        if not K.open or waiting or player:GetAttribute("WalletTemporary")==true then return false end
        local s=slots[at] local have=player:GetAttribute("Cash") local price=Works.price(m,s.id,pick)
        if price==nil or pick==on(s.id) or not owns(s.id,pick) and type(have)=="number" and have<price then return false end
        local token={id=m.id,slot=s.id,opt=pick} waiting=token
        net:FireServer("mod",m.id,s.id,pick)
        task.delay(4,function() if waiting==token then waiting=nil if K.open then draw() end end end)
        draw() return true
    end
    buy.Activated:Connect(request)
    function K.show(motor)
        if K.open or not motor or type(player:GetAttribute("Studio"))~="string" or player:GetAttribute("WorkshopCar")~=motor.id then return end
        if motor.workshop and not c.assetReady(motor) then ui:message("МОДЕЛЬ ЕЩЁ НЕ ЗАГРУЗИЛАСЬ",2.5,c.now()) return end
        local list={}
        for group=1,4 do for _,s in ipairs(Works.SLOTS) do if s.group==group and Works.fits(motor,s.id) then list[#list+1]=s end end end
        if #list==0 then return end
        K.open=true m=motor slots=list paid={} hidden={}
        for _,f in ipairs(menu:GetChildren()) do if f:IsA("GuiObject") and f~=panel and f.Visible and f.Position.Y.Offset>30 then hidden[f]=true f.Visible=false end end
        panel.Visible=true
        net:FireServer("modlist",m.id)
        go(1)
    end
    function K.close(silent)
        if not K.open then return end
        K.open=false waiting=nil panel.Visible=false
        for f in pairs(hidden) do f.Visible=true end
        K.set(0,true)
        G.mods=K.mine(m.id) G.workshopCabin=false
        if c.engineView then c.engineView(false,true) end
        if not silent then c.respawn() c.look(nil) end
    end
    back.Activated:Connect(function() K.close() end)
    K.test={slots=function() return slots end,go=go,slot=function(id) for i,s in ipairs(slots) do if s.id==id then go(i) end end end,pick=pickOption,
        request=request,buy=function() local s=slots[at] net:FireServer("mod",m.id,s.id,pick) end}
    local function matching(id,slot,opt)
        return waiting and waiting.id==id and waiting.slot==slot and waiting.opt==opt
    end
    net.OnClientEvent:Connect(function(op,what,a,b,id)
        if op~="works" then return end
        if what=="owned" then
            if K.open and a==m.id and type(b)=="table" then for _,k in ipairs(b) do paid[k]=true end draw() end
        elseif what=="done" then
            if K.open and id==m.id then paid[a..":"..b]=true if matching(id,a,b) then waiting=nil end c.chime() task.defer(function() if K.open then draw() end end) end
        elseif what=="busy" and K.open and id==m.id then
            if matching(id,a,b) then waiting=nil ui:message("ПОДОЖДИТЕ СЕКУНДУ  •  ДЕНЬГИ НЕ СПИСАНЫ",1.8,c.now()) draw() end
        elseif (what=="cash" or what=="temporary") and K.open and id==m.id and (not waiting or matching(id,a,b)) then
            if matching(id,a,b) then waiting=nil end
            ui:message(what=="temporary" and "СОХРАНЕНИЕ НЕДОСТУПНО" or "НЕ ХВАТАЕТ ДЕНЕГ НА ЭТУ ДОРАБОТКУ",2.4,c.now()) draw()
        end
    end)
    for _,n in ipairs({"Mods","Cash","WalletTemporary"}) do player:GetAttributeChangedSignal(n):Connect(function() if K.open then draw() end end) end
    return K
end
return Works
