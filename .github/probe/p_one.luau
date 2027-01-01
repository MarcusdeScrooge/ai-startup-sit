print("place version", game.PlaceVersion) local s=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") print("shelf",s and #s:GetChildren(),s and #s:GetDescendants())
local c,r={},{} for _,d in ipairs(s:GetDescendants()) do if d:IsA("MeshPart") then c[d.CollisionFidelity.Name]=(c[d.CollisionFidelity.Name] or 0)+1 r[d.RenderFidelity.Name]=(r[d.RenderFidelity.Name] or 0)+1 end end for k,n in pairs(c) do print("collision",k,n) end for k,n in pairs(r) do print("render",k,n) end
for _,o in ipairs(game:GetService("ReplicatedFirst"):GetChildren()) do print("first",o.Name,o.ClassName,#o.Source) end
local m=s:FindFirstChild("room_alden") local p=m and m:FindFirstChildWhichIsA("MeshPart",true) print(p and p.MeshId,p and tostring(p.MeshSize),p and tostring(p.Size),p and p.TextureID,m and m:GetAttribute("ImportedAssetId"))
return "ok"
-- 1798794369
