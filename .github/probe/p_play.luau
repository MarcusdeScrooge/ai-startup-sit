-- NYD autoplay (R50): runs the REAL Server and Client scripts of the game inside a headless Roblox server with a stand-in
-- player, then drives, crashes, walks and shoots. DataStores are replaced by in-memory stubs: live saves are never touched.
local REAL=game
local T0=os.clock()
local errors,order={},{}
local phase="boot"
local function note(msg)
  msg=tostring(msg):sub(1,420)
  local key=msg:gsub("%d+%.%d+","#")
  if not errors[key] then errors[key]={n=0,phase=phase} order[#order+1]=key end
  errors[key].n+=1
end
REAL:GetService("ScriptContext").Error:Connect(function(m,tr) note(m.." || "..tostring(tr):sub(1,220)) end)
REAL:GetService("LogService").MessageOut:Connect(function(m,t) if t==Enum.MessageType.MessageWarning then note("WARN "..m) end end)
local function signal()
  local s={list={}}
  function s:Connect(f) local c={f=f} table.insert(s.list,c) function c:Disconnect() local i=table.find(s.list,c) if i then table.remove(s.list,i) end end c.Connected=true return c end
  function s:Once(f) local c c=s:Connect(function(...) c:Disconnect() f(...) end) return c end
  function s:Wait() task.wait() end
  function s:Fire(...) for _,c in ipairs(table.clone(s.list)) do local ok,e=xpcall(c.f,function(e) return debug.traceback(tostring(e),2) end,...) if not ok then note("SIGNAL "..e) end end end
  return s
end
local function proxy(real,over)
  return setmetatable({},{__index=function(_,k)
    local o=over[k] if o~=nil then return o end
    local v=real[k]
    if type(v)=="function" then return function(_,...) return v(real,...) end end
    return v
  end,__newindex=function(_,k,v) if over[k]~=nil then over[k]=v else real[k]=v end end})
end
local store={}
local function dataStore(name)
  store[name]=store[name] or {}
  local d=store[name]
  return {GetAsync=function(_,k) return d[k] end,SetAsync=function(_,k,v) d[k]=v end,RemoveAsync=function(_,k) d[k]=nil end,
    IncrementAsync=function(_,k,n) d[k]=(d[k] or 0)+(n or 1) return d[k] end,
    UpdateAsync=function(_,k,f) local v=f(d[k]) if v~=nil then d[k]=v end return v end}
end
local DS={GetDataStore=function(_,n) return dataStore(n) end,GetOrderedDataStore=function(_,n) return dataStore(n) end,GetGlobalDataStore=function() return dataStore("g") end}
local ServerGame=proxy(REAL,{GetService=function(_,n) if n=="DataStoreService" then return DS end return REAL:GetService(n) end,BindToClose=function() end})
local H={}
local function HOOK(t) for k,v in pairs(t) do H[k]=v end end
-- ===================================================================== server
phase="server"
local serverOK,serverErr
do local game,script=ServerGame,REAL:GetService("ServerScriptService").Apex.Server
serverOK,serverErr=xpcall(function()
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
local carAt,carStamp,carBearing={},{},{}
local db,changed,pending
changed,pending={},{}
pcall(function()db=game:GetService("DataStoreService"):GetDataStore("NYDVideo_1")end)
local function validPrefs(n)
    return type(n)=="number" and n%1==0 and n>=0 and n<500000 and string.match(string.format("%06d",n),"^[0-4][01][01][1-3][1-5][1-5]$")~=nil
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
    {"civic_v3",82808789912707},{"e46_v3",125032245747077},{"challenger_v3",90056738625731},{"porsche911_v3",87601310858490},
    {"gclass_v3",99758959516993},{"wraith_v3",115714323757244},
    {"taxi_t3",81220381826467},{"corolla_t3",86835986108876},{"gourami_t3",94683126914813},{"gclass_t3",131174889351227},
    {"sprinter_t3",110842890476022},{"eurovan_t3",111644653290878},{"police_t3",83238886752276},
    -- real weapon meshes (tools/gunprep.py)
    {"gun_glock2",136731679760995},{"gun_m1911b",114976763389346},{"gun_makarov",102406363699833},{"gun_taser",132886798456066},
    {"gun_mp5",135920900686016},{"gun_thompson",133366702034486},{"gun_remington",117786045125565},{"gun_saiga_lp",125326034414385},
    {"gun_m4",103393477752206},{"gun_ak",133382221933691},{"gun_svd",78064518193104},{"gun_baton",88602805043043},{"gun_chainsaw",82978143598373}}
local shelf=Instance.new("Folder")
shelf.Name="NYDAssets"
shelf.Parent=game:GetService("ReplicatedStorage")
task.spawn(function()
    local insert=game:GetService("InsertService")
    for _,entry in ipairs(CAR_ASSETS) do
        local name,id=entry[1],entry[2]
        local ok,res=pcall(function() return insert:LoadAsset(id) end)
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
end)
-- ===== Economy: wallet and owned cars, saved per player. Server is the only authority on money. =====
-- Other server scripts: ServerStorage.NYD_Economy:Invoke("add", player, amount, reason) / ("get", player) / ("spend", player, amount, reason)
local HttpService=game:GetService("HttpService")
local PRICES={kanzo=0,braunhof=45000,rampart=65000,zuffen=140000,loft=25000,studio=0,penthouse=150000,
    hudson=280000,park432=350000,chrysler=420000,empire=600000,parktower=900000, -- flats, see R.flats
    smg=3500,shotgun=5000,rifle=9000,ak=11000}
local WEAPONS={
    pistol={title="NIVOR S17",asset="gun_glock2",damage=30,rate=.18,mag=17,reserve=68,reload=1.6,pellets=1,spread=.003,auto=false,range=360,kick=.016},
    m1911={title="ELDRIN VII",asset="gun_m1911b",damage=40,rate=.24,mag=7,reserve=49,reload=1.7,pellets=1,spread=.004,auto=false,range=360,kick=.026,price=2500},
    makarov={title="МАЛАХИТ • 8",asset="gun_makarov",damage=33,rate=.21,mag=8,reserve=56,reload=1.6,pellets=1,spread=.006,auto=false,range=330,kick=.022,price=1500},
    taser={title="РАЗРЯД • ВОЛЬТ",asset="gun_taser",taser=true,damage=0,rate=1.6,mag=1,reserve=20,reload=1.9,pellets=1,spread=.002,auto=false,range=38,kick=.01,price=1200},
    smg={title="RIVET M30",asset="gun_mp5",damage=19,rate=.075,mag=30,reserve=120,reload=2.1,pellets=1,spread=.012,auto=true,range=260,kick=.006,price=3500},
    thompson={title="LARK • ДЖАЗ",asset="gun_thompson",damage=25,rate=.085,mag=30,reserve=120,reload=2.6,pellets=1,spread=.016,auto=true,range=240,kick=.011,price=6500},
    shotgun={title="BAYMAR • ПОМПА",asset="gun_remington",damage=13,rate=.9,mag=7,reserve=35,reload=.55,shells=true,pellets=9,spread=.06,auto=false,range=120,kick=.05,price=5000},
    saiga={title="КОРШУН • ДРОБЬ",asset="gun_saiga_lp",damage=13,rate=.3,mag=5,reserve=40,reload=2.5,pellets=8,spread=.066,auto=false,range=110,kick=.045,price=8000},
    rifle={title="VAYLEN • R",asset="gun_m4",damage=30,rate=.09,mag=30,reserve=120,reload=2.3,pellets=1,spread=.005,auto=true,range=420,kick=.009,price=9000},
    ak={title="КРЯЖ • 30",asset="gun_ak",damage=38,rate=.1,mag=30,reserve=120,reload=2.6,pellets=1,spread=.011,auto=true,range=400,kick=.016,price=11000},
    tigr={title="СНЕЖНЫЙ БАРС • Д",asset="gun_svd",damage=95,rate=1.1,mag=10,reserve=40,reload=2.8,pellets=1,spread=.0012,auto=false,range=900,kick=.05,scope=true,price=15000},
    baton={title="ПАТРУЛЬ • ЖЕЗЛ",asset="gun_baton",melee=true,damage=28,rate=.55,range=6,price=300},
    chainsaw={title="ПИЛА • РОКОТ",asset="gun_chainsaw",melee=true,damage=20,rate=.12,auto=true,range=6.5,price=4000},
    prism={title="VESPER Q15",damage=31,rate=.16,mag=15,reserve=45,reload=1.55,spread=.0022,range=390,kick=.014,price=3200},
    snub={title="ELDRIN • ШЕСТЬ",damage=60,rate=.39,mag=6,reserve=24,reload=2.45,spread=.004,range=285,kick=.043,price=4200},
    belt={title="БУРАН Л-100",damage=40,rate=.105,mag=100,reserve=200,reload=6.9,spread=.015,range=500,kick=.021,price=22000,auto=true},
    tube={title="КРУГ • ОДИН",damage=98,rate=.9,mag=1,reserve=5,reload=2.75,spread=.01,range=245,kick=.06,price=12500,arc=124,radius=14,drop=58},
    rocket={title="ГРОМ • КЕДР-7",damage=156,rate=1,mag=1,reserve=3,reload=4.6,spread=.007,range=470,kick=.075,price=26500,arc=218,radius=19,drop=9},
    six={title="ORISON • КАСКАД",damage=90,rate=.56,mag=6,reserve=12,reload=5.8,spread=.012,range=215,kick=.044,price=34000,arc=115,radius=13,drop=58},
    grenade={title="ГРАНАТА • ИСКРА",damage=110,rate=.9,mag=1,reserve=3,reload=1.05,spread=.02,range=90,kick=.006,price=650,arc=68,radius=15,drop=71},
    polar={title="HALCYR • ДАЛЬ",damage=82,rate=.96,mag=5,reserve=25,reload=2.25,spread=.00065,range=1160,kick=.036,price=17800,scope=true},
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
for id,cost in pairs({felsen=89000,sundra=76000,warden=185000,gelande=175000,sovereign=320000}) do PRICES[id]=cost end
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
    w.heat=({ak=.058,belt=.026,saiga=.1,makarov=.09,smg=.085,rifle=.078})[k] or .124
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
local function loadWallet(p)
    local data,loaded=nil,false
    if wallets then
        for attempt=1,4 do
            loaded=pcall(function() data=wallets:GetAsync("u"..p.UserId) end)
            if loaded then break end
            task.wait(attempt*1.5)
        end
    end
    local pr={cash=START_CASH,owned={kanzo=true,studio=true},gear={},ammo={},rev=0}
    -- If the save could not be read, play on a temporary wallet and never write it over the real one.
    if not loaded or (data~=nil and (type(data)~="table" or type(data.cash)~="number")) then pr.readOnly=true warn("[NYD] wallet load failed for "..p.UserId..", saving disabled this session") end
    if type(data)=="table" and type(data.cash)=="number" then
        pr.cash=math.clamp(math.floor(data.cash),0,1e9)
        if type(data.owned)=="table" then for _,id in ipairs(data.owned) do if PRICES[id] then pr.owned[id]=true end end end
        pr.daily=tonumber(data.daily)
        if type(data.gear)=="table" then pr.gear=data.gear end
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
    if not p.Parent then return end
    profile[p]=pr
    p:SetAttribute("WalletTemporary",pr.readOnly==true)
    publish(p)
end
local function saveWallet(p)
    local pr=profile[p]
    if not (wallets and pr and dirty[p]) or pr.readOnly then return end
    while pr.saving do task.wait(.1) end
    if not dirty[p] then return end
    pr.saving=true
    local owned={}
    for id in pairs(pr.owned) do owned[#owned+1]=id end
    local ammo={}
    for id,r in pairs(pr.ammo) do ammo[id]={clip=r.clip,stock=r.stock} end
    local rev=pr.rev or 0
    local ok=pcall(function() wallets:SetAsync("u"..p.UserId,{cash=pr.cash,owned=owned,daily=pr.daily,gear=table.clone(pr.gear),ammo=ammo}) end)
    pr.saving=false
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
    return pr.cash
end
function Economy.spend(p,amount,reason)
    local pr=profile[p]
    if not pr or type(amount)~="number" or amount<0 or pr.cash<amount then return false end
    return Economy.add(p,-amount,reason)
end
function Economy.buy(p,id)
    local pr=profile[p]
    local price=PRICES[id]
    if not pr or not price then return "unknown" end
    if pr.owned[id] then return true end
    if pr.cash<price then return "cash" end
    pr.cash=pr.cash-price pr.owned[id]=true pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p)
    saveWallet(p)
    return true
end
_G.NYDEconomy=Economy
local economyHook=Instance.new("BindableFunction")
economyHook.Name="NYD_Economy"
economyHook.OnInvoke=function(op,p,a,b) local f=Economy[op] if f then return f(p,a,b) end end
economyHook.Parent=game:GetService("ServerStorage")
local shop=Instance.new("RemoteFunction")
shop.Name="Shop"
shop.OnServerInvoke=function(p,op,id)
    if op=="buy" and type(id)=="string" and not id:find("^mod_") and not id:find("^look_") and not (_G.NYDWeapons and _G.NYDWeapons[id]) then return Economy.buy(p,id) end
    if op=="arms" and type(id)=="string" and _G.NYDArmsBuy then return _G.NYDArmsBuy(p,id) end
    if op=="catalog" and _G.NYDCatalog then return _G.NYDCatalog(p) end
    return false
end
shop.Parent=store
Players.PlayerAdded:Connect(loadWallet)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(loadWallet,p) end
Players.PlayerRemoving:Connect(function(p) saveWallet(p) profile[p]=nil dirty[p]=nil end)
task.spawn(function() while true do task.wait(60) for p in pairs(profile) do saveWallet(p) end end end)
game:BindToClose(function() for p in pairs(profile) do saveWallet(p) end end)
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
        and valid(index,7) and index>=1 and index%1==0 and valid(paint,16777215) and paint>=0 and paint%1==0) then return end
    -- This relay carries cosmetic transforms only. Off-road coordinates are valid.
    if y< -30 or z< -6400 or x< -13900 then return end
    carAt[p]=Vector3.new(x,y,z) carBearing[p]=b
    if now-(carStamp[p] or 0)>.25 then carStamp[p]=now p:SetAttribute("CarPos",carAt[p]) end
    for _,peer in ipairs(Players:GetPlayers()) do
        if p~=peer then net:FireClient(peer,p.UserId,x,y,z,b,g,index,paint,damage) end
    end
end)

-- ===== On foot, pistol, wanted level and busted (Claude R21) =====
-- Wanted lives in the player attribute "Wanted" (0-5) so Teller/Cops/anything can raise it directly.
local SS=game:GetService("ServerStorage")
local Debris=game:GetService("Debris")
local seenAt,shotAt,bustAt={},{},{}
local collisionAt,earnWindow={},{}
local function stars(p) return math.clamp(p:GetAttribute("Wanted") or 0,0,5) end
local function setStars(p,n) p:SetAttribute("Wanted",math.clamp(math.floor(n),0,5)) seenAt[p]=os.clock() end
local function rootOf(p) local c=p.Character return c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid") end
local footRemote=Instance.new("RemoteEvent") footRemote.Name="Foot" footRemote.Parent=store
local armsRemote=Instance.new("RemoteEvent") armsRemote.Name="Arms" armsRemote.Parent=store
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
    local cash=Economy.get(p)
    local fine=math.floor(cash*.1)
    if fine>0 then Economy.spend(p,fine,kind) end
    setStars(p,0)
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
    for _,a in ipairs({"Reload","Mag","Spread","Rate","Range","Kick","Scope","Heat","Cool"}) do t:SetAttribute(a,w[string.lower(a)]) end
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
    p:SetAttribute("InApartment",false)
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
end
local function hooked(p)
    p:SetAttribute("Wanted",p:GetAttribute("Wanted") or 0)
    p:SetAttribute("OnFoot",false)
    p:SetAttribute("CarHealth",100)
    p.CharacterAdded:Connect(function(c) p:SetAttribute("OnFoot",false) arm(p,c) end)
    if p.Character then task.spawn(arm,p,p.Character) end
    p:GetAttributeChangedSignal("Wanted"):Connect(function() seenAt[p]=os.clock() end)
