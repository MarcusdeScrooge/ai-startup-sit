local T=workspace.Terrain
local V,C=Vector3.new,CFrame.new
local rp=RaycastParams.new() rp.IgnoreWater=false
local function surf(x,z,from) local h=workspace:Raycast(V(x,from,z),V(0,-60,0),rp) return h and string.format("%.2f %s",h.Position.Y,h.Material.Name) or "none" end
for i,f in ipairs({0,.5,1,1.5,2,2.5,3,3.5,4}) do local x=2000+i*60 local top=400+f T:FillBlock(C(x,(top+392)/2,2000),V(24,top-392,24),Enum.Material.Water) end
for i,f in ipairs({.1,.2,.25,.3,.4,.5,.6,.7,.75,.8,.9,1}) do
  local x=2000+i*60 local z=2200 local mat,occ={},{}
  for a=1,6 do mat[a],occ[a]={},{} for y=1,3 do mat[a][y],occ[a][y]={},{} for c=1,6 do mat[a][y][c]=Enum.Material.Water occ[a][y][c]=y<3 and 1 or f end end end
  T:WriteVoxels(Region3.new(V(x-12,392,z-12),V(x+12,404,z+12)),4,mat,occ)
end
T:FillBlock(C(3000,396,2003),V(26,8,30),Enum.Material.Water)
task.wait(1.5)
for i,f in ipairs({0,.5,1,1.5,2,2.5,3,3.5,4}) do print("FillBlock top +"..f,surf(2000+i*60,2000,430),"off centre",surf(2000+i*60+3,2003,430)) end
for i,f in ipairs({.1,.2,.25,.3,.4,.5,.6,.7,.75,.8,.9,1}) do print("occ",f,surf(2000+i*60,2200,430)) end
for i=0,9 do print("edge x+",i+7,"full",surf(2060+7+i,2000,430),"half",surf(2300+7+i,2000,430)) end
-- a wall of glass and stone standing in the water; sideways ray
local h=workspace:Raycast(V(2060+30,396,2000),V(-40,0,0),rp) print("side",h and h.Position)
for x=2984,3016,4 do local m,o=T:ReadVoxels(Region3.new(V(x,392,2000),V(x+4,396,2004)),4) print("off grid x",x,m[1][1][1].Name,o[1][1][1]) end
return "ok"
