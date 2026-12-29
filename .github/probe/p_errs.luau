-- read only: the error and frame logs the live game keeps about itself
local s=game:GetService("DataStoreService"):GetDataStore("NYDErrors_1")
local ok,log=pcall(s.GetAsync,s,"log")
print("LOG errors",ok,type(log)=="table" and #log or tostring(log))
if type(log)=="table" then for i=math.max(1,#log-7),#log do local e=log[i] print("LOG E v"..tostring(e.v).." "..os.date("!%d.%m %H:%M",e.t).." "..e.side.." x"..tostring(e.n).." "..tostring(e.m):gsub("Players%.[^%.]+%.","P."):gsub("\n"," / "):sub(1,300)) end end
local ok2,perf=pcall(s.GetAsync,s,"perf")
print("LOG perf",ok2,type(perf)=="table" and #perf or tostring(perf))
if type(perf)=="table" then for i=math.max(1,#perf-25),#perf do print("LOG P "..game:GetService("HttpService"):JSONEncode(perf[i])) end end
return "done"
-- 1798574178
-- 1798575288
-- 1798576247
