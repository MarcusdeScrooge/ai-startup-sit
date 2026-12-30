local AES=game:GetService("AvatarEditorService")
local H=game:GetService("HttpService")
local out={}
for _,q in ipairs({"man","woman","city","suit","boss","gentleman","rthro","business","agent","detective"}) do
 for _,cat in ipairs({"Bundles"}) do
  local p=CatalogSearchParams.new() p.CreatorName="Roblox" p.SearchKeyword=q p.BundleTypes={Enum.BundleType.BodyParts} p.IncludeOffSale=true
  local ok,r=pcall(function() return AES:SearchCatalogAsync(p):GetCurrentPage() end)
  if ok then for _,i in ipairs(r) do out[i.Id]=i.Name.." $"..tostring(i.Price) end else print("ERR",q,r) end
  task.wait(1.2)
 end
end
local l={} for id,n in pairs(out) do l[#l+1]=id.."="..n end table.sort(l) print("BUNDLES "..#l) for i=1,#l,12 do print(table.concat(l," | ",i,math.min(#l,i+11))) end
for _,k in ipairs({"Hat","HairAccessory","FaceAccessory","NeckAccessory","ShoulderAccessory","FrontAccessory","JacketAccessory"}) do
 for _,q in ipairs(k=="Hat" and {"fedora","top hat","beanie","hat"} or k=="HairAccessory" and {"hair","slick","bald","beard"} or k=="FaceAccessory" and {"beard","shades","mustache","eyepatch","glasses"} or k=="JacketAccessory" and {"suit","coat","blazer","jacket"} or {"chain","tie","coat","scarf"}) do
  local p=CatalogSearchParams.new() p.CreatorName="Roblox" p.SearchKeyword=q p.AssetTypes={Enum.AvatarAssetType[k]} p.IncludeOffSale=true
  local ok,r=pcall(function() return AES:SearchCatalogAsync(p):GetCurrentPage() end)
  local t={} if ok then for i,x in ipairs(r) do if i<=16 then t[#t+1]=x.Id..":"..x.Name end end end
  print(k,q,ok and #r or tostring(r),table.concat(t," | ")) task.wait(1.2)
 end
end
return "done"
-- 1798669156
