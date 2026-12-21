-- How does Roblox import glTF textures uploaded through Open Cloud?
local m=game:GetService("InsertService"):LoadAsset(102923274714883)
for _,d in ipairs(m:GetDescendants()) do
    if d:IsA("MeshPart") then
        local sa=d:FindFirstChildOfClass("SurfaceAppearance")
        print(d.Name,"TextureID=",d.TextureID,"Color=",tostring(d.Color),"SA=",sa and (sa.ColorMap.." alpha="..tostring(sa.AlphaMode)) or "none")
    end
end
return "ok"
