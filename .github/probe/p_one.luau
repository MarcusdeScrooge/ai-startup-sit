local S=game:GetService("SerializationService") local m=game:GetService("InsertService"):LoadAsset(127639260627432) local p for _,d in ipairs(m:GetDescendants()) do if d:IsA("MeshPart") and d.Name~="REF" then p=d break end end
print(p.Name,p.CollisionFidelity.Name) p.CollisionFidelity=Enum.CollisionFidelity.Box print(p.CollisionFidelity.Name) task.wait(1) print(p.CollisionFidelity.Name,p.FluidFidelity.Name)
local b=buffer.tostring(S:SerializeInstancesAsync({p})) for w in b:gmatch("[%w_]*Fidelity[%w_]*") do print("file",w) end local q=S:DeserializeInstancesAsync(buffer.fromstring(b))[1] print("back",q.CollisionFidelity.Name,#b)
local ok,n=pcall(function() return game:GetService("AssetService"):CreateMeshPartAsync(p.MeshContent,{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise}) end) print("made",ok,n) if ok then b=buffer.tostring(S:SerializeInstancesAsync({n})) print(n.CollisionFidelity.Name,#b) for w in b:gmatch("[%w_]*Fidelity[%w_]*") do print("file",w) end end
local r=RaycastParams.new() p.Parent=workspace p.Anchored=true p.CanQuery=true
return "ok"
-- 1798791177