end
Players.PlayerAdded:Connect(hooked)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(hooked,p) end
Players.PlayerRemoving:Connect(function(p) carAt[p]=nil carBearing[p]=nil carStamp[p]=nil seenAt[p]=nil shotAt[p]=nil bustAt[p]=nil collisionAt[p]=nil earnWindow[p]=nil end)
local Wanted={}
function Wanted.add(p,n,reason) if typeof(p)=="Instance" and p:IsA("Player") then setStars(p,stars(p)+(tonumber(n) or 1)) return stars(p) end end
function Wanted.get(p) return stars(p) end
function Wanted.clear(p) setStars(p,0) return 0 end
function Wanted.seen(p) if stars(p)>0 then seenAt[p]=os.clock() end return stars(p) end
function Wanted.bust(p,kind) bust(p,kind or "busted") return true end
_G.NYDWanted=Wanted
local wantedHook=Instance.new("BindableFunction")
wantedHook.Name="NYD_Wanted"
wantedHook.OnInvoke=function(op,p,a,b) local f=Wanted[op] if f then return f(p,a,b) end end
wantedHook.Parent=SS
-- Stars fade one by one once the police lose sight of the player.
task.spawn(function()
    while true do
        task.wait(1)
        for _,p in ipairs(Players:GetPlayers()) do
            local n=stars(p)
            if n>0 and os.clock()-(seenAt[p] or 0)>10+n*4 then setStars(p,n-1) end
        end
    end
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
footRemote.OnServerEvent:Connect(function(p,op,arg)
    local root,h=rootOf(p)
    if op=="exit" then
        if not profile[p] then footRemote:FireClient(p,"note","ЗАГРУЖАЕМ ПРОФИЛЬ") return end
        if p:GetAttribute("InStore") or p:GetAttribute("InApartment") then return end
        local car=carAt[p]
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
        root.Anchored=false
        root.CFrame=spot
        root.AssemblyLinearVelocity=Vector3.zero
        h.WalkSpeed=16
        p:SetAttribute("OnFoot",true)
    elseif op=="enter" then
        if p:GetAttribute("InStore") or p:GetAttribute("InApartment") then return end
        local car=carAt[p]
        if not p:GetAttribute("OnFoot") or not root or not car then return end
        if (root.Position-car).Magnitude>22 then return end
        toCar(p)
    elseif op=="seen" then Wanted.seen(p)
    elseif op=="repair" and not p:GetAttribute("OnFoot") then p:SetAttribute("CarHealth",100)
    elseif op=="hijack" and typeof(arg)=="Vector3" then
        if p:GetAttribute("InStore") or p:GetAttribute("InApartment") or not p:GetAttribute("OnFoot") or not root or (root.Position-arg).Magnitude>20 then return end
        carAt[p]=arg carStamp[p]=os.clock() p:SetAttribute("CarPos",arg)
        toCar(p)
    elseif op=="hitbycar" and type(arg)=="number" and arg==arg then
        if not p:GetAttribute("OnFoot") or not h or os.clock()-(collisionAt[p] or 0)<1 then return end
        collisionAt[p]=os.clock()
        R.damagePlayer(p,h,math.floor(math.clamp(arg*.5,8,70)+.5))
    elseif op=="earn" and type(arg)=="number" and arg==arg then
        -- Driving score pays out: $1 per 10 points, at most $900 a minute.
        local w=earnWindow[p]
        local t=os.clock()
        if not w or t-w.t0>60 then w={t0=t,sum=0} earnWindow[p]=w end
        local dollars=math.floor(math.clamp(arg,0,4000)/10)
        dollars=math.min(dollars,900-w.sum)
        if dollars>0 then w.sum+=dollars Economy.add(p,dollars,"driving") end
    elseif op=="deploy" and typeof(arg)=="Vector3" then Cops.deploy(p,arg)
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
                    h:TakeDamage(w.damage*(1-(diff.Magnitude/w.radius)^2))
                    if h.Health<=0 and m:GetAttribute("Police") then Wanted.add(p,1,"cop") end
                end
            end
        end
        armsRemote:FireAllClients("blast",p.UserId,pos,w.radius)
    end)
end
armsRemote.OnServerEvent:Connect(function(p,op,origin,direction,ads,requestTool)
    if op~="fire" and op~="reload" then return end
    local c=p.Character
    local root,h=rootOf(p)
    local tool=c and c:FindFirstChildWhichIsA("Tool")
    local k=tool and tool:GetAttribute("Kind")
    if not (root and h and WEAPONS[k] and profile[p] and h.Health>0 and p:GetAttribute("OnFoot")) then return end
    if tool~=requestTool then return end
    if op=="reload" then
        if p:GetAttribute("InStore") then return end
        local pr=profile[p]
        if (pr.lastRequest or -9)+.2<os.clock() then pr.lastRequest=os.clock() Atelier.reload(p,tool) end
        return
    end
    if p:GetAttribute("InStore") or p:GetAttribute("InApartment") or typeof(origin)~="Vector3" or typeof(direction)~="Vector3" then return end
    if not ((origin-root.Position).Magnitude<=14 and direction.Magnitude>=.5 and direction.Magnitude<2) then return end
    local now=workspace:GetServerTimeNow()
    if now<(shotAt[p] or 0)-.025 then return end
    local spec=Atelier.tune(profile[p],k)
    if not Atelier.use(p,tool,k,spec,now) then return end
    shotAt[p]=math.max(now-.018,shotAt[p] or 0)+spec.rate
    if spec.melee then
        -- Baton / chainsaw: everything within reach in a frontal cone.
        local look=Vector3.new(direction.X,0,direction.Z)
        look=look.Magnitude>.01 and look.Unit or root.CFrame.LookVector
        local checked={}
        for _,piece in ipairs(workspace:GetPartBoundsInRadius(root.Position,spec.range+2)) do
            local model=piece:FindFirstAncestorOfClass("Model")
            local m=model and model:FindFirstChildOfClass("Humanoid")
            if not m or checked[m] then continue end
            checked[m]=true
            if m:IsA("Humanoid") and m.Health>0 and m.Parent~=c and not Players:GetPlayerFromCharacter(m.Parent) then
                local r=m.Parent:FindFirstChild("HumanoidRootPart")
                if r then
                    local d=r.Position-root.Position
                    if d.Magnitude<spec.range and d.Magnitude>.1 and look:Dot(Vector3.new(d.X,0,d.Z).Unit)>.45 then
                        m.Parent:SetAttribute("LastHit",look*.8)
                        m:TakeDamage(spec.damage)
                        if spec.damage>=25 then m:ChangeState(Enum.HumanoidStateType.FallingDown) end
                        if m.Health<=0 and m.Parent:GetAttribute("Police") then Wanted.add(p,1,"cop") end
                        armsRemote:FireAllClients("melee",p.UserId,r.Position)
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
    if ads==true then spec.spread*=.62 end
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
                struck=true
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
                victim:TakeDamage(spec.damage*(head and 2.6 or 1))
                struck=true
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
function Cops.deploy(p,at)
    if stars(p)<1 then return end
    local target=p:GetAttribute("OnFoot") and (rootOf(p)) and rootOf(p).Position or carAt[p]
    if not target or (at-target).Magnitude>170 then return end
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

-- ===== NYD Lofts: a buyable apartment above Midtown with a real view of the city (Claude R26) =====
-- R49: each flat is a storey of a real building (R.flats in Region): Midtown leaves that storey of the tower open and
-- the flat fills it, so the panorama window is the building's own facade. The street door is at the foot of the tower.
local Apartment={}
local function buildFlat(cfg)
    local M=Enum.Material
    local model=Instance.new("Model") model.Name="NYDApartment_"..cfg.id model.Parent=workspace
    local doorCF=cfg.door
    local base=cfg.base
    local priceText=cfg.price>0 and ("$"..tostring(cfg.price):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")) or "БЕСПЛАТНО"
    local function part(cf,size,color,mat,props,parent)
        local p=Instance.new(props and props.class or "Part")
        p.Anchored=true p.CanTouch=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
        p.Size=size p.CFrame=cf p.Color=color p.Material=mat or M.SmoothPlastic
        if props then
            if props.shape then p.Shape=props.shape end
            if props.alpha then p.Transparency=props.alpha end
            if props.ghost then p.CanCollide=false p.CanQuery=false end
            if props.noShadow then p.CastShadow=false end
        end
        p.Parent=parent or model
        return p
    end
    local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
    local function lamp(p,range,bright)
        local l=Instance.new("PointLight") l.Color=rgb(255,214,170) l.Range=range or 20 l.Brightness=bright or 1 l.Shadows=false l.Parent=p
        return l
    end
    local function label(p,face,text,size,color,bg)
        local g=Instance.new("SurfaceGui") g.Face=face g.LightInfluence=0 g.Brightness=1.6 g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=40
        local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=bg and 0 or 1 t.BackgroundColor3=bg or rgb(0,0,0)
        t.Text=text t.TextScaled=true t.Font=Enum.Font.GothamBlack t.TextColor3=color or rgb(255,255,255) t.Parent=g
        g.Parent=p
        return t
    end
    local cyl=Enum.PartType.Cylinder
    local up=CFrame.Angles(0,0,math.pi/2)
    -- Street entrance: lit doorway, canopy with the building name, floor marker and a billboard.
    local street=Instance.new("Model") street.Name="Entrance" street.Parent=model
    part(doorCF*CFrame.new(0,5.2,0),Vector3.new(7.6,10.4,.6),rgb(30,30,34),M.Metal,nil,street)
    local door=part(doorCF*CFrame.new(0,5,-.35),Vector3.new(6,10,.3),rgb(80,58,40),M.Wood,nil,street)
    part(doorCF*CFrame.new(0,5,-.52),Vector3.new(4.4,7,.06),rgb(255,214,160),M.Neon,{alpha=.35,ghost=true},street)
    part(doorCF*CFrame.new(2.2,4.8,-.6),Vector3.new(.2,1.4,.2),rgb(200,170,90),M.Metal,{ghost=true},street)
    local canopy=part(doorCF*CFrame.new(0,11.4,-2.4),Vector3.new(12,.7,5),rgb(22,52,44),M.Fabric,nil,street)
    local sign=part(doorCF*CFrame.new(0,12.4,-4.75),Vector3.new(12,1.3,.2),rgb(16,20,22),M.Metal,{ghost=true},street)
    label(sign,Enum.NormalId.Front,cfg.title,nil,rgb(255,218,150))
    lamp(canopy,22,1.6)
    for _,x in ipairs({-5.5,5.5}) do part(doorCF*CFrame.new(x,5.5,-4.6),Vector3.new(.25,11,.25),rgb(40,40,44),M.Metal,{ghost=true},street) end
    local ring=part(doorCF*CFrame.new(0,.2,-5)*up,Vector3.new(.15,6,6),rgb(90,255,150),M.Neon,{shape=cyl,alpha=.35,ghost=true,noShadow=true},street)
    local bb=Instance.new("BillboardGui") bb.Size=UDim2.fromOffset(240,56) bb.StudsOffset=Vector3.new(0,6,0) bb.MaxDistance=260 bb.AlwaysOnTop=true bb.LightInfluence=0
    local bt=Instance.new("TextLabel") bt.Size=UDim2.fromScale(1,1) bt.BackgroundColor3=rgb(14,22,20) bt.BackgroundTransparency=.2
    bt.TextColor3=rgb(120,255,170) bt.Font=Enum.Font.GothamBlack bt.TextScaled=true bt.Text="🏠  "..cfg.title.."  •  "..priceText bt.Parent=bb
    local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(0,12) corner.Parent=bt
    bb.Parent=ring
    local outside=Instance.new("ProximityPrompt") outside.ActionText="Войти" outside.ObjectText=cfg.title.."  •  "..priceText
    outside.HoldDuration=.35 outside.MaxActivationDistance=9 outside.RequiresLineOfSight=false outside.KeyboardKeyCode=Enum.KeyCode.E
    outside.Parent=door
    local buyPrompt
    if cfg.price>0 then
        buyPrompt=Instance.new("ProximityPrompt") buyPrompt.ActionText="Купить" buyPrompt.ObjectText=cfg.title.."  •  "..priceText
        buyPrompt.HoldDuration=1 buyPrompt.MaxActivationDistance=9 buyPrompt.RequiresLineOfSight=false buyPrompt.KeyboardKeyCode=Enum.KeyCode.F
        buyPrompt.UIOffset=Vector2.new(0,70)
        buyPrompt.Parent=door
    end
    -- The flat: 64 x 40 studs, 15 high. -Z is the glass wall over the street.
    local W,Dp,H=64,40,15
    local function at(x,y,z) return base*CFrame.new(x,y,z) end
    part(at(0,-.5,0),Vector3.new(W,1,Dp),cfg.floor or rgb(146,104,72),cfg.floorMat or M.WoodPlanks)
    part(at(0,H+.5,0),Vector3.new(W,1,Dp),rgb(238,234,228),M.Plaster,{noShadow=true})
    part(at(0,H/2,Dp/2+.5),Vector3.new(W,H,1),rgb(228,222,212),M.Plaster)
    part(at(-W/2-.5,H/2,0),Vector3.new(1,H,Dp),rgb(206,196,182),M.Plaster)
    if cfg.wing then
        -- Penthouse: the east wall opens onto a second wing with a pool, a bar and a glass terrace edge.
        part(at(W/2+.5,H/2,-Dp/2+6),Vector3.new(1,H,12),rgb(228,222,212),M.Plaster)
        part(at(W/2+.5,H/2,Dp/2-10),Vector3.new(1,H,20),rgb(228,222,212),M.Plaster)
        local X=W/2+24
        part(at(X,-.5,0),Vector3.new(48,1,Dp),rgb(220,218,214),M.Marble)
        part(at(X,H+.5,0),Vector3.new(48,1,Dp),rgb(238,234,228),M.Plaster,{noShadow=true})
        part(at(X,H/2,Dp/2+.5),Vector3.new(48,H,1),rgb(40,44,50),M.Slate)
        part(at(X+24.5,H/2,0),Vector3.new(1,H,Dp),rgb(190,214,230),M.Glass,{alpha=.75})
        part(at(X,H/2,-Dp/2-.4),Vector3.new(48,H-2.4,.25),rgb(190,214,230),M.Glass,{alpha=.78,noShadow=true})
        part(at(X,.6,-Dp/2-.4),Vector3.new(48,1.2,1),rgb(36,36,40),M.Metal)
        -- Pool: tiled basin with glowing water.
        part(at(X+4,.05,-4),Vector3.new(26,.1,16),rgb(210,220,226),M.CeramicTiles)
        local water=part(at(X+4,.12,-4),Vector3.new(24,.14,14),rgb(40,170,220),M.Glass,{alpha=.25,ghost=true,noShadow=true})
        local glow=Instance.new("SurfaceLight") glow.Face=Enum.NormalId.Top glow.Color=rgb(80,200,255) glow.Range=16 glow.Brightness=1.4 glow.Parent=water
        for _,z in ipairs({-11.5,3.5}) do part(at(X+4,.4,z),Vector3.new(26,.8,1),rgb(235,235,232),M.Marble) end
        for i=-1,1 do part(at(X-14,.9,-4+i*5),Vector3.new(5,.6,2.2),rgb(245,245,240),M.Fabric) end
        -- Bar with stools and a lit shelf of bottles.
        part(at(X+10,1.9,14),Vector3.new(16,3.8,3),rgb(30,30,34),M.Wood)
        part(at(X+10,3.9,14),Vector3.new(16.4,.3,3.4),rgb(20,20,22),M.Marble)
        local shelf=part(at(X+10,7,19.2),Vector3.new(14,4,1),rgb(40,30,24),M.Wood)
        local l=Instance.new("SurfaceLight") l.Face=Enum.NormalId.Front l.Color=rgb(255,170,90) l.Range=10 l.Brightness=1.2 l.Parent=shelf
        for i=0,10 do part(at(X+3.8+i*1.25,7.9,18.6),Vector3.new(.5,1.4,.5),({rgb(120,40,30),rgb(40,90,50),rgb(190,150,60),rgb(220,220,230)})[i%4+1],M.Glass,{ghost=true,shape=Enum.PartType.Cylinder}) end
        for i=-2,2 do
            part(at(X+10+i*3,1.4,11.5)*up,Vector3.new(2.8,.3,.3),rgb(40,40,44),M.Metal)
            part(at(X+10+i*3,2.9,11.5)*up,Vector3.new(.35,1.8,1.8),rgb(20,20,22),M.Leather,{shape=cyl})
        end
        for _,c in ipairs({{X-8,10},{X+20,-14}}) do
            local d=part(at(c[1],H-.05,c[2])*up,Vector3.new(.1,1.4,1.4),rgb(255,236,210),M.Neon,{shape=cyl,ghost=true,noShadow=true})
            lamp(d,26,.9)
        end
    else
        part(at(W/2+.5,H/2,0),Vector3.new(1,H,Dp),rgb(228,222,212),M.Plaster)
    end
    part(at(-W/2+.3,H/2,0),Vector3.new(.3,H-.4,Dp-.6),rgb(120,82,58),M.Wood) -- feature wall behind the TV
    -- Floor-to-ceiling glass with slim black mullions.
    part(at(0,.6,-Dp/2-.4),Vector3.new(W,1.2,1),rgb(36,36,40),M.Metal)
    part(at(0,H-.6,-Dp/2-.4),Vector3.new(W,1.2,1),rgb(36,36,40),M.Metal)
    part(at(0,H/2,-Dp/2-.4),Vector3.new(W,H-2.4,.25),rgb(190,214,230),M.Glass,{alpha=.78,noShadow=true})
    for x=-W/2,W/2,8 do part(at(x,H/2,-Dp/2-.4),Vector3.new(.45,H,.6),rgb(30,30,34),M.Metal) end
    -- Living room: rug, L-sofa with real seats facing the TV, coffee table, lamp, plants, bookshelf.
    part(at(-17,.06,-3),Vector3.new(20,.12,16),rgb(84,78,104),M.Carpet,{noShadow=true})
    local fabric=rgb(92,96,104)
    part(at(-11,1,-3),Vector3.new(5,2,17),fabric,M.Fabric)
    part(at(-8.7,3,-3),Vector3.new(1.6,4,17),fabric,M.Fabric)
    for _,z in ipairs({-11.8,5.8}) do part(at(-11,2.2,z),Vector3.new(5,2.4,1.4),fabric,M.Fabric) end
    for i,z in ipairs({-7.6,-3,1.6}) do
        local seat=part(at(-11.4,2.3,z)*CFrame.Angles(0,math.pi/2,0),Vector3.new(4.2,.7,4.4),rgb(104,108,118),M.Fabric,{class="Seat"})
        seat.Name="SofaSeat"..i
    end
    part(at(-8.5,4.6,-6),Vector3.new(.9,2,2.4),rgb(210,170,90),M.Fabric)
    part(at(-8.5,4.6,1),Vector3.new(.9,2,2.4),rgb(70,110,120),M.Fabric)
    part(at(-18,1.7,-3),Vector3.new(6,.35,9),rgb(58,40,30),M.Wood)
    for _,c in ipairs({{-20.6,-7},{-15.4,-7},{-20.6,1},{-15.4,1}}) do part(at(c[1],.8,c[2]),Vector3.new(.3,1.6,.3),rgb(30,30,32),M.Metal) end
    part(at(-17,2.1,-2),Vector3.new(1.4,.5,1),rgb(220,220,214),M.Marble)
    -- TV wall: low cabinet and a big screen running the city channel.
    part(at(-30.6,1.1,-3),Vector3.new(2.6,2.2,16),rgb(46,34,28),M.Wood)
    local tv=part(at(-31.2,7.6,-3),Vector3.new(.35,7.4,13),rgb(10,10,12),M.Glass)
    local screen=Instance.new("SurfaceGui") screen.Face=Enum.NormalId.Right screen.LightInfluence=0 screen.Brightness=2
    screen.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud screen.PixelsPerStud=40
    local bg=Instance.new("Frame") bg.Size=UDim2.fromScale(1,1) bg.BackgroundColor3=rgb(14,24,48) bg.BorderSizePixel=0 bg.Parent=screen
    local grad=Instance.new("UIGradient") grad.Color=ColorSequence.new(rgb(30,60,120),rgb(120,30,70)) grad.Rotation=25 grad.Parent=bg
    local head=Instance.new("TextLabel") head.Size=UDim2.fromScale(.9,.3) head.Position=UDim2.fromScale(.05,.12) head.BackgroundTransparency=1
    head.Text="NYD NEWS" head.TextScaled=true head.Font=Enum.Font.GothamBlack head.TextColor3=rgb(255,255,255) head.Parent=bg
    local ticker=Instance.new("TextLabel") ticker.Size=UDim2.fromScale(.9,.18) ticker.Position=UDim2.fromScale(.05,.62) ticker.BackgroundTransparency=1
    ticker.Text="ГОРОД НЕ СПИТ  •  ПОГОНЯ НА 5-Й АВЕНЮ  •  ПОГОДА: НОЧЬ, +4°" ticker.TextScaled=true ticker.Font=Enum.Font.GothamBold ticker.TextColor3=rgb(255,220,140) ticker.Parent=bg
    screen.Parent=tv
    local glow=Instance.new("SurfaceLight") glow.Face=Enum.NormalId.Right glow.Color=rgb(120,150,255) glow.Range=14 glow.Brightness=.8 glow.Parent=tv
    local pole=part(at(-11,4.5,11),Vector3.new(.25,9,.25),rgb(30,30,32),M.Metal)
    local shade=part(at(-11,9.2,11)*up,Vector3.new(2,2.4,2.4),rgb(240,226,200),M.Fabric,{shape=cyl})
    lamp(shade,22,1.2)
    for _,c in ipairs({{-29,-16},{-2,-16},{4,17.5}}) do
        part(at(c[1],1.3,c[2])*up,Vector3.new(2.6,2.6,2.6),rgb(200,196,188),M.Concrete,{shape=cyl})
        part(at(c[1],4.2,c[2]),Vector3.new(3.6,3.6,3.6),rgb(60,104,58),M.Grass,{shape=Enum.PartType.Ball})
        part(at(c[1],6.4,c[2]),Vector3.new(2.6,2.6,2.6),rgb(72,120,66),M.Grass,{shape=Enum.PartType.Ball})
    end
    part(at(-22,6,19.1),Vector3.new(12,12,1.6),rgb(70,50,38),M.Wood)
    local bookColors={rgb(150,40,40),rgb(40,70,130),rgb(210,170,80),rgb(40,110,80),rgb(220,220,210),rgb(90,60,110)}
    for row=0,3 do
        part(at(-22,1.4+row*2.9,18.5),Vector3.new(11.4,.2,.9),rgb(90,66,50),M.Wood)
        local x=-27.3
        local n=0
        while x<-17 do
            n+=1
            local w=.35+((row*7+n*3)%4)*.12
            local h=1.6+((row+n)%3)*.3
            part(at(x+w/2,1.5+row*2.9+h/2,18.4),Vector3.new(w,h,.8),bookColors[(row*5+n)%#bookColors+1],M.SmoothPlastic,{ghost=true})
            x+=w+.04
        end
    end
    -- Kitchen: back counter with marble top, upper cabinets, steel fridge, island with stools and pendants.
    part(at(18,1.7,18.3),Vector3.new(22,3.4,3),rgb(236,234,230),M.SmoothPlastic)
    part(at(18,3.55,18.2),Vector3.new(22.2,.3,3.3),rgb(232,230,226),M.Marble)
    part(at(18,10.5,19),Vector3.new(22,3.4,1.6),rgb(236,234,230),M.SmoothPlastic)
    part(at(18,6.5,19.9),Vector3.new(22,5.6,.1),rgb(210,214,218),M.CeramicTiles,{ghost=true})
    part(at(13,3.75,18.2),Vector3.new(3,.15,1.8),rgb(150,152,156),M.Metal,{ghost=true})
    part(at(31.4-2.2,4.4,17.8),Vector3.new(4.2,8.8,3.6),rgb(176,180,184),M.Metal)
    part(at(31.4-4.4,5,16),Vector3.new(.2,3,.25),rgb(90,92,96),M.Metal,{ghost=true})
    part(at(17,1.7,8),Vector3.new(12,3.4,4.2),rgb(48,52,58),M.Wood)
    part(at(17,3.55,8),Vector3.new(12.6,.3,4.8),rgb(232,230,226),M.Marble)
    for i=-1,1 do
        part(at(17+i*4,1.3,4.6)*up,Vector3.new(2.6,.3,.3),rgb(40,40,44),M.Metal)
        part(at(17+i*4,2.7,4.6)*up,Vector3.new(.35,1.8,1.8),rgb(160,110,70),M.Leather,{shape=cyl})
        local pendant=part(at(17+i*4,12,8),Vector3.new(1.2,1.2,1.2),rgb(255,214,160),M.Neon,{shape=Enum.PartType.Ball,ghost=true})
        part(at(17+i*4,13.8,8),Vector3.new(.08,3,.08),rgb(20,20,20),M.Metal,{ghost=true})
        lamp(pendant,16,.9)
    end
    -- Bedroom corner: bed with headboard, pillows and blanket, nightstands with lamps, a low partition.
    part(at(7,4,-12),Vector3.new(.6,8,16),rgb(200,190,176),M.Plaster)
    part(at(25,.8,-11),Vector3.new(12,1.6,9.4),rgb(70,52,40),M.Wood)
    part(at(25,2.2,-11),Vector3.new(11.6,1.2,9),rgb(240,238,234),M.Fabric)
    part(at(23,2.95,-11),Vector3.new(7.6,.35,9.3),rgb(34,48,82),M.Fabric)
    for _,z in ipairs({-13.2,-8.8}) do part(at(29.4,3.2,z),Vector3.new(1.6,.9,3.6),rgb(250,250,248),M.Fabric) end
    part(at(31.2,3.4,-11),Vector3.new(.8,5.4,10),rgb(56,44,40),M.Leather)
    for _,z in ipairs({-17.2,-4.8}) do
        part(at(29.8,1.1,z),Vector3.new(2.6,2.2,2.6),rgb(70,52,40),M.Wood)
        local l=part(at(29.8,3,z),Vector3.new(1.2,1.6,1.2),rgb(255,226,180),M.Neon,{alpha=.2,ghost=true})
        lamp(l,12,.8)
    end
    part(at(20,.07,-11),Vector3.new(16,.12,13),rgb(200,190,170),M.Carpet,{noShadow=true})
    -- Ceiling downlights.
    for _,c in ipairs({{-18,-3},{0,0},{17,8},{22,-11},{-22,12}}) do
        local d=part(at(c[1],H-.05,c[2])*up,Vector3.new(.1,1.4,1.4),rgb(255,236,210),M.Neon,{shape=cyl,ghost=true,noShadow=true})
        lamp(d,26,.9)
    end
    -- Entrance door inside (back wall) with the exit prompt.
    part(at(-4,5.2,19.95),Vector3.new(7,10.4,.4),rgb(30,30,34),M.Metal)
    local inner=part(at(-4,5,19.7),Vector3.new(6,10,.3),rgb(80,58,40),M.Wood)
    part(at(-1.9,4.8,19.5),Vector3.new(.2,1.4,.2),rgb(200,170,90),M.Metal,{ghost=true})
    part(at(-4,.07,16.5),Vector3.new(5,.12,3),rgb(60,50,44),M.Carpet,{noShadow=true})
    local leave=Instance.new("ProximityPrompt") leave.ActionText="Выйти на улицу" leave.ObjectText=cfg.title
    leave.HoldDuration=.25 leave.MaxActivationDistance=9 leave.RequiresLineOfSight=false leave.KeyboardKeyCode=Enum.KeyCode.E
    leave.Parent=inner
    local function note(p,text) footRemote:FireClient(p,"note",text) end
    local function move(p,cf)
        local root=rootOf(p)
        if not root or root.Anchored then return end
        root.AssemblyLinearVelocity=Vector3.zero
        root.CFrame=cf
    end
    outside.Triggered:Connect(function(p)
        if not p:GetAttribute("OnFoot") then return end
        local root=rootOf(p)
        if not root or (root.Position-door.Position).Magnitude>14 then return end
        if stars(p)>0 then note(p,"СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ") return end
        local pr=profile[p]
        if not pr then return end
        if not pr.owned[cfg.id] then note(p,"ПРОСМОТР  •  "..cfg.title.."  •  КУПИТЬ "..priceText.." — КНОПКА «КУПИТЬ» У ДВЕРИ") end
        p:SetAttribute("InApartment",cfg.id)
        move(p,at(-4,3.5,14))
    end)
    if buyPrompt then
        buyPrompt.Triggered:Connect(function(p)
            local root=rootOf(p)
            if not p:GetAttribute("OnFoot") or not root or (root.Position-door.Position).Magnitude>14 then return end
            local pr=profile[p]
            if not pr then return end
            if pr.owned[cfg.id] then note(p,cfg.title.."  •  УЖЕ ВАША") return end
            local result=Economy.buy(p,cfg.id)
            if result=="cash" then note(p,cfg.title.." СТОИТ "..priceText.."  •  НЕ ХВАТАЕТ ДЕНЕГ") return end
            if result==true then note(p,cfg.title.."  •  КУПЛЕНО  •  ДОБРО ПОЖАЛОВАТЬ ДОМОЙ") end
        end)
    end
    leave.Triggered:Connect(function(p)
        if p:GetAttribute("InApartment")~=cfg.id then return end
        p:SetAttribute("InApartment",false)
        move(p,doorCF*CFrame.new(0,3.5,-5))
    end)
    Apartment[cfg.id]=doorCF
end
-- Starter studio (everyone owns it), the loft, and a skyscraper penthouse with pool and bar.
do
    local M=Enum.Material
    local looks={
        concrete={Color3.fromRGB(150,146,140),M.Concrete},dark={Color3.fromRGB(70,48,36),M.Wood},
        oak={Color3.fromRGB(176,138,98),M.WoodPlanks},white={Color3.fromRGB(226,222,214),M.Marble}}
    for _,f in ipairs(R.flats) do
        local look=looks[f.look] or {}
        PRICES[f.id]=f.price
        local ok,err=pcall(buildFlat,{id=f.id,title=f.title,price=f.price,door=f.door,base=f.base,wing=f.wing,floor=look[1],floorMat=look[2]})
        if not ok then warn("[NYD] flat "..f.id..": "..tostring(err)) end
    end
end

-- ===== Daily bonus and paycheck (Claude R27) =====
local function daily(p)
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
        pr.MaxActivationDistance=7 pr.RequiresLineOfSight=false pr.Parent=p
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
        sign(stage(0,9,.2,18,2,.4,ink,M.Metal),Enum.NormalId.Front,"O R L E N   /   О Д Е Ж Д А",gold)
        local kiosk=stage(0,3.8,0,4.6,7.6,.6,rgb(53,61,73),M.Glass)
        sign(stage(0,4,-.37,4,1.3,.1,ink,M.Metal),Enum.NormalId.Front,"ПРИМЕРКА",gold)
        for _,q in ipairs({-1,1}) do
            stage(q*5.8,1,-.38,6.1,2,2,rgb(184,173,149),M.Marble)
            stage(q*5.8,7.7,-.6,6,.1,.25,gold,M.Neon,true)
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
        prompt(kiosk,"Купить или переодеться","ORLEN • Ателье").Triggered:Connect(function(p)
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
    local glow=Instance.new("PointLight") glow.Color=rgb(255,60,50) glow.Range=18 glow.Brightness=1.4 glow.Parent=neon
    for _,x in ipairs({-8,8}) do
        part(doorCF*CFrame.new(x,5,-.4),Vector3.new(5,6,.2),rgb(150,180,200),M.Glass,{alpha=.5,ghost=true})
        for k=-2,2 do part(doorCF*CFrame.new(x+k,5,-.6),Vector3.new(.15,6.2,.15),rgb(30,30,32),M.Metal,{ghost=true}) end
    end
    local ring=part(doorCF*CFrame.new(0,.08,-6)*CFrame.Angles(0,0,math.pi/2),Vector3.new(.15,6,6),rgb(255,80,70),M.Neon,{shape=Enum.PartType.Cylinder,alpha=.35,ghost=true})
    local bb=Instance.new("BillboardGui") bb.Size=UDim2.fromOffset(230,52) bb.StudsOffset=Vector3.new(0,6,0) bb.MaxDistance=260 bb.AlwaysOnTop=true
    local bt=Instance.new("TextLabel") bt.Size=UDim2.fromScale(1,1) bt.BackgroundColor3=rgb(26,12,12) bt.BackgroundTransparency=.2
    bt.TextColor3=rgb(255,120,100) bt.Font=Enum.Font.GothamBlack bt.TextScaled=true bt.Text="🔫  ОРУЖЕЙНЫЙ МАГАЗИН" bt.Parent=bb
    local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(0,12) corner.Parent=bt
    bb.Parent=ring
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
    cat.MaxActivationDistance=8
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

-- ===== ALDERMONT MOTORS: car dealership (Claude R41) =====
-- Street front with a glass facade at the foot of the Skyline tower (lot 147); inside, a bright showroom with every car you
-- can buy on turntables (the cars themselves are drawn by each client). Buy on the spot; owned cars drive out of
-- the front door straight onto the street.
do
    local M=Enum.Material
    local okM,Motors=pcall(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Motors")) end)
    local model=Instance.new("Model") model.Name="NYDShowroom" model.Parent=workspace
    local doorCF=CFrame.new(-9486,0,1127.4)
    local base=CFrame.new(-9522,60,1196) -- inside the Skyline tower (lot 147)
    local curb=Vector3.new(-9486,0,1104)
    local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
    local function part(cf,size,color,mat,o)
        local p=Instance.new("Part")
        p.Anchored=true p.CanTouch=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
        p.Size=size p.CFrame=cf p.Color=color p.Material=mat or M.SmoothPlastic
        if o then
            if o.shape then p.Shape=o.shape end
            if o.alpha then p.Transparency=o.alpha end
            if o.ghost then p.CanCollide=false p.CanQuery=false end
            if o.refl then p.Reflectance=o.refl end
        end
        p.Parent=model
        return p
    end
    local function at(x,y,z) return base*CFrame.new(x,y,z) end
    local function sign(p,face,text,color,font)
        local g=Instance.new("SurfaceGui") g.Face=face g.LightInfluence=0 g.Brightness=2 g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=40
        local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.TextScaled=true
        t.Font=font or Enum.Font.GothamBlack t.Text=text t.TextColor3=color t.Parent=g
        g.Parent=p
        return t
    end
    local function prompt(p,action,object,dist)
        local pr=Instance.new("ProximityPrompt") pr.ActionText=action pr.ObjectText=object pr.HoldDuration=.35
        pr.MaxActivationDistance=dist or 8 pr.RequiresLineOfSight=false pr.Parent=p
        return pr
    end
    local function note(p,text) footRemote:FireClient(p,"note",text) end
    local function move(p,cf) local root=rootOf(p) if root and not root.Anchored then root.AssemblyLinearVelocity=Vector3.zero root.CFrame=cf end end
    -- Street front: tall glass, brushed steel frame, white light box and a warm neon script.
    local steel,ink,warm=rgb(176,182,190),rgb(18,20,26),rgb(255,214,150)
    part(doorCF*CFrame.new(0,8,-.2),Vector3.new(40,16,.5),rgb(150,190,215),M.Glass,{alpha=.35,refl=.25})
    for _,x in ipairs({-20,-10,0,10,20}) do part(doorCF*CFrame.new(x,8,-.5),Vector3.new(.6,16,.6),steel,M.Metal) end
    part(doorCF*CFrame.new(0,16.3,-.5),Vector3.new(41,.8,.8),steel,M.Metal)
    part(doorCF*CFrame.new(0,.15,-.5),Vector3.new(41,.3,.8),steel,M.Metal)
    local box=part(doorCF*CFrame.new(0,19,-.6),Vector3.new(30,4,.6),ink,M.Metal)
    sign(box,Enum.NormalId.Front,"ALDERMONT  MOTORS",rgb(255,255,255))
    local script=part(doorCF*CFrame.new(0,13.6,-.9),Vector3.new(16,2.2,.2),ink,M.Metal,{ghost=true,alpha=1})
    sign(script,Enum.NormalId.Front,"А В Т О С А Л О Н",warm,Enum.Font.GothamBold)
    local glow=Instance.new("PointLight") glow.Color=warm glow.Range=26 glow.Brightness=1.6 glow.Parent=box
    local door=part(doorCF*CFrame.new(11,5,-.7),Vector3.new(7,10,.3),rgb(120,150,170),M.Glass,{alpha=.25})
    local ring=part(doorCF*CFrame.new(11,.2,-5)*CFrame.Angles(0,0,math.pi/2),Vector3.new(.15,6,6),warm,M.Neon,{shape=Enum.PartType.Cylinder,alpha=.35,ghost=true})
    local bb=Instance.new("BillboardGui") bb.Size=UDim2.fromOffset(230,52) bb.StudsOffset=Vector3.new(0,6,0) bb.MaxDistance=280 bb.AlwaysOnTop=true
    local bt=Instance.new("TextLabel") bt.Size=UDim2.fromScale(1,1) bt.BackgroundColor3=rgb(20,22,30) bt.BackgroundTransparency=.15
    bt.TextColor3=warm bt.Font=Enum.Font.GothamBlack bt.TextScaled=true bt.Text="🚗  АВТОСАЛОН" bt.Parent=bb
    local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(0,12) corner.Parent=bt
    bb.Parent=ring
    local enter=prompt(door,"Войти","ALDERMONT MOTORS  •  автосалон",9)
    -- Showroom 96 x 60, 17 high: white marble floor, light walls, glass ceiling panels, six turntables.
    local W,D,H=96,60,17
    part(at(0,-.5,0),Vector3.new(W,1,D),rgb(232,232,228),M.Marble,{refl=.08})
    part(at(0,H+.5,0),Vector3.new(W,1,D),rgb(245,245,245),M.SmoothPlastic)
    part(at(0,H/2,D/2+.5),Vector3.new(W,H,1),rgb(214,216,220),M.SmoothPlastic)
    part(at(0,H/2,-D/2-.5),Vector3.new(W,H,1),rgb(40,44,52),M.Glass,{alpha=.1,refl=.3})
    part(at(-W/2-.5,H/2,0),Vector3.new(1,H,D),rgb(226,228,232),M.SmoothPlastic)
    part(at(W/2+.5,H/2,0),Vector3.new(1,H,D),rgb(226,228,232),M.SmoothPlastic)
    local wall=part(at(0,11,D/2-.1),Vector3.new(60,4,.2),ink,M.Metal,{ghost=true})
    sign(wall,Enum.NormalId.Back,"ALDERMONT MOTORS  •  NEW YORK",rgb(30,32,38))
    for _,x in ipairs({-34,-12,12,34}) do
        local strip=part(at(x,H-.15,0),Vector3.new(2,.25,D-8),rgb(255,252,240),M.Neon,{ghost=true})
        local l=Instance.new("SurfaceLight") l.Face=Enum.NormalId.Bottom l.Range=24 l.Brightness=2.2 l.Color=rgb(255,250,236) l.Parent=strip
    end
    local inner=part(at(0,3.5,-D/2+2),Vector3.new(8,7,.4),rgb(90,100,110),M.Glass,{alpha=.6})
    local leave=prompt(inner,"Выйти на улицу","ALDERMONT MOTORS")
    -- Turntables with price boards. Motors order: owned or not, every car sold here.
    local stands={{-30,-8},{0,-8},{30,-8},{-30,16},{0,16},{30,16}}
    local list={}
    if okM and Motors then for i,s in ipairs(Motors) do if not s.hidden then list[#list+1]=i end end end
    for k,i in ipairs(list) do
        local pos=stands[k]
        if not pos then break end
        local s=Motors[i]
        local plinth=part(at(pos[1],.35,pos[2])*CFrame.Angles(0,0,math.pi/2),Vector3.new(.7,22,22),rgb(242,242,244),M.Marble,{shape=Enum.PartType.Cylinder,refl=.1})
        plinth:SetAttribute("ShowCar",i)
        local rim=part(at(pos[1],.12,pos[2])*CFrame.Angles(0,0,math.pi/2),Vector3.new(.25,23.2,23.2),rgb(255,214,150),M.Neon,{shape=Enum.PartType.Cylinder,ghost=true})
        local board=part(at(pos[1],2.2,pos[2]-12.6)*CFrame.Angles(-.35,0,0),Vector3.new(8,3,.3),ink,M.Metal)
        local price=s.price and s.price>0 and ("$"..tostring(s.price):reverse():gsub("(%d%d%d)","%1 "):reverse():gsub("^ ","")) or "БЕСПЛАТНО"
        sign(board,Enum.NormalId.Front,(s.title or s.name).." "..(s.series or "").."\n"..price,rgb(255,255,255),Enum.Font.GothamBold)
        local pr=prompt(board,"Купить или выехать",(s.title or s.name).." "..(s.series or ""),10)
        pr.Triggered:Connect(function(p)
            if not p:GetAttribute("Showroom") then return end
            local r=rootOf(p)
            if not r or (r.Position-board.Position).Magnitude>14 then return end
            local pr2=profile[p]
            if not pr2 then return end
            local owned=(PRICES[s.id] or 0)==0 or pr2.owned[s.id]
            if not owned then
                local res=Economy.buy(p,s.id)
                if res==true then note(p,"КУПЛЕНО: "..(s.title or s.name).." "..(s.series or "").."  •  ещё раз — выехать")
                elseif res=="cash" then note(p,"НЕ ХВАТАЕТ ДЕНЕГ: нужно "..price)
                else note(p,"ПОКУПКА НЕ УДАЛАСЬ") end
                return
            end
            p:SetAttribute("InStore",false) p:SetAttribute("Showroom",false)
            move(p,CFrame.new(curb+Vector3.new(-4,3.5,6)))
            footRemote:FireClient(p,"takecar",i,curb)
        end)
    end
    enter.Triggered:Connect(function(p)
        if not p:GetAttribute("OnFoot") then return end
        local root=rootOf(p)
        if not root or (root.Position-door.Position).Magnitude>14 then return end
        if stars(p)>0 then note(p,"С РОЗЫСКОМ НЕ ОБСЛУЖИВАЕМ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ") return end
        local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        if human then human:UnequipTools() end
        p:SetAttribute("InStore",true) p:SetAttribute("Showroom",true)
        move(p,at(0,3.5,-D/2+6)*CFrame.Angles(0,math.pi,0))
    end)
    leave.Triggered:Connect(function(p)
        if not p:GetAttribute("Showroom") then return end
        p:SetAttribute("InStore",false) p:SetAttribute("Showroom",false)
        move(p,doorCF*CFrame.new(11,3.5,-5))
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
            local sign=Instance.new("SurfaceGui") sign.Face=Enum.NormalId.Front sign.LightInfluence=0
            local t=Instance.new("TextLabel") t.Size=UDim2.new(1,0,.22,0) t.BackgroundColor3=Color3.fromRGB(30,120,70) t.TextScaled=true
            t.Font=Enum.Font.GothamBold t.TextColor3=Color3.new(1,1,1) t.Text="НА КРЫШУ" t.Parent=sign sign.Parent=door
            local up=Instance.new("ProximityPrompt") up.ActionText="Подняться на крышу" up.ObjectText="Служебная лестница"
            up.HoldDuration=.4 up.MaxActivationDistance=8 up.RequiresLineOfSight=false up.Parent=door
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
            down.HoldDuration=.3 down.MaxActivationDistance=8 down.RequiresLineOfSight=false down.Parent=exit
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

HOOK({giveWeapon=giveWeapon,profile=profile,WEAPONS=WEAPONS})
end,function(e) return debug.traceback(tostring(e),2) end) end
print("SERVER",serverOK,serverErr and tostring(serverErr):sub(1,500),string.format("%.1fs",os.clock()-T0))
phase="midtownservice"
local mOK,mErr
do local game,script=ServerGame,REAL:GetService("ServerScriptService").Apex.MidtownService
mOK,mErr=xpcall(function()
-- Isolated server entrypoint. Economy, drivers and car loading are owned by Server.
local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
-- Navigation surfaces for server Humanoids. The decorative city is client-side.
for i=-1,1 do for j=0,3 do
    local floor=Instance.new("Part")
    floor.Name="PatrolGround" floor.Anchored=true floor.Transparency=1 floor.CanTouch=false
    floor.Size=Vector3.new(1960,1,1522.5)
    floor.Position=Vector3.new(-9400+i*1960,-.55,-808.75+j*1522.5)
    floor.Parent=workspace
end end
local R=require(store.Region)
R.quay(function(kind,x,z,w,d)
    local deck=kind=="Deck"
    local hit=Instance.new("Part")
    hit.Name=deck and "PatrolGround" or "PatrolCover"
    hit.Transparency=1 hit.Anchored=true hit.CanTouch=false
    hit.Size=Vector3.new(w,deck and 1 or 4,d)
    hit.Position=Vector3.new(x,deck and -.49 or 1.94,z)
    hit.Parent=workspace
end)
-- R49: one wall per building of the drawn city, for people on foot, bullets, the shooter camera and police sight lines.
-- R.walls comes from the built city itself (tools/blocks.py), so every house is solid, not only the avenue lots.
-- Walk-in shops keep their shell, and rooms inside a tower (R.hollows: flats, stores) stay open.
local function cover(cf,w,h,d)
    local p=Instance.new("Part")
    p.Name="PatrolCover" p.Size=Vector3.new(w,h,d)
    p.Transparency=1 p.Anchored=true p.CanTouch=false p.CastShadow=false
    p.CFrame=cf*CFrame.new(0,h/2,0)
    p.Parent=workspace
end
local walls=0
for _,b in ipairs(R.walls) do
    local x,z,w,d,y0,y1=R.origin+b[1],b[2],b[3],b[4],b[5],b[6]
    local pieces={{y0,y1}}
    for _,o in ipairs(R.hollows) do
        if x-w/2<o[4] and x+w/2>o[1] and z-d/2<o[6] and z+d/2>o[3] then
            local cut={}
            for _,p in ipairs(pieces) do
                if p[2]<=o[2] or p[1]>=o[5] then cut[#cut+1]=p
                else
                    if o[2]-p[1]>2 then cut[#cut+1]={p[1],o[2]} end
                    if p[2]-o[5]>2 then cut[#cut+1]={o[5],p[2]} end
                end
            end
            pieces=cut
        end
    end
    for _,p in ipairs(pieces) do
        -- parts are limited to 2048 studs, towers are not that tall
        cover(CFrame.new(x,p[1],z),w,p[2]-p[1],d) walls+=1
    end
end
local NY=require(store.Midtown)
for i,lot in ipairs(NY.patrolLots) do
    if R.byLot[i] and i~=R.bank.lot then
        local x,z,angle,w,d,h=table.unpack(lot)
        local f=CFrame.new(R.origin+x,0,z)*CFrame.Angles(0,angle*math.pi/2,0)
        cover(f*CFrame.new(0,0,35+(d-35)/2),w,h,d-35)
        for _,side in ipairs({1,-1}) do cover(f*CFrame.new(side*(w+48)/4,0,17.5),(w-48)/2,20,35) end
    end
end
print("[NYD] building walls",walls)

task.spawn(function() require(store:WaitForChild("Peds")).prepare() end)
task.spawn(function() require(script.Parent:WaitForChild("Cops")).start(store) end)
require(script.Parent:WaitForChild("Teller")).start(store)

end,function(e) return debug.traceback(tostring(e),2) end) end
print("MIDTOWN SERVICE",mOK,mErr and tostring(mErr):sub(1,400))
local waited=0 repeat task.wait(.5) waited+=.5 local s=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") until (s and #s:GetChildren()>=14) or waited>40
print("assets after",waited)
-- ===================================================================== stand-in player
phase="player"
local Players=REAL:GetService("Players")
local bag=Instance.new("Folder") bag.Name="FakePlayer"
local pg=Instance.new("Folder") pg.Name="PlayerGui" pg.Parent=bag
local ps=Instance.new("Folder") ps.Name="PlayerScripts" ps.Parent=bag
local bp=Instance.new("Folder") bp.Name="Backpack" bp.Parent=bag
bag.Parent=workspace
local over={UserId=3555868066,Name="Autoplay",DisplayName="Autoplay",CharacterAdded=signal(),CharacterRemoving=signal(),
  CameraMode=Enum.CameraMode.Classic,CameraMaxZoomDistance=26,CameraMinZoomDistance=6,Character=false,Parent=Players}
over.WaitForChild=function(_,n,t) return bag:FindFirstChild(n) or (t and bag:WaitForChild(n,math.min(t,.2))) end
over.IsA=function(_,c) return c=="Player" or c=="Instance" end
over.LoadCharacter=function() end over.Kick=function() end over.GetRankInGroup=function() return 0 end
local me=proxy(bag,over)
do
  local ok,m=pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15) end)
  if ok and m then m.Name="Autoplay" m.Parent=workspace over.Character=m m:PivotTo(CFrame.new(-10040,6,1140))
  else print("no character",m) over.Character=nil end
end
local remotes={}
local function remote(name)
  if not remotes[name] then
    remotes[name]={Name=name,OnClientEvent=signal(),sent={},FireServer=function(self,op,...) self.sent[tostring(op)]=(self.sent[tostring(op)] or 0)+1 if op=="err" then note("CLIENT ERR "..tostring((...))) end end,
      InvokeServer=function(self,op) self.sent[tostring(op)]=(self.sent[tostring(op)] or 0)+1 return nil end,IsA=function(_,c) return c=="RemoteEvent" or c=="RemoteFunction" or c=="Instance" end}
  end
  return remotes[name]
end
local realRoot=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")
local function pick(_,n) local r=realRoot:FindFirstChild(n) if not r or r:IsA("RemoteEvent") or r:IsA("RemoteFunction") or r:IsA("UnreliableRemoteEvent") then return remote(n) end return r end
local rootMock=proxy(realRoot,{WaitForChild=pick,FindFirstChild=pick})
local RSMock=proxy(REAL:GetService("ReplicatedStorage"),{WaitForChild=function(_,n,t) if n=="Apex" then return rootMock end return REAL:GetService("ReplicatedStorage"):WaitForChild(n,t or 30) end,
  FindFirstChild=function(_,n) if n=="Apex" then return rootMock end return REAL:GetService("ReplicatedStorage"):FindFirstChild(n) end})
local keys={}
local Input={InputBegan=signal(),InputEnded=signal(),InputChanged=signal(),WindowFocusReleased=signal(),WindowFocused=signal(),TouchStarted=signal(),TouchMoved=signal(),TouchEnded=signal(),
  TouchEnabled=true,KeyboardEnabled=true,GamepadEnabled=false,MouseEnabled=true,MouseBehavior=Enum.MouseBehavior.Default,MouseIconEnabled=true,LastInputTypeChanged=signal(),
  IsKeyDown=function(_,k) return keys[k]==true end,GetMouseLocation=function() return Vector2.new(400,300) end,GetFocusedTextBox=function() return nil end,GetLastInputType=function() return Enum.UserInputType.Touch end}
local bound
local Run=proxy(REAL:GetService("RunService"),{BindToRenderStep=function(_,_,_,f) bound=f end,UnbindFromRenderStep=function() end,RenderStepped=signal(),PreRender=signal(),IsClient=function() return true end,IsServer=function() return false end,IsStudio=function() return false end})
local quiet=setmetatable({},{__index=function() return function() end end})
local PlayersMock=proxy(Players,{LocalPlayer=me,GetPlayers=function() return {} end})
local ClientGame=proxy(REAL,{GetService=function(_,n)
  if n=="Players" then return PlayersMock elseif n=="UserInputService" then return Input elseif n=="RunService" then return Run elseif n=="ReplicatedStorage" then return RSMock
  elseif n=="StarterGui" or n=="ContextActionService" or n=="GuiService" or n=="ContentProvider" or n=="HapticService" then return quiet
  elseif n=="ScriptContext" then return {Error=signal()} end
  return REAL:GetService(n) end})
if not workspace.CurrentCamera then local c=Instance.new("Camera") c.Parent=workspace pcall(function() workspace.CurrentCamera=c end) end
print(string.format("player ready %.1fs camera %s viewport %s",os.clock()-T0,tostring(workspace.CurrentCamera),workspace.CurrentCamera and tostring(workspace.CurrentCamera.ViewportSize) or "-"))
phase="client"
local clientOK,clientErr
do local game,script=ClientGame,REAL:GetService("StarterPlayer").StarterPlayerScripts.Client
clientOK,clientErr=xpcall(function()
-- NEW YORK DRIVE  |  Manhattan
local Players=game:GetService("Players")
local player=Players.LocalPlayer
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local lighting=game:GetService("Lighting")
local root=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
local function module(name) return require(root:WaitForChild(name)) end
local G=module("Geometry")
local Shell=module("Shell")
G.auto=input.TouchEnabled and 2 or 3
G.quality=G.auto
G.effects,G.shake,G.distance,G.density,G.range=true,true,2,3,3
G.automatic=true
local channel=root:WaitForChild("Drivers")
-- Report script errors to the server's error log (R45); a few per session, duplicates once.
do
    local sent,count={},0
    game:GetService("ScriptContext").Error:Connect(function(message,trace)
        local key=tostring(message):sub(1,160)
        if sent[key] or count>=20 then return end
        sent[key]=true count+=1
        pcall(function() channel:FireServer("err",tostring(message):sub(1,300).." | "..tostring(trace or ""):sub(1,200)) end)
    end)
end
local function save()
    local code=(G.automatic and 0 or G.quality)*100000+(G.effects and 10000 or 0)+(G.shake and 1000 or 0)+G.distance*100+G.density*10+G.range
    channel:FireServer("prefs",code)
    G.changed=true
end
local function readSettings()
    if G.changed then return end
    local n=player:GetAttribute("NYD_Video")
    if type(n)~="number" then return end
    local function digit(power)return math.floor(n/power)%10 end
    G.effects,G.shake=digit(10000)==1,digit(1000)==1
    G.distance,G.density,G.range=digit(100),digit(10),digit(1)
    G.automatic=digit(100000)==0
    G.quality=G.automatic and G.auto or digit(100000)
end
pcall(readSettings)
local R=module("Region")
local D=module("Dynamics")
local Motors=module("Motors")
G.motors=Motors
local Cars=module("Coachwork")
local UI=module("Display")
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos,abs,min,max=math.pi,math.sin,math.cos,math.abs,math.min,math.max
local clamp=math.clamp
local palette={0xEF590E,0x1265E0,0x097565,0xF2B30C,0xD41F42,0xDBE4E6,0x343B4B,0x9E59D9}
local camera=workspace.CurrentCamera
while not camera do task.wait() camera=workspace.CurrentCamera end
local function takeCamera()
    camera=workspace.CurrentCamera or camera
    camera.CameraType=Enum.CameraType.Scriptable
end
takeCamera()
local ready=false
local command
local ui=UI.create(G,player,input,R,palette,function(k) if ready then command(k) end end)
ui:layout(camera.ViewportSize.X,camera.ViewportSize.Y)
ui:progress(.02)
task.spawn(function()
    local mod=player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule",12)
    if mod and (player:GetAttribute("ShopVisit") or 0)==0 then pcall(function()require(mod):GetControls():Disable() end) end
end)
pcall(function()
    game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)
    game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false)
end)
task.wait()
local function effect(class)
    local f=Instance.new(class)
    f.Parent=lighting
    return f
end
local air=effect("Atmosphere")
local grade=effect("ColorCorrectionEffect")
local glow=effect("BloomEffect")
local rays=effect("SunRaysEffect")
local blur=effect("DepthOfFieldEffect")
glow.Intensity=.084
glow.Threshold=1.28
glow.Size=27
rays.Spread=.86
grade.Contrast=.039
grade.Saturation=.039
blur.FarIntensity=.245
blur.NearIntensity=.047
blur.InFocusRadius=16
blur.FocusDistance=28
local clouds
pcall(function()
    clouds=Instance.new("Clouds")
    clouds.Color=G.color(0xF5F1EC)
    clouds.Parent=workspace.Terrain
end)
local exposures={.092,.043,.19,.102,.069,.17}
local shafts={.062,.026,.008,.057,0,0}
exposures[7]=.12 shafts[7]=.018
exposures[8]=.32 shafts[8]=0
-- Wet asphalt for the neon night: low roughness puddles catch the street lights (Future lighting).
pcall(function()
    local service=game:GetService("MaterialService")
    local wet=service:FindFirstChild("NYDWetAsphalt") or Instance.new("MaterialVariant")
    wet.Name="NYDWetAsphalt"
    wet.BaseMaterial=Enum.Material.Asphalt
    wet.ColorMap="rbxassetid://100415570896626"
    wet.NormalMap="rbxassetid://115040780840020"
    wet.RoughnessMap="rbxassetid://77744021674985"
    wet.StudsPerTile=26
    wet.Parent=service
    G.wetVariant="NYDWetAsphalt"
end)
-- Car materials (PBR): glossy metallic paint with orange-peel, mirror chrome, brushed rims, matte rubber and trim.
-- Grey-scale colour map, so each part's Color tints it; Future lighting gives real reflections and highlights.
pcall(function()
    local service=game:GetService("MaterialService")
    local function variant(name,base,metal,rough,normal,tile,color)
        local m=service:FindFirstChild(name) or Instance.new("MaterialVariant")
        m.Name=name m.BaseMaterial=base
        m.ColorMap="rbxassetid://"..(color or "101301020284410")
        m.MetalnessMap="rbxassetid://"..metal
        m.RoughnessMap="rbxassetid://"..rough
        if normal then m.NormalMap="rbxassetid://"..normal end
        m.StudsPerTile=tile or 6
        m.Parent=service
    end
    -- R45: clear-coat paint (roughness ~.06, metalness ~.35: sharp sky reflections tinted by the paint, faint orange
    -- peel) and mirror chrome; the part Color still tints the white colour map
    -- R48: no orange-peel normal map any more: at 9 studs a tile its bumps were car-sized and made bodies look crumpled
    variant("NYDCarPaint",Enum.Material.SmoothPlastic,"132543563656133","108296575424769",nil,9,"128020600085051")
    variant("NYDChrome",Enum.Material.Metal,"107173142512235","108399650201479",nil,4,"128020600085051")
    variant("NYDRim",Enum.Material.Metal,"138400475564825","111640676580498",nil,3)
    variant("NYDRubber",Enum.Material.Plastic,"103262397903255","107423412335670","108826833970268",1.5)
    variant("NYDTrim",Enum.Material.Plastic,"103262397903255","127134730127991",nil,3)
    G.carVariants=true
end)
local daylight={glow=.14,threshold=1.15,size=28,contrast=.11,saturation=.16}
local function neon()
    local c=G.color
    lighting.GlobalShadows=true
    lighting.ShadowSoftness=.2
    lighting.GeographicLatitude=35
    lighting.ClockTime=20.85
    lighting.Brightness=.75
    lighting.Ambient=c(0x2B2542)
    lighting.OutdoorAmbient=c(0x3D4170)
    lighting.ExposureCompensation=exposures[8]
    lighting.EnvironmentDiffuseScale=.55
    lighting.EnvironmentSpecularScale=1
    lighting.ColorShift_Top=c(0x5B6FB8)
    lighting.ColorShift_Bottom=c(0x3A1F4A)
    grade.TintColor=c(0xE9E0FF)
    grade.Contrast=.16
    grade.Saturation=.22
    grade.Brightness=.02
    air.Color=c(0x6B5BA6)
    air.Decay=c(0x2A2352)
    air.Density=.34*(1.21-.07*(G.range or 3))
    air.Glare=0
    air.Haze=1.7
    air.Offset=.04
    rays.Intensity=0
    glow.Intensity=.55
    glow.Threshold=.9
    glow.Size=30
    if clouds then clouds.Cover=.5 clouds.Density=.55 clouds.Color=c(0x4A4470) end
end
local function sky(mode)
    local c=G.color
    G.mode=mode
    G.lightsOn=mode==8 or mode==3 or mode==6 or mode==7
    if G.night then G.night.set(mode==8) end
    if mode==8 then neon() return end
    glow.Intensity=daylight.glow glow.Threshold=daylight.threshold glow.Size=daylight.size
    grade.Contrast=daylight.contrast grade.Saturation=daylight.saturation grade.Brightness=0
    lighting.ColorShift_Bottom=c(0x000000)
    if clouds then clouds.Color=c(0xF5F1EC) end
    local dusk=mode==7
    if dusk then mode=1 end
    lighting.GlobalShadows=true
    lighting.ShadowSoftness=.37
    lighting.GeographicLatitude=35
    lighting.ClockTime=({17.62,13.4,21.2,7.23,11,18.48})[mode]
    if dusk then lighting.ClockTime=18.23 grade.TintColor=c(0xD5DFFB) end
    lighting.Brightness=({2.72,3.05,1.49,2.4,1.66,1.42})[mode]
    lighting.Ambient=c(({0x63687B,0x758191,0x555C73,0x727582,0x818994,0x515875})[mode])
    lighting.OutdoorAmbient=c(({0x9E9DA1,0xB1BDCA,0x8791A9,0xA8A9AE,0xB2B7C0,0x828CA2})[mode])
    lighting.ExposureCompensation=exposures[mode]
    lighting.EnvironmentDiffuseScale=.76
    lighting.EnvironmentSpecularScale=1
    lighting.ColorShift_Top=c(({0xE49F71,0xFDECD5,0x36416B,0xF9D0A8,0xB7C4D0,0x817987})[mode])
    grade.TintColor=c(({0xFFEEDC,0xFBFDFF,0xCBD9FF,0xFFF2E4,0xEDF3FD,0xC6D9EF})[mode])
    air.Color=c(({0xF0C1AB,0xD1E6FF,0x7787C2,0xF5DDCB,0xC7D0DB,0x919CAF})[mode])
    air.Decay=c(({0x676E91,0x8AA4C8,0x43518A,0x9898AA,0x91969C,0x555F71})[mode])
    air.Density=({.225,.199,.26,.24,.28,.31})[mode]
    if dusk then grade.TintColor=c(0xDBDDFB) air.Color=c(0xBEB0CE) lighting.Brightness=1.81 end
    air.Glare=shafts[mode]*5
    air.Haze=mode==6 and 1.48 or .82
    air.Offset=.09
    rays.Intensity=shafts[mode]
    if clouds then clouds.Cover=({.28,.19,.32,.38,.9,.95})[mode] clouds.Density=mode>4 and .89 or .44 end
end
-- R48: no time switch any more. One shared clock per server, as in SA-MP: one game hour per real minute (a day is
-- 24 minutes). A server starts in the morning; every client blends the tuned looks continuously by the hour, and
-- ClockTime follows the hour, so the sun and the shadows really move.
local function capture(mode,hour)
    sky(mode)
    local t={hour=hour,mode=mode,clock=hour}
    for _,k in ipairs({"Brightness","Ambient","OutdoorAmbient","ColorShift_Top","ColorShift_Bottom","EnvironmentDiffuseScale","ShadowSoftness"}) do t[k]=lighting[k] end
    t.exposure=lighting.ExposureCompensation
    t.gTint,t.gCon,t.gSat,t.gBri=grade.TintColor,grade.Contrast,grade.Saturation,grade.Brightness
    t.aCol,t.aDec,t.aDen,t.aGla,t.aHaz,t.aOff=air.Color,air.Decay,air.Density,air.Glare,air.Haze,air.Offset
    t.bInt,t.bThr,t.bSize=glow.Intensity,glow.Threshold,glow.Size
    t.rays=rays.Intensity
    if clouds then t.cCov,t.cDen,t.cCol=clouds.Cover,clouds.Density,clouds.Color end
    return t
end
local KEYS={}
do
    local function key(mode,hour,tweak)
        local t=capture(mode,hour)
        if tweak then tweak(t) end
        KEYS[#KEYS+1]=t
    end
    local c=G.color
    key(8,0)
    key(8,4.6)
    key(3,5.55,function(t) t.ColorShift_Top=c(0x6A5C8E) t.aCol=c(0x8E86C2) t.exposure=.22 end) -- blue hour before dawn
    key(4,6.55,function(t) t.rays=.11 t.aGla=.55 t.bInt=.24 t.bThr=1.02 t.ColorShift_Top=c(0xFFB48A) end) -- sunrise
    key(4,8.3,function(t) t.rays=.07 t.bInt=.18 end)
    key(2,12.6)
    key(2,15.4,function(t) t.rays=.035 end)
    key(1,17.35,function(t) t.rays=.12 t.aGla=.62 t.bInt=.26 t.bThr=1 end) -- golden hour
    key(7,18.35,function(t) t.bInt=.3 t.rays=.05 end) -- dusk, the lamps come on
    key(3,19.25,function(t) t.ColorShift_Top=c(0x4C4F8F) t.bInt=.42 t.bThr=.95 end) -- blue hour
    key(8,20.2)
    key(8,24)
end
local adaptation=0
local day={hour=7,exposure=KEYS[1].exposure,rays=0,mode=0,lights=nil,neon=nil}
local function epoch()
    local e=workspace:GetAttribute("DayEpoch")
    if type(e)~="number" then
        e=day.localEpoch or workspace:GetServerTimeNow()-6.4*60
        day.localEpoch=e
    end
    return e
end
local function mixv(a,b,f)
    if typeof(a)=="Color3" then return a:Lerp(b,f) end
    return a+(b-a)*f
end
local function applyDay(force)
    local hour=((workspace:GetServerTimeNow()-epoch())/60)%24
    day.hour=hour
    local a,b=KEYS[1],KEYS[2]
    for i=1,#KEYS-1 do
        if hour>=KEYS[i].hour and hour<KEYS[i+1].hour then a,b=KEYS[i],KEYS[i+1] break end
    end
    local f=(hour-a.hour)/math.max(.001,b.hour-a.hour)
    f=f*f*(3-2*f)
    local function v(k) return mixv(a[k],b[k],f) end
    lighting.ClockTime=hour
    for _,k in ipairs({"Brightness","Ambient","OutdoorAmbient","ColorShift_Top","ColorShift_Bottom","EnvironmentDiffuseScale","ShadowSoftness"}) do lighting[k]=v(k) end
    day.exposure=v("exposure") day.rays=v("rays")
    lighting.ExposureCompensation=day.exposure+.33*adaptation
    grade.TintColor=v("gTint") grade.Contrast=v("gCon") grade.Saturation=v("gSat") grade.Brightness=v("gBri")
    air.Color=v("aCol") air.Decay=v("aDec") air.Density=v("aDen") air.Glare=v("aGla") air.Haze=v("aHaz") air.Offset=v("aOff")
    glow.Intensity=v("bInt") glow.Threshold=v("bThr") glow.Size=v("bSize")
    rays.Intensity=day.rays*(1-adaptation)
    if clouds and a.cCov then clouds.Cover=v("cCov") clouds.Density=v("cDen") clouds.Color=v("cCol") end
    -- Lamps, neon windows and the wet neon streets switch with the light, not with a button.
    local lamps=hour>=18.55 or hour<6.15
    local neon=hour>=19.55 or hour<5.35
    local mode=neon and 8 or (hour>=18.2 and 7) or (hour<6.15 and 3) or (hour<10 and 4) or (hour<16.6 and 2) or 1
    if force or lamps~=day.lights then day.lights=lamps G.lightsOn=lamps end
    if force or neon~=day.neon then day.neon=neon if G.night then G.night.set(neon) end end
    if force or mode~=day.mode then day.mode=mode G.mode=mode end
end
G.dayClock=function()
    local h=day.hour
    local name=(h>=5.35 and h<10.5) and "УТРО" or (h>=10.5 and h<16.6) and "ДЕНЬ" or (h>=16.6 and h<20.2) and "ВЕЧЕР" or "НОЧЬ"
    return string.format("%s  %02d:%02d",name,math.floor(h),math.floor(h%1*60))
end
applyDay(true)
task.spawn(function()
    local tick=0
    while true do
        task.wait(.1)
        local ok,err=pcall(applyDay)
        if not ok then warn("day cycle: "..tostring(err)) task.wait(5) end
        tick=tick+1
        if tick%10==0 then
            pcall(function()
                local text=G.dayClock()
                if ui.clock then ui.clock.Text=text end
                if ui.mapClock then ui.mapClock.Text=string.format("%02d:%02d",math.floor(day.hour),math.floor(day.hour%1*60)) end
            end)
        end
    end
end)
local skyId=8
local mix=module("Mix").create(game:GetService("SoundService"))
local scene=workspace:WaitForChild("ApexWorld")
local ny=G.group(scene,"Manhattan")
local venueModule=module("Venues")
local district=module("Midtown").build(G,R,ny,function(f)ui:progress(f)end)
local function show(x,z,initial)
    ny.Parent=scene
    district(x,z,initial)
end
local crowds=module("Peds").crowd(G,R,ny)
local shops=venueModule.connect(G,R,player,ny,root,ui)
local visiting=false
local vehicles=G.group(workspace,"Cars")
local effects=module("Wreck").new(G,R,vehicles)
local flow=module("Traffic").new(G,R,vehicles,root:WaitForChild("Drivers"),player.UserId)
local headlamps
local garage,index,route,timed,paint=true,1,4,false,1
local spec,rig,car
local now,score,nextDetail,accum=0,0,0,0
local trial={active=false}
local best={}
local v=D.start(R.routes[route].start)
local cameraMode,camYaw,camPitch=1,0,0
local orbit,orbitHold,drag,dragX=-.79,0,nil,0
local stick,rt,lt=0,0,0
local down={}
local zoom,elevation,dragY=25,6.1,0
local function prefs()
    glow.Enabled=G.effects and G.quality>1
    rays.Enabled=G.effects and G.quality>1
    lighting.GlobalShadows=G.quality>1
    blur.Enabled=G.effects and garage and G.quality>=3
end
local button=Enum.KeyCode
local keyboard={
    [button.B]="skeleton",[button.P]="stats",[button.V]="inspect",[button.C]="view",[button.G]="garage",[button.R]="reset",[button.L]="lamps",[button.M]="audio",
    [button.ButtonY]="view",[button.ButtonB]="garage",[button.ButtonR1]="reset"
}
local inMenu={
    [button.B]="skeleton",
    [button.K]="test",[button.ButtonY]="test",[button.Right]="next",[button.D]="next",[button.DPadRight]="next",
    [button.Left]="prev",[button.A]="prev",[button.DPadLeft]="prev",
    [button.E]="zoneNext",[button.Q]="zonePrev",[button.DPadUp]="zonePrev",[button.DPadDown]="zoneNext",
    [button.Return]="start",[button.ButtonA]="start",[button.Space]="start",
    [button.T]="mode",[button.ButtonX]="mode",[button.M]="audio",
    [button.ButtonR1]="color",[button.F]="traffic"
}
local gate=G.root(workspace,"Checkpoint")
local finishBars={}
for _,q in ipairs({-1,1}) do
    for j=0,3 do
        local strip=G.part(gate,C(q*20.8,1.22+j*2.85,0),V(.701,2.73,.735),j%2==0 and 0xFEAC45 or 0xFCEDC8,Enum.Material.Neon)
        table.insert(finishBars,strip)
    end
    G.part(gate,C(q*20.8,11.3,0),V(1.3,1,1.3),0xFFF7E7,Enum.Material.Neon,Enum.PartType.Ball)
    G.part(gate,C(q*2.1,14,0)*A(0,0,.54*q),V(5.2,.68,.728),0xFFBB65,Enum.Material.Neon)
end
G.part(gate,C(0,.108,0),V(42,.056,1.032),0xF4B569,Enum.Material.Neon,nil,.33)
local function mark()
    local p=trial.active and trial.gates[trial.next] or nil
    if not p then gate.Parent=nil return end
    gate.Parent=workspace
    local e=R.near(p.x,p.z)
    gate:PivotTo(C(p.x,p.y,p.z)*A(0,-p.yaw,0)*A(math.atan(e and e.grade or 0),0,0))
    for j,bar in ipairs(finishBars) do
        bar.Color=G.color(trial.next==#trial.gates and (j%2==1 and 0x1B2631 or 0xFFFFFF) or (j%2==1 and 0xFF9A2E or 0xFFE2A4))
    end
end
local function refresh()
    ui:select(spec,index,paint,route,timed,skyId,flow,mix,best[route])
end
local function setMode()
    if rig then rig:camera(cameraMode==3 and not garage) end
    camYaw=v.yaw
    camPitch=math.atan(v.grade)
    prefs()
end
local function place(point)
    v=D.start(point)
    local e,_,along=R.near(v.x,v.z)
    if e then
        v.edge,v.at=e,along
        v.grade=e.grade*(e.dx*sin(v.yaw)-e.dz*cos(v.yaw))
    end
    show(v.x,v.z,true)
    nextDetail=now+.25
    setMode()
    accum=0
end
local function spawn()
    effects:clear()
    if car then rig.skin:release() car:Destroy() end
    spec=Motors[index]
    car=G.group(nil,"Driver")
    rig=Cars.build(G,spec,palette[paint],Shell,module("CoachMesh"))
    rig:place(car)
    -- R48: soft visible headlight beams after dark (a light shaft on the road ahead of each headlamp).
    rig.cones={}
    if G.quality>=2 then
        for _,l in ipairs(rig.lamps or {}) do
            local holder=l.Parent
            if l:IsA("SpotLight") and l.Face==Enum.NormalId.Front and holder and holder:IsA("BasePart") then
                local a0=Instance.new("Attachment") a0.Position=Vector3.new(0,0,-.25) a0.Parent=holder
                local a1=Instance.new("Attachment") a1.Position=Vector3.new(0,-.6,-26) a1.Parent=holder
                local beam=Instance.new("Beam")
                beam.Attachment0=a0 beam.Attachment1=a1 beam.Texture="rbxassetid://131751732554179"
                beam.TextureMode=Enum.TextureMode.Stretch beam.FaceCamera=true beam.LightEmission=1 beam.LightInfluence=0
                beam.Segments=1 beam.Brightness=1.3 beam.Width0=.8 beam.Width1=10 beam.Color=ColorSequence.new(Color3.fromRGB(235,242,255))
                beam.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.55),NumberSequenceKeypoint.new(.4,.8),NumberSequenceKeypoint.new(1,1)})
                beam.Enabled=false beam.Parent=holder
                rig.cones[#rig.cones+1]=beam
            end
        end
    end
    do
        local holder=car:FindFirstChildWhichIsA("BasePart",true)
        if holder then
            local pr=Instance.new("ProximityPrompt")
            pr.Name="EnterCar" pr.ActionText="Сесть" pr.ObjectText="Ваша машина" pr.HoldDuration=.25
            pr.MaxActivationDistance=12 pr.RequiresLineOfSight=false pr.Enabled=false
            pr.Triggered:Connect(function() if G.onEnterCar then G.onEnterCar() end end)
            pr.Parent=holder
            G.enterPrompt=pr
        end
    end
    for _,q in ipairs({-1,1}) do
        local at=Instance.new("Attachment")
        at.Position=V(q*spec.track,.26,spec.axle)
        at.Parent=rig.body.PrimaryPart
        local smoke=Instance.new("ParticleEmitter")
        smoke.Name="Tyre haze"
        smoke.Texture="rbxasset://textures/particles/smoke_main.dds"
        smoke.Color=ColorSequence.new(G.color(0xB6C2CB))
        smoke.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.6),NumberSequenceKeypoint.new(1,1)})
        smoke.Lifetime=NumberRange.new(.45,.88)
        smoke.Size=NumberSequence.new(1.05,4.35)
        smoke.Rate=0
        smoke.Speed=NumberRange.new(2,5)
        smoke.SpreadAngle=Vector2.new(45,45)
        smoke.Parent=at
        table.insert(rig.smoke,smoke)
        local a,b=Instance.new("Attachment"),Instance.new("Attachment")
        a.Position,b.Position=V(q*spec.track-.38,.106,spec.axle),V(q*spec.track+.38,.106,spec.axle)
        a.Parent,b.Parent=rig.body.PrimaryPart,rig.body.PrimaryPart
        local trace=Instance.new("Trail")
        trace.Attachment0,trace.Attachment1=a,b
        trace.Lifetime=2.8
        trace.MinLength=.63
        trace.Color=ColorSequence.new(G.color(0x0C1118))
        trace.Transparency=NumberSequence.new(.35,1)
        trace.Enabled=false
        trace.Parent=at
        rig.traces=rig.traces or {}
        table.insert(rig.traces,trace)
    end
    rig.flash=Instance.new("SpotLight")
    rig.flash.Angle=88 rig.flash.Face=Enum.NormalId.Back
    rig.flash.Color=G.color(0xFF2C1E)
    rig.flash.Brightness=0
    rig.flash.Range=8
    local rear=Instance.new("Attachment")
    rear.Position=V(0,2,7.92)
    rear.Parent=rig.body.PrimaryPart
    rig.flash.Parent=rear
    -- Exhaust flames for overrun pops and upshifts, placed at the tail of the body.
    rig.flames={}
    local rearZ=7.9
    local tips=rig.kit and rig.kit.meta and rig.kit.meta.exhaust
    if tips and #tips>0 then rearZ=nil end
    if rig.kit and rearZ then
        rearZ=-1e9
        for _,e in ipairs(rig.kit.body) do
            local p=e.cf.Position
            if p.Y<2.4 then rearZ=math.max(rearZ,p.Z+e.size.Z*.5) end
        end
    end
    for i,q in ipairs({-1,1}) do
        local at=Instance.new("Attachment")
        -- out of the real tail pipes when the body has them
        local tip=tips and tips[i]
        at.Position=tip and V(tip[1],tip[2],tip[3]+.05) or V(q*1.05,spec.belly+.55,rearZ-.05)
        -- side exits (G-class): the fourth value turns the flame out to the side
        if tip and tip[4] then at.CFrame=CFrame.new(V(tip[1],tip[2],tip[3]))*A(0,tip[4],0) end
        at.Parent=rig.body.PrimaryPart
        local fire=Instance.new("ParticleEmitter")
        fire.Name="Exhaust flame"
        fire.Texture="rbxasset://textures/particles/fire_main.dds"
        fire.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,G.color(0x9FC8FF)),ColorSequenceKeypoint.new(.25,G.color(0xFFB347)),ColorSequenceKeypoint.new(1,G.color(0xFF4A12))})
        fire.LightEmission=1
        fire.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(.25,1.05),NumberSequenceKeypoint.new(1,.15)})
        fire.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.6,.3),NumberSequenceKeypoint.new(1,1)})
        fire.Lifetime=NumberRange.new(.1,.2)
        fire.Speed=NumberRange.new(10,17)
        fire.Brightness=3
        fire.ZOffset=.5
        fire.SpreadAngle=Vector2.new(9,9)
        fire.EmissionDirection=Enum.NormalId.Back
        fire.Rate=0
        fire.Parent=at
        local glow=Instance.new("PointLight")
        glow.Color=G.color(0xFF8A2A) glow.Range=10 glow.Brightness=0 glow.Parent=at
        table.insert(rig.flames,{fire=fire,glow=glow})
    end
    rig.seenPops=mix.pops
    rig:pose(C(v.x,v.y,v.z)*A(0,-v.yaw,0),0,0,0,0,0)
    car.Parent=vehicles
    rig.skin:polish()
    setMode()
    refresh()
