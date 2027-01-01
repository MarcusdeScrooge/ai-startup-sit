local S=game:GetService("SerializationService") local E=game:GetService("EncodingService") local l={}
for _,id in ipairs({127639260627432,107148921106459}) do local m=game:GetService("InsertService"):LoadAsset(id) local k=0 for _,d in ipairs(m:GetDescendants()) do if d:IsA("MeshPart") and d.Name~="REF" and k<3 then k+=1 for _,f in ipairs({"Box","Hull"}) do local n=game:GetService("AssetService"):CreateMeshPartAsync(d.MeshContent,{CollisionFidelity=Enum.CollisionFidelity[f],RenderFidelity=Enum.RenderFidelity.Precise}) n.Name=f..k l[#l+1]=n end end end end
return "BAKE0:"..buffer.len(S:SerializeInstancesAsync(l))..":"..buffer.tostring(E:Base64Encode(E:CompressBuffer(S:SerializeInstancesAsync(l),Enum.CompressionAlgorithm.Zstd,5)))
-- 1798791595
