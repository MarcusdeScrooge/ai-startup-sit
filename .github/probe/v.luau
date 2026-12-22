print("place version",game.PlaceVersion)
local a=game.ReplicatedStorage.Apex local M=require(a.Motors) local n=0 for _,m in ipairs(M) do if not m.hidden then n+=1 end end
print("garage cars",n,"all",#M)
local I=game:GetService("InsertService") local bad=0
for _,id in ipairs({80890139694048,70943933809063,126015630068447,85666716531930,86763185897516,85360174379758,71121063440369,133479834848840,88045070792990,109941600903093,129117582132404,85314647680122,98196564356448,91405991499158,134256585218353,123862313826403,128949970122245,91546253850578,80695704527553,133945940258285}) do
 local ok,r=pcall(function() return I:LoadAsset(id) end) if not ok then bad+=1 print("no",id,r) else r:Destroy() end end
print("cars that do not load",bad)
