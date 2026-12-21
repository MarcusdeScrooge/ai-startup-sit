local fs=require("@lune/fs") local luau=require("@lune/luau") local roblox=require("@lune/roblox")
local list={}
local function stub() local t={} t.Triggered={Connect=function() end} return t end
local I={new=function(c,p) if c=="ProximityPrompt" or c=="Seat" and false then return stub() end local o=roblox.Instance.new(c) list[#list+1]=o if p then o.Parent=p end return o end}
local ws=roblox.Instance.new("Folder")
local base={math=math,table=table,ipairs=ipairs,pairs=pairs,string=string,print=print,warn=print,pcall=pcall,setmetatable=setmetatable,type=type,typeof=typeof,tostring=tostring,tonumber=tonumber,next=next,select=select,assert=assert,error=error}
for k,v in pairs({"CFrame","Vector3","Vector2","Color3","UDim2","UDim","Enum","ColorSequence","NumberSequence","NumberRange","Font"}) do base[v]=roblox[v] end
local renv=table.clone(base)
local R=luau.load(fs.readFile("/home/claude/r41/Region.lua"),{debugName="Region",environment=renv})()
local e=table.clone(base) e.Instance=I e.workspace=ws e.R=R e.PRICES={} e.footRemote={} e.rootOf=function() end e.stars=function() return 0 end e.profile={} e.Economy={} e.up=nil
luau.load(fs.readFile("/home/claude/audit/flat_src.lua"),{debugName="flats",environment=e})()
local rows={}
for _,p in ipairs(list) do if p:IsA("BasePart") then
  local c={p.CFrame:GetComponents()} local col=p.Color
  rows[#rows+1]=table.concat({string.format("%.3f %.3f %.3f",c[1],c[2],c[3]),string.format("%.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f",table.unpack(c,4,12)),
   string.format("%.3f %.3f %.3f",p.Size.X,p.Size.Y,p.Size.Z),string.format("%.3f %.3f %.3f",col.R,col.G,col.B),p.Material.Name,(p.ClassName=="Part" and p.Shape.Name or "Block"),string.format("%.2f",p.Transparency),"FLAT","flat","-"},"\t")
end end
fs.writeFile("/home/claude/audit/flats.tsv",table.concat(rows,"\n"))
print("flat parts",#rows)
for _,f in ipairs(R.flats) do print(f.id,(f.base.Position-roblox.Vector3.new(R.origin,0,0))) end
