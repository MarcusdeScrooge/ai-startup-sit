local P=game:GetService("Players") local AS=game:GetService("AssetService")
for _,b in ipairs({321,337,238,239,126}) do
 local ok,info=pcall(AS.GetBundleDetailsAsync,AS,b)
 local outfit for _,i in ipairs(info.Items) do if i.Type=="UserOutfit" then outfit=outfit or i.Id end end
 local ok,d=pcall(P.GetHumanoidDescriptionFromOutfitIdAsync,P,outfit) print(b,outfit,ok,not ok and d)
 if ok then
  for _,k in ipairs({"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg","HairAccessory","Shirt","Pants","Face","HeightScale","WidthScale","BodyTypeScale","ProportionScale","HeadScale","DepthScale","WaistAccessory","NeckAccessory","IdleAnimation","MoodAnimation"}) do io=(io or "")..k.."="..tostring(d[k]).." " end print(io) io=""
  local ok,m=pcall(P.CreateHumanoidModelFromDescriptionAsync,P,d,Enum.HumanoidRigType.R15) print("model",ok,not ok and m)
  if ok then local n=0
   for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") then n+=1
    local e="" if n<=3 then local a,x=pcall(function() return AS:CreateEditableMeshAsync(p.MeshContent) end) e=a and ("EDITABLE v"..#x:GetVertices().." f"..#x:GetFaces()) or tostring(x):sub(1,120) end
    print(p.Name,p.MeshId,p.TextureID,tostring(p.Size),e,p:FindFirstChildOfClass("SurfaceAppearance") and "SA" or "") end end
   for _,c in ipairs(m:GetChildren()) do if c:IsA("Shirt") or c:IsA("Pants") then print(c.ClassName) end end
   local h=m:FindFirstChildOfClass("Humanoid") print("hip",h.HipHeight) m:Destroy()
  end end
end
return "done"
-- 1798669495
