local AES=game:GetService("AvatarEditorService") local AS=game:GetService("AssetService")
for _,b in ipairs({321,337,238,239,761,276}) do local ok,d=pcall(AS.GetBundleDetailsAsync,AS,b) local t={} if ok then for _,i in ipairs(d.Items) do t[#t+1]=i.Type..":"..i.Id..":"..i.Name end end print("B",b,ok and d.Name or d,table.concat(t," | ")) end
local seen={}
for _,q in ipairs({"head","standard","classic","man","woman","casual","default","normal","male","female","face"}) do
 local p=CatalogSearchParams.new() p.CreatorName="Roblox" p.SearchKeyword=q p.BundleTypes={Enum.BundleType.DynamicHead} p.IncludeOffSale=true
 local ok,r=pcall(function() return AES:SearchCatalogAsync(p):GetCurrentPage() end) if ok then for _,x in ipairs(r) do seen[x.Id]=x.Name end else print(q,r) end task.wait(1)
end
local l={} for i,n in pairs(seen) do l[#l+1]=i..":"..n end table.sort(l) print("HEADS "..#l) for i=1,#l,16 do print(table.concat(l," | ",i,math.min(#l,i+15))) end
seen={}
for _,q in ipairs({"rthro","default","dylan","denny","lindsey","oakley","cindy","claire","roblox boy","roblox girl","linlin","kenneth","john","superstar","knight","rogue","casual","urban","street","cool","punk","biker","soldier","captain","sheriff","king","queen","sailor"}) do
 local p=CatalogSearchParams.new() p.CreatorName="Roblox" p.SearchKeyword=q p.BundleTypes={Enum.BundleType.BodyParts} p.IncludeOffSale=true
 local ok,r=pcall(function() return AES:SearchCatalogAsync(p):GetCurrentPage() end) if ok then for _,x in ipairs(r) do seen[x.Id]=x.Name end end task.wait(1)
end
l={} for i,n in pairs(seen) do l[#l+1]=i..":"..n end table.sort(l) print("BODIES "..#l) for i=1,#l,16 do print(table.concat(l," | ",i,math.min(#l,i+15))) end
return "done"
-- 1798669290
