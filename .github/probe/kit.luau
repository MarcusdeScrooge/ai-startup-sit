local m=game:GetService("InsertService"):LoadAsset(136420176257518)
local n=0
for _,d in ipairs(m:GetDescendants()) do n+=1
 if d:IsA("BasePart") and (d.Name=="REF" or n%9==0) then print(d.Name,d.ClassName,"size",d.Size,"cf",d.CFrame,"parent",d.Parent.Name) elseif not d:IsA("BasePart") and n<40 then print("  ",d.ClassName,d.Name) end end
print("total",n)
return "ok"
