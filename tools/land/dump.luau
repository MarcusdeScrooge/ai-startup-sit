-- R154: the plan of the island for the picture of the map and for the meshes of its roads: .tools/lune run tools/land/dump.luau /tmp/landgeo.json
local fs,luau,serde,rb,process=require("@lune/fs"),require("@lune/luau"),require("@lune/serde"),require("@lune/roblox"),require("@lune/process")
local L=luau.load(fs.readFile("src_r55/Land.lua"),{environment={CFrame=rb.CFrame,Vector3=rb.Vector3,Enum=rb.Enum,Color3=rb.Color3,math=math,ipairs=ipairs,pairs=pairs,table=table,task=task,os=os,print=print},injectGlobals=true})()
local o={streets={},paths={},walks=L.walks(),own=L.OWN,line={}}
for i,q in ipairs(L.STREETS) do o.streets[i]={q[1],q[2],q[3],q[4]} end
for i,w in ipairs(L.PATHS) do local P={} for k,p in ipairs(w.path) do P[k]={p.x,p.z,p.y,p.fx,p.fz} end o.paths[i]={half=w.half,name=w.name,deck=w.deck,spur=w.spur,p=P} end
o.exits={} for i,e in ipairs(L.EXITS or {}) do o.exits[i]={s=e.s,name=e.name} end o.highway={gap=L.GAP,apron=L.APRON}
for i,p in ipairs(L.LINE) do o.line[i]={p[1],p[2]} end
local inner,shore=L.squares() o.inner=inner o.shore=shore
local D={} local st=16 for z=-5504,6016-st,st do local row={} for x=-6200,8200-st,st do row[#row+1]=math.floor(math.clamp(L.depth(x+st/2,z+st/2),-120,120)*10)/10 end D[#D+1]=row end o.depth=D
fs.writeFile(process.args[1] or "/tmp/landgeo.json",serde.encode("json",o)) print("ok",#D)
