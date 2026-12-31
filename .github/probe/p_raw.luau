local a=game:GetService("ReplicatedStorage"):FindFirstChild("Apex")
print("apex",a and #a:GetChildren())
for _,n in ipairs({"Works","Bodies","RoomsData","Tags"}) do local m=a and a:FindFirstChild(n) local ok,s=pcall(function() return m.Source end) print(n,ok,ok and #s or s) end
local c=game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("Client") print("client",c and #c.Source) print("version",game.PlaceVersion)
return "ok"
-- 1798683539
