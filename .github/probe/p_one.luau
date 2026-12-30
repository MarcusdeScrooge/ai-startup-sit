local P=game:GetService("Players")
for _,b in ipairs({"12795989885","1492205990","2490665888,12795989885"}) do
local d=Instance.new("HumanoidDescription") d.Head=71693744825093 d.HairAccessory=b
local m=P:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15) m.Parent=workspace task.wait(.2)
for _,a in ipairs(m:GetChildren()) do if a:IsA("Accessory") then local t={} for _,c in ipairs(a.Handle:GetChildren()) do t[#t+1]=c.ClassName..":"..c.Name end local c=m.Head.CFrame:ToObjectSpace(a.Handle.CFrame) print(b,a.Name,a.AccessoryType.Name,tostring(a.Handle.Size),tostring(c.Position),table.concat(t," ")) end end
end
-- light beards of the face list
for _,b in ipairs({"158066137","8666805867","3711336972"}) do local d=Instance.new("HumanoidDescription") d.Head=71693744825093 d.FaceAccessory=b local m=P:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15) m.Parent=workspace task.wait(.2)
for _,a in ipairs(m:GetChildren()) do if a:IsA("Accessory") then local t={} for _,c in ipairs(a.Handle:GetChildren()) do t[#t+1]=c.ClassName..":"..c.Name end local c=m.Head.CFrame:ToObjectSpace(a.Handle.CFrame) print(b,a.Name,a.AccessoryType.Name,tostring(a.Handle.Size),tostring(c.Position),table.concat(t," ")) end end end
return 1
-- 1798671147
