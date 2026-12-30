local P=game:GetService("Players")
local function try(tag,set)
 local d=Instance.new("HumanoidDescription") for k,v in pairs(set) do d[k]=v end
 local ok,m=pcall(P.CreateHumanoidModelFromDescriptionAsync,P,d,Enum.HumanoidRigType.R15)
 if not ok then print(tag,"ERR",m) return end
 m.Parent=workspace m:PivotTo(CFrame.new(0,50,0)) task.wait(.3)
 local r=m.HumanoidRootPart local h=m:FindFirstChildOfClass("Humanoid") local t={}
 for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p~=r then local q=r.CFrame:PointToObjectSpace(p.Position) t[#t+1]=string.format("%s[%.2f %.2f %.2f @%.2f %.2f %.2f]%s",(p.Name=="Handle" and p.Parent.Name or p.Name),p.Size.X,p.Size.Y,p.Size.Z,q.X,q.Y,q.Z,p:IsA("MeshPart") and (p.TextureID~="" and "T" or "") or p.ClassName) end end
 print(tag,"hip",h.HipHeight,"root",r.Size.Y) for i=1,#t,6 do print(table.concat(t," ",i,math.min(#t,i+5))) end
 local n=0 for _,j in ipairs(m:GetDescendants()) do if j:IsA("Motor6D") or j:IsA("AnimationConstraint") then n+=1 end end print("joints",n)
 m:Destroy()
end
local man={Head=71693744825093,Torso=86500008,LeftArm=86500054,RightArm=86500036,LeftLeg=86500064,RightLeg=86500078,HairAccessory="65941340"}
for _,bt in ipairs({0,.6,1}) do local q=table.clone(man) q.BodyTypeScale=bt q.ProportionScale=0 try("man"..bt,q) end
local q=table.clone(man) q.Head=0 q.BodyTypeScale=1 try("manhead0",q)
q={BodyTypeScale=1,Head=71693744825093,HairAccessory="2490665888"} try("block",q)
local w={Head=15093243863,Torso=86499666,LeftArm=86499716,RightArm=86499698,LeftLeg=86499753,RightLeg=86499793,HairAccessory="2492675286",HatAccessory="192565778"}
for _,bt in ipairs({0,1}) do local q=table.clone(w) q.BodyTypeScale=bt try("woman"..bt,q) end
try("clman",{Head=71693744825093,Torso=2490661289,LeftArm=2490651894,RightArm=2490659002,LeftLeg=2490653036,RightLeg=2490660219,BodyTypeScale=1,FaceAccessory="12795989885"})
for _,m in ipairs(game.ReplicatedStorage:GetChildren()) do print(m.Name) end
return "done"
-- 1798669798
