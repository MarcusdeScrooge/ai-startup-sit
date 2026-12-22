local T=workspace.Terrain
local t0=os.clock()
print("props",T.WaterColor,T.WaterTransparency,T.WaterWaveSize,T.WaterWaveSpeed,T.WaterReflectance,T.Decoration)
local V,C=Vector3.new,CFrame.new
local rp=RaycastParams.new() rp.IgnoreWater=false rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={T}
local function surf(x,z,from) local h=workspace:Raycast(V(x,from,z),V(0,-40,0),rp) return h and string.format("%.2f %s",h.Position.Y,h.Material.Name) or "none" end
-- 1: FillBlock with tops at different fractions
for i,f in ipairs({0,.5,1,1.5,2,2.5,3,3.5,4}) do
  local x=20000+i*60 local top=400+f local bot=392
  T:FillBlock(C(x,(top+bot)/2,20000),V(24,top-bot,24),Enum.Material.Water)
  local m,o=T:ReadVoxels(Region3.new(V(x-4,392,19996),V(x,408,20000)),4)
  local s={} for y=1,o.Size.Y do s[#s+1]=string.format("%s %.2f",m[1][y][1].Name,o[1][y][1]) end
  print("FillBlock top +"..f,"ray",surf(x,20000,420),"voxels",table.concat(s," | "))
end
-- 2: WriteVoxels with given occupancy in the top voxel
for i,f in ipairs({.1,.2,.25,.3,.4,.5,.6,.7,.75,.8,.9,1}) do
  local x=20000+i*60 local z=20200
  local mat,occ={},{}
  for a=1,6 do mat[a],occ[a]={},{} for y=1,3 do mat[a][y],occ[a][y]={},{} for c=1,6 do mat[a][y][c]=Enum.Material.Water occ[a][y][c]=y<3 and 1 or f end end end
  T:WriteVoxels(Region3.new(V(x-12,392,z-12),V(x+12,404,z+12)),4,mat,occ)
  print("Write top occ",f,"ray",surf(x,z,420))
end
-- edge of the fill: how far does the surface reach
for i=0,8 do local x=20060+8+i -- block 1 centre 20060 half 12 -> edge 20072
  print("edge x+",x-20060,surf(x,20000,420)) end
-- 3: physics
local ok,m=pcall(function() return game:GetService("Players"):CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15) end)
print("rig",ok,m)
T:FillBlock(C(21000,392,21000),V(48,16,48),Enum.Material.Water)
local floor=Instance.new("Part") floor.Anchored=true floor.Size=V(80,1,80) floor.Position=V(21000,383,21000) floor.Parent=workspace
if ok then
  m.Parent=workspace m:PivotTo(C(21000,406,21000))
  local h=m:FindFirstChildOfClass("Humanoid") local r=m.HumanoidRootPart
  for i=1,24 do task.wait(.25) if i==14 then h:Move(V(1,0,0)) end if i%2==0 then print(string.format("t %.1f y %.2f x %.2f state %s vel %.1f",i*.25,r.Position.Y,r.Position.X-21000,h:GetState().Name,r.AssemblyLinearVelocity.Y)) end end
  print("hip",h.HipHeight,"size",r.Size)
end
-- 4: river sized fill
local a=os.clock() local mem=gcinfo()
local okf,e=pcall(function() T:FillBlock(C(30000,-12,0),V(1720,12,6090),Enum.Material.Water) end) print("river in one",okf,e,os.clock()-a)
a=os.clock() for i=0,11 do T:FillBlock(C(35000,-12,-3000+i*512),V(1720,12,512),Enum.Material.Water) end print("river in 12",os.clock()-a,surf(35000,0,20))
print("cells",T:CountCells())
-- 5 path2d
local s=Instance.new("ScreenGui") local okp,p=pcall(Instance.new,"Path2D") print("path2d",okp,p)
if okp then print(pcall(function() p:SetControlPoints({Path2DControlPoint.new(UDim2.fromOffset(0,0)),Path2DControlPoint.new(UDim2.fromOffset(10,10))}) p.Thickness=3 p.Closed=true end)) end
print("total",os.clock()-t0)
return "ok"
