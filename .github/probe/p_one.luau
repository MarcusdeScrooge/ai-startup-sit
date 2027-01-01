print("place version", game.PlaceVersion, "now", os.time())
local ap=game:GetService("ReplicatedStorage"):FindFirstChild("Apex")
for _,n in ipairs({"Jets","Solara","Stoops","Cargo","Burglar"}) do print(n, ap and ap:FindFirstChild(n)~=nil) end
for _,s in ipairs(game:GetDescendants()) do local ok,src=pcall(function() return s:IsA("LuaSourceContainer") and s.Source end) if ok and type(src)=="string" then local t=src:match("NYD R%d+") if t then print("tag",s:GetFullName(),t) end end end
local d=game:GetService("DataStoreService"):GetDataStore("NYDErrors_1")
local perf=d:GetAsync("perf") or {} print("perf rows",#perf)
for i=math.max(1,#perf-25),#perf do local e=perf[i] print("PERF",os.date("!%d.%m %H:%M",e.t),"v",e.v,"fps",math.floor(e.fps or 0),"low",math.floor(e.low or 0),"mem",math.floor(e.mem or 0),"touch",e.touch,"x",math.floor(e.x or 0),"z",math.floor(e.z or 0),e.car) end
local log=d:GetAsync("log") or {} print("err rows",#log)
for i=math.max(1,#log-25),#log do local e=log[i] print("ERRS",os.date("!%d.%m %H:%M",e.t),"v",e.v,e.side,"n",e.n,tostring(e.m):sub(1,330)) end
return "ok"
-- 1798787815
