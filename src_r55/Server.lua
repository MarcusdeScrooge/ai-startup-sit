-- Avatars stay in an isolated staging space. Driving is locally responsive.
-- Shared cars are visual only and cannot affect another driver's score.
local Players=game:GetService("Players")
local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
local net=store:WaitForChild("Drivers")
local R=require(store:WaitForChild("Region"))
local exhibit=workspace:FindFirstChild("Exhibit")
if exhibit then exhibit:Destroy() end
-- R48: shared clock (SA-MP pace, 1 game hour per real minute); every server opens at 06:24 in the morning.
workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-6.4*60)
local last={}
local carAt,carStamp,carBearing,damageAt={},{},{},{}
local db,changed,pending
changed,pending={},{}
pcall(function()db=game:GetService("DataStoreService"):GetDataStore("NYDVideo_1")end)
local function validPrefs(n)
    return type(n)=="number" and n%1==0 and n>=0 and n<500000 and string.match(string.format("%06d",n),"^[0-4][01][0-2][1-3][1-5][1-5]$")~=nil
end
local function flush(p)
    local n=changed[p]
    if db and n then
        local ok=pcall(function()db:SetAsync(tostring(p.UserId),n)end)
        if ok and changed[p]==n then changed[p]=nil end
    end
end
local function park(character)
    local root=character:WaitForChild("HumanoidRootPart",15)
    if not root then return end
    root.Anchored=true
    root.CFrame=CFrame.new(0,-121,0)
    local human=character:FindFirstChildOfClass("Humanoid")
    if human then human.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
end
local function join(player)
    if db then task.spawn(function()
        local ok,n=pcall(function()return db:GetAsync(tostring(player.UserId))end)
        if ok and validPrefs(n) and not changed[player] and player.Parent then player:SetAttribute("NYD_Video",n) end
    end) end
    player.CharacterAdded:Connect(park)
    if player.Character then task.spawn(park,player.Character) end
end
-- Imported car bodies (Open Cloud model uploads owned by the experience creator, see assets/manifest.json).
task.spawn(function() require(store:WaitForChild("Midtown")).loadCityKit() end)
local CAR_ASSETS={ -- loaded in this order: player cars first, then the light traffic bodies
    -- v3 bodies (tools/skin2.py): skinned lattice shells, skinned bumpers/hood/boot, hinged doors
    {"civic_v3",108067302126224},{"e46_v3",102816907554672},{"challenger_v3",93279418033653},{"porsche911_v3",116867508052993},
    {"gclass_v3",87275602483415},{"wraith_v3",82511259282977},
    {"taxi_t3",88045070792990},{"corolla_t3",109941600903093},{"gourami_t3",129117582132404},{"gclass_t3",134168848665089},
    {"sprinter_t3",109330901258353},{"eurovan_t3",108860229433865},{"police_t3",134256585218353},
    -- R51: original fictional cars (DanielZhabotinsky, mmcworks, TimBorozdin)
    {"coupe_v3",100123308534243},{"iron_v3",139216291305706},{"lt80_t3",123862313826403},{"sw80_t3",128949970122245},
    {"urban_t3",91546253850578},{"lb85_t3",123214896437880},{"cq89_t3",133945940258285},
    {"asti_v3",124347298193386},
    {"canyon_v3",104535479637269},
    {"phoenix_v3",90107403745878},
    {"rod_v3",78806435945428},
    {"saba_v3",108127531711031},
    {"tozzo_v3",85410445063697},
    {"zhiga_v3",112653094217373},
    {"carter_t3",126321212374081},
    {"chapman_t3",113199589103277},
    {"illinois_t3",81176956403446},
    {"kiri_t3",72500818533672},
    {"lct_t3",70862900575147},
    {"murphy_t3",98150288204941},
    {"negot_t3",123089142446369},
    {"police97_t3",130911246146645},
    {"taxi90_t3",97506667955912},
    {"travel_t3",129247854113408},
    {"trinity_t3",117885070398309},
    {"ace_t3",76101347084373},
    {"alamo_t3",89842611246571},
    {"ambul_t3",101591821196135},
    {"kirir_v3",132338584819260},
    {"sialia_t3",83074040935416},
    {"vantor_v3",74693644860948},
    {"kaveria_v3",84464963170458},
    {"regent_v3",91009415324376},
    {"maywald_v3",71556480647717},{"hai_v3",101401201534196},{"sonder_v3",132362021557102},{"kaban_v3",121476607013857},{"suprema_v3",97164704707932}, -- R57
    {"spectra_v3",105046760736781},
    {"aervelto_v3",119210341558906},
    {"serafina_v3",103954240133269},
    {"valor_v3",114719694815900},
    {"torvane_v3",118600823452527},
    -- real weapon meshes (tools/gunprep.py)
    {"gun_glock2",136731679760995},{"gun_m1911b",114976763389346},{"gun_makarov",102406363699833},{"gun_taser",132886798456066},
    {"gun_mp5",135920900686016},{"gun_thompson",133366702034486},{"gun_remington",117786045125565},{"gun_saiga_lp",125326034414385},
    {"gun_m4",103393477752206},{"gun_ak",133382221933691},{"gun_svd",78064518193104},{"gun_baton",88602805043043},{"gun_chainsaw",82978143598373}}
-- R55: interiors for the cockpit camera (tools_cabin/cabgen.py), one model per car; 0 = not uploaded yet
local CABIN_ASSETS={{"cab_maywald",82120367264157},{"cab_hai",115382362859169},{"cab_sonder",137380596249283},{"cab_kaban",133023391663966},{"cab_suprema",104390345244118},{"cab_kanzo",126414957301243},{"cab_braunhof",109207117560273},{"cab_rampart",75954849859210},{"cab_zuffen",74678218095487},{"cab_gelande",107230289063512},{"cab_sovereign",124167672017831},{"cab_miravo",105159388943537},{"cab_ironvale",101362072645443},
    {"cab_kaveria",131657346432307},{"cab_vantor",108960579490829},{"cab_aervelto",134436681639729},{"cab_torvane",119886923106657},{"cab_valor",102502315488133},{"cab_serafina",136221828730305},{"cab_spectra",100228483083452},{"cab_regent",106591444572413}}
