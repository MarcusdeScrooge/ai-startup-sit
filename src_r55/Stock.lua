-- R174. Every model of the game: the lists, how a model is made ready for the shelf, and the shelf itself. The shelf (ReplicatedStorage.NYDAssets)
-- used to be filled by every server anew: 330 downloads while the first players were already in the game. Now it travels inside the place file
-- (tools/shelf: the engine makes the models ready once, .github/build-place.luau puts them in), and a server fetches only what is newer than the file.
local Stock={}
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
    -- R177: whole and light bodies
    {"tempesta_v3",112960790107075},{"tempesta_t3",86058315650755},
    {"kohinoor_v3",132722832619363},{"kohinoor_t3",138337713241779},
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
    {"cab_tempesta",138375412255613},{"cab_kohinoor",122146325848758},
    {"cab_zhiga",125367391851866},
}
-- R86: the rooms with painted light stand before the cabins (Stock.lists)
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
local done
-- every model in the order of importance; season: the winter trees and things, or the summer ones
function Stock.lists(store,winter,all)
    if done then return done.cars,done.cabins,done.fashion end
    local function need(n) return require(store:WaitForChild(n)) end local function add(a) CAR_ASSETS[#CAR_ASSETS+1]=a end
    for i,a in ipairs(need("Rooms").ASSETS) do table.insert(CABIN_ASSETS,i,a) end
    for _,a in ipairs(need("Force").assets) do add(a) end
    add({"r69_jet",136758512464517})
    for _,a in ipairs(need("Kerb").ASSETS) do add(a) end -- R126
    for _,a in ipairs(need("Luna").ASSETS) do add(a) end -- R97
    for _,n in ipairs({"RedwaterData","ParkData","BoroughData","UptownData","EdgeData","FortData","CaperData","HamptonsData"}) do for _,d in pairs(need(n)) do if (d.asset or 0)>0 and not CAR_ASSETS[d.model] then CAR_ASSETS[d.model]=true add({d.model,d.asset}) end end end -- R149, R153, R158: a house used in two quarters is fetched once
    add({"hills_roads",need("Hills").ROADS}) add({"house_far",need("Hills").FAR}) add({"land_mesh",need("Land").ASSET}) add({"highway_mesh",need("Land").DECK}) -- R107
    for _,a in ipairs(need("Copter").assets) do add(a) end
    for _,a in ipairs(need("Guns").ASSETS) do add(a) end
    -- Keep the starting car first; the three small fashion models must not queue behind dozens of vehicles.
    -- The catalogue fails closed until the real source meshes arrive, independently of the general Ready flag.
    local Winter=need("Winter") for i,a in ipairs(Winter.assets(winter)) do table.insert(CAR_ASSETS,1+i,a) end
    if all then local seen={} for _,a in ipairs(CAR_ASSETS) do seen[a[1]]=true end for _,a in ipairs(Winter.assets(not winter)) do if not seen[a[1]] then add(a) end end end
    local fashion=0 for _,a in ipairs(need("Boutique").ASSETS) do if a[2]>0 then fashion+=1 table.insert(CAR_ASSETS,1+fashion,a) end end
    done={cars=CAR_ASSETS,cabins=CABIN_ASSETS,fashion=fashion} return CAR_ASSETS,CABIN_ASSETS,fashion
end
local function bare(res,name) local inner=res:GetChildren() local model=res if #inner==1 and inner[1]:IsA("Model") then model=inner[1] model.Parent=nil res:Destroy() end model.Name=name return model end
-- what the importer leaves behind and nobody reads: the first poses of every joint (103 of the 145 thousand things every player had to receive), joints between
-- pieces that stand still anyway
local function slim(model) for _,d in ipairs(model:GetDescendants()) do if d.Name=="InitialPoses" and d:IsA("Folder") or d:IsA("AnimationController") or d:IsA("Motor6D") then d:Destroy() end end return model end Stock.slim=slim
local function still(d) d.Anchored=true d.CanCollide=false d.CanTouch=false d.CanQuery=false end
-- a downloaded model becomes one of the shelf
function Stock.car(res,name,id)
    local model=slim(bare(res,name))
    if name:match("_v3$") or name:match("_t3$") or name=="r65_sirocco_engine_v1" then
        -- Keep only the joints each skinned part can use (its box plus one lattice cell); the rest would be
        -- replicated to every client for nothing.
        local ref for _,d in ipairs(model:GetDescendants()) do if d:IsA("BasePart") and d.Name:find("REF",1,true) then ref=d break end end
        local margin=3.7/((ref and ref.Size.X>0) and .2/ref.Size.X or 1)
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
        if d:IsA("BasePart") then still(d) end
        if d:IsA("MeshPart") then meshes+=1 local n=0 for _,b in ipairs(d:GetDescendants()) do if b:IsA("Bone") then n+=1 end end bones+=n if n>0 then boned+=1 end end
    end
    model:SetAttribute("Bones",bones) model:SetAttribute("BonedParts",boned) model:SetAttribute("MeshParts",meshes) model:SetAttribute("ImportedAssetId",id)
    return model
end
function Stock.cabin(res,name,id)
    local model=slim(bare(res,name)) model:SetAttribute("Parts",#model:GetDescendants()) model:SetAttribute("ImportedAssetId",id) -- the device waits until all of them have arrived
    for _,d in ipairs(model:GetDescendants()) do if d:IsA("BasePart") then still(d) d.CastShadow=false end end
    return model
end
local function load(id) local ok,res for try=1,3 do ok,res=pcall(function() return game:GetService("InsertService"):LoadAsset(id) end) if ok then return res end task.wait(try*1.5) end return nil,res end Stock.load=load
-- the shelf of this server: what the file brought stays, the rest is fetched, six at a time
function Stock.server(store)
    local cars,cabins,fashion=Stock.lists(store,workspace:GetAttribute("NYDWinter")) local RS=game:GetService("ReplicatedStorage")
    local shelf=RS:FindFirstChild("NYDAssets") local brought=0
    if not shelf then shelf=Instance.new("Folder") shelf.Name="NYDAssets" end
    local want={} for _,l in ipairs({cars,cabins}) do for _,a in ipairs(l) do if a[2]~=0 then want[a[1]]=a[2] end end end
    for _,m in ipairs(shelf:GetChildren()) do if want[m.Name] and m:GetAttribute("ImportedAssetId")==want[m.Name] then want[m.Name]=false brought+=1 else m:Destroy() end end -- an older model, or one of the other season
    local function first() for k=2,1+fashion do if want[cars[k][1]] then return false end end return true end
    shelf:SetAttribute("FashionReady",first()) shelf.Parent=RS Stock.brought=brought
    task.spawn(function()
        local function fetch(list,make,width,after)
            local at,open=0,0 for _=1,width do open+=1 task.spawn(function()
                while at<#list do at+=1 local a=list[at] if want[a[1]] then
                    local res,why=load(a[2]) if not res and type(a[3])=="number" then res,why=load(a[3]) end
                    if res then local ok,m=pcall(make,res,a[1],a[2]) if ok then m.Parent=shelf want[a[1]]=false else warn("NYD asset",a[1],m) end else warn("NYD asset",a[1],a[2],why) want[a[1]]=false end
                    if after then after() end end end open-=1 end) end
            while open>0 do task.wait() end
        end
        fetch(cars,Stock.car,6,function() if not shelf:GetAttribute("FashionReady") and first() then shelf:SetAttribute("FashionReady",true) end end)
        shelf:SetAttribute("FashionReady",true) shelf:SetAttribute("Ready",true)
        -- the cabins come last: nobody waits for them, the cockpit view shows the body's own interior until its cabin is here
        fetch(cabins,Stock.cabin,4) shelf:SetAttribute("All",true)
        print("[NYD] shelf: with the file",brought,"all",#shelf:GetChildren())
    end)
    return shelf
end
return Stock
