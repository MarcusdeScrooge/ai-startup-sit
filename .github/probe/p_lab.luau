local T=workspace.Terrain
local V,C=Vector3.new,CFrame.new
local rp=RaycastParams.new() rp.IgnoreWater=false
local W=Enum.Material.Water local AIR=Enum.Material.Air
-- layers: list from bottom of {y0, occ(inside), occ(ring1), occ(ring2)}
local function pour(cx,cz,nx,nz,layers)
  local pad=3
  local lo,hi=V(cx-(nx/2+pad)*4,layers[1][1],cz-(nz/2+pad)*4),V(cx+(nx/2+pad)*4,layers[#layers][1]+4,cz+(nz/2+pad)*4)
  local mat,occ={},{}
  for a=1,nx+2*pad do mat[a],occ[a]={},{} for y=1,#layers do mat[a][y],occ[a][y]={},{} for c=1,nz+2*pad do
    local ox=math.max(pad+1-a,a-(nx+pad),0) local oz=math.max(pad+1-c,c-(nz+pad),0) local d=math.max(ox,oz)
    local o=d==0 and layers[y][2] or d==1 and layers[y][3] or d==2 and layers[y][4] or 0
    mat[a][y][c]=o>0 and W or AIR occ[a][y][c]=o end end end
  T:WriteVoxels(Region3.new(lo,hi),4,mat,occ)
end
local cases={
 {"A full ring both",{{392,1,1,0},{396,.9,.9,0}}},
 {"B ring top only",{{392,1,0,0},{396,.9,.9,0}}},
 {"C ring .5",{{392,1,.5,0},{396,.9,.9,0}}},
 {"D ring low .3 / top .9",{{392,1,.3,0},{396,.9,.9,0}}},
 {"E no ring",{{392,1,0,0},{396,.9,0,0}}},
 {"F single .35 ring",{{396,.35,.35,0}}},
 {"G single .35 no ring",{{396,.35,0,0}}},
 {"H single 1 ring",{{396,1,1,0}}},
 {"I two .25 ring",{{392,1,1,0},{396,.25,.25,0}}},
 {"J two .25 ring top only",{{392,1,0,0},{396,.25,.25,0}}},
}
for i,c in ipairs(cases) do pour(1000+i*200,1000,4,4,c[2]) end
task.wait(1.5)
local function n(v) return v and string.format("%.2f",v) or "-" end
for i,c in ipairs(cases) do
  local cx=1000+i*200 local wall=cx+8
  local s={} for d=-6,8,1 do local h=workspace:Raycast(V(wall+d,410,1000.5),V(0,-30,0),rp) s[#s+1]=(d==0 and "|" or "")..n(h and h.Position.Y) end
  local e={} for y=386,400,1 do local h=workspace:Raycast(V(wall+40,y+.1,1000.5),V(-60,0,0),rp) e[#e+1]=y..":"..(h and string.format("%.1f",h.Position.X-wall) or "-") end
  local b={} for _,d in ipairs({-8,-4,-2,0,2,4,6}) do local h=workspace:Raycast(V(wall+d,360,1000.5),V(0,38,0),rp) b[#b+1]=d..":"..n(h and h.Position.Y) end
  print(c[1]) print("  top from -6 to +8 of the wall:",table.concat(s," ")) print("  side reach by height:",table.concat(e," ")) print("  bottom:",table.concat(b," "))
end
return "ok"
