print("place version",game.PlaceVersion)
local n=0 for _,s in ipairs(game:GetDescendants()) do if s:IsA("LuaSourceContainer") then local ok,src=pcall(function() return s.Source end) if ok and src and string.find(src,"the pay waits at the marker",1,true) then n+=1 end end end
print("scripts with the fix",n)
