local Players=game:GetService("Players")
local ok,m=pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15) end)
print("rig",ok,m)
if ok then
  m.Parent=workspace m:PivotTo(CFrame.new(0,50,0)) m.PrimaryPart.Anchored=true
  local seen={} for _,d in ipairs(m:GetDescendants()) do if d:IsA("Motor6D") or d:IsA("Constraint") or d:IsA("AnimationConstraint") then seen[#seen+1]=d.Parent.Name.."/"..d.Name..":"..d.ClassName end end
  print("joints",table.concat(seen," "))
  local h=m:FindFirstChildOfClass("Humanoid") print("hip",h.HipHeight,"walk",h.WalkSpeed,"rootsize",m.PrimaryPart.Size)
  for _,n in ipairs({"LeftUpperLeg","LeftLowerLeg","LeftFoot","LowerTorso","UpperTorso","Head","RightUpperArm","RightLowerArm","RightHand"}) do local p=m:FindFirstChild(n) print("part",n,p.Size,m.PrimaryPart.CFrame:ToObjectSpace(p.CFrame)) end
  local arm=m.RightUpperArm local j=arm:FindFirstChild("RightShoulder")
  local before=m.RightHand.Position
  local o,e=pcall(function() j.C0=j.C0*CFrame.Angles(1.5,0,0) end) task.wait(.2)
  print("C0 write",o,e,"hand moved",(m.RightHand.Position-before).Magnitude)
  if j:IsA("AnimationConstraint") then local b2=m.RightHand.Position local o2,e2=pcall(function() j.Attachment0.CFrame*=CFrame.Angles(1.5,0,0) end) task.wait(.2) print("Attachment0 write",o2,e2,"hand moved",(m.RightHand.Position-b2).Magnitude) end
end
local f=Instance.new("Frame") local s=Instance.new("UIStroke") s.Thickness=900 s.Parent=f print("stroke",s.Thickness) local g=Instance.new("UIGradient") g.Parent=s print("grad on stroke",g.Parent)
for _,n in ipairs({"Montserrat","MontserratBold","MontserratBlack","GothamBlack","BuilderSansBold"}) do print("font",n,pcall(function() return Enum.Font[n] end)) end
print("haptic",pcall(function() return Instance.new("HapticEffect") end))
-- sounds
local AS=game:GetService("AssetService")
local function search(q,lo,hi)
  local ok,e=pcall(function()
    local a=Instance.new("AudioSearchParams") a.SearchKeyword=q pcall(function() a.AudioSubType=Enum.AudioSubType.SoundEffect end) if lo then a.MinDuration=lo end if hi then a.MaxDuration=hi end
    local n=0 for _,t in ipairs(AS:SearchAudioAsync(a):GetCurrentPage()) do n+=1 if n<=9 then print("AUDIO",q,"|",t.Id,"|",t.Title,"|",t.Artist,"|",t.Duration) end end
    print("found",q,n)
  end) if not ok then print("search failed",q,e) end task.wait(.8)
end
for _,q in ipairs({"pistol reload","rifle reload","shotgun shell load","magazine insert gun","gun dry fire click","gun cock","shell casing drop","cash register","money bag","alarm bell shop","bullet whiz by"}) do search(q,0,6) end
return "ok"
