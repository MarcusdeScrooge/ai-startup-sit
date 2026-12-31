-- R59: the weapons themselves: where things are mounted, what fits, what it changes, how it is put together (tool in the
-- hand, picture in first person, weapon on the bench are the same pieces), and the bench of the gun store.
-- Meshes: tools_guns/build.py and kit.py. The origin of a weapon is the middle of its grip, -Z the muzzle, +Y up.
local Guns={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local clamp,min,max,floor,abs,exp,sin,cos,pi=math.clamp,math.min,math.max,math.floor,math.abs,math.exp,math.sin,math.cos,math.pi
Guns.INFO={
 pistol={muz={0,0.3,-0.89},opt={0,0.355,0.03},under={0,0.15,-0.73},mag={0,-0.35,0.09},sight=0.395},
 makarov={muz={0,0.34,-0.78},opt={0,0.395,-0.02},mag={0,-0.34,0.03},sight=0.415},
 m1911={muz={0,0.29,-0.99},opt={0,0.375,-0.02},under={0,0.18,-0.8},mag={0,-0.35,0.08},sight=0.405},
 snub={muz={0,0.245,-1.2},opt={0,0.295,-0.45},sight=0.33},
 taser={muz={0,0.17,-1.18},sight=0.36},
 smg={muz={0,0.362,-1.44},fore={0,0.2,-0.94},opt={0,0.51,-0.32},under={0,0.22,-0.92},side={0.121,0.37,-1.02},sight=0.55,magbox={-0.034,-0.386,-0.769,0.094,0.349,-0.463}},
 thompson={muz={0,0.31,-1.55},fore={0,0.22,-1.13},opt={0,0.345,-0.03},under={0,0.18,-1.13},side={0.057,0.25,-1.13},sight=0.42,magbox={-0.047,-0.474,-0.483,0.044,0.219,-0.303}},
 shotgun={muz={0,0.31,-2.38},fore={0,0.2,-1.42},opt={0,0.36,-0.51},under={0,0.15,-2.08},side={0.049,0.26,-2.11},sight=0.38},
 saiga={muz={0,0.275,-2.31},fore={0,0.3,-1.29},opt={0,0.425,-0.32},under={0,0.17,-1.22},side={0.051,0.31,-1.37},sight=0.49,magbox={-0.044,-0.357,-0.9,0.044,0.195,-0.104}},
 rifle={muz={0,0.31,-2.1},fore={0,0.26,-1.12},opt={0,0.405,-0.5},under={0,0.19,-1.17},side={0.119,0.31,-1.27},sight=0.52,magbox={-0.065,-0.345,-0.628,0.065,0.045,-0.323}},
 ak={muz={0,0.345,-2.26},fore={0,0.34,-1.06},opt={0,0.48,-0.36},under={0,0.27,-1.06},side={0.072,0.36,-1.11},sight=0.52,magbox={-0.056,-0.368,-0.809,0.056,0.34,-0.362}},
 tigr={muz={0,0.218,-2.58},fore={0,0.2,-1.22},opt={0,0.275,-0.42},under={0,0.15,-1.32},side={0.043,0.23,-1.37},sight=0.36,magbox={-0.039,-0.172,-0.684,0.038,0.105,-0.409}},
 polar={muz={0,0.28,-3.01},fore={0,0.17,-1.31},opt={0,0.365,-0.54},under={0,0.11,-1.56},side={0.077,0.2,-1.51},sight=0.55,magbox={-0.077,-0.192,-0.696,0.077,0.21,-0.327}},
 minigun={muz={0,0.33,-4.08},fore={0,-0.05,-1.5},sight=0.98},
 belt={muz={0,0.38,-2.87},fore={0,0.28,-1.17},opt={0,0.535,-0.42},under={0,0.24,-1.87},side={0.045,0.32,-1.37},sight=0.6,magbox={-0.425,-0.334,-0.895,0.414,0.171,-0.57}},
 six={muz={0,0.23,-1.925},fore={0,-0.1,-1.31},opt={0,0.485,-0.65},side={0.082,0.26,-1.35},sight=0.53},
 rocket={muz={0,0.42,-0.72},fore={0,0.12,0.52},opt={0,0.59,0.35},sight=0.69},
 grenade={muz={0,0.22,0},sight=0.02},
 uzi={muz={0,0.36,-1.02},opt={0,0.565,-0.09},mag={0,-0.49,-0.07},sight=0.615,magbox={-0.109,-0.534,-0.209,0.099,-0.419,0.142}},
 obrez={muz={0,0.175,-1.79},fore={0,0.02,-1.07},sight=0.255},
 molotov={muz={0,0.46,-0.05},sight=0.16},
}
Guns.INFO.ar15=Guns.INFO.rifle
Guns.MODEL={ar15="rifle",taser="netgun"} -- R85: sold under another name, the same meshes
-- R145: more names for the counter of the shop and for the lockers of UNIT 9: a twin has the meshes, places and parts of its elder
Guns.TWIN={sp5="smg",tommy="thompson",benelli="shotgun",mk="ak",ar10="rifle",r700="polar",hk416="rifle",breach="shotgun",l115="polar",minimi="belt",netsix="six"}
Guns.DEFAULT={tigr={opt="pso"},ar15={fur="fsan"},sp5={fur="grey"},tommy={fur="waln"},benelli={met="blck"},mk={fur="waln"},ar10={fur="foli"},r700={fur="waln",met="nick"},
    hk416={opt="holo",und="vgrip",side="peq",muz="comp",fur="fsan"},breach={opt="reflex",side="light",fur="bpol"},l115={und="bipod",muz="dtk",fur="fsan"},minimi={opt="holo",und="bipod",side="peq"},netsix={opt="reflex"}}
function Guns.family(kind) return Guns.TWIN[kind] or kind end
local function share(t,self) for k,of in pairs(Guns.TWIN) do if t[k]==nil then t[k]=self and (t[of] or of) or t[of] end end return t end Guns.share=share
share(Guns.INFO) share(Guns.MODEL,true)
Guns.ASSETS={{"g59_kit",104469545583084},{"g59_pistol",94256934041290},{"g59_makarov",81762421308928},{"g59_m1911",93416583105201},{"g59_snub",87713140686596},{"g59_netgun",89666577428138},{"net_dome",136412894486276},{"g59_smg",90613192722419},{"g59_thompson",111752600305041},{"g59_shotgun",94063799842018},{"g59_saiga",94923003744050},{"g59_rifle",124898991152297},{"g59_ak",134656642570836},{"g59_tigr",82089523963224},{"g59_polar",72234521941550},{"g59_belt",106718291601478},{"g59_minigun",105955757843155},{"g59_six",108926625316967},{"g59_rocket",89311005809840},{"g59_grenade",72368204821405},{"g59_uzi",111263971210473},{"g59_obrez",86101219918633},{"g59_molotov",89326820264720}}
-- ===================================================================== sections and what fits where
Guns.SLOTS={{"muz","ДУЛО"},{"opt","ПРИЦЕЛ"},{"mag","МАГАЗИН"},{"und","РУКОЯТЬ"},{"side","ЛАЗЕР И ФОНАРЬ"},{"met","МЕТАЛЛ"},{"fur","НАКЛАДКИ"}}
Guns.STOCK={muz="Без насадки",opt="Открытый прицел",mag="Штатный магазин",und="Без рукояти",side="Ничего",met="Заводское покрытие",fur="Заводские накладки"}
-- t title, d what one gets, p price; the numbers change the weapon (multipliers), zoom is the field of view when aiming
local P={
 silA={t="Глушитель ребристый",d="Почти не слышно, вспышки нет",p=2600,quiet=true,dark=true,kick=.88,damage=.96,range=.95,aim=1.1},
 silB={t="Глушитель тонкий",d="Тише и легче, вспышки нет",p=2100,quiet=true,dark=true,kick=.92,damage=.97,range=.96,aim=1.05},
 pbs={t="Глушитель ПБС-4",d="Самый тихий для АК",p=2800,quiet=true,dark=true,kick=.84,damage=.94,range=.93,aim=1.13},
 silP={t="Глушитель Osprey",d="Большой, очень тихий",p=1500,quiet=true,dark=true,kick=.86,damage=.96,range=.95,aim=1.07},
 silS={t="Глушитель короткий",d="Компактный, без вспышки",p=1100,quiet=true,dark=true,kick=.93,damage=.98,range=.98,aim=1.03},
 fh={t="Пламегаситель",d="Прячет вспышку, кучнее",p=600,dark=true,spread=.92},
 comp={t="Компенсатор",d="Ствол меньше задирает",p=950,kick=.76,spread=1.03},
 dtk={t="Дульный тормоз ДТК",d="Сильнее всех гасит отдачу",p=1250,kick=.68,spread=1.05,aim=1.03},
 rmr={t="Коллиматор RMR",d="Красная точка на затворе",p=900,mark="dot",aim=.95,sharp=.88,zoom=52},
 dot={t="Коллиматор MRO",d="Красная точка, быстрый прицел",p=1100,mark="dot",aim=.93,sharp=.84,zoom=48},
 reflex={t="Открытый коллиматор",d="Широкое окно, точка",p=950,mark="dot",aim=.9,sharp=.88,zoom=50},
 holo={t="Голографический EOTech",d="Кольцо с точкой",p=1500,mark="holo",aim=.95,sharp=.8,zoom=46},
 acog={t="ACOG ×4",d="Четыре крата, красный уголок",p=2400,glass="acog",aim=1.12,sharp=.62,zoom=20},
 acog6={t="Прицел ×6",d="Шесть крат для дальних целей",p=3200,glass="mil",aim=1.22,sharp=.52,zoom=13.5},
 pso={t="ПСО-1 ×4",d="Советский, с угольником",p=1900,glass="pso",aim=1.12,sharp=.6,zoom=20},
 scope={t="Снайперский ×8",d="Для выстрелов через весь квартал",p=4200,glass="mil",aim=1.3,sharp=.44,zoom=10},
 ext={t="Удлинённый магазин",d="",p=1200,reload=1.12,aim=1.04},
 pext={t="Удлинённый магазин",d="",p=900,reload=1.1,aim=1.02},
 drum={t="Барабан",d="",p=2600,reload=1.42,aim=1.14},
 drumR={t="Круглый диск",d="",p=2400,reload=1.4,aim=1.12},
 tube={t="Удлинитель трубки",d="",p=1100,aim=1.03},
 vgrip={t="Вертикальная рукоять",d="Крепче хват, меньше отдача",p=900,kick=.84},
 stub={t="Короткая рукоять",d="Прицеливание быстрее",p=750,kick=.92,aim=.88},
 afg={t="Угловая рукоять",d="Меньше уводит в сторону",p=1000,kick=.9,spread=.92},
 bipod={t="Сошки",d="Присядьте: отдача вдвое меньше",p=1400,rest=.45,aim=1.08},
 peq={t="Лазер",d="Кучнее от бедра",p=1300,hip=.6,laser=true},
 light={t="Фонарь",d="Светит, куда смотрите",p=500,lamp=true},
 plight={t="Фонарь под стволом",d="Светит, куда смотрите",p=400,lamp=true},
}
Guns.PARTS=P
local MET={{"nick","Нержавеющая сталь",700,0xBFC4C9,.06},{"park","Серый фосфат",400,0x55585A,0},{"blck","Чёрный матовый",400,0x1B1D20,0},{"sand","Песочный",600,0x9C8463,0},{"oliv","Олива",600,0x565D45,0},{"brnz","Бронза",900,0x8C6239,.06},{"blue","Синее воронение",1100,0x27426E,.10},{"redm","Красный анод",1100,0x8E2024,.08},{"chrm","Хром",2500,0xE4E8EC,.32},{"gold","Золото",6000,0xDDAA3A,.24}}
local FUR={{"bpol","Чёрный полимер",400,0x1F2124},{"grey","Серый полимер",400,0x5C6166},{"fsan","Песочный полимер",500,0xA38B68},{"foli","Олива",500,0x59614A},{"waln","Орех",800,0x5B3620,true},{"cher","Красное дерево",900,0x6E2A18,true},{"birc","Светлая берёза",800,0xB08A58,true},{"whit","Белый",700,0xD9DBDC},{"redp","Красный",700,0x8C2422},{"navy","Тёмно-синий",700,0x24324C}}
Guns.PAINT={}
for i,r in ipairs(MET) do Guns.PAINT[r[1]]=r P[r[1]]={t=r[2],d="",p=r[3],color=r[4]} end
for i,r in ipairs(FUR) do Guns.PAINT[r[1]]=r P[r[1]]={t=r[2],d="",p=r[3],color=r[4]} end
local AR,RU={"vgrip","stub","afg","bipod"},{"dot","reflex","holo","acog","pso"}
Guns.FIT={
 pistol={muz={"silP","silS","comp"},opt={"rmr"},mag={"pext"},und={"plight"}},
 makarov={muz={"silS","silP"},opt={"rmr"},mag={"pext"}},
 m1911={muz={"silP","silS","comp"},opt={"rmr"},mag={"pext"},und={"plight"}},
 snub={muz={"comp"},opt={"rmr","acog"}},
 smg={muz={"silB","silA","fh","comp"},opt={"reflex","dot","holo"},mag={"ext"},und={"vgrip","stub","afg"},side={"peq","light"}},
 thompson={muz={"comp","silB","fh"},opt={"reflex","dot"},mag={"ext","drumR"},und={"vgrip","stub"},side={"peq","light"}},
 shotgun={muz={"comp","silA"},opt={"reflex","dot","holo"},mag={"tube"},side={"peq","light"}},
 saiga={muz={"dtk","comp","silA"},opt={"reflex","dot","holo","pso"},mag={"ext","drum"},und={"vgrip","stub","afg"},side={"peq","light"}},
 rifle={muz={"silA","silB","fh","comp","dtk"},opt={"reflex","dot","holo","acog","acog6","scope"},mag={"ext","drum"},und=AR,side={"peq","light"}},
 ak={muz={"pbs","silB","dtk","comp","fh"},opt=RU,mag={"ext","drum"},und=AR,side={"peq","light"}},
 tigr={muz={"silB","silA","dtk","fh"},opt={"pso","holo","acog6","scope"},mag={"ext"},und={"bipod","vgrip"},side={"peq","light"}},
 polar={muz={"silA","silB","dtk","comp"},opt={"acog6","acog","holo"},mag={"ext"},und={"bipod","vgrip"},side={"peq","light"}},
 belt={muz={"silA","dtk","fh"},opt={"reflex","dot","holo","acog","pso"},mag={"ext"},und={"bipod","vgrip","stub"},side={"peq","light"}},
 six={opt={"reflex","dot","holo"},side={"peq","light"}},
 rocket={opt={"pso"}},
 minigun={},taser={},grenade={},molotov={},
 uzi={muz={"silP","silS","comp"},opt={"rmr"},mag={"pext"}},obrez={},
}
Guns.FIT.ar15=table.clone(Guns.FIT.rifle)
for k,of in pairs(Guns.TWIN) do Guns.FIT[k]=table.clone(Guns.FIT[of]) end
-- rounds of the bigger magazines
Guns.ROUNDS={pistol={pext=33},makarov={pext=12},m1911={pext=11},smg={ext=40},thompson={ext=40,drumR=50},shotgun={tube=9},saiga={ext=8,drum=20},rifle={ext=40,drum=60},ak={ext=45,drum=75},tigr={ext=15},polar={ext=8},belt={ext=200},uzi={pext=50},ar15={ext=30,drum=60}}
Guns.STOCKSIGHT={polar={glass="mil",zoom=10,sharp=.44,aim=1.25}}
share(Guns.ROUNDS) share(Guns.STOCKSIGHT)
for k,q in pairs({ar10={ext=30,drum=50},r700={ext=8},benelli={tube=9},breach={tube=10},hk416={ext=40,drum=60},l115={ext=8},minimi={ext=300}}) do Guns.ROUNDS[k]=q end
for kind,f in pairs(Guns.FIT) do
    if kind~="taser" and kind~="minigun" and kind~="grenade" and kind~="molotov" then
        local m={} for i,r in ipairs(MET) do m[i]=r[1] end f.met=m
        if kind~="snub" then local q={} for i,r in ipairs(FUR) do q[i]=r[1] end f.fur=q end
    end
end
Guns.WEIGHT={uzi=.8,obrez=.7,ar15=1,pistol=.8,makarov=.8,m1911=.9,snub=1,smg=.9,thompson=1,shotgun=.9,saiga=1.1,rifle=1.1,ak=1.1,tigr=1.3,polar=1.4,belt=1.5,minigun=1.9,six=1.5,rocket=1.5} share(Guns.WEIGHT)
function Guns.price(kind,id) local p=P[id] return p and floor(p.p*(Guns.WEIGHT[kind] or 1)/50+.5)*50 or 0 end
function Guns.fits(kind,slot,id) local f=Guns.FIT[kind] f=f and f[slot] return f~=nil and table.find(f,id)~=nil end
function Guns.slotOf(kind,id) for slot,list in pairs(Guns.FIT[kind] or {}) do if table.find(list,id) then return slot end end end
-- the choice as one short text: "muz:silA,opt:holo" (attribute Fit of the tool)
function Guns.pack(on) local o={} for _,s in ipairs(Guns.SLOTS) do local id=on and on[s[1]] if id then o[#o+1]=s[1]..":"..id end end return table.concat(o,",") end
function Guns.unpack(kind,text)
    local on={} if type(text)~="string" then return on end
    for slot,id in text:gmatch("(%w+):(%w+)") do if Guns.fits(kind,slot,id) then on[slot]=id end end
    return on
end
function Guns.clean(kind,on) local o={} for slot,id in pairs(type(on)=="table" and on or {}) do if type(id)=="string" and Guns.fits(kind,slot,id) then o[slot]=id end end return o end
-- ===================================================================== what the choice does. w is a copy of the weapon's row
function Guns.tune(w,kind,on)
    local base=Guns.STOCKSIGHT[kind]
    w.aim=1 w.sharp=.45 w.zoom=56
    local function apply(p)
        for _,k in ipairs({"kick","damage","range","spread","reload"}) do if p[k] and w[k] then w[k]*=p[k] end end
        if p.aim then w.aim*=p.aim end if p.sharp then w.sharp=.45*p.sharp/.84 end if p.zoom then w.zoom=p.zoom end
        if p.quiet then w.quiet=true end if p.dark then w.dark=true end if p.rest then w.rest=p.rest end if p.hip then w.hipk=p.hip end
        if p.laser then w.laser=true end if p.lamp then w.lamp=true end if p.mark then w.mark=p.mark end if p.glass then w.glass=p.glass end
    end
    if base and not on.opt then apply(base) end
    for _,s in ipairs(Guns.SLOTS) do local id=on[s[1]] local p=id and P[id] if p and not p.color then
        apply(p)
        local n=Guns.ROUNDS[kind] and Guns.ROUNDS[kind][id] if n then w.mag=n end
    end end
    w.scope=w.glass~=nil
    return w
end
-- ===================================================================== where the pieces go: name, x, y, z, turn about the bore, or the group to stretch
local BACK={ar15=.17,uzi=.05,rifle=.17,ak=.2,tigr=.2,belt=.1,saiga=.0,smg=.02,pistol=.03,m1911=.03,makarov=.03}
local LOW={ak={pso=-.1},tigr={pso=-.06},saiga={pso=-.05}}
Guns.NECK={ak={0,.25,-.585},rifle={0,.03,-.475},ar15={0,.03,-.475},saiga={0,.13,-.5},thompson={0,.17,-.39}}
share(BACK) share(LOW) share(Guns.NECK)
function Guns.back(kind,id) return kind=="tigr" and (id=="dtk" or id=="fh") and 0 or BACK[kind] or 0 end
function Guns.place(kind,on)
    local i=Guns.INFO[kind] local o={} if not i then return o end
    local function add(id,at,x,y,z,r) o[#o+1]={id=id,x=at[1]+(x or 0),y=at[2]+(y or 0),z=at[3]+(z or 0),r=r or 0} end
    if on.muz then add(on.muz,i.muz,0,0,Guns.back(kind,on.muz)) end
    if on.opt then add(on.opt,i.opt,0,LOW[kind] and LOW[kind][on.opt] or 0) end
    if on.und then add(on.und,i.under or i.muz) end
    if on.side then add(on.side,i.side or i.muz,0,0,0,-pi/2) end
    local m=on.mag
    if m=="pext" then add(m,i.mag) elseif m=="tube" then add(m,i.muz,0,-.115,-.2)
    elseif m=="drum" or m=="drumR" then add(m,Guns.NECK[kind]) o.nomag=true
    elseif m=="ext" then o.stretch=Guns.family(kind)=="belt" and 1.3 or 1.38 end
    if Guns.family(kind)=="polar" and on.opt then o.noscope=true end
    return o
end
-- the end of the barrel with whatever is screwed on it
local LONG={fh=.24,comp=.3,dtk=.34,silA=.74,silB=.66,pbs=.8,silP=.68,silS=.46}
function Guns.muzzle(kind,on) local i=Guns.INFO[kind] if not i then return 0,.3,-1 end return i.muz[1],i.muz[2],i.muz[3]+(on.muz and Guns.back(kind,on.muz)-LONG[on.muz] or 0) end
-- height of the line of sight above the grip
local EYE={holo=.19,pso=.345,rmr=.075,reflex=.2,dot=.235,acog=.165,acog6=.2,scope=.18}
function Guns.sight(kind,on) local i=Guns.INFO[kind] if not i then return .4 end if on.opt then return i.opt[2]+(LOW[kind] and LOW[kind][on.opt] or 0)+(EYE[on.opt] or .2) end return i.sight end
-- ===================================================================== building the weapon from the meshes
local TURN=A(0,pi,0) -- the importer turns the content of a file half a turn
local MATS={steel=Enum.Material.Metal,poly=Enum.Material.SmoothPlastic,wood=Enum.Material.Wood,glass=Enum.Material.Glass,glove=Enum.Material.Fabric,cuff=Enum.Material.Fabric,cloth=Enum.Material.Fabric}
local known={}
local function read(shelf,name)
    local src=shelf and shelf:FindFirstChild(name)
    if not src then return nil end
    if known[name] and known[name].src==src then return known[name] end
    local ref=src:FindFirstChild("REF",true) if not ref then return nil end
    local k=.2/max(.001,ref.Size.Y)
    local t={src=src}
    for _,p in ipairs(src:GetDescendants()) do
        local head,class,hex=p.Name:match("^(%w+)_(%a+)_(%x%x%x%x%x%x)")
        if head and p:IsA("BasePart") then
            local rel=ref.CFrame:ToObjectSpace(p.CFrame)
            t[#t+1]={src=p,head=head,class=class,hex=tonumber(hex,16),cf=TURN*C(rel.Position*k)*rel.Rotation,size=p.Size*k}
        end
    end
    known[name]=t
    return t
end
Guns.read=read
-- colours of the sources that look wrong next to the others: ammunition box, warhead, launcher
Guns.TINT={minigun={S=0x6A6E75},belt={M=0x47523A},rocket={R=0x5B6238},six={poly=0x84725A}}
share(Guns.TINT) Guns.TINT.netsix={poly=0x1F2124}
local function rgb(n) return Color3.fromRGB(floor(n/65536),floor(n/256)%256,n%256) end
-- R102: the net of the net gun (tools/guns/netgun.py), open, its floor at the origin of `at`. Used by the server (module Cops) and by the devices
function Guns.net(at,parent)
    local list,src={},read(game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets"),"net_dome") if not src then return list end
    for _,q in ipairs(src) do
        local c=q.src:Clone() for _,x in ipairs(c:GetChildren()) do x:Destroy() end
        c.Name="Net" c.Size=q.size c.Color=rgb(q.hex) c.Material=MATS[q.class] or MATS.cloth c.CFrame=at*q.cf
        c.Anchored=true c.CanCollide=false c.CanQuery=false c.CanTouch=false c.CastShadow=false c.Parent=parent
        list[#list+1]=c
    end
    return list
end
local function lum(n) return (floor(n/65536)*.3+floor(n/256)%256*.59+n%256*.11)/255 end
-- every piece of the weapon with its parts: {src,cf,size,color,mat,alpha,shine,group}
function Guns.pieces(shelf,kind,on)
    on=on or {}
    local base=read(shelf,"g59_"..(Guns.MODEL[kind] or kind)) if not base then return nil end
    local kit=read(shelf,"g59_kit")
    local put=Guns.place(kind,on) local out={}
    local met,fur=Guns.PAINT[on.met or ""],Guns.PAINT[on.fur or ""]
    local mean,n={0,0},{0,0}
    for _,q in ipairs(base) do local i=q.class=="steel" and 1 or 2 mean[i]+=lum(q.hex) n[i]+=1 end
    for i=1,2 do mean[i]=mean[i]/max(1,n[i]) end
    local top=Guns.INFO[kind].magbox top=top and top[5] or 0
    for _,q in ipairs(base) do
        if not (put.nomag and q.head=="M" or put.noscope and q.head=="O") then
            local cf,size=q.cf,q.size
            if put.stretch and q.head=="M" then
                local k=put.stretch
                cf=C(cf.X,top-(top-cf.Y)*k,cf.Z)*cf.Rotation size=V(size.X,size.Y*k,size.Z)
            end
            local color,shine,mat=rgb(q.hex),0,MATS[q.class] or MATS.poly
            local tint=Guns.TINT[kind] tint=tint and (tint[q.head] or q.head=="B" and lum(q.hex)>.35 and tint[q.class])
            if tint then local a,f=rgb(tint),clamp(.78+lum(q.hex)*.45,.7,1.25) color=Color3.new(min(1,a.R*f),min(1,a.G*f),min(1,a.B*f)) end
            local row=q.head~="R" and q.head~="O" and (q.class=="steel" and met or (q.class=="poly" or q.class=="wood") and q.head=="B" and fur) or nil
            if row then
                local f=clamp(1+(lum(q.hex)-mean[q.class=="steel" and 1 or 2])*1.5,.62,1.2)
                local a=rgb(row[4]) color=Color3.new(min(1,a.R*f),min(1,a.G*f),min(1,a.B*f))
                if q.class=="steel" then shine=row[5] or 0 else mat=row[5] and MATS.wood or MATS.poly end
            end
            out[#out+1]={src=q.src,cf=cf,size=size,color=color,mat=mat,shine=shine,alpha=0,group=q.head}
        end
    end
    if kit then for _,s in ipairs(put) do
        local at=C(s.x,s.y,s.z)*A(0,0,s.r)
        for _,q in ipairs(kit) do if q.head==s.id then
            out[#out+1]={src=q.src,cf=at*q.cf,size=q.size,color=rgb(q.hex),mat=MATS[q.class] or MATS.poly,shine=0,alpha=q.class=="glass" and .62 or 0,group="K",id=s.id,glass=q.class=="glass"}
        end end
    end end
    return out
end
function Guns.hand(shelf,name,cf,scale,out)
    local kit=read(shelf,"g59_kit") out=out or {} scale=scale or 1
    for _,q in ipairs(kit or {}) do if q.head==name then
        out[#out+1]={src=q.src,cf=cf*C(q.cf.Position*scale)*q.cf.Rotation,size=q.size*scale,color=rgb(q.hex),mat=MATS[q.class] or MATS.poly,shine=0,alpha=0,group=name=="handR" and "HR" or "HL"}
    end end
    return out
end
local function clone(q)
    local c=q.src:Clone()
    for _,x in ipairs(c:GetChildren()) do if not x:IsA("SpecialMesh") then x:Destroy() end end
    c.Size=q.size c.Color=q.color c.Material=q.mat c.Transparency=q.alpha c.Reflectance=q.shine
    c.CanCollide=false c.CanQuery=false c.CanTouch=false c.Massless=true
    return c
end
-- the tool in the hand, seen by everybody
function Guns.dress(tool,handle,shelf,kind,on)
    local list=Guns.pieces(shelf,kind,on) if not list then return false end
    for _,q in ipairs(list) do
        local c=clone(q) c.Name=(q.group=="M" or q.id=="drum" or q.id=="drumR") and "Magazine" or q.group=="R" and "Round" or q.id or "Body"
        c.CFrame=handle.CFrame*q.cf c.Anchored=false c.CastShadow=true
        local w=Instance.new("WeldConstraint") w.Part0=handle w.Part1=c w.Parent=c c.Parent=tool
    end
    local mu=Instance.new("Attachment") mu.Name="Muzzle" mu.Position=V(Guns.muzzle(kind,on)) mu.Parent=handle
    return true
end
-- loose copies moved every frame: first person and the bench
function Guns.spawn(list,parent)
    local r={parts={},rel={},group={},cf={}}
    for i,q in ipairs(list) do
        local c=clone(q) c.Anchored=true c.CastShadow=false c.Name=q.id or q.group c.CFrame=C(0,-500,0) c.Parent=parent
        r.parts[i],r.rel[i],r.group[i],r.cf[i]=c,q.cf,(q.id=="drum" or q.id=="drumR" or q.id=="pext") and "M" or q.group,c.CFrame
    end
    return r
end
function Guns.put(r,cf,by) -- by: extra movement of a group (magazine, hands)
    for i,rel in ipairs(r.rel) do local m=by and by[r.group[i]] r.cf[i]=m and cf*m*rel or cf*rel end
    workspace:BulkMoveTo(r.parts,r.cf,Enum.BulkMoveMode.FireCFrameChanged)
end
function Guns.drop(r) if r then for _,p in ipairs(r.parts) do p:Destroy() end end end
-- ===================================================================== the bench of the gun store: the weapon lies in front of the player
local GROUP={uzi="Пистолет-пулемёт",obrez="Дробовик",ar15="Полуавтомат",molotov="Зажигательная смесь",pistol="Пистолет",makarov="Пистолет",m1911="Пистолет",snub="Револьвер",taser="Ловит сетью",smg="Пистолет-пулемёт",thompson="Пистолет-пулемёт",shotgun="Дробовик",saiga="Дробовик",rifle="Автомат",ak="Автомат",tigr="Снайперская винтовка",polar="Снайперская винтовка",belt="Пулемёт",minigun="Пулемёт",grenade="Граната",six="Гранатомёт",rocket="Гранатомёт",baton="Ближний бой",chainsaw="Ближний бой"}
share(GROUP) for k,n in pairs({sp5="Карабин",tommy="Карабин",mk="Карабин",ar10="Полуавтомат"}) do GROUP[k]=n end
function Guns.bench(c)
local G,player,camera,shop=c.G,c.player,c.camera,c.shop
local Text=c.Shoot -- module Arms: fall of the damage
local B={on=false}
G.bench=B
local P={ink=0x0B0F15,panel=0x161D26,line=0x2B3440,fg=0xF4F8FB,sub=0x9FB0C0,amber=0xFFB24A,green=0x7FE08A,red=0xFF6A55}
local set,rig,gui,data,sel,page,slot,look,wait_,note,noteAt,conn,scale,vw,vh,tall
local room,spin,tilt,zoom,drag=nil,0,0,0,nil
local HOME=C(0,-760,0)
local function box(w,h,d,cf,color,mat) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Size=V(w,h,d) p.CFrame=HOME*cf p.Color=rgb(color) p.Material=mat or Enum.Material.SmoothPlastic p.TopSurface=Enum.SurfaceType.Smooth p.Parent=room return p end
local function build()
    room=Instance.new("Folder") room.Name="NYDBench"
    box(40,1,40,C(0,-9,0),0x15181D,Enum.Material.Concrete) box(40,30,1,C(0,4,-11),0x20252C,Enum.Material.Concrete) box(1,30,40,C(-19,4,0),0x1B2027,Enum.Material.Concrete) box(1,30,40,C(19,4,0),0x1B2027,Enum.Material.Concrete) box(40,1,40,C(0,17,0),0x101317) box(40,30,1,C(0,4,14),0x101317)
    box(13,.35,6.4,C(0,-1.32,-.4),0x4A3222,Enum.Material.WoodPlanks) box(12.2,.05,5.4,C(0,-1.12,-.4),0x23272B,Enum.Material.Fabric) box(12.6,3,.3,C(0,-2.9,-2.6),0x2A2118,Enum.Material.WoodPlanks)
    for i=-1,1 do box(9.6,.08,.10,C(0,2.2+i*1.9,-10.3),0x3A424C,Enum.Material.Metal) end
    local strip=box(10,.12,.12,C(0,7.2,-9.8),0xFFD9A0,Enum.Material.Neon) strip.CastShadow=false
    local function lamp(class,cf,color,power,range,angle) local p=box(.2,.2,.2,cf,0x000000) p.Transparency=1 local l=Instance.new(class) l.Color=rgb(color) l.Brightness=power l.Range=range l.Shadows=class=="SpotLight" if angle then l.Angle=angle l.Face=Enum.NormalId.Front end l.Parent=p return l end
    lamp("SpotLight",CFrame.lookAt(V(-3.2,7,4.6),V(0,0,0)),0xFFF1DC,7,22,62) lamp("SpotLight",CFrame.lookAt(V(5.5,4.2,-6),V(0,0,0)),0x9CC4FF,5,20,60)
    lamp("PointLight",C(2.4,1.8,6.5),0xDDE8FF,1.3,17) lamp("PointLight",C(0,6.4,-8.6),0xFFC27A,1.6,16)
end
-- ---------- small parts of the picture
local function frame(parent,x,y,w,h,color,alpha,round,class)
    local f=Instance.new(class or "Frame") f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h) f.BackgroundColor3=rgb(color or P.ink) f.BackgroundTransparency=alpha or 0
    if round then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,round) u.Parent=f end
    f.Parent=parent return f
end
local function label(parent,x,y,w,h,msg,size,color,align,heavy)
    local t=frame(parent,x,y,w,h,P.ink,1,nil,"TextLabel") t.Font=heavy and Enum.Font.GothamBlack or Enum.Font.GothamBold t.Text=msg t.TextSize=size t.TextColor3=rgb(color or P.fg)
    t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd return t
end
local RIGHT=Enum.TextXAlignment.Right
local function edge(f,color,thick,alpha) local s=Instance.new("UIStroke") s.Color=rgb(color) s.Thickness=thick or 1.5 s.Transparency=alpha or .6 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=f return s end
local function money(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1 "):reverse():gsub("^ ","") end
local function cash() return player:GetAttribute("Cash") or data.cash end
local function item() return data and data.items[sel] end
-- what lies on the bench: the mounted parts, or with the looked-at part instead
local function current() local it=item() local on=it and it.kind and Guns.unpack(it.kind,it.fit) or {} return on end
local function shown() local on=current() if page==3 and slot then on[slot]=look~="none" and look or nil end return on end
local function has(it,id) return it.boss or it.own and table.find(it.own,id)~=nil end
local function shelf() return game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") end
local laid
local function lay()
    local it=item() local on=shown() local key=(it and it.kind or "").."|"..Guns.pack(on)
    if laid==key then return end
    laid=key Guns.drop(rig) rig=nil
    if not it or not it.kind then return end
    local list=Guns.pieces(shelf(),it.kind,on)
    if not list then -- baton and chain saw
        local src=shelf() src=src and src:FindFirstChild(it.kind=="baton" and "gun_baton" or "gun_chainsaw") local ref=src and src:FindFirstChild("REF",true)
        if not ref then return end
        list={} local k=.2/max(.001,ref.Size.Y)
        for _,p in ipairs(src:GetDescendants()) do if p:IsA("BasePart") and p.Name~="REF" then local rel=ref.CFrame:ToObjectSpace(p.CFrame) list[#list+1]={src=p,cf=TURN*C(rel.Position*k)*rel.Rotation,size=p.Size*k,color=p.Color,mat=p.Material,alpha=p.Transparency,shine=0,group="B"} end end
    end
    rig=Guns.spawn(list,room)
    local lo,hi=1e9,-1e9 local yl,yh=1e9,-1e9
    for i,q in ipairs(list) do local e=q.size.Magnitude/2 local z=q.cf.Z e=min(e,max(q.size.X,q.size.Z)/2) lo=min(lo,z-e) hi=max(hi,z+e) yl=min(yl,q.cf.Y-q.size.Y/2) yh=max(yh,q.cf.Y+q.size.Y/2) end
    B.lo,B.hi,B.yl,B.yh=lo,hi,yl,yh
end
-- ---------- numbers: 0..1 for the bars
local function numbers(it,on)
    if not it.base or it.base.melee then return nil end
    local w=Guns.tune(table.clone(it.base),it.kind,on)
    local pel=w.pellets or 1
    local reach=w.range if Text and not w.arc then reach=0 for d=10,3400,10 do if Text.fade(it.kind,w.range,d)>=.5 then reach=d else break end end end
    local aim=(w.spread or .01)*(pel>1 and 1 or (w.sharp or .45))
    return {{"УРОН",min(1,(w.damage*pel/170)^.6),tostring(floor(w.damage+.5))..(pel>1 and " ×"..pel or "")},
        {"ДАЛЬНОСТЬ",clamp(math.log(max(10,reach)/20)/math.log(140),.03,1),floor(reach*.28+.5).." м"},
        {"ТЕМП",min(1,(1/w.rate/13)^.7),floor(60/w.rate+.5).."/мин"},
        {"ТОЧНОСТЬ",clamp(1-math.log(aim/.0003)/math.log(200),.03,1),string.format("%.1f см/100м",aim*10000)},
        {"УСТОЙЧИВОСТЬ",clamp(1-(w.kick*(w.rest and .75 or 1)/.075)^.6,.03,1),w.rest and "сошки" or nil},
        {"МАГАЗИН",min(1,((w.mag or 1)/200)^.45),tostring(w.mag)},
        {"ВСКИДКА",clamp(1-(w.aim-.8)/.8,.05,1),w.glass and "×"..floor(math.tan(math.rad(35))/math.tan(math.rad(w.zoom/2))+.5) or nil}}
end
local draw,P_
local function say(t,bad) note=t noteAt=os.clock()+2.6 B.bad=bad end
local function ask(id)
    if wait_ then return end
    wait_=true draw()
    local ok,res=pcall(function() return shop:InvokeServer("arms",id) end)
    local got,new=pcall(function() return shop:InvokeServer("catalog") end)
    wait_=false
    if not B.on then return end
    if got and type(new)=="table" and new.mode==data.mode then data=new end
    if ok and res==true then say("ГОТОВО") if c.chime then c.chime() end
    else say(({cash="НЕ ХВАТАЕТ ДЕНЕГ",away=data.mode=="black" and "ПОДОЙДИТЕ К ТЕНИ" or "ПОДОЙДИТЕ К КАССЕ",full="УЖЕ МАКСИМУМ",wait="ЕЩЁ РАЗ ЧЕРЕЗ СЕКУНДУ",gun="СНАЧАЛА КУПИТЕ ОРУЖИЕ"})[res] or "НЕТ СВЯЗИ",true) end
    draw()
end
B.ask=ask
function B.close()
    if not B.on then return end
    B.on=false c.street.menu=false
    for _,g in ipairs(B.hidden or {}) do if g.Parent then g.Enabled=true end end B.hidden=nil
    if conn then conn:Disconnect() conn=nil end
    Guns.drop(rig) rig=nil laid=nil if room then room:Destroy() room=nil end if gui then gui:Destroy() gui=nil end
    local cam=camera() cam.CameraType=Enum.CameraType.Custom cam.FieldOfView=70 local ch=player.Character local h=ch and ch:FindFirstChildOfClass("Humanoid") if h then cam.CameraSubject=h end
end
local function go(p) page=p B.scroll=p==1 and max(0,(sel-3)*51) or 0 spin,tilt=0,0 draw() end
draw=function()
    if not gui then return end
    gui:ClearAllChildren()
    vw,vh=c.view and c.view().X or gui.AbsoluteSize.X,c.view and c.view().Y or gui.AbsoluteSize.Y
    if vw<2 then local v=camera().ViewportSize vw,vh=v.X,v.Y end
    tall=vh>vw*1.15
    scale=clamp(min(vh/(tall and 780 or 390),vw/(tall and 390 or 780)),.7,1.7)
    local W,H=vw/scale,vh/scale
    local base=frame(gui,0,0,W,H,P.ink,1) base.Name="Bench" local us=Instance.new("UIScale") us.Scale=scale us.Parent=base
    -- drag on the empty part turns the weapon
    local pad=frame(base,0,0,W,H,P.ink,1,nil,"TextButton") pad.Text="" pad.AutoButtonColor=false pad.ZIndex=0 pad.Name="Turn"
    pad.InputBegan:Connect(function(io) if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then drag={io=io,p=io.Position} end end)
    local it=item() local on=shown() local now=current()
    -- list on the left (below on a tall screen)
    local lx,ly,lw,lh=10,10,272,H-20
    if tall then lx,ly,lw,lh=8,H*.52,W-16,H*.48-8 end
    local L=frame(base,lx,ly,lw,lh,P.ink,.12,12) edge(L,P.line,1.5,.2)
    local dark=data.mode=="black" local title=page==1 and (dark and "ЧЁРНЫЙ РЫНОК" or "LIBERTY ARMS") or it.title
    if page>1 then local b=frame(L,8,8,34,34,P.panel,0,9,"TextButton") b.Name="Back" b.Text="‹" b.TextColor3=rgb(P.fg) b.TextSize=26 b.Font=Enum.Font.GothamBold b.Activated:Connect(function() go(page-1) end) end
    label(L,page>1 and 50 or 14,6,lw-130,22,title,15,P.fg,nil,true)
    label(L,page>1 and 50 or 14,25,lw-130,16,page==1 and (dark and "ИЗЫМУТ, ЕСЛИ ВЫБУДЕТЕ" or "ОРУЖИЕ И СНАРЯЖЕНИЕ") or page==2 and "ЧТО МЕНЯЕМ" or Guns.TITLE[slot],10,P.amber)
    label(L,lw-116,8,106,32,money(cash()),15,P.green,RIGHT,true)
    local rows={}
    if page==1 then
        for i,a in ipairs(data.items) do
            local owned=a.owned and not a.supply
            rows[i]={t=a.title,s=a.supply and (a.armor and "Защита "..a.armor or "Здоровье до 100") or GROUP[a.id] or a.group,r=owned and "ЕСТЬ" or money(a.price),rc=owned and P.green or a.price>cash() and P.red or P.amber,on=i==sel,
                act=function() if sel==i and owned and a.fit and Guns.FIT[a.kind] and next(Guns.FIT[a.kind]) then go(2) return end sel=i B.scroll=B.list and B.list.CanvasPosition.Y or 0 spin,tilt=0,0 draw() end}
        end
        -- R85: a shop has no bursts and nothing that explodes; who looks for it here learns where it is
        if not dark and c.black then rows[#rows+1]={t="Автоматы и взрывчатка",s="В магазине запрещено. Чёрный рынок",r="НА КАРТЕ ›",rc=P.sub,act=function() c.black() B.close() end} end
    elseif page==2 then
        for _,s in ipairs(Guns.SLOTS) do local f=Guns.FIT[it.kind][s[1]] if f then
            rows[#rows+1]={t=s[2],s=now[s[1]] and P_(now[s[1]]) or (s[1]=="opt" and Guns.family(it.kind)=="polar" and "Штатный ×8" or Guns.STOCK[s[1]]),r=#f.." ›",rc=P.sub,lit=now[s[1]]~=nil,act=function() slot=s[1] look=now[slot] or "none" go(3) end}
        end end
    else
        local list={"none"} for _,id in ipairs(Guns.FIT[it.kind][slot]) do list[#list+1]=id end
        for i,id in ipairs(list) do
            local p=Guns.PARTS[id] local mounted=(now[slot] or "none")==id
            local rounds=slot=="mag" and Guns.ROUNDS[it.kind] and Guns.ROUNDS[it.kind][id]
            local price=p and Guns.price(it.kind,id) or 0 local mine=not p or has(it,id)
            rows[i]={t=p and p.t or (slot=="opt" and Guns.family(it.kind)=="polar" and "Штатный прицел ×8" or Guns.STOCK[slot]),s=rounds and rounds.." патронов" or p and p.d~="" and p.d or not p and "Как с завода" or "Окраска",r=mounted and "СТОИТ" or mine and "ЕСТЬ" or money(price),rc=mounted and P.green or mine and P.fg or price>cash() and P.red or P.amber,on=look==id,chip=p and p.color,
                act=function() B.scroll=B.list and B.list.CanvasPosition.Y or 0 look=id draw() end}
        end
    end
    local rh=46 local sc=frame(L,8,48,lw-16,lh-56,P.ink,1,nil,"ScrollingFrame") sc.CanvasSize=UDim2.fromOffset(0,#rows*(rh+5)) sc.ScrollBarThickness=3 sc.ScrollBarImageColor3=rgb(P.sub) sc.ScrollingDirection=Enum.ScrollingDirection.Y sc.Active=true B.list=sc
    for i,r in ipairs(rows) do
        local b=frame(sc,0,(i-1)*(rh+5),lw-24,rh,r.on and 0x3B2E1B or P.panel,r.on and 0 or .1,9,"TextButton") b.Text="" b.AutoButtonColor=false b.Name="Row"..i if r.on then edge(b,P.amber,1.5,.1) end
        if r.lit then frame(b,0,9,3,rh-18,P.amber,0,2) end
        local x=11 if r.chip then local q=frame(b,9,11,24,24,r.chip,0,6) edge(q,P.fg,1,.6) x=42 end
        label(b,x,5,lw-24-x-76,20,r.t,13,P.fg) label(b,x,24,lw-24-x-(#r.r>14 and 60 or 74),16,r.s,10.5,P.sub) label(b,lw-24-92,6,82,rh-12,r.r,12,r.rc,RIGHT)
        b.Activated:Connect(function() if not wait_ then r.act() end end)
    end
    sc.CanvasPosition=Vector2.new(0,B.scroll or 0)
    -- the right side: name, bars, what to do
    local x=frame(base,W-46,10,36,36,P.ink,.15,10,"TextButton") x.Name="Close" x.Text="×" x.TextSize=24 x.TextColor3=rgb(P.fg) x.Font=Enum.Font.GothamBold x.Activated:Connect(B.close)
    local px=tall and 12 or lx+lw+14 local pw=tall and W-70 or W-px-56
    local p3=page==3 and Guns.PARTS[look]
    label(base,px,10,pw,26,p3 and p3.t or it.title,tall and 18 or 20,P.fg,nil,true) label(base,px,35,pw,16,p3 and (p3.d~="" and p3.d or "Окраска видна всем игрокам") or it.supply and (it.armor and "Гасит урон, пока не кончится" or "Лечит сразу") or it.clip and "Патроны: "..it.clip.." + "..it.stock.." из "..it.limit or GROUP[it.id] or "",11.5,P.sub)
    local bars=it.kind and numbers(it,on) local was=bars and page==3 and numbers(it,now)
    local bw=tall and W-24 or 214
    if bars then
        local cols=tall and 2 or 1 local step=tall and 24 or 21
        local bx,by=tall and 12 or W-bw-12,tall and H*.52-4*step-54 or H-7*step-58
        local bgp=frame(base,bx-8,by-7,bw+16,(tall and 4 or 7)*step+10,P.ink,.25,10) bgp.Name="Bars"
        for i,q in ipairs(bars) do
            local cw=bw/cols-(cols>1 and 8 or 0) local cx,cy=bx+((i-1)%cols)*(bw/cols+4),by+floor((i-1)/cols)*step
            label(base,cx,cy,82,14,q[1],9.5,P.sub) if q[3] then label(base,cx+cw-84,cy,84,14,q[3],10,P.fg,RIGHT) end
            local back=frame(base,cx,cy+14,cw,4,P.line,0,2) local old=was and was[i][2] or q[2]
            frame(back,0,0,cw*min(q[2],old),4,P.fg,0,2)
            if abs(q[2]-old)>.004 then frame(back,cw*min(q[2],old),0,cw*abs(q[2]-old),4,q[2]>old and P.green or P.red,0,2) end
        end
    end
    -- buttons
    local acts={}
    if page==1 then
        if it.supply or not it.owned then acts[1]={"КУПИТЬ  "..money(it.price),function() ask(it.id) end,it.price<=cash()}
        else
            if it.fit and Guns.FIT[it.kind] and next(Guns.FIT[it.kind]) then acts[1]={"ТЮНИНГ",function() go(2) end,true} end
            local best for _,m in ipairs(it.mods) do if m.id:find("^fill_") or not best then best=m end end
            if best then acts[#acts+1]={"ПАТРОНЫ  "..money(best.price),function() ask(best.id) end,best.price<=cash(),true}
                local small=it.mods[1] if small and small~=best then acts[#acts+1]={(small.title:match("%+%d+") or "+1").."  "..money(small.price),function() ask(small.id) end,small.price<=cash(),true} end end
        end
    elseif page==3 then
        local mounted=(now[slot] or "none")==look local mine=look=="none" or has(it,look)
        acts[1]=mounted and {"УСТАНОВЛЕНО",nil,false} or {mine and "УСТАНОВИТЬ" or "КУПИТЬ И ПОСТАВИТЬ  "..money(Guns.price(it.kind,look)),function() ask("fit_"..it.kind.."_"..slot.."_"..look) end,mine or Guns.price(it.kind,look)<=cash()}
    else
        acts[1]={"К ОРУЖИЮ",function() go(1) end,true,true}
    end
    local ax=W-12 local ay=tall and H*.52-46 or H-46
    for i,a in ipairs(acts) do
        local n=utf8.len(a[1]) or 10 local w=clamp(n*8.4+26,84,tall and 250 or 270) ax-=w
        local b=frame(base,ax,ay,w,36,a[4] and P.panel or a[3] and P.amber or P.line,.02,10,"TextButton") b.Name="Act"..i b.Text=wait_ and "…" or a[1] b.TextSize=13 b.Font=Enum.Font.GothamBlack b.TextColor3=rgb(a[4] and P.fg or a[3] and 0x1C1408 or P.sub) if a[4] then edge(b,P.fg,1.5,.7) end
        if a[2] then b.Activated:Connect(function() if a[3] then a[2]() else say("НЕ ХВАТАЕТ ДЕНЕГ",true) draw() end end) end
        ax-=8
    end
    if note and os.clock()<noteAt then local n=label(base,px,54,pw,18,note,13,B.bad and P.red or P.green,nil,true) n.Name="Note" elseif data.temporary then label(base,px,54,pw,18,"Временная сессия, покупки не сохранятся",11,P.amber) end
    lay()
end
B.draw=function() if B.on then draw() end end
-- ---------- camera: whole weapon, or close to the section one is choosing
local FOCUS={muz=function(i) return V(i.muz[1],i.muz[2],i.muz[3]+.1),1.9 end,opt=function(i) return V(0,i.opt[2]+.12,i.opt[3]),1.8 end,mag=function(i) local m=i.magbox return m and V(0,m[2]+.05,(m[3]+m[6])/2) or i.mag and V(0,i.mag[2]+.1,i.mag[3]) or V(0,.1,-1.4),2.2 end,
    und=function(i) local u=i.under or i.muz return V(0,u[2]-.1,u[3]),2 end,side=function(i) local u=i.side or i.muz return V(0,u[2],u[3]),1.9 end}
local eye,at_
function B.frame(dt)
    if not B.on then return end
    for _,g in ipairs(B.hidden or {}) do if g.Enabled then g.Enabled=false end end -- some of them switch themselves on again
    local it=item() local cam=camera()
    if drag then
        local io=drag.io
        if io.UserInputState==Enum.UserInputState.End or io.UserInputState==Enum.UserInputState.Cancel then drag=nil end
    end
    if not drag then spin*=exp(-dt*.5) tilt*=exp(-dt*1.2) end
    local info=it and it.kind and Guns.INFO[it.kind]
    local mid,span=V(0,.1,-.4),3
    if B.lo then mid=V(0,(B.yl+B.yh)/2,(B.lo+B.hi)/2) span=max(B.hi-B.lo,(B.yh-B.yl)*1.7,.9) end
    local whole=span
    if page==3 and slot and info and FOCUS[slot] then local p,s=FOCUS[slot](info) mid=p span=max(s,min(whole,1.2)) end
    local fov=30 local aspect=max(.3,(vw or 800)/(vh or 400))
    -- the free part of the screen: right of the list, or above it
    local freeW,freeH=tall and .94 or max(.3,1-(306*(scale or 1))/(vw or 800)),tall and .34 or .70
    local half=math.tan(math.rad(fov/2))
    local dist=max(span*1.12/(2*half*aspect*freeW),span*.52/(2*half*freeH))+.35
    local shiftX=tall and 0 or (1-freeW) local shiftY=tall and .36 or .06
    -- the player sees the right side of the weapon, the muzzle points away from the list
    local want=mid
    at_=at_ and at_:Lerp(want,1-exp(-dt*7)) or want
    eye=eye and eye+(dist-eye)*(1-exp(-dt*7)) or dist
    local sway=sin(os.clock()*.45)*.05
    if rig then Guns.put(rig,HOME*C(at_)*A(0,spin+sway,0)*A(0,0,tilt)*C(-at_)) end
    local dir=V(.97,.24,.05).Unit
    local target=HOME*at_
    local cf=CFrame.lookAt(target+dir*eye,target)
    -- move the picture so that the weapon stands in the free part
    cf=cf*C(-shiftX*eye*half*aspect,-shiftY*eye*half,0)
    cam.CameraType=Enum.CameraType.Scriptable cam.FieldOfView=fov cam.CFrame=cf
    if note and os.clock()>noteAt then note=nil draw() end
    if B.cash~=player:GetAttribute("Cash") then B.cash=player:GetAttribute("Cash") draw() end
end
P_=function(id) return Guns.PARTS[id] and Guns.PARTS[id].t or "" end
local from=nil -- at the van there is no room to leave: one simply walks away
local function away() local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart") return not r or not player:GetAttribute("OnFoot") or from and (r.Position-from).Magnitude>14 end
function B.open(d)
    from=player.Character and player.Character:FindFirstChild("HumanoidRootPart") from=from and from.Position
    if B.on then B.close() return end
    data=d sel,page,slot,look,note,wait_,drag,spin,tilt=1,1,nil,nil,nil,false,nil,0,0 eye,at_,laid=nil,nil,nil B.scroll=0
    for i,a in ipairs(d.items) do if a.kind and a.owned and a.kind~="pistol" and (Guns.FIT[a.kind] and Guns.FIT[a.kind].opt) then sel=i break end end
    if not d.items[sel].kind then for i,a in ipairs(d.items) do if a.kind=="pistol" then sel=i break end end end
    B.scroll=max(0,(sel-3)*51)
    B.on=true c.street.menu=true c.street.clearInput() B.cash=player:GetAttribute("Cash")
    build() room.Parent=workspace
    gui=Instance.new("ScreenGui") gui.Name="NYDBenchUi" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=120 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.Parent=player:WaitForChild("PlayerGui")
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if B.on and abs(gui.AbsoluteSize.X-(vw or 0))+abs(gui.AbsoluteSize.Y-(vh or 0))>2 then draw() end end)
    -- nothing else on the screen while the weapon lies on the bench
    B.hidden={} for _,g in ipairs(gui.Parent:GetChildren()) do if g:IsA("ScreenGui") and g~=gui and g.Enabled and g.Name~="TouchGui" then g.Enabled=false B.hidden[#B.hidden+1]=g end end
    draw()
    conn=c.run.RenderStepped:Connect(function(dt) B.frame(min(dt,.1)) if B.on and (data.mode=="black" and away() or data.mode~="black" and not player:GetAttribute("InStore")) then B.close() end end)
end
function B.state() return {page=page,slot=slot,look=look,sel=sel,item=item(),rig=rig,data=data} end
B.go=go function B.pick(i) sel=i draw() end function B.choose(s,id) slot=s page=3 look=id draw() end
c.input.InputChanged:Connect(function(io)
    if not drag or not B.on then return end
    if io==drag.io or drag.io.UserInputType==Enum.UserInputType.MouseButton1 and io.UserInputType==Enum.UserInputType.MouseMovement then
        local d=io.Position-drag.p drag.p=io.Position spin+=d.X*.009 tilt=clamp(tilt+d.Y*.006,-.9,.9)
    end
end)
c.input.InputEnded:Connect(function(io) if drag and (io==drag.io or io.UserInputType==Enum.UserInputType.MouseButton1) then drag=nil end end)
return B
end
Guns.TITLE={} for _,s in ipairs(Guns.SLOTS) do Guns.TITLE[s[1]]=s[2] end
return Guns
