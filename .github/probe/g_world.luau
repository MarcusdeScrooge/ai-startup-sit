-- World check (R47): load the city kit like the server does, measure the scene the clients get, and time it
local RS=game:GetService("ReplicatedStorage")
local root=RS:WaitForChild("Apex")
local function stats(where)
  local parts,mesh,unanchored,collide,lights,emit,surface=0,0,0,0,0,0,0
  for _,d in ipairs(where:GetDescendants()) do
    if d:IsA("BasePart") then parts+=1 if d:IsA("MeshPart") then mesh+=1 end if not d.Anchored then unanchored+=1 end if d.CanCollide then collide+=1 end
    elseif d:IsA("Light") then lights+=1 elseif d:IsA("ParticleEmitter") then emit+=1 elseif d:IsA("SurfaceGui") then surface+=1 end
  end
  return string.format("parts %d (mesh %d, unanchored %d, colliding %d) lights %d emitters %d surfaceguis %d",parts,mesh,unanchored,collide,lights,emit,surface)
end
print("workspace before:",stats(workspace))
local t=os.clock()
local ok,err=pcall(function() require(root:WaitForChild("Midtown")).loadCityKit() end)
print("loadCityKit",ok,err,string.format("%.1fs",os.clock()-t))
task.wait(3)
print("workspace after:",stats(workspace))
for _,c in ipairs(workspace:GetChildren()) do
  local n=#c:GetDescendants()
  if n>500 then print("  big",c.Name,c.ClassName,n,stats(c)) end
end
local R=require(root:WaitForChild("Region"))
local ok2,res=pcall(function()
  local e,_,t2=R.near(0,0) return e and string.format("road near origin ok (t=%.2f)",t2 or -1) or "no road near origin"
end)
print("Region",ok2,res)
return "ok"
