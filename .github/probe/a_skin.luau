local IS=game:GetService("InsertService")
local AS=game:GetService("AssetService")
local out={}
local function log(...) local t={...} for i,v in ipairs(t) do t[i]=tostring(v) end print(table.concat(t," ")) end
for _,pair in ipairs({{"civic_skin",83560679895517},{"m3_skin",125645714031705},{"challenger_skin",106666031554808},{"taxi",78637758534557}}) do
    local ok,m=pcall(function() return IS:LoadAsset(pair[2]) end)
    if not ok then log("LOAD FAIL",pair[1],m) continue end
    local counts={} local bones={} local parents={}
    for _,d in ipairs(m:GetDescendants()) do
        counts[d.ClassName]=(counts[d.ClassName] or 0)+1
        if d:IsA("Bone") then bones[#bones+1]=d.Name parents[d.Parent.Name.."/"..d.Parent.ClassName]=(parents[d.Parent.Name.."/"..d.Parent.ClassName] or 0)+1 end
    end
    local s="" for k,v in pairs(counts) do s=s..k.."="..v.." " end
    log(pair[1],s)
    log("  bones",#bones,bones[1],bones[2],bones[#bones])
    for k,v in pairs(parents) do log("  boneParent",k,v) end
    local first
    for _,d in ipairs(m:GetDescendants()) do
        if d:IsA("MeshPart") and d.Name:sub(1,1)=="S" then first=d break end
    end
    if first then
        log("  sample",first.Name,first.Size,first.MeshSize, "parent",first.Parent.Name, "children",#first:GetChildren())
        local ok2,hs=pcall(function() return first.HasSkinnedMesh end) log("  HasSkinnedMesh",ok2,hs)
        local ok3,em=pcall(function() return AS:CreateEditableMeshAsync(first.MeshContent) end)
        log("  editable",ok3,ok3 and #em:GetVertices() or em)
        if ok3 then
            local ok4,b=pcall(function() return em:GetBones() end) log("  emBones",ok4,ok4 and #b or b)
        end
    end
    local ref for _,d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") and d.Name:find("REF") then ref=d end end
    if ref then log("  REF",ref.Size,ref.CFrame) end
end
return "done"
