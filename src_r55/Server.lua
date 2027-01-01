-- Avatars stay in an isolated staging space. Driving is locally responsive.
-- Shared cars are visual only and cannot affect another driver's score.
local Players=game:GetService("Players")
local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
local net=store:WaitForChild("Drivers")
local R=require(store:WaitForChild("Region"))
local Boutique=require(store:WaitForChild("Boutique"))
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
    return type(n)=="number" and n%1==0 and n>=0 and n<50000000 and string.match(string.format("%08d",n),"^[0-4][0-4][0-4][01][0-2][1-3][1-5][1-5]$")~=nil -- R102: two digits more, the automatic level that held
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
-- VXR fails closed until the exact reviewed source upload ID is supplied by the integrator.
local VXR_ASSET_ID=71720379915026 -- exact c56d9458 reviewed source; moderation Approved
local CAR_ASSETS={ -- loaded in this order: player cars first, then the light traffic bodies
    -- v3 bodies (tools/skin2.py): skinned lattice shells, skinned bumpers/hood/boot, hinged doors
    {"civic_v3",82862205562321},{"e46_v3",112321609286530},{"challenger_v3",116080640027209},{"porsche911_v3",85252807530005},
    {"gclass_v3",91623044413628},{"wraith_v3",133667030597481},
    {"taxi_t3",106885601951009,76538950066650},{"corolla_t3",110781600757080},{"gourami_t3",108773174079810},{"gclass_t3",71737591111715},
    {"r96_panes",114194178688054}, -- R96: thin slabs instead of the panes without thickness (Geometry kit3)
    {"sprinter_t3",89368736876977},{"eurovan_t3",74704063704278},{"police_t3",102330280007088,124277218124135},
    {"r63_sirocco_v3",85508825399474},{"r63_velaro_v3",94910244188112}, -- R64: original geometry, separate brake assemblies
    -- R51: original fictional cars (DanielZhabotinsky, mmcworks, TimBorozdin)
    {"coupe_v3",116432893882800},{"iron_v3",116642714159329},{"lt80_t3",122388115410516},{"sw80_t3",76960100584512},
    {"urban_t3",100658772454668},{"lb85_t3",108991830147542},{"cq89_t3",75301856154489},
    {"asti_v3",131159107768452},
    {"canyon_v3",108605313459166},
    {"phoenix_v3",113487691575890},
    {"rod_v3",117950255861779},
    {"saba_v3",120765398698151},
    {"tozzo_v3",92949623586598},
    {"zhiga_v3",85743566591654},
    {"carter_t3",116643469162594},
    {"chapman_t3",70504027396228},
    {"illinois_t3",101484760155374},
    {"kiri_t3",102941475789177},
    {"lct_t3",117777501079158},
    {"murphy_t3",71843190566749},
    {"negot_t3",123425639811103},
    {"police97_t3",121996684561384},
    {"taxi90_t3",80135179598850},
    {"travel_t3",138879300286997},
    {"trinity_t3",115256508783002},
    {"ace_t3",137199708812648},
    {"alamo_t3",105975530190104},
    {"ambul_t3",106487982449059},
    {"kirir_v3",121849561342820},
    {"sialia_t3",126072590388824},
    {"vantor_v3",117793267087778},
    {"kaveria_v3",77624891592646},
    {"regent_v3",83704358779874},
    {"maywald_v3",86630857656368},{"hai_v3",108089482077953},{"sonder_v3",99176009620482},{"kaban_v3",116432433960074},{"suprema_v3",77628996995264}, -- R57
    {"spectra_v3",132545998687340},
    {"aervelto_v3",71115197709801},
    {"serafina_v3",133954658790542},
    {"valor_v3",95349300600807},
    {"torvane_v3",81590591234816},
    -- Restore two previously uploaded, genuinely rigid LOW LOD bodies from the local
    -- credited manifest. The existing Traffic.model legacy lookup/fallback is unchanged.
    {"taxi_lod",100653356966329},{"gourami_lod",118850934722749},
    -- R88: old cheap cars of the yard UNCLE MO, whole and light bodies
    {"puck_v3",84645062368667},{"puck_t3",70998231222529},
    {"kasten_v3",100771786350352},{"kasten_t3",118507241477369},
    {"stamm_v3",126099077597107},{"stamm_t3",132530776949418},
    {"lord_v3",75949447459073},{"lord_t3",134333636298854},
    {"treff_v3",134132042869070},{"treff_t3",133793338969762},
    {"funfer_v3",113503418837218},{"funfer_t3",72727572776793},
    {"sek_v3",112311425013659},{"sek_t3",72488774990353},
    {"evo30_v3",118981452664983},{"evo30_t3",128916967974115},
    -- R89: the armoured car of the squad and the army, the carrier (its light body carries a fixed turret)
    {"bastion_v3",104429350578300},{"bastion_t3",100206898831469},{"btr_v3",94746701368135},{"btr_t3",112963829106408},
    {"cash_v3",103989945446275},{"cash_t3",103989945446275}, -- R145: the cash truck one can take away
    -- R91: whole and light bodies
    {"bolide_v3",84413552283449},{"bolide_t3",118621280822007},
    {"ramp_v3",75685831042695},{"ramp_t3",128941276401834},
    -- R101: whole and light bodies
    {"agerra_v3",112724912992280},{"agerra_t3",72244457732872},
    {"skyr_v3",101388030791998},{"skyr_t3",79496516532520},
    {"flugel_v3",121738956683360},{"flugel_t3",77521810211784},
    {"haul85_v3",98382241987481},{"haul85_t3",108073692607499},
    {"bars_v3",112014709868842},{"bars_t3",85743556240881},
    {"kyber_v3",114754070177888},{"kyber_t3",74183886314708},
    {"carib_v3",72165763254332},{"carib_t3",128268532491180},
    -- R150: whole and light bodies
    {"spirit_v3",73649358876993},{"spirit_t3",99821871943809},
    {"impera_v3",100693056407161},{"impera_t3",115504272735891},
    {"wagon71_v3",104025153860212},{"wagon71_t3",125171366955288},
    {"pico_v3",90708601603999},{"pico_t3",130514407735341},
    {"falke_v3",81154922094320},{"falke_t3",87863262006906},
    {"titan_v3",132240614646224},{"titan_t3",80386696130697},
    -- R161: whole and light bodies
    {"roadster_v3",136105979187281},{"roadster_t3",106212122178185},
    {"nevara_v3",119975444122195},{"nevara_t3",82929085843887},
    {"rivolto_v3",126683472960493},{"rivolto_t3",133652058212789},
    {"uno_v3",110197722617065},{"uno_t3",80070864684347},
    -- baton and chain saw (tools/gunprep.py); the weapons of R59 are in Guns.ASSETS
    {"gun_baton",88602805043043},{"gun_chainsaw",82978143598373}}
-- R55: interiors for the cockpit camera (tools_cabin/cabgen.py), one model per car; 0 = not uploaded yet
local CABIN_ASSETS={
    {"cab_hai",107095390712174},{"cab_kaban",80660952078214},{"cab_maywald",140693763028005},{"cab_sonder",77273146623242},{"cab_suprema",102630712020487},{"cab_kanzo",92145131054638},{"cab_ironvale",81086833361816},
    {"cab_braunhof",82132736361804},{"cab_rampart",80099061750257},{"cab_miravo",81852106372965},{"cab_zuffen",134874937682043},{"cab_gelande",79428565087500},{"cab_sovereign",84095264557415},{"cab_vantor",131596442143230},
    {"cab_regent",71225949679157},{"cab_serafina",136943183396565},{"cab_valor",122011599463660},{"cab_torvane",130920255101757},{"cab_kaveria",118844076051048},{"cab_aervelto",115156774491707},{"cab_spectra",136929408899622},
    {"cab_taxi",140001348063114},{"cab_corolla",127139580081220},{"cab_sprinter",92896559420833},{"cab_eurovan",83424096442506},{"cab_gourami",129104825674976},{"cab_police",93973725033420},{"cab_lt80",98054237132968},
    {"cab_sw80",116342543198599},{"cab_urban",117231627414468},{"cab_lb85",139407524184433},{"cab_cq89",96499182587575},{"cab_taxi90",133701872060480},{"cab_alamo",135141247728650},{"cab_carter",122046481481182},
    {"cab_illinois",134761510307623},{"cab_murphy",113042586063871},{"cab_kiri",122629642785323},{"cab_sialia",110108499624276},{"cab_trinity",98003510568769},{"cab_negot",118311029735678},{"cab_chapman",80091906236598},
    {"cab_ace",117717188400454},{"cab_ambul",94018149774780},{"cab_travel",97186480276457},{"cab_lct",101085981122711},{"cab_police97",91023901958949},{"cab_saba",132802444043856},{"cab_phoenix",102550042828597},
    {"cab_asti",82696892522078},{"cab_tozzo",101665744889293},{"cab_kirir",129236999347188},{"cab_rod",129437962338681},{"cab_canyon",112899511802737},{"cab_bastion",100310749874872},{"cab_puck",94946794031702},{"cab_kasten",112042969162574},{"cab_stamm",112736892149945},{"cab_lord",96901247509524},{"cab_treff",117954197443720},{"cab_funfer",123170913039840},{"cab_sek",90330539896830},{"cab_evo30",133353168102389},
    {"cab_bolide",87163132401822},
    {"cab_agerra",136622841972391},{"cab_skyr",84204265517756},{"cab_flugel",118458312282103},{"cab_haul85",92099041213071},{"cab_bars",102219065268248},{"cab_kyber",75023811379189},{"cab_carib",85791889741027},
    {"cab_spirit",139408413302781},{"cab_impera",92125032205973},{"cab_wagon71",136352493295208},{"cab_pico",71227455333061},{"cab_falke",96241525713624},{"cab_titan",127639260627432},
    {"cab_roadster",70450813436196},{"cab_nevara",72910272367838},{"cab_rivolto",81733772417746},{"cab_uno",126885097339411},
    {"cab_zhiga",125367391851866},
}
for i,a in ipairs(require(store:WaitForChild("Rooms")).ASSETS) do table.insert(CABIN_ASSETS,i,a) end -- R86: rooms with painted light
if VXR_ASSET_ID>0 then
    for i,a in ipairs(CAR_ASSETS) do if a[1]=="r63_velaro_v3" then
        table.insert(CAR_ASSETS,i+1,{"r64_vxr_v3",VXR_ASSET_ID}) break
    end end
end
-- Load the optional high detail before the source base car becomes selectable. Traffic uses its old body only.
local SIROCCO_ENGINE_ID=107009182757896 -- approved exact 2df5c4ea reviewed source GLB
if SIROCCO_ENGINE_ID>0 then
    for i,a in ipairs(CAR_ASSETS) do if a[1]=="r63_sirocco_v3" then
        table.insert(CAR_ASSETS,i,{"r65_sirocco_engine_v1",SIROCCO_ENGINE_ID}) break
    end end
