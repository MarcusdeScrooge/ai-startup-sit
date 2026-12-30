local P=game:GetService("Players") local ok,n=pcall(function() return P:GetNameFromUserIdAsync(3555868066) end) print("owner",ok and n)
local D=game:GetService("DataStoreService") local box=D:GetDataStore("NYD_Gifts_1")
local v=box:UpdateAsync("u3555868066",function(old) old=type(old)=="table" and old or {} for _,g in ipairs(old) do if g.id=="swat1" then return old end end old[#old+1]={id="swat1",cash=0,swat=6000} return old end) print("owner waits",#v,v[1] and v[1].swat)
local uid=P:GetUserIdFromNameAsync("WingedHusar27") local g=box:GetAsync("u"..uid) local w=D:GetDataStore("NYD_Wallet_1"):GetAsync("u"..uid) local l=type(w)=="table" and w.life or {}
print("brother: mailbox",g and #g,"received",type(l.gifts)=="table" and l.gifts.ny2027~=nil,"swat",type(l.swat)=="table" and l.swat.x) return "ok"
-- 1798666261
