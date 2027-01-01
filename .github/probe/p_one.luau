local IS=game:GetService("InsertService") local S=game:GetService("SerializationService") local St=game:GetService("Stats")
local function mem() local o={} for _,k in ipairs({"PhysicsParts","PhysicsCollision","GraphicsMeshParts","Instances","LuaHeap"}) do local ok,v=pcall(function() return St:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[k]) end) o[#o+1]=k.."="..(ok and string.format("%.1f",v) or "-") end return table.concat(o," ") end
local ids={{"veh",81154922094320},{"room",72559463073426},{"cab",127639260627432},{"house",107148921106459},{"t3",80386696130697}}
print("start",mem())
for _,q in ipairs(ids) do local ok,m=pcall(function() return IS:LoadAsset(q[2]) end)
 if ok then local n=0 for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then n+=1 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false end end
  task.wait(.5) local a=mem() local l={} local t=os.clock() for i=1,20 do local c=m:Clone() c.Parent=workspace l[#l+1]=c end local t1=os.clock()-t task.wait(.5) print(q[1],n,#m:GetDescendants(),"default: before",a,"after",mem(),string.format("insert %.1f ms",t1*1000),"bytes",buffer.len(S:SerializeInstancesAsync({m})))
  for _,c in ipairs(l) do c:Destroy() end task.wait(.3)
  for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") then p.CollisionFidelity=Enum.CollisionFidelity.Box end end l={}
  a=mem() t=os.clock() for i=1,20 do local c=m:Clone() c.Parent=workspace l[#l+1]=c end t1=os.clock()-t task.wait(.5) print(q[1],"box: before",a,"after",mem(),string.format("insert %.1f ms",t1*1000),"bytes",buffer.len(S:SerializeInstancesAsync({m}))) for _,c in ipairs(l) do c:Destroy() end
 else print(q[1],m) end end
return "ok"
-- 1798789783
