-- what the running server would put on the shelf: number of assets, parts, physics cost
local RS=game:GetService("ReplicatedStorage") print("shelf",RS:FindFirstChild("NYDAssets")~=nil)
local ap=RS:FindFirstChild("Apex") print("apex",#ap:GetDescendants(),"workspace",#workspace:GetDescendants(),"all",#game:GetDescendants())
local S=game:GetService("SerializationService") print("ser",pcall(function() return buffer.len(S:SerializeInstancesAsync({Instance.new("Part")})) end))
local IS=game:GetService("InsertService") local t=os.clock() local ok,m=pcall(function() return IS:LoadAsset(72559463073426) end) print("load",ok,os.clock()-t,ok and #m:GetDescendants() or m)
if ok then for i,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") and i<12 then print(p.Name,p.MeshId,p.TextureID,p.CollisionFidelity.Name,p.RenderFidelity.Name,tostring(p.MeshSize),tostring(p.Size),p:FindFirstChildOfClass("SurfaceAppearance")~=nil,p.DoubleSided) end end
print("set",pcall(function() for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") then p.CollisionFidelity=Enum.CollisionFidelity.Box end end end))
print("ser model",pcall(function() return buffer.len(S:SerializeInstancesAsync({m})) end)) end
return "ok"
-- 1798789710
