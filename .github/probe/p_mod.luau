local T=workspace.Terrain print("[PLAY] terrain",T.ClassName,pcall(function() return T.Decoration end)) print("[PLAY] grass",pcall(function() return T.GrassLength end),T:GetMaterialColor(Enum.Material.Grass))
local M=game:GetService("MaterialService") for _,k in ipairs({"Grass","LeafyGrass","Asphalt"}) do print("[PLAY] over",k,M:GetBaseMaterialOverride(Enum.Material[k])) end
print("[PLAY] asphalt",M:FindFirstChild("NYDAsphalt") and M.NYDAsphalt.RoughnessMap)
T:FillBlock(CFrame.new(0,500,0),Vector3.new(16,16,16),Enum.Material.Grass) local a=T:ReadVoxels(Region3.new(Vector3.new(-4,496,-4),Vector3.new(4,504,4)),4) print("[PLAY] voxel",a[1][1][1])
