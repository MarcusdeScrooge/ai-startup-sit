local RS=game:GetService("ReplicatedStorage")
task.wait(3)
local n={} for _,p in ipairs(workspace:GetDescendants()) do if p:IsA("BasePart") and p:GetAttribute("Car") then n[#n+1]=string.format("%d@%.1f,%.1f",p:GetAttribute("Car"),p.Position.X+9400,p.Position.Z) end end
print("cars",#n,table.concat(n," "))
local m for _,d in ipairs(game:GetDescendants()) do if d:IsA("ModuleScript") and d.Name=="Yard" then print(d:GetFullName(),#d.Source,d.Source:find("Yard.step",1,true)) end if d:IsA("ModuleScript") and d.Name=="Motors" then print(d:GetFullName(),#d.Source,d.Source:find("WINSLOW",1,true)) end end
-- 1798694384
