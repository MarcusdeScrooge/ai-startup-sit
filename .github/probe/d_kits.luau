-- R43 kits: textures from the atlas, skinning and UVs on paint/glass
local ids={e46=89726871198253,gclass=135712948179530,taxi=97589646747491,wraith=131991911461856}
local out={}
for name,id in pairs(ids) do
    local ok,m=pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
    if not ok then table.insert(out,name.." LOAD FAILED "..tostring(m)) continue end
    local mp,tex,bones,skinned,texset=0,0,0,0,{}
    local sample=""
    for _,d in ipairs(m:GetDescendants()) do
        if d:IsA("MeshPart") then
            mp+=1
            if d.TextureID~="" then tex+=1 texset[d.TextureID]=true end
            if d.HasSkinnedMesh then skinned+=1 end
            if sample=="" and d.Name:sub(1,3)=="SKO" or (sample=="" and d.Name:sub(1,2)=="SK") then sample=d.Name.." tex="..d.TextureID.." size="..tostring(d.Size) end
        elseif d:IsA("Bone") then bones+=1 end
    end
    local n=0 for _ in pairs(texset) do n+=1 end
    table.insert(out,string.format("%s meshparts=%d textured=%d distinctTex=%d skinned=%d bones=%d sample=%s",name,mp,tex,n,skinned,bones,sample))
end
for _,l in ipairs(out) do print(l) end
return "ok"
