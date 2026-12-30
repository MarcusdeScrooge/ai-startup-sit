local Players=game:GetService("Players")
local function find(n) local ok,id=pcall(function() return Players:GetUserIdFromNameAsync(n) end) return ok and id or "none" end
print("name WingedHusar27",find("WingedHusar27")," WingedHussar27",find("WingedHussar27"))
local M=game:GetService("MemoryStoreService") for _,m in ipairs({"NYDMarket1"}) do local ok,l=pcall(function() return M:GetSortedMap(m):GetRangeAsync(Enum.SortDirection.Descending,100) end) print(m,ok,ok and #l or l)
 for _,e in ipairs(ok and l or {}) do local v=e.value if type(v)=="table" and tostring(v.n):lower():find("hus") then print("listing",v.n,v.u,v.i) end end end
local W=game:GetService("DataStoreService"):GetDataStore("NYD_Wallet_1")
for _,n in ipairs({"WingedHusar27","WingedHussar27"}) do local id=find(n) if type(id)=="number" then local ok,d=pcall(function() return W:GetAsync("u"..id) end) local s=ok and type(d)=="table" and type(d.life)=="table" and d.life.swat print(n,"wallet",ok and type(d)=="table","online",ok and type(d)=="table" and d.lock~=nil,"swat",type(s)=="table" and s.x or "none",type(s)=="table" and s.j or "-") end end
return "ok"
-- 1798665132
