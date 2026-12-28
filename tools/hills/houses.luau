local fs=require("@lune/fs") local luau=require("@lune/luau") local roblox=require("@lune/roblox")
local env={script={Parent={}},math=math,table=table,ipairs=ipairs,pairs=pairs,Vector3=roblox.Vector3,CFrame=roblox.CFrame,Enum=roblox.Enum,Color3=roblox.Color3,setmetatable=setmetatable,type=type,tostring=tostring,string=string,print=print}
local H=luau.load(luau.compile(fs.readFile("/home/claude/ai-startup-sit/src_r55/Hills.lua"),{optimizationLevel=2}),{environment=env,injectGlobals=false})()
local o,c={},{} for _,h in ipairs(H.HOUSES) do o[#o+1]=string.format("%s %.1f %.1f %.3f %.1f",h.kind,h.x,h.z,h.yaw,H.height(h.x,h.z-20)) c[h.kind]=(c[h.kind] or 0)+1 end print(#H.HOUSES) for k,v in pairs(c) do print(k,v) end fs.writeFile("/home/claude/hills/houses.txt",table.concat(o,"\n"))
