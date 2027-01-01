local d=game:GetService("DataStoreService"):GetDataStore("NYDErrors_1")
local perf=d:GetAsync("perf") or {}
for i=1,#perf do local e=perf[i] if e.v>=183 then local p={} for k,v in pairs(e.part or {}) do p[#p+1]=k..v end table.sort(p)
print("PERF",os.date("!%d.%m %H:%M",e.t),"v",e.v,"fps",math.floor(e.fps or 0),"low",math.floor(e.low or 0),"mem",math.floor(e.mem or 0),"q",e.q,"h",e.h,"x",math.floor(e.x or 0),"z",math.floor(e.z or 0),e.car,e.foot and "foot" or "",tostring(e.slow),table.concat(p," ")) end end
local log=d:GetAsync("log") or {}
for i=1,#log do local e=log[i] if e.v>=179 then print("ERRS",os.date("!%d.%m %H:%M",e.t),"v",e.v,e.side,"n",e.n,tostring(e.m):sub(1,400)) end end
return "ok"
-- 1798789333
