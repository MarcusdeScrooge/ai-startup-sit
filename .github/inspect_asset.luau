-- Print the instances inside a downloaded Roblox model file: class, name, size, CFrame and mesh/texture ids.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")
local path = process.args[1]
local data = fs.readFile(path)
local ok, root = pcall(roblox.deserializeModel, data)
if not ok then print("not a model file:", root) return end
for _, top in ipairs(root) do
    print("TOP", top.ClassName, top.Name)
    for _, o in ipairs(top:GetDescendants()) do
        if o:IsA("BasePart") then
            local x,y,z = o.CFrame.Position.X, o.CFrame.Position.Y, o.CFrame.Position.Z
            local lx,ly,lz = o.CFrame:ToEulerAnglesXYZ()
            local extra = ""
            if o:IsA("MeshPart") then extra = " mesh=" .. tostring(o.MeshId) .. " tex=" .. tostring(o.TextureID) end
            print(string.format("PART %s %s size=%.2f,%.2f,%.2f pos=%.2f,%.2f,%.2f rot=%.2f,%.2f,%.2f mat=%s%s",
                o.ClassName, o.Name, o.Size.X, o.Size.Y, o.Size.Z, x, y, z, lx, ly, lz, o.Material.Name, extra))
        elseif o:IsA("SurfaceAppearance") then
            print("  SA", o.Parent.Name, o.ColorMap, o.NormalMap, o.RoughnessMap, o.MetalnessMap)
        else
            print("  ", o.ClassName, o.Name)
        end
    end
end
