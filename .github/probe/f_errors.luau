-- Read the error log written by live servers (client and server script errors, R45)
local ok,store=pcall(function() return game:GetService("DataStoreService"):GetDataStore("NYDErrors_1") end)
if not ok then print("no datastore",store) return "no" end
local ok2,log=pcall(function() return store:GetAsync("log") end)
if not ok2 then print("read failed",log) return "fail" end
if type(log)~="table" or #log==0 then print("error log empty") return "empty" end
for i,e in ipairs(log) do print(string.format("#%d v%s %s x%d %s",i,tostring(e.v),e.side,e.n or 1,e.m)) end
return #log
