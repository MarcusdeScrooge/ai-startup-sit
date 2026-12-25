-- Export actual Midtown/Boutique facade plan and the prior generic fascia for offline review.
-- Usage: lune run tools/visual/facade_finish_values.luau <repo> <output.json>
local fs=require("@lune/fs") local rb=require("@lune/roblox") local luau=require("@lune/luau")
local serde=require("@lune/serde") local process=require("@lune/process")
local repo=process.args[1] or "." local out=process.args[2] or "/tmp/facade-finish.json"
local function mod(name)
    return luau.load(fs.readFile(repo.."/src_r55/"..name..".lua"),{environment={Vector3=rb.Vector3,CFrame=rb.CFrame,Enum=rb.Enum,Color3=rb.Color3},injectGlobals=true})()
end
local NY,B=mod("Midtown"),mod("Boutique")
local function record(q) return {name=q.name,cf={q.cf:GetComponents()},size={q.size.X,q.size.Y,q.size.Z},color=q.color,material=q.mat.Name,alpha=q.alpha or 0,text=q.text} end
local fasciaColors={0x442A26,0x283532,0x172636,0x2E2A3A,0x3A2F22,0x1E3A34,0x4A1F24,0x222428}
local function noise(x,z,k) local n=math.sin(x*12.9898+z*78.233+k*37.719)*43758.5453 return n-math.floor(n) end
local result={glass={old=NY.facadeTextureTransparency(.5,false),new=NY.facadeTextureTransparency(.5,true),arcade=NY.FACADE_FINISH.arcadeTransparency},sites={}}
for _,site in ipairs({{name="ONYXRITE ATELIER",boutique="relic",lot=47},{name="VORSAINE",boutique="time",lot=48}}) do
    local x,z,_,w,d=table.unpack(NY.patrolLots[site.lot])
    local data={name=site.name,lot=site.lot,width=w,depth=d,parts={}}
    B.frontPlan(site,w,d,0x51545B,function(q) data.parts[#data.parts+1]=record(q) end)
    data.old=record({name="PriorGenericFascia",cf=rb.CFrame.new(0,16.9,-1.7),size=rb.Vector3.new(w,4.7,4),color=fasciaColors[1+math.floor(noise(x,z,14)*#fasciaColors)],mat=rb.Enum.Material.Metal,text=site.name})
    data.new=record(NY.boutiqueCornice(site,w))
    result.sites[#result.sites+1]=data
end
fs.writeFile(out,serde.encode("json",result))
print("Facade finish exact export",out)
