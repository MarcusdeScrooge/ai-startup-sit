local T=workspace.Terrain
T:FillBlock(CFrame.new(0,500,0),Vector3.new(16,16,16),Enum.Material.Grass) local a=T:ReadVoxels(Region3.new(Vector3.new(-4,496,-4),Vector3.new(4,504,4)),4) print("[PLAY] voxel",a[1][1][1])
T:FillBlock(CFrame.new(0,-10,0),Vector3.new(64,8,64),Enum.Material.Water) T:SetMaterialColor(Enum.Material.Grass,Color3.fromRGB(104,102,64)) T.WaterReflectance=.7 print("[PLAY] colour",T:GetMaterialColor(Enum.Material.Grass),T.WaterReflectance,T:CountCells())
