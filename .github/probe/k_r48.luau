-- R48 runtime check of the new code paths that a server session can run: street-lamp cones at night in the built
-- city, the pedestrian crowd on the new pavement tracks, the recorded crash mixer.
local RS=game:GetService("ReplicatedStorage")
local root=RS:WaitForChild("Apex")
local G=require(root.Geometry)
G.quality=3 G.auto=3 G.effects=true G.shake=true G.distance=2 G.density=3 G.range=3
local R=require(root.Region)
local folder=Instance.new("Model") folder.Name="ProbeCity" folder.Parent=workspace
local district
local ok,err=pcall(function() district=require(root.Midtown).build(G,R,folder,function() end) end)
print("build",ok,err)
G.lightsOn=true G.mode=8
for _,p in ipairs({{-640,1500},{170,700},{810,2600}}) do
  for i=1,3 do local ok2,e2=pcall(district,R.origin+p[1],p[2],i==1) if not ok2 then print("district error",e2) end task.wait() end
end
local beams,halos,lit=0,0,0
for _,d in ipairs(folder:GetDescendants()) do
  if d:IsA("Beam") and d.Enabled then beams+=1 elseif d:IsA("BillboardGui") and d.Enabled and d:FindFirstChildOfClass("ImageLabel") then halos+=1
  elseif d:IsA("PointLight") and d.Enabled then lit+=1 end
end
print("night: lit lamps",lit,"cones",beams,"halos",halos,"(v59)")
G.lightsOn=false
pcall(district,R.origin+810,2600,false)
local still=0 for _,d in ipairs(folder:GetDescendants()) do if d:IsA("Beam") and d.Enabled then still+=1 end end
print("day: cones still on",still)
local Peds=require(root.Peds)
local crowd
ok,err=pcall(function() crowd=Peds.crowd(G,R,folder) end)
print("crowd",ok,err)
if crowd then
  local v={x=R.origin-640,z=1500,y=0,speed=0,yaw=0}
  for i=1,6 do local ok3,e3=pcall(crowd,v,.4,false) if not ok3 then print("crowd tick error",e3) break end end
  print("crowd ticks done")
end
local Mix=require(root.Mix)
local mixer
ok,err=pcall(function() mixer=Mix.create(folder) end)
print("mixer",ok,err)
if mixer then
  for _,p in ipairs({.05,.4,.8,1.4}) do local ok4,e4=pcall(mixer.hit,mixer,p) if not ok4 then print("hit error",p,e4) end end
  local n=0 for _,d in ipairs(folder:GetDescendants()) do if d:IsA("Sound") and d.Name:find("^Impact") then n+=1 end end
  print("impact takes",n)
end
folder:Destroy()
return "ok"
