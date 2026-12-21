-- In-engine crash test (R45): load the live kits like the server does, build every player car with the real
-- modules, crash it mildly and hard, and report what the damage code did, how long it took, and any error.
local RS=game:GetService("ReplicatedStorage")
local root=RS:WaitForChild("Apex")
local L=game:GetService("Lighting")
print("lighting","envSpec",L.EnvironmentSpecularScale,"envDiff",L.EnvironmentDiffuseScale,"sky",tostring(L:FindFirstChildOfClass("Sky")))
local ids={challenger_v3=90056738625731,civic_v3=82808789912707,corolla_t3=86835986108876,e46_v3=125032245747077,gclass_t3=131174889351227,gclass_v3=99758959516993,gourami_t3=94683126914813,police_t3=83238886752276,porsche911_v3=87601310858490,taxi_t3=81220381826467,wraith_v3=115714323757244,sprinter_t3=110842890476022,eurovan_t3=111644653290878}
local shelf=RS:FindFirstChild("NYDAssets") or Instance.new("Folder") shelf.Name="NYDAssets" shelf.Parent=RS
local insert=game:GetService("InsertService")
local t0=os.clock()
for name,id in pairs(ids) do
  if not shelf:FindFirstChild(name) then
    local ok,res=pcall(function() return insert:LoadAsset(id) end)
    if ok then
      local model=res local inner=res:GetChildren()
      if #inner==1 and inner[1]:IsA("Model") then model=inner[1] model.Parent=nil res:Destroy() end
      model.Name=name
      for _,d in ipairs(model:GetDescendants()) do if d:IsA("BasePart") then d.Anchored=true d.CanCollide=false end end
      model.Parent=shelf
    else print("LOAD FAIL",name,res) end
  end
end
print(string.format("kits loaded in %.1fs",os.clock()-t0))
local G=require(root.Geometry) local Shell=require(root.Shell) local CoachMesh=root:FindFirstChild("CoachMesh") and require(root.CoachMesh)
local Motors=require(root.Motors) local Cars=require(root.Coachwork) local D=require(root.Dynamics)
G.quality=3 G.effects=true G.carVariants=true
local function count(model,class,name)
  local n=0 for _,d in ipairs(model:GetDescendants()) do if d:IsA(class) and (not name or d.Name==name) then n+=1 end end return n
