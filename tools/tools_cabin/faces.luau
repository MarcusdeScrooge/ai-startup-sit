-- runs the face code of src/Cabin.lua outside of the engine and writes the interface tree
local fs,serde,luau=require("@lune/fs"),require("@lune/serde"),require("@lune/luau")
local R=require("@lune/roblox")
local SRC="/home/claude/ag/cabin/src/"
local function run(name,env) return luau.load(luau.compile(fs.readFile(SRC..name..".lua")),{debugName=name,environment=env,injectGlobals=true})() end
local Data=run("CabinData",{}) local Motors=run("Motors",{})
local scr={Parent={WaitForChild=function(_,n) return n end}}
local env={script=scr,require=function(n) return Data end,Instance=R.Instance,Enum=R.Enum,Color3=R.Color3,UDim2=R.UDim2,UDim=R.UDim,Vector2=R.Vector2,Vector3=R.Vector3,CFrame=R.CFrame,ColorSequence=R.ColorSequence,ColorSequenceKeypoint=R.ColorSequenceKeypoint}
local Cabin=run("Cabin",env)
local out={}
local function num(o,k,d) local ok,v=pcall(function() return o[k] end) if not ok or v==nil then return d end return v end
local function dump(o)
  local t={c=o.ClassName,n=o.Name,k={}}
  if o.ClassName=="Frame" or o.ClassName=="TextLabel" then
    t.x,t.y,t.w,t.h=o.Position.X.Offset,o.Position.Y.Offset,o.Size.X.Offset,o.Size.Y.Offset t.ax,t.ay=o.AnchorPoint.X,o.AnchorPoint.Y
    t.bt=num(o,"BackgroundTransparency",0) local b=o.BackgroundColor3 t.b={b.R,b.G,b.B} t.r=num(o,"Rotation",0) t.v=num(o,"Visible",true)
    if o.ClassName=="TextLabel" then local q=o.TextColor3 t.t,t.s,t.tc,t.f,t.al,t.wr=o.Text,o.TextSize,{q.R,q.G,q.B},tostring(o.Font),tostring(num(o,"TextXAlignment","Center")),num(o,"TextWrapped",false) end
  elseif o.ClassName=="UICorner" then t.cs,t.co=o.CornerRadius.Scale,o.CornerRadius.Offset
  elseif o.ClassName=="UIStroke" then local q=o.Color t.sc,t.st,t.str={q.R,q.G,q.B},o.Thickness,num(o,"Transparency",0)
  elseif o.ClassName=="UIGradient" then t.g={} for _,q in ipairs(o.Color.Keypoints) do table.insert(t.g,{q.Time,q.Value.R,q.Value.G,q.Value.B}) end end
  for _,c in ipairs(o:GetChildren()) do table.insert(t.k,dump(c)) end
  return t
end
local PX=460
for _,spec in ipairs(Motors) do
  local d=Data[spec.id]
  if d and d.kit then
    for _,mode in ipairs({"day","night"}) do
      local s={speed=87,digits="87",rpm=.62,gear=spec.electric and "D" or "3",power=.45,fuel=.68,temp=.48,oil=.55,light=mode=="night",brake=false,engine=false,hot=false,clock=mode=="day" and "14:20" or "23:05",track="NIGHT DRIVE ON THE RIVERSIDE",played=.42,playing=true,beat=2,route=false}
      for name,f in pairs(d.faces) do
        local g=R.Instance.new("Folder") local w,h=math.floor(f.w*PX),math.floor(f.h*PX) local set
        if name=="panel" then set=Cabin.FACE[d.dial](g,w,h,spec,d) elseif name=="screen" then set=Cabin.screen(g,w,h,d,d.screen) elseif name=="clock" then set=Cabin.clock(g,w,h,d.dial)
        else local q=Cabin.mirror(g,w,h,name=="mirrorL" and -1 or name=="mirrorR" and 1 or 0) set=function() q({{d=46,x=9,c=R.Color3.fromRGB(150,40,36)},{d=22,x=-4,c=R.Color3.fromRGB(60,86,120)}},mode=="night" and 1 or 0) end end
        set(s) table.insert(out,{car=spec.id,face=name,mode=mode,w=w,h=h,tree=dump(g)})
      end
    end
  end
end
fs.writeFile("/home/claude/view_cabin/gui/faces.json",serde.encode("json",out))
print(#out)
