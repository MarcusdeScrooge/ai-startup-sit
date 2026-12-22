-- ===================================================================== the test itself, in the client's own scope
do
  local function report(...) print("[PLAY]",...) end
  local function guard(name,f) if PART and not PART[name] then return end phase=name local ok,e=xpcall(f,function(e) return debug.traceback(tostring(e),2) end) if not ok then note("FAIL "..name.." "..e) report(name,"FAILED",tostring(e):sub(1,300)) end end
  local worst,total,count=0,0,0
  local function frames(n,dt,wait_)
    for k=1,n do
      local t=os.clock() render(dt or 1/30) local d=os.clock()-t
      total+=d count+=1 if d>worst then worst=d end
      if k%(wait_ or 15)==0 then task.wait() end
    end
  end
  local function wait_(s) for _=1,math.ceil(s*10) do frames(2) task.wait(.1) end end
  local function near(p) local c=player.Character c:PivotTo(CFrame.new(p+Vector3.new(0,3,0))) end
  local function press(action,text,far) -- the closest prompt with this action
    local best_,d_=nil,1e9 local r=player.Character.HumanoidRootPart.Position
    for q,f in pairs(prompts) do if q.Parent and q:IsDescendantOf(workspace) and q.ActionText:find(action,1,true) and (not text or q.ObjectText:find(text,1,true)) then
      local p=q.Parent local at=p:IsA("Attachment") and p.WorldPosition or p.Position local d=(at-r).Magnitude if d<d_ then best_,d_={q,f,at},d end end end
    if not best_ or d_>(far or 1e9) then return nil,d_ end
    return function() near(best_[3]) task.wait(.05) task.spawn(best_[2],me) end,d_,best_[1]
  end
  local function status(name) local ch=player.Character local p=ch and ch.HumanoidRootPart.Position
    report(name,"| foot",street.on,"limbo",G.limbo,"garage",garage,"room",player:GetAttribute("InApartment"),"park",player:GetAttribute("InParking"),"nocar",player:GetAttribute("NoCar"),"at",p and string.format("%d %d %d",p.X-R.origin,p.Y,p.Z),"car",index,string.format("%d %d",v.x-R.origin,v.z)) end
  local function shown_() local n,l=0,{} if G.estate then for k,s in pairs(G.estate.shown) do n+=1 l[#l+1]=k..":"..Motors[s.i].id end end table.sort(l) return n,table.concat(l," ") end
  guard("home",function()
    VIEW=Vector2.new(844,390) wait_(2)
    local t0=os.clock() while not workspace:FindFirstChild("NYDHall_house") and os.clock()-t0<40 do wait_(.5) end
    report("city built in",string.format("%.1f",os.clock()-t0)) status("arrival")
    local rs=RaycastParams.new() rs.FilterDescendantsInstances={player.Character}
    for _,f in ipairs(R.flats) do
      local m=workspace:FindFirstChild("NYDApartment_"..f.id)
      report("flat",f.id,m and #m:GetDescendants() or "NONE")
    end
    local p=player.Character.HumanoidRootPart.Position
    local hit=workspace:Raycast(p,Vector3.new(0,-12,0),rs) report("floor under the player",hit and hit.Instance.Name,hit and hit.Distance)
    local go=press("паркинг") or press("Паркинг") report("lift",go~=nil) if go then go() end wait_(2) status("car park") report("cars",shown_())
    H.profile[me].owned.gelande=true H.profile[me].owned.spectra=true player:SetAttribute("Owned",'["kanzo","gelande","spectra"]') wait_(2) report("three cars",shown_())
    G.estateNet:FireServer("tune","spectra") wait_(1.5) status("studio") command("paint12") frames(3) command("rims") frames(3) command("paint10") frames(3)
    command("park") wait_(1.5) status("back in the car park") report("paints",player:GetAttribute("Paints"))
    G.estateNet:FireServer("drive","spectra") wait_(1.5) status("drive out") report("hit",v.serial,"speed",math.floor(v.speed),"paint",paint)
    down[Enum.KeyCode.W]=true frames(120) down[Enum.KeyCode.W]=nil status("after 4 s of gas") report("crash serial",v.serial)
    command("garage") frames(5) report("nav",G.life and G.life.nav and G.life.nav.name) command("garage") wait_(1.5) status("home at once")
    G.estateNet:FireServer("drive","kanzo") wait_(1.5) local g=G.estate.homeGate() place({x=g.p.X,y=0,z=g.p.Z,yaw=g.yaw}) v.speed=0 wait_(1)
    local text,fn=G.estate.offer(v.x,v.z) report("gate offer",text,fn~=nil,"action",G.life.action~=nil) if G.life.action then G.life.action() end wait_(1.5) status("driven in")
    local up=press("квартир") or press("Квартир") report("lift up",up~=nil) if up then up() end wait_(1) status("flat")
    local out=press("Выйти",nil,60) or press("улиц",nil,60) report("door",out~=nil) if out then out() end wait_(1) status("street")
    -- all homes: buy, enter, cars upstairs, car park, drive
    H.profile[me].cash=9e7 for i,m in ipairs(Motors) do if not m.street then H.profile[me].owned[m.id]=true end end
    player:SetAttribute("Owned","["..(function() local t={} for i,m in ipairs(Motors) do if not m.street then t[#t+1]='"'..m.id..'"' end end return table.concat(t,",") end)().."]")
    for _,f in ipairs(R.flats) do if f.price>0 and not f.house then
      near(f.door.Position) wait_(.3)
      local q,d=press("Купить",f.title) if q then q() wait_(.3) q() wait_(.3) end
      local e=press("Войти",f.title) if e then e() end wait_(1.6)
      local p=player.Character.HumanoidRootPart.Position local hit=workspace:Raycast(p,Vector3.new(0,-12,0),rs)
      report(f.id,"bought",H.profile[me].owned[f.id],"home",player:GetAttribute("Home"),"room",player:GetAttribute("InApartment"),"floor",hit and string.format("%.1f",hit.Distance),"cars",shown_())
      local dn=press("паркинг",nil,200) or press("Паркинг",nil,200) if dn then dn() end wait_(2)
      report("   park",player:GetAttribute("InParking"),"cars",(shown_())) G.estateNet:FireServer("drive","regent") wait_(1.2) status("   out") local s0=v.serial local x0,z0=v.x,v.z flow.enabled=false down[Enum.KeyCode.W]=true frames(110) down[Enum.KeyCode.W]=nil flow.enabled=true report("   crash",v.serial-s0,"speed",math.floor(v.speed),"driven",math.floor(math.sqrt((v.x-x0)^2+(v.z-z0)^2)),"last wall hit",v.hit and v.hit.kind) v.speed=0 wait_(.3) footAction() wait_(1)
    end end
    for _,vv in ipairs({{0,1500},{-1000,300},{1200,3500}}) do player:SetAttribute("OnFoot",false) wait_(.5) place({x=R.origin+vv[1],y=0,z=vv[2],yaw=0}) wait_(1.5) local on,off,parts=0,0,0 for _,f in ipairs(R.flats) do for _,k in ipairs({"NYDApartment_","NYDParking_"}) do local m=workspace:FindFirstChild(k..f.id) if m then on+=1 parts+=#m:GetDescendants() else off+=1 end end end report("drawn at",vv[1],vv[2],"on",on,"off",off,"objects",parts) end
    status("end")
  end)
  guard("villa",function()
    VIEW=Vector2.new(844,390) wait_(2)
    local t0=os.clock() while not (workspace:FindFirstChild("NYDApartment_beach") and G.estate and G.estate.villa.block) and os.clock()-t0<60 do wait_(.5) end
    local m=workspace:FindFirstChild("NYDApartment_beach") report("house",m and #m:GetDescendants(),"parking",workspace:FindFirstChild("NYDParking_beach") and #workspace.NYDParking_beach:GetDescendants())
    local f=R.flatBy.beach local Vl=module("Estate").Villa
    local pr=H.profile[me] pr.cash=9e7
    near(f.door.Position-Vector3.new(4,0,0)) player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false) wait_(1) report("guest cars",shown_())
    report("gate closed for a guest: solid",G.estate.villa.block.CanCollide)
    local e=press("Войти",f.title) if e then e() end wait_(1) status("guest inside")
    near(f.door.Position-Vector3.new(4,0,0)) wait_(.5) local q=press("Купить",f.title) if q then q() wait_(.3) q() wait_(.6) end report("bought",pr.owned.beach,"home",player:GetAttribute("Home"),"gate solid",G.estate.villa.block.CanCollide)
    for i,mm in ipairs(Motors) do if not mm.street then pr.owned[mm.id]=true end end player:SetAttribute("Owned","["..(function() local t={} for id in pairs(pr.owned) do t[#t+1]='"'..id..'"' end return table.concat(t,",") end)().."]") wait_(1.5)
    e=press("Войти",f.title) if e then e() end wait_(1.5) status("owner in the garden") report("cars",shown_())
    -- rooms: stand in each and look for a floor and a free head
    local rs=RaycastParams.new() rs.FilterDescendantsInstances={player.Character} rs.RespectCanCollide=true
    local base=f.base*CFrame.new(0,Vl.FLOOR,0) local bad={}
    for _,r in ipairs({{"living",-16,-15.2,0},{"passage",-10.6,-9.3,0},{"hall",-10.3,-14,0},{"kitchen",-5.4,-15,0},{"club",-18.6,-3.9,0},{"guest",-12.2,-3.8,0},{"wc",-18.2,-8.7,0},{"entry",-6.3,-4.6,0},{"corridor",-2.6,-6.4,0},{"boiler",-3,-1.2,0},{"garage",2.9,-5,0},{"terrace",5,-8.6,0},{"lounge",-7,-11.4,1},{"master",3.6,-7.5,1},{"wardrobe",2.6,-12.2,1},{"bath",5,-11.7,1},{"bath2",4.6,-14.4,1},{"bed2",1,-17.4,1},{"bed3",-9.4,-17.6,1},{"study",-9.3,-8.9,1},{"closet",-9.4,-11,1},{"bath3",-11.5,-11.5,1},{"sundeck",-15.5,-11.5,1}}) do
      local p=(base*CFrame.new(r[2]*4,r[4]*Vl.UP+3.2,-r[3]*4)).Position
      local dn=workspace:Raycast(p,Vector3.new(0,-6,0),rs) local up=workspace:Raycast(p,Vector3.new(0,30,0),rs)
      local op=OverlapParams.new() op.FilterDescendantsInstances={player.Character} op.RespectCanCollide=true local box=workspace:GetPartBoundsInBox(CFrame.new(p),Vector3.new(2,4.6,2),op)
      if not dn or math.abs(dn.Distance-3.2)>.4 or #box>0 then bad[#bad+1]=r[1].." floor "..(dn and string.format("%.1f",dn.Distance) or "none").." inside "..#box..(box[1] and " "..tostring(box[1].Size) or "") end
      near(p-Vector3.new(0,3,0)) task.wait(.02)
    end report("rooms with a problem",#bad,table.concat(bad," ; "))
    -- can one walk from the wicket through the doors? flat rays along the way at chest height
    local function ray(a,b,h) local p,q=(base*CFrame.new(a[1]*4,h,-a[2]*4)).Position,(base*CFrame.new(b[1]*4,h,-b[2]*4)).Position local x=workspace:Raycast(p,q-p,rs) return x and string.format("%.1f %.1f",(base:PointToObjectSpace(x.Position)).X/4,-(base:PointToObjectSpace(x.Position)).Z/4) end
    local U=Vl.UP local blocked={}
    for _,w in ipairs({{{-6.75,2},{-6.75,-7},2.4,"porch"},{{-6.75,-7},{-4,-6.8},2.4,"corridor"},{{-3,-4.6},{2,-4.6},2.4,"garage"},{{-3,-4},{-3,-1.5},2.4,"boiler"},{{-7,-7},{-7,-10.3},2.4,"core"},{{-7,-10.3},{-12.4,-10.3},2.4,"passage"},{{-10.6,-9},{-10.6,-6},2.4,"guest"},{{-15.6,-8.2},{-15.6,-6.9},2.4,"club"},{{-16.6,-8.7},{-18,-8.7},2.4,"wc"},{{-10.6,-12.6},{-10.6,-18},2.4,"sea door"},{{-3,-14.6},{1,-14.6},2.4,"terrace"},
      {{-6.5,-9.2},{-7,-15},U+2.4,"lounge"},{{-7,-8.6},{-10,-8.6},U+2.4,"study"},{{-11,-7.4},{-14,-7.4},U+2.4,"sundeck"},{{-7,-11.4},{-9.6,-11.4},U+2.4,"closet"},{{-9.6,-11.4},{-11,-11.4},U+2.4,"bath3"},{{-7.4,-16.2},{-9.4,-16.2},U+2.4,"bed3"},{{-1.5,-15.9},{.4,-15.9},U+2.4,"bed2"},{{2.75,-15.7},{2.75,-14.6},U+2.4,"bath2"},{{-2,-5.95},{1,-5.95},U+2.4,"master"},{{1.3,-9.2},{1.3,-10.3},U+2.4,"wardrobe"},{{4.6,-9.2},{4.6,-10.4},U+2.4,"bath"}}) do local x=ray(w[1],w[2],w[3]) if x then blocked[#blocked+1]=w[4].." at "..x end end
    report("ways blocked",#blocked,table.concat(blocked," ; "))
    -- the stairs: every step no higher than one can climb
    local last,worstStep=nil,0 for i=0,60 do local k=i/60 local x,y=k<.5 and -5.6+(k*2)*3.9 or -1.7-(k-.5)*2*4.1,k<.5 and -8.23 or -9.28 local p=(base*CFrame.new(x*4,U+6,-y*4)).Position local top_=k<.5 and U*.5*k*2+5 or U*.5+U*(k-.5)+5 p=(base*CFrame.new(x*4,math.min(U+3,top_),-y*4)).Position local d=workspace:Raycast(p,Vector3.new(0,-9,0),rs) local h=d and d.Position.Y-base.Position.Y if h and last then worstStep=math.max(worstStep,h-last) end last=h or last end report("stairs: highest step",string.format("%.2f",worstStep),"end height",last and string.format("%.1f",last))
    near((base*CFrame.new(-10.6*4,0,9.3*4)).Position) wait_(1) status("in the house")
    e=press("гараж",nil,300) if e then e() end wait_(2) status("under the house") report("cars",(shown_()))
    G.estateNet:FireServer("drive","spectra") wait_(1.6) status("out") local s0=v.serial flow.enabled=false down[Enum.KeyCode.W]=true local x0=v.x for q=1,150 do frames(1) if v.x<R.origin+2850 then break end end down[Enum.KeyCode.W]=nil flow.enabled=true report("through the gate: crashes",v.serial-s0,"driven",math.floor(x0-v.x),"at",math.floor(v.x-R.origin),math.floor(v.z),"gate",string.format("%.2f",G.estate.villa.slide),"surface",v.surface)
    v.speed=0 v.yaw=math.pi/2 v.travel=v.yaw place({x=R.origin+2880,y=0,z=1262,yaw=math.pi/2}) wait_(1) down[Enum.KeyCode.W]=true s0=v.serial for q=1,90 do frames(1) if v.x>R.origin+3030 then break end end down[Enum.KeyCode.W]=nil v.speed=0 wait_(.5) report("back in: crashes",v.serial-s0,"at",math.floor(v.x-R.origin)) local tx,fn=G.estate.offer(v.x,v.z) report("offer",tx,fn~=nil) if G.life.action then G.life.action() end wait_(1.5) status("parked")
    player:SetAttribute("OnFoot",false) player:SetAttribute("InParking",false) player:SetAttribute("InApartment",false) G.limbo=false pr.owned.beach=nil player:SetAttribute("Owned",'["kanzo"]') wait_(1) place({x=R.origin+2880,y=0,z=1262,yaw=math.pi/2}) wait_(.6) s0=v.serial v.speed=60 down[Enum.KeyCode.W]=true for q=1,60 do frames(1) end down[Enum.KeyCode.W]=nil report("a stranger's car at the gate: crashes",v.serial-s0,"stopped at",math.floor(v.x-R.origin))
  end)
  guard("music",function()
    local t0=os.clock() while not G.radio and os.clock()-t0<20 do wait_(.5) end
    local M=G.radio report("radio",M~=nil) if not M then return end
    H.profile[me].owned.spectra=true G.estateNet:FireServer("home") wait_(1)
    player:SetAttribute("InParking","studio") player:SetAttribute("InApartment","studio") G.estateNet:FireServer("drive","kanzo") wait_(1.5) status("in the car")
    for _,vw in ipairs({Vector2.new(844,390),Vector2.new(390,844),Vector2.new(1280,720)}) do VIEW=vw frames(3) command("music") frames(2) for _,t in ipairs({"radio","aux","fav"}) do M.setTab(t) frames(1) end command("music") frames(2) end
    VIEW=Vector2.new(844,390) command("music") frames(2)
    for _,s in ipairs(module("Radio").stations) do M.tune(s) local t=os.clock() repeat wait_(.3) until M.sound.IsLoaded or os.clock()-t>6 local st=M.state() report(s.id,"track",st.title,"loaded",st.loaded,"length",math.floor(M.sound.TimeLength),string.format("after %.1f s",os.clock()-t)) end
    M.setTab("aux") M.find("night city drive") local t=os.clock() repeat wait_(.3) until M.state().results>0 or os.clock()-t>12 local st=M.state() report("search",st.results,st.state,M.results[1] and M.results[1][2],M.results[1] and M.results[1][3])
    if M.results[1] then M.play(M.results,1) wait_(1.5) report("aux plays",M.state().title,M.state().loaded) end
    M.find("1842801942") wait_(1) report("by number",M.state().title)
    local r=invokes.RadioNet(me,"fav",1842801942,"Rock","APM") report("favourites",#r) invokes.RadioNet(me,"fav",1842801942)
    M.pause() wait_(1.5) report("paused, volume",string.format("%.2f",M.sound.Volume)) M.pause() wait_(1.5) report("again",string.format("%.2f",M.sound.Volume))
    v.speed=0 footAction() wait_(2) report("on foot",street.on,"volume",string.format("%.2f",M.sound.Volume),"playing",M.sound.IsPlaying)
  end)
  guard("halls",function()
    local t0=os.clock() while not workspace:FindFirstChild("NYDHall_house") and os.clock()-t0<40 do wait_(.5) end wait_(1)
    H.profile[me].cash=9e7
    if not street.on then G.estateNet:FireServer("home") wait_(1) end
    for _,d in ipairs(R.dealers) do
      local fr=module("Estate").frame(R,d) near((fr*CFrame.new(0,1,-60)).Position) player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false) wait_(2)
      report(d.id,"cars",shown_()) wait_(2) report(d.id,"cars",(shown_()))
      local rs=RaycastParams.new() rs.FilterDescendantsInstances={player.Character}
      local h=workspace:Raycast((fr*CFrame.new(0,4,-60)).Position,fr.LookVector*-1*80,rs) report("way in from the street: free for",h and math.floor(h.Distance) or "80+",h and h.Instance.Name,h and h.Instance.Parent.Name)
      local q,dd,pr=press("Купить",nil,140) report("board",pr and pr.ActionText,pr and pr.ObjectText,dd and math.floor(dd)) if q then q() wait_(.4) q() wait_(.5) q() wait_(1.5) status("bought and out") end
      report("crash",v.serial) down[Enum.KeyCode.W]=true frames(60) down[Enum.KeyCode.W]=nil report("after 2 s: serial",v.serial,"speed",math.floor(v.speed)) v.speed=0 wait_(.3)
      -- drive a car into the shop window
      footAction() wait_(1) report("on foot again",street.on)
    end
  end)
  if PART and PART.dump then guard("dump",function()
    local t0=os.clock() while not workspace:FindFirstChild("NYDHall_house") and os.clock()-t0<40 do wait_(.5) end wait_(1)
    local o={} local E_=module("Estate")
    local function n(x) return (string.format("%.3f",x):gsub("%.?0+$","")) end
    local function cf(c) local t={c:GetComponents()} for i=1,12 do t[i]=n(t[i]) end return table.concat(t," ") end
    while not G.estate do wait_(.2) end G.estate.keep=true wait_(11) G.estate.sight() wait_(.5) local list_={} for _,f in ipairs(R.flats) do for _,k in ipairs({"NYDApartment_","NYDParking_","NYDPortal_"}) do list_[#list_+1]=k..f.id end end
    for _,d in ipairs(R.dealers) do list_[#list_+1]="NYDHall_"..d.id end
    for _,nm in ipairs(list_) do local m=workspace:FindFirstChild(nm) if m then
      o[#o+1]="M "..nm
      for _,p in ipairs(m:GetDescendants()) do
        if p:IsA("BasePart") then
          local kind=p:IsA("MeshPart") and "m:"..p.Parent.Name..":"..p.Name or p:IsA("WedgePart") and "w" or p:IsA("Part") and (p.Shape==Enum.PartType.Cylinder and "c" or p.Shape==Enum.PartType.Ball and "b") or "p"
          o[#o+1]=table.concat({"P",(kind:gsub(" ","_")),cf(p.CFrame),n(p.Size.X),n(p.Size.Y),n(p.Size.Z),p.Color:ToHex(),p.Material.Name,n(p.Transparency),n(p.Reflectance),p:GetAttribute("Car") and Motors[p:GetAttribute("Car")].id or "-"}," ")
        elseif p:IsA("Light") then local q=p.Parent local at=q:IsA("Attachment") and q.WorldPosition or q.Position
          o[#o+1]=table.concat({"L",n(at.X),n(at.Y),n(at.Z),p.Color:ToHex(),n(p.Range),n(p.Brightness)}," ") end
      end end end
    for _,f in ipairs(R.flats) do
      o[#o+1]="F "..f.id.." "..cf(f.base).." "..cf(E_.room(f)).." "..cf(f.door)
      for k=1,16 do o[#o+1]="B "..f.id.." "..cf(E_.room(f)*E_.bay(k)*CFrame.new(0,E_.PARK[E_.tier[f.id]].rise+.02,0)) end
      if f.house then for k,q in ipairs(E_.Villa.spots) do o[#o+1]="S "..f.id.." "..cf(f.base*CFrame.new(q.x,q.y+.1,q.z)*CFrame.Angles(0,q.a,0)) end end
      for k,q in ipairs(E_.CAR_SPOTS[f.id] or {}) do o[#o+1]="S "..f.id.." "..cf(f.base*CFrame.new(q.x,.64,q.z)*CFrame.Angles(0,.6+k,0)) end
    end
    for _,d in ipairs(R.dealers) do o[#o+1]="D "..d.id.." "..cf(E_.frame(R,d)) end
    _G.DUMP=table.concat(o,"\n") report("dump",#_G.DUMP,"chars",#o,"lines")
  end) end
  if not PART or not (PART.home or PART.halls or PART.dump or PART.music or PART.villa) then -- the other tests start in a car in the street
    wait_(1) player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false) player:SetAttribute("NoCar",false) player:SetAttribute("OnFoot",false) G.limbo=false wait_(.3) launch(false) frames(3)
  end
  guard("garage",function()
    frames(3) VIEW=Vector2.new(844,390) toGarage() frames(20)
    local names={}
    for i=1,#Motors do if not Motors[i].hidden then index=i paint=Motors[i].color spawn() frames(6) names[#names+1]=Motors[i].name..(rig.kit and rig.kit.v3 and "" or "(NO KIT)") end end
    report("garage cars",table.concat(names,", "))
    for _,k in ipairs({"paint3","rims","soft","soft","effects","effects","stats","stats","zoom","traffic","traffic","bay","bay","tune","credits","credits","tune"}) do command(k) frames(2) end
  end)
  index=1 Motors[1].owned=true spawn()
  guard("start",function() launch(false) frames(30) report("in the city at",math.floor(v.x-R.origin),math.floor(v.z)) end)
  report(string.format("start: avg %.1f ms worst %.0f ms",total/math.max(count,1)*1000,worst*1000)) worst,total,count=0,0,0
  guard("cameras",function() for i=1,6 do command("view") frames(8) end command("inspect") frames(8) command("inspect") frames(4) cameraMode=1 setMode() end)
  guard("lamps",function()
    command("lamps") frames(3) local a=headlamps() command("lamps") frames(3) report("lamp button",a,headlamps()) G.lampChoice=nil end)
  for third=0,2 do guard("roads"..third,function()
    flow.enabled=false
    local bad,km,done,n={},0,0,0
    local t1=DateTime.now().UnixTimestampMillis
    local function wall() return (DateTime.now().UnixTimestampMillis-t1)/1000 end
    local list={} for _,e in ipairs(R.edges) do if (e.k==4 or e.k==3) and e.len>60 then list[#list+1]=e end end
    for n,e in ipairs(list) do
      if n%3==third then
        done+=1
        for _,lane in ipairs(e.k==3 and {-19,8} or e.curb>30 and {8,-22} or {4.6,-13}) do
          local dir=lane>0 and 1 or -1
          local s=dir>0 and 24 or e.len-24
          local function put() return e.a.x+e.dx*s-e.dz*lane, e.a.z+e.dz*s+e.dx*lane end
          local x,z=put()
          print('at',n,lane,math.floor(x-R.origin),math.floor(z),e.k,math.floor(e.len)) task.wait()
          v=D.start({x=x,y=e.a.y+s*(e.grade or 0),z=z,yaw=math.atan2(e.dx*dir,-e.dz*dir)}) show(x,z,true) setMode() accum=0 v.speed=70
          local serial=v.serial
          while s>20 and s<e.len-20 do
            s+=dir*9
            local px,pz=put()
            v.x,v.z=px,pz v.yaw=math.atan2(e.dx*dir,-e.dz*dir) v.speed=70 v.slide=0 v.lat=0
            frames(1,1/30,10) km+=9
            if v.serial~=serial or math.abs(v.y-(e.a.y+s*(e.grade or 0)))>1.6 or v.x~=v.x then
              bad[#bad+1]=string.format("%s k%d lane %.0f at %d,%d hit=%s y=%.1f",tostring(e.name or e.title or "?"),e.k,lane,px-R.origin,pz,v.hit and tostring(v.hit.kind) or "-",v.y)
              serial=v.serial s+=dir*40 v.front=0 v.cool=0
            end
          end
        end
      end
      if wall()>150 then report("roads: time limit") break end
    end
    print('streets finished') task.wait(.3)
    if third==0 then -- control: the same drive 34 studs off the centre must hit the buildings, or the check is worthless
      local hits=0 for _,z in ipairs({700,1300,1900,2100}) do v=D.start({x=R.origin-640+13,y=0,z=z,yaw=math.pi/2}) print('control',z) task.wait() show(v.x,v.z,true) setMode() accum=0 v.speed=60 for q=1,60 do v.speed=math.max(v.speed,40) frames(1,1/30,10) if v.serial>0 then hits+=1 break end end end report('control: drives into walls noticed',hits,'of 4') end
    report(string.format("roads %d: %d streets of %d, drove %.0f studs in %.0f s, obstacles in lanes: %d",third,done,math.floor(#list/3),km,wall(),#bad))
    for i=1,math.min(#bad,25) do report("  ",bad[i]) end
    flow.enabled=true
  end) end
  guard("profile",function()
    local P={}
    local function timed_(name,f) return function(...) local t=os.clock() local r=table.pack(f(...)) P[name]=(P[name] or 0)+os.clock()-t return table.unpack(r,1,r.n) end end
    flow.update=timed_("traffic",flow.update) D.step=timed_("physics",D.step) show=timed_("stream",show) ui.update=timed_("hud",ui.update) ui.sample=timed_("sample",ui.sample)
    mix.tick=timed_("audio",mix.tick) effects.tick=timed_("wreck",effects.tick) view=timed_("camera",view) streetTick=timed_("street",streetTick) applyDay=timed_("day",applyDay) rainfall=timed_("rain",rainfall)
    rig.pose=timed_("carpose",rig.pose)
    crowds=timed_("crowd",crowds)
    for _,q in ipairs({4,2,1}) do
      G.quality=q flow.quality=q G.automatic=false
      for _,spot in ipairs({{-640+4.6,1300,"avenue"},{0+8,1900,"broadway"}}) do
        place({x=R.origin+spot[1],y=0,z=spot[2],yaw=math.pi}) frames(60) P={} worst,total,count=0,0,0
        down[Enum.KeyCode.W]=true frames(150,1/30,1) down[Enum.KeyCode.W]=nil
        local keys_={} for k in pairs(P) do keys_[#keys_+1]=k end table.sort(keys_,function(a,b) return P[a]>P[b] end)
        local line={} for i=1,math.min(#keys_,12) do line[i]=string.format("%s %.2f",keys_[i],P[keys_[i]]/count*1000) end
        report(string.format("quality %d %s: avg %.1f ms worst %.0f |",q,spot[3],total/count*1000,worst*1000),table.concat(line,", "))
      end
    end
  end)
  report(string.format("frame time avg %.1f ms worst %.0f ms over %d frames",total/math.max(count,1)*1000,worst*1000,count)) worst,total,count=0,0,0
  guard("smooth",function()
    -- fast driving as a player sees it: noisy frame times, per-frame movement against speed*dt, and what the slowest frames spent
    local P={} local S={}
    local function timed_(name,f) return function(...) local t=os.clock() local r=table.pack(f(...)) S[name]=(S[name] or 0)+os.clock()-t return table.unpack(r,1,r.n) end end
    flow.update=timed_("traffic",flow.update) D.step=timed_("physics",D.step) show=timed_("stream",show) if G.pump then G.pump=timed_("pump",G.pump) end ui.update=timed_("hud",ui.update)
    crowds=timed_("crowd",crowds) streetTick=timed_("street",streetTick) view=timed_("camera",view) mix.tick=timed_("audio",mix.tick)
    flow:profile(timed_)
    G.quality=4 flow.quality=4 G.automatic=false
    local rnd=Random.new(7)
    local w0=0 while w0<25 do task.wait(1) w0+=1 frames(2) local n=0 for _,b in pairs(flow.pool) do n+=#b end if n>=30 then break end end
    do local n=0 for _,b in pairs(flow.pool) do n+=#b end report("street cars ready",n,"after",w0,"s","shelf ready",G.trafficReady()) end
    for _,run_ in ipairs({{-640+4.6,3900,"avenue",0},{0+8,4300,"broadway",0}}) do
      flow.enabled=run_[4]==1
      index=1 for i,m in ipairs(Motors) do if m.name=="COUPE" then index=i end end spawn()
      place({x=R.origin+run_[1],y=0,z=run_[2],yaw=0}) flow.enabled=true frames(40)
      v.speed=250
      local lines,jit,mx,n,yaw,ymx,late={},0,0,0,0,0,0
      local px,pz,cp,py=v.x,v.z,camera.CFrame.Position,v.y
      local tw,tot=0,0
      local z0=v.z
      while n<520 and z0-v.z<4200 do
        local dt=1/60+rnd:NextNumber(-.0016,.0016) flow.protect=flow.time+9
        table.clear(S)
        v.speed=250 v.slide=0 v.lat=0
        local e,_,al=R.near(v.x,v.z)
        if e and al>10 and al<e.len-10 then
          local dir=e.dz<0 and 1 or -1
          v.yaw=math.atan2(e.dx*dir,-e.dz*dir) v.travel=v.yaw
          local lane=e.curb>30 and 8 or 4.6
          v.x=e.a.x+e.dx*al-e.dz*lane*dir v.z=e.a.z+e.dz*al+e.dx*lane*dir
          px,pz=px+0,pz
        end
        local t=os.clock() render(dt) local d=os.clock()-t
        n+=1 tot+=d if d>tw then tw=d end
        if d>.008 then late+=1 end
        lines[#lines+1]={d,table.clone(S),n}
        local step=math.sqrt((v.x-px)^2+(v.z-pz)^2) if run_[3]=='broadway' and math.abs(step-250/60)>3 then step=250/60 end
        local err=math.abs(step-250/60) jit+=err if err>mx and v.serial==0 then mx=err end
        if math.abs(v.y-py)>ymx then ymx=math.abs(v.y-py) end
        px,pz,py=v.x,v.z,v.y
        if v.serial>0 then v.serial=0 v.front=0 v.crashComplete=false v.failed=false rig.serial=0 v.x=R.origin+run_[1] cameraMode=1 px,pz=v.x,v.z end
        if n%4==0 then task.wait() end
      end
      table.sort(lines,function(a,b) return a[1]>b[1] end)
      report(string.format("smooth %s: %d frames, %.0f studs, move per frame %.2f, error avg %.2f max %.2f, height step max %.2f, script avg %.1f ms worst %.0f, over 8 ms: %d",run_[3],n,z0-v.z,250/60,jit/n,mx,ymx,tot/n*1000,tw*1000,late))
      for i=1,7 do local l=lines[i] local o={} for k,x in pairs(l[2]) do if x>.0007 then o[#o+1]=string.format("%s %.1f",k,x*1000) end end table.sort(o) report("  frame",l[3],string.format("%.1f ms:",l[1]*1000),table.concat(o,", ")) end
    end
  end)
  guard("traffic",function()
    place({x=R.origin-640+4.6,y=0,z=1300,yaw=math.pi}) frames(120)
    local near=0 for _,a in ipairs(flow.cars) do if a.obj then near+=1 end end
    report("traffic cars around",near,string.format("avg %.1f ms worst %.0f ms",total/count*1000,worst*1000))
  end)
  guard("crashes",function()
    for i=1,#Motors do if not Motors[i].hidden then
      index=i spawn() place({x=R.origin-640,y=0,z=1500,yaw=math.pi/2}) v.speed=105 v.cool=0 flow.protect=0
      keys={} down[Enum.KeyCode.W]=true frames(70) down[Enum.KeyCode.W]=nil
      report(Motors[i].name,"crash serial",v.serial,string.format("front %.2f",v.front or 0),"x",math.floor(v.x-R.origin),"hit",v.hit and v.hit.kind or "-")
      frames(30) command("reset") frames(6)
    end end
  end)
  guard("day",function()
    for h=0,23 do workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-h*60-20) applyDay() frames(2) end
    report("day cycle",G.dayClock(),"lights",tostring(G.lightsOn))
    workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-22*60) applyDay() frames(20)
  end)
  guard("foot",function()
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1500,yaw=math.pi}) frames(5)
    local ch=player.Character
    if not ch then report("no character: foot skipped") return end
    ch:PivotTo(CFrame.new(v.x+7,4,v.z)) player:SetAttribute("OnFoot",true) frames(20)
    report("on foot",street.on)
    local hull=0 for _,p in ipairs(workspace:GetChildren()) do if p.Name=="CarHull" then hull+=1 end end
    local shots={}
    for _,k in ipairs(ORDER) do
      local ok,e=pcall(H.giveWeapon,me,k) if not ok then note("giveWeapon "..k.." "..tostring(e)) end
      local tool for _,t in ipairs(bp:GetChildren()) do if t:GetAttribute("Kind")==k then tool=t end end
      if tool then
        for _,t in ipairs(ch:GetChildren()) do if t:IsA("Tool") then t.Parent=bp end end
        tool.Parent=ch frames(3) street.shotAt=0 fire() frames(2)
        armsRemote.OnClientEvent:Fire("volley",me.UserId,ch.Head.Position,{{ch.Head.Position+Vector3.new(40,0,0),true,false}},false,k)
        street.aiming=true frames(3) street.aiming=false tool.Parent=bp frames(1) shots[#shots+1]=k
      else note("no tool "..k) end
    end
    report("weapons handled",#shots,"of",#ORDER,"car hull parts",hull,"fire messages",armsRemote.sent and armsRemote.sent.fire)
    -- walk along both pavements of an avenue and through a park
    for i=1,30 do ch:PivotTo(CFrame.new(R.origin-640+22,4,1200+i*20)) frames(3) end
    player:SetAttribute("Wanted",3) frames(90) player:SetAttribute("Wanted",0) frames(10)
    player:SetAttribute("OnFoot",false) frames(10)
    report("back in the car",street.on)
  end)
  guard("map",function()
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) wait_(1)
    local L=G.life if not L then report("no city life") return end
    local n=0 for _,s in ipairs(R.extra) do n+=1 end
    local function frameCount() local g=pg:FindFirstChild("NYDLife") return g and #g:GetDescendants() or -1 end
    for _,view_ in ipairs({Vector2.new(844,390),Vector2.new(1180,820),Vector2.new(390,844)}) do
      VIEW=view_ frames(3) local t=os.clock() L.open() local d=os.clock()-t frames(3)
      local worst_=0
      for _,s in ipairs(R.extra) do local a=os.clock() L.pick(s) worst_=math.max(worst_,os.clock()-a) end
      L.go(R.extra[1],true) L.pick(R.extra[1]) frames(4) L.go(R.extra[12],true) frames(4)
      report("map",view_,"opened in",string.format("%.0f ms, %d objects, pick %.1f ms",d*1000,frameCount(),worst_*1000)) L.close() frames(2) L.go(nil)
    end
    VIEW=Vector2.new(844,390) frames(3)
    report("places",n,"orders",#L.orders())
    -- every place must be reachable by car: stand on it and look for a crash or a wall
    local bad={} for _,s in ipairs(R.extra) do if s.kind=="shop" or s.kind=="fence" or s.kind=="race" then
      place({x=s.p.X,y=0,z=s.p.Z,yaw=0}) flow.protect=flow.time+5 frames(8) local d=math.sqrt((v.x-s.p.X)^2+(v.z-s.p.Z)^2) if d>4 or math.abs(v.y)>1.5 then bad[#bad+1]=string.format("%s moved %.1f y %.1f",s.id,d,v.y) end end end
    report("drive-in places blocked",#bad,table.concat(bad," ; "))
    -- drive from the East River road onto the pier
    local s for _,q in ipairs(R.extra) do if q.id=="fence1" then s=q end end
    place({x=R.origin+2775,y=0,z=1990,yaw=math.pi/2}) flow.protect=flow.time+9 local serial=v.serial
    for q=1,140 do flow.protect=flow.time+9 if v.speed<60 then v.speed=60 end frames(1,1/30,10) if v.x>s.p.X then break end end
    report("onto the pier: reached x",math.floor(v.x-R.origin),"target",math.floor(s.p.X-R.origin),"crashes",v.serial-serial,"y",string.format("%.1f",v.y))
  end)
  guard("ui",function()
    local L=G.life
    local function hex(c) return string.format("%02x%02x%02x",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5)) end
    local buf={}
    local function flush(name) for i=1,#buf,24 do print("UI|"..name.."|"..table.concat(buf,"\30",i,math.min(#buf,i+23))) if i%240==1 then task.wait(.15) end end buf={} end
    local function walk(o,d)
      for _,c in ipairs(o:GetChildren()) do if c:IsA("GuiObject") and c.Visible then
        local sc=c:FindFirstChildOfClass("UIScale") local cr=c:FindFirstChildOfClass("UICorner") local st=c:FindFirstChildOfClass("UIStroke")
        local isT=c:IsA("TextLabel") or c:IsA("TextButton")
        local p,s=c.Position,c.Size
        buf[#buf+1]=table.concat({d,string.format("%.3f,%.1f,%.3f,%.1f,%.3f,%.1f,%.3f,%.1f",p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset,s.X.Scale,s.X.Offset,s.Y.Scale,s.Y.Offset),string.format("%.1f,%.1f",c.AnchorPoint.X,c.AnchorPoint.Y),string.format("%.0f",c.Rotation),
          hex(c.BackgroundColor3),string.format("%.2f",c.BackgroundTransparency),c.ZIndex,sc and string.format("%.3f",sc.Scale) or "1",cr and (cr.CornerRadius.Offset+cr.CornerRadius.Scale*1000) or 0,st and hex(st.Color) or "-",
          c.ClipsDescendants and 1 or 0,isT and hex(c.TextColor3) or "-",isT and (c.TextScaled and 0 or c.TextSize) or "-",isT and c.TextXAlignment.Name or "-",isT and (c.TextYAlignment.Name) or "-",isT and string.format("%.2f",c.TextTransparency) or "-",isT and (c.Text:gsub("\n","\29")) or "-"},"\31")
        walk(c,d+1) end end
    end
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1700,yaw=math.pi}) H.profile[me].cash=23503 player:SetAttribute("Cash",23503) L.taught=true
    local function shot(name) frames(4) wait_(.4) for _,g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") and g.Enabled then walk(g,g.DisplayOrder*100) end end flush(name) end
    for _,vw in ipairs({{"land",Vector2.new(1180,820)},{"phone",Vector2.new(844,390)},{"port",Vector2.new(430,932)}}) do if not PART or not (PART.land or PART.phone or PART.port) or PART[vw[1]] then
      VIEW=vw[2] frames(5) G.placeExit()
      if G.radio then G.radio.tune(module("Radio").stations[2]) wait_(.8) end
      L.go(R.extra[3],true) shot(vw[1].."_drive")
      if G.radio then command("music") wait_(.3) shot(vw[1].."_music") G.radio.setTab("aux") G.radio.find("neon drive") wait_(3) shot(vw[1].."_aux") command("music") end
      G.estate.settings() shot(vw[1].."_settings") G.estate.settings()
      H.profile[me].owned.spectra=true toGarage() for i,m in ipairs(Motors) do if m.id=="spectra" then index=i end end paint=12 spawn() refresh() shot(vw[1].."_studio")
      index=1 paint=1 garage=false atelier(false) ui:showMenu(false) spawn() place({x=R.origin-640+13,y=0,z=1700,yaw=math.pi}) wait_(.4)
      L.open() L.pick(R.extra[1]) shot(vw[1].."_map") L.close() L.go(nil)
      v.speed=0 wait_(.5) footAction() wait_(1) near(Vector3.new(v.x+5,v.y,v.z)) wait_(.2) index=35 spawn() place({x=v.x,y=0,z=v.z,yaw=v.yaw}) footRemote:FireServer("hijack",Vector3.new(v.x,v.y,v.z),35)
      wait_(1.5) report("hot",L.hot~=nil,"on foot",street.on) shot(vw[1].."_hot") L.rules() shot(vw[1].."_rules") L.rules() player:SetAttribute("Wanted",0)
      local s for _,q in ipairs(R.extra) do if q.id=="shop1" then s=q end end place({x=s.p.X,y=0,z=s.p.Z,yaw=0}) v.speed=0 wait_(1.4) if L.action then L.action() end wait_(3) shot(vw[1].."_shop")
      footAction() wait_(1) shot(vw[1].."_foot") footAction() wait_(1)
    end end
  end)
  guard("shine",function()
    index=1 for i,m in ipairs(Motors) do if m.name=="SABA" then index=i end end spawn()
    report("kit",rig.kit and rig.kit.name)
    for _,h in ipairs({8,12.6,16,17.35,22}) do
      workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-h*60) applyDay(true)
      local seen,most,far_=0,0,0
      local cost=0
      place({x=R.origin-640+4.6,y=0,z=900,yaw=math.pi}) G.quality=4 flow.quality=4 frames(20)
      for q=1,240 do
        v.speed=60 v.yaw=math.pi v.travel=math.pi v.x=R.origin-640+4.6 flow.protect=flow.time+3 frames(1,1/60,30)
        local n,f=0,0 for i,b in ipairs(workspace.NYDShine:GetChildren()) do if b:IsA("Beam") and b.Enabled then n+=1 end end
        if n>0 then seen+=1 end most=math.max(most,n)
        local t=os.clock() G.shine.tick(1/60,rig.bodyCF,rig.skin.meta.dims,flow.cars,true) cost+=os.clock()-t
      end
      report(string.format("hour %.1f sun %.2f free %s: glints in %d of 240 frames, most at once %d, %.2f ms a frame, brightness %.2f",h,G.shine.sun.Y,tostring(G.shine.free),seen,most,cost/240*1000,lighting.Brightness))
    end
  end)
  guard("allcars",function()
    local miss={} local slow,name=0,""
    for i,m in ipairs(Motors) do index=i local t=os.clock() spawn() local d=os.clock()-t if d>slow then slow,name=d,m.name end place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) flow.protect=flow.time+3 frames(3)
      if not (rig.kit and rig.kit.v3) then miss[#miss+1]=m.name end
      v.speed=140 for q=1,40 do frames(1) end
      if v.x~=v.x then report("NaN",m.name) end
      if i%6==0 then task.wait() end
    end
    report("all cars",#Motors,"without a body",#miss,table.concat(miss," "),string.format("slowest build %.0f ms %s",slow*1000,name))
  end)
  guard("theft",function()
    local L=G.life if not L then report("no city life") return end
    index=1 G.homeIndex=1 spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) wait_(3) L.taught=true
    local before=player:GetAttribute("Cash")
    local stolen=0
    for round_=1,3 do
      -- on foot next to a street car
      exitAction=footAction v.speed=0 footAction() wait_(1)
      report("on foot",street.on)
      local a for _,c in ipairs(flow.cars) do if c.obj and not c.wreck and (not a or (c.x-v.x)^2+(c.z-v.z)^2<(a.x-v.x)^2+(a.z-v.z)^2) then a=c end end
      if not a then report("no street car near") return end
      a.velocity=0 a.cruise=0 near(Vector3.new(a.x+4,a.y,a.z)) wait_(.2)
      for _,c in ipairs(flow.cars) do if c.obj and not c.wreck and (not a.obj or (c.x-a.x)^2+(c.z-a.z)^2<1) then a=c end end
      near(Vector3.new(a.x+4,a.y,a.z)) flow.onHijack(a,a.obj) wait_(1.2)
      report("stolen",index,Motors[index].name,"hot",L.hot~=nil,L.hot and L.hot.plate,"price",L.hot and L.hot.price,"stars",player:GetAttribute("Wanted"),"panel",pg.NYDLife.Frame~=nil)
      player:SetAttribute("Wanted",0) wait_(1)
      report("route to",L.nav and L.nav.name or "none")
      -- drive around so that the server sees the distance
      for q=1,6 do place({x=R.origin-640+13,y=0,z=1200+q*200,yaw=math.pi}) flow.protect=flow.time+3 wait_(.9) end
      local shop,fence for _,s in ipairs(R.extra) do if s.id=="shop"..round_ then shop=s elseif s.id==(round_==2 and "fence2" or "fence1") then fence=s end end
      place({x=shop.p.X,y=0,z=shop.p.Z,yaw=0}) v.speed=0 player:SetAttribute("Wanted",0) wait_(1.2)
      report("at",shop.name,"action",L.action~=nil) if L.action then L.action() end wait_(3)
      report("plates",L.hot and L.hot.clean,"price now",L.hot and L.hot.price,"papers",L.hot and L.hot.legal,"route",L.nav and L.nav.name)
      if round_==3 and L.action2 then
        H.profile[me].cash=90000 L.action2() wait_(.3) L.action2() wait_(1)
        report("papers: owned",string.find(player:GetAttribute("Owned"),Motors[index].id,1,true)~=nil,"hidden",Motors[index].hidden,"garage",G.garageCount,"hot",L.hot~=nil)
      else
        place({x=fence.p.X,y=0,z=fence.p.Z,yaw=0}) v.speed=0 player:SetAttribute("Wanted",0) wait_(12)
        report("at",fence.name,"action",L.action~=nil,"stars",player:GetAttribute("Wanted"),"off",string.format("%.1f",math.sqrt((v.x-fence.p.X)^2+(v.z-fence.p.Z)^2)),"speed",math.floor(v.speed),"y",string.format("%.2f",v.y),"serial",v.serial,"visiting",visiting,"foot",street.on,"button",pg.NYDLife:FindFirstChildWhichIsA("Frame"):FindFirstChildWhichIsA("TextButton").Text) if L.action then L.action() end wait_(1.5)
        report("sold: cash",before,"->",player:GetAttribute("Cash"),"car now",Motors[index].name,"hot",L.hot~=nil)
      end
    end
  end)
  guard("race",function()
    local L=G.life if not L then report("no city life") return end
    H.profile[me].cash=20000
    for id=1,4 do
      index=1 for i,m in ipairs(Motors) do if m.name=="COUPE" then index=i end end spawn()
      local s for _,q in ipairs(R.extra) do if q.id=="race"..id then s=q end end
      place({x=s.p.X,y=0,z=s.p.Z,yaw=s.yaw}) v.speed=0 player:SetAttribute("Wanted",0) wait_(1.6)
      report("at",s.name,"action",L.action~=nil) if L.action then L.action() end wait_(1)
      local r=L.race if not r then report("race not started") break end
      wait_(1) local t0=os.clock() while not r.go and os.clock()-t0<9 do wait_(.2) end
      report("go",r.go,"rivals at",math.floor(r.rivals[1].s),math.floor(r.rivals[2].s),math.floor(r.rivals[3].s),"gates",#trial.gates)
      -- a good driver on the line of the track
      local T0_=os.clock() local pos=0 local n=0 local sp=40 local top=0
      while L.race==r and n<4200 do
        n+=1 local x,z,yaw,lim=module("Life").at(r.path,pos) sp=math.min(sp+1.2,lim*(id==1 and 1.04 or .8)) pos+=sp/30
        v.x,v.z,v.yaw,v.travel,v.speed=x,z,yaw,yaw,sp v.slide=0 v.y=0 render(1/30) if v.serial>0 then v.serial=0 v.front=0 v.crashComplete=false v.failed=false rig.serial=0 cameraMode=1 end
        top=math.max(top,r.rivals[1].velocity)
        if n%30==0 then task.wait() end
        if n==600 and id<=2 then for q=1,40 do task.wait(.5) end end
        if n%600==0 then report("  place",r.place,"player",math.floor(r.s),"rivals",math.floor(r.rivals[1].s),math.floor(r.rivals[2].s),math.floor(r.rivals[3].s),"of",math.floor(r.total)) end
      end
      report("finished after",string.format("%.0f s of driving",n/30),"race over",L.race==nil,"place",r.place,"fastest rival",math.floor(top),"rivals left in traffic",(function() local k=0 for _,a in ipairs(flow.cars) do if a.kind==9 then k+=1 end end return k end)())
      wait_(1) report("cash",player:GetAttribute("Cash"))
    end
  end)
  guard("spots",function()
    local L=G.life if not L then report("no city life") return end
    index=1 spawn() player:SetAttribute("Wanted",0)
    local cash0=player:GetAttribute("Cash")
    for _,s in ipairs(R.extra) do
      if s.kind=="radar" then
        local a,b=s.cross and 1 or 0,s.cross and 0 or 1
        place({x=s.p.X-a*90,y=0,z=s.p.Z-b*90,yaw=s.cross and math.pi/2 or math.pi}) flow.protect=flow.time+9 wait_(.4) flow.protect=flow.time+9
        for q=1,24 do v.speed=250 v.yaw=s.cross and math.pi/2 or math.pi v.travel=v.yaw v.x=s.p.X+a*(-90+q*8) v.z=s.p.Z+b*(-90+q*8) flow.protect=flow.time+9 frames(1) end wait_(.6)
      elseif s.kind=="drift" then
        place({x=s.p.X,y=0,z=s.p.Z,yaw=0}) flow.protect=flow.time+30 wait_(.4)
        for q=1,150 do v.x,v.z=s.p.X,s.p.Z v.speed=90 v.slide=.9 flow.protect=flow.time+9 G.life.tick(1/30) if q%20==0 then task.wait() end end
        v.slide=0 v.speed=0 wait_(2)
      end
    end
    wait_(1)
    local n1,n2=0,0 for _,k in pairs(L.saved.radar) do n1+=k end for _,k in pairs(L.saved.drift) do n2+=k end
    report("radar stars",n1,"drift stars",n2,"cash",cash0,"->",player:GetAttribute("Cash"))
    -- fishing
    local s for _,q in ipairs(R.extra) do if q.kind=="fish" then s=q break end end
    place({x=s.p.X-30,y=0,z=s.p.Z,yaw=0}) v.speed=0 wait_(1) footAction() wait_(1) near(s.p+Vector3.new(0,1,0)) wait_(.6)
    report("at the pier on foot",street.on,"action",L.action~=nil)
    for k=1,3 do
      if L.action then L.action() end
      local got=me and H and nil
      local t=os.clock() while os.clock()-t<11 do wait_(.2) if string.find(pg.NYDLife:FindFirstChildWhichIsA("Frame"):FindFirstChildWhichIsA("TextButton",true).Text or "","x") then end if L.biting and L.biting() then break end end
      local before=player:GetAttribute("Cash") if L.action then L.action() end wait_(.8) report("fish",k,"cash",before,"->",player:GetAttribute("Cash"))
      wait_(1.6)
    end
    -- parachute
    for id=1,2 do
      local j for _,q in ipairs(R.extra) do if q.id=="jump"..id then j=q end end
      near(j.door.Position+Vector3.new(0,1,0)) wait_(.3)
      for prompt,f in pairs(prompts) do if prompt.ActionText=="Подняться наверх" and prompt.ObjectText==j.name then f(me) end end wait_(.5)
      local c=player.Character local hrp=c.HumanoidRootPart
      report(j.name,"on the platform y",math.floor(hrp.Position.Y),"jump",L.jump)
      wait_(6.5) hrp.CFrame=j.platform*CFrame.new(0,-20,-40) hrp.AssemblyLinearVelocity=Vector3.new(0,-90,0) wait_(.2)
      report("can open",L.canOpen) if L.action then L.action() end
      frames(10) report("chute",workspace:FindFirstChild("NYDChute")~=nil,"fall speed",math.floor(hrp.AssemblyLinearVelocity.Y))
      hrp.CFrame=CFrame.new(j.target+Vector3.new(5,3,3)) hrp.AssemblyLinearVelocity=Vector3.zero wait_(1)
      local cash1=player:GetAttribute("Cash") report("landed: chute gone",workspace:FindFirstChild("NYDChute")==nil,"cash",cash1)
      wait_(8.5)
    end
  end)
  guard("footreal",function()
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) v.speed=0 wait_(.8)
    local ch=player.Character
    footAction() wait_(1) report("left the car:",street.on,player:GetAttribute("OnFoot"),"at",math.floor((ch:GetPivot().Position-Vector3.new(v.x,v.y,v.z)).Magnitude),"studs")
    local pr=H.profile[me] pr.cash=700000 local had={} for id in pairs(pr.owned) do had[id]=true end
    local names={}
    for prompt in pairs(prompts) do names[#names+1]=(prompt.ActionText or "").."/"..(prompt.ObjectText or "") end table.sort(names)
    report("prompts",#names,table.concat(names," ; "):sub(1,1500))
    local tried=0
    for prompt,f in pairs(prompts) do
      local at=prompt.Parent and (prompt.Parent:IsA("Attachment") and prompt.Parent.WorldPosition or prompt.Parent:IsA("BasePart") and prompt.Parent.Position)
      if at then
        near(at+Vector3.new(2,0,2)) tried+=1
        local ok,e=pcall(function() task.spawn(f,me) end) if not ok then note("PROMPT "..prompt.ActionText.." "..tostring(e)) end
        wait_(.25)
        if string.find(prompt.ObjectText or "","%$") or string.find(prompt.ActionText or "","Купить") then pcall(function() task.spawn(f,me) end) wait_(.2) end
      end
      if os.clock()-T0>170 then report("prompt time limit") break end
    end
    local got={} for id in pairs(pr.owned) do if not had[id] then got[#got+1]=id end end table.sort(got)
    report("bought",#got,table.concat(got," "))
    report("prompts used",tried,"apartment",player:GetAttribute("InApartment"),"store",player:GetAttribute("InStore"),"cash",player:GetAttribute("Cash"))
    player:SetAttribute("InApartment",false) player:SetAttribute("InStore",false)
    near(Vector3.new(v.x+6,v.y,v.z)) wait_(.4) footAction() wait_(.6) report("back:",street.on)
  end)
  guard("stolen",function()
    for i,m in ipairs(Motors) do
      index=i spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) v.speed=0 wait_(.5)
      footAction() wait_(.5) local out=street.on player:GetAttribute("OnFoot")
      if out then near(Vector3.new(v.x+6,v.y,v.z)) wait_(.2) footAction() wait_(.4) end
      report("car",i,m.name,m.title,"kit",rig.kit and rig.kit.name or "NONE","got out",out,"back",not street.on)
    end
  end)
  guard("cops",function()
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) player:SetAttribute("Wanted",4)
    local most,kit=0,"" local shown=0
    for q=1,900 do v.speed=60 v.yaw=math.pi v.travel=math.pi v.x=R.origin-640+13 flow.protect=flow.time+3 if v.z>3900 then v.z=1300 end frames(1,1/30,10)
      most=math.max(most,#street.cops) if street.cops[1] then kit=street.cops[1].model:GetAttribute("Kit") or "?" shown=0 for _,l in ipairs(street.cops[1].lights) do if l.part.Transparency<.5 then shown+=1 end end end end
    report("police cars chasing: most",most,"body",kit,"lights on",shown) player:SetAttribute("Wanted",0) frames(60) report("after the chase",#street.cops)
  end)
  guard("timed",function() toGarage() frames(4) command("test") frames(20) command("load") frames(20) command("garage") frames(5) end)
  report(string.format("done %.0fs, last part avg %.1f ms worst %.0f ms",os.clock()-T0,total/math.max(count,1)*1000,worst*1000))
end
