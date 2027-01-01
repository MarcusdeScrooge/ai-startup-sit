local out="v"..game.PlaceVersion local n=0 for _,o in ipairs(game:GetDescendants()) do if o.Name=="highway_mesh" or o.Name=="land_mesh" then local p,s=0,0 for _,q in ipairs(o:GetDescendants()) do if q:IsA("MeshPart") then p+=1 elseif q:IsA("SurfaceAppearance") then s+=1 end end out=out.." | "..o:GetFullName().." parts "..p.." appearances "..s end end
local m=game:GetService("MaterialService"):FindFirstChild("NYDAsphalt") out=out.." | asphalt tile "..tostring(m and m.StudsPerTile) return out
-- 1798801237
