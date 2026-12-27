-- read only: the error and frame logs the live game keeps about itself (no names in them)
local s=game:GetService("DataStoreService"):GetDataStore("NYDErrors_1")
local ok,log=pcall(s.GetAsync,s,"log")
print("LOG errors",ok,type(log)=="table" and #log or tostring(log))
if type(log)=="table" then for _,e in ipairs(log) do if (e.v or 0)>=88 then print("LOG E v"..tostring(e.v).." "..os.date("!%d.%m %H:%M",e.t).." "..e.side.." x"..tostring(e.n).." "..tostring(e.m):gsub("\n"," / "):sub(1,300)) end end end
local ok2,perf=pcall(s.GetAsync,s,"perf")
print("LOG perf",ok2,type(perf)=="table" and #perf or tostring(perf))
if type(perf)=="table" then for _,e in ipairs(perf) do if (e.v or 0)>=88 then print(string.format("LOG P v%s %s fps %.0f low %.0f mem %.0f q%s touch %s h%s n%s foot %s %s",tostring(e.v),os.date("!%d.%m %H:%M",e.t),e.fps,e.low,e.mem,tostring(e.q),tostring(e.touch),tostring(e.h),tostring(e.n),tostring(e.foot),e.car)) end end end
return "done"