end
for _,s in ipairs(Motors) do
  local ok,err=pcall(function()
    local t1=os.clock()
    local rig=Cars.build(G,s,0x3366AA,Shell,CoachMesh)
    rig:place(workspace)
    local tb=os.clock()-t1
    local skin=rig.skin
    if not (rig.kit and rig.kit.v3) then print("NO V3",s.name) return end
    local textured,lens,lamps=0,0,0 for _,k in ipairs(skin.parts) do if k.part:IsA("MeshPart") and k.part.TextureID~="" then textured+=1 if k.e.cat=="L" or k.e.cat=="R" then lamps+=1 end end if k.e.cat=="J" then lens+=1 assert(k.part.Material==Enum.Material.Glass,"lens material") end end
    do -- R49 lamps: unlit, lit, braking: how many lamp parts really are Neon, and is their dark texture gone
      local function neon(list) local n,dark=0,0 for _,k in ipairs(list) do if k.part.Material==Enum.Material.Neon then n+=1 if k.part.TextureID~="" then dark+=1 end end end return n.."/"..#list..(dark>0 and " TEXTURED" or "") end
      skin:lights(false,false) local off=neon(skin.heads).." "..neon(skin.tails)
      skin:lights(true,false) local on=neon(skin.heads).." "..neon(skin.tails)
      skin:lights(false,true) local br=neon(skin.heads).." "..neon(skin.tails)
      print("  lamps",s.name,"off",off,"| on",on,"| brake",br,"| beams",#(rig.lamps or {}),"glow",G.lampGlow(rig.body.PrimaryPart,skin.meta)~=nil)
      skin:lights(false,false)
      local h=G.hull(rig.body.PrimaryPart.CFrame,skin.meta,workspace) assert(#h==2 and h[1].CanCollide) for _,p in ipairs(h) do p:Destroy() end
    end
    local v=D.start({x=0,y=0,z=0,yaw=0}) v.speed=40
    D.impact(v,52,.35,1,"wall")
    local t2=os.clock() rig:crush(v,D) local tc=os.clock()-t2
    local dm=skin.dmg
    local moved=0 for _,b in ipairs(skin.bones) do if b.bone.Transform.Position.Magnitude>.05 then moved+=1 end end
    local mild=string.format("mild f%.2f hangBF %.2f HD %.2f glass1 %s cracks %d scrapes %d airbag %s steam %.2f moved %d/%d torn %s",
      v.front or 0,dm.hangP.BF or 0,dm.hangP.HD or 0,tostring(dm.glass[1]),count(rig.body,"Decal","Cracks"),count(rig.body,"Texture","Scrapes"),
      tostring(dm.airbag),dm.steam,moved,#skin.bones,(function() local t={} for k in pairs(skin.torn) do t[#t+1]=k end return table.concat(t,",") end)())
    -- R45 steering wheel: turn it and check it moved, hands shown in the cabin view
    local helm=""
    if rig.helm then
      rig:camera(true)
      local k=rig.helm.parts[1]
      local before=k.part.CFrame
      rig:pose(CFrame.new(0,0,0),0,0,.3,0,0)
      local moved=(k.part.CFrame.RightVector-before.RightVector).Magnitude
      helm=string.format(" helm turned %.2f hands %d visible %s",moved,#rig.helm.hands,tostring(rig.helm.hands[1].hand.Transparency==0))
    end
    local v2=v v2.speed=90 v2.cool=0 D.impact(v2,150,-.5,1,"wall")
    local t3=os.clock() rig:crush(v2,D) local th=os.clock()-t3
    local heavy=helm..string.format(" heavy f%.2f glass1 %s airbags %d torn %s",v2.front or 0,tostring(dm.glass[1]),count(rig.body,"Part","Airbag"),
      (function() local t={} for k in pairs(skin.torn) do t[#t+1]=k end table.sort(t) return table.concat(t,",") end)())
    print(string.format("%-9s %-13s build %.2fs crash %.0f/%.0f ms bones %d textured %d lamps %d lenses %d | %s | %s",s.name,rig.kit.name,tb,tc*1000,th*1000,#skin.bones,textured,lamps,lens,mild,heavy))
    rig.body:Destroy() if rig.steer then rig.steer:Destroy() end if rig.shadow then rig.shadow:Destroy() end
    for _,w in ipairs(rig.wheels or {}) do if w.model then w.model:Destroy() end end
  end)
  if not ok then print("ERROR",s.name,err) end
end
for _,name in ipairs({"taxi_t3","corolla_t3","gourami_t3","gclass_t3","sprinter_t3","eurovan_t3","police_t3"}) do
  local ok,err=pcall(function()
    local m=G.trafficModel3(name,0x8899AA,true)
    if not m then print("traffic none",name) return end
    m.Parent=workspace
    local d={.5,.4,0,0,0,0}
    local t=os.clock()
    G.trafficCrush(m,d,{power=70,x=.2,f=1,side=false,kind="traffic"})
    local tc=os.clock()-t
    local cr=count(m,"Decal","Cracks")
    G.trafficLamps(m,true,true)
    local n,tot=0,0 for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p:GetAttribute("Lamp") then tot+=1 if p.Material==Enum.Material.Neon then n+=1 end end end
    local solid=0 for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then solid+=1 end end
    print("  lamps lit",n,"of",tot,"glow sprites",count(m,"BillboardGui"),"solid parts",solid)
    G.trafficReset(m)
    print(string.format("traffic %-11s parts %d crash %.0f ms cracks %d after reset %d",name,count(m,"MeshPart"),tc*1000,cr,count(m,"Decal","Cracks")))
    m:Destroy()
  end)
  if not ok then print("ERROR traffic",name,err) end
end
-- every image the game swaps in at run time must load
local CP=game:GetService("ContentProvider")
local imgs={"84775564205021","72890605710660","135974462781810","128020600085051","132543563656133","108296575424769","107173142512235","108399650201479","136674571088523"}
local list={} for _,i in ipairs(imgs) do local d=Instance.new("Decal") d.Texture="rbxassetid://"..i table.insert(list,d) end
local st={}
pcall(function() CP:PreloadAsync(list,function(id,status) st[#st+1]=id:match("%d+").."="..tostring(status):gsub("Enum.AssetFetchStatus.","") end) end)
print("images",table.concat(st," "))
return "done"