end
-- Wallet and garage come from the server (player attributes Cash and Owned, see Server economy).
local http=game:GetService("HttpService")
local wallet=Instance.new("ScreenGui")
wallet.Name="NYDWallet" wallet.ResetOnSpawn=false wallet.IgnoreGuiInset=false
local cashLabel=Instance.new("TextLabel")
cashLabel.AnchorPoint=Vector2.new(0,0) cashLabel.Position=UDim2.new(0,24,0,244) cashLabel.Size=UDim2.fromOffset(156,32)
cashLabel.BackgroundColor3=Color3.fromRGB(18,24,32) cashLabel.BackgroundTransparency=.25
cashLabel.TextColor3=Color3.fromRGB(120,235,140) cashLabel.Font=Enum.Font.GothamBold cashLabel.TextSize=20 cashLabel.Text="$0"
local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(0,10) corner.Parent=cashLabel
cashLabel.Parent=wallet
wallet.Parent=player:WaitForChild("PlayerGui")
-- Damage board (R44): a top-view outline that reddens where the car is hurt and a list of what broke and how.
local damageUi
do
    local gui=Instance.new("ScreenGui")
    gui.Name="NYDDamage" gui.ResetOnSpawn=false gui.IgnoreGuiInset=false gui.Enabled=false gui.DisplayOrder=5
    local holder=Instance.new("Frame")
    holder.BackgroundTransparency=1 holder.Position=UDim2.new(0,24,0,314) holder.Size=UDim2.fromOffset(304,170) holder.Parent=gui
    local uiScale=Instance.new("UIScale") uiScale.Parent=holder
    local car=Instance.new("Frame")
    car.Name="Outline" car.BackgroundTransparency=1 car.Size=UDim2.fromOffset(58,112) car.Parent=holder
    local zones={}
    local function zone(name,x,y,w,h,round)
        local f=Instance.new("Frame")
        f.Name=name f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h)
        f.BackgroundColor3=Color3.fromRGB(70,78,88) f.BackgroundTransparency=.25 f.BorderSizePixel=0
        local st=Instance.new("UIStroke") st.Color=Color3.fromRGB(200,210,222) st.Thickness=1 st.Transparency=.35 st.Parent=f
        if round then local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,round) c.Parent=f end
        f.Parent=car zones[name]=f
        return f
    end
    zone("BF",8,0,42,8,3) zone("HD",10,10,38,22,2) zone("WS",12,33,34,6,2) zone("DL",6,40,10,34,2) zone("DR",42,40,10,34,2)
    zone("ROOF",17,40,24,34,2) zone("TK",10,76,38,24,2) zone("BR",8,102,42,8,3)
    zone("W1",0,14,6,14,2) zone("W3",52,14,6,14,2) zone("W2",0,80,6,14,2) zone("W4",52,80,6,14,2)
    local list=Instance.new("Frame")
    list.Name="List" list.BackgroundTransparency=1 list.Position=UDim2.fromOffset(66,0) list.Size=UDim2.fromOffset(238,170) list.Parent=holder
    local lay=Instance.new("UIListLayout") lay.Padding=UDim.new(0,2) lay.SortOrder=Enum.SortOrder.LayoutOrder lay.Parent=list
    local rows={}
    for i=1,8 do
        local r=Instance.new("Frame")
        r.Name="Row"..i r.LayoutOrder=i r.Size=UDim2.fromOffset(236,19) r.BackgroundColor3=Color3.fromRGB(16,20,27) r.BackgroundTransparency=.18 r.BorderSizePixel=0 r.Visible=false
        local bar=Instance.new("Frame") bar.Name="Bar" bar.Size=UDim2.fromOffset(3,19) bar.BorderSizePixel=0 bar.Parent=r
        local a=Instance.new("TextLabel")
        a.Name="Part" a.BackgroundTransparency=1 a.Position=UDim2.fromOffset(9,0) a.Size=UDim2.fromOffset(150,19)
        a.Font=Enum.Font.GothamMedium a.TextSize=13 a.TextXAlignment=Enum.TextXAlignment.Left a.TextColor3=Color3.fromRGB(236,240,245) a.Parent=r
        local b=Instance.new("TextLabel")
        b.Name="State" b.BackgroundTransparency=1 b.Position=UDim2.fromOffset(130,0) b.Size=UDim2.fromOffset(100,19)
        b.Font=Enum.Font.GothamBold b.TextSize=12 b.TextXAlignment=Enum.TextXAlignment.Right b.Parent=r
        r.Parent=list rows[i]={frame=r,bar=bar,a=a,b=b}
    end
    gui.Parent=player:WaitForChild("PlayerGui")
    local SEV={Color3.fromRGB(255,206,84),Color3.fromRGB(255,140,40),Color3.fromRGB(255,62,62)}
    local OK=Color3.fromRGB(70,78,88)
    local nextAt,maxRows,small,lastSig,shownAt=0,8,false,"",0
    -- Fits the space between the wallet and the minimap (which scales with the 1280x720 HUD); on short phone screens
    -- it moves to the top centre, list only, and folds away a few seconds after the last change.
    local function layout()
        local cam=workspace.CurrentCamera
        local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
        local s=math.min(vp.X/1280,vp.Y/720)
        small=vp.Y<600
        if small then
            holder.AnchorPoint=Vector2.new(.5,0) holder.Position=UDim2.new(.5,0,0,54)
            uiScale.Scale=math.clamp(vp.Y/560,.6,1) car.Visible=false list.Position=UDim2.fromOffset(33,0) maxRows=4
        else
            holder.AnchorPoint=Vector2.new(0,0) holder.Position=UDim2.new(0,24,0,314)
            uiScale.Scale=math.clamp(vp.Y/720,.7,1.25) car.Visible=true list.Position=UDim2.fromOffset(66,0)
            maxRows=math.clamp(math.floor((524*s-314-8)/(21*uiScale.Scale)),0,8)
        end
    end
    damageUi=function(v,skin,now)
        if v==nil then gui.Enabled=false nextAt=0 return end
        if now<nextAt then return end
        nextAt=now+.2
        layout()
        local d=skin and skin.dmg
        if not d or not v then gui.Enabled=false return end
        local out,zoneSev={},{}
        local function add(name,state,sev,z) table.insert(out,{name,state,sev,#out}) if z then zoneSev[z]=math.max(zoneSev[z] or 0,sev) end end
        local torn=skin.torn or {}
        local front,rear=v.front or 0,v.rear or 0
        local function panel(code,name,amount,openWord)
            if torn[code] then add(name,"оторван",3,code)
            elseif (d.hangP[code] or 0)>.05 then add(name,openWord,2,code)
            elseif amount>.12 then add(name,"помят",1,code) end
        end
        panel("BF","Передний бампер",front,"висит")
        panel("HD","Капот",front*.85,"открыт")
        local g=d.glass
        if (g[1] or 0)>0 then add("Лобовое стекло",g[1]>=2 and "разбито" or "треснуло",g[1]>=2 and 3 or 2,"WS") end
        if (v.radiator or 0)>.3 then add("Радиатор","утечка",v.radiator>.7 and 3 or 2,"HD") end
        if (v.engine or 0)>=.995 then add("Двигатель","отказ",3,"HD") elseif (v.engine or 0)>.45 then add("Двигатель","повреждён",2,"HD") end
        if d.airbag then add("Подушки безопасности","сработали",2,"ROOF") end
        for i,side in ipairs({"L","R"}) do
            local name=side=="L" and "Левая дверь" or "Правая дверь"
            local dmg=v.damage and v.damage[side=="L" and 3 or 4] or 0
            if torn["D"..side] then add(name,"оторвана",3,"D"..side)
            elseif skin.hang and (skin.hang[side] or 0)>.05 then add(name,"не закрывается",2,"D"..side)
            elseif v.jam and v.jam[i] then add(name,"заклинило",2,"D"..side)
            elseif dmg>.15 then add(name,"помята",1,"D"..side) end
        end
        if math.max(g[2] or 0,g[3] or 0)>0 then local k=math.max(g[2] or 0,g[3] or 0) add("Боковое стекло",k>=2 and "разбито" or "треснуло",k>=2 and 3 or 2,"ROOF") end
        if (g[4] or 0)>0 then add("Заднее стекло",g[4]>=2 and "разбито" or "треснуло",g[4]>=2 and 3 or 2,"TK") end
        panel("TK","Багажник",rear*.85,"открыт")
        panel("BR","Задний бампер",rear,"висит")
        local wheel={"Переднее левое","Заднее левое","Переднее правое","Заднее правое"}
        for i=1,4 do
            local c=v.corners and v.corners[i] or 0
            if c>=.92 then add(wheel[i].." колесо","оторвано",3,"W"..i)
            elseif c>.6 then add(wheel[i].." колесо","пружина сломана",3,"W"..i)
            elseif c>.35 then add(wheel[i].." колесо","подвеска",2,"W"..i) end
        end
        -- worst first (stable), so a lost wheel is never the row that does not fit
        table.sort(out,function(a,b) if a[3]~=b[3] then return a[3]>b[3] end return a[4]<b[4] end)
        local sig={} for _,e in ipairs(out) do sig[#sig+1]=e[1]..e[2] end sig=table.concat(sig,"|")
        if sig~=lastSig then lastSig=sig shownAt=now end
        gui.Enabled=#out>0 and maxRows>0 and (not small or now-shownAt<7)
        for i,r in ipairs(rows) do
            local e=i<=maxRows and out[i] or nil
            r.frame.Visible=e~=nil
            if e then r.a.Text=e[1] r.b.Text=e[2] r.b.TextColor3=SEV[e[3]] r.bar.BackgroundColor3=SEV[e[3]] end
        end
        for name,f in pairs(zones) do
            local k=zoneSev[name]
            f.BackgroundColor3=k and SEV[k] or OK
            f.BackgroundTransparency=k and .1 or .45
        end
    end
end
local function money(n) return "$"..tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
function G.refreshOwned()
    local owned={}
    pcall(function() owned=http:JSONDecode(player:GetAttribute("Owned") or "[]") end)
    local set={}
    for _,id in ipairs(owned) do set[id]=true end
    for _,s in ipairs(Motors) do s.owned=not s.hidden and ((s.price or 0)==0 or set[s.id]==true) end
    cashLabel.Text=money(player:GetAttribute("Cash") or 0)..(player:GetAttribute("WalletTemporary") and " • ВРЕМ." or "")
    if garage and spec then ui:select(spec,index,paint,route,timed,skyId,flow,mix,best[route]) end
end
player:GetAttributeChangedSignal("WalletTemporary"):Connect(G.refreshOwned)
player:GetAttributeChangedSignal("Cash"):Connect(G.refreshOwned)
player:GetAttributeChangedSignal("Owned"):Connect(G.refreshOwned)
task.defer(G.refreshOwned)
-- Imported bodies arrive from the server a moment after join; rebuild the current car once they do.
task.spawn(function()
    local shelf=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
    if not shelf then return end
    if not shelf:GetAttribute("Ready") then shelf:GetAttributeChangedSignal("Ready"):Wait() end
    task.wait()
    if rig and spec and spec.asset and not rig.kit and ((G.kit3 and (G.kit3(spec.asset.."_v3") or G.kit3(spec.asset.."_t3"))) or G.kit(spec.asset.."_skin") or G.kit(spec.asset)) then spawn() end
end)
-- An isolated circular presentation bay keeps city geometry out of the orbit.
local bay=G.root(nil,"NYD Atelier")
local studioFrame=C(0,1420,0)
local function studioPart(cf,size,col,material,shape,reflect)
    return G.part(bay,cf,size,col,material,shape,nil,reflect)
end
local steel,neon=Enum.Material.Metal,Enum.Material.Neon
local function disc(r,h,y,c,mat,refl)
    return studioPart(C(0,y,0)*A(0,0,pi/2),V(h,2*r,2*r),c,mat,Enum.PartType.Cylinder,refl)
end
disc(76,.55,-.77,0x353B44,Enum.Material.Concrete)
disc(14.8,.17,-.41,0xB4C3D0,steel,.22)
disc(14.6,.18,-.265,0xF5C78C,neon)
disc(14.51,.19,-.102,0x424B58,Enum.Material.SmoothPlastic,.23)
disc(73,.48,32,0x161B25,steel)
for j=0,47 do
    local f=A(0,2*pi*j/48,0)
    studioPart(f*C(0,15,-67),V(8.96,34,1),j%3==0 and 0x333C4A or 0x272F3C,steel,nil,.11)
    studioPart(f*C(0,.15,-66),V(8.79,.16,.3),0xE5C295,neon)
    studioPart(f*C(0,26,-66),V(8.79,.27,.25),0xA3C6E4,neon)
    studioPart(f*C(0,19,-15),V(2.07,.2,1.63),0xEBECED,neon)
    if j%6==0 then
        local sign=studioPart(f*C(0,10,-65)*A(0,pi,0),V(25,4,.34),0x222C38,steel)
        G.sign(sign,"N Y D   /   0 2",0xE6EBF0)
    elseif j%3==1 then
        studioPart(f*C(0,12,-65),V(.68,22,.95),0xC4D5E3,neon)
    end
end
local lamps={}
for _,side in ipairs({1,-1}) do
    for _,endZ in ipairs({1,-1}) do
        local f=C(side*9,13,endZ*8)*A(0,side*.37,side*.49)
        local tile=studioPart(f,V(4,.25,12),side==1 and 0xE0EEFF or 0xFFE7CB,neon)
        local lamp=Instance.new("SurfaceLight")
        lamp.Face=Enum.NormalId.Bottom lamp.Range=33 lamp.Angle=97 lamp.Color=tile.Color
        lamp.Brightness=1.38 lamp.Parent=tile
        lamps[#lamps+1]=lamp
    end
end
bay:PivotTo(studioFrame)
G.studio=true
G.rims=1
local function atelier(visible)
    G.studio=visible
    bay.Parent=visible and workspace or nil
    if rig then rig.stand=nil end
    for k,l in ipairs(lamps) do l.Enabled=G.quality>=3 or k%2==1 end
end
flow.dest=1
local function startPoint()
    if not timed then return R.places[flow.dest].start end
    return R.routes[route].start
end
local function toGarage()
    if damageUi then damageUi(nil) end
    garage=true
    flow.test=false
    drag=nil
    cameraMode=1
    trial.active=false
    mark()
    ui:showMenu(true)
    place(startPoint())
    atelier(true)
    orbit=-.79
    orbitHold=now+1.7
    spawn()
end
local function testRig()
    local first=#effects.folder:GetChildren()
    effects:test(D)
    for i,p in ipairs(effects.folder:GetChildren()) do
        if i>first then
            if p:IsA("Model") then p:PivotTo(C(R.testOffset)*p:GetPivot())
            elseif p:IsA("BasePart") then p.CFrame=C(R.testOffset)*p.CFrame end
        end
    end
end
local function launch(bench)
    atelier(false)
    garage=false
    flow.test=bench==true
    flow.protect=flow.time+1.4
    ui:showMenu(false)
    score=0
    local r=R.routes[route]
    place(bench and R.bench or startPoint())
    trial={bench=bench,next=1,active=timed and not bench,elapsed=0,gates=r.gates,target=r.target,started=false}
    mark()
    if bench then
        trial.patch,trial.power=1,3
        trial.patchName,trial.loadSpeed=D.patches[1][1],D.loads[3]
        testRig()
    end
    ui:message(bench and "ГАЗ — СТЕНА   •   УДАР — СТЕНД" or timed and "ГАЗ   •   СТАРТ ТАЙМЕРА" or R.places[flow.dest].title,2.22,now)
    drag=nil
end
local function recover()
    local fr=root:FindFirstChild("Foot") if fr then fr:FireServer("repair") end
    local point
    if cameraMode==4 then cameraMode=1 end
    if trial.bench then
        point=R.bench
    elseif trial.active then
        point=trial.gates[trial.next-1] or R.routes[route].start
        trial.elapsed=trial.elapsed+4
    else
        local e,_,t=R.near(v.x,v.z)
        if not v.edge then point={x=v.x,y=v.y,z=v.z,yaw=v.yaw}
        elseif e then
            local yaw=math.atan2(e.dx,-e.dz)
            if cos(yaw-v.yaw)<0 then yaw=D.turn(yaw+pi) end
            point={x=e.a.x+t*e.dx+cos(yaw)*8,y=e.a.y+t*e.grade,z=e.a.z+t*e.dz+sin(yaw)*8,yaw=yaw}
        end
    end
    local distance=v.distance
    place(point or startPoint())
    v.distance=distance
    flow.protect=flow.time+1.4
    spawn()
    if trial.bench then testRig() end
    for _,trace in ipairs(rig.traces) do trace:Clear() end
    ui:message(trial.active and "РЕМОНТ   +4 С" or "МАШИНА ВОССТАНОВЛЕНА",1.56,now)
end
command=function(key)
    if visiting or player:GetAttribute("OnFoot") or G.purchase then return end
    if not garage and trial.bench and (key=="load" or key=="patch" or key=="power") then
        if key=="patch" then trial.patch=trial.patch%#D.patches+1
        elseif key=="power" then trial.power=trial.power%#D.loads+1
        elseif v.cool<=0 then
            v.design=spec v.mid=spec.name=="VETRA" or spec.name=="ORBIT"
            D.loadTest(v,trial.patch,trial.power)
        end
        trial.patchName,trial.loadSpeed=D.patches[trial.patch][1],D.loads[trial.power]
        return
    end
    if key=="skeleton" then G.wireView=not G.wireView
    elseif key=="audio" then mix.muted=not mix.muted
    elseif garage then
        if key=="bay" then atelier(not G.studio)
        elseif key=="rims" then G.rims=G.rims%3+1 spawn()
        elseif key=="compare" then G.compare=G.compare and nil or spec
            if G.pinned then G.compare=nil end
            G.pinned=not G.pinned
        elseif key=="zoom" then G.preview=G.preview==.8 and 1 or .8
        elseif key=="start" then
            if spec.owned==false then
                G.purchase=true
                local shop=root:FindFirstChild("Shop")
                local ok,result=pcall(function() return shop and shop:InvokeServer("buy",spec.id) end)
                G.purchase=false
                if ok and result==true then
                    ui:message("КУПЛЕНО: "..(spec.title or spec.name).." "..spec.series,3,now)
                    G.refreshOwned()
                else
                    ui:message(ok and result=="cash" and "НЕДОСТАТОЧНО ДЕНЕГ" or "ПОКУПКА НЕ УДАЛАСЬ",3,now)
                end
                return
            end
            launch(false) return
        elseif key=="test" then launch(true) return
        elseif key=="quality" or key=="auto" then
            G.automatic=key=="auto"
            G.quality=G.automatic and G.auto or G.quality%4+1
            flow.quality=G.quality save() spawn() prefs() atelier(G.studio)
        elseif key=="effects" or key=="shake" then G[key]=not G[key] save() prefs()
        elseif key=="soft" then G.softBody=G.softBody==false and true or false spawn() prefs()
        elseif key=="range" or key=="density" then G[key]=G[key]%5+1 save()
        elseif key=="distance" then G[key]=G[key]%3+1 save()
        elseif key=="tune" then G.tune=not G.tune
        elseif key=="stats" then ui:meter()
        elseif key=="sense" then flow.sense=(flow.sense or 2)%3+1
        elseif key=="prev" or key=="next" then
            local step=key=="next" and 1 or -1
            repeat index=(index-1+step)%#Motors+1 until not Motors[index].hidden
            paint=Motors[index].color
            spawn()
        elseif key:sub(1,5)=="paint" or key=="color" then
            paint=tonumber(key:sub(6)) or (paint%#palette+1)
            spawn()
        elseif key=="cityNext" or key=="cityPrev" then
            route=4 timed=false
            flow.dest=(flow.dest-1+(key=="cityNext" and 1 or -1))%#R.places+1
            atelier(false)
            place(startPoint())
            orbit=pi+.52 orbitHold=now+4
        elseif key=="zoneNext" or key=="zonePrev" then
            if not timed then command(key=="zoneNext" and "cityNext" or "cityPrev") return end
            atelier(false)
            route=(route-1+(key=="zoneNext" and 1 or -1))%#R.routes+1
            place(startPoint())
        elseif key=="mode" then timed=not timed place(startPoint())
        elseif key=="free" or key=="race" then timed=key=="race" place(startPoint())
        elseif key=="traffic" then flow.enabled=not flow.enabled end
    elseif key=="stats" then ui:meter()
    elseif key=="garage" then toGarage()
    elseif key=="lamps" then
        G.lampChoice=not headlamps()
        ui:message(G.lampChoice and "ФАРЫ ВКЛЮЧЕНЫ" or "ФАРЫ ВЫКЛЮЧЕНЫ",1.1,now)
    elseif key=="view" or key=="inspect" then
        cameraMode=key=="inspect" and (cameraMode==4 and 1 or 4) or cameraMode%5+1
        orbit,zoom,elevation=-.8,25,6.1
        setMode()
        ui:message(({"ПОГОНЯ","ПАНОРАМА","САЛОН","ОСМОТР   /   ВРАЩАЙТЕ","КАПОТ"})[cameraMode],1.09,now)
    elseif key=="reset" then recover() end
    refresh()
end
input.InputBegan:Connect(function(io,processed)
    if processed or not ready or player:GetAttribute("OnFoot") then return end
    local k=io.KeyCode
    down[k]=true
    local key=(garage and inMenu or keyboard)[k]
    if key then command(key) end
    if (garage or cameraMode==4) and (io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.Touch) then
        drag=io dragX=io.Position.X dragY=io.Position.Y
    end
end)
input.InputChanged:Connect(function(io)
    if player:GetAttribute("OnFoot") then return end
    if io.KeyCode==button.Thumbstick1 then stick=abs(io.Position.X)>.13 and io.Position.X or 0 end
    if io.KeyCode==button.ButtonR2 then rt=io.Position.Z end
    if io.KeyCode==button.ButtonL2 then lt=io.Position.Z end
    if garage and io.UserInputType==Enum.UserInputType.MouseWheel then G.preview=clamp((G.preview or 1)-io.Position.Z*.045,.77,1.4) end
    if cameraMode==4 and io.UserInputType==Enum.UserInputType.MouseWheel then zoom=clamp(zoom-io.Position.Z*2,16,50) end
    if drag and (garage or cameraMode==4) and (drag==io or io.UserInputType==Enum.UserInputType.MouseMovement) then
        orbit=orbit+(io.Position.X-dragX)*.006/ui.scale
        elevation=clamp(elevation+(io.Position.Y-dragY)*.032/ui.scale,1.3,18)
        dragY=io.Position.Y
        dragX=io.Position.X
        orbitHold=now+3.8
    end
end)
input.InputEnded:Connect(function(io)
    down[io.KeyCode]=nil
    if io.KeyCode==button.ButtonR2 then rt=0 end
    if io.KeyCode==button.ButtonL2 then lt=0 end
    if io==drag then drag=nil end
end)
input.WindowFocusReleased:Connect(function()
    table.clear(down)
    stick,rt,lt,drag=0,0,0,nil
end)
local function inputs()
    local gas=(down[button.W] or down[button.Up] or ui:key("gas")) and 1 or rt
    local brake=(down[button.S] or down[button.Down] or ui:key("brake")) and 1 or lt
    local turn=stick+((down[button.D] or down[button.Right] or ui:key("right")) and 1 or 0)
        -((down[button.A] or down[button.Left] or ui:key("left")) and 1 or 0)
    if ui:key("left") or ui:key("right") then turn=turn*({.64,.85,1})[flow.sense or 2] end
    return clamp(gas-brake,-1,1),clamp(turn,-1,1),down[button.Space] or down[button.ButtonX] or ui:key("lock")
end
local function progressTrial(dt,gas)
    if not trial.active then return end
    if math.abs(gas)>.04 or abs(v.speed)>1 then trial.started=true end
    if trial.started then trial.elapsed=trial.elapsed+dt end
    local p=trial.gates[trial.next]
    if (p.x-v.x)^2+(p.z-v.z)^2<41^2 and abs(p.y-v.y)<15 then
        trial.next=trial.next+1
        score=score+150
        if trial.next>#trial.gates then
            trial.active=false
            local record=not best[route] or trial.elapsed<best[route]
            if record then best[route]=trial.elapsed end
            local rank=trial.elapsed<=trial.target and "ЗОЛОТО" or trial.elapsed<=1.24*trial.target and "СЕРЕБРО" or "ФИНИШ"
            ui:message(rank.."    "..UI.clock(trial.elapsed)..(record and "   ★" or ""),6.4,now)
            score=score+1000
        end
        mark()
    end
end
local function view(dt,cf,body)
    local pos,target,fov,up
    if garage then
        if not G.tune and not drag and now>orbitHold then orbit=orbit+dt*.115 end
        local radius=(ui.portrait and 40 or 28.5)*(G.preview or 1)
        local dx,dz=sin(orbit)*radius,-cos(orbit)*radius
        pos=cf*V(dx,clamp(spec.eye+elevation-3,1.52,13),dz)
        target=cf*V(0,2.21,0)
        local direction=CFrame.lookAt(pos,target)
        if ui.portrait then
            target=target-V(0,6.65,0)
            fov=56
        else
            target=target-direction.RightVector*(radius*.182*ui.w/ui.h)
            fov=34.5
        end
    elseif cameraMode==4 then
        local r=ui.portrait and zoom*1.48 or zoom
        pos=cf*V(sin(orbit)*r,elevation,-cos(orbit)*r)
        target=cf*V(0,2.1,0)
        fov=ui.portrait and 55 or 36
    elseif cameraMode==5 then
        pos=body*V(0,spec.eye+.14,-3.19)
        target=body*V(0,spec.eye-2,-63)
        fov=71+8*min(1,abs(v.speed)/245)
    elseif cameraMode==3 then
        local eye=body*C(-1.22,spec.eye,spec.seat)
        local st=rig and rig.kit and rig.kit.meta and rig.kit.meta.steer
        if st then
            -- the driver's eyes sit behind the real steering wheel: up the column and above the rim (R47)
            local n=V(st.n[1],st.n[2],st.n[3]).Unit
            local upw=(V(0,1,0)-n*n.Y).Unit
            eye=body*C(V(st.c[1],st.c[2],st.c[3])+n*1.7+upw*(st.r+.45))
        end
        pos=eye.Position
        target=eye*V(0,-.96,-47)
        up=eye.UpVector
        fov=ui.portrait and 88 or 76
    else
        local wanted=v.yaw+D.turn(v.travel-v.yaw)*.25
        camYaw=D.turn(camYaw+D.turn(wanted-camYaw)*(1-math.exp(-dt*10)))
        camPitch=camPitch+(math.atan(v.grade)-camPitch)*min(1,dt*11)
        local frame=C(v.x,v.y,v.z)*A(0,-camYaw,0)*A(camPitch,0,0)
        local velocity=math.min(1,abs(v.speed)/245)
        local far=cameraMode==2
        local aspect=clamp(ui.w/ui.h,.42,2.8)
        fov=far and 62 or clamp(53+4*velocity+max(0,1.14-aspect)*45,52,84)
        local width=({.299,.25,.216})[G.distance]
        local range=far and 33.2 or 7.72+7.34/(2*aspect*math.tan(math.rad(fov*.5))*width)
        range=math.max(15.8,range+v.pitch*8)
        local height=(far and 12.7 or 5.84)+((spec.name=="GELANDE" or spec.name=="VAN" or spec.name=="BOX") and 1.65 or 0)+(spec.name=="NORD" and .47 or 0)
        pos=frame*V(-v.roll*9,height+.3*velocity+v.pitch*6,range)
        target=frame*V(0,1.08,-31)
        up=frame*V(v.roll*.28,1,0)-frame.Position
        local shake=G.shake and (v.impact*.34+velocity^3*.022) or 0
        pos=pos+V(sin(now*72)*shake,cos(now*84)*shake,0)
    end
    if not (garage and G.studio) and cameraMode~=3 and cameraMode~=5 and R.space then
        pos=R.space.clip(cf*V(0,3.8,0),pos)
    end
    camera.CFrame=CFrame.lookAt(pos,target,up or V(0,1,0))
    camera.Focus=C(target)
    camera.FieldOfView=camera.FieldOfView+(fov-camera.FieldOfView)*min(1,dt*13)
end
local lastHit,hadAudio=0,false
local rain={}
local function rainfall()
    local n=(not (garage and G.studio) and G.effects and G.mode==6 and adaptation<.36) and ({0,28,65,112})[G.quality] or 0
    for i=#rain,n+1,-1 do rain[i]:Destroy() rain[i]=nil end
    for i=1,n do
        local p=rain[i]
        if not p then
            p=G.part(workspace,C(),V(.038,1.26,.038),0xD7E5F0,Enum.Material.SmoothPlastic,nil,.52)
            rain[i]=p
        end
        p.CFrame=camera.CFrame*C(24*sin(i*7.7+now*.15),((i*19.314-now*63)%32)-14,-5-(i*7.41)%33)*A(.16,0,.13)
    end
end
-- ===== On foot, pistol, wanted stars and police cars (Claude R21) =====
local footRemote=root:WaitForChild("Foot",30)
local armsRemote=root:WaitForChild("Arms",30)
local StreetBank="rbxassetid://126947639420129"
local Peds=module("Peds")
local aimTouches={}
local street={on=false,cops={},stars=0,seenAt=0,shotAt=0,spawnAt=0,reloadUntil=0,aiming=false,hitFlash=0}
local controlsRef
task.spawn(function()
    local pm=player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule",15)
    if pm then pcall(function() controlsRef=require(pm):GetControls() end) end
end)
local hud=Instance.new("ScreenGui")
hud.Name="NYDStreet" hud.ResetOnSpawn=false hud.IgnoreGuiInset=false hud.DisplayOrder=5
local function chip(text,x,y,w,h,color,parent)
    local b=Instance.new("TextButton")
    b.AnchorPoint=Vector2.new(1,1) b.Position=UDim2.new(1,x,1,y) b.Size=UDim2.fromOffset(w,h)
    b.BackgroundColor3=color b.BackgroundTransparency=.12 b.TextColor3=Color3.new(1,1,1)
    b.Font=Enum.Font.GothamBlack b.TextSize=17 b.Text=text b.AutoButtonColor=true b.Visible=false
    local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,14) c.Parent=b
    b.Parent=parent or hud
    return b
end
local function polish(b,round,accent)
    local s=Instance.new("UIStroke") s.Color=accent or Color3.fromRGB(255,255,255) s.Transparency=.55 s.Thickness=2
    s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=b
    local g=Instance.new("UIGradient") g.Rotation=90
    g.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(170,170,180)) g.Parent=b
    if round then b:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(.5,0) end
    return b
end
local exitButton=polish(chip("ВЫЙТИ   H",-18,0,150,46,Color3.fromRGB(24,30,40)))
exitButton.AnchorPoint=Vector2.new(1,0) exitButton.Position=UDim2.new(1,-18,0,168)
local gunButton=polish(chip("ОРУЖИЕ   Q",-20,-300,150,44,Color3.fromRGB(24,30,40)))
local fireButton=polish(chip("ОГОНЬ",-150,-66,124,124,Color3.fromRGB(196,52,44)),true,Color3.fromRGB(255,200,190))
fireButton.TextSize=22
local aimButton=polish(chip("ПРИЦЕЛ",-36,-196,92,92,Color3.fromRGB(36,48,66)),true)
aimButton.TextSize=15
gunButton.TextSize=14
local reloadButton=polish(chip("ПЕРЕЗ.",-150,-206,96,48,Color3.fromRGB(36,48,66)))
reloadButton.TextSize=15
local cross=Instance.new("Frame")
cross.AnchorPoint=Vector2.new(.5,.5) cross.Position=UDim2.fromScale(.5,.5) cross.Size=UDim2.fromOffset(34,34)
cross.BackgroundTransparency=1 cross.Visible=false cross.Parent=hud
for i,g in ipairs({{0,-12,2,9},{0,12,2,9},{-12,0,9,2},{12,0,9,2},{0,0,3,3}}) do
    local f=Instance.new("Frame") f.AnchorPoint=Vector2.new(.5,.5) f.Position=UDim2.new(.5,g[1],.5,g[2]) f.Size=UDim2.fromOffset(g[3],g[4])
    f.BackgroundColor3=Color3.new(1,1,1) f.BorderSizePixel=0 f.Name="Tick"..i
    local s=Instance.new("UIStroke") s.Thickness=1 s.Transparency=.4 s.Parent=f
    f.Parent=cross
end
local healthLabel=Instance.new("TextLabel")
healthLabel.AnchorPoint=Vector2.new(.5,1) healthLabel.Position=UDim2.new(.5,0,1,-14) healthLabel.Size=UDim2.fromOffset(300,34)
healthLabel.BackgroundColor3=Color3.fromRGB(14,18,24) healthLabel.BackgroundTransparency=.35 healthLabel.Font=Enum.Font.GothamBlack
healthLabel.TextSize=20 healthLabel.TextColor3=Color3.fromRGB(255,255,255) healthLabel.Visible=false healthLabel.Parent=hud
do local k=Instance.new("UICorner") k.CornerRadius=UDim.new(0,10) k.Parent=healthLabel end
healthLabel.TextXAlignment=Enum.TextXAlignment.Left healthLabel.TextSize=16
local function bar(y,color)
    local back=Instance.new("Frame") back.BackgroundColor3=Color3.fromRGB(40,44,52) back.BorderSizePixel=0
    back.Position=UDim2.new(0,74,0,y) back.Size=UDim2.new(1,-86,0,8) back.Parent=healthLabel
    local k=Instance.new("UICorner") k.CornerRadius=UDim.new(1,0) k.Parent=back
    local fill=Instance.new("Frame") fill.BackgroundColor3=color fill.BorderSizePixel=0 fill.Size=UDim2.fromScale(1,1) fill.Parent=back
    local k2=k:Clone() k2.Parent=fill
    return fill,back
end
local healthFill=bar(8,Color3.fromRGB(110,230,120))
local armorFill,armorBack=bar(20,Color3.fromRGB(90,160,255))
local ammoLabel=Instance.new("TextLabel")
ammoLabel.AnchorPoint=Vector2.new(1,1) ammoLabel.Position=UDim2.new(1,-292,1,-70) ammoLabel.Size=UDim2.fromOffset(320,34)
ammoLabel.BackgroundTransparency=1 ammoLabel.Font=Enum.Font.GothamBlack ammoLabel.TextSize=24 ammoLabel.TextColor3=Color3.new(1,1,1)
ammoLabel.TextScaled=true
function street.sizeStreet()
    local viewport=hud.AbsoluteSize
    if viewport.Y<1 or viewport.X<1 then return end
    local scale=math.clamp(math.min(viewport.Y/400,viewport.X/465),.64,1)
    local function control(b,x,y,w,h)
        b.Position=UDim2.new(1,-x*scale,1,-y*scale)
        b.Size=UDim2.fromOffset(w*scale,h*scale)
        b.TextSize=math.max(11,math.floor((b==fireButton and 21 or 14)*scale))
    end
    control(gunButton,18,291,164,45)
    control(aimButton,28,187,94,94)
    control(fireButton,137,55,120,120)
    control(reloadButton,141,205,101,52)
    ammoLabel.Position=UDim2.new(.5,0,0,40)
    ammoLabel.AnchorPoint=Vector2.new(.5,0)
    ammoLabel.Size=UDim2.fromOffset(math.min(355,math.max(156,viewport.X-282)),26)
    if viewport.X<520 then
        ammoLabel.AnchorPoint=Vector2.new(1,0)
        ammoLabel.Position=UDim2.new(1,-12,0,42)
        ammoLabel.Size=UDim2.fromOffset(math.max(105,viewport.X-160),22)
    end
end
hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(street.sizeStreet)
task.defer(street.sizeStreet)
ammoLabel.TextStrokeTransparency=.4 ammoLabel.TextXAlignment=Enum.TextXAlignment.Right ammoLabel.Visible=false ammoLabel.Parent=hud
local carLabel=Instance.new("TextLabel")
carLabel.AnchorPoint=Vector2.new(1,0) carLabel.Position=UDim2.new(1,-16,0,104) carLabel.Size=UDim2.fromOffset(190,22)
carLabel.BackgroundTransparency=1 carLabel.Font=Enum.Font.GothamBold carLabel.TextSize=16 carLabel.TextColor3=Color3.fromRGB(255,140,110)
carLabel.TextStrokeTransparency=.4 carLabel.TextXAlignment=Enum.TextXAlignment.Right carLabel.Text="" carLabel.Parent=hud
local soundLabel=Instance.new("TextLabel")
soundLabel.Position=UDim2.new(0,12,1,-30) soundLabel.Size=UDim2.fromOffset(420,20) soundLabel.BackgroundTransparency=1
soundLabel.Font=Enum.Font.Gotham soundLabel.TextSize=13 soundLabel.TextColor3=Color3.fromRGB(255,170,120)
soundLabel.TextXAlignment=Enum.TextXAlignment.Left soundLabel.TextStrokeTransparency=.5 soundLabel.Text="" soundLabel.Parent=hud
local versionTag=soundLabel:Clone() versionTag.Position=UDim2.new(0,12,1,-48) versionTag.TextColor3=Color3.fromRGB(160,170,180)
versionTag.Text="NYD R49b" versionTag.Parent=hud
task.spawn(function()
    -- Body diagnostics in the corner: which car kit loaded and how many of its skinned parts carry bones.
    while versionTag.Parent do
        local kit=rig and rig.kit
        local skin=rig and rig.skin
        local s="NYD R49b"
        if kit and kit.v3 then s=s..string.format(" • кузов %s %d/%d • кости %d",kit.name,kit.boned,kit.skinned,skin and #(skin.bones or {}) or 0)
        elseif kit then s=s.." • кузов "..tostring(kit.name)
        else s=s.." • кузов загружается" end
        versionTag.Text=s
        task.wait(2)
    end
end)
local starLabel=Instance.new("TextLabel")
starLabel.AnchorPoint=Vector2.new(1,0) starLabel.Position=UDim2.new(1,-16,0,6) starLabel.Size=UDim2.fromOffset(190,34)
starLabel.BackgroundTransparency=1 starLabel.Font=Enum.Font.GothamBlack starLabel.TextSize=30
starLabel.TextXAlignment=Enum.TextXAlignment.Right starLabel.TextColor3=Color3.fromRGB(255,206,70)
starLabel.TextStrokeTransparency=.3 starLabel.Text="" starLabel.Parent=hud
hud.Parent=player:WaitForChild("PlayerGui")
local function sound(start,length,volume,parent,looped)
    local s=Instance.new("Sound")
    s.SoundId=StreetBank s.Volume=volume s.Looped=looped==true
    s.RollOffMaxDistance=900 s.RollOffMinDistance=25
    s.Parent=parent or workspace
    local function region()
        if looped then s.LoopRegion=NumberRange.new(start,start+length) s.PlaybackRegion=NumberRange.new(start,start+length)
        else s.PlaybackRegion=NumberRange.new(start,start+length) end
        s.PlaybackRegionsEnabled=true
    end
    if s.IsLoaded then region() s:Play() else s.Loaded:Once(function() region() s:Play() end) end
    return s
end
local function character()
    local c=player.Character
    return c,c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid")
end
-- Any gun from the server arsenal (tools carry their spec as attributes).
local ORDER={"pistol","makarov","m1911","prism","snub","taser","smg","thompson","shotgun","saiga","rifle","ak","tigr","polar","belt","grenade","tube","six","rocket","baton","chainsaw"}
local function arsenal()
    local list={}
    local bp=player:FindFirstChild("Backpack")
    local c=player.Character
    for _,holder in ipairs({c,bp}) do
        if holder then for _,t in ipairs(holder:GetChildren()) do if t:IsA("Tool") and t:GetAttribute("Kind") then list[t:GetAttribute("Kind")]=t end end end
    end
    return list
end
local function pistolTool()
    local c=player.Character
    local held=c and c:FindFirstChildWhichIsA("Tool")
    if held and not held:GetAttribute("Kind") then held=nil end
    return held
end
-- Q / ОРУЖИЕ: holster -> pistol -> SMG -> shotgun -> rifle -> holster (skipping guns you do not own).
local function toggleGun()
    if not street.on or street.menu or player:GetAttribute("InStore") or player:GetAttribute("InApartment") then return end
    local _,_,h=character()
    if not h then return end
    local held=pistolTool()
    local list=arsenal()
    local start=0
    if held then for i,k in ipairs(ORDER) do if k==held:GetAttribute("Kind") then start=i end end end
    for i=start+1,#ORDER do
        local t=list[ORDER[i]]
        if t then h:UnequipTools() h:EquipTool(t) street.reloadUntil=0 return end
    end
    h:UnequipTools()
end
-- Tracers and impacts for every shot in the server (no blood: sparks and dust).
local tweens=game:GetService("TweenService")
local function impact(hitPos,normal,hitPart)
    local a=Instance.new("Part")
    a.Anchored=true a.CanCollide=false a.CanQuery=false a.Transparency=1 a.Size=Vector3.new(.2,.2,.2)
    a.CFrame=CFrame.new(hitPos) a.Parent=workspace
    local e=Instance.new("ParticleEmitter")
    e.Texture="rbxasset://textures/particles/sparkles_main.dds"
    e.Color=ColorSequence.new(Color3.fromRGB(255,220,160),Color3.fromRGB(150,150,150))
    e.Size=NumberSequence.new(.35,0) e.Lifetime=NumberRange.new(.15,.4) e.Speed=NumberRange.new(10,26)
    e.SpreadAngle=Vector2.new(70,70) e.LightEmission=.8 e.Rate=0 e.Parent=a
    e:Emit(14)
    local dust=e:Clone() dust.Texture="rbxasset://textures/particles/smoke_main.dds" dust.LightEmission=0
    dust.Color=ColorSequence.new(Color3.fromRGB(170,165,155)) dust.Size=NumberSequence.new(.6,2.2)
    dust.Lifetime=NumberRange.new(.6,1.1) dust.Speed=NumberRange.new(2,5) dust.Transparency=NumberSequence.new(.4,1) dust.Parent=a
    dust:Emit(6)
    game:GetService("Debris"):AddItem(a,1.4)
    if normal and hitPart and hitPart.Anchored and not hitPart:FindFirstAncestorOfClass("Model") then
        local hole=Instance.new("Part")
        hole.Shape=Enum.PartType.Cylinder hole.Size=Vector3.new(.04,.22,.22) hole.Color=Color3.fromRGB(22,22,24)
        hole.Material=Enum.Material.SmoothPlastic hole.Anchored=true hole.CanCollide=false hole.CanQuery=false hole.CastShadow=false
        hole.CFrame=CFrame.lookAt(hitPos+normal*.015,hitPos+normal*2)*CFrame.Angles(0,math.pi/2,0)
        hole.Parent=workspace
        game:GetService("Debris"):AddItem(hole,14)
    end
end
-- A bright streak that actually travels from the muzzle to the target (~1100 studs/s).
-- R48: every weapon its own recorded report (public Roblox audio, checked to load here); unknown kinds fall back
-- to the pistol. Bullet strikes sound by surface.
local GUNSHOT={pistol=131047803039358,m1911=3102797479,makarov=800000246,prism=83215352673769,
    smg=98923718149875,thompson=109578422982479,shotgun=115097223835358,saiga=113543931016554,rifle=9113180776,
    ak=1069677239,tigr=98063753863205,polar=628756229,belt=104304755498180,taser=9114277338,snub=120771468205926,
    tube=124807383431117,six=86519281078679,rocket=2853035419,grenade=132176641904643}
local EXPLODE={134825578212679,139210252225248,97393808540165,81147616496078,140615626179933}
local STRIKE={concrete={85805517776968,91269662967532,78578946566141,131554175554758},glass={93748663519982,116374735080767},
    metal={7842407959,7842407284},flesh={133794731281686,117224450347034},
    wood={100725736694571,131036980739699}}
local function oneShot(id,at,volume,speed,maxDist,life)
    local holder=Instance.new("Attachment")
    holder.WorldPosition=at holder.Parent=workspace.Terrain
    local s=Instance.new("Sound")
    s.SoundId="rbxassetid://"..string.format("%.0f",id) s.Volume=volume s.PlaybackSpeed=speed
    s.RollOffMinDistance=14 s.RollOffMaxDistance=maxDist or 700 s.Parent=holder
    if s.IsLoaded then s:Play() else s.Loaded:Once(function() s:Play() end) end
    game:GetService("Debris"):AddItem(holder,life or 5)
end
street.oneShot=oneShot
local function tracer(origin,hitPos,hit,normal,hitPart,extra,quiet,kind)
    local d=hitPos-origin
    local dist=d.Magnitude
    if dist<.2 then return end
    if not extra then
        oneShot(GUNSHOT[kind or "pistol"] or GUNSHOT.pistol,origin,quiet and .35 or 1.6,.96+math.random()*.08,kind=="tigr" and 1400 or 800,5)
    end
    if extra and G.quality<3 then return end
    local len=math.min(5,dist)
    local p=Instance.new("Part")
    p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
    p.Material=Enum.Material.Neon p.Color=Color3.fromRGB(255,214,150) p.Transparency=.15
    p.Size=Vector3.new(.07,.07,len)
    local dir=d.Unit
    p.CFrame=CFrame.lookAt(origin+dir*len/2,hitPos)
    p.Parent=workspace
    local time=math.max(.03,dist/1100)
    local tw=tweens:Create(p,TweenInfo.new(time,Enum.EasingStyle.Linear),{CFrame=CFrame.lookAt(hitPos-dir*len/2,hitPos+dir)})
    tw:Play()
    task.delay(time,function()
        p:Destroy()
        if hit then
            impact(hitPos,normal,hitPart)
            if not extra or math.random()<.3 then
                local m=hitPart and hitPart:IsA("BasePart") and hitPart.Material
                local flesh=hitPart and hitPart.Parent and (hitPart.Parent:FindFirstChildOfClass("Humanoid") or (hitPart.Parent.Parent and hitPart.Parent.Parent:FindFirstChildOfClass("Humanoid")))
                local kindOf=flesh and "flesh" or (m==Enum.Material.Glass and "glass") or ((m==Enum.Material.Metal or m==Enum.Material.DiamondPlate or m==Enum.Material.CorrodedMetal or (hitPart and hitPart:IsA("MeshPart"))) and "metal")
                    or ((m==Enum.Material.Wood or m==Enum.Material.WoodPlanks) and "wood") or "concrete"
                local list=STRIKE[kindOf]
                oneShot(list[math.random(1,#list)],hitPos,.75,.95+math.random()*.1,260,3)
            end
        end
    end)
end
-- Resolve only local traffic and pedestrians. Spread, walls and accepted rounds come from the server.
function street.confirm(origin,hitPos,hit,extra,quiet,params,kind)
        local delta=hitPos-origin
        if delta.Magnitude<.01 then return end
        local d=delta.Unit
        local own=workspace:Raycast(origin,delta+d*.025,params)
        tracer(origin,own and own.Position or hitPos,hit or own~=nil,own and own.Normal,own and own.Instance,extra,quiet,kind)
        -- Cars take bullets too: glass breaks and enough hits set them on fire.
        if own and own.Instance then
            local handled,boom=flow:shot(own.Instance,own.Position)
            if not handled then
                for _,cop in ipairs(street.cops) do
                    if cop.model and own.Instance:IsDescendantOf(cop.model) then
                        cop.guns=cop.guns or {hp=20}
                        boom=G.carShot(cop.model,own.Instance,own.Position,cop.guns)
                        if boom then cop.dead=true cop.parked=true if cop.siren then cop.siren:Stop() end end
                        break
                    end
                end
            end
            if boom then oneShot(138533090376585,own.Position,2.2,.9,1400,7) end
        end
        local model=own and own.Instance:FindFirstAncestorOfClass("Model")
        if model and model:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(model) and model:IsDescendantOf(ny) then
            pcall(Peds.hit,model,d*38+Vector3.new(0,9,0))
            street.hitFlash=os.clock()+.15
        end

end
if armsRemote then
    armsRemote.OnClientEvent:Connect(function(op,uid,origin,hitPos,hit,struck,extra,quiet)
        if op=="blast" then
            if (camera.CFrame.Position-origin).Magnitude>380 then return end
            local flash=Instance.new("Part")
            flash.Shape=Enum.PartType.Ball flash.Anchored=true flash.CanCollide=false flash.CanTouch=false flash.CanQuery=false
            flash.Position=origin flash.Material=Enum.Material.Neon flash.Color=Color3.fromRGB(255,176,77)
            flash.Size=Vector3.one flash.Transparency=.2 flash.Parent=workspace
            tweens:Create(flash,TweenInfo.new(.33),{Size=Vector3.one*hitPos,Transparency=1}):Play()
            game:GetService("Debris"):AddItem(flash,.5)
            if G.quality>1 then impact(origin) end
            if uid==player.UserId then
                local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Exclude
                params.FilterDescendantsInstances={player.Character,ny}
                for _,a in ipairs(flow.cars) do
                    if not a.obj or a.wreck then continue end
                    local delta=a.obj:GetPivot().Position+Vector3.new(0,1.8,0)-origin
                    if delta.Magnitude>hitPos+4 then continue end
                    local obstruction=workspace:Raycast(origin,delta,params)
                    if obstruction and not obstruction.Instance:IsDescendantOf(a.obj) then continue end
                    a.guns=a.guns or {}
                    a.guns.hp=(a.guns.hp or 16)-math.floor(21*math.max(0,1-math.max(0,delta.Magnitude-4)/hitPos))
                    local target=obstruction and obstruction.Instance or a.obj.PrimaryPart
                    if target then flow:shot(target,origin) end
                end
            end
            oneShot(hitPos>=18 and 138533090376585 or EXPLODE[math.random(1,#EXPLODE)],origin,2.4,.94+math.random()*.1,1400,7)
            pcall(Peds.panic,"blast",origin,workspace:GetServerTimeNow()+9)
            return
        end
        if op=="catalog" then if G.openCatalog then G.openCatalog() end return end
        if op=="melee" and typeof(uid)=="number" and typeof(origin)=="Vector3" then
            local a=Instance.new("Part") a.Anchored=true a.CanCollide=false a.CanQuery=false a.Transparency=1 a.Size=Vector3.new(.2,.2,.2)
            a.CFrame=CFrame.new(origin+Vector3.new(0,1.5,0)) a.Parent=workspace
            local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/smoke_main.dds" e.Rate=0
            e.Color=ColorSequence.new(Color3.fromRGB(200,196,188)) e.Size=NumberSequence.new(.6,1.8) e.Lifetime=NumberRange.new(.3,.6)
            e.Speed=NumberRange.new(3,7) e.Transparency=NumberSequence.new(.3,1) e.Parent=a e:Emit(10)
            game:GetService("Debris"):AddItem(a,1)
            oneShot(109316755832781,origin,1,.92+math.random()*.12,160,3)
            if uid==player.UserId then street.hitFlash=os.clock()+.15 end
            return
        end
        if op=="taser" and typeof(origin)=="Vector3" and typeof(hitPos)=="Vector3" then
            oneShot(GUNSHOT.taser,origin,1.2,1,200,3)
            -- Two thin wires to the target, crackling blue.
            for k=-1,1,2 do
                local d=hitPos-origin
                local w=Instance.new("Part") w.Anchored=true w.CanCollide=false w.CanQuery=false w.Material=Enum.Material.Neon
                w.Color=Color3.fromRGB(120,190,255) w.Size=Vector3.new(.03,.03,d.Magnitude)
                w.CFrame=CFrame.lookAt(origin+d/2,hitPos)*CFrame.new(k*.06,0,0) w.Parent=workspace
                game:GetService("Debris"):AddItem(w,.8)
            end
            if struck and uid==player.UserId then street.hitFlash=os.clock()+.3 end
            return
        end
        if op=="volley" and typeof(origin)=="Vector3" and type(hitPos)=="table" then
            local mine=uid==player.UserId
            local dist=(camera.CFrame.Position-origin).Magnitude
            if not mine and dist>700 then return end
            local params
            if mine then
                params=RaycastParams.new()
                params.FilterDescendantsInstances=player.Character and {player.Character,ny} or {ny}
            end
            for i,entry in ipairs(hitPos) do
                if mine then
                    street.confirm(origin,entry[1],entry[2],i>1,hit,params,struck)
                    if entry[3] then street.hitFlash=os.clock()+.15 end
                elseif i==1 or (G.quality>=3 and dist<170) then
                    tracer(origin,entry[1],entry[2],nil,nil,i>1,hit,struck)
                end
            end
            pcall(Peds.panic,mine and "me" or "shot"..tostring(uid),origin,workspace:GetServerTimeNow()+8)
        end
    end)
end
function street.clearInput()
    table.clear(aimTouches)
    street.aiming=false street.firing=false street.mouseFire=false
end
input.WindowFocusReleased:Connect(street.clearInput)
function street.release()
    if street.shoulder and street.shoulder.Parent and street.shoulderRest then street.shoulder.C0=street.shoulderRest end
    street.shoulder=nil street.shoulderRest=nil
    if street.ik then for _,a in ipairs(street.ik) do a:Destroy() end end
    street.ik=nil street.lastTool=nil street.ads=0
end
function street.pose(hum,hrp,t,dt)
    local melee=t:GetAttribute("Melee") or t:GetAttribute("Kind")=="grenade"
    local long=t:GetAttribute("Long")
    if t~=street.lastTool then
        street.release() street.lastTool=t
        local c=hum.Parent
        street.ik={}
        if not melee and c:FindFirstChild("RightHand") and c:FindFirstChild("RightUpperArm") then
            local function chain(side,parent,off)
                local hand=c:FindFirstChild(side.."Hand") local upper=c:FindFirstChild(side.."UpperArm")
                if not hand or not upper or not parent then return end
                local goal=Instance.new("Attachment") goal.Name="NYDHold" goal.Position=off goal.Parent=parent
                local ik=Instance.new("IKControl")
                ik.Name="NYD"..side ik.Type=Enum.IKControlType.Position ik.ChainRoot=upper ik.EndEffector=hand
                ik.Target=goal ik.SmoothTime=.055 ik.Weight=0 ik.Priority=side=="Right" and 2 or 1 ik.Parent=hum
                table.insert(street.ik,goal) table.insert(street.ik,ik)
            end
            chain("Right",hrp,Vector3.new(.65,1,-1.45))
            chain("Left",t:FindFirstChild("Handle"),long and Vector3.new(-.07,.15,-1) or Vector3.new(-.15,-.04,-.08))
        end
    end
    local aim=street.aiming and not melee and not t:GetAttribute("LoadingUntil")
    street.ads+=( (aim and 1 or 0)-street.ads)*(1-math.exp(-dt*15))
    local a=street.ads
    if street.ik[1] and street.ik[1].Parent then
        local lift=CFrame.Angles(street.pitch,0,0)
        local d=long and 1.15 or 1.78
        street.ik[1].Position=Vector3.new(.79-.36*a,.81+.32*a,0)+lift*Vector3.new(0,0,-d)
        street.ik[2].Weight=a*.93
        if street.ik[4] then street.ik[4].Weight=(long and .75 or 0)+(long and .24 or .97)*a end
    end
    return a
end
street.mags={} street.reserve={}
local function magOf(t)
    local k=t:GetAttribute("Kind")
    street.mags[k]=t:GetAttribute("Rounds") or 0
    street.reserve[k]=t:GetAttribute("Stock") or 0
    street.reloadTime=t:GetAttribute("Reload") or 1
    street.reloadUntil=os.clock()+((t:GetAttribute("LoadingUntil") or 0)-workspace:GetServerTimeNow())
    street.reloadStart=street.reloadUntil-street.reloadTime
    return k
end
local function reload()
    local t=pistolTool()
    if not t or street.menu or t:GetAttribute("Melee") or t:GetAttribute("LoadingUntil") then return end
    if (t:GetAttribute("Stock") or 0)<=0 or (t:GetAttribute("Rounds") or 0)>=(t:GetAttribute("Mag") or 0) then return end
    if os.clock()<(street.reloadAt or 0) then return end
    street.reloadAt=os.clock()+.33 armsRemote:FireServer("reload",nil,nil,nil,t)
end
local function fire()
    if not street.on or street.menu or player:GetAttribute("InStore") or player:GetAttribute("InApartment") then return end
    local current=pistolTool()
    if not current or workspace:GetServerTimeNow()<(current:GetAttribute("LockUntil") or 0) then return end
    if current:GetAttribute("LoadingUntil") and not current:GetAttribute("Shells") then return end
    local held=current
    local ch,hrp=character()
    if not held or not hrp then return end
    local rate=held:GetAttribute("Rate") or .2
    if os.clock()-street.shotAt<rate then return end
    if held:GetAttribute("Melee") then
        street.shotAt=os.clock() street.swing=os.clock()
        -- swing: the saw bites, the baton whooshes (R48)
        local chain=held:GetAttribute("Kind")=="chainsaw"
        if not chain then oneShot(132176641904643,hrp.Position,.9,.95+math.random()*.1,180,3)
        elseif os.clock()>(street.sawAt or 0) then street.sawAt=os.clock()+.85 oneShot(133850299035625,hrp.Position,1.2,1,220,3) end
        armsRemote:FireServer("fire",hrp.Position,camera.CFrame.LookVector,false,held)
        return
    end
    local k=magOf(held)
    if street.mags[k]<=0 then reload() return end
    street.shotAt=os.clock()
    local muzzle=held:FindFirstChild("Muzzle",true)
    local origin=muzzle and muzzle.WorldPosition or hrp.Position+Vector3.new(0,1.5,0)
    -- Shooter aiming: the shot goes where the crosshair (screen centre) points.
    local view=camera.CFrame
    local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Exclude params.FilterDescendantsInstances={ch,ny}
    local aim=workspace:Raycast(view.Position,view.LookVector*(held:GetAttribute("Range") or 420),params)
    local target=aim and aim.Position or view.Position+view.LookVector*(held:GetAttribute("Range") or 420)
    local dir=(target-origin)
    if dir.Magnitude<.5 then return end
    armsRemote:FireServer("fire",origin,dir.Unit,(street.ads or 0)>.6,held)
    local kick=held:GetAttribute("Kick") or .018
    street.pitch=math.clamp((street.pitch or 0)+kick,-1.25,1.2)
    street.yaw=(street.yaw or 0)+(math.random()-.5)*kick*.4
    local flash=held:FindFirstChild("Flash",true)
    if flash then flash.Brightness=6 task.delay(.05,function() flash.Brightness=0 end) end

end
local function setFoot(on)
    if street.on==on then return end
    street.on=on
    if rig and rig.skin and rig.skin.swingDoor then rig.skin:swingDoor("L") end
    if on and damageUi then damageUi(nil) end
    exitButton.AnchorPoint=Vector2.new(on and .5 or 1,0)
    exitButton.Position=on and UDim2.new(.5,0,0,75) or UDim2.new(1,-18,0,168)
    stick,rt,lt,drag=0,0,0,nil table.clear(down)
    street.clearInput()
    local _,_,h=character()
    if on then
        if h then camera.CameraSubject=h end
        camera.CameraType=Enum.CameraType.Custom
        player.CameraMode=Enum.CameraMode.Classic
        player.CameraMaxZoomDistance=26 player.CameraMinZoomDistance=6
        if controlsRef then controlsRef:Enable() end
        table.clear(down) drag=nil
        ui:visit(true)
        ui:message("H — В МАШИНУ   •   Q — СМЕНА   •   B — АРСЕНАЛ",2.4,now)
    else
        if h then pcall(function() h:UnequipTools() end) h.AutoRotate=true h.CameraOffset=Vector3.zero end
        input.MouseBehavior=Enum.MouseBehavior.Default
        camera.FieldOfView=70
        street.release() street.scripted=false street.firing=false street.mouseFire=false table.clear(aimTouches)
        if controlsRef then controlsRef:Disable() end
        camera.CameraType=Enum.CameraType.Scriptable
        ui:visit(false)
        table.clear(down) flow.protect=flow.time+1.2 setMode()
    end
end
local function footAction()
    if street.on then footRemote:FireServer("enter")
    elseif not garage and not visiting and not trial.active and not trial.bench and math.abs(v.speed)<4 then footRemote:FireServer("exit") end
end
exitButton.Activated:Connect(footAction)
-- Quick select. Keep tap/Q for cycling, hold the button or press B for direct access.
do
    local pick,started,skip
    local function hide()
        if pick then pick:Destroy() pick=nil street.menu=false street.mouseFire=false street.firing=false end
    end
    local function open()
        if pick then hide() return end
        if not street.on or street.menu or player:GetAttribute("InStore") or player:GetAttribute("InApartment") then return end
        street.menu=true street.clearInput()
        pick=Instance.new("ScreenGui") pick.DisplayOrder=119 pick.Name="NYDLoadout" pick.ResetOnSpawn=false pick.Parent=player:WaitForChild("PlayerGui")
        local base=Instance.new("TextButton") base.Text="" base.BackgroundTransparency=.45 base.BackgroundColor3=Color3.new() base.Size=UDim2.fromScale(1,1) base.Parent=pick
        base.Activated:Connect(hide)
        local list=Instance.new("ScrollingFrame") list.Size=UDim2.new(.92,0,.8,0) list.AnchorPoint=Vector2.new(.5,.5) list.Position=UDim2.fromScale(.5,.5)
        list.BackgroundColor3=Color3.fromRGB(18,23,32) list.ScrollBarThickness=4 list.BorderSizePixel=0 list.Parent=base
        local limit=Instance.new("UISizeConstraint") limit.MaxSize=Vector2.new(570,546) limit.Parent=list
        local all=arsenal() local row=0
        local function add(name,t)
            local b=Instance.new("TextButton") b.Text="   "..name b.Font=Enum.Font.GothamBold b.TextSize=15 b.TextXAlignment=Enum.TextXAlignment.Left
            b.BackgroundColor3=Color3.fromRGB(34,44,56) b.TextColor3=Color3.fromRGB(220,237,247)
            b.Size=UDim2.new(1,-20,0,45) b.Position=UDim2.fromOffset(8,8+row*50) b.Parent=list b.BorderSizePixel=0
            local rad=Instance.new("UICorner") rad.Parent=b
            b.Activated:Connect(function()
                local _,_,h=character()
                if h then h:UnequipTools() if t and t.Parent then h:EquipTool(t) end end
                hide()
            end)
            row+=1
        end
        add("УБРАТЬ ОРУЖИЕ")
        for _,k in ipairs(ORDER) do
            local t=all[k]
            if t then add(t:GetAttribute("Title")..(t:GetAttribute("Melee") and "" or string.format("     %d / %d",t:GetAttribute("Rounds") or 0,t:GetAttribute("Stock") or 0)),t) end
        end
        list.CanvasSize=UDim2.fromOffset(0,14+50*row)
    end
    gunButton.InputBegan:Connect(function(io)
        if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then
            started=io skip=false
            task.delay(.38,function() if started==io and io.UserInputState~=Enum.UserInputState.End then skip=true open() end end)
        end
    end)
    input.InputEnded:Connect(function(io) if io==started then started=nil end end)
    gunButton.Activated:Connect(function() if not skip then toggleGun() end end)
    input.InputBegan:Connect(function(io,used) if not used and io.KeyCode==Enum.KeyCode.B then open() end end)
    player:GetAttributeChangedSignal("OnFoot"):Connect(hide)
    player:GetAttributeChangedSignal("InStore"):Connect(hide)
    street.hidePicker=hide
end

local function over(button,pos)
    local a,s=button.AbsolutePosition,button.AbsoluteSize
    return button.Visible and pos.X>=a.X and pos.X<=a.X+s.X and pos.Y>=a.Y and pos.Y<=a.Y+s.Y
end
local function firingTouches() for _,t in pairs(aimTouches) do if t.fire then return true end end return false end
fireButton.InputBegan:Connect(function(io)
    if io.UserInputType==Enum.UserInputType.Touch then
        local t=aimTouches[io] or {last=Vector2.new(io.Position.X,io.Position.Y)}
        t.fire=true aimTouches[io]=t
        street.firing=true
        fire()
    elseif io.UserInputType==Enum.UserInputType.MouseButton1 then fire() end
end)
input.TouchStarted:Connect(function(touch)
    if aimTouches[touch] then return end
    if street.menu or player:GetAttribute("InStore") or player:GetAttribute("InApartment") or not street.on or not pistolTool() then return end
    local pos=Vector2.new(touch.Position.X,touch.Position.Y)
    if pos.X<camera.ViewportSize.X*.38 then return end -- left side belongs to the move stick
    if over(gunButton,pos) or over(exitButton,pos) or over(aimButton,pos) or over(reloadButton,pos) then return end
    aimTouches[touch]={last=pos,fire=over(fireButton,pos)}
    street.firing=firingTouches()
end)
input.TouchMoved:Connect(function(touch)
    local t=aimTouches[touch]
    if not t then return end
    local pos=Vector2.new(touch.Position.X,touch.Position.Y)
    local delta=pos-t.last t.last=pos
    local k=(street.aiming and .0032 or .0062)
    street.yaw=(street.yaw or 0)-delta.X*k
    street.pitch=math.clamp((street.pitch or 0)-delta.Y*k,-1.25,1.2)
end)
input.TouchEnded:Connect(function(touch) aimTouches[touch]=nil street.firing=firingTouches() end)
input.InputChanged:Connect(function(io)
    if street.on and street.scripted and io.UserInputType==Enum.UserInputType.MouseMovement then
        local k=street.aiming and .0022 or .0042
        street.yaw=(street.yaw or 0)-io.Delta.X*k
        street.pitch=math.clamp((street.pitch or 0)-io.Delta.Y*k,-1.25,1.2)
    end
end)
aimButton.Activated:Connect(function() street.aiming=not street.aiming end)
reloadButton.Activated:Connect(reload)
input.InputBegan:Connect(function(io,processed)
    if processed or not ready or street.menu or player:GetAttribute("InStore") or player:GetAttribute("InApartment") then return end
    if io.KeyCode==Enum.KeyCode.H or io.KeyCode==Enum.KeyCode.DPadDown then footAction()
    elseif io.KeyCode==Enum.KeyCode.Q or io.KeyCode==Enum.KeyCode.ButtonX then toggleGun()
    elseif io.KeyCode==Enum.KeyCode.R and street.on then reload()
    elseif street.on and (io.UserInputType==Enum.UserInputType.MouseButton1 or io.KeyCode==Enum.KeyCode.ButtonR2) then street.mouseFire=true fire()
    elseif street.on and (io.UserInputType==Enum.UserInputType.MouseButton2 or io.KeyCode==Enum.KeyCode.ButtonL2) then street.aiming=true end
end)
input.InputEnded:Connect(function(io)
    if io.UserInputType==Enum.UserInputType.MouseButton2 or io.KeyCode==Enum.KeyCode.ButtonL2 then street.aiming=false end
    if io.UserInputType==Enum.UserInputType.MouseButton1 or io.KeyCode==Enum.KeyCode.ButtonR2 then street.mouseFire=false end
end)
if footRemote then
    footRemote.OnClientEvent:Connect(function(op,kind,fine)
        if op=="note" then
            ui:message(tostring(kind),3.2,now)
            return
        end
        if op=="takecar" then
            -- Bought or owned at ALDERMONT MOTORS: the car waits at the curb and you get straight in.
            local i,at=tonumber(kind),fine
            if i and Motors[i] and typeof(at)=="Vector3" then
                index=i paint=Motors[i].color or 1
                spawn()
                place({x=at.X,y=0,z=at.Z,yaw=math.pi/2})
                task.delay(.4,function() footRemote:FireServer("hijack",at) end)
                ui:message("ВАША "..(Motors[i].title or Motors[i].name).." "..(Motors[i].series or "").."  •  ХОРОШЕЙ ДОРОГИ",3.2,now)
            end
            return
        end
        if op=="busted" then
            setFoot(false)
            for _,cop in ipairs(street.cops) do if cop.model then cop.model:Destroy() end if cop.siren then cop.siren:Destroy() end end
            table.clear(street.cops)
            spawn()
            launch(false)
            ui:message((kind=="wasted" and "ВЫ ПОГИБЛИ" or "ВАС ПОЙМАЛИ").."   •   ШТРАФ $"..tostring(fine or 0),4,now)
        end
    end)
end
player:GetAttributeChangedSignal("OnFoot"):Connect(function() setFoot(player:GetAttribute("OnFoot")==true) end)
player.CharacterAdded:Connect(function()
    street.clearInput() street.release()
    street.reserve={} street.mags={} street.reloadUntil=0
end)
-- Police cars: driven by the same physics as the player, steered over the Midtown grid.
local grid={xs={},zs={}}
for _,e in ipairs(R.links) do
    if math.abs(e.dx)<.01 then grid.xs[#grid.xs+1]={x=e.a.x,z0=math.min(e.a.z,e.b.z),z1=math.max(e.a.z,e.b.z)}
    elseif math.abs(e.dz)<.01 then grid.zs[#grid.zs+1]={z=e.a.z,x0=math.min(e.a.x,e.b.x),x1=math.max(e.a.x,e.b.x)} end
end
local function waypoint(px,pz,tx,tz)
    -- Manhattan steering: stay on the avenue/street we are on, turn at the crossing nearest the target.
    local e=R.near(px,pz)
    if not e then return tx,tz end
    if math.abs(e.dx)<.2 then -- on an avenue (north-south)
        local best,bz=nil,1e9
        for _,s in ipairs(grid.zs) do
            if e.a.x>=s.x0-5 and e.a.x<=s.x1+5 and math.abs(s.z-tz)<bz then best,bz=s,math.abs(s.z-tz) end
        end
        if best and math.abs(pz-best.z)>30 then return e.a.x,best.z end
        return tx,best and best.z or tz
    else
        local best,bx=nil,1e9
        for _,s in ipairs(grid.xs) do
            if e.a.z>=s.z0-5 and e.a.z<=s.z1+5 and math.abs(s.x-tx)<bx then best,bx=s,math.abs(s.x-tx) end
        end
        if best and math.abs(px-best.x)>30 then return best.x,e.a.z end
        return best and best.x or tx,tz
    end
end
local copSpec=setmetatable({top=300,accel=50,grip=1.08},{__index=Motors[3]})
local function spawnCop(tx,tz)
    local best,bd=nil,0
    for _=1,12 do
        local s=grid.xs[math.random(#grid.xs)]
        local z=math.clamp(tz+(math.random()<.5 and -1 or 1)*math.random(240,420),s.z0+20,s.z1-20)
        local d=(s.x-tx)^2+(z-tz)^2
        if d>180^2 and d<600^2 and (not best or math.abs(d-330^2)<bd) then best,bd={x=s.x,z=z},math.abs(d-330^2) end
    end
    if not best then return end
    local yaw=math.atan2(tx-best.x,-(tz-best.z))
    local cv=D.start({x=best.x,y=0,z=best.z,yaw=yaw})
    local m=(G.trafficModel3 and G.trafficModel3("police_t3",0x0F1113)) or (G.trafficModel and (G.trafficModel("challenger_skin",0x0E1014,1) or G.trafficModel("gourami_lod",0x15181F,.92)))
    if not m then return end
    -- The imported cruiser's own roof bar gives way to the working light bar below.
    local meta=G.V3 and G.V3.police_t3
    if meta then
        for _,p in ipairs(m:GetChildren()) do
            if p:IsA("BasePart") and p.Name:match("^SX") and (m:GetPivot():PointToObjectSpace(p.Position).Y>meta.dims.height*.84) then p:Destroy() end
        end
    end
    for _,p in ipairs(m:GetChildren()) do
        local panel=p:IsA("BasePart") and p:GetAttribute("Panel")
        if panel=="DL" or panel=="DR" then p.Color=Color3.fromRGB(236,238,240) end
    end
    local box,size=m:GetBoundingBox()
    local base=m:GetPivot()
    local rel=base:ToObjectSpace(box)
    -- Full-width light bar: black housing, four lenses (red, red, blue, blue) and a white takedown light.
    local lights={}
    local roof=base*rel*CFrame.new(0,size.Y/2+.05,.6)
    local housing=Instance.new("Part")
    housing.Anchored=true housing.CanCollide=false housing.CanQuery=false housing.Material=Enum.Material.Metal
    housing.Color=Color3.fromRGB(18,18,20) housing.Size=Vector3.new(math.min(5.4,size.X*.72),.32,1.1) housing.CFrame=roof
    housing.Parent=m
    local w=housing.Size.X
    for i=1,4 do
        local col=i<=2 and Color3.fromRGB(255,36,36) or Color3.fromRGB(40,90,255)
        local p=Instance.new("Part")
        p.Anchored=true p.CanCollide=false p.CanQuery=false p.CastShadow=false p.Material=Enum.Material.Neon
        p.Size=Vector3.new(w/4-.12,.36,1) p.Color=col p.Name="Lens"..i
        p.CFrame=roof*CFrame.new((i-2.5)*w/4,.06,0)
        local l=Instance.new("PointLight") l.Color=col l.Range=24 l.Brightness=0 l.Parent=p
        p.Parent=m lights[i]={part=p,light=l,red=i<=2}
    end
    local take=Instance.new("Part")
    take.Anchored=true take.CanCollide=false take.CanQuery=false take.Material=Enum.Material.Neon take.Color=Color3.fromRGB(255,255,240)
    take.Size=Vector3.new(.5,.2,.08) take.CFrame=roof*CFrame.new(0,.02,-.56) take.Parent=m
    m.Name="PoliceCar" m.Parent=scene
    local siren=sound(1,8,.9,m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"),true)
    table.insert(street.cops,{v=cv,model=m,lights=lights,siren=siren,stuck=0,back=0,serial=0,offset=m:GetPivot():Inverse()})
end
-- Keep police reports out of the render hot path. The cover test runs at most twice a second.
function street.visibleFrom(from,observer)
    local target=Vector3.new(v.x,v.y+2.6,v.z)
    if street.on then
        local _,r=character()
        if not r then return false end
        target=r.Position+Vector3.new(0,1.3,0)
    end
    local omit={vehicles,observer,ny}
    if player.Character then table.insert(omit,player.Character) end
    local patrol=workspace:FindFirstChild("MidtownPatrol")
    if patrol then table.insert(omit,patrol) end
    local params=RaycastParams.new() params.FilterDescendantsInstances=omit
    return workspace:Raycast(from,target-from,params)==nil
end
local function copsTick(dt,tx,tz,footOn)
    local n=math.clamp(player:GetAttribute("Wanted") or 0,0,5)
    if n~=street.stars then
        if street.stars==0 and n>0 then street.spawnAt=now+7 end
        street.stars=n
        starLabel.Text=n>0 and (string.rep("★",n)..string.rep("☆",5-n)) or ""
    end
    local want=n==0 and 0 or math.min(n,4) -- same chase on every graphics setting
    local chasing,parked=0,0
    for i=#street.cops,1,-1 do
        local cop=street.cops[i]
        local d2=(cop.v.x-tx)^2+(cop.v.z-tz)^2
        if n==0 or d2>(cop.parked and 520 or 900)^2 or cop.lost or
            (cop.parked and parked>=4) or (not cop.parked and chasing>=want) then
            if cop.siren then cop.siren:Destroy() end
            cop.model:Destroy() table.remove(street.cops,i)
        elseif cop.parked then parked+=1
        else chasing+=1 end
    end
    if chasing<want and now>street.spawnAt then street.spawnAt=now+4 spawnCop(tx,tz) end
    local near=false
    local check=now>=(street.scanAt or 0) and now-street.seenAt>2
    if check then street.scanAt=now+.5 end
    for _,cop in ipairs(street.cops) do
        if cop.dead then
            for _,l in ipairs(cop.lights) do l.part.Transparency=.8 l.light.Brightness=0 end
            continue
        end
        local cv=cop.v
        local dx,dz=tx-cv.x,tz-cv.z
        local dist=math.sqrt(dx*dx+dz*dz)
        local gx,gz=tx,tz
        if dist>150 then gx,gz=waypoint(cv.x,cv.z,tx,tz) end
        local turn=D.turn(math.atan2(gx-cv.x,-(gz-cv.z))-cv.yaw)
        local target=math.max(40,170-math.min(120,math.abs(turn)*300))
        if dist<70 and not footOn then target=math.max(target,math.abs(v.speed)+25) end
        -- Close to a walking or stopped suspect the patrol pulls up and the officers get out.
        local slow=footOn or math.abs(v.speed)<25
        if cop.parked or (dist<45 and slow) then
            target=0
            if not cop.parked and math.abs(cv.speed)<5 then
                cop.parked=true
                footRemote:FireServer("deploy",Vector3.new(cv.x,cv.y,cv.z))
                if G.trafficDoor and cop.model then
                    -- both front doors swing open as the officers jump out
                    task.spawn(function()
                        for i=1,10 do
                            if not cop.model or not cop.model.Parent then return end
                            G.trafficDoor(cop.model,"L",i*.1) G.trafficDoor(cop.model,"R",i*.1)
                            task.wait(.03)
                        end
                    end)
                end
            end
        end
        local gas=math.clamp((target-cv.speed)/8,-1,1)
        local steer=math.clamp(turn*4.2,-1,1)
        if cop.back>0 then cop.back-=dt gas=-1 steer=-steer
        elseif math.abs(cv.speed)<3 and gas>.3 then cop.stuck+=dt if cop.stuck>1.4 then cop.back=1.1 cop.stuck=0 end
        else cop.stuck=0 end
        local steps=math.max(1,math.floor(dt*90+.5))
        for _=1,steps do
            if not D.step(R,copSpec,cv,gas,steer,false,dt/steps) then cop.lost=true break end
        end
        -- Rams: both cars take the hit through the normal crash model.
        if not footOn and v.cool<=0 and dist<26 then
            local a={x=cv.x,y=cv.y,z=cv.z,yaw=cv.yaw,velocity=cv.speed,cool=0}
            local closing=math.abs(cv.speed-v.speed*math.cos(v.yaw-cv.yaw))
            if D.contact(v,a,0,0) then
                local u,w=math.sin(cv.yaw),math.cos(cv.yaw)
                local ox,oz=v.x-cv.x,v.z-cv.z
                local lx,lf=ox*w+oz*u,-(ox*u-oz*w)
                D.impact(cv,math.max(20,closing),math.clamp(lx/4,-1,1),math.clamp(lf/8,-1,1),"car")
                cv.speed=cv.speed*.35
            end
        end
        if cv.serial~=cop.serial then
            cop.serial=cv.serial
            local d={cv.front or 0,cv.front or 0,cv.damage[3] or 0,cv.damage[4] or 0,cv.rear or 0,cv.rear or 0}
            local fwd=Vector3.new(math.sin(cv.yaw),0,-math.cos(cv.yaw))
            pcall(G.wreckTraffic,cop.model,d,fwd*cv.speed*.4,math.clamp((cv.hit and cv.hit.force or .5),.2,1),Vector3.new(cv.x,cv.y+2,cv.z)+fwd*(cv.hit and cv.hit.f or 1)*7)
        end
        -- Strobe pattern: double flash red, double flash blue.
        local beat=math.floor(now*10)%8
        local redOn=beat==0 or beat==2
        local blueOn=beat==4 or beat==6
        for _,l in ipairs(cop.lights) do
            local on=(l.red and redOn) or (not l.red and blueOn)
            l.part.Transparency=on and 0 or .72 l.light.Brightness=on and 3.4 or 0
        end
        cop.model:PivotTo(C(cv.x,cv.y+.055,cv.z)*A(0,-cv.yaw,0)*A(math.atan(cv.grade),0,0))
        if check and not near and not cop.parked and dist<240 then
            near=street.visibleFrom(Vector3.new(cv.x,cv.y+3.7,cv.z),cop.model)
        end
    end
    if near then street.seenAt=now footRemote:FireServer("seen") end
end
local cashPop=Instance.new("TextLabel")
cashPop.AnchorPoint=Vector2.new(0,0) cashPop.Position=UDim2.new(0,30,0,280) cashPop.Size=UDim2.fromOffset(190,26) cashPop.TextXAlignment=Enum.TextXAlignment.Left
cashPop.BackgroundTransparency=1 cashPop.Font=Enum.Font.GothamBlack cashPop.TextSize=20 cashPop.TextColor3=Color3.fromRGB(120,255,150)
cashPop.TextStrokeTransparency=.4 cashPop.Text="" cashPop.TextTransparency=1 cashPop.Parent=hud
local lastCash=player:GetAttribute("Cash")
player:GetAttributeChangedSignal("Cash"):Connect(function()
    local cash=player:GetAttribute("Cash") or 0
    if lastCash and cash>lastCash then
        cashPop.Text="+$"..tostring(math.floor(cash-lastCash))
        cashPop.TextTransparency=0
        game:GetService("TweenService"):Create(cashPop,TweenInfo.new(1.6,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{TextTransparency=1}):Play()
    end
    lastCash=cash
end)
-- Police helicopter from four stars: circles overhead with a searchlight and keeps the police on you.
local heli
local function heliTick(dt,tx,tz,n)
    if n<4 or garage then
        if heli then heli.model:Destroy() heli=nil end
        return
    end
    if not heli then
        local m=Instance.new("Model") m.Name="PoliceHeli"
        local function hp(size,cf,color,mat,shape)
            local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false
            p.Size=size p.CFrame=cf p.Color=color p.Material=mat or Enum.Material.SmoothPlastic
            if shape then p.Shape=shape end p.Parent=m return p
        end
        local body=hp(Vector3.new(6,5,12),CFrame.new(),Color3.fromRGB(20,24,40),Enum.Material.Metal)
        hp(Vector3.new(5.6,3,4),CFrame.new(0,.6,-5.4),Color3.fromRGB(60,90,120),Enum.Material.Glass)
        hp(Vector3.new(6.05,1,9),CFrame.new(0,-.4,.5),Color3.fromRGB(235,238,240))
        hp(Vector3.new(1.2,1.2,12),CFrame.new(0,1,11),Color3.fromRGB(20,24,40),Enum.Material.Metal)
        hp(Vector3.new(.3,4,2.4),CFrame.new(.7,2,16.4),Color3.fromRGB(20,24,40),Enum.Material.Metal)
        for _,x in ipairs({-2.6,2.6}) do hp(Vector3.new(.3,.3,10),CFrame.new(x,-3.4,0),Color3.fromRGB(40,40,44),Enum.Material.Metal) end
        local rotor=hp(Vector3.new(30,.2,1.2),CFrame.new(0,3.2,0),Color3.fromRGB(30,30,32),Enum.Material.Metal)
        local rotor2=hp(Vector3.new(1.2,.2,30),CFrame.new(0,3.2,0),Color3.fromRGB(30,30,32),Enum.Material.Metal)
        local tail=hp(Vector3.new(.2,5,.6),CFrame.new(1,2,16.6),Color3.fromRGB(30,30,32),Enum.Material.Metal)
        local lampPart=hp(Vector3.new(1,1,1),CFrame.new(0,-2.8,-4),Color3.fromRGB(255,255,230),Enum.Material.Neon,Enum.PartType.Ball)
        local spot=Instance.new("SpotLight") spot.Face=Enum.NormalId.Front spot.Angle=28 spot.Range=180 spot.Brightness=6 spot.Color=Color3.fromRGB(255,250,225) spot.Parent=lampPart
        local beacon=hp(Vector3.new(.6,.6,.6),CFrame.new(0,-2.4,6),Color3.fromRGB(255,40,40),Enum.Material.Neon,Enum.PartType.Ball)
        m.PrimaryPart=body
        m.Parent=scene
        local rel={}
        for _,p in ipairs(m:GetChildren()) do rel[p]=p.CFrame end
        heli={model=m,rel=rel,rotor=rotor,rotor2=rotor2,tail=tail,lamp=lampPart,beacon=beacon,angle=math.random()*6.28,spin=0,x=tx+120,z=tz}
    end
    heli.angle+=dt*.35
    heli.spin+=dt*28
    local height=v.y
    if street.on then local _,r=character() if r then height=r.Position.Y end end
    local gx,gz=tx+math.cos(heli.angle)*75,tz+math.sin(heli.angle)*75
    heli.x+=(gx-heli.x)*math.min(1,dt*.8) heli.z+=(gz-heli.z)*math.min(1,dt*.8)
    local frame=CFrame.lookAt(Vector3.new(heli.x,height+115,heli.z),Vector3.new(tx,height+115,tz))*CFrame.Angles(-.12,0,0)
    for p,r in pairs(heli.rel) do
        if p==heli.rotor or p==heli.rotor2 then p.CFrame=frame*r*CFrame.Angles(0,heli.spin,0)
        elseif p==heli.tail then p.CFrame=frame*r*CFrame.Angles(heli.spin*1.6,0,0)
        elseif p==heli.lamp then p.CFrame=CFrame.lookAt((frame*r).Position,Vector3.new(tx,height,tz))
        else p.CFrame=frame*r end
    end
    heli.beacon.Transparency=math.floor(now*2)%2==0 and 0 or .8
    street.heliSeen=(street.heliSeen or 0)+dt
    if street.heliSeen>2 then
        street.heliSeen=0
        if street.visibleFrom(frame.Position,heli.model) then footRemote:FireServer("seen") end
    end
end
G.onEnterCar=function() if street.on and footRemote then footRemote:FireServer("enter") end end
-- Hijack: the traffic car becomes your car (closest model of your garage), the traffic actor leaves the street.
local hijackMap={}
for i,s in ipairs(Motors) do if s.asset then hijackMap[s.asset.."_t3"]=i hijackMap[s.asset.."_v3"]=i end end
flow.onHijack=function(a,obj)
    if not street.on then return end
    local _,hrp=character()
    if street.menu or not hrp or (hrp.Position-Vector3.new(a.x,a.y,a.z)).Magnitude>16 then return end
    local kind=obj:GetAttribute("Kit") or ""
    local pick=hijackMap[kind] or hijackMap[kind:gsub("_lod$","")] or ((a.id or 1)%4+1)
    local at={x=a.x,y=a.y,z=a.z,yaw=a.yaw}
    index=pick
    local nearest=math.huge
    local actual=G.color(obj:GetAttribute("TrafficPaint") or palette[Motors[pick].color])
    for i,hex in ipairs(palette) do
        local col=G.color(hex)
        local d=(col.R-actual.R)^2+(col.G-actual.G)^2+(col.B-actual.B)^2
        if d<nearest then nearest=d paint=i end
    end
    flow:take(a)
    spawn()
    place(at)
    flow.protect=flow.time+1.5
    footRemote:FireServer("hijack",Vector3.new(at.x,at.y,at.z))
    ui:message("УГНАНО  •  "..((Motors[pick].title or Motors[pick].name).." "..Motors[pick].series),2.6,now)
end
local runAt=0
local function runOver(hrp,x,z,yaw,speed,y)
    if y and math.abs(hrp.Position.Y-(y+3))>7 then return end -- e.g. you are upstairs in an apartment
    local lx=(hrp.Position.X-x)*math.cos(yaw)+(hrp.Position.Z-z)*math.sin(yaw)
    local lz=-(hrp.Position.X-x)*math.sin(yaw)+(hrp.Position.Z-z)*math.cos(yaw)
    if math.abs(lx)<3.8 and math.abs(lz)<8.6 and math.abs(speed)>12 and now>runAt then
        runAt=now+1.2
        local fwd=Vector3.new(math.sin(yaw),0,-math.cos(yaw))*(speed>0 and 1 or -1)
        hrp.AssemblyLinearVelocity=fwd*math.min(90,math.abs(speed)*.7)+Vector3.new(0,28,0)
        local _,_,h=character()
        if h then h:ChangeState(Enum.HumanoidStateType.FallingDown) end
        footRemote:FireServer("hitbycar",math.abs(speed))
    end
end
local shopRemote=root:WaitForChild("Shop",30)
do
local screen,draw,sel,scrollY,busy,notice,detailsY,link,currentData
local ink=Color3.fromRGB(17,22,32)
local panel=Color3.fromRGB(34,42,55)
local stone=Color3.fromRGB(168,185,201)
local paper=Color3.fromRGB(241,245,251)
local mint=Color3.fromRGB(115,236,198)
local gold=Color3.fromRGB(255,199,116)
local rose=Color3.fromRGB(248,126,133)
local function close()
    currentData=nil
    if link then link:Disconnect() link=nil end
    if screen then screen:Destroy() screen=nil end
    street.menu=false street.mouseFire=false street.firing=false
end
local function rect(parent,typeName,x,y,w,h,bg)
    local f=Instance.new(typeName) f.Size=UDim2.fromOffset(w,h) f.Position=UDim2.fromOffset(x,y)
    f.BackgroundColor3=bg or ink f.BackgroundTransparency=bg and 0 or 1 f.BorderSizePixel=0
    if bg then local r=Instance.new("UICorner") r.CornerRadius=UDim.new(0,9) r.Parent=f end
    f.Parent=parent return f
end
local function label(f,x,y,w,h,msg,col,size)
    local t=rect(f,"TextLabel",x,y,w,h)
    t.Text=msg t.TextColor3=col or paper t.Font=Enum.Font.GothamBold t.TextSize=size or 15
    t.TextXAlignment=Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd
    return t
end
local function list(f,x,y,w,h,canvas)
    local sc=rect(f,"ScrollingFrame",x,y,w,h)
    sc.CanvasSize=UDim2.fromOffset(0,canvas) sc.ScrollBarThickness=4 sc.ScrollBarImageColor3=stone
    sc.ScrollingDirection=Enum.ScrollingDirection.Y sc.Active=true return sc
end
local function request(id)
    if busy or not screen then return end
    busy=true
    local ok,res=pcall(function() return shopRemote:InvokeServer("arms",id) end)
    notice=ok and (res==true and "Готово" or ({cash="Не хватает денег",away="Подойдите к кассе",full="Уже максимум",wait="Повторите через мгновение"})[res]) or "Нет ответа"
    local got,new=pcall(function() return shopRemote:InvokeServer("catalog") end)
    busy=false
    if screen then
        if got and new and currentData and currentData.mode==new.mode then draw(new) else close() end
    end
end
draw=function(data)
    currentData=data
    local style=data.mode=="look"
    local portrait=camera.ViewportSize.X<camera.ViewportSize.Y
    local w,h=portrait and 412 or 754,portrait and 675 or 435
    screen:ClearAllChildren()
    local frame=rect(screen,"Frame",0,0,w,h,ink)
    frame.AnchorPoint=Vector2.new(.5,.5) frame.Position=UDim2.fromScale(.5,.5) frame.Active=true
    local scale=Instance.new("UIScale") scale.Parent=frame
    local function resize()
        if not screen or not scale.Parent then return end
        scale.Scale=math.max(.1,math.min(1.23,(screen.AbsoluteSize.X-14)/w,(screen.AbsoluteSize.Y-14)/h))
    end
    resize()
    if link then link:Disconnect() end
    link=screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if not screen or not frame.Parent then return end
        if (camera.ViewportSize.X<camera.ViewportSize.Y)~=portrait then draw(data) else resize() end
    end)
    label(frame,18,8,w-200,32,style and "ORLEN   /   СТИЛЬ" or "LIBERTY   /   АРСЕНАЛ",mint,18)
    label(frame,w-172,10,120,28,"$ "..data.cash,paper,17)
    local x=rect(frame,"TextButton",w-43,6,36,35,panel) x.Text="×" x.TextColor3=paper x.TextSize=23 x.Activated:Connect(close)
    local lw=portrait and w-32 or 305
    local left=list(frame,14,54,lw,portrait and 202 or 351,#data.items*59)
    local dx=portrait and 14 or 336 local dy=portrait and 271 or 54 local dw=w-dx-14
    local item=data.items[sel] or data.items[1]
    local function price(a)
        if a.active then return "Снять",mint end
        if a.owned then return "Установить",paper end
        return "$"..a.price, a.price>data.cash and rose or gold
    end
    for i,a in ipairs(data.items) do
        local row=rect(left,"TextButton",0,(i-1)*59,lw-10,54,a==item and Color3.fromRGB(42,72,76) or panel)
        row.Text=""
        local cost,col=price(a)
        label(row,12,4,lw-33,24,a.title,paper,15)
        label(row,12,27,lw-136,21,a.group,stone,13)
        local state=label(row,lw-140,27,118,21,a.active and "Надето" or a.owned and "Куплено" or cost,col,14)
        state.TextXAlignment=Enum.TextXAlignment.Right
        row.Activated:Connect(function()
            if busy then return end
            sel=i scrollY=left.CanvasPosition.Y detailsY=0 notice=nil draw(data)
        end)
    end
    left.CanvasPosition=Vector2.new(0,scrollY)
    label(frame,dx,dy,dw,26,item.title,paper,19)
    local stats=item.mag and string.format("%d × %d  •  %d патр.  •  %.2f с%s  •  %d м",item.damage,item.pellets,item.mag,item.reload,item.shells and "/шт" or "",math.floor(item.range*.28)) or ""
    if item.supply then
        stats=item.armor and ("Защита "..math.floor(data.armor).." → "..item.armor.."   •   без лечения") or "Здоровье до 100   •   броня сохраняется"
        if item.armor and data.armor>=item.armor then stats="Уже надета такая же или более прочная броня" end
    end
    if style then stats=item.group.."   /   Сохраняется в гардеробе" end
    label(frame,dx,dy+27,dw,24,stats,stone,14)
    local a=item.mag and string.format("Темп %d/мин  •  Разброс %.2f  •  Отдача %.1f",60/item.rate,item.spread*1000,item.kick*1000) or ""
    if item.clip then
        a=string.format("%d + %d   •   %d/мин   •   разброс %.2f   •   отдача %.1f",item.clip,item.stock,60/item.rate,item.spread*1000,item.kick*1000)
    end
    label(frame,dx,dy+50,dw,21,a,mint,13)
    local entries=item.mods or {}
    if style or not item.owned then entries={item} end
    local right=list(frame,dx,dy+80,dw,h-dy-114,#entries*62+2)
    if #entries==0 then label(right,0,2,dw,42,"Куплено  •  дополнительных модулей нет",stone,14) end
    for j,b in ipairs(entries) do
        local row=rect(right,"TextButton",0,(j-1)*62,dw-9,56,panel) row.Text=""
        local cost,col=price(b)
        if style and b.owned and not b.active then cost="Надеть" end
        local title=b==item and (style and "Примерочная" or "Купить") or b.title
        label(row,11,4,dw-150,24,title,paper,15)
        local sub=b.desc or (b.active and "Уже надето" or b.owned and "Из гардероба" or "Сразу после оплаты")
        label(row,11,28,dw-138,22,sub,stone,13)
        local status=label(row,dw-141,7,118,41,cost,col,15)
        status.TextXAlignment=Enum.TextXAlignment.Right
        if b.color then rect(row,"Frame",dw-182,11,32,32,Color3.fromHex(string.format("%06x",b.color))) end
        row.Activated:Connect(function()
            scrollY=left.CanvasPosition.Y detailsY=right.CanvasPosition.Y
            if not b.owned and b.price>(player:GetAttribute("Cash") or data.cash) then
                data.cash=player:GetAttribute("Cash") or data.cash
                notice="Не хватает $"..(b.price-data.cash) draw(data) return
            end
            request(b.id)
        end)
    end
    right.CanvasPosition=Vector2.new(0,detailsY)
    label(frame,15,h-30,w-30,26,data.temporary and "Временная сессия • сохранения отключены" or notice or (style and "Выберите вещь, затем купите или снимите её" or "Выбор слева   /   Модули одного типа заменяют друг друга"),gold,13)
end
function G.openCatalog()
    street.hidePicker()
    if screen then close() return end
    if busy then return end
    busy=true
    local ok,data=pcall(function() return shopRemote:InvokeServer("catalog") end)
    busy=false
    if not ok or not data or not street.on then return end
    if data.mode=="look" and player:GetAttribute("InStore") then return end
    sel=data.mode=="arms" and 4 or 1 scrollY=0 detailsY=0 notice=nil
    street.menu=true street.clearInput()
    screen=Instance.new("ScreenGui") screen.Name="NYDAtelier" screen.ResetOnSpawn=false screen.DisplayOrder=120
    screen.Parent=player:WaitForChild("PlayerGui")
    local token=screen
    draw(data)
    task.spawn(function()
        while token==screen do
            local data=currentData
            local _,r=character()
            if not r or not street.on or (data.mode=="arms" and not player:GetAttribute("InStore")) or
                (data.mode=="look" and (r.Position-Vector3.new(-10256,4,1126)).Magnitude>11) then close() break end
            local cash=player:GetAttribute("Cash")
            if not busy and cash and data.cash~=cash then
                data.cash=cash
                local current=screen:FindFirstChildOfClass("Frame")
                if current then
                    local scrolls={}
                    for _,child in ipairs(current:GetChildren()) do if child:IsA("ScrollingFrame") then table.insert(scrolls,child.CanvasPosition.Y) end end
                    scrollY=scrolls[1] or 0 detailsY=scrolls[2] or 0
                end
                draw(data)
            end
            task.wait(.25)
        end
    end)
end
end
local function streetTick(dt)
    -- Driving score turns into money (server converts and caps it).
    if score<(street.lastScore or 0) then street.lastScore=score end
    street.bank=(street.bank or 0)+(score-(street.lastScore or 0))
    street.lastScore=score
    if now>(street.payAt or 0) and street.bank>=60 and footRemote then
        street.payAt=now+2.5
        local points=math.min(4000,math.floor(street.bank/10)*10)
        footRemote:FireServer("earn",points)
        street.bank-=points
    end
    local onFoot=street.on
    local held
    local outside=onFoot and not street.menu and not player:GetAttribute("InStore") and not player:GetAttribute("InApartment")
    if outside then held=pistolTool() end
    local touch=input.TouchEnabled
    exitButton.Visible=ready and not garage and not visiting and not onFoot and math.abs(v.speed)<4 and not trial.active and not trial.bench
    if G.enterPrompt then G.enterPrompt.Enabled=outside end
    if onFoot then
        local _,hrpRun=character()
        if hrpRun then
            exitButton.Visible=outside and (hrpRun.Position-Vector3.new(v.x,v.y,v.z)).Magnitude<=16
            for _,a in ipairs(flow.cars) do
                if a.obj and not (a.hidden and flow.time<a.hidden) and (a.x-hrpRun.Position.X)^2+(a.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,a.x,a.z,a.yaw,a.velocity,a.y) end
            end
            for _,cop in ipairs(street.cops) do
                if not cop.dead and (cop.v.x-hrpRun.Position.X)^2+(cop.v.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,cop.v.x,cop.v.z,cop.v.yaw,cop.v.speed,cop.v.y) end
            end
        end
    end
    exitButton.Text=onFoot and (touch and "В МАШИНУ" or "В МАШИНУ   H") or (touch and "ВЫЙТИ" or "ВЫЙТИ   H")
    gunButton.Visible=outside
    gunButton.Text=touch and "ОРУЖИЕ • УДЕРЖ." or "Q СМЕНА  •  B ВСЁ"
    fireButton.Visible=onFoot and held~=nil and touch
    aimButton.Visible=onFoot and held~=nil and touch
    reloadButton.Visible=onFoot and held~=nil and touch
    cross.Visible=onFoot and held~=nil
    ammoLabel.Visible=onFoot and held~=nil
    if held then
        if held:GetAttribute("Melee") then
            ammoLabel.Text=held:GetAttribute("Title") or ""
        else
        local k=magOf(held)
        local reloading=os.clock()<street.reloadUntil
        local pct=reloading and math.clamp((os.clock()-(street.reloadStart or 0))/(street.reloadTime or 1),0,1) or 0
        ammoLabel.Text=(held:GetAttribute("Title") or "").."   "..street.mags[k].." / "..street.reserve[k]..(reloading and ("   ⟳ "..math.floor(pct*100).."%") or "")
        end
        if (held:GetAttribute("LockUntil") or 0)>workspace:GetServerTimeNow() then ammoLabel.Text..="  •  ПЕРЕГРЕВ"
        elseif not held:GetAttribute("Melee") and held:GetAttribute("Rounds")==0 and held:GetAttribute("Stock")==0 then ammoLabel.Text..="  •  В МАГАЗИН" end
        local spread=held:GetAttribute("Spread") or .004
        local size=30+spread*700*(street.aiming and .5 or 1)
        cross.Size=UDim2.fromOffset(size,size)
    end
    local _,_,humNow=character()
    healthLabel.Visible=onFoot and humNow~=nil
    if humNow then
        local armor=player:GetAttribute("Armor") or 0
        local hp=math.clamp(math.min(humNow.Health,100)/100,0,1)
        healthLabel.Text="   ❤ "..math.floor(math.min(humNow.Health,100))
        healthFill.Size=UDim2.fromScale(hp,1)
        healthFill.BackgroundColor3=Color3.fromRGB(230,80,70):Lerp(Color3.fromRGB(110,230,120),hp)
        armorBack.Visible=armor>0 armorFill.Size=UDim2.fromScale(math.clamp(armor/100,0,1),1)
    end
    for _,t in ipairs(cross:GetChildren()) do t.BackgroundColor3=os.clock()<street.hitFlash and Color3.fromRGB(255,80,70) or Color3.new(1,1,1) end
    local _,hrpNow,hum=character()
    if onFoot and hum and hrpNow then
        if held then
            -- Over-the-shoulder shooter camera driven by our own yaw/pitch (right thumb or mouse).
            if not street.scripted then
                street.scripted=true
                local rx,ry=camera.CFrame:ToOrientation()
                street.pitch,street.yaw=math.clamp(rx,-.6,.6),ry
                camera.CameraType=Enum.CameraType.Scriptable
            end
            hum.AutoRotate=false
            if not touch then input.MouseBehavior=Enum.MouseBehavior.LockCenter end
            local ads=street.pose(hum,hrpNow,held,dt)
            local rot=CFrame.fromOrientation(street.pitch,street.yaw,0)
            local headPos=hrpNow.Position+Vector3.new(0,2.1-.36*ads,0)
            local offset=rot*Vector3.new(2.1-1.42*ads,.55-.71*ads,9-7.73*ads)
            local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances={player.Character,ny,scene:FindFirstChild("PoliceCar") or player.Character}
            local wall=workspace:Raycast(headPos,offset,params)
            local eye=wall and (headPos+offset.Unit*math.max(.06,wall.Distance-.48)) or headPos+offset
            camera.CFrame=CFrame.new(eye)*rot
            local zoom=70-ads*(held:GetAttribute("Scope") and 44 or 22)
            camera.FieldOfView=camera.FieldOfView+(zoom-camera.FieldOfView)*math.min(1,dt*12)
            hrpNow.CFrame=CFrame.new(hrpNow.Position)*CFrame.Angles(0,street.yaw,0)
            local animator=hum:FindFirstChildOfClass("Animator")
            if animator then for _,tr in ipairs(animator:GetPlayingAnimationTracks()) do if tr.Name=="ToolNoneAnim" then tr:Stop(0) end end end
            local arm=hum.Parent:FindFirstChild("RightUpperArm")
            local shoulder=arm and arm:FindFirstChild("RightShoulder")
            if shoulder and not shoulder:IsA("Motor6D") then shoulder=nil end
            if shoulder then
                street.shoulder=shoulder
                street.shoulderRest=street.shoulderRest or shoulder.C0
                local swing=street.swing and os.clock()-street.swing<.28 and math.sin((os.clock()-street.swing)/.28*math.pi)*1.2 or 0
                local melee=held:GetAttribute("Melee")
                pcall(function() shoulder.C0=street.shoulderRest*CFrame.Angles((melee and math.pi/3 or math.pi/2)+street.pitch-swing,0,0) end)
            end
            if (street.firing or street.mouseFire) and (held:GetAttribute("Auto") or held:GetAttribute("Shells")) then fire() end
        else
            if street.lastTool then street.release() end
            if street.scripted then
                street.scripted=false
                camera.CameraType=Enum.CameraType.Custom
                camera.CameraSubject=hum
            end
            hum.AutoRotate=true
            if not touch then input.MouseBehavior=Enum.MouseBehavior.Default end
            camera.FieldOfView=camera.FieldOfView+(70-camera.FieldOfView)*math.min(1,dt*8)
            street.aiming=false street.firing=false
        end
    end
    local health=player:GetAttribute("CarHealth") or 100
    carLabel.Text=(health<100 and not onFoot) and ("МАШИНА  "..math.floor(health).."%") or ""
    -- Running over officers with the car.
    if not onFoot and math.abs(v.speed)>20 then
        local folder=workspace:FindFirstChild("MidtownPatrol")
        if folder and now>(street.runAt or 0) then
            for _,m in ipairs(folder:GetChildren()) do
                local r=m:FindFirstChild("HumanoidRootPart")
                if r and (r.Position-Vector3.new(v.x,r.Position.Y,v.z)).Magnitude<7 then street.runAt=now+.3 footRemote:FireServer("runover",m) end
            end
        end
    end
    if now>(street.audioCheck or 12) and not street.audioDone then
        street.audioCheck=now+5
        if not street.audioPreload then
            -- a Sound that has never been played is not fetched yet: preload them first, then judge
            street.audioPreload=true
            task.spawn(function()
                local list={}
                for _,sv in ipairs(game:GetService("SoundService"):GetChildren()) do if sv:IsA("Sound") then list[#list+1]=sv end end
                pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
                street.audioReady=true
            end)
        end
        if street.audioReady then
            local missing={}
            for _,sv in ipairs(game:GetService("SoundService"):GetChildren()) do
                if sv:IsA("Sound") and string.find(sv.SoundId,"rbxassetid") and not sv.IsLoaded then missing[#missing+1]=sv.Name end
            end
            soundLabel.Text=#missing>0 and ("ЗВУК НЕ ЗАГРУЗИЛСЯ: "..table.concat(missing,", "):sub(1,80)) or ""
            if #missing==0 then street.audioDone=true end
        end
    end
    local tx,tz=v.x,v.z
    if onFoot then local _,hrp=character() if hrp then tx,tz=hrp.Position.X,hrp.Position.Z end end
    if not garage then copsTick(dt,tx,tz,onFoot) end
    heliTick(dt,tx,tz,street.stars or 0)
end
-- Headlights: automatic (dusk to dawn) until the driver presses the button; then on or off as chosen (R49).
G.lampChoice=nil
function headlamps()
    if G.lampChoice~=nil then return G.lampChoice end
    return G.lightsOn==true
end
-- The parked car is solid for people on foot.
local carHull
local function hullTick(on)
    if on and rig and rig.skin and rig.skin.meta and rig.body and rig.body.PrimaryPart then
        if not carHull or carHull.rig~=rig or carHull.parts[1].Parent==nil then
            if carHull then for _,p in ipairs(carHull.parts) do p:Destroy() end end
            carHull={rig=rig,parts=G.hull(rig.body.PrimaryPart.CFrame,rig.skin.meta,workspace)}
        end
    elseif carHull then
        for _,p in ipairs(carHull.parts) do p:Destroy() end
        carHull=nil
    end
end
local function render(delta)
    if not ready then return end
    local wasVisiting=visiting
    visiting=shops(v,math.min(delta,.12),not garage and not trial.active and not trial.bench)
    local walker=v
    if street.on then
        local _,hrp=character()
        if hrp then walker=setmetatable({x=hrp.Position.X,z=hrp.Position.Z,speed=0},{__index=v}) end
    end
    if not (garage and G.studio) then crowds(walker,math.min(delta,.12),not (garage or visiting or trial.bench)) end
    streetTick(math.min(delta,.06))
    hullTick(street.on and not garage)
    if street.on then
        local _,hrp=character()
        now=now+math.min(.102,delta)
        v.speed=0
        -- Traffic follows the walker; the parked car keeps reporting its own position.
        local walker=v
        if hrp then walker=setmetatable({x=hrp.Position.X,z=hrp.Position.Z,speed=0},{__index=v}) end
        flow.footMode=true flow.realCar=v
        flow:update(walker,math.min(delta,.06),false,D,index,palette[paint])
        flow.footMode=false flow.realCar=nil
        if hrp and os.clock()>=(G.shopTick or 0) then
            G.shopTick=os.clock()+.18
            show(hrp.Position.X,hrp.Position.Z,false)
        end
        pcall(mix.tick,mix,spec,v,delta,cameraMode==3,true)
        return
    end
    if visiting then
        v.speed=0
        if not wasVisiting then table.clear(down) drag=nil if damageUi then damageUi(nil) end end
        flow.protect=flow.time+.2
        flow:update(v,math.min(delta,.06),false,D,index,palette[paint])
        if os.clock()>=(G.shopTick or 0) then
            G.shopTick=os.clock()+.18
            show(v.x,v.z,false)
        end
        pcall(mix.tick,mix,spec,v,delta,cameraMode==3,true)
        return
    elseif wasVisiting then
        table.clear(down) flow.protect=flow.time+1.6 setMode()
    end
    ui:sample(delta,rig.skin)
    if G.automatic and not garage then
        G.elapsed=(G.elapsed or 0)+delta
        G.frames=(G.frames or 0)+1
        if G.elapsed>6 then
            local fps=G.frames/G.elapsed
            local direction=fps<26 and -1 or fps>55 and 1 or 0
            G.streak=direction==G.trend and (G.streak or 0)+1 or 1
            G.trend=direction
            if direction~=0 and G.streak>=(direction<0 and 2 or 4) and now>(G.switchAfter or 0) then
                local q=math.clamp(G.quality+direction,1,4)
                if q~=G.quality then
                    G.quality=q flow.quality=q G.switchAfter=now+30
                end
                G.streak=0
            end
            G.elapsed,G.frames=0,0
            prefs()
        end
    end
    if G.automatic and rig.skin.lod and rig.skin.lod~=(G.quality<=2 and 1 or 0) and v.serial==0 and math.abs(v.speed)<1 and not garage then spawn() end
    local dt=min(.102,delta)
    now=now+dt
    if camera~=workspace.CurrentCamera or camera.CameraType~=Enum.CameraType.Scriptable then takeCamera() end
    ui:layout(camera.ViewportSize.X,camera.ViewportSize.Y)
    local gas,turn,lock=inputs()
    v.mass=({1460,1290,1740,1920,2490,2610,3850})[index]
    if cameraMode==4 and not v.crashComplete and math.abs(gas)>.06 then cameraMode=1 setMode() end
    if cameraMode==4 then gas,turn,lock=0,0,true end
    if not garage then
        -- R49: a heavy crash plays at a third of the speed for a moment, so the metal can be seen folding
        local slow=G.slowUntil and os.clock()<G.slowUntil
        accum=accum+(slow and dt*.32 or dt)
        local step=1/120
        while accum>=step do
            accum=accum-step
            if not D.step(R,spec,v,gas,turn,lock,step) then recover() break end
            if trial.bench then R.testWall(v,D) end
        end
        progressTrial(dt,gas)
        score=score+v.slide*abs(v.speed)*dt*.59
        if now>=nextDetail then show(v.x,v.z) nextDetail=now+.117 end
    end
    if garage and not G.studio and now>=nextDetail then show(v.x,v.z) nextDetail=now+.16 end
    local near,contact=0,false
    if not (garage and G.studio) then near,contact=flow:update(v,dt,garage,D,index,palette[paint]) end
    if not garage then
        if v.serial>0 and rig.serial~=v.serial then
            mix:hit(v.hit.force)
            if v.hit.force>.62 and not trial.active and G.shake and os.clock()>(G.slowNext or 0) then
                G.slowUntil=os.clock()+.35+.35*math.min(v.hit.force,1) G.slowNext=os.clock()+6
            end
            rig:pose(C(v.x,v.y+.027,v.z)*A(0,-v.yaw,0),v.pitch,v.roll,v.steer,v.spin,v.bob)
            effects:strike(rig,v,D)
            if v.crashComplete then
                cameraMode=4 orbit=v.hit.view or -.81 elevation=6.9 zoom=25 setMode()
                ui:message("УДАР   "..math.floor(v.hit.nominal or v.hit.power).." КМ/Ч   •   ОСМОТР",2.4,now)
            elseif v.failed then ui:message("ОТКАЗ   /   НУЖЕН РЕМОНТ",3,now)
            elseif v.hit.force>.36 then ui:message("УДАР   •   ОСМОТР   V",1.56,now) end
        elseif near>0 and not contact then
            score=score+85
            ui:message("ВПРИТИРКУ    +85",.72,now)
        end
        ui:update(v,spec,trial,score,now,dt)
        if damageUi then damageUi(v,rig.skin,now) end
    end
    effects:tick(dt)
    local interior=v.edge and v.edge.tunnel
    adaptation=adaptation+((interior and 1 or 0)-adaptation)*(1-math.exp(-dt*5.2))
    lighting.ExposureCompensation=day.exposure+.33*adaptation
    rays.Intensity=day.rays*(1-adaptation)
    rig.ride=v.suspension
    local cf=C(v.x,v.y+.027,v.z)*A(0,-v.yaw,0)*A(math.atan(v.grade),0,0)
    local roadFrame=cf
    if v.tumble or v.inverted then
        local angle=v.inverted and pi or v.tumble.angle*v.tumble.dir
        local height=spec.eye*.57
        local lift=math.abs(sin(angle))*spec.track+math.abs(cos(angle))*height
        cf=cf*C(0,lift,0)*A(0,0,angle)*C(0,-height,0)
    end
    if garage and G.studio then cf=studioFrame end
    local body=rig.bodyCF
    if not garage or not body or rig.stand~=v then
        body=rig:pose(cf,v.pitch,v.roll,v.steer,v.spin,v.bob)
        if v.tumble or v.inverted then rig.shadow:PivotTo(roadFrame) end
        rig.stand,rig.bodyCF=v,body
    end
    if rig.skin and rig.skin.lights then
        -- headlamps glow from dusk to dawn; by day the detailed lamp shows (the beams still shine); brake lights glow
        local lit=headlamps()
        local bl,br=(v.damage and v.damage[1] or 0)>.62,(v.damage and v.damage[2] or 0)>.62
        local state=(lit and 1 or 0)+(v.brake and 2 or 0)+(bl and 4 or 0)+(br and 8 or 0)
        if rig.lampState~=state then
            rig.lampState=state rig.skin:lights(lit,v.brake)
            if rig.glow==nil and G.quality>=2 then rig.glow=G.lampGlow(rig.body.PrimaryPart,rig.skin.meta) or false end
            if rig.glow then G.setGlow(rig.glow,lit,v.brake,bl,br) end
            for i,l in ipairs(rig.lamps or {}) do
                local broken=(i==1 and bl) or (i==2 and br)
                l.Enabled=lit and not broken
                if rig.cones and rig.cones[i] then rig.cones[i].Enabled=lit and not broken end
            end
            ui:lamps(lit)
        end
    end
    if rig.braking~=v.brake then
        rig.braking=v.brake
        if rig.skin and rig.skin.lights then
            -- (handled above every frame)
        else
            for _,p in ipairs(rig.brakes) do if p.Parent then p.Color=G.color(v.brake and 0xFF2936 or 0xEB0B1E) end end
        end
        rig.flash.Brightness=v.brake and 1.12 or 0
    end
    if cameraMode==3 then rig.dash.Text=string.format("%03d    %s",math.floor(abs(v.speed)),v.speed<0 and "R" or tostring(v.gear)) end
    for i,emitter in ipairs(rig.smoke) do
        emitter.Rate=(G.effects and not rig.gone[i*2] and G.quality>1) and v.slide*23 or 0
        rig.traces[i].Enabled=not rig.gone[i*2] and (v.slide>.41 or v.abs)
    end
    if G.debugModel and (G.frameId~=v.frame or G.serial~=v.serial or not G.wireView) then
        G.debugModel:Destroy() G.debugModel=nil
    end
    if G.wireView then
        if not G.debugModel then
            local m=G.root(workspace,"Structure")
            G.debugModel=m G.frameId=v.frame G.serial=v.serial
            local cage=v.frame or D.cage(spec)
            for _,beam in ipairs(cage.links) do
                G.line(m,beam.a.p,beam.b.p,.067,beam.broken and 0xFA3932 or 0x48CFE3,Enum.Material.Neon)
            end
            for _,node in ipairs(cage.nodes) do G.part(m,C(node.p),V(.23,.23,.23),node.damage>.3 and 0xFA3528 or 0xFFC458,Enum.Material.Neon,Enum.PartType.Ball) end
        end
        G.debugModel:PivotTo(cf*C(0,6,0))
    end
    view(dt,cf,body)
    rainfall()
    v.scrape=math.max((v.scrape or 0)-dt*1.6,contact and math.clamp(math.abs(v.speed)/110,0,.8) or 0)
    if rig and rig.skin and rig.skin.bay then
        G.bayUpdate(rig.skin.bay,v)
        if not rig.leaked and not garage and math.abs(v.speed)<2 and (v.front or 0)>.45 then
            rig.leaked=true
            G.leak(rig.body.PrimaryPart.CFrame,rig.skin.front,(v.front or 0)>.7 and "oil" or "coolant")
        end
    end
    local mixed,why=pcall(mix.tick,mix,spec,v,dt,cameraMode==3,garage)
    if not mixed and not G.mixWarned then G.mixWarned=true warn("[NYD] audio tick failed:",why) end
    if rig and rig.flames then
        if mix.pops~=rig.seenPops then
            rig.seenPops=mix.pops
            if G.effects~=false then
                for _,f in ipairs(rig.flames) do f.fire:Emit(9) f.glow.Brightness=8 end
                rig.flameUntil=now+.08
            end
        elseif rig.flameUntil and now>rig.flameUntil then
            for _,f in ipairs(rig.flames) do f.glow.Brightness=0 end
            rig.flameUntil=nil
        end
    end
    if garage then ui:audioStatus(mix) end
    if not hadAudio and mix:ready() then
        hadAudio=true
        print("[NYD] Engine audio loaded")
    end
end
pcall(function()
    local function sync()
        if not garage or G.changed then return end
        local q=G.quality
        readSettings()
        flow.quality=G.quality
        if ready and q~=G.quality then spawn() end
        if ready then refresh() prefs() end
    end
    player:GetAttributeChangedSignal("NYD_Video"):Connect(sync)
    sync()
end)
toGarage()
ready=true
render(1/12)
run:BindToRenderStep("NewYorkDrive",Enum.RenderPriority.Camera.Value+2,render)
-- Performance telemetry (R47): once a minute the frame rate (average and the slowest 5%), memory, quality level and
-- device class go to the server's log, so weak phones can be tuned from real numbers. No personal data.
task.spawn(function()
    local frames={}
    local conn=run.RenderStepped:Connect(function(dt) frames[#frames+1]=dt end)
    while true do
        task.wait(60)
        local n=#frames
        if n>30 then
            local sum=0 for _,d in ipairs(frames) do sum+=d end
            table.sort(frames)
            local slow=frames[math.max(1,math.floor(n*.95))]
            local mem=0 pcall(function() mem=game:GetService("Stats"):GetTotalMemoryUsageMb() end)
            local cam=workspace.CurrentCamera
            pcall(function()
                channel:FireServer("perf",{fps=math.floor(n/sum+.5),low=math.floor(1/math.max(slow,1e-3)+.5),mem=math.floor(mem),
                    q=G.quality,touch=input.TouchEnabled,h=cam and math.floor(cam.ViewportSize.Y) or 0,car=spec and spec.asset or "",
                    foot=player:GetAttribute("OnFoot")==true})
            end)
        end
        frames={}
    end
end)
ui:progress(1)
-- Skyline at night: red aviation lights blink slowly on top of the tall towers.
task.spawn(function()
    local ok,NY=pcall(module,"Midtown")
    local lots=ok and NY and NY.patrolLots or {}
    local folder=G.group(workspace,"NYDBeacons")
    local lamps={}
    for _,lot in ipairs(lots) do
        local x,z,angle,w,d,h=table.unpack(lot)
        if h and d and h>=150 then
            local b=Instance.new("Part") b.Name="Beacon" b.Shape=Enum.PartType.Ball b.Size=Vector3.new(1.6,1.6,1.6)
            b.Material=Enum.Material.Neon b.Color=Color3.fromRGB(255,36,28) b.Anchored=true b.CanCollide=false b.CanQuery=false b.CanTouch=false b.CastShadow=false
            b.CFrame=CFrame.new(R.origin+x,0,z)*CFrame.Angles(0,angle*math.pi/2,0)*CFrame.new(0,h+1.6,d/2)
            b.Transparency=1 b.Parent=folder
            lamps[#lamps+1]={p=b,phase=((x*7+z*3)%100)/100}
        end
    end
    while folder.Parent do
        local on=G.night and G.night.on
        local t=os.clock()
        for _,l in ipairs(lamps) do
            local lit=on and ((t*.6+l.phase)%1)<.4
            l.p.Transparency=lit and 0 or 1
        end
        task.wait(.15)
    end
end)
-- Showroom turntables: the cars on display are drawn here while you are inside ALDERMONT MOTORS.
task.spawn(function()
    local shown={}
    while true do
        local room=workspace:FindFirstChild("NYDShowroom")
        if player:GetAttribute("Showroom") and room and G.trafficModel3 then
            for _,p in ipairs(room:GetChildren()) do
                local i=p:IsA("BasePart") and p:GetAttribute("ShowCar")
                local s=i and Motors[i]
                if s and not shown[p] then
                    local m=G.trafficModel3(s.asset.."_v3",palette[s.color] or 0xDDDDDD,false)
                    if m then shown[p]={m=m,a=math.random()*6.28} m.Parent=workspace end
                end
            end
            for p,rec in pairs(shown) do
                rec.a=rec.a+.01
                rec.m:PivotTo(CFrame.new(p.Position+Vector3.new(0,p.Size.X/2,0))*CFrame.Angles(0,rec.a,0))
            end
            task.wait(1/30)
        else
            for p,rec in pairs(shown) do rec.m:Destroy() shown[p]=nil end
            task.wait(.5)
        end
    end
end)
print("[NYD] Ready",#R.edges,"road segments",#Motors,"cars")

-- ===================================================================== the test itself, in the client's own scope
do
  local function report(...) print("[PLAY]",...) end
  local function guard(name,f) phase=name local ok,e=xpcall(f,function(e) return debug.traceback(tostring(e),2) end) if not ok then note("FAIL "..name.." "..e) report(name,"FAILED",tostring(e):sub(1,300)) end end
  local worst,total,count=0,0,0
  local function frames(n,dt,wait_)
    for k=1,n do
      local t=os.clock() render(dt or 1/30) local d=os.clock()-t
      total+=d count+=1 if d>worst then worst=d end
      if k%(wait_ or 15)==0 then task.wait() end
    end
  end
  guard("garage",function()
    frames(20)
    local names={}
    for i=1,#Motors do if not Motors[i].hidden then index=i paint=Motors[i].color spawn() frames(6) names[#names+1]=Motors[i].name..(rig.kit and rig.kit.v3 and "" or "(NO KIT)") end end
    report("garage cars",table.concat(names,", "))
    for _,k in ipairs({"paint3","rims","soft","soft","effects","effects","stats","stats","zoom","traffic","traffic","cityNext","cityPrev","mode","mode","bay","bay"}) do command(k) frames(2) end
    for i=1,#R.places do command("cityNext") frames(2) end
  end)
  index=1 Motors[1].owned=true spawn()
  guard("start",function() launch(false) frames(30) report("in the city at",math.floor(v.x-R.origin),math.floor(v.z)) end)
  guard("cameras",function() for i=1,6 do command("view") frames(8) end command("inspect") frames(8) command("inspect") frames(4) cameraMode=1 setMode() end)
  guard("lamps",function()
    command("lamps") frames(3) local a=headlamps() command("lamps") frames(3) report("lamp button",a,headlamps()) G.lampChoice=nil end)
  guard("roads",function()
    flow.enabled=false
    local bad,km={},0
    local seen={}
    for _,e in ipairs(R.edges) do
      if (e.k==4 or e.k==3) and e.len>60 and not seen[e] then
        seen[e]=true
        local lanes=e.k==3 and {-19,8} or e.curb>30 and {8,-22} or {4.6,-13}
        for _,lane in ipairs(lanes) do
          local dir=lane>0 and 1 or -1
          local s=dir>0 and 24 or e.len-24
          local function put() return e.a.x+e.dx*s-e.dz*lane*1, e.a.z+e.dz*s+e.dx*lane*1 end
          local x,z=put()
          place({x=x,y=e.a.y+s*(e.grade or 0),z=z,yaw=math.atan2(e.dx*dir,-e.dz*dir)}) v.speed=70
          local serial=v.serial
          while s>20 and s<e.len-20 do
            s+=dir*70/30
            local px,pz=put()
            v.x,v.z=px,pz v.yaw=math.atan2(e.dx*dir,-e.dz*dir) v.speed=70 v.slide=0
            frames(1,1/30,20) km+=70/30
            if v.serial~=serial or math.abs(v.y-(e.a.y+s*(e.grade or 0)))>1.6 or v.x~=v.x then
              bad[#bad+1]=string.format("%s k%d lane %.0f at %d,%d hit=%s y=%.1f",tostring(e.name or e.title or "?"),e.k,lane,px-R.origin,pz,v.hit and tostring(v.hit.kind) or "-",v.y)
              serial=v.serial s+=dir*40 v.front=0 v.cool=0
              if #bad>40 then break end
            end
          end
        end
      end
      if os.clock()-T0>150 then report("roads: time limit") break end
    end
    report(string.format("drove %.0f studs, obstacles in lanes: %d",km,#bad))
    for i=1,math.min(#bad,25) do report("  ",bad[i]) end
    flow.enabled=true
  end)
  report(string.format("frame time avg %.1f ms worst %.0f ms over %d frames",total/math.max(count,1)*1000,worst*1000,count)) worst,total,count=0,0,0
  guard("traffic",function()
    place({x=R.origin-640+4.6,y=0,z=1300,yaw=math.pi}) frames(120)
    local near=0 for _,a in ipairs(flow.cars) do if a.obj then near+=1 end end
    report("traffic cars around",near,string.format("avg %.1f ms worst %.0f ms",total/count*1000,worst*1000))
  end)
  guard("crashes",function()
    for i=1,#Motors do if not Motors[i].hidden then
      index=i spawn() place({x=R.origin-640,y=0,z=1500,yaw=math.pi/2}) v.speed=105 v.cool=0 flow.protect=0
      keys={} down[Enum.KeyCode.W]=true frames(70) down[Enum.KeyCode.W]=nil
      report(Motors[i].name,"crash serial",v.serial,string.format("front %.2f",v.front or 0),"x",math.floor(v.x-R.origin),"hit",v.hit and v.hit.kind or "-")
      frames(30) command("reset") frames(6)
    end end
  end)
  guard("day",function()
    for h=0,23 do workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-h*60-20) applyDay() frames(2) end
    report("day cycle",G.dayClock(),"lights",tostring(G.lightsOn))
    workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-22*60) applyDay() frames(20)
  end)
  guard("foot",function()
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1500,yaw=math.pi}) frames(5)
    local ch=player.Character
    if not ch then report("no character: foot skipped") return end
    ch:PivotTo(CFrame.new(v.x+7,4,v.z)) player:SetAttribute("OnFoot",true) frames(20)
    report("on foot",street.on)
    local hull=0 for _,p in ipairs(workspace:GetChildren()) do if p.Name=="CarHull" then hull+=1 end end
    local shots={}
    for _,k in ipairs(ORDER) do
      local ok,e=pcall(H.giveWeapon,me,k) if not ok then note("giveWeapon "..k.." "..tostring(e)) end
      local tool for _,t in ipairs(bp:GetChildren()) do if t:GetAttribute("Kind")==k then tool=t end end
      if tool then
        for _,t in ipairs(ch:GetChildren()) do if t:IsA("Tool") then t.Parent=bp end end
        tool.Parent=ch frames(3) street.shotAt=0 fire() frames(2)
        armsRemote.OnClientEvent:Fire("volley",me.UserId,ch.Head.Position,{{ch.Head.Position+Vector3.new(40,0,0),true,false}},false,k)
        street.aiming=true frames(3) street.aiming=false tool.Parent=bp frames(1) shots[#shots+1]=k
      else note("no tool "..k) end
    end
    report("weapons handled",#shots,"of",#ORDER,"car hull parts",hull,"fire messages",armsRemote.sent and armsRemote.sent.fire)
    -- walk along both pavements of an avenue and through a park
    for i=1,30 do ch:PivotTo(CFrame.new(R.origin-640+22,4,1200+i*20)) frames(3) end
    player:SetAttribute("Wanted",3) frames(90) player:SetAttribute("Wanted",0) frames(10)
    player:SetAttribute("OnFoot",false) frames(10)
    report("back in the car",street.on)
  end)
  guard("timed",function() command("garage") frames(4) command("race") frames(2) command("start") frames(60) command("garage") frames(5) command("free") command("test") frames(20) command("load") frames(20) command("garage") frames(5) end)
  report(string.format("done %.0fs, last part avg %.1f ms worst %.0f ms",os.clock()-T0,total/math.max(count,1)*1000,worst*1000))
end

end,function(e) return debug.traceback(tostring(e),2) end) end
print("CLIENT",clientOK,clientErr and tostring(clientErr):sub(1,900))
print("== distinct errors",#order)
for i,k in ipairs(order) do if i<=45 then print(string.format("ERR x%d [%s] %s",errors[k].n,errors[k].phase,k)) end end
local parts=0 for _,d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then parts+=1 end end
print("workspace parts",parts,string.format("total %.0fs",os.clock()-T0))
return "ok"
