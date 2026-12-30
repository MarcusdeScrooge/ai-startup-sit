-- R136: what the phones of the live game report: errors, and once a minute the frame rate with what it is spent on
local store=game:GetService("DataStoreService"):GetDataStore("NYDErrors_1")
local _,log=pcall(function() return store:GetAsync("log") end)
for i,e in ipairs(type(log)=="table" and log or {}) do if i>#log-45 then print(string.format("#%d v%s %s x%d %s",i,tostring(e.v),tostring(e.side),e.n or 1,(tostring(e.m):gsub("\n"," ⏎ ")):sub(1,420))) end end
local _,perf=pcall(function() return store:GetAsync("perf") end)
for i,e in ipairs(type(perf)=="table" and perf or {}) do local q={} for k,v in pairs(type(e.part)=="table" and e.part or {}) do q[#q+1]=k.."="..tostring(v) end table.sort(q)
  print(string.format("perf %s v%s fps %d low %d mem %d q%d %s h%d %s%s at %d %d n%d sv%s | %s | %s",os.date("!%d %H:%M",e.t),tostring(e.v),e.fps,e.low,e.mem,e.q,e.touch and "touch" or "pc",e.h,e.car,e.foot and "(foot)" or "",e.x or 0,e.z or 0,e.n or 0,tostring(e.sv),e.slow or "",table.concat(q," "))) end
return "ok"
-- 1798590063