local shelf=Instance.new("Folder")
shelf.Name="NYDAssets"
shelf.Parent=game:GetService("ReplicatedStorage")
task.spawn(function()
    local insert=game:GetService("InsertService")
    -- R52: more than fifty models: six are fetched at a time, the starting car first
    local fetched,nextUp={},0
    for _=1,6 do task.spawn(function()
        while nextUp<#CAR_ASSETS do
            nextUp+=1 local k=nextUp
            local ok,res
            for try=1,3 do
                ok,res=pcall(function() return insert:LoadAsset(CAR_ASSETS[k][2]) end)
                if ok then break end
                task.wait(try*1.5)
            end
            fetched[k]={ok,res}
        end
    end) end
    for k,entry in ipairs(CAR_ASSETS) do
        local name,id=entry[1],entry[2]
        while not fetched[k] do task.wait() end
        local ok,res=fetched[k][1],fetched[k][2]
        fetched[k]={}
        if ok and res then
            local model=res
            local inner=res:GetChildren()
            if #inner==1 and inner[1]:IsA("Model") then model=inner[1] model.Parent=nil res:Destroy() end
            model.Name=name
            if name:match("_v3$") or name:match("_t3$") then
                -- Keep only the joints each skinned part can use (its box plus one lattice cell); the rest would be
                -- replicated to every client for nothing.
                local ref
                for _,d in ipairs(model:GetDescendants()) do if d:IsA("BasePart") and d.Name:find("REF",1,true) then ref=d break end end
                local k=(ref and ref.Size.X>0) and .2/ref.Size.X or 1
                local margin=3.7/k
                for _,part in ipairs(model:GetDescendants()) do
                    if part:IsA("MeshPart") and part.Name:match("^[SQO]") then
                        local half=part.Size/2+Vector3.new(margin,margin,margin)
                        for _,b in ipairs(part:GetDescendants()) do
                            if b:IsA("Bone") and #b:GetChildren()==0 then
                                local ok,rel=pcall(function() return part.CFrame:PointToObjectSpace(b.WorldPosition) end)
                                if ok and (math.abs(rel.X)>half.X or math.abs(rel.Y)>half.Y or math.abs(rel.Z)>half.Z) then b:Destroy() end
                            end
                        end
                    end
                end
            end
            local bones,boned,meshes=0,0,0
            for _,d in ipairs(model:GetDescendants()) do
                if d:IsA("BasePart") then d.Anchored=true d.CanCollide=false d.CanTouch=false d.CanQuery=false end
                if d:IsA("MeshPart") then
                    -- R48: player cars and guns keep their full mesh at any distance (import leaves them Automatic,
                    -- which swaps in a coarse LOD a few car lengths away: the "soapy", cut-looking bodies)
                    if not name:match("_t3$") then pcall(function() d.RenderFidelity=Enum.RenderFidelity.Precise end) end
                    meshes=meshes+1
                    local n=0
                    for _,b in ipairs(d:GetDescendants()) do if b:IsA("Bone") then n=n+1 end end
                    bones=bones+n
                    if n>0 then boned=boned+1 end
                end
            end
            model:SetAttribute("Bones",bones) model:SetAttribute("BonedParts",boned) model:SetAttribute("MeshParts",meshes)
            if name:match("_v3$") or name:match("_t3$") then print("[NYD] asset",name,"meshes",meshes,"boned",boned,"bones",bones) end
            model.Parent=shelf
        else
            warn("NYD asset",name,id,res)
        end
    end
    shelf:SetAttribute("Ready",true)
    -- the cabins come last: nobody waits for them, the cockpit view shows the body's own interior until its cabin is here
    for _,entry in ipairs(CABIN_ASSETS) do
        if entry[2]~=0 then
            local ok,res
            for try=1,3 do ok,res=pcall(function() return insert:LoadAsset(entry[2]) end) if ok then break end task.wait(try*2) end
            if ok and res then
                local model=res
                local inner=res:GetChildren()
                if #inner==1 and inner[1]:IsA("Model") then model=inner[1] model.Parent=nil res:Destroy() end
                model.Name=entry[1]
                model:SetAttribute("Parts",#model:GetDescendants()) -- the device waits until all of them have arrived
                for _,d in ipairs(model:GetDescendants()) do
                    if d:IsA("BasePart") then d.Anchored=true d.CanCollide=false d.CanTouch=false d.CanQuery=false d.CastShadow=false end
                    if d:IsA("MeshPart") then pcall(function() d.RenderFidelity=Enum.RenderFidelity.Precise end) end
                end
                model.Parent=shelf
            else warn("NYD cabin",entry[1],res) end
        end
    end
end)
-- ===== Economy: wallet and owned cars, saved per player. Server is the only authority on money. =====
-- Other server scripts: ServerStorage.NYD_Economy:Invoke("add", player, amount, reason) / ("get", player) / ("spend", player, amount, reason)
local HttpService=game:GetService("HttpService")
local PRICES={kanzo=0,braunhof=45000,rampart=65000,zuffen=140000,loft=25000,studio=0,penthouse=150000,
    hudson=280000,park432=350000,chrysler=420000,empire=600000,parktower=900000, -- flats, see R.flats
    smg=3500,shotgun=5000,rifle=9000,ak=11000}
local WEAPONS={
    pistol={title="NIVOR S17",asset="gun_glock2",damage=30,rate=.18,mag=17,reserve=68,reload=1.6,pellets=1,spread=.003,auto=false,range=360,kick=.016},
    m1911={title="ELDRIN VII",asset="gun_m1911b",damage=52,rate=.27,mag=7,reserve=49,reload=1.7,pellets=1,spread=.004,auto=false,range=360,kick=.028,price=2500},
    makarov={title="МАЛАХИТ • 8",asset="gun_makarov",damage=36,rate=.2,mag=8,reserve=56,reload=1.6,pellets=1,spread=.005,auto=false,range=330,kick=.022,price=1500},
    taser={title="РАЗРЯД • ВОЛЬТ",asset="gun_taser",taser=true,damage=0,rate=1.6,mag=1,reserve=20,reload=1.9,pellets=1,spread=.002,auto=false,range=38,kick=.01,price=1200},
    smg={title="RIVET M30",asset="gun_mp5",damage=19,rate=.075,mag=30,reserve=120,reload=2.1,pellets=1,spread=.012,auto=true,range=260,kick=.006,price=3500},
    thompson={title="LARK • ДЖАЗ",asset="gun_thompson",damage=25,rate=.085,mag=30,reserve=120,reload=2.6,pellets=1,spread=.016,auto=true,range=240,kick=.011,price=6500},
    shotgun={title="BAYMAR • ПОМПА",asset="gun_remington",damage=13,rate=.9,mag=7,reserve=35,reload=.55,shells=true,pellets=9,spread=.06,auto=false,range=120,kick=.05,price=5000},
    saiga={title="КОРШУН • ДРОБЬ",asset="gun_saiga_lp",damage=13,rate=.3,mag=5,reserve=40,reload=2.5,pellets=8,spread=.066,auto=false,range=110,kick=.045,price=8000},
    rifle={title="VAYLEN • R",asset="gun_m4",damage=30,rate=.09,mag=30,reserve=120,reload=2.3,pellets=1,spread=.005,auto=true,range=420,kick=.009,price=9000},
    ak={title="КРЯЖ • 30",asset="gun_ak",damage=38,rate=.1,mag=30,reserve=120,reload=2.6,pellets=1,spread=.011,auto=true,range=400,kick=.016,price=11000},
    tigr={title="СНЕЖНЫЙ БАРС • Д",asset="gun_svd",damage=70,rate=.45,mag=10,reserve=40,reload=2.8,pellets=1,spread=.0012,auto=false,range=900,kick=.034,scope=true,price=15000,hip=.035},
    baton={title="ПАТРУЛЬ • ЖЕЗЛ",asset="gun_baton",melee=true,damage=40,rate=.55,range=7.5,price=300},
    chainsaw={title="ПИЛА • РОКОТ",asset="gun_chainsaw",melee=true,damage=20,rate=.12,auto=true,range=7,price=4000},
    prism={title="VESPER Q15",damage=34,rate=.15,mag=15,reserve=45,reload=1.55,spread=.0022,range=390,kick=.014,price=3200},
    snub={title="ELDRIN • ШЕСТЬ",damage=105,rate=.5,mag=6,reserve=24,reload=2.45,spread=.004,range=285,kick=.05,price=4200},
    belt={title="БУРАН Л-100",damage=42,rate=.105,mag=100,reserve=200,reload=6.9,spread=.015,range=500,kick=.021,price=22000,auto=true},
    tube={title="КРУГ • ОДИН",damage=120,rate=.9,mag=1,reserve=5,reload=2.75,spread=.01,range=245,kick=.06,price=12500,arc=124,radius=14,drop=58},
    rocket={title="ГРОМ • КЕДР-7",damage=156,rate=1,mag=1,reserve=3,reload=4.6,spread=.007,range=470,kick=.075,price=26500,arc=218,radius=19,drop=9},
    six={title="ORISON • КАСКАД",damage=105,rate=.56,mag=6,reserve=12,reload=5.8,spread=.012,range=215,kick=.044,price=34000,arc=115,radius=13,drop=58},
    grenade={title="ГРАНАТА • ИСКРА",damage=110,rate=.9,mag=1,reserve=3,reload=1.05,spread=.02,range=90,kick=.006,price=650,arc=68,radius=15,drop=71},
    polar={title="HALCYR • ДАЛЬ",damage=150,rate=1.15,mag=5,reserve=25,reload=2.25,spread=.00065,range=1160,kick=.045,price=17800,scope=true,hip=.045},
}
local ORDER={"pistol","makarov","m1911","prism","snub","taser","smg","thompson","shotgun","saiga","rifle","ak","tigr","polar","belt","grenade","tube","six","rocket","baton","chainsaw"}
local Atelier={}
do
local A=Atelier
A.styles={}
for slot,items in ipairs({
    {{"Штормовка • Арктика",650,0xc0ced9},{"Куртка • Бордо",850,0x842f43},{"Куртка • Хвойная",750,0x26554c},{"Бомбер • Ночь",1150,0x222432}},
    {{"Карго • Песок",450,0xaf9268},{"Брюки • Графит",350,0x323640},{"Деним • Индиго",550,0x324666}},
    {{"Кепка • Коралл",240,0xe36151},{"Кепка • Молоко",240,0xece7da},{"Кепка • Тень",300,0x191c24}},
    {{"Очки • Дым",320,0x272b35},{"Очки • Янтарь",420,0x9b5736}}
}) do
    for i,r in ipairs(items) do
        local id="look_"..slot.."_"..i
        PRICES[id]=r[2]
        table.insert(A.styles,{id=id,slot="style"..slot,title=r[1],price=r[2],color=r[3],group=({"Куртки","Брюки","Кепки","Очки"})[slot]})
    end
end
A.mods={}
A.map={}
local function mod(m,slot,title,price,desc,allow)
    table.insert(A.mods,{m=m,slot=slot,title=title,price=price,desc=desc,allow=allow})
end
local function normal(k,w) return not w.arc and not w.taser end
local function long(k,w) return normal(k,w) and w.mag>=10 and k~="pistol" and k~="prism" or k=="saiga" or k=="polar" end
A.ext={pistol=24,prism=21,m1911=10,smg=45,thompson=50,shotgun=9,saiga=10,rifle=45,ak=45,tigr=15,belt=150,polar=8}
mod("drum","feed","Увеличенный",1200,"",function(k) return A.ext[k]~=nil end)
mod("heavy","feed","Барабан • 20",2400,"",function(k) return k=="saiga" end)
mod("scope","optic","Оптика",800,"Зум • разброс −18%",function(k,w) return k~="grenade" and not w.scope and not w.taser end)
mod("suppressor","tip","Тихая серия",1500,"Звук тише • отдача −30%",function(k,w) return normal(k,w) and k~="snub" and k~="shotgun" and k~="saiga" end)
mod("brake","tip","Стабилизатор",950,"Отдача −36% • разброс +5%",normal)
mod("grip","rail","Упор",1250,"Отдача −18% • разброс −10%",long)
mod("swift","chip","Профиль • Ритм",1600,"Темп +11% • нагрев +28%",function(k,w) return w.auto end)
mod("focus","chip","Профиль • Фокус",1150,"Разброс −27% • темп −9%",normal)
mod("cool","chip","Профиль • Выносливость",1350,"Нагрев −38% • быстрее остывает",normal)
mod("quick","rig","Подсумок",850,"Перезарядка −10%",function(k) return k~="grenade" end)
mod("copper","finish","Отделка • Медь",550,"Тёплый металл",normal)
mod("ice","finish","Отделка • Лёд",550,"Светлый сплав",normal)
A.limits={grenade=12,rocket=8,tube=18,six=24,belt=400}
A.cost={grenade=110,rocket=430,tube=190,six=185,tigr=18,polar=20,snub=8,shotgun=6,saiga=7,belt=3}
for kind,w in pairs(WEAPONS) do
    if w.price then PRICES[kind]=w.price end
    w.pellets=w.pellets or 1
    w.limit=A.limits[kind] or (w.reserve or 0)*3
    w.pack=w.arc and (kind=="six" and 3 or 1) or w.mag
    w.cost=A.cost[kind] or (w.damage>=30 and 4 or 2)
    if not w.melee then
        for _,m in ipairs(A.mods) do
            local id="mod_"..kind.."_"..m.m
            if m.allow(kind,w) then A.map[id]=m PRICES[id]=m.price
            elseif m.m=="drum" or m.m=="scope" or m.m=="suppressor" then PRICES[id]=m.price end
        end
    end
end
for id,cost in pairs({felsen=89000,sundra=76000,warden=185000,gelande=175000,sovereign=320000,miravo=95000,ironvale=38000}) do PRICES[id]=cost end
function A.active(pr,k,m)
    local id="mod_"..k.."_"..m
    local entry=A.map[id]
    return entry and pr.owned[id] and pr.gear[k..entry.slot]==id or false
end
function A.tune(pr,k)
    local w=table.clone(WEAPONS[k])
    if w.melee then return w end
    local function on(m) return A.active(pr,k,m) end
    if on("heavy") then w.mag=20 w.reload=5.65
    elseif on("drum") then w.mag=A.ext[k] w.reload=k=="saiga" and 3.65 or w.reload*1.36 end
    if on("quick") then w.reload*=.90 end
    if on("scope") then w.scope=true w.spread*=.82 end
    if on("suppressor") then w.kick*=.7 end
    if on("brake") then w.kick*=.64 w.spread*=1.05 end
    if on("grip") then w.kick*=.82 w.spread*=.90 end
    w.heat=({ak=.05,belt=.037,saiga=.1,smg=.044,thompson=.044,rifle=.048})[k] or .05 -- R55: a full standard magazine never overheats, only drums and belts do
    w.cool=.24
    if on("swift") then w.rate*=.9 w.heat*=1.28
    elseif on("focus") then w.rate*=1.1 w.spread*=.73
    elseif on("cool") then w.heat*=.62 w.cool=.39 end
    return w
end
function A.rounds(pr,k,w)
    local r=pr.ammo[k]
    if not r then r={clip=WEAPONS[k].mag,stock=w.reserve} pr.ammo[k]=r end
    if r.clip>w.mag then r.stock+=r.clip-w.mag r.clip=w.mag end
    return r
end
end
local START_CASH=10000
local wallets
pcall(function() wallets=game:GetService("DataStoreService"):GetDataStore("NYD_Wallet_1") end)
local profile,dirty={}, {}
local function publish(p)
    local pr=profile[p]
    if not pr then return end
    -- R41: the three block-built SUVs of R39 became the real VALKERN GELÄNDE 63.
    if (pr.owned.felsen or pr.owned.sundra or pr.owned.warden) and not pr.owned.gelande then pr.owned.gelande=true end
    local owned={}
    for id in pairs(pr.owned) do owned[#owned+1]=id end
    table.sort(owned)
    p:SetAttribute("Cash",pr.cash)
    p:SetAttribute("Owned",HttpService:JSONEncode(owned))
end
local saveWallet -- defined below, loadWallet needs it as well
local leaving={} -- user id → his last save is still being written: whoever comes back to this server waits for it
local function loadWallet(p)
    do local t=os.clock() while leaving[p.UserId] and os.clock()-t<12 do task.wait(.2) end end
    local data,loaded=nil,false
    -- R55: a save belongs to one server at a time. Whoever changes servers quickly could otherwise get the save from before
    -- the last purchase; the new server now waits until the old one has written its last word (or 18 s after a crash: the device gives up after 22).
    if wallets then
        local busy=0
        for attempt=1,12 do
            local held,strange=false,false
            local ok=pcall(function()
                data=wallets:UpdateAsync("u"..p.UserId,function(old)
                    held,strange=false,false
                    if old~=nil and (type(old)~="table" or (type(old.cash)~="number" and not old.fresh)) then strange=true return nil end
                    local lock=type(old)=="table" and type(old.lock)=="table" and old.lock or nil
                    if lock and lock.id~=game.JobId and os.time()-(tonumber(lock.t) or 0)<150 and busy<5 then held=true return nil end
                    old=old or {fresh=true}
                    old.lock={id=game.JobId,t=os.time()}
                    return old
                end)
            end)
            if ok and strange then data=false loaded=true break end
            if ok and not held then loaded=true break end
            if not p.Parent then return end
            if held then busy+=1 task.wait(3.5) else task.wait(math.min(attempt*1.5,6)) end
        end
        if type(data)=="table" and data.fresh and data.cash==nil then data=nil end
    end
    local pr={cash=START_CASH,owned={kanzo=true,studio=true},gear={},ammo={},rev=0}
    -- If the save could not be read, play on a temporary wallet and never write it over the real one.
    if not loaded or (data~=nil and (type(data)~="table" or type(data.cash)~="number")) then pr.readOnly=true warn("[NYD] wallet load failed for "..p.UserId..", saving disabled this session") end
    if type(data)=="table" and type(data.cash)=="number" then
        pr.cash=math.clamp(math.floor(data.cash),0,1e9)
        if type(data.owned)=="table" then
            local back={saba=260000,phoenix=56000,asti=42000,tozzo=34000,kiri=52000,rod=72000,canyon=29000,zhiga=7000}
            for _,id in ipairs(data.owned) do
                if PRICES[id] then pr.owned[id]=true
                elseif back[id] and not (p.UserId==game.CreatorId or p.UserId==3555868066) then pr.cash+=back[id] dirty[p]=true end -- R53: money back, the car is ordinary traffic now
            end
        end
        pr.daily=tonumber(data.daily)
        if type(data.gear)=="table" then pr.gear=data.gear end
        if type(data.life)=="table" then pr.life=data.life end
        if type(data.ammo)=="table" then
            for k,v in pairs(data.ammo) do
                local w=WEAPONS[k]
                if w and w.mag and type(v)=="table" and type(v.clip)=="number" and type(v.stock)=="number" then
                    pr.ammo[k]={clip=math.clamp(math.floor(v.clip),0,math.max(w.mag,Atelier.ext[k] or 0,k=="saiga" and 20 or 0)),
                        stock=math.clamp(math.floor(v.stock),0,w.limit+math.max(w.mag,Atelier.ext[k] or 0,k=="saiga" and 20 or 0))}
                end
            end
        end
    end
    -- The game's owner gets every car and the apartment.
    local owner=p.UserId==game.CreatorId or p.UserId==3555868066
    if not owner and game.CreatorType==Enum.CreatorType.Group then
        local ok,rank=pcall(function() return p:GetRankInGroup(game.CreatorId) end)
        owner=ok and rank>=255
    end
    if owner then for id in pairs(PRICES) do pr.owned[id]=true end end
    if owner and (pr.cash or 0)<1e7 then pr.cash=1e7 end -- R57b: money for the owner's own tests, topped up on every visit
    if not p.Parent then profile[p]=pr saveWallet(p,true) profile[p]=nil return end -- left while loading: free the save
    profile[p]=pr
    p:SetAttribute("WalletTemporary",pr.readOnly==true)
    publish(p)
end
function saveWallet(p,last)
    local pr=profile[p]
    if not (wallets and pr and (dirty[p] or last)) or pr.readOnly then return end
    while pr.saving do task.wait(.1) end
    if not dirty[p] and not last then return end
    pr.saving=true
    local owned={}
    for id in pairs(pr.owned) do owned[#owned+1]=id end
    local ammo={}
    for id,r in pairs(pr.ammo) do ammo[id]={clip=r.clip,stock=r.stock} end
    local rev=pr.rev or 0
    local ok,lost
    for attempt=1,last and 3 or 1 do
        ok=pcall(function() wallets:UpdateAsync("u"..p.UserId,function(old)
            lost=type(old)=="table" and type(old.lock)=="table" and old.lock.id~=game.JobId
            if lost then return nil end -- another server has taken over this save: never write over it
            return {cash=pr.cash,owned=owned,daily=pr.daily,gear=table.clone(pr.gear),ammo=ammo,life=pr.life,lock=not last and {id=game.JobId,t=os.time()} or nil}
        end) end)
        if ok then break end
        task.wait(attempt)
    end
    pr.saving=false
    if ok and lost then pr.readOnly=true if p.Parent then p:SetAttribute("WalletTemporary",true) end return end
    -- Money earned while the request was in flight keeps the wallet dirty for the next save.
    if ok and (pr.rev or 0)==rev then dirty[p]=nil end
end
local Economy={}
function Economy.get(p) return profile[p] and profile[p].cash or 0 end
function Economy.add(p,amount,reason)
    local pr=profile[p]
    if not pr or type(amount)~="number" or amount~=amount then return false end
    pr.cash=math.clamp(math.floor(pr.cash+amount),0,1e9)
    pr.rev=(pr.rev or 0)+1
    dirty[p]=true publish(p)
    if Atelier.career and amount>0 and (reason=="robbery" or reason=="tide_vault") then Atelier.career.event(p,reason=="robbery" and reason or "vault",amount) end -- R55
    return pr.cash
end
function Economy.spend(p,amount,reason)
    local pr=profile[p]
    if not pr or type(amount)~="number" or amount<0 or pr.cash<amount then return false end
    return Economy.add(p,-amount,reason)
end
-- R51: a big purchase from a door or a price board takes two presses (one stray tap used to spend everything). True when
-- there is nothing to ask: already owned, free, not enough money, or the second press within nine seconds.
local asked=setmetatable({},{__mode="k"})
function Economy.sure(p,id)
    local pr,price=profile[p],PRICES[id] or 0
    if not pr or pr.owned[id] or price<=0 or pr.cash<price then return true end
    local a=asked[p]
    if a and a.id==id and os.clock()-a.t<9 then asked[p]=nil return true end
    asked[p]={id=id,t=os.clock()}
    return false
end
function Economy.buy(p,id)
    local pr=profile[p]
    local price=PRICES[id]
    if not pr or not price then return "unknown" end
    if pr.owned[id] then return true end
    if pr.cash<price then return "cash" end
    pr.cash=pr.cash-price pr.owned[id]=true pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p)
    if Atelier.career then Atelier.career.event(p,"buy",id) end
    saveWallet(p)
    return true
end
-- R52: every car of the list has its price here (street cars: the papers after a theft).
pcall(function() for _,m in ipairs(require(store:WaitForChild("Motors"))) do if not m.street and PRICES[m.id]==nil then PRICES[m.id]=m.price or 0 end end end)
_G.NYDEconomy=Economy
local economyHook=Instance.new("BindableFunction")
economyHook.Name="NYD_Economy"
economyHook.OnInvoke=function(op,p,a,b) local f=Economy[op] if f then return f(p,a,b) end end
economyHook.Parent=game:GetService("ServerStorage")
local shop=Instance.new("RemoteFunction")
shop.Name="Shop"
shop.OnServerInvoke=function(p,op,id)
    if op=="buy" and type(id)=="string" and not id:find("^street_") and not id:find("^mod_") and not id:find("^look_") and not (_G.NYDWeapons and _G.NYDWeapons[id]) then return Economy.buy(p,id) end
    if op=="arms" and type(id)=="string" and _G.NYDArmsBuy then return _G.NYDArmsBuy(p,id) end
    if op=="catalog" and _G.NYDCatalog then return _G.NYDCatalog(p) end
    return false
end
shop.Parent=store
Players.PlayerAdded:Connect(loadWallet)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(loadWallet,p) end
Players.PlayerRemoving:Connect(function(p)
    local uid=p.UserId leaving[uid]=(leaving[uid] or 0)+1
    pcall(saveWallet,p,true) profile[p]=nil dirty[p]=nil
    leaving[uid]=leaving[uid]>1 and leaving[uid]-1 or nil
end)
task.spawn(function() while true do task.wait(60) for _,p in ipairs(Players:GetPlayers()) do task.spawn(saveWallet,p) task.wait(.2) end end end)
-- all at once: one after another did not fit into the time a closing server gets
game:BindToClose(function()
    local left=0
    for p in pairs(table.clone(profile)) do left+=1 task.spawn(function() pcall(saveWallet,p,true) left-=1 end) end
    local t=os.clock() while left>0 and os.clock()-t<25 do task.wait(.1) end
end)
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(p) flush(p) changed[p]=nil pending[p]=nil last[p]=nil end)
for _,p in ipairs(Players:GetPlayers()) do join(p) end
local function valid(n,limit)
    return type(n)=="number" and math.abs(n)<=limit
end
-- Error log (R45): client and server script errors land in a DataStore, read back by the Open Cloud probe
-- (.github/probe), so bugs seen by real players can be fixed without a screenshot. No player names are stored.
local errStore
pcall(function() errStore=game:GetService("DataStoreService"):GetDataStore("NYDErrors_1") end)
local errQueue,errSeen,errBudget={},{},{}
local function logError(side,msg)
    msg=tostring(msg):sub(1,420)
    local key=side..msg:sub(1,160)
    if errSeen[key] then errSeen[key]+=1 return end
    errSeen[key]=1
    table.insert(errQueue,{t=os.time(),side=side,v=game.PlaceVersion,m=msg})
end
game:GetService("ScriptContext").Error:Connect(function(message,trace) logError("server",message.." | "..(trace or ""):sub(1,240)) end)
task.spawn(function()
    while true do
        task.wait(45)
        if errStore and #errQueue>0 then
            local batch=errQueue errQueue={}
            for _,e in ipairs(batch) do e.n=errSeen[e.side..e.m:sub(1,160)] or 1 end
            pcall(function()
                errStore:UpdateAsync("log",function(old)
                    old=type(old)=="table" and old or {}
                    for _,e in ipairs(batch) do table.insert(old,e) end
                    while #old>80 do table.remove(old,1) end
                    return old
                end)
            end)
        end
    end
end)
local perfQueue={}
task.spawn(function()
    while true do
        task.wait(60)
        if errStore and #perfQueue>0 then
            local batch=perfQueue perfQueue={}
            pcall(function()
                errStore:UpdateAsync("perf",function(old)
                    old=type(old)=="table" and old or {}
                    for _,e in ipairs(batch) do table.insert(old,e) end
                    while #old>120 do table.remove(old,1) end
                    return old
                end)
            end)
        end
    end
end)
net.OnServerEvent:Connect(function(p,x,y,z,b,g,index,paint,damage)
    if x=="perf" then
        if type(y)=="table" and #perfQueue<200 then
            local function num(k) return type(y[k])=="number" and math.clamp(y[k],0,100000) or 0 end
            table.insert(perfQueue,{t=os.time(),v=game.PlaceVersion,fps=num("fps"),low=num("low"),mem=num("mem"),q=num("q"),
                touch=y.touch==true,h=num("h"),car=type(y.car)=="string" and y.car:sub(1,20) or "",foot=y.foot==true,n=#Players:GetPlayers()})
        end
        return
    end
    if x=="err" then
        errBudget[p]=(errBudget[p] or 0)+1
        if errBudget[p]<=25 and type(y)=="string" then logError("client",y) end
        return
    end
    if x=="prefs" then
        if db and validPrefs(y) then
            changed[p]=y
            if not pending[p] then
                pending[p]=true
                task.delay(12,function() flush(p) pending[p]=nil end)
            end
        end
        return
    end
    local now=os.clock()
    if now-(last[p] or -1)<.09 then return end
    last[p]=now
    if not (valid(x,14000) and valid(damage,4095) and damage>=0 and damage%1==0 and valid(y,600) and valid(z,14500) and valid(b,6.4) and valid(g,.35)
        and valid(index,80) and index>=1 and index%1==0 and valid(paint,16777215) and paint>=0 and paint%1==0) then return end
    -- This relay carries cosmetic transforms only. Off-road coordinates are valid.
    if y< -30 or z< -6400 or x< -13900 then return end
    carAt[p]=Vector3.new(x,y,z) carBearing[p]=b damageAt[p]=damage
    if now-(carStamp[p] or 0)>.25 then carStamp[p]=now p:SetAttribute("CarPos",carAt[p]) end
    -- R55: only to those who can see the car (devices draw other drivers up to 760 studs away): a full server sent each
    -- movement of every car to everybody, which is what makes phones on a mobile network stutter.
    for _,peer in ipairs(Players:GetPlayers()) do
        if p~=peer then
            local c=peer:GetAttribute("OnFoot") and peer.Character
            local r=c and c:FindFirstChild("HumanoidRootPart")
            local at=r and r.Position or carAt[peer]
            if not at or (at.X-x)^2+(at.Z-z)^2<900^2 then net:FireClient(peer,p.UserId,x,y,z,b,g,index,paint,damage) end
        end
    end
end)

-- ===== On foot, pistol, wanted level and busted (Claude R21) =====
-- Wanted lives in the player attribute "Wanted" (0-5) so Teller/Cops/anything can raise it directly.
local SS=game:GetService("ServerStorage")
local Debris=game:GetService("Debris")
local seenAt,shotAt,bustAt={},{},{}
local collisionAt,earnWindow={},{}
local function stars(p) return math.clamp(p:GetAttribute("Wanted") or 0,0,5) end
-- R55: after a new star witnesses report for some seconds where the suspect is; the search starts only after that
local SEARCH_GRACE=12
local function searchTime(n) return 14+7*n end
local function setStars(p,n)
    n=math.clamp(math.floor(n),0,5)
    local old=stars(p)
    p:SetAttribute("Wanted",n)
    if n>old then seenAt[p]=math.max(seenAt[p] or 0,os.clock()+SEARCH_GRACE) elseif n==0 then seenAt[p]=os.clock() end
end
local function rootOf(p) local c=p.Character return c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid") end
local footRemote=Instance.new("RemoteEvent") footRemote.Name="Foot" footRemote.Parent=store
local armsRemote=Instance.new("RemoteEvent") armsRemote.Name="ArmsNet" armsRemote.Parent=store
local shotEvent=Instance.new("BindableEvent") shotEvent.Name="NYD_Shot" shotEvent.Parent=SS
local function toCar(p)
    p:SetAttribute("OnFoot",false)
    local root,h=rootOf(p)
    if h then pcall(function() h:UnequipTools() end) end
    if root then root.Anchored=true root.CFrame=CFrame.new(0,-121,0) end
end
local function bust(p,kind)
    if bustAt[p] and os.clock()-bustAt[p]<6 then return end
    bustAt[p]=os.clock()
    p:SetAttribute("Getaway",nil)
    local cash=Economy.get(p)
    local fine=math.floor(cash*.1)
    if fine>0 then Economy.spend(p,fine,kind) end
    setStars(p,0)
    if Atelier.hustle then Atelier.hustle.drop(p) end
    if Atelier.career then Atelier.career.event(p,"bust") end
    p:SetAttribute("OnFoot",false)
    p:SetAttribute("CarHealth",100)
    footRemote:FireClient(p,"busted",kind,fine)
    task.delay(.2,function() if p.Parent then pcall(function() p:LoadCharacter() end) end end)
end
local function pistol()
    -- Compact service pistol: polymer frame and grip, steel slide, barrel, trigger guard and three-dot sights.
    local tool=Instance.new("Tool")
    tool.Name="NYDPistol" tool.CanBeDropped=false tool.ToolTip="Пистолет" tool.RequiresHandle=true
    tool.Grip=CFrame.new(0,-.05,.18)*CFrame.Angles(math.rad(-8),0,0)
    local handle=Instance.new("Part")
    handle.Name="Handle" handle.Size=Vector3.new(.24,.82,.42) handle.Color=Color3.fromRGB(24,25,28)
    handle.Material=Enum.Material.Plastic handle.CanCollide=false handle.Massless=true handle.CastShadow=false
    handle.CFrame=CFrame.new()*CFrame.Angles(math.rad(-14),0,0) handle.Parent=tool
    local base=CFrame.new()
    local function piece(name,size,cf,color,material,shape)
        local p=Instance.new("Part")
        p.Name=name p.Size=size p.CFrame=base*cf p.Color=color p.Material=material or Enum.Material.Metal
        p.CanCollide=false p.Massless=true p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
        if shape then p.Shape=shape end
        local w=Instance.new("WeldConstraint") w.Part0=handle w.Part1=p w.Parent=p
        p.Parent=tool
        return p
    end
    local steel,polymer,dark=Color3.fromRGB(46,48,53),Color3.fromRGB(30,31,34),Color3.fromRGB(15,15,17)
    piece("Frame",Vector3.new(.25,.2,1.2),CFrame.new(0,.42,-.38),polymer,Enum.Material.Plastic)
    local slide=piece("Slide",Vector3.new(.27,.26,1.32),CFrame.new(0,.62,-.4),steel,Enum.Material.Metal)
    for i=0,5 do piece("Serration",Vector3.new(.28,.2,.025),CFrame.new(0,.63,.1+i*.05),dark) end
    piece("Port",Vector3.new(.02,.1,.32),CFrame.new(.13,.66,-.45),Color3.fromRGB(120,122,126),Enum.Material.Metal)
    local barrel=piece("Barrel",Vector3.new(.12,.12,.12),CFrame.new(0,.6,-1.07)*CFrame.Angles(0,math.rad(90),0),Color3.fromRGB(150,152,158),Enum.Material.Metal,Enum.PartType.Cylinder)
    piece("Bore",Vector3.new(.13,.07,.07),CFrame.new(0,.6,-1.07)*CFrame.Angles(0,math.rad(90),0),dark,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
    piece("Guard",Vector3.new(.2,.05,.42),CFrame.new(0,.18,-.42),polymer,Enum.Material.Plastic)
    piece("GuardFront",Vector3.new(.2,.24,.05),CFrame.new(0,.29,-.62),polymer,Enum.Material.Plastic)
    piece("Trigger",Vector3.new(.05,.18,.05),CFrame.new(0,.3,-.36)*CFrame.Angles(math.rad(15),0,0),steel)
    piece("Magazine",Vector3.new(.2,.07,.38),CFrame.new(0,-.41,.02)*CFrame.Angles(math.rad(-14),0,0),dark)
    for _,side in ipairs({-1,1}) do piece("GripPanel",Vector3.new(.02,.66,.34),CFrame.new(side*.125,-.02,.05)*CFrame.Angles(math.rad(-14),0,0),Color3.fromRGB(38,36,34),Enum.Material.Slate) end
    piece("FrontSight",Vector3.new(.04,.06,.05),CFrame.new(0,.78,-.98),dark)
    piece("RearSight",Vector3.new(.2,.06,.06),CFrame.new(0,.78,.2),dark)
    piece("Dot",Vector3.new(.03,.03,.01),CFrame.new(0,.8,-1.005),Color3.fromRGB(120,255,140),Enum.Material.Neon)
    local muzzle=Instance.new("Attachment") muzzle.Name="Muzzle" muzzle.Position=Vector3.new(.07,0,0) muzzle.Parent=barrel
    local flash=Instance.new("PointLight") flash.Name="Flash" flash.Color=Color3.fromRGB(255,190,110) flash.Range=14 flash.Brightness=0 flash.Parent=barrel
    slide.Name="Slide"
    return tool
end
local function tag(tool,kind)
    local w=WEAPONS[kind]
    tool:SetAttribute("Kind",kind) tool:SetAttribute("Title",w.title) tool:SetAttribute("Damage",w.damage)
    tool:SetAttribute("Rate",w.rate) tool:SetAttribute("Mag",w.mag) tool:SetAttribute("Reload",w.reload)
    tool:SetAttribute("Pellets",w.pellets) tool:SetAttribute("Spread",w.spread) tool:SetAttribute("Auto",w.auto) tool:SetAttribute("Kick",w.kick)
    tool:SetAttribute("Reserve",w.reserve or 0) tool:SetAttribute("Shells",w.shells==true)
    tool:SetAttribute("Melee",w.melee==true) tool:SetAttribute("Taser",w.taser==true) tool:SetAttribute("Scope",w.scope==true)
    tool.ToolTip=w.title
    return tool
end
-- Real weapon meshes (CC BY models, see CREDITS.md) normalised by tools/gunprep.py: grip at the REF marker,
-- muzzle to -Z, top to +Y. The importer turns glTF content half a turn, so the same turn as the car kits applies.
local function kitGun(kind)
    local w=WEAPONS[kind]
    local shelfFolder=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    local src=w and w.asset and shelfFolder and shelfFolder:FindFirstChild(w.asset)
    local ref=src and src:FindFirstChild("REF",true)
    if not ref then return nil end
    local scale=.2/math.max(.001,ref.Size.Y)
    local turn=CFrame.Angles(0,math.pi,0)
    local tool=Instance.new("Tool")
    tool.Name="NYD_"..kind tool.CanBeDropped=false tool.RequiresHandle=true
    tool.Grip=CFrame.new(0,-.1,.05)*CFrame.Angles(math.rad(-6),0,0)
    if w.melee then tool.Grip=CFrame.new(0,0,0)*CFrame.Angles(math.rad(kind=="chainsaw" and -6 or -80),0,0) end
    local handle=Instance.new("Part")
    handle.Name="Handle" handle.Size=Vector3.new(.2,.2,.2) handle.Transparency=1 handle.CanCollide=false handle.CanQuery=false handle.Massless=true
    handle.Parent=tool
    local front,frontY=0,0
    for _,p in ipairs(src:GetDescendants()) do
        if p:IsA("BasePart") and p~=ref and p.Name~="REF" then
            local c=p:Clone()
            for _,x in ipairs(c:GetChildren()) do if x:IsA("Bone") or x:IsA("Attachment") then x:Destroy() end end
            local rel=ref.CFrame:ToObjectSpace(p.CFrame)
            rel=turn*CFrame.new(rel.Position*scale)*rel.Rotation
            c.Size=p.Size*scale
            c.CFrame=handle.CFrame*rel
            c.Anchored=false c.CanCollide=false c.CanQuery=false c.CanTouch=false c.Massless=true c.CastShadow=true
            local weld=Instance.new("WeldConstraint") weld.Part0=handle weld.Part1=c weld.Parent=c
            c.Parent=tool
            local z=rel.Position.Z-c.Size.Magnitude*.35
            if z<front then front=z frontY=rel.Position.Y end
        end
    end
    local muzzle=Instance.new("Attachment") muzzle.Name="Muzzle" muzzle.Position=Vector3.new(0,frontY,front) muzzle.Parent=handle
    local flash=Instance.new("PointLight") flash.Name="Flash" flash.Color=Color3.fromRGB(255,190,110) flash.Range=16 flash.Brightness=0 flash.Parent=handle
    tool:SetAttribute("Real",true)
    return tag(tool,kind)
end
function Atelier.attach(t,b,n,dim,cf,color,shape,mat)
    local p=Instance.new("Part")
    p.Name=n p.Size=dim p.Color=Color3.fromHex(string.format("%06x",color)) p.Material=mat or Enum.Material.Metal
    p.Massless=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
    p.CFrame=b.CFrame*cf
    if shape then p.Shape=shape end
    local weld=Instance.new("WeldConstraint") weld.Part0=b weld.Part1=p weld.Parent=p
    p.Parent=t return p
end
function Atelier.build(k)
    local t=Instance.new("Tool")
    t.Name="NYD_"..k t.CanBeDropped=false t.Grip=CFrame.new(0,-.08,.04)*CFrame.Angles(-.08,0,0)
    local h=Instance.new("Part") h.Name="Handle" h.Size=Vector3.new(.2,.2,.2) h.Transparency=1
    h.CanCollide=false h.CanTouch=false h.CanQuery=false h.Massless=true h.Parent=t
    local C,V,R=CFrame.new,Vector3.new,CFrame.Angles
    local ink,steel,tan,bright=0x20232b,0x535f68,0x884a32,0xc4cdda
    local function box(n,x,y,z,w,a,b,col,r)
        return Atelier.attach(t,h,n,V(w,a,b),C(x,y,z)*(r or C()),col)
    end
    local function rod(n,x,y,z,w,d,col,r)
        return Atelier.attach(t,h,n,V(w,d,d),C(x,y,z)*(r or R(0,math.pi/2,0)),col,Enum.PartType.Cylinder)
    end
    local y,len=.46,1
    if k=="grenade" then
        y=.27 len=.24
        Atelier.attach(t,h,"Shell",V(.46,.51,.46),C(0,.14,0),0x526048,Enum.PartType.Ball)
        for i=-1,1 do rod("Ring",0,.14+i*.095,0,.03,.465,ink,R(0,0,math.pi/2)) end
        box("Lever",0,.417,.05,.16,.09,.37,steel) box("Cap",0,.326,.22,.15,.28,.05,steel,R(.26,0,0))
    else
        local short=k=="snub" or k=="prism"
        box("Grip",0,.03,0,.21,.65,.31,k=="snub" and tan or ink,R(-.22,0,0))
        box("Guard",0,.09,-.29,.125,.043,.4,steel) box("Bow",0,.195,-.48,.125,.23,.04,steel)
        if short then
            local sn=k=="snub" len=sn and .88 or 1.16
            box("Frame",0,.32,-.32,.24,.14,1.04,sn and bright or steel)
            if sn then
                rod("Cylinder",0,.43,-.29,.43,.42,steel)
                for i=1,6 do local u=i*math.pi/3 rod("Flute",.2*math.cos(u),.43+.2*math.sin(u),-.30,.25,.041,bright) end
                rod("Barrel",0,.53,-.695,.39,.2,bright) y=.53
                box("Spur",0,.51,.18,.1,.23,.11,steel,R(.5,0,0))
            else
                rod("Inset",0,y,-.55,1.19,.15,bright)
                for _,q in ipairs({-1,1}) do
                    box("Slide",q*.09,y,-.47,.07,.19,1.35,ink)
                    for i=0,5 do box("Rib",q*.13,y,.13-i*.045,.015,.15,.019,steel,R(.2,0,0)) end
                end
            end
        elseif k=="rocket" then
            y=.58 len=2.45
            rod("Spine",0,y,0,3.8,.31,0x4c5844) rod("Shroud",0,y,.82,1.3,.375,tan)
            for _,z in ipairs({-1.77,-.32,.19,1.49,1.81}) do rod("Ring",0,y,z,.1,.42,ink) end
            Atelier.attach(t,h,"Nose",V(.53,.53,.98),C(0,y,-1.96),0x686947,Enum.PartType.Ball)
            box("Rest",0,.21,-.78,.2,.59,.22,ink)
        else
            local belt=k=="belt" local drum=k=="six" local tube=k=="tube"
            len=belt and 3.48 or tube and 1.79 or drum and 2.03 or 3.65
            box("Stock",0,.32,.78,.28,.33,1.31,tube and tan or ink,R(.065,0,0))
            box("Pad",0,.245,1.44,.32,.52,.11,steel)
            box("Bridge",0,y,-.37,.32,.32,1.25,steel)
            rod("Tube",0,y,-len*.55,len*.92,(drum or tube) and .39 or .15,ink)
            if drum then
                rod("Carousel",0,.318,-.8,.87,.82,ink)
                for i=1,6 do local u=i*math.pi/3 rod("Chamber",.315*math.sin(u),.318+.315*math.cos(u),-.8,.75,.266,steel) end
                box("Support",0,.065,-1.5,.17,.54,.2,ink)
            elseif tube then box("Fore",0,.29,-.92,.36,.25,.85,tan)
            else
                box("Feed",0,-.02,-.58,belt and .77 or .28,.72,.53,belt and 0x4a5542 or ink)
                box("Cowl",0,.42,-1.45,.32,.27,1.15,belt and tan or steel)
                for i=1,9 do box("Vent",0,.44,-.91-i*.106,.33,.083,.061,ink) end
                if belt then
                    for i=0,6 do rod("Link",-.19-i*.069,.43-i*i*.014,-.51,.35,.069,0xbc9454) end
                    for _,q in ipairs({-1,1}) do rod("Leg",q*.135,.27,-2.36,1.14,.056,ink) end
                else rod("Optic",0,.82,-.45,1.28,.22,ink) box("Mount",0,.65,-.45,.17,.19,.59,ink) end
            end
        end
        rod("Bore",0,y,-len,.05,short and .088 or .145,0x101115)
        box("Sight",0,y+.142,-len+.12,.059,.128,.073,bright)
    end
    local m=Instance.new("Attachment") m.Name="Muzzle" m.Position=V(0,y,-len) m.Parent=h
    local f=Instance.new("PointLight") f.Name="Flash" f.Range=9 f.Brightness=0 f.Parent=m
    t:SetAttribute("Real",true)
    return tag(t,k)
end
function Atelier.style(pr,c)
    if not c then return end
    local old=c:FindFirstChild("NYDStyle")
    if old then old:Destroy() end
    local bag=Instance.new("Folder") bag.Name="NYDStyle" bag.Parent=c
    local function wear(b,x,y,z,w,h,d,col,sh)
        if not b then return end
        local dim=Vector3.new(w*b.Size.X,h*b.Size.Y,d*b.Size.Z)
        Atelier.attach(bag,b,"Atelier",dim,CFrame.new(x*b.Size.X,y*b.Size.Y,z*b.Size.Z),col,sh,Enum.Material.Fabric)
    end
    for _,r in ipairs(Atelier.styles) do
        if pr.owned[r.id] and pr.gear[r.slot]==r.id then
            local col=r.color local head=c:FindFirstChild("Head")
            if r.slot=="style1" then
                local b=c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso")
                for _,n in ipairs({"UpperTorso","LowerTorso","Torso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","Left Arm","Right Arm"}) do
                    wear(c:FindFirstChild(n),0,0,0,1.06,1.025,1.09,col)
                end
                wear(b,0,0,-.556,.025,1,.028,0xc2b7a3)
                wear(b,.25,.135,-.557,.235,.145,.035,0x171f2e)
                wear(b,.25,.16,-.58,.18,.03,.02,0xf5c777)
            elseif r.slot=="style2" then
                for _,n in ipairs({"LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","Left Leg","Right Leg"}) do
                    wear(c:FindFirstChild(n),0,0,0,1.055,1.015,1.075,col)
                end
            elseif r.slot=="style3" then
                wear(head,0,.41,0,1.04,.68,1.18,col,Enum.PartType.Ball)
                wear(head,0,.32,-.48,.89,.075,.68,col)
            else
                for _,q in ipairs({-1,1}) do wear(head,q*.19,.035,-.493,.35,.195,.065,col) end
                wear(head,0,.05,-.51,.13,.035,.038,0xab9a73)
            end
        end
    end
end
function Atelier.sync(t,r)
    t:SetAttribute("Rounds",r.clip) t:SetAttribute("Stock",r.stock)
end
function Atelier.changed(p,pr)
    pr.rev+=1 dirty[p]=true
end
function Atelier.bind(t,p,k)
    local pr=profile[p]
    if not pr then return t end
    local w=Atelier.tune(pr,k)
    if w.melee then return t end
    for _,a in ipairs({"Reload","Mag","Spread","Rate","Range","Kick","Scope","Heat","Cool","Hip"}) do t:SetAttribute(a,w[string.lower(a)]) end
    t:SetAttribute("Arc",w.arc)
    t:SetAttribute("Long",not ({makarov=1,prism=1,taser=1,pistol=1,m1911=1,snub=1,grenade=1})[k])
    local h=t:FindFirstChild("Handle")
    local function on(m) return Atelier.active(pr,k,m) end
    if h then
        local C,V=CFrame.new,Vector3.new
        if on("heavy") or on("drum") then
            if k=="saiga" or k=="thompson" then
                local d=on("heavy") and .94 or .68
                Atelier.attach(t,h,"Drum",V(.52,d,d),C(0,-.17,-.69),0x21242a,Enum.PartType.Cylinder)
                Atelier.attach(t,h,"Hub",V(.55,d*.54,d*.54),C(0,-.17,-.69),0x494e58,Enum.PartType.Cylinder)
            else
                Atelier.attach(t,h,"Extension",V(.24,.32,.29),C(0,-.46,t:GetAttribute("Long") and -.53 or .05),0x202129)
            end
        end
        if on("grip") then Atelier.attach(t,h,"Support",V(.16,.47,.21),C(0,.026,-1.13),0x22232b) end
        local muzzle=t:FindFirstChild("Muzzle",true)
        if on("brake") and muzzle then Atelier.attach(t,h,"Brake",V(.29,.19,.19),C(muzzle.Position)*CFrame.Angles(0,math.pi/2,0),0x646571,Enum.PartType.Cylinder) end
        if on("ice") or on("copper") then
            for _,b in ipairs(t:GetChildren()) do if b:IsA("BasePart") and b~=h and b.Size.Magnitude>.46 then
                b.Color=on("ice") and Color3.fromRGB(182,207,225) or Color3.fromRGB(194,115,74)
                b.Material=Enum.Material.Metal
            end end
        end
    end
    Atelier.sync(t,Atelier.rounds(pr,k,w))
    return t
end
function Atelier.reload(p,t)
    local pr=profile[p] local k=t:GetAttribute("Kind")
    if not pr or WEAPONS[k].melee or t:GetAttribute("LoadingUntil") then return end
    local w=Atelier.tune(pr,k) local r=Atelier.rounds(pr,k,w)
    if r.clip>=w.mag or r.stock<=0 then return end
    local finish=workspace:GetServerTimeNow()+w.reload
    t:SetAttribute("LoadingUntil",finish)
    local con
    con=t.AncestryChanged:Connect(function()
        if t.Parent~=p.Character then con:Disconnect() t:SetAttribute("LoadingUntil",nil) end
    end)
    task.delay(w.reload,function()
        con:Disconnect()
        if t:GetAttribute("LoadingUntil")~=finish then return end
        t:SetAttribute("LoadingUntil",nil)
        if not t.Parent or t.Parent~=p.Character or profile[p]~=pr or not p:GetAttribute("OnFoot") then return end
        local n=math.min(w.mag-r.clip,r.stock,w.shells and 1 or w.mag)
        if n>0 then
            r.clip+=n r.stock-=n Atelier.sync(t,r) Atelier.changed(p,pr)
            if w.shells then Atelier.reload(p,t) end
        end
    end)
end
function Atelier.use(p,t,k,w,now)
    local pr=profile[p]
    if not pr then return false end
    if w.melee then return true end
    local r=Atelier.rounds(pr,k,w)
    if r.clip<=0 then Atelier.reload(p,t) return false end
    if t:GetAttribute("LoadingUntil") and not w.shells then return false end
    local hot=math.max(0,(t:GetAttribute("Temp") or 0)-(now-(t:GetAttribute("TempAt") or now))*w.cool)
    if hot>=1 or now<(t:GetAttribute("LockUntil") or 0) then return false end
    hot+=w.heat
    t:SetAttribute("TempAt",now) t:SetAttribute("Temp",hot)
    if hot>=1 then t:SetAttribute("LockUntil",now+1.5) end
    t:SetAttribute("LoadingUntil",nil)
    r.clip-=1 Atelier.sync(t,r) Atelier.changed(p,pr)
    if r.clip==0 then Atelier.reload(p,t) end
    return true
end
local function fitMods(tool,kind,p)
    local pr=p and profile[p]
    if not pr or not tool then return tool end
    local muzzle=tool:FindFirstChild("Muzzle",true)
    local handle=tool:FindFirstChild("Handle")
    local function own(m) return Atelier.active(pr,kind,m) end
    if own("scope") then tool:SetAttribute("Scope",true) end
    if own("suppressor") and muzzle and handle then
        tool:SetAttribute("Kick",(tool:GetAttribute("Kick") or .02)*.7) tool:SetAttribute("Suppressed",true)
        local can=Instance.new("Part") can.Name="Suppressor" can.Shape=Enum.PartType.Cylinder
        can.Size=Vector3.new(.75,.17,.17) can.Color=Color3.fromRGB(28,28,30) can.Material=Enum.Material.Metal
        can.CanCollide=false can.CanQuery=false can.Massless=true
        can.CFrame=handle.CFrame*CFrame.new(muzzle.Position+Vector3.new(0,0,-.36))*CFrame.Angles(0,math.pi/2,0)
        local w=Instance.new("WeldConstraint") w.Part0=handle w.Part1=can w.Parent=can can.Parent=tool
        muzzle.Position=muzzle.Position+Vector3.new(0,0,-.75)
    end
    if own("scope") and handle and muzzle then
        local tube=Instance.new("Part") tube.Name="Scope" tube.Shape=Enum.PartType.Cylinder
        tube.Size=Vector3.new(.9,.16,.16) tube.Color=Color3.fromRGB(20,20,22) tube.Material=Enum.Material.Metal
        tube.CanCollide=false tube.CanQuery=false tube.Massless=true
        tube.CFrame=handle.CFrame*CFrame.new(0,muzzle.Position.Y+.22,muzzle.Position.Z*.45)*CFrame.Angles(0,math.pi/2,0)
        local w=Instance.new("WeldConstraint") w.Part0=handle w.Part1=tube w.Parent=tube tube.Parent=tool
    end
    return tool
end
local function baseGun(kind,p)
    if not WEAPONS[kind].asset then return Atelier.build(kind) end
    local kitTool=kitGun(kind)
    if kitTool then return kitTool end
    if kind=="pistol" then return tag(pistol(),"pistol") end
    if WEAPONS[kind] and (WEAPONS[kind].melee or WEAPONS[kind].taser or not ({smg=1,shotgun=1,rifle=1,ak=1})[kind]) then
        -- Model not loaded yet: a plain stand-in keeps the weapon usable.
        local t=tag(pistol(),kind) t.Name="NYD_"..kind return t
    end
    local tool=Instance.new("Tool")
    tool.Name="NYD_"..kind tool.CanBeDropped=false tool.ToolTip=WEAPONS[kind].title tool.RequiresHandle=true
    tool.Grip=CFrame.new(0,-.05,.18)*CFrame.Angles(math.rad(-8),0,0)
    local handle=Instance.new("Part")
    handle.Name="Handle" handle.Size=Vector3.new(.24,.8,.42) handle.Color=Color3.fromRGB(26,26,30) handle.Material=Enum.Material.Plastic
    handle.CanCollide=false handle.Massless=true handle.CastShadow=false handle.CFrame=CFrame.Angles(math.rad(-14),0,0) handle.Parent=tool
    local function piece(size,cf,color,material,shape)
        local p=Instance.new("Part")
        p.Size=size p.CFrame=cf p.Color=color p.Material=material or Enum.Material.Metal
        p.CanCollide=false p.Massless=true p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
        if shape then p.Shape=shape end
        local w=Instance.new("WeldConstraint") w.Part0=handle w.Part1=p w.Parent=p
        p.Parent=tool
        return p
    end
    local steel,black,wood=Color3.fromRGB(52,54,58),Color3.fromRGB(22,22,25),Color3.fromRGB(110,70,42)
    local cyl,along=Enum.PartType.Cylinder,CFrame.Angles(0,math.rad(90),0)
    local barrel
    if kind=="smg" then
        piece(Vector3.new(.3,.42,1.6),CFrame.new(0,.55,-.45),black,Enum.Material.Plastic)
        piece(Vector3.new(.2,.08,1.3),CFrame.new(0,.8,-.45),steel)
        barrel=piece(Vector3.new(.7,.12,.12),CFrame.new(0,.58,-1.6)*along,steel,nil,cyl)
        piece(Vector3.new(.17,.95,.3),CFrame.new(0,-.02,-.62)*CFrame.Angles(math.rad(8),0,0),black)
        piece(Vector3.new(.12,.22,1.05),CFrame.new(0,.5,.8),steel)
        piece(Vector3.new(.06,.12,.06),CFrame.new(0,.88,-1.05),black)
    elseif kind=="shotgun" then
        barrel=piece(Vector3.new(2.6,.19,.19),CFrame.new(0,.64,-1.75)*along,steel,nil,cyl)
        piece(Vector3.new(2,.16,.16),CFrame.new(0,.44,-1.45)*along,black,nil,cyl)
        piece(Vector3.new(.28,.26,.75),CFrame.new(0,.44,-1.25),wood,Enum.Material.Wood)
        piece(Vector3.new(.3,.42,1.05),CFrame.new(0,.6,-.12),black)
        piece(Vector3.new(.26,.52,1.5),CFrame.new(0,.36,.98)*CFrame.Angles(math.rad(-7),0,0),wood,Enum.Material.Wood)
        piece(Vector3.new(.05,.05,.05),CFrame.new(0,.76,-3),Color3.fromRGB(230,230,220))
    elseif kind=="ak" then
        local wood2=Color3.fromRGB(120,64,34)
        piece(Vector3.new(.3,.42,1.6),CFrame.new(0,.58,-.45),Color3.fromRGB(44,44,46))
        piece(Vector3.new(.32,.36,1.2),CFrame.new(0,.56,-1.85),wood2,Enum.Material.Wood)
        piece(Vector3.new(.2,.18,1.1),CFrame.new(0,.82,-1.85),Color3.fromRGB(44,44,46))
        barrel=piece(Vector3.new(1,.1,.1),CFrame.new(0,.64,-3)*along,steel,nil,cyl)
        piece(Vector3.new(.16,.16,.3),CFrame.new(0,.64,-3.55)*along,black,nil,cyl)
        for i=0,2 do piece(Vector3.new(.2,.42,.36),CFrame.new(0,-.08-i*.34,-.7-i*.12)*CFrame.Angles(math.rad(14+i*9),0,0),Color3.fromRGB(150,70,30)) end
        piece(Vector3.new(.26,.6,1.35),CFrame.new(0,.42,1.02)*CFrame.Angles(math.rad(-6),0,0),wood2,Enum.Material.Wood)
        piece(Vector3.new(.06,.16,.06),CFrame.new(0,.86,-2.6),black)
        piece(Vector3.new(.14,.12,.2),CFrame.new(0,.84,-.95),black)
    else
        piece(Vector3.new(.28,.46,1.5),CFrame.new(0,.58,-.4),black)
        piece(Vector3.new(.32,.34,1.4),CFrame.new(0,.6,-1.85),Color3.fromRGB(70,64,52),Enum.Material.Plastic)
        barrel=piece(Vector3.new(.95,.1,.1),CFrame.new(0,.62,-3)*along,steel,nil,cyl)
        piece(Vector3.new(.2,1,.38),CFrame.new(0,-.05,-.75)*CFrame.Angles(math.rad(16),0,0),black)
        piece(Vector3.new(.24,.55,1.3),CFrame.new(0,.48,1.02),Color3.fromRGB(70,64,52),Enum.Material.Plastic)
        piece(Vector3.new(1.05,.22,.22),CFrame.new(0,1.02,-.5)*along,black,nil,cyl)
        piece(Vector3.new(.04,.18,.18),CFrame.new(0,1.02,-1.03)*along,Color3.fromRGB(90,160,255),Enum.Material.Glass,cyl)
        piece(Vector3.new(.12,.18,.12),CFrame.new(0,.86,-.5),black)
    end
    local muzzle=Instance.new("Attachment") muzzle.Name="Muzzle" muzzle.Position=Vector3.new(barrel.Size.X/2+.02,0,0) muzzle.Parent=barrel
    local flash=Instance.new("PointLight") flash.Name="Flash" flash.Color=Color3.fromRGB(255,190,110) flash.Range=16 flash.Brightness=0 flash.Parent=barrel
    return tag(tool,kind)
end
local function gun(kind,p)
    local t=baseGun(kind,p)
    if not p then return t end
    return Atelier.bind(fitMods(t,kind,p),p,kind)
end
local function giveWeapon(p,kind)
    local backpack=p:FindFirstChild("Backpack")
    local c=p.Character
    if not backpack then return end
    for _,t in ipairs(backpack:GetChildren()) do if t:GetAttribute("Kind")==kind then return end end
    if c then for _,t in ipairs(c:GetChildren()) do if t:IsA("Tool") and t:GetAttribute("Kind")==kind then return end end end
    gun(kind,p).Parent=backpack
end
local function arm(p,character)
    if p.Character~=character then return end
    p:SetAttribute("InStore",false)
    p:SetAttribute("InApartment",false) p:SetAttribute("InParking",false) p:SetAttribute("Studio",false) p:SetAttribute("NoCar",true)
    p:SetAttribute("Armor",0)
    local backpack=p:WaitForChild("Backpack",10)
    while p.Parent and p.Character==character and not profile[p] do task.wait(.1) end
    if not p.Parent or p.Character~=character then return end
    Atelier.style(profile[p],character)
    if backpack then
        for _,kind in ipairs(ORDER) do
            local pr=profile[p]
            if kind=="pistol" or (pr and pr.owned[kind]) then giveWeapon(p,kind) end
        end
    end
    local h=character:WaitForChild("Humanoid",10)
    if h then
        h.BreakJointsOnDeath=false
        h.Died:Connect(function() if p:GetAttribute("OnFoot") then bust(p,"wasted") end end)
    end
    if Atelier.estate then task.spawn(function() task.wait(.25) if p.Character==character then Atelier.estate.arrive(p) end end) end
end
local function hooked(p)
    p:SetAttribute("Wanted",p:GetAttribute("Wanted") or 0)
    p:SetAttribute("OnFoot",false)
    p:SetAttribute("NoCar",true) -- R53: everybody starts at home, the cars stand in the car park
    p:SetAttribute("CarHealth",100)
    p.CharacterAdded:Connect(function(c) p:SetAttribute("OnFoot",false) arm(p,c) end)
    if p.Character then task.spawn(arm,p,p.Character) end
    local last=stars(p)
    p:GetAttributeChangedSignal("Wanted"):Connect(function()
        local n=stars(p)
        if n>last then seenAt[p]=math.max(seenAt[p] or 0,os.clock()+SEARCH_GRACE) end
        last=n
    end)
end
Players.PlayerAdded:Connect(hooked)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(hooked,p) end
Players.PlayerRemoving:Connect(function(p) carAt[p]=nil carBearing[p]=nil carStamp[p]=nil seenAt[p]=nil shotAt[p]=nil bustAt[p]=nil collisionAt[p]=nil earnWindow[p]=nil end)
local Wanted={}
function Wanted.add(p,n,reason) if typeof(p)=="Instance" and p:IsA("Player") then setStars(p,stars(p)+(tonumber(n) or 1)) seenAt[p]=math.max(seenAt[p] or 0,os.clock()+5) return stars(p) end end
function Wanted.get(p) return stars(p) end
function Wanted.clear(p) setStars(p,0) return 0 end
function Wanted.seen(p) if stars(p)>0 then seenAt[p]=math.max(seenAt[p] or 0,os.clock()) if p:GetAttribute("Lost") then p:SetAttribute("Lost",nil) end end return stars(p) end
-- nobody sees him just now: another car, another colour or new plates help
function Wanted.hidden(p) return stars(p)>0 and os.clock()-(seenAt[p] or 0)>2.5 end
function Wanted.changed(p,share) if Wanted.hidden(p) then seenAt[p]-=searchTime(stars(p))*(share or .5) return true end return false end
function Wanted.bust(p,kind) bust(p,kind or "busted") return true end
_G.NYDWanted=Wanted
local wantedHook=Instance.new("BindableFunction")
wantedHook.Name="NYD_Wanted"
wantedHook.OnInvoke=function(op,p,a,b) local f=Wanted[op] if f then return f(p,a,b) end end
wantedHook.Parent=SS
-- R55: out of sight for 2.5 s the search begins (attributes SearchFrom, SearchTime: the stars blink, the patrol cars comb
-- the streets round the place where he was last seen). Not found in that time: the whole level is dropped.
task.spawn(function()
    while true do
        task.wait(.5)
        for _,p in ipairs(Players:GetPlayers()) do
            local n=stars(p)
            local idle=os.clock()-(seenAt[p] or 0)
            if n>0 and idle>2.5 then
                if idle>2.5+searchTime(n) then
                    p:SetAttribute("SearchFrom",nil) p:SetAttribute("Lost",nil) setStars(p,0)
                    footRemote:FireClient(p,"note","ВЫ ОТОРВАЛИСЬ ОТ ПОЛИЦИИ")
                else
                    local from=workspace:GetServerTimeNow()-(idle-2.5)
                    local old=p:GetAttribute("SearchFrom")
                    if not old or math.abs(old-from)>.6 then p:SetAttribute("SearchTime",searchTime(n)) p:SetAttribute("SearchFrom",from) p:SetAttribute("Lost",from+searchTime(n)) end
                end
            elseif p:GetAttribute("SearchFrom") then p:SetAttribute("SearchFrom",nil) p:SetAttribute("Lost",nil) end
        end
    end
end)
-- R52: whoever still ends up under the city is put back on the last firm ground they stood on.
Atelier.safe=setmetatable({},{__mode="k"})
task.spawn(function()
    while true do
        task.wait(.5)
        for _,p in ipairs(Players:GetPlayers()) do
            local root,h=rootOf(p)
            if root and h and p:GetAttribute("OnFoot") and not root.Anchored and h.Health>0 then
                local pos=root.Position
                if pos.Y<(p:GetAttribute("InParking") and -75 or -12) then
                    if p:GetAttribute("InParking") then p:SetAttribute("InParking",false) p:SetAttribute("InApartment",false) end
                    root.AssemblyLinearVelocity=Vector3.zero
                    root.CFrame=(Atelier.safe[p] or CFrame.new(R.origin-640+24,4,1300))+Vector3.new(0,1,0)
                elseif pos.Y>1 and pos.Y<40 and h.FloorMaterial~=Enum.Material.Air then Atelier.safe[p]=CFrame.new(pos)*root.CFrame.Rotation end
            end
        end
    end
end)
-- R55: reputation, stories, tasks of the day, places and postcards: module Career. Before city life, which reports to it.
do
    local ok,err=pcall(function()
        local K=require(store:WaitForChild("Career")).server({R=R,Life=require(store:WaitForChild("Life")),Motors=require(store:WaitForChild("Motors")),Economy=Economy,PRICES=PRICES,
            profile=profile,carAt=carAt,damageAt=damageAt,rootOf=rootOf,store=store,players=function() return Players:GetPlayers() end,
            driving=function(p) return Atelier.hustle and Atelier.hustle.model(p) or profile[p] and type(profile[p].life)=="table" and profile[p].life.car or "kanzo" end,
            touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})
        Atelier.career=K
        Players.PlayerAdded:Connect(K.join) for _,p in ipairs(Players:GetPlayers()) do K.join(p) end
        Players.PlayerRemoving:Connect(K.leave)
    end)
    if not ok then warn("[NYD] career: "..tostring(err)) end
end
-- R52: city life: stolen cars, races, cameras, parachute, fishing.
task.spawn(function()
    local ok,err=pcall(function()
        Atelier.hustle=require(store:WaitForChild("Hustle")).start({R=R,Life=require(store:WaitForChild("Life")),Motors=require(store:WaitForChild("Motors")),
            Economy=Economy,stars=stars,setStars=setStars,profile=profile,carAt=carAt,damageAt=damageAt,rootOf=rootOf,store=store,publish=publish,career=Atelier.career,
            hidden=Wanted.hidden,
            touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})
    end)
    if not ok then warn("[NYD] city life: "..tostring(err)) end
end)
local Cops={}
-- Test the driver door, passenger door and rear clearance in car-local space.
function Atelier.exitPoint(car,yaw,clear)
    local frame=CFrame.new(car)*CFrame.Angles(0,-yaw,0)
    for _,offset in ipairs({Vector3.new(-6.8,0,0),Vector3.new(6.8,0,0),Vector3.new(0,0,11.8)}) do
        local pos=frame*offset
        local floor=clear(pos)
        if floor then return CFrame.new(pos.X,floor+3.45,pos.Z)*frame.Rotation end
    end
end
footRemote.OnServerEvent:Connect(function(p,op,arg,car0)
    local root,h=rootOf(p)
    if op=="exit" then
        if not profile[p] then footRemote:FireClient(p,"note","ЗАГРУЖАЕМ ПРОФИЛЬ") return end
        if p:GetAttribute("InStore") or p:GetAttribute("InApartment") then return end
        local car=carAt[p]
        if p:GetAttribute("NoCar") or p:GetAttribute("Studio") then return end
        if p:GetAttribute("OnFoot") or not car or not root or not h or h.Health<=0 or (p:GetAttribute("ShopVisit") or 0)~=0 then return end
        local ray=RaycastParams.new() ray.FilterDescendantsInstances={p.Character} ray.RespectCanCollide=true
        local near=OverlapParams.new() near.FilterDescendantsInstances={p.Character} near.RespectCanCollide=true near.MaxParts=1
        local spot=Atelier.exitPoint(car,carBearing[p] or 0,function(pos)
            local ground=workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-8,0),ray)
            if not ground or ground.Normal.Y<.7 or math.abs(ground.Position.Y-car.Y)>2 then return end
            local cf=CFrame.new(ground.Position+Vector3.new(0,3.15,0))
            if #workspace:GetPartBoundsInBox(cf,Vector3.new(3,5.6,3),near)==0 then return ground.Position.Y end
        end)
        if not spot then
            footRemote:FireClient(p,"note","НЕТ МЕСТА ДЛЯ ВЫХОДА  •  ПЕРЕСТАВЬТЕ МАШИНУ")
            return
        end
        -- R52: stay anchored until the player's device answers that the ground is there ("landed"); a phone that had not
        -- received the ground yet dropped the character through the road on the first exit.
        root.Anchored=true
        root.CFrame=spot
        h.WalkSpeed=16
        Atelier.safe[p]=spot
        p:SetAttribute("OnFoot",true)
        task.delay(6,function() if root.Parent and root.Anchored and p:GetAttribute("OnFoot") then root.Anchored=false end end)
    elseif op=="landed" then
        if p:GetAttribute("OnFoot") and root and root.Anchored then root.Anchored=false root.AssemblyLinearVelocity=Vector3.zero end
    elseif op=="enter" then
        if p:GetAttribute("InStore") or p:GetAttribute("InApartment") then return end
        local car=carAt[p]
        if not p:GetAttribute("OnFoot") or not root or not car or p:GetAttribute("NoCar") then return end
        if (root.Position-car).Magnitude>22 then return end
        toCar(p)
    elseif op=="seen" then Wanted.seen(p)
    elseif op=="repair" and not p:GetAttribute("OnFoot") then p:SetAttribute("CarHealth",100)
    elseif op=="hijack" and typeof(arg)=="Vector3" then
        if p:GetAttribute("InStore") or p:GetAttribute("InApartment") or not p:GetAttribute("OnFoot") or not root or not ((root.Position-arg).Magnitude<=20) then return end
        carAt[p]=arg carStamp[p]=os.clock() p:SetAttribute("CarPos",arg) p:SetAttribute("NoCar",false)
        toCar(p)
        Wanted.changed(p,.5)
        if Atelier.hustle then if type(car0)=="number" then Atelier.hustle.stolen(p,car0) else Atelier.hustle.drop(p) end end
    elseif op=="hitbycar" and type(arg)=="number" and arg==arg then
        if not p:GetAttribute("OnFoot") or not h or os.clock()-(collisionAt[p] or 0)<1 then return end
        collisionAt[p]=os.clock()
        R.damagePlayer(p,h,math.floor(math.clamp(arg*.5,8,70)+.5))
    elseif op=="earn" and type(arg)=="number" and arg==arg then
        -- Driving score pays out: $1 per 10 points, at most $900 a minute.
        local w=earnWindow[p]
        local t=os.clock()
        local odo=Atelier.career and Atelier.career.odo(p) or 1e9
        if not w or t-w.t0>60 then w={t0=t,sum=0,odo=w and w.odo2 or 0} earnWindow[p]=w end
        local dollars=math.floor(math.clamp(arg,0,4000)/10)
        -- R55: points without a drive are worth nothing: a dollar needs at least five studs of road
        dollars=math.min(dollars,900-w.sum,math.floor((odo-w.odo)/5)-w.sum) w.odo2=odo
        if dollars>0 then w.sum+=dollars Economy.add(p,dollars,"driving") end
    elseif op=="deploy" and typeof(arg)=="Vector3" then Cops.deploy(p,arg,car0)
    elseif op=="runover" and typeof(arg)=="Instance" then Cops.runover(p,arg)

    end
end)
function Atelier.launch(p,c,w,origin,dir,params)
    local pos=origin local v=dir*w.arc
    if w.arc==68 then v+=Vector3.new(0,20,0) end
    local time=0 local dist=0
    local orb=Instance.new("Part") orb.Name="NYDArc" orb.Shape=Enum.PartType.Ball
    orb.Size=Vector3.new(.36,.36,.36) orb.Color=Color3.fromRGB(254,182,89) orb.Material=Enum.Material.Neon
    orb.CanCollide=false orb.CanTouch=false orb.CanQuery=false orb.Anchored=true orb.Position=pos orb.Parent=workspace
    game:GetService("Debris"):AddItem(orb,5)
    -- R48: launch report for every listener (rocket, grenade launcher, thrown grenade)
    do
        local holder=Instance.new("Part") holder.Anchored=true holder.CanCollide=false holder.CanQuery=false holder.CanTouch=false
        holder.Transparency=1 holder.Size=Vector3.new(.2,.2,.2) holder.Position=origin holder.Parent=workspace
        local s=Instance.new("Sound")
        s.SoundId="rbxassetid://"..(w.arc==218 and "2853035419" or w.arc==68 and "132176641904643" or w.arc==115 and "86519281078679" or "124807383431117")
        s.Volume=w.arc==68 and .8 or 1.6 s.RollOffMinDistance=16 s.RollOffMaxDistance=900 s.Parent=holder s:Play()
        game:GetService("Debris"):AddItem(holder,4)
    end
    if stars(p)==0 then Wanted.add(p,1,"shots") end
    shotEvent:Fire(p,origin,nil,origin+dir*6)
    task.spawn(function()
        while time<3 and dist<w.range do
            local dt=math.min(.1,task.wait(.033))
            local d=(v-Vector3.new(0,.5*w.drop*dt,0))*dt
            if d.Magnitude>w.range-dist then d=d.Unit*(w.range-dist) end
            time+=dt v-=Vector3.new(0,w.drop*dt,0) dist+=d.Magnitude
            local hit=workspace:Raycast(pos,d,params)
            pos=hit and hit.Position or pos+d orb.Position=pos
            if hit then pos+=hit.Normal*.16 break end
            if dist>=w.range-.001 then break end
        end
        orb:Destroy()
        if not p.Parent or p.Character~=c then return end
        local seen={}
        for _,b in ipairs(workspace:GetPartBoundsInRadius(pos,w.radius)) do
            local m=b:FindFirstAncestorOfClass("Model")
            local h=m and m:FindFirstChildOfClass("Humanoid")
            local r=h and m:FindFirstChild("HumanoidRootPart")
            if r and h.Health>0 and not seen[m] and not Players:GetPlayerFromCharacter(m) then
                seen[m]=true
                local diff=r.Position-pos
                local block=workspace:Raycast(pos,diff,params)
                if (not block or block.Instance:IsDescendantOf(m)) and diff.Magnitude<w.radius then
                    m:SetAttribute("LastHit",diff/math.max(diff.Magnitude,.1))
                    h:TakeDamage(w.damage*(1-(diff.Magnitude/w.radius)^2)) armsRemote:FireClient(p,"mark",h.Health<=0 and 3 or 1)
                    if h.Health<=0 and m:GetAttribute("Police") then Wanted.add(p,1,"cop") end
                end
            end
        end
        armsRemote:FireAllClients("blast",p.UserId,pos,w.radius)
    end)
end
-- R55: the device sends where it aims; what is hit, how often, how far, with which ammunition is decided here.
Atelier.bloom,Atelier.asked=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
Atelier.shoot=require(store:WaitForChild("Arms"))
task.spawn(function() -- the saved sight settings (one number in pr.life) go to the device once the profile is there
    while true do task.wait(1.5) for _,p in ipairs(Players:GetPlayers()) do local pr=profile[p] if pr and not pr.armsSent then pr.armsSent=true local n=type(pr.life)=="table" and pr.life.arms if type(n)=="number" then p:SetAttribute("ArmsPrefs",n) end end end end
end)
armsRemote.OnServerEvent:Connect(function(p,op,origin,direction,ads,requestTool,target,offset)
    if op=="prefs" or op=="stance" then
        local a=Atelier.asked[p] or {} Atelier.asked[p]=a
        if os.clock()-(a[op] or -9)<(op=="prefs" and .9 or .12) then if op=="prefs" or origin==true then return end end
        a[op]=os.clock()
        if op=="stance" then p:SetAttribute("Crouch",origin==true and p:GetAttribute("OnFoot")==true and true or nil)
        elseif type(origin)=="number" and origin%1==0 and origin>=1100 and origin<=5511 then
            local pr=profile[p] if not pr then return end
            pr.life=type(pr.life)=="table" and pr.life or {} pr.life.arms=origin pr.rev=(pr.rev or 0)+1 dirty[p]=true p:SetAttribute("ArmsPrefs",origin)
        end
        return
    end
    if op~="fire" and op~="reload" then return end
    local c=p.Character
    local root,h=rootOf(p)
    local tool=c and c:FindFirstChildWhichIsA("Tool")
    local k=tool and tool:GetAttribute("Kind")
    if not (root and h and WEAPONS[k] and profile[p] and h.Health>0 and p:GetAttribute("OnFoot")) then return end
    if tool~=requestTool or not (k=="pistol" or profile[p].owned[k]) then return end
    if op=="reload" then
        if p:GetAttribute("InStore") then return end
        local pr=profile[p]
        if (pr.lastRequest or -9)+.2<os.clock() then pr.lastRequest=os.clock() Atelier.reload(p,tool) end
        return
    end
    if p:GetAttribute("InStore") or p:GetAttribute("InApartment") or typeof(origin)~="Vector3" or typeof(direction)~="Vector3" then return end
    if not ((origin-root.Position).Magnitude<=10 and direction.Magnitude>=.5 and direction.Magnitude<2) then return end
    local now=workspace:GetServerTimeNow()
    -- the long-run rate is exact; packets that arrive together because of the network may be up to .11 s early
    if now<(shotAt[p] or 0)-math.min(.11,WEAPONS[k].rate*.8) then return end
    local spec=Atelier.tune(profile[p],k)
    if not Atelier.use(p,tool,k,spec,now) then return end
    local gap=now-(shotAt[p] or 0) shotAt[p]=math.max(now,shotAt[p] or 0)+spec.rate
    if spec.melee then
        -- Baton / chainsaw: everything within reach in a frontal cone.
        local look=Vector3.new(direction.X,0,direction.Z)
        look=look.Magnitude>.01 and look.Unit or root.CFrame.LookVector
        local checked,ray={},RaycastParams.new() ray.FilterDescendantsInstances={c}
        for _,piece in ipairs(workspace:GetPartBoundsInRadius(root.Position,spec.range+2)) do
            local model=piece:FindFirstAncestorOfClass("Model")
            local m=model and model:FindFirstChildOfClass("Humanoid")
            if not m or checked[m] then continue end
            checked[m]=true
            if m:IsA("Humanoid") and m.Health>0 and m.Parent~=c and not Players:GetPlayerFromCharacter(m.Parent) then
                local r=m.Parent:FindFirstChild("HumanoidRootPart")
                if r then
                    local d=r.Position-root.Position
                    local wall=workspace:Raycast(root.Position,d,ray) -- not through walls
                    if d.Magnitude<spec.range and d.Magnitude>.1 and look:Dot(Vector3.new(d.X,0,d.Z).Unit)>.45 and (not wall or wall.Instance:IsDescendantOf(m.Parent)) then
                        m.Parent:SetAttribute("LastHit",look*.8)
                        m:TakeDamage(spec.damage)
                        if spec.damage>=25 then m:ChangeState(Enum.HumanoidStateType.FallingDown) end
                        if m.Health<=0 and m.Parent:GetAttribute("Police") then Wanted.add(p,1,"cop") end
                        armsRemote:FireAllClients("melee",p.UserId,r.Position,m.Health<=0)
                    end
                end
            end
        end
        return
    end
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={c}
    local base=direction.Unit
    local eye=root.Position+Vector3.new(0,1.45,0)
    local occluded=workspace:Raycast(eye,origin-eye,params)
    if occluded then origin=eye end
    if spec.arc then Atelier.launch(p,c,spec,origin,base,params) return end
    -- A target that walks is, on this side, already a step further than the shooter saw it. The shot is moved with it, but
    -- only by what the walk explains, only onto people of the city, and the ray below still has to reach it.
    if typeof(target)=="Instance" and target:IsA("BasePart") and target.Name=="HumanoidRootPart" and typeof(offset)=="Vector3" and offset.Magnitude<4.5 and target:IsDescendantOf(workspace) then
        local m=target.Parent local th=m and m:FindFirstChildOfClass("Humanoid")
        local want=target.Position+offset-origin local along=want:Dot(base)
        if th and th.Health>0 and not Players:GetPlayerFromCharacter(m) and along>0 and want.Magnitude<=spec.range
            and (want-base*along).Magnitude<=1.2+math.min(target.AssemblyLinearVelocity.Magnitude,24)*.3 then base=want.Unit end
    end
    local bloom=Atelier.shoot.bloom(Atelier.bloom[p],math.max(0,gap+spec.rate),0) Atelier.bloom[p]=Atelier.shoot.bloom(bloom,0,1)
    local vel=root.AssemblyLinearVelocity
    spec.spread=Atelier.shoot.cone(spec.spread,spec.pellets,ads==true,Vector3.new(vel.X,0,vel.Z).Magnitude,p:GetAttribute("Crouch")==true,bloom,spec.hip)
    local rng=Random.new()
    local batch={}
    for i=1,spec.pellets do
        local dir=base
        if spec.spread>0 then
            dir=(base+Vector3.new(rng:NextNumber(-1,1),rng:NextNumber(-1,1),rng:NextNumber(-1,1))*spec.spread).Unit
        end
        local result=workspace:Raycast(origin,dir*spec.range,params)
        local hitPos=result and result.Position or origin+dir*spec.range
        local part=result and result.Instance
        local struck=false
        if part then
            local model=part:FindFirstAncestorOfClass("Model")
            local victim=model and model:FindFirstChildOfClass("Humanoid")
            if victim and victim.Health>0 and not Players:GetPlayerFromCharacter(model) and spec.taser then
                -- Taser: no damage, the target drops and twitches for four seconds.
                struck=1
                victim.PlatformStand=true
                local expires=os.clock()+4
                model:SetAttribute("Tased",expires)
                task.delay(4,function()
                    if victim.Parent and model:GetAttribute("Tased")==expires then
                        victim.PlatformStand=false model:SetAttribute("Tased",nil)
                    end
                end)
                if model:GetAttribute("Police") and stars(p)<2 then Wanted.add(p,1,"taser") end
            elseif victim and victim.Health>0 and not Players:GetPlayerFromCharacter(model) then
                local head=part.Name=="Head"
                model:SetAttribute("LastHit",dir*(spec.pellets>1 and .7 or 1))
                victim:TakeDamage(spec.damage*(head and 2.6 or 1)*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude))
                struck=victim.Health<=0 and (head and 4 or 3) or head and 2 or 1
                if victim.Health<=0 and (model:GetAttribute("Police") or model.Parent and model.Parent.Name=="MidtownPatrol") then Wanted.add(p,1,"cop") end
            end
        end
        batch[i]={hitPos,part~=nil,struck}
        if i==1 then
            if stars(p)==0 then Wanted.add(p,1,"shots") end
            shotEvent:Fire(p,origin,part,hitPos)
        end
    end
    if spec.taser then
        local first=batch[1]
        armsRemote:FireAllClients("taser",p.UserId,origin,first[1],first[2],first[3])
    else
        armsRemote:FireAllClients("volley",p.UserId,origin,batch,tool:GetAttribute("Suppressed")==true,tool:GetAttribute("Kind"))
    end
end)

-- ===== Patrol cars hand over to Astra's foot patrol (Cops module): officers step out where the car stopped =====
function Cops.deploy(p,at,yaw)
    if stars(p)<1 then return end
    local target=p:GetAttribute("OnFoot") and (rootOf(p)) and rootOf(p).Position or carAt[p]
    if not target or not ((at-target).Magnitude<=170) then return end
    p:SetAttribute("PatrolYaw",type(yaw)=="number" and yaw==yaw and math.abs(yaw)<100 and yaw or nil)
    p:SetAttribute("PatrolAt",at)
    p:SetAttribute("PatrolTime",workspace:GetServerTimeNow())
end
function Cops.runover(p,model)
    local car=carAt[p]
    local patrol=workspace:FindFirstChild("MidtownPatrol")
    if not car or not patrol or not model:IsDescendantOf(patrol) or p:GetAttribute("OnFoot") then return end
    local h=model:FindFirstChildOfClass("Humanoid")
    local root=model:FindFirstChild("HumanoidRootPart")
    if h and root and h.Health>0 and (root.Position-car).Magnitude<18 then
        h:TakeDamage(100)
        Wanted.add(p,1,"runover")
    end
end

-- ===== R53: homes (flat, lift, car park, street door) and the three dealerships: module Estate =====
do
    local ok,err=pcall(function()
        Atelier.estate=require(store:WaitForChild("Estate")).server({R=R,Motors=require(store:WaitForChild("Motors")),Economy=Economy,PRICES=PRICES,profile=profile,
            store=store,foot=footRemote,stars=stars,rootOf=rootOf,toCar=toCar,carAt=carAt,players=function() return Players:GetPlayers() end,
            hustle=function() return Atelier.hustle end,career=Atelier.career,
            touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
            place=function(p,pos,yaw) carAt[p]=pos carBearing[p]=yaw carStamp[p]=os.clock() p:SetAttribute("CarPos",pos) end,
            prompt=function(part,action,object,key,hold,offset)
                local pr=Instance.new("ProximityPrompt") pr.ActionText=action pr.ObjectText=object or "" pr.HoldDuration=hold or .3 pr.MaxActivationDistance=7 pr.Style=Enum.ProximityPromptStyle.Custom
                pr.RequiresLineOfSight=false pr.KeyboardKeyCode=key if offset then pr.UIOffset=offset end pr.Parent=part
                return pr
            end})
    end)
    if not ok then warn("[NYD] estate: "..tostring(err)) end
    ok,err=pcall(function() require(store:WaitForChild("Radio")).server({store=store,profile=profile,touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end}) end)
    if not ok then warn("[NYD] radio: "..tostring(err)) end
end
-- ===== Daily bonus and paycheck (Claude R27) =====
local function daily(p)
    local t0=os.clock() while p.Parent and not profile[p] and os.clock()-t0<60 do task.wait(1) end -- a slow save must not cost the bonus
    local pr=profile[p]
    if not pr then return end
    local today=math.floor(os.time()/86400)
    if pr.daily~=today then
        pr.daily=today
        Economy.add(p,2500,"daily")
        task.delay(4,function() if p.Parent then footRemote:FireClient(p,"note","ЕЖЕДНЕВНЫЙ БОНУС  +$2,500") end end)
    end
end
Players.PlayerAdded:Connect(function(p) task.delay(3,daily,p) end)
for _,p in ipairs(Players:GetPlayers()) do task.delay(3,daily,p) end
task.spawn(function()
    while true do
        task.wait(300)
        for _,p in ipairs(Players:GetPlayers()) do
            if profile[p] then
                Economy.add(p,500,"paycheck")
                footRemote:FireClient(p,"note","ЗАРПЛАТА ЗА 5 МИНУТ В ГОРОДЕ  +$500")
            end
        end
    end
end)

-- ===== Liberty Arms: gun store with a clerk, wall racks and counter displays (Claude R28) =====
do
    local M=Enum.Material
    local model=Instance.new("Model") model.Name="NYDGunStore" model.Parent=workspace
    local doorCF=CFrame.new(-10287,0,1127.4)
    local base=CFrame.new(-10287,40,1164) -- inside the Liberty building (lot 145), not above it
    local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
    local function part(cf,size,color,mat,o)
        local p=Instance.new(o and o.class or "Part")
        p.Anchored=true p.CanTouch=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
        p.Size=size p.CFrame=cf p.Color=color p.Material=mat or M.SmoothPlastic
        if o then
            if o.shape then p.Shape=o.shape end
            if o.alpha then p.Transparency=o.alpha end
            if o.ghost then p.CanCollide=false p.CanQuery=false end
        end
        p.Parent=model
        return p
    end
    local function at(x,y,z) return base*CFrame.new(x,y,z) end
    local function sign(p,face,text,color)
        local g=Instance.new("SurfaceGui") g.Face=face g.LightInfluence=0 g.Brightness=1.8
        local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.TextScaled=true
        t.Font=Enum.Font.GothamBlack t.Text=text t.TextColor3=color t.Parent=g
        g.Parent=p
    end
    local function prompt(p,action,object)
        local pr=Instance.new("ProximityPrompt") pr.ActionText=action pr.ObjectText=object pr.HoldDuration=.3
        pr.Style=Enum.ProximityPromptStyle.Custom pr.MaxActivationDistance=7 pr.RequiresLineOfSight=false pr.Parent=p
        return pr
    end
    local function note(p,text) footRemote:FireClient(p,"note",text) end
    local function move(p,cf) local root=rootOf(p) if root and not root.Anchored then root.AssemblyLinearVelocity=Vector3.zero root.CFrame=cf end end
    -- Outdoor boutique, independent of streamed client facades.
    do
        local front=CFrame.new(-10256,0,1126)
        local function stage(x,y,z,w,h,d,c,mat,ghost)
            return part(front*CFrame.new(x,y,z),Vector3.new(w,h,d),c,mat,{ghost=ghost})
        end
        local ink=rgb(24,28,40) local gold=rgb(244,194,111)
        stage(0,5,.65,19,10,.4,ink,M.Slate)
        stage(0,10.6,-1.7,20,.32,5,ink,M.Metal)
        sign(stage(0,9,.2,18,2,.4,ink,M.Metal),Enum.NormalId.Front,"O R V E L L E   /   О Д Е Ж Д А",gold)
        local kiosk=stage(0,3.8,0,4.6,7.6,.6,rgb(53,61,73),M.Glass)
        sign(stage(0,4,-.37,4,1.3,.1,ink,M.Metal),Enum.NormalId.Front,"ПРИМЕРКА",gold)
        for _,q in ipairs({-1,1}) do
            stage(q*5.8,1,-.38,6.1,2,2,rgb(184,173,149),M.Marble)
            stage(q*5.8,7.7,-.6,6,.1,.25,gold,M.Metal,true)
            for i=-1,1 do
                local x=q*5.8+i*1.93
                local col=Color3.fromHex(string.format("%06x",Atelier.styles[i+2+(q==1 and 1 or 0)].color))
                stage(x,4.85,-.54,1.25,2.1,.69,col,M.Fabric,true)
                for _,j in ipairs({-1,1}) do
                    stage(x+j*.78,4.92,-.54,.32,1.8,.51,col,M.Fabric,true)
                    stage(x+j*.33,3,-.54,.58,1.9,.61,ink,M.Fabric,true)
                end
                stage(x,6.39,-.54,.87,1,.85,gold,M.SmoothPlastic,true)
            end
        end
        prompt(kiosk,"Купить или переодеться","ORVELLE • Ателье").Triggered:Connect(function(p)
            local r,h=rootOf(p)
            if r and h and h.Health>0 and p:GetAttribute("OnFoot") and (r.Position-kiosk.Position).Magnitude<=10 then
                h:UnequipTools() armsRemote:FireClient(p,"catalog")
            end
        end)
    end
    -- Street front: steel door, red neon sign, barred window.
    part(doorCF*CFrame.new(0,5.2,0),Vector3.new(7.6,10.4,.6),rgb(28,28,30),M.Metal)
    local door=part(doorCF*CFrame.new(0,5,-.35),Vector3.new(6,10,.3),rgb(60,62,66),M.DiamondPlate)
    local neon=part(doorCF*CFrame.new(0,12.3,-.7),Vector3.new(14,2,.3),rgb(20,10,10),M.Metal,{ghost=true})
    sign(neon,Enum.NormalId.Front,"LIBERTY ARMS",rgb(255,70,60))
    local glow=Instance.new("PointLight") glow.Color=rgb(255,150,110) glow.Range=12 glow.Brightness=.8 glow.Enabled=false glow.Parent=neon game:GetService("CollectionService"):AddTag(glow,"NYDNight") -- after dark only
    for _,x in ipairs({-8,8}) do
        part(doorCF*CFrame.new(x,5,-.4),Vector3.new(5,6,.2),rgb(150,180,200),M.Glass,{alpha=.5,ghost=true})
        for k=-2,2 do part(doorCF*CFrame.new(x+k,5,-.6),Vector3.new(.15,6.2,.15),rgb(30,30,32),M.Metal,{ghost=true}) end
    end
    local enter=prompt(door,"Войти","LIBERTY ARMS  •  оружие и броня")
    -- Interior 40 x 26, 13 high: concrete floor, brick walls, pegboard, glass counter, fluorescent strips.
    local W,D,H=40,26,13
    part(at(0,-.5,0),Vector3.new(W,1,D),rgb(120,118,112),M.Concrete)
    part(at(0,H+.5,0),Vector3.new(W,1,D),rgb(60,60,62),M.Metal)
    part(at(0,H/2,D/2+.5),Vector3.new(W,H,1),rgb(120,64,50),M.Brick)
    part(at(0,H/2,-D/2-.5),Vector3.new(W,H,1),rgb(120,64,50),M.Brick)
    part(at(-W/2-.5,H/2,0),Vector3.new(1,H,D),rgb(110,60,48),M.Brick)
    part(at(W/2+.5,H/2,0),Vector3.new(1,H,D),rgb(110,60,48),M.Brick)
    part(at(0,7,-D/2+.2),Vector3.new(W-6,9,.3),rgb(214,196,160),M.Wood) -- pegboard behind the counter
    for _,x in ipairs({-12,0,12}) do
        local strip=part(at(x,H-.15,0),Vector3.new(1,.25,D-4),rgb(235,245,255),M.Neon,{ghost=true})
        local l=Instance.new("SurfaceLight") l.Face=Enum.NormalId.Bottom l.Range=18 l.Brightness=1.6 l.Color=rgb(235,245,255) l.Parent=strip
    end
    -- Counter with glass top, clerk behind it.
    part(at(0,1.8,-5),Vector3.new(W-8,3.6,3),rgb(36,36,40),M.Metal)
    part(at(0,3.75,-5),Vector3.new(W-7.6,.3,3.4),rgb(170,200,220),M.Glass,{alpha=.4})
    part(at(14,2.2,4),Vector3.new(6,.3,6),rgb(40,40,44),M.Metal)
    task.spawn(function()
        local ok,clerk=pcall(function()
            local d=Instance.new("HumanoidDescription")
            d.HeadColor=rgb(214,170,130) d.TorsoColor=rgb(60,70,50) d.LeftArmColor=rgb(60,70,50) d.RightArmColor=rgb(60,70,50)
            d.LeftLegColor=rgb(40,40,44) d.RightLegColor=rgb(40,40,44)
            return Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
        end)
        if ok and clerk then
            clerk.Name="Продавец"
            clerk:PivotTo(at(0,3.1,-9)*CFrame.Angles(0,math.pi,0))
            local h=clerk:FindFirstChildOfClass("Humanoid")
            h.DisplayName="Продавец" h.MaxHealth=math.huge h.Health=math.huge
            clerk.HumanoidRootPart.Anchored=true
            clerk.Parent=model
        end
    end)
    -- Goods: wall racks show every gun; counter displays sell them.
    -- Wall racks: two rows of real models, handguns and melee on top, long guns below.
    local rows={{"pistol","m1911","makarov","prism","snub","taser","grenade","baton","chainsaw"},{"smg","thompson","shotgun","saiga","rifle","ak","tigr"},{"polar","belt","tube","rocket","six"}}
    local function waitShelf()
        local f=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
        local t0=os.clock()
        while f and not f:GetAttribute("Ready") and os.clock()-t0<90 do task.wait(1) end
    end
    task.spawn(function()
    waitShelf()
    for r,list in ipairs(rows) do
        for i,kind in ipairs(list) do
            local show=gun(kind)
            local m=Instance.new("Model") m.Name="Rack_"..kind
            for _,p in ipairs(show:GetChildren()) do
                if p:IsA("BasePart") then p.Anchored=true p.CanCollide=false p.Parent=m end
            end
            m.PrimaryPart=m:FindFirstChild("Handle")
            m.Parent=model
            local x=(i-(#list+1)/2)*(r==1 and 3.65 or r==3 and 6.3 or 4.7)
            if m.PrimaryPart then m:PivotTo(at(x,r==1 and 10.85 or r==3 and 5.26 or 8.25,-D/2+.9)*CFrame.Angles(0,math.pi/2,0)) end
            show:Destroy()
        end
    end
    -- Everyone already in game swaps any stand-in weapons for the real models.
    for _,p in ipairs(Players:GetPlayers()) do
        for _,holder in ipairs({p:FindFirstChild("Backpack"),p.Character}) do
            if holder then for _,t in ipairs(holder:GetChildren()) do
                if t:IsA("Tool") and t:GetAttribute("Kind") and not t:GetAttribute("Real") then
                    local kind=t:GetAttribute("Kind")
                    if WEAPONS[kind] then
                        local replacement=gun(kind,p)
                        if replacement:GetAttribute("Real") and p:FindFirstChild("Backpack") then
                            local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
                            local held=holder==p.Character
                            t:Destroy() replacement.Parent=p.Backpack
                            if held and human and human.Health>0 then human:EquipTool(replacement) end
                        else replacement:Destroy() end
                    end
                end
            end end
        end
    end
    end)
    -- One catalogue at the counter: the clerk's terminal opens the shop window on the client.
    local terminal=part(at(0,4.6,-4.2),Vector3.new(2.4,1.4,.25),rgb(20,22,26),M.Metal)
    local screen=Instance.new("SurfaceGui") screen.Face=Enum.NormalId.Front screen.LightInfluence=0 screen.Brightness=1.6
    local st=Instance.new("TextLabel") st.Size=UDim2.fromScale(1,1) st.BackgroundColor3=rgb(30,60,40) st.TextScaled=true st.Font=Enum.Font.GothamBold
    st.TextColor3=rgb(160,255,180) st.Text="КАТАЛОГ\nОРУЖИЯ" st.Parent=screen screen.Parent=terminal
    local cat=prompt(terminal,"Открыть каталог","LIBERTY ARMS")
    cat.Triggered:Connect(function(p) if p:GetAttribute("InStore") then armsRemote:FireClient(p,"catalog") end end)
    local inner=part(at(0,5,D/2-.15),Vector3.new(6,10,.3),rgb(60,62,66),M.DiamondPlate)
    local leave=prompt(inner,"Выйти на улицу","LIBERTY ARMS")
    enter.Triggered:Connect(function(p)
        if not p:GetAttribute("OnFoot") then return end
        local root=rootOf(p)
        if not root or (root.Position-door.Position).Magnitude>14 then return end
        if stars(p)>0 then note(p,"С РОЗЫСКОМ НЕ ОБСЛУЖИВАЕМ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ") return end
        local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        if human then human:UnequipTools() end
        p:SetAttribute("InStore",true)
        move(p,at(0,3.5,D/2-4)*CFrame.Angles(0,0,0))
    end)
    leave.Triggered:Connect(function(p)
        if not p:GetAttribute("InStore") then return end
        p:SetAttribute("InStore",false)
        move(p,doorCF*CFrame.new(0,3.5,-5))
    end)
end

-- ===== Roof access (Claude R37): service doors on street fronts lead up to walkable roofs =====
do
    local ok,NY=pcall(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Midtown")) end)
    local okR,Reg=pcall(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Region")) end)
    if ok and okR and NY and NY.patrolLots then
        local roofs=Instance.new("Folder") roofs.Name="NYDRoofs" roofs.Parent=workspace
        local list=NY.roofs(Reg)
        local function make(L)
            L.h+=1.17
            local door=Instance.new("Part")
            door.Anchored=true door.Size=Vector3.new(4.6,8,.3) door.Color=Color3.fromRGB(60,64,70) door.Material=Enum.Material.DiamondPlate
            door.CFrame=L.t*CFrame.new(L.w/2-7,4,-6.2) door.Parent=roofs
            local recess=Instance.new("Part")
            recess.Size=Vector3.new(5.3,8.35,6.1) recess.Material=Enum.Material.Concrete
            recess.Color=Color3.fromRGB(90,95,101) recess.Anchored=true
            recess.CFrame=door.CFrame*CFrame.new(0,.14,3.2) recess.Parent=roofs
            local sign=Instance.new("SurfaceGui") sign.Face=Enum.NormalId.Front sign.LightInfluence=1
            local t=Instance.new("TextLabel") t.Position=UDim2.fromScale(.24,.2) t.Size=UDim2.fromScale(.52,.075) t.BackgroundColor3=Color3.fromRGB(176,140,82) t.TextScaled=true
            t.Font=Enum.Font.GothamBold t.TextColor3=Color3.fromRGB(38,30,20) t.Text="НА КРЫШУ" t.Parent=sign sign.Parent=door
            local up=Instance.new("ProximityPrompt") up.ActionText="Подняться на крышу" up.ObjectText="Служебная лестница"
            up.Style=Enum.ProximityPromptStyle.Custom up.HoldDuration=.4 up.MaxActivationDistance=6 up.RequiresLineOfSight=false up.Parent=door
            local slab=Instance.new("Part")
            slab.Name="RoofDeck" slab.Size=Vector3.new(L.w,.35,L.d)
            slab.Material=Enum.Material.Concrete slab.Color=Color3.fromRGB(105,107,115)
            slab.Anchored=true slab.CFrame=L.t*CFrame.new(0,L.h-.14,L.d/2) slab.Parent=roofs
            local hut=Instance.new("Part")
            hut.Anchored=true hut.Size=Vector3.new(7,8,6) hut.Color=Color3.fromRGB(150,146,138) hut.Material=Enum.Material.Concrete
            hut.CFrame=L.t*CFrame.new(L.w/2-9,L.h+4,8) hut.Parent=roofs
            local exit=Instance.new("Part")
            exit.Anchored=true exit.Size=Vector3.new(3.4,6.4,.2) exit.Color=Color3.fromRGB(60,64,70) exit.Material=Enum.Material.DiamondPlate
            exit.CFrame=hut.CFrame*CFrame.new(0,-.8,-3.1) exit.Parent=roofs
            local down=Instance.new("ProximityPrompt") down.ActionText="Спуститься" down.ObjectText="Служебная лестница"
            down.Style=Enum.ProximityPromptStyle.Custom down.HoldDuration=.3 down.MaxActivationDistance=6 down.RequiresLineOfSight=false down.Parent=exit
            -- Low parapet so the roof edge reads clearly (the roof itself is the building's collision top).
            for _,e in ipairs({{0,L.d,L.w,.6},{0,0,L.w,.6},{-L.w/2,L.d/2,.6,L.d},{L.w/2,L.d/2,.6,L.d}}) do
                local wall=Instance.new("Part") wall.Anchored=true wall.Size=Vector3.new(e[3],2.2,e[4])
                wall.Color=Color3.fromRGB(120,116,110) wall.Material=Enum.Material.Concrete
                wall.CFrame=L.t*CFrame.new(0,L.h+1.1,e[2]) wall.Parent=roofs
            end
            up.Triggered:Connect(function(p)
                local root=rootOf(p)
                if not p:GetAttribute("OnFoot") or not root or (root.Position-door.Position).Magnitude>12 then return end
                root.AssemblyLinearVelocity=Vector3.zero
                root.CFrame=hut.CFrame*CFrame.new(0,0,-6.5)*CFrame.Angles(0,math.pi,0)
            end)
            down.Triggered:Connect(function(p)
                local root=rootOf(p)
                if not root or (root.Position-exit.Position).Magnitude>12 then return end
                root.AssemblyLinearVelocity=Vector3.zero
                root.CFrame=door.CFrame*CFrame.new(0,0,-3.6)*CFrame.Angles(0,math.pi,0)
            end)
        end
        for k=1,math.min(28,#list) do pcall(make,list[k]) end
    end
end

-- Kiosk transactions. Catalogues are generated only on demand.
_G.NYDWeapons=WEAPONS
do
local A=Atelier
local aid={{id="vest",title="Лёгкая защита • 50",price=280,armor=50},{id="armor",title="Бронежилет • 100",price=500,armor=100},{id="medkit",title="Аптечка",price=150}}
local function location(p)
    local r,h=rootOf(p)
    if not r or not h or h.Health<=0 or not p:GetAttribute("OnFoot") then return end
    if p:GetAttribute("InStore") and (r.Position-Vector3.new(-10287,44,1159.8)).Magnitude<=13 then return "arms",h end
    if (r.Position-Vector3.new(-10256,4,1126)).Magnitude<=11 then return "look",h end
end
local function pack(pr,k,w,full)
    local r=A.rounds(pr,k,w)
    local n=math.min(math.max(0,w.limit-r.stock),full and w.limit or w.pack)
    return n,n*w.cost
end
local function owns(pr,k) return k=="pistol" or pr.owned[k]==true end
function _G.NYDCatalog(p)
    local pr=profile[p] local mode=location(p)
    if not mode or not pr then return end
    local out={mode=mode,cash=pr.cash,items={},temporary=pr.readOnly,armor=p:GetAttribute("Armor") or 0}
    if mode=="look" then
        for _,s in ipairs(A.styles) do
            local item=table.clone(s)
            item.owned=pr.owned[s.id]==true item.active=pr.gear[s.slot]==s.id
            table.insert(out.items,item)
        end
        return out
    end
    for _,a in ipairs(aid) do
        table.insert(out.items,{id=a.id,title=a.title,price=a.price,group="Снаряжение",supply=true,armor=a.armor})
    end
    for _,k in ipairs(ORDER) do
        local w=A.tune(pr,k)
        local e={id=k,title=w.title,price=w.price or 0,owned=owns(pr,k),mods={},damage=w.damage,mag=w.mag,rate=w.rate,reload=w.reload,
            range=w.range,kick=w.kick,spread=w.spread,pellets=w.pellets,shells=w.shells,group=w.arc and "Спецсерия" or w.melee and "Ближний бой" or w.auto and "Автоматическое" or "Оружие"}
        table.insert(out.items,e)
        if w.melee or not e.owned then continue end
        local r=A.rounds(pr,k,w)
        e.clip=r.clip e.stock=r.stock e.limit=w.limit
        for _,full in ipairs({false,true}) do
            local n,price=pack(pr,k,w,full)
            if n>0 and (not full or n>w.pack) then
                table.insert(e.mods,{id=(full and "fill_" or "pack_")..k,title=(full and "До полного запаса" or "Упаковка").."  +"..n,price=price,desc="Запас "..r.stock.." / "..w.limit})
            end
        end
        for _,m in ipairs(A.mods) do
            local id="mod_"..k.."_"..m.m
            if A.map[id] then
                local title,desc=m.title,m.desc
                if m.slot=="feed" then
                    title=(k=="saiga" and "Барабан" or "Магазин").." • "..(m.m=="heavy" and 20 or A.ext[k])
                    local preview={gear=table.clone(pr.gear),owned=table.clone(pr.owned)}
                    preview.owned[id]=true preview.gear[k..m.slot]=id
                    desc=string.format("Перезарядка %.2f с",A.tune(preview,k).reload)
                end
                table.insert(e.mods,{id=id,title=title,price=m.price,desc=desc,owned=pr.owned[id]==true,active=A.active(pr,k,m.m)})
            end
        end
    end
    return out
end
local function buy(p,pr,id)
    if pr.owned[id] then return true end
    if not Economy.spend(p,PRICES[id],id) then return false end
    pr.owned[id]=true publish(p) return true
end
local function toolFor(p,k)
    for _,holder in ipairs({p.Character,p:FindFirstChild("Backpack")}) do
        for _,t in ipairs(holder:GetChildren()) do if t:IsA("Tool") and t:GetAttribute("Kind")==k then return t end end
    end
end
function _G.NYDArmsBuy(p,id)
    local mode,h=location(p) local pr=profile[p]
    if not mode or not pr or #id>48 then return "away" end
    if os.clock()<(pr.debounce or 0) then return "wait" end
    pr.debounce=os.clock()+.18
    if mode=="look" then
        for _,s in ipairs(A.styles) do
            if s.id==id then
                if not buy(p,pr,id) then return "cash" end
                if pr.gear[s.slot]==id then pr.gear[s.slot]=nil else pr.gear[s.slot]=id end
                A.changed(p,pr) A.style(pr,p.Character) return true
            end
        end
        return "error"
    end
    for _,a in ipairs(aid) do
        if id==a.id then
            local current=p:GetAttribute("Armor") or 0
            if (a.armor and current>=a.armor) or (not a.armor and h.Health>=100) then return "full" end
            if not Economy.spend(p,a.price,id) then return "cash" end
            if a.armor then p:SetAttribute("Armor",a.armor)
            else h.Health=100 end
            return true
        end
    end
    local op,k=id:match("^(%a+)_(%w+)$")
    if (op=="pack" or op=="fill") and WEAPONS[k] and not WEAPONS[k].melee and owns(pr,k) then
        local w=A.tune(pr,k) local n,cost=pack(pr,k,w,op=="fill")
        if n<1 then return "full" end
        if not Economy.spend(p,cost,id) then return "cash" end
        local r=A.rounds(pr,k,w) r.stock+=n
        local t=toolFor(p,k) if t then A.sync(t,r) end
        return true
    end
    if A.map[id] then
        local kind=id:match("^mod_(%w+)_")
        if not owns(pr,kind) then return "gun" end
        if not buy(p,pr,id) then return "cash" end
        local slot=kind..A.map[id].slot
        if pr.gear[slot]==id then pr.gear[slot]=nil else pr.gear[slot]=id end
        A.changed(p,pr)
        local t=toolFor(p,kind)
        if t then t:Destroy() end
        A.rounds(pr,kind,A.tune(pr,kind))
        giveWeapon(p,kind)
        return true
    elseif WEAPONS[id] then
        if not owns(pr,id) and not buy(p,pr,id) then return "cash" end
        giveWeapon(p,id) return true
    end
    return "error"
end
end
