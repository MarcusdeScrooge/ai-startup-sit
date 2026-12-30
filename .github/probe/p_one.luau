local uid=game:GetService("Players"):GetUserIdFromNameAsync("WingedHusar27") local D=game:GetService("DataStoreService")
local g=D:GetDataStore("NYD_Gifts_1"):GetAsync("u"..uid) print("in the mailbox",type(g)=="table" and #g or g) for _,x in ipairs(g or {}) do print(x.id,x.cash,x.swat) end
local w=D:GetDataStore("NYD_Wallet_1"):GetAsync("u"..uid) local l=type(w)=="table" and w.life or {} print("received",type(l.gifts)=="table" and l.gifts.ny2027~=nil,"swat",type(l.swat)=="table" and l.swat.x,"online",w and w.lock~=nil and os.time()-w.lock.t) print("place version",game.PlaceVersion) return "ok"
-- 1798665828
