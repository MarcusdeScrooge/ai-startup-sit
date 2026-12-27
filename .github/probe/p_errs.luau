-- read only: the error and frame logs the live game keeps about itself (no names in them)
local s=game:GetService("DataStoreService"):GetDataStore("NYDErrors_1")
local ok,log=pcall(s.GetAsync,s,"log")
print("LOG errors",ok,type(log)=="table" and #log or tostring(log))
if type(log)=="table" then for _,e in ipairs(log) do if (e.v or 0)>=100 then print("LOG E v"..tostring(e.v).." "..os.date("!%d.%m %H:%M",e.t).." "..e.side.." x"..tostring(e.n).." "..tostring(e.m):gsub("\n"," / "):sub(1,300)) end end end
local ok2,perf=pcall(s.GetAsync,s,"perf")
if type(perf)=="table" then for _,e in ipairs(perf) do if (e.v or 0)>=109 then local l={} for k,w in pairs(e.part or {}) do l[#l+1]=k.."="..w end print(string.format("LOG P v%s %s fps %.0f low %.0f mem %.0f q%s touch %s n%s %s %s",tostring(e.v),os.date("!%d.%m %H:%M",e.t),e.fps,e.low,e.mem,tostring(e.q),tostring(e.touch),tostring(e.n),e.car,table.concat(l," "))) end end end
return "done"
