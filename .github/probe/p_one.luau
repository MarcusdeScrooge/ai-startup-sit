-- R137: names, lengths and whether the sounds of a crash load in this game
local M,CP=game:GetService("MarketplaceService"),game:GetService("ContentProvider")
for _,id in ipairs({81303521669751,90697422186291,7340406573,7340406427,7340406603,7340406550,7340406466,7340406517,7340406496,8125594257,9116673678,9116673944,9116709512,7842407959,7842407284,118987440163311,74769245504800,91763489012023,93748663519982}) do
  local ok,i=pcall(function() return M:GetProductInfo(id) end) local s=Instance.new("Sound") s.SoundId="rbxassetid://"..string.format("%.0f",id) s.Parent=workspace local st="?" pcall(function() CP:PreloadAsync({s},function(_,x) st=tostring(x) end) end)
  print(string.format("%.0f | %s | by %s | %.1f s | %s",id,ok and i.Name or tostring(i):sub(1,60),ok and i.Creator and i.Creator.Name or "?",s.TimeLength,st)) end
return "ok"
-- 1798585972
