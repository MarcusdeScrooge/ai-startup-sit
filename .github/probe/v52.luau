print("place version",game.PlaceVersion,"streaming",workspace.StreamingEnabled)
local a=game.ReplicatedStorage.Apex print("modules",a:FindFirstChild("Life")~=nil,a:FindFirstChild("Hustle")~=nil,a:FindFirstChild("Shine")~=nil)
local M=require(a.Motors) print("cars",#M)
local src=game.ServerScriptService.Apex.Server.Source
local I=game:GetService("InsertService") local n,bad=0,0
for name,id in string.gmatch(src,'{"([%w_]+)",(%d%d%d%d%d%d%d+)}') do n+=1 local ok,r=pcall(function() return I:LoadAsset(tonumber(id)) end) if ok then r:Destroy() else bad+=1 print("no",name,id,r) end end
print("models",n,"do not load",bad)
local cp=game:GetService("ContentProvider")
for _,id in ipairs({"121925432740336","72552044961639"}) do cp:PreloadAsync({"rbxassetid://"..id},function(c,s) print("light texture",id,s.Name) end) end
