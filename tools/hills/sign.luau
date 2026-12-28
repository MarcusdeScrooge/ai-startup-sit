local fs=require("@lune/fs") local luau=require("@lune/luau") local roblox=require("@lune/roblox")
local env={math=math,table=table,ipairs=ipairs,pairs=pairs,Vector3=roblox.Vector3,CFrame=roblox.CFrame,Enum=roblox.Enum,Color3=roblox.Color3,setmetatable=setmetatable,type=type,tostring=tostring,string=string,print=print}
local H=luau.load(luau.compile(fs.readFile("/home/claude/ai-startup-sit/src_r55/Hills.lua"),{optimizationLevel=2}),{environment=env,injectGlobals=false})()
local o={} for x=-260,260,5 do o[#o+1]=string.format("%d %.2f",x,H.height(205+x,-3850)) end fs.writeFile("/home/claude/hills/sign.txt",table.concat(o,"\n"))
