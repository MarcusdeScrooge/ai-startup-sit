local P=game:GetService("Players")
local function try(tag,set)
 local d=Instance.new("HumanoidDescription") for k,v in pairs(set) do d[k]=v end
 local ok,m=pcall(P.CreateHumanoidModelFromDescriptionAsync,P,d,Enum.HumanoidRigType.R15) if not ok then print(tag,"ERR",m) return end
 m.Parent=workspace task.wait(.2)
 for _,n in ipairs({"Head","UpperTorso"}) do local p=m[n] local t={} for _,a in ipairs(p:GetChildren()) do if a:IsA("Attachment") then t[#t+1]=string.format("%s %.2f %.2f %.2f",a.Name,a.Position.X,a.Position.Y,a.Position.Z) end end print(tag,n,tostring(p.Size),table.concat(t," | ")) end
 for _,a in ipairs(m:GetChildren()) do if a:IsA("Accessory") then local h=a:FindFirstChild("Handle") local w=h:FindFirstChildWhichIsA("Weld",true) or h:FindFirstChild("AccessoryWeld") local c=m.Head.CFrame:ToObjectSpace(h.CFrame) print(tag,a.Name,h.ClassName,tostring(h.Size),string.format("%.2f %.2f %.2f",c.X,c.Y,c.Z)) end end
 local j={} for _,x in ipairs(m:GetDescendants()) do if x:IsA("Motor6D") or x:IsA("AnimationConstraint") then j[x.ClassName]=(j[x.ClassName] or 0)+1 end end for k,v in pairs(j) do print(k,v) end
 m:Destroy()
end
local man={Head=71693744825093,Torso=86500008,LeftArm=86500054,RightArm=86500036,LeftLeg=86500064,RightLeg=86500078,BodyTypeScale=.65}
local w={Head=15093243863,Torso=86499666,LeftArm=86499716,RightArm=86499698,LeftLeg=86499753,RightLeg=86499793,BodyTypeScale=.65}
for _,h in ipairs({"65941340","29781229","880450257","2490665888","62692030","12795989885","2830383855"}) do local q=table.clone(man) q.HairAccessory=h try("M"..h,q) end
for _,h in ipairs({"2492675286","62724852","3814481268","319642720"}) do local q=table.clone(w) q.HairAccessory=h try("W"..h,q) end
try("default",{BodyTypeScale=.3})
return "done"
-- 1798670209
