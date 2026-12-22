-- Read the error log and the frame-rate telemetry written by live servers (R45/R47)
local ok,store=pcall(function() return game:GetService("DataStoreService"):GetDataStore("NYDErrors_1") end)
if not ok then print("no datastore",store) return "no" end
local ok2,log=pcall(function() return store:GetAsync("log") end)
if not ok2 then print("read failed",log) elseif type(log)~="table" or #log==0 then print("error log empty")
else for i,e in ipairs(log) do print(string.format("#%d v%s %s x%d %s",i,tostring(e.v),e.side,e.n or 1,e.m)) end end
local ok3,perf=pcall(function() return store:GetAsync("perf") end)
if ok3 and type(perf)=="table" and #perf>0 then
  for i,e in ipairs(perf) do
    print(string.format("perf v%s fps %d low %d mem %dMB q%d %s h%d car %s%s players %d",tostring(e.v),e.fps,e.low,e.mem,e.q,e.touch and "touch" or "pc",e.h,e.car,e.foot and " (foot)" or "",e.n or 0))
  end
else print("perf empty") end
return "ok"
-- live check 1797946333
