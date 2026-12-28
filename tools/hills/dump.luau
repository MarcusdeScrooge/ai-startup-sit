local fs=require("@lune/fs") local luau=require("@lune/luau") local roblox=require("@lune/roblox")
local env={math=math,table=table,ipairs=ipairs,pairs=pairs,Vector3=roblox.Vector3,CFrame=roblox.CFrame,Enum=roblox.Enum,Color3=roblox.Color3,setmetatable=setmetatable,type=type,tostring=tostring,string=string,print=print}
local H=luau.load(luau.compile(fs.readFile("/home/claude/ai-startup-sit/src_r55/Hills.lua"),{optimizationLevel=2}),{environment=env,injectGlobals=false})()
local out={} for _,p in ipairs(H.path) do out[#out+1]=string.format("P %.3f %.3f %.3f %.5f %.5f",p.x,p.z,p.y,p.fx,p.fz) for _,o in ipairs({-60,-45,-32,-24,24,32,45,60}) do out[#out]..=string.format(" %.2f",H.height(p.x-p.fz*o,p.z+p.fx*o)-p.y) end end
for _,l in ipairs(H.LANES) do out[#out+1]="LANE "..l.half for _,p in ipairs(l) do out[#out+1]=string.format("L %.3f %.3f %.3f %.5f %.5f",p.x,p.z,p.y,p.fx,p.fz) end end
for _,q in ipairs(H.STREETS) do out[#out+1]=string.format("S %d %d %d %d",q[1],q[2],q[3],q[4]) end
fs.writeFile("/home/claude/hills/road.txt",table.concat(out,"\n"))
local xs={} for z=-4460,-1570,10 do for x=-2320,2320,10 do xs[#xs+1]=string.format("%.1f",H.height(x,z)) end end fs.writeFile("/home/claude/hills/h10.txt",table.concat(xs," "))
