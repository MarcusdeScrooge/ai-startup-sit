local T=workspace.Terrain
local V,C=Vector3.new,CFrame.new
local RS=game:GetService("RunService")
print("running",RS:IsRunning(),RS:IsServer(),RS:IsClient(),RS:IsStudio(),"signal",workspace.SignalBehavior)
T:FillBlock(C(1000,392,1000),V(48,16,48),Enum.Material.Water) T:FillBlock(C(1100,392,1000),V(48,16,48),Enum.Material.Grass)
local rp=RaycastParams.new() rp.IgnoreWater=false
local function ray(x) local h=workspace:Raycast(V(x,430,1000),V(0,-60,0),rp) print("ray",x,h and h.Position,h and h.Material) end
ray(1000) ray(1100) task.wait(1) ray(1000) ray(1100)
print("Run",pcall(function() RS:Run() end)) task.wait(.5)
print("running",RS:IsRunning())
ray(1000) ray(1100)
local floor=Instance.new("Part") floor.Anchored=true floor.Size=V(80,1,80) floor.Position=V(1000,383,1000) floor.Parent=workspace
local ball=Instance.new("Part") ball.Size=V(2,2,2) ball.Position=V(1000,410,1000) ball.Parent=workspace
print("step",pcall(function() workspace:StepPhysics(1/60,{ball}) end))
for i=1,6 do task.wait(.25) print("ball",ball.Position.Y,ball.AssemblyLinearVelocity.Y) end
print("gravity",workspace.Gravity,"sleep",ball:IsGrounded())
local ok,m=pcall(function() return game:GetService("Players"):CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15) end)
m.Parent=workspace m:PivotTo(C(1000,398,1000)) local h=m:FindFirstChildOfClass("Humanoid")
for i=1,5 do for k=1,15 do pcall(function() workspace:StepPhysics(1/60) end) end task.wait(.1) print("hum",m.HumanoidRootPart.Position.Y,h:GetState().Name) end
print("cell occupancy api",pcall(function() return T:ReadVoxelChannels(Region3.new(V(996,392,996),V(1000,400,1000)),4,{"LiquidOccupancy","SolidOccupancy","SolidMaterial"}) end))
print("PPS",game:GetService("ProximityPromptService").Enabled, pcall(function() return game:GetService("ProximityPromptService").MaxPromptsVisible end))
return "ok"
