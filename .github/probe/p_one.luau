-- R142: puts one gift of the owner into the store; the game hands it over (Pay.gifts). Only on the owner's own word. Copy the file, fill in the first
-- line, run: NYD_NAME=igor bash tools/nyd/probe.sh /tmp/gift.luau  (never commit a filled copy). swat: total service of the squad, 5500 is the top rank.
local WHO,ID,CASH,SWAT="WingedHusar27","ny2027",1500000,6000
local ok,uid=pcall(function() return game:GetService("Players"):GetUserIdFromNameAsync(WHO) end) if not ok then print("no such player") return "no" end
local box=game:GetService("DataStoreService"):GetDataStore("NYD_Gifts_1")
local v=box:UpdateAsync("u"..uid,function(old) old=type(old)=="table" and old or {} for _,g in ipairs(old) do if g.id==ID then return old end end old[#old+1]={id=ID,cash=CASH,swat=SWAT} return old end)
print("waiting for him",#v) for _,g in ipairs(v) do print(g.id,g.cash,g.swat) end return "ok"
-- 1798665779
