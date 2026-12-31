local fs=require("@lune/fs") local ro=require("@lune/roblox") local serde=require("@lune/serde") local luau=require("@lune/luau")
local env={CFrame=ro.CFrame,Vector3=ro.Vector3,Enum=ro.Enum}
local function load(f,req) local src=fs.readFile("/home/claude/ai-startup-sit/src_r55/"..f..".lua") local fn=luau.load(src,{debugName=f,environment=setmetatable({CFrame=ro.CFrame,Vector3=ro.Vector3,Enum=ro.Enum,script={Parent={WaitForChild=function(_,n) return n end}},require=req,task=require("@lune/task"),Instance={}},{__index=getfenv and getfenv() or nil})}) return fn() end
local data=load("RedwaterData") local Red=load("Redwater",function(n) return data end)
local out={houses={},deck={},spans=Red.SPANS,round=Red.ROUND}
for i,h in ipairs(Red.HOUSES) do local s=Red.SIZE[h.kind] out.houses[i]={h.kind,h.x,h.z,h.turn,s[1],s[2]} end
Red.deck(function(k,cf,size) local rx,ry,rz=cf:ToEulerAnglesYXZ() out.deck[#out.deck+1]={k,cf.X,cf.Y,cf.Z,ry,size.X,size.Y,size.Z} end)
out.train={} for t=0,200,1 do local x,v,st=Red.train(1,t) out.train[#out.train+1]={x,v,st or 0} end
fs.writeFile("/tmp/plan.json",serde.encode("json",out)) print(#out.houses,#out.deck,#out.spans,Red.ROUND)
