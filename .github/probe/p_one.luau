local ok,m=pcall(function() return game:GetService("InsertService"):LoadAsset(86576433161173) end) if not ok then print("fail",m) return "no" end
local ref for _,o in ipairs(m:GetDescendants()) do if o:IsA("BasePart") and o.Name:find("REF") then ref=o end end
for _,o in ipairs(m:GetDescendants()) do if o:IsA("BasePart") then local r=o.Position-ref.Position local k=.2/ref.Size.Y print(o.Name,"offset",math.round(r.X*k*100)/100,math.round(r.Y*k*100)/100,math.round(r.Z*k*100)/100,"look",tostring(o.CFrame.LookVector),"size",tostring(o.Size*k)) end end return "ok"
-- 1798666461
