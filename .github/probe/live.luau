local r=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
print("place version",game.PlaceVersion,"streaming",workspace.StreamingEnabled)
local n=0 for _,s in ipairs({game:GetService("ServerScriptService"),r,game:GetService("StarterPlayer")}) do for _,d in ipairs(s:GetDescendants()) do if d:IsA("LuaSourceContainer") then n+=1 end end end
print("scripts",n)
for _,k in ipairs({"Estate","Radio","Motors","Region","Life","Hustle"}) do local m=r:FindFirstChild(k) print(k,m~=nil,m and pcall(require,m)) end
local Motors=require(r.Motors) local a,b=0,0 for _,m in ipairs(Motors) do if m.street then b+=1 elseif not m.hidden then a+=1 end end print("player cars",a,"street cars",b)
print("stations",#require(r.Radio).stations,"flats",#require(r.Region).flats,"dealers",#require(r.Region).dealers)
local ok,m=pcall(function() return game:GetService("InsertService"):LoadAsset(136420176257518) end) print("furniture",ok)
return "ok"
