local Players=game:GetService("Players")
local base=Instance.new("Part") base.Anchored=true base.Size=Vector3.new(200,1,200) base.Position=Vector3.new(0,99.5,0) base.Parent=workspace
local p=Instance.new("Part") p.Position=Vector3.new(20,130,0) p.Parent=workspace
local t0=os.clock() for i=1,10 do task.wait(.1) end print("physics: part fell",130-p.Position.Y,"in",os.clock()-t0)
local m=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)
m:PivotTo(CFrame.new(0,103.2,0)) m.Parent=workspace task.wait(1)
print("stands at",m.PrimaryPart.Position.Y,"foot",m.LeftFoot.Position.Y)
local function rel(n) return m.PrimaryPart.CFrame:PointToObjectSpace(m[n].Position) end
local names={} for _,d in ipairs(m:GetDescendants()) do if d:IsA("AnimationConstraint") or d:IsA("Motor6D") then names[#names+1]=d.Parent.Name.."/"..d.Name..":"..d.ClassName:sub(1,6) end end
print("joints a",table.concat(names," ",1,7)) print("joints b",table.concat(names," ",8,#names))
for _,anch in ipairs({false,true}) do
  m.PrimaryPart.Anchored=anch task.wait(.1)
  local j=m.RightUpperArm:FindFirstChild("RightShoulder")
  local r0=j.Attachment0.CFrame
  local a=rel("RightHand") j.Attachment0.CFrame=r0*CFrame.Angles(1.4,0,0) task.wait(.25) local b=rel("RightHand") print("anchored",anch,"Attachment0 turn: hand",a,"->",b) j.Attachment0.CFrame=r0 task.wait(.2)
  print("back",rel("RightHand"))
  pcall(function() j.Transform=CFrame.Angles(1.4,0,0) end) task.wait(.2) print("Transform:",rel("RightHand")) j.Transform=CFrame.new() task.wait(.1)
end
m.PrimaryPart.Anchored=false
print("AC props",m.RightUpperArm.RightShoulder.IsKinematic,m.RightUpperArm.RightShoulder.MaxForce)
-- crouch
local h=m.Humanoid h.HipHeight-=1 
local set={LeftUpperLeg={"LeftHip",.95},RightUpperLeg={"RightHip",.95},LeftLowerLeg={"LeftKnee",-1.5},RightLowerLeg={"RightKnee",-1.5},LeftFoot={"LeftAnkle",.55},RightFoot={"RightAnkle",.55}}
for part,s in pairs(set) do local q=m[part]:FindFirstChild(s[1]) if q then q.Attachment0.CFrame*=CFrame.Angles(s[2],0,0) else print("no",s[1]) end end
task.wait(1) print("crouched: root y",m.PrimaryPart.Position.Y-100,"foot y",m.LeftFoot.Position.Y-100,"knee",m.LeftLowerLeg.Position.Y-100)
-- IK on the server
local goal=Instance.new("Attachment") goal.Position=Vector3.new(.7,.9,-1.8) goal.Parent=m.PrimaryPart
local anim=h:FindFirstChildOfClass("Animator") or Instance.new("Animator",h)
local ik=Instance.new("IKControl") ik.Type=Enum.IKControlType.Position ik.ChainRoot=m.RightUpperArm ik.EndEffector=m.RightHand ik.Target=goal ik.Weight=1 ik.SmoothTime=0 ik.Parent=h
task.wait(.6) print("IK hand",rel("RightHand"),"goal",goal.Position,"valid",ik:GetNodeCount())
-- runtime animation clip
local ok,e=pcall(function() local ks=Instance.new("KeyframeSequence") local k=Instance.new("Keyframe") k.Parent=ks return game:GetService("KeyframeSequenceProvider"):RegisterKeyframeSequence(ks) end) print("register clip",ok,e)
local AS=game:GetService("AssetService")
local function search(q,lo,hi)
  local ok,e=pcall(function()
    local a=Instance.new("AudioSearchParams") a.SearchKeyword=q pcall(function() a.AudioSubType=Enum.AudioSubType.SoundEffect end) if lo then a.MinDuration=lo end if hi then a.MaxDuration=hi end
    local n=0 for _,t in ipairs(AS:SearchAudioAsync(a):GetCurrentPage()) do if t.Artist=="Pro Sound Effects" or t.Artist=="Roblox" then n+=1 if n<=8 then print("AUDIO",q,"|",t.Id,"|",t.Title,"|",t.Duration) end end end
  end) if not ok then print("search failed",q,e) end task.wait(.8)
end
for _,q in ipairs({"Ammo Magazine SFX","Gun Bolt SFX","Shotgun Pump SFX","Rifle Bolt Action SFX","Gun Handling SFX","Pistol Slide SFX","Bullet Flyby SFX","Burglar Alarm SFX","Alarm Bell SFX","Cash Register SFX","Gun Trigger Click SFX","Punch Impact SFX","Coins SFX","Heartbeat SFX","Bullet Impact Body SFX"}) do search(q,0,8) end
return "ok"
