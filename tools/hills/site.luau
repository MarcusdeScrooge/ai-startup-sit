-- how a building site lies: heights of the soil round it and of the road before it. usage: lune run site.luau x z hx hz
local fs=require("@lune/fs") local luau=require("@lune/luau") local roblox=require("@lune/roblox") local args=require("@lune/process").args
local env={math=math,table=table,ipairs=ipairs,pairs=pairs,Vector3=roblox.Vector3,CFrame=roblox.CFrame,Enum=roblox.Enum,Color3=roblox.Color3,setmetatable=setmetatable,type=type,tostring=tostring,string=string,print=print}
local H=luau.load(luau.compile(fs.readFile("/home/claude/ai-startup-sit/src_r55/Hills.lua"),{optimizationLevel=2}),{environment=env,injectGlobals=false})()
local x,z,hx,hz=tonumber(args[1]),tonumber(args[2]),tonumber(args[3] or 60),tonumber(args[4] or 60)
for k=z-hz,z+hz,8 do local r={string.format("%6d",k)} for i=x-hx,x+hx,10 do local d,y=H.road(i,k) r[#r+1]=string.format(d and d<=0 and "[%4.0f]" or " %4.0f ",(d and d<=0) and y or H.height(i,k)) end print(table.concat(r)) end
local d,y=H.road(x,z) print("road",d,y) for i=x-hx,x+hx,20 do for k=z+hz,z-hz,-1 do local d,y=H.road(i,k) if d and d<=0 then for q=k,z-hz,-1 do local e=H.road(i,q) if not e or e>0 then print("edge",i,q,string.format("%.2f",y)) break end end break end end end
for _,h in ipairs(H.HOUSES) do if math.abs(h.x-x)<hx+40 and math.abs(h.z-z)<hz+40 then print("house",h.id,h.x,h.z) end end