end
local Force=require(store:WaitForChild("Force"))
for _,a in ipairs(Force.assets) do CAR_ASSETS[#CAR_ASSETS+1]=a end
CAR_ASSETS[#CAR_ASSETS+1]={"r69_jet",136758512464517}
for _,a in ipairs(require(store:WaitForChild("Kerb")).ASSETS) do CAR_ASSETS[#CAR_ASSETS+1]=a end -- R126
for _,a in ipairs(require(store:WaitForChild("Luna")).ASSETS) do CAR_ASSETS[#CAR_ASSETS+1]=a end -- R97
for _,n in ipairs({"RedwaterData","ParkData","BoroughData","UptownData","EdgeData","FortData","CaperData","HamptonsData"}) do for k,d in pairs(require(store:WaitForChild(n))) do if (d.asset or 0)>0 and not CAR_ASSETS[d.model] then CAR_ASSETS[d.model]=true CAR_ASSETS[#CAR_ASSETS+1]={d.model,d.asset} end end end -- R149, R153, R158: a house used in two quarters is fetched once
CAR_ASSETS[#CAR_ASSETS+1]={"hills_roads",require(store:WaitForChild("Hills")).ROADS} CAR_ASSETS[#CAR_ASSETS+1]={"house_far",require(store:WaitForChild("Hills")).FAR} CAR_ASSETS[#CAR_ASSETS+1]={"land_mesh",require(store:WaitForChild("Land")).ASSET} -- R107
for _,a in ipairs(require(store:WaitForChild("Copter")).assets) do CAR_ASSETS[#CAR_ASSETS+1]=a end
for _,a in ipairs(require(store:WaitForChild("Guns")).ASSETS) do CAR_ASSETS[#CAR_ASSETS+1]=a end
-- Keep the starting car first; the three small fashion models must not queue behind dozens of vehicles.
-- The catalogue fails closed until the real source meshes arrive, independently of the general Ready flag.
local Winter=require(store:WaitForChild("Winter")) if workspace:GetAttribute("NYDWinter")==nil then workspace:SetAttribute("NYDWinter",Winter.on()) end -- R93: one season for a server and everybody on it
for i,a in ipairs(Winter.assets(workspace:GetAttribute("NYDWinter"))) do table.insert(CAR_ASSETS,1+i,a) end
local fashionN=0
for _,a in ipairs(Boutique.ASSETS) do if a[2]>0 then fashionN+=1 table.insert(CAR_ASSETS,1+fashionN,a) end end
local shelf=Instance.new("Folder")
shelf.Name="NYDAssets"
shelf:SetAttribute("FashionReady",fashionN==0)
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
            local fallback=CAR_ASSETS[k][3]
            if not ok and type(fallback)=="number" and (CAR_ASSETS[k][1]=="taxi_t3" or CAR_ASSETS[k][1]=="police_t3") then
                ok,res=pcall(function() return insert:LoadAsset(fallback) end)
                if ok then CAR_ASSETS[k][2]=fallback end
            end
            fetched[k]={ok,res}
        end
    end) end
    for k,entry in ipairs(CAR_ASSETS) do
        local name,id=entry[1],entry[2]
        while not fetched[k] do task.wait() end
        id=entry[2]
        local ok,res=fetched[k][1],fetched[k][2]
        fetched[k]={}
        if ok and res then
            local model=res
            local inner=res:GetChildren()
            if #inner==1 and inner[1]:IsA("Model") then model=inner[1] model.Parent=nil res:Destroy() end
            model.Name=name
            if name:match("_v3$") or name:match("_t3$") or name=="r65_sirocco_engine_v1" then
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
                    if not name:match("_t3$") and not name:match("^r6[89]_") and not name:match("^r7%d_") then pcall(function() d.RenderFidelity=Enum.RenderFidelity.Precise end) end
                    meshes=meshes+1
                    local n=0
                    for _,b in ipairs(d:GetDescendants()) do if b:IsA("Bone") then n=n+1 end end
                    bones=bones+n
                    if n>0 then boned=boned+1 end
                end
            end
            model:SetAttribute("Bones",bones) model:SetAttribute("BonedParts",boned) model:SetAttribute("MeshParts",meshes) model:SetAttribute("ImportedAssetId",id)
            if name:match("_v3$") or name:match("_t3$") or name=="r65_sirocco_engine_v1" then print("[NYD] asset",name,"meshes",meshes,"boned",boned,"bones",bones) end
            model.Parent=shelf
        else
            warn("NYD asset",name,id,res)
        end
        if fashionN>0 and k==1+fashionN then
            shelf:SetAttribute("FashionReady",true)
            print("[NYD] fashion queue completed")
        end
    end
    shelf:SetAttribute("Ready",true)
    -- the cabins come last: nobody waits for them, the cockpit view shows the body's own interior until its cabin is here
    -- R82: four at a time: every car has its cabin now, fifty-five of them
    local nextCabin=0
    for _=1,4 do task.spawn(function()
        while nextCabin<#CABIN_ASSETS do
            nextCabin+=1 local entry=CABIN_ASSETS[nextCabin]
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
    end) end
end)
-- ===== Economy: wallet and owned cars, saved per player. Server is the only authority on money. =====
-- Other server scripts: ServerStorage.NYD_Economy:Invoke("add", player, amount, reason) / ("get", player) / ("spend", player, amount, reason)
local HttpService=game:GetService("HttpService")
local PRICES={kanzo=0,braunhof=45000,rampart=65000,zuffen=140000,loft=25000,studio=0,penthouse=150000,
    hudson=280000,park432=350000,chrysler=420000,empire=600000,parktower=900000, -- flats, see R.flats
    smg=3500,shotgun=5000,rifle=9000,ak=11000}
-- R59: real weapons with their real names. 1 stud = 28 cm; range is where a bullet does nothing any more (the fall of the
-- damage on the way is Arms.FADE), speed is the real muzzle velocity in studs, zero the distance the sight is set to.
local WEAPONS={
    pistol={title="Glock 17",damage=30,rate=.15,mag=17,reserve=68,reload=1.6,spread=.011,range=270,speed=1340,zero=90,kick=.018},
    makarov={title="ПМ",damage=28,rate=.17,mag=8,reserve=56,reload=1.6,spread=.013,range=230,speed=1130,zero=90,kick=.020,price=900},
    m1911={title="Colt M1911",damage=46,rate=.2,mag=7,reserve=49,reload=1.7,spread=.012,range=260,speed=900,zero=90,kick=.030,price=2200},
    snub={title="Colt Python .357",damage=82,rate=.42,mag=6,reserve=24,reload=2.45,spread=.010,range=340,speed=1580,zero=90,kick=.052,price=4200},
    taser={title="Сеткомёт",taser=true,damage=0,rate=1.6,mag=1,reserve=20,reload=1.9,spread=.002,range=38,kick=.01,price=1200},
    smg={title="H&K MP5",damage=22,rate=.062,mag=30,reserve=120,reload=2.1,spread=.013,auto=true,range=430,speed=1440,zero=120,kick=.007,price=4500,black=true},
    thompson={title="Thompson M1A1",damage=27,rate=.07,mag=30,reserve=120,reload=2.6,spread=.016,auto=true,range=380,speed=1010,zero=120,kick=.012,price=7900,black=true},
    shotgun={title="Remington 870",damage=13,rate=.85,mag=7,reserve=35,reload=.55,shells=true,pellets=9,spread=.055,range=165,speed=1450,kick=.05,price=4800},
    saiga={title="Сайга-12",damage=12,rate=.28,mag=5,reserve=40,reload=2.5,pellets=9,spread=.06,range=155,speed=1450,kick=.045,price=8000},
    rifle={title="M4A1",damage=33,rate=.066,mag=30,reserve=120,reload=2.3,spread=.0048,auto=true,range=1500,speed=3240,zero=360,kick=.010,price=11500,black=true},
    ak={title="АК-74",damage=37,rate=.078,mag=30,reserve=120,reload=2.6,spread=.0066,auto=true,range=1400,speed=3240,zero=360,kick=.0135,price=12500,black=true},
    tigr={title="СВД",damage=78,rate=.42,mag=10,reserve=40,reload=2.8,spread=.0016,range=2600,speed=2990,zero=900,kick=.034,price=16000,hip=.035},
    polar={title="AWM",damage=165,rate=1.25,mag=5,reserve=25,reload=2.6,spread=.0008,range=3400,speed=3290,zero=1500,kick=.048,price=24000,hip=.045},
    minigun={title="Миниган",damage=30,rate=.05,mag=250,reserve=500,reload=7.4,spread=.017,auto=true,range=1500,speed=2970,zero=240,kick=.006,price=0,pass="minigun"}, -- R91: module Perks
    belt={title="ПКМ",damage=44,rate=.076,mag=100,reserve=200,reload=6.9,spread=.0095,auto=true,range=1900,speed=2970,zero=360,kick=.017,price=26000,black=true},
    grenade={title="Граната Ф-1",damage=125,rate=.9,mag=1,reserve=3,reload=1.05,spread=.02,range=150,kick=.006,price=800,arc=68,radius=15,drop=71,black=true},
    six={title="Milkor MGL",damage=115,rate=.5,mag=6,reserve=12,reload=5.8,spread=.012,range=700,kick=.044,price=39000,arc=230,radius=13,drop=36,zero=100,black=true},
    rocket={title="РПГ-7",damage=260,rate=1,mag=1,reserve=3,reload=4.2,spread=.007,range=1700,kick=.075,price=31000,arc=430,radius=20,drop=12,zero=150,black=true},
    -- R85: what a shop in the city may sell is semi-automatic; everything that fires bursts or explodes (black) is sold by the
    -- man at the van only, and is taken away with the life.
    ar15={title="AR-15",damage=33,rate=.13,mag=20,reserve=80,reload=2.2,spread=.0048,range=1500,speed=3240,zero=360,kick=.012,price=7500},
    uzi={title="Micro Uzi",damage=18,rate=.052,mag=32,reserve=128,reload=1.8,spread=.02,auto=true,range=320,speed=1250,zero=90,kick=.009,price=3200,black=true},
    obrez={title="Обрез",damage=14,rate=.3,mag=2,reserve=30,reload=1.9,pellets=11,spread=.095,range=95,speed=1350,kick=.075,price=2400,black=true},
    molotov={title="Коктейль Молотова",damage=30,rate=.9,mag=1,reserve=4,reload=1,spread=.02,range=140,kick=.006,price=350,arc=60,radius=9.5,drop=71,fire=8,black=true},
    -- R145: more for the counter (all semi-automatic or bolt action) and the weapons of UNIT 9: those are lent for the time of duty only (pass)
    sp5={title="H&K SP5",damage=26,rate=.11,mag=30,reserve=120,reload=2.1,spread=.011,range=430,speed=1440,zero=120,kick=.008,price=5600},
    tommy={title="Thompson 1927",damage=32,rate=.12,mag=30,reserve=120,reload=2.5,spread=.013,range=400,speed=1010,zero=120,kick=.013,price=6400},
    benelli={title="Benelli M4",damage=12,rate=.3,mag=7,reserve=42,reload=.5,shells=true,pellets=9,spread=.052,range=165,speed=1450,kick=.044,price=11000},
    mk={title="Сайга-МК",damage=41,rate=.15,mag=30,reserve=90,reload=2.5,spread=.006,range=1400,speed=2580,zero=360,kick=.017,price=9200},
    ar10={title="AR-10",damage=56,rate=.2,mag=20,reserve=60,reload=2.4,spread=.0036,range=1900,speed=2900,zero=600,kick=.022,price=13500},
    r700={title="Remington 700",damage=128,rate=1.35,mag=5,reserve=25,reload=2.7,spread=.001,range=2900,speed=3000,zero=1200,kick=.045,price=17500,hip=.045},
    hk416={title="HK416 SWAT",damage=38,rate=.068,mag=30,reserve=180,reload=2.1,spread=.0042,auto=true,range=1600,speed=3000,zero=360,kick=.009,pass="swat"},
    breach={title="Штурмовой дробовик",damage=17,rate=.32,mag=8,reserve=48,reload=.5,shells=true,pellets=9,spread=.048,range=175,speed=1450,kick=.045,pass="swat"},
    l115={title="L115A3",damage=190,rate=1.15,mag=5,reserve=30,reload=2.5,spread=.0006,range=3600,speed=3290,zero=1500,kick=.046,hip=.045,pass="swat"},
    minimi={title="FN Minimi",damage=42,rate=.068,mag=200,reserve=400,reload=6.2,spread=.009,auto=true,range=1900,speed=2970,zero=360,kick=.012,pass="swat"},
    netsix={title="Сетевой гранатомёт",taser=true,damage=0,rate=1.1,mag=4,reserve=24,reload=4.6,spread=.002,range=110,kick=.02,pass="swat"},
    baton={title="Дубинка",asset="gun_baton",melee=true,damage=40,rate=.55,range=7.5,price=300},
    chainsaw={title="Бензопила",asset="gun_chainsaw",melee=true,damage=20,rate=.12,auto=true,range=7,price=4000},
}
local ORDER={"pistol","makarov","m1911","snub","taser","netsix","uzi","sp5","smg","tommy","thompson","shotgun","benelli","breach","saiga","obrez","ar15","mk","ar10","rifle","hk416","ak","tigr","r700","polar","l115","belt","minimi","minigun","molotov","grenade","six","rocket","baton","chainsaw"}
local Atelier={}
Atelier.showcaseParking=setmetatable({},{__mode="k"})
Atelier.showcaseIndex=setmetatable({},{__mode="k"})
Atelier.Guns=require(store:WaitForChild("Guns"))
do
local A=Atelier
local Guns=A.Guns
for _,i in ipairs(Boutique.ITEMS) do if i.gear then PRICES[i.id]=i.price end end -- PALISADE: the shop itself is module Boutique
A.limits={molotov=12,grenade=12,rocket=8,six=24,belt=400,minigun=1000}
A.cost={molotov=60,obrez=8,grenade=110,rocket=430,six=185,tigr=18,polar=20,snub=8,shotgun=6,saiga=7,belt=3,minigun=2}
A.ext={}
for kind,w in pairs(WEAPONS) do
    if w.price then PRICES[kind]=w.price end
    w.pellets=w.pellets or 1
    w.limit=A.limits[kind] or (w.reserve or 0)*3
    w.pack=w.arc and (kind=="six" and 3 or 1) or w.mag
    w.cost=A.cost[kind] or (w.damage>=30 and 4 or 2)
    for _,n in pairs(Guns.ROUNDS[kind] or {}) do A.ext[kind]=math.max(A.ext[kind] or 0,n) end
end
for id,cost in pairs({felsen=89000,sundra=76000,warden=185000,gelande=175000,sovereign=320000,miravo=95000,ironvale=38000}) do PRICES[id]=cost end
-- what is mounted (on) and what has been bought (own) for a weapon: pr.life.guns, saved with the profile
function A.fitOf(pr,k)
    pr.life=type(pr.life)=="table" and pr.life or {}
    local all=type(pr.life.guns)=="table" and pr.life.guns or {} pr.life.guns=all
    local f=all[k]
    if type(f)~="table" then f={on=table.clone(Guns.DEFAULT[k] or {}),own={}} for _,id in pairs(f.on) do f.own[id]=true end all[k]=f end
    if type(f.on)~="table" then f.on={} end if type(f.own)~="table" then f.own={} end
    return f
end
function A.tune(pr,k)
    local w=table.clone(WEAPONS[k])
    if w.melee then return w end
    Guns.tune(w,k,Guns.clean(k,A.fitOf(pr,k).on))
    w.heat=({hk416=.03,minimi=.02,uzi=.032,ar15=.03,ak=.047,belt=.032,minigun=.012,saiga=.1,smg=.041,thompson=.042,rifle=.046})[k] or .05 -- R55: a full standard magazine never overheats, only drums and belts do
    w.cool=.24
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
                elseif type(id)=="string" and (id=="prism" or id=="tube" or id:find("^mod_")) then -- R59: gone from the shop, the money comes back in full
                    if not (p.UserId==game.CreatorId or p.UserId==3555868066) then
                        pr.cash+=id=="prism" and 3200 or id=="tube" and 12500 or ({drum=1200,heavy=2400,scope=800,suppressor=1500,brake=950,grip=1250,swift=1600,focus=1150,cool=1350,quick=850,copper=550,ice=550})[id:match("_(%a+)$")] or 0 dirty[p]=true
                    end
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
                    pr.ammo[k]={clip=math.clamp(math.floor(v.clip),0,math.max(w.mag,Atelier.ext[k] or 0,0)),
                        stock=math.clamp(math.floor(v.stock),0,w.limit+math.max(w.mag,Atelier.ext[k] or 0,0))}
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
    if owner then pr.boss=true for id in pairs(PRICES) do if not (Atelier.auctionOnly and Atelier.auctionOnly[id]) then pr.owned[id]=true end end end
    if owner and (pr.cash or 0)<1e7 then pr.cash=1e7 end -- R57b: money for the owner's own tests, topped up on every visit
    -- Only a successfully confirmed new wallet gets a welcome choice. Existing, owner and
    -- temporary wallets retain their old story/progress exactly, even if Career was absent.
    if loaded and data==nil and not pr.readOnly and not owner then
        pr.life={career={welcome="pending",skip=true}} dirty[p]=true
    end
    if not pr.readOnly and not owner then
        pr.life=type(pr.life)=="table" and pr.life or {}
        if pr.life.help==nil then local n=0 for _ in pairs(pr.owned) do n+=1 end pr.life.help=n<=2 and pr.cash<20000 and Atelier.FIRST or 0 end
    end
    if not p.Parent then profile[p]=pr saveWallet(p,true) profile[p]=nil return end -- left while loading: free the save
    profile[p]=pr
    p:SetAttribute("WalletTemporary",pr.readOnly==true)
    publish(p)
end
-- R64: keep all persisted fields from the same revision. UpdateAsync can yield and call its transform again;
-- neither an in-flight purchase nor a nested life/mod/receipt edit may change a snapshot already submitted.
do
    local function copyData(value,stack,depth)
        if type(value)~="table" then return value end
        if stack[value] or depth>40 then error("invalid cyclic wallet data") end
        stack[value]=true
        local out={}
        for k,v in pairs(value) do out[k]=copyData(v,stack,depth+1) end
        stack[value]=nil
        return out
    end
    local function sameData(a,b)
        if a==b then return true end
        if type(a)~="table" or type(b)~="table" then return false end
        for k,v in pairs(a) do if not sameData(v,b[k]) then return false end end
        for k in pairs(b) do if a[k]==nil then return false end end
        return true
    end
    function Atelier.walletSnapshot(pr)
        local owned={}
        for id in pairs(pr.owned) do owned[#owned+1]=id end
        table.sort(owned)
        local ammo={}
        for id,r in pairs(pr.ammo) do ammo[id]={clip=r.clip,stock=r.stock} end
        return {cash=pr.cash,owned=owned,daily=pr.daily,gear=copyData(pr.gear,{},0),ammo=ammo,life=copyData(pr.life,{},0)}
    end
    function Atelier.walletUnchanged(pr,snapshot)
        -- Normally rev catches every gameplay edit; also retain dirty for lazy defaults in gear/ammo/life.
        local ok,current=pcall(Atelier.walletSnapshot,pr)
        return ok and sameData(current,snapshot)
    end
    function Atelier.walletRecordMatches(record,snapshot)
        if type(record)~="table" then return false end
        local data=table.clone(record) data.lock=nil
        return sameData(data,snapshot)
    end
end
function saveWallet(p,last)
    local pr=profile[p]
    if not (wallets and pr and (dirty[p] or last)) or pr.readOnly or pr.finalized then return end
    while pr.saving do task.wait(.1) end
    -- Auction settlement may have finished as read-only/unknown while a queued autosave or leave waited.
    -- Never write the stale in-memory copy over a possibly committed receipt, and never write a replaced profile.
    if pr.readOnly or pr.finalized or profile[p]~=pr then return end
    if not dirty[p] and not last then return end
    pr.saving=true
    local rev=pr.rev or 0
    local captured,snapshot=pcall(Atelier.walletSnapshot,pr)
    if not captured then pr.saving=false dirty[p]=true return end
    local ok,lost
    for attempt=1,last and 3 or 1 do
        ok=pcall(function() wallets:UpdateAsync("u"..p.UserId,function(old)
            local lock=type(old)=="table" and type(old.lock)=="table" and old.lock or nil
            -- A successful load always acquires this session's lock. A stale callback,
            -- including conflict re-entry inside the first request, must not write after
            -- another server has already released it. A final can only acknowledge its
            -- exact immutable record when there is no lock; it never writes without one.
            if not lock or lock.id~=game.JobId then
                lost=not (last and not lock and Atelier.walletRecordMatches(old,snapshot))
                return nil
            end
            lost=false
            local data=table.clone(snapshot)
            data.lock=not last and {id=game.JobId,t=os.time()} or nil
            return data
        end) end)
        if ok then break end
        task.wait(attempt)
    end
    -- A confirmed final write is the end of this session's ownership of the key.
    -- PlayerRemoving and BindToClose can both be queued; release the writer only
    -- after marking final, so neither another final nor autosave can re-open it.
    if ok and last and not lost then pr.finalized=true end
    if ok and not lost then pr.kept=math.max(pr.kept or 0,rev) end -- R141: up to this revision the store has it
    if last and not ok then
        -- All final responses failed: the release may still have committed. Keep dirty,
        -- but do not let a queued stale writer restart a transaction with an unknown lock.
        pr.readOnly=true
        if p.Parent then p:SetAttribute("WalletTemporary",true) end
    end
    pr.saving=false
    if ok and lost then pr.readOnly=true if p.Parent then p:SetAttribute("WalletTemporary",true) end return end
    -- Changes while the request was in flight belong to the next save, never half of this one.
    if ok and (pr.rev or 0)==rev and Atelier.walletUnchanged(pr,snapshot) then dirty[p]=nil
    else dirty[p]=true end
end
local Economy={}
Atelier.pace,Atelier.paceAt=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
Atelier.plates=require(store:WaitForChild("Works"))
Atelier.HELP={taxi=true,parcel=true,race=true,fence=true,robbery=true,jump=true,radar=true,drift=true,fishing=true,cash_truck=true,luna=true}
Atelier.FIRST=15000
function Economy.get(p) return profile[p] and profile[p].cash or 0 end
function Economy.add(p,amount,reason)
    local pr=profile[p]
    if not pr or type(amount)~="number" or amount~=amount or pr.auctionTxn and amount<0 then return false end
    -- R85: whoever is new earns double until fifteen thousand have been added: the first car and the first flat within half an hour
    local left=amount>0 and Atelier.HELP[reason] and type(pr.life)=="table" and tonumber(pr.life.help) or 0
    if left>0 then
        local more=math.min(math.floor(amount),left) pr.life.help=left-more amount+=more
        if p.Parent then Atelier.foot:FireClient(p,"note","НОВИЧОК: ОПЛАТА ВДВОЕ, +$"..more..(pr.life.help>0 and "  •  ОСТАЛОСЬ $"..pr.life.help or "  •  ДАЛЬШЕ САМИ")) end
    end
    if amount>0 and Atelier.trade then amount=math.floor(amount*Atelier.trade.boost(reason)) end -- R100: the event of the half hour
    if amount>0 and Atelier.ten then amount=math.floor(amount*Atelier.ten.boost(p,reason)) end -- R138: what the beaten ones of THE TEN left behind
    pr.cash=math.clamp(math.floor(pr.cash+amount),0,1e9)
    pr.rev=(pr.rev or 0)+1
    dirty[p]=true publish(p)
    if amount>0 and Atelier.season then local ok,err=pcall(Atelier.season.earned,p,amount,reason) if not ok then warn("[NYD] season: "..tostring(err)) end end -- R114
    if Atelier.career and amount>0 and (reason=="robbery" or reason=="tide_vault") then Atelier.career.event(p,reason=="robbery" and reason or "vault",amount) end -- R55
    return pr.cash
end
function Economy.spend(p,amount,reason)
    local pr=profile[p]
    if not pr or pr.auctionTxn or type(amount)~="number" or amount<0 or pr.cash<amount then return false end
    local ok=Economy.add(p,-amount,reason) if ok and not Atelier.NOBACK[reason] then Atelier.rebate(p,amount) end return ok
end
Atelier.NOBACK={bribe=true,bail=true,escape=true,used_car=true,busted=true,wasted=true,blown=true,race=true} -- R146: an officer gets a part of what he buys back
function Atelier.rebate(p,price)
    local s=Atelier.swat local sum=s and s.rebate and s.rebate(p,price) or 0
    if sum>=1 then Economy.add(p,sum,"rebate") if sum>=20 then Atelier.foot:FireClient(p,"note","ЛЬГОТА SWAT: ВЕРНУЛИ $"..sum) end end return sum
end
-- R51: a big purchase from a door or a price board takes two presses (one stray tap used to spend everything). True when
-- there is nothing to ask: already owned, free, not enough money, or the second press within nine seconds.
local asked=setmetatable({},{__mode="k"})
function Economy.sure(p,id)
    local pr,price=profile[p],PRICES[id] or 0
    if not pr or pr.readOnly or pr.owned[id] or price<=0 or pr.cash<price then return true end
    local a=asked[p]
    if a and a.id==id and os.clock()-a.t<9 then asked[p]=nil return true end
    asked[p]={id=id,t=os.clock()}
    return false
end
function Economy.buy(p,id)
    local pr=profile[p]
    local price=PRICES[id]
    if not pr or not price then return "unknown" end
    if Atelier.estate and Atelier.estate.guests and Atelier.estate.guests.isGuest(p) then return "guest" end
    if Atelier.auctionOnly and Atelier.auctionOnly[id] then return "auction" end
    if pr.auctionTxn then return "busy" end
    -- Keep temporary play, free cars and existing property usable, but never sell new paid property without a writable wallet.
    if pr.readOnly and price>0 and not pr.owned[id] then return "temporary" end
    if Atelier.sourceCars and Atelier.sourceCars[id] and not Atelier.motors.sourceReady(Atelier.sourceCars[id]) then return "loading" end
    if pr.owned[id] then return true end
    if pr.cash<price then return "cash" end
    pr.cash=pr.cash-price pr.owned[id]=true pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p)
    if Atelier.career then Atelier.career.event(p,"buy",id) end
    if price>0 then Atelier.rebate(p,price) end
    saveWallet(p)
    return true
end
-- R52: every car of the list has its price here (street cars: the papers after a theft).
pcall(function()
    Atelier.motors=require(store:WaitForChild("Motors")) Atelier.sourceCars={} Atelier.auctionOnly={}
    for _,m in ipairs(Atelier.motors) do
        if not m.street and PRICES[m.id]==nil then PRICES[m.id]=m.price or 0 end
        if m.sourceCabin then Atelier.sourceCars[m.id]=m end
        if m.auctionOnly then Atelier.auctionOnly[m.id]=true end
    end
    Atelier.auctionModule=require(store:WaitForChild("Auction"))
end)
_G.NYDEconomy=Economy
local economyHook=Instance.new("BindableFunction")
economyHook.Name="NYD_Economy"
economyHook.OnInvoke=function(op,p,a,b) local f=Economy[op] if f then return f(p,a,b) end end
economyHook.Parent=game:GetService("ServerStorage")
local shop=Instance.new("RemoteFunction")
shop.Name="Shop"
shop.OnServerInvoke=function(p,op,id)
    if op=="buy" and type(id)=="string" and Atelier.auctionOnly and Atelier.auctionOnly[id] then return "auction" end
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
    msg=tostring(msg):gsub("Players%.[^%.]+%.","Players.*."):sub(1,420) -- R96: the path of a script on a device carries the name of the player; the log keeps none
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
local serverPace=60 game:GetService("RunService").Heartbeat:Connect(function(dt) serverPace+=(1/math.max(dt,.004)-serverPace)*.01 end) -- R96: is the server itself in time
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
net.OnServerEvent:Connect(function(p,x,y,z,b,g,index,paint,damage,tilt)
    if x=="perf" then
        if type(y)=="table" and #perfQueue<200 then
            local function num(k) return type(y[k])=="number" and math.clamp(y[k],0,100000) or 0 end
            table.insert(perfQueue,{t=os.time(),v=game.PlaceVersion,fps=num("fps"),low=num("low"),mem=num("mem"),q=num("q"),
                touch=y.touch==true,h=num("h"),car=type(y.car)=="string" and y.car:sub(1,20) or "",foot=y.foot==true,x=type(y.x)=="number" and y.x==y.x and math.clamp(y.x,-20000,20000) or 0,z=type(y.z)=="number" and y.z==y.z and math.clamp(y.z,-20000,20000) or 0,slow=type(y.slow)=="string" and y.slow:sub(1,90) or nil,n=#Players:GetPlayers(),sv=math.floor(serverPace*10)/10,part=(function() local o={} if type(y.part)=="table" then for _,k in ipairs({"tex","mesh","inst","lua","snd","phy","script","gui","ping","kin","kout","cpu","gpu","draw","shad","tri","beat","long","lua1","luaw","star"}) do local w=y.part[k] if type(w)=="number" and w==w then o[k]=math.floor(math.clamp(w,0,100000)) end end end return o end)()})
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
    if not (valid(x,14700) and valid(damage,4095) and damage>=0 and damage%1==0 and valid(y,600) and valid(z,14500) and valid(b,6.4) and valid(g,.35)
        and valid(index,200) and index>=1 and index%1==0 and valid(paint,16777215) and paint>=0 and paint%1==0) then return end
    if tilt~=nil and not (valid(tilt,16777215) and tilt>=0 and tilt%1==0) then tilt=nil end -- R80: how a rolling car lies, for the eyes only
    -- This relay carries cosmetic transforms only. Off-road coordinates are valid.
    if y< -30 or z< -6400 or x< -14600 then return end
    do local was=carAt[p] local pace=was and (Vector3.new(x,y,z)-was).Magnitude/math.clamp(now-(Atelier.paceAt[p] or now-1),.05,2) or 0 Atelier.pace[p]=pace<900 and pace or 0 Atelier.paceAt[p]=now end -- R98: how fast it goes
    carAt[p]=Vector3.new(x,y,z) carBearing[p]=b damageAt[p]=damage
    Atelier.showcaseIndex[p]=index
    if now-(carStamp[p] or 0)>.25 then
        carStamp[p]=now p:SetAttribute("CarPos",carAt[p])
        if (p:GetAttribute("Wanted") or 0)>0 then
            local model=Atelier.motors and Atelier.motors[index]
            p:SetAttribute("PatrolHeading",b)
            p:SetAttribute("PatrolGrade",math.atan(g))
            p:SetAttribute("PatrolMid",model and (model.name=="VETRA" or model.name=="ORBIT" or model.asset=="r63_sirocco" or model.asset=="r63_velaro") or false)
            p:SetAttribute("PatrolSample",now)
        end
    end
    if Atelier.hustle and Atelier.hustle.jobPose then Atelier.hustle.jobPose(p,carAt[p],now) end
    -- R55: only to those who can see the car (devices draw other drivers up to 760 studs away): a full server sent each
    -- movement of every car to everybody, which is what makes phones on a mobile network stutter.
    for _,peer in ipairs(Players:GetPlayers()) do
        if p~=peer then
            local c=peer:GetAttribute("OnFoot") and peer.Character
            local r=c and c:FindFirstChild("HumanoidRootPart")
            local at=r and r.Position or carAt[peer]
            if not at or (at.X-x)^2+(at.Z-z)^2<900^2 then net:FireClient(peer,p.UserId,x,y,z,b,g,index,paint,damage,tilt) end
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
local SEARCH_GRACE=22 -- R133: 12; the first car needs longer to arrive
local function searchTime(n,p) return (14+7*n)*(p and p:GetAttribute("Masked") and .66 or 1)*(p and Atelier.ten and Atelier.ten.boost(p,"search") or 1)*(p and Atelier.noTag and Atelier.noTag(p) and 1.2 or 1) end -- masked faces are looked for less long
local function setStars(p,n)
    n=math.clamp(math.floor(n),0,5)
    local old=stars(p)
    p:SetAttribute("Wanted",n)
    if Atelier.crime then Atelier.crime.keep(p,n,old) end
    if n>old then seenAt[p]=math.max(seenAt[p] or 0,os.clock()+SEARCH_GRACE) elseif n==0 then seenAt[p]=os.clock() end
end
local function rootOf(p) local c=p.Character return c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid") end
local footRemote=Instance.new("RemoteEvent") footRemote.Name="Foot" footRemote.Parent=store Atelier.foot=footRemote
local armsRemote=Instance.new("RemoteEvent") armsRemote.Name="ArmsNet" armsRemote.Parent=store
local shotEvent=Instance.new("BindableEvent") shotEvent.Name="NYD_Shot" shotEvent.Parent=SS
local function toCar(p)
    Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil
    p:SetAttribute("OnFoot",false)
    local root,h=rootOf(p)
    if h then pcall(function() h:UnequipTools() end) end
    if root then root.Anchored=true root.CFrame=CFrame.new(0,-121,0) end
end
function Atelier.seize(p) -- R85: the forbidden weapons go, their parts stay paid for the next one
    local pr,gone=profile[p],{}
    if not pr then return gone end
    for _,k in ipairs(ORDER) do if WEAPONS[k].black and not WEAPONS[k].pass and (pr.owned[k] or pr.found and pr.found[k]) then
        gone[#gone+1]=WEAPONS[k].title pr.owned[k]=nil pr.ammo[k]=nil if pr.found then pr.found[k]=nil end
    end end
    if #gone>0 then pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p) end
    return gone
end
-- R143: only the squad and the army take the forbidden weapons away: four or five stars, or an officer who is a player. A death by a
-- gang, by another player, a fall or an ordinary patrol costs money and nothing else.
function Atelier.takes(p,kind)
    local k=Atelier.gang and Atelier.gang.last[p] local by=k and os.clock()-k.t<12 and k.p
    if by then return Atelier.swat~=nil and Atelier.swat.on[by]~=nil end
    if Atelier.swat and Atelier.swat.took[p] and os.clock()-Atelier.swat.took[p].t<12 then return true end
    return kind~="blown" and stars(p)>=4
end
local function bust(p,kind,who,takes)
    if bustAt[p] and os.clock()-bustAt[p]<6 then return end
    bustAt[p]=os.clock()
    if takes==nil then takes=Atelier.takes(p,kind) end
    p:SetAttribute("Getaway",nil) p:SetAttribute("NYDOwnDriving",nil)
    local cash=Economy.get(p)
    local fine=kind=="blown" and 0 or math.floor(cash*.1*(Atelier.ten and Atelier.ten.boost(p,"fine") or 1)) -- blown up by somebody: no fine
    local officer=Atelier.swat~=nil and Atelier.swat.on[p]~=nil local soft=Atelier.start~=nil and Atelier.start.caught(p) if officer or soft then fine=0 end officer=officer or soft -- R104: the squad pays for its own
    if Atelier.swat and Atelier.jail and not officer then local ok,sec,why,by=pcall(Atelier.swat.term,p,kind) if ok and sec then Atelier.jail.sentence(p,sec,why,by) end end
    if fine>0 then Economy.spend(p,fine,kind) end
    setStars(p,0)
    if Atelier.list then Atelier.list.lose(p,"bust") end if Atelier.party then Atelier.party.lose(p) end if Atelier.hustle then Atelier.hustle.drop(p) end if Atelier.burglar then Atelier.burglar.drop(p,"bust") end
    if Atelier.career and kind~="blown" then Atelier.career.event(p,"bust") end
    p:SetAttribute("OnFoot",false)
    p:SetAttribute("CarHealth",100)
    footRemote:FireClient(p,"busted",kind,fine,who,(officer or not takes) and {} or Atelier.seize(p))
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
-- R59: weapons made of the meshes of tools_guns with everything that is mounted on them.
local function realGun(kind,on)
    local shelfFolder=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    if not shelfFolder or not Atelier.Guns.read(shelfFolder,"g59_"..(Atelier.Guns.MODEL[kind] or kind)) then return nil end
    local tool=Instance.new("Tool")
    tool.Name="NYD_"..kind tool.CanBeDropped=false tool.RequiresHandle=true
    tool.Grip=kind=="grenade" and CFrame.new(0,-.05,0) or CFrame.new(0,-.06,.02)*CFrame.Angles(math.rad(-6),0,0)
    local handle=Instance.new("Part")
    handle.Name="Handle" handle.Size=Vector3.new(.2,.2,.2) handle.Transparency=1 handle.CanCollide=false handle.CanQuery=false handle.CanTouch=false handle.Massless=true
    handle.Parent=tool
    Atelier.Guns.dress(tool,handle,shelfFolder,kind,on or {})
    local flash=Instance.new("PointLight") flash.Name="Flash" flash.Color=Color3.fromRGB(255,190,110) flash.Range=16 flash.Brightness=0 flash.Parent=handle
    tool:SetAttribute("Real",true)
    return tag(tool,kind)
end
-- Baton and chain saw: the older meshes, normalised by tools/gunprep.py.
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
function Atelier.style(pr,c,p,appearance)
    if not c then return end
    local old=c:FindFirstChild("NYDStyle")
    if old then old:Destroy() end
    local bag=Instance.new("Folder") bag.Name="NYDStyle" bag.Parent=c
    for _,slot in ipairs({"cap","glasses","chain"}) do local id=Boutique.dressed(pr,slot) if id then Boutique.accessory(bag,c,Boutique.byID[id],true) end end
    Boutique.apply(pr,c,p,appearance)
end
function Atelier.sync(t,r)
    t:SetAttribute("Rounds",r.clip) t:SetAttribute("Stock",r.stock)
    for _,q in ipairs(t:GetChildren()) do if q.Name=="Round" and q:IsA("BasePart") then q.Transparency=r.clip>0 and 0 or 1 end end -- the rocket has left the tube
end
function Atelier.changed(p,pr)
    pr.rev+=1 dirty[p]=true
end
function Atelier.bind(t,p,k)
    local pr=profile[p]
    if not pr then return t end
    local w=Atelier.tune(pr,k)
    if w.melee then return t end
    for _,a in ipairs({"Damage","Reload","Mag","Spread","Rate","Range","Kick","Scope","Heat","Cool","Hip","Aim","Sharp","Zoom","Mark","Glass","Rest","Hipk","Laser","Lamp","Dark"}) do t:SetAttribute(a,w[string.lower(a)]) end
    t:SetAttribute("Arc",w.arc) t:SetAttribute("Suppressed",w.quiet==true)
    t:SetAttribute("Fit",Atelier.Guns.pack(Atelier.Guns.clean(k,Atelier.fitOf(pr,k).on)))
    t:SetAttribute("Long",not ({makarov=1,taser=1,pistol=1,m1911=1,snub=1,uzi=1,molotov=1,grenade=1})[k])
    local fore=Atelier.Guns.INFO[k] and Atelier.Guns.INFO[k].fore if fore then t:SetAttribute("Fore",Vector3.new(fore[1],fore[2]-.08,fore[3])) end
    local h=t:FindFirstChild("Handle")
    if h and w.lamp then
        local l=Instance.new("SpotLight") l.Name="Lamp" l.Face=Enum.NormalId.Front l.Angle=46 l.Range=58 l.Brightness=4 l.Color=Color3.fromRGB(255,246,228) l.Shadows=false l.Parent=h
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
local function baseGun(kind,p)
    local kitTool
    if WEAPONS[kind].asset then kitTool=kitGun(kind) else kitTool=realGun(kind,p and profile[p] and Atelier.Guns.clean(kind,Atelier.fitOf(profile[p],kind).on)) end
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
    return Atelier.bind(t,p,kind)
end
local giveWeapon function Atelier.giveWeapon(p,k) return giveWeapon(p,k) end
function giveWeapon(p,kind)
    local backpack=p:FindFirstChild("Backpack")
    local c=p.Character
    if not backpack then return end
    for _,t in ipairs(backpack:GetChildren()) do if t:GetAttribute("Kind")==kind then return end end
    if c then for _,t in ipairs(c:GetChildren()) do if t:IsA("Tool") and t:GetAttribute("Kind")==kind then return end end end
    gun(kind,p).Parent=backpack
end
-- R74: a weapon from the ground. One's own kind gives its magazine, another one is carried until the next death.
function Atelier.pick(p,kind)
    local pr,w=profile[p],WEAPONS[kind]
    if not pr or not w or w.melee then return false end
    if kind~="pistol" and not pr.owned[kind] and not (pr.found and pr.found[kind]) then
        pr.found=pr.found or {} pr.found[kind]=true pr.ammo[kind]={clip=w.mag,stock=w.mag}
        giveWeapon(p,kind)
        footRemote:FireClient(p,"note",w.title.." У ВАС, ПОКА ВЫ ЖИВЫ")
        return true
    end
    local r=Atelier.rounds(pr,kind,Atelier.tune(pr,kind))
    if r.stock>=w.limit then footRemote:FireClient(p,"note","ПАТРОНОВ УЖЕ ПОЛНО") return false end
    r.stock=math.min(w.limit,r.stock+w.mag) Atelier.changed(p,pr)
    for _,box in ipairs({p:FindFirstChild("Backpack") or false,p.Character or false}) do
        if box then for _,t in ipairs(box:GetChildren()) do if t:IsA("Tool") and t:GetAttribute("Kind")==kind then Atelier.sync(t,r) end end end
    end
    footRemote:FireClient(p,"note","+"..w.mag.." ПАТРОНОВ: "..w.title)
    return true
end
Boutique.server({note=function(p,text) footRemote:FireClient(p,"note",text) end,store=store,R=R,profile=profile,spend=Economy.spend,mark=Atelier.changed,save=saveWallet,refresh=function(p) Atelier.style(profile[p],p.Character,p) end})
local function arm(p,character)
    if p.Character~=character then return end
    Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil
    if Atelier.estate and Atelier.estate.guests then Atelier.estate.guests.reset(p) end
    p:SetAttribute("GuestVisit",false)
    if Atelier.career and Atelier.career.patrol then Atelier.career.patrol.reset(p) end
    p:SetAttribute("InStore",false) p:SetAttribute("NYDOwnDriving",nil)
    p:SetAttribute("InApartment",false) p:SetAttribute("InParking",false) p:SetAttribute("Studio",false) p:SetAttribute("NoCar",true)
    p:SetAttribute("Armor",0)
    local backpack=p:WaitForChild("Backpack",10)
    while p.Parent and p.Character==character and not profile[p] do task.wait(.1) end
    if not p.Parent or p.Character~=character then return end
    Atelier.style(profile[p],character,p)
    if profile[p].found then -- R74: what was picked up from the ground is lost with the life
        for k in pairs(profile[p].found) do if not profile[p].owned[k] then profile[p].ammo[k]=nil end end
        profile[p].found=nil
    end
    if backpack then
        for _,kind in ipairs(ORDER) do
            local pr=profile[p]
            if kind=="pistol" or (pr and pr.owned[kind]) then giveWeapon(p,kind) end
        end
    end
    local h=character:WaitForChild("Humanoid",10)
    if h then
        h.BreakJointsOnDeath=false
        h.Died:Connect(function()
            if not p:GetAttribute("OnFoot") then return end
            -- R85: what was in his hand lies where he fell, and somebody else may take it
            local t=character:FindFirstChildWhichIsA("Tool") local k=t and t:GetAttribute("Kind") local r=character:FindFirstChild("HumanoidRootPart")
            if r and k and k~="pistol" and WEAPONS[k] and not WEAPONS[k].melee and not WEAPONS[k].pass and Atelier.guards and not p:GetAttribute("Ride") then pcall(Atelier.guards.drop,k,r.Position) end
            local k=Atelier.gang and Atelier.gang.last[p] local by=k and os.clock()-k.t<12 and k.p.Parent and k.p or nil local takes=Atelier.takes(p,"wasted")
            if Atelier.gang then pcall(Atelier.gang.fell,p) end
            bust(p,"wasted",by and by.DisplayName,takes)
        end)
    end
    if Atelier.estate then task.spawn(function() task.wait(.25) if p.Character==character then Atelier.estate.arrive(p,true) end end) end
end
local function hooked(p)
    p:SetAttribute("Wanted",p:GetAttribute("Wanted") or 0)
    p:SetAttribute("OnFoot",false)
    p:SetAttribute("NoCar",true) -- R53: everybody starts at home, the cars stand in the car park
    p:SetAttribute("CarHealth",100)
    p:GetAttributeChangedSignal("CarHealth"):Connect(function()
        if p:GetAttribute("CarHealth")==100 then p:SetAttribute("PatrolDamage",nil) end
    end)
    p.CharacterAdded:Connect(function(c) p:SetAttribute("OnFoot",false) arm(p,c) end)
    if typeof(p)=="Instance" then p.CharacterAppearanceLoaded:Connect(function(c) if profile[p] and p.Character==c then Atelier.style(profile[p],c,p,true) end end) end
    if p.Character then task.spawn(arm,p,p.Character) end
    local last=stars(p)
    p:GetAttributeChangedSignal("Wanted"):Connect(function()
        local n=stars(p)
        if n>last then seenAt[p]=math.max(seenAt[p] or 0,os.clock()+SEARCH_GRACE) end
        if n~=last and Atelier.crime then Atelier.crime.keep(p,n,last) end
        local patrol=Atelier.career and Atelier.career.patrol
        if patrol then if n>0 and last==0 then patrol.off(p) elseif n==0 and last>0 then patrol.clearTarget(p) end end
        last=n
    end)
end
Players.PlayerAdded:Connect(hooked)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(hooked,p) end
Players.PlayerRemoving:Connect(function(p) if Atelier.list then Atelier.list.gone(p) end if Atelier.scrap then Atelier.scrap.gone(p) end if Atelier.spray then Atelier.spray.gone(p) end if Atelier.museum then Atelier.museum.gone(p) end if Atelier.redwater then Atelier.redwater.gone(p) end if Atelier.season then Atelier.season.gone(p) end if Atelier.gang then Atelier.gang.gone(p) end if Atelier.swat then Atelier.swat.gone(p) end if Atelier.jail then Atelier.jail.gone(p) end if Atelier.coral then Atelier.coral.gone(p) end Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil carAt[p]=nil carBearing[p]=nil carStamp[p]=nil seenAt[p]=nil shotAt[p]=nil bustAt[p]=nil collisionAt[p]=nil earnWindow[p]=nil end)
local Wanted={}
-- R80: stars are earned. Deeds are added up; the next star comes when the sum has reached its level AND some time has passed since
-- the last one. So one killed officer is not a star any more, and five stars are the end of a long fight, not of three shots.
-- A robbery or an alarm still names its star at once (Wanted.add with another reason), but never more than four.
do
    local K={at={6,24,72,155,280},wait={0,0,15,40,80},sum=setmetatable({},{__mode="k"}),since=setmetatable({},{__mode="k"}),
        cost={cop=14,runover=14,car=18,taser=8,shots=7,shop_shot=12,rocket=20,civil=7,truck=26,heli=36,armour=70,police_car=24}}
    Atelier.crime=K
    function K.keep(p,n,old) -- the sum follows the stars that somebody has set
        if n==0 then K.sum[p]=0 elseif n>old then K.sum[p]=math.max(K.sum[p] or 0,K.at[n]) K.since[p]=os.clock() elseif n<old then K.sum[p]=math.min(K.sum[p] or 0,K.at[n]) end
    end
    function K.weigh(p)
        local n=stars(p)
        if n<5 and (K.sum[p] or 0)>=K.at[n+1] and os.clock()-(K.since[p] or -1e3)>=K.wait[n+1] then setStars(p,n+1) return true end
    end
    function K.add(p,reason,times) K.sum[p]=math.min(K.at[5]+80,(K.sum[p] or 0)+(K.cost[reason] or 5)*(times or 1)) K.weigh(p) end
    task.spawn(function() while true do task.wait(.5) for _,p in ipairs(Players:GetPlayers()) do if stars(p)>0 then K.weigh(p) end end end end)
end
function Wanted.add(p,n,reason)
    if typeof(p)~="Instance" or not p:IsA("Player") then return end
    if Atelier.ride then p=Atelier.ride.driver(p) or p end -- R84: what a passenger does is on the account of the car
    n=tonumber(n) or 1
    if Atelier.swat and Atelier.swat.on[p] and not Atelier.swat.sin(p,reason) then return stars(p) end -- R104: an officer at work
    if Atelier.crime.cost[reason] then Atelier.crime.add(p,reason,n)
    else local goal=math.min(stars(p)+n,math.max(4,stars(p))) if goal>stars(p) then setStars(p,goal) end end
    seenAt[p]=math.max(seenAt[p] or 0,os.clock()+5) return stars(p)
end
function Wanted.get(p) return stars(p) end
-- an officer costs a star; the guards of a bank or a cash truck only up to the level of their place
function Wanted.fallen(p,m)
    if not (m:GetAttribute("Police") or m.Parent and m.Parent.Name=="MidtownPatrol") then return end
    if Atelier.fight then pcall(Atelier.fight.spoil,p) end -- R146
    if m:GetAttribute("Guard") and stars(p)>=(m:GetAttribute("Cap") or 4) then return end
    Wanted.add(p,1,"cop")
end
function Wanted.clear(p) setStars(p,0) return 0 end
function Wanted.seen(p) if stars(p)>0 then seenAt[p]=math.max(seenAt[p] or 0,os.clock()) if p:GetAttribute("Lost") then p:SetAttribute("Lost",nil) end end return stars(p) end
-- nobody sees him just now: another car, another colour or new plates help
function Wanted.hidden(p) return stars(p)>0 and os.clock()-(seenAt[p] or 0)>2.5 end
function Wanted.changed(p,share) if Wanted.hidden(p) then seenAt[p]-=searchTime(stars(p),p)*(share or .5) return true end return false end
-- ServerStorage BindableFunction only: Teller's actual alarm lifecycle, never a client remote.
function Wanted.patrolOpen(p,site,episode) local q=Atelier.career and Atelier.career.patrol if q then q.record(p,site,episode) end end
function Wanted.patrolClose(p,site,episode) local q=Atelier.career and Atelier.career.patrol if q then q.close(p,site,episode) end end
function Wanted.bust(p,kind)
    if kind=="wasted" and not p:GetAttribute("OnFoot") and Atelier.blow then return Atelier.blow(p,nil,"wasted") end -- R59: the car goes up first
    bust(p,kind or "busted") return true
end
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
                if idle>2.5+searchTime(n,p) then
                    p:SetAttribute("SearchFrom",nil) p:SetAttribute("Lost",nil) setStars(p,0)
                    footRemote:FireClient(p,"note","ВЫ ОТОРВАЛИСЬ ОТ ПОЛИЦИИ")
                else
                    local from=workspace:GetServerTimeNow()-(idle-2.5)
                    local old=p:GetAttribute("SearchFrom")
                    if not old or math.abs(old-from)>.6 then p:SetAttribute("SearchTime",searchTime(n,p)) p:SetAttribute("SearchFrom",from) p:SetAttribute("Lost",from+searchTime(n,p)) end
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
            profile=profile,carAt=carAt,carStamp=carStamp,damageAt=damageAt,rootOf=rootOf,store=store,players=function() return Players:GetPlayers() end,
            patrolSeen=function(p) if stars(p)>0 then Wanted.seen(p) end end,
            driving=function(p) return Atelier.hustle and Atelier.hustle.model(p) or profile[p] and type(profile[p].life)=="table" and profile[p].life.car or "kanzo" end,
            season=function(p,n) if Atelier.season then Atelier.season.add(p,n) end end,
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
            Economy=Economy,stars=stars,setStars=setStars,profile=profile,carAt=carAt,carStamp=carStamp,damageAt=damageAt,rootOf=rootOf,store=store,publish=publish,career=Atelier.career,
            hidden=Wanted.hidden,
            touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})
    end)
    if not ok then warn("[NYD] city life: "..tostring(err)) end
end)
local Cops={}
-- Test the driver door, passenger door and rear clearance in car-local space.
function Atelier.exitPoint(car,yaw,clear,first)
    local frame=CFrame.new(car)*CFrame.Angles(0,-yaw,0)
    local ways={Vector3.new(-6.8,0,0),Vector3.new(6.8,0,0),Vector3.new(0,0,11.8)}
    if first==2 or first==3 then table.insert(ways,1,table.remove(ways,first)) end -- R96: the street traffic lives on the player's device
    for _,offset in ipairs(ways) do
        local pos=frame*offset
        local floor=clear(pos)
        if floor then return CFrame.new(pos.X,floor+3.45,pos.Z)*frame.Rotation end
    end
end
-- out of the car on foot: by himself (op "exit"), or dragged out by the police (R146, Wanted.pull)
function Atelier.letOut(p,arg)
    local root,h=rootOf(p)
    do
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
        end,arg)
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
        -- A showcase can only refer to the car from this real, accepted public exit.
        local id=p:GetAttribute("NYDOwnDriving")
        Atelier.showcaseParking[p]=type(id)=="string" and {id=id,at=car,char=p.Character} or nil
        p:SetAttribute("OnFoot",true)
        task.delay(6,function() if root.Parent and root.Anchored and p:GetAttribute("OnFoot") then root.Anchored=false end end)
        return true
    end
end
-- R146: an officer at the door of a car that stands: he pulls the driver out into the road. On foot he has a moment to run, to shoot or to give up
function Wanted.pull(p,side)
    if p:GetAttribute("OnFoot") or p:GetAttribute("Ride") or stars(p)<1 then return false end
    if not Atelier.letOut(p,side==1 and 2 or 1) then return false end
    p:SetAttribute("Dazed",workspace:GetServerTimeNow()+1.5) Atelier.pulled=Atelier.pulled or setmetatable({},{__mode="k"}) Atelier.pulled[p]=os.clock()
    footRemote:FireClient(p,"note","ВАС ВЫТАЩИЛИ ИЗ МАШИНЫ  •  БЕГИТЕ ИЛИ СДАВАЙТЕСЬ") return true
end
footRemote.OnServerEvent:Connect(function(p,op,arg,car0,how)
    local root,h=rootOf(p) if p:GetAttribute("Down") then return end -- R151
    if op=="exit" then Atelier.letOut(p,arg)
    elseif op=="landed" then
        if p:GetAttribute("OnFoot") and root and root.Anchored then root.Anchored=false root.AssemblyLinearVelocity=Vector3.zero end
    elseif op=="enter" and not p:GetAttribute("Luna") then
        if p:GetAttribute("InStore") or p:GetAttribute("InApartment") then return end
        local car=carAt[p]
        if not p:GetAttribute("OnFoot") or not root or not car or p:GetAttribute("NoCar") or p:GetAttribute("Ride") then return end
        if (root.Position-car).Magnitude>22 or os.clock()-(Atelier.pulled and Atelier.pulled[p] or -9)<2.2 then return end
        toCar(p)
    elseif op=="seen" then Wanted.seen(p)
    elseif op=="ram" then Atelier.ram(p,arg,how)
    elseif op=="repair" and not p:GetAttribute("OnFoot") then p:SetAttribute("CarHealth",100)
    elseif op=="hijack" and typeof(arg)=="Vector3" then
        -- The auction edition is never a stealable roadside model; its shared base asset remains mapped normally.
        if type(car0)=="number" and Atelier.motors and Atelier.motors[car0] and Atelier.motors[car0].auctionOnly then return end
        local tank=how=="tank" or how=="tank2" -- R89: a carrier of the army is long
        if p:GetAttribute("InStore") or p:GetAttribute("InApartment") or not p:GetAttribute("OnFoot") or p:GetAttribute("Ride") or not root or not ((root.Position-arg).Magnitude<=(tank and 26 or 20)) then return end
        if tank then if not Force.take(p,how,root.Position) then return end how="police" end
        local van=type(car0)=="number" and Atelier.motors and Atelier.motors[car0] and Atelier.motors[car0].id=="street_cash" if (how=="cash")~=(van==true) then return end if van and not (Atelier.convoy and Atelier.convoy.take(p,root.Position)) then return end
        if Atelier.cannonCar(car0) and not tank then return end
        carAt[p]=arg carStamp[p]=os.clock() p:SetAttribute("CarPos",arg) p:SetAttribute("NoCar",false) p:SetAttribute("NYDOwnDriving",nil)
        p:SetAttribute("Stolen",type(car0)=="number" or nil)
        toCar(p)
        Wanted.changed(p,.5)
        if Atelier.hustle then if type(car0)=="number" then Atelier.hustle.stolen(p,car0,how) else Atelier.hustle.drop(p) end end
        if how=="police" then Wanted.add(p,1,"police_car") end
    elseif op=="cannon" and typeof(arg)=="Vector3" then if Atelier.armour then Atelier.armour.fire(p,arg) end -- R89
    elseif op=="alarm" and typeof(arg)=="Vector3" then -- R83: the last pick broke in the lock of a parked car
        if not p:GetAttribute("OnFoot") or not root or (root.Position-arg).Magnitude>30 then return end
        Atelier.alarmAt=Atelier.alarmAt or setmetatable({},{__mode="k"})
        if os.clock()-(Atelier.alarmAt[p] or -99)<20 then return end
        Atelier.alarmAt[p]=os.clock()
        if stars(p)==0 then setStars(p,1) end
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
    elseif op=="windowshot" then Force.window(p,arg,stars(p))
    elseif op=="runover" and typeof(arg)=="Instance" then Cops.runover(p,arg)

    end
end)
-- ===== R59: rockets, grenades and the cars of players =====
-- Street cars and pedestrians exist only on the devices, so the rocket is flown here (walls, officers) and on the device of
-- the shooter (everything else). The device reports what it met ("boom"); the place must lie on the real flight.
-- R84: passengers
task.spawn(function() Atelier.ride=require(store:WaitForChild("Ride")).server({store=store,players=Players,rootOf=rootOf,carAt=carAt,carBearing=carBearing,Motors=require(store:WaitForChild("Motors")),stars=stars,setStars=setStars,
    index=function(p) return Atelier.showcaseIndex[p] end,
    spot=function(p,at,yaw,seat)
        local ray=RaycastParams.new() ray.FilterDescendantsInstances={p.Character} ray.RespectCanCollide=true
        local function probe(pos)
            local ground=workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-8,0),ray)
            if ground and ground.Normal.Y>.7 and math.abs(ground.Position.Y-at.Y)<2.5 then return ground.Position.Y end
        end
        local frame=CFrame.new(at)*CFrame.Angles(0,-yaw,0)
        for _,x in ipairs(seat==2 and {-6.8,6.8,-9.5} or {6.8,-6.8,9.5}) do local pos=frame*Vector3.new(x,0,seat and seat>1 and 2.5 or 0) local y=probe(pos) if y then return CFrame.new(pos.X,y+3.45,pos.Z)*frame.Rotation end end
    end}) end)
Atelier.air,Atelier.calm,Atelier.serial,Atelier.shots={},setmetatable({},{__mode="k"}),0,setmetatable({},{__mode="k"})
function Atelier.blow(v,by,kind) -- the car of player v goes up
    if (Atelier.calm[v] or 0)>os.clock() or not carAt[v] then return false end
    Atelier.calm[v]=os.clock()+16
    v:SetAttribute("CarHealth",0) v:SetAttribute("NYDOwnDriving",nil)
    armsRemote:FireAllClients("carboom",v.UserId,carAt[v],carBearing[v] or 0)
    if Atelier.ride then -- R84: who rides along is thrown out, badly hurt
        for _,q in pairs(table.clone(Atelier.ride.with[v] or {})) do Atelier.ride.leave(q,"blown") local _,h=rootOf(q) if h then R.damagePlayer(q,h,65) end end
    end
    if by and by~=v then
        footRemote:FireClient(by,"note","ВЫ ВЗОРВАЛИ МАШИНУ ИГРОКА "..v.DisplayName)
        Wanted.add(by,1.4,"car")
    end
    task.delay(2.3,function()
        if not v.Parent then return end
        if v:GetAttribute("OnFoot") then
            v:SetAttribute("NoCar",true) v:SetAttribute("CarHealth",100)
            if Atelier.hustle then Atelier.hustle.drop(v) end
            footRemote:FireClient(v,"note",(by and by~=v and "ВАШУ МАШИНУ ВЗОРВАЛ "..by.DisplayName or "ВАША МАШИНА ВЗОРВАЛАСЬ").."  •  ОНА СНОВА В ПАРКИНГЕ")
        else bust(v,kind or "blown",by and by~=v and by.DisplayName or nil) end
    end)
    return true
end
local function parked(v) return not carAt[v] or v:GetAttribute("NoCar") or v:GetAttribute("Studio") or v:GetAttribute("InParking") or (v:GetAttribute("ShopVisit") or 0)~=0 or (Atelier.calm[v] or 0)>os.clock() end
-- R89: what the player drives, by his stolen car or his own
Atelier.byId={} for _,m in ipairs(require(store:WaitForChild("Motors"))) do if m.id then Atelier.byId[m.id]=m end end
function Atelier.driven(p) local id=Atelier.hustle and Atelier.hustle.model(p) or p:GetAttribute("NYDOwnDriving") return id and Atelier.byId[id] or nil end
function Atelier.cannonCar(i) local m=type(i)=="number" and require(store.Motors)[i] return m and m.cannon==true or false end
-- R148: what is fitted to the car he drives (his own, or a borrowed one)
function Atelier.fitted(p)
    local m=Atelier.driven(p) if not m or not m.id then return nil end
    local l=profile[p] and profile[p].life local q=type(l)=="table" and type(l.mods)=="table" and l.mods[m.id] if Atelier.loans then q=Atelier.loans.mods(p,m.id) or q end
    return type(q)=="table" and type(q.on)=="table" and q.on or nil,m
end
Force.run=function(p) local on,m=Atelier.fitted(p) return m and m.armour and 3 or on and type(on.run)=="number" and on.run or 1 end
-- everybody near hears the armour ring and sees the sparks: B a bullet, R a rocket or a blast it has stood
Force.ring=function(v,kind,q)
    local at=carAt[v] if not at then return end local t=os.clock() Atelier.rang=Atelier.rang or setmetatable({},{__mode="k"})
    if kind=="B" and t-(Atelier.rang[v] or -9)<.16 then return end Atelier.rang[v]=t
    local yaw=v:GetAttribute("PatrolHeading") or 0 local o=q and CFrame.Angles(0,-yaw,0)*Vector3.new(q.X*3.7,1.8+q.Y*1.6,q.Z*7) or Vector3.new(0,2.4,0) local p=at+o
    v:SetAttribute("PlateRing",string.format("%s;%.1f;%.1f;%.1f;%d",kind,p.X,p.Y,p.Z,math.floor(t*100)%1000))
end
task.spawn(function() while true do task.wait(1) for _,p in ipairs(Players:GetPlayers()) do
    local ok,on,m=pcall(Atelier.fitted,p) local a=ok and (m and m.armour and 4 or on and type(on.armour)=="number" and m and Atelier.plates.PLATES[m.id] and on.armour) or nil
    if p:GetAttribute("OnFoot") or p:GetAttribute("NoCar") then a=nil end if p:GetAttribute("Plated")~=a then p:SetAttribute("Plated",a) end
end end end)
Force.share=function(p)
    local m=Atelier.driven(p) local k=m and m.armour or 1
    if m and m.id and not m.armour then local l=profile[p] and profile[p].life local q=type(l)=="table" and type(l.mods)=="table" and l.mods[m.id] if Atelier.loans then q=Atelier.loans.mods(p,m.id) or q end local on=type(q)=="table" and type(q.on)=="table" and q.on.armour -- R98: plates from the workshop
        if type(on)=="number" and Atelier.plates.PLATES[m.id] then k=Atelier.plates.shield({armour=on}) end end
    return k
end
-- R143: two players have run into one another and only one device has noticed it: the other one is told. Checked: both drive, they are
-- close, the figures are those of a crash and not of a cannon. It changes nothing on the server: each device moves its own car.
Atelier.ramAt=setmetatable({},{__mode="k"})
function Atelier.ram(p,uid,q)
    if type(uid)~="number" or type(q)~="table" or parked(p) then return end
    local t=os.clock() if t-(Atelier.ramAt[p] or -9)<.3 then return end
    local v=Players:GetPlayerByUserId(uid) if not v or v==p or parked(v) or p:GetAttribute("Peace") or v:GetAttribute("Peace") then return end
    if not carAt[p] or not carAt[v] or (carAt[p]-carAt[v]).Magnitude>34+math.min(60,((Atelier.pace[p] or 0)+(Atelier.pace[v] or 0))*.2) then return end
    local o={s=q.s==true} for k,m in pairs({r=9,a=20,c=230,x=170,z=170,w=4.2,nx=1,nz=1,m=9000}) do local n=q[k] if type(n)~="number" or n~=n then return end o[k]=math.clamp(n,-m,m) end
    o.c=math.max(0,o.c) o.m=math.max(600,o.m) if (o.x^2+o.z^2)^.5>o.c*2.4+12 then return end
    Atelier.ramAt[p]=t footRemote:FireClient(v,"ram",p.UserId,o) return true
end
function Atelier.hurtCar(v,amount,by)
    if parked(v) or amount<=0 then return end
    if by and by~=v and Atelier.gang and (Atelier.gang.mates(by,v) or (by:GetAttribute("Peace") or v:GetAttribute("Peace")) and not (Atelier.swat and Atelier.swat.law(by,v))) then return end -- R90
    if by and by~=v and Atelier.swat then if Atelier.swat.law(by,v)==false then return end amount*=Atelier.swat.weight(by,v) end -- R104
    local share=Force.share(v) local blow=amount amount*=share
    local left=math.max(0,(v:GetAttribute("CarHealth") or 100)-amount)
    if share<=.5 and left>0 and blow>=45 then v:SetAttribute("CarHealth",left) Force.ring(v,"R") end -- R148: it has stood a rocket
    if left<=0 then if by and by~=v and Atelier.gang then Atelier.gang.last[v]={p=by,t=os.clock()} pcall(Atelier.gang.fell,v) end Atelier.blow(v,by) else v:SetAttribute("CarHealth",left) end
    if by then armsRemote:FireClient(by,"mark",left<=0 and 3 or 1) if stars(by)==0 then Wanted.add(by,1,"car") end end
end
-- a bullet of p struck the car of another player on p's device: the car must be near the line of the last shot
-- R80: where in the body: q from -1 to 1 across, up and along (as the police's bullets, Force.hit), dir: its way in the car's own frame.
-- The shooter's device sees the car where it is drawn and tells both; here they only choose the pane, tyre or panel.
function Atelier.carHit(p,uid,pos,q,dir)
    local s=Atelier.shots[p]
    if not s or os.clock()-s.t>1.2 or s.left<=0 or type(uid)~="number" or typeof(pos)~="Vector3" then return end
    local v=Players:GetPlayerByUserId(uid)
    if not v or v==p and not p:GetAttribute("OnFoot") or parked(v) then return end
    local car=carAt[v]+Vector3.new(0,2,0) local ok
    for _,d in ipairs(s.dirs) do
        local along=(car-s.origin):Dot(d)
        if along>-9 and along<s.w.range and (s.origin+d*along-car).Magnitude<13+math.min(34,(Atelier.pace[v] or 0)*.16) then ok=along break end
    end
    if not ok then return end
    s.left-=1
    if typeof(q)=="Vector3" and typeof(dir)=="Vector3" and q.Magnitude<4 and dir.Magnitude>.5 and dir.Magnitude<1.5 then
        Force.mark(v,Vector3.new(math.clamp(q.X,-1,1),math.clamp(q.Y,-1,1),math.clamp(q.Z,-1,1)),dir.Unit,p)
    end
    Atelier.hurtCar(v,s.w.damage*.22*Atelier.shoot.fade(s.k,s.w.range,math.max(0,ok)),v~=p and p or nil)
end
-- a bullet in the car of v is seen by everybody near: holes, cracked and fallen panes, flat tyres
Force.spread=function(v,q,dir,by)
    local at=carAt[v] if not at then return end
    for _,peer in ipairs(Players:GetPlayers()) do
        if peer~=v and peer~=by then
            local r=peer.Character and peer.Character:FindFirstChild("HumanoidRootPart")
            local pos=peer:GetAttribute("OnFoot") and r and r.Position or carAt[peer]
            if pos and (pos-at).Magnitude<420 then armsRemote:FireClient(peer,"carmark",v.UserId,q,dir) end
        end
    end
end
-- R85: a burning puddle. Whoever stands in it is hurt twice a second; a car over it loses its health slowly.
function Atelier.blaze(p,pos,w,params)
    task.spawn(function()
        for i=1,w.fire*2 do
            if not p.Parent then return end
            local seen={}
            for _,b in ipairs(workspace:GetPartBoundsInRadius(pos,w.radius)) do
                local m=b:FindFirstAncestorOfClass("Model") local h=m and m:FindFirstChildOfClass("Humanoid") local r=h and m:FindFirstChild("HumanoidRootPart")
                if r and h.Health>0 and not seen[m] and math.abs(r.Position.Y-pos.Y)<7 then
                    seen[m]=true
                    local who=Players:GetPlayerFromCharacter(m) local d=Vector3.new(r.Position.X-pos.X,0,r.Position.Z-pos.Z)
                    local block=workspace:Raycast(pos+Vector3.new(0,2,0),r.Position-pos-Vector3.new(0,2,0),params)
                    if d.Magnitude<=w.radius*.85 and (who==p or not block or block.Instance:IsDescendantOf(m)) then
                        if who==p then R.damagePlayer(p,h,5,pos)
                        elseif who then if Atelier.gang then Atelier.gang.strike(p,who,h,9,pos) end
                        elseif not who then
                            m:SetAttribute("LastHit",d.Magnitude>.1 and d.Unit*.4 or Vector3.new(0,0,.4))
                            h:TakeDamage(i==1 and w.damage or 11) if i==1 or h.Health<=0 then armsRemote:FireClient(p,"mark",h.Health<=0 and 3 or 1) end
                            if h.Health<=0 then Wanted.fallen(p,m) end
                        end
                    end
                end
            end
            for _,v in ipairs(Players:GetPlayers()) do if not parked(v) and (carAt[v]-pos).Magnitude<w.radius+2 then Atelier.hurtCar(v,3.2,p) end end
            task.wait(.5)
        end
    end)
end
function Atelier.detonate(f,pos)
    if f.done then return end
    if f.force then f.done=true Force.detonate(f,pos) return end
    f.done=true Atelier.air[f.id]=nil
    local p,w=f.p,f.w
    if not p.Parent then return end
    armsRemote:FireAllClients("blast",p.UserId,pos,w.radius,f.id,f.k)
    if w.fire then Atelier.blaze(p,pos,w,f.params) return end
    local seen={}
    for _,b in ipairs(workspace:GetPartBoundsInRadius(pos,w.radius)) do
        local m=b:FindFirstAncestorOfClass("Model")
        local h=m and m:FindFirstChildOfClass("Humanoid")
        local r=h and m:FindFirstChild("HumanoidRootPart")
        if r and h.Health>0 and not seen[m] then
            seen[m]=true
            local who=Players:GetPlayerFromCharacter(m)
            local diff=r.Position-pos
            local block=workspace:Raycast(pos,diff,f.params)
            if diff.Magnitude<w.radius and (who==p or not block or block.Instance:IsDescendantOf(m)) then
                local hurt=w.damage*(1-(diff.Magnitude/w.radius)^2)
                if who==p then R.damagePlayer(p,h,math.min(90,hurt*.7),pos) -- too close to one's own blast
                elseif who then if Atelier.gang and Atelier.gang.strike(p,who,h,hurt,pos) then armsRemote:FireClient(p,"mark",h.Health<=0 and 3 or 1) end
                elseif not who then
                    m:SetAttribute("LastHit",diff/math.max(diff.Magnitude,.1))
                    h:TakeDamage(hurt) armsRemote:FireClient(p,"mark",h.Health<=0 and 3 or 1)
                    if h.Health<=0 then Wanted.fallen(p,m) end
                end
            end
        end
    end
    if Atelier.gold then Atelier.gold.blast(p,pos,math.clamp(w.damage*5,300,1800)) end
    for _,v in ipairs(Players:GetPlayers()) do
        if not parked(v) then
            local d=math.max(0,(carAt[v]+Vector3.new(0,1.8,0)-pos).Magnitude-6)
            if d<w.radius then Atelier.hurtCar(v,w.damage*(1-d/w.radius),p) end
        end
    end
end
function Atelier.report(p,id,pos)
    local f=type(id)=="number" and Atelier.air[id]
    if not f or f.p~=p or typeof(pos)~="Vector3" or pos~=pos then return end
    local best=1e9
    if f.seek then local v,d=f.v,pos-f.now local k=math.clamp(d:Dot(v)/v:Dot(v),-.6,.6) best=(d-v*k).Magnitude*.6 else -- R143: a rocket that bends has no curve one could reckon
    for t=0,math.min(7,os.clock()-f.t0+.5),.02 do best=math.min(best,(Atelier.shoot.arc(f.origin,f.v,f.w.drop,t)-pos).Magnitude) end end
    if best>9 or f.stop and (pos-f.origin).Magnitude>(f.stop-f.origin).Magnitude+9 then return end
    Atelier.detonate(f,pos)
end
-- R143: a rocket that follows. The device of the shooter says ten times a second where its target is (street cars are known only there); the
-- way, how sharply it can turn and the blast are decided here, and everybody is told each bend.
function Atelier.steer(p,n,pos)
    if typeof(pos)~="Vector3" or pos~=pos then return end
    for _,f in pairs(Atelier.air) do if f.p==p and f.seek and f.seek.n==n then
        local t=os.clock() local most=30+260*math.min(1,t-f.seek.t) if (pos-f.seek.at).Magnitude<=most then f.seek.at=pos f.seek.t=t end return true end end
end
function Atelier.flak(p,k,a,b) -- R159: a rocket meets the machine of another player
    if k~="rocket" or not Atelier.copter or not Atelier.copter.hit then return end local d=b-a if d.Magnitude<.01 then return end
    local hit,at=Atelier.copter.hit(p,a,d.Unit,d.Magnitude,1,nil,true) return hit and at or nil
end
function Atelier.seeker(f)
    local w,params=f.w,f.params local at,v=f.origin,f.v.Unit*w.arc local way,told,last=0,0,os.clock() f.v=v f.now=at
    while way<w.range*1.6 and os.clock()-f.t0<6 and not f.done do
        task.wait(.033) local t=os.clock() local dt=math.min(.1,t-last) last=t
        local to=f.seek.at-at
        if to.Magnitude>1 then
            local a,b=v.Unit,to.Unit local angle=math.acos(math.clamp(a:Dot(b),-1,1)) local most=w.agile*dt
            if angle>.001 then v=a:Lerp(b,math.min(1,most/angle)).Unit*w.arc end
        end
        local step=v*dt
        if to.Magnitude<step.Magnitude+5 and to.Unit:Dot(v.Unit)>.5 then Atelier.detonate(f,f.seek.at) return end
        local hit=workspace:Raycast(at,step,params)
        local contact=Force.rocket(f.p,f.k,at,hit and hit.Position or at+step) or Atelier.flak(f.p,f.k,at,hit and hit.Position or at+step)
        if contact then Atelier.detonate(f,contact) return end
        if hit then at=hit.Position+hit.Normal*.16 break end
        at+=step way+=step.Magnitude f.now=at f.v=v
        if t-told>.1 then told=t armsRemote:FireAllClients("bend",f.p.UserId,f.id,at,v) end
    end
    if f.done then return end
    f.stop=at f.now=at task.wait(.2) Atelier.detonate(f,at)
end
function Atelier.launch(p,c,k,w,origin,dir,params,seek)
    Atelier.serial+=1
    local f={id=Atelier.serial,p=p,k=k,w=w,origin=origin,v=dir*w.arc+Vector3.new(0,(k=="grenade" or k=="molotov") and 20 or w.drop*(w.zero or 0)/w.arc/2,0),params=params,t0=os.clock()}
    Atelier.air[f.id]=f
    armsRemote:FireAllClients("fly",p.UserId,f.id,k,origin,f.v,w.drop)
    Wanted.add(p,k=="molotov" and .7 or 1,"rocket")
    shotEvent:Fire(p,origin,nil,origin+dir*6)
    if seek and w.agile then f.seek={n=seek.n,at=seek.at,t=os.clock()} f.now=origin task.spawn(Atelier.seeker,f) return f end
    task.spawn(function()
        local at,way,t=origin,0,0
        while t<6.5 and way<w.range and not f.done do
            task.wait(.033) t=os.clock()-f.t0
            local to=Atelier.shoot.arc(origin,f.v,w.drop,t) local d=to-at
            local hit=d.Magnitude>.01 and workspace:Raycast(at,d,params)
            local contact=Force.rocket(p,k,at,hit and hit.Position or to) or Atelier.flak(p,k,at,hit and hit.Position or to)
            if contact then Atelier.detonate(f,contact) return end
            way+=d.Magnitude
            if hit then at=hit.Position+hit.Normal*.16 break end
            at=to
        end
        if f.done then return end
        f.stop=at
        task.wait(.45) -- the word of the shooter's device may still be on its way
        Atelier.detonate(f,at)
    end)
end
Atelier.armour=require(store:WaitForChild("Armour")).server({rootOf=rootOf,carAt=carAt,motor=Atelier.driven,launch=Atelier.launch})
Force.start(store,R,footRemote,bust,Atelier.detonate,require(script.Parent:WaitForChild("Cops")))
Force.downed=function(p,kind) Wanted.add(p,1,kind=="air" and "heli" or "armour") end
do
    local ok,err=pcall(function()
        for k,w in pairs(WEAPONS) do if not w.melee and not w.pass then require(store:WaitForChild("Guards")).TITLE[k]=w.title end end
        Atelier.guards=require(store:WaitForChild("Guards")).start({R=R,store=store,cops=require(script.Parent:WaitForChild("Cops")),players=Players,give=Atelier.pick,say=function(p,text) footRemote:FireClient(p,"note",text) end,
            against=function(p) local k=Atelier.gang and Atelier.gang.last[p] return k and os.clock()-k.t<15 and k.p.Parent and k.p or nil end})
        Atelier.convoy=require(store:WaitForChild("Convoy")).server({R=R,store=store,players=Players,Guards=Atelier.guards,teller=require(script.Parent:WaitForChild("Teller")),
            rest=function(p) local l=profile[p] and profile[p].life local t=type(l)=="table" and tonumber(l.truck) or 0 return math.clamp(t+240-os.time(),0,240) end,
            robbed=function(p) local pr=profile[p] if pr then if type(pr.life)~="table" then pr.life={} end pr.life.truck=os.time() pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
            wallet=function(p,sum,why) return Economy.add(p,sum,why) end,wanted=function(op,...) local f=Wanted[op] return f and f(...) end})
        Atelier.heist=require(store:WaitForChild("Heist")).server({R=R,store=store,players=Players,profile=profile,Force=Force,tide=require(script.Parent:WaitForChild("Teller")).door,
            json=function(t) return HttpService:JSONEncode(t) end,mark=Atelier.changed,spend=function(p,sum) return Economy.spend(p,sum,"black_market") end,
            add=function(p,sum,why) return Economy.add(p,sum,why) end,wanted=function(op,...) local f=Wanted[op] return f and f(...) end})
        Atelier.liberty=require(store:WaitForChild("Liberty")).server({R=R,store=store,players=Players,Guards=Atelier.guards})
        Atelier.gang=require(store:WaitForChild("Gang")).server({R=R,store=store,players=function() return Players:GetPlayers() end,profile=profile,Economy=Economy,Guards=Atelier.guards,place=Atelier.guards.place,
            touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,wanted=function(p,n,why) Wanted.add(p,n,why) end,
            mates=function(p,q) local ride=Atelier.ride if ride~=nil and (ride.driver(p)==q or ride.driver(q)==p) then return true end local h=Atelier.heist return h~=nil and h.of~=nil and h.of[p]~=nil and h.of[p]==h.of[q] end, -- R146: nor those who rob the bank together
            struck=function(p,q) if Atelier.fight then Atelier.fight.hit(p,q) end end,fell=function(p,q,again,officer) if Atelier.fight then return Atelier.fight.fell(p,q,again,officer) end return 0,0 end,hurt=function(p,h,damage,from) R.damagePlayer(p,h,damage,from) end,
            event=function(p,kind) if Atelier.career then pcall(Atelier.career.event,p,kind) end end,
            law=function(p,q) if Atelier.swat then return Atelier.swat.law(p,q) end end,weight=function(p,q) return Atelier.swat and Atelier.swat.weight(p,q) or 1 end,felled=function(p,q) return Atelier.swat and Atelier.swat.felled(p,q) end})
    end)
    if not ok then warn("[NYD] guards: "..tostring(err)) end
    -- R104: UNIT 9 and BLACKROCK (modules Swat and Jail)
    ok,err=pcall(function()
        local SwatM=require(store:WaitForChild("Swat")) local function touch(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end local function note(p,text) footRemote:FireClient(p,"note",text) end
        local function stand(p,cf) return Atelier.estate and Atelier.estate.leaveAt(p,cf) end local function event(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end
        local function give(p,id,pos,yaw) return Atelier.estate and Atelier.estate.give(p,id,pos,yaw) end
        local function strip(p) for _,b in ipairs({p:FindFirstChild("Backpack") or false,p.Character or false}) do if b then for _,t in ipairs(b:GetChildren()) do if t:IsA("Tool") and t:GetAttribute("Kind") then t:Destroy() end end end end end
        -- the net over a player: he sits, held by the server, until his time is up or he has torn it
        local function dome(ch,h,sec)
            local r=ch.HumanoidRootPart h:UnequipTools() local cf=r.CFrame local floor_=cf.Y-h.HipHeight-r.Size.Y*.5 local look=Vector3.new(cf.LookVector.X,0,cf.LookVector.Z) look=look.Magnitude>.05 and look.Unit or Vector3.new(0,0,-1)
            local sit=nil pcall(function() local clip=Instance.new("Animation") clip.AnimationId="rbxassetid://2506281703" sit=(h:FindFirstChildOfClass("Animator") or Instance.new("Animator",h)):LoadAnimation(clip) sit.Priority=Enum.AnimationPriority.Action4 sit.Looped=true sit:Play(.12) end)
            r.AssemblyLinearVelocity=Vector3.zero r.Anchored=true local low=Vector3.new(cf.X,floor_+r.Size.Y*.5+.34,cf.Z) r.CFrame=CFrame.lookAt(low,low+look)
            local at=Vector3.new(cf.X,floor_,cf.Z) local list={} pcall(function() list=require(store:WaitForChild("Guns")).net(CFrame.lookAt(at,at+look),ch) end) local off=false
            local function release() if off then return end off=true for _,q in ipairs(list) do q:Destroy() end if sit then pcall(function() sit:Stop(.15) end) end if r.Parent then local up=Vector3.new(cf.X,floor_+h.HipHeight+r.Size.Y*.5+.1,cf.Z) r.CFrame=CFrame.lookAt(up,up+look) r.Anchored=false end end
            task.delay(sec,release) return release
        end
        Atelier.jail=require(store:WaitForChild("Jail")).server({R=R,store=store,players=function() return Players:GetPlayers() end,profile=profile,touch=touch,rootOf=rootOf,Economy=Economy,note=note,stars=stars,setStars=setStars,Guards=Atelier.guards,stand=stand,
            home=function(p) if Atelier.estate then Atelier.estate.arrive(p) end end,strip=strip,arm=function(p) local pr=profile[p] if pr then for _,k in ipairs(ORDER) do if k=="pistol" or pr.owned[k] then giveWeapon(p,k) end end end end,
            car=give,event=event,dress=function(p,on) if p.Character then SwatM.dress(p.Character,on and "inmate" or nil) end end,onEscape=function(p,by,left) if Atelier.swat then Atelier.swat.escape(p,by,left) end end})
        Atelier.swat=SwatM.server({R=R,store=store,players=function() return Players:GetPlayers() end,profile=profile,touch=touch,rootOf=rootOf,carAt=carAt,pace=Atelier.pace,bearing=carBearing,Economy=Economy,note=note,stars=stars,setStars=setStars,Guards=Atelier.guards,
            place=Atelier.guards.place,young=function(p) return Atelier.gang~=nil and Atelier.gang.young(p) end,bust=bust,stand=stand,car=give,dome=dome,jail=function() return Atelier.jail end,event=event,
            give=function(p,k) local pr=profile[p] local had=pr and (pr.owned[k] or pr.found and pr.found[k]) if had and pr.ammo[k] and pr.ammo[k].stock>=WEAPONS[k].reserve then return false end local ok=Atelier.pick(p,k)
                if ok and pr.ammo[k] and WEAPONS[k].reserve then pr.ammo[k].stock=math.max(pr.ammo[k].stock,WEAPONS[k].reserve) for _,b in ipairs({p:FindFirstChild("Backpack") or false,p.Character or false}) do if b then for _,t in ipairs(b:GetChildren()) do if t:IsA("Tool") and t:GetAttribute("Kind")==k then Atelier.sync(t,pr.ammo[k]) end end end end end return ok and not had end,
            blast=function(at) armsRemote:FireAllClients("blast",0,at,13,0,"grenade") end,
            take=function(p,kinds) local pr=profile[p] if not pr then return end for k in pairs(kinds or {}) do if not pr.owned[k] and pr.found and pr.found[k] then pr.found[k]=nil pr.ammo[k]=nil for _,b in ipairs({p:FindFirstChild("Backpack") or false,p.Character or false}) do if b then for _,t in ipairs(b:GetChildren()) do if t:IsA("Tool") and t:GetAttribute("Kind")==k then t:Destroy() end end end end end end end,
            indoors=function(p) return p:GetAttribute("InApartment") or p:GetAttribute("InParking") or p:GetAttribute("Studio") or p:GetAttribute("InScene") or p:GetAttribute("GuestVisit") end})
    end)
    if not ok then warn("[NYD] squad: "..tostring(err)) end
    ok,err=pcall(function() -- R146: prices on heads, revenge, the crate on a parachute
        Atelier.fight=require(store:WaitForChild("Fight")).server({R=R,store=store,players=function() return Players:GetPlayers() end,place=Atelier.guards.place,stars=stars,Economy=Economy,Guards=Atelier.guards,rootOf=rootOf,
            near=function(at) return Atelier.swat and Atelier.swat.near(at) end,pick=function(p,k) local ok=Atelier.pick(p,k) return ok end,title=function(k) return WEAPONS[k] and WEAPONS[k].title or nil end,
            mates=function(p,q) return Atelier.gang~=nil and Atelier.gang.mates(p,q) end,note=function(p,text) footRemote:FireClient(p,"note",text) end,event=function(p,kind) if Atelier.career then pcall(Atelier.career.event,p,kind) end end})
    end)
    if not ok then warn("[NYD] fight: "..tostring(err)) end
    ok,err=pcall(function() -- R151: help on the ground, the golden case, a race out of nothing
        Atelier.party=require(store:WaitForChild("Party")).server({R=R,store=store,players=function() return Players:GetPlayers() end,place=Atelier.guards.place,rootOf=rootOf,stars=stars,Economy=Economy,wanted=function(p,n) Wanted.add(p,n,"case") end,
            officer=function(p) return Atelier.swat~=nil and Atelier.swat.on[p]~=nil end,mates=function(p,q) return Atelier.gang~=nil and Atelier.gang.mates(p,q) end,near=function(at) return Atelier.swat and Atelier.swat.near(at) end,
            last=function(p) local k=Atelier.gang and Atelier.gang.last[p] return k and os.clock()-k.t<12 and k.p.Parent and k or nil end,keep=function(p) local k=Atelier.gang and Atelier.gang.last[p] if k then k.t=os.clock() end local s=Atelier.swat and Atelier.swat.took[p] if s then s.t=os.clock() end end,
            note=function(p,text) footRemote:FireClient(p,"note",text) end,event=function(p,kind) if Atelier.career then pcall(Atelier.career.event,p,kind) end end,quiet=function() return Atelier.fight~=nil and Atelier.fight.drop~=nil or workspace:GetAttribute("NYDGold")~=nil end})
    end)
    if not ok then warn("[NYD] party: "..tostring(err)) end
    -- R105: the golden convoy
    ok,err=pcall(function()
        local teller=require(script.Parent:WaitForChild("Teller"))
        Atelier.gold=require(store:WaitForChild("Gold")).server({R=R,store=store,players=function() return Players:GetPlayers() end,place=Atelier.guards.place,pay=function(p,sum,why) return Economy.add(p,sum,why) end,stars=stars,wanted=function(p,n) Wanted.add(p,n,"guards") end,
            officer=function(p) return Atelier.swat~=nil and Atelier.swat.on[p]~=nil end,xp=function(p,n) if Atelier.swat then Atelier.swat.xp(p,n) end end,event=function(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end,
            shoot=function(p,from,at,h) Force.volley(p,{gun="rifle",body=8,damage=2.2},from,at,h,h and .42 or .5) end,
            escape=function(p,sum,cf) local net=store:FindFirstChild("ShopVisit") if not net or not teller.hide then return end local spot=teller.hide(cf*Vector3.new(0,0,24)) if teller.escape then teller.escape(p,sum,spot) end net:FireClient(p,"paid",sum,spot,"all") end})
    end)
    if not ok then warn("[NYD] gold: "..tostring(err)) end
    -- R105: the first two minutes of somebody new, and what Roblox's own statistics are told about them
    local Analytics=game:GetService("AnalyticsService") function Atelier.funnel(p,n,name) pcall(function() Analytics:LogOnboardingFunnelStepEvent(p,n,name) end) end
    function Atelier.count(p,name,value) pcall(function() Analytics:LogCustomEvent(p,name,value or 1) end) end
    ok,err=pcall(function()
        Atelier.start=require(store:WaitForChild("Start")).server({R=R,store=store,fresh=function(p) return Atelier.career~=nil and not (profile[p] and profile[p].readOnly) and Atelier.career.fresh(p) end,mark=function(p,done) Atelier.career.begun(p,done) end,carAt=carAt,rootOf=rootOf,
            give=function(p,id,pos,yaw) return Atelier.estate and Atelier.estate.give(p,id,pos,yaw) end,park=function(p) Atelier.estate.enter(p,p:GetAttribute("Home") or "studio","park") end,home=function(p) Atelier.estate.arrive(p) end,
            gate=function(p) local E=require(store:WaitForChild("Estate")) local id=p:GetAttribute("Home") or "studio" for _,f in ipairs(R.flats) do if f.id==id then return (E.curb(R,E.gate(f),f)) end end end,
            pay=function(p,sum,why) return Economy.add(p,sum,why) end,setStars=setStars,funnel=Atelier.funnel,fast=require(store:WaitForChild("Night")).CAR,
            night=function(p,first) return Atelier.night~=nil and Atelier.night.begin(p,first) end,dawn=function(p) if Atelier.night then Atelier.night.stop(p) end end,
            base=function(p,later) -- R139: home after the first night: the penthouse of the crew
                local first=p:GetAttribute("Home")=="penthouse" if not later then Atelier.estate.enter(p,"penthouse","room") end if Atelier.night.net then Atelier.night.net:FireClient(p,"base",first) end if Atelier.ten then Atelier.ten.later(p,50) end end})
        -- R139: the first night: a roof, a rope, a penthouse
        Atelier.night=require(store:WaitForChild("Night")).server({R=R,store=store,rootOf=rootOf,funnel=Atelier.funnel,pay=function(p,sum,why) return Economy.add(p,sum,why) end,
            leave=function(p,cf) return Atelier.estate~=nil and Atelier.estate.leaveAt(p,cf) end,arm=function(p) Atelier.pick(p,"rifle") Atelier.pick(p,"rifle") end,
            ready=function(p) return profile[p]~=nil and stars(p)==0 and not p:GetAttribute("Jail") and not (Atelier.swat and Atelier.swat.on[p]) and not (Atelier.ten and Atelier.ten.duel[p]) end,
            own=function(p) local pr=profile[p] if not pr then return false end if type(pr.life)~="table" then pr.life={} end if pr.life.night then return false end if pr.readOnly then return false end pr.life.night=true pr.owned.penthouse=true pr.life.home="penthouse" pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p) Atelier.estate.share(p) return true end,
            away=function(p) Atelier.start.getaway(p) end,again=function(p) Atelier.start.again(p) end})
        -- R138: THE TEN and the cash machines
        local TenM=require(store:WaitForChild("Ten")) local spots=require(store:WaitForChild("Life")).spots(R) local EstateM=require(store:WaitForChild("Estate"))
        Atelier.ten=TenM.server({R=R,store=store,spots=spots,players=function() return Players:GetPlayers() end,life=function(p) local pr=profile[p] if not pr then return end if type(pr.life)~="table" then pr.life={} end return pr.life end,
            touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,pay=function(p,sum,why) return Economy.add(p,sum,why) end,stars=stars,setStars=setStars,rootOf=rootOf,carAt=carAt,
            give=function(p,id,pos,yaw) return Atelier.estate and Atelier.estate.give(p,id,pos,yaw) end,curb=function(cf) return EstateM.curb(R,cf) end,park=function(p) Atelier.estate.enter(p,p:GetAttribute("Home") or "studio","park") end,
            gate=function(p) local id=p:GetAttribute("Home") or "studio" for _,f in ipairs(R.flats) do if f.id==id then return (EstateM.curb(R,EstateM.gate(f),f)) end end end,
            own=function(p,id) local pr=profile[p] if not pr or pr.readOnly or pr.owned[id] then return false end pr.owned[id]=true pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p) return true end,
            night=function(p) local pr=profile[p] return pr~=nil and type(pr.life)=="table" and pr.life.night==true end,count=Atelier.count,guard=function(o) return Atelier.guards.group(o) end,unguard=function(g) Atelier.guards.remove(g) end,alarm=function(g,p) Atelier.guards.alarm(g,p,20) end,
            starting=function(p) return Atelier.start~=nil and Atelier.start.on[p]~=nil end,crown=function(p) p:SetAttribute("Crown",true) end,
            mates=function(p) local g=p:GetAttribute("Gang") local a=rootOf(p) local out={} if not g or not a then return out end local at=not p:GetAttribute("OnFoot") and carAt[p] or a.Position
                for _,q in ipairs(Players:GetPlayers()) do if q~=p and q:GetAttribute("Gang")==g then local b=rootOf(q) local to=b and (not q:GetAttribute("OnFoot") and carAt[q] or b.Position) if to and (to-at).Magnitude<420 then out[#out+1]=q end end end return out end})
        Atelier.ten.CRIME=TenM.CRIME
        local career=Atelier.career if career then local was=career.event career.event=function(p,kind,a,b,...)
            if kind=="race" then Atelier.ten.event(p,"race",0,{id=a,place=b}) elseif kind=="bust" then Atelier.ten.bust(p) end return was(p,kind,a,b,...) end end
        do -- R141: from hand to hand; R142: gifts of the owner
            local PayM=require(store:WaitForChild("Pay"))
            local function touch(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end
            local function move(p,n) local pr=profile[p] pr.cash=math.clamp(math.floor(pr.cash+n),0,1e9) touch(p) publish(p) end
            local function save(p) local pr=profile[p] if not wallets then return true end if not pr then return false end local rev=pr.rev or 0 saveWallet(p) return (pr.kept or -1)>=rev end
            local function all() return Players:GetPlayers() end
            Atelier.pay=PayM.server({store=store,players=all,profile=profile,move=move,save=save})
            local ok,box=pcall(function() return game:GetService("DataStoreService"):GetDataStore("NYD_Gifts_1") end)
            if ok and box then
                Atelier.giftBox=box Atelier.gifts=PayM.gifts({box=box,profile=profile,players=all,move=move,touch=touch,save=save,
                    xp=function(p,to) local q=Atelier.swat local l=q and q.life(p) if not l then error("no squad yet") end l.j=1 l.ban=nil q.xp(p,math.max(0,to-(l.x or 0))) return require(store:WaitForChild("Swat")).title(q.rank(p)) end,
                    tell=function(p,sum,rank) Atelier.pay.tell(p,"",sum,rank or true) end})
                task.spawn(function() while task.wait(5) do if Atelier.swat then Atelier.gifts.tick(os.clock()) end end end)
            end
        end
        Atelier.atm=require(store:WaitForChild("Atm")).server({R=R,store=store,rootOf=rootOf,carAt=carAt,pay=function(p,sum,why) return Economy.add(p,sum,why) end,crime=function(p) Wanted.add(p,1,"atm") end,note=function(p,t) footRemote:FireClient(p,"note",t) end})
    end)
    if not ok then warn("[NYD] start: "..tostring(err)) end
end
-- R55: the device sends where it aims; what is hit, how often, how far, with which ammunition is decided here.
Atelier.lastKind,Atelier.lastShot=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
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
        if op=="stance" and origin==true and direction==true and p:GetAttribute("OnFoot")==true and not p:GetAttribute("Slide") then p:SetAttribute("Slide",true) task.delay(.72,function() if p.Parent then p:SetAttribute("Slide",nil) end end) end -- R146
        if op=="stance" then p:SetAttribute("Crouch",origin==true and p:GetAttribute("OnFoot")==true and true or nil)
        elseif type(origin)=="number" and origin%1==0 and origin>=1100 and origin<=85517 then
            local pr=profile[p] if not pr then return end
            pr.life=type(pr.life)=="table" and pr.life or {} pr.life.arms=origin pr.rev=(pr.rev or 0)+1 dirty[p]=true p:SetAttribute("ArmsPrefs",origin)
        end
        return
    end
    if p:GetAttribute("Down") then return end -- R151: hurt, on the ground
    if op=="boom" then Atelier.report(p,origin,direction) return end
    if op=="carhit" then Atelier.carHit(p,origin,direction,ads,requestTool) return end
    if op=="copcar" then -- a police car went up (they live on the devices): dear, but not more often than one can shoot
        Atelier.copcar=Atelier.copcar or setmetatable({},{__mode="k"})
        if os.clock()-(Atelier.copcar[p] or -9)>.7 then Atelier.copcar[p]=os.clock() Wanted.add(p,1,"police_car") end
        return
    end
    if op~="fire" and op~="reload" then return end
    local c=p.Character
    local root,h=rootOf(p)
    local tool=c and c:FindFirstChildWhichIsA("Tool")
    local k=tool and tool:GetAttribute("Kind")
    if not (root and h and WEAPONS[k] and profile[p] and h.Health>0 and p:GetAttribute("OnFoot")) then return end
    if tool~=requestTool or not (k=="pistol" or profile[p].owned[k] or profile[p].found and profile[p].found[k]) then return end
    if op=="reload" then
        if p:GetAttribute("InStore") then return end
        local pr=profile[p]
        if (pr.lastRequest or -9)+.2<os.clock() then pr.lastRequest=os.clock() Atelier.reload(p,tool) end
        return
    end
    if p:GetAttribute("InStore") or p:GetAttribute("InApartment") or typeof(origin)~="Vector3" or typeof(direction)~="Vector3" then return end
    local host=Atelier.ride and Atelier.ride.driver(p) or nil -- R84: out of a moving car the shot starts where his device sees the car
    local reach=10 if host then reach=26+math.min(150,(root.AssemblyLinearVelocity.Magnitude)*.6) end
    if not ((origin-root.Position).Magnitude<=reach and direction.Magnitude>=.5 and direction.Magnitude<2) then return end
    local now=workspace:GetServerTimeNow()
    -- the long-run rate is exact; packets that arrive together because of the network may be up to .11 s early
    -- another weapon in the hand does not wait for the bolt of the last one, only for the draw
    if Atelier.lastKind[p]~=k and now-(Atelier.lastShot[p] or 0)>.2 then shotAt[p]=math.min(shotAt[p] or 0,now) end
    if now<(shotAt[p] or 0)-math.min(.11,WEAPONS[k].rate*.8) then return end
    local spec=Atelier.tune(profile[p],k)
    if not Atelier.use(p,tool,k,spec,now) then return end
    Atelier.lastKind[p]=k Atelier.lastShot[p]=now
    local gap=now-(shotAt[p] or 0) shotAt[p]=math.max(now,shotAt[p] or 0)+spec.rate
    if spec.melee then
        -- The baton: everything within reach in a frontal cone. R102: the chain saw is a tool, it cuts cars only (module Arms), never people
        if k=="chainsaw" then return end
        local look=Vector3.new(direction.X,0,direction.Z)
        look=look.Magnitude>.01 and look.Unit or root.CFrame.LookVector
        local checked,ray={},RaycastParams.new() ray.FilterDescendantsInstances={c}
        for _,piece in ipairs(workspace:GetPartBoundsInRadius(root.Position,spec.range+2)) do
            local model=piece:FindFirstAncestorOfClass("Model")
            local m=model and model:FindFirstChildOfClass("Humanoid")
            if not m or checked[m] then continue end
            checked[m]=true
            if m:IsA("Humanoid") and m.Health>0 and m.Parent~=c then
                local who=Players:GetPlayerFromCharacter(m.Parent)
                local r=m.Parent:FindFirstChild("HumanoidRootPart")
                if r then
                    local d=r.Position-root.Position
                    local wall=workspace:Raycast(root.Position,d,ray) -- not through walls
                    if d.Magnitude<spec.range and d.Magnitude>.1 and look:Dot(Vector3.new(d.X,0,d.Z).Unit)>.45 and (not wall or wall.Instance:IsDescendantOf(m.Parent)) then
                        if who then if Atelier.gang and Atelier.gang.strike(p,who,m,spec.damage,root.Position) then armsRemote:FireAllClients("melee",p.UserId,r.Position,m.Health<=0) end continue end
                        m.Parent:SetAttribute("LastHit",look*.8)
                        m:TakeDamage(spec.damage)
                        if spec.damage>=25 then m:ChangeState(Enum.HumanoidStateType.FallingDown) end
                        if m.Health<=0 then Wanted.fallen(p,m.Parent) end
                        armsRemote:FireAllClients("melee",p.UserId,r.Position,m.Health<=0)
                    end
                end
            end
        end
        return
    end
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={c} params:AddToFilter(R.glass)
    local base=direction.Unit
    local eye=host and origin or root.Position+Vector3.new(0,1.45,0)
    local occluded=not host and workspace:Raycast(eye,origin-eye,params)
    if occluded then origin=eye end
    if spec.arc then Atelier.launch(p,c,k,spec,origin,base,params) return end
    -- A target that walks is, on this side, already a step further than the shooter saw it. The shot is moved with it, but
    -- only by what the walk explains, only onto people of the city, and the ray below still has to reach it.
    if typeof(target)=="Instance" and target:IsA("BasePart") and target.Name=="HumanoidRootPart" and typeof(offset)=="Vector3" and offset.Magnitude<4.5 and target:IsDescendantOf(workspace) then
        local m=target.Parent local th=m and m:FindFirstChildOfClass("Humanoid")
        local want=target.Position+offset-origin local along=want:Dot(base)
        if th and th.Health>0 and along>0 and want.Magnitude<=spec.range
            and (want-base*along).Magnitude<=1.2+math.min(target.AssemblyLinearVelocity.Magnitude,24)*.3 then base=want.Unit end
    end
    local bloom=Atelier.shoot.bloom(Atelier.bloom[p],math.max(0,gap+spec.rate),0) Atelier.bloom[p]=Atelier.shoot.bloom(bloom,0,1)
    local vel=root.AssemblyLinearVelocity
    spec.spread=Atelier.shoot.cone(spec.spread,spec.pellets,ads==true,host and 7 or Vector3.new(vel.X,0,vel.Z).Magnitude,p:GetAttribute("Crouch")==true,bloom,spec.hip,spec.sharp,spec.rest,spec.hipk)
    local rng=Random.new()
    local batch={}
    local last={t=os.clock(),origin=origin,dirs={},left=spec.pellets,k=k,w=spec} Atelier.shots[p]=last
    for i=1,spec.pellets do
        local dir=base
        if spec.spread>0 then
            dir=(base+Vector3.new(rng:NextNumber(-1,1),rng:NextNumber(-1,1),rng:NextNumber(-1,1))*spec.spread).Unit
        end
        last.dirs[i]=dir
        local result,hitPos=Atelier.shoot.cast(origin,dir,spec.range,spec.speed or 3000,spec.zero or 0,params)
        local part=result and result.Instance
        local struck=false local dealt
        if not spec.taser then local far=(hitPos-origin).Magnitude local air,where=Force.shot(p,origin,dir,far,spec.damage,function(d) return Atelier.shoot.fade(k,spec.range,d) end) -- R159: helicopters of the police and of other players
            if not air and Atelier.copter and Atelier.copter.hit then air,where=Atelier.copter.hit(p,origin,dir,far,spec.damage,function(d) return Atelier.shoot.fade(k,spec.range,d) end) end if air then struck=air hitPos=where part=nil end end
        if part and Atelier.gold and part==Atelier.gold.hull then struck=not spec.taser and Atelier.gold.hit(p,spec.damage*.6*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude)) and 1 or false part=nil end -- R105
        if part then
            local model=part:FindFirstAncestorOfClass("Model")
            local victim=model and model:FindFirstChildOfClass("Humanoid")
            if victim and victim.Health>0 and not Players:GetPlayerFromCharacter(model) and spec.taser then
                -- R102: the net gun (its old id stays, it is written in the saves). No harm: he sits under the net for six seconds
                struck=1
                require(script.Parent.Cops).net(model,victim,6)
                if model:GetAttribute("Police") then Wanted.add(p,1,"taser") end
            elseif victim and victim.Health>0 and spec.taser then -- R104: the squad catches players with it
                if Atelier.swat and Atelier.swat.net(p,Players:GetPlayerFromCharacter(model),victim) then struck=1 end
            elseif victim and victim.Health>0 and Players:GetPlayerFromCharacter(model) then -- R90: another player
                local head=part.Name=="Head" local who=Players:GetPlayerFromCharacter(model) local was=victim.Health+(who:GetAttribute("Armor") or 0)
                if not spec.taser and Atelier.gang and Atelier.gang.strike(p,Players:GetPlayerFromCharacter(model),victim,spec.damage*(head and 1.8 or 1)*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude),origin) then struck=victim.Health<=0 and (head and 4 or 3) or head and 2 or 1 dealt=math.floor(was-math.max(0,victim.Health)-(who:GetAttribute("Armor") or 0)+.5) end
            elseif victim and victim.Health>0 and not Players:GetPlayerFromCharacter(model) then
                local head=part.Name=="Head"
                model:SetAttribute("LastHit",dir*(spec.pellets>1 and .7 or 1))
                dealt=math.floor(spec.damage*(head and 2.6 or 1)*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude)+.5) victim:TakeDamage(dealt)
                struck=victim.Health<=0 and (head and 4 or 3) or head and 2 or 1
                if victim.Health<=0 then Wanted.fallen(p,model) end
            end
        end
        batch[i]={hitPos,part~=nil or struck~=false,struck,math.floor(spec.damage/30*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude)*100+.5)/100,dealt}
        if i==1 then
            Wanted.add(p,stars(p)==0 and 1 or .07,"shots")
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
        local A=Atelier.auctionModule
        if not A then return end
        local function ready() return Atelier.motors.sourceReady(Atelier.sourceCars[A.ID]) end
        Atelier.auction=A.server({Motors=Atelier.motors,profile=profile,store=store,rootOf=rootOf,stars=stars,
            players=function() return Players:GetPlayers() end,
            note=function(p,msg) footRemote:FireClient(p,"note",msg) end,
            settle=function(p,token,amount)
                return A.commitWallet({profile=profile,wallets=wallets,dirty=dirty,jobId=game.JobId,ready=ready,
                    now=os.time,sleep=task.wait,active=function(q) return q.Parent~=nil and not leaving[q.UserId] end,
                    publish=publish,temporary=function(q) if q.Parent then q:SetAttribute("WalletTemporary",true) end end,
                    readLatest=function(key)
                        local opts=Instance.new("DataStoreGetOptions") opts.UseCache=false
                        return wallets:GetAsync(key,opts)
                    end},p,token,amount)
            end})
    end)
    if not ok then warn("[NYD] auction: "..tostring(err)) end
    ok,err=pcall(function()
        Atelier.estate=require(store:WaitForChild("Estate")).server({R=R,belong=function(p) return Atelier.jail and Atelier.jail.arrive(p) or Atelier.swat and Atelier.swat.arrive(p) or Atelier.start and Atelier.start.arrive(p) end,copter=function() return Atelier.copter end,Motors=require(store:WaitForChild("Motors")),Economy=Economy,PRICES=PRICES,profile=profile,
            store=store,foot=footRemote,stars=stars,rootOf=rootOf,toCar=toCar,carAt=carAt,auction=Atelier.auction,Market=require(store:WaitForChild("Market")),players=function() return Players:GetPlayers() end,
            showcaseParking=function(p) return Atelier.showcaseParking[p],Atelier.showcaseIndex[p],carStamp[p] end,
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
    -- R92: AURORA, the restaurant in the tower
    ok,err=pcall(function() Atelier.luna=require(store:WaitForChild("Luna")).server({R=R,store=store,players=function() return Players:GetPlayers() end,rootOf=rootOf,profile=profile,carAt=carAt,
        touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,earn=function(p,sum,why) return Economy.add(p,sum,why) end,spend=function(p,sum) return Economy.spend(p,sum,"luna") end,
        note=function(p,text) footRemote:FireClient(p,"note",text) end}) end)
    if not ok then warn("[NYD] luna: "..tostring(err)) end
    ok,err=pcall(function() require(store:WaitForChild("Land")).raise(R.origin) end) if not ok then warn("[NYD] land: "..tostring(err)) end -- R154
    ok,err=pcall(function() local Q=require(store:WaitForChild("Quarter")) for n,m in pairs({NYDRiverdaleGround="Riverdale",NYDPortGround="Port",NYDQueensGround="Queens",NYDScrapGround="Scrap",NYDUptownGround="Uptown",NYDEdgeGround="Edge",NYDMuseumGround="Museum",NYDHamptonsGround="Hamptons"}) do Q.server(require(store:WaitForChild(m)),n,R.origin) end -- R155
        Atelier.list=require(store:WaitForChild("Port")).server({R=R,store=store,motors=require(store:WaitForChild("Motors")),players=function() return Players:GetPlayers() end,rootOf=rootOf,life=function(p) local pr=profile[p] if not pr then return end if type(pr.life)~="table" then pr.life={} end return pr.life end,
            touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,earn=function(p,sum,why) return Economy.add(p,sum,why) end,stars=stars,setStars=setStars,carAt=carAt,give=function(p,id,pos,yaw) return Atelier.estate and Atelier.estate.give(p,id,pos,yaw) end,
            leave=function(p,cf) return Atelier.estate.leaveAt(p,cf) end,guard=function(o) return Atelier.guards.group(o) end,unguard=function(g) Atelier.guards.remove(g) end,alarm=function(g,p) Atelier.guards.alarm(g,p,20) end,
            own=function(p,id) local pr=profile[p] if not pr or pr.readOnly or pr.owned[id] then return false end pr.owned[id]=true pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p) return true end,
            busy=function(p) return Atelier.ten~=nil and Atelier.ten.duel[p]~=nil or Atelier.start~=nil and Atelier.start.on[p]~=nil or p:GetAttribute("Jail")~=nil and p:GetAttribute("Jail")~=false end,officer=function(p) return Atelier.swat~=nil and Atelier.swat.on[p]~=nil end,
            event=function(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end,note=function(p,text) footRemote:FireClient(p,"note",text) end}) end) if not ok then warn("[NYD] the list: "..tostring(err)) end
    ok,err=pcall(function() local Mo,Li=require(store:WaitForChild("Motors")),require(store:WaitForChild("Life")) Atelier.scrap=require(store:WaitForChild("Scrap")).server({R=R,store=store,players=function() return Players:GetPlayers() end,rootOf=rootOf,life=function(p) local pr=profile[p] if not pr then return end if type(pr.life)~="table" then pr.life={} end return pr.life end, -- R156
        touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,earn=function(p,sum,why) return Economy.add(p,sum,why) end,stars=stars,setStars=setStars,carAt=carAt,hustle=function() return Atelier.hustle end,leave=function(p,cf) return Atelier.estate.leaveAt(p,cf) end,
        owns=function(p,id) local pr=profile[p] return pr~=nil and pr.owned[id]==true end,own=function(p,id) local pr=profile[p] if not pr or pr.readOnly or pr.owned[id] then return false end pr.owned[id]=true pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p) return true end,
        event=function(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end,note=function(p,text) footRemote:FireClient(p,"note",text) end,value=function(i) return Li.value(Mo[i]) end}) end) if not ok then warn("[NYD] scrapyard: "..tostring(err)) end
    ok,err=pcall(function() Atelier.spray=require(store:WaitForChild("Spray")).server({R=R,store=store,players=function() return Players:GetPlayers() end,rootOf=rootOf,life=function(p) local pr=profile[p] if not pr then return end if type(pr.life)~="table" then pr.life={} end return pr.life end, -- R157
        touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,earn=function(p,sum,why) return Economy.add(p,sum,why) end,stars=stars,setStars=setStars,officer=function(p) return Atelier.swat~=nil and Atelier.swat.on[p]~=nil end,
        busy=function(p) return Atelier.ten~=nil and Atelier.ten.duel[p]~=nil or p:GetAttribute("Jail")~=nil and p:GetAttribute("Jail")~=false end,event=function(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end,note=function(p,text) footRemote:FireClient(p,"note",text) end}) end) if not ok then warn("[NYD] graffiti: "..tostring(err)) end
    ok,err=pcall(function() Atelier.museum=require(store:WaitForChild("Museum")).server({R=R,store=store,players=function() return Players:GetPlayers() end,rootOf=rootOf,carAt=carAt,earn=function(p,sum,why) return Economy.add(p,sum,why) end,stars=stars,setStars=setStars, -- R158
        officer=function(p) return Atelier.swat~=nil and Atelier.swat.on[p]~=nil end,busy=function(p) return Atelier.ten~=nil and Atelier.ten.duel[p]~=nil or p:GetAttribute("Jail")~=nil and p:GetAttribute("Jail")~=false end,event=function(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end,note=function(p,text) footRemote:FireClient(p,"note",text) end}) end) if not ok then warn("[NYD] museum: "..tostring(err)) end
    ok,err=pcall(function() Atelier.caper=require(store:WaitForChild("Caper")).server({R=R,store=store,rootOf=rootOf,carAt=carAt,leave=function(p,cf) return Atelier.estate~=nil and Atelier.estate.leaveAt(p,cf) end,give=function(p,id,pos,yaw) return Atelier.estate and Atelier.estate.give(p,id,pos,yaw) end, -- R163: the big jobs
        arm=function(p) local ch=p.Character local bag=p:FindFirstChildOfClass("Backpack") if ch and ch:FindFirstChildOfClass("Tool") or bag and bag:FindFirstChildOfClass("Tool") then return end Atelier.pick(p,"rifle") end,pay=function(p,sum,why) return Economy.add(p,sum,why) end,stars=stars,setStars=setStars,
        ready=function(p) local pr=profile[p] if not pr or pr.readOnly then return false end if stars(p)>0 then return false,"СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ" end if Atelier.swat and Atelier.swat.on[p] then return false,"ВЫ НА СЛУЖБЕ" end if p:GetAttribute("Jail") or Atelier.ten and Atelier.ten.duel[p] or Atelier.start and Atelier.start.on[p] or p:GetAttribute("Loot") then return false,"СНАЧАЛА ЗАКОНЧИТЕ ТО, ЧТО НАЧАЛИ" end return true end,
        life=function(p) local pr=profile[p] if not pr then return end if type(pr.life)~="table" then pr.life={} end return pr.life end,touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,event=function(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end,note=function(p,text) footRemote:FireClient(p,"note",text) end}) end)
    if not ok then warn("[NYD] big jobs: "..tostring(err)) end
    ok,err=pcall(function() Atelier.finds=require(store:WaitForChild("Hamptons")).server({R=R,store=store,rootOf=rootOf,life=function(p) local pr=profile[p] if not pr then return end if type(pr.life)~="table" then pr.life={} end return pr.life end,touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end, -- R165: metal detectors on the beach
        earn=function(p,sum,why) return Economy.add(p,sum,why) end,star=function(p) Wanted.add(p,1,"case") end,officer=function(p) return Atelier.swat~=nil and Atelier.swat.on[p]~=nil end,event=function(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end}) end)
    if not ok then warn("[NYD] finds: "..tostring(err)) end
    ok,err=pcall(function() local E=Atelier.estate local pals={} local function friend(p,q) local k=p.UserId..":"..q.UserId if pals[k]==nil then pals[k]=0 task.spawn(function() local ok2,yes=pcall(function() return p:IsFriendsWithAsync(q.UserId) end) if not ok2 then ok2,yes=pcall(function() return p:IsFriendsWith(q.UserId) end) end pals[k]=ok2 and yes==true end) end return pals[k] end -- R162: SOLITUDE keeps strangers away; 0: not known yet
        Atelier.fort=require(store:WaitForChild("Fort")).server({R=R,store=store,players=function() return Players:GetPlayers() end,rootOf=rootOf,owns=function(p) return E.owns(p,"isle") end,life=function(p) local pr=profile[p] if not pr then return end if type(pr.life)~="table" then pr.life={} end return pr.life end,
            touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,cash=function(p) return Economy.get(p) or 0 end,spend=function(p,n) local pr=profile[p] if not pr or pr.readOnly then return false end return Economy.spend(p,n,"fort") end,friend=friend,
            guest=function(p) return E.guests.isGuest(p) and p:GetAttribute("GuestVisit")=="isle" end,copter=function() return Atelier.copter end,pier=function() local C_=Atelier.copter return C_ and C_.lifts and C_.lifts.terminal end,Force=Force,Guards=Atelier.guards,stars=stars,
            cops=function() return workspace:FindFirstChild("MidtownPatrol") or store end,hurt=function(p,h,d,from) R.damagePlayer(p,h,d,from) end,note=function(p,text) footRemote:FireClient(p,"note",text) end})
        Players.PlayerRemoving:Connect(function(p) Atelier.fort.gone(p) end) end) if not ok then warn("[NYD] fort: "..tostring(err)) end
    ok,err=pcall(function() require(store:WaitForChild("Quarter")).server(require(store:WaitForChild("Parkside")),"NYDParksideGround",R.origin) end) if not ok then warn("[NYD] park side: "..tostring(err)) end -- R153
    ok,err=pcall(function() Atelier.redwater=require(store:WaitForChild("Redwater")).server({R=R,store=store,players=function() return Players:GetPlayers() end,rootOf=rootOf,profile=profile,carAt=carAt, -- R149
        touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,earn=function(p,sum,why) return Economy.add(p,sum,why) end,note=function(p,t) footRemote:FireClient(p,"note",t) end}) end)
    if not ok then warn("[NYD] redwater: "..tostring(err)) end
    -- R106: CORAL BAY: jet skis, the car meet, treasures in the sand
    ok,err=pcall(function() Atelier.coral=require(store:WaitForChild("Coral")).server({R=R,store=store,players=function() return Players:GetPlayers() end,rootOf=rootOf,profile=profile,carAt=carAt,copter=function() return Atelier.copter end,
        touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,earn=function(p,sum,why) return Economy.add(p,sum,why) end,spend=function(p,sum) return Economy.spend(p,sum,"coral") end,note=function(p,text) footRemote:FireClient(p,"note",text) end,
        event=function(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end,
        carOf=function(p) if p:GetAttribute("NoCar") then return end local id=p:GetAttribute("NYDOwnDriving") local m=id and Atelier.byId[id] if not m then return end local n=0 local pr=profile[p] local q=pr and type(pr.life)=="table" and type(pr.life.mods)=="table" and pr.life.mods[id] if type(q)=="table" and type(q.on)=="table" then for _,o in pairs(q.on) do if type(o)=="number" and o>1 then n+=1 end end end return m.title or m.name or id,m.price or 0,n end}) end)
    if not ok then warn("[NYD] coral: "..tostring(err)) end
    ok,err=pcall(function() Atelier.hills=require(store:WaitForChild("Hills")).server({R=R,store=store,players=function() return Players:GetPlayers() end,rootOf=rootOf,profile=profile,carAt=carAt,
        touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,earn=function(p,sum,why) return Economy.add(p,sum,why) end,spend=function(p,sum) return Economy.spend(p,sum,"hills") end,note=function(p,text) footRemote:FireClient(p,"note",text) end,
        event=function(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end}) end)
    if not ok then warn("[NYD] hills: "..tostring(err)) end
    -- R147: the plate office
    ok,err=pcall(function() local TagsM=require(store:WaitForChild("Tags")) local E=Atelier.estate
        Atelier.tags=TagsM.server({R=R,store=store,players=function() return Players:GetPlayers() end,life=E.life,byId=E.byId,owns=E.owns,share=E.share,Economy=Economy,carAt=carAt,rootOf=rootOf,stars=stars,
            writable=function(p) local pr=profile[p] return pr~=nil and not pr.readOnly and not pr.auctionTxn end,touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
            filter=function(text,uid) return game:GetService("TextService"):FilterStringAsync(text,uid):GetNonChatStringForBroadcastAsync()==text end,event=function(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end})
        function Atelier.noTag(p) local id=p:GetAttribute("OnFoot")~=true and p:GetAttribute("NYDOwnDriving") local m=id and Atelier.byId[id] return m and not m.duty and TagsM.SPOT[m.asset]~=nil and not Atelier.tags.tag(Atelier.loans and select(2,Atelier.loans.mods(p,id)) or p,id) or false end end)
    if not ok then warn("[NYD] plates: "..tostring(err)) end
    ok,err=pcall(function() local E=Atelier.estate -- R147: the keys of one's cars for friends
        Atelier.loans=require(store:WaitForChild("Loan")).server({R=R,store=store,Motors=require(store:WaitForChild("Motors")),players=function() return Players:GetPlayers() end,life=E.life,byId=E.byId,owns=E.owns,stars=stars,rootOf=rootOf,give=function(p,id,pos,yaw) return E.give(p,id,pos,yaw) end,
            touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,mates=function(p,q) local g=p:GetAttribute("Gang") return g~=nil and g==q:GetAttribute("Gang") end,out=function(p) if p:GetAttribute("OnFoot")~=true and not Atelier.letOut(p) then local at=carAt[p] if at then E.leaveAt(p,CFrame.new(at+Vector3.new(0,4,0))) end end end,note=function(p,text) footRemote:FireClient(p,"note",text) end})
        E.onTake=function(p,id) Atelier.loans.taken(p,id) end Players.PlayerAdded:Connect(Atelier.loans.watch) for _,p in ipairs(Players:GetPlayers()) do Atelier.loans.watch(p) end Players.PlayerRemoving:Connect(Atelier.loans.gone) end)
    if not ok then warn("[NYD] keys: "..tostring(err)) end
    ok,err=pcall(function() local fences={} for _,s in ipairs(require(store:WaitForChild("Life")).spots(R)) do if s.kind=="fence" then fences[#fences+1]=s.p end end
        Atelier.burglar=require(store:WaitForChild("Burglar")).server({R=R,store=store,players=function() return Players:GetPlayers() end,rootOf=rootOf,profile=profile,carAt=carAt,stars=stars,wanted=function(p,n) Wanted.add(p,n,"burglary") end,officer=function(p) return Atelier.swat~=nil and Atelier.swat.on[p]~=nil end,fences=fences,
        touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,earn=function(p,sum,why) return Economy.add(p,sum,why) end,note=function(p,text) footRemote:FireClient(p,"note",text) end,
        event=function(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end}) end)
    if not ok then warn("[NYD] burglar: "..tostring(err)) end
    ok,err=pcall(function() Atelier.stoops=require(store:WaitForChild("Stoops")).server({R=R,store=store,rooms=require(store:WaitForChild("Rooms")),inside=require(store:WaitForChild("Burglar")).inside,burglar=Atelier.burglar,players=function() return Players:GetPlayers() end,rootOf=rootOf,wanted=function(p,n) Wanted.add(p,n,"burglary") end,officer=function(p) return Atelier.swat~=nil and Atelier.swat.on[p]~=nil end,
        note=function(p,text) footRemote:FireClient(p,"note",text) end,earn=function(p,sum,why) return Economy.add(p,sum,why) end,event=function(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end}) end) -- R172
    if not ok then warn("[NYD] stoops: "..tostring(err)) end
    ok,err=pcall(function() Atelier.cargo=require(store:WaitForChild("Cargo")).server({R=R,store=store,Rooms=require(store:WaitForChild("Rooms")),Burglar=Atelier.burglar,players=function() return Players:GetPlayers() end,rootOf=rootOf,carAt=carAt,wanted=function(p,n) Wanted.add(p,n,"burglary") end,
        officer=function(p) return Atelier.swat~=nil and Atelier.swat.on[p]~=nil end,note=function(p,text) footRemote:FireClient(p,"note",text) end,event=function(p,kind) if Atelier.count then Atelier.count(p,kind) end if Atelier.career then pcall(Atelier.career.event,p,kind) end end}) end) -- R170
    if not ok then warn("[NYD] cargo: "..tostring(err)) end
    ok,err=pcall(function() Atelier.aurora=require(store:WaitForChild("Aurora")).server({R=R,store=store,players=function() return Players:GetPlayers() end,spend=function(p,sum) return Economy.spend(p,sum,"aurora") end,note=function(p,text) footRemote:FireClient(p,"note",text) end,
        seat=function(cf,parent) local q=Instance.new("Seat") q.Name="AuroraSeat" q.Anchored=true q.CanCollide=false q.Transparency=1 q.Size=Vector3.new(2.4,.3,2.2) q.CFrame=cf q.Parent=parent end}) end)
    if not ok then warn("[NYD] aurora: "..tostring(err)) end
    -- R114: the season
    ok,err=pcall(function() local DS=game:GetService("DataStoreService") local had={}
        Atelier.season=require(store:WaitForChild("Season")).server({store=store,Motors=require(store:WaitForChild("Motors")),players=function() return Players:GetPlayers() end,profile=function(p) return profile[p] end,publish=publish,rootOf=rootOf,career=function() return Atelier.career end,
            pay=function(p,sum) Economy.add(p,sum,"season") end,touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,note=function(p,text) footRemote:FireClient(p,"note",text) end,nameOf=function(uid) return Players:GetNameFromUserIdAsync(uid) end,
            ordered=function(name) if had[name]==nil then local fine,q=pcall(function() return DS:GetOrderedDataStore(name) end) had[name]=fine and q or false end return had[name] or nil end}) end)
    if not ok then warn("[NYD] season: "..tostring(err)) end
    -- R93: the New Year weeks
    if workspace:GetAttribute("NYDWinter") then
        ok,err=pcall(function() Atelier.winter=Winter.server({R=R,store=store,players=function() return Players:GetPlayers() end,profile=function(p) return profile[p] end,pay=function(p,sum) Economy.add(p,sum,"gift") end,touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,note=function(p,text) footRemote:FireClient(p,"note",text) end}) end)
        if not ok then warn("[NYD] winter: "..tostring(err)) end
        ok,err=pcall(function() Atelier.newyear=require(store:WaitForChild("Newyear")).server({R=R,store=store,players=function() return Players:GetPlayers() end,rootOf=rootOf,carAt=function(p) return carAt[p] end,life=function(p) local pr=profile[p] if pr and not pr.readOnly then pr.life=pr.life or {} return pr.life end end,pay=function(p,sum) Economy.add(p,sum,"gift") end,touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,note=function(p,text) footRemote:FireClient(p,"note",text) end}) end) -- R113
        if not ok then warn("[NYD] newyear: "..tostring(err)) end
    end
    -- R91: the special collection for Robux
    ok,err=pcall(function() Atelier.perks=require(store:WaitForChild("Perks")).server({store=store,players=function() return Players:GetPlayers() end,profile=profile,publish=publish,
        owner=function(p) return p.UserId==game.CreatorId or profile[p]~=nil and profile[p].boss==true end,note=function(p,text) footRemote:FireClient(p,"note",text) end,
        gun=function(p,k,on) local pr=profile[p] if on and not pr.owned[k] then pr.owned[k]=true local bag=p:FindFirstChild("Backpack") if bag and p.Character and p:GetAttribute("OnFoot") then pcall(Atelier.giveWeapon,p,k) end elseif not on and pr.owned[k] then pr.owned[k]=nil pr.ammo[k]=nil end end,
        calls={scooter=function(p) return Atelier.copter and Atelier.copter.call(p) end,
            guard=function(p) if p:GetAttribute("OnFoot")~=true then footRemote:FireClient(p,"note","ВЫЙДИТЕ ИЗ МАШИНЫ, ОХРАНА ПОДОЙДЁТ") return end
                if Atelier.guards.escorted(p) then footRemote:FireClient(p,"note","ОХРАНА УЖЕ РЯДОМ") return end
                local t=os.clock() Atelier.bodyAt=Atelier.bodyAt or setmetatable({},{__mode="k"}) if t-(Atelier.bodyAt[p] or -999)<150 then footRemote:FireClient(p,"note","НОВАЯ СМЕНА ВЫЕДЕТ ЧЕРЕЗ "..math.ceil(150-t+Atelier.bodyAt[p]).." С") return end
                Atelier.bodyAt[p]=t footRemote:FireClient(p,"note","ОХРАНА НА МЕСТЕ") return Atelier.guards.escort(p) end}})
    end)
    if not ok then warn("[NYD] perks: "..tostring(err)) end
    -- R90: cars from hand to hand
    ok,err=pcall(function()
        local Market,EstateM=require(store:WaitForChild("Market")),require(store:WaitForChild("Estate")) local yard for _,d in ipairs(R.dealers) do if d.id=="yard" then yard=EstateM.frame(R,d) end end
        local hall_ local board=function() hall_=hall_ or workspace:FindFirstChild("NYDHall_yard") Market.boards(hall_,workspace:GetAttribute("NYDMarket"),Atelier.byId,EstateM.money) end
        Atelier.market=Market.server({changed=board,store=store,Motors=require(store:WaitForChild("Motors")),Works=require(store:WaitForChild("Works")),Economy=Economy,PRICES=PRICES,profile=profile,publish=publish,
            save=function(p) task.spawn(saveWallet,p) end,touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
            guest=function(p) return Atelier.estate and Atelier.estate.guests and Atelier.estate.guests.isGuest(p) or false end,stars=stars,rootOf=rootOf,players=function() return Players:GetPlayers() end,
            share=function(p) if Atelier.estate and Atelier.estate.share then Atelier.estate.share(p) end end,note=function(p,text) footRemote:FireClient(p,"note",text) end,
            step=function(p) local at=carAt[p] if not at or not Atelier.estate then return false end local q=yard:PointToObjectSpace(at) if math.abs(q.X)>66 or q.Z<-122 or q.Z>76 then return false end
                return Atelier.estate.leaveAt(p,yard*CFrame.new(Market.PAD.x-13.5,3.4,Market.PAD.z+4)*CFrame.Angles(0,math.pi,0)) end})
        task.spawn(function() for _=1,120 do board() if hall_ then return end task.wait(1.5) end end)
    end)
    if not ok then warn("[NYD] market: "..tostring(err)) end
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
    -- R86: the front in the street and the shop itself are models with their light painted in (module Rooms, tools/rooms/liberty.py)
    local Rooms=require(store:WaitForChild("Rooms"))
    local frontCF=doorCF*CFrame.Angles(0,math.pi,0)
    Rooms.raise("front_arms",frontCF,{parent=model}) Rooms.raise("room_arms",base,{parent=model})
    local function spotAt(cf,name) local p=part(cf,Vector3.new(1,1,1),rgb(0,0,0),nil,{alpha=1,ghost=true}) p.Name=name return p end
    local door=spotAt(Rooms.mark("front_arms",frontCF,"door"),"ArmsDoor")
    local enter=prompt(door,"Войти","LIBERTY ARMS  •  оружие и броня")
    task.spawn(function() -- the man behind the counter: one of the dressed figures of module Peds
        local cast=game:GetService("ReplicatedStorage"):WaitForChild("NYDSellerCast",120) local src=cast and cast:WaitForChild("Seller3",60)
        if not src then return end
        local clerk=src:Clone() clerk.Name="Продавец" local h=clerk:FindFirstChildOfClass("Humanoid") if not h then return end
        h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None h.MaxHealth=1e9 h.Health=1e9 clerk.HumanoidRootPart.Anchored=true
        clerk:PivotTo(Rooms.mark("room_arms",base,"clerk")) clerk.Parent=model
        local idle=Instance.new("Animation") idle.AnimationId="rbxassetid://507766666" local an=h:FindFirstChildOfClass("Animator") or Instance.new("Animator",h)
        local ok,tr=pcall(an.LoadAnimation,an,idle) if ok then tr.Looped=true tr:Play() end
    end)
    local function waitShelf()
        local f=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
        local t0=os.clock()
        while f and not f:GetAttribute("Ready") and os.clock()-t0<90 do task.wait(1) end
    end
    task.spawn(function()
    waitShelf()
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
    local terminal=spotAt(Rooms.mark("room_arms",base,"terminal"),"ArmsTerminal")
    local cat=prompt(terminal,"Открыть каталог","LIBERTY ARMS") cat.MaxActivationDistance=16 cat.HoldDuration=0
    cat.Triggered:Connect(function(p) if p:GetAttribute("InStore") then armsRemote:FireClient(p,"catalog") end end)
    local inner=spotAt(Rooms.mark("room_arms",base,"out"),"ArmsOut")
    local leave=prompt(inner,"Выйти на улицу","LIBERTY ARMS")
    enter.Triggered:Connect(function(p)
        if not p:GetAttribute("OnFoot") then return end
        local root=rootOf(p)
        if not root or (root.Position-door.Position).Magnitude>14 then return end
        if stars(p)>0 then note(p,"С РОЗЫСКОМ НЕ ОБСЛУЖИВАЕМ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ") return end
        local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        if human then human:UnequipTools() end
        p:SetAttribute("Room","arms") p:SetAttribute("InStore",true)
        move(p,Rooms.mark("room_arms",base,"in"))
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
    if p:GetAttribute("InStore") and (r.Position-Vector3.new(-10287,43.4,1161)).Magnitude<=18 then return "arms",h end
    local dark=A.heist and A.heist.at if dark and (r.Position-dark).Magnitude<=26 then return "black",h end -- R85: the man at the van
end
local function pack(pr,k,w,full)
    local r=A.rounds(pr,k,w)
    local n=math.min(math.max(0,w.limit-r.stock),full and w.limit or w.pack)
    return n,n*w.cost
end
local function owns(pr,k) return k=="pistol" or pr.owned[k]==true end
local function sells(mode,k,pr) if WEAPONS[k].pass then return mode=="black" and pr~=nil and pr.owned[k]==true end return (mode=="black")==(WEAPONS[k].black==true) end -- R91: for a paid weapon only its cartridges
function _G.NYDCatalog(p)
    local pr=profile[p] local mode=location(p)
    if not mode or not pr then return end
    local out={mode=mode,cash=pr.cash,items={},temporary=pr.readOnly,armor=p:GetAttribute("Armor") or 0}
    for _,a in ipairs(mode=="black" and {} or aid) do
        table.insert(out.items,{id=a.id,title=a.title,price=a.price,group="Снаряжение",supply=true,armor=a.armor})
    end
    for _,k in ipairs(ORDER) do
        if not sells(mode,k,pr) then continue end
        local w=A.tune(pr,k)
        local e={id=k,title=w.title,price=w.price or 0,owned=owns(pr,k),mods={},damage=w.damage,mag=w.mag,rate=w.rate,reload=w.reload,
            range=w.range,kick=w.kick,spread=w.spread,pellets=w.pellets,shells=w.shells,group=w.arc and "Спецсерия" or w.melee and "Ближний бой" or w.auto and "Автоматическое" or "Оружие"}
        e.kind=k e.base=table.clone(WEAPONS[k]) e.boss=pr.boss
        if not w.melee then local f=A.fitOf(pr,k) e.fit=A.Guns.pack(A.Guns.clean(k,f.on)) e.own={} for id in pairs(f.own) do e.own[#e.own+1]=id end end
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
    for _,a in ipairs(mode=="black" and {} or aid) do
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
    if (op=="pack" or op=="fill") and WEAPONS[k] and not WEAPONS[k].melee and owns(pr,k) and sells(mode,k,pr) then
        local w=A.tune(pr,k) local n,cost=pack(pr,k,w,op=="fill")
        if n<1 then return "full" end
        if not Economy.spend(p,cost,id) then return "cash" end
        local r=A.rounds(pr,k,w) r.stock+=n
        local t=toolFor(p,k) if t then A.sync(t,r) end
        return true
    end
    local kind,slot,part=id:match("^fit_(%w+)_(%w+)_(%w+)$")
    if kind then -- R59: buys a part once, mounts it, takes it off ("none")
        if not WEAPONS[kind] or WEAPONS[kind].melee or not sells(mode,kind) then return "error" end
        if not owns(pr,kind) then return "gun" end
        local f=A.fitOf(pr,kind)
        if part=="none" then f.on[slot]=nil
        else
            if not A.Guns.fits(kind,slot,part) then return "error" end
            if not f.own[part] and not pr.boss then
                if not Economy.spend(p,A.Guns.price(kind,part),id) then return "cash" end
                f.own[part]=true
            end
            f.on[slot]=part
        end
        A.changed(p,pr)
        local t=toolFor(p,kind)
        if t then t:Destroy() end
        A.rounds(pr,kind,A.tune(pr,kind))
        giveWeapon(p,kind)
        return true
    elseif WEAPONS[id] and sells(mode,id) then
        if not owns(pr,id) and not buy(p,pr,id) then return "cash" end
        giveWeapon(p,id) return true
    end
    return "error"
end
end
require(store:WaitForChild("Airport")).server(R)
do local ok,res=pcall(function() return require(store:WaitForChild("Solara")).server({R=R,store=store,rootOf=rootOf,spend=function(p,sum,why) return Economy.spend(p,sum,why) end,note=function(p,text) footRemote:FireClient(p,"note",text) end}) end) if ok then Atelier.solara=res else warn("[NYD] solara: "..tostring(res)) end end -- R171
Atelier.copter=require(store:WaitForChild("Copter")).server({can=function(p,q) if Atelier.gang and Atelier.gang.can then return Atelier.gang.can(p,q) end return true end,launch=function(...) return Atelier.launch(...) end,steer=function(...) return Atelier.steer(...) end,landed=function(p,x,y,z) if Atelier.trade then Atelier.trade.landed(p,x,y,z) end end,R=R,store=store,profile=profile,dirty=dirty,Economy=Economy,saveWallet=saveWallet,rootOf=rootOf,stars=stars,bust=bust,
    down=function(p,id) if Atelier.estate then Atelier.estate.fromRoof(p,id) end end})
-- R100: businesses, air cargo, what happens in the city every half hour (module Trade)
do local ok,res=pcall(function() return require(store:WaitForChild("Doors")).server({store=store,rootOf=rootOf,carAt=carAt}) end) if ok then Atelier.doors=res else warn("[NYD] doors: "..tostring(res)) end end -- R169
do local ok,res=pcall(function() return require(store:WaitForChild("Fuel")).server({R=R,store=store,Rooms=require(store:WaitForChild("Rooms")),rootOf=rootOf,carAt=carAt,spend=function(p,sum,why) return Economy.spend(p,sum,why) end}) end) if ok then Atelier.fuel=res else warn("[NYD] fuel: "..tostring(res)) end end -- R169
do local ok,res=pcall(function() local Life=require(store:WaitForChild("Life")) return require(store:WaitForChild("Trade")).server({R=R,store=store,Copter=require(store:WaitForChild("Copter")),players=function() return Players:GetPlayers() end,rootOf=rootOf,carAt=carAt,profile=profile,
    touch=function(p) local pr=profile[p] if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,earn=function(p,sum,why) return Economy.add(p,sum,why) end,spend=function(p,sum,why) return Economy.spend(p,sum,why) end,note=function(p,text) footRemote:FireClient(p,"note",text) end,
    curbs=function() if not Life.curbs then Life.spots(R) end return Life.curbs end,
    prompt=function(part,action,object,key) local q=Instance.new("ProximityPrompt") q.ActionText=action q.ObjectText=object q.KeyboardKeyCode=key q.HoldDuration=.2 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=part return q end}) end)
    if ok then Atelier.trade=res else warn("[NYD] trade: "..tostring(res)) end end
