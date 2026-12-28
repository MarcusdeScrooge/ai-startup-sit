local fs=require("@lune/fs") local luau=require("@lune/luau") local roblox=require("@lune/roblox")
local env={math=math,table=table,ipairs=ipairs,pairs=pairs,Vector3=roblox.Vector3,CFrame=roblox.CFrame,Enum=roblox.Enum,Color3=roblox.Color3,setmetatable=setmetatable,type=type,tostring=tostring,string=string,print=print}
local H=luau.load(luau.compile(fs.readFile("/home/claude/ai-startup-sit/src_r55/Hills.lua"),{optimizationLevel=2}),{environment=env,injectGlobals=false})()
local t=os.clock() local out={} local n=0 for z=-4440,-1500,10 do for x=-2300,2300,10 do local h=H.height(x,z) n+=1 out[n]=string.format("%.1f",h) end end print("grid",n,os.clock()-t,"road",#H.path,H.LENGTH) fs.writeFile("/home/claude/hills/h.txt",table.concat(out," "))
local lo,w=0,0 for i=2,#H.path do local a,b=H.path[i-1],H.path[i] lo=math.max(lo,math.abs(b.y-a.y)/H.LENGTH*(#H.path-1)) end print("steepest",lo)
