
-- R174: makes the models of the game ready for the shelf of the place file. Runs in the engine (tools/shelf/bake.sh), returns one packed model file.
local store=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex") local req=requirer(REAL)
-- What a running game may not write (it may only be written while the file is made): R48 wanted the cars of the players, the cabins and the guns in full
-- detail at any distance, and in the live game it never came true. Locked marks things nobody runs into: tools/shelf/pack.py gives them a box instead of a collision shape.
local function bake(model,name,cabin)
    local full=name:match("_v3$") or name:match("^cab_") or name:match("^gun_") or name:match("^jet_") or name=="r65_sirocco_engine_v1"
    local solid=not cabin and (name:match("_v3$") or name:match("_t3$") or name:match("^r6[89]_") or name:match("^r7%d_") or name=="r126_street")
    for _,d in ipairs(model:GetDescendants()) do if d:IsA("MeshPart") then if full then d.RenderFidelity=Enum.RenderFidelity.Precise end d.Locked=not solid end end
    return model
end
local Stock=req(store:WaitForChild("Stock")) local cars,cabins=Stock.lists(store,true,true)
local job,seen={},{} for _,a in ipairs(cars) do if a[2]~=0 and not seen[a[1]] then seen[a[1]]=true job[#job+1]={a,false} end end for _,a in ipairs(cabins) do if a[2]~=0 and not seen[a[1]] then seen[a[1]]=true job[#job+1]={a,true} end end
local mine={} for i,j in ipairs(job) do if (i-1)%N==K then mine[#mine+1]=j end end
local out,at,open={},0,0
for _=1,8 do open+=1 task.spawn(function() while at<#mine do at+=1 local j=mine[at] local a=j[1] local res,why=Stock.load(a[2]) if res then out[#out+1]=bake((j[2] and Stock.cabin or Stock.car)(res,a[1],a[2]),a[1],j[2]) else print("MISSING",a[1],a[2],why) end end open-=1 end) end
while open>0 do task.wait() end table.sort(out,function(a,b) return a.Name<b.Name end)
local parts,all=0,0 for _,m in ipairs(out) do for _,d in ipairs(m:GetDescendants()) do all+=1 if d:IsA("MeshPart") then parts+=1 end end end
local raw=REAL:GetService("SerializationService"):SerializeInstancesAsync(out) local E=REAL:GetService("EncodingService")
local z=E:CompressBuffer(raw,Enum.CompressionAlgorithm.Zstd,19) local b=buffer.tostring(E:Base64Encode(z))
print("BAKED",K,N,"models",#out,"of",#mine,"all",#job,"instances",all,"meshes",parts,"raw",buffer.len(raw),"packed",buffer.len(z))
return "BAKE"..K..":"..buffer.len(raw)..":"..b
