-- Offline export of the exact R64 architectural plan. No Roblox session or publication.
-- Usage: lune run tools/fashion/boutique_preview.luau <repo> <json-output>
local fs=require("@lune/fs")
local roblox=require("@lune/roblox")
local luau=require("@lune/luau")
local serde=require("@lune/serde")
local process=require("@lune/process")
local repo=process.args[1] or "."
local output=process.args[2] or "/tmp/nyd-boutique-geometry.json"
local safe=setmetatable({}, {__index=function(_,k)
    local v=({setmetatable=setmetatable,getmetatable=getmetatable,math=math,table=table,string=string,ipairs=ipairs,pairs=pairs,
        type=type,tostring=tostring,tonumber=tonumber,select=select,pcall=pcall,error=error,assert=assert,next=next,unpack=table.unpack,
        print=print,warn=print,Vector2=roblox.Vector2,Vector3=roblox.Vector3,CFrame=roblox.CFrame,Color3=roblox.Color3,
        UDim2=roblox.UDim2,UDim=roblox.UDim,Enum=roblox.Enum,Instance=roblox.Instance})[k]
    if v==nil then error("missing offline global "..tostring(k),2) end
    return v
end})
local function module(name) return luau.load(fs.readFile(repo.."/src_r55/"..name..".lua"),{environment=safe,injectGlobals=false,debugName=name})() end
local B=module("Boutique")
local NY=module("Midtown")
local out={sites={},watches=B.WATCH,watchPlaces=B.WATCH_PLACES}
for _,s in ipairs({{name="ONYXRITE ATELIER",boutique="relic",lot=47},{name="VORSAINE",boutique="time",lot=48}}) do
    local _,_,_,w,d=table.unpack(NY.patrolLots[s.lot])
    local data={name=s.name,key=s.boutique,lot=s.lot,width=w,depth=d,facade={},room={}}
    local function record(t,q)
        t[#t+1]={name=q.name,cf={q.cf:GetComponents()},size={q.size.X,q.size.Y,q.size.Z},color=q.color,material=q.mat.Name,
            alpha=q.alpha or 0,shadow=q.shadow,solid=q.solid,reflect=q.reflect,text=q.text,textColor=q.textColor,
            font=q.font and q.font.Name or nil,light=q.light}
    end
    B.frontPlan(s,w,d,0x51545B,function(q) record(data.facade,q) end)
    B.roomPlan(s,function(q) record(data.room,q) end)
    out.sites[#out.sites+1]=data
    print(s.name,"facade",#data.facade,"room",#data.room)
end
fs.writeFile(output,serde.encode("json",out))
