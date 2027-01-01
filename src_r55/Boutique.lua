-- R63, R87: three shops: GRAVEN (gothic clothes and silver), CORONEX (watches), PALISADE (street clothes). Each has a front on the street
-- and a room behind its door with light painted in (module Rooms, tools/rooms). All inventory is a server-owned, persistent subset of the wallet.
-- Clothing is classic avatar UV artwork; wristwear is a licensed imported mesh, never a substitute made of parts.
local B={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M=Enum.Material
local function rgb(h) return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256) end
local Cast=require(script.Parent:WaitForChild("Cast"))
-- R167: one kit holds the whole line of CORONEX (tools/fashion/watches.py), fine for the hand and the shop, light for the street.
B.ASSETS={{"r167_watch",117312121806413},{"r167_watch_world",94131723397326},{"r167_watchcase",89427351715858},{"r87_wear",95197593769464},Cast.KIT}
-- pictures: clothes drawn by tools/fashion/clothes.py, dials and bezels by tools/fashion/dials.py
B.TEXTURES={relic_knit=104371715430841,relic_jacket=120129579638080,relic_ivory=139199838038587,relic_scarlet=90332842059502,relic_jeans=82649085399923,relic_trouser=85649710156264,relic_wash=130131048001763,look_1_1=118238002919914,look_1_2=114494141154729,look_1_3=137232186039026,look_1_4=91534274127432,look_1_5=129112150790843,look_1_6=117916810690264,look_1_7=108193321646531,look_2_1=137470038496551,look_2_2=85285115390306,look_2_3=77360874049045,look_2_4=120139714117547,gr_denim=129222593932817,gr_ember=127522618387961,gr_emberjeans=119897261674710,gr_joggers=113963689185854,gr_moth=111238717099420,gr_puffer=88394459739790,gr_reliquary=71354031618098,gr_shorts=111857098960572,gr_varsity=84952647374870,look_1_10=113721354735330,look_1_11=92732563800896,look_1_8=86301243086236,look_1_9=73191308348787,look_2_5=126530645561989,look_2_6=92098962326181}
for id,s in pairs(Cast.SUITS) do B.TEXTURES["crowe_"..id]=s[1] B.TEXTURES["crowe_"..id.."_p"]=s[2] end -- R144: jackets and trousers of CARDINAL & CROWE
B.loadedTextures={}
B.texturesPending=0
B.WATCH={} -- id -> stones: how many points of it sparkle
for id,n in pairs({marine_black=0,cavalier=0,marine_royal=0,marine_gold=0,vertige=0,gmt_night=0,gmt_gold=0,frost=7,palais=0,regatta=0,vivant=0,bastion=0,orbita=0,voltage=0,spectrum=9,bastion_ice=10}) do B.WATCH[id]={gems=n} end
-- gear: the place in the wardrobe where the save keeps the things of PALISADE (pr.owned, pr.gear). Sold since R31: ids and prices stay.
B.ITEMS={}
local function add(shop,house,slot,list)
    for _,q in ipairs(list) do B.ITEMS[#B.ITEMS+1]={id=q[1],shop=shop,slot=slot,title=house.." / "..q[2],desc=q[3],price=q[4],color=q[5],sign=q[6],frame=q[7],pair=q.pair,hidden=q.hidden,hat=q.hat,gear=shop=="palisade" and ({shirt="style1",pants="style2",cap="style3",glasses="style4"})[slot] or nil} end
end
local GRAVEN,PALISADE,CORONEX="GRAVEN","PALISADE","CORONEX"
add("relic",GRAVEN,"shirt",{{"gr_moth","Футболка Moth","Варёный чёрный хлопок, мотылёк во всю грудь",1400},{"gr_reliquary","Футболка Reliquary","Белый хлопок, большой серебряный крест",1600},{"relic_ivory","Лонгслив Serpent","Кремовый лонгслив: змея на клинке, имя дома по рукавам",2800},
    {"gr_ember","Свитшот Ember","Огонь поднимается от подола и от манжет",3400},{"relic_knit","Худи Seraph","Варёный чёрный футер, серебряные крылья и клинок на спине",4200},{"relic_scarlet","Худи Thorn","Багровое худи на молнии, звезда в колючей проволоке",4900},{"relic_jacket","Косуха Rider","Чёрная кожа, заклёпки на плечах, крылья на спине",6200},
    {"gr_varsity","Бомбер Collegiate","Чёрная шерсть, рукава из кремовой кожи, буквы из шенилла",7800},{"gr_denim","Джинсовка Patchwork","Варёный деним с нашивками из чёрной кожи",8600},{"gr_puffer","Пуховик Eclipse","Чёрный глянец, на спине серебряная звезда в кольце",9800}})
add("relic",GRAVEN,"pants",{{"gr_shorts","Шорты Mesh","Чёрная сетка, имя дома по бокам, белые носки",1900},{"gr_joggers","Джоггеры Seraph","Варёный чёрный футер, серебряные буквы по ноге",2900},{"relic_jeans","Деним Reliquary","Чёрный варёный деним, кресты из светлой кожи",3500},{"relic_trouser","Карго Night","Чёрные карго с серебряными молниями",3900},
    {"gr_emberjeans","Деним Ember","Чёрный деним, огонь от щиколоток до колен",4600},{"relic_wash","Деним Patchwork","Голубая варка, кресты из чёрной кожи",5400}})
add("relic",GRAVEN,"chain",{{"relic_chain","Цепь с крестом","Крупное серебро, крест на груди",2400,0xD6D9DE},{"relic_gold","Цепь с крестом, золото","Жёлтое золото, крест на груди",9800,0xE2B65A}})
add("relic",GRAVEN,"cap",{{"relic_cap","Кепка Cross","Чёрная кепка с серебряным крестом",900,0x1B1C20,0xD6D9DE}})
add("relic",GRAVEN,"glasses",{{"relic_glasses","Очки Vesper","Серебряная оправа, чёрные стёкла",1600,0x101114,nil,0xC4C8CF}})
add("time",CORONEX,"watch",{{"marine_black","Marine 200, чёрные","Стальной дайвер. С него начинают",9500},{"cavalier","Marine 200, зелёный безель","Чёрный циферблат, зелёная керамика",18500},{"marine_royal","Marine 200 Royal","Сталь с золотом, синий солнечный циферблат",28500},
    {"vertige","GMT Meridian, чёрно-красные","Второй часовой пояс, двухцветный безель",34500},{"gmt_night","GMT Meridian Midnight","Синий циферблат, безель «день и ночь»",39000},{"marine_gold","Marine 200, золото","Корпус и браслет целиком из золота",85000},
    {"gmt_gold","GMT Meridian, золото","Золотой корпус, шоколадный циферблат",125000},{"palais","Palais, золото","Прямоугольный корпус, римские цифры, синий камень в заводной головке",145000},{"regatta","Regatta Chrono","Золотой хронограф, три чёрных счётчика, рубчатый безель",165000},
    {"vivant","Vivant Chrono","Розовое золото и изумрудный циферблат",175000},{"bastion","Bastion Chrono","Чёрная керамика о десяти гранях, винный безель счётчиков",195000},{"frost","GMT Meridian Frost","Белое золото, безель и циферблат в камнях",250000},
    {"orbita","Orbita","Планеты вокруг золотого солнца на ночном небе",320000},{"voltage","Voltage Skeleton","Карбон, открытый механизм, синий каучук",380000},{"spectrum","Spectrum","Безель из камней всех цветов радуги, жёлтое золото",450000},{"bastion_ice","Bastion Ice","Чёрная сталь, с браслета до стрелок в камнях. Самые дорогие часы города",600000}})
add("palisade",PALISADE,"shirt",{{"look_1_6","Футболка Cliffs","Белая футболка: закат над рекой и мост",180},{"look_1_5","Худи Меланж","Серое худи с надписью дугой",320},{"look_1_1","Штормовка Арктика","Тёмная кокетка, карманы, яркая полоса",650},{"look_1_3","Бомбер Varsity","Хвойный, со светлыми рукавами и буквой P",750},
    {"look_1_8","Джерси 87","Синяя сетка, оранжевые полосы, номер спереди и на спине",420},{"look_1_11","Свитер Bridge","Толстая вязка, мост через реку на груди",560},{"look_1_9","Худи Neon","Чёрное худи, силуэт города горит неоном",780},{"look_1_10","Олимпийка Velour","Бордовый велюр, золотая молния, три полосы по рукавам",900},
    {"look_1_2","Куртка Шеврон","Бордовая спортивная куртка с шевроном",850},{"look_1_7","Пуховик Block","Чёрный пуховик с оранжевой молнией",950},{"look_1_4","Бомбер After Dark","Чёрный бомбер с закатом над городом на спине",1150}})
add("palisade",PALISADE,"pants",{{"look_2_6","Шорты Court","Синяя сетка, оранжевый лампас, высокие носки",280},{"look_2_2","Брюки Графит","Тонкая полоска, чёрные туфли",350},{"look_2_4","Спортивные Side","Чёрные с лампасом",380},{"look_2_5","Штаны Velour","Бордовый велюр к олимпийке, три полосы",600},{"look_2_1","Карго Песок","Накладные карманы, белые кроссовки",450},{"look_2_3","Деним Индиго","Джинсы с подворотом, коралловые кроссовки",550}})
add("palisade",PALISADE,"cap",{{"look_3_1","Кепка Коралл","Шесть клиньев, буква P",240,0xE36151,0xF5EFE2},{"look_3_2","Кепка Молоко","Шесть клиньев, буква P",240,0xECE7DA,0xE36151},{"look_3_3","Кепка Тень","Чёрная, знак в тон",300,0x191C24,0x4A505E}})
add("palisade",PALISADE,"glasses",{{"look_4_1","Очки Дым","Чёрная оправа, дымчатые стёкла",320,0x3A4252},{"look_4_2","Очки Янтарь","Чёрная оправа, янтарные стёкла",420,0x9B5736}})
-- R144: a suit is one purchase: the jacket stands in the list, its trousers go with it (pair) and are not listed (hidden)
local CROWE="CARDINAL & CROWE"
for _,q in ipairs({{"graphite","Костюм «Графит»","Тонкая меловая полоска, бордовый галстук",24000},{"midnight","Костюм «Полночь»","Тёмно-синий, чёрная рубашка без галстука. Такой носит Винс",32000},{"check","Костюм «Клетка»","Коричневая шерсть в клетку, рыжие туфли. Любимый у Косты",38000},{"chester","Тройка «Честер»","Серая тройка, жилет и цепочка для часов. Как у мистера Кросса",55000},
    {"tux","Смокинг","Чёрный, атласные лацканы, бабочка",75000},{"marine","Двубортный «Адмирал»","Золотые пуговицы, якорь, белые брюки. Как у капитана Рифа",85000},{"ivory","Белый смокинг","Слоновая кость, чёрные лацканы, роза в петлице",95000},{"don","Двубортный «Дон»","Чёрный в широкую полоску, белый галстук. Как у Бига",140000},
    {"violet","Костюм «Аметист»","Фиолетовый шёлк, золотая брошь. Как у госпожи Блик",160000},{"velvet","Бархатный смокинг","Бордовый бархат, чёрный атлас. Как у мадам Лу",190000},{"neon","Костюм «Неон»","Чёрный со светящимся кантом. Как у Неон",220000},{"general","Мундир «Генерал»","Эполеты, ремни, орденские планки. Как у генерала Холта",260000},{"royal","Костюм «Корона»","Золотой узор по чёрному шёлку. Такой носит Король",500000}}) do
    add("crowe",CROWE,"shirt",{{"crowe_"..q[1],q[2],q[3],q[4],pair="crowe_"..q[1].."_p"}})
    add("crowe",CROWE,"pants",{{"crowe_"..q[1].."_p",q[2],q[3],q[4],hidden=true}})
end
add("crowe",CROWE,"cap",{{"crowe_fedora","Шляпа «Ночная»","Чёрный фетр, бордовая лента",4500,0x1B1C21,0x7A1626,hat=true},{"crowe_fedora_sand","Шляпа «Песок»","Светлый фетр, чёрная лента",4800,0xC9B08A,0x1B1C21,hat=true},{"crowe_fedora_white","Шляпа «Белая»","Белый фетр, чёрная лента",6500,0xEFEAE0,0x17181C,hat=true}})
add("crowe",CROWE,"glasses",{{"crowe_glasses","Очки «Босс»","Золотая оправа, чёрные стёкла",3800,0x0B0C0E,nil,0xE2B65A},{"crowe_glasses_smoke","Очки «Архив»","Серебряная оправа, дымчатые стёкла",3200,0x59616D,nil,0xC4C8CF}})
B.byID={}
for _,i in ipairs(B.ITEMS) do B.byID[i.id]=i end
-- the figures on the plinths of the rooms (marks look1..3 of the room): real avatars in real clothes
B.LOOKS={
    relic={{"relic_knit","gr_joggers","relic_chain"},{"gr_denim","relic_wash","relic_glasses"},{"gr_varsity","relic_jeans","relic_cap"}},
    crowe={{"crowe_ivory","crowe_ivory_p"},{"crowe_don","crowe_don_p"},{"crowe_royal","crowe_royal_p"}},
    palisade={{"look_1_10","look_2_5","look_3_3"},{"look_1_9","look_2_4","look_4_2"},{"look_1_8","look_2_6","look_3_2"}},
}
local cached=setmetatable({},{__mode="k"})
local function shelf() return game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") end
-- In the kit: <id>__body, __band (round an arm 1 x 1), __cuff (round a sleeve before the camera) and three hands that turn about the middle of the dial.
-- The case is 1 wide, twelve o'clock is +x, the arm runs along y (three o'clock = -y = the hand), the face looks along +z and the skin is z=0.
B.PARTS={"body","band","cuff","hour","minute","second"}
function B.watchData(id,world)
    local s=shelf() local model=B.WATCH[id] and s and s:FindFirstChild(world and "r167_watch_world" or "r167_watch")
    if not model then return end
    if cached[model] then return cached[model][id] end
    -- Server sets MeshParts before parenting the source; clients can receive descendants over several frames: never cache half a kit.
    local expected=model:GetAttribute("MeshParts")
    if type(expected)~="number" or expected<1 then return end
    local actual,ref=0,nil
    for _,p in ipairs(model:GetDescendants()) do if p:IsA("MeshPart") then actual+=1 if p.Name=="REF" then ref=p end end end
    if actual<expected or not ref or ref.Size.X<=0 then return end
    local kit={} local k=.2/ref.Size.X local turn=A(0,math.pi,0)
    for _,p in ipairs(model:GetDescendants()) do
        local name,part=p.Name:match("^(.-)__(%l+)")
        if name and p:IsA("MeshPart") then
            local r=turn*ref.CFrame:ToObjectSpace(p.CFrame) local t=kit[name] if not t then t={} kit[name]=t end
            local q={src=p,part=part,cf=C(r.Position*k)*r.Rotation,size=p.Size*k} t[#t+1]=q t[part]=q
        end
    end
    for id_ in pairs(B.WATCH) do local t=kit[id_] if t then for _,n in ipairs(B.PARTS) do if not t[n] then kit[id_]=nil break end end end end
    cached[model]=kit return kit[id]
end
-- cap and glasses round a head, a chain round a chest: plain meshes for a box of 1 x 1 x 1 (tools/fashion/wear.py), coloured here
local PIECES={cap="CV",glasses="FL",chain="NK"}
function B.wearSource()
    local s=shelf() local src=s and s:FindFirstChild("r87_wear") local ref=src and src:FindFirstChild("REF",true)
    return ref and ref.Size.X>0 and src or nil,ref
end
function B.accessory(parent,body,item,attach)
    if item.hat then -- a hat of felt from the kit of the story
        local src,ref=Cast.kit() local h=body and body:FindFirstChild("Head") if not src or not h then return end
        local at,size=Cast.head(h) if h.Size.Y<h.Size.X*1.25 then at,size=h.CFrame,h.Size*1.02 end
        for _,a in ipairs(body:GetChildren()) do if a:IsA("Accessory") and a.AccessoryType==Enum.AccessoryType.Hair then size*=1.1 break end end
        Cast.pieces(parent,src,ref,h,at,size,{H=item.color,J=item.sign},not attach) return
    end
    local src,ref=B.wearSource() local base=body and (item.slot=="chain" and (body:FindFirstChild("UpperTorso") or body:FindFirstChild("Torso")) or item.slot~="chain" and body:FindFirstChild("Head"))
    if not src or not base then return end
    local k,turn,cap=.2/ref.Size.X,A(0,math.pi,0),item.slot=="cap"
    local hair=false for _,a in ipairs(body:GetChildren()) do if a:IsA("Accessory") and a.AccessoryType==Enum.AccessoryType.Hair then hair=true end end
    local f=base.Size*(cap and (hair and 1.13 or 1.03) or item.slot=="chain" and 1.03 or 1.02)
    local paint={C=item.color,V=item.color,B=item.sign,X=item.sign,F=item.frame or 0x15171C,L=item.color,N=item.color,K=item.color}
    local set=PIECES[item.slot]..(cap and (item.shop=="relic" and "X" or "B") or "")
    for _,q in ipairs(src:GetDescendants()) do
        local kind=q:IsA("MeshPart") and q~=ref and q.Name:sub(1,1) or "?"
        if set:find(kind,1,true) then
            local r=turn*ref.CFrame:ToObjectSpace(q.CFrame) local p=q:Clone()
            p.Size=q.Size*k*f p.CFrame=base.CFrame*C(r.Position*k*f)*r.Rotation p.Name="Atelier" p.Color=rgb(paint[kind] or 0xFFFFFF)
            p.Material=kind=="L" and M.Glass or (kind=="N" or kind=="K" or kind=="X" or kind=="F" and item.frame) and M.Metal or cap and M.Fabric or M.SmoothPlastic p.Transparency=kind=="L" and .2 or 0
            p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true p.CastShadow=false p.Anchored=not attach
            if attach then local w=Instance.new("WeldConstraint") w.Part0=base w.Part1=p w.Parent=p end
            p.Parent=parent
        end
    end
end
function B.available(i)
    if i.hat then return Cast.kit()~=nil end
    if PIECES[i.slot] then return B.wearSource()~=nil end
    if i.slot=="watch" then return B.watchData(i.id)~=nil and B.watchData(i.id,true)~=nil end
    return B.loadedTextures[i.id]==true and (not i.pair or B.loadedTextures[i.pair]==true)
end
-- Explicit asset check: the actual ShirtTemplate/PantsTemplate (not just a positive numeric ID).
-- Run only on the four owned texture images, in parallel, outside joining/remote invocations.
local function probeTexture(i)
    local uri="rbxassetid://"..B.TEXTURES[i.id]
    local class=i.slot=="shirt" and "Shirt" or "Pants"
    local item=Instance.new(class) item[class.."Template"]=uri
    local provider=game:GetService("ContentProvider")
    local loaded=false
    local ok=pcall(function()
        provider:PreloadAsync({item},function(_,status) if status==Enum.AssetFetchStatus.Success then loaded=true end end)
        loaded=loaded or provider:GetAssetFetchStatus(uri)==Enum.AssetFetchStatus.Success
    end)
    item:Destroy()
    return ok and loaded
end
function B.checkTextures(refresh)
    for _,i in ipairs(B.ITEMS) do
        if (B.TEXTURES[i.id] or 0)>0 then
            B.texturesPending+=1
            task.spawn(function()
                for attempt=1,2 do
                    if probeTexture(i) then B.loadedTextures[i.id]=true break end
                    task.wait(.5*attempt)
                end
                B.texturesPending-=1
                if B.loadedTextures[i.id] and refresh then refresh() end
                -- a new picture may still be under review when the server starts: ask again, quietly
                for _=1,20 do
                    if B.loadedTextures[i.id] then break end
                    task.wait(45) if probeTexture(i) then B.loadedTextures[i.id]=true if refresh then refresh() end end
                end
                if not B.loadedTextures[i.id] then warn("[NYD] fashion texture unavailable",i.id) end
            end)
        end
    end
end
function B.state(pr)
    if type(pr.life)~="table" then pr.life={} end
    local old=pr.life.boutique
    if type(old)~="table" then old={} end
    local owned,equipped={},{}
    for _,i in ipairs(B.ITEMS) do
        if type(old.owned)=="table" and old.owned[i.id]==true then owned[i.id]=true end
    end
    for _,i in ipairs(B.ITEMS) do
        if owned[i.id] and type(old.equipped)=="table" and old.equipped[i.slot]==i.id then equipped[i.slot]=i.id end
    end
    local s={owned=owned,equipped=equipped} pr.life.boutique=s return s
end
function B.equipped(pr,slot)
    local id=B.state(pr).equipped[slot]
    return id and B.available(B.byID[id]) and id or nil
end
-- fit: "arm" on the body of an avatar, "cuff" in the hands before the camera, nothing: on a cushion. base: the middle of the arm, y along it (the hand is at -y), -z outwards.
-- R143: the arm of an avatar is as thick as a leg, so the head keeps its own measure and only the bracelet goes round.
B.HEAD=.72
function B.watch(parent,id,base,width,depth,attach,world,fit)
    local list=B.watchData(id,world or attach~=nil)
    if not list then return end
    if fit=="arm" then base=base*A(0,math.pi/2,0) width,depth=depth,width end
    local scale=B.HEAD*math.min(width,depth) local face=base*C(0,0,-depth*.5)*A(0,math.pi,0) local loop=V(width,scale,depth)
    local group=Instance.new("Model") group.Name="NYDWristwatch" local n=0
    for _,q in ipairs(list) do
        if q.part~=(fit=="cuff" and "band" or "cuff") then
            local p=q.src:Clone() n+=1 local f=(q.part=="band" or q.part=="cuff") and loop or V(scale,scale,scale)
            for _,d in ipairs(p:GetDescendants()) do if not d:IsA("SurfaceAppearance") then d:Destroy() end end
            p.Name=q.part p.Size=q.size*f p.CFrame=face*C(q.cf.Position*f)*q.cf.Rotation
            p.Anchored=not attach p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true p.CastShadow=false
            if attach then
                if q.part=="hour" or q.part=="minute" or q.part=="second" then local w=Instance.new("Weld") w.C0=attach.CFrame:ToObjectSpace(p.CFrame) w.Part0=attach w.Part1=p w.Parent=p
                else local w=Instance.new("WeldConstraint") w.Part0=attach w.Part1=p w.Parent=p end
            end
            p.Parent=group
        end
    end
    group:SetAttribute("BoutiqueItem",id) group:SetAttribute("BoutiqueMeshCount",n) if world or attach then group:SetAttribute("Light",true) end
    group.WorldPivot=face B.setTime(group,10+9/60,32) group.Parent=parent return group
end
-- the hands show the hour of the city; the long thin one walks with the real seconds
function B.face(group)
    local list=B.watchData(group:GetAttribute("BoutiqueItem"),group:GetAttribute("Light")) local body=group:FindFirstChild("body") if not list or not body then return end
    local q=list.body local s=body.Size.X/q.size.X return body.CFrame*(C(q.cf.Position*s)*q.cf.Rotation):Inverse(),s,list
end
function B.setTime(group,hour,seconds)
    local face,s,list=B.face(group) if not face then return false end
    for part,turn in pairs({hour=hour/12,minute=hour%1,second=seconds/60}) do
        local p,q=group:FindFirstChild(part),list[part]
        if p then
            local cf=face*A(0,0,-turn*math.pi*2)*C(q.cf.Position*s)*q.cf.Rotation local w=p:FindFirstChildOfClass("Weld")
            if w and w.Part0 then w.C0=w.Part0.CFrame:ToObjectSpace(cf) else p.CFrame=cf end
        end
    end
    return true
end
-- what is worn on the body: the gothic house keeps its things in pr.life.boutique, PALISADE in pr.gear
B.GEAR={shirt="style1",pants="style2",cap="style3",glasses="style4"}
function B.has(pr,i) if i.gear then return pr.owned[i.id]==true end return B.state(pr).owned[i.id]==true end
function B.worn(pr,i) if i.gear then return pr.gear[i.gear]==i.id end return B.state(pr).equipped[i.slot]==i.id end
function B.put(pr,i,on)
    if i.pair then local q=B.byID[i.pair] if on then B.state(pr).owned[q.id]=true B.put(pr,q,true) elseif B.worn(pr,q) then B.put(pr,q,false) end end
    local s=B.state(pr)
    if i.gear then pr.gear[i.gear]=on and i.id or nil if on and s.equipped[i.slot] then s.equipped[i.slot]=nil end
    else s.equipped[i.slot]=on and i.id or nil if on and B.GEAR[i.slot] then pr.gear[B.GEAR[i.slot]]=nil end end
end
function B.dressed(pr,slot)
    local id=B.equipped(pr,slot) if id then return id end
    local g=pr.gear and B.GEAR[slot] and pr.gear[B.GEAR[slot]] local i=g and B.byID[g]
    return i and i.gear and pr.owned and pr.owned[g] and B.available(i) and g or nil
end
local originals=setmetatable({},{__mode="k"})
local function occludes(a,shirt,pants)
    local k=a.AccessoryType.Name
    return shirt and (k=="TShirt" or k=="Shirt" or k=="Jacket" or k=="Sweater" or k=="DressSkirt")
        or pants and (k=="Pants" or k=="Shorts" or k=="DressSkirt")
end
local function layers(character,old,shirt,pants)
    local h=character:FindFirstChildOfClass("Humanoid") if not h then return end
    old.layers=old.layers or {}
    for _,a in ipairs(character:GetChildren()) do
        if a:IsA("Accessory") and occludes(a,shirt,pants) then
            local prior=a.Archivable a.Archivable=true local copy=a:Clone() a.Archivable=prior
            if copy then
                local weld=copy:FindFirstChild("AccessoryWeld",true) if weld then weld:Destroy() end
                old.layers[#old.layers+1]=copy a:Destroy()
            end
        end
    end
    for i=#old.layers,1,-1 do
        local a=old.layers[i]
        if not occludes(a,shirt,pants) then
            local ok=pcall(function() h:AddAccessory(a) end)
            if ok then table.remove(old.layers,i) end
        end
    end
end
-- R96: arms, legs and chests of many avatars carry a picture of their own (sleeves, patterns) that Roblox draws over every shirt, and a
-- T-shirt print lies on the chest: a bought hoodie was hidden under them. While it is worn they step back; taken off, they return.
local LIMBS={shirt={"UpperTorso","LowerTorso","LeftUpperArm","LeftLowerArm","RightUpperArm","RightLowerArm"},pants={"LeftUpperLeg","LeftLowerLeg","RightUpperLeg","RightLowerLeg"}}
local function bare(character,slot,on)
    local function own(p,property)
        local key="NYDOwn"..property
        if on then if p[property]~="" then p:SetAttribute(key,p[property]) p[property]="" end
        elseif p:GetAttribute(key) then if p[property]=="" then p[property]=p:GetAttribute(key) end p:SetAttribute(key,nil) end
    end
    for _,name in ipairs(LIMBS[slot] or {}) do local p=character:FindFirstChild(name) if p and p:IsA("MeshPart") then pcall(own,p,"TextureID")
        local box=p:FindFirstChild("NYDOwnSkin") -- R168: a body with a material of its own hid every sleeve: it waits in a folder while a shirt is worn
        if on then local q=p:FindFirstChildOfClass("SurfaceAppearance") if q then if not box then box=Instance.new("Folder") box.Name="NYDOwnSkin" box.Parent=p end q.Parent=box end
        elseif box then for _,q in ipairs(box:GetChildren()) do q.Parent=p end box:Destroy() end
    end end
    if slot=="shirt" then for _,q in ipairs(character:GetChildren()) do if q:IsA("ShirtGraphic") then pcall(own,q,"Graphic") end end end
end
local function textile(character,slot,id)
    local class=slot=="shirt" and "Shirt" or "Pants"
    local property=class.."Template"
    local obj=character:FindFirstChildOfClass(class)
    local tex=id and B.TEXTURES[id]
    if not tex or tex<=0 then return end
    if not obj then obj=Instance.new(class) obj.Name="NYD_"..class obj.Parent=character end
    bare(character,slot,true)
    local uri="rbxassetid://"..tex
    if obj[property]~=uri then obj[property]=uri end
    if obj.Color3~=Color3.new(1,1,1) then obj.Color3=Color3.new(1,1,1) end
end
function B.apply(pr,c,p,appearance)
    if not c then return end
    local old=originals[c] or {} originals[c]=old
    local s=B.state(pr)
    local ready=true
    if p and not appearance then local ok,loaded=pcall(function() return p:HasAppearanceLoaded() end) if ok and loaded==false then ready=false end end
    if ready then
    for _,slot in ipairs({"shirt","pants"}) do
        local class=slot=="shirt" and "Shirt" or "Pants" local prop=class.."Template"
        local obj=c:FindFirstChildOfClass(class)
        local id=B.dressed(pr,slot) local tex=id and B.TEXTURES[id]
        if not old[slot] or appearance and obj and obj[prop]~=(tex and "rbxassetid://"..tex) then
            old[slot]={template=obj and obj[prop] or nil,color=obj and obj.Color3 or nil,had=obj~=nil}
        end
        if not (tex and tex>0) then bare(c,slot,false) end
        if tex and tex>0 then textile(c,slot,id)
        elseif old[slot].had then
            if not obj then obj=Instance.new(class) obj.Parent=c end
            local uri,color=old[slot].template or "",old[slot].color or Color3.new(1,1,1)
            if obj[prop]~=uri then obj[prop]=uri end
            if obj.Color3~=color then obj.Color3=color end
        elseif obj and obj.Name=="NYD_"..class then obj:Destroy() end
    end
    layers(c,old,B.dressed(pr,"shirt"),B.dressed(pr,"pants"))
    end
    -- Reuse the exact existing real wrist model for unchanged equipment. Refreshes from
    -- clothing purchases, texture readiness or appearance load must not churn 10–16 MeshParts.
    local previous=c:FindFirstChild("NYDWristwatch")
    local wrist=c:FindFirstChild("LeftLowerArm") or c:FindFirstChild("Left Arm")
    local watch=s.equipped.watch
    if not wrist or not wrist:IsA("BasePart") or not watch or not B.available(B.byID[watch]) then watch=nil end
    local saved=old.watch
    local valid=watch~=nil and saved~=nil and previous~=nil and previous==saved.model
        and previous:IsA("Model") and saved.id==watch and saved.wrist==wrist
        and (saved.size-wrist.Size).Magnitude<.001 and previous:GetAttribute("BoutiqueItem")==watch
    if valid then
        local count=0
        for _,q in ipairs(previous:GetChildren()) do if q:IsA("MeshPart") then
            local weld=q:FindFirstChildWhichIsA("WeldConstraint") or q:FindFirstChildOfClass("Weld")
            if q.Anchored or q.CanCollide or not weld or weld.Part0~=wrist or weld.Part1~=q or not weld.Enabled then valid=false break end
            count+=1
        end end
        if count<1 or count~=previous:GetAttribute("BoutiqueMeshCount") then valid=false end
    end
    if not valid then
        if previous then previous:Destroy() end
        old.watch=nil
        if watch then
            local model=B.watch(c,watch,wrist.CFrame*C(0,-wrist.Size.Y*.32,0),wrist.Size.X,wrist.Size.Z,wrist,nil,"arm")
            if model then old.watch={id=watch,model=model,wrist=wrist,size=wrist.Size} else watch=nil end
        end
    end
    if p and p:GetAttribute("BoutiqueWatch")~=(watch or "") then p:SetAttribute("BoutiqueWatch",watch or "") end
end

-- The house behind the front is solid (R87): the front itself is a model that the server raises, the shop is a room above the street.
function B.front(G,parent,s,w,d,color)
    local p=G.part(parent,s.frame*C(0,7.5,d/2),V(w,15,d),color,M.Concrete) p.Name="BoutiqueShell_"..s.lot
end
function B.inside(p,site)
    if not p:GetAttribute("InStore") or p:GetAttribute("Room")~=site.boutique then return false end
    local c=p.Character local root=c and c:FindFirstChild("HumanoidRootPart") if not root then return false end
    local v,q=site.room:PointToObjectSpace(root.Position),site.inner
    return math.abs(v.X)<=q[1]/2 and v.Y>=0 and v.Y<=q[2] and math.abs(v.Z)<=q[3]/2
end
-- a figure for a plinth: Roblox's own avatar, never a homemade dummy
local function figure(parent,name,cf,wear)
    local desc=Instance.new("HumanoidDescription")
    local ok,rig=pcall(function() return game:GetService("Players"):CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R15) end)
    desc:Destroy()
    if not ok or not rig or not rig:IsA("Model") then return end
    for _,p in ipairs(rig:GetDescendants()) do if p:IsA("BasePart") then p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Color=rgb(0xB4B1AD) elseif p:IsA("LuaSourceContainer") then p:Destroy() end end
    local face=rig:FindFirstChild("face",true) if face and face:IsA("Decal") then face:Destroy() end
    local human=rig:FindFirstChildOfClass("Humanoid") if human then human.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
    rig.Name="Lookbook_"..name rig:PivotTo(cf)
    for _,id in ipairs(wear) do local i=B.byID[id]
        if i.slot=="shirt" or i.slot=="pants" then textile(rig,i.slot,id) else B.accessory(rig,rig,i) end
    end
    rig.Parent=parent return rig
end
function B.server(ctx)
    local folder=Instance.new("Folder") folder.Name="NYDBoutiques" folder.Parent=workspace
    local remote=Instance.new("RemoteFunction") remote.Name="BoutiqueNet" remote.Parent=ctx.store
    local open=Instance.new("RemoteEvent") open.Name="BoutiqueOpen" open.Parent=ctx.store
    B.checkTextures(function() for p,pr in pairs(ctx.profile) do if p.Character then ctx.refresh(p) end end end)
    local asked,last,catalogAt=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
    local Http=game:GetService("HttpService")
    local function allowed(p,site)
        if not ctx.profile[p] or p:GetAttribute("OnFoot")~=true or (p:GetAttribute("Wanted") or 0)>0 or p:GetAttribute("InApartment") then return false end
        local c=p.Character local root=c and c:FindFirstChild("HumanoidRootPart") local h=c and c:FindFirstChildOfClass("Humanoid")
        if not root or root.Anchored or not h or h.Health<=0 then return false end
        return B.inside(p,site)
    end
    local function siteFor(id) for _,s in ipairs(ctx.R.salons) do if s.boutique==id then return s end end end
    local function catalogue(pr,site)
        local items={} local moreSoon=false
        for _,i in ipairs(B.ITEMS) do if i.shop==site.boutique and not i.hidden then
            local available,owned=B.available(i),B.has(pr,i)
            -- A wristwatch never appears here until BOTH reviewed sources are approved and loaded.
            -- Historic ownership/equip metadata remains in the save, but no rejected label leaks.
            if available or i.slot~="watch" and owned then
                items[#items+1]={id=i.id,slot=i.slot,title=i.title,desc=i.desc,price=i.price,color=i.color,pair=i.pair,owned=owned,active=B.worn(pr,i),available=available}
            elseif i.slot=="watch" then moreSoon=true end
        end end
        return {items=items,title=site.name,shop=site.boutique,cash=pr.cash,temporary=pr.readOnly==true,moreSoon=moreSoon}
    end
    remote.OnServerInvoke=function(p,op,shop,id,token)
        if type(shop)~="string" or #shop>16 or type(op)~="string" then return nil end
        if op=="case" or op=="wear" then -- R167: the case at home and in the phone: only what is owned, only the wrist
            local pr=ctx.profile[p] if not pr then return nil end local st=B.state(pr)
            if op=="wear" then
                local now=os.clock() if now-(last[p] or -10)<.2 then return "wait" end last[p]=now
                local item=type(id)=="string" and B.byID[id] if not item or item.slot~="watch" or not st.owned[id] or not B.available(item) then return nil end
                B.put(pr,item,not B.worn(pr,item)) ctx.mark(p,pr) ctx.refresh(p) if not pr.readOnly then task.spawn(ctx.save,p) end
            end
            local own={} for _,i in ipairs(B.ITEMS) do if i.slot=="watch" and st.owned[i.id] then own[i.id]=true end end
            return {owned=own,active=B.state(pr).equipped.watch or ""}
        end
        local site=siteFor(shop)
        if not site then return nil end
        if op=="close" then asked[p]=nil return true end -- also clears confirmation when leaving the zone
        if not allowed(p,site) then asked[p]=nil return nil end
        local pr=ctx.profile[p]
        if op=="catalog" then
            local now=os.clock() if now-(catalogAt[p] or -10)<.3 then return nil end
            catalogAt[p]=now asked[p]=nil
            return catalogue(pr,site)
        end
        if type(id)~="string" or #id>32 then return nil end
        local item=B.byID[id] if not item or item.shop~=shop or item.hidden then return nil end
        if op~="buy" and op~="equip" and op~="remove" then return nil end
        local now=os.clock() if now-(last[p] or -10)<.2 then return "wait" end last[p]=now
        if pr.readOnly then asked[p]=nil return "temporary" end
        local owned=B.has(pr,item)
        if op~="buy" or owned then asked[p]=nil end
        if op=="remove" then
            if not B.worn(pr,item) then return "not_worn" end
            B.put(pr,item,false)
        elseif not B.available(item) then asked[p]=nil return "unavailable"
        elseif not owned then
            if op~="buy" then return "not_owned" end
            if pr.cash<item.price then asked[p]=nil return "cash" end
            local a=asked[p]
            -- An old selection must never turn a new visible Buy tap into an unseen charge.
            -- Only the explicit current second tap can return the exact one-use server challenge.
            if not a or a.id~=id or now-a.t>9 or type(token)~="string" or #token>64 or token~=a.token then
                local t=Http:GenerateGUID(false) asked[p]={id=id,t=now,token=t} return "confirm",t
            end
            asked[p]=nil
            if not ctx.spend(p,item.price,"boutique:"..id) then return "cash" end
            if item.gear then pr.owned[id]=true else B.state(pr).owned[id]=true end
            B.put(pr,item,true)
        else
            B.put(pr,item,true)
        end
        ctx.mark(p,pr)
        ctx.refresh(p)
        task.spawn(ctx.save,p)
        return catalogue(pr,site)
    end
    local Rooms=require(ctx.store:WaitForChild("Rooms"))
    local function rootOf(p) local c=p.Character local r,h=c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid") if r and h and h.Health>0 then return r,h end end
    local function move(p,cf) local r=rootOf(p) if r and not r.Anchored then r.AssemblyLinearVelocity=Vector3.zero r.CFrame=cf end end
    for _,site in ipairs(ctx.R.salons) do
        local key=site.boutique
        local model=Instance.new("Model") model.Name="Boutique_"..key model.Parent=folder
        Rooms.raise("front_"..key,site.front,{parent=model}) Rooms.raise("room_"..key,site.room,{parent=model})
        local function spot(room,cf,mark,name,action,reach,hold)
            local p=Instance.new("Part") p.Name=name.."Spot" p.Size=V(1,1,1) p.CFrame=Rooms.mark(room,cf,mark) p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Parent=model
            local pr=Instance.new("ProximityPrompt") pr.Name=name pr.ActionText=action pr.ObjectText=site.name pr.MaxActivationDistance=reach pr.RequiresLineOfSight=false pr.HoldDuration=hold pr.Style=Enum.ProximityPromptStyle.Custom pr.Parent=p
            return pr,p
        end
        local enter,door=spot("front_"..key,site.front,"door","BoutiqueDoor","Войти",8,.3)
        local leave=spot("room_"..key,site.room,"out","BoutiqueOut","Выйти на улицу",7,.3)
        local counter=spot("room_"..key,site.room,"terminal","BoutiqueCounter","Открыть каталог",16,0)
        enter.Triggered:Connect(function(p)
            local r,h=rootOf(p)
            if not r or p:GetAttribute("OnFoot")~=true or p:GetAttribute("InStore") or (r.Position-door.Position).Magnitude>14 then return end
            if (p:GetAttribute("Wanted") or 0)>0 then ctx.note(p,"С РОЗЫСКОМ НЕ ОБСЛУЖИВАЕМ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ") return end
            h:UnequipTools() p:SetAttribute("Room",key) p:SetAttribute("InStore",true)
            move(p,Rooms.mark("room_"..key,site.room,"in"))
        end)
        leave.Triggered:Connect(function(p)
            if not p:GetAttribute("InStore") or p:GetAttribute("Room")~=key then return end
            p:SetAttribute("InStore",false) move(p,Rooms.mark("front_"..key,site.front,"out")*A(0,math.pi,0))
        end)
        counter.Triggered:Connect(function(p) if allowed(p,site) then asked[p]=nil catalogAt[p]=nil open:FireClient(p,key) end end)
        task.spawn(function() -- somebody behind the counter: one of the dressed figures of module Peds
            local cast=game:GetService("ReplicatedStorage"):WaitForChild("NYDSellerCast",120) local src=cast and cast:WaitForChild("Seller"..(key=="time" and 2 or 1),60)
            if not src then return end
            local t=os.clock() while key~="time" and (B.texturesPending>0 or not B.wearSource()) and os.clock()-t<95 do task.wait(.5) end
            local clerk=src:Clone() clerk.Name="Продавец" local h=clerk:FindFirstChildOfClass("Humanoid") if not h then return end
            h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None h.MaxHealth=1e9 h.Health=1e9 clerk.HumanoidRootPart.Anchored=true
            clerk:PivotTo(Rooms.mark("room_"..key,site.room,"clerk"))
            for _,id in ipairs(key=="relic" and {"relic_jacket","relic_jeans","relic_chain"} or key=="palisade" and {"look_1_6","look_2_3","look_3_1"} or key=="crowe" and {"crowe_chester","crowe_chester_p"} or {}) do local i=B.byID[id]
                if PIECES[i.slot] then B.accessory(clerk,clerk,i,true) else textile(clerk,i.slot,id) end
            end
            clerk.Parent=model
            local idle=Instance.new("Animation") idle.AnimationId="rbxassetid://507766666" local an=h:FindFirstChildOfClass("Animator") or Instance.new("Animator",h)
            local ok,tr=pcall(an.LoadAnimation,an,idle) if ok then tr.Looped=true tr:Play() end
        end)
        task.spawn(function()
            local s=shelf() local t=os.clock()
            while (key=="time" and (not s or not s:GetAttribute("FashionReady")) or key~="time" and (B.texturesPending>0 or not B.wearSource())) and os.clock()-t<95 do
                task.wait(.5) s=shelf()
            end
            if key~="palisade" then for p,pr in pairs(ctx.profile) do if p.Character and (B.dressed(pr,"watch") or B.dressed(pr,"cap") or B.dressed(pr,"glasses") or B.dressed(pr,"chain")) then ctx.refresh(p) end end end
            for k,wear in ipairs(B.LOOKS[key] or {}) do figure(model,wear[1],Rooms.mark("room_"..key,site.room,"look"..k),wear) end
        end)
    end
end

-- R64: locally hide subpixel distant WORLD watch meshes, not ownership or avatar state.
-- Streaming is off, and the reviewed world meshes use Precise fidelity. The local/FPS
-- watch and ViewportFrame previews are deliberately never visited by this controller.
B.VISIBILITY={wrist={60,90,145,220},display={180,250,350,500}}
function B.newVisibility(owner,getPlayers,getFolder)
    local hidden,displays,sites,folderConnections={},{},{},{}
    local folder
    local function restore(p,old)
        -- ChildRemoved may mean temporary nil-parent or Destroy; preserve surviving pixels either way.
        pcall(function() if p.LocalTransparencyModifier==1 then p.LocalTransparencyModifier=old end end)
    end
    local function show(group)
        local state=hidden[group] if not state then return end
        hidden[group]=nil state.conn:Disconnect() state.removed:Disconnect()
        for p,old in pairs(state.prior) do
            restore(p,old)
        end
    end
    local function hide(group)
        if hidden[group] then return end -- stable distance never touches the MeshParts again
        local state={prior={}} hidden[group]=state
        local function part(p)
            if hidden[group]~=state or p.Parent~=group then return end
            if p:IsA("MeshPart") and state.prior[p]==nil then
                state.prior[p]=p.LocalTransparencyModifier
                if p.LocalTransparencyModifier~=1 then p.LocalTransparencyModifier=1 end
            end
        end
        state.conn=group.ChildAdded:Connect(part) -- late-replicated children use the same local-only rule
        state.removed=group.ChildRemoved:Connect(function(p)
            if hidden[group]~=state or p.Parent==group then return end
            local old=state.prior[p] state.prior[p]=nil
            if old~=nil then restore(p,old) end
        end)
        for _,p in ipairs(group:GetChildren()) do part(p) end
    end
    local function watchGroup(g)
        return g and g:IsA("Model") and g.Name=="NYDWristwatch" and type(g:GetAttribute("BoutiqueItem"))=="string"
    end
    local function detachSite(site)
        local connections=sites[site] if not connections then return end
        sites[site]=nil for _,c in ipairs(connections) do c:Disconnect() end
        for g in pairs(displays) do if g.Parent==site or not g.Parent then show(g) displays[g]=nil end end
    end
    local function attachSite(site)
        if site.Parent~=folder or not site:IsA("Model") or site.Name~="Boutique_time" or sites[site] then return end
        local function added(g) if sites[site] and g.Parent==site and g:IsA("Model") and g.Name=="NYDWristwatch" then displays[g]=true end end
        sites[site]={site.ChildAdded:Connect(added),site.ChildRemoved:Connect(function(g) if displays[g] and g.Parent~=site then displays[g]=nil show(g) end end)}
        for _,g in ipairs(site:GetChildren()) do added(g) end -- just once for this site, not per tick
    end
    local function setFolder(nextFolder)
        if folder==nextFolder then return end
        for _,c in ipairs(folderConnections) do c:Disconnect() end folderConnections={}
        for s in pairs(sites) do detachSite(s) end
        for g in pairs(displays) do show(g) displays[g]=nil end
        folder=nextFolder
        if folder then
            folderConnections={folder.ChildAdded:Connect(attachSite),folder.ChildRemoved:Connect(function(s) if s.Parent~=folder then detachSite(s) end end)}
            for _,s in ipairs(folder:GetChildren()) do attachSite(s) end
        end
    end
    local function tick(position,quality)
        if not position then return end
        quality=math.clamp(math.floor(tonumber(quality) or 2),1,4)
        setFolder(getFolder())
        local seen={}
        local function update(g,at,limit)
            seen[g]=true local delta=position-at
            -- Two thresholds avoid toggling at the edge as camera/player moves. All nearer models stay exact.
            local threshold=hidden[g] and limit or limit*1.12
            if delta:Dot(delta)>threshold*threshold then hide(g) else show(g) end
        end
        for _,p in ipairs(getPlayers()) do if p~=owner then
            local c=p.Character local root=c and c:FindFirstChild("HumanoidRootPart")
            local g=c and c:FindFirstChild("NYDWristwatch")
            if root and root:IsA("BasePart") and watchGroup(g) then update(g,root.Position,B.VISIBILITY.wrist[quality]) end
        end end
        for g in pairs(displays) do
            if g.Parent and watchGroup(g) then update(g,g:GetPivot().Position,B.VISIBILITY.display[quality]) end
        end
        -- Character reset, unequip or leaving removes stale subscriptions and restores any surviving part.
        for g in pairs(hidden) do if not seen[g] then show(g) end end
    end
    local function stop()
        setFolder(nil)
        for g in pairs(hidden) do show(g) end
    end
    return {tick=tick,stop=stop}
end

-- Frame actual displayed body/mesh bounds, not unrelated oversized accessories.
local TOP={UpperTorso=true,LowerTorso=true,LeftUpperArm=true,RightUpperArm=true,LeftLowerArm=true,RightLowerArm=true,LeftHand=true,RightHand=true,Torso=true,["Left Arm"]=true,["Right Arm"]=true}
local BOTTOM={LowerTorso=true,LeftUpperLeg=true,RightUpperLeg=true,LeftLowerLeg=true,RightLowerLeg=true,LeftFoot=true,RightFoot=true,["Left Leg"]=true,["Right Leg"]=true}
local HEAD={Head=true}
function B.previewPoints(model,slot,full)
    local points={} local select=(slot=="shirt" or slot=="chain") and TOP or slot=="pants" and BOTTOM or HEAD
    for _,p in ipairs(model:GetChildren()) do
        local body=p:IsA("BasePart") and (TOP[p.Name] or BOTTOM[p.Name] or p.Name=="Head")
        if slot=="watch" and p:IsA("MeshPart") or slot~="watch" and body and (full or select[p.Name]) then
            for _,x in ipairs({-.5,.5}) do for _,y in ipairs({-.5,.5}) do for _,z in ipairs({-.5,.5}) do
                points[#points+1]=p.CFrame:PointToWorldSpace(V(p.Size.X*x,p.Size.Y*y,p.Size.Z*z))
            end end end
        end
    end
    return points
end
function B.previewCamera(points,angle,aspect)
    if #points==0 then return end
    local lo,hi=points[1],points[1]
    for _,p in ipairs(points) do lo=V(math.min(lo.X,p.X),math.min(lo.Y,p.Y),math.min(lo.Z,p.Z)) hi=V(math.max(hi.X,p.X),math.max(hi.Y,p.Y),math.max(hi.Z,p.Z)) end
    local focus=(lo+hi)*.5
    local direction=V(math.sin(angle),.09,math.cos(angle)).Unit
    local orientation=C(focus+direction,focus).Rotation
    -- Keep corners inside 80% of each frustum half, including each corner's near-side depth.
    local ty=math.tan(math.rad(35/2))*.8 local tx=ty*math.max(.25,aspect)
    local distance=.25
    for _,p in ipairs(points) do
        local q=orientation:VectorToObjectSpace(p-focus)
        distance=math.max(distance,q.Z+math.max(math.abs(q.X)/tx,math.abs(q.Y)/ty,.08))
    end
    return C(focus+direction*distance,focus)
end

function B.client(ctx)
    local player,street=ctx.player,ctx.street
    local net=ctx.store:WaitForChild("BoutiqueNet") local open=ctx.store:WaitForChild("BoutiqueOpen")
    local gui,data,selected,busy,notice=nil,nil,1,false,""
    local active,orbit,modeToggle,actionTap,confirmation
    local selectionEpoch=0
    local function clearConfirmation() confirmation=nil selectionEpoch+=1 end
    local function close()
        if gui then gui:Destroy() gui=nil street.menu=false street.clearInput() end
        local shop=active active=nil orbit=nil modeToggle=nil actionTap=nil clearConfirmation()
        if shop then task.spawn(function() pcall(function() net:InvokeServer("close",shop) end) end) end
    end
    -- R87: every house has its own colours and letters; one layout for a phone, a tablet and a wide screen, all in points of one scale
    local LOOK={
        relic={base=0x111216,panel=0x1C1D23,on=0x33353F,ink=0xF1F2F5,sub=0x9A9DA8,accent=0xD3D6DC,press=0x15161B,view=0x2A2B33,font=Enum.Font.GrenzeGotisch,size=31,name="Graven"},
        time={base=0x10211B,panel=0x19312A,on=0x2A4B40,ink=0xF7F0E1,sub=0xA6B5A9,accent=0xE0BB74,press=0x14211B,view=0x24332D,font=Enum.Font.Bodoni,size=29},
        crowe={base=0x12231C,panel=0x1B3229,on=0x2F5243,ink=0xF6EFDF,sub=0xA9B8AC,accent=0xE0BD74,press=0x14211B,view=0x2A3C33,font=Enum.Font.Bodoni,size=24},
        palisade={base=0xF5EDE0,panel=0xE8DDCB,on=0xF6B69F,ink=0x24262A,sub=0x73695D,accent=0xDF5B39,press=0xFFF6E9,view=0xD5CCBD,font=Enum.Font.GothamBlack,size=24},
    }
    local NAMES={crowe={shirt="Костюмы",cap="Шляпы"}}
    local TABS={shirt="Верх",pants="Низ",cap="Кепки",glasses="Очки",chain="Цепи",watch="Часы"}
    local tab
    local function dollars(n) local t=tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") return "$"..t end
    local function draw()
        if not gui or not data then return end
        orbit=nil modeToggle=nil actionTap=nil
        local before=gui:FindFirstChild("Boutique") local kept=before and before:FindFirstChild("Catalogue") local scroll,keptTab=kept and kept.CanvasPosition,before and before:GetAttribute("Tab")
        gui:ClearAllChildren()
        local T=LOOK[data.shop] or LOOK.relic
        local vp=ctx.camera().ViewportSize local portrait=vp.X<vp.Y*1.10 or vp.X<500
        local top=game:GetService("GuiService"):GetGuiInset().Y vp=Vector2.new(vp.X,math.max(200,vp.Y-top)) -- the bar of the app stays free
        local k=portrait and math.clamp(math.min(vp.X/390,vp.Y/730),.7,1.7) or math.clamp(math.min(vp.X/800,vp.Y/334),.7,1.7)
        local W,H=portrait and vp.X/k-16 or math.min(vp.X/k-28,900),portrait and math.min(vp.Y/k-14,860) or math.min(vp.Y/k-12,470)
        local function box(parent,name,x,y,w,h,color,class,round)
            local f=Instance.new(class or "Frame") f.Name=name f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x*k,y*k) f.Size=UDim2.fromOffset(w*k,h*k)
            if color then f.BackgroundColor3=rgb(color) else f.BackgroundTransparency=1 end
            if round then local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,round*k) c.Parent=f end
            f.Parent=parent return f
        end
        local function write(parent,name,text,x,y,w,h,color,size,font,align)
            local t=box(parent,name,x,y,w,h,nil,"TextLabel") t.Text=text t.TextColor3=rgb(color) t.TextSize=size*k t.Font=font or Enum.Font.GothamMedium
            t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd return t
        end
        local function button(parent,name,text,x,y,w,h,bg,fg,size,round)
            local b=box(parent,name,x,y,w,h,bg,"TextButton",round or 9) b.Text=text b.TextColor3=rgb(fg) b.TextSize=size*k b.Font=Enum.Font.GothamBold b.Selectable=false return b
        end
        local shade=box(gui,"Shade",0,0,0,0,0x05070A) shade.Position=UDim2.fromOffset(0,-top) shade.Size=UDim2.new(1,0,1,top) shade.BackgroundTransparency=.45 shade.Active=true
        local frame=box(gui,"Boutique",0,0,W,H,T.base,nil,14) frame.AnchorPoint=Vector2.new(.5,.5) frame.Position=UDim2.fromScale(.5,.5) frame.Active=true
        local lw=portrait and W or 316 -- the column of the list
        write(frame,"House",T.name or data.title,18,8,lw-(portrait and 70 or 30),38,T.ink,T.size,T.font)
        write(frame,"Cash",dollars(data.cash),18,44,lw-36,18,T.accent,15,Enum.Font.GothamBold)
        local close_=button(frame,"Close","×",W-52,8,44,44,T.panel,T.ink,26) close_.ZIndex=5 close_.Activated:Connect(close)
        if #data.items==0 then
            local coming=box(frame,"ComingSoon",18,80,W-36,H-98,T.panel,nil,12)
            write(coming,"A","СКОРО В ПРОДАЖЕ",0,20,W-36,30,T.ink,19,Enum.Font.GothamBold,Enum.TextXAlignment.Center) write(coming,"B","Загляните чуть позже",0,54,W-36,22,T.sub,14,nil,Enum.TextXAlignment.Center)
            return
        end
        selected=math.clamp(selected,1,#data.items) local item=data.items[selected]
        local slots,seen={},{} for _,i in ipairs(data.items) do if not seen[i.slot] then seen[i.slot]=true slots[#slots+1]=i.slot end end
        if not tab or not seen[tab] then tab=item.slot end
        frame:SetAttribute("Tab",tab)
        -- where the parts stand
        local vx,vy,vw,vh,ty,ly,lh,by if portrait then
            vh=math.floor(H*.40) vx,vy,vw=12,70,W-24 ty=vy+vh+76 ly=#slots>1 and ty+42 or ty by=H-58 lh=by-ly-10
        else
            vx,vy,vw,vh=lw+6,10,W-lw-18,H-134 ty,ly=70,#slots>1 and 110 or 74 lh=H-ly-12 by=H-56
        end
        local rx,rw=portrait and 16 or vx+2,portrait and W-32 or vw-4 local ny=vy+vh+6 -- the thing itself: name, price, words
        if #slots>1 then local w=(lw-30-(#slots-1)*5)/#slots for n,slot in ipairs(slots) do
            local b=button(frame,"Tab_"..slot,NAMES[data.shop] and NAMES[data.shop][slot] or TABS[slot] or slot,12+(n-1)*(w+5),ty,w,34,slot==tab and T.accent or T.panel,slot==tab and T.press or T.ink,13)
            b.Activated:Connect(function() if tab==slot then return end tab=slot for q,i in ipairs(data.items) do if i.slot==slot then selected=q break end end clearConfirmation() notice="" draw() end)
        end end
        local list=box(frame,"Catalogue",12,ly,lw-24,lh,nil,"ScrollingFrame") list.ScrollBarThickness=3 list.ScrollBarImageColor3=rgb(T.sub) list.ScrollingDirection=Enum.ScrollingDirection.Y list.Active=true
        local n=0 for q,i in ipairs(data.items) do if i.slot==tab then
            local row=box(list,"Row_"..i.id,0,n*50,lw-30,45,q==selected and T.on or T.panel,"TextButton",9) row.Text="" row.AutoButtonColor=true row.Selectable=false
            local dot=0 if i.color then dot=22 local d=box(row,"Dot",11,15,15,15,i.color,nil,8) local e=Instance.new("UIStroke") e.Color=rgb(T.sub) e.Thickness=1 e.Transparency=.4 e.Parent=d end
            write(row,"Name",i.title:match("/ (.+)$") or i.title,12+dot,0,lw-30-24-dot-92,45,T.ink,14,Enum.Font.GothamBold)
            write(row,"State",i.active and "Надето" or not i.available and "Нет" or i.owned and "Куплено" or dollars(i.price),lw-30-104,0,94,45,(i.active or i.owned) and T.sub or T.accent,14,Enum.Font.GothamBold,Enum.TextXAlignment.Right)
            row.Activated:Connect(function() if busy then return end selected=q clearConfirmation() notice="" draw() end) n+=1
        end end
        if data.moreSoon then write(list,"MoreSoon","Новые модели скоро",0,n*50,lw-30,34,T.sub,13,nil,Enum.TextXAlignment.Center) n+=.7 end
        list.CanvasSize=UDim2.fromOffset(0,n*50*k) if scroll and keptTab==tab then list.CanvasPosition=scroll end
        -- the picture: the visitor himself in the thing
        local view=box(frame,"Preview",vx,vy,vw,vh,T.view,"ViewportFrame",12) view.ClipsDescendants=true
        view.Ambient=rgb(0xC9C6C0) view.LightColor=rgb(0xFFF6E5) view.LightDirection=V(-.6,-1,-.8)
        local cam=Instance.new("Camera") cam.FieldOfView=35 cam.Parent=view view.CurrentCamera=cam
        local model,full,angle=nil,item.pair~=nil,math.pi-.1
        local function rotate(delta)
            if not model then return end angle+=delta
            if item.slot=="watch" then
                local size=view.AbsoluteSize local a=size.X>4 and size.Y>4 and size.X/size.Y or vw/vh local d=1.02/(2*math.tan(math.rad(17.5))*math.min(1,a)) local at=V(0,0,-.5)
                cam.CFrame=C(at+V(math.sin(angle)*.96,.28,math.cos(angle)*.96)*d,at+V(0,-.02,0)) return
            end
            local size=view.AbsoluteSize local cf=B.previewCamera(B.previewPoints(model,item.slot,full),angle,size.X>4 and size.Y>4 and size.X/size.Y or vw/vh)
            if cf then cam.CFrame=cf end
        end
        local world=Instance.new("WorldModel") world.Parent=view
        if item.available and item.slot=="watch" then
            model=B.watch(world,item.id,A(0,0,-math.pi/2),1,1) angle=math.pi-.32
        elseif item.available and player.Character then
            local source=player.Character local orig=source.Archivable source.Archivable=true local rig=source:Clone() source.Archivable=orig
            if rig then
                for _,obj in ipairs(rig:GetDescendants()) do
                    if obj:IsA("LuaSourceContainer") or obj:IsA("Tool") or obj.Name=="NYDStyle" then obj:Destroy()
                    elseif obj:IsA("BasePart") then obj.Anchored=true obj.CanCollide=false end
                end
                for _,obj in ipairs(rig:GetChildren()) do if obj:IsA("Accessory") and occludes(obj,item.slot=="shirt",item.slot=="pants" or item.pair~=nil) then obj:Destroy() end end
                rig:PivotTo(C()) rig.Parent=world model=rig
                if item.slot=="shirt" or item.slot=="pants" then textile(rig,item.slot,item.id) if item.pair then textile(rig,"pants",item.pair) end else B.accessory(rig,rig,B.byID[item.id] or item) end
            end
        end
        if not model then write(view,"Empty","Модель ещё загружается",0,vh/2-14,vw,28,T.ink,15,nil,Enum.TextXAlignment.Center)
        else
            local controls=box(frame,"PreviewControls",vx,vy+vh-52,vw,48) controls.ZIndex=4
            local left=button(controls,"RotateLeft","‹",8,2,44,44,T.base,T.ink,24) local right=button(controls,"RotateRight","›",vw-52,2,44,44,T.base,T.ink,24) left.BackgroundTransparency=.25 right.BackgroundTransparency=.25
            orbit=rotate
            left.Activated:Connect(function() rotate(-.5) end)
            right.Activated:Connect(function() rotate(.5) end)
            if item.slot~="watch" then
                local mode=button(controls,"PreviewMode",full and "ДЕТАЛИ" or "ОБРАЗ",vw/2-52,2,104,44,T.base,T.ink,13) mode.BackgroundTransparency=.25
                modeToggle=function() full=not full mode.Text=full and "ДЕТАЛИ" or "ОБРАЗ" rotate(0) end
                mode.Activated:Connect(modeToggle)
            end
        end
        if model and item.slot=="watch" and ctx.G.watches then ctx.G.watches.stage(view,cam,model,function() return angle end) end
        write(frame,"Title",item.title:match("/ (.+)$") or item.title,rx,ny,rw-(item.owned and 0 or 100),24,T.ink,17,Enum.Font.GothamBold)
        if not item.owned then write(frame,"Price",dollars(item.price),rx+rw-110,ny,110,24,item.price>data.cash and 0xE5484D or T.accent,17,Enum.Font.GothamBlack,Enum.TextXAlignment.Right) end
        local description=write(frame,"Description",item.desc,rx,ny+25,rw,34,T.sub,13) description.TextWrapped=true description.TextYAlignment=Enum.TextYAlignment.Top description.Visible=notice==""
        local status=write(frame,"Status",notice,rx,ny+25,rw,34,T.accent,14,Enum.Font.GothamBold) status.TextWrapped=true status.TextYAlignment=Enum.TextYAlignment.Top
        local pending=confirmation and confirmation.id==item.id and os.clock()<confirmation.untilAt
        local ready=item.available or item.active
        local action=item.active and "СНЯТЬ" or not item.available and "СКОРО" or item.owned and "НАДЕТЬ" or (pending and "ДА, КУПИТЬ ЗА " or "КУПИТЬ ЗА ")..dollars(item.price)
        local plain=item.active or not ready
        local btn=button(frame,"Action",action,portrait and 12 or vx,by,portrait and W-24 or vw,46,plain and T.panel or T.accent,plain and T.ink or T.press,16,11) btn.Font=Enum.Font.GothamBlack
        if not ready then btn.Active=false btn.AutoButtonColor=false btn.TextColor3=rgb(T.sub) end
        rotate(0)
        -- AbsoluteSize may settle after the first frame; recalculating only on a real size change.
        local resize=view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if view.Parent then rotate(0) end end)
        view.Destroying:Connect(function() resize:Disconnect() end)
        actionTap=function()
            if busy or not gui or not item.available and not item.active then return end
            local current,epoch=gui,selectionEpoch
            local token=confirmation and confirmation.id==item.id and os.clock()<confirmation.untilAt and confirmation.token or nil
            busy=true
            local ok,response,challenge=pcall(function() return net:InvokeServer(item.active and "remove" or item.owned and "equip" or "buy",data.shop,item.id,token) end)
            busy=false
            if gui~=current then return end
            -- Catalogue updates are authoritative even if the player browsed another item while
            -- waiting. Only an unchanged selection may show the reply or arm its confirmation.
            if ok and type(response)=="table" then
                data=response
                if epoch==selectionEpoch then confirmation=nil notice="Готово" end
            elseif epoch==selectionEpoch then
                if ok and response=="confirm" and type(challenge)=="string" and #challenge<=64 then
                    confirmation={id=item.id,token=challenge,untilAt=os.clock()+9}
                    notice="Нажмите ещё раз, чтобы купить"
                else
                    if response~="wait" then confirmation=nil end
                    notice=({cash="Не хватает денег",unavailable="Модель ещё не готова",temporary="Сохранение недоступно",wait="Подождите секунду"})[tostring(response)] or "Операция недоступна"
                end
            end
            draw()
        end
        btn.Activated:Connect(actionTap)
    end
    local function inShop()
        if not street.on or (player:GetAttribute("Wanted") or 0)>0 then return false end
        for _,s in ipairs(ctx.R.salons) do if s.boutique==active then return B.inside(player,s) end end
        return false
    end
    open.OnClientEvent:Connect(function(shop)
        if gui or busy or not street.on or street.menu then return end
        busy=true local ok,response=pcall(function() return net:InvokeServer("catalog",shop) end) busy=false
        if not ok or type(response)~="table" or street.menu then return end
        active=shop if not inShop() then active=nil return end
        street.hidePicker() street.menu=true street.clearInput()
        data=response selected=1 tab=nil clearConfirmation() notice=""
        gui=Instance.new("ScreenGui") gui.Name="NYDBoutique" gui.DisplayOrder=121 gui.ResetOnSpawn=false gui.Parent=player:WaitForChild("PlayerGui")
        draw()
        local original=gui
        task.spawn(function()
            local size=ctx.camera().ViewportSize
            while gui==original do
                task.wait(.25)
                if not inShop() then close() break end
                if confirmation and os.clock()>=confirmation.untilAt then confirmation=nil notice="" draw() end
                if size~=ctx.camera().ViewportSize then size=ctx.camera().ViewportSize draw() end
            end
        end)
    end)
    ctx.input.InputBegan:Connect(function(key,processed) if not processed and gui and key.KeyCode==Enum.KeyCode.Escape then close() end end)
    local Players=game:GetService("Players")
    local visibility=B.newVisibility(player,function() return Players:GetPlayers() end,function() return workspace:FindFirstChild("NYDBoutiques") end)
    -- Sparse presentation-only tick; no workspace descent or watch scan on RenderStepped.
    task.spawn(function()
        while player.Parent do
            local cam=ctx.camera() if cam then visibility.tick(cam.CFrame.Position,ctx.G.quality) end
            task.wait(.6)
        end
        visibility.stop()
    end)
    ctx.G.boutique={close=close,visibility=visibility,orbit=function(delta) if orbit then orbit(delta) end end,previewMode=function() if modeToggle then modeToggle() end end,act=function() if actionTap then actionTap() end end,select=function(id)
        -- Local catalogue navigation only; no ownership, price or server state is changed.
        if gui and data then for k,i in ipairs(data.items) do if i.id==id then selected=k tab=i.slot clearConfirmation() notice="" draw() return true end end end
        return false
    end}
end
return B
