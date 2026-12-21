-- R48 "soapy models": how the live car kits come out of import. RenderFidelity, whether a script may change it,
-- texture ids, mesh sizes and DoubleSided, for a player car and a traffic car.
local IS=game:GetService("InsertService")
for _,pair in ipairs({{"e46_v3",94323425542160},{"challenger_v3",130524535217089},{"taxi_t3",129003639980528}}) do
  local ok,model=pcall(function() return IS:LoadAsset(pair[2]) end)
  if not ok then print(pair[1],"load failed",model) continue end
  local fid,dbl,tex,count,setok,seterr={},0,{},0,nil,nil
  for _,d in ipairs(model:GetDescendants()) do
    if d:IsA("MeshPart") then
      count+=1
      local f=tostring(d.RenderFidelity) fid[f]=(fid[f] or 0)+1
      if d.DoubleSided then dbl+=1 end
      tex[d.TextureID]=(tex[d.TextureID] or 0)+1
      if setok==nil then setok,seterr=pcall(function() d.RenderFidelity=Enum.RenderFidelity.Precise end) seterr=tostring(seterr).." readback="..tostring(d.RenderFidelity) end
    end
  end
  local f={} for k,v in pairs(fid) do f[#f+1]=k:gsub("Enum.RenderFidelity.","").."="..v end
  local t=0 for _ in pairs(tex) do t+=1 end
  print(pair[1],"meshparts",count,"fidelity",table.concat(f," "),"doubleSided",dbl,"textures",t,"set Precise:",setok,seterr)
  model:Destroy()
end
-- Can a script make a Precise copy of an imported mesh? (AssetService:CreateMeshPartAsync with options)
local AS=game:GetService("AssetService")
local ok,model=pcall(function() return IS:LoadAsset(94323425542160) end)
if ok then
  local src
  for _,d in ipairs(model:GetDescendants()) do if d:IsA("MeshPart") and d.MeshId~="" then src=d break end end
  if src then
    local t=os.clock()
    local ok2,mp=pcall(function()
      return AS:CreateMeshPartAsync(Content.fromUri(src.MeshId),{RenderFidelity=Enum.RenderFidelity.Precise,CollisionFidelity=Enum.CollisionFidelity.Box})
    end)
    print("CreateMeshPartAsync",ok2,ok2 and tostring(mp.RenderFidelity) or mp,string.format("%.2fs",os.clock()-t),src.Name,tostring(src.RenderFidelity))
    if ok2 then
      local ok3,e3=pcall(function() mp:ApplyMesh(src) end)
      print("ApplyMesh",ok3,e3)
      local ok4,e4=pcall(function() src:ApplyMesh(mp) end)
      print("src:ApplyMesh(precise)",ok4,e4,tostring(src.RenderFidelity))
    end
  end
  model:Destroy()
end
return "ok"
