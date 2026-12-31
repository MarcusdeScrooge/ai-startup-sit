local I=game:GetService("InsertService") local ok,m=pcall(function() return I:LoadAsset(70451129199050) end) print(ok,m)
if ok then for _,o in ipairs(m:GetDescendants()) do if o:IsA("BasePart") then local x,y,z=o.CFrame:ToEulerAnglesXYZ() print(o.Name,o.ClassName,string.format("%.3f %.3f %.3f | rot %.2f %.2f %.2f | at %.2f %.2f %.2f",o.Size.X,o.Size.Y,o.Size.Z,x,y,z,o.Position.X,o.Position.Y,o.Position.Z)) end end end
return "ok"
-- 1798684730
