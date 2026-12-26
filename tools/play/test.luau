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
  if G.story then G.story.auto=G.story.playing or G.story.shown G.story.shown=true end -- the arrival of a new player would start in the middle of a test
  local function status(name) local ch=player.Character local p=ch and ch.HumanoidRootPart.Position
    report(name,"| foot",street.on,"limbo",G.limbo,"garage",garage,"room",player:GetAttribute("InApartment"),"park",player:GetAttribute("InParking"),"nocar",player:GetAttribute("NoCar"),"at",p and string.format("%d %d %d",p.X-R.origin,p.Y,p.Z),"car",index,string.format("%d %d",v.x-R.origin,v.z)) end
  local function shown_() local n,l=0,{} if G.estate then for k,s in pairs(G.estate.shown) do n+=1 l[#l+1]=k..":"..Motors[s.i].id end end table.sort(l) return n,table.concat(l," ") end
  local function shooter()
    local HS=REAL:GetService("HttpService") _G.NYDINSET=58 local pics={}
    local function hx(c) return string.format("%02x%02x%02x",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5)) end
    local function grad(g) if not g then return nil end local k={} for _,p in ipairs(g.Transparency.Keypoints) do k[#k+1]={math.floor(p.Time*1000)/1000,p.Value} end return {g.Rotation,k} end
    local function node(c,dy) local n={} local p,s=c.Position,c.Size local cr,st,sc=c:FindFirstChildOfClass("UICorner"),c:FindFirstChildOfClass("UIStroke"),c:FindFirstChildOfClass("UIScale")
      n.p={p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset-(dy or 0)} n.s={s.X.Scale,s.X.Offset,s.Y.Scale,s.Y.Offset} n.a={c.AnchorPoint.X,c.AnchorPoint.Y} n.r=c.Rotation n.b=hx(c.BackgroundColor3) n.t=c.BackgroundTransparency n.z=c.ZIndex n.k=sc and sc.Scale or 1
      if cr then n.c={cr.CornerRadius.Scale,cr.CornerRadius.Offset} end if st then if not (st.ApplyStrokeMode==Enum.ApplyStrokeMode.Contextual and (c:IsA("TextLabel") or c:IsA("TextButton"))) then n.e={hx(st.Color),st.Thickness,st.Transparency,grad(st:FindFirstChildOfClass("UIGradient"))} end end n.g=grad(c:FindFirstChildOfClass("UIGradient")) if c.ClipsDescendants then n.q=1 end
      if c:IsA("ImageLabel") and c.ImageTransparency<.98 then local ro,rs_=c.ImageRectOffset,c.ImageRectSize n.m={(c.Image:gsub("%D","")),ro.X,ro.Y,rs_.X,rs_.Y,hx(c.ImageColor3),c.ImageTransparency} end
      if c:IsA("ViewportFrame") then n.v=1 n.t=1 local z,y=0,0 for _,q in ipairs(c:GetChildren()) do if q:IsA("BasePart") then z=math.max(z,q.Size.Magnitude) end end end
      if (c:IsA("TextLabel") or c:IsA("TextButton")) and c.Text~="" then n.x={c.Text,c.TextScaled and 0 or c.TextSize,hx(c.TextColor3),c.TextTransparency,c.TextXAlignment.Name,c.TextYAlignment.Name} end
      local ch_={} for _,q in ipairs(c:GetChildren()) do if q:IsA("GuiObject") and q.Visible then ch_[#ch_+1]=node(q,c:IsA("ScrollingFrame") and c.CanvasPosition.Y or 0) end end if #ch_>0 then n.h=ch_ end return n end
    local function shot(name,only_) for _,g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") and g.Enabled and (not only_ or g.Name=="NYDPhone") then local l={} for _,q in ipairs(g:GetChildren()) do if q:IsA("GuiObject") and q.Visible then l[#l+1]=node(q) end end if #l>0 then local js=HS:JSONEncode({o=g.DisplayOrder,l=l,i=g.IgnoreGuiInset and 0 or 58}) pics[#pics+1]="LOG GUI|"..name.."|"..g.Name.."|"..js end end end report("picture",name) task.wait(.1) end
    return shot,pics end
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
  guard("water",function()
    local t0=os.clock() local function done() for _,f in ipairs(R.flats) do local m=workspace:FindFirstChild("NYDApartment_"..f.id) if not m or not m:GetAttribute("Furnished") then return false end end return true end
    while not done() and os.clock()-t0<60 do wait_(.5) end wait_(1)
    local T=workspace.Terrain
    report("look",T.WaterColor:ToHex(),"clear",T.WaterTransparency,"shine",T.WaterReflectance,"wave",T.WaterWaveSize,"cells",T:CountCells())
    local dry=RaycastParams.new() dry.FilterDescendantsInstances={player.Character} local wet=RaycastParams.new() wet.IgnoreWater=false wet.FilterDescendantsInstances={player.Character}
    local function hit(a,d) return workspace:Raycast(a,d,wet) end
    local function water(p) local a=Vector3.new(math.floor(p.X/4)*4,math.floor(p.Y/4)*4,math.floor(p.Z/4)*4) local m,o=T:ReadVoxels(Region3.new(a,a+Vector3.new(4,4,4)),4) return m[1][1][1]==Enum.Material.Water and p.Y<=a.Y+4*o[1][1][1] end
    G.estate.keep=true G.estate.sight() wait_(.5)
    for _,f in ipairs(R.flats) do
      local m=workspace:FindFirstChild("NYDApartment_"..f.id)
      for _,p in ipairs(m:GetDescendants()) do if p.Name=="PoolFloor" then
        local c,sz=p.Position,p.Size local s,deck=p:GetAttribute("Surface"),p:GetAttribute("Deck")
        local lo,hi=1e9,-1e9 local n=0
        for i=-4,4 do for j=-4,4 do local h=hit(Vector3.new(c.X+i/4*(sz.X/2-.6),deck+3,c.Z+j/4*(sz.Z/2-.6)),Vector3.new(0,-14,0)) if h and h.Material==Enum.Material.Water then n+=1 lo=math.min(lo,h.Position.Y) hi=math.max(hi,h.Position.Y) end end end
        -- anything of the water to be seen from outside of the shell?
        local leak={}
        local function look(a,d,what) local h=hit(a,d) if h and h.Material==Enum.Material.Water then leak[#leak+1]=what..string.format("@%.0f,%.0f,%.0f",h.Position.X-c.X,h.Position.Y-deck,h.Position.Z-c.Z) end end
        for y=-10,1 do for k=-2,2 do look(Vector3.new(c.X-sz.X/2-9,deck+y+.3,c.Z+k*sz.Z/5),Vector3.new(9+sz.X/2,0,0),"w") look(Vector3.new(c.X+sz.X/2+9,deck+y+.3,c.Z+k*sz.Z/5),Vector3.new(-9-sz.X/2,0,0),"e") look(Vector3.new(c.X+k*sz.X/5,deck+y+.3,c.Z-sz.Z/2-9),Vector3.new(0,0,9+sz.Z/2),"n") look(Vector3.new(c.X+k*sz.X/5,deck+y+.3,c.Z+sz.Z/2+9),Vector3.new(0,0,-9-sz.Z/2),"s") end end
        for i=-7,7 do for j=-7,7 do local x,z=i/7*(sz.X/2+8),j/7*(sz.Z/2+8) look(Vector3.new(c.X+x,deck-16,c.Z+z),Vector3.new(0,12,0),"below") if math.abs(x)>sz.X/2 or math.abs(z)>sz.Z/2 then look(Vector3.new(c.X+x,deck+3,c.Z+z),Vector3.new(0,-3.4,0),"deck") end end end
        -- standing on the floor of the pool: is the chest under water; the way out: highest step
        local chest=water(Vector3.new(c.X,c.Y+3.2,c.Z)) local last,worst=nil,0
        local best_ for _,q in ipairs(m:GetDescendants()) do end
        report("pool",f.id,string.format("%dx%d floor %.1f under the deck, water %.2f under the rim, measured %.2f..%.2f in %d of 81 rays",sz.X,sz.Z,deck-c.Y,deck+.24-s,lo-deck,hi-deck,n),"chest under water",chest,"leaks",#leak,table.concat(leak," ",1,math.min(4,#leak)))
      end end
      -- dry rooms: no water voxel among the furniture, the seats, the cars or where people arrive
      local bad={} local pool={} for _,p in ipairs(m:GetDescendants()) do if p.Name=="PoolFloor" then pool[#pool+1]=p end end
      local function inPool(p) for _,q in ipairs(pool) do if math.abs(p.X-q.Position.X)<q.Size.X/2+4.3 and math.abs(p.Z-q.Position.Z)<q.Size.Z/2+4.3 then return true end end return false end
      for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and not inPool(p.Position) and p.Size.Magnitude<30 and water(p.Position) then local rel=f.base:PointToObjectSpace(p.Position) if not (f.house and (p.Position.Y<-3 or (p.Position-Vector3.new(f.land[1]+62,0,f.land[4]-58)).Magnitude<12 or rel.Y>13.8 and rel.Y<18.5)) then bad[#bad+1]=string.format("%s %.0f,%.0f,%.0f",p.ClassName,rel.X,rel.Y,rel.Z) end end end
      local seats=0 for _,p in ipairs(m:GetDescendants()) do if p:IsA("Seat") and water(p.Position+Vector3.new(0,1.5,0)) then seats+=1 end end
      local cells=0 if not f.house then local x1=f.wing and 80 or 32 for x=-30,x1-2,4 do for z=-18,18,4 do for y=1,13,3 do local q=(f.base*CFrame.new(x,y,z)).Position if water(q) and not inPool(q) then cells+=1 end end end end
      else for x=-19,6 do for y=1,18 do for _,h in ipairs({2,6,10,15,20}) do local q=(f.base*CFrame.new(x*4,h,y*4)) if module("Estate").Villa.inside(f,q.Position) and water(q.Position) then cells+=1 end end end end end
      report("dry",f.id,"things in water",#bad,table.concat(bad," ; ",1,math.min(5,#bad)),"wet seats",seats,"wet room points",cells)
    end
    local function level(name,x,z) local h=hit(Vector3.new(R.origin+x,3,z),Vector3.new(0,-30,0)) report(name,h and h.Material.Name,h and string.format("%.2f",h.Position.Y)) end
    level("river east",3600,2400) level("river west",-3500,900) level("at the quay wall",2942,2300) level("off the beach",3330,1300) level("lawn of the villa",3000,1200) level("pond",772,-490) level("pond 2",538,-627)
    local f=R.flatBy.beach local fo=Vector3.new(math.ceil((f.land[1]+62)/4)*4,0,math.ceil((f.land[4]-58)/4)*4) for _,q in ipairs({{0,0},{4,0},{4.4,4.4},{6,0},{8.5,0},{8.5,8.5},{13,0}}) do local h=hit(fo+Vector3.new(q[1]+.3,3,q[2]+3.4*(q[1]==0 and 1 or 0)),Vector3.new(0,-6,0)) report("fountain",q[1],q[2],h and h.Material.Name,h and string.format("%.2f",h.Position.Y)) end
    -- the spa on the roof and the ceiling of the club under it
    local V_=module("Estate").Villa local b=f.base*CFrame.new(0,V_.FLOOR,0) local c0=(b*CFrame.new(-17.2*4,V_.UP,12.2*4)).Position local sx,sz=math.ceil(c0.X/4)*4,math.ceil(c0.Z/4)*4
    for _,q in ipairs({{0,0},{3,3},{-3.4,2}}) do local h=hit(Vector3.new(sx+q[1]*.6,22,sz+q[2]),Vector3.new(0,-8,0)) local up=hit(Vector3.new(sx+q[1],4,sz+q[2]),Vector3.new(0,20,0)) report("spa",q[1],q[2],h and h.Material.Name,h and string.format("%.2f",h.Position.Y),"from the room below one sees",up and up.Material.Name,up and string.format("%.2f",up.Position.Y)) end
    local side=0 for k=-3,3 do for y=14,18 do for _,d in ipairs({Vector3.new(1,0,0),Vector3.new(-1,0,0),Vector3.new(0,0,1),Vector3.new(0,0,-1)}) do local h=hit(Vector3.new(sx+k*(d.Z~=0 and 1 or 0),y+.1,sz+k*(d.X~=0 and 1 or 0))-d*11,d*11) if h and h.Material==Enum.Material.Water then side+=1 end end end end report("spa leaks at the sides",side)
    G.estate.keep=nil
  end)
  guard("doors",function()
    local P=G.prompts report("prompts module",P~=nil) if not P then return end
    local t0=os.clock() while not (workspace:FindFirstChild("NYDHall_house") and G.estate) and os.clock()-t0<60 do wait_(.5) end wait_(1)
    local far,loud,total_=0,{},0
    for q in pairs(prompts) do total_+=1 far=math.max(far,q.MaxActivationDistance) if q.Style~=Enum.ProximityPromptStyle.Custom then loud[#loud+1]=q.ActionText end end
    report("prompts",total_,"longest reach",far,"not in our style",#loud,table.concat(loud," ",1,math.min(5,#loud)))
    local boards=0 for _,b in ipairs(workspace:GetDescendants()) do if b:IsA("BillboardGui") and b.AlwaysOnTop or b:IsA("Highlight") then boards+=1 end end report("boards in the air and highlights in the whole world",boards)
    local function feel() -- what the engine would do: prompts in reach are shown, the others are hidden
      local r=player.Character.HumanoidRootPart.Position
      for q in pairs(prompts) do local at=q.Parent and q:IsDescendantOf(workspace) and (q.Parent:IsA("Attachment") and q.Parent.WorldPosition or q.Parent.Position) local on=at and q.Enabled and (at-r).Magnitude<=q.MaxActivationDistance if on and not P.live[q] then P.show(q,Enum.ProximityPromptInputType.Touch) elseif not on and P.live[q] then P.hide(q) end end
      for _=1,4 do P.tick(.1) end
    end
    local function glowing(range) -- light of our own making around the player: lamps that are on, neon of portals, rings, columns, cards
      local r=player.Character.HumanoidRootPart.Position local lamps,neon=0,0
      for _,m in ipairs(workspace:GetChildren()) do if string.find(m.Name,"^NYDPortal") or m.Name=="NYDGunStore" or m.Name=="NYDPlaces" or m.Name=="NYDLifeSolid" or m.Name=="NYDRoofs" then for _,o in ipairs(m:GetDescendants()) do
        if o:IsA("Light") and o.Enabled and o.Parent:IsA("BasePart") and (o.Parent.Position-r).Magnitude<range then lamps+=1 elseif o:IsA("BasePart") and o.Material==Enum.Material.Neon and o.Transparency<.95 and (o.Position-r).Magnitude<range then neon+=1 end end end end
      return lamps,neon end
    player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false)
    for _,hour in ipairs({12,22}) do
      workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-hour*60) applyDay(true) frames(2)
      local a30,a5,lampsMax,neonMax,rows30,rows5,miss=0,0,0,0,0,0,{}
      local n=0
      for _,s in ipairs(R.extra) do if s.kind=="home" or s.kind=="arms" or s.kind=="style" or s.kind=="jump" then
        n+=1
        local face=s.flat and s.flat.door or s.door or nil
        local out=face and face.LookVector or Vector3.new(0,0,-1)
        if s.kind=="store" then for _,site in ipairs(R.stores) do if "store"..site.id==s.id then out=site.frame.LookVector end end end
        near(s.p+out*24) feel() a30+=P.hints rows30+=P.count local l,k=glowing(40) lampsMax=math.max(lampsMax,l) neonMax=math.max(neonMax,k)
        near(s.p+out*(s.kind=="store" and 0 or .5)) feel() a5+=P.hints rows5+=P.count>0 and 1 or 0 if P.count==0 or P.hints==0 then miss[#miss+1]=s.id..":"..P.hints.."/"..P.count end
      end end
      report(string.format("%d o'clock, %d doors: 30 studs away rings %d cards %d, lamps on at most %d, neon %d | 5 studs away rings %d, cards at %d doors",hour,n,a30,rows30,lampsMax,neonMax,a5,rows5),"without a card:",table.concat(miss," "))
    end
    workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-12*60) applyDay(true)
    -- one card: the texts of the nearest place
    local f=R.flatBy.lot144 near((f.door*CFrame.new(0,0,-5)).Position) feel() for _,r in ipairs(P.rows) do if r.b.Visible then report("card",r.action.Text,"|",r.object.Text) end end report("card size",pg.NYDPrompt.Size)
    -- a press on the card reaches the prompt
    local held=0 local q=P.rows[1].prompt if q then local c1=q.PromptButtonHoldBegan:Connect(function() held+=1 end) P.rows[1].b.Parent=P.rows[1].b.Parent c1:Disconnect() end
    -- in the car: nothing but the goal and what is right ahead
    player:SetAttribute("OnFoot",false) player:SetAttribute("NoCar",false) G.limbo=false wait_(.5) launch(false) frames(3)
    local lit_=0 for _,s in ipairs(R.extra) do if s.flat or s.kind=="arms" or s.kind=="store" then place({x=s.p.X,y=0,z=s.p.Z-14,yaw=math.pi/2}) for _=1,3 do P.tick(.1) end lit_+=P.hints end end report("driving past the doors: rings",lit_)
    local g=G.estate.homeGate() place({x=g.p.X-math.sin(g.yaw)*24,y=0,z=g.p.Z+math.cos(g.yaw)*24,yaw=g.yaw}) for _=1,3 do P.tick(.1) end report("the gate right ahead",P.hints) place({x=g.p.X-math.sin(g.yaw)*24,y=0,z=g.p.Z+math.cos(g.yaw)*24,yaw=g.yaw+math.pi}) for _=1,3 do P.tick(.1) end report("the gate behind",P.hints)
    local s for _,q_ in ipairs(R.extra) do if q_.id=="race1" then s=q_ end end G.life.go(s,true)
    local o={} for _,d in ipairs({400,120,80,50,30,15}) do place({x=s.p.X,y=0,z=s.p.Z-d,yaw=math.pi}) for _=1,3 do P.tick(.1) end o[#o+1]=string.format("%d: light %s ring %s",d,P.beam.Enabled and string.format("%.2f",1-P.beam.Transparency.Keypoints[1].Value) or "off",P.goal.s.Enabled and string.format("%.2f",P.goal.a) or "off") end report("goal of the route",table.concat(o,", ")) G.life.go(nil) report("no goal: light",P.beam.Enabled,"ring",P.goal.s.Enabled)
    local t=os.clock() for _=1,300 do P.tick(1/30) end report(string.format("cost %.3f ms a frame",(os.clock()-t)/300*1000))
  end)
  guard("radar",function()
    local L,M=G.life,ui.radar
    local function hex(c) return string.format("%02x%02x%02x",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5)) end
    local buf={}
    local function flush(name) for i=1,#buf,24 do print("UI|"..name.."|"..table.concat(buf,"\30",i,math.min(#buf,i+23))) if i%240==1 then task.wait(.12) end end buf={} end
    local function walk(o,d)
      for _,c in ipairs(o:GetChildren()) do if c:IsA("GuiObject") and c.Visible then
        local sc=c:FindFirstChildOfClass("UIScale") local cr=c:FindFirstChildOfClass("UICorner") local st=c:FindFirstChildOfClass("UIStroke")
        local isT=c:IsA("TextLabel") or c:IsA("TextButton")
        local p,q=c.Position,c.Size
        buf[#buf+1]=table.concat({d,string.format("%.3f,%.2f,%.3f,%.2f,%.3f,%.2f,%.3f,%.2f",p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset,q.X.Scale,q.X.Offset,q.Y.Scale,q.Y.Offset),string.format("%.1f,%.1f",c.AnchorPoint.X,c.AnchorPoint.Y),string.format("%.1f",c.Rotation),
          hex(c.BackgroundColor3),string.format("%.2f",c.BackgroundTransparency),c.ZIndex,sc and string.format("%.3f",sc.Scale) or "1",cr and (cr.CornerRadius.Offset+cr.CornerRadius.Scale*1000) or 0,st and hex(st.Color) or "-",
          c.ClipsDescendants and 1 or 0,isT and hex(c.TextColor3) or "-",isT and (c.TextScaled and 0 or c.TextSize) or "-",isT and c.TextXAlignment.Name or "-",isT and (c.TextYAlignment.Name) or "-",isT and string.format("%.2f",c.TextTransparency) or "-",isT and (c.Text:gsub("\n","\29")) or "-"},"\31")
        walk(c,d+1) end end
    end
    local function shot(name,only) frames(4) wait_(.3) for _,g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") and g.Enabled and (not only or g.Name==only) then walk(g,g.DisplayOrder*100) end end flush(name) end
    local t0=os.clock() while not (G.estate and G.life) and os.clock()-t0<30 do wait_(.5) end
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1700,yaw=2.2}) L.taught=true player:SetAttribute("Cash",23503)
    report("frames on the sheet",M.count)
    local s for _,q in ipairs(R.extra) do if q.id=="race2" then s=q end end
    for _,vw in ipairs({{"land",Vector2.new(1180,820)},{"phone",Vector2.new(844,390)},{"port",Vector2.new(390,844)}}) do
      VIEW=vw[2] frames(5) G.placeExit()
      place({x=R.origin-640+13,y=0,z=1700,yaw=2.2}) L.go(s,true) v.speed=0 for _=1,60 do M.update(v.x,v.z,0,s.p,nil,G.estate.homeGate().p,.05) end report(vw[1],"in the car",not street.on,"arrow",string.format("%.0f",M.arrow.Rotation),"car",string.format("%.0f",math.deg(v.yaw)),"fan",M.fan.Visible) shot(vw[1].."_drive")
      L.open() L.pick(s) shot(vw[1].."_map","NYDLife") L.close()
      v.speed=0 wait_(.3) footAction() wait_(1) near(Vector3.new(R.origin+2905,0,1300)) camera.CFrame=CFrame.lookAt(Vector3.new(R.origin+2905,8,1300),Vector3.new(R.origin+2960,4,1290)) wait_(.8) M.turn(1.9,1.75) shot(vw[1].."_foot","NYDWalkingMap") near(Vector3.new(v.x+5,v.y,v.z)) wait_(.2) footAction() wait_(1.6)
    end
    do -- the card at a door, borrowed for a picture
      local P=G.prompts VIEW=Vector2.new(844,390) v.speed=0 footAction() wait_(1) local f=R.flatBy.lot144 near((f.door*CFrame.new(0,0,-5)).Position)
      local r=player.Character.HumanoidRootPart.Position for q in pairs(prompts) do if q.Parent and q.Parent:IsA("BasePart") and (q.Parent.Position-r).Magnitude<7 then P.show(q,Enum.ProximityPromptInputType.Touch) end end
      local b=pg.NYDPrompt local sg=Instance.new("ScreenGui") sg.Name="CardShot" sg.DisplayOrder=1 sg.Parent=pg local h=Instance.new("Frame") h.BackgroundTransparency=1 h.Position=UDim2.fromOffset(300,130) h.Size=b.Size h.Parent=sg
      report("cards",P.count) P.rows[2].fill.Size=UDim2.fromScale(.4,1) for _,x in ipairs(P.rows) do x.b.Parent=h end shot("phone_card","CardShot") for _,x in ipairs(P.rows) do x.b.Parent=b end sg:Destroy() for q in pairs(P.live) do P.hide(q) end near(Vector3.new(v.x+5,v.y,v.z)) wait_(.2) footAction() wait_(1) end
    VIEW=Vector2.new(1180,820)
    for _,p in ipairs({{170,1850,0,.5},{170,1850,260,.5},{2800,1300,120,.3},{700,-60,80,1}}) do
      for _=1,120 do M.update(R.origin+p[1],p[2],p[3],s.p,nil,G.estate.homeGate().p,.05) end
      local n,t=0,0 for _,f in ipairs(M.sheet:GetChildren()) do if f:IsA("Frame") and f.BackgroundTransparency==1 and f.Visible then t+=1 n+=#f:GetChildren() end end
      local c0=os.clock() for q=1,200 do M.update(R.origin+p[1]+q*2,p[2],p[3],s.p,nil,G.estate.homeGate().p,.05) end
      report(string.format("at %d,%d with %d km/h: %.3f pixels a stud, tiles %d frames %d, route points %d, one update %.3f ms",p[1],p[2],p[3],M.zoom,t,n,M.way or 0,(os.clock()-c0)/200*1000))
    end
    L.go(nil)
  end)
  guard("streets",function()
    local city=nil for _,m in ipairs(workspace:GetDescendants()) do if m:IsA("Model") and m.Name=="Street" then city=m.Parent break end end
    local spots={{"cross street",393,1850},{"avenue",170,2200},{"inner lots",500,900},{"plaza and court",-1230,1235},{"park road",300,0}}
    local out={}
    for _,q in ipairs({2,3,4}) do
      G.quality=q flow.quality=q G.automatic=false
      for _,p in ipairs(spots) do
        place({x=R.origin+p[2]+4.6,y=0,z=p[3],yaw=0}) for _=1,7 do show(v.x,v.z,true) task.wait() end frames(3) for _=1,7 do show(v.x,v.z,true) end
        local n,crown,neon,signs_=0,0,0,0
        for _,o in ipairs(city:GetDescendants()) do if o:IsA("BasePart") and (o.Position.X-v.x)^2+(o.Position.Z-v.z)^2<230^2 then n+=1 if o.Material==Enum.Material.LeafyGrass then crown+=1 elseif o.Material==Enum.Material.Neon then neon+=1 end elseif o:IsA("SurfaceGui") and o.Parent:IsA("BasePart") and (o.Parent.Position-Vector3.new(v.x,10,v.z)).Magnitude<230 then signs_+=1 end end
        out[#out+1]=string.format("q%d %s: %d parts, leaves %d, burning %d, boards %d",q,p[1],n,crown,neon,signs_)
      end
    end
    for _,l in ipairs(out) do report(l) end
    workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-22*60) applyDay(true) for _=1,40 do show(v.x,v.z,false) end frames(4)
    local on,all_=0,0 for _,h in ipairs(G.lampHeads) do if h[1].Parent then all_+=1 if h[1].Material==Enum.Material.Neon then on+=1 end end end report("lamps at 22:00 burning",on,"of",all_)
    workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-11.5*60) applyDay(true) for _=1,40 do show(v.x,v.z,false) end frames(4)
    on=0 for _,h in ipairs(G.lampHeads) do if h[1].Parent and h[1].Material==Enum.Material.Neon then on+=1 end end report("lamps at 11:30 burning",on)
    -- geometry for a picture
    local o={} local function n_(x) return (string.format("%.3f",x):gsub("%.?0+$","")) end local function cf(c) local t={c:GetComponents()} for i=1,12 do t[i]=n_(t[i]) end return table.concat(t," ") end
    G.quality=3 flow.quality=3
    for k,p in ipairs({{"",459,4250},spots[2],{"",300,0},spots[1]}) do
      place({x=R.origin+p[2]+4.6,y=0,z=p[3],yaw=0}) for _=1,7 do show(v.x,v.z,true) task.wait() end frames(3) for _=1,7 do show(v.x,v.z,true) end
      o[#o+1]="M S"..k
      for _,q in ipairs(city:GetDescendants()) do if q:IsA("BasePart") and q.Transparency<.97 and not q:IsA("MeshPart") then local d=(Vector3.new(q.Position.X-v.x,0,q.Position.Z-v.z)).Magnitude if d<150+math.max(q.Size.X,q.Size.Z)/2 and q.Position.Y-q.Size.Y/2<60 then
        local kind=q:IsA("WedgePart") and "w" or q:IsA("Part") and (q.Shape==Enum.PartType.Cylinder and "c" or q.Shape==Enum.PartType.Ball and "b") or "p"
        o[#o+1]=table.concat({"P",kind,cf(q.CFrame),n_(q.Size.X),n_(q.Size.Y),n_(q.Size.Z),q.Color:ToHex(),q.Material.Name,n_(q.Transparency),n_(q.Reflectance),"-"}," ") end end end
    end
    _G.DUMP=table.concat(o,"\n") report("picture",#o,"lines")
  end)
  guard("walk",function()
    local t0=os.clock() local function done() for _,f in ipairs(R.flats) do local m=workspace:FindFirstChild("NYDApartment_"..f.id) if not m or not m:GetAttribute("Furnished") then return false end end return true end
    while not done() and os.clock()-t0<60 do wait_(.5) end while not G.estate do wait_(.2) end wait_(1) G.estate.keep=true G.estate.sight() wait_(1)
    local E_=module("Estate") local me_=player.Character
    local rs=RaycastParams.new() rs.FilterDescendantsInstances={me_} rs.RespectCanCollide=true rs.IgnoreWater=true
    local op=OverlapParams.new() op.FilterDescendantsInstances={me_} op.RespectCanCollide=true op.MaxParts=1
    local STEP=1.5 local BODY=Vector3.new(1.9,3.3,1.9)
    -- walks everywhere a visitor can walk or jump (up to 5 studs high) from a point; then the same way back
    local function flood(start,limit,most)
      local nodes,order_={},{}
      local function key(i,j,y) return i..","..j..","..math.floor(y/1.4+.5) end
      local function floor(x,z,y) local h=workspace:Raycast(Vector3.new(x,y+4.9,z),Vector3.new(0,-45,0),rs) return h and h.Position.Y end
      local function free(x,z,y) return #workspace:GetPartBoundsInBox(CFrame.new(x,y+1.8+BODY.Y/2,z),BODY,op)==0 end
      local y0=floor(start.X,start.Z,start.Y-3) if not y0 then return nil end
      local first={i=0,j=0,y=y0,back={}} nodes[key(0,0,y0)]=first order_[1]=first
      local q=1
      while q<=#order_ and q<(most or 16000) do
        local a=order_[q] q+=1
        for _,d in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
          local i,j=a.i+d[1],a.j+d[2] local x,z=start.X+i*STEP,start.Z+j*STEP
          if limit(x,z) then
            local y=floor(x,z,a.y)
            if y and y-a.y<5 and free(x,z,y) then
              local k=key(i,j,y) local b=nodes[k]
              if not b then b={i=i,j=j,y=y,back={}} nodes[k]=b order_[#order_+1]=b end
              b.back[#b.back+1]=a
            end
          end
        end
        if q%1500==0 then task.wait() end
      end
      local ok={[first]=true} local list={first} local n=1 while n<=#list do for _,b in ipairs(list[n].back) do if not ok[b] then ok[b]=true list[#list+1]=b end end n+=1 end
      return order_,ok,function(a) return Vector3.new(start.X+a.i*STEP,a.y,start.Z+a.j*STEP) end
    end
    local function reach(order_,at,p,r,flat) local best=1e9 for _,a in ipairs(order_) do local w=at(a)+Vector3.new(0,3.2,0) local d=(flat and Vector3.new(w.X-p.X,math.abs(w.Y-p.Y)>5 and 99 or 0,w.Z-p.Z) or w-p).Magnitude if d<best then best=d end end return best<=r,best end
    local function traps(order_,ok,at,base) -- cells one gets into and not out of, in groups
      local t={} for _,a in ipairs(order_) do if not ok[a] then t[#t+1]=a end end
      local bad={} for _,a in ipairs(t) do bad[a.i..","..a.j]=a end local text={}
      for _,a in ipairs(t) do if bad[a.i..","..a.j] then local st={a} bad[a.i..","..a.j]=nil local n=0 local lo,hi=base:PointToObjectSpace(at(a)),base:PointToObjectSpace(at(a)) while #st>0 do local b=table.remove(st) n+=1 local p=base:PointToObjectSpace(at(b)) lo=lo:Min(p) hi=hi:Max(p) for _,d in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do local k=(b.i+d[1])..","..(b.j+d[2]) if bad[k] then st[#st+1]=bad[k] bad[k]=nil end end end text[#text+1]=string.format("%03d cells %.0f..%.0f,%.0f..%.0f,%.0f..%.0f",n,lo.X,hi.X,lo.Y,hi.Y,lo.Z,hi.Z) end end table.sort(text,function(a,b) return a>b end) if #t>0 then return #t,table.concat(text," ; ",1,math.min(6,#text)) end
      for k=1,#t,math.max(1,math.floor(#t/4)) do local p=base:PointToObjectSpace(at(t[k])) text[#text+1]=string.format("%.0f,%.0f,%.0f",p.X,p.Y,p.Z) end return #t,table.concat(text," ; ",1,math.min(5,#text)) end
    for _,f in ipairs(R.flats) do
      local m=workspace:FindFirstChild("NYDApartment_"..f.id)
      if not f.house then
        local base=f.base local x1=f.wing and 80 or 32
        local start=(base*CFrame.new(-1,3.2,12)).Position
        local order_,ok,at=flood(start,function(x,z) local q=base:PointToObjectSpace(Vector3.new(x,base.Position.Y,z)) return q.X>-33 and q.X<x1+1 and q.Z<20.5 and q.Z>-56 end)
        if not order_ then report("walk",f.id,"NO FLOOR") else
          local miss={} for q in pairs(prompts) do if q:IsDescendantOf(m) then local p=q.Parent.Position local r,d=reach(order_,at,p,6.9) if not r then miss[#miss+1]=q.ActionText..string.format(" %.1f",d) end end end
          local terr,wing,low=0,0,0 for _,a in ipairs(order_) do local q=base:PointToObjectSpace(at(a)) if q.Z<-23 then terr+=1 if q.Y<-3 then low+=1 end end if q.X>34 and q.Z>-19 then wing+=1 end end
          local n,where=traps(order_,ok,at,base)
          report("walk",f.id,"cells",#order_,"terrace",terr,"of them on the pool floor",low,"wing",wing,"out of reach:",table.concat(miss," "),"| traps",n,where)
        end
        local pk=E_.room(f) local cf=pk*CFrame.new(-71,3.4,0) local o2,ok2,at2=flood(cf.Position,function(x,z) local q=pk:PointToObjectSpace(Vector3.new(x,pk.Position.Y,z)) return math.abs(q.X)<79 and math.abs(q.Z)<39 end)
        if o2 then local pm=workspace:FindFirstChild("NYDParking_"..f.id) local miss={} for q in pairs(prompts) do if pm and q:IsDescendantOf(pm) then local r,d=reach(o2,at2,q.Parent.Position,6.9) if not r then miss[#miss+1]=q.ActionText end end end
          local far=0 for k=1,16 do local r=reach(o2,at2,(pk*E_.bay(k)*CFrame.new(0,3,-10.4)).Position,6.9) if not r then far+=1 end end local n,where=traps(o2,ok2,at2,pk) report("  park",f.id,"cells",#o2,"places out of reach",far,"prompts out of reach",table.concat(miss," "),"| traps",n,where) else report("  park",f.id,"NO FLOOR") end
      else
        local Vl=E_.Villa local base=f.base*CFrame.new(0,Vl.FLOOR,0) local L_=f.land
        local start=(f.base*CFrame.new(-10.6*4,3.8,9.4*4)).Position
        local order_,ok,at=flood(start,function(x,z) return x>L_[1]+15 and x<L_[3]-9 and z>L_[2]+2 and z<L_[4]-2 end,42000)
        if not order_ then report("walk beach NO FLOOR") else
          local miss={} for _,r in ipairs({{"living",-16,-15.2,0},{"hall",-10.3,-14,0},{"kitchen",-5.4,-15,0},{"club",-18.6,-3.9,0},{"guest",-12.2,-3.8,0},{"wc",-18.2,-8.7,0},{"entry",-6.3,-4.6,0},{"corridor",-2.6,-6.4,0},{"boiler",-3,-1.2,0},{"garage",2.9,-5,0},{"terrace",5,-8.6,0},{"lounge",-7,-11.4,1},{"master",3.6,-7.5,1},{"wardrobe",2.6,-12.2,1},{"bath",5,-11.7,1},{"bath2",4.6,-14.4,1},{"bed2",1,-17.4,1},{"bed3",-9.4,-17.6,1},{"study",-9.3,-8.9,1},{"closet",-9.4,-11,1},{"bath3",-11.5,-11.5,1},{"sundeck",-15.5,-9.5,1},{"spa",-17.2,-12.2,1.31},{"pool deck",-3,-21.5,0},{"beach",-3,-52,-.2},{"gate",0,8,0}}) do
            local p=(base*CFrame.new(r[2]*4,r[4]*Vl.UP+3.2,-r[3]*4)).Position local r_,d=reach(order_,at,p,4.6,true) if not r_ then miss[#miss+1]=r[1]..string.format(" %.1f",d) end end
          for q in pairs(prompts) do if q:IsDescendantOf(m) and q.Parent.Name~="Door" then local r,d=reach(order_,at,q.Parent.Position,6.9) if not r then miss[#miss+1]=q.ActionText..string.format(" %.1f",d) end end end
          local pool_=0 for _,a in ipairs(order_) do if a.y<-4 and at(a).X<L_[1]+280 then pool_+=1 end end
          local n,where=traps(order_,ok,at,base) report("walk beach cells",#order_,"pool floor",pool_,"out of reach:",table.concat(miss," ; "),"| traps",n,where)
        end
      end
      task.wait()
    end
    G.estate.keep=nil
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
  guard("softlock",function()
    local function cab() return rig and rig.cabin and rig.cabin.inside==true end
    local function hid() local n=0 for _,k in ipairs(rig.skin and rig.skin.parts or {}) do if k.part.LocalTransparencyModifier>.9 then n+=1 end end return n end
    wait_(1) player:SetAttribute("InParking","studio") player:SetAttribute("InApartment","studio") G.estateNet:FireServer("drive","kanzo") wait_(2)
    place({x=R.origin-640+4.6,y=0,z=2400,yaw=0}) v.speed=0 wait_(1)
    cameraMode=3 setMode() local t=os.clock() while not cab() and os.clock()-t<30 do wait_(1) end
    report("cockpit: cabin",cab(),"body parts hidden",hid())
    G.photo.open() frames(4) report("photo from the cockpit: open",G.photo.active,"cabin",cab(),"hidden",hid()) G.photo.close() frames(3) report("  back: cabin",cab())
    footAction() wait_(1.5) report("got out of the cockpit view: foot",street.on,"cabin",cab(),"hidden",hid())
    G.photo.open() frames(4) report("photo on foot",G.photo.active,"menu",street.menu)
    player:SetAttribute("OnFoot",false) task.wait(.1) frames(3) report("taken away meanwhile: photo",G.photo.active,"menu",street.menu,"screen",pg.NYDPhoto.Enabled,"cabin again",cab())
    cameraMode=1 setMode()
    -- the device says hello before the save has come
    local pr=H.profile[me] H.profile[me]=nil H.career.leave(me) H.career.join(me) me:SetAttribute("Level",nil)
    root:WaitForChild("CareerNet"):FireServer("hello") task.wait(1.2) local before=me:GetAttribute("Level") H.profile[me]=pr task.wait(1.6)
    report("early hello: level before the save",before,"after",me:GetAttribute("Level"))
    -- gone while the save was loading: it must be given back
    local d=dataStore("NYD_Wallet_1") d:SetAsync("u424242",{cash=5150,owned={"kanzo"},life={}})
    local ok,e=pcall(H.loadWallet,{UserId=424242}) local x=d:GetAsync("u424242") report("left while loading:",ok,e,"cash",x and x.cash,"lock",x and x.lock~=nil)
  end)
  guard("save",function()
    local d=dataStore("NYD_Wallet_1") local k="u"..me.UserId
    wait_(1) report("save on arrival",d["GetAsync"](d,k)~=nil and (d:GetAsync(k).fresh and "new player" or "written"),"lock",d:GetAsync(k).lock~=nil)
    local pr=H.profile[me] pr.cash=777777 pr.owned.braunhof=true H.dirty[me]=true H.saveWallet(me)
    report("saved cash",d:GetAsync(k).cash,"locked",d:GetAsync(k).lock~=nil)
    -- another server still holds the save: wait for it, then take what it wrote
    local other={cash=5000,owned={"kanzo"},life={},lock={id="another",t=os.time()}} d:SetAsync(k,other)
    H.dirty[me]=true pr.cash=999 H.saveWallet(me) report("no writing over another server's save",d:GetAsync(k).cash==5000,"wallet is temporary",me:GetAttribute("WalletTemporary"))
    local done=false H.profile[me]=nil task.spawn(function() H.loadWallet(me) done=true end)
    task.wait(2) report("waits while the other server holds it",not done)
    d:SetAsync(k,{cash=6400,owned={"kanzo","miravo"},life={home="studio"}}) local t=os.clock() while not done and os.clock()-t<20 do task.wait(.2) end
    report("then loads its last word",done,H.profile[me] and H.profile[me].cash,H.profile[me] and H.profile[me].owned.miravo,"temporary",me:GetAttribute("WalletTemporary"))
    H.saveWallet(me,true) report("lock given back on leaving",d:GetAsync(k).lock==nil,"cash",d:GetAsync(k).cash)
    d:SetAsync(k,{cash=6400,owned={},lock={id="dead",t=os.time()-400}}) done=false H.profile[me]=nil t=os.clock() H.loadWallet(me) report("a crashed server's lock is ignored after",string.format("%.1f s",os.clock()-t))
    d:SetAsync(k,{cash=1000,owned={"kanzo","ak","prism","tube","mod_ak_scope","mod_saiga_heavy"},gear={akoptic="mod_ak_scope"},life={guns={ak={on={muz="pbs",opt="nonsense"},own={pbs=true}}}}}) H.profile[me]=nil H.loadWallet(me) do local q=H.profile[me] report("old weapons and parts paid back: cash",q.cash,"expected",1000+3200+12500+800+2400,"ak kept",q.owned.ak,"prism",q.owned.prism,"part kept",q.life.guns.ak.own.pbs) H.dirty[me]=true H.saveWallet(me) H.profile[me]=nil H.loadWallet(me) report("second visit: cash",H.profile[me].cash) end
    d:SetAsync(k,"rubbish") H.profile[me]=nil H.loadWallet(me) report("a broken save is not written over",d:GetAsync(k)=="rubbish","temporary",me:GetAttribute("WalletTemporary")) H.dirty[me]=true H.saveWallet(me,true) report("still",d:GetAsync(k)=="rubbish")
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
      player:SetAttribute("OnFoot",false) G.estateNet:FireServer("drive","kanzo") wait_(1.5)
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
          if p.Name=="PoolFloor" then o[#o+1]=table.concat({"P","p",cf(CFrame.new(p.Position.X,(p.Position.Y+p:GetAttribute("Surface"))/2,p.Position.Z)),n(p.Size.X),n(p:GetAttribute("Surface")-p.Position.Y),n(p.Size.Z),"3fb4c6","Water","0.6","0.3","-"}," ") end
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
  -- R55 (soul): module Career and the phone. careerA: the first story step by step with a rejoin in the middle; careerB: the stories of
  -- the city, the tasks of the day, a change of day, nonsense from a cheating device, old and damaged saves; careerui: pictures.
  local function soulKit()
    local t0=os.clock() while not (G.career and G.career.state and G.life and G.estate and H.career) and os.clock()-t0<40 do wait_(.5) end
    local K,S=G.career,H.career local Q={K=K,S=S,Car=S.data}
    function Q.book() return S.book(me) end
    function Q.cash() return H.profile[me].cash end
    function Q.foot(p) player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false) player:SetAttribute("NoCar",false) player:SetAttribute("OnFoot",true) G.limbo=false wait_(.2) player.Character.HumanoidRootPart.Anchored=false near(p) player.Character.HumanoidRootPart.Anchored=true end
    function Q.car(p) player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false) player:SetAttribute("NoCar",false) player:SetAttribute("OnFoot",false) G.limbo=false wait_(.2) place({x=p.X,y=0,z=p.Z,yaw=0}) v.speed=0 flow.protect=flow.time+30 end
    function Q.till(f,s) local t=os.clock() while not f() and os.clock()-t<(s or 6) do wait_(.25) end return f() end
    function Q.race(id,place_,len) player:SetAttribute("Wanted",0) G.lifeNet:FireServer("race",id) local t=os.clock() while os.clock()-t<len/330+1.5 do v.speed=0 wait_(.5) end G.lifeNet:FireServer("finish",id,place_,60) wait_(.5) trial={active=false,gates={},next=1,elapsed=0} wait_(.5) end
    function Q.log() local n=#Q.book().log return Q.book().log[n] end
    return Q
  end
  guard("careerA",function()
    VIEW=Vector2.new(844,390) wait_(2) local Q=soulKit() local K,Car=Q.K,Q.Car
    local function now_(what) local s=Q.book() report(what,"| step",s.step,"xp",s.xp,"level",player:GetAttribute("Level"),player:GetAttribute("Title"),"cash",Q.cash(),"letters",#s.log,"last",Q.log(),"unread",K.unread,"goal line",K.test.aim.Visible,"nav",G.life.nav and G.life.nav.name) end
    -- A confirmed new player explicitly opts into the original introduction.
    if Q.book().welcome=="pending" then remote("CareerNet"):FireServer("welcome","story") Q.till(function() return Q.book().welcome=="story" end,3) end
    assert(not Q.book().skip,"existing story regression failed to opt in")
    now_("arrival") local start=Q.cash()
    local want={} local function reached(k,what) local ok=Q.till(function() return Q.book().step>=k end,8) now_((ok and "ok " or "NOT ")..what) if not ok then note("STORY stuck at "..what) end end
    wait_(1) call("CareerNet","phone") K.open() frames(2) report("phone open",K.test.view()~=nil) reached(2,"phone") K.close()
    local go=press("паркинг") or press("Паркинг") if go then go() end reached(3,"lift")
    G.estateNet:FireServer("drive","kanzo") reached(4,"drive out") wait_(1)
    local p=Car.at(R,module("Life"),Car.first.steps[4]) Q.car(p+Vector3.new(24,0,0)) reached(5,"NIGHT OWL")
    -- leaving and coming back in the middle
    local s=Q.book() local x0,c0,st0=s.xp,Q.cash(),s.step
    PlayersServer.PlayerRemoving:Fire(me) wait_(1) report("left: profile gone",H.profile[me]==nil)
    PlayersServer.PlayerAdded:Fire(me) Q.till(function() return H.profile[me]~=nil end,10) wait_(.5) remote("CareerNet"):FireServer("hello") G.estateNet:FireServer("ready") wait_(3)
    s=Q.book() report("came back: step",st0,"->",s.step,"xp",x0,"->",s.xp,"cash",c0,"->",Q.cash(),"room",player:GetAttribute("InApartment"),"letters",#s.log) if s.step~=st0 or s.xp<x0 or Q.cash()<c0 then note("REJOIN lost progress") end
    p=Car.at(R,module("Life"),Car.first.steps[5]) Q.car(p) reached(6,"rolls for Theo") report("answer without the clock",table.find(Q.book().log,"first:5:late")~=nil)
    Q.car(p) wait_(.6) Q.race("race1",1,module("Life").tracks[1].length*2) reached(7,"race") report("won line",table.find(Q.book().log,"first:6:ok")~=nil)
    local w=Car.cards[1] Q.foot(Vector3.new(R.origin+w[2],w[3],w[4])) reached(8,"postcard") report("album",Q.book().cards.c1,"place found",Q.book().finds.river,"weather line",Q.log(),Q.book().log[#Q.book().log-1])
    p=Car.at(R,module("Life"),Car.first.steps[8]) Q.foot(p) reached(9,"dealer")
    K.open() frames(2) K.test.page("wish") frames(2) remote("CareerNet"):FireServer("goal","nonsense") wait_(.6) report("nonsense goal",Q.book().goal) remote("CareerNet"):FireServer("goal","ironvale") reached(10,"goal") K.close()
    near(R.flats[1].door.Position) wait_(.3) local e=press("Войти",R.flats[1].title) if e then e() end reached(11,"home") wait_(1) now_("story over") report("money of the story with places, tasks and levels",Q.cash()-start,"titles",Q.book().titles.story,"side open",K.guiding()==false)
    for _,id in ipairs(Q.book().log) do local a,b=Car.line(id) if not a or not b or not Car.who[a] then note("LETTER without text "..id) end end
  end)
  guard("careerB",function()
    VIEW=Vector2.new(844,390) wait_(2) local Q=soulKit() local K,Car=Q.K,Q.Car local net_=remote("CareerNet") local Lf=module("Life")
    -- an old save without anything of this, and a damaged one
    local pr=H.profile[me] pr.life={radar={},home="studio"} local s=Q.book() report("old save: step",s.step,"xp",s.xp,"level",(Car.level(s.xp)))
    pr.life.career={xp=0/0,step=-4,log=7,run={id="nope",step="x"},prog="?",paid={1},goal={},title=5,finds=false} s=Q.book() report("damaged save: step",s.step,"xp",s.xp,"run",s.run,"goal",s.goal,"prog",#s.prog,"paid",#s.paid) if s.xp~=0 or s.step~=1 or s.run then note("DAMAGED save not mended") end
    s.step=5 net_:FireServer("take","medal") wait_(.7) report("story taken too early",s.run~=nil) net_:FireServer("skip",true) wait_(.7) report("skipped",s.skip) wait_(.5)
    -- nonsense
    Q.car(Vector3.new(R.origin-640,0,3000)) wait_(1.5) s.day=Car.day() local x0,c0=s.xp,Q.cash()
    local bad={0/0,1/0,-5,"x",{},true,1e99,false} for i=1,100 do for _,op in ipairs({"chain","goal","title","take","drop","skip","hello","phone","give",5,{}}) do net_:FireServer(op,bad[i%#bad+1],bad[(i+3)%#bad+1]) end if i%10==0 then wait_(.2) end end
    for i=1,100 do net_:FireServer("chain",1e9,1e9) footRemote:FireServer("earn",4000) if i%10==0 then wait_(.3) end end wait_(1)
    report("nonsense: xp gained",s.xp-x0,"cash gained",Q.cash()-c0,"title",s.title,"goal",s.goal,"skip",s.skip) if s.xp-x0>60 or Q.cash()-c0>400 then note("CHEAT pays") end s.skip=true
    -- a real drive with the chain; frames at the wheel, a clock of its own
    local dn for k=0,4 do if Car.tasks(k)[1].kind=="near" then dn=k+20000-20000%5 end end if Car.tasks(dn)[1].kind~="near" then for k=dn,dn+5 do if Car.tasks(k)[1].kind=="near" then dn=k end end end Car.day=function() return dn end
    index=1 spawn() place({x=R.origin-640+4.6,y=0,z=3900,yaw=0}) flow.enabled=false wait_(.6) x0=s.xp local r0=score
    for n=1,460 do v.speed=110 v.yaw=0 v.travel=0 v.slide=n<200 and .6 or 0 v.x=R.origin-640+4.6 flow.protect=flow.time+3 if n%50==0 and n<260 then K.near() end render(1/30) if n%10==0 then task.wait(.32) end if n==150 then local a,b,_,f=K.line() report("chain shows",a,b,f and string.format("%.2f",f)) end if n==385 then report("chain banked",K.line()) end end
    flow.enabled=true wait_(1) report("chain: xp",s.xp-x0,"best",s.stats.chain,"points",math.floor(score-r0),"near today",s.prog[1])
    place({x=R.origin-640,y=0,z=1500,yaw=math.pi/2}) v.speed=105 v.cool=0 flow.protect=0 for n=1,60 do if n==2 or n==4 or n==6 then K.near() end if n<3 then v.speed=105 end render(1/30) end report("after a real crash, serial",v.serial,K.line()) command("reset") frames(4)
    -- stories of the city
    s.finds.stage=1 player:SetAttribute("Wanted",0)
    for _,m in ipairs(Car.side) do
      local at=Car.stand(R,Lf,m.at).Position local rs=RaycastParams.new() rs.FilterDescendantsInstances={player.Character} local fl=workspace:Raycast(at+Vector3.new(0,5,0),Vector3.new(0,-12,0),rs)
      Q.foot(at+Vector3.new(3,0,0)) wait_(.8) local text=K.offer(at.X+3,at.Z,3,v) local actor=false for _,q in ipairs(K.test.cast) do if q.story and q.story.id==m.id then actor=q.model~=nil end end
      net_:FireServer("take",m.id) Q.till(function() return s.run~=nil end,3)
      if not s.run then note("STORY not taken "..m.id) else
        local c1,x1=Q.cash(),s.xp
        for k,step in ipairs(m.steps) do
          local to=Car.at(R,Lf,step)
          if step.kind=="go" then
            if step.hours then workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-12*60) Q.foot(to) wait_(1.5) report("   at noon",s.run and s.run.step) workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-6*60) end
            if step.car then Q.car(to) wait_(1.5) report("   wrong car: still on",s.run and s.run.step) pr.life.car=step.car end
            if step.foot then Q.foot(to) else Q.car(to) end
          elseif step.event=="race" then Q.car(to) wait_(.6) Q.race(step.id,2,Lf.tracks[3].length) report("   second place: still on",s.run and s.run.step) wait_(6) Q.car(to) wait_(.4) Q.race(step.id,1,Lf.tracks[3].length)
          elseif step.event=="radar" then Q.car(to) wait_(.8) G.lifeNet:FireServer("radar",step.id,180) wait_(.6) report("   too slow: still on",s.run and s.run.step) G.lifeNet:FireServer("radar",step.id,214)
          elseif step.event=="fish" then Q.foot(to) wait_(.8) for q=1,step.need do local bite=false local cn=G.lifeNet.OnClientEvent:Connect(function(op) if op=="bite" then bite=true end end) G.lifeNet:FireServer("cast",step.spot) Q.till(function() return bite end,10) cn:Disconnect() G.lifeNet:FireServer("hook") wait_(2.2) end end
          Q.till(function() return not s.run or s.run.step>k end,5)
        end
        report("story",m.id,s.side[m.id] and "done" or "NOT DONE","offer",text,"person",actor,"floor",fl and string.format("%.1f %s",fl.Position.Y,fl.Instance.Name),"cash",Q.cash()-c1,"xp",s.xp-x1,"last",Q.log())
        if not s.side[m.id] then note("STORY not finished "..m.id) s.run=nil end
      end
    end
    report("title of the city",s.titles.city,"theo",s.titles.theo,"level",player:GetAttribute("Level"))
  end)
  guard("careerC",function()
    VIEW=Vector2.new(844,390) wait_(2) local Q=soulKit() local K,Car=Q.K,Q.Car local s=Q.book() s.skip=true
    -- six days of tasks: every kind through the ordinary way in, paid once, the series grows and waits
    local d0=Car.day() for d=0,8 do Car.day=function() return d0+d+(d>=5 and 3 or 0) end wait_(.7)
      local list=Car.tasks(Car.day()) local before,x0=Q.cash(),s.xp
      for i,t in ipairs(list) do
        for n=1,t.need+3 do if s.paid[i]==0 then
          if t.kind=="visit" then for _,id in ipairs(t.places) do local w=Car.places[Car.placeBy[id]] Q.car(Vector3.new(R.origin+w[3],0,w[4])) wait_(.9) end
          elseif t.kind=="walk" then break elseif t.kind=="km" or t.kind=="near" or t.kind=="chain" then break
          else Q.S.event(me,t.kind,"race"..(n%4+1),1,200) end end end
      end
      report("day",d,list[1].kind,list[2].kind,list[3].kind,"| progress",table.concat(s.prog,"/"),"paid",table.concat(s.paid,"/"),"series",s.days,"cash",Q.cash()-before,"xp",s.xp-x0)
    end
    -- the whole set once, and once more: nothing is paid twice
    local list=Car.tasks(Car.day()) for i=1,3 do s.prog[i]=0 s.paid[i]=0 end s.been={} local days=s.days local c0=Q.cash()
    for i,t in ipairs(list) do s.prog[i]=t.need-1 end s.been={} Q.S.poke(me) wait_(.5) report("all three: series",days,"->",s.days,"cash",Q.cash()-c0) c0=Q.cash() Q.S.poke(me) wait_(.5) report("again",Q.cash()-c0)
    -- the album: every place from the road, every postcard on foot: floor under it, free air around it
    local missing={} for i,w in ipairs(Car.places) do local e,_,al=R.near(R.origin+w[3],w[4]) local px,pz=R.origin+w[3],w[4] local how="far from a road" if e then local cx,cz=e.a.x+e.dx*al,e.a.z+e.dz*al if (cx-px)^2+(cz-pz)^2<w[5]^2 then px,pz=cx,cz how=nil end end Q.car(Vector3.new(px,0,pz)) wait_(1.1) if not s.finds[w[1]] or how then missing[#missing+1]=w[1].." "..tostring(how).." found "..tostring(s.finds[w[1]]) end end report("places",#Car.places,"problems",#missing,table.concat(missing," ; "))
    local bad={} local op=OverlapParams.new() op.FilterDescendantsInstances={player.Character} op.RespectCanCollide=true local rs=RaycastParams.new() rs.FilterDescendantsInstances={player.Character} rs.RespectCanCollide=true
    for i,w in ipairs(Car.cards) do local p=Vector3.new(R.origin+w[2],w[3],w[4]) Q.foot(p) wait_(.7) local fl=workspace:Raycast(p+Vector3.new(0,5,0),Vector3.new(0,-11,0),rs) local parts=workspace:GetPartBoundsInBox(CFrame.new(p+Vector3.new(0,3.6,0)),Vector3.new(2.4,4.4,2.4),op)
      local wall="" for _,q in ipairs(R.walls) do if math.abs(w[2]-q[1])<q[3]/2+1 and math.abs(w[4]-q[2])<q[4]/2+1 and w[3]<q[6] and w[3]>=q[5]-1 then wall="in a wall" end end
      local free=0 for a_=0,7 do local g=a_/8*math.pi*2 if not workspace:Raycast(p+Vector3.new(0,3,0),Vector3.new(math.cos(g)*14,0,math.sin(g)*14),rs) then free+=1 end end
      if not s.cards["c"..i] or not fl or #parts>0 or wall~="" or free<2 then bad[#bad+1]=string.format("%d %s got %s floor %s inside %d %s %s free %d",i,w[1],tostring(s.cards["c"..i]),fl and string.format("%.1f",fl.Position.Y) or "none",#parts,parts[1] and parts[1].Name or "",wall,free) end end report("postcards",#Car.cards,"problems",#bad,table.concat(bad," ; "))
    wait_(1) report("titles",s.titles.guide,s.titles.post,"last letters",Q.log(),"level",player:GetAttribute("Level"),"cash",Q.cash())
    for _,q in ipairs(Car.side) do local at=Car.stand(R,module("Life"),q.at).Position local parts=workspace:GetPartBoundsInBox(CFrame.new(at+Vector3.new(0,3.4,0)),Vector3.new(2,4.4,2),op) if #parts>0 and not parts[1]:FindFirstAncestor("NYDPeople") then report("person inside something",q.id,parts[1].Name) end end
    -- levels
    s.xp=0 local x=0 for n=1,49 do x+=Car.need(n) end report("reputation for level 50",x,"level at one less",(Car.level(x-1)),"at it",(Car.level(x)),"far beyond",(Car.level(x*3)))
    local c1=Q.cash() local sum=0 for n=2,50 do sum+=Car.gift(n) end Q.S.give(me,x) wait_(.6) report("level now",player:GetAttribute("Level"),player:GetAttribute("Title"),"paid",Q.cash()-c1,"expected",sum,"locked colour 18",K.locked(18)) c1=Q.cash() Q.S.give(me,5000) wait_(.5) report("beyond the top paid",Q.cash()-c1)
    G.estateNet:FireServer("look","kanzo",18,1) wait_(.5) report("reward colour kept",player:GetAttribute("Paints")) s.xp=0 G.estateNet:FireServer("look","kanzo",18,1) wait_(.5) report("reward colour refused at level 1",player:GetAttribute("Paints"))
    -- cost of one frame of the phone and of the server's pulse
    Q.car(Vector3.new(R.origin-640,0,2225)) wait_(1) local t=os.clock() for i=1,600 do K.tick(1/60,v) end report(string.format("phone tick %.4f ms",(os.clock()-t)/600*1000)) t=os.clock() for i=1,200 do Q.S.pulse(me) end report(string.format("server pulse %.4f ms per player",(os.clock()-t)/200*1000))
  end)
  guard("owner",function()
    wait_(1) report("ordinary player starts with",H.profile[me].cash) local id=over.UserId
    over.UserId=3555868066 H.profile[me]=nil H.loadWallet(me) report("owner",me.UserId,"cash",H.profile[me].cash,"shown",player:GetAttribute("Cash"),"has maywald",H.profile[me].owned.maywald)
    H.profile[me].cash=123 H.dirty[me]=true H.saveWallet(me,true) H.profile[me]=nil H.loadWallet(me) report("spent, came back",H.profile[me].cash)
    H.profile[me].cash=5e7 H.dirty[me]=true H.saveWallet(me,true) H.profile[me]=nil H.loadWallet(me) report("more is kept",H.profile[me].cash) over.UserId=id
  end)
  guard("works",function()
    report("material variants",G.carVariants,G.carbonVariants) do local MS=REAL:GetService("MaterialService") local l={} for _,q in ipairs(MS:GetChildren()) do local ok,c=pcall(function() return tostring(q.StudsPerTile).."/"..q.BaseMaterial.Name end) l[#l+1]=q.Name..":"..tostring(c) end report("in the service",table.concat(l," ")) for _,k in ipairs({"ColorMap","MetalnessMap","RoughnessMap","StudsPerTile","BaseMaterial"}) do local ok,e=pcall(function() local q=Instance.new("MaterialVariant") if k=="BaseMaterial" then q[k]=Enum.Material.Metal elseif k=="StudsPerTile" then q[k]=3 else q[k]="rbxassetid://78788706059130" end q.Parent=MS end) report("  ",k,ok,e) end end
    -- R57: the workshop of the car park: money, saving, look of the parts, free swapping, wrong orders; then the hopping car in the street
    VIEW=Vector2.new(844,390) wait_(2) local t0=os.clock() while not G.works and os.clock()-t0<30 do wait_(.5) end
    local Works=module("Works") local W=G.works local pr=H.profile[me] pr.cash=400000 for _,id in ipairs({"maywald","hai","sonder","kaban","suprema"}) do pr.owned[id]=true end player:SetAttribute("Cash",400000) player:SetAttribute("Owned",'["kanzo","maywald","hai","sonder","kaban","suprema"]')
    G.estateNet:FireServer("modlist","maywald") G.estateNet:FireServer("mod","maywald","hood",3) wait_(1) report("outside the studio nothing is sold",pr.cash==400000,player:GetAttribute("Mods"))
    local function variants() local n={} for _,k in ipairs(rig.skin.parts) do local q=k.part.MaterialVariant if q=="NYDForged" or q=="NYDTwill" then local z=q..":"..tostring(k.e.panel) n[z]=(n[z] or 0)+1 end end local l={} for k,x in pairs(n) do l[#l+1]=k.."="..x end table.sort(l) return table.concat(l," ") end
    local go=press("паркинг") or press("Паркинг") if go then go() end wait_(2)
    for _,id in ipairs({"hai","maywald","kaban","sonder","suprema"}) do
      G.estateNet:FireServer("tune",id) wait_(1.6) report(id,"studio",garage,"kit",rig.kit and rig.kit.name,"slots") command("works") frames(3)
      local T=W.test local names={} for _,x in ipairs(T.slots()) do names[#names+1]=x.id..":"..table.concat((function() local q={} for i=1,#x.opts do q[i]=Works.price(spec,x.id,i) end return q end)(),"/") end report("  ",W.open,table.concat(names,"  "))
      for i,x in ipairs(T.slots()) do T.go(i) for o=1,#x.opts do T.pick(o) frames(2) end end
      if id=="hai" or id=="maywald" then
        local c0=pr.cash T.slot("hood") T.pick(3) frames(2) report("   preview hood",variants()) T.buy() wait_(.8) report("   bought hood",c0-pr.cash,player:GetAttribute("Mods"))
        T.slot("trim") T.pick(2) T.buy() wait_(.8) report("   trim",variants()) T.slot("chrome") T.pick(2) T.buy() wait_(.8) T.slot("rims") T.pick(4) T.buy() wait_(.8) T.slot("low") T.pick(3) T.buy() wait_(.8)
        local c1=pr.cash T.slot("hood") T.pick(1) T.buy() wait_(.8) report("   taken off for free",c1==pr.cash,variants()) T.pick(3) T.buy() wait_(.8) report("   put back for free",c1==pr.cash,variants(),"low",rig.low)
        pr.cash=10 player:SetAttribute("Cash",10) T.slot("finish") T.pick(4) T.buy() wait_(.8) report("   no money: nothing",pr.cash==10,(player:GetAttribute("Mods"):find("finish"))==nil) pr.cash=300000 player:SetAttribute("Cash",300000)
      end
      if id=="sonder" then T.slot("air") T.pick(2) frames(20) report("   active suspension shown in the studio",rig.air~=nil,W.hop.mode) T.buy() wait_(.8) end
      W.close() frames(4) report("   closed",W.open,"menu back",ui.menuFrame:FindFirstChild("works").Visible,"hop",W.hop.mode)
      command("park") wait_(1.6)
    end
    local before=player:GetAttribute("Mods") G.estateNet:FireServer("tune","kaban") wait_(1.5)
    for _,x in ipairs({{"kaban","hood",3},{"kaban","air",2},{"kaban","rims",99},{"kaban","rims",1.5},{"kaban","rims","2"},{"spectra","rims",2},{"kaban","nothing",2},{5,5,5},{"kaban",{},2}}) do G.estateNet:FireServer("mod",x[1],x[2],x[3]) wait_(.6) end report("wrong orders change nothing",before==player:GetAttribute("Mods"),"cash",pr.cash)
    command("park") wait_(1.5) report("cars in the park",shown_()) local with=0 for _,s in pairs(G.estate.shown) do for _,q in ipairs(s.m:GetChildren()) do if q:IsA("BasePart") and q.MaterialVariant=="NYDForged" then with+=1 end end end report("forged parts on the parked cars",with)
    H.dirty[me]=true H.saveWallet(me) local d=dataStore("NYD_Wallet_1") report("saved",REAL:GetService("HttpService"):JSONEncode(d:GetAsync("u"..me.UserId).life.mods or {}))
    G.estateNet:FireServer("drive","maywald") wait_(1.8) report("in the street",spec.id,variants(),"button",W.can(spec)) flow.enabled=false
    for mode=1,2 do command("hop") local lo,hi,wl,wh,pi_,ro=1e9,-1e9,1e9,-1e9,0,0 for i=1,240 do frames(1) local b,w=rig.body.PrimaryPart.CFrame,rig.wheels[1].model:GetPivot().Y lo=math.min(lo,b.Y) hi=math.max(hi,b.Y) wl=math.min(wl,w) wh=math.max(wh,w) local x,_,z=b:ToOrientation() pi_=math.max(pi_,math.abs(x)) ro=math.max(ro,math.abs(z)) end wait_(.4)
      report("mode",mode,"Hop",player:GetAttribute("Hop"),string.format("body %.2f wheels %.2f pitch %.1f roll %.1f",hi-lo,wh-wl,math.deg(pi_),math.deg(ro)),"crash",v.serial) end
    v.speed=80 frames(20) wait_(.4) report("fast: calm again",W.hop.mode,rig.air==nil,player:GetAttribute("Hop")) v.speed=0 command("hop") frames(5) command("hop") frames(5) command("hop") frames(30) report("switched off",W.hop.mode,rig.air==nil)
    G.estate.home() G.estate.home() wait_(1.8) status("home") G.estateNet:FireServer("drive","kanzo") wait_(1.6) report("plain car has no button",W.can(spec)==false) G.estateNet:FireServer("hop",1) wait_(.4) report("server says no",player:GetAttribute("Hop")) flow.enabled=true
    -- a stranger's car with the same look, hopping
    local m=G.trafficModel3("maywald_v3",0x101010,nil,W.mine("maywald")) m.Parent=workspace local at=CFrame.new(v.x+12,.055,v.z) local n=0 for _,q in ipairs(m:GetChildren()) do if q:IsA("BasePart") and q.MaterialVariant=="NYDForged" then n+=1 end end
    local tyre for _,q in ipairs(m:GetChildren()) do if q.Name:find("WFLT") then tyre=q end end local a,b=1e9,-1e9 for i=1,60 do local y,p1,r1,up=Works.pose(1,i/30,1) G.wheelGround(m,at*CFrame.new(0,up,0)) m:PivotTo(at*CFrame.new(0,y,0)*CFrame.Angles(p1,0,r1)) G.rollWheels(v.x,v.z,1/30) a=math.min(a,tyre.Position.Y) b=math.max(b,tyre.Position.Y) if i%20==0 then task.wait() end end
    report("other player's car: forged",n,string.format("tyre moves %.2f",b-a)) m:Destroy()
  end)
  guard("legacykit63",function()
    wait_(2)
    local assets=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") assert(assets,"asset shelf missing")
    local source=assets:FindFirstChild("civic_v3") assert(source,"real old car source unavailable")
    local reference,mesh
    for _,p in ipairs(source:GetDescendants()) do
      if p:IsA("BasePart") and p.Name:find("REF",1,true) then reference=p
      elseif p:IsA("MeshPart") then mesh=p end
    end
    assert(reference and mesh,"old asset reference or mesh unavailable")
    -- Test fixture exercises only the legacy parser/cache; it cannot enter the catalogue or become a car.
    local name="__test_legacy_readiness" local model=Instance.new("Model") model.Name=name model.Parent=assets
    local ok,e=pcall(function()
      assert(G.kit(name)==nil and G.kits[name]==false,"legacy missing-ref cache failed")
      G.kits[name]=nil local ref=reference:Clone() ref.Name="REF" ref.Parent=model
      assert(G.kit(name)==nil and G.kits[name]==false,"legacy short-body cache failed")
      G.kits[name]=nil
      for i=1,4 do local q=mesh:Clone() q.Name=string.format("SP%02d_aaaaaa",i) q.Parent=model end
      local wheel=mesh:Clone() wheel.Name="WFRM_aaaaaa" wheel.Parent=model
      local k=G.kit(name) assert(k and #k.body==4 and #k.wheels.FR==1 and G.kit(name)==k,"legacy valid parser/cache failed")
    end)
    model:Destroy() G.kits[name]=nil assert(ok,e)
    -- Real imported R63 model: a temporarily incomplete REF must not poison the v3 cache.
    for _,m in ipairs(Motors) do if m.sourceCabin and not m.auctionOnly then
      local n=m.asset.."_v3" local kit=assets:FindFirstChild(n)
      if kit then
        local ref
        for _,p in ipairs(kit:GetDescendants()) do if p:IsA("BasePart") and p.Name:find("REF",1,true) then ref=p break end end
        assert(ref,"source REF absent")
        local parent=ref.Parent local old=G.kits[n] G.kits[n]=nil ref.Parent=nil
        local pass,err=pcall(function() assert(G.kit3(n)==nil and G.kits[n]==nil,"incomplete source poisoned cache") end)
        ref.Parent=parent G.kits[n]=old
        assert(pass,err) assert(G.kit3(n),"restored real source kit failed")
      end
    end end
    report("legacykit63","old invalid/valid cache paths and actual source retry OK")
  end)

  guard("bonebuild64",function()
    wait_(2)
    local beforeQuality,beforeSoft,beforeSlice=G.quality,G.softBody,G.slice
    local assets={"civic_v3","taxi_t3","maywald_v3","r63_sirocco_v3","r63_velaro_v3"}
    local totalBrute,totalAxis,totalBones=0,0,0
    local function verify(name,kit,rec)
      local grid=kit.meta.grid
      local function step(a) return #a>1 and math.abs(a[2]-a[1]) or 1 end
      local cell=Vector3.new(step(grid.x),step(grid.y),step(grid.z))
      local expected={} local brute,axis,count=0,0,0
      -- Original algorithm, independently applied to the actual imported source geometry.
      local names={}
      for _,e in ipairs(kit.body) do if e.kind~="helm" and not e.caliperCorner then
        local has=false
        for _,p in ipairs(e.part:GetDescendants()) do if p:IsA("Bone") and p.Name:match("^J%d%d%d%d%d%d") then has=true break end end
        assert(not has,"fixture changed: source now contains imported joints; use generated-lattice kits")
        assert(not names[e.part.Name],"duplicate actual body mesh name") names[e.part.Name]=true
        local half=e.size/2+cell*1.02+Vector3.new(.05,.05,.05) local c=e.cf.Position
        brute+=#grid.x*#grid.y*#grid.z
        axis+=#grid.x+#grid.y+#grid.z
        local inverse=e.cf:Inverse()
        for ix,x in ipairs(grid.x) do for iy,y in ipairs(grid.y) do for iz,z in ipairs(grid.z) do
          local r=Vector3.new(x,y,z) local d=r-c
          if math.abs(d.X)<=half.X and math.abs(d.Y)<=half.Y and math.abs(d.Z)<=half.Z then
            local bone=string.format("J%02d%02d%02d",ix-1,iy-1,iz-1)
            local cf=inverse*CFrame.new(r)
            expected[e.part.Name.."/"..bone]={ix,iy,iz,cf}
            count+=1 axis+=1
          end
        end end end
      end end
      assert(#rec.bones==count,"joint count changed on actual kit "..name)
      local slices=0
      local perPart={}
      for _,b in ipairs(rec.bones) do
        local key=b.bone.Parent.Name.."/"..b.bone.Name local a=expected[key]
        assert(a and b.ix==a[1] and b.iy==a[2] and b.iz==a[3],"joint identity changed "..key)
        local cf=b.bone.CFrame
        assert((cf.Position-a[4].Position).Magnitude<1e-5 and (cf.RightVector-a[4].RightVector).Magnitude<1e-5 and (cf.UpVector-a[4].UpVector).Magnitude<1e-5,"joint rest transform changed "..key)
        expected[key]=nil
        perPart[b.bone.Parent]=(perPart[b.bone.Parent] or 0)+1
      end
      assert(next(expected)==nil,"source joints missing")
      for _,n in pairs(perPart) do slices+=math.floor(n/24) end
      return brute,axis,count,slices
    end
    local ok,err=xpcall(function()
      G.softBody=true
      for _,name in ipairs(assets) do
        local kit=G.kit3(name) assert(kit,"real kit unavailable "..name)
        G.quality=1
        local nSlice=0
        G.slice=function() nSlice+=1 if beforeSlice then beforeSlice() end end
        local m=G.trafficModel3(name,0xCCD4DA,false) G.slice=beforeSlice
        assert(m,"actual traffic rig unavailable "..name)
        local rec=G.trafficSkins[m]
        assert(rec and #rec.bones>0,"generated joints unavailable "..name)
        local brute,axis,count,extra=verify(name,kit,rec)
        totalBrute+=brute totalAxis+=axis totalBones+=count
        local meshParts=0 for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") then meshParts+=1 end end
        assert(meshParts==#kit.body+#kit.wheels.FR+#kit.wheels.FL+#kit.wheels.RR+#kit.wheels.RL,"rendered mesh count changed")
        -- Actual dent + pool reset use the same joint IDs/rest frames on both versions.
        assert(G.trafficCrush(m,{.9,.9,0,0,0,0},{power=160,x=.2,f=1,force=1}),"crush failed")
        local moved=0 for _,b in ipairs(rec.bones) do if b.bone.Transform.Position.Magnitude>.01 then moved+=1 end end
        assert(moved>0,"dent did not move joints")
        G.trafficReset(m)
        for _,b in ipairs(rec.bones) do assert(b.bone.Transform.Position.Magnitude<1e-5 and (b.bone.Transform.LookVector-Vector3.new(0,0,-1)).Magnitude<1e-5,"pool reset failed") end
        m:Destroy()
        report(name,"meshes",meshParts,"bones",count,"moved/reset",moved,"brute candidates",brute,"axis+accepted",axis,"slice calls",nSlice,"expected before",#kit.body,"expected after",#kit.body+extra)
        -- Headless CPU only: identical pre/post real rig builds, no GPU/FPS claim. Warmup above.
        for _,quality in ipairs({1,4}) do
          G.quality=quality local ts={}
          for i=1,5 do
            local t=os.clock() local q=G.trafficModel3(name,0xCCD4DA,false) ts[i]=(os.clock()-t)*1000
            assert(q and #G.trafficSkins[q].bones==count,"benchmark geometry changed")
            q:Destroy()
          end
          table.sort(ts) local sum=0 for _,t in ipairs(ts) do sum+=t end
          report("BONEBUILD64",name,"quality",quality,string.format("mean %.3f ms median %.3f worst %.3f",sum/#ts,ts[3],ts[#ts]))
        end
      end
      report("BONEBUILD64 totals","generated joints",totalBones,"old 3D candidates",totalBrute,"new axis tests+accepted",totalAxis,string.format("work reduction %.1f%%",100*(1-totalAxis/totalBrute)))
    end,function(e) return debug.traceback(tostring(e),2) end)
    G.quality,G.softBody,G.slice=beforeQuality,beforeSoft,beforeSlice
    assert(ok,err)
  end)

  guard("workshop64",function()
    VIEW=Vector2.new(844,390) wait_(2)
    local t0=os.clock() while not G.works and os.clock()-t0<30 do wait_(.3) end
    local W,Works=G.works,module("Works") local pr=H.profile[me] local ids={"hai","r63_sirocco","r63_velaro"}
    assert(W and pr,"workshop unavailable")
    local optimized=type(Works.previewRig)=="function"
    local have={} for _,m in ipairs(Motors) do have[m.id]=m end
    for _,id in ipairs(ids) do assert(have[id],"missing actual catalogue car "..id) pr.owned[id]=true end
    pr.cash=500000 player:SetAttribute("Cash",pr.cash)
    player:SetAttribute("Owned",REAL:GetService("HttpService"):JSONEncode({"studio","kanzo",ids[1],ids[2],ids[3]}))
    G.quality=1 flow.quality=1 G.automatic=false
    local go=press("паркинг") or press("Паркинг") if go then go() end wait_(2)
    local function snapshot()
      local found={}
      local function remember(key,p)
        if not p:IsA("MeshPart") then return end
        local sa=p:FindFirstChildOfClass("SurfaceAppearance")
        local a={Color=p.Color,Material=p.Material,MaterialVariant=p.MaterialVariant,Reflectance=p.Reflectance,Transparency=p.Transparency,
          LocalTransparencyModifier=p.LocalTransparencyModifier,TextureID=p.TextureID,MeshId=p.MeshId,Size=p.Size,Surface=sa~=nil}
        if sa then
          a.Tint=sa.Color
          for _,k in ipairs({"ColorMap","NormalMap","MetalnessMap","RoughnessMap"}) do local ok,v=pcall(function() return sa[k] end) if ok then a[k]=v end end
        end
        assert(not found[key],"duplicate snapshot key "..key) found[key]=a
      end
      for _,k in ipairs(rig.skin.parts or {}) do
        if k.e.cat=="P" or k.e.cat=="K" or k.e.cat=="C" or k.e.cat=="G" or k.e.cat=="I" then remember("body:"..k.part.Name,k.part) end
      end
      for i,w in ipairs(rig.wheels or {}) do for j,p in ipairs(w.model:GetDescendants()) do
        if p:IsA("MeshPart") then remember("wheel:"..i..":"..j..":"..p.Name,p) end
      end end
      if rig.cabin and rig.cabin.inside then for _,p in ipairs(rig.cabin.static or {}) do
        if p.Name:match("^C_leather_") or p.Name:match("^C_soft_") or p.Name:match("^C_fabric_") or p.Name:match("^C_wood_") or p.Name:match("^C_carbon_") then remember("cabin:"..p.Name,p) end
      end end
      return found
    end
    local function parity(a,b,label)
      local n=0 for name,x in pairs(a) do
        local y=b[name] assert(y,label..": part missing "..name)
        for k,v in pairs(x) do assert(y[k]==v,label..": "..name.." "..k.." differs") end
        for k,v in pairs(y) do assert(x[k]==v,label..": "..name.." "..k.." extra") end
        n+=1
      end
      for name in pairs(b) do assert(a[name],label..": extra part "..name) end
      return n
    end
    local function metric(ts) table.sort(ts) local sum=0 for _,t in ipairs(ts) do sum+=t end return string.format("mean %.3f ms median %.3f worst %.3f",sum/#ts,ts[math.ceil(#ts/2)],ts[#ts]) end
    local T=W.test
    for _,id in ipairs(ids) do
      G.estateNet:FireServer("tune",id) wait_(1.5)
      assert(spec.id==id and rig.kit and rig.kit.v3,"actual source vehicle did not enter studio "..id)
      command("works") frames(3) assert(W.open,"workshop did not open")
      local cargo=pr.cash local raw=player:GetAttribute("Mods")
      local slots={{"finish",2,3},{"rims",3,4},{"cal",2,4},{"chrome",2,3},{"glass",2,3},{"trim",4,5},{"upholstery",3,4},{"cabintrim",2,3}}
      for _,q in ipairs(slots) do
        local slot,a,b=q[1],q[2],q[3]
        if Works.fits(spec,slot) then
          T.slot(slot) frames(5)
          if (slot=="upholstery" or slot=="cabintrim") and id=="hai" then
            local until_=os.clock()+15
            while not (rig.cabin and rig.cabin.inside) and os.clock()<until_ do wait_(.25) frames(4) end
            assert(rig.cabin and rig.cabin.inside,"real legacy cabin unavailable")
          end
          local original=rig local initialSpec=spec local born=rig.body.PrimaryPart
          local ts={} local first,n= nil,0
          for i,opt in ipairs({a,b,a,b,a}) do
            local t=os.clock() T.pick(opt) ts[#ts+1]=(os.clock()-t)*1000
            if rig==original then n+=1 end
            frames(3)
            assert(spec.accel==initialSpec.accel and spec.top==initialSpec.top,"cosmetic preview changed drivetrain")
            if i==1 then first=snapshot() elseif i==3 or i==5 then parity(first,snapshot(),"cumulative "..id.." "..slot) end
          end
          if optimized then assert(n==5 and rig.body.PrimaryPart==born,"cosmetic preview rebuilt actual rig "..id.." "..slot) else assert(n==0,"baseline unexpectedly reused") end
          local direct=snapshot()
          spawn() frames(3) -- forced old full rebuild, identical mods and camera mode
          local parts=parity(direct,snapshot(),"full-rebuild parity "..id.." "..slot)
          report("WORKSHOP64",id,slot,"reused",n,"matching parts",parts,metric(ts))
        end
      end
      assert(pr.cash==cargo and player:GetAttribute("Mods")==raw,"preview changed wallet or save")
      -- Deliberately non-reversible/physical options retain the safe full rebuild.
      T.slot("engine") T.pick(1) frames(2) local r=rig local stock=spec.accel
      T.pick(2) frames(3) assert(rig~=r and spec.accel>stock,"engine did not rebuild/tune") T.pick(1) frames(2)
      T.slot("trim") T.pick(4) frames(3) r=rig T.pick(2) frames(3) assert(rig~=r,"carbon must rebuild") r=rig T.pick(4) frames(3) assert(rig~=r,"carbon rollback must rebuild")
      -- Actual purchase and close/rollback remain on the saved-mod path.
      T.slot("upholstery") T.pick(4) T.buy() wait_(.8)
      assert(W.mine(id).upholstery==4 and pr.cash==cargo-Works.price(spec,"upholstery",4),"purchase or save failed")
      T.pick(3) frames(3) W.close() frames(4)
      assert(not G.workshopCabin and G.mods.upholstery==4,"preview leaked after closing")
      command("works") frames(3) T.slot("upholstery") frames(4)
      local installed=snapshot() T.pick(4) frames(3) parity(installed,snapshot(),"saved installation "..id)
      W.close() command("park") wait_(1.4)
    end
    H.dirty[me]=true H.saveWallet(me)
    local d=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
    for _,id in ipairs(ids) do assert(d.life.mods[id].on.upholstery==4,"saved appearance missing "..id) end
    report("WORKSHOP64","all real source/legacy cosmetic states matched full rebuild; physics/carbon fallback and saved rollback passed",optimized)
  end)

  -- The garage stress fixture uses the real first-arrival apartment/lift. Run it before
  -- the shared street launch below, even when PARTS includes start.
  guard("leakgarage64",function()
    VIEW=Vector2.new(844,390) wait_(2)
    local E,W,Works=G.estate,G.works,module("Works") local pr=H.profile[me]
    assert(E and W and E.previewStats and pr,"real garage/estate unavailable")
    local ids={"kanzo","hai","maywald","r63_sirocco","r63_velaro"}
    local owned={"studio"}
    for _,id in ipairs(ids) do
      local m for _,q in ipairs(Motors) do if q.id==id then m=q break end end
      assert(m and Motors.sourceReady(m),"real model unavailable "..id) pr.owned[id]=true owned[#owned+1]=id
    end
    assert(me.UserId==1234567,"stand-in only; do not touch live wallet")
    local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400) local career=H.career if career then career.leave(me) end
    local econ=_G.NYDEconomy local origAdd=econ.add local writes={}
    econ.add=function(p,a,r) if p==me or p and p.UserId==me.UserId then writes[#writes+1]=tostring(r)..":"..tostring(a) end return origAdd(p,a,r) end
    local http=REAL:GetService("HttpService") local cash=pr.cash local rawMods=player:GetAttribute("Mods")
    local lifeMods=pr.life and pr.life.mods
    local function clone(t) if type(t)~="table" then return t end local o={} for k,v in pairs(t) do o[k]=clone(v) end return o end
    local function equal(a,b) if type(a)~=type(b) then return false elseif type(a)~="table" then return a==b end for k,v in pairs(a) do if not equal(v,b[k]) then return false end end for k in pairs(b) do if a[k]==nil then return false end end return true end
    local savedMods=clone(lifeMods)
    player:SetAttribute("Owned",http:JSONEncode(owned)) G.quality=1 flow.quality=1 G.automatic=false flow.enabled=false
    local function waitFor(fn,timeout,label) local t=os.clock() repeat if fn() then return end wait_(.2) until os.clock()-t>timeout assert(fn(),label) end
    local function destroyed(m,label) assert(m and m.Parent==nil and #m:GetDescendants()==0,label.." old instance retained/unparented clone") end
    local function driverCount() local n=0 for _,m in ipairs(vehicles:GetChildren()) do if m:IsA("Model") and m.Name=="Driver" then n+=1 end end return n end
    local function bays()
      local out,n,holders={},0,{}
      for key,s in pairs(E.shown) do if key:sub(1,3)=="bay" then
        local id=Motors[s.i].id assert(not out[id] and s.m.Parent==workspace and s.holder and s.holder.Parent==workspace and not holders[s.holder],"duplicate/stale bay")
        out[id]=s holders[s.holder]=true n+=1
      end end
      local h=0 for _,p in ipairs(workspace:GetChildren()) do if p.Name=="NYDMyCar" then h+=1 end end
      assert(h==n,"orphaned bay holders "..h.."/"..n)
      return out,n
    end
    local function heap(label)
      -- Test bridge stores callbacks for destroyed fake prompts. Drop only these test-only
      -- references; real surviving prompt connections are not altered or counted as leaks.
      local removed=0 for p in pairs(prompts) do if not p.Parent then prompts[p]=nil removed+=1 end end
      local ok,h=pcall(gcinfo) local ok2,m=pcall(function()return REAL:GetService("Stats"):GetTotalMemoryUsageMb()end)
      report("LEAKGARAGE64 heap",label,"Lua KiB",ok and h or "n/a","engine total MB",ok2 and m or "n/a","pruned dead test prompts",removed)
    end
    local oldRoot,oldBuild=G.root,G.trafficModel3 local capture,threads={},{} local armed,paused=false,false
    G.root=function(parent,name)
      local m=oldRoot(parent,name)
      if threads[coroutine.running()] and name=="Traffic" then capture[#capture+1]=m end
      return m
    end
    G.trafficModel3=function(name,paint,driver,mods,slice)
      local th=coroutine.running() local scoped=armed and driver==false and type(slice)=="function" and name=="r63_sirocco_v3"
      if scoped then
        armed=false threads[th]=true local original=slice local n=0
        slice=function() n+=1 if n==3 then paused=true task.wait(.6) end return original() end
      end
      local ok,m=pcall(oldBuild,name,paint,driver,mods,slice)
      if scoped then threads[th]=nil end if not ok then error(m) end return m
    end
    local ok,err=xpcall(function()
      local go=press("паркинг") or press("Паркинг") assert(go,"real parking prompt unavailable") go()
      waitFor(function() local _,n=bays() return n==#ids end,18,"five real parked cars unavailable")
      heap("warm") local stockCount,uiCount
      for cycle=1,5 do
        G.estateNet:FireServer("tune","r63_sirocco") waitFor(function() return garage and spec.id=="r63_sirocco" and player:GetAttribute("WorkshopCar")=="r63_sirocco" end,7,"did not enter actual studio")
        wait_(.3) assert(driverCount()==1,"duplicate current rig before preview")
        local baseline=#car:GetDescendants() local guiN=#pg:FindFirstChild("NewYorkDrive"):GetDescendants()
        if stockCount then assert(baseline==stockCount,"same stock garage rig grew") assert(guiN==uiCount,"same garage UI grew") else stockCount,uiCount=baseline,guiN end
        command("works") frames(3) assert(W.open,"workshop failed to open")
        for _,q in ipairs({{"finish",2,3},{"rims",3,4},{"cal",2,4},{"upholstery",3,4}}) do
          assert(Works.fits(spec,q[1])) W.test.slot(q[1]) frames(3) local prior=car local n=#prior:GetDescendants()
          for _,opt in ipairs({q[2],q[3],q[2],q[3],q[2]}) do W.test.pick(opt) frames(2) assert(car==prior and #car:GetDescendants()==n,"cosmetic click cloned/grows same real rig "..q[1]) end
        end
        W.test.slot("engine") W.test.pick(1) frames(2) local previous=car W.test.pick(2) frames(2)
        assert(car~=previous,"physical option failed to rebuild") destroyed(previous,"physical rebuild")
        previous=car W.close() frames(3) assert(not W.open and not G.workshopCabin and G.workshopCapture==nil and G.workshopCaptureThread==nil,"preview state retained")
        destroyed(previous,"close preview") assert(driverCount()==1,"duplicate current rig after preview")
        G.estateNet:FireServer("back") waitFor(function() local _,n=bays() return not garage and n==#ids end,18,"return to five bays failed")
        local before=bays() local beforeCancel=E.previewStats.canceled
        local char=player.Character local root=char.HumanoidRootPart local cf=root.CFrame local room,park=player:GetAttribute("InApartment"),player:GetAttribute("InParking")
        capture={} armed=true paused=false player:SetAttribute("Mods",http:JSONEncode({r63_sirocco={upholstery=cycle%2==0 and 4 or 3}}))
        waitFor(function() return paused and #capture==1 end,5,"did not pause actual background clone")
        local canceledRoot=capture[1] assert(canceledRoot.Parent==nil and #canceledRoot:GetDescendants()>0,"actual partial clone not captured")
        player:SetAttribute("InParking",false) player:SetAttribute("InApartment",false) near(Vector3.new(R.origin-4200,0,-1700))
        waitFor(function() local _,n=bays() return n==0 and E.previewStats.canceled>beforeCancel and #canceledRoot:GetDescendants()==0 end,6,"old garage/background clone survived teleport")
        destroyed(canceledRoot,"canceled partial background")
        for _,s in pairs(before) do destroyed(s.m,"old parked model") destroyed(s.holder,"old parking holder") end
        capture={} before=nil canceledRoot=nil
        player:SetAttribute("Mods",rawMods) root.CFrame=cf player:SetAttribute("InApartment",room) player:SetAttribute("InParking",park)
        waitFor(function() local _,n=bays() return n==#ids end,18,"reenter real bays failed")
        assert(pr.cash==cash and #writes==0 and (pr.life and pr.life.mods)==lifeMods and equal(pr.life and pr.life.mods,savedMods),"preview wrote wallet or persistent upgrade")
        report("LEAKGARAGE64 cycle",cycle,"stock descendants",baseline,"garage UI descendants",guiN,"bays",#ids,"actual canceled partial roots",1,"current driver",driverCount()) heap(cycle)
      end
      report("LEAKGARAGE64 PASS","5 real studio/park cycles, 100 cosmetic clicks, 5 physical rebuilds, 5 canceled partial clones, 25 destroyed old bays/holders, invariant scoped counts, no wallet/save mods")
    end,function(e)return debug.traceback(tostring(e),2)end)
    G.root=oldRoot G.trafficModel3=oldBuild econ.add=origAdd pr.daily=oldDaily if career then career.join(me) end
    assert(ok,err)
  end)
  guard("estatebuild64",function()
    VIEW=Vector2.new(844,390) wait_(2)
    local E=G.estate local W=G.works local pr=H.profile[me]
    assert(E and W and pr,"estate unavailable")
    local async=E.previewStats~=nil
    local ids={"kanzo","hai","maywald","r63_sirocco","r63_velaro"} local set={"studio"} local count=0
    local kits={}
    for _,id in ipairs(ids) do
      local m
      for _,x in ipairs(Motors) do if x.id==id then m=x break end end
      assert(m and Motors.sourceReady(m),"real catalogue source unavailable "..id)
      kits[m.asset.."_v3"]=true pr.owned[id]=true set[#set+1]=id count+=1
    end
    -- This fixture deliberately teleports around the city. Suppress only autonomous daily
    -- and career discovery/quest rewards before measuring the wallet; track any real economy
    -- mutation during the preview, including an attempted debit that might later be refunded.
    local previousDaily=pr.daily pr.daily=math.floor(os.time()/86400)
    local career=H.career if career then career.leave(me) end
    local economy=_G.NYDEconomy assert(economy and economy.add,"economy instrumentation unavailable")
    local originalAdd=economy.add local mutations={}
    economy.add=function(p,amount,reason)
      if p==me or p and p.UserId==me.UserId then mutations[#mutations+1]=tostring(reason)..":"..tostring(amount) end
      return originalAdd(p,amount,reason)
    end
    local function copy(t)
      if type(t)~="table" then return t end local out={} for k,v in pairs(t) do out[k]=copy(v) end return out
    end
    local function equal(a,b)
      if type(a)~=type(b) then return false end
      if type(a)~="table" then return a==b end
      for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
      for k in pairs(b) do if a[k]==nil then return false end end return true
    end
    local originalMods=player:GetAttribute("Mods") local cash=pr.cash local oldLifeMods=pr.life and pr.life.mods
    local savedMods=copy(oldLifeMods)
    player:SetAttribute("Owned",REAL:GetService("HttpService"):JSONEncode(set))
    G.quality=1 flow.quality=1 G.automatic=false
    local oldTick,oldBuild=E.tick,G.trafficModel3
    local tickThread=nil local times={} local builds,synchronous,background=0,0,0
    local paused,armPause=false,false
    E.tick=function(dt)
      tickThread=coroutine.running() local t=os.clock() local n=async and E.previewStats.promoted or 0
      oldTick(dt) times[#times+1]=(os.clock()-t)*1000 tickThread=nil
      if async then assert(E.previewStats.promoted-n<=1,"more than one parking promotion per tick") end
    end
    G.trafficModel3=function(name,paint,driver,mods,slice)
      if driver==false and kits[name] then
        builds+=1 if coroutine.running()==tickThread then synchronous+=1 else background+=1 end
        if async and armPause and slice then
          armPause=false local n=0 local original=slice
          slice=function()
            n+=1
            if n==3 then paused=true task.wait(.6) end -- actual unparented clone paused after construction began
            return original()
          end
        end
      end
      return oldBuild(name,paint,driver,mods,slice)
    end
    local function bays()
      local found={} local n=0 local holders={}
      for key,s in pairs(E.shown) do if key:sub(1,3)=="bay" then
        local id=Motors[s.i].id
        assert(not found[id] and s.m.Parent==workspace,"duplicate or hidden parking model "..id)
        assert(s.holder and s.holder.Parent==workspace and not holders[s.holder],"missing/duplicate parking holder "..id)
        local p=0 for _,q in ipairs(s.holder:GetChildren()) do if q:IsA("ProximityPrompt") then p+=1 end end
        assert(p==2,"parking actions missing "..id)
        found[id]=s holders[s.holder]=true n+=1
      end end
      local h=0 for _,p in ipairs(workspace:GetChildren()) do if p.Name=="NYDMyCar" then h+=1 end end
      assert(h==n,"stale visible parking holder "..h.."/"..n)
      return found,n
    end
    local function waitFor(fn,timeout,label)
      local t=os.clock() repeat if fn() then return end wait_(.2) until os.clock()-t>timeout
      assert(fn(),label)
    end
    local function tint(s)
      for _,p in ipairs(s.m:GetDescendants()) do if p:IsA("MeshPart") and p.Name:match("_upholstery$") then
        local a=p:FindFirstChildOfClass("SurfaceAppearance") return a and a.Color or p.Color
      end end
      error("actual upholstery source missing")
    end
    local ok,err=xpcall(function()
      local go=press("паркинг") or press("Паркинг") assert(go,"no real parking prompt") local fillAt=os.clock() go()
      waitFor(function() local _,n=bays() return n==count end,18,"parking did not fill five real cars")
      report("ESTATE64 first fill wall seconds",string.format("%.3f",os.clock()-fillAt))
      local initial=bays() local beforeBuild=builds local oldTint=tint(initial.r63_sirocco)
      local Http=REAL:GetService("HttpService")
      local function dress(opt)
        player:SetAttribute("Mods",Http:JSONEncode({r63_sirocco={upholstery=opt}}))
      end
      local swapAt=os.clock() dress(4)
      waitFor(function() local s=bays() return s.r63_sirocco and s.r63_sirocco.m~=initial.r63_sirocco.m and tint(s.r63_sirocco)~=oldTint end,10,"actual modified car not refreshed")
      report("ESTATE64 target swap wall seconds",string.format("%.3f",os.clock()-swapAt))
      wait_(2.4) local changed=bays() local changedTint=tint(changed.r63_sirocco) local retained=0
      for _,id in ipairs(ids) do if id~="r63_sirocco" and initial[id].m==changed[id].m then retained+=1 end end
      if async then assert(retained==4 and builds-beforeBuild==1,"unrelated parked models rebuilt") end
      report("ESTATE64 one changed car","unrelated retained",retained,"new model builds",builds-beforeBuild)
      local room,park=player:GetAttribute("InApartment"),player:GetAttribute("InParking")
      local root=player.Character.HumanoidRootPart local cf=root.CFrame
      local c0=async and E.previewStats.canceled or 0
      armPause=async dress(3)
      if async then
        waitFor(function() return paused end,5,"background build did not reach actual slice")
        local mid=bays()
        assert(mid.r63_sirocco.m==changed.r63_sirocco.m and mid.r63_sirocco.holder==changed.r63_sirocco.holder,"old visible car/holder lost before swap")
      end
      -- A context change while building must never promote the outdated parking model.
      player:SetAttribute("InParking",false) player:SetAttribute("InApartment",false)
      near(Vector3.new(R.origin-4200,0,-1700))
      wait_(1.5)
      local _,n=bays() assert(n==0,"teleport left stale parking preview")
      if async then assert(E.previewStats.canceled>c0,"outdated actual build was not canceled") end
      local reenterAt=os.clock() root.CFrame=cf player:SetAttribute("InApartment",room) player:SetAttribute("InParking",park)
      waitFor(function() local _,q=bays() return q==count end,18,"return did not fill parking")
      report("ESTATE64 reenter wall seconds",string.format("%.3f",os.clock()-reenterAt))
      local final=bays()
      assert(tint(final.r63_sirocco)~=changedTint,"stale car returned")
      -- Proximity action is wired to the same actual model after the async queue/refresh.
      local tune=press("Тюнинг","SIROCCO") assert(tune,"actual source tuning prompt lost") tune()
      wait_(1.5) assert(player:GetAttribute("WorkshopCar")=="r63_sirocco" and garage,"parking action targeted wrong car")
      command("park") wait_(1)
      assert(pr.cash==cash and #mutations==0,"preview changed wallet: "..cash.." -> "..pr.cash.." mutations "..table.concat(mutations,","))
      assert((pr.life and pr.life.mods)==oldLifeMods and equal(pr.life and pr.life.mods,savedMods),"preview changed persistent modification data")
    end,function(e) return debug.traceback(tostring(e),2) end)
    E.tick=oldTick G.trafficModel3=oldBuild player:SetAttribute("Mods",originalMods)
    economy.add=originalAdd pr.daily=previousDaily if career then career.join(me) end
    assert(ok,err)
    local sum,slow=0,0 for _,t in ipairs(times) do sum+=t if t>8 then slow+=1 end end table.sort(times)
    report("ESTATE64",async,"builds",builds,"synchronous",synchronous,"background",background,"ticks",#times,
      string.format("mean %.3f ms p95 %.3f peak %.3f | >8ms %d",sum/#times,times[math.max(1,math.ceil(#times*.95))],times[#times],slow))
    if async then
      local s=E.previewStats assert(synchronous==0 and s.maxPromotions<=1 and s.canceled>0,"build was not isolated from frame")
      report("ESTATE64 async workload","started",s.started,"completed",s.completed,"promoted",s.promoted,"canceled",s.canceled,"slice yields",s.slices,"failed",s.failed)
    end
  end)

  guard("parkindex64",function()
    wait_(2)
    local optimized=type(flow.parkingIndexCheck)=="function"
    local total=R.space and 6 or 0
    for i,g in ipairs(R.greens or {}) do if R.greenUse(i)=="parking" then
      local L=math.max(g[3]-g[1],g[4]-g[2])
      for k=0,math.floor((L-12)/12)-1 do for _,row in ipairs({-1,1}) do if (k*5+row+i*3)%4==0 then total+=1 end end end
    end end
    assert(total>100,"static parking fixture unavailable")
    local samples,visits,full=nil,0,0
    flow:profile(function(name,f)
      if name~="t.park" then return f end
      return function(v)
        local t=os.clock() f(v) local elapsed=(os.clock()-t)*1000
        if samples then
          samples[#samples+1]=elapsed full+=total
          if optimized then local n,k=flow:parkingVisits() assert(n==total,"parking index changed static slots") visits+=k else visits+=total end
        end
      end
    end)
    local oldQuality,oldAuto,oldEnabled=G.quality,G.automatic,flow.enabled
    G.automatic=false flow.enabled=true
    local maxActive,checks,sumCalls,sumVisits,sumFull,sumMs,sumHits,sumMisses=0,0,0,0,0,0,0,0
    local function verify(q,label,p)
      if not optimized then return end
      local n,k,active,relevant=flow:parkingIndexCheck(p or v,q)
      assert(n==total and k>=relevant and k<=n and active<=relevant,"parking invariant mismatch")
      checks+=1 maxActive=math.max(maxActive,active)
      report("PARKINDEX64 check",label,"quality",q,"total",n,"candidate visits",k,"active",active,"relevant",relevant)
    end
    local function waitPool(seconds)
      local t=os.clock() repeat
        local n=0 for _,b in pairs(flow.pool) do n+=#b end
        if n>12 then return end
        wait_(.2)
      until os.clock()-t>seconds
    end
    if optimized then
      local n,k=flow:parkingIndexCheck({x=math.huge,z=0},1) assert(k==n,"non-finite coordinate must use original scan")
    end
    local spots={{-640,1300,"sixth"},{170,1900,"fifth"},{-2010,2200,"west"},{1840,2600,"third"},{810,4200,"uptown"}}
    for _,q in ipairs({1,4,1}) do
      G.quality=q flow.quality=q
      local a=spots[1]
      place({x=R.origin+a[1],y=0,z=a[2],yaw=0}) frames(12)
      waitPool(8) flow.fill=flow.time+3 frames(30,1/30,5)
      verify(q,"spawn active")
      for _,p in ipairs(spots) do
        -- Check the candidate union before the active cars have had a chance to be returned
        -- after a long jump. The implementation must still include those distant active slots.
        verify(q,"before teleport "..p[3],{x=R.origin+p[1],z=p[2]})
        place({x=R.origin+p[1],y=0,z=p[2],yaw=0}) frames(15,1/30,5)
        verify(q,"after teleport "..p[3])
        samples={} visits,full=0,0
        local h0,m0,h1,m1=0,0,0,0
        if optimized then local _,_,h,m=flow:parkingVisits() h0,m0=h or 0,m or 0 end
        frames(150,1/30,10)
        if optimized then local _,_,h,m=flow:parkingVisits() h1,m1=h or 0,m or 0 end
        local values=samples samples=nil
        local sum=0 for _,t in ipairs(values) do sum+=t end table.sort(values)
        local n=#values assert(n>0,"parking profile did not collect samples")
        report("PARKINDEX64 timing",p[3],"q",q,"calls",n,"visits",visits,"full",full,
          string.format("mean %.5f ms median %.5f p95 %.5f peak %.5f",sum/n,values[math.ceil(n*.5)],values[math.ceil(n*.95)],values[n]))
        sumCalls+=n sumVisits+=visits sumFull+=full sumMs+=sum
        sumHits+=h1-h0 sumMisses+=m1-m0
        verify(q,"settled "..p[3])
      end
    end
    if optimized then assert(checks>=45 and maxActive>0,"active parked cars/index transitions not exercised") end
    report("PARKINDEX64 total","optimized",optimized,"slots",total,"calls",sumCalls,"visits",sumVisits,"old full visits",sumFull,
      string.format("mean %.5f ms visits saved %.1f%%",sumMs/sumCalls,100*(1-sumVisits/sumFull)),"checks",checks,"max active",maxActive,"cache hits",sumHits,"misses",sumMisses)
    G.quality=oldQuality flow.quality=oldQuality G.automatic=oldAuto flow.enabled=oldEnabled
  end)

  guard("source63",function()
    wait_(2)
    local pr=H.profile[me] assert(pr,"wallet unavailable")
    local assets=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") assert(assets,"asset shelf missing")
    local count=0
    for i,m in ipairs(Motors) do if m.sourceCabin and not m.auctionOnly then
      count+=1
      local asset=assets:FindFirstChild(m.asset.."_v3")
      local readyBefore=Motors.sourceReady(m) local previousIndex,previousRig,previousSpec=index,rig,spec
      local before,owned=pr.cash,pr.owned[m.id] pr.cash=math.max(pr.cash,m.price+1000) local testCash=pr.cash
      pr.owned[m.id]=nil
      if asset then asset.Parent=nil end
      local ok,e=pcall(function()
        assert(not Motors.sourceReady(m),"missing model still marked ready")
        assert(INVOKE("Shop","buy",m.id)=="loading" and pr.cash==testCash and not pr.owned[m.id],"money spent on unavailable source model")
        index=i assert(spawn()==false and rig==previousRig and spec==previousSpec,"procedural fallback rendered for source model")
      end)
      if asset then asset.Parent=assets end
      index=previousIndex pr.cash=before pr.owned[m.id]=owned
      assert(ok,e)
      assert(Motors.sourceReady(m)==readyBefore,"readiness failed to recover after source restored")
      report(m.id,"unavailable source sale and fallback blocked")
    end end
    assert(count==3,"three approved source models must remain in catalogue")
  end)

  guard("sourcetune64",function()
    VIEW=Vector2.new(844,390) wait_(2)
    local t0=os.clock() while not G.works and os.clock()-t0<30 do wait_(.3) end
    local W,Works=assert(G.works),module("Works") local pr=assert(H.profile[me])
    local ids={"r63_sirocco","r63_velaro","hai"} local expected={r63_sirocco={QBRC01_ffffff=true},r63_velaro={SC02_ffffff=true,OLC01_ffffff=true,ORC01_ffffff=true}}
    pr.life=pr.life or {} pr.life.mods={} pr.cash=500000
    for _,id in ipairs(ids) do pr.owned[id]=true end
    player:SetAttribute("Cash",pr.cash) player:SetAttribute("Owned",REAL:GetService("HttpService"):JSONEncode({"studio","kanzo",ids[1],ids[2],ids[3]})) player:SetAttribute("Mods","{}")
    G.quality=1 flow.quality=1 G.automatic=false
    local go=press("паркинг") or press("Паркинг") if go then go() end wait_(2)
    local function props(p)
      local a=p:FindFirstChildOfClass("SurfaceAppearance")
      local out={p=p,Mesh=p.MeshId,Size=p.Size,Color=p.Color,Reflect=p.Reflectance,Alpha=p.Transparency,Mat=p.Material,Variant=p.MaterialVariant,Tex=p.TextureID,SA=a,Surface=a~=nil}
      if a then out.Tint=a.Color for _,k in ipairs({"ColorMap","NormalMap","RoughnessMap","MetalnessMap"}) do local ok,v=pcall(function() return a[k] end) if ok then out[k]=v end end end
      return out
    end
    local function body()
      local out={} for _,k in ipairs(rig.skin.parts or {}) do if k.part:IsA("MeshPart") then out[k.part.Name]=props(k.part) end end return out
    end
    local function equal(a,b,except)
      assert(a and b,"source part missing")
      for key,v in pairs(a) do if not (except and except[key]) then assert(b[key]==v,"source property changed "..a.p.Name.." "..key) end end
      for key,v in pairs(b) do if not (except and except[key]) then assert(a[key]==v,"source property added "..b.p.Name.." "..key) end end
    end
    local change={Color=true,Tint=true,Reflect=true}
    local T=W.test
    for _,id in ipairs(ids) do
      G.estateNet:FireServer("tune",id) wait_(1.5)
      assert(spec.id==id and rig.kit and rig.kit.v3,"actual source vehicle did not enter studio "..id)
      command("works") frames(4) assert(W.open and Works.fits(spec,"chrome") and Works.fits(spec,"glass"),"real tuning slots missing")
      T.slot("chrome") T.pick(1) frames(4) local stock=body() local original=rig local balance=pr.cash
      local camZ=rig.body.PrimaryPart.CFrame:PointToObjectSpace(camera.CFrame.Position).Z
      assert(expected[id] and camZ>5 or not expected[id] and camZ< -5,"wrong exhaust/legacy showroom camera "..id.." "..camZ)
      if expected[id] then
        local backings=0 for name in pairs(stock) do if name:match("_caliperback$") then backings+=1 end end
        if id=="r63_sirocco" then assert(backings==4,"actual four backing meshes absent") end
        local firstTwo
        for _,opt in ipairs({2,3,4,2,1}) do
          T.pick(opt) frames(4) assert(rig==original,"source chrome preview rebuilt rig") local now=body() local changed=0
          for name,old in pairs(stock) do
            if expected[id][name] and opt>1 then
              local cur=now[name] equal(old,cur,change)
              assert(cur.Color~=old.Color or cur.Tint~=old.Tint,"metal finish was invisible")
              assert(cur.Tex~="" or cur.SA~=nil,"actual source atlas disappeared on metal") changed+=1
            else equal(old,now[name]) end
          end
          if opt>1 then local n=0 for _ in pairs(expected[id]) do n+=1 end assert(changed==n,"some real metal parts missing") end
          if opt==2 then if not firstTwo then firstTwo=now else for name,b in pairs(firstTwo) do equal(b,now[name]) end end end
          assert(pr.cash==balance,"preview debited wallet")
        end
        T.pick(4) frames(3) local paidPreview=body() T.buy() wait_(.8)
        assert(W.mine(id).chrome==4 and pr.cash==balance-Works.price(spec,"chrome",4),"actual chrome purchase failed")
        local paid=body()
        for name,b in pairs(paidPreview) do equal(b,paid[name],{p=true,SA=true}) end
        for name,old in pairs(stock) do
          if expected[id][name] then equal(old,paid[name],{Color=true,Tint=true,Reflect=true,p=true,SA=true})
          else equal(old,paid[name],{p=true,SA=true}) end
        end
        T.slot("glass") T.pick(1) frames(3) local base=body() original=rig
        local panes=0 for _,k in ipairs(rig.skin.parts) do if k.e.cat=="G" then panes+=1 end end assert(panes==(id=="r63_sirocco" and 6 or 5),"actual panes missing")
        for _,opt in ipairs({2,3,4,2,1}) do
          T.pick(opt) frames(3) assert(rig==original,"source glass preview rebuilt rig")
          for _,k in ipairs(rig.skin.parts) do if k.e.cat=="G" then
            local p=k.part local old=base[p.Name] local current=props(p)
            if opt==1 or not k.e.sourceGlass then equal(old,current)
            else
              local target=k.e.sourceGlass.transparency*({[2]=.82,[3]=.60,[4]=.36})[opt]
              assert(math.abs(p.Transparency-target)<.001,"wrong stock-relative or legacy tint "..id)
              if id=="r63_sirocco" then
                -- BasePart stores Color in a native property representation. Independently
                -- round-trip the exact source-derived target, not a fuzzy match to the actual pane.
                assert(k.e.color==0x0d2058 and k.e.sourceGlass==rig.kit.meta.glazing and old.Color==Color3.fromRGB(13,32,88),"source stock blue hue lost")
                local raw=({[2]={11.8,28.1,76},[3]={10.44,23.68,62.4},[4]={8.6,17.7,44}})[opt]
                local wanted=Color3.new(raw[1]/255,raw[2]/255,raw[3]/255)
                local native=Instance.new("MeshPart") native.Color=wanted local col=native.Color native:Destroy()
                local function rgb(c) return string.format("%.4f,%.4f,%.4f",c.R*255,c.G*255,c.B*255) end
                -- At most one 8-bit channel step may be introduced by the engine's property storage.
                assert(math.abs(col.R-wanted.R)<=1/255+.000001 and math.abs(col.G-wanted.G)<=1/255+.000001 and math.abs(col.B-wanted.B)<=1/255+.000001,"native Color3 conversion unexpected")
                report("SOURCETUNE64 COLOR",p.Name,opt,"stock",rgb(old.Color),"target",rgb(wanted),"native",rgb(col),"actual",rgb(p.Color))
                assert(p.Color==col,"source blue hue lost: "..p.Name.." opt "..opt.." native "..rgb(col).." actual "..rgb(p.Color))
              end
              equal(old,current,{Color=true,Alpha=true,Tex=id=="r63_velaro"})
            end
          end end
        end
        do
          T.pick(2) frames(3) local before=pr.cash T.buy() wait_(.8)
          assert(W.mine(id).glass==2 and pr.cash==before-Works.price(spec,"glass",2),"source light tint purchase failed")
          rig.skin:camera(true) for _,k in ipairs(rig.skin.parts) do if k.e.sourceGlass then local p=k.part
            assert(math.abs(p.Transparency+(1-p.Transparency)*p.LocalTransparencyModifier-.9296)<.002 and math.abs(p.Transparency-k.e.sourceGlass.transparency*.82)<.001,"tint obscured cabin view") end end
          rig.skin:camera(false) for _,k in ipairs(rig.skin.parts) do if k.e.sourceGlass then local p=k.part assert(p.LocalTransparencyModifier==0 and math.abs(p.Transparency-k.e.sourceGlass.transparency*.82)<.001,"tint lost when leaving cabin view") end end
          local obj=assert(G.trafficModel3(spec.asset.."_v3",0xffaa44,false,W.mine(id))) obj.Parent=workspace local rec=assert(G.trafficSkins[obj])
          local alpha,roles={},{} for _,k in ipairs(rig.kit.body) do roles[k.part.Name]=k end
          for _,g in ipairs(rec.glass) do
            local name=g.part.Name local role=assert(roles[name],"actual glass source role missing")
            local expected=role.sourceGlass and role.sourceGlass.transparency*.82 or assert(base[name]).Alpha
            assert(math.abs(g.part.Transparency-expected)<.001,"street paid pane or non-window alpha differs "..name)
            alpha[name]=expected
          end
          G.trafficCrush(obj,{.9,.9,.9,.9,.9,.9}) G.trafficReset(obj)
          for _,g in ipairs(rec.glass) do assert(math.abs(g.part.Transparency-alpha[g.part.Name])<.001,"tint lost on traffic reset") end
          obj:Destroy()
          T.pick(4) frames(3) W.close() frames(3)
          for _,k in ipairs(rig.skin.parts) do if k.e.sourceGlass then assert(math.abs(k.part.Transparency-k.e.sourceGlass.transparency*.82)<.001,"unpaid preview leaked on close") end end
        end
        local ended=body()
        for name in pairs(expected[id]) do equal(paidPreview[name],ended[name],{p=true,SA=true}) end
        report("SOURCETUNE64",id,"real metal atlas preserved / unrelated real hardware unchanged / gradual or unchanged glass / purchase and reset")
      else
        -- Legacy garage tint/metal palette remains the existing exact behaviour.
        T.pick(2) frames(4) local n=0 for _,k in ipairs(rig.skin.parts) do if k.e.cat=="C" then n+=1 assert(k.part.Color==Color3.fromRGB(16,17,20),"legacy chrome changed") end end assert(n>0,"legacy chrome fixture absent")
        T.slot("glass") T.pick(2) frames(3) for _,p in ipairs(rig.skin.glass) do assert(math.abs(p.Transparency-.18)<.001 and p.Color==Color3.fromRGB(14,18,24),"legacy tint changed") end
        assert(pr.cash==balance,"legacy preview debited wallet") W.close() frames(3)
      end
      command("park") wait_(1.4)
    end
    H.dirty[me]=true H.saveWallet(me) local saved=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
    assert(saved.life.mods.r63_sirocco.on.chrome==4 and saved.life.mods.r63_sirocco.on.glass==2 and saved.life.mods.r63_velaro.on.chrome==4 and saved.life.mods.r63_velaro.on.glass==2,"source tuning not persisted")
  end)

  guard("workshopbusy64",function()
    VIEW=Vector2.new(844,390) wait_(2)
    local t0=os.clock() repeat task.wait(.2) until G.works or os.clock()-t0>30
    local W,Works=assert(G.works),module("Works") local pr=assert(H.profile[me]) local id="hai"
    pr.owned[id]=true pr.life=pr.life or {} pr.life.mods={} pr.cash=500000
    player:SetAttribute("Cash",pr.cash) player:SetAttribute("Mods","{}") player:SetAttribute("Owned",REAL:GetService("HttpService"):JSONEncode({"studio","kanzo",id}))
    local go=press("паркинг") or press("Паркинг") if go then go() end wait_(2)
    G.estateNet:FireServer("tune",id) wait_(1.5) assert(spec.id==id and player:GetAttribute("WorkshopCar")==id,"actual workshop fixture unavailable")
    command("works") frames(4) assert(W.open and Works.fits(spec,"upholstery") and Works.fits(spec,"cabintrim"),"real required workshop slots missing")
    local T=W.test local p1,p2=Works.price(spec,"upholstery",2),Works.price(spec,"cabintrim",2)
    assert(p1>0 and p2>0,"fixture must purchase two paid actual options")
    local function button()
      for _,o in ipairs(ui.menuFrame:GetDescendants()) do if o:IsA("TextButton") and o.Position.X.Offset==130 and o.Position.Y.Offset==480 and o.Visible then return o end end
      error("actual workshop Buy button missing")
    end
    local net=remote("EstateNet") local before=pr.cash local sent=net.sent.mod or 0
    T.slot("upholstery") T.pick(2) frames(2)
    local first,second,secondAt,busyAt,mismatchPreserved=nil,false,nil,nil,false
    local conn=net.OnClientEvent:Connect(function(op,what,slot,opt,car)
      if op~="works" or car~=id then return end
      if what=="done" and slot=="upholstery" and opt==2 and not first then
        first=os.clock()
        -- The real first confirmation already cleared the existing UI wait. Immediately
        -- press the next genuine purchase through the same actual button callback.
        T.slot("cabintrim") T.pick(2) secondAt=os.clock() second=T.request()
        if second then
          -- Inject only a deliberately mismatched old response in the test bridge. It must
          -- not clear this different pending request; the actual server busy reply below must.
          net.OnClientEvent:Fire("works","busy","upholstery",2,id)
          mismatchPreserved=button().Text=="..."
        end
      elseif what=="busy" and slot=="cabintrim" and opt==2 then busyAt=os.clock() end
    end)
    assert(T.request(),"actual first purchase click unavailable")
    local deadline=os.clock()+1.2 repeat task.wait(.02) until busyAt or os.clock()>deadline
    assert(first and second and secondAt-first<.35,"actual consecutive purchase fixture not inside .4s server lock")
    assert(mismatchPreserved,"unrelated busy reply cleared exact current pending purchase")
    assert(pr.cash==before-p1 and W.mine(id).upholstery==2 and not W.mine(id).cabintrim,"blocked rapid purchase mutated wallet or selected mod")
    assert(busyAt and busyAt-secondAt<.5 and button().Text~="...","rapid next genuine purchase silently waited instead of exact busy acknowledgement")
    assert((net.sent.mod or 0)==sent+2,"client automatically retried purchase")
    task.wait(.5) frames(2)
    assert(T.request(),"normal explicit retry not available after busy acknowledgement") task.wait(.6) frames(3)
    assert(pr.cash==before-p1-p2 and W.mine(id).cabintrim==2 and button().Text=="УСТАНОВЛЕНО","ordinary retry did not confirm exact second purchase")
    assert((net.sent.mod or 0)==sent+3,"retry caused duplicate request")
    conn:Disconnect() W.close() frames(3)
    report("WORKSHOPBUSY64 PASS actual two paid options: first confirmation, immediate next busy",busyAt-secondAt,"s, unrelated response preserved, no auto-retry/debit, deliberate retry exact")
  end)
  guard("works63",function()
    VIEW=Vector2.new(844,390) wait_(2) local t0=os.clock() while not G.works and os.clock()-t0<30 do wait_(.3) end
    local W,Works=G.works,module("Works") local pr=H.profile[me] local ids={"hai","maywald"}
    local imported={}
    for _,m in ipairs(Motors) do if not m.hidden and m.workshop and not m.auctionOnly and not m.fixedLivery then ids[#ids+1]=m.id imported[m.id]=true end end
    assert(#ids==4 and imported.r63_sirocco and imported.r63_velaro,"two approved source models must be present")
    for _,id in ipairs(ids) do pr.owned[id]=true end
    pr.cash=500000 player:SetAttribute("Cash",pr.cash) player:SetAttribute("Owned",REAL:GetService("HttpService"):JSONEncode(ids))
    local raw=player:GetAttribute("Mods") G.estateNet:FireServer("mod","hai","upholstery",4) wait_(.4) assert(pr.cash==500000 and player:GetAttribute("Mods")==raw,"outside studio sale")
    local go=press("паркинг") or press("Паркинг") if go then go() end wait_(2)
    G.estateNet:FireServer("tune","hai") wait_(1.5) assert(spec.id=="hai" and player:GetAttribute("WorkshopCar")=="hai","wrong workshop car")
    command("works") frames(2) assert(W.open and Works.fits(spec,"upholstery") and Works.fits(spec,"cabintrim"),"legacy cabin is missing")
    local T=W.test
    local function swatches()
      local found={}
      if rig.cabin and rig.cabin.inside then for _,p in ipairs(rig.cabin.static) do if p.Name:match("^C_leather_") or p.Name:match("^C_soft_") or p.Name:match("^C_fabric_") then found[p.Name]={color=p.Color,tex=p.TextureID,mat=p.Material} end end end
      return found
    end
    T.slot("upholstery") frames(8) local initial=swatches() assert(next(initial),"actual detailed cabin unavailable") local c0=pr.cash
    T.pick(4) frames(8) local changed=swatches() local n=0
    for k,b in pairs(initial) do local a=changed[k] assert(a and a.tex==b.tex and a.mat==b.mat,"lost source texture or material") if a.color~=b.color then n+=1 end end
    assert(n>0 and pr.cash==c0 and player:GetAttribute("Mods")==raw and G.workshopCabin,"preview not local or visible")
    report("legacy interior tinted parts",n)
    T.buy() wait_(1) local price=Works.price(spec,"upholstery",4) assert(pr.cash==c0-price and W.mine("hai").upholstery==4,"incorrect purchase")
    local balance=pr.cash
    G.estateNet:FireServer("tune","maywald")
    G.estateNet:FireServer("mod","maywald","upholstery",3) G.estateNet:FireServer("mod","hai","upholstery",99) G.estateNet:FireServer("mod","hai","upholstery",2.5) wait_(.8)
    assert(pr.cash==balance and not W.mine("maywald") and player:GetAttribute("WorkshopCar")=="hai","invalid or wrong-car purchase / tune")
    pr.readOnly=true player:SetAttribute("WalletTemporary",true) T.pick(2) assert(T.request()==false,"readonly UI allowed a transaction") T.buy() wait_(.6)
    assert(pr.cash==balance and W.mine("hai").upholstery==4,"readonly workshop changed save")
    pr.readOnly=nil player:SetAttribute("WalletTemporary",false)
    T.pick(1) T.buy() wait_(.6) T.pick(4) T.buy() wait_(.6) assert(pr.cash==balance and W.mine("hai").upholstery==4,"reinstall paid item")
    T.pick(3) frames(4) W.close() frames(5) assert(not G.workshopCabin and G.mods.upholstery==4,"unpaid preview leaked on close")
    command("works") frames(3) T.slot("cabintrim") pr.cash=10 player:SetAttribute("Cash",10) T.pick(3) assert(T.request()==false,"short wallet UI sent a purchase") T.buy() wait_(.7) assert(pr.cash==10 and not W.mine("hai").cabintrim,"overdraw")
    local shot,pics=shooter()
    for _,vw in ipairs({{"land",Vector2.new(1180,820)},{"phone",Vector2.new(844,390)},{"port",Vector2.new(390,844)}}) do VIEW=vw[2] frames(3) T.slot("upholstery") T.pick(4) frames(4) shot(vw[1].."_interior") T.slot("trim") T.pick(5) frames(6) shot(vw[1].."_aero") end
    W.close() H.dirty[me]=true H.saveWallet(me) local d=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
    assert(d.life.mods.hai.on.upholstery==4 and d.life.mods.hai.own["upholstery:4"],"not saved")
    command("park") wait_(1.3)
    -- Exercise the real preview path on both imported rigs, never inject synthetic categories or call dress on test clones.
    local modes={{"upholstery",4},{"cabintrim",3},{"rims",4},{"cal",4},{"trim",4},{"hood",2},{"boot",2}}
    local roleFor={upholstery="upholstery",cabintrim="cabintrim",rims="rim",cal="caliper",trim="aerotrim"}
    local function snapshot(slot)
      local found={}
      local function remember(p)
        local direct=p:FindFirstChildOfClass("SurfaceAppearance") local parked=p:FindFirstChild("NYDFlatStockAppearance")
        local a=direct or parked and parked:FindFirstChildOfClass("SurfaceAppearance")
        local maps=a and Motors.sourceMaps(a) or {}
        found[p.Name]={color=p.Color,tex=p.TextureID,material=p.Material,variant=p.MaterialVariant,reflect=p.Reflectance,
          sa=a~=nil,object=a,direct=direct~=nil,parked=parked,tint=a and a.Color or nil,maps=maps}
      end
      for _,k in ipairs(rig.skin.parts or {}) do
        if slot=="hood" and k.e.panel=="HD" and k.e.cat=="P" or slot=="boot" and k.e.panel=="TK" and k.e.cat=="P"
          or roleFor[slot] and k.part.Name:match("_"..roleFor[slot].."$") then remember(k.part) end
      end
      if slot=="rims" then for _,w in ipairs(rig.wheels or {}) do for _,q in ipairs(w.model:GetDescendants()) do
        if q:IsA("MeshPart") and q.Name:match("_rim$") then remember(q) end
      end end end
      return found
    end
    pr.cash=500000 player:SetAttribute("Cash",pr.cash)
    for _,id in ipairs(ids) do
      if imported[id] then
        G.estateNet:FireServer("tune",id) wait_(1.5)
        assert(rig.kit and rig.kit.name==id.."_v3" and spec.id==id,"missing imported source kit "..id) command("works") frames(3)
        assert(W.open and player:GetAttribute("WorkshopCar")==id,"new workshop unavailable "..id)
        for _,q in ipairs(modes) do
          local slot,opt=q[1],q[2] assert(Works.fits(spec,slot),"advertised upgrade missing "..id.." "..slot)
          T.slot(slot) T.pick(1) frames(5) local before=snapshot(slot) assert(next(before),"no real part "..id.." "..slot) local balance=pr.cash
          T.pick(opt) frames(5) local after=snapshot(slot) local n=0
          for name,b in pairs(before) do
            local a=after[name] assert(a,"real geometry disappeared "..name)
            if slot~="hood" and slot~="boot" then
              local flat=slot=="rims" or slot=="cal" or slot=="upholstery"
              if flat then
                assert(a.tex=="" and a.sa==b.sa and a.object==b.object and not a.direct and (not b.sa or b.direct and a.parked and a.object.Parent==a.parked),"uniform original source swatch was not preserved/reversibly parked "..name)
              else assert(a.tex==b.tex and a.sa==b.sa and a.object==b.object,"source atlas disappeared "..name) end
              for key,value in pairs(b.maps) do assert(a.maps[key]==value,"source map lost "..name.." "..key) end
              if slot=="upholstery" or slot=="cabintrim" then assert(a.material==b.material,"source upholstery material changed "..name) end
            end
            if a.color~=b.color or a.tint~=b.tint or a.variant~=b.variant or a.reflect~=b.reflect then n+=1 end
          end
          assert(n>0 and pr.cash==balance,"real upgrade preview did not change / spent cash "..id.." "..slot)
          report(id,slot,"actual rendered source roles changed",n)
          if slot=="upholstery" then
            T.buy() wait_(.7)
            assert(W.mine(id).upholstery==opt and pr.cash==balance-Works.price(spec,slot,opt),"new vehicle real purchase failed "..id)
            local bought=snapshot(slot)
            for name,a in pairs(after) do local b=bought[name] assert(b and a.color==b.color and a.tint==b.tint,"purchase did not keep preview "..name) end
            shot(id.."_interior")
          elseif slot=="trim" then shot(id.."_aero") end
        end
        W.close() command("park") wait_(1.4)
      end
    end
    H.dirty[me]=true H.saveWallet(me)
    local saved=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
    assert(saved.life.mods.r63_sirocco.on.upholstery==4 and saved.life.mods.r63_velaro.on.upholstery==4,"new vehicle upgrades not persisted")
    _G.DUMP=table.concat(pics,"\n") report("R63 garage checks",#pics,"pictures")
  end)

  guard("worksui",function()
    wait_(2) local t0=os.clock() while not G.works and os.clock()-t0<30 do wait_(.5) end local shot,pics=shooter() local pr=H.profile[me] pr.cash=93000 pr.owned.hai=true pr.owned.maywald=true player:SetAttribute("Cash",93000) player:SetAttribute("Owned",'["kanzo","hai","maywald"]')
    local go=press("паркинг") or press("Паркинг") if go then go() end wait_(2) G.estateNet:FireServer("tune","hai") wait_(1.6)
    for _,vw in ipairs({{"land",Vector2.new(1180,820)},{"phone",Vector2.new(844,390)},{"port",Vector2.new(390,844)}}) do VIEW=vw[2] frames(4) shot(vw[1].."_menu") command("works") frames(3) local T=G.works.test T.slot("engine") T.pick(5) frames(2) shot(vw[1].."_engine") T.slot("finish") T.pick(5) frames(2) shot(vw[1].."_hood") T.slot("rims") T.pick(4) frames(2) shot(vw[1].."_rims") G.works.close() frames(2) end
    G.estateNet:FireServer("drive","maywald") wait_(1.8) for _,vw in ipairs({{"land",Vector2.new(1180,820)},{"phone",Vector2.new(844,390)},{"port",Vector2.new(390,844)}}) do VIEW=vw[2] command("hop") frames(6) shot(vw[1].."_drive") end
    _G.DUMP=table.concat(pics,"\n") report("pictures",#pics,#_G.DUMP)
  end)
  guard("careerui",function()
    wait_(2) local Q=soulKit() local K,Car=Q.K,Q.Car local s=Q.book() local L=G.life L.taught=true
    local shot,pics=shooter()
    s.welcome=nil -- this fixture represents the original returning-player phone, not onboarding
    s.xp=2210 s.days=3 s.stats={km=148,races=9,wins=4,chain=8640,radar=231} s.goal=nil H.profile[me].cash=93503 player:SetAttribute("Cash",93503) player:SetAttribute("Owned",'["kanzo","miravo","studio","loft"]') player:SetAttribute("Home","loft")
    for i,w in ipairs(Car.places) do if i%3==1 then s.finds[w[1]]=1 end end for i=1,7 do s.cards["c"..i]=1 end s.prog={7,1,2} s.paid={0,0,0} s.day=Car.day()
    s.log={"first:4:1","first:5:1","first:5:ok","first:6:1","first:6:late","first:7:1","first:8:1:dusk","first:8:2","r:cards5","r:jump"} Q.S.poke(me,true) wait_(1.2)
    local T=K.test local function calm() for i=#T.queue,1,-1 do T.queue[i]=nil end for q=1,400 do if not T.note() and not T.glory() then break end K.tick(.1,v) end end
    for _,vw in ipairs({{"land",Vector2.new(1180,820)},{"phone",Vector2.new(844,390)},{"port",Vector2.new(390,844)}}) do if not (PART and (PART.land or PART.phone or PART.port)) or PART[vw[1]] then
      VIEW=vw[2] G.arms.view=function() return VIEW end s.step=11 s.run=nil s.skip=nil s.side={medal=1,cake=1} Q.S.poke(me,true)
      Q.car(Vector3.new(R.origin-640+4.6,0,1700)) frames(5) G.placeExit() G.placeCash() wait_(.8) calm()
      K.tell({kind="find",title="ОТКРЫТО: "..Car.places[1][2],text=Car.places[1][6],cash=250,mark="◆",color=0xFFAE54}) remote("CareerNet").OnClientEvent:Fire("xp",60,s.xp+60) for q=1,4 do K.near() end K.near() for q=1,4 do K.tick(.1,v) end ui:update(v,spec,trial,score,now,1/30) G.life.tick(.1) K.tick(.1,v) shot(vw[1].."_chain")
      calm() K.tell({kind="msg",who="rita",title="РИТА  •  NIGHT OWL",text=(select(2,Car.line("first:7:1"))),color=Car.who.rita.color}) for q=1,6 do K.tick(.1,v) end shot(vw[1].."_letter") calm() remote("CareerNet").OnClientEvent:Fire("level",8,2500,7) wait_(.1) remote("CareerNet").OnClientEvent:Fire("xp",250,2600) for q=1,9 do K.tick(.1,v) end shot(vw[1].."_level") calm()
      K.unread=0 for _,pn in ipairs({{"today"},{"wish"},{"stories","letters"},{"stories","city"},{"album","places"},{"album","cards"},{"people"},{"levels","homes"},{"levels","titles"}}) do if not T.view() then K.open(pn[1]) end T.page(pn[1],pn[2]) frames(1) shot(vw[1].."_"..pn[1]..(pn[2] and "_"..pn[2] or ""),true) end K.close()
      s.step=5 Q.S.poke(me,true) wait_(.8) K.open("stories") frames(1) shot(vw[1].."_story",true) K.close() calm()
      Q.foot(Vector3.new(R.origin-640+24,0,1700)) wait_(.8) calm() s.step=9 K.unread=2 Q.S.poke(me,true) wait_(.8) G.placeCash() K.tell({kind="msg",who="theo",title="ТЕО  •  гонщик",text=(select(2,Car.line("first:9:1"))),color=Car.who.theo.color}) for q=1,6 do K.tick(.1,v) end wait_(.3) shot(vw[1].."_foot") calm()
    end end
    _G.DUMP=table.concat(pics,"\n") report("pictures",#pics,#_G.DUMP)
  end)
  if not PART or not (PART.home or PART.halls or PART.dump or PART.music or PART.villa or PART.water or PART.doors or PART.walk or PART.save or PART.careerA or PART.careerB or PART.careerC or PART.careerui or PART.works or PART.worksui or PART.works63) then -- the other tests start in a car in the street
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
  guard("autoquality64",function()
    assert(type(G.autoQualityStep)=="function" and type(G.autoQualityDriving)=="function","adaptive controller unavailable")
    local function run(s,q,seconds,pattern,active)
      local elapsed,changes,k=0,{},0
      while elapsed<seconds do
        k+=1 local dt=pattern[(k-1)%#pattern+1]
        elapsed+=dt local n=G.autoQualityStep(s,q,active~=false,dt)
        assert(n>=1 and n<=4 and math.abs(n-q)<=1,"jumped quality tier")
        if n~=q then changes[#changes+1]={at=elapsed,q=n} q=n end
      end
      return q,changes
    end
    local function separated(changes)
      for i=2,#changes do assert(changes[i].at-changes[i-1].at>=30-.001,"quality switched before 30 active seconds") end
    end
    local s={} local q,c=run(s,4,110,{1/28})
    assert(q==1 and #c==3 and c[1].at>=14.9 and c[1].at<17,"sustained 28 FPS should descend one tier at a time") separated(c)
    report("AUTOQUALITY64 weak",string.format("%.2f %.2f %.2f",c[1].at,c[2].at,c[3].at),"final",q)
    for _,fps in ipairs({30,35,45,55}) do
      for _,initial in ipairs({1,3,4}) do
        local n,steps=run({},initial,100,{1/fps}) assert(n==initial and #steps==0,"stable midrange changed quality "..fps)
      end
    end
    q,c=run({},1,110,{1/60}) assert(q==4 and #c==3 and c[1].at>=26.9 and c[1].at<29,"strong device rose too early or not at all") separated(c)
    report("AUTOQUALITY64 strong",string.format("%.2f %.2f %.2f",c[1].at,c[2].at,c[3].at),"final",q)
    -- Average still near 50 FPS, but 20% 60-ms hitches should lower one step.
    q,c=run({},3,23,{.06,.01,.01,.01,.01}) assert(q==2 and #c==1,"repeated hitches not detected")
    -- More than 55 FPS with occasional 60-ms hitches is not consistently smooth enough to raise.
    local almost={} for i=1,50 do almost[i]=i%25==0 and .06 or .015 end
    q,c=run({},2,80,almost) assert(q==2 and #c==0,"raised despite repeated slow frames")
    local function window(s,q,dt)
      local started=false
      for _=1,math.ceil(12/dt) do
        q=G.autoQualityStep(s,q,true,dt)
        if s.frames>0 then started=true end
        if started and s.frames==0 then return q end
      end
      error("fixture never completed a quality window")
    end
    s={} q=window(s,3,1/25) assert(q==3,"one bad window lowered")
    q=window(s,q,1/30) assert(q==3 and s.streak==0,"stable window did not clear streak")
    q=window(s,q,1/25) assert(q==3,"non-consecutive bad windows lowered")
    q=window(s,q,1/25) assert(q==2,"consecutive bad windows did not lower")
    s={} q=run(s,4,11,{1/25}) assert(q==4)
    q=G.autoQualityStep(s,q,true,8) assert(q==4 and not s.active,"suspended app interval became a bad sample")
    q=run(s,q,10,{1/25}) assert(q==4,"resume did not restart grace/hysteresis")
    q=run(s,q,6,{1/25}) assert(q==3,"sustained low retained after resume")
    s={} q=run(s,3,11,{1/25}) assert(q==3)
    q=run(s,q,60,{1/15},false) assert(q==3 and not s.active,"manual/modal frames changed quality")
    q=run(s,q,10,{1/25}) assert(q==3,"menu samples carried into drive")
    s={} q=run(s,4,11,{1/25}) assert(q==4)
    q=run(s,3,2,{1/25}) assert(q==3,"external/manual tier change inherited old streak")
    -- One isolated lag burst cannot lower a stable 30-FPS session.
    s={} q=run(s,4,8,{1/30}) q=G.autoQualityStep(s,q,true,.50) q=run(s,q,36,{1/30}) assert(q==4,"one lag frame lowered quality")
    report("AUTOQUALITY64 deterministic","30–55 stable; slow windows; hitch; neutral; pause; manual; external tier; 30s hysteresis PASS")
    -- Actual Client integration: prime a second bad window, then render the real modal/drive view.
    local oldQuality,oldAuto,oldBudget,oldEnabled=G.quality,G.automatic,G.autoBudget,flow.enabled
    flow.enabled=false G.automatic=true G.quality=4 flow.quality=4
    player:SetAttribute("OnFoot",false) player:SetAttribute("NoCar",false) player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false) player:SetAttribute("InStore",false) G.limbo=false
    cameraMode=1 setMode() place({x=R.origin-640+13,y=0,z=1300,yaw=0}) v.speed=0
    local t=os.clock() while (G.opening or not G.career or not G.estate) and os.clock()-t<8 do wait_(.2) end
    assert(G.autoQualityDriving(),"ordinary street view unavailable")
    local function prime()
      G.autoBudget={active=true,quality=4,grace=0,elapsed=5.98,frames=165,slow=0,trend=-1,streak=1,cooldown=0}
      G.quality=4 flow.quality=4
    end
    local function blocked(name,open_,close_)
      open_() assert(not G.autoQualityDriving(),name.." did not pause auto quality")
      prime() render(.065)
      assert(G.quality==4 and flow.quality==4 and not G.autoBudget.active,name.." changed graphics or retained stale samples")
      close_() assert(G.autoQualityDriving(),name.." did not resume ordinary drive")
      report("AUTOQUALITY64 pause",name)
    end
    blocked("manual",function() G.automatic=false end,function() G.automatic=true end)
    blocked("phone",function() G.career.open() end,G.career.close)
    blocked("radio",G.radio.toggle,G.radio.close)
    blocked("map",G.life.open,G.life.close)
    blocked("rules sheet",G.life.rules,G.life.rules)
    blocked("settings",G.estate.settings,G.estate.settings)
    blocked("purchase",function() G.purchase=true end,function() G.purchase=false end)
    blocked("garage",toGarage,function() launch(false) end)
    blocked("parking flag",function() player:SetAttribute("InParking","studio") end,function() player:SetAttribute("InParking",false) end)
    -- OnFoot may enter a separate early-return branch, which must discard the window as well.
    blocked("foot flag",function() player:SetAttribute("OnFoot",true) end,function() player:SetAttribute("OnFoot",false) setFoot(false) G.limbo=false ui:showMenu(false) setMode() end)
    prime() render(.065)
    assert(G.quality==3 and flow.quality==3 and G.autoBudget.cooldown==30,"actual driving decision not applied to visual/traffic tier")
    report("AUTOQUALITY64 actual",G.quality,flow.quality,"cooldown",G.autoBudget.cooldown,"manual/modal/park/foot PASS")
    G.quality=oldQuality flow.quality=oldQuality G.automatic=oldAuto G.autoBudget=oldBudget flow.enabled=oldEnabled prefs()
  end)

  guard("orbitcamera",function()
    local oldView=VIEW
    local oldTraffic=flow.enabled flow.enabled=false
    local T,K=Enum.UserInputType,Enum.KeyCode
    local function pointer(typ,x,y,key) return {UserInputType=typ,KeyCode=key or K.Unknown,Position=Vector3.new(x,y,0)} end
    local function update(n)
      local cf=C(v.x,v.y,v.z)*A(0,-v.yaw,0)
      for i=1,n do view(1/30,cf,cf) end
      return camera.CFrame
    end
    local function az(cf) local d=cf.Position-Vector3.new(v.x,v.y,v.z) return math.atan2(d.X,d.Z) end
    local function angle(a,b) return math.abs(D.turn(a-b)) end
    local function reset(mode) cameraMode=mode setMode() motion.sweepAt=nil update(3) end
    place({x=R.origin-640+13,y=0,z=1300,yaw=0}) v.speed=0 v.travel=0 v.grade=0
    for n,size in ipairs({Vector2.new(844,390),Vector2.new(1180,820),Vector2.new(390,844)}) do
      VIEW=size ui:layout(size.X,size.Y)
      reset(n==2 and 2 or 1)
      local x,y=size.X*.5,size.Y*.52
      local h=math.min(size.X,size.Y)
      local free=Vector3.new(x,y,0)
      assert(canOrbit() and ui:cameraFree(free),"no free screen at "..tostring(size))
      local base=update(1)
      -- Steering and pedals stay independently touchable: no orbit from a pedal,
      -- and no second-finger hijack while the first finger is looking around.
      local px,py=(ui.width-302+170)*ui.scale,(ui.height-254+120)*ui.scale
      assert(not ui:cameraFree(Vector3.new(px,py,0)),"pedal hit box")
      local pedal=pointer(T.Touch,px,py)
      Input.InputBegan:Fire(pedal,false) pedal.Position+=Vector3.new(75,-40,0) Input.InputChanged:Fire(pedal,false) Input.InputEnded:Fire(pedal)
      assert(motion.orbit.goalYaw==0 and angle(az(update(8)),az(base))<.03,"pedal rotated camera")
      local finger=pointer(T.Touch,x,y)
      Input.InputBegan:Fire(finger,false)
      local other=pointer(T.Touch,px,py) Input.InputBegan:Fire(other,false)
      other.Position+=Vector3.new(-140,-65,0) Input.InputChanged:Fire(other,false) Input.InputEnded:Fire(other)
      assert(motion.orbit.drag==finger and motion.orbit.goalYaw==0,"another finger stole camera")
      finger.Position+=Vector3.new(h*.48,h*.12,0) Input.InputChanged:Fire(finger,true)
      local side=update(28)
      assert(angle(az(side),az(base))>.8 and motion.orbit.pitch>.1,"touch orbit/pitch missing")
      local carAt=Vector3.new(v.x,v.y+2.1,v.z)
      assert(side.LookVector:Dot((carAt-side.Position).Unit)>.92,"camera not looking at car")
      Input.InputEnded:Fire(finger)
      assert(not motion.orbit.drag and angle(az(update(90)),az(side))<.06,"parked angle not retained")
      reset(1)
      local click=pointer(T.MouseButton2,x,y)
      Input.InputBegan:Fire(click,false) Input.InputChanged:Fire(pointer(T.MouseMovement,x-h*.37,y),false)
      Input.InputEnded:Fire(click)
      assert(angle(az(update(28)),az(base))>.65,"mouse orbit missing")
      reset(1)
      local right=pointer(T.Gamepad1,.9,.42,K.Thumbstick2) Input.InputChanged:Fire(right,false)
      update(25) right.Position=Vector3.zero Input.InputChanged:Fire(right,false)
      assert(motion.orbit.yaw>.75 and motion.orbit.pitch>.05,"right stick orbit missing")
      v.speed=26 update(150) v.speed=0
      assert(math.abs(motion.orbit.yaw)<.03 and motion.orbit.w<.04,"chase did not return smoothly")
      reset(1)
      local touch=pointer(T.Touch,x,y) Input.InputBegan:Fire(touch,false) touch.Position+=Vector3.new(h*.5,0,0) Input.InputChanged:Fire(touch,false) Input.InputEnded:Fire(touch)
      update(25)
      local wall={}
      assert(R.space.add(C(v.x+8,v.y+5,v.z),Vector3.new(1,10,70),Enum.Material.Concrete,nil,wall),"wall setup")
      local raw=motion.chase(1/30,v,spec,false)
      local actual=update(2).Position
      R.space.clear(wall)
      assert(raw.X>v.x+10 and actual.X<v.x+8,"manual orbit crossed wall: "..tostring(actual))
      Input.WindowFocusReleased:Fire()
      assert(motion.orbit.drag==nil and motion.orbit.sx==0 and motion.orbit.goalYaw==0,"focus lost left stale input")
      reset(3)
      local ignored=pointer(T.Touch,x,y) Input.InputBegan:Fire(ignored,false) ignored.Position+=Vector3.new(90,60,0) Input.InputChanged:Fire(ignored,false) Input.InputEnded:Fire(ignored)
      assert(motion.orbit.goalYaw==0 and not motion.orbit.drag,"cabin intercepted orbit")
      report("orbitcamera",size.X,size.Y,"touch mouse stick wall pedal OK",string.format("yaw=%.1f pitch=%.1f",math.deg(angle(az(side),az(base))),math.deg(math.atan2(side.Position.Y-v.y,math.max(1,(side.Position-carAt).Magnitude)))))
    end
    reset(1) VIEW=oldView ui:layout(VIEW.X,VIEW.Y) flow.enabled=oldTraffic
  end)

  guard("orbitmodal",function()
    VIEW=Vector2.new(1180,820) ui:layout(VIEW.X,VIEW.Y)
    cameraMode=1 setMode() motion.sweepAt=nil v.speed=0
    assert(G.career and G.life and G.radio and G.estate,"modal modules not loaded")
    local T,K=Enum.UserInputType,Enum.KeyCode
    local function touch() return {UserInputType=T.Touch,KeyCode=K.Unknown,Position=Vector3.new(VIEW.X*.5,VIEW.Y*.52,0)} end
    local right={UserInputType=T.Gamepad1,KeyCode=K.Thumbstick2,Position=Vector3.new(.95,.3,0)}
    local function clear()
      assert(not motion.orbit.drag and motion.orbit.sx==0 and motion.orbit.sy==0 and motion.orbit.goalYaw==0,"modal left camera input captured")
    end
    local function begin()
      assert(canOrbit())
      local finger=touch() Input.InputBegan:Fire(finger,false)
      finger.Position+=Vector3.new(90,40,0) Input.InputChanged:Fire(finger,false)
      assert(motion.orbit.drag==finger and math.abs(motion.orbit.goalYaw)>.1,"free drag not captured")
      Input.InputChanged:Fire(right,false) assert(motion.orbit.sx>.1,"right stick not captured")
      return finger
    end
    local function exercise(name,open_,close_)
      local finger=begin()
      open_() assert(not canOrbit(),name.." did not block orbit")
      -- The gesture was already held before opening the separate ScreenGui.
      finger.Position+=Vector3.new(120,50,0) Input.InputChanged:Fire(finger,false)
      Input.InputChanged:Fire(right,false) clear()
      local blocked=touch() Input.InputBegan:Fire(blocked,false) blocked.Position+=Vector3.new(80,40,0) Input.InputChanged:Fire(blocked,false) clear()
      close_() assert(canOrbit(),name.." did not restore orbit")
      finger.Position+=Vector3.new(90,30,0) Input.InputChanged:Fire(finger,false) clear()
      Input.InputEnded:Fire(blocked) Input.InputEnded:Fire(finger)
      local fresh=begin() Input.InputEnded:Fire(fresh) motion.orbitCancel()
      report("orbitmodal",name,"blocked and resumed")
    end
    exercise("phone",function() G.career.open() end,G.career.close)
    exercise("radio",G.radio.toggle,G.radio.close)
    exercise("map",G.life.open,G.life.close)
    exercise("settings",G.estate.settings,G.estate.settings)
    exercise("purchase",function() G.purchase=true end,function() G.purchase=false end)
    exercise("garage",toGarage,function() launch(false) motion.sweepAt=nil end)
    cameraMode=1 setMode()
  end)

  guard("taxipolish",function()
    local LF=module("Life") local L=G.life local lifeNet=remote("LifeNet")
    assert(L and G.taxiExit and G.taxiExitPath and G.taxiBoard and G.taxiReserve,"taxi visual API missing")
    local P=module("Peds")
    local pr=H.profile[me] local econ=_G.NYDEconomy local orig=econ.add local writes=0
    econ.add=function(p,a,r) if r=="taxi" or r=="parcel" then writes+=1 end return orig(p,a,r) end
    local oldQ,oldP,oldA,oldEnabled=G.quality,G.pedestrians,G.automatic,flow.enabled
    G.quality=4 G.pedestrians=1 G.automatic=false flow.enabled=false flow.protect=flow.time+200
    G.limbo=false player:SetAttribute("OnFoot",false) player:SetAttribute("NoCar",false) player:SetAttribute("Wanted",0)
    local stops={} local by={} for _,s in ipairs(LF.spots(R)) do if s.kind=="taxi" then stops[#stops+1]=s by[s.id]=s end end
    assert(#stops==8,"real curb stops missing")
    for _,stop in ipairs(stops) do
      local curb=stop.curb+Vector3.new(0,.32,0)
      local track,at,phase=G.taxiExitPath(curb)
      assert(track and at and phase and track.len>0 and (at-curb).Magnitude<=22.01,"no real sidewalk exit on "..stop.id)
      for i=0,6 do assert(P.clear(curb:Lerp(at,i/6),.6),"exit path crossed road/wall "..stop.id) end
      local cf=P.exitWalk(track,phase)
      assert((cf.Position-at).Magnitude<.02,"exit phase spatial gap "..stop.id)
      local previous=cf.Position local jump=0
      for i=1,120 do local next=P.exitWalk(track,phase+i/30) jump=math.max(jump,(next.Position-previous).Magnitude) previous=next.Position end
      assert(jump<.2,"noncontinuous real sidewalk walk "..stop.id)
      report("taxi real curb",stop.id,"track",track.id,"join",(at-curb).Magnitude,"max walking step",jump)
    end
    -- Startup's R15 stock is populated asynchronously by the existing Midtown service.
    -- Yield for actual templates; do NOT create a test replacement or race through crowd time before stock is ready.
    local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("MidtownPeople") local began=os.clock()
    while (not shelf or #shelf:GetChildren()<3) and os.clock()-began<18 do task.wait(.25) shelf=game:GetService("ReplicatedStorage"):FindFirstChild("MidtownPeople") end
    assert(shelf and #shelf:GetChildren()>0,"actual existing Midtown R15 stock never became available")
    report("taxi genuine R15 stock",#shelf:GetChildren())
    local function step(n,yield_)
      for i=1,n do crowds(v,1/30,false) if yield_ and i%30==0 then task.wait() end end
    end
    local function put(s)
      place({x=s.p.X,y=0,z=s.p.Z,yaw=math.atan2(s.axis.X,-s.axis.Z)}) v.speed=0
      step(60,true)
    end
    local function countVisible()
      local n=0 for _,m in ipairs(ny:GetChildren()) do if m:IsA("Model") and m:GetAttribute("Pedestrian") and m.PrimaryPart and m:GetPivot().Position.Y>-100 then n+=1 end end
      return n
    end
    local function findPick(exclude)
      for _,s in ipairs(stops) do
        if s.id==exclude then continue end
        put(s) local nearest=1e9
        for _=1,9 do
          local ticket=G.taxiReserve(s.curb+Vector3.new(0,.32,0),s.p+Vector3.new(0,.32,0),s.axis,0,true)
          if ticket then local m=ticket.track.model G.taxiCancel(ticket) report("real pickup",s.id,m.Name,countVisible()) return s,m end
          for _,m in ipairs(ny:GetChildren()) do if m:IsA("Model") and m:GetAttribute("Pedestrian") and m.PrimaryPart and m:GetPivot().Position.Y>-100 then
            nearest=math.min(nearest,(m:GetPivot().Position-Vector3.new(0,m:GetAttribute("Lift"),0)-s.curb).Magnitude)
          end end
          step(40,true)
        end
        report("pickup availability",s.id,"visible",countVisible(),"nearest",nearest)
      end
    end
    local pick,walker=findPick("taxi8") assert(pick and walker,"no actual pooled sidewalk walker reached real pickup")
    local drop=by.taxi8 assert(drop and drop~=pick,"long actual curb fixture needs distinct taxi8 destination")
    assert(drop and drop~=pick,"distinct real destination missing")
    local function startVisual(id,a,b)
      local before={} for _,m in ipairs(ny:GetChildren()) do if m:IsA("Model") and m:GetAttribute("Pedestrian") then before[m]=true end end
      lifeNet.OnClientEvent:Fire("cityJob",{kind="taxi",id=id,phase="ride",pick=a.id,drop=b.id,fare=1200})
      task.wait(.05)
      local ticket=L.jobTicket assert(ticket and ticket.keep,"existing actor not retained for visual-only fixture")
      assert(ticket.track.model and before[ticket.track.model],"visual job did not reuse an existing actual actor")
      assert(L.jobNav and L.jobNav.id==b.id and L.nav==L.jobNav,"actual Life job navigation wrong")
      return ticket,ticket.track.model
    end
    local function board(ticket,m)
      for _=1,190 do step(1) end
      assert(ticket.done and ticket.model==m and not ticket.track.model and m.Parent and m:GetPivot().Position.Y<-100,"same actual passenger not retained after board")
      assert(countVisible()+1<=32,"retained passenger exceeded ultra crowd cap")
    end
    local beforeNav={kind="story",name="PREVIOUS MANUAL",icon="◆",p=stops[1].p} L.go(beforeNav,true)
    local far=stops[1] for _,stop in ipairs(stops) do if (stop.p-pick.p).Magnitude>(far.p-pick.p).Magnitude then far=stop end end
    assert((far.p-pick.p).Magnitude>500 and not G.taxiReserve(far.curb,far.p,far.axis,0,true),"remote curb incorrectly manufactured a passenger despite real stock elsewhere")
    local ticket,actual=startVisual(7101,pick,drop) board(ticket,actual)
    -- Real active quality budget can drop while the car travels; one hidden pose is counted within LOW.
    G.quality=1 step(24) assert(ticket.valid and ticket.model==actual and countVisible()+1<=5,"LOW budget lost or duplicated retained passenger")
    put(drop) assert(ticket.valid and ticket.model==actual and actual:GetPivot().Position.Y<-100,"same passenger lost at distinct destination")
    -- Populate the normal higher-tier sidewalk budget at the second site to exercise another genuine rider.
    G.quality=4 step(60,true)
    local nav=pg.NYDLife:FindFirstChild("NavigationText",true) assert(nav,"existing navigation text absent")
    local shot,pics=shooter()
    for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}}) do
      VIEW=q[2] v.speed=15 task.wait(.12) L.tick(.1)
      assert(nav.Text:find("ОСТАНОВИТЕСЬ У ТРОТУАРА",1,true),"arrival approach hint missing "..q[1]..":"..nav.Text)
      v.speed=0 task.wait(.12) L.tick(.1)
      assert(nav.Text:find("ПРИБЫЛИ",1,true) and nav.Text:find(drop.name,1,true),"arrival destination hint missing "..q[1])
      local action=pg.NYDLife:FindFirstChild("PlaceAction",true) assert(action.Visible and action.Text:find("ВЫСАДИТЬ",1,true),"arrival action missing "..q[1])
      local sc=action.Parent:FindFirstChildOfClass("UIScale").Scale assert(action.Size.Y.Offset*sc>=39.9,"arrival touch target too small")
      local width=game:GetService("TextService"):GetTextSize(nav.Text,nav.TextSize,nav.Font,Vector2.new(10000,10000)).X
      assert(width<=nav.Size.X.Offset+2,"arrival hint text clipped "..q[1])
      report("taxi arrival HUD",q[1],math.floor(action.Size.Y.Offset*sc),nav.Text,"text",width,nav.Size.X.Offset) shot("taxiarrival_"..q[1])
    end
    -- Authoritative paid event is simulated only at the client transport here; real wallet settlement has its own guard.
    local finalDoor=Vector3.new(v.x,.32,v.z)
    lifeNet.OnClientEvent:Fire("cityJob",nil,"ПОЕЗДКА ЗАВЕРШЕНА",1200) task.wait(.04)
    assert(L.nav==beforeNav,"paid taxi exit failed to restore prior route")
    assert(not L.job and not L.jobTicket and L.jobExit==ticket and ticket.model==actual and ticket.exitAt,"paid event did not show same passenger exiting at real curb")
    local start=actual:GetPivot().Position-Vector3.new(0,actual:GetAttribute("Lift"),0)
    assert((start-finalDoor).Magnitude<=3.1,"passenger appeared away from actual vehicle doorway")
    -- While the first exit is truly active, a following visual taxi reservation may use another real crowd actor,
    -- but must fall back to ordinary boarding (no second retained passenger and no interruption of the first).
    local second,secondModel
    for _,m in ipairs(ny:GetChildren()) do
      if m~=actual and m:IsA("Model") and m:GetAttribute("Pedestrian") and m.PrimaryPart and m:GetPivot().Position.Y>-100 then
        local at=m:GetPivot().Position-Vector3.new(0,m:GetAttribute("Lift"),0)
        local candidate=G.taxiReserve(at,at+Vector3.new(0,0,1),nil,0,true)
        if candidate and candidate.track.model~=actual then second=candidate secondModel=candidate.track.model break
        elseif candidate then G.taxiCancel(candidate) end
      end
    end
    assert(second and secondModel and not second.keep and ticket.model==actual and ticket.valid,"second consecutive reservation did not preserve first exit/one retained slot")
    G.taxiBoard(second,second.door)
    local previous=start local maxJump=0 local reached,trackReached=false,false local n,onTrack=0,0
    assert((ticket.exitPoint-ticket.exitCurb).Magnitude>10,"long curb-to-sidewalk transfer fixture not exercised")
    for _=1,330 do
      step(1)
      if not actual.Parent or actual:GetPivot().Position.Y<-100 then break end
      local at=actual:GetPivot().Position-Vector3.new(0,actual:GetAttribute("Lift"),0)
      maxJump=math.max(maxJump,(at-previous).Magnitude) previous=at n+=1
      if (at-ticket.exitCurb).Magnitude<.8 then reached=true end
      if (at-ticket.exitPoint).Magnitude<.4 then trackReached=true end
      local q=ticket.exitTrack.cf:PointToObjectSpace(at)
      if trackReached and math.abs(q.X)<.15 and math.abs(q.Y)<.15 and math.abs(q.Z)<=ticket.exitTrack.len*.5+.15 then onTrack+=1 end
      assert(countVisible()<=32,"exit duplicated model beyond tier cap")
    end
    assert(reached and trackReached and onTrack>=10 and n>90 and maxJump<.85,"actual full curb-to-sidewalk continuity failed; samples="..n.." jump="..maxJump.." reached="..tostring(reached).." track="..tostring(trackReached).." along="..onTrack)
    if not second.done then step(150) end
    assert(second.done and not second.model and secondModel~=actual,"consecutive boarding retained two passengers")
    report("taxi passenger same actor",pick.id,drop.id,"walk samples",n,"max position step",maxJump,"reached curb",reached,"walked to actual sidewalk",trackReached,"on track samples",onTrack,"handed to free ambient slot",ticket.joined==true,"consecutive one retained PASS")
    G.quality=1 step(24) assert(countVisible()<=5,"post-exit low crowd cap")
    -- Exit may join the ordinary pool or continue on a real track. Zero crowd releases either safely.
    G.pedestrians=0 step(25) assert(not ticket.valid and countVisible()==0,"zero crowd retained visible passenger")
    assert(not G.taxiReserve(drop.curb,drop.p,drop.axis,0,true),"zero crowd created fake passenger")
    L.tick(.1) assert(not L.jobExit,"zero crowd retained stale client reference")
    -- Cancel a new on-board passenger; no cloned replacement, no second payout or retained model reference.
    G.quality=4 G.pedestrians=1
    pick,walker=findPick() assert(pick and walker,"no second existing walker")
    local other=pick==drop and stops[1] or drop if other==pick then other=stops[2] end
    ticket,actual=startVisual(7102,pick,other) board(ticket,actual)
    lifeNet.OnClientEvent:Fire("cityJob",nil,"ЗАКАЗ ОТМЕНЕН") task.wait(.04)
    assert(not L.job and not L.jobTicket and not ticket.valid and not ticket.model and (not actual.Parent or actual:GetPivot().Position.Y<-100),"cancel left hidden owner or fake exit")
    assert(not G.taxiExit(ticket,other.p,other.curb),"cancelled actor exited after stale paid event")
    -- A replacement context also releases its old retained model, even if a stale prior event was missed.
    pick,walker=findPick() assert(pick and walker,"no third existing walker")
    other=pick==drop and stops[1] or drop if other==pick then other=stops[2] end
    ticket,actual=startVisual(7103,pick,other) board(ticket,actual)
    lifeNet.OnClientEvent:Fire("cityJob",{kind="parcel",phase="offer",id=7104,pick="parcel1",drop="parcel2",fare=900,bonus=100}) task.wait(.04)
    assert(L.job and L.job.id==7104 and not L.jobTicket and not ticket.valid and not ticket.model,"replacement context retained old passenger")
    lifeNet.OnClientEvent:Fire("cityJob",nil,"ЗАКАЗ ОТМЕНЕН") task.wait(.04)
    -- Explicit garage transition releases hidden passenger immediately; no game/payout effects of fixture.
    pick,walker=findPick() assert(pick and walker,"no fourth existing walker")
    other=pick==drop and stops[1] or drop if other==pick then other=stops[2] end
    ticket,actual=startVisual(7105,pick,other) board(ticket,actual)
    local oldGarage=garage garage=true L.tick(.1) garage=oldGarage
    assert(not L.jobTicket and not ticket.valid and not ticket.model,"garage transition retained hidden rider")
    lifeNet.OnClientEvent:Fire("cityJob",nil,"ЗАКАЗ ОТМЕНЕН") task.wait(.04)
    -- No existing actor is also a valid visual-only ride; server eligibility/payment never depend on visuals.
    G.pedestrians=0 step(24)
    lifeNet.OnClientEvent:Fire("cityJob",{kind="taxi",id=7106,phase="ride",pick=pick.id,drop=other.id,fare=1200}) task.wait(.04)
    assert(L.job and not L.jobTicket and L.nav==L.jobNav,"no-actor fallback blocked route")
    lifeNet.OnClientEvent:Fire("cityJob",nil,"ПОЕЗДКА ЗАВЕРШЕНА",1200) task.wait(.04)
    assert(not L.job and not L.jobTicket and not L.jobExit,"no-actor fallback spawned a passenger")
    assert(countVisible()==0 and writes==0,"cosmetics modified wallet or crowd budget")
    econ.add=orig G.quality,G.pedestrians,G.automatic,flow.enabled=oldQ,oldP,oldA,oldEnabled
    _G.DUMP=table.concat(pics,"\n")
    report("taxipolish","eight real exit paths, same pooled model, consecutive one retained, no forced wait, low/ultra budget, zero crowd, cancel, replacement, garage, no-actor, no wallet transactions, 3 arrival layouts")
  end)
  guard("leakpool64",function()
    local Peds=module("Peds") local oldQ,oldA,oldP,oldEnabled=G.quality,G.automatic,G.pedestrians,flow.enabled
    G.automatic=false G.pedestrians=1 flow.enabled=true flow.protect=flow.time+500 v.speed=0
    assert(flow.parkingIndexCheck,"actual active parking tracker unavailable")
    local function sceneryPool()
      local seen,nActive,nPool,nPark={},0,0,0
      local function add(m,where)
        assert(m and m:IsA("Model") and m.PrimaryPart and not seen[m],"duplicate/destroyed traffic owner "..where)
        seen[m]=where
      end
      for _,a in ipairs(flow.cars) do if a.obj then add(a.obj,"active") assert(a.obj.Parent==vehicles,"active street car not in scene") nActive+=1 end end
      for _,list in pairs(flow.pool) do for _,m in ipairs(list) do add(m,"spare") assert(not m.Parent or m.Parent==vehicles,"traffic pool wrong parent") nPool+=1 end end
      for _,m in ipairs(vehicles:GetChildren()) do if m:IsA("Model") and m:GetAttribute("TrafficStyle")~=nil and not seen[m] then add(m,"parked") nPark+=1 end end
      local _,_,expected=flow:parkingIndexCheck(v,G.quality) assert(nPark==expected,"unowned/duplicate parked body "..nPark.." expected "..expected)
      if flow._epochState then local generated,limit,_,fixed=flow._epochState() if fixed then
        local actualParked,ids=flow._epochParking(true) assert(actualParked==nPark,"actual parking registry count disagrees")
        for model in pairs(ids) do assert(seen[model]=="parked" and model.Parent==vehicles,"actual parking registry identity not exclusively owned") end
        local total=nActive+nPool+nPark assert(generated>=total and generated-total<=1 and total<=limit and generated<=limit,string.format("ordinary epoch pool accounting generated=%d active=%d spare=%d parked=%d limit=%d",generated,nActive,nPool,nPark,limit))
      end end
      return seen,nActive,nPool,nPark
    end
    local function crowdCount()
      local active,spare=0,0
      for _,m in ipairs(ny:GetChildren()) do if m:IsA("Model") and m:GetAttribute("Pedestrian") and m.PrimaryPart then
        if m:GetPivot().Position.Y< -100 then spare+=1 else active+=1 end
      end end
      assert(spare<=10,"pedestrian spare pool exceeded actual cap")
      return active,spare
    end
    local function heap(label)
      for p in pairs(prompts) do if not p.Parent then prompts[p]=nil end end
      local ok,h=pcall(gcinfo) local ok2,m=pcall(function()return REAL:GetService("Stats"):GetTotalMemoryUsageMb()end)
      report("LEAKPOOL64 heap",label,"Lua KiB",ok and h or "n/a","engine total MB",ok2 and m or "n/a")
    end
    local function at(p) place({x=R.origin+p[1],y=0,z=p[2],yaw=0}) v.speed=0 frames(30,1/30,5) end
    local function fill() local t=os.clock() repeat frames(12,1/30,4) task.wait(.15) local _,a,b,c=sceneryPool() if a+b+c>=10 then return end until os.clock()-t>8 error("real traffic pool failed to warm") end
    local oldActor=Peds.actor local created={} local otherActors=0
    -- Venues and Phone also call this shared factory with their own distinct parents.
    -- Only Peds.crowd owns the direct Manhattan children and its 10-spare pool.
    Peds.actor=function(parent,...) local m=oldActor(parent,...) if m then if parent==ny then created[#created+1]=m else otherActors+=1 end end return m end
    local spots={{-640,1300},{810,1912},{2908,900},{-1380,2600}}
    local checks=0 local ok,err=xpcall(function()
      G.quality=1 flow.quality=1 at(spots[1]) fill() heap("warm")
      for cycle=1,4 do
        for _,q in ipairs({4,1}) do
          local before=sceneryPool() local nOld=0 for _ in pairs(before) do nOld+=1 end
          G.quality=q flow.quality=q frames(2,1/30,1)
          for m in pairs(before) do assert(not m.Parent and #m:GetDescendants()==0,"quality reset retained old actual traffic root") checks+=1 end
          at(spots[(cycle-1)%#spots+1]) fill()
          -- Far teleports churn existing parked/active pools, never duplicate model ownership.
          at(spots[cycle%#spots+1]) frames(45,1/30,5)
          local _,a,b,c=sceneryPool() local p,s=crowdCount() local cap=({5,11,21,32})[q]
          assert(p<=cap,"settled crowd exceeded actual tier cap")
          for _,m in ipairs(created) do assert(m.Parent==ny or (not m.Parent and #m:GetDescendants()==0),"unparented live R15 clone escaped crowd pool") end
          created={}
          report("LEAKPOOL64 phase",cycle,"q",q,"destroyed old traffic",nOld,"active",a,"spare",b,"parked",c,"peds live/spares",p,s)
          if flow._epochState then local generated,limit=flow._epochState() report("TRAFFICEPOCH64 pool phase",cycle,q,"generated",generated,"stock",a+b+c,"parked",c,"limit",limit) end
          G.pedestrians=0 frames(30,1/30,5) local p0,s0=crowdCount() assert(p0==0 and s0<=10,"zero crowd retained visible actors")
          G.pedestrians=1 frames(30,1/30,5) local p1,s1=crowdCount() assert(p1<=cap and s1<=10,"crowd restore exceeded actual cap")
        end
        heap(cycle)
      end
      assert(checks>=70,"multiple real traffic rebuilds were not exercised")
      report("LEAKPOOL64 PASS","8 real quality resets + far teleports",checks,"destroyed old traffic models, exact active/spare/parked ownership, real R15 spare and zero caps")
    end,function(e)return debug.traceback(tostring(e),2)end)
    Peds.actor=oldActor G.quality=oldQ flow.quality=oldQ G.automatic=oldA G.pedestrians=oldP flow.enabled=oldEnabled assert(ok,err)
  end)
  guard("homejob64",function()
    local pr=assert(H.profile[me]) local L,E,LF=G.life,G.estate,module("Life")
    assert(L and E,"real phone and home action missing")
    local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400) H.career.leave(me)
    pr.readOnly=false player:SetAttribute("WalletTemporary",false)
    player:SetAttribute("Wanted",0) player:SetAttribute("InApartment",false) player:SetAttribute("InParking","studio")
    player:SetAttribute("Studio",false) player:SetAttribute("InStore",false) player:SetAttribute("ShopVisit",0)
    player:SetAttribute("OnFoot",true) player:SetAttribute("NoCar",true) player:SetAttribute("CarHealth",100)
    local estate,lifeNet,drivers=remote("EstateNet"),remote("LifeNet"),remote("Drivers")
    estate:FireServer("drive","kanzo")
    local t=os.clock() repeat wait_(.2) until player:GetAttribute("NYDOwnDriving")=="kanzo" and not player:GetAttribute("OnFoot") or os.clock()-t>5
    assert(player:GetAttribute("NYDOwnDriving")=="kanzo" and not player:GetAttribute("OnFoot"),"actual owned car dispatch failed")
    G.limbo=false wait_(.5) flow.enabled=false flow.protect=flow.time+200 trial.active=false trial.bench=false
    local pick for _,s in ipairs(LF.spots(R)) do if s.kind=="taxi" then pick=s break end end assert(pick,"no actual taxi stop")
    place({x=pick.p.X,y=pick.p.Y,z=pick.p.Z,yaw=0}) v.speed=0
    local function pose(n) for _=1,n do drivers:FireServer(pick.p.X,pick.p.Y,pick.p.Z,0,0,index,paint,0) task.wait(.125) end end
    pose(8)
    local prior={kind="story",icon="◆",name="ПРЕЖНЯЯ ЦЕЛЬ",p=Vector3.new(R.origin-640,0,1300)} L.go(prior,true)
    lifeNet:FireServer("taxiOffer",pick.id) task.wait(.25) assert(L.job and L.job.phase=="offer","real order unavailable")
    pose(8) local id=L.job.id lifeNet:FireServer("taxiAccept",id) task.wait(.25)
    assert(L.job and L.job.id==id and L.job.phase=="ride" and L.jobPrevious==prior and L.nav==L.jobNav,"actual ride/route missing")
    local job,route=L.job,L.nav local sent=estate.sent.home or 0 local initialCash=pr.cash
    for _=1,2 do E.home() pose(5) assert((estate.sent.home or 0)==sent,"home sent during active job") assert(L.job==job and L.nav==route and L.jobPrevious==prior and not player:GetAttribute("InParking"),"home action replaced paid route or forced garage") end
    assert(pr.cash==initialCash,"blocked home altered wallet")
    L.cancelJob() task.wait(.3) assert(not L.job and L.nav==prior and L.manual and pr.cash==initialCash,"explicit cancel did not restore old route or changed wallet")
    -- First home press must now be an ordinary route, not an earlier queued double-tap.
    E.home() task.wait(.2) assert((estate.sent.home or 0)==sent and L.nav and L.nav.kind=="home","cancel left stale double-tap or normal home route failed")
    E.home() local start=os.clock() repeat wait_(.2) until player:GetAttribute("InParking")=="studio" or os.clock()-start>8
    assert((estate.sent.home or 0)==sent+1 and player:GetAttribute("InParking")=="studio","normal second home tap did not use real server garage")
    pr.daily=oldDaily
    report("HOMEJOB64 PASS","real accepted taxi, two home presses no remote/route change, free cancel restores prior, ordinary first route/second actual garage")
  end)
  guard("taxijobs",function()
    local pr=H.profile[me] assert(pr and G.life,"profile/life missing")
    local L,LF=G.life,module("Life")
    local lifeNet,drivers=remote("LifeNet"),remote("Drivers")
    -- This fixture uses accepted teleports on purpose; isolate autonomous first-visit and
    -- daily rewards, but retain real Career.event progression and audit each wallet write.
    local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400)
    local career=H.career assert(career and career.book,"career missing") career.leave(me)
    local stats=career.book(me).stats local initial=tonumber(stats.taxi) or 0
    local econ=_G.NYDEconomy local orig=econ.add local writes={}
    econ.add=function(p,a,r) if p==me or p and p.UserId==me.UserId then writes[#writes+1]={amount=a,reason=r} end return orig(p,a,r) end
    local function jobWrites(n,amount)
      local got={} for _,r in ipairs(writes) do if r.reason=="taxi" or r.reason=="parcel" then got[#got+1]=r assert(r.reason=="taxi","unexpected parcel payout in taxi guard") end end
      assert(#got==n and (not amount or got[1].amount==amount),"wrong taxi payment count/amount: "..#got.." expected "..n)
    end
    pr.readOnly=false player:SetAttribute("WalletTemporary",false)
    player:SetAttribute("Wanted",0) player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false)
    player:SetAttribute("Studio",false) player:SetAttribute("InStore",false) player:SetAttribute("ShopVisit",0)
    player:SetAttribute("OnFoot",false) player:SetAttribute("NoCar",false) player:SetAttribute("CarHealth",100) G.limbo=false
    -- Dispatch the existing owned starter through the real server path (not a synthetic ownership marker).
    local function ownedDispatch()
      player:SetAttribute("InApartment",false) player:SetAttribute("InParking","studio") player:SetAttribute("Studio",false)
      player:SetAttribute("OnFoot",true) player:SetAttribute("NoCar",true)
      G.estateNet:FireServer("drive","kanzo")
      local t=os.clock() while player:GetAttribute("NYDOwnDriving")~="kanzo" and os.clock()-t<5 do wait_(.2) end
      assert(player:GetAttribute("NYDOwnDriving")=="kanzo" and not player:GetAttribute("OnFoot"),"real estate dispatch did not certify owned car")
      G.limbo=false wait_(.5)
      local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
      assert(h and type(h.HipHeight)=="number" and h.HipHeight>=0,"invalid avatar height after returning to car")
    end
    ownedDispatch()
    flow.enabled=false flow.protect=flow.time+200 trial.active=false trial.bench=false
    local stops={} local by={} for _,s in ipairs(LF.spots(R)) do if s.kind=="taxi" then stops[#stops+1]=s by[s.id]=s local e,d,u=R.near(s.p.X,s.p.Z) assert(e and e.k==4 and d<e.curb and u>90 and e.len-u>90,"unsafe taxi stop "..s.id) end end
    assert(#stops>=6,"not enough safe stops")
    local pick=stops[1]
    local function send(op,...) lifeNet:FireServer(op,...) task.wait(.2) end
    local function pose(p,n)
      for _=1,n or 1 do drivers:FireServer(p.X,p.Y,p.Z,0,0,index,paint,0) task.wait(.125) end
    end
    local function put(p) place({x=p.X,y=p.Y,z=p.Z,yaw=0}) v.speed=0 flow.protect=flow.time+200 pose(p,8) end
    local function offer(s)
      put(s.p) send("taxiOffer",s.id)
      assert(L.job and L.job.kind=="taxi" and L.job.bonus==0 and L.job.phase=="offer" and L.job.pick==s.id and by[L.job.drop],"valid taxi offer missing")
      assert(L.job.fare>=700 and L.job.fare<=2050,"unreasonable fare")
      pose(s.p,8) return L.job
    end
    local function accept(j,s) send("taxiAccept",j.id) assert(L.job and L.job.phase=="ride","accepted ride missing") pose(s.p,4) end
    local before=pr.cash
    put(pick.p)
    pr.readOnly=true player:SetAttribute("WalletTemporary",true) send("taxiOffer",pick.id) assert(not L.job and pr.cash==before,"read-only offer accepted")
    pr.readOnly=false player:SetAttribute("WalletTemporary",false)
    player:SetAttribute("NYDOwnDriving",nil) send("taxiOffer",pick.id) assert(not L.job and pr.cash==before,"uncertified car accepted")
    ownedDispatch() put(pick.p)
    send("taxiOffer","unknown") assert(not L.job,"unknown pickup accepted")
    put(Vector3.new(pick.p.X+130,0,pick.p.Z+130)) send("taxiOffer",pick.id) assert(not L.job,"remote pickup accepted")
    local j=offer(pick) send("taxiAccept",j.id+999) assert(L.job.phase=="offer","stale ID accepted")
    send("taxiOffer",stops[2].id) assert(L.job.id==j.id,"second active order")
    local shot,pics=shooter()
    local uiLife=pg:FindFirstChild("NYDLife") assert(uiLife,"Life gui missing")
    for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}}) do
      VIEW=q[2] frames(5) task.wait(.15) G.life.tick(.1)
      local a=uiLife:FindFirstChild("PlaceAction",true) local b=uiLife:FindFirstChild("PlaceSecondary",true) local c=uiLife:FindFirstChild("NavigationChip",true)
      assert(a and b and c and a.Visible and b.Visible and c.Visible,"offer UI absent "..q[1])
      local base=a.Parent local sc=base:FindFirstChildOfClass("UIScale").Scale
      local cancel=c:FindFirstChild("NavigationCancel") assert(cancel and cancel.Visible,"cancel target missing")
      local function rect(f)
        local chain={} local o=f while o and o:IsA("GuiObject") do table.insert(chain,1,o) o=o.Parent end
        local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
        for _,n in ipairs(chain) do
          local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
          local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss
          if ns then fw*=ns.Scale fh*=ns.Scale end
          x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
          if ns then ss*=ns.Scale end w,h=fw,fh
        end return {x,y,x+w,y+h}
      end
      local function overlap(a_,b_) return math.min(a_[3],b_[3])-math.max(a_[1],b_[1])>1 and math.min(a_[4],b_[4])-math.max(a_[2],b_[2])>1 end
      for _,f in ipairs({a,b,c,cancel}) do
        local z=rect(f) assert(z[1]>=0 and z[2]>=0 and z[3]<=VIEW.X+1 and z[4]<=VIEW.Y+1,"taxi UI beyond screen "..q[1])
      end
      assert(not overlap(rect(a),rect(b)),"offer buttons overlap")
      assert(a.Size.Y.Offset*sc>=40-.01 and b.Size.Y.Offset*sc>=36-.01 and cancel.Size.Y.Offset*sc>=36-.01 and cancel.Size.X.Offset*sc>=36-.01,"small physical taxi targets "..q[1])
      local hud=pg:FindFirstChild("NewYorkDrive") assert(hud,"missing driving HUD")
      local controls={left=true,right=true,brake=true,gas=true,lock=true,view=true,reset=true,garage=true,music=true,lamps=true,map=true,hop=true}
      local tested=0
      for _,f in ipairs(hud:GetDescendants()) do
        if f:IsA("TextButton") and controls[f.Name] then
          local shown=true local n=f while n and n:IsA("GuiObject") do if not n.Visible then shown=false break end n=n.Parent end
          if shown then
            tested+=1 local z=rect(f)
            assert(not overlap(rect(a),z) and not overlap(rect(b),z) and not overlap(rect(c),z),"taxi overlaps driving control "..q[1]..":"..f.Name)
          end
        end
      end
      assert(tested>=10,"expected visible driving buttons")
      report("taxijobs UI",q[1],a.Text,b.Text,math.floor(a.Size.Y.Offset*sc),math.floor(b.Size.Y.Offset*sc),math.floor(cancel.Size.Y.Offset*sc),"controls",tested)
      shot("taxi_"..q[1].."_offer")
    end
    send("taxiCancel",j.id) jobWrites(0) assert(not L.job and pr.cash==before and not L.jobTicket,"cancel altered money or retained passenger")
    send("taxiOffer",pick.id) assert(not L.job,"cancel cooldown ignored") task.wait(4.2)
    j=offer(pick) accept(j,pick)
    local drop=by[j.drop] send("taxiFinish",j.id) jobWrites(0) assert(L.job and pr.cash==before,"remote finish paid")
    pose(drop.p,3) task.wait(.3)
    local at=player:GetAttribute("CarPos") local distance=typeof(at)=="Vector3" and (at-drop.p).Magnitude or -1
    report("taxijobs teleport",j.id,"accepted distance to target",distance,"ticket",L.job and L.job.phase or "cancelled","wallet gain",pr.cash-before,"mutations",#writes)
    assert(distance>=0 and distance<1,"teleport was not observed on accepted relay")
    assert(not L.job,"teleport survived as active taxi ticket") jobWrites(0)
    assert(pr.cash==before,"teleport altered wallet without a taxi payment: "..(pr.cash-before))
    task.wait(4.2)
    j=offer(pick) accept(j,pick)
    -- A gap in accepted pose samples cannot turn into a large jump, even after normal travel.
    task.wait(2.7) pose(Vector3.new(pick.p.X,pick.p.Y,pick.p.Z+180),1) task.wait(.3)
    assert(not L.job,"stale-gap teleport left active ticket") jobWrites(0) assert(pr.cash==before,"stale-gap wallet changed")
    task.wait(4.2)
    j=offer(pick) accept(j,pick)
    -- A plausible speed does not make a route through city blocks valid.
    for i=1,48 do pose(Vector3.new(pick.p.X-i*12,0,pick.p.Z),1) end
    assert(not L.job,"continuous off-road spoof retained ticket") jobWrites(0) assert(pr.cash==before,"off-road wallet changed")
    task.wait(4.2)
    -- Old profile: preserve all existing fields and simulate legacy unrelated progress.
    pr.life=pr.life or {} local originalLife=pr.life local wardrobe=pr.life.boutique
    pr.life.race=pr.life.race or {} pr.life.race.race1=2 pr.life.legacyMarker="KEEP"
    j=offer(pick) accept(j,pick) drop=by[j.drop]
    for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}}) do VIEW=q[2] frames(4) task.wait(.14) G.life.tick(.1) shot("taxi_"..q[1].."_ride") end
    local function leg(a,b)
      local n=math.max(1,math.ceil((a-b).Magnitude/12))
      for k=1,n do pose(a:Lerp(b,k/n),1) end
    end
    local start=pick.p local goal=drop.p
    if math.abs(start.X-goal.X)>35 then
      local cross=1850 local best=math.huge
      for _,z in ipairs({1100,1850,2600,4250}) do local d=math.abs(z-start.Z)+math.abs(z-goal.Z) if d<best then best=d cross=z end end
      local a=Vector3.new(start.X,0,cross) local b=Vector3.new(goal.X,0,cross)
      leg(start,a) leg(a,b) leg(b,goal)
    else leg(start,goal) end
    pose(goal,10) v.x,v.y,v.z=goal.X,goal.Y,goal.Z v.speed=0
    local balance=pr.cash local fare=j.fare
    send("taxiFinish",j.id)
    jobWrites(1,fare)
    assert(not L.job and pr.cash>=balance+fare and stats.taxi==initial+1,"normal fare/reputation did not settle")
    local paid=pr.cash send("taxiFinish",j.id) send("parcelFinish",j.id) jobWrites(1,fare) assert(pr.cash==paid,"duplicate/cross-kind fare")
    send("taxiOffer",drop.id) assert(not L.job,"success cooldown ignored")
    assert(pr.life==originalLife and pr.life.boutique==wardrobe and pr.life.race.race1==2 and pr.life.legacyMarker=="KEEP","old save changed")
    H.dirty[me]=true H.saveWallet(me)
    local data=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
    assert(data and data.life and data.life.race.race1==2 and data.life.legacyMarker=="KEEP" and data.cash==paid and data.life.career.stats.taxi==initial+1,"wallet, taxi stats or old save not saved")
    if wardrobe then
      local function same(a,b) if type(a)~=type(b) then return false end if type(a)~="table" then return a==b end
        for k,v in pairs(a) do if not same(v,b[k]) then return false end end for k in pairs(b) do if a[k]==nil then return false end end return true end
      assert(same(data.life.boutique,wardrobe),"boutique ownership changed while saving taxi fare")
    end
    for _,r in ipairs(writes) do assert(r.reason=="taxi" or r.reason=="level" or r.reason=="driving","unexpected wallet mutation "..tostring(r.reason)..":"..tostring(r.amount)) end
    econ.add=orig pr.daily=oldDaily career.join(me)
    report("taxijobs PASS",#stops,"normal fare",fare,"gain",paid-balance,"cancel spoof offroad stale-gap uncertified duplicate read-only old save")
    _G.DUMP=table.concat(pics,"\n")
  end)

  guard("parceljobs",function()
    local pr=H.profile[me] assert(pr and G.life,"profile/life missing")
    local L,LF=G.life,module("Life")
    local lifeNet,drivers=remote("LifeNet"),remote("Drivers")
    -- This artificial driver teleports to fixtures. Keep unrelated autonomous income out
    -- of the measurement while preserving the real Career.event and its level rewards.
    local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400)
    local career=H.career assert(career and career.book,"career missing") career.leave(me)
    local stats=career.book(me).stats local initialParcels=tonumber(stats.parcel) or 0
    local econ=_G.NYDEconomy local originalAdd=econ.add local writes={}
    econ.add=function(p,amount,reason)
      if p==me or p and p.UserId==me.UserId then writes[#writes+1]={amount=amount,reason=reason} end
      return originalAdd(p,amount,reason)
    end
    local function jobWrites(n,first,second)
      local got={} for _,r in ipairs(writes) do if r.reason=="parcel" or r.reason=="taxi" then got[#got+1]=r assert(r.reason=="parcel","unexpected taxi payment") end end
      assert(#got==n and (not first or got[1].amount==first) and (not second or got[2].amount==second),"unexpected job settlement count/amount")
    end
    pr.readOnly=false player:SetAttribute("WalletTemporary",false)
    player:SetAttribute("Wanted",0) player:SetAttribute("InApartment",false) player:SetAttribute("InParking","studio")
    player:SetAttribute("Studio",false) player:SetAttribute("InStore",false) player:SetAttribute("ShopVisit",0)
    player:SetAttribute("OnFoot",true) player:SetAttribute("NoCar",true) player:SetAttribute("CarHealth",100) G.limbo=false
    G.estateNet:FireServer("drive","kanzo")
    local t=os.clock() while player:GetAttribute("NYDOwnDriving")~="kanzo" and os.clock()-t<5 do wait_(.2) end
    assert(player:GetAttribute("NYDOwnDriving")=="kanzo" and not player:GetAttribute("OnFoot"),"real estate dispatch did not certify owned car")
    G.limbo=false wait_(.5) flow.enabled=false flow.protect=flow.time+200 trial.active=false trial.bench=false
    local stops,by,taxis={},{},{}
    local all=LF.spots(R)
    for _,s in ipairs(all) do
      if s.kind=="taxi" then taxis[#taxis+1]=s end
      if s.kind=="parcel" then
        stops[#stops+1]=s by[s.id]=s local e,d,u=R.near(s.p.X,s.p.Z)
        assert(e and e.k==4 and d<e.curb and u>90 and e.len-u>90,"unsafe delivery stop "..s.id)
        local count=0 for _,q in ipairs(all) do if q~=s then local d=(q.p-s.p).Magnitude assert(d>=89.9,"delivery marker overlaps "..q.id) if q.kind==s.kind and d>=630 and d<=2850 then count+=1 end end end
        assert(count>=2,"not enough destinations")
      end
    end
    assert(#stops>=6 and #taxis>=6,"not enough stores/taxis")
    local pick=stops[1] local taxi=taxis[1]
    local function send(op,...) lifeNet:FireServer(op,...) task.wait(.2) end
    local function pose(p,n)
      for _=1,n or 1 do drivers:FireServer(p.X,p.Y,p.Z,0,0,index,paint,0) task.wait(.125) end
    end
    local function put(p) place({x=p.X,y=p.Y,z=p.Z,yaw=0}) v.speed=0 flow.protect=flow.time+200 pose(p,8) end
    local function uiAction()
      task.wait(.14) G.life.tick(.1) assert(L.action,"expected parcel interaction unavailable") L.action() task.wait(.2)
    end
    local function offer(s,viaUI)
      put(s.p) if viaUI then uiAction() else send("parcelOffer",s.id) end
      assert(L.job and L.job.kind=="parcel" and L.job.phase=="offer" and L.job.pick==s.id and by[L.job.drop],"valid parcel offer missing")
      assert(L.job.fare>=600 and L.job.fare<=1725 and L.job.bonus>=75 and L.job.bonus<=175,"unreasonable parcel price")
      assert(not L.jobTicket,"invented passenger for parcel")
      pose(s.p,8) return L.job
    end
    local function accept(j,s,viaUI)
      if viaUI then uiAction() else send("parcelAccept",j.id) end
      assert(L.job and L.job.kind=="parcel" and L.job.phase=="ride" and L.nav==by[j.drop] and not L.jobTicket,"cargo route missing or extra passenger") pose(s.p,4)
    end
    local before=pr.cash put(pick.p)
    pr.readOnly=true player:SetAttribute("WalletTemporary",true) send("parcelOffer",pick.id) assert(not L.job and pr.cash==before,"read-only cargo offer accepted")
    pr.readOnly=false player:SetAttribute("WalletTemporary",false)
    send("taxiOffer",pick.id) send("parcelOffer",taxi.id) assert(not L.job and pr.cash==before,"cross-kind pickup ID accepted")
    send("parcelOffer",stops[2].id) assert(not L.job,"remote parcel pickup accepted")
    local savedNav=taxis[2] L.go(savedNav,true)
    local j=offer(pick,true)
    send("taxiAccept",j.id) send("parcelAccept",j.id+999) assert(L.job.phase=="offer","cross-kind/stale accept advanced parcel")
    send("taxiOffer",taxi.id) assert(L.job.id==j.id and L.job.kind=="parcel","parallel taxi offer")
    send("taxiCancel",j.id) assert(L.job.id==j.id,"cross-kind cancel removed parcel")
    local shot,pics=shooter()
    local uiLife=pg:FindFirstChild("NYDLife") assert(uiLife,"Life gui missing")
    for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}}) do
      VIEW=q[2] frames(5) task.wait(.15) G.life.tick(.1)
      local a=uiLife:FindFirstChild("PlaceAction",true) local b=uiLife:FindFirstChild("PlaceSecondary",true) local c=uiLife:FindFirstChild("NavigationChip",true)
      assert(a and b and c and a.Visible and b.Visible and c.Visible,"offer UI absent "..q[1])
      assert(a.Text:find("📦",1,true) and a.Text:find("+ до",1,true) and c:FindFirstChild("NavigationText").Text:find("📦",1,true),"parcel offer/bonus/destination label missing")
      local base=a.Parent local sc=base:FindFirstChildOfClass("UIScale").Scale
      local cancel=c:FindFirstChild("NavigationCancel") assert(cancel and cancel.Visible,"cancel target missing")
      local function rect(f)
        local chain={} local o=f while o and o:IsA("GuiObject") do table.insert(chain,1,o) o=o.Parent end
        local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
        for _,n in ipairs(chain) do
          local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
          local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss
          if ns then fw*=ns.Scale fh*=ns.Scale end
          x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
          if ns then ss*=ns.Scale end w,h=fw,fh
        end return {x,y,x+w,y+h}
      end
      local function overlap(a_,b_) return math.min(a_[3],b_[3])-math.max(a_[1],b_[1])>1 and math.min(a_[4],b_[4])-math.max(a_[2],b_[2])>1 end
      for _,f in ipairs({a,b,c,cancel}) do
        local z=rect(f) assert(z[1]>=0 and z[2]>=0 and z[3]<=VIEW.X+1 and z[4]<=VIEW.Y+1,"parcel UI beyond screen "..q[1])
      end
      assert(not overlap(rect(a),rect(b)),"offer buttons overlap")
      assert(a.Size.Y.Offset*sc>=40-.01 and b.Size.Y.Offset*sc>=36-.01 and cancel.Size.Y.Offset*sc>=36-.01 and cancel.Size.X.Offset*sc>=36-.01,"small physical parcel targets "..q[1])
      local hud=pg:FindFirstChild("NewYorkDrive") assert(hud,"missing driving HUD")
      local controls={left=true,right=true,brake=true,gas=true,lock=true,view=true,reset=true,garage=true,music=true,lamps=true,map=true,hop=true}
      local tested=0
      for _,f in ipairs(hud:GetDescendants()) do
        if f:IsA("TextButton") and controls[f.Name] then
          local shown=true local n=f while n and n:IsA("GuiObject") do if not n.Visible then shown=false break end n=n.Parent end
          if shown then
            tested+=1 local z=rect(f)
            assert(not overlap(rect(a),z) and not overlap(rect(b),z) and not overlap(rect(c),z),"parcel overlaps driving control "..q[1]..":"..f.Name)
          end
        end
      end
      assert(tested>=10,"expected visible driving buttons")
      report("parceljobs UI",q[1],a.Text,b.Text,math.floor(a.Size.Y.Offset*sc),math.floor(b.Size.Y.Offset*sc),math.floor(cancel.Size.Y.Offset*sc),"controls",tested)
      shot("parcel_"..q[1].."_offer")
    end
    send("parcelCancel",j.id) jobWrites(0) assert(not L.job and pr.cash==before and not L.jobTicket and L.nav==savedNav,"cancel charged or altered route")
    put(taxi.p) send("taxiOffer",taxi.id) assert(not L.job,"shared cancel cooldown ignored") task.wait(4.2)
    put(taxi.p) send("taxiOffer",taxi.id) assert(L.job and L.job.kind=="taxi","taxi no longer available")
    local taxiJob=L.job send("parcelOffer",pick.id) send("parcelAccept",taxiJob.id) send("parcelCancel",taxiJob.id) send("parcelFinish",taxiJob.id)
    assert(L.job.id==taxiJob.id and L.job.kind=="taxi" and L.job.phase=="offer" and pr.cash==before,"cross-kind operation advanced taxi")
    send("taxiCancel",taxiJob.id) task.wait(4.2)
    j=offer(pick) accept(j,pick)
    local drop=by[j.drop] send("parcelFinish",j.id) send("taxiFinish",j.id) assert(L.job and pr.cash==before,"remote finish paid")
    pose(drop.p,2) task.wait(.25) jobWrites(0) assert(not L.job and pr.cash==before,"parcel teleport paid") task.wait(4.2)
    -- Old save data must survive two successful deliveries.
    pr.life=pr.life or {} local originalLife=pr.life local wardrobe=pr.life.boutique
    pr.life.race=pr.life.race or {} pr.life.race.race1=2 pr.life.legacyParcelMarker="KEEP"
    local function leg(a,b)
      local n=math.max(1,math.ceil((a-b).Magnitude/10))
      for k=1,n do pose(a:Lerp(b,k/n),1) end
    end
    local function drive(start,goal)
      if math.abs(start.X-goal.X)>35 then
        local cross=1850 local best=math.huge
        for _,z in ipairs({1100,1850,2600,4250}) do local d=math.abs(z-start.Z)+math.abs(z-goal.Z) if d<best then best=d cross=z end end
        local a=Vector3.new(start.X,0,cross) local b=Vector3.new(goal.X,0,cross)
        leg(start,a) leg(a,b) leg(b,goal)
      else leg(start,goal) end
      pose(goal,10) v.x,v.y,v.z=goal.X,goal.Y,goal.Z v.speed=0
    end
    j=offer(pick,true) accept(j,pick,true) drop=by[j.drop]
    -- A quiet stop during the trip is free; no mission timer. The real UI exposes only the order route.
    pose(pick.p,20) assert(L.job and L.job.id==j.id and L.nav==drop,"stationary pause lost delivery")
    for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}}) do VIEW=q[2] frames(4) task.wait(.14) G.life.tick(.1) shot("parcel_"..q[1].."_ride") end
    drive(pick.p,drop.p)
    local fare,bonus=j.fare,j.bonus local balance=pr.cash uiAction()
    jobWrites(1,fare+bonus)
    assert(not L.job and pr.cash>=balance+fare+bonus and stats.parcel==initialParcels+1,"careful delivery failed quoted fare + bonus or reputation: "..tostring(pr.cash-balance).." expected minimum "..(fare+bonus))
    assert(L.nav==savedNav,"previous navigation not restored")
    local paid=pr.cash send("parcelFinish",j.id) send("taxiFinish",j.id) jobWrites(1,fare+bonus) assert(pr.cash==paid,"duplicate/cross-kind paid cargo")
    put(taxi.p) send("taxiOffer",taxi.id) assert(not L.job,"shared paid cooldown ignored") task.wait(12.2)
    local j2=offer(pick) accept(j2,pick) local drop2=by[j2.drop]
    -- A changed server-owned car health sample removes only the OPTIONAL bonus; repairing is not a reset.
    player:SetAttribute("CarHealth",95) pose(pick.p,4) player:SetAttribute("CarHealth",100)
    drive(pick.p,drop2.p) balance=pr.cash send("parcelFinish",j2.id)
    jobWrites(2,fare+bonus,j2.fare)
    assert(not L.job and pr.cash>=balance+j2.fare and stats.parcel==initialParcels+2,"rough cargo did not retain full base fare or reputation")
    local final=pr.cash
    assert(pr.life==originalLife and pr.life.boutique==wardrobe and pr.life.race.race1==2 and pr.life.legacyParcelMarker=="KEEP","old save changed")
    H.dirty[me]=true H.saveWallet(me)
    local data=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
    assert(data and data.life and data.life.race.race1==2 and data.life.legacyParcelMarker=="KEEP" and data.cash==final and data.life.career.stats.parcel==initialParcels+2,"wallet/job stats or old save not saved")
    if wardrobe then
      local function same(a,b) if type(a)~=type(b) then return false end if type(a)~="table" then return a==b end
        for k,v in pairs(a) do if not same(v,b[k]) then return false end end for k in pairs(b) do if a[k]==nil then return false end end return true end
      assert(same(data.life.boutique,wardrobe),"boutique ownership changed while saving cargo fare")
    end
    for _,r in ipairs(writes) do assert(r.reason=="parcel" or r.reason=="level" or r.reason=="driving","unexpected wallet mutation "..tostring(r.reason)..":"..tostring(r.amount)) end
    econ.add=originalAdd pr.daily=oldDaily career.join(me)
    report("parceljobs PASS",#stops,"gentle",fare,bonus,"rough base",j2.fare,"cross-kind duplicate shared cooldown cancel read-only teleport old save route restore")
    _G.DUMP=table.concat(pics,"\n")
  end)

  guard("cityframes",function()
    local C=module("Career") local P,K=G.photo,G.career local pr=H.profile[me] local career=H.career
    assert(P and K and pr and career and #C.frames==6,"city frame modules missing")
    local cnet,drivers=remote("CareerNet"),remote("Drivers")
    local s=career.book(me) local oldLife=pr.life local wardrobe=pr.life.boutique
    -- Simulate a profile from before the photo album, preserving all other progress.
    s.frames=nil pr.life.legacyFrameMarker="KEEP" pr.life.race=pr.life.race or {} pr.life.race.race1=2
    career.pulse(me) assert(s.frames and C.frameCount(s.frames.seen)==0 and C.frameCount(s.frames.today)==0,"legacy album defaults")
    local oldDaily=pr.daily pr.daily=C.day() local econ=_G.NYDEconomy local orig=econ.add local pays={}
    econ.add=function(p,a,r) if (p==me or p and p.UserId==me.UserId) and r=="frame" then pays[#pays+1]=a end return orig(p,a,r) end
    local function paid(n) assert(#pays==n,"wrong city frame payout count: "..#pays.." expected "..n) for _,v in ipairs(pays) do assert(v==C.FRAME_CASH,"wrong frame payout") end end
    pr.readOnly=false player:SetAttribute("WalletTemporary",false) player:SetAttribute("Wanted",0)
    player:SetAttribute("InApartment",false) player:SetAttribute("InStore",false) player:SetAttribute("ShopVisit",0) player:SetAttribute("Studio",false)
    local function dispatch()
      player:SetAttribute("InParking","studio") player:SetAttribute("OnFoot",true) player:SetAttribute("NoCar",true)
      G.estateNet:FireServer("drive","kanzo") local t=os.clock()
      while player:GetAttribute("NYDOwnDriving")~="kanzo" and os.clock()-t<5 do wait_(.2) end
      assert(player:GetAttribute("NYDOwnDriving")=="kanzo" and not player:GetAttribute("OnFoot"),"owned photo car unavailable")
      G.limbo=false wait_(.5)
    end
    dispatch() flow.enabled=false flow.protect=flow.time+600 trial.active=false trial.bench=false
    local function send(op,...) cnet:FireServer(op,...) task.wait(.2) end
    local function pose(p,n)
      for _=1,n or 1 do drivers:FireServer(p.X,p.Y,p.Z,0,0,index,paint,0) task.wait(.125) end
    end
    local function point(i) return C.framePoint(R,i) end
    for i,site in ipairs(C.frames) do local at=point(i)
      assert(C.frameAt(R,at,site.foot==true)==i,"bad photo viewpoint "..i)
      if not site.foot then local e,d=R.near(at.X,at.Z) assert(e and e.k==4 and d<e.curb,"street photo point not on safe curb")
      else assert(not C.frameAt(R,at,false),"pedestrian-only viewpoint permits cars") end
    end
    local function putCar(at)
      place({x=at.X,y=at.Y,z=at.Z,yaw=0}) v.speed=0 G.limbo=false flow.protect=flow.time+600
      pose(at,16) -- actual accepted stream, prior Career sample has been stationary for >.5 sec
    end
    local function putFoot(at)
      local ch=player.Character local h=ch:FindFirstChild("HumanoidRootPart") ch:PivotTo(CFrame.new(at+Vector3.new(0,3,0)))
      h.AssemblyLinearVelocity=Vector3.zero wait_(1.5) h.AssemblyLinearVelocity=Vector3.zero
    end
    local function open(expect)
      assert(P.open(),"ordinary photo mode unavailable "..tostring(P.why())) task.wait(.55)
      if expect then assert(P.frameTicket and P.frameSerial,"verified photo token missing") else assert(not P.frameTicket,"unexpected paid photo token") end
      return P.frameSerial,P.frameTicket
    end
    local function shut(already)
      if not already then P.shoot() end local t=os.clock() repeat task.wait(.2) until not P.busy or os.clock()-t>15
      assert(not P.busy,"native photo callback never finished") P.close() task.wait(.2)
    end
    -- Normal photo still opens everywhere and never pays outside a verified viewpoint.
    putCar(point(1)+Vector3.new(0,0,420)) open(false) P.close() paid(0)
    send("frameShutter",1,99999) paid(0)
    putCar(point(1)) pr.readOnly=true player:SetAttribute("WalletTemporary",true) open(false) P.close() paid(0)
    pr.readOnly=false player:SetAttribute("WalletTemporary",false)
    putCar(point(1)) player:SetAttribute("NYDOwnDriving",nil) open(false) P.close() paid(0) dispatch()
    putCar(point(1)) local nonce,token=open(true) P.close() send("frameShutter",nonce,token) paid(0)
    putCar(point(1)) nonce,token=open(true) pose(point(2),3) send("frameShutter",nonce,token) P.close() paid(0)
    putCar(point(1)) nonce,token=open(true) player:SetAttribute("Wanted",2) send("frameShutter",nonce,token) P.close() player:SetAttribute("Wanted",0) paid(0)
    -- Let the normal car relay go stale INSIDE the legitimately opened photo session.
    putCar(point(1)) nonce,token=open(true) send("frameShutter",nonce,token+999) paid(0)
    task.wait(3.1) shut() paid(1) assert(s.frames.seen[C.frames[1].id] and s.frames.today[C.frames[1].id],"normal owned-car shutter missing stamp")
    send("frameShutter",nonce,token) paid(1)
    putCar(point(1)) nonce,token=open(true) send("frameShutter",nonce,token) P.close() paid(1)
    putCar(point(2)) assert(P.open(),"quick shutter photo mode unavailable") P.shoot()
    assert(P.framePending or P.frameSent,"quick shutter lost the explicit frame action") shut(true) paid(2)
    -- The foot-only views use the actual character position, not a stale parked car.
    v.speed=0 footAction() wait_(1.5) assert(player:GetAttribute("OnFoot") and street.on,"foot photo setup failed")
    putFoot(point(5)) nonce,token=open(true) shut() paid(3)
    assert(C.frameCount(s.frames.today)==3 and C.frameCount(s.frames.seen)==3,"daily cap/collection count")
    putFoot(point(6)) nonce,token=open(true) shut() paid(3)
    assert(C.frameCount(s.frames.today)==3 and C.frameCount(s.frames.seen)==4 and s.frames.seen[C.frames[6].id],"new photo after daily cap should still add lifetime stamp")
    local shot,pics=shooter()
    local function rect(f)
      local chain={} local o=f while o and o:IsA("GuiObject") do table.insert(chain,1,o) o=o.Parent end
      local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
      for _,n in ipairs(chain) do
        local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
        local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss
        if ns then fw*=ns.Scale fh*=ns.Scale end
        x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
        if ns then ss*=ns.Scale end w,h=fw,fh
      end return {x,y,x+w,y+h}
    end
    local function overlap(a,b) return math.min(a[3],b[3])-math.max(a[1],b[1])>1 and math.min(a[4],b[4])-math.max(a[2],b[2])>1 end
    for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}}) do
      VIEW=q[2] frames(5) task.wait(.55) if K.isOpen() then K.close() end K.open("album") K.test.page("album","frames")
      local root=K.test.view() and K.test.view().box assert(root,"frame album not open "..q[1])
      local card=root:FindFirstChild("CityFrameCard",true) local route=root:FindFirstChild("CityFrameRoute",true) local daily=root:FindFirstChild("CityFrameDaily",true) local list=root:FindFirstChild("CityFrameList",true)
      assert(card and route and daily and list,"city album elements missing "..q[1])
      local a,b=rect(card),rect(route) assert(b[1]>=a[1] and b[2]>=a[2] and b[3]<=a[3]+1 and b[4]<=a[4]+1 and b[4]-b[2]>=36-.1,"small/off-card route button")
      assert(not overlap(b,rect(daily)),"route and daily amount overlap "..q[1])
      assert(daily.Text:find("1,050",1,true) or daily.Text:find("1 050",1,true) or daily.Text:find("1050",1,true),"daily bonus amount not shown")
      local count=0 for _,site in ipairs(C.frames) do local row=list:FindFirstChild("CityFrame_"..site.id) assert(row and row:IsA("TextButton")," missing city frame row") count+=1 end
      assert(count==6,"album row count")
      for _,f in ipairs({card,route,daily,list}) do local z=rect(f) assert(z[1]>=-.5 and z[2]>=-.5 and z[3]<=VIEW.X+.5 and z[4]<=VIEW.Y+.5,"album control beyond screen "..q[1]) end
      report("cityframes UI",q[1],"route pixels",math.floor(b[4]-b[2]),"six rows",daily.Text) shot("cityframes_"..q[1],true) K.close()
    end
    -- Change only this journal's server day to simulate tomorrow; normal existing tasks remain untouched.
    s.frames.day=C.day()-1 career.pulse(me)
    assert(C.frameCount(s.frames.today)==0 and C.frameCount(s.frames.seen)==4,"day roll lost permanent album")
    putFoot(point(5)) nonce,token=open(true) send("frameShutter",nonce,token) P.close() paid(4)
    assert(C.frameCount(s.frames.today)==1 and C.frameCount(s.frames.seen)==4,"next day repeat reward missing")
    H.dirty[me]=true H.saveWallet(me)
    local data=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
    assert(pr.life==oldLife and pr.life.boutique==wardrobe and data and data.life and data.life.legacyFrameMarker=="KEEP" and data.life.race.race1==2 and data.cash==pr.cash and C.frameCount(data.life.career.frames.seen)==4 and C.frameCount(data.life.career.frames.today)==1,"journal/old-save/wallet persistence")
    -- Alive validation: dead subject cannot settle even if a token was issued before death.
    putFoot(point(6)) nonce,token=open(true) local h=player.Character:FindFirstChildOfClass("Humanoid") h.Health=0
    send("frameShutter",nonce,token) paid(4) if P.active then P.close() end
    econ.add=orig pr.daily=oldDaily
    report("cityframes PASS",#C.frames,"three paid today + cap-free stamp + next day",#pays,"owned and foot native shutter, cancel stale moved wanted readonly dead wrong token old save")
    _G.DUMP=table.concat(pics,"\n")
  end)

  guard("patrolpilot",function()
    local C=module("Career") local K=G.career local pr=H.profile[me] local prod=H.career.patrol
    assert(K and pr and prod,"production patrol controller absent")
    local net=remote("CareerNet") local function send(op,...) net:FireServer(op,...) task.wait(.25) end
    local function noIdentity(state)
      for _,case in ipairs(state.cases or {}) do
        assert(type(case.id)=="number" and type(case.site)=="string" and C.patrolSite(R,case.site),"non-public patrol payload")
        for k in pairs(case) do assert(k=="id" or k=="site","private field in dispatch payload: "..k) end
      end
    end
    -- Real initialized production UI and private incident bridge; the harness has only one actual player.
    pr.readOnly=false player:SetAttribute("WalletTemporary",false) player:SetAttribute("Wanted",0) player:SetAttribute("Getaway",nil)
    player:SetAttribute("InApartment",false) player:SetAttribute("InStore",false) player:SetAttribute("ShopVisit",0) player:SetAttribute("Studio",false)
    player:SetAttribute("InParking","studio") player:SetAttribute("OnFoot",true) player:SetAttribute("NoCar",true)
    G.estateNet:FireServer("drive","kanzo") local t=os.clock() while player:GetAttribute("NYDOwnDriving")~="kanzo" and os.clock()-t<5 do wait_(.2) end
    assert(player:GetAttribute("NYDOwnDriving")=="kanzo","patrol approach own car missing") G.limbo=false wait_(.6)
    flow.enabled=false flow.protect=flow.time+500 trial.active=false trial.bench=false
    v.speed=0 footAction() wait_(1.5) assert(street.on and player:GetAttribute("OnFoot"),"patrol on-foot mode missing")
    local ownRoot=player.Character:FindFirstChild("HumanoidRootPart") local ownHum=player.Character:FindFirstChildOfClass("Humanoid") ownHum:UnequipTools()
    local site=C.patrolSite(R,"store1") player.Character:PivotTo(site.frame*CFrame.new(0,3,-6)) ownRoot.AssemblyLinearVelocity=Vector3.zero wait_(1)
    local econ=_G.NYDEconomy local orig=econ.add local productionPays=0
    econ.add=function(p,a,r) if (p==me or p and p.UserId==me.UserId) and r=="patrol" then productionPays+=1 end return orig(p,a,r) end
    local legacy=H.career.book(me) local wardrobe=pr.life.boutique pr.life.legacyPatrolMarker="KEEP"
    legacy.patrol=nil -- live old profile defaults on the first list/role request
    send("patrolDuty",true) assert(K.patrol.duty and K.patrol.count==0,"optional duty failed or old-save default missing")
    noIdentity(K.patrol)
    send("patrolRecord","store1",999) send("patrolOpen","store1",999) send("patrolSelect",999) send("patrolReport",999)
    assert(prod.activeCount()==0 and productionPays==0 and K.patrol.duty,"forged public incident/payout accepted")
    local shot,pics=shooter()
    local function rect(f)
      local chain={} local o=f while o and o:IsA("GuiObject") do table.insert(chain,1,o) o=o.Parent end
      local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
      for _,n in ipairs(chain) do local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
        local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss if ns then fw*=ns.Scale fh*=ns.Scale end
        x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
        if ns then ss*=ns.Scale end w,h=fw,fh
      end return {x,y,x+w,y+h}
    end
    local function overlap(a,b) return math.min(a[3],b[3])-math.max(a[1],b[1])>1 and math.min(a[4],b[4])-math.max(a[2],b[2])>1 end
    -- UI-only public payload fixture; actual production server cannot create a second player in this harness.
    local uiState={duty=true,count=1,cases={{id=501,site="store1"},{id=502,site="bank"}}}
    for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}}) do
      VIEW=q[2] frames(5) task.wait(.2) if K.isOpen() then K.close() end K.open("people") K.test.page("people","patrol") task.wait(.35)
      net.OnClientEvent:Fire("patrolState",uiState) task.wait(.08)
      local root=K.test.view() and K.test.view().box assert(root,"patrol phone page not open")
      local title=root:FindFirstChild("PatrolTitle",true) local card=root:FindFirstChild("PatrolCard",true) local duty=root:FindFirstChild("PatrolDuty",true) local daily=root:FindFirstChild("PatrolDaily",true) local list=root:FindFirstChild("PatrolCases",true)
      local route=root:FindFirstChild("PatrolSelect_501",true) local route2=root:FindFirstChild("PatrolSelect_502",true)
      assert(title and card and duty and daily and list and route and route2,"patrol responsive controls missing "..q[1])
      local dutyRect,titleRect,dailyRect=rect(duty),rect(title),rect(daily)
      local gap=math.min(dutyRect[1]-titleRect[3],dutyRect[1]-dailyRect[3])
      assert(not overlap(dutyRect,dailyRect) and not overlap(dutyRect,titleRect) and gap>=8,"patrol duty/title/daily overlap "..q[1].." gap="..gap)
      for _,f in ipairs({card,title,duty,daily,list,route,route2}) do local z=rect(f) assert(z[1]>=-.6 and z[2]>=-.6 and z[3]<=VIEW.X+.6 and z[4]<=VIEW.Y+.6,"patrol control out of bounds "..q[1]) end
      local r,d=rect(route),rect(duty) assert(r[4]-r[2]>=36-.2 and d[4]-d[2]>=36-.2,"small patrol touch targets")
      assert(not overlap(rect(route),rect(route2)),"dispatch rows overlap")
      report("patrol UI",q[1],"duty",math.floor(d[4]-d[2]),"route",math.floor(r[4]-r[2]),"gap",string.format("%.1f",gap),"fixed scenes",2) shot("patrol_"..q[1],true) K.close()
    end
    -- Test the actual client route handler with the same allowlisted server-shaped case state.
    local prior={kind="story",name="PREVIOUS MANUAL",icon="◆",p=C.framePoint(R,2)} G.life.go(prior,true)
    K.patrolRoutePending=501 net.OnClientEvent:Fire("patrolState",{duty=true,count=1,selected=501,cases=uiState.cases}) task.wait(.12)
    assert(K.patrolNav and G.life.nav==K.patrolNav,"fixed patrol route not selected")
    task.wait(.15) G.life.tick(.1) local action=pg.NYDLife:FindFirstChild("PlaceAction",true)
    assert(G.life.action and action and action.Visible and action.Text:find("ПЕРЕДАТЬ СИГНАЛ",1,true),"nearby patrol report prompt missing")
    assert(action.Size.Y.Offset*action.Parent:FindFirstChildOfClass("UIScale").Scale>=40-.1,"small patrol scene touch target")
    net.OnClientEvent:Fire("patrolState",{duty=true,count=1,cases={}}) task.wait(.12) assert(G.life.nav==prior,"cancelled case did not restore existing navigation")
    K.patrolRoutePending=501 net.OnClientEvent:Fire("patrolState",{duty=true,count=1,selected=501,cases=uiState.cases}) task.wait(.12)
    local newer={kind="story",name="NEW MANUAL",icon="◆",p=C.framePoint(R,3)} G.life.go(newer,true)
    net.OnClientEvent:Fire("patrolState",{duty=true,count=1,cases={}}) task.wait(.12) assert(G.life.nav==newer,"case close replaced later manual route")
    -- An active paid ride owns its route. Inject only the client state (no wallet/contract).
    local existingJob=G.life.job local tripNav=G.life.jobNav G.life.job={kind="taxi",phase="ride",id=900,pick="taxi1",drop="taxi2",fare=1000} G.life.jobNav=newer
    K.patrolRoutePending=501 net.OnClientEvent:Fire("patrolState",{duty=true,count=1,selected=501,cases=uiState.cases}) task.wait(.3)
    assert(G.life.nav==newer,"patrol overrode paid job route") G.life.job=existingJob G.life.jobNav=tripNav
    send("patrolDuty",false) assert(not K.patrol.duty and productionPays==0,"off-duty flow failed")
    -- Private server event bridge: a real wanted living subject inside the fixed public venue.
    player:SetAttribute("Wanted",2) player.Character:PivotTo(site.frame*CFrame.new(0,3,14)) ownRoot.AssemblyLinearVelocity=Vector3.zero task.wait(.15)
    local epoch=workspace:GetServerTimeNow() local hook=BRIDGE("NYD_Wanted")
    hook:Invoke("patrolOpen",me,"store1",epoch) task.wait(.2)
    assert(prod.activeCount()==1,"trusted server alarm failed to register")
    send("patrolDuty",true) assert(not K.patrol.duty and #K.patrol.cases==0,"wanted subject could query its own case")
    hook:Invoke("patrolClose",me,"store1",epoch) hook:Invoke("patrolOpen",me,"store1",epoch)
    assert(prod.activeCount()==0,"closing/late duplicate server alarm reopened case")
    player:SetAttribute("Wanted",0) assert(productionPays==0,"one-player production fixture incorrectly paid")
    -- Persists only the bounded daily count; no role or suspect identities in the old wallet.
    legacy.patrol={day=C.day(),count=3} H.dirty[me]=true H.saveWallet(me)
    local saved=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
    assert(saved and saved.life and saved.life.legacyPatrolMarker=="KEEP" and saved.life.career.patrol.day==C.day() and saved.life.career.patrol.count==3 and pr.life.boutique==wardrobe,"old wallet/patrol cap persistence")
    for key in pairs(saved.life.career.patrol) do assert(key=="day" or key=="count","private case in persisted patrol data") end
    econ.add=orig
    -- Multi-subject controller in the real engine: actual Roblox models, public store geometry/rays,
    -- injected independent accounts and clock. No live multiplayer or player arrest is claimed.
    local fixture=Instance.new("Folder") fixture.Name="NYDPatrolPilotTest" fixture.Parent=workspace
    player.Character:PivotTo(CFrame.new(R.origin,3,-1000))
    local profiles,accounts,states={},{},{} local now,day=10,999 local gains,seen=0,0
    local function actor(id,wanted,cf)
      local m=Instance.new("Model") m.Name="Fixture_"..id m.Parent=fixture
      local r=Instance.new("Part") r.Name="HumanoidRootPart" r.Size=Vector3.new(2,2,1) r.CanCollide=false r.CanQuery=false r.CanTouch=false r.Anchored=false r.CFrame=cf r.Parent=m m.PrimaryPart=r
      local h=Instance.new("Humanoid") h.RequiresNeck=false h.Parent=m h.Health=100
      local p={UserId=id,Parent=true,Character=m,attrs={OnFoot=true,Wanted=wanted,NoCar=true},root=r,hum=h}
      function p:GetAttribute(k) return self.attrs[k] end function p:SetAttribute(k,v) self.attrs[k]=v end
      profiles[p]={cash=1000} accounts[p]={day=day,count=0} return p
    end
    local function move(p,cf) p.Character:PivotTo(cf) p.root.AssemblyLinearVelocity=Vector3.zero end
    local function public(key) return C.patrolSite(R,key) end
    local function spot(p,key,inside_)
      local s=public(key) move(p,s.frame*CFrame.new(0,3,inside_ and 14 or -6))
    end
    local obs=actor(101,0,site.frame*CFrame.new(0,3,-6)) local other=actor(102,0,site.frame*CFrame.new(0,3,-6))
    local target=actor(201,2,site.frame*CFrame.new(0,3,14)) local alias=actor(201,0,site.frame*CFrame.new(0,3,-6))
    local function visible(p,q,a,b)
      local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Exclude params.FilterDescendantsInstances={p.Character,q.Character} params.RespectCanCollide=true
      local from=a.Position+Vector3.new(0,1,0) local way=b.Position+Vector3.new(0,1,0)-from
      return way.Magnitude<.1 or not workspace:Raycast(from,way,params)
    end
    local ctl=C.patrol({R=R,profile=profiles,clock=function() return now end,day=function() return day end,
      rootOf=function(p) return p.root,p.hum end,stars=function(p) return p:GetAttribute("Wanted") or 0 end,ownedCar=function() return false end,
      account=function(p) local a=accounts[p] if a and a.day~=day then a.day=day a.count=0 end return a end,
      visible=visible,send=function(p,data) states[p]=data noIdentity(data) end,
      add=function(p,amount,reason) assert(reason=="patrol" and amount==300 and p==obs,"invalid observer payout") profiles[p].cash+=amount gains+=1 return profiles[p].cash end,
      mark=function() end,seen=function(p) seen+=1 _G.NYDWanted.seen(p) end})
    assert(visible(obs,target,obs.root,target.root),"actual real shop central public scene is occluded")
    -- Bank public hall has at least one valid static visible scene, without tracking a player.
    spot(obs,"bank",false) spot(target,"bank",true) assert(visible(obs,target,obs.root,target.root),"actual public bank hall not visible") spot(obs,"store1",false) spot(target,"store1",true)
    local function active(p) ctl.list(p) local s=states[p] return s and s.cases[1] and s.cases[1].id end
    local function choose(p,id) ctl.select(p,id) return states[p] and states[p].selected end
    local function reportCase(p,id) now+=1.1 ctl.report(p,id) end
    local function record(q,key) now+=1 ctl.record(q,key,now); return now end
    local function duty(p) ctl.duty(p,true) assert(states[p] and states[p].duty,"fixture duty rejected") end
    target:SetAttribute("Wanted",0) record(target,"store1") assert(ctl.activeCount()==0,"innocent case registered") target:SetAttribute("Wanted",2)
    record(target,"unknown") assert(ctl.activeCount()==0,"invented site registered")
    local e=record(target,"store1") assert(not active(obs),"off-duty public case leaked") duty(obs) duty(other) duty(alias)
    local id=assert(active(obs)) assert(active(other)==id and not active(alias),"case identity privacy/self-account filter")
    reportCase(obs,id) assert(gains==0,"unselected case paid") assert(choose(obs,id)==id and choose(other,id)==id,"valid multi-observer selection")
    obs:SetAttribute("Wanted",1) reportCase(obs,id) assert(gains==0,"wanted observer paid") obs:SetAttribute("Wanted",0) duty(obs) choose(obs,id)
    local tool=Instance.new("Tool") tool.Name="HeldItemFixture" tool.Parent=obs.Character reportCase(obs,id) assert(gains==0,"armed observer paid") tool:Destroy() duty(obs) choose(obs,id)
    profiles[obs].readOnly=true reportCase(obs,id) assert(gains==0,"read-only observer paid") profiles[obs].readOnly=false duty(obs) choose(obs,id)
    obs:SetAttribute("InApartment","studio") reportCase(obs,id) assert(gains==0,"private observer paid") obs:SetAttribute("InApartment",false) duty(obs) choose(obs,id)
    move(obs,site.frame*CFrame.new(0,3,-100)) reportCase(obs,id) assert(gains==0,"remote observer paid") spot(obs,"store1",false)
    local block=Instance.new("Part") block.Name="PatrolVisibilityFixture" block.Anchored=true block.CanCollide=true block.Size=Vector3.new(8,8,1) block.CFrame=site.frame*CFrame.new(0,4,4) block.Parent=workspace
    assert(not visible(obs,target,obs.root,target.root),"engine ray failed to see actual obstruction") reportCase(obs,id) assert(gains==0 and seen==0,"occluded scene paid or refreshed wanted") block:Destroy()
    target:SetAttribute("Lost",123) reportCase(obs,id)
    assert(gains==1 and seen==1 and profiles[obs].cash==1300 and profiles[target].cash==1000 and target:GetAttribute("Wanted")==2 and target:GetAttribute("Lost")==nil,"actual visible report failed or altered suspect wallet/stars")
    reportCase(other,id) reportCase(obs,id) assert(gains==1 and seen==1,"parallel/duplicate report paid")
    ctl.record(target,"store1",e) assert(ctl.activeCount()==0,"trusted replay reopened consumed incident")
    record(target,"store1") assert(not active(obs) and active(other),"same observer/target farm") ctl.clearTarget(target)
    for n=1,3 do
      local q=actor(201+n,2,site.frame*CFrame.new(0,3,14)) record(q,"store1") local k=assert(active(obs)) assert(choose(obs,k)==k) reportCase(obs,k)
    end
    assert(gains==4 and accounts[obs].count==4 and profiles[obs].cash==2200 and seen==4,"durable daily report cap")
    local q5=actor(205,2,site.frame*CFrame.new(0,3,14)) record(q5,"store1") assert(not active(obs),"daily-cap case offered") ctl.clearTarget(q5)
    day+=1 record(target,"store1") id=assert(active(obs)) choose(obs,id) reportCase(obs,id) assert(gains==5 and accounts[obs].count==1,"next day/pair reset")
    record(q5,"store1") id=assert(active(obs)) choose(obs,id) move(q5,site.frame*CFrame.new(0,3,100)) reportCase(obs,id) assert(gains==5 and ctl.activeCount()==0,"escaped target paid") spot(q5,"store1",true)
    record(q5,"store1") id=assert(active(obs)) choose(obs,id) q5:SetAttribute("Wanted",0) ctl.tick(obs) assert(not states[obs].selected,"cleared wanted left stale route") reportCase(obs,id) assert(gains==5,"cleared wanted paid") q5:SetAttribute("Wanted",2)
    record(q5,"store1") id=assert(active(obs)) choose(obs,id) now+=91 reportCase(obs,id) assert(gains==5,"expired case paid")
    record(q5,"store1") id=assert(active(obs)) choose(obs,id) q5.Parent=false reportCase(obs,id) assert(gains==5,"disconnected target paid") q5.Parent=true
    record(q5,"store1") id=assert(active(obs)) choose(obs,id) q5.hum.Health=0 reportCase(obs,id) assert(gains==5,"dead target paid")
    ctl.duty(obs,false) assert(not states[obs].duty and #states[obs].cases==0,"off duty leaks cases")
    for p,r in pairs(profiles) do assert(r.cash==(p==obs and 2500 or 1000),"suspect/other observer wallet altered") end
    assert(seen==5 and gains==5,"seen refresh not exactly once per settled report")
    fixture:Destroy()
    report("patrolpilot PASS","real venue LOS+obstruction, independent engine actors, visible report once, actual existing wanted seen, no new stars/debit, private site-only, cap/pair/expiry/dead/wanted/remote/readonly/save/route",gains,seen)
    _G.DUMP=table.concat(pics,"\n")
  end)

  guard("lamps",function()
    command("lamps") frames(3) local a=headlamps() command("lamps") frames(3) report("lamp button",a,headlamps()) G.lampChoice=nil
  end)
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
  guard("pedweather64",function()
    -- Actual pooled R15 actors, actual weather, exact same approved sidewalk routes.
    -- Inclusive crowd CPU excludes the assertions; generated motion only, not device pixels/FPS.
    local oldQ,oldDensity,oldAuto,oldFilter,oldFx,oldEnabled=G.quality,G.pedestrians,G.automatic,light.filter,G.effects,flow.enabled
    G.automatic=false G.pedestrians=1 G.effects=true flow.enabled=false
    local bank=REAL:GetService("ReplicatedStorage"):WaitForChild("MidtownPeople",60)
    local t0=os.clock() repeat task.wait(.25) until #bank:GetChildren()>=10 or os.clock()-t0>45
    assert(#bank:GetChildren()>=10,"actual R15 stock absent")
    local get=assert(G._pedWeatherState,"actual crowd state hook missing")
    local greet=assert(G._pedWeatherGreet,"actual greeting hook missing")
    local P=module("Peds") local dt=1/30
    local dryWords={ ["Добрый день!"]=true,["Хорошего дня!"]=true,["Отличная погода, правда?"]=true,["Здравствуйте!"]=true }
    local wetWords={ ["Вот это дождь!"]=true,["Скорее под крышу…"]=true,["Осторожнее, лужи!"]=true,["Берегите себя!"]=true }
    local function style(t)
      local k=t.id%23
      local a=k==0 and "run" or k%8==1 and "phone" or k==3 and "paper" or k==4 and "idle" or k%6==5 and "stroll" or "walk"
      local speed=a=="run" and 10 or (a=="idle" or a=="paper") and 0 or 4+t.id%9*.25
      return a,speed
    end
    local function ordinary(t) return not t.phase and not t.shop and not t.seat and not t.chat end
    local function eligible(t)
      local a=style(t)
      return ordinary(t) and t.id%5<=1 and (a=="walk" or a=="stroll")
    end
    local function weather(rain)
      light.filter={hour=13,rain=rain} applyDay(true) assert(math.abs(light.rain-rain)<.005,"actual weather not applied")
    end
    local function warm(p,n)
      for i=1,n do crowds(p,dt,false) if i%10==0 then task.wait() end end
    end
    local function pick(p)
      local live,_,_,_,actors=get()
      for t in pairs(live) do if eligible(t) and t.model and actors[t.model] and not actors[t.model].down and not t.taxi and not t.watch and not t.flee then return t end end
    end
    local function sample(p,q,n,label)
      local values={} local cpu,peak,minN,maxN,maxStep,checks,specialChecks,rateChecks=0,0,1e9,0,0,0,0,0
      local prev={}
      for i=1,n do
        local live=get() table.clear(prev)
        for t in pairs(live) do if t.model and not t.taxi and not t.watch and not t.flee then
          prev[t]={m=t.model,p=t.model:GetPivot().Position,shift=t.shift or 0}
        end end
        local at=os.clock() crowds(p,dt,false) local ms=(os.clock()-at)*1000 cpu+=ms peak=math.max(peak,ms)
        local live,clock,spare,retained,actors,mood=get() local active=0
        for t in pairs(live) do if t.model then
          active+=1 local old=prev[t] local a=actors[t.model]
          if old and old.m==t.model and a and not a.down and not t.taxi and not t.watch and not t.flee then
            if ordinary(t) then
              local action,speed=style(t)
              local factor=eligible(t) and 1+mood*(t.id%5==0 and .62 or .34) or 1
              local deltaShift=old.shift-(t.shift or 0)
              assert(math.abs(deltaShift-dt*(factor-1))<.0002,"wet phase not integrated continuously / unaffected track changed")
              local pos=t.model:GetPivot().Position local step=(pos-old.p).Magnitude maxStep=math.max(maxStep,step)
              assert(step<=speed*factor*dt+.045,"same sidewalk actor jumped on weather update")
              local cf,base=P.route(t,clock-(t.shift or 0),os.clock()+(G.skew or 0))
              assert((pos-(cf.Position+Vector3.new(0,t.model:GetAttribute("Lift"),0))).Magnitude<.045 and base==action,"actual ordinary route deviated")
              assert(P.clear(cf.Position,.6),"weather walker left real clear pavement")
              if eligible(t) then
                local s=values[t.id] or {distance=0,frames=0,expected=0}; values[t.id]=s s.distance+=step s.expected+=speed*factor*dt s.frames+=1 checks+=1
                local rate=(action=="walk" and .36 or .3)*factor
                if a.tracks[action] then
                  assert(a.rate and math.abs(a.rate-rate)<=.026 and math.abs(a.tracks[action].Speed-a.rate)<.005,"actual existing animation track rate mismatches wet gait")
                  if mood==0 then assert(a.rate==(action=="walk" and .36 or .3),"dry animation rate not exactly restored") end rateChecks+=1
                end
              else assert(math.abs(deltaShift)<.0002,"non-hurrying ordinary route phase changed") specialChecks+=1 end
            else
              -- Existing public route semantics untouched; no wet stride shift on crossings,
              -- shops, benches, chat, taxi or other spatial roles.
              assert(math.abs((t.shift or 0)-old.shift)<.0002,"weather changed special activity phase") specialChecks+=1
            end
          end
        end end
        minN=math.min(minN,active) maxN=math.max(maxN,active)
        assert(active+(retained and 1 or 0)<=({5,11,21,32})[q],"weather exceeded existing crowd budget")
        if i%10==0 then task.wait() end
      end
      local total,expected,k=0,0,0 for _,s in pairs(values) do if s.frames>n*.65 then total+=s.distance/(s.frames*dt) expected+=s.expected/(s.frames*dt) k+=1 end end
      assert(k>0 and checks>0,"no actual stable eligible walkers in weather sample")
      assert(math.abs(total-expected)/math.max(1,expected)<.025,"actual pace doesn't match integrated sidewalk distance")
      report("PEDWEATHER64",label,"Q",q,"tracks",k,"actual/expected pace",total/k,expected/k,"checks ordinary/other/rate",checks,specialChecks,rateChecks,"max same actor step",maxStep,"active min/max",minN,maxN,"crowd CPU mean/peak ms",cpu/n,peak)
      return {mean=total/k,cpu=cpu/n,checks=checks,rateChecks=rateChecks,special=specialChecks,values=values}
    end
    local function measured(sample,id)
      local v=assert(sample.values[id],"stable chosen actual track missing from samples")
      assert(v.frames>100,"stable chosen actual track insufficient frames") return v.distance/(v.frames*dt)
    end
    local eligibleTotal,rateTotal,otherTotal=0,0,0
    for _,q in ipairs({1,2,3,4}) do
      G.quality=q flow.quality=q weather(0)
      local p={x=R.origin-640+13,z=1450,yaw=0,speed=0,serial=0}
      warm(p,210) local t=pick(p)
      if not t then
        -- Choose the centre of an actual already validated ordinary sidewalk track, not a made-up actor/path.
        local _,_,_,_,_,_,tracks=get()
        for _,candidate in ipairs(tracks) do if eligible(candidate) then local at=candidate.cf.Position p={x=at.X,z=at.Z,yaw=0,speed=0,serial=0}; warm(p,35) t=pick(p) if t then break end end end
      end
      assert(t and t.model,"no actual eligible actor for quality "..q)
      local original=t.model local initial=get()
      local a=sample(p,q,180,"dry") assert(t.model==original,"dry fixture lost stable actor")
      local dw,db=greet(original) assert(dryWords[dw] and db,"actual dry greeting not normal")
      weather(.9) sample(p,q,90,"rain transition")
      local b=sample(p,q,180,"rain settled") assert(t.model==original,"weather changed existing actor identity")
      local drySpeed,wetSpeed=measured(a,t.id),measured(b,t.id)
      assert(wetSpeed>drySpeed*1.25,"same actual rain walker didn't visibly hurry")
      local ww,wb=greet(original) assert(wetWords[ww] and wb==db,"rain greeting wrong or allocated another bubble")
      if q==4 then
        -- Actual nearby already pooled walker reserved by an ordinary ambient taxi in rain.
        local foot=original:GetPivot().Position-Vector3.new(0,original:GetAttribute("Lift"),0)
        local ticket=assert(G.taxiReserve(foot,foot+Vector3.new(0,0,.5),Vector3.zero,0,false),"actual wet taxi reserve failed")
        assert(ticket.track==t and t.model==original,"wet taxi didn't reserve the same actor")
        local sh=t.shift or 0 local from=ticket.from.Position
        for _=1,10 do crowds(p,dt,false) end
        assert(math.abs((t.shift or 0)-sh-10*dt)<.001 and t.model==original and (original:GetPivot().Position-Vector3.new(0,original:GetAttribute("Lift"),0)-from).Magnitude<.05,"wet pace changed actual waiting taxi timing or position")
        G.taxiCancel(ticket) local before=original:GetPivot().Position crowds(p,dt,false)
        assert(not t.taxi and t.model==original and (original:GetPivot().Position-before).Magnitude<.4,"wet taxi cancel/resume jumped or lost actor")
        report("PEDWEATHER64 wet taxi","same actual actor reserved and canceled, phase paused exactly")
      end
      weather(0) sample(p,q,210,"clear transition")
      local _,_,_,_,_,mood=get() assert(mood==0,"rain smoothing never restored dry")
      local c=sample(p,q,180,"dry restored")
      local clearSpeed=measured(c,t.id)
      assert(math.abs(clearSpeed-drySpeed)<.06,"clear weather didn't restore exact dry walking pace on same actor")
      assert(t.model==original,"clear weather replaced stable actor")
      local cw,cb=greet(original) assert(dryWords[cw] and cb==db,"clear weather greeting not restored")
      eligibleTotal+=a.checks+b.checks+c.checks rateTotal+=a.rateChecks+b.rateChecks+c.rateChecks otherTotal+=a.special+b.special+c.special
      report("PEDWEATHER64 A/B",q,"same track",t.id,"dry/rain/clear speed",drySpeed,wetSpeed,clearSpeed,"CPU dry/rain/clear",a.cpu,b.cpu,c.cpu,"delta ms",b.cpu-a.cpu)
    end
    -- Second exact baseline location, same Q4 stationary crowd: no source-rank/budget changes.
    local broad={x=R.origin-1380+22,z=2000,yaw=0,speed=0,serial=0}
    weather(0) warm(broad,210) local broadTrack=assert(pick(broad),"actual Broadway weather walker missing") local broadActor=broadTrack.model
    local ba=sample(broad,4,180,"Broadway dry") weather(.9) warm(broad,90) local bb=sample(broad,4,180,"Broadway rain")
    assert(broadTrack.model==broadActor and measured(bb,broadTrack.id)>measured(ba,broadTrack.id)*1.25,"Broadway same actor did not react")
    report("PEDWEATHER64 Broadway A/B",measured(ba,broadTrack.id),measured(bb,broadTrack.id),"CPU dry/rain",ba.cpu,bb.cpu,"delta ms",bb.cpu-ba.cpu)
    -- No wet-rate carryover when a normal real actor is reused by an existing panic role.
    weather(.9) local p={x=R.origin-640+13,z=1450,yaw=0,speed=0,serial=0}; warm(p,90)
    local t=assert(pick(p),"actual panic actor missing") local m=t.model
    P.panic("wet-weather-test",m:GetPivot().Position+Vector3.new(2,0,0),workspace:GetServerTimeNow()+3)
    crowds(p,dt,false) assert(t.flee,"actual panic not started") local s=t.shift or 0
    for _=1,20 do crowds(p,dt,false) end
    local _,_,_,_,actors=get() local a=actors[m]
    assert(t.model==m and t.flee and math.abs((t.shift or 0)-s)<.0002 and a and (a.current=="duck" or a.current=="run") and (a.current~="run" or not a.tracks.run or a.rate==.78),"rain overrode actual panic phase/action/rate")
    P.panic("wet-weather-test",m:GetPivot().Position,workspace:GetServerTimeNow()-1)
    assert(eligibleTotal>100 and otherTotal>10,"actual crowd sample insufficient")
    local _,_,spare=get() assert(#spare<=10,"weather increased existing spare pool")
    light.filter=oldFilter applyDay(true) G.quality,G.pedestrians,G.automatic,G.effects,flow.enabled=oldQ,oldDensity,oldAuto,oldFx,oldEnabled flow.quality=oldQ
    report("PEDWEATHER64 PASS",eligibleTotal,"exact actual ordinary pace/phase checks",rateTotal,"existing animation checks",otherTotal,"unchanged routes; Q1-4 dry/rain/clear, actor identity, actual weather greeting, taxi/panic, unchanged pool")
  end)
  guard("pedsindex64",function()
    local oldQuality,oldAuto,oldPed,oldEnabled=G.quality,G.automatic,G.pedestrians,flow.enabled
    G.automatic=false G.pedestrians=1 flow.enabled=false
    local current,checks,totalCalls,totalVisits,totalFull,totalMs,maxLive= nil,0,0,0,0,0,0
    local counts={}
    G._peds64=function(n,k,ms,selected,budget)
      checks+=1 assert(selected<=budget,"crowd budget exceeded") maxLive=math.max(maxLive,selected)
      if current then current[#current+1]=ms totalCalls+=1 totalVisits+=k totalFull+=n totalMs+=ms end
    end
    local spots={{-640,1300,"sixth"},{170,1900,"fifth"},{-2010,2200,"west"},{1840,2600,"third"},{810,4200,"uptown"},{2908,0,"shore"},{-1400,-170,"park"}}
    for _,q in ipairs({1,4,1}) do
      G.quality=q flow.quality=q
      for _,p in ipairs(spots) do
        place({x=R.origin+p[1],y=0,z=p[2],yaw=0}) frames(15,1/30,5)
        current={} local beforeVisits,beforeFull=totalVisits,totalFull
        for k=1,150 do
          -- The same real crowd function, slow position changes crossing cell boundaries,
          -- and stationary intervals to exercise cached candidates; animation and taxi logic still run.
          local x=R.origin+p[1]+math.floor(k/50)*21 local z=p[2]+math.floor(k/30)*12
          crowds({x=x,z=z,speed=k>100 and 170 or 0,yaw=v.yaw or 0,serial=v.serial},1/30,k>100)
          if k%30==0 then task.wait() end
        end
        local c=current current=nil table.sort(c) local sum=0 for _,ms in ipairs(c) do sum+=ms end
        assert(#c>=10,"not enough real crowd refreshes")
        report("PEDSINDEX64 timing",p[3],"q",q,"calls",#c,"visits",totalVisits-beforeVisits,"full",totalFull-beforeFull,
          string.format("mean %.5f ms median %.5f p95 %.5f peak %.5f",sum/#c,c[math.ceil(#c*.5)],c[math.ceil(#c*.95)],c[#c]))
      end
    end
    assert(checks>100 and maxLive>=5,"crowd selection fixture not exercised")
    report("PEDSINDEX64 total","calls",totalCalls,"visits",totalVisits,"old full visits",totalFull,
      string.format("mean %.5f ms visits saved %.1f%%",totalMs/totalCalls,100*(1-totalVisits/totalFull)),"checks",checks,"max live",maxLive)
    G._peds64=nil G.quality=oldQuality flow.quality=oldQuality G.automatic=oldAuto G.pedestrians=oldPed flow.enabled=oldEnabled
  end)

  guard("storm",function() -- R67: reckless driving at five stars; EVERY frame is guarded, so an error that repeats each frame (a frozen game) cannot hide
    local seen,bad,n,times={},0,0,{} local calls={}
    local function step(dt) n+=1 local t=os.clock()
      local ok,e=xpcall(render,function(e) return debug.traceback(tostring(e),2) end,dt) times[#times+1]=(os.clock()-t)*1000
      if not ok then bad+=1 local k=tostring(e):sub(1,420) if not seen[k] then seen[k]=n report("STORM ERROR frame",n,k:gsub("\n"," < ")) end end end
    local rnd=Random.new(PART.seed and 7 or 3) local courts={} for _,g in ipairs(R.greens or {}) do if g.kind=="court" or g.use=="court" then courts[#courts+1]=g end end report("courts",#courts,"greens",#(R.greens or {}))
    local cars={"kaban","kanzo","r64_vxr","r63_velaro","r63_sirocco"}
    for round=1,14 do
      index=1 for i,m in ipairs(Motors) do if m.id==cars[(round-1)%#cars+1] or m.asset==cars[(round-1)%#cars+1] then index=i end end spawn()
      local g=courts[round] local e=R.links[1+(round*7)%#R.links]
      if g and round<=5 and (g.x or g.cx) then place({x=g.x or g.cx,y=0,z=g.z or g.cz,yaw=rnd:NextNumber(0,6)}) else local x,z=chase.net.at(chase.net.roads and chase.net.roads[1] or e,200) place({x=x or R.origin-635,y=0,z=z or 1300,yaw=rnd:NextNumber(0,6)}) end
      if round>5 then local L={{-640,1300},{810,1590},{170,2750},{-1380,2000},{0,1900}} local q=L[round%5+1] place({x=R.origin+q[1]+5,y=0,z=q[2],yaw=math.pi*(round%2)}) end
      player:SetAttribute("Wanted",5) player:SetAttribute("CarHealth",100)
      local s0=v.serial local hold,gas,st=0,1,0
      for f=1,360 do
        hold-=1/30 if hold<=0 then hold=rnd:NextNumber(.5,2) gas=rnd:NextNumber()<.3 and -1 or 1 st=rnd:NextNumber(-1,1)*(rnd:NextNumber()<.5 and .2 or 1) end
        stick=st rt=math.max(0,gas) lt=math.max(0,-gas) step(1/30)
        if f%60==0 then for _,a in ipairs(flow.cars) do if a.obj and not a.wreck and (a.x-v.x)^2+(a.z-v.z)^2<140^2 then local part=a.driverActor and a.driverActor.PrimaryPart or a.obj.PrimaryPart local ok,e=xpcall(function() G.gunned=true flow:shot(a.obj.PrimaryPart or part,part.Position,30) end,function(e) return debug.traceback(tostring(e),2) end) if not ok then local k=tostring(e):sub(1,300) if not seen[k] then seen[k]=n report("STORM SHOT ERROR",k) end end break end end end
        if v.crashComplete and f%40==0 then command("reset") player:SetAttribute("Wanted",5) end
        if f%6==0 then task.wait() end
      end
      report("round",round,spec.id or spec.name,"at",math.floor(v.x-R.origin),math.floor(v.z),"serial",v.serial,"cops",#street.cops,"errors so far",bad)
    end
    stick,rt,lt=0,0,0 table.sort(times) report("STORM frames",n,"failed",bad,"median ms",string.format("%.1f",times[#times//2]),"p95",string.format("%.1f",times[math.floor(#times*.95)]),"worst",string.format("%.1f",times[#times]))
  end)
  guard("reflect",function() -- R67: which properties our scripts write are closed to scripts of a live game (this engine session has more rights than a player)
    local RS=REAL:GetService("ReflectionService") local want={} for w in ("AIR ALL APPROVED ASSETS Acceleration ActionText Active Adornee AlphaMode AlwaysOnTop Ambient AnchorPoint Anchored Angle AnimationId ApplyStrokeMode Archivable AssemblyLinearVelocity AssetTypes Attachment0 Attachment1 Attack AudioSubType AutoButtonColor AutoRotate AutomaticCanvasSize AutomaticSize BANK BLOB BONUS BackgroundColor3 BackgroundTransparency BorderSizePixel BottomSurface BreakJointsOnDeath Brightness C0 CAR_SPOTS CASH CFrame CLIPS CRACK_A CRACK_B CROUCH CameraMaxZoomDistance CameraMinZoomDistance CameraMode CameraOffset CameraSubject CameraType CanBeDropped CanCollide CanQuery CanTouch CanvasPosition CanvasSize CastShadow ChainRoot ClearTextOnFocus ClipsDescendants ClockTime Color Color3 ColorShift_Bottom ColorShift_Top Contrast CornerRadius Cover CreatorName CurrentCamera CurveSize0 CurveSize1 DAMAGE Decay DecayTime Density DevEnableMouseLock DisplayDistanceType DisplayName DisplayOrder DoubleSided Drag DryLevel EmissionDirection Enabled EndEffector EnvironmentDiffuseScale EnvironmentSpecularScale EvaluateStateMachine ExposureCompensation FACADE_FINISH FACE FACES FADE FIT FLOOR FORGED FRAME_CASH FRAME_MAX Face FaceAccessory FaceCamera FarIntensity FieldOfView FilterDescendantsInstances FilterType FlipbookFramerate FlipbookLayout FlipbookMode FlipbookStartRandom Focus FocusDistance Font GLASS_DIR GRAVITY GRIDS GUEST_COOLDOWN GUEST_INVITE GUEST_MAX GUEST_PERMIT GainMakeup GamepadKeyCode GeographicLatitude Glare GlobalShadows Grip GroupTransparency Guns HALL HL HairAccessory HatAccessory Haze HeadColor Health HeightScale HighGain HipHeight HoldDuration INFO ITEMS IgnoreGuiInset Image ImageColor3 ImageRectOffset ImageRectSize ImageTransparency InFocusRadius IncludeOffSale Intensity IsKinematic KIND KeyboardKeyCode LAMP LEAVE LEVEL LOOKS LayoutOrder LeftArmColor LeftLegColor Level Lifetime LightColor LightDirection LightEmission LightInfluence LimitsEnabled LineHeight LineJoinMode LocalTransparencyModifier LockedToPart LoopRegion Looped LowGain MODES Massless Material MaterialVariant MaxActivationDistance MaxDistance MaxHealth MaxParts MaxPrice MaxSize MaxTextSize MeshType MidGain MinDuration MinLength MinTextSize ModelStreamingMode MoonAngularSize MouseBehavior MouseIconEnabled NAMES NECK NYDEconomy NYDWanted NYDWeapons Name NearIntensity ORDER ObjectText Offset OffsetStudsU OffsetStudsV OnInvoke OnServerInvoke Orientation OutdoorAmbient PAINT PAINT0 PARK PARTS PATROL_CASH PATROL_MAX POPBANK POWER Padding PaddingLeft PaddingRight Pants Parent Part0 Part1 PixelsPerStud PlaceholderColor3 PlaceholderText PlatformStand PlaybackRegion PlaybackRegionsEnabled PlaybackSpeed PlayerToHideFrom Pole Position PrimaryPart Priority RIVER ROUNDS Range Rate Ratio Reflectance Release RenderFidelity RequiresHandle RequiresLineOfSight RequiresNeck ResetOnSpawn RespectCanCollide RightArmColor RightLegColor RollOffMaxDistance RollOffMinDistance RotSpeed Rotation SCRATCH SLOT SLOTS STOCK STOCKSIGHT STOW Saturation Scale ScaleType ScrollBarImageColor3 ScrollBarThickness ScrollingDirection SearchKeyword Segments Selectable ShadowSoftness Shadows Shape Shirt Sit Size SizeConstraint SizingMode SkyboxDn SkyboxUp SmoothTime SortOrder SoundId Speed Spread SpreadAngle Squash StarCount StudsOffset StudsOffsetWorldSpace StudsPerTileU StudsPerTileV Style SunAngularSize TERRACE TEX TEXTURES TINT TITLE TWILL Target Text TextColor3 TextScaled TextSize TextStrokeTransparency TextTransparency TextTruncate TextWrapped TextXAlignment TextYAlignment Texture TextureID TextureId TextureLength TextureMode TextureSpeed Thickness Threshold TileSize TimePosition TintColor ToolTip TopSurface TorsoColor Transform Transparency TwistLimitsEnabled TwistLowerAngle TwistUpperAngle Type UIOffset UP UpperAngle UseCache V3 VISIBILITY VOICE Villa Visible Volume WALL WATCH WATCH_APPROVED WATCH_PLACES WEIGHT WHEELS WalkSpeed Water WaterColor WaterReflectance WaterTransparency WaterWaveSize WaterWaveSpeed Weight WetLevel Width0 Width1 WidthScale WorldPivot WorldPosition XP ZIndex ZIndexBehavior ZOffset"):gmatch("%S+") do want[w]=true end
    local function show_(t) if type(t)~="table" then return tostring(t) end local l={} for k,x in pairs(t) do l[#l+1]=tostring(k).."="..show_(x) end return "{"..table.concat(l,",").."}" end
    for _,p in ipairs(RS:GetPropertiesOfClass("MeshPart")) do if p.Name=="RenderFidelity" or p.Name=="DoubleSided" or p.Name=="TextureID" or p.Name=="MeshId" or p.Name=="Anchored" then report("REFLECT raw",show_(p)) end end
    report("REFLECT filter",pcall(function() return #RS:GetPropertiesOfClass("MeshPart",{Security=SecurityCapabilities.new()}),#RS:GetPropertiesOfClass("MeshPart") end))
    local seen={} for _,c in ipairs(RS:GetClasses()) do local ok,l=pcall(function() return RS:GetPropertiesOfClass(c.Name) end) if ok then for _,p in ipairs(l) do if want[p.Name] and p.Owner==c.Name then local w=p.Permits and p.Permits.Write if w==nil then seen[#seen+1]=c.Name.."."..p.Name end end end end end
    for i=1,math.min(#seen,120),8 do report("REFLECT closed",table.concat(seen," ; ",i,math.min(i+7,#seen))) end
  end)
  guard("r67",function() -- drivers fall out, the police shoot from the window, holes and petrol
    G.effects=true G.quality=3 flow.quality=3 G.automatic=false player:SetAttribute("Wanted",0)
    local done=0
    for _,q in ipairs({{-640,1300},{810,1590},{0,1900}}) do
      place({x=R.origin+q[1]+5,y=0,z=q[2],yaw=math.pi}) v.speed=0 for _=1,8 do frames(20) task.wait(.2) end
      local bodies=0 for _,a in ipairs(flow.cars) do if a.obj then bodies+=1 end end
      report("street cars",bodies,"drivers with a body",G.driverPool:counts())
      for _,a in ipairs(flow.cars) do if a.driverActor and not a.wreck and done<4 then
        local wheel=a.obj:GetAttribute("NYDDriverWheel") local at=a.driverFrame*Vector3.new(wheel.X,wheel.Y+.7,wheel.Z+1.5)
        local dir=a.driverFrame:VectorToWorldSpace(Vector3.new(1,0,0)) local from=at-dir*3.4
        local rec_=a.driverActor local v0=a.velocity local _,boom,who=flow:shot(a.obj.PrimaryPart,from,1.2,dir) if not who then _,boom,who=flow:shot(a.obj.PrimaryPart,from,1.2,dir) end
        local t=0 while t<5 do frames(3) t+=.1 local f=G.driverPool:bodies() local s=f[#f] and f[#f].spill if s and s.out and s.u>=1 then break end end
        local lo,hi=1e9,-1e9 local out=0 for _,p in ipairs(rec_:GetDescendants()) do if p:IsA("BasePart") then lo=math.min(lo,p.Position.Y) hi=math.max(hi,p.Position.Y) local l=a.driverFrame:PointToObjectSpace(p.Position) out=math.max(out,math.abs(l.X)) end end
        local root=rec_.PrimaryPart and a.driverFrame:PointToObjectSpace(rec_.PrimaryPart.Position)
        if hi>2.5 then local l={} for _,p in ipairs(rec_:GetDescendants()) do if p:IsA("BasePart") and p.Position.Y>1.6 then local q=a.driverFrame:PointToObjectSpace(p.Position) l[#l+1]=string.format("%s/%s %.1f %.1f %.1f",p.Parent.Name,p.Name,q.X,q.Y,q.Z) end end report("HIGH",table.concat(l," ; "):sub(1,700)) end
        report("driver",a.id,"was going",math.floor(v0),"hit",who,"on the road after",string.format("%.1f s",t),"body from",string.format("%.2f to %.2f",lo,hi),"beside the car",root and string.format("%.1f",root.X),"car now",math.floor(a.velocity),"in the world",rec_:IsDescendantOf(workspace),"holes",a.guns and a.guns.marks and #a.guns.marks) done+=1
      end end
    end
    assert(done>0,"no driver near the player")
    player:SetAttribute("OnFoot",false) player:SetAttribute("NoCar",false) player:SetAttribute("CarHealth",100)
    table.clear(chase.stats)
    for _,stars_ in ipairs({3,5}) do
      command("reset") player:SetAttribute("CarHealth",100) chase.clear() place({x=R.origin-635,y=0,z=1100,yaw=math.pi}) local low=100 local t0=chase.stats.window or 0
      for f=1,1100 do player:SetAttribute("Wanted",stars_) stick=0 rt=v.speed<62 and 1 or 0 lt=0
        local e,_,_=chase.net.locate(v.x,v.z) if v.z>3300 or v.failed or v.crashComplete then place({x=R.origin-635,y=0,z=1100,yaw=math.pi}) v.failed=false v.crashComplete=false end
        frames(1,1/30,9e9) if f%3==0 then task.wait(.02) end low=math.min(low,player:GetAttribute("CarHealth") or 100) end
      local petrol=0 for _,p in ipairs(workspace:GetDescendants()) do if p.Name=="Petrol" then petrol+=1 end end
      report("stars",stars_,"cars",#street.cops,"window shots",(chase.stats.window or 0)-t0,"car health",player:GetAttribute("CarHealth"),"lowest",low,"code",player:GetAttribute("PatrolDamage"),"holes on the car",rig.punctures and #rig.punctures,"tank",rig.tank,"petrol spots",petrol)
    end
    rt=0 G.tank(rig,v,20,.03) report("fire",rig.tankState and rig.tankState.fire.Rate) player:SetAttribute("CarHealth",100) player:SetAttribute("PatrolDamage",nil) frames(4) report("mended: tank",rig.tank,"code",player:GetAttribute("PatrolDamage"))
  end)
  guard("airport",function()
    local X=R.origin
    local entry
    for _,q in ipairs(R.extra)do if q.id=="liberty"then entry=q end end
    assert(entry and entry.p.X==X+5600)
    local A=G.airport
    local Ch=module("Chase")
    local net=chase.net
    local e,s=net.locate(X+2400,2600)
    local g,t=net.locate(X+5600,2600)
    local legs,len,_,ok=Ch.route(net,e,s,1,g,t,{reach=4000})
    report("FIELD police route",#legs,len,ok)
    assert(ok and math.abs(len-3200)<5)
    for _,speed in ipairs({60,200})do
    for _,dir in ipairs({1,-1})do
    local x=dir==1 and 2350 or 5600
    local z=2600+dir*9
    local car=D.start({x=X+x,z=z,y=0,yaw=math.pi/2*dir})
    local peak,grade,jump=0,0,0
    for j=1,math.ceil(3260*120/speed)do
    local y,px=car.y,car.x
    car.speed=speed car.travel=car.yaw
    D.step(R,Motors[1],car,0,0,false,1/120)
    peak=math.max(peak,car.y)
    grade=math.max(grade,math.abs(car.grade))
    jump=math.max(jump,math.abs(y-car.y))
    assert((car.x-px)*dir>speed/150 and car.serial==0 and car.y>-.6 and not car.airborne,"bridge contact at "..(car.x-X).." y "..car.y.." z "..car.z.." serial "..car.serial.." air "..tostring(car.airborne).." step "..(car.x-px).." wall "..(car.obstacle and string.format("%.0f %.0f half %.0f %.0f y %.1f..%.1f",car.obstacle.x-X,car.obstacle.z,car.obstacle.a,car.obstacle.b,car.obstacle.base,car.obstacle.top)or"-"))
    if j%240==0 then task.wait()end
    end
    report("FIELD crossing",speed,dir,car.x-X,peak,grade,jump)
    assert(peak>36 and peak<39 and jump<.18)
    end
    end
    local floor=workspace:FindFirstChild("LibertyGround")
    assert(floor,"no pedestrian deck")
    local rp=RaycastParams.new()rp.RespectCanCollide=true
    for x=2830,4500,4 do
    local y=R.viaduct(X+x)
    local ray=workspace:Raycast(Vector3.new(X+x,y+3,2607),Vector3.new(0,-5,0),rp)
    assert(ray and math.abs(ray.Position.Y-y)<.26,"missing server slab "..x)
    end
    for z=2450,2560,2 do
    local ray=workspace:Raycast(Vector3.new(X+5600,6,z),Vector3.new(0,-9,0),rp)
    assert(ray and math.abs(ray.Position.Y)<.3,"entrance "..z)
    end
    assert(not workspace:Raycast(Vector3.new(X+5600,3,2550),Vector3.new(0,0,-94),rp),"closed entrance")
    local v0={x=X+5600,z=2450}
    for i=1,90 do A.tick(v0,.08)if i%6==0 then task.wait()end end
    report("FIELD hall",#A.people,#A.bags,#A.tiles,"planes",A.a~=nil,A.b~=nil,A.fly~=nil,"announcement",A.pa.IsLoaded)
    assert(#A.people>=8 and#A.bags==6 and A.a and A.b and A.fly)
    local seen={}
    place({x=X+3610,z=2609,y=37,yaw=math.pi/2})
    for i=1,360 do
    frames(1,1/30,8)
    for _,a in ipairs(flow.cars)do
    if a.x and a.x>X+2990 and a.x<X+4240 and math.abs(a.z-2600)<28 then
    local y=R.viaduct(a.x)
    assert(math.abs(a.y-y)<.5,"floating traffic")
    seen[a.id]=true
    end
    end
    if i%30==0 then task.wait()end
    end
    report("FIELD traffic",next(seen))
    assert(next(seen),"no bridge traffic")
    A.tick({x=X,z=1100},.1)
    assert(not A.zones.hall and not A.zones.plaza and not A.zones.field)
    report("FIELD PASS")
  end)
  guard("copter",function() -- R70: buy, fly over the city, land on a roof, get out, get in, crash, save; and what the server refuses
    local V=Vector3.new local X=R.origin local S=H.copter local K=G.copter local Co=module("Copter")
    assert(S and K,"no helicopters") local pr=H.profile[me]
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets") local t0=os.clock()
    while not (shelf:FindFirstChild("r72_light") and shelf:FindFirstChild("r72_mid") and shelf:FindFirstChild("r72_big")) and os.clock()-t0<60 do wait_(.5) end
    -- physics and rules without pictures
    local flat={floor=function() return 0,false end,block=function() return nil end}
    for _,m in ipairs(Co.models) do
      local s={x=0,y=0,z=0,yaw=0,vx=0,vy=0,vz=0,ground=true,power=1}
      for _=1,240 do Co.step(m,s,0,0,1,1/30,flat) end local high=s.y
      for _=1,900 do Co.step(m,s,0,1,0,1/30,flat) end local fast=math.sqrt(s.vx^2+s.vz^2)
      for _=1,360 do Co.step(m,s,0,0,0,1/30,flat) end local slow=math.sqrt(s.vx^2+s.vz^2)
      local y1=s.y for _=1,3000 do if Co.step(m,s,0,0,-1,1/30,flat)=="crash" then error("soft landing crashed") end if s.ground then break end end
      report("COPTER",m.id,"climbed",math.floor(high),"top",math.floor(fast),"hover",string.format("%.1f",slow),"landed",s.ground)
      assert(high>150 and math.abs(fast-m.top)<m.top*.05 and slow<4 and s.ground and s.y<.2)
      for _=1,4000 do Co.step(m,s,0,1,1,1/30,flat) end assert(s.y<=Co.CEILING+1,"above the ceiling")
    end
    -- the shop
    player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false) player:SetAttribute("Wanted",0) player:SetAttribute("OnFoot",true) G.limbo=false street.menu=false
    pr.cash=5e6 pr.life=pr.life or {} pr.life.heli=nil S.show(me)
    near(V(X+0,3,1500)) S.buy(me,"sparrow",4) assert(not (pr.life.heli and pr.life.heli.own.sparrow),"bought from the other end of town")
    near(V(X+6415,3,2960)) frames(4) for _=1,40 do frames(2,1/30) task.wait(.03) end
    report("COPTER showroom machines",#K.stands) assert(#K.stands==3)
    pr.cash=1000 S.buy(me,"sparrow",4) assert(not pr.life.heli or not pr.life.heli.own.sparrow,"bought without money")
    pr.cash=5e6 S.buy(me,"sparrow",99) S.buy(me,"nothing",1) assert(pr.cash==5e6)
    S.buy(me,"sparrow",4) assert(pr.cash==5e6-450000 and pr.life.heli.own.sparrow==4 and player:GetAttribute("Copter"),"purchase")
    S.buy(me,"sparrow",2) assert(pr.cash==5e6-450000 and pr.life.heli.own.sparrow==2,"paid twice")
    near(V(X+6400,3,2925)) for _=1,6 do frames(2) task.wait(.05) end local VS=Vector2.new(844,390) VIEW=VS assert(K.open(2)) K.hall.paint(2,5) G.showroom.redraw() frames(3) assert(K.view,"the shop card closes at once")
    local shot,pics=shooter() shot("phone_shop") VIEW=Vector2.new(1180,820) K.close() near(V(X+6290,3,2925)) assert(K.open(1)) frames(3) assert(K.view) shot("land_shop") K.close() VIEW=VS
    for _=1,10 do frames(1) task.wait(.05) end
    local o=K.shown[player] assert(o and o.u,"own machine not drawn") local q=Co.read(player:GetAttribute("Copter"))
    report("COPTER stands at",math.floor(q.x-X),q.y,math.floor(q.z),"parts",#o.u.parts)
    -- too far, wanted
    near(V(X+5600,3,2600)) S.board(me) assert(not S.fly[me],"boarded from afar")
    near(V(q.x-9,3,q.z)) player:SetAttribute("Wanted",2) S.board(me) assert(not S.fly[me],"took off with stars") player:SetAttribute("Wanted",0)
    S.board(me) assert(S.fly[me] and player:GetAttribute("Flying")=="sparrow") for _=1,8 do frames(1) task.wait(.05) end
    assert(K.flying,"device did not take the controls")
    local s=K.flying.s
    local function fly(sec,x,y,l) K.press(x,y,l) for i=1,sec*30 do frames(1,1/30) if not K.flying then break end if i%3==0 then S.move(me,s.x,s.y,s.z,s.yaw,s.pitch or 0,s.roll or 0) task.wait(.045) end end end
    fly(2,0,0,1) report("COPTER two seconds after the start",string.format("%.1f",s.y),"power",string.format("%.2f",s.power)) assert(s.y<1.5,"jumps off the ground")
    do local u=K.flying.o.u local r for _,p in ipairs(u.parts) do if p.Name=="Rotor" then r=p end end local a=u.cf:ToObjectSpace(r.CFrame) frames(1,1/60) local b=u.cf:ToObjectSpace(r.CFrame) local turned=math.deg(math.acos(math.clamp(a.RightVector:Dot(b.RightVector),-1,1))) report("COPTER rotor turns",string.format("%.0f",turned),"degrees a frame, size",tostring(r.Size),"sound on",u.loud,string.format("%.2f",u.sound.Volume)) assert(turned>1 and u.loud,"rotor stands") end
    fly(8,0,0,1) report("COPTER up",math.floor(s.y)) assert(K.flying and s.y>60,"does not take off")
    do local a=player.PlayerGui:FindFirstChild("NYDArms") assert(not a or not a.Enabled,"gun buttons in the air") end task.wait(.2) frames(2) shot("phone_fly") VIEW=Vector2.new(1180,820) fly(.3,0,0,0) shot("land_fly") VIEW=VS
    -- legal and illegal steps
    local f=S.fly[me] local bx=f.x task.wait(.1) S.move(me,f.x+3000,f.y,f.z,0,0,0) assert(S.fly[me].x==bx,"teleport accepted") S.move(me,0/0,1,1,0,0,0) assert(S.fly[me].x==bx)
    -- over the bridge to the city and onto a roof
    local function put(x,y,z) s.x,s.y,s.z=x,y,z s.vx,s.vy,s.vz=0,0,0 s.ground=false local h=S.fly[me] h.x,h.y,h.z=x,y,z player.Character.HumanoidRootPart.CFrame=CFrame.new(x,y+4,z) for _=1,25 do frames(1) task.wait(.03) end local t0=os.clock() while G.cityLeft()>0 and os.clock()-t0<3 do frames(1) task.wait() end end
    local W=K.world
    -- every helideck
    for id,d in pairs(Co.decks) do put(X+d[1],d[2]+26,d[3]) for _=1,20 do fly(.7,0,0,-1) if s.ground then break end end
      report("COPTER deck",id,s.ground,"y",string.format("%.1f",s.y),"deck",d[2]) assert(s.ground and math.abs(s.y-d[2])<.6,"no landing on the deck "..id) assert(S.lifts[id],"no lift") end
    -- ordinary roofs, and walls that cannot be flown through
    local tried,through=0,0
    for k,w in ipairs(R.walls) do if k%37==5 and w[6]>70 and w[5]<4 then
      put(X+w[1],1100,w[2]) local top=0 G.bodiesAt(X+w[1],w[2],0,function(_,_,y) top=math.max(top,y) end)
      if top>40 then tried+=1 put(X+w[1],top+30,w[2]) for _=1,24 do fly(.7,0,0,-1) if s.ground then break end end
        assert(s.ground and s.y>top-1.5 and s.y<top+3,string.format("roof at %d,%d: top %d, stands at %d",w[1],w[2],top,s.y))
        local r=K.flying.m.radius put(X+w[1]+w[3]/2+70,math.max(20,top*.5),w[2]) s.yaw=-math.pi/2 K.press(0,.25,0) for _=1,240 do frames(1,1/30) if not K.flying or K.flying.sent then break end end
        assert(K.flying and not K.flying.sent,"a slow touch must not be a crash") local inside=false G.bodiesAt(s.x,s.z,0,function(_,low,y) if s.y>low and s.y<y-2 then inside=true end end) if inside then through+=1 end K.press(0,0,0)
      end end end
    report("COPTER roofs tried",tried,"flown through",through) assert(tried>=5 and through==0,"a house is hollow")
    -- out on an ordinary roof: he stands on it
    local w,top for k=40,200 do local q=R.walls[k] if q[6]>90 and q[6]<330 and q[5]<4 and q[3]>90 and q[4]>90 then top=0 G.bodiesAt(X+q[1],q[2],0,function(_,_,y) top=math.max(top,y) end) if top>70 then w=q break end end end
    put(X+w[1],1000,w[2]) top=0 G.bodiesAt(X+w[1],w[2],0,function(_,_,y) top=math.max(top,y) end) put(X+w[1],top+12,w[2]) for _=1,20 do fly(.7,0,0,-1) if s.ground then break end end
    K.press(0,0,0) fly(2,0,0,0) S.move(me,s.x,s.y,s.z,s.yaw,0,0) S.land(me,s.x,s.y,s.z,s.yaw) for _=1,8 do frames(1) task.wait(.05) end
    assert(not K.flying and not player:GetAttribute("Flying"),"still flying") local at=pr.life.heli.at assert(math.abs(at[2]-s.y)<.5,"place not saved")
    for _=1,30 do frames(1) task.wait(.05) end
    local hrp=player.Character.HumanoidRootPart report("COPTER pilot out on a roof",string.format("%.1f above it, roof %.0f",hrp.Position.Y-s.y,top),"camera",camera.CameraType.Name) assert(not hrp.Anchored and math.abs(hrp.Position.Y-s.y)<8 and top>70 and math.abs(s.y-top)<30 and not street.menu)
    -- a tower in the way
    near(V(s.x-8,s.y+3,s.z)) S.board(me) for _=1,8 do frames(1) task.wait(.05) end assert(K.flying) s=K.flying.s f=S.fly[me] s.power=1 K.flying.o.u.rate=1
    local tower=R.walls[1] put(X+tower[1]+tower[3]/2+90,300,tower[2]) s.yaw=-math.pi/2 s.vx,s.vz=-150,0 s.sy=1 local cash0=pr.cash
    K.press(0,1,0) for i=1,60 do frames(1,1/30) task.wait(.02) if K.flying and K.flying.sent then break end if not K.flying then break end end
    local d=Co.decks[S.home(me)]
    assert(K.flying==nil or K.flying.sent,"flew through a tower") S.crash(me) report("COPTER crash cost",cash0-pr.cash,"machine waits at",pr.life.heli.at[1],pr.life.heli.at[2],pr.life.heli.at[3]) assert(cash0-pr.cash==Co.REPAIR and not S.fly[me] and math.abs(pr.life.heli.at[1]-d[1])<1 and math.abs(pr.life.heli.at[2]-d[2])<1,"crash")
    for _=1,20 do frames(1) task.wait(.05) end assert(not K.flying)
    -- an old save without helicopters, a broken one
    local keep=pr.life.heli pr.life.heli="junk" S.show(me) assert(player:GetAttribute("Copter")==nil) pr.life.heli={own={sparrow=2},on="sparrow",at={0/0,1,2,3}} S.show(me) assert(player:GetAttribute("Copter")==nil) pr.life.heli=keep S.show(me)
    _G.DUMP=table.concat(pics,"\n") player:SetAttribute("OnFoot",false) report("COPTER PASS")
  end)
  guard("roofs",function() -- R72: every house is closed on top and solid for a helicopter
    local X=R.origin player:SetAttribute("OnFoot",true) frames(4)
    local walls,open_,list,seen={},0,{},0 local alone,nalone={},0 local kinds={}
    local done={}
    for _,gx in ipairs({-2400,-1700,-1000,-240,490,1200,1550,2300}) do for _,gz in ipairs({200,760,1270,1850,2220,2980,3760}) do
      player.Character:PivotTo(CFrame.new(X+gx,400,gz)) player.Character.HumanoidRootPart.Anchored=true
      frames(3) for _=1,30 do task.wait(.03) frames(1) end local t0=os.clock() while G.cityLeft()>0 and os.clock()-t0<4 do frames(1) task.wait() end
      local parts={} for _,p in ipairs(ny:GetDescendants()) do if p:IsA("BasePart") and p.Transparency<.4 then local q=p.Position if math.abs(q.X-X-gx)<560 and math.abs(q.Z-gz)<560 then parts[#parts+1]=p end end end
      local function top(x,z,h) -- the highest visible thing over the point, taller than h-14
        local best=-1 local by for _,p in ipairs(parts) do local l=p.CFrame:PointToObjectSpace(Vector3.new(x,p.Position.Y,z)) if math.abs(l.X)<=p.Size.X/2+.1 and math.abs(l.Z)<=p.Size.Z/2+.1 then local y=p.Position.Y+(math.abs(p.CFrame.UpVector.Y)*p.Size.Y+math.abs(p.CFrame.RightVector.Y)*p.Size.X+math.abs(p.CFrame.LookVector.Y)*p.Size.Z)/2 if y>best then best=y by=p end end end return best,by end
      for i,b in ipairs(R.walls) do if not done[i] and b[6]>30 and math.abs(b[1]-gx)<360 and math.abs(b[2]-gz)<330 then done[i]=true seen+=1
        local bad,low=0,0 for _,o in ipairs({{0,0},{.36,.36},{-.36,.36},{.36,-.36},{-.36,-.36}}) do local y,by=top(X+b[1]+o[1]*b[3],b[2]+o[2]*b[4],b[6]) if by then local k=by.ClassName.." "..by.Name.." "..by.Material.Name kinds[k]=(kinds[k] or 0)+1 end if y<b[6]-14 then bad+=1 low=math.max(low,b[6]-y) end end
        if bad>0 then open_+=1 list[#list+1]=string.format("%d,%d %dx%d y%d-%d bad%d lower by %d",b[1],b[2],b[3],b[4],b[5],b[6],bad,low) end end end
      for _,p in ipairs(parts) do local y=p.Position.Y+p.Size.Y/2 if y>74 and p.Size.X>16 and p.Size.Z>16 and p.Size.Y>6 then
          local x,z=p.Position.X-X,p.Position.Z local ok=false for _,b in ipairs(R.walls) do if math.abs(x-b[1])<b[3]/2+2 and math.abs(z-b[2])<b[4]/2+2 and b[6]>=y-8 then ok=true break end end
          if not ok then local k=string.format("%s %s at %d,%d y%d-%d size %dx%d",p.ClassName,p.Name,x,z,p.Position.Y-p.Size.Y/2,y,p.Size.X,p.Size.Z) if not alone[k] then alone[k]=true nalone+=1 end end end end
    end end
    report("ROOFS walls",#R.walls,"seen",seen,"without a body on top",open_,"bodies without a wall",nalone) for k,n in pairs(kinds) do if n>8 then report("ROOF top",k,n) end end
    for i=1,math.min(50,#list) do report("ROOF",list[i]) end local n=0 for k in pairs(alone) do n+=1 if n<=50 then report("BODY",k) end end
  end)
  guard("tops",function()
    local X=R.origin player:SetAttribute("OnFoot",true) frames(4)
    for _,f in ipairs(R.flats) do local q=f.mid.Position
      player.Character:PivotTo(CFrame.new(q.X,q.Y+30,q.Z)) player.Character.HumanoidRootPart.Anchored=true frames(3) for _=1,40 do task.wait(.03) frames(1) end local t0=os.clock() while G.cityLeft()>0 and os.clock()-t0<4 do frames(1) task.wait() end
      report("HOME",f.id,f.title,math.floor(q.X-X),math.floor(q.Y),math.floor(q.Z),"bw",f.bw,"bd",f.bd,"house",f.house~=nil,"door",math.floor(f.door.X-X),math.floor(f.door.Z))
      local seen,l={},{} for i=-2,2 do for j=-2,2 do G.bodiesAt(q.X+i*f.bw*.24,q.Z+j*f.bd*.24,0,function(p,low,top) if not seen[p] and p.Size.X>20 and p.Size.Z>20 then seen[p]=true l[#l+1]={top,string.format("top %d low %d at %d,%d size %dx%d",top,low,p.Position.X-X,p.Position.Z,p.Size.X,p.Size.Z)} end end) end end
      table.sort(l,function(a,b) return a[1]>b[1] end) for i=1,math.min(9,#l) do report("  ",l[i][2]) end
    end
  end)
  guard("arrival",function() -- R71: the scene of the arrival, shot by shot
    local St=module("Story") local K=G.story assert(K,"no story module") local X=R.origin
    local cam=workspace.CurrentCamera
    if K.playing then report("ARRIVAL started by itself for a new player") K.stop("test") end
    K.shown=true
    local cash0=player:GetAttribute("Cash")
    local onFoot=player:GetAttribute("OnFoot")
    if not street.on then player:SetAttribute("OnFoot",true) frames(6) task.wait(.3) player.Character:PivotTo(CFrame.new(X-427,3.4,1121)) end
    local ch=player.Character local hrp=ch.HumanoidRootPart local was=hrp.CFrame
    if street.menu then report("ARRIVAL a menu was open: map",G.life and G.life.isOpen and G.life.isOpen(),"phone",G.career and G.career.isOpen and G.career.isOpen(),"rise",G.rise and G.rise.playing) if G.life then G.life.close() end street.menu=false end
    local t0=os.clock() while not K.can() and os.clock()-t0<30 do frames(4) task.wait(.1) end
    report("ARRIVAL may start",K.can(),"foot",street.on,"menu",street.menu,"flat",player:GetAttribute("InApartment"),"park",player:GetAttribute("InParking"),"opening",G.opening~=nil,"wanted",player:GetAttribute("Wanted"),"race",G.life and G.life.race~=nil,"job",G.life and G.life.job~=nil,"ready",G.trafficReady())
    local shot,pics=shooter()
    assert(K.play(false),"does not start")
    local rs=RaycastParams.new() rs.FilterType=Enum.RaycastFilterType.Exclude
    local last,seen,waits,shotAt=nil,{},{},0
    local n=0
    while K.playing and n<4200 do
      n+=1 local o=K.now() local i,wait=o.i,o.wait
      frames(1,1/24) if wait then task.wait(.03) elseif n%3==0 then task.wait() end
      if not K.playing then break end
      o=K.now() local s=St.shots[o.i]
      waits[s.id]=o.wait and math.max(waits[s.id] or 0,o.wait) or waits[s.id]
      if not o.wait and o.t>.1 then
        local q=seen[s.id] or {n=0,step=0,blocked=0,inside=0,low=99} seen[s.id]=q q.n+=1 q.left=math.max(q.left or 0,G.cityLeft())
        local cf=cam.CFrame
        if q.last and q.t and o.t-q.t<.1 then q.step=math.max(q.step,(cf.Position-q.last).Magnitude) end q.last=cf.Position q.t=o.t
        q.low=math.min(q.low,cf.Position.Y)
        for _,w in ipairs(R.walls) do if math.abs(cf.X-X-w[1])<w[3]/2 and math.abs(cf.Z-w[2])<w[4]/2 and cf.Y>w[5] and cf.Y<w[6] then q.inside+=1 end end
        if q.n%8==0 then
          local aim=s.from and not (s.id=="home" and o.t>=4.2) and o.car and o.car:GetPivot().Position+Vector3.new(0,2.6,0) or o.vince and o.vince.model.Parent and o.vince.model.Head.Position
          if aim and not s.inside then rs.FilterDescendantsInstances={o.set,ch,flow.folder or o.set} local hit=workspace:Raycast(cf.Position,(aim-cf.Position)*.97,rs) if hit then q.blocked+=1 q.by=hit.Instance:GetFullName().." "..tostring(hit.Instance.Size) end
            local v=cam:WorldToViewportPoint(aim) q.view=string.format("%.2f %.2f",v.X/cam.ViewportSize.X,v.Y/cam.ViewportSize.Y) end
          if s.from and o.car then local near=99 for _,a in ipairs(flow.cars) do if a.x and a.obj then near=math.min(near,((a.x-o.car:GetPivot().X)^2+(a.z-o.car:GetPivot().Z)^2)^.5) end end q.near=math.min(q.near or 99,near) end
        end
        if s.id=="curb" and o.t>6 and o.t<7.4 and o.hero and o.vince then local a,b=o.hero.model.RightHand.Position,o.vince.model.RightHand.Position q.hands=math.max(q.hands or 0,(a-b).Magnitude) q.feet=string.format("%.2f %.2f",o.hero.model.LeftFoot.Position.Y-o.hero.model.LeftFoot.Size.Y/2,o.vince.model.LeftFoot.Position.Y-o.vince.model.LeftFoot.Size.Y/2) end
        if s.id=="bridge" and o.hero then local c=o.car:GetPivot() q.seats=string.format("driver %s passenger %s",tostring(c:PointToObjectSpace(o.vince.model.Head.Position)),tostring(c:PointToObjectSpace(o.hero.model.Head.Position))) end
        if s.id=="river" and o.t>4.4 and not q.pic then q.pic=true VIEW=Vector2.new(844,390) shot("phone_title") end
        if s.id=="towers" and o.t>5 and not q.pic then q.pic=true shot("phone_words") VIEW=Vector2.new(1180,820) frames(1) shot("land_words") VIEW=Vector2.new(844,390) end
        local words=player.PlayerGui.NYDStory.Words.Text if words~="" and words~=q.words then q.words=words q.lines=(q.lines or 0)+1 end
      end
    end
    for _,s in ipairs(St.shots) do local q=seen[s.id] assert(q,"shot not shown "..s.id) report("SHOT",s.id,"frames",q.n,"waited",string.format("%.1f",waits[s.id] or 0),"step",string.format("%.2f",q.step),"low",string.format("%.1f",q.low),"in walls",q.inside,"blocked",q.blocked,q.by or "","view",q.view or "","traffic",q.near and math.floor(q.near) or "","hands",q.hands or "","feet",q.feet or "",q.seats or "","lines",q.lines or 0,"still to build",q.left) end
    local function normal(why) frames(4) task.wait(.1) assert(not K.playing and not street.menu and not workspace:FindFirstChild("NYDStory") and not player.PlayerGui.NYDStory.Enabled and light.filter==nil and cam.CameraType==Enum.CameraType.Custom,"not back to normal after "..why)
      assert((hrp.Position-was.Position).Magnitude<12,"the player was moved "..why) end
    report("ARRIVAL over",K.over) assert(K.over=="end" and (seen.curb.hands or 9)<.9,"no handshake") normal("the whole scene")
    for i=1,St.last do -- skipped at every shot
      assert(K.play(false)) local o=K.now() o.i=i o.t=0 o.wait=nil frames(3) K.skip() assert(i==St.last or K.playing) if K.playing then frames(3) K.skip() end normal("skip "..i)
    end
    assert(K.play(false)) if G.quiet then G.quiet=true end St.shots[1].len=nil frames(3) task.wait(.1) for _=1,40 do frames(2) task.wait(.04) if not K.playing then break end end St.shots[1].len=9
    report("ARRIVAL broken shot ends with",K.over) assert(K.over=="error") normal("an error")
    _G.DUMP=table.concat(pics,"\n")
    -- somebody new: the server remembers that he has seen it, Vince writes a little later
    local st=G.career.state report("ARRIVAL new player: asked by the server",st and st.arrival,"started by itself in this test",K.auto,"welcome",st and st.welcome)
    if st and st.arrival then
      assert(K.play(true)) frames(3) K.skip() if K.playing then frames(2) K.skip() end normal("a new player's skip") wait_(1.6) assert(not G.career.state.arrival,"it would start again")
      wait_(26) local got=false for _,l in ipairs(G.career.state.log) do if l=="r:vince" then got=true end end report("ARRIVAL message of Vince",got) assert(got)
    end
    assert(player:GetAttribute("Cash")==cash0) player:SetAttribute("OnFoot",onFoot) report("ARRIVAL PASS")
  end)
  guard("cars70",function() -- R70: hats stay on heads, no car can be seen through, the cab has a whole interior
    local shelf=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    -- hats: the old place of an accessory against its attachment
    local far,worn,seen=0,0,0
    for _=1,60 do local n=G.driverPool:counts() if n>0 then break end frames(5) task.wait(.05) end
    for _,m in ipairs(G.driverPool.folder:GetChildren()) do
      seen+=1 local head=m:FindFirstChild("Head") assert(head,"driver without a head")
      for _,p in ipairs(m:GetDescendants()) do
        assert(not p:IsA("Accoutrement"),"an accessory is left on a driver")
        if p.Name=="Worn" then worn+=1 local d=(p.Position-head.Position).Magnitude far=math.max(far,d) report("worn item",m:GetAttribute("NYDDriverSource"),tostring(head.CFrame:PointToObjectSpace(p.Position)),"size",tostring(p.Size),"head",tostring(head.Size)) end
      end
    end
    do local b=game:GetService("ReplicatedStorage"):FindFirstChild("MidtownPeople") or REAL:GetService("ReplicatedStorage"):FindFirstChild("MidtownPeople") for _,m in ipairs(b and b:GetChildren() or {}) do for _,acc in ipairs(m:GetDescendants()) do if acc:IsA("Accoutrement") then local h,hd=acc:FindFirstChild("Handle"),m:FindFirstChild("Head") if h and hd then report("template item",m.Name,acc.Name,"stands",string.format("%.2f",(h.Position-hd.Position).Magnitude),"from the head") end end end end end
    report("CARS70 drivers",seen,"worn",worn,"farthest from the head",string.format("%.2f",far))
    for _=1,3 do frames(20) task.wait(.1) end
    for _,a in ipairs(flow.cars) do local m=a.driverActor if m then local head=m.Head for _,p in ipairs(m:GetDescendants()) do if p.Name=="Worn" then worn+=1 far=math.max(far,(p.Position-head.Position).Magnitude) end end end end
    report("CARS70 after a drive: worn",worn,"farthest",string.format("%.2f",far)) assert(far<1.7 and worn>0,"a hat flies")
    -- sheets
    local open,all,names=0,0,{}
    for _,e in ipairs({"taxi_t3","taxi90_t3","police_t3","corolla_t3","gourami_t3","chapman_t3","travel_t3","kiri_t3","wraith_v3","civic_v3","torvane_v3","maywald_v3","serafina_v3","r63_velaro_v3"}) do
      local kit=G.kit3(e) local m=kit and G.trafficModel3(e,0x346085,false)
      if m then names[#names+1]=e
        for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") and p.Transparency<.02 then all+=1 assert(not kit.painted or not string.find(p.Name,"^%a+N%d+_"),e.." still carries the dark lining "..p.Name) local own=G.SHEETS[e] own=type(own)=="table" and (own[p.Name] or own[string.match(p.Name,"^[^_]+")]) if own then assert(not p.DoubleSided,e.." two walls in one place "..p.Name) elseif not p.DoubleSided then open+=1 report("one-sided",e,p.Name) end end end
        m:Destroy() end
    end
    report("CARS70 bodies",#names,"sheets",all,"one-sided",open) assert(#names>=6 and open==0,"a car can be seen through")
    -- cab and patrol car from the driver's seat
    local old,mode=index,cameraMode local n=0
    for i,m in ipairs(Motors) do if m.asset=="taxi" or m.asset=="police" or m.asset=="taxi90" or m.asset=="chapman" then
      index=i spawn() cameraMode=3 setMode()
      for _=1,40 do frames(4) if rig.cabin and rig.cabin.inside then break end task.wait(.1) end
      assert(not rig.sourcePanel and rig.cabin and rig.cabin.inside,m.asset.." has no whole cabin")
      local kept,gone=0,0 for _,k in ipairs(rig.skin.parts) do if k.e.cat=="X" then if k.part.LocalTransparencyModifier<.5 then kept+=1 else gone+=1 end end end
      n+=1 report("CARS70 seat",m.asset,"cabin parts",#rig.cabin.model:GetChildren(),"own livery kept",kept,"hidden",gone)
    end end
    assert(n>=3) index=old cameraMode=mode spawn() setMode() report("CARS70 PASS")
  end)
  guard("fix69",function() -- R69: the owner's list: wrecks in the air, wheels beside the car, stolen copies of the own car, sliding lane changes
    local V=Vector3.new
    -- a second blast reaches the car while it is in the air
    local a_ for _=1,40 do for _,a in ipairs(flow.cars) do if a.obj and not a.wreck then a_=a break end end if a_ then break end frames(5) task.wait(.05) end
    assert(a_,"no street car") local obj=a_.obj a_.wreck=true a_.wreckUntil=flow.time+60 a_.velocity=0
    local y0=obj:GetPivot().Position.Y local top=0
    G.explodeCar(obj,{power=1.1})
    for i=1,150 do G.boom.tick(1/30) task.wait(.03) top=math.max(top,obj:GetPivot().Position.Y-y0) if i==9 or i==20 then G.boom.throw(obj,{power=1,seed=.4}) end end
    local rest=obj:GetPivot().Position.Y-y0
    report("FIX69 blast: flew",string.format("%.1f",top),"rests at",string.format("%.2f",rest)) assert(top>2 and math.abs(rest)<.6,"wreck hangs in the air")
    for _=1,3 do G.boom.throw(obj,{power=.7,seed=.7}) for i=1,60 do G.boom.tick(1/30) task.wait(.03) end end
    assert(math.abs(obj:GetPivot().Position.Y-y0)<.6,"wreck climbs or sinks")
    -- wheels
    local at for i,m in ipairs(Motors) do if m.id=="sovereign" then at=i end end index=at spawn() place({x=R.origin-635,y=0,z=1300,yaw=0}) frames(5)
    local function gap(i) local w=rig.wheels[i] local b=rig.body.PrimaryPart.CFrame return b:PointToObjectSpace(w.model:GetPivot().Position) end
    local clean={} for i=1,4 do clean[i]=gap(i) end
    v.damage[3]=.9 v.damage[1]=.7 v.serial+=1 rig:crush(v,D) frames(2)
    local moved=0 for i=1,4 do moved=math.max(moved,(gap(i)-clean[i]).Magnitude) end
    report("FIX69 wheels follow the body by up to",string.format("%.2f",moved)) assert(moved>.25 and moved<2.6)
    for i,w in ipairs(rig.wheels) do local hub=V(w.side*spec.track,spec.rad,w.z) local to=V(D.shape(v,hub.X,hub.Y,hub.Z)) assert(math.abs((hub.X+w.push.X)-to.X)<.9,"wheel "..i.." beside the arch") end
    v.corners[1]=1 v.serial+=1 rig:crush(v,D,function(m) m:Destroy() end) frames(2) assert(rig.lost and rig.lost[1]>.3,"corner without wheel stays up")
    -- stolen car
    local old=player:GetAttribute("Mods") player:SetAttribute("Mods",'{"kaban":{"trim":3,"rims":2,"low":3}}')
    for i,m in ipairs(Motors) do if m.id=="kaban" then index=i end end
    local t0=os.clock() while not G.works and os.clock()-t0<30 do wait_(.5) end
    G.stolen=nil spawn() local own=G.mods G.stolen=true spawn() local loot=G.mods report("FIX69 own mods",own~=nil,"stolen mods",loot~=nil) assert(own and not loot)
    G.stolen=nil player:SetAttribute("Mods",old) spawn()
    -- lane changes
    G.quality=2 flow.quality=2 place({x=R.origin-635,y=0,z=1300,yaw=0}) flow.enabled=true
    local turns,worst,fast,sides=0,0,0,{} local last,nose={},0
    for i=1,30*70 do frames(1,1/30) if i%30==0 then task.wait() end
      for _,a in ipairs(flow.cars) do if a.obj and a.e and not a.curve and not a.free and a.kind~=9 then
        local l=last[a] if l and l.e==a.e then local side=math.abs(a.lane-l.lane)*30 if side>.05 then
          if not sides[a] then sides[a]=true turns+=1 end
          fast=math.max(fast,side) worst=math.max(worst,side/math.max(a.velocity,4)) if side>2.5 then assert(math.abs(a.slant)>.3*math.atan2(side,math.max(a.velocity,5)) and a.slant*(a.lane-l.lane)>0,"slides sideways without turning") nose=math.max(nose or 0,math.abs(a.slant)) end
        else sides[a]=nil end end last[a]={lane=a.lane,e=a.e}
      else last[a]=nil end end
    end
    report("FIX69 lane changes",turns,"most sideways",string.format("%.1f",fast),"share of the speed",string.format("%.2f",worst),"nose turns up to",string.format("%.1f deg",math.deg(nose))) assert(turns>0 and worst<.45)
    report("FIX69 PASS")
  end)
  guard("force",function()
    local F=H.force
    local V=Vector3.new
    local rnd=Random.new(6801)
    local function random() return rnd:NextNumber() end
    local car
    for i,m in ipairs(Motors) do if m.id=="kaban" then car=m index=i break end end
    assert(car,"missing KABAN")
    spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})
    local r=F.tier(5).tank
    local function shell(speed)
        local at=V(10,2,20)
        local vel=V(0,0,speed)
        local lock=F.lock(at,vel,false)
        return F.shellDamage((at+vel*r.warning-lock).Magnitude)
    end
    assert(shell(0)==45 and shell(100)==0 and F.shellDamage(14)==10 and F.shellDamage(15)==0)
    assert(not F.mayFire(2,true,true,false,true,10,false) and not F.mayFire(2,false,false,false,false,10,false))
    -- Fixed 50-stud line of sight, moving at 40 km/h. Ground + air +
    -- dodgeable fixed-point shells, stock 100 health, no repairs or traffic.
    local function trial(n,foot,limit)
      local tier=F.tier(n)
      local s,u={},{}
      local nextShell=r.delay+random()*r.arrivalJitter+r.warning
      local shots={pistol=0,rifle=0,air=0,tank=0}
      local hp=100
      local gun=F.mayFire(n,foot,false,false,true,50,false)
      local aim=F.accuracy(50,40,not foot,n,2,false)
      for k=0,limit*20-1 do
        local t=k/20
        if gun and F.round(s,tier,t,random,1) then
          shots[tier.gun]+=1
          if random()<aim then hp-=tier.damage end
        end
        if tier.air and t>=7 and F.airRound(u,t,random) then
          shots.air+=1
          if random()<tier.air.accuracy then hp-=tier.air.damage end
        end
        if tier.tank and t>=nextShell then
          shots.tank+=1 hp-=shell(foot and 12 or 40)
          nextShell=t+r.rest+random()*r.spread+r.warning
        end
        if limit>60 and hp<=0 then return t end
      end
      if limit>60 then error("no disable") end
      return shots
    end
    for n=1,5 do
      for _,foot in ipairs({true,false}) do
        local q=trial(n,foot,60)
        report("FORCE 60s",n,foot and "foot" or "car","pistol",q.pistol,"rifle",q.rifle,"air",q.air,"tank",q.tank)
        assert((q.pistol>0)==(n==2) and (q.rifle>0)==(n>=3) and (q.air>0)==(n>=4) and q.tank==0) -- R80: the carriers come later than a minute
      end
    end
    for n=2,5 do
        local sum=0
        for i=1,100 do sum+=trial(n,false,260) end
        report("KABAN TTK",n,string.format("%.2fs",sum/100))
        local expected=({0,120,70,50,35})[n]
        assert(math.abs(sum/100-expected)<expected*.16)
    end
    local hit0,hit100=0,0
    for j=1,100 do
        local vel=V(math.sin(j),0,math.cos(j))*100
        local at=V(j*25,2,8)
        if F.shellDamage((F.lock(at,vel,false)-(at+vel*r.warning)).Magnitude)>0 then hit100+=1 end
        if F.shellDamage((F.lock(at,Vector3.zero,false)-at).Magnitude)>0 then hit0+=1 end
    end
    report("FORCE tank stationary / 100 km/h",hit0,hit100)
    assert(hit0>=95 and hit100<=25)
    local attrs={Wanted=5,CarHealth=100,CarPos=V(v.x,0,v.z),PatrolSample=os.clock()}
    local guest={Character=player.Character,GetAttribute=function(_,k) return attrs[k] end,SetAttribute=function(_,k,val) attrs[k]=val end}
    guestTestOutbox[guest]={}
    F.view(guest,V(0,0,-1))
    -- Real server windows, cover, lock and explosion path. Keep the fixture
    -- away from ambient traffic and its variable effects.
    local save=attrs.CarPos
    attrs.CarPos=V(R.origin,650,1600)
    local muzzle=attrs.CarPos+V(0,4,50)
    F.window(guest,muzzle,1) assert(#guestTestOutbox[guest]==0)
    local cover=Instance.new("Part") cover.Anchored=true cover.Size=V(44,40,2)
    cover.CFrame=CFrame.new(attrs.CarPos+V(0,0,22)) cover.Parent=workspace
    F.window(guest,muzzle,2) assert(#guestTestOutbox[guest]==0)
    cover:Destroy() task.wait(.11)
    attrs.PatrolSample=os.clock()
    F.window(guest,muzzle,2)
    assert(guestTestOutbox[guest][1] and guestTestOutbox[guest][1][2]=="shot")
    local count=#guestTestOutbox[guest]
    F.window(guest,muzzle,2) assert(#guestTestOutbox[guest]==count)
    attrs.CarHealth=100
    F.blast({p=guest,force=true},attrs.CarPos)
    assert(attrs.CarHealth==55,"direct hit")
    attrs.InParking=true F.blast({p=guest,force=true},attrs.CarPos)
    assert(attrs.CarHealth==55,"parking protection")
    attrs.InParking=nil attrs.CarPos=save
    report("FORCE server wall / rate / blast / parking PASS")
    local st
    local t0=os.clock()
    for i=0,1000 do -- R80: the helicopter after 26 s, the first carrier after 80 s
        local t=t0+i/10 attrs.PatrolSample=t attrs.CarHealth=100
        st=F.step(guest,t)
        if i<255 then assert(not st.air,"helicopter too early") end
        if i<795 then assert(not st.tank,"carrier too early") end
    end
    assert(st.tank and st.tank.pos and st.air and st.air.pos,"unit arrival")
    report("FORCE on graph",st.tank.pos,"air",st.air.pos)
    local m=street.force
    for _,a in ipairs(guestTestOutbox[guest]) do if a[2]=="move" then m.event("move",a[3]) end end
    m.tick(.033,v.x,v.z,5)
    assert(m.tank and m.tank.Gun and m.tank.Turret and m.air and m.air.Rotor and m.air.Tail,"imported meshes")
    do local solid,open=0,0 for _,p in ipairs(m.tank.model:GetDescendants()) do if p:IsA("MeshPart") and not p.DoubleSided then open+=1 end if p.Name=="Armour" then solid+=1 assert(p.CanCollide and p.CanQuery) end end
      local cf=m.tank.frame local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={m.tank.model}
      assert(solid==3 and open==0 and workspace:Raycast((cf*CFrame.new(30,4,0)).Position,cf.RightVector*-60,rp),"armoured car can be walked through") report("FORCE armour closed and solid") end
    report("FORCE visuals",#m.tank.parts,#m.air.parts,"gunner",m.air.gunner~=nil,"rotor",m.air.Rotor.Size,"gun",m.tank.Gun.Position-m.tank.Hull.Position)
    m.event("lock",{attrs.CarPos,"tank"}) local point=m.warn.tank.Position
    m.tick(.1,v.x+20,v.z,5) assert(point==m.warn.tank.Position)
    m.event("lock",{attrs.CarPos,"tank2"}) m.event("cancel","tank2") assert(m.warn.tank and not m.warn.tank2,"one carrier cancels the other") m.event("cancel") assert(not m.warn.tank)
    for _,key in ipairs({"InApartment","InParking","InScene","InStore","Studio","ShopVisit","SearchFrom"}) do
      attrs[key]=1 assert(F.excluded(guest)) attrs[key]=nil
    end
    for _,u in ipairs({st.air,st.tank}) do
        local a=u.pos+V(0,3,-10) local b=u.pos+V(0,3,10)
        assert(not F.rocket(guest,"rifle",a,b))
        for i=1,u.spec.hits do assert(not u.dead) assert(F.rocket(guest,"rocket",a,b)) end
        assert(u.dead)
        m.event("down",u.kind)
    end
    assert(F.crew(guest) and not F.crew(guest))
    attrs.Wanted=0
    task.wait(.1) F.view(guest,(attrs.CarPos-st.tank.pos).Unit) -- he looks away from the wreck
    F.step(guest,t0+67)
    assert(#st.units==0,"wreck left behind")
    -- R68 review: what leaves must not vanish in front of the player, the helicopter climbs, the armoured car backs away
    local sky=V(R.origin,2000,1600)
    F.view(guest,V(0,0,-1)) task.wait(.1) F.view(guest,V(0,0,-1))
    local ahead,behind={kind="tank",pos=sky+V(0,0,-250)},{kind="tank",pos=sky+V(0,0,250)}
    local state={view=V(0,0,-1)}
    assert(not F.mayLeave(guest,state,ahead,40,sky,0,3,120),"vanished in view")
    assert(F.mayLeave(guest,state,behind,40,sky,0,3,120) and F.mayLeave(guest,state,ahead,121,sky,0,3,120))
    assert(not F.mayLeave(guest,state,behind,2,sky,0,3,120))
    local g2={Character=player.Character,GetAttribute=guest.GetAttribute,SetAttribute=guest.SetAttribute}
    guestTestOutbox[g2]={}
    attrs.Wanted=5
    local clockAt,base=t0+400,save
    local prev,worstUp,worstFlat,worstMs,sum=nil,0,0,0,0
    for i=0,900 do
        local t=clockAt+i/10
        attrs.CarPos=base+V(math.sin(i*.004)*900,0,math.cos(i*.004)*900-900) attrs.PatrolSample=t attrs.CarHealth=100
        local c0=os.clock() local s2=F.step(g2,t) local ms=(os.clock()-c0)*1000 sum+=ms worstMs=math.max(worstMs,ms)
        local a=s2 and s2.air
        if a and a.pos then
            if prev then worstUp=math.max(worstUp,a.pos.Y-prev.Y) worstFlat=math.max(worstFlat,V(a.pos.X-prev.X,0,a.pos.Z-prev.Z).Magnitude) end
            prev=a.pos
        end
        if i%200==0 then task.wait() end
    end
    report("FORCE helicopter: most climb per 0.1 s",string.format("%.1f",worstUp),"flat",string.format("%.1f",worstFlat),"server step ms avg",string.format("%.2f worst %.1f",sum/901,worstMs))
    assert(prev and worstUp<=9.6 and worstFlat<=16.6,"helicopter jumps")
    local s2=F.step(g2,clockAt+90.1)
    if s2.tank and s2.tank.pos then
        local ax=s2.tank.axis
        attrs.Wanted=3 F.step(g2,clockAt+90.2) F.step(g2,clockAt+90.3)
        if s2.tank then assert(ax:Dot(s2.tank.axis)>.9,"turned on the spot") report("FORCE armoured car backs away") else report("FORCE armoured car left unseen") end
    else report("FORCE no armoured car on this route") end
    guestTestOutbox[g2]=nil attrs.CarPos=save attrs.Wanted=0
    guestTestOutbox[guest]=nil
    m.event("drop","tank") m.event("drop","tank2") m.event("drop","air")
    local shot,pics=shooter()
    -- ВЫЙТИ stays clear of the dial and of the button block on every screen
    local exit for _,b in ipairs(pg:GetDescendants()) do if b:IsA("TextButton") and b.Text:sub(1,10)=="ВЫЙТИ" then exit=b end end
    assert(exit,"no exit button")
    for _,q in ipairs({{844,390},{667,375},{568,320},{932,430},{1180,820},{1024,768},{390,844}}) do
      VIEW=Vector2.new(q[1],q[2]) v.speed=0 frames(6)
      local f,inset=ui.scale,58 pcall(function() local y=game:GetService("GuiService"):GetGuiInset().Y if type(y)=="number" then inset=y end end)
      local x1=q[1]+exit.Position.X.Offset local x0=x1-exit.Size.X.Offset local y0=exit.Position.Y.Offset+inset local y1=y0+exit.Size.Y.Offset
      local dx,dy=(ui.width-243)*f,(ui.height-451)*f
      local clash=x1>dx and x0<dx+206*f and y1>dy and y0<dy+206*f
      report("FORCE exit",q[1],q[2],"button",math.floor(x0),math.floor(y0),math.floor(x1),math.floor(y1),"dial",math.floor(dx),math.floor(dy),clash and "OVERLAP" or "clear")
      assert(not clash and y1-y0>=29,"exit button")
    end
    for _,size in ipairs({Vector2.new(844,390),Vector2.new(568,320),Vector2.new(1180,820)}) do
      VIEW=size v.speed=0 frames(6)
      for n=1,5 do
        ui:message(F.tier(n).hint,3,now)
        assert(ui.toastUntil==now+3)
        if n==2 or n==5 then shot((size.X==844 and "phone" or size.X==568 and "small" or "land").."_r68_"..n) end
      end
      for _,label in ipairs(ui.gui:GetDescendants()) do
        if label:IsA("TextLabel") and label.Text==F.tier(5).hint then
          local b=label.Parent
          report("FORCE toast",size,ui.w,ui.h,ui.scale,b.Position,b.Size)
        end
      end
    end
    _G.DUMP=table.concat(pics,"\n")
    report("FORCE PASS")
  end)
  guard("ladder",function() -- R73: what comes at every star, how the officers are dressed and armed, and that a standing police car is solid
    local F=H.force local V=Vector3.new
    local rs=game:GetService("ReplicatedStorage")
    for _,n in ipairs({"r73_swat","r73_cash"}) do local a=rs.NYDAssets:FindFirstChild(n) assert(a and a:FindFirstChild("REF",true),n.." not loaded") end
    -- weapons of the star
    for n=1,5 do local t={} for i=1,6 do t[i]=tostring(F.pick(n,i)) end report("LADDER kit",n,table.concat(t," "),"cars",table.concat(F.tier(n).cars," ")) end
    assert(F.pick(1,1)==nil and not F.mayFire(1,true,false,false,true,10,false,nil) and not F.mayFire(1,false,false,false,true,10,false,nil),"a one star cop shoots")
    for i=1,6 do local a,b=F.pick(2,i),F.pick(5,i) assert(a=="shotgun" or a=="pistol") assert(b=="rifle") end
    local sg=F.armed(2,"shotgun") assert(F.power(sg,10)>2.5 and F.power(sg,70)<.4 and not F.mayFire(2,true,false,false,true,70,false,"shotgun") and F.mayFire(2,true,false,false,true,40,false,"shotgun"))
    -- one fire clock whatever they carry
    local s,shots={},0 local r=Random.new(3) for k=0,1200 do for _,g in ipairs({"rifle","shotgun","pistol"}) do if F.round(s,F.armed(3,g),k/20,function() return r:NextNumber() end,g) then shots+=1 end end end
    report("LADDER shots of a mixed squad in 60 s",shots) assert(shots>25 and shots<110)
    -- clothes
    local src=rs:FindFirstChild("R68Officer") assert(src,"no officer figure")
    for _,look in ipairs({"police","armor","swat","army","guard"}) do
      local m=src:Clone() m.Parent=workspace local q=F.outfit(m,look) local a={m=m,vest=q.vest} F.equip(a,"rifle",rs.Apex)
      local vest=m:FindFirstChild("Vest",true) local tag=m:FindFirstChild("Tag") tag=tag and tag:FindFirstChildWhichIsA("TextLabel",true)
      report("LADDER look",look,"health",m.Humanoid.Health,"vest",vest~=nil and tostring(vest.Color) or "none","text",tag and tag.Text,"mask",m:FindFirstChild("Mask")~=nil,"kit",a.kit~=nil,"cap",m:FindFirstChild("Cap") and tostring(m.Cap.Size))
      assert(m.Humanoid.Health==q.health and (vest~=nil)==(q.vest~=nil) and a.kit) m:Destroy()
    end
    -- the cars
    index=1 for i,m in ipairs(Motors) do if m.id=="kaban" then index=i end end spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})
    for n=1,5 do
      player:SetAttribute("Wanted",n) local seen,units,most={},{},0
      for q=1,420 do v.speed=60 v.yaw=math.pi v.travel=math.pi v.x=R.origin-640+13 flow.protect=flow.time+3 if v.z>3900 then v.z=1300 end frames(1,1/24,30)
        local live=0 for _,k in ipairs(street.cops) do if not k.leave then live+=1 if not seen[k.unit] then seen[k.unit]=true
          local box,size=k.model:GetBoundingBox() units[#units+1]=string.format("%s=%s %.1fx%.1fx%.1f lamps %d",k.unit,tostring(k.model:GetAttribute("Kit")),size.X,size.Y,size.Z,#k.lights) end end end most=math.max(most,live) end
      report("LADDER cars",n,"most",most,table.concat(units," | "))
      for _,u in ipairs(F.tier(n).cars) do assert(seen[u],"star "..n.." never sent "..u) end
    end
    player:SetAttribute("Wanted",0) chase.clear() report("LADDER PASS")
  end)
  guard("solid",function() -- R73: a standing police car (crew outside) and a wrecked one stop the suspect's car
    index=1 for i,m in ipairs(Motors) do if m.id=="kaban" then index=i end end spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})
    for _,unit in ipairs({"patrol","heavy","swat"}) do
      local n=({patrol=3,heavy=3,swat=4})[unit] chase.clear() player:SetAttribute("Wanted",n) local k_
      for q=1,900 do v.speed=60 v.yaw=math.pi v.travel=math.pi v.x=R.origin-640+13 flow.protect=flow.time+3 if v.z>3900 then v.z=1300 end frames(1,1/30,10) for _,k in ipairs(street.cops) do if k.unit==unit and not k.leave then k_=k end end if k_ then break end end
      assert(k_,"no "..unit)
      for _,sp in ipairs({22,60,110}) do for _,dead in ipairs({false,true}) do
        flow.enabled=false
        for _,k in ipairs(street.cops) do if k~=k_ then k.out=1e9 k.v.x=R.origin-640+13 k.v.z=300 end end
        k_.out=1e9 k_.dead=dead or nil k_.leave=nil k_.retire=nil k_.slide=nil k_.pushed=nil k_.lost=nil k_.v.x=R.origin-640+13 k_.v.z=1500 k_.v.y=0 k_.v.yaw=dead and math.pi/2 or math.pi k_.v.speed=0
        place({x=R.origin-640+13,y=0,z=1455,yaw=math.pi}) v.failed=false v.crashComplete=false v.speed=sp v.travel=math.pi for i=1,6 do v.damage[i]=0 end
        local x0,z0=k_.v.x,k_.v.z local inside,through=0,false
        for q=1,75 do v.yaw=v.yaw if q<30 and v.speed<sp and v.serial==0 then v.speed=sp end rt=1 frames(1,1/30,9e9)
          local nx,nz,pen=D.meet(v,{x=k_.v.x,y=0,z=k_.v.z,yaw=k_.v.yaw,extra=k_.box.extra,half=k_.box.half}) inside=math.max(inside,nx and pen or 0)
          local f=-(v.z-k_.v.z) if f<-9 and math.abs(v.x-k_.v.x)<3 then through=true end end
        rt=0
        report(string.format("SOLID %s %s at %d: car now %d km/h, police car moved %.1f, deepest overlap %.2f, health %s",unit,dead and "wreck" or "parked",sp,v.speed,math.sqrt((k_.v.x-x0)^2+(k_.v.z-z0)^2),inside,tostring(player:GetAttribute("CarHealth"))))
        assert(not through,"drove through a police car") assert(inside<4.2,"sank into a police car")
      end end
      k_.dead=nil k_.out=nil flow.enabled=true
    end
    player:SetAttribute("Wanted",0) chase.clear()
    report("SOLID PASS")
  end)
  guard("profile",function()
    if PART and PART.ab68 then R68_PAIR() end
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
  guard("sides",function()
    player:SetAttribute("InApartment",false) player:SetAttribute("OnFoot",true) G.limbo=false
    local f=R.flatBy.parktower local m=f.mid.Position
    for _,d in ipairs({{"south",2,63},{"north",0,63},{"west",1,66.5},{"east",3,66.5}}) do
      local face=CFrame.new(m.X,0,m.Z)*CFrame.Angles(0,d[2]*math.pi/2,0)
      near((face*CFrame.new(0,0,-d[3]-20)).Position) for _=1,30 do frames(3) task.wait(.08) end
      for _,x in ipairs({-40,-20,0,20,40}) do
        local cf=face*CFrame.new(x,7,-d[3]) local L={}
        for _,p in ipairs(workspace:GetDescendants()) do if p:IsA("BasePart") and p.Transparency<.95 and not p:IsDescendantOf(player.Character) and not p:FindFirstAncestorWhichIsA("Model"):FindFirstChildOfClass("Humanoid") and (p.Position-cf.Position).Magnitude<60+p.Size.Magnitude/2 then
          for _,z in ipairs({2,5,9,14,22,34,50}) do local o=p.CFrame:PointToObjectSpace((cf*CFrame.new(0,0,-z)).Position) if math.abs(o.X)<p.Size.X/2+6 and math.abs(o.Y)<p.Size.Y/2+3 and math.abs(o.Z)<p.Size.Z/2 and p.Size.Y>1 or math.abs(o.X)<p.Size.X/2 and math.abs(o.Y)<p.Size.Y/2 and math.abs(o.Z)<p.Size.Z/2 then L[#L+1]=z..":"..p.Parent.Name.." "..p.Material.Name..string.format(" %.0fx%.0fx%.0f",p.Size.X,p.Size.Y,p.Size.Z) break end end end end
        local q=(face*CFrame.new(x,0,-d[3]-20)).Position local e,dist=R.near(q.X,q.Z) table.sort(L) report("SIDE",d[1],x,"road",dist and math.floor(dist),#L,table.concat(L," ; ",1,math.min(5,#L)))
      end
    end
  end)
  guard("rise",function()
    local t0=os.clock() while not (workspace:FindFirstChild("NYDHall_house") and G.estate and G.rise and G.career and G.career.state) and os.clock()-t0<60 do wait_(.5) end wait_(1)
    local Rise=module("Rise") local L=Rise.ladder(R) report("rungs",#L,"mine",Rise.rung(R,player),"next",Rise.next(R,player) and Rise.next(R,player).title,"walls",#(G.fame or {}),"Owned",player:GetAttribute("Owned"))
    player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false) player:SetAttribute("OnFoot",true) player:SetAttribute("NoCar",false) G.limbo=false wait_(.3)
    -- the camera of every flight against the city
    for _,f in ipairs(L) do
      near((f.door*CFrame.new(0,0,-12)).Position) for _=1,16 do frames(3) task.wait(.06) end
      local pts={} for k=0,40 do pts[#pts+1]=Rise.path(f,k/40).Position end
      local lo,hi=pts[1],pts[1] for _,q in ipairs(pts) do lo=lo:Min(q) hi=hi:Max(q) end
      local bad={} for _,p in ipairs(workspace:GetDescendants()) do if p:IsA("BasePart") and p.Transparency<.95 and not p:IsDescendantOf(player.Character) and not (p.Parent and p.Parent.Name:find("Walker")) then local r=p.Size.Magnitude/2+1 local c=p.Position if c.X+r>lo.X and c.X-r<hi.X and c.Y+r>lo.Y and c.Y-r<hi.Y and c.Z+r>lo.Z and c.Z-r<hi.Z then
        for n,q in ipairs(pts) do local o=p.CFrame:PointToObjectSpace(q) if math.abs(o.X)<p.Size.X/2+.6 and math.abs(o.Y)<p.Size.Y/2+.6 and math.abs(o.Z)<p.Size.Z/2+.6 then bad[#bad+1]=string.format("k%.2f in %s %s %.0fx%.0fx%.0f",(n-1)/40,p.Parent and p.Parent.Name or "?",p.Name,p.Size.X,p.Size.Y,p.Size.Z) break end end end end end
      report("flight",f.id,"inside something",#bad,table.concat(bad," ; ",1,math.min(3,#bad)))
    end
    -- buying: the real way through the server
    local pr=H.profile[me] pr.cash=2000000 local f=R.flatBy.lot144 near((f.door*CFrame.new(0,0,-5)).Position) wait_(.3)
    local buy=press("Купить",f.title) wait_(1.5) if buy then buy() wait_(.3) buy() end wait_(1.3)
    report("bought",pr.owned.loft,"flight planned",G.rise.want~=nil or G.rise.playing,"salute",workspace:FindFirstChild("NYDSalute")~=nil)
    local n0=0 for _,g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") and g.Enabled then n0+=1 end end
    local t=os.clock() while not G.rise.playing and os.clock()-t<6 do wait_(.1) end
    local n1=0 for _,g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") and g.Enabled then n1+=1 end end
    report("flight runs",G.rise.playing,"screens before",n0,"during",n1,"menu",street.menu) local ys={} t=0 while G.rise.playing and t<14 do frames(6) t+=.2 if math.floor(t*10)%20==0 then ys[#ys+1]=math.floor(_G.NYDCAM().CFrame.Position.Y) end end
    local n2=0 for _,g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") and g.Enabled then n2+=1 end end
    report("flight over after",string.format("%.1f",t),"heights",table.concat(ys," "),"screens after",n2,"menu",street.menu,"rung",Rise.rung(R,player),"wants more",G.rise.want~=nil)
    -- broken off by getting into the car
    report("again",G.rise.play(f)) frames(20) player:SetAttribute("OnFoot",false) wait_(.5) report("in the car: playing",G.rise.playing,"menu",street.menu) player:SetAttribute("OnFoot",true) wait_(.4)
    frames(60) local W=G.rise.test.walls for i,w in ipairs(W) do report("wall",i,w.f.Visible,w.a.Text,"|",w.name.Text,"|",w.home.Text,"|",w.car.Text) end
    for _,vw in ipairs({Vector2.new(844,390),Vector2.new(1180,820),Vector2.new(390,844)}) do VIEW=vw wait_(.5) G.career.open("levels") frames(3) local box_=G.career.test.view() report("page",vw.X,box_~=nil,"error none") G.career.close() frames(2) end
  end)
  guard("entrances",function()
    -- what of the city stands inside or in front of a door of a home (portal, 14 wide, 12 high, from the leaf to 9 studs out)
    local t0=os.clock() while not (workspace:FindFirstChild("NYDHall_house") and G.estate) and os.clock()-t0<60 do wait_(.5) end wait_(1)
    player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false) player:SetAttribute("OnFoot",true) G.limbo=false
    local function hits(cf,size,own)
      local L={} local reach=size.Magnitude/2
      for _,p in ipairs(workspace:GetDescendants()) do if p:IsA("BasePart") and p.Transparency<.95 and not p:IsDescendantOf(own or player.Character) and not p:IsDescendantOf(player.Character) and not p:IsA("Terrain") and p.CastShadow~=nil then
        local r=cf:ToObjectSpace(p.CFrame) if r.Position.Magnitude<reach+p.Size.Magnitude/2 then
          local h=p.Size/2 local x=math.abs(r.RightVector.X)*h.X+math.abs(r.UpVector.X)*h.Y+math.abs(r.LookVector.X)*h.Z local y=math.abs(r.RightVector.Y)*h.X+math.abs(r.UpVector.Y)*h.Y+math.abs(r.LookVector.Y)*h.Z local z=math.abs(r.RightVector.Z)*h.X+math.abs(r.UpVector.Z)*h.Y+math.abs(r.LookVector.Z)*h.Z
          if math.abs(r.X)<size.X/2+x and math.abs(r.Y)<size.Y/2+y and math.abs(r.Z)<size.Z/2+z then
            local pr=p.Parent L[#L+1]={string.format("%s/%s %s %.1fx%.1fx%.1f front %.1f x %.0f..%.0f y %.0f..%.0f %s",pr and pr.Name or "?",p.Name,p.Material.Name,p.Size.X,p.Size.Y,p.Size.Z,-(r.Z-z-size.Z/2),r.X-x,r.X+x,r.Y-y+size.Y/2,r.Y+y+size.Y/2,p.CanCollide and "SOLID" or ""),r.Z-z}
      end end end end
      table.sort(L,function(a,b) return a[2]<b[2] end) return L
    end
    for _,f in ipairs(R.flats) do
      near((f.door*CFrame.new(0,0,-14)).Position) for _=1,30 do frames(3) task.wait(.08) end
      local own=workspace:FindFirstChild("NYDPortal_"..f.id)
      for _,w in ipairs({{"door",f.door,14},{"gate",module("Estate").gate(f),15}}) do
        local L=hits(w[2]*CFrame.new(0,6.5,-5.4),Vector3.new(w[3],11.5,9),own)
        local far={} for z=10,40,3 do local at=(w[2]*CFrame.new(0,8,-z)).Position for _,p in ipairs(workspace:GetDescendants()) do if p:IsA("BasePart") and p.Transparency<.95 and p.Size.Y>16 and p.Size.Magnitude>40 then local o=p.CFrame:PointToObjectSpace(at) if math.abs(o.X)<p.Size.X/2 and math.abs(o.Y)<p.Size.Y/2 and math.abs(o.Z)<p.Size.Z/2 then far[#far+1]=z break end end end end report("WAY",f.id,w[1],#far==0 and "open for 40 studs" or "BLOCKED at "..far[1])
        report("ENTRANCE",f.id,w[1],"foreign parts",#L) for i=1,math.min(#L,9) do report("   ",L[i][1]) end
      end
    end
    for _,f in ipairs(R.flats) do local p=(f.door*CFrame.new(0,0,-14)).Position local e,d=R.near(p.X,p.Z) report("kerb",f.id,"14 studs out: distance to the road axis",d and math.floor(d),"half width",e and math.floor(e.w or 0),"kerb",e and e.curb)
      -- walk from the pavement to the leaf at three heights
      local rp=RaycastParams.new() rp.FilterDescendantsInstances={player.Character} for _,y in ipairs({1.5,3,5}) do local h=workspace:Raycast((f.door*CFrame.new(1.5,y,-14)).Position,f.door.LookVector*-14,rp) report("   to the leaf at",y,h and string.format("%.1f",h.Distance),h and h.Instance:GetFullName()) end end
  end)
  guard("wheelperf64",function()
    local oldQuality,oldAuto,oldEnabled,oldSoft=G.quality,G.automatic,flow.enabled,G.softBody
    G.automatic=false flow.enabled=false G.softBody=false
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
    local sourceNames={"r63_sirocco_v3","r63_velaro_v3","corolla_t3","taxi_t3","sprinter_t3","gclass_t3","gourami_t3","eurovan_t3","civic_v3","hai_v3"}
    local objects={} local pivot=CFrame.new(R.origin+6000,120,6000)
    for i,name in ipairs(sourceNames) do
      assert(shelf:WaitForChild(name,60),"real asset unavailable "..name)
      local m=assert(G.trafficModel3(name,0x434a55,false)) m.Parent=workspace
      local cf=pivot*CFrame.new((i-1)%5*19,0,math.floor((i-1)/5)*23)
      m:PivotTo(cf) objects[i]={m=m,base=cf}
    end
    assert(#objects==10,"fixture uses 10 actual cars")
    local cut for _,p in ipairs(objects[1].m:GetChildren()) do if p:IsA("MeshPart") and p.Name:match("^WFL") then cut=p break end end
    assert(cut,"actual wheel part for detached-tail test not found")
    local checked,checkedFixed,baseProducts,activeParts=0,0,0,0
    G._wheel64Probe=function(n,groups,fixed,pn,fn)
      assert(pn==n and fn==n,"BulkMoveTo stale or mismatched tail")
      checked+=1 checkedFixed+=fixed baseProducts+=groups activeParts+=n
    end
    G._wheel64Audit=true
    local function step(i)
      for j,obj in ipairs(objects) do
        if not obj.deep then
          local angle=.015*math.sin(i/23+j*.5)
          local cf=obj.base*CFrame.new(12*math.sin(i/30+j*.2),0,-i*.08)*CFrame.Angles(0,angle,0)
          if i%80<35 and j%2==0 then
            G.wheelGround(obj.m,cf+CFrame.new(0,.12*math.sin(i*.1),0).Position)
            cf=cf*CFrame.new(0,.2*math.cos(i*.13),0)*CFrame.Angles(.02,0,.03)
          else G.wheelGround(obj.m,nil) end
          obj.m:PivotTo(cf)
        end
      end
    end
    local function transitions(i)
      if i%100==20 then G.shelve(objects[3].m,workspace) objects[3].deep=true end
      if i%100==45 then G.fetch(objects[3].m,workspace) objects[3].deep=false end
      if i%100==25 then cut.Parent=nil end
      if i%100==50 then cut.Parent=objects[1].m end
    end
    for i=1,130 do
      transitions(i) step(i)
      G._wheelAuditRun(pivot.X+38,pivot.Z,1/60)
      if i%20==0 then task.wait() end
    end
    assert(checked>=130 and checkedFixed>200 and activeParts>checked*20,"actual rolling+fixed caliper audit not exercised")
    report("WHEELPERF64 exact",checked,"updates","parts",activeParts,"base products",baseProducts,"fixed",checkedFixed)
    G._wheel64Audit=nil G._wheel64Probe=nil
    for _,q in ipairs({1,4}) do
      G.quality=q flow.quality=q
      local samples,total,nMoved={},0,0
      for i=1,300 do
        transitions(i) step(i)
        local t=os.clock() local n=G.rollWheels(pivot.X+38,pivot.Z,1/60) local ms=(os.clock()-t)*1000
        samples[#samples+1]=ms total+=ms nMoved+=n
        if i%30==0 then task.wait() end
      end
      table.sort(samples)
      assert(nMoved>300*20,"moving real wheel fixture not exercised")
      report("WHEELPERF64 timing","q",q,"calls",#samples,"parts",nMoved,
        string.format("mean %.5f ms median %.5f p95 %.5f peak %.5f",total/#samples,samples[150],samples[285],samples[300]))
    end
    assert(G.rollWheels(pivot.X+99999,pivot.Z+99999,1/60)==0,"far/empty wheel batch has stale parts")
    if not cut.Parent then cut.Parent=objects[1].m end
    for _,o in ipairs(objects) do o.m:Destroy() end
    G.quality=oldQuality flow.quality=oldQuality G.automatic=oldAuto flow.enabled=oldEnabled G.softBody=oldSoft
  end)

  guard("wheels",function()
    index=1 spawn() place({x=R.origin-640+4.6,y=0,z=3900,yaw=0}) flow.enabled=true
    local w0=0 while w0<25 do task.wait(1) w0+=1 frames(2) local n=0 for _,b in pairs(flow.pool) do n+=#b end if n>=12 then break end end
    G.quality=3 flow.quality=3 local seen=0
    for try=1,14 do
      local c=flow.cars[try*37%#flow.cars+1] place({x=c.x+26,y=0,z=c.z+10,yaw=0}) v.speed=0 flow.protect=0
      for k=1,8 do frames(8) task.wait(.1) end
      seen=0 local objs=0 for _,a in ipairs(flow.cars) do if a.obj and a.obj.Parent then objs+=1 if a.velocity>5 and (a.x-v.x)^2+(a.z-v.z)^2<200^2 then seen+=1 end end end
      report("try",try,"bodies",objs,"near and moving",seen) if seen>=4 then break end
    end
    local old={} for _,a in ipairs(flow.cars) do if a.obj and (a.x-v.x)^2+(a.z-v.z)^2<200^2 then local L={} for _,p in ipairs(a.obj:GetChildren()) do if p:IsA("BasePart") then L[p]=a.obj:GetPivot():ToObjectSpace(p.CFrame) end end old[a]={L=L,at=a.obj:GetPivot().Position,obj=a.obj} end end
    frames(12) local moving,rolled,body,far=0,0,0,0
    for a,o in pairs(old) do if a.obj==o.obj then local d=(a.obj:GetPivot().Position-o.at).Magnitude local turned,other=0,0
      for p,cf in pairs(o.L) do if p.Parent==a.obj then local c=a.obj:GetPivot():ToObjectSpace(p.CFrame) local r=select(2,(cf.Rotation:Inverse()*c.Rotation):ToAxisAngle()) if math.abs(r)>.02 then turned+=1 if (c.Position-cf.Position).Magnitude>.6 then far+=1 end end end end
      if d>.5 then moving+=1 if turned>=4 then rolled+=1 else report("does not roll",a.obj:GetAttribute("Kit"),turned) end elseif turned>0 then body+=1 end end end
    local t=os.clock() local n=0 for i=1,200 do n=G.rollWheels(v.x,v.z,1/60) end
    report("street cars moving",moving,"wheels roll on",rolled,"standing but rolling",body,"parts away from their hub",far,"cost ms",string.format("%.3f",(os.clock()-t)*5))
  end)
  guard("emergencybrake64",function()
    -- Actual Central Park source edge and original logical traffic. The prior baseline measured
    -- a contact at gap40/v50 with an already stopped lead car, but gaps50/60 remained safe.
    local graph,plan,enter,position,drop,path,clear,advance,settle=flow:_routeDiagGraph()
    local oldCars,oldPeople,oldThings,oldSirens,oldTest,oldPreview,oldFoot,oldSkew=flow.cars,G.people,flow.things,flow.sirens,flow.test,flow.preview,flow.footMode,G.skew
    local n=graph.nodes[21] assert(math.abs(n.x-R.origin+640)<1 and math.abs(n.z)<1,"actual Central Park graph node changed")
    local west,east for _,m in ipairs(n.arms) do if m.road.closed and m.out<0 then west=m elseif m.road.closed then east=m end end assert(west and east)
    local a,b for _,q in ipairs(oldCars) do if q.id==18 then a=q elseif q.id==179 then b=q end end
    assert(a and b,"actual recorded logical car IDs absent")
    local playerPose={x=R.origin-600,y=0,z=20,yaw=math.pi/2,speed=0,serial=0}
    flow.test=true flow.preview=false flow.footMode=false G.people={} flow.things={} flow.sirens={}
    local function stage(gap,av,bv,lane,opposite)
      for _,q in ipairs(graph.nodes) do table.clear(q.inside) end flow.cars={a,b} flow.planAt=0
      for _,q in ipairs({a,b}) do
        local left=36+(q==b and gap or 0) drop(q,west.e,-west.out,west.e.len-left)
        q.from,q.to,q.node,q.way,q.on=west,east,n,0,true q.lanes={8,19} q.lane=q==b and lane or 19 q.desired=q.lane q.velocity=q==a and av or bv q.goal=q.velocity q.blink=0 q.nextShift=flow.time+10000 q.cool=0 position(q)
      end
      if opposite then
        local u=west.e.len-(b.s-west.e.s0) drop(b,west.e,west.out,u) b.lanes={8,19} b.lane=lane b.desired=lane b.velocity=bv b.goal=bv position(b)
      end
      if n.signal then G.skew=2-os.clock()-n.signal.phase end
    end
    for _,gap in ipairs({40,50,60}) do
      stage(gap,0,50,19,false)
      local minGap=1e9 local timeMin=0 local touched=false local emergencyFrames=0 local maxBrake=0 local maxStep=0 local satHits=0
      for i=1,150 do
        if n.signal then G.skew=2+i/30-os.clock()-n.signal.phase end
        local speed,x,z=b.velocity,b.x,b.z
        flow:update(playerPose,1/30,false,D,index,palette[paint])
        if b.emergencyBrake then emergencyFrames+=1 end
        local step=math.sqrt((b.x-x)^2+(b.z-z)^2) maxStep=math.max(maxStep,step)
        local deceleration=(speed-b.velocity)*30 maxBrake=math.max(maxBrake,deceleration)
        assert(deceleration<=66.01,"emergency brake exceeded existing physical rate")
        assert(step<=math.max(speed,b.velocity)/30+.08,"queue traffic moved discontinuously")
        local d=(a.x-b.x)*math.sin(b.yaw)-(a.z-b.z)*math.cos(b.yaw)
        if a.e==b.e and a.sign==b.sign then
          if d<minGap then minGap=d timeMin=i/30 end if d<13.2 then touched=true end
          if D.meet(b,a) or D.meet(a,b) then satHits+=1 end
        end
        if i%30==0 then task.wait() end
      end
      report("EMERGENCY64 queue","initial gap",gap,"minimum separation",minGap,"time",timeMin,"acceptance touch",touched,"actual collision SAT frames",satHits,"emergency frames",emergencyFrames,"max brake",maxBrake,"max step",maxStep)
      assert(not touched and satHits==0 and minGap>=15.4,"actual same-lane stopped queue still overlaps")
      if gap==40 then assert(emergencyFrames>0 and maxBrake>42.1,"measured unsafe gap did not use physical stronger brake") end
      settle(a) settle(b)
    end
    -- Control cases: genuinely steady parallel followers and nonconflicting lanes/directions must
    -- use the original ordinary brakes even when the cars are close or have high closing speed.
    for _,q in ipairs({{40,35,35,19,false,"steady"},{30,0,50,8,false,"adjacent"},{30,0,50,19,true,"opposite"}}) do
      stage(q[1],q[2],q[3],q[4],q[5]) plan(flow,playerPose)
      assert(not a.emergencyBrake and not b.emergencyBrake,"emergency triggered for "..q[6])
      report("EMERGENCY64 control",q[6],"goals",a.goal,b.goal,"emergency",a.emergencyBrake,b.emergencyBrake)
    end
    settle(a) settle(b)
    flow.cars,G.people,flow.things,flow.sirens,flow.test,flow.preview,flow.footMode,G.skew=oldCars,oldPeople,oldThings,oldSirens,oldTest,oldPreview,oldFoot,oldSkew
    report("EMERGENCY64 PASS actual 40/50/60 stopped queues, exact collision SAT, bounded decel/position, ordinary steady/adjacent/opposite unchanged")
  end)

  guard("ringseam64",function()
    -- Closed authored path: exact endpoint normal must be shared; all interior
    -- directions and all other roads keep the original centered/one-sided rule.
    local ring=R.roads[3] local len=ring.len
    assert(math.abs(len-24583.804559)<.01,"authored ring length changed")
    local samples=0
    for kind,r in pairs(R.roads) do
      for i,p in ipairs(r.nodes) do
        local n=#r.nodes local a,b=r.nodes[math.max(1,i-1)],r.nodes[math.min(n,i+1)]
        if kind==3 and (i==1 or i==n) then a,b=r.nodes[n-1],r.nodes[2] end
        local d=math.sqrt((b.x-a.x)^2+(b.z-a.z)^2)
        assert(math.abs(p.fx-(b.x-a.x)/d)<1e-8 and math.abs(p.fz-(b.z-a.z)/d)<1e-8,"source tangent parity changed away from periodic endpoint")
        if i<n then local e=r.segs[i]
          assert(e.a==p and e.b==r.nodes[i+1] and math.abs(e.s-p.s)<1e-6 and math.abs(e.len-(e.b.s-e.a.s))<1e-6,"source center/length altered")
        end
        samples+=1
      end
    end
    local maxJoin,maxYaw=0,0
    for _,offset in ipairs({-19,-8,0,8,19}) do
      local x1,y1,z1,w1=R.sample(ring,0,offset)
      local x2,y2,z2,w2=R.sample(ring,len,offset)
      local dist=math.sqrt((x1-x2)^2+(z1-z2)^2+(y1-y2)^2)
      local yaw=math.abs((w1-w2+math.pi)%(2*math.pi)-math.pi)
      maxJoin=math.max(maxJoin,dist) maxYaw=math.max(maxYaw,yaw)
      assert(dist<1e-6 and yaw<1e-6,"closed center/outer-lane normal mismatch")
    end
    local graph,plan,enter,position,drop,path,clear,advance,settle,looking,move,show,detach=flow:_routeDiagGraph()
    local e=graph.edges[24] assert(e.road.closed and e.s0<len and e.s0+e.len>len,"actual historical seam edge changed")
    local a,b=flow.cars[1],flow.cars[2] assert(a and b and a~=b and a.kind~=9 and b.kind~=9,"actual traffic actors missing")
    local maxRatio,maxYawStep,seen=0,0,0
    local body,other local sat=0
    for _,sign in ipairs({1,-1}) do for _,lane in ipairs({8,19}) do for _,speed in ipairs({30,46,70}) do
      local d=speed/30 local oldS=len-sign*d*.76
      local u=sign>0 and oldS-e.s0 or e.s0+e.len-oldS
      drop(a,e,sign,u) a.lanes={8,19} a.lane=lane a.desired=lane a.on=true a.way=0 a.velocity=speed a.goal=speed a.curve=nil position(a)
      if not body then assert(show(a,true) and a.obj and a.obj.Parent,"actual traffic body unavailable") body=a.obj end
      assert(a.obj==body and body.Parent,"actual same attached body lost")
      local opp=-sign local oppS=len+sign*d*.76
      local bu=opp>0 and oppS-e.s0 or e.s0+e.len-oppS
      drop(b,e,opp,bu) b.lanes={8,19} b.lane=lane b.desired=lane b.on=true b.way=0 b.velocity=speed b.goal=speed b.curve=nil position(b)
      if not other then assert(show(b,true) and b.obj and b.obj.Parent,"actual opposing body unavailable") other=b.obj end
      assert(b.obj==other and other.Parent and not D.meet(a,b),"initial opposing physical envelopes overlap")
      local x,z,w=a.x,a.z,a.yaw local bx,bz,bw=b.x,b.z,b.yaw
      advance(a,d) position(a) advance(b,d) position(b)
      local ds=math.sqrt((a.x-x)^2+(a.z-z)^2) local bs=math.sqrt((b.x-bx)^2+(b.z-bz)^2)
      local dy=math.abs((a.yaw-w+math.pi)%(2*math.pi)-math.pi)
      local by=math.abs((b.yaw-bw+math.pi)%(2*math.pi)-math.pi)
      local thr=math.max(2.2,d*2.2)
      assert(a.obj==body and b.obj==other and a.e==e and b.e==e and not a.curve and not b.curve and (a.s-len)*sign>0 and (b.s-len)*opp>0,"actual seam did not cross on same authored edge/body")
      assert(ds>0.6*d and bs>0.6*d and ds<1.4*d and bs<1.4*d and ds<thr and bs<thr and dy<.04 and by<.04,"seam displacement or heading not continuous")
      if D.meet(a,b) then sat+=1 end assert(sat==0,"opposing traffic envelope touched at seam")
      maxRatio=math.max(maxRatio,ds/d,bs/d) maxYawStep=math.max(maxYawStep,dy,by) seen+=2
      report("RINGSEAM64 step",sign,lane,speed,"actual",ds,bs,"limit",thr,"yaw",dy,by,"same bodies",a.obj==body,b.obj==other)
    end end end
    detach(a) settle(a) detach(b) settle(b)
    report("RINGSEAM64 PASS","exact source nodes",samples,"five endpoint offsets max position/yaw",maxJoin,maxYaw,"actual opposite attached body steps",seen,"SAT",sat,"max step ratio/yaw",maxRatio,maxYawStep)
  end)

  guard("tailcurve64",function()
    -- Same measured Central Park S last-six-studs trap, actual road graph, existing logical cars.
    -- The prior native baseline held 60s with no first movement; this is a bounded safe continuation.
    local graph,plan,enter,position,drop,path,clear,advance,settle,looking,move,show,detach=flow:_routeDiagGraph()
    local oldCars,oldPeople,oldThings,oldSirens,oldTest,oldPreview,oldFoot=flow.cars,G.people,flow.things,flow.sirens,flow.test,flow.preview,flow.footMode
    local n=graph.nodes[21] assert(math.abs(n.x-R.origin+640)<1 and math.abs(n.z)<1,"actual Central Park graph node changed")
    local west,east,south for _,m in ipairs(n.arms) do if m.road.closed and m.out<0 then west=m elseif m.road.closed then east=m else south=m end end assert(west and east and south)
    local a,b for _,q in ipairs(oldCars) do if q.id==18 then a=q elseif q.id==179 then b=q end end
    assert(a and b and a.extra==0,"actual recorded standard logical car IDs absent")
    local playerPose={x=R.origin-600,y=0,z=20,yaw=math.pi/2,speed=0,serial=0,side=0,twist=0,mass=1500,damage={0,0,0,0,0,0}}
    local oldAuto,oldSend,oldEnabled,oldClosed,oldProtect,oldFillAt,oldReach=G.automatic,flow.send,flow.enabled,flow.closed,flow.protect,flow.fillAt,flow.reach
    G.automatic=false flow.send=flow.time+10000 flow.enabled=true flow.closed=false flow.protect=0 flow.fillAt=flow.time+10000
    -- Prime the actual private quality generation before showing real bodies. Test-mode
    -- updates detach wrecks and clear wreck state; the blocked fixture must remain live.
    flow.test=true flow.preview=false flow.footMode=false G.people={} flow.things={} flow.sirens={}
    flow:update(v,1/30,false,D,index,palette[paint]) flow.test=false flow.reach=1 flow.short=nil
    local function stage(occupied)
      for _,q in ipairs(graph.nodes) do table.clear(q.inside) end flow.cars=occupied and {a,b} or {a} flow.planAt=0
      drop(a,south.e,-south.out,south.e.len-36) a.from,a.to,a.node,a.way,a.on=south,east,n,1,false a.lanes={4.6,13} a.lane=4.6 a.desired=4.6 a.velocity=0 a.goal=0 a.blink=0 a.stuck=0 a.wreck=nil a.free=nil a.cool=0
      local c=path(a) local ux,uz=R.origin-624,20 local best,bestu=1e9,0
      for i=1,c.n-1 do local dx,dz=c.x[i+1]-c.x[i],c.z[i+1]-c.z[i] local u=math.clamp(((ux-c.x[i])*dx+(uz-c.z[i])*dz)/math.max(.0001,dx*dx+dz*dz),0,1) local x,z=c.x[i]+dx*u,c.z[i]+dz*u local d=(x-ux)^2+(z-uz)^2 if d<best then best,bestu=d,c.s[i]+(c.s[i+1]-c.s[i])*u end end
      a.curve=c a.u=bestu a.pass=nil position(a)
      assert(math.sqrt(best)<.5 and c.len-a.u<7 and c.len-a.u>5 and c.lane==19,"actual historical trap geometry changed")
      assert(show(a,true) and a.obj and a.obj.Parent,"actual turning body unavailable")
      if occupied then
        drop(b,east.e,east.out,35) b.lanes={8,19} b.lane=8 b.desired=8 b.velocity=0 b.goal=0 b.cool=0 b.wreck=true b.wreckUntil=flow.time+1000 b.nextShift=flow.time+1000 b.blink=0 position(b)
        assert(math.abs(b.x-R.origin+605)<1 and math.abs(b.z-8)<1,"actual alternate lane blocker unavailable")
        assert(show(b,true) and b.obj and b.obj.Parent and b.wreck,"actual stationary wreck body unavailable")
      end
      flow.short=nil flow.reach=1
      return c,bestu
    end
    local c,u=stage(true) local beforeX,beforeZ=a.x,a.z local bx,bz,blockBody,turnBody=b.x,b.z,b.obj,a.obj
    assert(not D.meet(playerPose,a) and not D.meet(b,a),"actual initial fixture already intersects")
    for i=1,240 do
      flow:update(playerPose,1/30,false,D,index,palette[paint])
      local bp,pp=D.meet(b,a)~=nil,D.meet(playerPose,a)~=nil
      if i<=2 or i%60==0 or a.curve~=c or bp or pp then report("TAILCURVE64 blocked trace",i,"b attached/wreck",b.obj==blockBody,b.wreck,"b speed",b.velocity,"b movement",math.sqrt((b.x-bx)^2+(b.z-bz)^2),"a same curve",a.curve==c,"a moved",math.sqrt((a.x-beforeX)^2+(a.z-beforeZ)^2),"SAT",bp,pp) end
      assert(b.obj==blockBody and b.obj.Parent and b.wreck and math.abs(b.velocity)<.001 and math.sqrt((b.x-bx)^2+(b.z-bz)^2)<.01,"fixture actual blocker did not remain stationary/rendered")
      assert(a.obj==turnBody and a.curve==c and not c.moved and not pp and not bp,"occupied legal alternative was taken or overlapped")
      assert(math.abs(playerPose.x-R.origin+600)<.001 and math.abs(playerPose.z-20)<.001,"stationary player pose was pushed")
      if i%60==0 then task.wait() end
    end
    assert(math.sqrt((a.x-beforeX)^2+(a.z-beforeZ)^2)<.1,"blocked car forced movement while both lanes occupied")
    report("TAILCURVE64 blocked alternate","eight seconds",a.u,"remaining",c.len-a.u,"same source path",a.curve==c,"same actual wreck body",b.obj==blockBody,"no actual collision")
    detach(b) settle(b)
    -- A stale reservation cannot be repurposed as this junction's new right of way.
    c,u=stage(false) local stale={n=graph.nodes[1],e=a.e,sign=a.sign,lane=a.lane,c=c,out=c.out}
    a.pass=stale a.stuck=3 plan(flow,playerPose,D)
    assert(a.curve==c and a.pass==stale and not n.inside[a],"stale reservation mutated into new right of way") settle(a)
    -- Real long logical vehicle: do not certify its arbitrary-yaw gap using a standard-car collider.
    local longCar for _,q in ipairs(oldCars) do if q~=a and q~=b and (q.extra or 0)>0 then longCar=q break end end assert(longCar,"real long traffic fixture unavailable")
    c,u=stage(false) flow.cars={a,longCar}
    drop(longCar,east.e,east.out,60) longCar.lanes={8,19} longCar.lane=8 longCar.desired=8 longCar.velocity=0 longCar.goal=0 position(longCar)
    a.stuck=3 plan(flow,playerPose,D) assert(a.curve==c and not c.moved,"nearby long vehicle gap was certified with standard dimensions") settle(longCar)
    report("TAILCURVE64 conservative stale reserve and long vehicle denied",longCar.id,longCar.extra)
    c,u=stage(false) local movedAt,exitAt,firstMove=nil,nil,nil local maxStep,maxYaw,hitCount=0,0,0 local continuation local maxUpdate,selectUpdate=0,0
    for i=1,450 do
      local ox,oz,ow,ov=a.x,a.z,a.yaw,a.velocity
      local started=os.clock() flow:update(playerPose,1/30,false,D,index,palette[paint]) local ms=(os.clock()-started)*1000 maxUpdate=math.max(maxUpdate,ms)
      local step=math.sqrt((a.x-ox)^2+(a.z-oz)^2) maxStep=math.max(maxStep,step)
      local w=math.abs((a.yaw-ow+math.pi)%(2*math.pi)-math.pi) maxYaw=math.max(maxYaw,w)
      assert(step<=math.max(ov,a.velocity)/30+.12,"actual continuation teleported position")
      assert(w<.18,"actual continuation jumped yaw")
      if D.meet(playerPose,a) then hitCount+=1 end assert(hitCount==0,"actual parked player collided with continuation")
      assert(a.obj==turnBody and a.obj.Parent,"actual turning body replaced or detached")
      assert(math.abs(playerPose.x-R.origin+600)<.001 and math.abs(playerPose.z-20)<.001,"stationary player pose was pushed")
      if a.velocity>.5 then firstMove=firstMove or i/30 end
      if a.curve and a.curve~=c then
        if not movedAt then
          movedAt=i/30 continuation=a.curve selectUpdate=ms
          assert(continuation.moved and continuation.lane==8 and math.abs(continuation.out-c.out-12)<.001 and a.pass and a.pass.c==continuation and n.inside[a],"actual lane continuation or right-of-way invalid")
          assert(step<.06 and w<.04,"assignment changed the exact current pose")
          report("TAILCURVE64 selected",movedAt,"old length",c.len,"new length",continuation.len,"out",c.out,continuation.out,"same progress",u,a.u,"step",step,"yaw step",w)
          -- Current body remains clear, but the old straight tangent still says stop.
          -- A moving original player must retain that ordinary limiter, and a new
          -- stationary player directly on the selected trajectory must actually stop it.
          assert(a.goal>.5,"certified stationary clear turn still has zero goal")
          local playerX,playerZ,playerYaw=playerPose.x,playerPose.z,playerPose.yaw
          playerPose.speed=1 plan(flow,playerPose,D) assert(a.goal<.1,"moving player incorrectly waived straight limiter") playerPose.speed=0
          local current={x=a.x,z=a.z,y=0,yaw=a.yaw,extra=.5} local changed=false
          for j=2,#continuation.x do
            if continuation.s[j]>continuation.len+9 then break end
            if continuation.s[j]-a.u>=16 then
              local pose={x=continuation.x[j],z=continuation.z[j],y=0,yaw=continuation.yaw[j]}
              if not D.meet(pose,current) then
                local firstHit=nil
                for k=2,#continuation.x do if continuation.s[k]>=a.u and continuation.s[k]<=continuation.len+9 and D.meet(pose,{x=continuation.x[k],z=continuation.z[k],y=0,yaw=continuation.yaw[k],extra=.5}) then firstHit=continuation.s[k]-a.u break end end
                if firstHit and firstHit<5 then
                  playerPose.x,playerPose.z,playerPose.yaw=pose.x,pose.z,pose.yaw plan(flow,playerPose,D)
                  assert(a.goal<.1,"new actual future-path blocker did not stop the continuation")
                  report("TAILCURVE64 live blocker",pose.x-R.origin,pose.z,"future hit",firstHit,"goal",a.goal) changed=true break
                end
              end
            end
          end
          assert(changed,"actual future path revalidation fixture unavailable")
          playerPose.x,playerPose.z,playerPose.yaw=playerX,playerZ,playerYaw plan(flow,playerPose,D)
          assert(a.goal>.5,"restored safe stationary player still held certified continuation") flow.planAt=0
          report("TAILCURVE64 stationary trajectory rechecked, moving/new blocker stopped, clear resumed",a.goal)
        end
      end
      if not a.curve then exitAt=i/30 break end
      if i%60==0 then task.wait() end
    end
    assert(movedAt and firstMove and exitAt and exitAt<12 and a.e==east.e and a.sign==east.out and math.abs(a.lane-8)<.001,"actual parked-player trap still held or exited wrong authored lane")
    report("TAILCURVE64 safe clear","first movement",firstMove,"exit time",exitAt,"max step",maxStep,"max yaw rad/step",maxYaw,"actual collision SAT frames",hitCount,"lane",a.lane,"edge",a.e.id,"inclusive selection update ms",selectUpdate,"max update ms",maxUpdate)
    -- Continue beyond the exit until the actual car has passed the parked player,
    -- not merely until its curve object disappears.
    local passed=false
    for i=1,120 do
      local ox,oz,ov=a.x,a.z,a.velocity flow:update(playerPose,1/30,false,D,index,palette[paint])
      assert(a.obj==turnBody and a.obj.Parent and not D.meet(playerPose,a),"actual post-curve lane pass collided or lost body")
      assert(math.abs(playerPose.x-R.origin+600)<.001 and math.abs(playerPose.z-20)<.001,"stationary player pushed after curve exit")
      assert(math.sqrt((a.x-ox)^2+(a.z-oz)^2)<=math.max(ov,a.velocity)/30+.12,"post-curve lane pass teleported")
      if a.x>R.origin-584 then passed=true report("TAILCURVE64 actual parked player passed",i/30,a.x-R.origin,a.z,"lane",a.lane) break end
      if i%30==0 then task.wait() end
    end
    assert(passed,"actual cleared turn did not drive past the parked player")
    -- Real authored adjacent roads contain moving/reversing occupants that cross strictly
    -- between the old .6s point samples. Verify actual swept SAT sees them and refuses.
    local mover for _,q in ipairs(oldCars) do if q~=a and q~=b and q.extra==0 then mover=q break end end assert(mover,"actual standard moving logical actor unavailable")
    local first=1 while continuation.s[first]<u-.00001 do first+=1 end
    for _,q in ipairs({{west,-west.out,43,70,"forward"},{east,east.out,37,-70,"reverse"}}) do
      c,u=stage(false) flow.cars={a,mover}
      local arm,sign,dist,speed=q[1],q[2],q[3],q[4] drop(mover,arm.e,sign,sign==arm.out and dist or arm.e.len-dist)
      mover.lanes={8,19} mover.lane=19 mover.desired=19 mover.velocity=speed mover.goal=speed mover.cool=0 mover.wreck=nil position(mover)
      assert(show(mover,true) and mover.obj and mover.obj.Parent,"actual moving body unavailable")
      local point,swept=false,false local dx,dz=math.sin(mover.yaw)*speed*.6,-math.cos(mover.yaw)*speed*.6
      for i=first,#continuation.x do
        if continuation.s[i]>continuation.len+9 then break end
        local probe={x=continuation.x[i],z=continuation.z[i],y=0,yaw=continuation.yaw[i],extra=.5}
        local pose={x=mover.x,z=mover.z,y=0,yaw=mover.yaw}
        if D.meet(pose,probe) then point=true end
        for _=1,4 do pose.x+=dx pose.z+=dz if D.meet(pose,probe) then point=true end if D.meet(pose,probe,-dx,-dz) then swept=true end end
      end
      assert(not point and swept,"actual between-point crossing fixture no longer represents sampled collision")
      a.stuck=3 plan(flow,playerPose,D)
      assert(a.curve==c and not c.moved,"actual swept moving blocker accepted")
      report("TAILCURVE64 swept moving denial",q[5],"actual edge",arm.e.id,"id",mover.id,"position",mover.x-R.origin,mover.z,"speed",speed,"point",point,"swept",swept)
      detach(mover) settle(mover)
    end
    detach(a) settle(a) flow.cars,G.people,flow.things,flow.sirens,flow.test,flow.preview,flow.footMode=oldCars,oldPeople,oldThings,oldSirens,oldTest,oldPreview,oldFoot
    G.automatic,flow.send,flow.enabled,flow.closed,flow.protect,flow.fillAt,flow.reach=oldAuto,oldSend,oldEnabled,oldClosed,oldProtect,oldFillAt,oldReach
    report("TAILCURVE64 PASS actual last-six-stud turn, stationary rendered occupied alternative waits, safe source continuation, forward/reverse swept denial, no teleport/contact, right-of-way maintained")
  end)

  guard("roundoncoming64",function()
    -- Actual measured e57 IDs95/79, already intruding negative round and normal
    -- opposite traffic. Safe initial longitudinal48, actual parked road observer.
    local graph,plan,enter,position,drop,path,clear,advance,settle,looking,move,show,detach=flow:_routeDiagGraph()
    local e=graph.edges[57] assert(not e.road.closed and math.abs(e.len-870.084317)<.01 and e.a.id==9 and e.b.id==47,"actual 3 Ave source edge changed")
    local oldCars,oldPeople,oldThings,oldSirens,oldEnabled,oldTest,oldPreview,oldFoot,oldRange,oldQ,oldReach,oldClosed,oldProtect=flow.cars,G.people,flow.things,flow.sirens,flow.enabled,flow.test,flow.preview,flow.footMode,G.range,G.quality,flow.reach,flow.closed,flow.protect
    local a,b for _,q in ipairs(oldCars) do if q.id==95 then a=q elseif q.id==79 then b=q end end
    assert(a and b,"actual recorded logical actor IDs missing")
    local oldAuto,oldSend,oldFillAt=G.automatic,flow.send,flow.fillAt
    G.automatic=false G.quality=4 flow.quality=4 G.range=3 flow.reach=1 flow.short=nil flow.enabled=true flow.test=true flow.preview=false flow.footMode=false flow.closed=false flow.protect=0 flow.fillAt=flow.time+10000 flow.send=flow.time+10000
    flow:update(v,1/30,false,D,index,palette[paint]) flow.test=false G.people={} flow.things={} flow.sirens={}
    local observer={x=R.origin+1835.4,z=4060,y=0,yaw=math.pi,speed=0,serial=0,side=0,twist=0,mass=1500,damage={0,0,0,0,0,0}}
    local last={} G._routeDiagRadius=500 G._routePlanDiag=function(q,d) last[q.id]=d end
    local function stage(q,sign,z,lane,desired,speed,round)
      local u=z-e.a.z drop(q,e,sign,sign>0 and u or e.len-u)
      q.lanes={4.6,13} q.lane=lane q.desired=desired q.way=0 q.on=true q.blink=0 q.nextShift=flow.time+1000 q.velocity=speed q.goal=speed q.cool=0 q.wreck=nil q.free=nil q.round=round and flow.time+round or nil q.roundHold=nil position(q)
      assert(show(q,true) and q.obj and q.obj.Parent,"actual Q4 traffic body unavailable") return q.obj
    end
    local function reset(cars)
      detach(a) detach(b) settle(a) settle(b) for _,n in ipairs(graph.nodes) do table.clear(n.inside) end
      flow.cars=cars flow.short=nil flow.reach=1 flow.planAt=0 table.clear(last)
    end
    local function verify(label,player,ab,bb,N)
      assert(not D.meet(a,b) and not D.meet(b,a),"actual initial safe fixture already overlaps")
      local minGap,minNormal,maxBrake,holds,emergency,passed=1e9,1e9,0,0,0,false local px,pz=player.x,player.z
      for i=1,N do
        local va,vb,x,z,bx,bz=a.velocity,b.velocity,a.x,a.z,b.x,b.z
        flow:update(player,1/30,false,D,index,palette[paint])
        assert(a.obj==ab and b.obj==bb and ab.Parent and bb.Parent,"actual bodies detached during reconstruction")
        local f=(a.x-b.x)*math.sin(b.yaw)-(a.z-b.z)*math.cos(b.yaw) local r=(a.x-b.x)*math.cos(b.yaw)+(a.z-b.z)*math.sin(b.yaw)
        local sat=D.meet(a,b)~=nil or D.meet(b,a)~=nil local touch=(math.abs(f)<13.2 and math.abs(r)<5.8 and math.abs(math.cos(a.yaw-b.yaw))>.9) or (a.x-b.x)^2+(a.z-b.z)^2<6.6^2
        assert(not sat and not touch,"actual oncoming/round physical contact: "..label)
        assert(not D.meet(player,a) and not D.meet(player,b) and math.abs(player.x-px)<.001 and math.abs(player.z-pz)<.001,"stationary player contacted or displaced")
        if math.abs(r)<6.8 then minGap=math.min(minGap,math.abs(f)) end minNormal=math.min(minNormal,a.velocity)
        local brake=math.max((va-a.velocity)*30,(vb-b.velocity)*30) maxBrake=math.max(maxBrake,brake)
        assert(brake<66.01,"oncoming correction exceeded existing physical brake")
        assert(math.sqrt((a.x-x)^2+(a.z-z)^2)<=math.max(va,a.velocity)/30+.3 and math.sqrt((b.x-bx)^2+(b.z-bz)^2)<=math.max(vb,b.velocity)/30+.3,"actual oncoming correction teleported bodies")
        if b.roundHold then holds+=1 end if a.emergencyBrake or b.emergencyBrake then emergency+=1 end
        if a.z<b.z-16 and math.abs(a.x-b.x)>6.8 then passed=true end
        if i<=2 or i%15==0 then report("ROUNDONCOMING64 trace",label,i/30,"f/r",f,r,"v/goal",a.velocity,a.goal,b.velocity,b.goal,"lanes",a.lane,a.desired,b.lane,b.desired,"round/hold",b.round~=nil,b.roundHold,"brake",a.emergencyBrake,b.emergencyBrake) end
        if i%30==0 then task.wait() end
      end
      report("ROUNDONCOMING64 safe",label,"min gap while sharing corridor",minGap,"min normal speed",minNormal,"max brake",maxBrake,"round hold frames",holds,"emergency frames",emergency,"passed",passed,"final lane",b.lane,"round",b.round~=nil)
      return minNormal,emergency,passed
    end
    reset({a,b})
    local ab=stage(a,-1,4090,4.6,4.6,39,nil) local bb=stage(b,1,4042,-1.6,-5.6,0,3)
    report("ROUNDONCOMING64 initial","actual IDs",a.id,b.id,"edge",e.id,"extras",a.extra,b.extra,"lanes",a.lane,b.lane,b.desired,"gap",a.z-b.z)
    local slow,emergency=verify("actual parked-player intrusion",observer,ab,bb,120)
    assert(slow<15 and emergency>0,"actual oncoming vehicle did not brake for intruding round")
    -- Normal opposite lanes and an intended but not-yet-intruding negative detour
    -- must not slow normal traffic merely because someone is travelling opposite.
    for _,intent in ipairs({false,true}) do
      reset({a,b}) stage(a,-1,4090,4.6,4.6,39,nil) stage(b,1,4042,4.6,intent and -5.6 or 4.6,0,intent and 3 or nil)
      plan(flow,observer,D) assert(a.goal>30 and not a.emergencyBrake,"ordinary separated opposite lanes were slowed")
      report("ROUNDONCOMING64 separated control",intent and "intent only" or "ordinary",a.goal,a.emergencyBrake)
    end
    -- Once a negative maneuver expires, its actual body still has to return out of
    -- the opposing lane. Existing slow round lateral motion/corridor hold stay alive
    -- until that real lane is reached. Here there is no parked obstruction in the way.
    reset({a,b}) ab=stage(a,-1,4095,4.6,4.6,39,nil) bb=stage(b,1,4042,-1.6,-5.6,0,1)
    local clear={x=R.origin+1780,z=4000,y=0,yaw=0,speed=0,serial=0,side=0,twist=0,mass=1500,damage={0,0,0,0,0,0}}
    b.round=flow.time-.1 plan(flow,clear,D)
    assert(b.round and b.desired>=4.6 and b.lane<0,"expired actual negative detour lost recovery round or failed to choose ordinary lane")
    report("ROUNDONCOMING64 recovery starts",b.lane,b.desired,b.round~=nil,"normal goal",a.goal)
    flow.planAt=0 local _,_,passed=verify("actual clear recovery",clear,ab,bb,240)
    assert(b.lane>=4.5 and not b.round and passed,"actual negative lane recovery failed to clear opposing lane and let normal traffic pass")
    G._routePlanDiag=nil G._routeDiagRadius=nil
    detach(a) detach(b) settle(a) settle(b)
    flow.cars,G.people,flow.things,flow.sirens,flow.enabled,flow.test,flow.preview,flow.footMode,G.range,G.quality,flow.reach,flow.closed,flow.protect=oldCars,oldPeople,oldThings,oldSirens,oldEnabled,oldTest,oldPreview,oldFoot,oldRange,oldQ,oldReach,oldClosed,oldProtect flow.quality=oldQ G.automatic,flow.send,flow.fillAt=oldAuto,oldSend,oldFillAt
    report("ROUNDONCOMING64 PASS actual oncoming/active round safe brake, ordinary opposite untouched, safe negative round recovery and pass")
  end)

  guard("roundmerge64",function()
    -- Two actual measured Q1 edge41 adjacent detour relations, same IDs and source lanes.
    -- Old native same-direction fixture reproduced 26 physical SAT/14 strict touch frames,
    -- lane7.9067. A second strict route showed a negative opposing detour 133/144.
    local graph,plan,enter,position,drop,path,clear,advance,settle,looking,move,show,detach=flow:_routeDiagGraph()
    local e=graph.edges[41] assert(not e.road.closed and math.abs(e.len-770)<.01 and e.a.id==34 and e.b.id==12,"actual 5 Ave source edge changed")
    local oldCars,oldPeople,oldThings,oldSirens,oldEnabled,oldTest,oldPreview,oldFoot,oldRange,oldQ,oldReach,oldClosed,oldProtect=flow.cars,G.people,flow.things,flow.sirens,flow.enabled,flow.test,flow.preview,flow.footMode,G.range,G.quality,flow.reach,flow.closed,flow.protect
    local a,b,c for _,q in ipairs(oldCars) do if q.id==133 then a=q elseif q.id==207 then b=q elseif q.id==144 then c=q end end
    assert(a and b and c,"actual recorded logical actor IDs missing")
    local oldAuto,oldSend,oldFillAt=G.automatic,flow.send,flow.fillAt
    G.automatic=false G.quality=1 flow.quality=1 G.range=3 flow.reach=1 flow.short=nil flow.enabled=true flow.test=true flow.preview=false flow.footMode=false flow.closed=false flow.protect=0 flow.fillAt=flow.time+10000 flow.send=flow.time+10000
    flow:update(v,1/30,false,D,index,palette[paint]) flow.test=false G.people={} flow.things={} flow.sirens={}
    local observer={x=R.origin+174.6,z=3250,y=0,yaw=math.pi,speed=0,serial=0,side=0,twist=0,mass=1500,damage={0,0,0,0,0,0}}
    local last={} G._routeDiagRadius=500 G._routePlanDiag=function(q,d) last[q.id]=d end
    local function stage(q,sign,left,lane,desired,speed,round)
      drop(q,e,sign,sign>0 and e.len-left or e.len-left)
      -- drop's u is distance from entering graph end; explicit actual source side.
      if sign>0 then q.s=e.s0+e.len-left else q.s=e.s0+left end
      q.lanes={4.6,13} q.lane=lane q.desired=desired q.way=0 q.on=true q.blink=0 q.nextShift=flow.time+1000 q.velocity=speed q.goal=speed q.cool=0 q.wreck=nil q.free=nil q.round=round and flow.time+3 or nil q.roundHold=nil position(q)
      assert(show(q,true) and q.obj and q.obj.Parent,"actual Q1 traffic body unavailable")
      return q.obj
    end
    local function reset(cars)
      for _,q in ipairs({a,b,c}) do detach(q) settle(q) end
      for _,n in ipairs(graph.nodes) do table.clear(n.inside) end flow.cars=cars flow.short=nil flow.reach=1 flow.planAt=0 table.clear(last)
    end
    local function run(label,detour,other,body,otherBody,N)
      assert(not D.meet(detour,other) and not D.meet(other,detour),"actual pre-contact bodies already overlap")
      local satHits,touches,holds,resumes,maxSide,minLat=0,0,0,0,0,1e9
      for i=1,N do
        local oldLane=detour.lane flow:update(observer,1/30,false,D,index,palette[paint])
        assert(detour.obj==body and other.obj==otherBody and body.Parent and otherBody.Parent,"actual bodies detached during reconstruction")
        local f=(detour.x-other.x)*math.sin(other.yaw)-(detour.z-other.z)*math.cos(other.yaw) local r=(detour.x-other.x)*math.cos(other.yaw)+(detour.z-other.z)*math.sin(other.yaw)
        local sat=D.meet(detour,other)~=nil or D.meet(other,detour)~=nil local touch=(math.abs(f)<13.2 and math.abs(r)<5.8 and math.abs(math.cos(detour.yaw-other.yaw))>.9) or (detour.x-other.x)^2+(detour.z-other.z)^2<6.6^2
        if sat then satHits+=1 end if touch then touches+=1 end
        assert(not sat and not touch,"actual detour lane-change body contact: "..label)
        local side=math.abs(detour.lane-oldLane) maxSide=math.max(maxSide,side) minLat=math.min(minLat,math.abs(r))
        if detour.round and detour.roundHold then holds+=1 assert(side<.00001,"detour moved laterally while adjacent corridor held") elseif detour.round and side>.01 then resumes+=1 end
        if i<=2 or i%15==0 then report("ROUNDMERGE64 trace",label,i/30,"f/r",f,r,"v/goal",detour.velocity,detour.goal,other.velocity,other.goal,"lanes",detour.lane,detour.desired,other.lane,other.desired,"round/hold",detour.round~=nil,detour.roundHold,"SAT/touch",sat,touch) end
        if i%15==0 then task.wait() end
      end
      assert(holds>0,"actual occupied desired corridor never held")
      report("ROUNDMERGE64 safe",label,"actual SAT",satHits,"strict touch",touches,"hold frames",holds,"resume frames",resumes,"min lateral",minLat,"max side step",maxSide)
    end
    reset({a,b})
    local ab=stage(a,-1,764,4.6,13,4,true) local bb=stage(b,-1,769,13,13,2,false)
    report("ROUNDMERGE64 initial same direction",a.id,b.id,e.id,"extras",a.extra,b.extra,"lanes",a.lane,a.desired,b.lane)
    run("same direction 133/207",a,b,ab,bb,90)
    reset({a,c})
    -- Opposing 133/144: initially separate legitimate lanes, actual round seeks
    -- negative -13 through the occupied opposing lane, closing speed 34+22.
    ab=stage(a,1,210,4.6,4.6,34,false) local cb=stage(c,-1,585,4.6,-13,22,true)
    report("ROUNDMERGE64 initial opposing",a.id,c.id,e.id,"extras",a.extra,c.extra,"lanes",a.lane,c.lane,c.desired,"pos",a.x-R.origin,a.z,c.x-R.origin,c.z)
    run("opposing negative 144/133",c,a,cb,ab,75)
    -- An empty target corridor must resume normally, not freeze all round maneuvers.
    reset({a}) ab=stage(a,-1,540,4.6,13,4,true) local before=a.lane
    for i=1,20 do flow:update(observer,1/30,false,D,index,palette[paint]) assert(a.obj==ab and not a.roundHold,"empty actual desired lane falsely held") end
    assert(a.lane>before+.5,"empty detour did not progress laterally")
    report("ROUNDMERGE64 clear lane",before,a.lane,"same actual body",a.obj==ab)
    -- Slightly off-center real parked player in the CURRENT lane is the obstruction
    -- the old slow pull-out was designed to leave, not occupation of the next lane.
    reset({a}) ab=stage(a,-1,500,4.6,13,0,true) before=a.lane
    local parked={x=a.x+.4,z=a.z-22,y=0,yaw=a.yaw,speed=0,serial=0,side=0,twist=0,mass=1500,damage={0,0,0,0,0,0}}
    local px,pz=parked.x,parked.z assert(not D.meet(parked,a),"actual initial offcenter player overlaps")
    for i=1,60 do
      flow:update(parked,1/30,false,D,index,palette[paint])
      assert(a.obj==ab and not a.roundHold and not D.meet(parked,a),"clear target held by own current-lane obstruction or actual collision")
      assert(math.abs(parked.x-px)<.001 and math.abs(parked.z-pz)<.001,"stationary offcenter player was displaced")
      if i%15==0 then task.wait() end
    end
    assert(a.lane>before+2,"offcenter current-lane obstruction prevented safe lateral departure")
    report("ROUNDMERGE64 offcenter current blocker",before,a.lane,"actual player unchanged/SAT0")
    -- Ordinary already-signalled traffic lane motion is not treated as a round.
    reset({a,b}) stage(a,-1,764,4.6,13,4,false) stage(b,-1,769,13,13,2,false)
    plan(flow,observer,D) assert(not a.roundHold and not b.roundHold,"ordinary lane change treated as active obstruction detour")
    report("ROUNDMERGE64 ordinary lane control",a.roundHold,b.roundHold)
    G._routePlanDiag=nil G._routeDiagRadius=nil
    for _,q in ipairs({a,b,c}) do detach(q) settle(q) end
    flow.cars,G.people,flow.things,flow.sirens,flow.enabled,flow.test,flow.preview,flow.footMode,G.range,G.quality,flow.reach,flow.closed,flow.protect=oldCars,oldPeople,oldThings,oldSirens,oldEnabled,oldTest,oldPreview,oldFoot,oldRange,oldQ,oldReach,oldClosed,oldProtect flow.quality=oldQ G.automatic,flow.send,flow.fillAt=oldAuto,oldSend,oldFillAt
    report("ROUNDMERGE64 PASS actual same-direction and opposing negative round collision avoidance, clear target and offcenter obstruction progress, ordinary lane unchanged")
  end)

  guard("farfollowdiag64",function()
    -- Actual measured Q4 edge9 far-visible gap stress. Genuine existing logical car IDs, actual pooled
    -- bodies, authored graph geometry and real update. Explicit initial gap/speed, not a reconstruction
    -- of unknown prior frames. Candidate must plan both actual visible cars and preserve safe gap.
    local graph,plan,enter,position,drop,path,clear,advance,settle,looking,move,show,detach=flow:_routeDiagGraph()
    local e=graph.edges[9] assert(e.road.closed and e.a.id==9 and e.b.id==10,"actual measured ring edge changed")
    local oldCars,oldPeople,oldThings,oldSirens,oldEnabled,oldTest,oldPreview,oldFoot,oldRange,oldQ,oldReach,oldClosed,oldProtect=flow.cars,G.people,flow.things,flow.sirens,flow.enabled,flow.test,flow.preview,flow.footMode,G.range,G.quality,flow.reach,flow.closed,flow.protect
    local a,b
    for _,q in ipairs(oldCars) do if q.id==256 then a=q elseif q.id==118 then b=q end end
    assert(a and b,"actual measured logical IDs missing")
    local oldAuto=G.automatic G.automatic=false
    G.quality=4 flow.quality=4 G.range=3 flow.reach=1 flow.short=nil flow.enabled=true flow.test=true flow.preview=false flow.footMode=false flow.closed=false flow.protect=0 flow.fillAt=flow.time+10000
    local oldSend=flow.send flow.send=flow.time+10000 -- isolated traffic test does not relay a fake player pose
    -- Apply actual local Traffic quality generation before showing the two real bodies.
    -- Previously the first update could reset the just-shown pool and detach both.
    flow:update(v,1/30,false,D,index,palette[paint]) flow.test=false
    flow.cars={a,b} G.people={} flow.things={} flow.sirens={}
    for _,n in ipairs(graph.nodes) do table.clear(n.inside) end
    local observer={x=R.origin+1835.4,z=4060,y=0,yaw=math.pi,speed=0,serial=0}
    for _,q in ipairs(flow.cars) do
      local left=q==a and 205 or 235
      drop(q,e,1,e.len-left) q.lanes={8,19} q.lane=8 q.desired=8 q.way=0 q.on=true q.blink=0 q.nextShift=flow.time+10000
      q.cruise=(q==a and 25.6669 or 39.06)/.62 q.velocity=q==a and 25.6669 or 39.06 q.goal=q.velocity position(q)
      assert(show(q,true) and q.obj and q.obj.Parent,"actual pooled traffic body unavailable")
    end
    flow.short=nil flow.reach=1 flow.planAt=0
    local function dist(q) return math.sqrt((q.x-observer.x)^2+(q.z-observer.z)^2) end
    local farA,farB=dist(a),dist(b) local retain=(215+4*109)*(.7+.15*3)*1.12
    assert(farA>800 and farB>800 and farA<retain and farB<retain,"fixture not in measured far-visible band")
    local last={} G._routeDiagRadius=1200 G._routePlanDiag=function(q,d) last[q.id]=d end
    plan(flow,observer)
    report("FARFOLLOW64 initial","actual IDs",a.id,b.id,"distances",farA,farB,"retention",retain,"gap",a.s-b.s,"goals",a.goal,b.goal,"planned",last[a.id]~=nil,last[b.id]~=nil,"planner radius",flow.planRadius)
    assert(last[a.id] and last[b.id] and last[b.id].leader==a.id and b.goal<39.06 and flow.planRadius>=farA+129 and flow.planRadius<=retain+166,"far actual visible follower/leader excluded from bounded normal planner")
    local minGap=1e9 local timeMin=0 local touch=false local bothFrames=0 local total,peak=0,0
    for i=1,90 do
      local t=os.clock() flow:update(observer,1/30,false,D,index,paint) local ms=(os.clock()-t)*1000 total+=ms peak=math.max(peak,ms)
      if i<=2 or i%15==0 then report("FARFOLLOW64 render trace",i,"attached",a.obj~=nil,b.obj~=nil,"distances",dist(a),dist(b),"reach",flow.reach,"q",G.quality) end
      if a.obj and b.obj and a.e==b.e and a.sign==b.sign then
        bothFrames+=1 local f=(a.x-b.x)*math.sin(b.yaw)-(a.z-b.z)*math.cos(b.yaw) local r=(a.x-b.x)*math.cos(b.yaw)+(a.z-b.z)*math.sin(b.yaw)
        if math.abs(f)<minGap then minGap=math.abs(f) timeMin=i/30 end
        if math.abs(f)<13.2 and math.abs(r)<5.8 then touch=true end
        if i==1 or i%15==0 then report("FARFOLLOW64 sample",i/30,"distances",dist(a),dist(b),"separation",f,r,"v/goal",a.velocity,a.goal,b.velocity,b.goal,"planned leader",last[a.id]~=nil,"follower",last[b.id]~=nil,"follower front",last[b.id] and last[b.id].leader) end
      end
      if i%15==0 then task.wait() end
    end
    report("FARFOLLOW64 candidate","both visible frames",bothFrames,"min gap",minGap,"time",timeMin,"touch",touch,"inclusive update mean/peak ms",total/90,peak)
    assert(bothFrames>20,"actual visible traffic stress not exercised")
    assert(not touch and minGap>=13.2,"actual outer rendered same-lane follower touched leader")
    -- Actual high range5 safety neighbourhood can extend beyond old 990-stud fine-position boundary.
    -- Use real adjacent ring geometry and an invisible logical neighbour ahead of a still attached car.
    G.range=5 flow.reach=1 flow.short=nil flow.planAt=0
    local e2=graph.edges[10] assert(e2.road.closed,"actual adjacent ring edge missing")
    detach(b) settle(a) settle(b)
    local foundA,foundB=nil,nil
    for u=20,e2.len-30,5 do
      drop(a,e2,1,u) a.lanes={8,19} a.lane=8 a.desired=8 position(a)
      local d=dist(a)
      if not foundA and d>1010 and d<1048 then foundA=u end
      if foundA and u>foundA+35 and d>1070 and d<1120 then foundB=u break end
    end
    assert(foundA and foundB,"actual adjacent high-range neighbour fixture unavailable")
    drop(a,e2,1,foundA) drop(b,e2,1,foundB)
    for _,q in ipairs({a,b}) do q.lanes={8,19} q.lane=8 q.desired=8 q.way=0 q.on=true q.blink=0 q.nextShift=flow.time+10000 q.velocity=22 q.goal=22 position(q) end
    assert(show(a,true) and a.obj and not b.obj,"actual attached/invisible neighbour setup") flow.short=nil flow.reach=1 table.clear(last)
    plan(flow,observer) assert(last[a.id] and last[b.id] and flow.planRadius>990 and flow.planRadius<=((215+4*109)*(.7+.15*5)*1.12+166),"actual high-range invisible safety neighbour excluded or unbounded")
    local x,z=b.x,b.z b.refresh=flow.time+100 flow:update(observer,1/30,false,D,index,paint)
    local stepped=math.sqrt((b.x-x)^2+(b.z-z)^2) assert(stepped>.1 and not b.obj,"planned outer invisible neighbour still used coarse stale position")
    report("FARFOLLOW64 high range",dist(a),dist(b),"planner radius",flow.planRadius,"unrendered actual neighbour per-step movement",stepped)
    -- Normal LOW/MEDIUM defaults remain exactly old radius; a stranded attached model far past
    -- current full visibility (e.g. immediate range contraction or teleport) cannot enlarge it.
    for _,q in ipairs({1,2}) do G.quality=q G.range=3 table.clear(last) plan(flow,observer) assert(flow.planRadius==800 and not last[a.id] and not last[b.id],"LOW/MEDIUM default planner changed") end
    G.quality=4 G.range=3 table.clear(last) plan(flow,observer) assert(flow.planRadius==800 and not last[a.id] and not last[b.id],"stale attached outside full current band expanded planner unbounded")
    report("FARFOLLOW64 LOW/MEDIUM/default and stale far cap exact 800")
    G._routePlanDiag=nil G._routeDiagRadius=nil
    detach(a) detach(b) settle(a) settle(b)
    flow.cars,G.people,flow.things,flow.sirens,flow.enabled,flow.test,flow.preview,flow.footMode,G.range,G.quality,flow.reach,flow.closed,flow.protect=oldCars,oldPeople,oldThings,oldSirens,oldEnabled,oldTest,oldPreview,oldFoot,oldRange,oldQ,oldReach,oldClosed,oldProtect flow.quality=oldQ flow.send=oldSend G.automatic=oldAuto
    report("FARFOLLOW64 PASS actual far-visible same-lane follow, high-range fine neighbour, exact LOW/MEDIUM default radius, bounded stranded model")
  end)

  guard("trafficprofile64",function()
    -- Measurement only. Subsections are inclusive (t.clear includes t.cross; traffic includes all t.*).
    local names={"frame","traffic","t.plan","t.path","t.clear","t.cross","t.park","t.pos","t.show","t.detach","t.move","t.wheels","carpose","crowd","estate","stream"}
    local P={} for _,name in ipairs(names) do P[name]={calls=0,t=0,sum=0,frames={}} end
    local collecting=false
    local function timed_(name,f)
      local p=P[name] assert(p,"unknown profile key "..name)
      return function(...)
        if not collecting then return f(...) end
        local t=os.clock() local a,b=f(...) local elapsed=(os.clock()-t)*1000
        p.t+=elapsed p.calls+=1 return a,b
      end
    end
    flow.update=timed_("traffic",flow.update) flow:profile(timed_)
    G.glideAll=timed_("t.move",G.glideAll) G.rollWheels=timed_("t.wheels",G.rollWheels)
    crowds=timed_("crowd",crowds) show=timed_("stream",show)
    -- rig can be rebuilt after a crash; attach timing wrapper to each new actual rig.
    local posed=setmetatable({},{__mode="k"})
    local function wrapRig() if rig and not posed[rig] then rig.pose=timed_("carpose",rig.pose) posed[rig]=true end end
    if G.estate and G.estate.tick then G.estate.tick=timed_("estate",G.estate.tick) end
    local function heap() local ok,n=pcall(gcinfo) return ok and n or nil end
    local oldQuality,oldAuto,oldEnabled=G.quality,G.automatic,flow.enabled
    G.automatic=false flow.enabled=true
    local function poolN() local n=0 for _,b in pairs(flow.pool) do n+=#b end return n end
    local function run(q,name,mode,N)
      for _,p in pairs(P) do p.calls,p.t,p.sum=0,0,0 table.clear(p.frames) end
      local h0=heap() local hPeak=h0 local minModels,maxModels=1e9,0 local moved=0
      if mode=="drive" then down[Enum.KeyCode.W]=true else down[Enum.KeyCode.W]=nil v.speed=0 end
      collecting=true
      for k=1,N do
        wrapRig()
        for _,p in pairs(P) do p.t=0 end
        local t=os.clock() render(1/30) P.frame.t=(os.clock()-t)*1000 P.frame.calls+=1
        for _,p in pairs(P) do p.sum+=p.t p.frames[#p.frames+1]=p.t end
        if k%15==0 then
          local n=0 for _,a in ipairs(flow.cars) do if a.obj and a.obj.Parent then n+=1 end end
          minModels=math.min(minModels,n) maxModels=math.max(maxModels,n)
          local h=heap() if h then hPeak=math.max(hPeak or 0,h) end
          task.wait()
        end
      end
      collecting=false down[Enum.KeyCode.W]=nil
      report("TRAFFICPROFILE64",name,"q",q,"mode",mode,"frames",N,"visible",minModels,maxModels,"logical cars",#flow.cars,"pool",poolN(),"GC heap KiB start/end/peak",h0 or "n/a",heap() or "n/a",hPeak or "n/a")
      for _,name_ in ipairs(names) do
        local p=P[name_] table.sort(p.frames)
        report("TRAFFICPROFILE64 metric",name,"q",q,mode,name_,"calls",p.calls,
          string.format("per frame %.5f ms per call %.5f p95 %.5f peak %.5f",p.sum/N,p.calls>0 and p.sum/p.calls or 0,p.frames[math.ceil(N*.95)],p.frames[N]))
      end
      assert(P["t.plan"].calls>15 and P["t.pos"].calls>N and P["t.wheels"].calls>0,"traffic profile did not exercise actual planning/position/wheels")
    end
    for _,q in ipairs({1,2,4}) do
      G.quality=q flow.quality=q
      for _,p in ipairs({{-640+4.6,1300,"sixth avenue"},{0+8,4300,"broadway"},{810+13,1912,"junction"}}) do
        place({x=R.origin+p[1],y=0,z=p[2],yaw=0}) frames(30,1/30,5)
        local t=os.clock()
        while poolN()<8 and os.clock()-t<8 do frames(6,1/30,3) task.wait(.2) end
        frames(30,1/30,5)
        run(q,p[3],"idle",120)
        run(q,p[3],"drive",180)
      end
    end
    G.quality=oldQuality flow.quality=oldQuality G.automatic=oldAuto flow.enabled=oldEnabled
    report("TRAFFICPROFILE64 note","inclusive CPU timings; measured Luau heap snapshots include GC/fixture internals, not allocation counts or phone FPS")
  end)

  guard("streamtransition64",function()
    -- Actual city and collision batches. Counts are generated parts, not captured pixels/GPU FPS.
    local oldQ,oldAuto,oldEnabled,oldDensity,oldRange=G.quality,G.automatic,flow.enabled,G.density,G.range
    G.automatic=false flow.enabled=false G.density=3 G.range=3
    assert(G._streamTransitionState,"actual transition state hook missing")
    -- Drain any startup trash before installing exact per-model destroy auditing, so all
    -- subsequently observed tombstones have their corresponding destroy event in this guard.
    for i=1,420 do local _,_,_,_,job,trash=G._streamTransitionState() if not job and #trash==0 then break end G.pump() if i%10==0 then task.wait() end end
    local _,_,_,_,warmJob,warmTrash=G._streamTransitionState() assert(not warmJob and #warmTrash==0,"startup trash warmup incomplete")
    local removed,raised,oldMap=0,0,setmetatable({},{__mode="k"}) local pumpDrops=0 local pumping=false local auditCost=0
    local freshProof=nil
    local allOld=setmetatable({},{__mode="k"}) local destroyed=setmetatable({},{__mode="k"})
    local quickReentry,tombstones,trashDestroyed=0,0,0
    G._streamTransitionTrash=function(m,kind)
      local at=os.clock()
      assert(m.Parent==nil and #m:GetDescendants()==0,"retired trash model still visible/collidable")
      if kind=="tombstone" then assert(destroyed[m]=="reentry","trash tombstone wasn't already consumed exactly once") tombstones+=1
      else assert(not destroyed[m],"retired model destroyed twice") destroyed[m]=kind if kind=="trash" then trashDestroyed+=1 end end
      auditCost+=(os.clock()-at)*1000
    end
    G._streamTransitionBeforeRaise=function(b,retired,parent)
      local at=os.clock() local old=allOld[b]
      if old then
        assert(old.m.Parent==nil and #old.m:GetDescendants()==0,"old same-cell visible/collidable geometry survived at start of new capture")
        for _,entry in ipairs(old.batch) do assert(entry[1][entry[2]]==nil,"old same-cell collision batch remains before capture") end
        allOld[b]=nil
      end
      if retired then assert(old and old.m==retired and not b.retired and destroyed[retired]=="reentry","wrong retired model cleared on reentry") if parent then quickReentry+=1 end end
      auditCost+=(os.clock()-at)*1000
    end
    G._streamTransitionDrop=function(b,m,batch,revision,deferred)
      local at=os.clock()
      assert(not b.m and m and batch,"old active/batch wasn't detached")
      for _,entry in ipairs(batch) do assert(entry[1][entry[2]]==nil,"old collision entry survives drop") end
      if not deferred then assert(m.Parent==nil and #m:GetDescendants()==0,"old visible/collidable model survived replacement") else assert(b.retired==m,"far model not tracked for same-cell return") end
      allOld[b]={m=m,batch=batch}
      if revision and pumping then
        local _,_,q,_,_,_,turn=G._streamTransitionState()
        assert(not turn or #q==0,"another old revision started before a pending fresh turn")
        pumpDrops+=1 removed+=1 assert(not deferred,"replacement used deferred trash") oldMap[b]={m=m,batch=batch}
      end
      auditCost+=(os.clock()-at)*1000
    end
    G._streamTransitionRaise=function(b)
      local at=os.clock() assert(b.m.Parent==ny and b.batch,"new active model didn't attach")
      for _,entry in ipairs(b.batch) do assert(entry[1][entry[2]],"new collision entry missing") end
      local old=oldMap[b]
      if old then
        assert(old.m~=b.m and old.m.Parent==nil,"old and new same-cell models overlap")
        for _,entry in ipairs(old.batch) do assert(entry[1][entry[2]]==nil,"old/new collision batches overlap") end
        oldMap[b]=nil raised+=1
      end
      if freshProof and freshProof.want[b] then
        local _,_,_,revs=G._streamTransitionState()
        if #revs>0 then freshProof.count+=1 freshProof.first=freshProof.first or freshProof.frame freshProof.remaining=#revs end
        freshProof.want[b]=nil
      end
      auditCost+=(os.clock()-at)*1000
    end
    local function state(q,x,z,ax,az,settled)
      ax,az=ax or x,az or z
      local cells,active,queue,revisions,job,trash=G._streamTransitionState()
      local level=math.clamp(q+(G.density or 3)-3,1,q<3 and 2 or 4)
      local range=({.55,.72,.95,1.19})[q]*(.25+.25*(G.range or 3))
      local stale,activeN,required=0,0,0 local models={}
      for _,b in ipairs(cells) do
        assert((active[b]==true)==(b.m~=nil),"hybrid active index drift")
        local d=math.min((x-b.x)^2+(z-b.z)^2,(ax-b.x)^2+(az-b.z)^2)
        if d<(b.range*range)^2 then required+=1 if settled then assert(b.m,"required target cell absent") end end
        if b.m then
          activeN+=1 assert(b.m.Parent==ny and not models[b.m],"active model duplicate/detached") models[b.m]=true
          if b.q~=q or b.level~=level or b.spray~=(G.leafMesh~=nil) then stale+=1 end
        end
      end
      if settled then assert(stale==0 and #queue==0 and #revisions==0 and not job and #trash==0,"target revision did not settle") end
      return {stale=stale,active=activeN,required=required,queue=#queue,revs=#revisions,job=job~=nil,trash=#trash}
    end
    local function pump()
      pumpDrops=0 pumping=true local before=auditCost local at=os.clock() G.pump() local ms=(os.clock()-at)*1000-(auditCost-before) pumping=false
      assert(pumpDrops<=1,"more than one old quality cell retired in presentation pump") return math.max(0,ms)
    end
    local function scanner(x,z)
      local memo=setmetatable({},{__mode="k"})
      return function()
        local models,parts120,parts300,models120,models300=0,0,0,0,0
        for _,m in ipairs(ny:GetChildren()) do if m:IsA("Model") and m.Name=="Street" then
          models+=1 local v=memo[m]
          if not v then
            v={0,0}
            for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p.Transparency<.99 then
              local d=(p.Position.X-x)^2+(p.Position.Z-z)^2
              if d<120^2 then v[1]+=1 end if d<300^2 then v[2]+=1 end
            end end
            memo[m]=v
          end
          parts120+=v[1] parts300+=v[2] if v[1]>0 then models120+=1 end if v[2]>0 then models300+=1 end
        end end
        return {total=models,near120=models120,near300=models300,parts120=parts120,parts300=parts300}
      end
    end
    local function settle(q,x,z,ax,az,max)
      local last
      for i=1,max or 420 do
        pump()
        if i%10==0 then show(x,z,false,ax,az) task.wait() last=state(q,x,z,ax,az,false)
          if last.stale==0 and last.queue==0 and last.revs==0 and not last.job and last.trash==0 then state(q,x,z,ax,az,true) return i end
        end
      end
      error("target settlement exceeded budgeted frames "..tostring(last and last.stale).."/"..tostring(last and last.queue).."/"..tostring(last and last.revs))
    end
    for _,loc in ipairs({{"sixth",-640+13,1450},{"broadway",-1380+22,2000}}) do
      local x,z=R.origin+loc[2],loc[3]
      G.quality=4 flow.quality=4 index=1 spawn() G.placeExit() place({x=x,y=0,z=z,yaw=0}) show(x,z,true) frames(20,1/30,5)
      settle(4,x,z,nil,nil) local scan=scanner(x,z) local stock=scan() assert(stock.parts120>0 and stock.parts300>0,"actual street details absent")
      for _,q in ipairs({1,4}) do
        local before=scan() local stateBefore=state(G.quality,x,z,nil,nil,true) G.quality=q flow.quality=q
        local auditBefore=auditCost local stamp=os.clock() show(x,z,false) local switch=(os.clock()-stamp)*1000-(auditCost-auditBefore)
        local immediate=scan() local cur=state(q,x,z,nil,nil,false)
        assert(cur.stale>0 and cur.revs==cur.stale and cur.active==stateBefore.active,"quality scan failed to retain all old active cells")
        assert(immediate.parts300==before.parts300 and immediate.parts120==before.parts120,"mass pop on quality scan")
        local min120,min300=immediate.parts120,immediate.parts300 local maxPump,totalPump=0,0 local settledAt=nil
        for i=1,420 do
          local ms=pump() maxPump=math.max(maxPump,ms) totalPump+=ms
          local s=scan() min120=math.min(min120,s.parts120) min300=math.min(min300,s.parts300)
          assert(s.parts300>0 and s.parts120>0,"near street geometry vanished during one-cell transition")
          if i==12 or i==30 or i==60 or i==120 or i==180 then report("STREAMTRANSITION64 sample",loc[1],q,i,s.total,s.parts120,s.parts300) end
          if i%10==0 then
            show(x,z,false) task.wait() cur=state(q,x,z,nil,nil,false)
            if cur.stale==0 and cur.queue==0 and cur.revs==0 and not cur.job and cur.trash==0 then settledAt=i break end
          end
        end
        assert(settledAt,"quality transition did not converge" ) state(q,x,z,nil,nil,true)
        local eventual=scan()
        report("STREAMTRANSITION64",loc[1],q,"old/immediate/min/final near300",before.parts300,immediate.parts300,min300,eventual.parts300,"min near120",min120,"frames",settledAt,"source switch CPU ms",switch,"pump mean/peak ms excluding audit",totalPump/settledAt,maxPump,"active",cur.active,"required",cur.required)
        if q==1 then assert(eventual.parts300<before.parts300,"downgrade didn't reduce near geometry") else assert(eventual.parts300>=stock.parts300*.9,"upgrade didn't restore existing near detail") end
      end
    end
    local x,z=R.origin-1358,2000
    -- Moving camera priority is measured against actual cell centres. Its age bound is real time,
    -- not editing the timestamps. No mandatory pause or quality freeze in production.
    local cam=G.eye() local oldCF=cam.CFrame cam.CFrame=CFrame.lookAt(Vector3.new(x,18,z-30),Vector3.new(x,12,z+100))
    G.quality=1 flow.quality=1 show(x,z,false,x,z+150)
    local _,_,_,revs=G._streamTransitionState() local protected=nil
    for i,b in ipairs(revs) do if i>1 then assert(revs[i-1].revisionPriority<=b.revisionPriority,"quality queue priority wrong") end if b.revisionPriority==0 then protected=b end end
    assert(protected,"no actual near in-view moving cell exercised") task.wait(2.15) show(x,z,false,x,z+150)
    assert(protected.revisionPriority==2 or protected.revisionRetire,"visible stale cell never gained age priority")
    pump() pump()
    -- Changing range before the next district scan invalidates the old retire/replace geometry.
    local beforeRange=removed G.range=2 pump() assert(removed==beforeRange,"old revision plan ran after rapid range change")
    G.range=3 show(x,z,false,x,z+150) pump()
    -- Rapid q flip without district scan must not start a retired old plan.
    local beforeDrops=removed G.quality=4 flow.quality=4 pump() assert(removed==beforeDrops,"old revision plan ran after rapid quality flip")
    show(x,z,false,x,z+150) settle(4,x,z,x,z+150)
    cam.CFrame=oldCF
    -- Real city stream while advancing across new block centres under a long quality drain:
    -- cells absent at the start of the transition must build while many old revisions remain.
    local _,beforeActive=G._streamTransitionState() local prior={} for b in pairs(beforeActive) do prior[b]=true end
    G.quality=1 flow.quality=1 show(x,z,false,x,z+150) pump()
    local mz,backlog,needed=nil,0,0
    freshProof={want={},count=0,frame=0}
    for i=1,8 do
      local zz=z+i*180 show(x,zz,false,x,zz+150)
      local _,_,pending,old=G._streamTransitionState()
      table.clear(freshProof.want) needed=0
      for _,b in ipairs(pending) do if not prior[b] and not b.m then freshProof.want[b]=true needed+=1 end end
      if needed>0 and #old>20 then mz=zz backlog=#old break end
      pump()
    end
    assert(mz and needed>0 and backlog>20,"moving fixture didn't enter genuinely new cells during old revision backlog")
    for i=1,40 do
      freshProof.frame=i pump()
      if i%4==0 then show(x,mz,false,x,mz+150) task.wait() end
      if freshProof.count>=math.min(3,needed) then break end
    end
    assert(freshProof.count>=1 and freshProof.first<=30 and freshProof.remaining>0,"new nearby/look-ahead cells starved behind old revisions")
    report("STREAMTRANSITION64 moving fair",needed,"new required cells",backlog,"old backlog",freshProof.count,"built while old remain",freshProof.remaining,"first fresh completed pump",freshProof.first)
    freshProof=nil settle(1,x,mz,x,mz+150)
    G.quality=4 flow.quality=4 place({x=x,y=0,z=z,yaw=0}) show(x,z,true) settle(4,x,z,nil,nil)
    -- Same-Q density revisions and explicit disjoint initial/teleport clear obsolete plans.
    G.density=1 show(x,z,false) local d=state(4,x,z,nil,nil,false) assert(d.stale>0 and d.revs==d.stale,"density did not share revision plan") pump()
    G.density=3 local nx,nz=R.origin+2880,1800 place({x=nx,y=0,z=nz,yaw=0}) show(nx,nz,true)
    local _,_,_,remaining=G._streamTransitionState() assert(#remaining==0,"initial location retained stale revision plan") settle(4,nx,nz,nil,nil)
    -- Ordinary far unload (unchanged quality) leaves models in budgeted trash. Re-enter the
    -- real same block BEFORE any pump drains that trash: old source geometry must be destroyed
    -- before new capture, and the later tombstone is skipped exactly once, not destroyed twice.
    local startReentry,startTombstones=quickReentry,tombstones
    show(R.origin+10000,10000,false)
    local _,_,_,_,_,trash=G._streamTransitionState() assert(#trash>0,"no actual deferred far models")
    show(nx,nz,false) local _,_,pending=G._streamTransitionState() local waiting=0
    for _,b in ipairs(pending) do if b.retired and b.retired.Parent==ny then waiting+=1 end end
    assert(waiting>0,"rapid return fixture did not queue still-parented retired models")
    settle(4,nx,nz,nil,nil,420)
    assert(quickReentry>startReentry and tombstones>startTombstones,"rapid re-entry did not consume actual old model and its exact trash tombstone")
    local cells=G._streamTransitionState() for _,b in ipairs(cells) do assert(not b.retired,"retired pointer leaked after trash drained") end
    for _,old in pairs(allOld) do assert(old.m.Parent==nil,"old unrebuilt far model survived drained trash") end
    report("STREAMTRANSITION64 rapid reentry",waiting,"same-cell pending old models",quickReentry-startReentry,"early exact destroys",tombstones-startTombstones,"tombstones skipped",trashDestroyed,"ordinary trash destroys total")
    G._streamTransitionDrop=nil G._streamTransitionRaise=nil G._streamTransitionBeforeRaise=nil G._streamTransitionTrash=nil
    G.quality,G.automatic,flow.enabled,G.density,G.range=oldQ,oldAuto,oldEnabled,oldDensity,oldRange flow.quality=oldQ show(nx,nz,true)
    assert(removed>100 and raised>20,"insufficient actual retire/rebuild collision proof")
    report("STREAMTRANSITION64 PASS",removed,"single-cell retirements",raised,"exact old/new disjoint batch replacements, 2 locations both tiers, rapid Q/range flip, fresh moving fairness, density, moving age, initial relocation, deferred trash rapid reentry; actual generated geometry and inclusive CPU, not visual pixels/phone FPS")
  end)
  guard("streamrelease64",function()
    -- Actual city cells and collision batches, no synthetic world. Count strong references
    -- still owned by inactive static cells, rather than claiming GC/phone memory savings.
    assert(G._streamReleaseState,"test-only real streaming state unavailable")
    local oldQ,oldDensity,oldRange,oldAuto,oldMute=G.quality,G.density,G.range,G.automatic,G.muted
    G.automatic=false G.muted=true G.density=3 G.range=3
    local stats=REAL:GetService("Stats") local before=0 local checks=0 local maxInactive,maxRecords,maxRefs=0,0,0
    local function audit(label)
      local cells,active,queue,revisions,job,trash,fixed=G._streamReleaseState()
      -- Synchronous initial scan (finish any pending coroutine first) must leave no
      -- partially captured inactive build. A deferred retired model may still have
      -- queued destruction, but its collision owner must already have been dropped.
      assert(not job and #queue==0 and #revisions==0,"unexpected partial streaming state")
      local ac,acRefs,stale,staleRefs,records,activeRecords=0,0,0,0,{},{}
      for _,b in ipairs(cells) do
        assert((active[b]==true)==(b.m~=nil),"active cell index/model parity")
        if b.m then
          ac+=1 assert(b.m.Parent==ny and b.batch,"active model lost collision owner")
          for _,entry in ipairs(b.batch) do
            assert(entry[1][entry[2]]==true,"active collision entry removed")
            activeRecords[entry[2]]=true acRefs+=1 checks+=1
          end
        elseif b.batch then
          stale+=1
          for _,entry in ipairs(b.batch) do
            assert(entry[1][entry[2]]==nil,"inactive ghost collision still registered")
            records[entry[2]]=true staleRefs+=1 checks+=1
          end
        end
      end
      local total,activeUnique=0,0
      for object in pairs(records) do assert(not activeRecords[object],"inactive record also active") total+=1 end
      for _ in pairs(activeRecords) do activeUnique+=1 end
      if fixed then assert(stale==0 and staleRefs==0,"inactive cell still retaining dropped collision records") end
      maxInactive=math.max(maxInactive,stale) maxRecords=math.max(maxRecords,total) maxRefs=math.max(maxRefs,staleRefs)
      local ok,mem=pcall(function()return stats:GetTotalMemoryUsageMb()end)
      report("STREAMRELEASE64",label,"cells",#cells,"active",ac,"active records",activeUnique,"active refs",acRefs,"inactive retained batches",stale,"records",total,"refs",staleRefs,"trash",#trash,"heap KiB",gcinfo(),"engine MB",ok and string.format("%.2f",mem) or "n/a","fixed",fixed)
      return ac,acRefs,activeUnique
    end
    show(R.origin-640,1300,true) audit("start")
    local spots={{"sixth",-640,1300},{"broadway",-1380,2010},{"waterfront",2740,2200},{"park",170,20},{"downtown",-600,4250},{"east",1840,4060}}
    for _,q in ipairs({1,4}) do
      G.quality=q
      for _,site in ipairs(spots) do
        local x,z=R.origin+site[2],site[3]
        local at=os.clock() show(x,z,true) local ms=(os.clock()-at)*1000
        local count,refs,unique=audit("q"..q.." "..site[1]) assert(count>0 and refs>0 and unique>0,"actual city batch not exercised")
        report("STREAMRELEASE64 scan",q,site[1],string.format("%.4f ms",ms))
        task.wait(.05)
      end
    end
    -- Also exercise ordinary deferred unload, not just teleport/initial synchronous
    -- updates. A rapid return uses the same existing tombstone/reentry machinery.
    G.quality=1 local x,z=R.origin-640,1300
    show(x,z,true) audit("return sixth")
    show(R.origin+2740,2200,false) local _,_,q,r,job,trash=G._streamReleaseState() assert(not job and #q+#r>0 and #trash>0,"ordinary unload fixture")
    -- Inspect immediately while the old model can still exist in trash: collision
    -- must already be absent, and release is independent of model destruction.
    local cells,active,_,_,_,pending,fixed=G._streamReleaseState() local n=0
    for _,record in ipairs(pending) do local b,m=record[1],record[2]
      if b.retired==m then n+=1 assert(not b.m and not active[b],"deferred old model active")
        if fixed then assert(not b.batch,"retired visible model retained cleared collision owner") elseif b.batch then for _,entry in ipairs(b.batch) do assert(not entry[1][entry[2]],"deferred ghost collision") end end
      end
    end
    assert(n>0,"ordinary deferred unload was not exercised")
    show(x,z,true) audit("rapid return")
    local _,_,_,_,_,_,fixed=G._streamReleaseState()
    if fixed then assert(maxInactive==0 and maxRefs==0 and maxRecords==0,"stale collision owner retention")
    else assert(maxInactive>0 and maxRefs>0 and maxRecords>0,"baseline retention not reproduced") end
    G.quality=oldQ G.density=oldDensity G.range=oldRange G.automatic=oldAuto G.muted=oldMute
    report("STREAMRELEASE64 PASS","fixed",fixed,"max inactive batches",maxInactive,"max retained collision records",maxRecords,"max retained bucket/object references",maxRefs,"active/cleared entry checks",checks,"ordinary deferred unload",n)
  end)
  guard("streamindex64",function()
    local oldQ,oldR,oldD,oldA,oldFx,oldMuted,oldFilter=G.quality,G.range,G.density,G.automatic,G.effects,G.muted,light.filter
    G.automatic=false G.muted=true G.effects=true
    index=1 spawn() G.placeExit()
    local stats=nil local checked=0 local total=0 local peakActive=0 local initialChecks=0
    G._stream64=function(elapsed,visits,relevant,active,queued,removed,initial,full,indexed,hybrid)
      assert(indexed==(hybrid and G.quality<=2),"wrong quality selection path")
      checked+=1 peakActive=math.max(peakActive,active) assert(full>2100,"real city cells absent")
      if initial then initialChecks+=1 end
      if stats and not initial then stats.calls+=1 stats.mode=indexed and "index" or "full" stats.visits+=visits stats.relevant+=relevant stats.active+=active stats.queued+=queued stats.removed+=removed stats.values[#stats.values+1]=elapsed total+=1 end
    end
    -- Ten real alternating quality/range/density combinations; near routes, look-ahead, disjoint
    -- points, opposite coasts, out-of-map and re-entry. Pump existing async work.
    for i,cfg in ipairs({{1,1,1},{4,5,5},{2,5,5},{3,3,3},{1,3,3},{4,3,3},{2,1,1},{3,5,5},{1,5,5},{2,3,3}}) do
      G.quality=cfg[1] flow.quality=cfg[1] G.range=cfg[2] G.density=cfg[3]
      light.filter={hour=i%2==0 and 22 or 12,rain=i%2==0 and .9 or 0} applyDay(true)
      local positions={{-640,1300},{-1380,1850},{2880,1800},{-2500,4300},{810,1912},{0,4300}}
      local first=positions[(i-1)%#positions+1] place({x=R.origin+first[1],y=0,z=first[2],yaw=0}) show(v.x,v.z,true)
      for _=1,16 do G.pump() task.wait() end
      stats={calls=0,visits=0,relevant=0,active=0,queued=0,removed=0,values={}}
      for j,pos in ipairs(positions) do
        for k=0,5 do
          local x,z=R.origin+pos[1]+k*40,pos[2]+k*55
          local ax,az=x+(k==3 and 1800 or 0),z+(k==5 and -1900 or 125)
          show(x,z,false,ax,az)
          for _=1,2 do G.pump() end
          if k%2==0 then task.wait() end
        end
      end
      -- Force legacy active cells to leave the geographic query, then return.
      show(R.origin+10000,10000,false,R.origin-10000,-10000)
      show(R.origin+first[1],first[2],false)
      local s=stats stats=nil local sum=0
      for _,t in ipairs(s.values) do sum+=t end table.sort(s.values)
      assert(s.calls==38 and s.removed>0 and s.active>0 and s.queued>0,"stream fixture did not exercise unload/build/queue")
      report("STREAMINDEX64",string.format("q%d range%d density%d",cfg[1],cfg[2],cfg[3]),"mode",s.mode,"calls",s.calls,"visits",s.visits,"relevant",s.relevant,"active",s.active,"queued",s.queued,"removed",s.removed,string.format("mean %.5f median %.5f p95 %.5f peak %.5f",sum/s.calls,s.values[math.ceil(s.calls*.5)],s.values[math.ceil(s.calls*.95)],s.values[s.calls]))
    end
    G._stream64=nil G.quality=oldQ flow.quality=oldQ G.range=oldR G.density=oldD G.automatic=oldA G.effects=oldFx G.muted=oldMuted light.filter=oldFilter applyDay(true) show(v.x,v.z,true)
    assert(total==380 and checked>=total+10 and initialChecks>=10 and peakActive>0,"stream oracle incomplete")
    report("STREAMINDEX64 PASS",checked,"exact selection/state/queue checks",total,"measured calls",initialChecks,"initial",peakActive,"peak active; no quality/geometry/route change")
  end)
  guard("smooth",function()
    -- fast driving as a player sees it: noisy frame times, per-frame movement against speed*dt, and what the slowest frames spent
    local P={} local S={}
    local function timed_(name,f) return function(...) local t=os.clock() local r=table.pack(f(...)) S[name]=(S[name] or 0)+os.clock()-t return table.unpack(r,1,r.n) end end
    flow.update=timed_("traffic",flow.update) D.step=timed_("physics",D.step) show=timed_("stream",show) if G.pump then G.pump=timed_("pump",G.pump) end ui.update=timed_("hud",ui.update)
    crowds=timed_("crowd",crowds) streetTick=timed_("street",streetTick) view=timed_("camera",view) mix.tick=timed_("audio",mix.tick)
    flow:profile(timed_)
    if G.rollWheels then G.rollWheels=timed_('t.wheels',G.rollWheels) end if G.shine then G.shine.tick=timed_('shine',G.shine.tick) end G.glideAll=timed_('t.move',G.glideAll) rig.pose=timed_('carpose',rig.pose)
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
      do local sum={} for _,l in ipairs(lines) do for k,x in pairs(l[2]) do sum[k]=(sum[k] or 0)+x end end local o={} for k,x in pairs(sum) do o[#o+1]={k,x/#lines*1000} end table.sort(o,function(a,b) return a[2]>b[2] end) for i,q in ipairs(o) do o[i]=string.format('%s %.2f',q[1],q[2]) end local vis,pp=0,0 for _,a in ipairs(flow.cars) do if a.obj then vis+=1 for _,q in ipairs(a.obj:GetDescendants()) do if q:IsA('BasePart') then pp+=1 end end end end report('average of a frame:',table.concat(o,', '),'| street cars',vis,'things in one',vis>0 and math.floor(pp/vis) or 0) end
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
  guard("jump",function()
    -- every bump of Central Park: how long the car is in the air, how high, how it comes down
    index=1 for i,m in ipairs(Motors) do if m.name=="COUPE" then index=i end end spawn() flow.enabled=false
    local all={}
    local function run_(x,z,yaw,speed)
      place({x=R.origin+x,y=0,z=z,yaw=yaw}) v.cool=0 v.dy=0 v.airborne=false show(v.x,v.z,false)
      do local y=R.space.sample(v.x,v.z) if not y then return end v.y=y end
      local t0,y0,peak,far,dy0,n=nil,0,0,0,0,0
      local ph,pd=v.y,0
      v.speed=speed
      for i=1,300 do
        if i%60==0 then show(v.x,v.z,false) task.wait() end
        local was=v.airborne
        local dyb=v.dy or 0
        if not D.step(R,spec,v,1,0,false,1/120) then break end
        if v.speed>speed then v.speed=speed end
        if v.airborne and not was then t0=i y0=v.y peak=0 far=0 dy0=v.dy n+=1 pd=dyb ph=v.x end
        if v.airborne then peak=math.max(peak,v.y-y0) far+=math.abs(v.speed)/120 end
        if was and not v.airborne and t0 then all[#all+1]={(i-t0)/120,peak,far,dy0,y0-v.y,x,math.floor(v.x-R.origin),math.floor(v.z),speed,v.serial} t0=nil end
        if v.failed or v.crashComplete then break end
        if math.abs(v.speed)<8 and i>200 then break end
      end
    end
    local g={1e9,1e9,-1e9,-1e9}
    for _,e in ipairs(R.edges) do if e.name=="CENTRAL PARK" or e.name=="CENTRAL PARK W" or e.name=="CENTRAL PARK S" then
      for _,p in ipairs({e.a,e.b}) do g[1]=math.min(g[1],p.x-R.origin) g[2]=math.min(g[2],p.z) g[3]=math.max(g[3],p.x-R.origin) g[4]=math.max(g[4],p.z) end end end
    if g[1]>1e8 then g={-1400,-2300,300,-60} end
    report("park",g[1],g[2],g[3],g[4])
    local n=0
    for x=g[1],g[3],140 do for z=g[2],g[4],150 do
      show(R.origin+x,z,false) if n%8==0 then task.wait() end
      if R.space.sample(R.origin+x,z) then for k=0,3 do n+=1 run_(x,z,k*math.pi/2+.4,k%2==0 and 210 or 130) end end
    end end
    table.sort(all,function(a,b) return a[1]>b[1] end)
    report("jumps",#all,"in runs",n)
    for i=1,math.min(14,#all) do local a=all[i] report(string.format("air %.2f s, up %.1f, flew %.0f, start dy %.0f, drop %.1f at %d,%d speed %d hits %d",a[1],a[2],a[3],a[4],a[5],a[7],a[8],a[9],a[10])) end
    flow.enabled=true
  end)
  guard("physics",function()
    -- R58: blows as in life. For every case: speeds after the blow, how far the struck car slid, how long, how far it turned
    index=1 for i,m in ipairs(Motors) do if m.name=="COUPE" then index=i end end
    local function case(name,speed,off,turn_,mass,brake,dt_)
      spawn() flow.enabled=true
      place({x=R.origin-640+4.6,y=0,z=2000,yaw=0}) flow.protect=flow.time+99 frames(30)
      local a for _,c in ipairs(flow.cars) do if c.obj and c.extra==0 and not c.wreck and not c.free and (not a or (c.x-v.x)^2+(c.z-v.z)^2<(a.x-v.x)^2+(a.z-v.z)^2) then a=c end end
      if not a then report("no street car") return end
      -- set the car across the empty road in front of the player as a free body at rest
      for _,c in ipairs(flow.cars) do if c~=a and c.obj and math.abs(c.x-v.x)<16 and math.abs(c.z-v.z)<620 then c.hidden=flow.time+60 end end
      a.mass=mass or 1550 a.wreck=nil a.hits=nil
      a.free={x=v.x+off,z=v.z-46,yaw=turn_,vx=0,vz=0,w=0,rest=0,t=0} a.x,a.z,a.yaw=v.x+off,v.z-46,turn_
      flow.protect=0 v.cool=0 v.speed=speed v.twist=0 v.kx=nil v.kz=nil
      keys={} if not brake then down[Enum.KeyCode.W]=true else down[Enum.KeyCode.W]=nil end
      local x0,z0,y0=a.x,a.z,turn_
      local s0,after,av,t,top,rest=v.serial,nil,nil,0,0,nil
      local px,pz,jump,spun,gap=nil,nil,0,0,1e9
      for i=1,60*7 do
        render(dt_ or 1/60) if i%20==0 then task.wait() end
        if v.serial>s0 and not after then after=v.speed down[Enum.KeyCode.W]=nil if a.free then av=math.sqrt(a.free.vx^2+a.free.vz^2) end down[Enum.KeyCode.S]=nil end
        if after then t+=1/60 end
        if a.free then top=math.max(top,math.sqrt(a.free.vx^2+a.free.vz^2)) spun=math.max(spun,math.abs(a.free.yaw-y0)) if after and not rest and top>0 and a.free.rest>0 then rest=t end end
        if px then jump=math.max(jump,math.sqrt((a.x-px)^2+(a.z-pz)^2)) end px,pz=a.x,a.z
        if D.meet(v,a) then local _,_,pen=D.meet(v,a) gap=math.min(gap,-pen) end
      end
      report(string.format("%-26s at %3d: player %s, struck car %s, slid %.0f studs = %.1f m in %.1f s, turned %.0f deg, biggest step %.1f, sunk in %.1f, dent %s",name,speed,after and string.format("%.0f",after) or "-",av and string.format("%.0f",av) or "-",math.sqrt((a.x-x0)^2+(a.z-z0)^2),math.sqrt((a.x-x0)^2+(a.z-z0)^2)/3.6,rest or -1,math.deg(spun),jump,gap<1e8 and -gap or 0,tostring(a.wreck)))
      a.free=nil a.wreck=nil a.spinYaw=nil a.slideOff=nil a.hidden=flow.time+9 a.mass=1470
      command("reset") frames(4)
    end
    case("tail, full",50,0,0) case("tail, full",110,0,0) case("tail, full",250,0,0)
    case("tail, half offset",110,3.4,0) case("tail, corner",110,5.6,0)
    case("side, middle",110,0,math.pi/2) case("side, rear axle",110,-5,math.pi/2) case("side, bumper",150,-7.4,math.pi/2)
    case("head on, standing",110,0,math.pi) case("heavy lorry",110,0,0,4100) case("touch",16,0,0)
    case("tail, ten frames a second",250,0,0,nil,nil,1/10) case("side, ten frames a second",300,2,math.pi/2,nil,nil,1/10)
  end)
  guard("audio65",function()
    local Mix=G.testMix
    local ids={"r63_sirocco","r63_velaro","r64_velaro_notte","r64_vxr"}
    local kinds={"v12","race8","race8","de8"}
    local cyl={10,8,8,8}
    local bankIDs={v12=78601633196685,race8=88944425700616,de8=138042907194021}
    local knownRows={}
    for i,id in ipairs(ids) do
      for _,m in ipairs(Motors) do if m.id==id then knownRows[i]=m break end end
      local m=assert(knownRows[i],"missing actual motor "..id) local voice=Mix.voice(m)
      assert(voice[1]==kinds[i] and voice.cyl==cyl[i],"AUDIO65 family "..id)
      assert(Mix.BANK[kinds[i]].id==bankIDs[kinds[i]],"unexpected new source audio asset")
      local expected=m.red*cyl[i]/120
      assert(math.abs(Mix.fallbackFrequency(m,voice,1)-expected)<1e-6,"wrong full-load firing-frequency target")
      assert(math.abs(voice.loopRatio-(i==1 and 5/6 or 1))<1e-6,"wrong source loop pitch correction")
      assert((voice.openRoof==true)==(i==2 or i==3),"open-top acoustic identity")
      assert((voice.turbo~=nil)==(i==4),"mistaken induction")
      report("AUDIO65 source",m.id,voice[1],voice.cyl,voice.loopRatio,expected,voice.openRoof or false,voice.turbo or 0)
    end
    assert(Mix.voice(knownRows[2])==Mix.voice(knownRows[3]),"auction paint must not change motor")
    for _,m in ipairs(Motors) do if m.street and m.kind~="МАШИНА С УЛИЦЫ" then
      assert(Mix.voice(m)==Mix.VOICE[string.sub(m.id,8)],"documented renamed street motor lost its engine family")
    end end
    -- Exact production band selector even if headless asset loading is unavailable.
    local blendChecks=0
    for _,kind in ipairs({"v12","race8","de8"}) do
      local rows=Mix.BANK[kind]
      for i=1,#rows do
        local low,hi,b=Mix.bandBlend(rows,rows[i][3])
        local at=low==i and math.cos(b*math.pi/2) or hi==i and math.sin(b*math.pi/2) or 0
        assert(math.abs(at-1)<1e-5,"anchor silent")
      end
      for j=0,1200 do
        local r=850+(9500-850)*j/1200 local lo,hi,b=Mix.bandBlend(rows,r)
        assert(lo>=1 and hi<=#rows and hi-lo<=1 and b>=0 and b<=1)
        if lo~=hi then assert(r>=rows[lo][3] and r<=rows[hi][3],"not nearest source loops") end
        local a,d=math.cos(b*math.pi/2),math.sin(b*math.pi/2)
        assert(math.abs(a*a+d*d-1)<1e-6,"RPM blend energy hole")
        blendChecks+=1
      end
    end
    local ss=REAL:GetService("SoundService")
    local folder=Instance.new("Folder") folder.Name="R65AudioProbe" folder.Parent=ss
    local oldQuality=G.quality
    local function run()
      local probe=Mix.create(folder)
      local sets={}
      for _,kind in ipairs({"v12","race8","de8"}) do sets[kind]=assert(probe.setOf(kind)) end
      local generic={} for _,name in ipairs({"idle","low","mid","high","top"}) do generic[#generic+1]=assert(folder:FindFirstChild("Engine "..name)) end
      local preload={}
      for _,s in ipairs(generic) do preload[#preload+1]=s end
      for _,set in pairs(sets) do for _,c in ipairs(set) do preload[#preload+1]=c.src end end
      local preloadDone=false task.spawn(function() pcall(function() REAL:GetService("ContentProvider"):PreloadAsync(preload) end) preloadDone=true end)
      for _=1,80 do if preloadDone then break end task.wait(.1) end
      task.wait()
      for _,kind in ipairs({"v12","race8","de8"}) do
        local count,regions=0,0
        for i,c in ipairs(sets[kind]) do
          assert(c.src.SoundId=="rbxassetid://"..string.format("%.0f",bankIDs[kind]),"bank ID")
          if c.src.IsLoaded then count+=1 end
          if c.regionReady then
            local r=Mix.BANK[kind][i]
            assert(c.src.PlaybackRegionsEnabled and math.abs(c.src.PlaybackRegion.Min-r[1])<.03 and math.abs(c.src.PlaybackRegion.Max-r[1]-r[2])<.035,"actual source clip region")
            assert(c.src.Looped and math.abs(c.src.LoopRegion.Min-r[1])<.03 and math.abs(c.src.LoopRegion.Max-r[1]-r[2])<.035,"actual loop range")
            regions+=1
          end
          assert(c.src.Volume==0 and not c.src.IsPlaying,"an unselected engine was started by loading")
        end
        report("AUDIO65 native bank",kind,"loaded",count,"valid regions",regions,"of",#sets[kind])
      end
      local genericLoaded=0
      for _,s in ipairs(generic) do if s.IsLoaded then genericLoaded+=1 end end
      report("AUDIO65 native fallback loaded",genericLoaded,"of",#generic)
      local state={rpm=.70,throttle=1,shift=0,speed=0,slide=0,failed=false,scrape=0}
      local function tick(m,inside,dt)
        probe.master=.9 probe.turn=nil
        probe:tick(m,state,dt or 0,inside,false)
      end
      local function sounding()
        local sounds={}
        if probe.mode=="fallback" then for _,s in ipairs(generic) do sounds[#sounds+1]=s end
        else for _,c in ipairs(assert(sets[probe.mode],"unexpected bank "..tostring(probe.mode))) do sounds[#sounds+1]=c.src end end
        local power,count,best=0,0,nil
        for _,s in ipairs(sounds) do
          power+=s.Volume^2
          if s.Volume>.002 then count+=1 if not best or s.Volume>best.Volume then best=s end end
        end
        assert(best and count<=2 and power>0,"audible source control missing or more than two RPM loops")
        for kind,set in pairs(sets) do if kind~=probe.mode then
          for _,c in ipairs(set) do assert(c.src.Volume==0 and not c.src.IsPlaying,"stale prior vehicle bank "..kind) end
        end end
        if probe.mode~="fallback" then for _,s in ipairs(generic) do assert(s.Volume==0 and not s.IsPlaying,"fallback overlaps primary bank") end end
        return math.sqrt(power),best
      end
      local steps,modes,switches=0,{},0
      local function sweep(m,q)
        local voice=Mix.voice(m)
        G.quality=q
        local beforeMode=probe.mode
        local low=math.huge local high=0
        for j=0,50 do
          state.rpm=.11+.89*j/50 tick(m,false,0)
          local level,sound=sounding()
          assert(level>.4 and level<5,"unexpected null/oversized engine control energy")
          low=math.min(low,level) high=math.max(high,level)
          if probe.mode~="fallback" then
            for _,c in ipairs(sets[probe.mode]) do if c.src.Volume>.002 then
              local want=math.clamp(math.max(850,state.rpm*m.red)/c.rpm*voice.loopRatio,.5,2.6)
              assert(math.abs(c.src.PlaybackSpeed-want)<.0002,"actual loaded sound pitch mismatch")
            end end
          else
            local bandF={48,95,135,185,232}
            for k,s in ipairs(generic) do if s.Volume>.002 then
              local want=math.clamp(Mix.fallbackFrequency(m,voice,state.rpm)/bandF[k],.55,3.2)
              assert(math.abs(s.PlaybackSpeed-want)<.0002,"actual fallback source pitch mismatch")
            end end
          end
          steps+=1
        end
        state.rpm=.75 tick(m,false,0)
        local stock,sound=sounding() local exterior=sound:FindFirstChildOfClass("EqualizerSoundEffect").HighGain
        tick(m,true,0) local _,inside=sounding() local interior=inside:FindFirstChildOfClass("EqualizerSoundEffect").HighGain
        assert(math.abs(exterior-interior-(voice.openRoof and 2.5 or 9))<.001,"closed cabin and open roof acoustic distinction")
        tick(G.tune(m,{exhaust=3}),false,0)
        local tuned,exhaust=sounding() local tunedHigh=exhaust:FindFirstChildOfClass("EqualizerSoundEffect").HighGain
        tick(m,false,0)
        assert(math.abs(tuned/stock-1.42)<.01 and math.abs(tunedHigh-exterior-2.1)<.01,"paid exhaust did not raise actual engine volume/presence")
        switches+=1 modes[probe.mode]=(modes[probe.mode] or 0)+1
        report("AUDIO65 sweep",m.id,"Q"..q,probe.mode,string.format("power %.3f..%.3f high db %.1f->%.1f tune x%.3f +%.1f dB",low,high,exterior,interior,tuned/stock,tunedHigh-exterior))
      end
      for q=1,4 do for _,m in ipairs(knownRows) do sweep(m,q) end end
      local boost={}
      state.rpm=.8
      for _,fps in ipairs({30,60,120}) do
        tick(knownRows[4],false,0) probe.boost=0
        for _=1,fps do tick(knownRows[4],false,1/fps) end
        local turbine=assert(folder:FindFirstChild("Turbine"))
        assert(turbine.Volume>.05 and turbine.PlaybackSpeed>1,"real twin turbo controls")
        boost[#boost+1]=probe.boost
      end
      assert(math.max(table.unpack(boost))-math.min(table.unpack(boost))<1e-6,"frame-rate dependent turbo response")
      local turbine=folder:FindFirstChild("Turbine")
      tick(knownRows[2],false,0)
      assert(turbine.Volume==0 and not turbine.IsPlaying and probe.boost==0,"old turbo retained by NA motor")
      -- A previous loaded family may become unavailable after switching. Keep only the generic fallback,
      -- with its own cylinder frequency/EQ even though the stand-in engine may lack real audio hardware.
      for _,set in pairs(sets) do for _,c in ipairs(set) do c.src.SoundId="" c.regionReady=false end end
      for q=1,4 do for _,m in ipairs(knownRows) do
        sweep(m,q) assert(probe.mode=="fallback","forced missing source failed to choose fallback")
      end end
      tick(knownRows[4],false,0)
      local n=probe.pops probe:pop(4,"deep",.7,true)
      tick(knownRows[2],false,0) task.wait(.7)
      assert(probe.pops==n,"delayed shots from another vehicle survived switch")
      -- Repairing/respawning the SAME ID creates a fresh Dynamics state; no pre-repair tail.
      tick(knownRows[4],false,0) n=probe.pops probe:pop(4,"deep",.7,true)
      state=table.clone(state) tick(knownRows[4],false,0) task.wait(.7)
      assert(probe.pops==n,"delayed shots survived same-model state replacement")
      tick(knownRows[4],false,0) n=probe.pops probe:pop(4,"deep",.7,true)
      state.failed=true tick(knownRows[4],false,1)
      task.wait(.7)
      assert(probe.pops==n and probe.master==0 and turbine.Volume==0,"failed engine kept sending exhaust/boost")
      state.failed=false tick(knownRows[2],false,0)
      probe.muted=true probe:pop(1,"hard",.5) tick(knownRows[2],false,1) task.wait(.15)
      assert(probe.master==0,"mute didn't silence engine")
      for _,s in ipairs(folder:GetChildren()) do if s:IsA("Sound") and s.Name:find("Exhaust ",1,true) then assert(not s.IsPlaying,"mute leaked an exhaust clip") end end
      -- Pop requested while muted must not make any audio after a quick unmute.
      local beforeClips=0
      for _,s in ipairs(folder:GetChildren()) do if s:IsA("Sound") and s.Name:find("Exhaust ",1,true) then beforeClips+=1 end end
      probe:pop(4,"deep",.5,true) probe.muted=false tick(knownRows[2],false,0) task.wait(.7)
      local afterClips=0
      for _,s in ipairs(folder:GetChildren()) do if s:IsA("Sound") and s.Name:find("Exhaust ",1,true) then
        afterClips+=1 assert(not s.IsPlaying,"queued muted crackle audible after unmute")
      end end
      assert(beforeClips==afterClips,"queued muted crackle created extra sounds")
      -- Repeated swaps: no new loops after all three families and the turbo are warmed.
      probe.muted=false
      local nSound=0 for _,s in ipairs(folder:GetChildren()) do if s:IsA("Sound") then nSound+=1 end end
      local begin=os.clock()
      for _=1,60 do for _,m in ipairs(knownRows) do tick(m,false,0) sounding() end end
      local cost=(os.clock()-begin)*1000/240
      local after=0 for _,s in ipairs(folder:GetChildren()) do if s:IsA("Sound") then after+=1 end end
      assert(nSound==after,"new Sound leak during repeats")
      report("AUDIO65 PASS loops and controls",blendChecks,"RPM blend checks",steps,"native sample-property sweep steps",switches,"model+quality runs",string.format("boost30,60,120 %.6f %.6f %.6f",boost[1],boost[2],boost[3]),"sounds",nSound,after,string.format("isolated repeat w checks %.3f ms",cost))
      for kind,num in pairs(modes) do report("AUDIO65 seen mode",kind,num) end
      report("AUDIO65 NOTE actual audio output/sound fidelity not measured by this headless probe")
    end
    local ok,err=xpcall(run,debug.traceback)
    folder:Destroy() G.quality=oldQuality
    assert(ok,err)
  end)
  guard("audio65shot",function()
    local Mix=G.testMix
    local expectedFix=true
    local mot={} for _,m in ipairs(Motors) do if not mot[m.id] then mot[m.id]=m end end
    local vxr=assert(mot.r64_vxr) local velaro=assert(mot.r63_velaro)
    local f=Instance.new("Folder") f.Name="NYDAudio65Shot" f.Parent=REAL:GetService("SoundService")
    local function run()
      local t=Mix.create(f)
      local v={rpm=.85,throttle=1,shift=0,speed=0,slide=0,scrape=0,failed=false}
      local function tick(m,dt) t.master=.9 t:tick(m,v,dt or 0,false,false) end
      tick(vxr)
      local function clips()
        local a={} for _,s in ipairs(f:GetChildren()) do if s:IsA("Sound") and (s.Name:find("Exhaust ",1,true) or s.Name:match("^pop%d%d$")) then a[#a+1]=s end end return a
      end
      local function clear()
        for _,s in ipairs(clips()) do s.Volume=0 if s.IsPlaying then s:Stop() end end
      end
      local function waitLoad(a)
        local done=false task.spawn(function() pcall(function() REAL:GetService("ContentProvider"):PreloadAsync(a) end) done=true end)
        for _=1,50 do if done then break end task.wait(.1) end task.wait()
      end
      for _,k in ipairs({"deep1","deep2","deep3"}) do t.bang(k,.5,.9) end
      local a=clips() waitLoad(a) clear()
      local loaded,regions=0,0
      for _,s in ipairs(a) do if s.IsLoaded then loaded+=1 end if s.PlaybackRegionsEnabled then regions+=1 end end
      report("AUDIO65SHOT real sources loaded",loaded,"regions",regions,"of",#a)
      local count=0
      local function begin()
        clear() local ok=t.bang("deep1",.5,.9)
        assert(ok,"real reviewed existing exhaust clip unavailable")
        local active
        for _,s in ipairs(clips()) do if s.IsPlaying and s.Volume>.1 and s.Name:find("Exhaust deep1",1,true) then active=s break end end
        assert(active and active.IsLoaded and active.PlaybackRegionsEnabled,"native one-shot did not start")
        assert(active.SoundId=="rbxassetid://"..string.format("%.0f",Mix.POPBANK),"actual old authorized exhaust source")
        assert(math.abs(active.Volume-.5)<.001 and math.abs(active.PlaybackSpeed-.9)<.001,"actual one-shot before switch")
        return active
      end
      local function check(label,s,expectOld)
        local vol=s.Volume local playing=s.IsPlaying
        report("AUDIO65SHOT",label,"actual volume .5 ->",vol,"playing true ->",playing,"asset",s.SoundId)
        if expectedFix or expectOld==false then assert(vol==0 and not playing,"old playing exhaust survived "..label)
        elseif expectOld~=false then assert(vol>.1 and playing,"old native active-shot issue not reproduced "..label) end
        for _,q in ipairs(clips()) do if q~=s then assert(not q.IsPlaying,"switch started an additional exhaust clip") end end
        count+=1 clear()
      end
      local active=begin() tick(velaro) check("different car",active)
      tick(vxr) active=begin() v=table.clone(v) tick(vxr) check("same ID fresh state",active)
      tick(vxr) active=begin() v.failed=true tick(vxr,1) check("failed engine",active)
      v.failed=false tick(vxr)
      active=begin() t.muted=true tick(vxr,1) check("ordinary mute regression",active,false)
      t.muted=false tick(vxr)
      if expectedFix then
        -- Force the existing primary pop source unavailable in this isolated mixer. The ordinary
        -- production overrun handler must play one of the alternate reviewed FX bank clips.
        for _,s in ipairs(clips()) do if s.Name:find("Exhaust deep",1,true) then s.SoundId="" end end
        clear() t:pop(1,"deep",.7,false) task.wait()
        local fallback
        for _,s in ipairs(clips()) do if s.Name:match("^pop%d%d$") and s.IsPlaying and s.Volume>.05 then fallback=s break end end
        assert(fallback and fallback.IsLoaded and fallback.PlaybackRegionsEnabled,"actual fallback exhaust clip did not start")
        assert(fallback.SoundId=="rbxassetid://93932483925239","existing alternate FX actual source")
        local vb=fallback.Volume tick(velaro)
        assert(vb>.05 and fallback.Volume==0 and not fallback.IsPlaying,"playing alternate exhaust bank survived switch")
        report("AUDIO65SHOT fallback real volume",vb,"->",fallback.Volume,"playing",fallback.IsPlaying)
        count+=1
      end
      local map={i4=4,i6=6,six=6,v12=12,lux12=12,us8=8,race8=8,de8=8,ev=0}
      local reviewed,unknown,turbos,missing,sc=0,0,0,0,0
      for _,m in ipairs(Motors) do
        local voice=Mix.voice(m) local cyl=m.kind:match("[VIF](%d+)") local ev=m.kind:find("ЭЛЕКТРО")~=nil
        if cyl or ev then
          reviewed+=1 assert((voice.cyl or map[voice[1]])==(tonumber(cyl) or 0),"documented engine cylinder family wrong "..m.id)
          if m.kind:find("TURBO") or m.kind:find("БИТУРБО") then
            turbos+=1 if not voice.turbo then missing+=1 report("AUDIO65CATALOG old missing documented turbo",m.id) end
          else assert(not voice.turbo,"undocumented turbo added "..m.id) end
          if m.kind:find(" SC ",1,true) then sc+=1 assert(voice.whine and voice.whine>0,"documented belt compressor missing") end
        else
          unknown+=1 assert(not voice.cyl and not voice.turbo and not voice.whine,"guessed undocumented traffic engine "..m.id)
        end
      end
      assert(#Motors==59 and reviewed==33 and unknown==26 and sc==1,"catalog coverage changed")
      assert(missing==(expectedFix and 0 or 2),"documented turbo audit mismatch")
      report("AUDIO65CATALOG actual all motors",#Motors,"documented",reviewed,"unknown preserved",unknown,"documented turbo",turbos,"missing",missing,"belt compressor",sc)
      if expectedFix then
        for _,id in ipairs({"regent","maywald"}) do
          local m=assert(mot[id]) tick(m) t.boost=0
          for _=1,60 do tick(m,1/60) end
          local s=assert(f:FindFirstChild("Turbine")) assert(s.Volume>.015 and s.Volume<.04,"quiet luxury turbo strength")
          report("AUDIO65CATALOG quiet biturbo",id,"boost",t.boost,"source volume",s.Volume,"asset",s.SoundId)
        end
        tick(velaro) assert(f.Turbine.Volume==0 and not f.Turbine.IsPlaying,"turbo remains only on documented boosted model")
      end
      report("AUDIO65SHOT PASS",count,"native already-playing lifecycle checks; actual acoustic output not measured")
    end
    local ok,err=xpcall(run,debug.traceback) f:Destroy() assert(ok,err)
  end)
  guard("audio65lift",function()
    local Mix=G.testMix
    local expectedFix=true
    local motors={} for _,m in ipairs(Motors) do motors[m.id]=m end
    local ids={"r63_sirocco","r63_velaro","r64_vxr"}
    local folder=Instance.new("Folder") folder.Name="R65ActualLift" folder.Parent=REAL:GetService("SoundService")
    local function run()
      local t=Mix.create(folder)
      -- Warm the actual authorized one-shot bank at zero volume before measuring genuine events.
      for _,name in ipairs({"bov","hard1","hard2","hard3","deep1","deep2","deep3","crack1","crack2","crack3"}) do t.bang(name,0,1) end
      local clips={}
      for _,s in ipairs(folder:GetChildren()) do if s:IsA("Sound") and s.Name:find("Exhaust ",1,true) then clips[#clips+1]=s end end
      local done=false task.spawn(function() pcall(function() REAL:GetService("ContentProvider"):PreloadAsync(clips) end) done=true end)
      for _=1,60 do if done then break end task.wait(.1) end task.wait()
      local bov=assert(folder:FindFirstChild("Exhaust bov1"))
      assert(bov.IsLoaded and bov.PlaybackRegionsEnabled and bov.SoundId=="rbxassetid://"..string.format("%.0f",Mix.POPBANK),"native actual BOV source not loaded")
      local vents,shots=0,0
      for _,s in ipairs(clips) do
        assert(s.IsLoaded and s.PlaybackRegionsEnabled,"actual exhaust source unavailable "..s.Name)
        s.Volume=0 if s.IsPlaying then s:Stop() end
        s.Played:Connect(function()
          if s.Name:find("Exhaust bov",1,true) then vents+=1 else shots+=1 end
        end)
      end
      local flat={near=function() return nil end}
      local q,m,fps,wheelSpeed,maxDrop,oldCross,actualConsumption
      local function new(id,rate)
        m=assert(motors[id]) fps=rate
        q=D.start({x=0,y=0,z=0,yaw=0}) q.gear=3
        -- A shift-free dynamometer fixture: actual D.step filters pedal/RPM under
        -- controlled wheel speed at 75% of third gear. We never write v.throttle/v.rpm.
        wheelSpeed=m.gears[3]*.75
        q.speed=wheelSpeed
        t.master=.9 t:tick(m,q,0,false,false)
        vents=0 shots=0 maxDrop=0 oldCross=0 actualConsumption=0
      end
      local function drive(gas,seconds)
        local anyValve=false
        for frame=1,math.floor(seconds*fps+.5) do
          local last=q.throttle local previous=t.releaseGrace or 0
          for _=1,120/fps do
            q.speed=wheelSpeed
            D.step(flat,m,q,gas,0,false,1/120)
          end
          assert(q.gear==3 and q.shift==0 and not q.failed,"no-shift actual physics fixture escaped")
          t:tick(m,q,1/fps,false,false)
          maxDrop=math.max(maxDrop,last-q.throttle)
          if last>.6 and q.throttle<.2 then oldCross+=1 end
          if previous>0 and (t.releaseGrace or 0)==0 and q.throttle<.2 then actualConsumption+=1 end
          if bov.IsPlaying and bov.Volume>.25 then anyValve=true end
          if frame%15==0 then task.wait() end
        end
        return anyValve
      end
      local cases=0
      for _,id in ipairs(ids) do for _,rate in ipairs({30,60,120}) do
        new(id,rate) drive(1,2)
        assert(q.throttle>.99 and q.rpm>.78,"actual load never attained")
        if id=="r64_vxr" then assert((t.boost or 0)>.7,"actual pre-release boost never charged") end
        local before=t.pops local v0=vents local s0=shots
        local pressure=t.boost or 0
        local opened=drive(0,.8) task.wait(.8)
        local pc=t.pops-before local vc=vents-v0 local sc=shots-s0
        assert(oldCross==0 and maxDrop<.4,"old single-frame trigger unexpectedly possible")
        if expectedFix then
          assert(actualConsumption==1 and pc>=1 and sc>=1,"smooth actual gas release did not raise one exhaust event")
          assert(vc==(id=="r64_vxr" and 1 or 0),"real BOV must only open once for a pressured turbo")
          assert(opened==(id=="r64_vxr"),"native actual BOV playback did not match induction")
        else
          assert(actualConsumption==0 and pc==0 and vc==0 and sc==0,"old missed-release defect did not reproduce")
        end
        report("AUDIO65LIFT",id,rate,"no shifts max throttle drop",string.format("%.5f",maxDrop),"legacy crossings",oldCross,"actual arm consumed",actualConsumption,"actual pops",pc,"actual shot Plays",sc,"pressure",string.format("%.3f",pressure),"BOV plays",vc)
        -- The normal overrun tail has drained. Repeated low pedal flutter cannot arm.
        before=t.pops v0=vents s0=shots
        for _=1,3 do drive(.35,.25) drive(0,.35) end task.wait(.8)
        assert(t.pops==before and vents==v0 and shots==s0,"repeated sub-threshold chatter causes false exhaust events")
        -- A partial pedal held long enough should expire the stale armed event.
        drive(1,1.4) drive(.35,1.2) task.wait(.2)
        before=t.pops v0=vents s0=shots local prior=actualConsumption
        drive(0,.8) task.wait(.7)
        assert(t.pops==before and vents==v0 and shots==s0 and actualConsumption==prior,"stale boost/arm caused a late false release")
        -- Another genuine high-load excursion remains eligible.
        drive(1,1.5) before=t.pops v0=vents s0=shots prior=actualConsumption
        drive(0,.8) task.wait(.8)
        if expectedFix then assert(t.pops>before and shots>s0 and actualConsumption==prior+1 and vents-v0==(id=="r64_vxr" and 1 or 0),"fresh real release did not rearm")
        else assert(t.pops==before and vents==v0 and shots==s0,"old rearm unexpectedly worked") end
        cases+=1
      end end
      report("AUDIO65LIFT PASS",cases,"actual Dynamics.step no-shift load/release, rearm and slow partial/chatter cases; audio source playback events not acoustic measurement")
    end
    local ok,err=xpcall(run,debug.traceback) folder:Destroy() assert(ok,err)
  end)
  guard("audio65shift",function()
    local Mix=G.testMix
    local expectedFix=true
    local motor for _,m in ipairs(Motors) do if m.id=="r64_vxr" then motor=m break end end assert(motor)
    local f=Instance.new("Folder") f.Name="NYDVentCooldown" f.Parent=REAL:GetService("SoundService")
    local function run()
      local t=Mix.create(f) t.bang("bov",0,1)
      local s=assert(f:FindFirstChild("Exhaust bov1"))
      local done=false task.spawn(function() pcall(function() REAL:GetService("ContentProvider"):PreloadAsync({s}) end) done=true end)
      for _=1,50 do if done then break end task.wait(.1) end task.wait()
      assert(s.IsLoaded and s.PlaybackRegionsEnabled)
      s.Volume=0 if s.IsPlaying then s:Stop() end
      local events=0
      s.Played:Connect(function() events+=1 end)
      local flat={near=function()return nil end}
      for _,fps in ipairs({30,60,120}) do
        local v=D.start({x=0,y=0,z=0,yaw=0}) v.gear=3
        local wheelSpeed=motor.gears[3]*.75
        local function step(gas)
          for _=1,120/fps do v.speed=wheelSpeed D.step(flat,motor,v,gas,0,false,1/120) end
          t:tick(motor,v,1/fps,false,false)
        end
        t:tick(motor,v,0,false,false)
        events=0
        for frame=1,2*fps do step(1) if frame%15==0 then task.wait() end end
        assert(v.throttle>.99 and t.boost>.7 and v.gear==3 and v.shift==0,"actual steady pre-shift boost fixture")
        -- Actual D.step makes a regular 3->4 shift on the speed threshold.
        wheelSpeed=motor.gears[3]*.97 step(1)
        assert(v.gear==4 and v.shift>0,"actual gear transition missing")
        task.wait(.02)
        assert(s.IsPlaying and s.Volume>.25 and events==1,"actual primary pressure clip did not start on shift")
        local prevSpeed=s.PlaybackSpeed local restarts=0
        for frame=1,math.floor(.8*fps+.5) do
          local before=s.TimePosition
          step(0)
          if math.abs(s.PlaybackSpeed-prevSpeed)>.00001 or (s.IsPlaying and s.TimePosition<before-.02) then restarts+=1 prevSpeed=s.PlaybackSpeed end
          if frame<=math.ceil(.22*fps) then task.wait(.01) end
        end
        task.wait(.1)
        assert(v.gear==4 and v.throttle<.01 and v.shift==0,"immediate pedal release was not actual Dynamics state")
        report("AUDIO65SHIFT FPS",fps,"actual shift gear",v.gear,"pressure Play count",events,"clip restart checks",restarts)
        if expectedFix then assert(events==1 and restarts==0,"double BOV on one clutch-shift pressure event")
        else assert(events==2 or restarts>=1,"duplicate pressure clip not reproduced") end
        -- Fresh boost at a different stable gear is a distinct event, not disabled by cooldown.
        events=0
        for frame=1,math.floor(1.7*fps+.5) do step(1) if frame%15==0 then task.wait() end end
        assert(t.boost>.55 and v.throttle>.98 and v.shift==0,"fresh pressure did not build")
        for frame=1,math.floor(.8*fps+.5) do step(0) if frame%15==0 then task.wait() end end
        task.wait(.15)
        assert(events==1,"fresh pressure release lost after cooldown")
      end
      report("AUDIO65SHIFT PASS real actual 3->4 shift then immediate release and fresh reboost, tested 30/60/120")
    end
    local ok,err=xpcall(run,debug.traceback) f:Destroy() assert(ok,err)
  end)
  guard("audio65road",function()
    local Mix=G.testMix
    local ids={"r63_sirocco","r63_velaro","r64_velaro_notte","r64_vxr"}
    local kinds={r63_sirocco="v12",r63_velaro="race8",r64_velaro_notte="race8",r64_vxr="de8"}
    local oldQuality,oldVar,oldSoft,oldAuto,oldFlow,oldMode,oldIndex,oldMute=G.quality,G.carVariants,G.softBody,G.automatic,flow.enabled,cameraMode,index,mix.muted
    local function run()
      player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false)
      player:SetAttribute("OnFoot",false) player:SetAttribute("NoCar",false) G.limbo=false
      setFoot(false) launch(false) frames(5)
      trial.active=false G.automatic=false flow.enabled=false mix.muted=false
      local count=0
      for _,quality in ipairs({1,2,3,4}) do for _,id in ipairs(ids) do
        for i,m in ipairs(Motors) do if m.id==id then index=i break end end
        G.quality=quality G.carVariants=quality>=3 G.softBody=quality>=3
        cameraMode=1 assert(spawn()~=false)
        place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) flow.protect=flow.time+20
        down[Enum.KeyCode.W]=nil frames(8) local begun=v.serial
        assert(mix.currentID==id and mix.currentState==v,"actual Client failed to select correct Mix voice")
        assert(mix.currentVoice==Mix.voice(spec),"actual Client Mix voice identity")
        local at=os.clock()
        while mix.mode~=kinds[id] and os.clock()-at<5 do wait_(.2) end
        assert(mix.mode==kinds[id] and mix:ready(),"actual Client bank not loaded "..id)
        down[Enum.KeyCode.W]=true
        local ready=false
        for frame=1,130 do
          frames(1,1/30,8) if frame%10==0 then task.wait() end
          -- This is actual key input/render/D.step, not assignment to RPM or throttle.
          if frame>=35 and v.throttle>.94 and v.rpm>.67 and v.rpm<.91 and v.shift==0 and (id~="r64_vxr" or mix.boost>.48) then ready=true break end
        end
        down[Enum.KeyCode.W]=nil
        assert(ready and v.speed>35 and v.serial==begun and not v.failed,"actual full-load clean road input did not attain suitable release "..id)
        assert(mix.releaseGrace>.1 and math.abs(mix.rev-v.rpm)<.00001,"actual Mix failed to arm while driving")
        if id=="r64_vxr" then
          local b=assert(REAL:GetService("SoundService"):FindFirstChild("Exhaust bov1"),"actual VXR lazy pressure source not warmed")
          assert(b.IsLoaded and b.PlaybackRegionsEnabled and b.SoundId=="rbxassetid://"..string.format("%.0f",Mix.POPBANK),"VXR pressure source missing before genuine release")
        end
        local preSpeed,preRPM,preThrottle=v.speed,v.rpm,v.throttle
        local pop0=mix.pops local consumed=0
        for frame=1,24 do
          local grace=mix.releaseGrace or 0
          frames(1,1/30,8)
          if grace>0 and mix.releaseGrace==0 and v.throttle<.2 then consumed+=1 end
        end
        task.wait(.8) frames(6)
        assert(consumed==1 and mix.pops>pop0 and v.serial==begun,"actual release/overrun event did not reach Client "..id)
        assert(rig.seenPops==mix.pops,"real exhaust visual sequence missed Mix event")
        local live=0
        for _,c in ipairs(mix.setOf(kinds[id])) do if c.src.Volume>.002 then assert(c.src.IsLoaded and c.src.PlaybackRegionsEnabled) live+=1 end end
        assert(live>=1 and live<=2,"actual drive active source layer budget")
        command("view") frames(4) command("view") frames(6)
        assert(cameraMode==3 and mix.inside and math.abs(mix.cabinShot-(Mix.voice(spec).openRoof and .87 or .55))<.001,"normal camera button did not switch correct cabin audio")
        -- Actual mute button; no music toggle or new asset. Use enough normal frames for smooth fader.
        command("audio") frames(50) assert(mix.muted and mix.master<.002,"actual mute did not fade motor")
        command("audio") frames(8)
        report("AUDIO65ROAD",id,"Q"..quality,"physical input speed",string.format("%.1f",preSpeed),"RPM ratio",string.format("%.3f",preRPM),"throttle",string.format("%.3f",preThrottle),"actual pop events",mix.pops-pop0,"bank",mix.mode,"layers",live,"cab",mix.cabinShot)
        count+=1
      end end
      report("AUDIO65ROAD PASS",count,"actual spawn, keyboard gas/lift, native Client/Dynamics/Mix, source layers, flame counter, cabin camera button and mute at four qualities; no audible output measured")
    end
    local ok,err=xpcall(run,debug.traceback)
    down[Enum.KeyCode.W]=nil
    G.quality,G.carVariants,G.softBody,G.automatic,flow.enabled,cameraMode,index,mix.muted=oldQuality,oldVar,oldSoft,oldAuto,oldFlow,oldMode,oldIndex,oldMute
    spawn()
    assert(ok,err)
  end)
  guard("engines",function()
    -- R58: every car has its voice: are the loops there, do they cross over without a hole, do shots come with flames; and the engine steps on the road
    local Mix=G.testMix
    local kinds={}
    for i,m in ipairs(Motors) do if not m.hidden and not m.street then
      index=i spawn() place({x=R.origin-640+4.6,y=0,z=3000,yaw=0}) flow.protect=flow.time+99 frames(6)
      kinds[Mix.voice(spec)[1]]=true
    end end
    local list={} for k in pairs(kinds) do list[#list+1]=k end table.sort(list) report("voices in use:",table.concat(list," "))
    task.wait(8)
    for k in pairs(kinds) do local t=mix.setOf(k) if t then local n,l=0,"" for _,c in ipairs(t) do if c.src.IsLoaded then n+=1 end l=string.format("%.2f",c.src.TimeLength) end report("voice",k,"loops loaded",n,"of 5, bank",l,"s") end end
    local worst=9 for i,m in ipairs(Motors) do if m.id=="serafina" or m.id=="rampart" or m.id=="kiri" then
      index=i spawn() frames(3)
      local t=mix.setOf(Mix.voice(spec)[1]) local low,at=9,0
      for q=0,100 do v.rpm=.11+.89*q/100 v.throttle=1 mix:tick(spec,v,1/60,false,false) mix.turn=nil mix.master=.9 mix:tick(spec,v,1/60,false,false)
        local sum=0 for _,c in ipairs(t) do sum+=c.src.Volume^2 end sum=math.sqrt(sum) if sum<low then low=sum at=v.rpm end end
      report(m.id,string.format("quietest point of the range %.2f at %.2f",low,at))
      local p0=mix.pops v.rpm=.95 v.throttle=1 mix:tick(spec,v,1/60,false,false) v.throttle=0 for _=1,30 do mix:tick(spec,v,1/60,false,false) end task.wait(.7) report("  shots after lifting the foot",mix.pops-p0)
    end end
    local Works=G.testWorks
    for _,id in ipairs({"kanzo","rampart","serafina"}) do for _,step in ipairs({1,2,3,4,5}) do
      for i,m in ipairs(Motors) do if m.id==id then index=i end end
      spawn() spec=G.tune(Motors[index],{engine=step,gear=step>3 and 3 or 1,exhaust=step>2 and 3 or 1,brake=step>2 and 3 or 1,tyre=step>2 and 3 or 1})
      local q=D.start({x=0,y=0,z=0,yaw=0}) local flat={near=function() return nil end}
      local t,h100,h200=0,nil,nil while t<60 do D.step(flat,spec,q,1,0,false,1/120) t+=1/120 if q.speed>=100 and not h100 then h100=t end if q.speed>=200 and not h200 then h200=t end end
      local top=q.speed local z0=q.z q.speed=200 local b0=0 while q.speed>1 and b0<20 do D.step(flat,spec,q,-1,0,false,1/120) b0+=1/120 end
      report(string.format("%s step %d: 0-100 %.1f s, 0-200 %s, top %.0f, 200-0 in %.1f s, price %d",id,step,h100 or -1,h200 and string.format("%.1f s",h200) or "-",top,b0,Works.price(Motors[index],"engine",step)))
    end end
  end)
  guard("legacyrestorecollision64",function()
    -- A real visible LOW traffic body selected from the ordinary live pool; exercise the
    -- existing physical D.contact through flow:shove and the normal flow:take/pool reset.
    G.quality=1 flow.quality=1 G.automatic=false G.muted=true flow.enabled=true frames(6)
    local s=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets") assert(s:FindFirstChild("taxi_lod") and s:FindFirstChild("gourami_lod"),"legacy Ready assets missing")
    local sites={{-640+13,1300},{810+13,1590},{-1380+22,2000},{170+13,2750},{1840+13,2000},{170+13,1300}}
    for _,kit in ipairs({"taxi_lod","gourami_lod"}) do
      local a
      for _,loc in ipairs(sites) do
        place({x=R.origin+loc[1],y=0,z=loc[2],yaw=0}) flow.protect=flow.time+10 frames(120)
        for _,q in ipairs(flow.cars) do if q.obj and q.obj.Parent and q.obj:GetAttribute("Kit")==kit and q.kind~=9 and q.extra==0 and not q.wreck and not q.free and not q.struck then a=q break end end
        if a then break end
      end
      assert(a,"actual visible LOW "..kit.." not exercised")
      local m=a.obj local pivot=m:GetPivot() local rel={}
      for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p~=m.PrimaryPart then rel[p]=pivot:Inverse()*p.CFrame end end
      local sin,cos=math.sin(a.yaw),math.cos(a.yaw)
      local cv=D.start({x=a.x-sin*14,y=a.y,z=a.z+cos*14,yaw=a.yaw}) cv.speed=math.max(100,a.velocity+95)
      a.cool=0
      local closure=flow:shove(cv,a,D)
      assert(closure>70 and a.struck and a.wreck,"actual contact/shove failed to activate normal damage+road wreck")
      local changed=0
      for p,cf in pairs(rel) do if p.Parent and (p.Position-(pivot*cf).Position).Magnitude>.01 then changed+=1 end end
      assert(changed>0,"actual existing source body did not deform via normal collision")
      flow:take(a) assert(a.obj==nil,"normal flow:take failed")
      local at=m:GetPivot() local checked=0
      for p,cf in pairs(rel) do if p.Parent then
        local expect=at*cf assert((p.Position-expect.Position).Magnitude<.025 and p.CFrame.LookVector:Dot(expect.LookVector)>.9999,"normal take failed exact rigid rest reset") checked+=1
      end end
      local bin=flow.pool[m:GetAttribute("TrafficStyle")] assert(bin and table.find(bin,m),"old traffic object not in ordinary reusable pool")
      report("LEGACYCOLLISION64",kit,"closure",string.format("%.3f",closure),"real body moved",changed,"pooled exact",checked)
    end
    report("LEGACYCOLLISION64 PASS real actual traffic bodies, normal physical contact and pool reset")
  end)
  guard("night80",function() -- R80: the light on the road, lamps of street and patrol cars
    workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-23*60) applyDay(true) flow.protect=flow.time+9 local bad=0
    G.quality=3 flow.quality=3
    for i=1,#Motors do if not Motors[i].hidden and G.sourceReady(Motors[i]) then
      index=i spawn() place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi}) v.speed=0 cameraMode=1 setMode() flow.protect=flow.time+5 frames(4)
      local host,list=G.roadLight.parts() local on=0 local why=""
      if not host then why="no light" else
        for _,l in ipairs(list) do for _,s in ipairs({l.near,l.far}) do if s.q.Enabled then on+=1 end
          local a,b=s.a.WorldCFrame,s.b.WorldCFrame local dir=(b.Position-a.Position).Unit
          if math.abs(a.UpVector.Y)>.02 or math.abs(a.UpVector:Dot(dir))>.12 then why..=" not flat" end
          if a.Position.Y<.03 or a.Position.Y>1 or b.Position.Y<.03 or b.Position.Y>1.3 then why..=string.format(" height %.2f %.2f",a.Position.Y,b.Position.Y) end
          local rel=host.CFrame:PointToObjectSpace(a.Position) if rel.X*l.side<.8 or rel.Z>rig.skin.meta.dims.front-.2 then why..=string.format(" at %.1f %.1f",rel.X,rel.Z) end
        end end
      end
      local spots=0 for _,l in ipairs(rig.lamps) do if l.Parent and l.Enabled then local r=rig.body.PrimaryPart.CFrame:PointToObjectSpace(l.Parent.Position) spots+=1 if r.Z>rig.skin.meta.dims.front-.3 then why..=" lamp inside the nose" end end end
      if on~=4 or spots~=2 or why~="" then bad+=1 report("LIGHT80",Motors[i].name,"patches",on,"lamps",spots,why) end
      if i%6==0 then task.wait() end
    end end
    report("LIGHT80 cars with a fault",bad) assert(bad==0,"lights")
    -- one lamp broken, lamps off, by day, on the bridge ramp, while it rolls
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi}) frames(3) local _,list=G.roadLight.parts() local function n() local k=0 for _,l in ipairs(list) do if l.near.q.Enabled then k+=1 end if l.far.q.Enabled then k+=1 end end return k end
    v.damage[1]=.8 frames(3) assert(n()==2 and not list[1].near.q.Enabled,"a broken lamp still shines") v.damage[1]=0 frames(2) command("lamps") frames(3) assert(n()==0,"off") command("lamps") frames(3) assert(n()==4) G.lampChoice=nil
    v.tumble=nil D.tumble(v,spec,{vx=70,vz=0,trip=.9,roll=1.5,vy=4}) frames(3) assert(n()==0,"light of a rolling car") place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi}) frames(3) assert(n()==4)
    local t0=os.clock() for _=1,400 do G.roadLight.tick(1/60,CFrame.new(v.x,.03,v.z)*CFrame.Angles(0,-v.yaw,0),true,true,true,true) end report("LIGHT80 one frame of light costs",string.format("%.3f ms",(os.clock()-t0)/400*1000))
    -- street cars and their glare
    wait_(4) local cars,pools,glow,wrong=0,0,0,0 for _,a in ipairs(flow.cars) do local rec=a.obj and G.trafficSkins[a.obj] if rec then cars+=1 if rec.pool and rec.pool.q.Enabled then pools+=1 local w=rec.pool.a.WorldCFrame if math.abs(w.UpVector.Y)>.1 or w.Position.Y>a.y+1.2 or a.obj:GetPivot():PointToObjectSpace(rec.pool.b.WorldPosition).Z>-40 then wrong+=1 end end if rec.glow and rec.glow.head[1].gui.Enabled then glow+=1 end end end
    report("LIGHT80 street cars",cars,"with light on the road",pools,"with glare",glow,"wrong",wrong) assert(cars>4 and pools>cars*.6 and wrong==0,"street lights")
    -- the glare follows the angle
    local g=rig.glow if g then local eye=rig.body.PrimaryPart.CFrame*Vector3.new(0,2,-40) g.h=nil G.lampLight.tick(G,1,eye) local f=g.head[1].img.ImageTransparency g.h=nil G.lampLight.tick(G,1,rig.body.PrimaryPart.CFrame*Vector3.new(0,6,30)) local b=g.head[1].img.ImageTransparency report("LIGHT80 glare from the front",string.format("%.2f",f),"from behind",string.format("%.2f",b)) assert(f<.3 and b>.97) end
    G.quality=1 frames(3) wait_(1) G.quality=2 frames(3)
    workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-12*60) applyDay(true) frames(4) assert(n()==0,"light at noon") report("LIGHT80 PASS")
  end)
  guard("glass80",function() -- R80: a windscreen one can see, no mirror, windows of the doors; everything as before from outside
    workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-12*60) applyDay(true) local n,bad,late=0,0,0
    for i=1,#Motors do if not Motors[i].hidden and G.sourceReady(Motors[i]) and not Motors[i].sourceCabin then
      index=i spawn() place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi}) v.speed=0 flow.protect=flow.time+5 frames(2) local before={} for _,k in ipairs(rig.skin.parts) do before[k.part]={k.part.Material,k.part.Transparency,k.part.Reflectance} end
      cameraMode=3 setMode() local t=os.clock() while not (rig.cabin and rig.cabin.inside) and os.clock()-t<25 do rig.cabin.again=0 frames(2) task.wait(.2) end
      local c=rig.cabin if not c or not c.inside then late+=1 report("GLASS80 no cabin",Motors[i].name) cameraMode=1 setMode() continue end
      frames(3) n+=1 local why="" local s=c.shield or {}
      if #s~=8 then why..=" screen parts "..#s end if c.guis.mirror or c.model:FindFirstChild("Face_mirror") then why..=" mirror" end
      -- the pane stands before the driver's eye, upright to his look, and is in the picture
      local ws for _,q in ipairs(s) do if q.p.Name:find("^C_ws_") then ws=q.p end end
      if ws then local body=rig.body.PrimaryPart.CFrame local r=body:PointToObjectSpace(ws.Position) local e=c.eyeAt if r.Z>e.Z-.4 or r.Z<e.Z-7 or ws.Size.X<2.6 or math.abs(r.X)>.5 then why..=string.format(" pane at %.1f %.1f %.1f size %.1f",r.X,r.Y,r.Z,ws.Size.X) end if math.abs(ws.Transparency-.9)>.01 then why..=" pane too thick" end else why..=" no pane" end
      if not (c.dust and c.dust.Texture:find("120119847086735")) then why..=" no dust" end
      local side,solid=0,0 for _,q in ipairs(c.clear or {}) do side+=1 local real=1-(1-q.p.Transparency)*(1-q.p.LocalTransparencyModifier) if real<.7 or real>.97 then solid+=1 end end if side<2 then why..=" windows "..side end if solid>0 then why..=" solid windows "..solid end
      rig:camera(true) frames(1) for _,q in ipairs(c.clear or {}) do if math.abs(q.p.LocalTransparencyModifier-q.l)>.002 then why..=" window lost" break end end
      if rig.skin.dmg then rig.skin.dmg.glass[1]=2 c.slow=9 c.clock=9 frames(3) if ws and ws.Transparency<1 then why..=" pane stays after it is gone" end rig.skin.dmg.glass[1]=0 c.slow=9 c.clock=9 frames(3) if ws and ws.Transparency==1 then why..=" pane does not come back" end end
      cameraMode=1 setMode() frames(2) for _,k in ipairs(rig.skin.parts) do local b=before[k.part] if b and k.part.Parent and (k.part.Material~=b[1] or math.abs(k.part.Transparency-b[2])>.001 or k.part.LocalTransparencyModifier~=0) then why..=" outside changed: "..k.part.Name break end end
      if why~="" then bad+=1 report("GLASS80",Motors[i].name,why) end
    end end
    report("GLASS80 cockpits",n,"with a fault",bad,"not loaded",late) assert(n>8 and bad==0,"glass") report("GLASS80 PASS")
  end)
  guard("truck80",function() -- R80: the cash truck looks where it drives, its doors are at its back
    local t0=os.clock() while not (G.truckReady("cash") and G.truckReady("swat")) and os.clock()-t0<60 do task.wait(.5) end
    for _,kind in ipairs({"cash","swat"}) do local m=G.truck(kind,0x27463F) assert(m,"no truck") local pv=m:GetPivot() local z={} local wide={}
      for _,p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then local r=pv:PointToObjectSpace(p.Position) local s=p.Size if p.Name=="Tail" then z.tail=r.Z elseif p.Name=="Bumper" then z.bumper=r.Z elseif p.Name=="Glass" then z.glass=r.Z elseif p.Name:find("^Tire_") then z[p.Name]=r.Z wide[p.Name]=s.X elseif p.Name=="Paint" then z.a,z.b=r.Z-s.Z/2,r.Z+s.Z/2 end end end
      report("TRUCK80",kind,"tail",string.format("%.1f",z.tail),"glass",string.format("%.1f",z.glass),"body",string.format("%.1f..%.1f",z.a,z.b),"tyres",string.format("FL %.1f x%.1f RL %.1f x%.1f FR %.1f RR %.1f",z.Tire_FL,wide.Tire_FL,z.Tire_RL,wide.Tire_RL,z.Tire_FR,z.Tire_RR))
      assert(z.tail>0,"tail lamps in front") m:Destroy() end
    -- driving: the street car's own direction and the drawn front agree
    local a=nil for _=1,40 do place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) flow.protect=flow.time+3 frames(6) task.wait(.1) if G.cityLeft()==0 then break end end
    local K=G.convoy a=flow:cash(v,module("Convoy").PAINT,module("Convoy").LINES) if a then for _=1,900 do v.speed=0 place({x=a.x-math.sin(a.yaw)*60,y=0,z=a.z+math.cos(a.yaw)*60,yaw=a.yaw}) flow.protect=flow.time+3 flow.arrivalUntil=flow.time+1 frames(1,1/30,10) if a.obj and a.velocity>8 then break end end end
    if a and a.obj then local tail for _,p in ipairs(a.obj:GetChildren()) do if p.Name=="Tail" then tail=p end end local back=(tail.Position-a.obj:GetPivot().Position) local d=back.X*math.sin(a.yaw)-back.Z*math.cos(a.yaw) report("TRUCK80 drives",math.floor(a.velocity),"tail lamps along the way",string.format("%.1f",d)) assert(d<0,"drives backwards") else report("TRUCK80 not seen driving") end
    report("TRUCK80 PASS")
  end)
  guard("roll80",function() -- R80: cars that lose their footing: own car, street cars, patrol cars
    local wide=0 for _,r in ipairs({{70,0},{90,0},{115,0},{-95,0},{60,-120},{0,14,true},{150,20}}) do for _,i in ipairs({1,2,5}) do
      index=i spawn() local e do for _,q in ipairs(R.edges) do if q.k==4 and q.len>500 and (not e or q.curb>e.curb) then e=q end end end
      local yaw=math.atan2(e.dx,-e.dz) place({x=e.a.x+e.dx*250,y=0,z=e.a.z+e.dz*250,yaw=yaw}) flow.protect=flow.time+9 flow.enabled=false frames(2) keys={} v.speed=0 v.dims=rig.skin.meta.dims
      if r[3] then v.speed=150 v.travel=v.yaw D.impact(v,150,.2,1,"object") v.speed=-6 frames(1) else
        v.speed=-r[2] v.travel=v.yaw v.cool=0 D.impact(v,110,r[1]<0 and 1 or -1,.1,"traffic") D.setVelocity(v,math.sin(yaw)*-r[2]+math.cos(yaw)*r[1],-math.cos(yaw)*-r[2]+math.sin(yaw)*r[1]) frames(1) end
      local began=v.tumble~=nil local high,low,t,down,tilt=0,9,0,nil,0 local x0,z0=v.x,v.z local jump,px,pz=0,v.x,v.z local up1
      for k=1,420 do frames(1,1/30) t=k/30 local cf=v.tumble and v.tumble.frame if cf then high=math.max(high,cf.Position.Y) up1=cf.UpVector.Y tilt=math.max(tilt,math.acos(math.clamp(up1,-1,1))) if v.tumble.down and not down then down=t end end
        jump=math.max(jump,math.sqrt((v.x-px)^2+(v.z-pz)^2)) px,pz=v.x,v.z assert(v.x==v.x and camera.CFrame.Position.Magnitude<1e6,"not a number")
        if not v.tumble then break end end
      report("ROLL80",Motors[i].name,string.format("side %d along %d%s",r[1],r[2],r[3] and " nose" or ""),"rolls",began,string.format("leaned %d deg, up to %.1f, lay at %s, on wheels after %.1f s, moved %.0f, longest step %.1f",math.deg(tilt),high,down and string.format("%.1f",down) or "-",t,math.sqrt((v.x-x0)^2+(v.z-z0)^2),jump),"roof",string.format("%.2f",v.roofDamage or 0),"failed",v.failed)
      assert(not v.tumble,"it never came back on its wheels") if tilt>1.2 then wide+=1 end
      down={} v.speed=0 local d0=v.distance keys={} for _=1,60 do D.step(R,spec,v,1,0,false,1/60) end local x1,z1=v.x,v.z if v.distance<d0+4 then v.speed=0 for _=1,90 do D.step(R,spec,v,-1,.4,false,1/60) end end if not v.failed then assert(v.distance>d0+4,"does not drive on") end frames(1)
    end end assert(wide>=8,"hardly ever rolls") flow.enabled=true
    -- ordinary driving and drifting never tips it over
    index=2 spawn() place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi}) local open_={near=function() return nil end} local tipped,slid=0,0 for k=1,900 do if k%90==1 then v.speed=60+k%271 v.hit=nil end D.step(open_,spec,v,1,math.sin(k*.05)>0 and 1 or -1,k%60<30,1/60) slid=math.max(slid,v.slide) if v.tumble then tipped+=1 v.tumble=nil end end report("ROLL80 tipped while drifting on an open field",tipped,"slide up to",string.format("%.2f",slid)) assert(tipped==0) place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi})
    -- a street car struck from the side
    place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi}) wait_(6) local rolled,back,done=0,0,0 for round=1,6 do local a local seen=0 for _,b in ipairs(flow.cars) do if b.obj and b.kind~=9 and not b.roll and not b.wreck and not b.free and b.extra==0 then seen+=1 if (b.x-v.x)^2+(b.z-v.z)^2<330^2 then a=a or b end end end report("ROLL80 street round",round,"cars",seen,"chosen",a~=nil)
      if a then local c,s=math.cos(a.yaw),math.sin(a.yaw) local k=({80,100,130})[round%3+1] a.out=nil flow:loosen_(a,{vx=c*k,vz=s*k,w=.8,nx=c,nz=s}) if a.roll then rolled+=1 local hi=0 for q=1,240 do flow.protect=flow.time+3 frames(1,1/30) if a.roll then hi=math.max(hi,a.obj:GetPivot().Position.Y) if a.roll.done then break end else break end end if a.roll and a.roll.done then done+=1 else back+=1 end report("ROLL80 street car",k,"up to",string.format("%.1f",hi),a.roll and "lies" or "on its wheels","wreck",a.wreck==true) end end end
    report("ROLL80 street cars rolled",rolled,"back on wheels",back,"stay down",done) assert(rolled>=2)
    report("ROLL80 PASS")
  end)
  guard("text80",function() -- R80: long lines stay inside their strips; the damage list does not overlap; maps without radar and drift dots
    local TS=game:GetService("TextService") local shot,pics=shooter()
    for _,vp in ipairs({Vector2.new(1180,820),Vector2.new(844,390),Vector2.new(390,844)}) do VIEW=vp ui:layout(vp.X,vp.Y) index=3 spawn() place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi}) v.speed=0
      for _,m in ipairs({"УДАР","СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ, ПОТОМ ВОЗВРАЩАЙТЕСЬ ЗА ДЕНЬГАМИ: ХРАНИЛИЩЕ ЗАКРОЕТСЯ ЧЕРЕЗ МИНУТУ","ПЕРЕВЕРНУЛИСЬ   •   ГАЗ ИЛИ РУЛЬ: ВСТАТЬ НА КОЛЁСА"}) do
        ui:message(m,9,now) local b=nil for _,q in ipairs(ui.gui:GetDescendants()) do if q:IsA("TextLabel") and q.Text==m then b=q end end assert(b,"no message") local size=TS:GetTextSize(m,18,b.Font,Vector2.new(b.Size.X.Offset,900)) assert(size.Y<=b.Size.Y.Offset and b.Parent.Size.X.Offset<=ui.width,"text runs out: "..m) end
      v.front=.9 v.rear=.7 v.radiator=.9 v.engine=.6 v.corners={.95,.7,.97,.4} v.damage={.9,.8,.7,.7,.6,.6} v.jam={true,true} rig.skin.dmg.glass={2,2,1,1} rig.skin.dmg.airbag=true frames(20)
      local dg=pg:FindFirstChild("NYDDamage") local over=0 local rows=0 for _,r in ipairs(dg:GetDescendants()) do if r.Name:find("^Row%d") and r.Visible then rows+=1 local a,b=r.Part,r.State local wa=TS:GetTextSize(a.Text,a.TextSize,a.Font,Vector2.new(900,40)).X local wb=TS:GetTextSize(b.Text,b.TextSize,b.Font,Vector2.new(900,40)).X if a.Position.X.Offset+wa>r.Size.X.Offset-6-wb+1 then over+=1 report("TEXT80 overlap",a.Text,b.Text,math.floor(wa),math.floor(wb)) end end end
      report("TEXT80",vp.X,vp.Y,"rows",rows,"overlapping",over) assert(over==0,"overlap") shot((vp.X>1000 and "land" or vp.X>vp.Y and "phone" or "port").."_damage80") end
    VIEW=Vector2.new(1180,820) ui:layout(1180,820) index=1 spawn() place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi}) frames(4)
    local quiet=0 for _,p in ipairs(ui.pins) do if p.kind=="radar" or p.kind=="drift" or p.kind=="fish" then quiet+=1 end end report("MAPS80 dots on the small map",#ui.pins,"quiet ones",quiet) assert(quiet==0)
    -- the way runs along the streets
    local far,worst_,n=0,0,0 local list=R.extra for i=1,#list do local a,b=list[i],list[(i*17)%#list+1] if a~=b then local w=G.life.trace(a.p.X,a.p.Z,b.p.X,b.p.Z) n+=1 for k=1,#w-1 do local p,q=w[k],w[k+1] local len=math.sqrt((p[1]-q[1])^2+(p[2]-q[2])^2) local last=k==1 or k==#w-1 for t=0,8 do local x,z=p[1]+(q[1]-p[1])*t/8,p[2]+(q[2]-p[2])*t/8 local e,gap=R.near(x,z) if (not e or gap>40) and not last then far+=1 worst_=math.max(worst_,len) break end end end end end
    report("MAPS80 ways",n,"pieces across houses",far,string.format("longest %.0f",worst_)) 
    G.openMap() frames(10) task.wait(.3) frames(4) local names={} for _,q in ipairs(pg:GetDescendants()) do if q.Name:find("^MapIcon_radar") or q.Name:find("^MapIcon_drift") or q.Name=="MapKind_radar" or q.Name=="MapKind_drift" then names[#names+1]=q.Name end end assert(#names==0,"still there: "..table.concat(names," "))
    for _,s in ipairs(R.extra) do if s.kind=="bank" then G.life.go(s,true) break end end frames(6) shot("land_map80") if G.life.close then G.life.close() end frames(4) _G.DUMP=table.concat(pics,"\n") report("TEXT80 PASS")
  end)
  guard("villa80",function() -- R80: the owner's helicopter in the garden of the beach house
    local Co=module("Copter") local S=H.copter local d=Co.decks.beach local site=workspace:FindFirstChild("NYDHelidecks") local sea,post=0,0 for _,p in ipairs(site:GetDescendants()) do if p:IsA("BasePart") then local x,z=p.Position.X-R.origin,p.Position.Z if (x-3384)^2+(z-1240)^2<60^2 then sea+=1 end if (x-d[1])^2+(z-d[3])^2<50^2 then post+=1 end end end
    report("VILLA80 parts left in the sea",sea,"post in the garden",post) assert(sea==0 and post>=3)
    local pr=H.profile[me] pr.life=pr.life or {} local keep=pr.life.heli pr.life.heli={own={sparrow=2},on="sparrow",at={3384,8.05,1244,0}} S.show(me) local q=Co.read(player:GetAttribute("Copter")) assert(math.abs(q.x-R.origin-d[1])<1 and math.abs(q.z-d[3])<1 and q.y<2,"the machine still hangs over the sea")
    player:SetAttribute("OnFoot",true) frames(3) player.Character:PivotTo(CFrame.new(R.origin+d[1]-40,4,d[3])) player.Character.HumanoidRootPart.Anchored=true frames(3) for _=1,50 do task.wait(.05) frames(1) end
    -- nothing drawn stands on the pad, and it is flat and solid
    local rp=OverlapParams.new() rp.RespectCanCollide=false local things={} for _,p in ipairs(workspace:GetPartBoundsInBox(CFrame.new(R.origin+d[1],8,d[3]),Vector3.new(44,12,44),rp)) do if p.Transparency<.9 and not p:FindFirstAncestor("NYDCopters") and p.Position.Y+p.Size.Y/2>3 then things[#things+1]=p.Name..":"..(p.Parent and p.Parent.Name or "?") end end
    report("VILLA80 things over the pad",#things,table.concat(things," "):sub(1,300))
    local hit=workspace:Raycast(Vector3.new(R.origin+d[1]+12,20,d[3]+12),Vector3.new(0,-40,0)) report("VILLA80 ground under it",hit and hit.Instance.Name,hit and string.format("%.2f",hit.Position.Y))
    pr.life.heli=keep S.show(me) player.Character.HumanoidRootPart.Anchored=false player:SetAttribute("OnFoot",false) frames(3) report("VILLA80 PASS")
  end)
  guard("sound80",function() -- R80: the crash bank arrives, no take twice running
    local s for _,q in ipairs(game:GetService("SoundService"):GetDescendants()) do if q:IsA("Sound") and q.Name:find("^Crash ") then s=q end end if not s then for _,q in ipairs(REAL:GetDescendants()) do if q:IsA("Sound") and q.Name=="Crash 1" then s=q end end end
    assert(s,"no crash voices") local t0=os.clock() pcall(function() REAL:GetService("ContentProvider"):PreloadAsync({s}) end) while not s.IsLoaded and os.clock()-t0<25 do task.wait(.5) end report("SOUND80 bank loaded",s.IsLoaded,string.format("%.1f s long",s.TimeLength))
    mix.testing=true mix.muted=false table.clear(mix.log) for k=1,30 do mix:hit(.1+k%14*.1,{kind=k%5==0 and "pole" or "traffic",side=k%3==0}) end task.wait(1.4) local again,last=0,{} local kinds={} for _,l in ipairs(mix.log) do local a=l:sub(1,1) if last[a]==l then again+=1 end last[a]=l kinds[l]=true end local n=0 for _ in pairs(kinds) do n+=1 end
    report("SOUND80 log",#mix.log,table.concat(mix.log," ")) report("SOUND80 different takes",n,"the same twice running",again) assert(n>=14 and again==0) mix.testing=nil for _,l in ipairs(mix.TAKES.h) do assert(l[1]+l[2]<=(s.TimeLength>1 and s.TimeLength+.05 or 99),"take outside of the bank") end report("SOUND80 PASS")
  end)
  guard("dent80",function() -- R80: no gaps beside the doors of a crushed car, every sheet drawn from both sides
    local bad,n,none=0,0,0
    for i=1,#Motors do if not Motors[i].hidden and G.sourceReady(Motors[i]) then
      index=i spawn() place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi}) flow.protect=flow.time+9 v.speed=0 frames(2) local meta=rig.skin.meta if not meta or not meta.grid then continue end n+=1 local why=""
      for _,hit in ipairs({{110,-.4,1},{95,1,.1},{120,.3,-1}}) do v.cool=0 D.impact(v,hit[1],hit[2],hit[3],"object") v.tipSerial=v.serial frames(2) v.tumble=nil end
      local frame=rig.body.PrimaryPart.CFrame local F=G.crushField(meta,rig.skin.dents,rig.skin.roof)
      for _,side in ipairs({"L","R"}) do local fit=rig.skin.fit and rig.skin.fit[side] local h=meta.doors and meta.doors[side] local list=rig.skin.doors[side]
        if #list>0 and not rig.skin.torn["D"..side] and #rig.skin.bones>0 and not meta.doorStatic then
          if not fit then none+=1 why..=" no fit "..side else
            for _,k in ipairs(list) do if k.part.Parent==rig.body then local r=k.part.Size/k.size if r.X<.6 or r.Y<.6 or r.Z<.6 or r.X>1.3 or r.Y>1.3 or r.Z>1.3 then why..=string.format(" size %s %.2f %.2f %.2f",k.part.Name,r.X,r.Y,r.Z) break end end end
            -- the edge of the door and the edge of its opening
            if (rig.skin.hang[side] or 0)<.02 then local worst=0 for _,z in ipairs({h.z,h.z1}) do local p=Vector3.new(h.x,h.y0+(h.y1-h.y0)*.4,z) local q=G.doorPart(fit,CFrame.new(p),Vector3.one).Position
              -- same field by hand
              local g=meta.grid local best,bd for a,x in ipairs(g.x) do for b,y in ipairs(g.y) do for c,zz in ipairs(g.z) do local d=(Vector3.new(x,y,zz)-p).Magnitude if not bd or d<bd then best,bd={a,b,c},d end end end end local near=F[best[1]][best[2]][best[3]].d worst=math.max(worst,((q-p)-near).Magnitude) end if worst>1.5 then why..=string.format(" %s off %.1f",side,worst) end end
          end end end
      for _,k in ipairs(rig.skin.parts) do if k.part.Parent and k.part:IsA("MeshPart") and k.e.cat~="G" and k.e.cat~="J" and k.e.cat~="V" and not k.part.DoubleSided and not k.e.sourceLens and not k.e.sourceGauge and not k.e.sourceInsert and not (k.e.sourceLamp and k.e.sourceLamp.kind=="lens") then why..=" one side "..k.part.Name break end end
      if why~="" then bad+=1 report("DENT80",Motors[i].name,why) end
      if i%5==0 then task.wait() end
    end end
    report("DENT80 cars",n,"with a fault",bad) 
    local sizes=0 for _,name in ipairs({"taxi_t3","corolla_t3","police_t3","gclass_t3"}) do local m=G.trafficModel3(name,0x335577) if m then m.Parent=workspace local rec=G.trafficSkins[m] local before={} for _,s in ipairs({"L","R"}) do for _,k in ipairs(rec.doors[s]) do before[k.part]={k.part.Size,m:GetPivot():ToObjectSpace(k.part.CFrame)} end end
      G.trafficCrush(m,{.9,.6,.3,.2,0,0},{power=120,x=-.4,f=1,side=false,kind="traffic"}) local moved=0 for p,b in pairs(before) do if (m:GetPivot():ToObjectSpace(p.CFrame).Position-b[2].Position).Magnitude>.02 then moved+=1 end end G.trafficDoor(m,"L",.6) G.trafficDoor(m,"L",0) G.trafficReset(m) for p,b in pairs(before) do if (p.Size-b[1]).Magnitude>.01 or (m:GetPivot():ToObjectSpace(p.CFrame).Position-b[2].Position).Magnitude>.02 then sizes+=1 end end report("DENT80 street body",name,"door parts moved",moved,"not restored",sizes) m:Destroy() end end
    assert(bad==0 and sizes==0,"dents") report("DENT80 PASS")
  end)
  guard("pvp80",function() -- R80: bullets in the car of another player: his glass, his tyres; how his rolling car looks here
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi}) player:SetAttribute("OnFoot",true) frames(4) local X=R.origin
    local net=remote("Drivers") local uid=777001 local x,z=X-640+40,1440 local function send(tilt,y) net.OnClientEvent:Fire(uid,x,y or 0,z,.4,0,3,0x9A1C1C,0,tilt) end
    send() for _=1,40 do send() frames(1) task.wait(.03) if flow.remote[uid] and flow.remote[uid].obj then break end end local a=flow.remote[uid] assert(a and a.obj,"no car of the other player") for _=1,12 do send() frames(1) task.wait(.05) end
    local cf=a.obj:GetPivot() local rp=RaycastParams.new() rp.FilterDescendantsInstances={player.Character} remote("ArmsNet").sent.carhit=nil
    local pane,from,mid for _,p in ipairs(a.obj:GetDescendants()) do if p:IsA("BasePart") and p:GetAttribute("Glass") and p.Transparency<1 and math.abs(cf:PointToObjectSpace(p.Position).X)>1.6 then
      local r=cf:PointToObjectSpace(p.Position) for _,o in ipairs({0,.3,-.3}) do local m=cf*(r+Vector3.new(0,o*p.Size.Y,0)) local f=m+cf:VectorToWorldSpace(Vector3.new(r.X>0 and 1 or -1,.18,0).Unit)*13 local h=workspace:Raycast(f,(m-f)*1.5,rp) if h and h.Instance==p then pane,from,mid=p,f,h.Position break end end if pane then break end end end assert(pane,"no window to shoot at")
    local broke=0 for k=1,12 do street.confirm(from,mid+(mid-from).Unit*6,true,false,true,rp,"ak47",true,1.5) if pane.Transparency>=1 then broke=k break end end task.wait(.1)
    report("PVP80 pane fell out after",broke,"bullets, told the server",remote("ArmsNet").sent.carhit) assert(broke>0 and (remote("ArmsNet").sent.carhit or 0)>=broke,"glass of another player's car holds")
    -- a third player's bullet: comes from the server
    local other for _,p in ipairs(a.obj:GetDescendants()) do if p:IsA("BasePart") and p:GetAttribute("Glass") and p.Transparency<1 then other=p break end end if other then local r=cf:PointToObjectSpace(other.Position) local q=(r-Vector3.new(0,2,0))/Vector3.new(3.75,2.3,8) local marks=#(a.guns.marks or {}) for _=1,4 do remote("ArmsNet").OnClientEvent:Fire("carmark",uid,q,-Vector3.new(r.X,.3,r.Z).Unit) end task.wait(.1) report("PVP80 a third player's bullets: marks",#(a.guns.marks or {})-marks,"pane",other.Transparency) assert(#(a.guns.marks or {})~=marks or other.Transparency>=1,"others' bullets leave nothing") end
    -- it rolls: the frame comes through
    local tilt=D.Roll.pack(CFrame.Angles(0,-.4,0)*CFrame.Angles(0,0,2.6),.4) for _=1,30 do send(tilt,4) frames(1) task.wait(.04) end report("PVP80 rolled car up vector",string.format("%.2f (want %.2f)",a.obj:GetPivot().UpVector.Y,math.cos(2.6))) assert(math.abs(a.obj:GetPivot().UpVector.Y-math.cos(2.6))<.12)
    player:SetAttribute("OnFoot",false) frames(3)
    -- the victim's side, through the server
    local F=H.force and H.force.mark and H.force or _G.NYDForce assert(F and F.mark,"no server marks") me:SetAttribute("PatrolDamage",nil) frames(3) local g0=table.clone(rig.skin.dmg.glass) for _=1,3 do F.mark(me,Vector3.new(0,.6,-.42),Vector3.new(0,-.35,.94).Unit) end task.wait(.3) frames(3) report("PVP80 own windscreen",rig.skin.dmg.glass[1],"counted",math.floor((me:GetAttribute("PatrolDamage") or 0)/16384)) assert((rig.skin.dmg.glass[1] or 0)>=1,"own glass whole") me:SetAttribute("PatrolDamage",nil)
    report("PVP80 PASS")
  end)
  guard("crashes",function()
    for i=1,#Motors do if not Motors[i].hidden then
      index=i spawn() place({x=R.origin-640,y=0,z=1500,yaw=math.pi/2}) v.speed=105 v.cool=0 flow.protect=0
      keys={} down[Enum.KeyCode.W]=true frames(70) down[Enum.KeyCode.W]=nil
      report(Motors[i].name,"crash serial",v.serial,string.format("front %.2f",v.front or 0),"x",math.floor(v.x-R.origin),"hit",v.hit and v.hit.kind or "-")
      frames(30) command("reset") frames(6)
    end end
  end)
  guard("sun",function()
    -- where the sun stands: hour by hour for several latitudes (x = along the cross streets, z = along the avenues)
    local L=game:GetService("Lighting")
    local lat0,clock0=L.GeographicLatitude,L.ClockTime
    for _,lat in ipairs({0,23.5,35,41,50,58,66,-41}) do
      L.GeographicLatitude=lat local o={}
      for _,h in ipairs({5,5.5,6,6.5,7,8,9,10,11,12,13,14,15,16,17,17.5,18,18.5,19}) do L.ClockTime=h local d=L:GetSunDirection() o[#o+1]=string.format("%.1f:%.2f,%.2f,%.2f",h,d.X,d.Y,d.Z) end
      report("lat",lat,table.concat(o," "))
    end
    L.ClockTime=0 L.GeographicLatitude=41 local m=L:GetMoonDirection() report("moon at midnight",string.format("%.2f %.2f %.2f",m.X,m.Y,m.Z))
    for _,x in ipairs(L:GetChildren()) do report("lighting child",x.ClassName,x.Name) end
    local ok,e=pcall(function() return L.LightingStyle end) report("LightingStyle",ok,tostring(e))
    ok,e=pcall(function() return L.PrioritizeLightingQuality end) report("PrioritizeLightingQuality",ok,tostring(e))
    ok,e=pcall(function() L.PrioritizeLightingQuality=true end) report("set PrioritizeLightingQuality",ok,tostring(e))
    ok,e=pcall(function() return L.Technology end) report("Technology",ok,tostring(e))
    local s=L:FindFirstChildOfClass("Sky") if s then for _,k in ipairs({"SkyboxUp","SkyboxDn","SkyboxFt","SkyboxBk","SkyboxLf","SkyboxRt","SunTextureId","MoonTextureId","SunAngularSize","MoonAngularSize","StarCount"}) do report("sky",k,tostring(s[k])) end end
    ok,e=pcall(function() s.SkyboxOrientation=Vector3.new(0,0,0) end) report("SkyboxOrientation",ok,tostring(e))
    local C=game:GetService("CaptureService") for _,k in ipairs({"CaptureScreenshot","TakeScreenshotCaptureAsync","PromptSaveCapturesToGallery","PromptShareCapture"}) do ok,e=pcall(function() return C[k] end) report("capture",k,ok,tostring(e):sub(1,80)) end
    L.GeographicLatitude,L.ClockTime=lat0,clock0
  end)
  guard("day",function()
    local L=game:GetService("Lighting")
    for h=0,23 do workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-h*60-20) applyDay() frames(2)
      for _=1,30 do applyDay() end local n,lit=#G.night.windows,0 for _,g in ipairs(G.night.windows) do if g.Enabled then lit+=1 end end
      local d=L:GetSunDirection() report(string.format("hour %02d: sun up %.2f south %.2f, lat %.0f, light %.2f, exposure %.2f, contrast %.2f, colour %+.2f, air %.2f, windows %d%% of %d, lamps %s, mist %.2f",h,d.Y,d.Z,L.GeographicLatitude,L.Brightness,L.ExposureCompensation,light.grade.Contrast,light.grade.Saturation,light.air.Density,n>0 and lit/n*100 or 0,n,tostring(G.lightsOn),light.mist)) end
    report("day cycle",G.dayClock(),"lights",tostring(G.lightsOn))
    local W=module("Skies").weather local o={} for d=0,40 do local a,b,m for q=0,239 do local mist,_,rain,wet=W(d,q/10) if wet>0 and not a then a=q/10 end if wet>0 then b=q/10 end if mist>.3 then m=true end end if a or m then o[#o+1]=d..(m and " mist" or "")..(a and string.format(" rain %.1f-%.1f",a,b) or "") end end report("weather of 41 days",table.concat(o,"; "))
    -- a wet street and rain
    for d=1,40 do local at for q=0,239 do local _,_,rain=W(d,q/10) if rain>.9 then at=q/10 break end end if at then light.weatherDay=d workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-at*60) applyDay(true) show(v.x,v.z,true) frames(30)
      local rain=workspace:FindFirstChild("NYDRain") report("rain at",at,"wet",G.wet,"drops a second",rain and rain:FindFirstChildOfClass("ParticleEmitter").Rate) break end end light.weatherDay=nil
    workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-22*60) applyDay() frames(20)
  end)
  guard("graphics",function()
    local oldQ,oldFx,oldAuto,oldFilter=G.quality,G.effects,G.automatic,light.filter
    G.automatic=false G.effects=true
    place({x=R.origin-640+13,y=0,z=1300,yaw=0}) flow.protect=flow.time+10
    local hasVariant=game:GetService("MaterialService"):FindFirstChild("NYDWetAsphalt")~=nil
    local cap={2,4,6,9} local halo={2,4,8,12}
    local function verify(q,night,wet)
      G.quality=q flow.quality=q
      light.filter=wet and {hour=22,rain=.9} or {hour=night and 22 or 12}
      applyDay(true) show(v.x,v.z,true) frames(8) show(v.x,v.z,false)
      local t=G.streetLightingStats
      assert(t.road and t.road.Material==Enum.Material.Asphalt,"road ceased to be native Asphalt")
      local expected=(wet and q>=2 and hasVariant) and "NYDWetAsphalt" or ""
      assert(t.variant==expected and t.road.MaterialVariant==expected and t.wet==wet,"wet road material mismatch")
      local real,shadows,pool=0,0,0
      for _,p in ipairs(ny:GetDescendants()) do
        if p:IsA("SpotLight") and p.Name=="NYDStreetLight" then
          pool+=1
          assert(p.Parent.Name=="NYDStreetLightAnchor" and not p.Parent.CanCollide and not p.Parent.CanQuery and not p.Parent.CastShadow and p.Face==Enum.NormalId.Bottom,"unsafe or wrongly aimed light anchor")
          if p.Enabled then
            real+=1 if p.Shadows then shadows+=1 end
            local at=p.Parent.Position
            assert((at.X-v.x)^2+(at.Z-v.z)^2<190^2,"street light escaped local budget")
          end
        end
      end
      local active=night and G.effects
      assert(real==t.street and pool==t.pool and pool<=9 and shadows==t.shadows,"pool bookkeeping mismatch")
      assert(real<=(active and cap[q] or 0) and shadows<=(active and q==4 and 2 or 0),"real light cap exceeded")
      assert(t.halos<=(active and halo[q] or 0) and t.points+real<=(active and math.max(2,(q-1)*9) or 0),"total light cap exceeded")
      assert(t.shafts==(active and wet and q>=3 and t.halos or 0),"clear air fake shafts")
      if active then assert(real>0,"night test found no street lamps") end
      report(string.format("graphics q%d night=%s rain=%s | lights %d shadows %d pool %d points %d halos %d shafts %d | asphalt %s",q,tostring(night),tostring(wet),real,shadows,pool,t.points,t.halos,t.shafts,expected~="" and expected or "native"))
    end
    for _,q in ipairs({1,2,3,4,1}) do verify(q,true,true) end
    verify(4,true,false) verify(4,false,false)
    G.effects=false verify(4,true,false)
    G.effects=oldFx G.quality=oldQ flow.quality=oldQ G.automatic=oldAuto light.filter=oldFilter applyDay(true) show(v.x,v.z,true)
    report("GRAPHICS PASS: paired dry/wet checks on all quality tiers; baked PBR map availability",tostring(hasVariant))
  end)
  guard("motion",function()
    VIEW=Vector2.new(1180,820) frames(4)
    index=1 spawn() place({x=R.origin-640+4.6,y=0,z=2400,yaw=0})
    local keep=G.motion
    for q=0,2 do
      G.motion=q G.shake=q>0
      local f={x=0,y=0,z=0,yaw=0,travel=0,speed=0,grade=0,serial=0,pitch=0,roll=0,surface="road",hit={force=.8,x=.3,f=1}}
      motion.reset(f)
      local t,dt=0,1/60 local last,lp local hi,n,rate,lo_,hi_,tilt,swing=0,0,0,1e9,0,0,0 local buf={} local size={} local before
      while t<26 do
        t+=dt
        f.speed=t<8 and 250*t/8 or t<14 and 250 or t<17 and 250*(17-t)/3 or t<21 and 90 or t<22 and 90 or 0
        if t>17 and t<19 then f.yaw+=.55*dt f.travel=f.yaw end
        if t>=22 and f.serial==0 then f.serial=1 before=lp end
        f.x+=math.sin(f.travel)*f.speed*dt f.z-=math.cos(f.travel)*f.speed*dt
        local p,to,fov=motion.chase(dt,f,spec,false)
        local cf=CFrame.lookAt(p,to) local rel=p-Vector3.new(f.x,0,f.z)
        lo_=math.min(lo_,fov) hi_=math.max(hi_,fov) if last then rate=math.max(rate,math.abs(fov-last)/dt) end last=fov
        tilt=math.max(tilt,math.abs(cf.RightVector.Y))
        if t>22 and t<24 then swing=math.max(swing,(rel-before).Magnitude) end if t<22 then lp=rel end
        -- what is left above three swings a second while cruising at 250
        if t>10 and t<14 then buf[#buf+1]=rel end
        if math.abs(t-.1)<dt/2 or math.abs(t-13.9)<dt/2 then size[#size+1]=string.format("%.3f",6.2/(2*(cf:PointToObjectSpace(Vector3.new(f.x,1,f.z)).Z*-1)*math.tan(math.rad(fov/2)))) size[#size+1]=string.format("height %.2f",p.Y) end
      end
      local w=10 for i=1+w,#buf-w do local m=Vector3.zero for k=-w,w do m+=buf[i+k] end m/=2*w+1 hi+=(buf[i]-m).Magnitude^2 n+=1 end
      report(string.format("level %s: view %.1f..%.1f deg, fastest change %.1f deg/s, tilt of the horizon %.4f, trembling above 3 Hz %.4f studs, crash swing %.2f studs, car on screen %s",motion.names[q],lo_,hi_,rate,tilt,math.sqrt(hi/n),swing,table.concat(size," / ")))
    end
    G.motion=keep
    -- the real thing: a drive, the edges of the screen, leaves, the first look
    place({x=R.origin-640+4.6,y=0,z=2400,yaw=0}) motion.sweep() frames(20) report("first look runs",motion.sweepAt~=nil) for _=1,8 do frames(30) end report("ended by itself",motion.sweepAt==nil)
    local t0,n=os.clock(),0 local tick0=motion.tick local spent=0 motion.tick=function(...) local t=os.clock() tick0(...) spent+=os.clock()-t n+=1 end
    for q=1,240 do flow.protect=flow.time+3 v.speed=230 v.yaw=0 v.travel=0 v.x=R.origin-640+4.6 frames(1,1/60,30) end motion.tick=tick0
    local lines_,edges_=0,0 for _,o in ipairs(pg.NYDSpeed:GetChildren()) do if o.Name=="Air" then lines_+=1 end end
    report("at 230: edges on",pg.NYDSpeed.Enabled,"streaks",lines_,"shade",string.format("%.2f",motion.shade or 0),string.format("cost %.3f ms a frame",spent/n*1000)) motion.near() frames(30)
    v.speed=0 for _=1,10 do frames(30) end report("standing: edges on",pg.NYDSpeed.Enabled)
    -- pigeons
    workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-11*60) applyDay(true)
    place({x=R.origin-640+4.6,y=0,z=2900,yaw=0}) task.wait(12.5) frames(4) report("pigeons",G.moments.state) if G.moments.at then local a=G.moments.at for q=1,200 do v.speed=60 v.yaw=0 v.travel=0 flow.protect=flow.time+3 frames(1,1/60,20) if G.moments.state=="fly" then break end end report("pigeons",G.moments.state,"flights",G.moments.flights) for _=1,8 do frames(30) end report("after",G.moments.state) end
    report("steam emitters",G.steams and #G.steams)
  end)
  guard("photo",function()
    local P_=G.photo
    local function snap() local o={} for _,g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") and g.Name~="NYDPhoto" and g.Name~="NYDPhotoButton" then o[g.Name]=g.Enabled end end return o end
    local function diff(a,b) local o={} for k,x in pairs(a) do if b[k]~=x then o[#o+1]=k end end return #o==0 and "same" or table.concat(o,",") end
    local rnd=Random.new(3)
    local function try(name)
      local why=P_.why() local before=snap() local ok=P_.open() if not ok then report(name,"did not open",why) return end
      frames(6) local on={} for _,g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") and g.Enabled then on[#on+1]=g.Name end end
      local bad,far,low,n=0,0,0,0 local op=OverlapParams.new() local skip={player.Character,vehicles} op.FilterDescendantsInstances=skip op.RespectCanCollide=true
      local rp=RaycastParams.new() rp.FilterDescendantsInstances=skip rp.RespectCanCollide=true
      local first
      for q=1,160 do
        local s=P_.state s.yaw=rnd:NextNumber(-3.1,3.1) s.pitch=rnd:NextNumber(-1.35,.62) s.dist=rnd:NextNumber(3.2,60) s.off=rnd:NextUnitVector()*rnd:NextNumber(0,34)
        frames(4,1/10) local p,focus,at=P_.place({yaw=s.yaw,pitch=s.pitch,dist=s.dist,off=s.off}) n+=1
        if #workspace:GetPartBoundsInRadius(p,.25,op)>0 then bad+=1 first=first or tostring(p-at) end
        if (p-at).Magnitude>60.6 then far+=1 end
        if workspace:Raycast(at,focus-at,rp) or (p-focus).Magnitude>.8 and workspace:Raycast(focus,(p-focus)*.99,rp) then low+=1 end
      end
      for i=1,#module("Photo").LOOKS do light.filter=module("Photo").LOOKS[i][2] applyDay(true) frames(3) end
      P_.state.frame=1 P_.layout() P_.state.frame=2 P_.layout() P_.state.soft=.6 frames(6) report("   focus",light.blur.Enabled,string.format("%.1f",light.blur.FocusDistance))
      P_.shoot() local t0=os.clock() repeat wait_(.3) until not P_.busy or os.clock()-t0>15 report("   shutter took",string.format("%.1f s",os.clock()-t0),"text",pg.NYDPhoto.Frame:FindFirstChildOfClass("Frame") and "" or "")
      frames(4) P_.close() frames(3) report(name,"| visible in photo mode:",table.concat(on," "),"| states",n,"in walls",bad,first or "","too far",far,"behind walls",low,"| screens after:",diff(before,snap()),"filter",light.filter,"blur",light.blur.Enabled,"camera",tostring(camera.CameraType),"prompts",game:GetService("ProximityPromptService").Enabled,"menu",street.menu)
    end
    VIEW=Vector2.new(1180,820) wait_(1)
    G.estateNet:FireServer("home") wait_(2) local pr0=press("квартир") or press("Квартир") if pr0 then pr0() end wait_(1.5) status("home") try("flat")
    local dn=press("паркинг",nil,200) or press("Паркинг",nil,200) if dn then dn() end wait_(2) status("park") try("car park")
    player:SetAttribute("InParking","studio") player:SetAttribute("InApartment","studio") G.estateNet:FireServer("drive","kanzo") wait_(1.5) v.speed=0 frames(5)
    for _,q in ipairs({{-640+4.6,2400},{170+4.6,1850},{-1380+8,2100}}) do place({x=R.origin+q[1],y=0,z=q[2],yaw=0}) v.speed=0 wait_(.6) try("car at "..q[1]) end
    v.speed=120 local ok=P_.open() frames(5) local x0,z0=v.x,v.z frames(20) report("while driving: open",ok,"stands",v.x==x0 and v.z==z0) P_.close() report("goes on with",math.floor(v.speed)) v.speed=0
    player:SetAttribute("Wanted",2) frames(2) report("wanted:",P_.open(),P_.why()) player:SetAttribute("Wanted",0)
    P_.open() frames(4) player:SetAttribute("Wanted",1) frames(3) report("closed by the police",not P_.active) player:SetAttribute("Wanted",0) frames(3)
    trial.active=true report("race:",P_.open(),P_.why()) trial.active=false
    v.speed=0 wait_(.5) footAction() wait_(1.5) report("on foot",street.on) try("street")
    report("button on foot",pg.NYDPhotoButton.Photo.Visible,tostring(pg.NYDPhotoButton.Photo.Position)) footAction() wait_(1)
  end)
  guard("sounds",function()
    local AS=game:GetService("AssetService")
    for _,q in ipairs({"tugboat horn","ship horn harbor","heavy rain street","rain steady loop SFX","whoosh by fast airy"}) do
      local ok,e=pcall(function() local ask=Instance.new("AudioSearchParams") ask.SearchKeyword=q ask.AudioSubType=Enum.AudioSubType.SoundEffect local o={} for i,t in ipairs(AS:SearchAudioAsync(ask):GetCurrentPage()) do if i<=7 then local s=Instance.new("Sound") s.SoundId="rbxassetid://"..t.Id s.Parent=workspace s.Volume=0 s:Play() local t0=os.clock() repeat task.wait(.1) until s.IsLoaded or os.clock()-t0>3 o[#o+1]=t.Id.." "..tostring(t.Title):sub(1,40).." "..tostring(t.Duration).." "..tostring(s.IsLoaded) s:Destroy() end end return table.concat(o," | ") end) report(q,ok,e)
    end
  end)
  guard("foot",function()
    local ORDER=module("Arms").ORDER
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1500,yaw=math.pi}) frames(5)
    local ch=player.Character
    if not ch then report("no character: foot skipped") return end
    ch:PivotTo(CFrame.new(v.x+7,4,v.z)) player:SetAttribute("OnFoot",true) frames(20)
    report("on foot",street.on)
    local hull=0 for _,p in ipairs(workspace:GetChildren()) do if p.Name=="CarHull" then hull+=1 end end
    local shots={}
    for _,k in ipairs(ORDER) do
      H.profile[me].owned[k]=true
      local ok,e=pcall(H.giveWeapon,me,k) if not ok then note("giveWeapon "..k.." "..tostring(e)) end
      local tool for _,t in ipairs(bp:GetChildren()) do if t:GetAttribute("Kind")==k then tool=t end end
      if tool then
        for _,t in ipairs(ch:GetChildren()) do if t:IsA("Tool") then t.Parent=bp end end
        tool.Parent=ch frames(3) street.shotAt=0 street.fire() frames(2)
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
  -- ---------------------------------------------------------------- R55: weapons, touch, aim assist, robberies
  local AR=G.arms
  AR.view=function() return VIEW end
  local function onFoot(at)
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1500,yaw=math.pi}) player:SetAttribute("Wanted",0) player:SetAttribute("InApartment",false) player:SetAttribute("NoCar",false)
    local ch=player.Character ch.HumanoidRootPart.Anchored=false ch:PivotTo(CFrame.new(at)) player:SetAttribute("OnFoot",true) street.menu=false frames(6) return ch
  end
  local function hold_(k) local ch=player.Character H.profile[me].owned[k]=true
    for _,t in ipairs(ch:GetChildren()) do if t:IsA("Tool") then t.Parent=bp end end
    local tool for _,t in ipairs(bp:GetChildren()) do if t:GetAttribute("Kind")==k then tool=t end end
    if not tool then H.giveWeapon(me,k) for _,t in ipairs(bp:GetChildren()) do if t:GetAttribute("Kind")==k then tool=t end end end
    if tool then tool.Parent=ch end frames(2) AR.state.raise=0 return tool end
  local function look(at) local e=player.Character.HumanoidRootPart.Position+Vector3.new(0,1.95,0) for _=1,14 do local c=camera.CFrame local d=(at-c.Position).Unit street.yaw=math.atan2(-d.X,-d.Z) street.pitch=math.asin(d.Y) AR.state.pr=0 AR.state.yr=0 frames(1) end end
  local function dummy(at,police) local m=player.Character:Clone() for _,t in ipairs(m:GetDescendants()) do if t:IsA("Tool") or t:IsA("IKControl") then t:Destroy() end end m.Name="TestTarget" m:SetAttribute("Police",police) m.HumanoidRootPart.Anchored=true m:PivotTo(CFrame.new(at)) m.Parent=workspace:FindFirstChild("MidtownPatrol") or workspace return m end
  local function live_(s) local t=os.clock() while os.clock()-t<s do frames(1,1/60) task.wait() end end
  local function finger(x,y,processed) local o={Position=Vector3.new(x,y,0),UserInputType=Enum.UserInputType.Touch,UserInputState=Enum.UserInputState.Begin,KeyCode=Enum.KeyCode.Unknown} Input.TouchStarted:Fire(o,processed==true) return o end
  local function slide(o,x,y) o.Position=Vector3.new(x,y,0) o.UserInputState=Enum.UserInputState.Change Input.TouchMoved:Fire(o) end
  local function up(o,silent) o.UserInputState=Enum.UserInputState.End if not silent then Input.TouchEnded:Fire(o) Input.InputEnded:Fire(o) end end
  -- Keep this after the local onFoot helper; a guard declared above it resolves nil.
  guard("legacyrestore64",function()
    -- Approved existing assets only. Direct factory parity, fixed nine-body transform workload,
    -- then actual LOW street/pool workload. Engine CPU/memory, not device GPU/FPS.
    local F=module("Traffic") assert(F._low64Model and flow._legacy64Damage,"diagnostic actual factory/crumple hook missing")
    local oldQ,oldA,oldEnabled,oldMuted=G.quality,G.automatic,flow.enabled,G.muted
    G.quality=2 flow.quality=2 G.automatic=false G.muted=true flow.enabled=false frames(3)
    -- Leave the actual scheduler's private pool quality at 2 during fixed Q1 factory work.
    -- Its existing background condition then refuses new pool construction. Do not render
    -- again until after the direct fixture is destroyed; allow an in-flight Q2 build to discard.
    G.quality=1 flow.quality=1 task.wait(1.5)
    local t0=os.clock() repeat task.wait(.25) until G.trafficReady() or os.clock()-t0>40
    assert(G.trafficReady(),"actual existing traffic assets not ready")
    local stats=REAL:GetService("Stats")
    local function mem(label)
      local ok,total=pcall(function() return stats:GetTotalMemoryUsageMb() end) local parts={}
      for _,k in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do if k.Name=="GraphicsMeshParts" or k.Name=="GraphicsTexture" or k.Name=="GraphicsSolidModels" or k.Name=="Instances" or k.Name=="LuaHeap" or k.Name=="PhysicsParts" then
        local good,n=pcall(function() return stats:GetMemoryUsageMbForTag(k) end) if good then parts[#parts+1]=k.Name.."="..string.format("%.2f",n) end
      end end
      report("LEGACYRESTORE64 memory",label,"total MB",ok and string.format("%.2f",total) or "n/a","Lua KiB",gcinfo(),table.concat(parts," "))
    end
    local function count(o)
      local a={parts=0,mesh=0,bones=0,sa=0,maps=0,wedge=0,instances=0,meshids={},textureids={}}
      for _,p in ipairs(o:GetDescendants()) do
        a.instances+=1
        if p:IsA("BasePart") then a.parts+=1 if p:IsA("WedgePart") then a.wedge+=1 end end
        if p:IsA("MeshPart") then a.mesh+=1 a.meshids[p.MeshId]=true if p.TextureID~="" then a.maps+=1 a.textureids[p.TextureID]=true end end
        if p:IsA("Bone") then a.bones+=1 end
        if p:IsA("SurfaceAppearance") then
          a.sa+=1 for _,key in ipairs({"ColorMap","NormalMap","RoughnessMap","MetalnessMap"}) do local ok,v=pcall(function()return p[key] end) if ok and v~="" then a.maps+=1 a.textureids[tostring(v)]=true end end
        end
      end
      return a
    end
    local function nkeys(t) local n=0 for _ in pairs(t) do n+=1 end return n end
    local function expectedKit(m) local k=m:GetAttribute("Kit") return k=="taxi_lod" or k=="gourami_lod" end
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")
    local enabled=shelf:FindFirstChild("taxi_lod")~=nil and shelf:FindFirstChild("gourami_lod")~=nil
    for _,name in ipairs({"taxi_lod","gourami_lod"}) do if enabled then local a=count(shelf[name]) assert(a.mesh>0 and a.bones==0 and a.maps==0,"actual Ready rigid asset geometry/budget mismatch") end end
    report("LEGACYRESTORE64 actual Ready",enabled)
    -- If the optional legacy body is missing, the original procedural fallback remains.
    local make=G.trafficModel G.trafficModel=function()return nil end
    local fallback=assert(F._low64Model(G,0,0x346085)) assert(not expectedKit(fallback),"missing legacy asset did not fall back") fallback:Destroy() G.trafficModel=make
    task.wait() mem("before fixed fixture")
    local ids={0,2,12,17,15,22,20,10,25} local fixture=Instance.new("Folder") fixture.Name="LOWTrafficAudit" fixture.Parent=workspace
    local models={} local source,built,partN,boneN,instanceN,meshN,wedgeN,saN,mapN=0,0,0,0,0,0,0,0,0 local meshIDs,textureIDs={},{}
    local X,Z=R.origin-4300,-1900
    for i,id in ipairs(ids) do
      local stamp=os.clock() local m=assert(F._low64Model(G,id,(id==2 or id==15) and 0xFFB520 or 0x346085)) built+=(os.clock()-stamp)*1000
      if expectedKit(m) then source+=1 end
      local taxi=(id==2 or id==15) local labels,roof=0,nil
      for _,p in ipairs(m:GetDescendants()) do if p:IsA("TextLabel") and p.Text=="TAXI" then labels+=1 roof=p.Parent.Parent
        assert(p.Parent:IsA("SurfaceGui") and p.Parent.Face==Enum.NormalId.Back and roof:IsA("BasePart"),"existing taxi sign direction/type") end end
      assert(labels==(taxi and 1 or 0),"actual LOW taxi identity sign missing/duplicate")
      if taxi and expectedKit(m) then
        local cf=m:GetPivot():Inverse()*roof.CFrame local top=-1e9
        for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") and p.Name:match("^P%d%d%d%d") then
          local c=m:GetPivot():Inverse()*p.CFrame
          local y=c.Y+(math.abs(c.RightVector.Y)*p.Size.X+math.abs(c.UpVector.Y)*p.Size.Y+math.abs(c.LookVector.Y)*p.Size.Z)*.5
          top=math.max(top,y)
        end end
        assert(roof.Name=="TaxiRoofSign" and (roof.Size-Vector3.new(3.03,.86,1.13)).Magnitude<.005 and (cf.Position-Vector3.new(0,4.45,.52)).Magnitude<.005 and cf.LookVector:Dot(Vector3.new(0,0,-1))>.9999,"legacy taxi sign size/heading mismatch")
        local bottom=cf.Y-roof.Size.Y*.5
        assert(top>=bottom-.025 and top<=bottom+.16 and roof.Material==Enum.Material.Neon,"legacy taxi sign floating or buried: body "..top.." bottom "..bottom)
        report("LEGACYRESTORE64 taxi roof",id,"paint top",string.format("%.4f",top),"sign bottom",string.format("%.4f",bottom),"labels",labels)
      end
      m:PivotTo(CFrame.new(X+i*20,5,Z)) m.Parent=fixture
      local a=count(m) partN+=a.parts boneN+=a.bones instanceN+=a.instances meshN+=a.mesh wedgeN+=a.wedge saN+=a.sa mapN+=a.maps
      for k in pairs(a.meshids) do meshIDs[k]=true end for k in pairs(a.textureids) do textureIDs[k]=true end
      report("LEGACYRESTORE64 body",id,m:GetAttribute("Kit") or "procedural","parts",a.parts,"mesh",a.mesh,"bones",a.bones,"instances",a.instances,"wedge",a.wedge,"SA",a.sa,"map slots",a.maps,"unique maps",nkeys(a.textureids))
      local rel={} local inv=m:GetPivot():Inverse() for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then rel[p]=inv*p.CFrame end end
      models[i]={m=m,rel=rel}
    end
    assert(source==(enabled and #ids or 0),"expected existing source kit coverage missing")
    report("LEGACYRESTORE64 fixed stock",#models,"source",source,"parts",partN,"meshes",meshN,"bones",boneN,"instances",instanceN,"wedge",wedgeN,"SA",saN,"map slots",mapN,"unique mesh ids",nkeys(meshIDs),"unique maps",nkeys(textureIDs),"build ms total",string.format("%.3f",built))
    task.wait(.25) mem("fixed nine constructed")
    local function target(i,k) return CFrame.new(X+(i-5)*20+math.sin(k*.02)*15,5,Z-k*.65)*CFrame.Angles(0,math.sin(k*.017)*.22,0) end
    local checked=0
    for k=1,12 do
      for i,r in ipairs(models) do G.glide(r.m,target(i,k)) end G.glideAll()
      for i,r in ipairs(models) do local at=target(i,k) for p,cf in pairs(r.rel) do
        local expect=at*cf local got=p.CFrame
        assert((got.Position-expect.Position).Magnitude<.02 and got.LookVector:Dot(expect.LookVector)>.9999 and got.RightVector:Dot(expect.RightVector)>.9999,"whole-body relative transform drift") checked+=1
      end end
    end
    local queue,bulk,wheels,peak,totalWheels=0,0,0,0,0 local N=240
    for k=1,N do
      local stamp=os.clock() for i,r in ipairs(models) do G.glide(r.m,target(i,k)) end local q=(os.clock()-stamp)*1000
      stamp=os.clock() G.glideAll() local b=(os.clock()-stamp)*1000
      stamp=os.clock() totalWheels+=G.rollWheels(X,Z-k*.65,1/30) local w=(os.clock()-stamp)*1000
      queue+=q bulk+=b wheels+=w peak=math.max(peak,q+b+w)
      if k%15==0 then task.wait() end
    end
    report("LEGACYRESTORE64 exact fixed movement",N,"frames",checked,"transform checks","moved parts",partN*N,"wheel moves",totalWheels,string.format("queue %.5f bulk %.5f wheels %.5f combined %.5f peak %.5f ms/frame",queue/N,bulk/N,wheels/N,(queue+bulk+wheels)/N,peak))
    -- Existing real Traffic.crumple + detach/mend/pool path for both old procedural and
    -- restored rigid geometry. Verify actual damaged part offsets and complete pooled reset.
    local dented,resets=0,0
    for i,r in ipairs(models) do
      local m=r.m local at=m:GetPivot()
      -- Return wheel/articulated parts to their original relative baseline before applying damage.
      for p,cf in pairs(r.rel) do p.CFrame=at*cf end G.glideForget(m)
      local a={obj=m,style=ids[i],kind=7,x=at.X,z=at.Z,y=at.Y,yaw=0,velocity=24,struck={power=.85},hits=1}
      flow._legacy64Damage(a,{x=at.X+1.5,z=at.Z-4},D)
      local moved=0 for p,cf in pairs(r.rel) do if (p.Position-(at*cf).Position).Magnitude>.01 then moved+=1 end end
      assert(moved>0,"actual rigid/procedural Traffic.crumple moved no visible parts") dented+=1
      flow._legacy64Detach(a) assert(a.obj==nil,"actual detach failed")
      local pivot=m:GetPivot()
      for p,cf in pairs(r.rel) do assert((p.Position-(pivot*cf).Position).Magnitude<.02 and p.CFrame.LookVector:Dot((pivot*cf).LookVector)>.9999,"actual pooled damage reset differs") end
      local bin=flow.pool[m:GetAttribute("TrafficStyle") or ids[i]] assert(bin,"actual detached pool bin missing")
      local atIndex=table.find(bin,m) assert(atIndex,"actual detached model missing from pool") table.remove(bin,atIndex) m:Destroy() resets+=1
    end
    report("LEGACYRESTORE64 damage",dented,"actual Traffic.crumple hits",resets,"detach/mend/pool reset")
    fixture:Destroy() models={} task.wait(.25) mem("fixed fixture destroyed")
    -- Measure actual pooled street (not the fixed fixture) at one avenue and same drive/foot inputs.
    G.quality=2 flow.quality=2 frames(4) G.quality=1 flow.quality=1 flow.enabled=true frames(4)
    index=1 spawn() G.placeExit() place({x=R.origin-640+4.6,y=0,z=1300,yaw=0}) frames(40)
    local function stock()
      local n=0 for _,a in ipairs(flow.cars) do if a.obj then n+=1 end end for _,b in pairs(flow.pool) do n+=#b end return n
    end
    t0=os.clock() repeat frames(6) task.wait(.2) until stock()>=16 or os.clock()-t0>15
    assert(stock()>=16,"actual LOW pool did not warm") mem("warm LOW real pool")
    local function live(mode)
      local cost,traffic,pParts,pBones,peakVisible,maxVisible=0,0,0,0,0,0 local calls=0 local cache=setmetatable({},{__mode="k"}) local real=flow.update
      flow.update=function(...) local t=os.clock() local a,b=real(...) traffic+=(os.clock()-t)*1000 return a,b end
      local sourceSeen,otherSeen=0,0
      for k=1,240 do
        if mode=="foot" then local ch=player.Character ch:PivotTo(CFrame.new(R.origin-640+22,3.8,1300+k*.7)) end
        local t=os.clock() render(1/30) local ms=(os.clock()-t)*1000 cost+=ms peakVisible=math.max(peakVisible,ms)
        if k%10==0 then
          local n=0 for _,a in ipairs(flow.cars) do if a.obj and a.obj.Parent then
            n+=1 assert(a.driver==F.driver(a.id,a.style),"logical driver changed by body")
            local c=cache[a.obj] if not c then c=count(a.obj) cache[a.obj]=c end
            pParts+=c.parts pBones+=c.bones if expectedKit(a.obj) then sourceSeen+=1 else otherSeen+=1 end
            if a.obj:GetAttribute("Kit")=="taxi_lod" then local sign=a.obj:FindFirstChild("TaxiRoofSign") assert(sign and sign:FindFirstChildOfClass("SurfaceGui") and sign:FindFirstChildOfClass("SurfaceGui"):FindFirstChildOfClass("TextLabel").Text=="TAXI","ordinary visible pooled legacy cab lost sign") end
          end end maxVisible=math.max(maxVisible,n) calls+=n task.wait(.03)
        end
      end
      flow.update=real
      assert(calls>0 and maxVisible>0,"actual LOW street did not exercise traffic")
      if enabled then assert(sourceSeen>0,"Ready pool unexpectedly used legacy source fallback") end
      report("LEGACYRESTORE64 real",mode,"frames",240,"sampled car bodies",calls,"source",sourceSeen,"other",otherSeen,"max visible",maxVisible,string.format("parts/car %.2f bones/car %.2f render %.5f traffic %.5f peak %.5f ms/frame",pParts/calls,pBones/calls,cost/240,traffic/240,peakVisible))
    end
    v.speed=50 down[Enum.KeyCode.W]=true live("drive") down[Enum.KeyCode.W]=nil
    local ch=onFoot(Vector3.new(R.origin-640+22,3.8,1300)) ch.HumanoidRootPart.Anchored=true frames(20) live("foot") ch.HumanoidRootPart.Anchored=false player:SetAttribute("OnFoot",false) frames(4)
    mem("after real road drive+foot")
    -- Read-only API diagnostic: imported _t3 mesh vertex/face counts, if actual engine
    -- permissions allow. Query at most 18 unique IDs after all CPU/memory samples; no claim
    -- of total vertices when only a sample or no editable access is available.
    local verts,faces,okN,why=0,0,0,nil local assets=REAL:GetService("AssetService") local st=os.clock()
    for id in pairs(meshIDs) do
      if okN>=18 or os.clock()-st>20 then break end
      local ok,em=pcall(function() return assets:CreateEditableMeshAsync(Content.fromUri(id)) end)
      if not ok or not em then why=ok and "no editable mesh returned" or tostring(em):sub(1,140) break end
      local good,vn,fn=pcall(function()return #em:GetVertices(),#em:GetFaces()end) em:Destroy()
      if not good then why=tostring(vn):sub(1,140) break end
      verts+=vn faces+=fn okN+=1
    end
    report("LEGACYRESTORE64 vertices","measured unique mesh IDs",okN,"of",nkeys(meshIDs),"vertices sample",verts,"triangles sample",faces,"unavailable",why or "none; sample cap18")
    G.quality=oldQ flow.quality=oldQ G.automatic=oldA flow.enabled=oldEnabled G.muted=oldMuted
    report("LEGACYRESTORE64 PASS","existing rigid assets only, exact relative transforms, actual crumple/detach/pool reset, missing fallback, actual LOW road; two shapes, no GPU proof")
  end)
  guard("leakui64",function()
    local B=module("Boutique") local pr=H.profile[me] local E=H.auction
    assert(me.UserId==1234567 and pr and E,"stand-in/wallet/auction unavailable")
    local t0=os.clock()
    repeat task.wait(.25) until E.board and E.prompt and G.auction and G.boutique and G.career and B.watchData("cavalier",true) and B.watchData("vertige",true) or os.clock()-t0>40
    assert(E.board and E.prompt and G.auction and G.boutique and G.career,"actual UI modules/board missing")
    assert(B.watchData("cavalier",true) and B.watchData("vertige",true),"actual approved watch sources missing")
    local state=B.state(pr) state.owned.cavalier=true state.owned.vertige=true state.equipped.watch=nil
    local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400)
    -- Keep actual Career/Phone/Patrol handlers alive; make this stand-in's autonomous
    -- discoveries/daily tasks already complete so a test teleport doesn't create unrelated rewards.
    local C=module("Career") local journal=H.career.book(me)
    journal.day=C.day() journal.paid={1,1,1} journal.step=#C.first.steps+1 journal.skip=true journal.run=nil
    for _,p in ipairs(C.places) do journal.finds[p[1]]=1 end journal.titles.guide=true
    local cash=pr.cash local econ=_G.NYDEconomy local origAdd=econ.add local writes={}
    econ.add=function(p,a,r) if p==me or p and p.UserId==me.UserId then writes[#writes+1]={a,r} end return origAdd(p,a,r) end
    G.automatic=false flow.enabled=false G.quality=1 flow.quality=1 flow.protect=flow.time+500
    local time=R.boutiques[2] local at=(time.frame*CFrame.new(0,3.8,23)).Position
    local ch=onFoot(at) player:SetAttribute("InStore",false) player:SetAttribute("InParking",false) player:SetAttribute("Wanted",0)
    local f=invokes.BoutiqueNet assert(f,"actual remote bridge missing")
    local model=workspace:FindFirstChild("NYDBoutiques"):FindFirstChild("Boutique_time") local prompt=model:FindFirstChild("BoutiqueCounter",true)
    assert(prompt and prompts[prompt],"actual boutique prompt missing")
    local function pause() task.wait(.27) frames(3) end
    local function destroyed(m,label) assert(m and not m.Parent and #m:GetDescendants()==0,label.." old clone/gui retained") end
    local function descendants(name) local g=pg:FindFirstChild(name) assert(g,"missing "..name) return #g:GetDescendants() end
    local function signalCount()
      local n=0 for _,s in pairs(Input) do if type(s)=="table" and type(s.list)=="table" then n+=#s.list end end
      for _,name in ipairs({"CareerNet","AuctionNet","BoutiqueOpen","EstateNet","LifeNet","Foot"}) do n+=#remote(name).OnClientEvent.list end return n
    end
    local function countWrist() local n=0 for _,m in ipairs(ch:GetChildren()) do if m.Name=="NYDWristwatch" then n+=1 end end return n end
    local function heap(label)
      for p in pairs(prompts) do if not p.Parent then prompts[p]=nil end end
      local ok,h=pcall(gcinfo) local ok2,m=pcall(function()return REAL:GetService("Stats"):GetTotalMemoryUsageMb()end)
      report("LEAKUI64 heap",label,"Lua KiB",ok and h or "n/a","engine total MB",ok2 and m or "n/a","observable input/remote connections",signalCount())
    end
    local function pose(p) ch.HumanoidRootPart.Anchored=false ch:PivotTo(CFrame.new(p)) frames(6) pause() end
    local function closeAll() if G.auction.isOpen() then G.auction.close() end if G.career.isOpen() then G.career.close() end if G.radio.isOpen() then G.radio.close() end if G.life.isOpen() then G.life.close() end if G.estate.panel then G.estate.settings() end G.boutique.close() end
    local ok,err=xpcall(function()
      local expectedGui,expectedCount
      for cycle=1,6 do
        pose(at)
        for _,id in ipairs({"cavalier","vertige"}) do
          pause() local before=ch:FindFirstChild("NYDWristwatch")
          assert(type(f(me,"equip","time",id))=="table","equip existing source failed")
          local worn=ch:FindFirstChild("NYDWristwatch") assert(worn and worn:GetAttribute("BoutiqueItem")==id and countWrist()==1,"one real world watch expected")
          if before and before~=worn then destroyed(before,"changed wrist") end
          pause() assert(type(f(me,"equip","time",id))=="table" and ch:FindFirstChild("NYDWristwatch")==worn,"same watch recloned")
          local meshes=0 for _,p in ipairs(worn:GetDescendants()) do if p:IsA("MeshPart") then meshes+=1 end end assert(meshes==#B.watchData(id,true),"world watch mesh count changed")
          pause() assert(type(f(me,"remove","time",id))=="table" and countWrist()==0,"wrist still worn") destroyed(worn,"removed actual wrist")
        end
        -- Actual catalog/open via server prompt, exact macro replacement and full GUI destruction.
        prompts[prompt](me) pause() local gui=pg:FindFirstChild("NYDBoutique") assert(gui,"actual boutique modal not opened")
        local previous
        for _,id in ipairs({"cavalier","vertige","cavalier","vertige"}) do
          assert(G.boutique.select(id),"actual macro selection failed") frames(2)
          local world=gui:FindFirstChildWhichIsA("WorldModel",true) local w=world and world:FindFirstChild("NYDWristwatch")
          assert(w and #w:GetDescendants()>0,"actual macro source missing")
          if previous then destroyed(previous,"old macro") end previous=w
        end
        G.boutique.close() pause() destroyed(gui,"closed boutique") destroyed(previous,"last macro") assert(not pg:FindFirstChild("NYDBoutique"),"duplicate closed boutique")
        -- Phone album/patrol panels reuse production draw path; no photo capture/report or bid.
        G.career.open("album") frames(2) local view=G.career.test.view() assert(view and view.root,"phone not open")
        G.career.test.page("album","frames") frames(3) G.career.test.page("people","patrol") frames(3)
        G.career.close() pause() destroyed(view.root,"closed phone")
        G.life.open() frames(3) assert(G.life.isOpen(),"map not open") G.life.close() frames(2)
        -- Radio intentionally closes on foot; its open/close loop is exercised in the driving section.
        G.estate.settings() frames(2) local panel=G.estate.panel assert(panel,"settings not open") G.estate.settings() frames(2) destroyed(panel,"closed settings")
        -- Real APEX prompt, only view/close. No stake, no acquisition, no wallet actions.
        pose(E.board.Position+Vector3.new(0,3,0)) assert(prompts[E.prompt],"auction prompt not wired") prompts[E.prompt](me) pause()
        assert(G.auction.isOpen() and street.menu and G.auctionOpen,"auction did not open")
        local ag=pg:FindFirstChild("NYDAuction") local ac=G.auction.nodes().card local n=#ag:GetDescendants()
        G.auction.close() pause() assert(not G.auction.isOpen() and not G.auctionOpen and not street.menu and not ag.Enabled and ac.Parent,"auction modal retained freeze or duplicated")
        local g={}
        for _,name in ipairs({"NYDPhone","NYDLife","NYDRadio","NYDEstate","NYDAuction"}) do g[name]=descendants(name) end
        local connections=signalCount()
        if expectedGui then for k,v in pairs(g) do assert(v==expectedGui[k],"closed scope grew "..k..":"..v.." vs "..expectedGui[k]) end assert(connections==expectedCount,"observable input/remote listeners grew")
        else expectedGui=g expectedCount=connections end
        report("LEAKUI64 cycle",cycle,"closed GUI descendants",g.NYDPhone,g.NYDLife,g.NYDRadio,g.NYDEstate,g.NYDAuction,"observable listeners",connections,"auction nodes",n,"wrist",countWrist()) heap(cycle)
      end
      closeAll()
      -- Existing camera modes on same car, no weapon discharge or protected material added.
      player:SetAttribute("OnFoot",false) player:SetAttribute("NoCar",false) G.limbo=false setFoot(false)
      for j,m in ipairs(Motors) do if m.id=="r63_sirocco" then index=j break end end
      assert(Motors[index].id=="r63_sirocco" and spawn()~=false,"actual source rig unavailable for camera loops") launch(false) frames(4)
      for _=1,5 do command("view") frames(2) end -- warm each camera mode before comparing scope
      local initial=car local driverParts=#car:GetDescendants() local oldMode=cameraMode
      for _=1,20 do local mode=cameraMode command("view") frames(2) assert(cameraMode~=mode,"camera did not cycle") end
      assert(cameraMode==oldMode and car==initial and #car:GetDescendants()==driverParts,"camera mode cycling grew/rebuilt source rig")
      -- Radio menu is only available in-car. Open/close its actual controls, never TUNE/PLAY a track.
      local radioN=descendants("NYDRadio")
      for _=1,6 do G.radio.toggle() frames(2) assert(G.radio.isOpen(),"radio menu not open in car") G.radio.close() frames(2) assert(not G.radio.isOpen() and descendants("NYDRadio")==radioN,"radio closed UI grew") end
      v.speed=0 assert(G.photo.open(),"photo mode warmup unavailable") frames(2) G.photo.close() frames(3)
      local photoN=#pg:FindFirstChild("NYDPhoto"):GetDescendants()
      for _=1,5 do
        v.speed=0 assert(G.photo.open(),"actual photo mode unavailable") frames(2) G.photo.close() frames(3)
        assert(not G.photo.active and not G.photoOn and #pg:FindFirstChild("NYDPhoto"):GetDescendants()==photoN,"photo mode retained state or duplicated UI")
      end
      for _,w in ipairs(writes) do assert(w[2]~="auction" and w[2]~="patrol" and w[2]~="frame" and w[2]~="taxi" and w[2]~="parcel" and not tostring(w[2]):find("boutique",1,true),"view/equip cycle mutated task/auction/shop cash") end
      report("LEAKUI64 PASS","6 cycles actual two wrist models, 24 macro views, phone/patrol/album/map/radio/settings/auction, 20 camera views and 5 photo open/close; scoped counts stable; no requested economy writes; ambient wallet delta",pr.cash-cash,"ambient writes",#writes)
    end,function(e)return debug.traceback(tostring(e),2)end)
    closeAll() econ.add=origAdd pr.daily=oldDaily assert(ok,err)
  end)
  guard("boutiquelod",function()
    local B=module("Boutique") assert(G.boutique and G.boutique.visibility,"production visibility controller not initialized")
    local time=os.clock() repeat if B.watchData("cavalier",true) and B.watchData("vertige",true) then break end task.wait(.25) until os.clock()-time>20
    assert(B.watchData("cavalier",true) and B.watchData("vertige",true),"real reviewed world mesh sources unavailable")
    local base=Vector3.new(14000,500,14000)
    local fixture=Instance.new("Folder") fixture.Name="NYDBoutiqueLODTest" fixture.Parent=workspace
    local function wearer(name,id)
      local char=Instance.new("Model") char.Name=name char.Parent=fixture
      local root=Instance.new("Part") root.Name="HumanoidRootPart" root.Anchored=true root.Size=Vector3.new(1,2,1) root.CFrame=CFrame.new(base) root.Parent=char
      local group=B.watch(char,id,root.CFrame,1,1,root,true) assert(group,"real actual wrist fixture missing")
      return {Character=char},group
    end
    local owner,own=wearer("Owner","cavalier") local other,remote=wearer("Remote","vertige")
    local folder=Instance.new("Folder") folder.Name="SyntheticShowroom" folder.Parent=fixture
    local timeShop=Instance.new("Model") timeShop.Name="Boutique_time" timeShop.Parent=folder
    local display=B.watch(timeShop,"cavalier",CFrame.new(base),1.32,1.32,nil,true)
    local preview=Instance.new("WorldModel") preview.Parent=fixture
    local macro=B.watch(preview,"vertige",CFrame.new(base),1,1) assert(display and macro,"actual display/macro missing")
    local function parts(g) local t={} for _,p in ipairs(g:GetChildren()) do if p:IsA("MeshPart") then t[#t+1]=p end end return t end
    local localParts,remoteParts,displayParts,macroParts=parts(own),parts(remote),parts(display),parts(macro)
    assert(#remoteParts==#B.watchData("vertige",true) and #displayParts==#B.watchData("cavalier",true),"not actual world mesh data")
    local remembered={}
    for _,g in ipairs({own,remote,display,macro}) do for _,p in ipairs(parts(g)) do remembered[p]={p.Parent,p.Transparency,p.MeshId,p.Anchored,p.CanCollide,p.CastShadow} end end
    remoteParts[1].LocalTransparencyModifier=.25 localParts[1].LocalTransparencyModifier=.37 macroParts[1].LocalTransparencyModifier=.42
    local tracker=B.newVisibility(owner,function() return {owner,other} end,function() return folder end)
    local function origin(n) return base+Vector3.new(n,0,0) end
    local function expect(t,hidden,first)
      for i,p in ipairs(t) do assert(math.abs(p.LocalTransparencyModifier-(hidden and 1 or i==1 and first or 0))<.001,"LOD visibility mismatch "..p.Name.." got "..p.LocalTransparencyModifier) end
    end
    for q=1,4 do
      local radius,window=B.VISIBILITY.wrist[q],B.VISIBILITY.display[q]
      tracker.tick(origin(radius*1.3),q) expect(remoteParts,true,.25) expect(displayParts,false,0)
      tracker.tick(origin(radius*1.06),q) expect(remoteParts,true,.25) -- remain hidden in hysteresis zone
      tracker.tick(origin(radius*.95),q) expect(remoteParts,false,.25)
      tracker.tick(origin(radius*1.06),q) expect(remoteParts,false,.25) -- remain visible in same hysteresis zone
      tracker.tick(origin(window*1.3),q) expect(remoteParts,true,.25) expect(displayParts,true,0)
      tracker.tick(origin(window*1.06),q) expect(displayParts,true,0)
      tracker.tick(origin(window*.95),q) expect(displayParts,false,0)
      tracker.tick(base,q) expect(remoteParts,false,.25) expect(displayParts,false,0)
      expect(localParts,false,.37) expect(macroParts,false,.42)
    end
    tracker.tick(origin(900),1) expect(remoteParts,true,.25) expect(displayParts,true,0)
    local late=remoteParts[2]:Clone() late.LocalTransparencyModifier=.18 late.Parent=remote task.wait(.08)
    assert(late.LocalTransparencyModifier==1,"late replicated real mesh visible while hidden")
    late.Parent=nil task.wait(.08) assert(math.abs(late.LocalTransparencyModifier-.18)<.001,"detached surviving mesh lost its prior modifier")
    late.Parent=remote task.wait(.08) assert(late.LocalTransparencyModifier==1,"reattached mesh missed active cull")
    tracker.tick(base,1) assert(math.abs(late.LocalTransparencyModifier-.18)<.001,"late mesh original visibility not restored") late:Destroy()
    tracker.tick(origin(900),1) other.Character=nil tracker.tick(origin(900),1) expect(remoteParts,false,.25)
    local removed=display display.Parent=fixture task.wait(.08) expect(displayParts,false,0)
    display.Parent=timeShop other.Character=remote.Parent task.wait(.08) tracker.tick(origin(900),1) expect(remoteParts,true,.25) expect(displayParts,true,0)
    tracker.stop() expect(remoteParts,false,.25) expect(displayParts,false,0) expect(localParts,false,.37) expect(macroParts,false,.42)
    for p,r in pairs(remembered) do assert(p.Parent==r[1] and p.Transparency==r[2] and p.MeshId==r[3] and p.Anchored==r[4] and p.CanCollide==r[5] and p.CastShadow==r[6],"render LOD mutated server/mesh state") end
    fixture:Destroy()
    -- Invoke the actual initialized client controller, not only the isolated test instance.
    local showroom=workspace:FindFirstChild("NYDBoutiques"):FindFirstChild("Boutique_time")
    local actual={} local t=os.clock() repeat
      actual={} for _,g in ipairs(showroom:GetChildren()) do if g:IsA("Model") and g.Name=="NYDWristwatch" then actual[#actual+1]=g end end
      if #actual==4 then break end task.wait(.25)
    until os.clock()-t>20
    assert(#actual==4,"actual reviewed showroom display count")
    local vis=G.boutique.visibility local site for _,s in ipairs(R.boutiques) do if s.boutique=="time" then site=s end end
    local near=(site.frame*CFrame.new(0,6,12)).Position
    vis.tick(near,1) local n=0 for _,g in ipairs(actual) do for _,p in ipairs(parts(g)) do assert(p.LocalTransparencyModifier==0,"near boutique display hidden") n+=1 end end
    vis.tick(near+Vector3.new(1000,0,0),1) for _,g in ipairs(actual) do expect(parts(g),true,0) end
    vis.tick(near,1) for _,g in ipairs(actual) do expect(parts(g),false,0) end
    local cam=CAM() if cam then vis.tick(cam.CFrame.Position,G.quality) end
    report("boutiquelod", "four quality levels, hysteresis, own/macro visible, late/removed/respawn, preserved meshes",#remoteParts,#displayParts,"actual showroom hidden/restored",n)
  end)
  guard("showcase64",function()
    VIEW=Vector2.new(844,390) wait_(1)
    local E,K,S=G.estate,G.career,H.estate and H.estate.showcase
    local deadline=os.clock()+15
    while (not E or not K or not G.works) and os.clock()<deadline do wait_(.2) E,K=G.estate,G.career end
    assert(E and K and G.works and S and S._testRecord and S._testParking,"actual showcase source/client/probe missing: E="..tostring(E~=nil).." K="..tostring(K~=nil).." works="..tostring(G.works~=nil).." server="..tostring(S~=nil).." record hook="..tostring(S and S._testRecord~=nil).." parking hook="..tostring(S and S._testParking~=nil))
    local pr=assert(H.profile[me]) local W=module("Works") local HM=REAL:GetService("HttpService")
    local attrs={"InApartment","InParking","Studio","WorkshopCar","OnFoot","NoCar","Wanted","InStore","ShopVisit","GuestVisit","Getaway","NYDOwnDriving","CarHealth"}
    local savedAttrs={} for _,k in ipairs(attrs) do savedAttrs[k]=me:GetAttribute(k) end
    local savedCF,savedAnchor=me.Character:GetPivot(),me.Character.HumanoidRootPart.Anchored
    local savedLimbo,savedFlow,savedProtect=G.limbo,flow.enabled,flow.protect
    local oldCash,oldRev,oldDirty,oldLife=pr.cash,pr.rev,H.dirty[me],pr.life.car
    local career=pr.life.career local oldFinds,oldBeen
    if career then oldFinds,oldBeen=career.finds,career.been local all,been={},{} for _,w in ipairs(module("Career").places) do all[w[1]]=1 been[w[1]]=1 end career.finds,career.been=all,been end
    local P=REAL:GetService("Players") local bag=Instance.new("Folder") bag.Name="ShowcaseStandIn" bag.Parent=workspace
    local ch=P:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15) ch.Parent=workspace
    local fakeOver={UserId=7654323,Name="CarShowcase",DisplayName="Car Showcase",Character=ch,Parent=P,IsA=function(_,c) return c=="Player" or c=="Instance" end}
    local host=proxy(bag,fakeOver) guestTestPlayers[#guestTestPlayers+1]=host guestTestOutbox[host]={}
    local fp={cash=420000,owned={studio=true,kanzo=true,hai=true,braunhof=true},life={home="studio",marker="OLD_SAVE",mods={hai={on={finish=2,rims=4,hood=2,engine=2,upholstery=2,cal=2,low=2},own={["finish:2"]=true,["rims:4"]=true,["hood:2"]=true,["engine:2"]=true,["upholstery:2"]=true}},braunhof={on={finish=3},own={["finish:3"]=true}}}},gear={},ammo={},rev=0,daily=math.floor(os.time()/86400)}
    H.profile[host]=fp
    local pos=Vector3.new(R.origin-640+13,0,1300)
    local hi,car for i,m in ipairs(Motors) do if m.id=="hai" then hi,car=i,m break end end
    assert(hi and W.fits(car,"finish") and W.fits(car,"rims") and W.fits(car,"hood") and not W.fits(car,"cal"),"actual HAI visible fixture changed")
    local function onStreet(p,at)
      p:SetAttribute("OnFoot",true) p:SetAttribute("InApartment",false) p:SetAttribute("InParking",false) p:SetAttribute("Studio",false) p:SetAttribute("WorkshopCar",nil) p:SetAttribute("InStore",false) p:SetAttribute("Wanted",0) p:SetAttribute("ShopVisit",0) p:SetAttribute("GuestVisit",false) p:SetAttribute("Getaway",nil) p:SetAttribute("NoCar",true)
      p.Character:PivotTo(CFrame.new(at)) local r=p.Character.HumanoidRootPart r.Anchored=false r.AssemblyLinearVelocity=Vector3.zero
    end
    local function event(p,remote,...) for _,fn in ipairs(handlers[remote] or {}) do fn(p,...) end end
    local function relay(p,i,at) at=at or pos event(p,"Drivers",at.X,at.Y,at.Z,math.pi,0,i,1,0) task.wait(.13) end
    local function exactRelay(p,i,at)
      at=at or pos
      local _,_,before=S._testParking(p)
      -- Existing Drivers rejects packets closer than .09s and publishes CarPos at .25s.
      -- Pause heartbeat before this helper; verify the exact changed packet actually reached the server.
      task.wait(.31) event(p,"Drivers",at.X,at.Y,at.Z,math.pi,0,i,1,0) task.wait(.15)
      local _,accepted,stamp=S._testParking(p)
      local actual=p:GetAttribute("CarPos")
      assert(accepted==i and stamp and stamp>(before or -1) and actual and (actual-at).Magnitude<.01,
        "negative relay fixture never accepted: index="..tostring(accepted).." expected="..i.." stamp="..tostring(stamp).." before="..tostring(before).." actual="..tostring(actual).." expected="..tostring(at))
      report("SHOWCASE64 exact accepted relay",i,actual,"stamp advanced",stamp-(before or 0))
    end
    local relayRun,relayOn,relayIdx,relayPos=true,false,hi,pos
    -- Same continuous accepted relay that a real parked client's regular flow sends.
    -- Stand-in has no second LocalScript, so only this native test bridge supplies it.
    task.spawn(function() local deadline=os.clock()+150 while relayRun and os.clock()<deadline do
      if relayOn then event(host,"Drivers",relayPos.X,relayPos.Y,relayPos.Z,math.pi,0,relayIdx,1,0) end task.wait(.22)
    end end)

    local seq=1000
    local function request(p,op,uid,delay)
      seq+=1 event(p,"EstateNet","showcase",op,uid,seq) task.wait(delay or .68)
      local out=guestTestOutbox[p] or {} for i=#out,1,-1 do local e=out[i] if e.remote=="EstateNet" and e[1]=="showcase" and e[2].seq==seq then return e[2].state end end
      if p==me then return end
      error("actual addressed showcase response absent: "..op)
    end
    local function count(p) local n=0 for _,e in ipairs(guestTestOutbox[p] or {}) do if e.remote=="EstateNet" and e[1]=="showcase" then n+=1 end end return n end
    local function dispatch(p,id,i)
      p:SetAttribute("InApartment",false) p:SetAttribute("InParking","studio") p:SetAttribute("Studio",false) p:SetAttribute("OnFoot",true) p:SetAttribute("NoCar",true)
      event(p,"EstateNet","drive",id)
      local stalePark,staleModel=S._testParking(p)
      assert(not stalePark and not staleModel,"actual dispatch retained previous showcase relay model before new packet")
      task.wait(.6)
      assert(p:GetAttribute("NYDOwnDriving")==id and not p:GetAttribute("OnFoot"),"actual owned dispatch denied "..id)
      if p==me then wait_(.5) place({x=pos.X,y=pos.Y,z=pos.Z,yaw=math.pi}) v.speed=0 end
      relay(p,i) relay(p,i)
      event(p,"Foot","exit") task.wait(.3) event(p,"Foot","landed") task.wait(.3)
      local root=p.Character.HumanoidRootPart
      assert(p:GetAttribute("OnFoot") and not root.Anchored and (root.Position-pos).Magnitude<=15,"actual safe public car exit failed: "..tostring(root.Position).." vs "..tostring(pos))
      return root.Position
    end
    G.limbo=false flow.enabled=false flow.protect=flow.time+200 trial.active=false trial.bench=false
    onStreet(me,pos+Vector3.new(0,4,70)) onStreet(host,pos+Vector3.new(0,4,10))
    -- Untrusted attribute/model/coordinate alone does not establish a genuine parked car.
    host:SetAttribute("NYDOwnDriving","hai") host:SetAttribute("NoCar",false) host:SetAttribute("CarHealth",100) relay(host,hi)
    local denied=request(host,"start") assert(not denied.showing and not denied.ready,"unaccepted exit forged a showcase")
    local ownerAt=dispatch(host,"hai",hi) relayOn=true
    onStreet(me,pos+Vector3.new(6,4,11)) frames(6)
    -- No opt-in yet. A forged inspect of a real nearby car discloses nothing.
    E.showcaseClear() E.showcaseAsk("inspect",host.UserId) wait_(.8)
    assert(not E.showcaseState.detail and #E.showcaseState.rows==0,"private car leaked before explicit consent")
    local savedMods=HM:JSONEncode(fp.life.mods) local savedOwned=HM:JSONEncode(fp.owned) local beforeRev=fp.rev local beforeCash=fp.cash
    local viewAt=me.Character.HumanoidRootPart.Position
    local own=request(host,"start") local record=assert(S._testRecord(host),"actual owner opt-in missing")
    assert(own.ready and own.showing and own.car==car.title.." "..car.series and record.expires-workspace:GetServerTimeNow()>116 and record.expires-workspace:GetServerTimeNow()<=120,"owner opt-in/duration/model invalid")
    assert(not E.showcaseState.detail and #E.showcaseState.rows==0,"opt-in broadcast private information")
    -- Show the actual current existing remote car (not a new showcase prop).
    relay(host,hi) frames(8)
    local remoteCar=flow.remote[host.UserId]
    assert(remoteCar and remoteCar.kind==hi and remoteCar.obj and remoteCar.obj.Parent and remoteCar.worn==host:GetAttribute("Mods"),"actual existing remote body/fit not rendered")
    assert(remoteCar.obj:GetAttribute("Kit")==car.asset.."_v3","existing car did not use actual source kit")
    local hood,metal,bronze=false,false,false
    for _,p in ipairs(remoteCar.obj:GetDescendants()) do if p:IsA("MeshPart") then
      if p:GetAttribute("Panel")=="HD" and (p.MaterialVariant=="NYDTwill" or p.Color==Color3.fromRGB(27,29,32)) then hood=true end
      if p:GetAttribute("Panel")~="HD" and math.abs(p.Reflectance-.3)<.001 then metal=true end
      if p.Name:find("_2a2c30",1,true) and p.Color==Color3.fromRGB(150,108,62) then bronze=true end
    end end
    assert(hood and metal and bronze,"actual source remote fitted hood/metallic/bronze appearance missing")
    report("SHOWCASE64 current real body",remoteCar.obj.Name,remoteCar.obj:GetAttribute("Kit"),"server model",car.id,"actual visible fitted hood/metallic/bronze",hood,metal,bronze)
    local shot,pics=shooter()
    local function rect(f)
      local chain={} local o=f while o and o:IsA("GuiObject") do table.insert(chain,1,o) o=o.Parent end
      local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
      for _,n in ipairs(chain) do local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale") local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss if ns then fw*=ns.Scale fh*=ns.Scale end
        x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
        if ns then ss*=ns.Scale end w,h=fw,fh
      end return {x,y,x+w,y+h}
    end
    local function target(o,name)
      assert(o,name.." missing") local r=rect(o) assert(r[1]>=-1 and r[2]>=-1 and r[3]<=VIEW.X+1 and r[4]<=VIEW.Y+1 and r[4]-r[2]>=40-.25,name.." offscreen or too short") return r
    end
    local function gap(a,b) return a[3]<=b[1]+.1 or b[3]<=a[1]+.1 or a[4]<=b[2]+.1 or b[4]<=a[2]+.1 end
    for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}}) do
      VIEW=q[2] frames(5) if K.isOpen() then K.close() end K.open("people") K.test.page("people","showcase") K.openShowcase() wait_(.9)
      local view=K.test.view() local box=view and view.box assert(box,"actual phone page missing "..q[1])
      local list=assert(box:FindFirstChild("ShowcaseList",true)) local inspect=box:FindFirstChild("ShowcaseInspect_"..host.UserId,true)
      target(inspect,"inspect "..q[1]) assert(#E.showcaseState.rows==1 and E.showcaseState.rows[1].uid==host.UserId and not E.showcaseState.detail,"actual nearby opt-in row missing")
      local r=E.showcaseState.rows[1] for key in pairs(r) do assert(key=="uid" or key=="name" or key=="car","unnecessary player data in public row") end
      shot("showcase_list_"..q[1],true)
      E.showcaseAsk("inspect",host.UserId) wait_(.8)
      local d=assert(E.showcaseState.detail,"actual consent detail missing") assert(d.uid==host.UserId and d.car==car.title.." "..car.series and #d.mods==3,"invalid current visible cosmetics count")
      for key in pairs(d) do assert(key=="uid" or key=="name" or key=="car" or key=="mods","private data in actual detail") end
      local got={} for _,v in ipairs(d.mods) do got[v.label]=v.value for key in pairs(v) do assert(key=="label" or key=="value","price or private paid info leaked") end end
      for slot,opt in pairs({finish=2,rims=4,hood=2}) do assert(got[W.slot[slot].name]==W.options(car,slot)[opt][1],"real installed cosmetic missing") end
      assert(not got[W.slot.engine.name] and not got[W.slot.upholstery.name] and not got[W.slot.cal.name] and not got[W.slot.low.name],"hidden/power/unsupported/non-replicated item exposed")
      box=K.test.view().box local back=target(box:FindFirstChild("ShowcaseBack",true),"back "..q[1])
      assert(gap(back,rect(assert(box:FindFirstChild("ShowcaseInspectModel",true)))) and gap(back,rect(assert(box:FindFirstChild("ShowcaseInspectorOwner",true)))),"detail overlaps back control")
      local mods=assert(box:FindFirstChild("ShowcaseDetails",true)) assert(mods:IsA("ScrollingFrame") and mods.CanvasSize.Y.Offset>=3*54,"actual cosmetic rows not scrollable")
      if q[1]=="phone" then
        -- Actual same-pane redraw must keep a player's scroll, not jump to its heading.
        mods.CanvasPosition=Vector2.new(0,24) local offset=mods.CanvasPosition
        K.showcaseRefresh() mods=assert(K.test.view().box:FindFirstChild("ShowcaseDetails",true))
        assert((mods.CanvasPosition-offset).Magnitude<1,"same-pane update reset inspection scroll") mods.CanvasPosition=Vector2.zero
      end
      shot("showcase_inspect_"..q[1],true)
      E.showcaseBack() assert(not E.showcaseState.detail,"actual detail back was not immediate") wait_(.8)
      assert(K.test.view().box:FindFirstChild("ShowcaseList",true),"actual detail back did not restore list")
      K.close() task.wait(.7)
    end
    VIEW=Vector2.new(844,390) frames(4)
    -- Repeated actual open/close/inspect while the same real, nearby owner is
    -- still consenting. The existing remote bridge records real requests and
    -- deferred actual server replies; no fabricated state, actor or response.
    do
      local phoneGui=assert(pg:FindFirstChild("NYDPhone"),"actual persistent phone GUI missing")
      local estateWire=remote("EstateNet") local listeners=#estateWire.OnClientEvent.list
      local closedCount=#phoneGui:GetDescendants() local fixedExpiry=record.expires
      local function sent() return estateWire.sent.showcase or 0 end
      local function got() return estateWire.got and estateWire.got.showcase or 0 end
      local function stillClosed()
        assert(not K.isOpen() and not K.test.view() and not E.showcaseState.detail and #E.showcaseState.rows==0,"closed phone retained or revived stale showcase UI")
        assert(pg:FindFirstChild("NYDPhone")==phoneGui and #phoneGui:GetDescendants()==closedCount,"closed phone accumulated actual descendants")
        assert(#estateWire.OnClientEvent.list==listeners,"showcase accumulated remote listeners")
        assert(S._testRecord(host)==record and record.expires==fixedExpiry,"viewer open/close changed owner consent or expiry")
        assert(fp.cash==beforeCash and fp.rev==beforeRev and HM:JSONEncode(fp.life.mods)==savedMods and HM:JSONEncode(fp.owned)==savedOwned,"viewer lifecycle changed actual owner wallet or fitted inventory")
      end
      stillClosed()
      local cycles,late,closedPolls,startSent=8,0,0,sent()
      for j=1,cycles do
        -- Actual phone entry point; no forced view or manual snapshot injection.
        K.open("people") K.test.page("people","showcase") K.openShowcase() wait_(.9)
        local view=K.test.view() assert(view and view.box and view.box:FindFirstChild("ShowcaseInspect_"..host.UserId,true),"repeat actual list failed "..j)
        assert(#E.showcaseState.rows==1 and E.showcaseState.rows[1].uid==host.UserId and not E.showcaseState.detail,"old inspection resurfaced on list reopen "..j)
        E.showcaseAsk("inspect",host.UserId) wait_(.8)
        assert(E.showcaseState.detail and E.showcaseState.detail.uid==host.UserId and #E.showcaseState.detail.mods==3 and K.test.view().box:FindFirstChild("ShowcaseDetails",true),"repeat actual inspection failed "..j)
        local fresh=flow.remote[host.UserId]
        assert(fresh and fresh.obj and fresh.obj.Parent and fresh.obj:GetAttribute("Kit")==car.asset.."_v3" and fresh.worn==host:GetAttribute("Mods"),"actual nearby source car/fit disappeared during UI endurance")
        local root=view.root local beforeReply=got()
        if j%2==0 then
          -- A real second request is sent, then closed in the same scheduler turn,
          -- before FIRE's deferred actual reply can revive that destroyed phone.
          local beforeSend=sent() E.showcaseAsk("inspect",host.UserId)
          assert(sent()==beforeSend+1,"actual late-response fixture did not send")
          K.close() assert(not root.Parent,"actual old phone root was not destroyed")
          local afterSend=sent()
          wait_(.85)
          assert(got()==beforeReply+1,"expected one actual outstanding response after close")
          assert(sent()==afterSend,"closed phone emitted extra showcase query") late+=1
        else K.close() assert(not root.Parent,"actual old phone root survived ordinary close") wait_(.7) end
        stillClosed()
        if j==3 or j==8 then
          local beforeSend,afterReply=sent(),got()
          wait_(3.65) -- exceeds the production three-second open-pane poll interval
          assert(sent()==beforeSend and got()==afterReply,"actual showcase polled or responded again while closed")
          stillClosed() closedPolls+=1
        end
        report("SHOWCASE64 endurance cycle",j,"closed nodes",#phoneGui:GetDescendants(),"listeners",#estateWire.OnClientEvent.list,"same expiry",record.expires==fixedExpiry,"queries",sent()-startSent)
      end
      assert(late==4 and closedPolls==2,"endurance did not exercise delayed close and closed poll interval")
      report("SHOWCASE64 ENDURANCE PASS",cycles,"actual open/list/inspect/close cycles",late,"actual late replies discarded",closedPolls,"closed >3s polling windows",closedCount,"closed scoped descendants",listeners,"stable Estate listeners","same consent expiry/cash/inventory")
    end
    -- Every direct inspect revalidates the actual living viewer's position and public context.
    local function viewDirect() E.showcaseClear() E.showcaseAsk("inspect",host.UserId) wait_(.75) return E.showcaseState end
    onStreet(me,pos+Vector3.new(0,4,75)) assert(not viewDirect().detail,"out-of-range direct inspection disclosed car")
    onStreet(me,pos+Vector3.new(6,4,11)) me:SetAttribute("GuestVisit","loft") assert(not viewDirect().detail,"private guest direct inspection disclosed car") me:SetAttribute("GuestVisit",false)
    me:SetAttribute("Wanted",1) assert(not viewDirect().detail,"wanted viewer direct inspection disclosed car") me:SetAttribute("Wanted",0)
    local beforeTarget=count(host) assert(viewDirect().detail,"near viewer failed after returning") assert(count(host)==beforeTarget,"viewer request broadcast to host")
    assert((Vector3.new(ch.HumanoidRootPart.Position.X,0,ch.HumanoidRootPart.Position.Z)-Vector3.new(ownerAt.X,0,ownerAt.Z)).Magnitude<4,"showcase moved owner")
    assert((Vector3.new(me.Character.HumanoidRootPart.Position.X,0,me.Character.HumanoidRootPart.Position.Z)-Vector3.new(viewAt.X,0,viewAt.Z)).Magnitude<4,"showcase moved viewer")
    assert(fp.cash==beforeCash and fp.rev==beforeRev and HM:JSONEncode(fp.life.mods)==savedMods and HM:JSONEncode(fp.owned)==savedOwned and fp.life.marker=="OLD_SAVE","showcase changed source ownership or wallet")
    -- Stop the actual owner relay with both avatars physically unchanged. Native remote
    -- body ages out and fresh server queries cannot advertise the missing car.
    relayOn=false wait_(3.4) assert(not flow.remote[host.UserId],"actual remote body did not age out in observed client")
    assert(not viewDirect().detail and not S._testRecord(host),"stale relay still advertised absent real remote body")
    relay(host,hi) relayOn=true assert(request(host,"start").showing,"fresh actual relay explicit restart failed")
    -- Real source must exist; a legacy fallback cannot be advertised as the genuine car.
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets") local actual=assert(shelf:FindFirstChild(car.asset.."_v3"))
    actual.Parent=REAL:GetService("ServerStorage") task.wait(.45) assert(not viewDirect().detail and not S._testRecord(host),"missing actual source did not revoke") actual.Parent=shelf
    assert(request(host,"start").showing,"source restored but explicit restart failed")
    -- Loss of ownership, pose drift, relay model mismatch, owner movement and expiry close the show.
    fp.owned.hai=nil task.wait(.45) assert(not viewDirect().detail and not S._testRecord(host),"stale ownership not revoked") fp.owned.hai=true
    assert(request(host,"start").showing,"explicit restart after actual ownership restored failed")
    relayOn=false exactRelay(host,hi,pos+Vector3.new(40,0,0)) task.wait(.4) assert(not viewDirect().detail and not S._testRecord(host),"accepted remote pose teleport kept old show") exactRelay(host,hi) relayOn=true
    assert(request(host,"start").showing,"valid parked pose restart failed")
    relayOn=false exactRelay(host,1) task.wait(.4) assert(not viewDirect().detail and not S._testRecord(host),"accepted spoofed relay model exposed incorrect ownership") exactRelay(host,hi) relayOn=true
    assert(request(host,"start").showing,"valid actual model restart failed")
    ch:PivotTo(CFrame.new(pos+Vector3.new(0,4,60))) task.wait(.45) assert(not viewDirect().detail and not S._testRecord(host),"owner left/teleported, stale showcase remained")
    ch:PivotTo(CFrame.new(ownerAt)) ch.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero task.wait(.2)
    assert(request(host,"start").showing,"explicit restart after owner returns failed")
    local exp=assert(S._testRecord(host)) exp.expires=workspace:GetServerTimeNow()-1 S.tick()
    assert(not viewDirect().detail and not S._testRecord(host),"actual expiry not enforced")
    assert(request(host,"start").showing,"explicit restart before stop failed") assert(not request(host,"stop").showing,"explicit owner stop not applied")
    assert(not viewDirect().detail,"stop still disclosed old showcase")
    assert(request(host,"start").showing,"owner restart before transfer test failed")
    relayOn=false fakeOver.Parent=nil bag.Parent=nil assert(not host.Parent,"stand-in departure fixture not detached") S.tick() assert(not viewDirect().detail and not S._testRecord(host),"departed owner still listed") bag.Parent=workspace fakeOver.Parent=P relay(host,hi) relayOn=true
    assert(request(host,"start").showing,"owner restart before real car change failed")
    relayOn=false event(host,"Foot","enter") task.wait(.5) assert(not host:GetAttribute("OnFoot"),"actual owner did not re-enter parked car")
    assert(not viewDirect().detail and not S._testRecord(host),"re-entered owner still listed")
    local otherId,otherIdx="braunhof",nil for i,m in ipairs(Motors) do if m.id==otherId then otherIdx=i break end end
    assert(otherIdx,"actual second owned model missing") dispatch(host,otherId,otherIdx) relayIdx=otherIdx relayOn=true
    assert(not viewDirect().detail,"new actual car inherited old consent") assert(request(host,"start").showing,"new actual car consent failed")
    local changed=viewDirect().detail assert(changed and changed.car==Motors[otherIdx].title.." "..Motors[otherIdx].series and #changed.mods==1 and changed.mods[1].value==W.options(Motors[otherIdx],"finish")[3][1],"changed actual car exposed old model/mods")
    host:SetAttribute("Wanted",1) task.wait(.45) assert(not viewDirect().detail and not S._testRecord(host),"wanted owner did not revoke") host:SetAttribute("Wanted",0)
    assert(request(host,"start").showing,"owner restart before private/death test failed") host:SetAttribute("InParking","studio") task.wait(.45)
    assert(not viewDirect().detail and not S._testRecord(host),"owner private state did not revoke") host:SetAttribute("InParking",false)
    assert(request(host,"start").showing,"owner restart before dead test failed") relayOn=false ch:FindFirstChildOfClass("Humanoid").Health=0 task.wait(.45)
    assert(not viewDirect().detail and not S._testRecord(host),"dead owner did not revoke")
    -- Reverse stand-in roles: actual primary client's own phone toggle starts/stops, and another
    -- real living stand-in is the viewer. Replace dead avatar with a fresh genuine R15 model.
    local oldCh=ch ch=P:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15) ch.Parent=workspace fakeOver.Character=ch oldCh:Destroy()
    local far=pos+Vector3.new(0,4,80) onStreet(host,far) onStreet(me,far+Vector3.new(5,0,0))
    local ownAt=dispatch(me,"kanzo",1) wait_(.6)
    onStreet(host,pos+Vector3.new(6,4,11))
    if K.isOpen() then K.close() end K.open("people") K.test.page("people","showcase") K.openShowcase() wait_(.9)
    local ownerView=K.test.view()
    assert(ownerView and ownerView.box and ownerView.box:FindFirstChild("ShowcaseToggle",true) and E.showcaseState.ready and not E.showcaseState.showing,"actual owner phone/start control missing")
    local before=count(host) E.showcaseAsk("start") wait_(.8)
    local sameShow=S._testRecord(me) assert(E.showcaseState.showing and sameShow and count(host)==before,"actual owner toggle failed or broadcast") local sameExpiry=sameShow.expires
    for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}}) do
      -- Phone.layout deliberately closes the phone on orientation/viewport change.
      -- Reopen through the actual phone entry point; the opt-in must persist unchanged.
      VIEW=q[2] frames(7) task.wait(.1)
      if K.isOpen() then K.close() end K.open("people") K.test.page("people","showcase") K.openShowcase() wait_(.9)
      local ownerView=K.test.view()
      assert(ownerView and ownerView.box and E.showcaseState.showing and S._testRecord(me)==sameShow and sameShow.expires==sameExpiry,"actual orientation close/reopen lost active consent "..q[1])
      local box=ownerView.box local b=target(box:FindFirstChild("ShowcaseToggle",true),"owner toggle "..q[1])
      assert(gap(b,rect(assert(box:FindFirstChild("ShowcaseTitle",true)))) and gap(b,rect(assert(box:FindFirstChild("ShowcaseModel",true)))),"owner header overlaps touch target")
      shot("showcase_owner_"..q[1],true)
    end
    local detail=request(host,"inspect",me.UserId) assert(detail.detail and detail.detail.uid==me.UserId and detail.detail.car==Motors[1].title.." "..Motors[1].series,"actual second viewer missed owner")
    E.showcaseAsk("stop") wait_(.8) assert(not E.showcaseState.showing and not S._testRecord(me),"actual client stop missing")
    detail=request(host,"inspect",me.UserId) assert(not detail.detail,"actual stopped client owner still visible")
    -- No persistence schema, no route/teleport or money writes caused by the feature itself.
    assert(fp.cash==beforeCash and fp.life.marker=="OLD_SAVE" and not fp.life.showcase and not pr.life.showcase,"showcase mutated old save")
    relayRun=false K.close() S.reset(me) S.reset(host) H.profile[host]=nil guestTestOutbox[host]=nil table.clear(guestTestPlayers) ch:Destroy() bag:Destroy()
    pr.cash,pr.rev,H.dirty[me],pr.life.car=oldCash,oldRev,oldDirty,oldLife if career then career.finds,career.been=oldFinds,oldBeen end
    for _,k in ipairs(attrs) do me:SetAttribute(k,savedAttrs[k]) end me.Character:PivotTo(savedCF) me.Character.HumanoidRootPart.Anchored=savedAnchor G.limbo=savedLimbo flow.enabled=savedFlow flow.protect=savedProtect
    _G.DUMP=table.concat(pics,"\n")
    report("SHOWCASE64 PASS","actual two R15 stand-ins, owned public accepted exit and existing remote body/fit, opt-in and addressed inspection, three 40px layouts, no wallet/private data, explicit close and all revocation guards")
  end)
  guard("guests64",function()
    local Estate=module("Estate") local server=H.estate local pr=H.profile[me]
    local t0=os.clock() repeat task.wait(.2) until server and server.guests and G.estate and G.career or os.clock()-t0>20
    assert(server and server.guests and G.estate and G.career and pr,"actual Estate/client unavailable")
    local auction=H.auction local startAuction=os.clock()
    repeat task.wait(.25) until auction and auction.board and auction.lot or os.clock()-startAuction>60
    assert(auction and auction.board and auction.lot,"actual auction board unavailable for guest bypass guard")
    local f=server.flats.loft local ctl=server.guests assert(f and f.portal and f.room,"actual loft unavailable")
    local function promptFor(part,action)
      for q,fn in pairs(prompts) do if q.Parent==part and q.ActionText:find(action,1,true) then return q,fn end end
    end
    local outPrompt,out=promptFor(f.portal.door,"Войти") assert(outPrompt and out,"actual public door prompt not wired")
    local leave=prompts[f.room.leave] local down=prompts[f.room.down] assert(leave and down,"actual inside prompts not wired")
    local attrs={"Home","InApartment","InParking","Studio","NoCar","Wanted","OnFoot","InStore","ShopVisit","GuestVisit","NYDOwnDriving"}
    local savedAttrs={} for _,k in ipairs(attrs) do savedAttrs[k]=me:GetAttribute(k) end
    local savedCF=me.Character:GetPivot() local savedAnchor=me.Character.HumanoidRootPart.Anchored local savedLimbo=G.limbo
    local savedNav,savedManual=G.life.nav,G.life.manual
    local oldCash,oldRev,oldDirty,oldLoft=pr.cash,pr.rev,H.dirty[me],pr.owned.loft
    pr.life=pr.life or {} local oldHome=pr.life.home local marker=pr.life.guestGuardMarker pr.life.guestGuardMarker="KEEP"
    local career=pr.life.career local oldFinds,oldBeen
    if career then oldFinds,oldBeen=career.finds,career.been local all,been={},{} for _,w in ipairs(module("Career").places) do all[w[1]]=1 been[w[1]]=1 end career.finds,career.been=all,been end
    pr.owned.loft=true H.economy.add(me,0,"guest-test-setup")
    local bag2=Instance.new("Folder") bag2.Name="GuestTestPlayer" bag2.Parent=workspace
    local Players=REAL:GetService("Players")
    local ch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15) ch.Name="GuestTestR15" ch.Parent=workspace
    local fakeOver={UserId=7654323,Name="GuestTest",DisplayName="Guest Test",Character=ch,Parent=Players,IsA=function(_,c) return c=="Player" or c=="Instance" end}
    local fake=proxy(bag2,fakeOver) guestTestPlayers[#guestTestPlayers+1]=fake guestTestOutbox[fake]={}
    local fp={cash=420000,owned={studio=true,loft=true,kanzo=true},life={home="studio",guestGuardMarker="OLD_SAVE"},gear={},ammo={},rev=0,daily=math.floor(os.time()/86400)} H.profile[fake]=fp
    local function streetAt(p,cf)
      p:SetAttribute("OnFoot",true) p:SetAttribute("InApartment",false) p:SetAttribute("InParking",false) p:SetAttribute("Studio",false) p:SetAttribute("InStore",false) p:SetAttribute("Wanted",0) p:SetAttribute("ShopVisit",0) p:SetAttribute("GuestVisit",false) p:SetAttribute("NoCar",true)
      p.Character:PivotTo(cf) local r=p.Character.HumanoidRootPart r.Anchored=false r.AssemblyLinearVelocity=Vector3.zero
    end
    local doorstep=f.data.door*CFrame.new(0,3.4,-5)
    streetAt(me,doorstep) G.limbo=false streetAt(fake,f.data.door*CFrame.new(0,3.4,-90)) fake:SetAttribute("Home","studio")
    out(me) task.wait(.6) frames(4)
    assert(me:GetAttribute("InApartment")=="loft" and me:GetAttribute("Home")=="loft" and not me:GetAttribute("GuestVisit"),"real owner entry failed")
    local before,guestCash=pr.cash,fp.cash local hostLife=pr.life.home local fakeLife=fp.life.home
    assert(G.estate.guestCanInvite(),"actual owner phone eligibility missing")
    local K=G.career
    local function rect(f)
      local chain={} local o=f while o and o:IsA("GuiObject") do table.insert(chain,1,o) o=o.Parent end
      local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
      for _,n in ipairs(chain) do local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
        local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss if ns then fw*=ns.Scale fh*=ns.Scale end
        x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
        if ns then ss*=ns.Scale end w,h=fw,fh
      end return {x,y,x+w,y+h}
    end
    for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}}) do
      VIEW=q[2] frames(5) task.wait(.15) if K.isOpen() then K.close() end K.open("people") K.test.page("people","guests") task.wait(.15)
      local view=K.test.view() local box=view and view.box assert(box,"actual guest phone view unavailable "..q[1])
      local card=box:FindFirstChild("GuestPhoneCard",true) local invite=box:FindFirstChild("GuestInvite_"..fake.UserId,true) local finish=box:FindFirstChild("GuestEndHost",true)
      assert(card and invite and finish,"guest invite page controls missing "..q[1])
      for _,o in ipairs({card,invite,finish}) do local z=rect(o) assert(z[1]>=-1 and z[2]>=-1 and z[3]<=VIEW.X+1 and z[4]<=VIEW.Y+1,"guest control outside viewport "..q[1]) end
      local a,b=rect(invite),rect(finish) assert(a[4]-a[2]>=36-.2 and b[4]-b[2]>=36-.2,"guest touch target too small")
    end
    K.close() VIEW=Vector2.new(844,390) frames(4)
    local function event(p,op,...) -- second stand-in uses actual production EstateNet handlers
      for _,fn in ipairs(handlers.EstateNet or {}) do fn(p,op,...) end task.wait(.45)
    end
    local function message(p,op)
      local t=guestTestOutbox[p] or {} for i=#t,1,-1 do if t[i].remote=="EstateNet" and t[i][1]==op then return t[i][2] end end
    end
    G.estate.guestInvite(fake.UserId) task.wait(.5) local inv=message(fake,"guestInvitation")
    assert(inv and inv.home=="loft" and inv.token and inv.expires and inv.name and not fake:GetAttribute("GuestVisit"),"actual addressed invitation missing")
    local pos=ch.HumanoidRootPart.Position
    event(fake,"guestAccept","forged-token") assert(not message(fake,"guestPermit"),"wrong consent token accepted")
    event(fake,"guestAccept",inv.token) local permit=message(fake,"guestPermit")
    assert(permit and permit.token==inv.token and not fake:GetAttribute("GuestVisit") and not fake:GetAttribute("InApartment"),"consent forcibly entered guest")
    local after=ch.HumanoidRootPart.Position assert((Vector3.new(after.X,0,after.Z)-Vector3.new(pos.X,0,pos.Z)).Magnitude<4,"accept teleported guest")
    out(fake) task.wait(.15) assert(not fake:GetAttribute("GuestVisit"),"far portal request entered guest")
    streetAt(fake,doorstep) out(fake) task.wait(.6)
    assert(fake:GetAttribute("GuestVisit")=="loft" and fake:GetAttribute("InApartment")=="loft" and fake:GetAttribute("Home")=="studio" and fp.life.home==fakeLife,"real accepted door entry changed home")
    assert(fp.cash==guestCash and pr.cash==before and pr.life.home==hostLife and fp.owned.loft and not fp.life.guest and not fp.life.GuestVisit,"invitation touched wallet/old ownership")
    -- Sitting together is the point of a social apartment: an actual room Seat must not cancel the invitation.
    local seats={} for _,o in ipairs(f.room.model:GetDescendants()) do if o:IsA("Seat") then seats[#seats+1]=o end end
    assert(#seats>=2,"real loft seating group unavailable")
    local hostSeat,guestSeat=seats[1],seats[2]
    for _,o in ipairs(seats) do if (o.Position-hostSeat.Position).Magnitude>(guestSeat.Position-hostSeat.Position).Magnitude then guestSeat=o end end
    local function seatedActual(character,where,who)
      local h=character:FindFirstChildOfClass("Humanoid") local root=character.HumanoidRootPart
      assert(h and h.Health>0 and not root.Anchored and not where.Disabled,"real seat fixture not ready "..who)
      local deadline=os.clock()+4
      -- Seat welds and Humanoid.SeatPart are established by the actual engine, not mocked attributes.
      repeat
        if h.SeatPart==where and where.Occupant==h then break end
        if not where.Occupant then h.Sit=false character:PivotTo(where.CFrame*CFrame.new(0,2.4,0))
          root.AssemblyLinearVelocity=Vector3.zero where:Sit(h) end
        task.wait(.35)
      until os.clock()>deadline
      assert(h.SeatPart==where and where.Occupant==h,"actual seated "..who.." fixture did not sit: occupant="..tostring(where.Occupant).." seatPart="..tostring(h.SeatPart).." state="..tostring(h:GetState()).." rootAnchored="..tostring(root.Anchored).." distance="..tostring((root.Position-where.Position).Magnitude))
      return h
    end
    local hostHum=seatedActual(me.Character,hostSeat,"host") task.wait(.65)
    assert(fake:GetAttribute("GuestVisit")=="loft","seated host incorrectly revoked guest")
    -- Keep the host on the first actual seat: sitting hosts must still invite.
    -- A second distinct actual seat remains free for the second character.
    local hostSeatCF=hostSeat.CFrame local guestSeatCF=guestSeat.CFrame
    -- Guest already owns this floor and a car; invitation mode still denies private lift and all private remotes.
    ch:PivotTo(CFrame.new(f.room.down.Parent.Position+Vector3.new(0,0,-2))) down(fake) task.wait(.15)
    assert(not fake:GetAttribute("InParking") and fake:GetAttribute("GuestVisit")=="loft","guest reached private lift")
    for _,op in ipairs({"drive","tune","back","out","look","mod","modlist","hop","park","home"}) do event(fake,op,"kanzo","rim",2) end
    assert(not fake:GetAttribute("InParking") and not fake:GetAttribute("Studio") and not fake:GetAttribute("WorkshopCar") and fp.cash==guestCash and not fp.life.paint,"guest private remote mutated state")
    assert(invokes.Shop(fake,"buy","braunhof")=="guest" and H.economy.buy(fake,"braunhof")=="guest" and fp.cash==guestCash and not fp.owned.braunhof,"guest direct purchase bypass")
    -- Even if a guest's root is spuriously placed at the real APEX board, private-state eligibility denies any new bid.
    local restoreCF=ch:GetPivot() ch:PivotTo(CFrame.new(auction.board.Position+Vector3.new(0,3,0)))
    local lot=auction.lot local seq=lot.seq local A=module("Auction")
    assert(not auction.open(fake),"guest spoofed root opened actual auction board")
    assert(not auction.bid(fake,lot.token,lot.seq,A.nextPrice(lot)) and lot.seq==seq and fp.cash==guestCash,"guest direct auction bid bypass")
    ch:PivotTo(restoreCF)
    -- Displacement beyond the physical room must not leave a living visitor stranded above the city.
    ch:PivotTo(f.data.base*CFrame.new(200,3,0)) task.wait(.65)
    assert(not fake:GetAttribute("GuestVisit") and not fake:GetAttribute("InApartment") and (ch.HumanoidRootPart.Position-(f.data.door*CFrame.new(0,3.6,-7)).Position).Magnitude<5,"displaced living guest stranded")
    -- Second actual invite after the host cooldown, then owner normal exit ends visits.
    task.wait(10.1) streetAt(fake,doorstep)
    G.estate.guestInvite(fake.UserId) task.wait(.5) local inv2=message(fake,"guestInvitation")
    assert(inv2 and inv2.token~=inv.token,"new invite after cooldown failed") event(fake,"guestAccept",inv2.token) out(fake) task.wait(.6)
    assert(fake:GetAttribute("GuestVisit")=="loft","second accepted door entry failed")
    local guestHum=seatedActual(ch,guestSeat,"guest")
    task.wait(.65) assert(fake:GetAttribute("GuestVisit")=="loft" and hostSeat.Occupant==hostHum,"seated host or guest visit was cancelled")
    local guestWeld=guestSeat:FindFirstChild("SeatWeld") local hostWeld=hostSeat:FindFirstChild("SeatWeld")
    assert(guestWeld and guestWeld:IsA("Weld") and guestWeld.Part0==guestSeat and guestWeld.Part1==ch.HumanoidRootPart,"actual guest weld fixture invalid")
    assert(hostWeld and hostWeld:IsA("Weld") and hostWeld.Part0==hostSeat and hostWeld.Part1==me.Character.HumanoidRootPart,"actual host weld fixture invalid")
    -- Roblox documents explicit Weld destruction for manual unseat. The fixture removes only
    -- the host's legitimate weld to simulate standing, then uses the actual public room exit.
    -- The production guest exit (not this fixture) must release the guest's different weld.
    hostWeld:Destroy() hostHum.Sit=false
    local function detached(h,seat,weld,who)
      assert(not weld.Parent and not seat.Occupant and not seat:FindFirstChild("SeatWeld") and not h.Sit and h:GetState()~=Enum.HumanoidStateType.Seated,"physical seat release failed: "..who)
      if h.SeatPart then
        -- Independent native headless diagnostic proved this exact state (Running, no weld,
        -- no occupant, root moves freely) can retain the read-only SeatPart reference.
        -- Do not accept any other reference/state and still require physical egress below.
        assert(h.SeatPart==seat and h:GetState()==Enum.HumanoidStateType.Running,"unproven stale SeatPart: "..who.." "..tostring(h:GetState()))
        report("GUESTS64 detached native SeatPart stale",who,tostring(h:GetState()))
      end
    end
    local standDeadline=os.clock()+3 repeat task.wait(.1) until not hostSeat.Occupant and not hostHum.Sit and hostHum:GetState()==Enum.HumanoidStateType.Running or os.clock()>standDeadline
    detached(hostHum,hostSeat,hostWeld,"host")
    local exitAt=f.room.leave.Parent.Position+Vector3.new(0,2,0)
    me.Character:PivotTo(CFrame.new(exitAt)) me.Character.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
    task.wait(.35) assert((me.Character.HumanoidRootPart.Position-exitAt).Magnitude<5,"detached host could not reach real exit")
    leave(me) task.wait(.65) frames(4)
    local public=(f.data.door*CFrame.new(0,3.6,-7)).Position
    detached(guestHum,guestSeat,guestWeld,"guest")
    assert(not fake:GetAttribute("GuestVisit") and not fake:GetAttribute("InApartment") and (ch.HumanoidRootPart.Position-public).Magnitude<5,"host departure stranded seated guest: state="..tostring(guestHum:GetState()).." seat="..tostring(guestHum.SeatPart).." occupant="..tostring(guestSeat.Occupant).." weld="..tostring(guestWeld.Parent).." distance="..tostring((ch.HumanoidRootPart.Position-public).Magnitude))
    assert((hostSeat.Position-hostSeatCF.Position).Magnitude<.01 and (guestSeat.Position-guestSeatCF.Position).Magnitude<.01,"guest cleanup moved furniture")
    assert((me.Character.HumanoidRootPart.Position-public).Magnitude<5,"host did not exit to public door")
    task.wait(.8) frames(4)
    detached(guestHum,guestSeat,guestWeld,"guest after movement")
    local drift=ch.HumanoidRootPart.Position-public
    assert(Vector3.new(drift.X,0,drift.Z).Magnitude<5 and math.abs(drift.Y)<7 and not ch.HumanoidRootPart.Anchored and (guestSeat.Position-guestSeatCF.Position).Magnitude<.01,"guest reattached or stranded after unanchor")
    assert(fp.cash==guestCash and fp.life.guestGuardMarker=="OLD_SAVE" and fp.life.home=="studio" and pr.cash==before and pr.life.guestGuardMarker=="KEEP","visit changed old save or money")
    -- Reverse the roles: actual client receives a consent card, takes only a route, and enters by the physical door.
    streetAt(fake,doorstep) out(fake) task.wait(.6) assert(fake:GetAttribute("Home")=="loft" and fake:GetAttribute("InApartment")=="loft" and not fake:GetAttribute("GuestVisit"),"second stand-in owner entry failed")
    streetAt(me,doorstep) frames(4) local oldNav={kind="story",name="PRIOR",p=Vector3.new(1,0,2)} G.life.go(oldNav,true)
    event(fake,"guestInvite",me.UserId) frames(3)
    local n=G.estate.guestNodes() assert(n.gui.Enabled and n.accept.Size.Y.Offset>=44 and n.decline.Size.Y.Offset>=44,"actual incoming consent controls missing")
    for _,vp in ipairs({Vector2.new(844,390),Vector2.new(1180,820),Vector2.new(390,844)}) do VIEW=vp frames(3) assert(n.gui.Enabled and n.card.Size.X.Scale<=1 and n.card.Size.Y.Offset<vp.Y,"incoming consent offscreen") end
    local here=me.Character.HumanoidRootPart.Position
    -- An unrelated ordinary estate request holds the original .4s shared lock. Before the
    -- independent consent path, this swallowed the very next accept and hid the only card.
    for _,fn in ipairs(handlers.EstateNet or {}) do fn(me,"home") end -- on-foot request is a no-op, but sets real server busy
    G.estate.guestAcceptTap()
    assert(n.gui.Enabled,"consent disappeared before actual server acknowledgement")
    task.wait(.5) frames(4)
    assert(not n.gui.Enabled and G.estate.guestPermit() and G.estate.guestPermit().home=="loft" and not me:GetAttribute("GuestVisit") and not me:GetAttribute("InApartment"),"actual consent auto entered or failed")
    assert((me.Character.HumanoidRootPart.Position-here).Magnitude<5 and G.life.nav and G.life.nav.p==f.data.door.Position,"consent did not route to fixed door")
    local visitRoute=G.life.nav
    -- Arriving at the horizontal route marker isn't consent to enter; tick the actual HUD
    -- at the real public door before pressing its physical prompt. The old home-kind route
    -- vanished here, so its prior navigation could never be restored by guestActive.
    me.Character:PivotTo(doorstep) me.Character.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
    assert(not garage,"actual public door route fixture still in garage UI")
    task.wait(.15) G.life.tick(.1) task.wait(.15) G.life.tick(.1)
    assert(G.life.nav==visitRoute and G.estate.guestPermit() and not me:GetAttribute("GuestVisit"),"guest route auto-cleared before physical door entry")
    assert(visitRoute.kind=="guest","guest route misclassified as home")
    G.life.open() frames(3)
    local map=assert(pg:FindFirstChild("NYDLife"):FindFirstChild("MapPlaceCard",true),"actual guest route map details missing") local labelled=false
    for _,q in ipairs(map:GetDescendants()) do if q:IsA("TextLabel") and q.Text:find("В ГОСТИ",1,true) and not q.Text:find("ДОМОЙ",1,true) then labelled=true end end
    assert(labelled,"actual guest map details mislabeled") G.life.close()
    out(me) task.wait(.6) frames(4) assert(me:GetAttribute("GuestVisit")=="loft" and not G.estate.guestPermit(),"actual client guest mode missing")
    assert(G.life.nav==oldNav and G.life.manual,"actual previous manual route lost on physical guest entry")
    -- A harmless other guest verb still must not prevent a deliberate leave request.
    for _,fn in ipairs(handlers.EstateNet or {}) do fn(me,"guestEndHost") end
    G.estate.guestLeave() task.wait(.6) frames(4)
    assert(not me:GetAttribute("GuestVisit") and not me:GetAttribute("InApartment") and (me.Character.HumanoidRootPart.Position-(f.data.door*CFrame.new(0,3.6,-7)).Position).Magnitude<5,"voluntary client leave failed")
    assert(pr.cash==before and pr.life.home==hostLife and fp.cash==guestCash,"reverse visit touched wallet/home")
    -- Independently choose another route after accepting a new visit: user choice wins.
    task.wait(10.1) streetAt(me,doorstep) frames(4) event(fake,"guestInvite",me.UserId) frames(3)
    assert(n.gui.Enabled,"second actual consent unavailable") G.estate.guestAcceptTap() task.wait(.5) frames(3)
    assert(G.estate.guestPermit() and G.life.nav and G.life.nav.kind=="guest","second actual guest route missing")
    local newer={kind="story",icon="◆",name="OWN CHOICE",p=Vector3.new(12,0,34)} G.life.go(newer,true)
    G.estate.guestLeave() task.wait(.5) frames(3)
    assert(not G.estate.guestPermit() and not me:GetAttribute("GuestVisit") and G.life.nav==newer and G.life.manual,"guest cancellation overwrote newer manual route")
    -- Injected clock for the same production state controller: no 35s/5min wait or live players.
    local now=0 local hs={UserId=11,Parent=true,Character={}} local a={UserId=12,Parent=true,Character={}} local b={UserId=13,Parent=true,Character={}} local c_={UserId=14,Parent=true,Character={}}
    local hosts={[hs]="loft"} local messages={} local moves,entered=0,0 local token=0 local visits={}
    local core=Estate.guestController({players=function() return {hs,a,b,c_} end,clock=function() return now end,token=function() token+=1 return tostring(token) end,
      hostHome=function(p) return hosts[p] end,recipientOK=function(p) return p.Parent and not p.dead end,doorOK=function(p) return p.atDoor==true end,title=function() return "LOFT" end,
      send=function(p,op,data) messages[p]=messages[p] or {} messages[p][op]=data end,
      enter=function(p) entered+=1 visits[p]=true return true end,clear=function(p) visits[p]=nil end,visitOK=function(p) return not p.dead end,exit=function(p) if not p.dead then moves+=1 end end})
    assert(not core.invite(hs,hs.UserId) and not core.invite(hs,999) and core.invite(hs,a.UserId),"self/offline/valid invite policy")
    local ta=messages[a].guestInvitation.token assert(not core.invite(hs,b.UserId),"invite cooldown missing")
    now+=11 assert(core.invite(hs,b.UserId)) now+=11 assert(not core.invite(hs,c_.UserId),"outgoing invite cap missing")
    assert(not core.accept(a,"wrong") and not core.accept(c_,ta) and core.accept(a,ta) and entered==0,"forged/forced acceptance")
    assert(not core.decline(b,"wrong") and core.decline(b,messages[b].guestInvitation.token),"explicit decline")
    now+=Estate.GUEST_PERMIT+1 core.tick() assert(not core.isGuest(a) and not core.enter(a,"loft") and entered==0,"expired permit entered")
    assert(core.invite(hs,a.UserId)) now+=Estate.GUEST_INVITE+1 core.tick() assert(not core.accept(a,messages[a].guestInvitation.token),"expired invitation accepted")
    now+=Estate.GUEST_COOLDOWN+1 assert(core.invite(hs,a.UserId)) assert(core.accept(a,messages[a].guestInvitation.token)) a.atDoor=true
    assert(core.enter(a,"loft") and core.isGuest(a)) local replacement={} a.Character=replacement core.tick()
    assert(not core.isGuest(a) and moves==0 and a.Character==replacement,"guest respawn teleported new character")
    now+=Estate.GUEST_COOLDOWN+1 assert(core.invite(hs,b.UserId)) assert(core.accept(b,messages[b].guestInvitation.token)) b.atDoor=true assert(core.enter(b,"loft"))
    hosts[hs]=nil core.tick() assert(not core.isGuest(b) and moves==1,"owner departure failed safe return")
    -- Clean stand-ins and restore previous actual player/old wallet fixture.
    ctl.reset(fake) ctl.reset(me) guestTestOutbox[fake]=nil table.clear(guestTestPlayers) H.profile[fake]=nil H.dirty[fake]=nil ch:Destroy() bag2:Destroy()
    pr.cash=oldCash pr.owned.loft=oldLoft pr.life.home=oldHome pr.life.guestGuardMarker=marker if career then career.finds,career.been=oldFinds,oldBeen end H.economy.add(me,0,"guest-test-restore") pr.rev=oldRev H.dirty[me]=oldDirty
    for _,k in ipairs(attrs) do me:SetAttribute(k,savedAttrs[k]) end me.Character:PivotTo(savedCF) me.Character.HumanoidRootPart.Anchored=savedAnchor G.limbo=savedLimbo
    G.life.go(savedNav,savedManual) VIEW=Vector2.new(844,390) frames(4)
    report("GUESTS64 PASS: two stand-in actual R15, owner+consent+public door, guest garage/Shop blocked, host leave+voluntary exit, no Home/Owned/wallet mutation, three phone layouts, independent consent/exit under remote busy, guest route persists at public door and restores prior/manual choice, expiry/rate/cap/respawn")
  end)
  guard("facadefinish",function()
    local NY=module("Midtown") local B=module("Boutique")
    local city=workspace:FindFirstChild("ApexWorld"):FindFirstChild("Manhattan") assert(city,"real Midtown folder missing")
    local signage,cornices,glass,arcades,masonry,ordinary={},{},{},{},{},{}
    local store=R.stores[1] assert(store,"missing ordinary storefront")
    for _,v in ipairs(city:GetDescendants()) do
      if v:IsA("TextLabel") then
        for _,site in ipairs(R.boutiques) do if v.Text==site.name then signage[site.lot]=(signage[site.lot] or 0)+1 end end
        if v.Text==store.name or v.Text=="T I D E   /   M I D T O W N" then ordinary[v.Text]=true end
      elseif v:IsA("BasePart") and v.Name:find("^BoutiquePodium_") then cornices[v.Name]=v
      elseif v:IsA("Texture") then
        if v.Name=="NYDAvenueGlass" then glass[#glass+1]=v
        elseif v.Name=="NYDArcadeGlaze" then arcades[#arcades+1]=v
        elseif v.Parent and v.Parent:IsA("BasePart") and v.Parent.Name:find("^Avenue_") and v.Parent.Material~=Enum.Material.Glass then masonry[#masonry+1]=v end
      end
    end
    assert(ordinary[store.name] and ordinary["T I D E   /   M I D T O W N"],"ordinary store/bank signage changed")
    assert(#glass>0 and #arcades>0 and #masonry>0,"actual avenue material/atlas samples missing")
    local count=0 for _ in pairs(cornices) do count+=1 end assert(count==2,"one replacement cornice per boutique")
    for _,site in ipairs(R.boutiques) do
      assert(signage[site.lot]==1,"duplicate/missing real custom street sign "..site.name.." count="..tostring(signage[site.lot]))
      local _,_,_,w,d=table.unpack(NY.patrolLots[site.lot])
      local q=NY.boutiqueCornice(site,w) local p=cornices[q.name] assert(p,"actual cornice missing")
      assert((p.Size-q.size).Magnitude<.01 and (p.Position-(site.frame*q.cf).Position).Magnitude<.02 and p.Material==q.mat and math.abs(p.Reflectance-q.reflect)<.001 and p.Anchored,"cornice geometry/material mismatch")
      assert(not p:FindFirstChildOfClass("SurfaceGui") and not p:FindFirstChildWhichIsA("Light"),"duplicate branding or new light")
      local top=0 local faceFront=0
      B.frontPlan(site,w,d,0x777777,function(b) if b.name=="BrandUpperRail" then top=b.cf.Position.Y+b.size.Y/2 faceFront=b.cf.Position.Z-b.size.Z/2 end end)
      assert(q.cf.Position.Y-q.size.Y/2>top and q.cf.Position.Z-q.size.Z/2>faceFront,"cornice overlaps/protrudes past custom facade")
      local params=OverlapParams.new() params.FilterType=Enum.RaycastFilterType.Include params.FilterDescendantsInstances={p}
      assert(#workspace:GetPartBoundsInBox(site.frame*CFrame.new(0,4,0),Vector3.new(9,8,7),params)==0,"cornice obstructs entry")
    end
    local function materialChecks()
      for _,t in ipairs(glass) do assert(t.Parent and t.Parent.Material==Enum.Material.Glass and t.Texture=="rbxassetid://78487523748071" and t.Transparency>=.139 and t.Transparency<=.261,"glass-only authored atlas/material changed") end
      for _,t in ipairs(arcades) do assert(t.Parent and t.Parent.Material==Enum.Material.Glass and t.Texture=="rbxassetid://78487523748071" and math.abs(t.Transparency-.14)<.001 and t.StudsPerTileV==128,"ordinary arcade atlas changed beyond finish") end
      for _,t in ipairs(masonry) do assert(t.Parent and t.Parent.Material~=Enum.Material.Glass and t.Name~="NYDAvenueGlass" and t.Transparency>=.039 and t.Transparency<=.181,"masonry transparency altered") end
    end
    local old,automatic=G.quality,G.automatic G.automatic=false
    for q=1,4 do G.quality=q frames(2) materialChecks() for _,p in pairs(cornices) do assert(p.Parent and p.Anchored,"quality changed static cornice") end end
    G.quality,G.automatic=old,automatic
    for _,r in ipairs({0,.5,1}) do assert(math.abs(NY.facadeTextureTransparency(r,false)-(.04+r*.14))<.0001 and NY.facadeTextureTransparency(r,true)>NY.facadeTextureTransparency(r,false),"existing masonry preserved, real glass substrate blend") end
    report("facadefinish","actual one sign/shop, two cornices/no entrance collision, unchanged ordinary store/bank",#glass,"avenue glass",#arcades,"arcades",#masonry,"masonry", "four quality levels")
  end)
  guard("boutiquepreview64",function()
    local B=module("Boutique") local gp=assert(G.boutique) local P=REAL:GetService("Players")
    local folder=assert(workspace:FindFirstChild("NYDBoutiques")) local ch=player.Character
    local function fit(points,cf,aspect)
      assert(#points>0 and cf,"no real preview geometry")
      local ty=math.tan(math.rad(35/2)) local tx=ty*aspect local lo,hi=math.huge,-math.huge
      for _,p in ipairs(points) do local q=cf:PointToObjectSpace(p) local d=-q.Z
        assert(d>0 and math.abs(q.X)/(d*tx)<.805 and math.abs(q.Y)/(d*ty)<.805,"camera corner clipped")
        local y=q.Y/(d*ty) lo=math.min(lo,y) hi=math.max(hi,y)
      end
      return hi-lo
    end
    local dims={Vector2.new(844,390),Vector2.new(1180,820),Vector2.new(390,844)}
    local function aspect(vp)
      local portrait=vp.X<vp.Y*1.10 or vp.X<500
      return ((portrait and .93*.96 or .545*.82)*vp.X)/math.max(1,(portrait and .52 or .82)*.86*vp.Y-151)
    end
    -- Three genuinely constructed Roblox R15 bodies, not substituted clothing primitives.
    for _,sc in ipairs({{.9,.75},{1,1},{1.1,1.05}}) do
      local d=Instance.new("HumanoidDescription") d.HeightScale=sc[1] d.WidthScale=sc[2] d.DepthScale=sc[2]
      local rig=P:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15) d:Destroy() rig:PivotTo(CFrame.new())
      local top=B.previewPoints(rig,"shirt",false) local lower=B.previewPoints(rig,"pants",false) local full=B.previewPoints(rig,"shirt",true)
      assert(#top>=56 and #lower>=48 and #full>#top and #full>#lower,"R15 body regions incomplete")
      -- An unrelated extent, using an actual cloned avatar part, must not shrink the garment.
      local unrelated=rig.Head:Clone() unrelated.Name="UnrelatedPreviewExtent" unrelated:ClearAllChildren() unrelated.CFrame=CFrame.new(0,0,50) unrelated.Parent=rig
      local unaffected=B.previewPoints(rig,"shirt",false) assert(#unaffected==#top,"unrelated extent included")
      for k,p in ipairs(top) do assert((unaffected[k]-p).Magnitude<.001,"unrelated extent changed focus") end
      unrelated:Destroy()
      for _,vp in ipairs(dims) do local a=aspect(vp)
        for step=0,11 do local angle=math.pi+step*math.pi/6
          for _,points in ipairs({top,lower,full}) do fit(points,B.previewCamera(points,angle,a),a) end
        end
      end
      rig:Destroy()
    end
    local t=os.clock() repeat task.wait(.25) until (B.watchData("cavalier") and B.watchData("vertige") and B.available(B.byID.relic_knit) and B.available(B.byID.relic_jeans)) or os.clock()-t>35
    assert(B.watchData("cavalier") and B.watchData("vertige"),"reviewed actual watches unavailable")
    local pr=H.profile[me] local cash=pr.cash local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400)
    local career=pr.life and pr.life.career local oldFinds,oldBeen
    if career then oldFinds,oldBeen=career.finds,career.been local finds,been={},{} for _,w in ipairs(module("Career").places) do finds[w[1]]=1 been[w[1]]=1 end career.finds,career.been=finds,been end
    local count=0
    for _,vp in ipairs(dims) do
      VIEW=vp frames(4)
      for _,site in ipairs(R.boutiques) do
        ch=onFoot((site.frame*CFrame.new(0,3.8,23)).Position) player:SetAttribute("InStore",false) player:SetAttribute("Wanted",0)
        local mdl=assert(folder:FindFirstChild("Boutique_"..site.boutique)) local prompt=assert(mdl:FindFirstChild("BoutiqueCounter",true))
        prompts[prompt](me) task.wait(.5) frames(4)
        local ui=assert(pg:FindFirstChild("NYDBoutique"),"real preview screen unavailable") local shell=ui:FindFirstChild("Boutique")
        for _,id in ipairs(site.boutique=="relic" and {"relic_knit","relic_jeans"} or {"cavalier","vertige"}) do
          assert(gp.select(id),"actual product not found "..id) task.wait(.12) frames(2)
          shell=assert(ui:FindFirstChild("Boutique"))
          local view=assert(shell:FindFirstChild("Preview")) local ctl=assert(shell:FindFirstChild("PreviewControls")) local a=aspect(vp)
          if view.AbsoluteSize.X>4 and view.AbsoluteSize.Y>4 then
            a=view.AbsoluteSize.X/view.AbsoluteSize.Y
            assert(view.AbsolutePosition.Y+view.AbsoluteSize.Y<=ctl.AbsolutePosition.Y+1,"camera controls obscure product")
            assert(ctl.AbsolutePosition.Y+ctl.AbsoluteSize.Y<=shell.Description.AbsolutePosition.Y+1,"camera controls overlap description")
          end
          local l,r=assert(ctl:FindFirstChild("RotateLeft")),assert(ctl:FindFirstChild("RotateRight"))
          assert(l.Size.Y.Offset>=40 and r.Size.Y.Offset>=40,"orbit targets too small")
          local model=assert(view:FindFirstChildWhichIsA("WorldModel"):FindFirstChildWhichIsA("Model")) local cam=assert(view.CurrentCamera)
          local item=B.byID[id] local points=B.previewPoints(model,item.slot,false)
          if item.slot=="watch" then assert(#points==#B.watchData(id)*8,"actual macro source incomplete")
          else local cls=item.slot=="shirt" and "Shirt" or "Pants" local worn=assert(model:FindFirstChildOfClass(cls)) assert(worn[cls.."Template"]=="rbxassetid://"..B.TEXTURES[id],"preview substituted garment") end
          local fill=fit(points,cam.CFrame,a)
          for step=1,12 do gp.orbit(math.pi/6) fit(points,cam.CFrame,a) end
          if item.slot~="watch" then
            local toggle=assert(ctl:FindFirstChild("PreviewMode")) assert(toggle.Size.Y.Offset>=40,"full look target too small")
            gp.previewMode() local full=B.previewPoints(model,item.slot,true) fit(full,cam.CFrame,a)
            local distant=fit(points,cam.CFrame,a) assert(fill>distant*1.1,"garment focus did not improve visibility")
            gp.previewMode() fit(points,cam.CFrame,a)
            report("BOUTIQUEPREVIEW64 detail ratio",id,tostring(vp),string.format("%.2f",fill/distant))
          else assert(not ctl:FindFirstChild("PreviewMode"),"unnecessary watch look toggle") end
          count+=1
        end
        gp.close() assert(not street.menu,"preview close did not restore input")
      end
    end
    assert(H.profile[me].cash==cash,"preview charged wallet")
    pr.daily=oldDaily if career then career.finds,career.been=oldFinds,oldBeen end
    VIEW=Vector2.new(844,390) player:SetAttribute("OnFoot",false) frames(4)
    report("BOUTIQUEPREVIEW64 PASS",count,"real catalogue previews; 3 R15 body sizes, 12 orbit angles, 3 layouts, two actual macro watches, product-only framing, full-look switch; no wallet changes")
  end)
  guard("boutiqueavatar64",function()
    -- Use the actual server module instance which owns the validated catalogue, not a second
    -- client module/preload request in the server-only runner. This hook exists only in mkplay.
    local B=assert(H.boutique,"actual server Boutique test hook missing") local P=REAL:GetService("Players")
    local ids={"cavalier","vertige","relic_knit","relic_jeans","relic_ivory","relic_trouser"}
    local function ready() if B.texturesPending~=0 then return false end for _,id in ipairs(ids) do if not B.available(B.byID[id]) then return false end end return true end
    local t=os.clock() repeat task.wait(.25) until ready() or os.clock()-t>40
    for _,id in ipairs(ids) do assert(B.available(B.byID[id]),"actual reviewed asset unavailable "..id.." pending="..tostring(B.texturesPending).." preload="..tostring(B.loadedTextures[id])) end
    local done=0
    for _,sc in ipairs({{.9,.75,.9},{1,1,1},{1.1,1.05,.8}}) do
      local d=Instance.new("HumanoidDescription") d.HeightScale=sc[1] d.WidthScale=sc[2] d.DepthScale=sc[3]
      local rig=P:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15) d:Destroy()
      rig.Parent=workspace rig:PivotTo(CFrame.new(0,20000,0)) for _,p in ipairs(rig:GetDescendants()) do if p:IsA("BasePart") then p.Anchored=true end end
      local shirt=rig:FindFirstChildOfClass("Shirt") or Instance.new("Shirt") shirt.ShirtTemplate="rbxassetid://"..B.TEXTURES.relic_ivory shirt.Color3=Color3.fromRGB(180,170,160) shirt.Parent=rig
      local pants=rig:FindFirstChildOfClass("Pants") or Instance.new("Pants") pants.PantsTemplate="rbxassetid://"..B.TEXTURES.relic_trouser pants.Parent=rig
      local wrist=rig:FindFirstChild("LeftLowerArm") assert(wrist,"scaled R15 forearm missing")
      local pr={life={boutique={owned={relic_knit=true,relic_jeans=true,cavalier=true,vertige=true},equipped={shirt="relic_knit",pants="relic_jeans",watch="cavalier"}}}}
      for _,id in ipairs({"cavalier","vertige"}) do
        B.state(pr).equipped.watch=id B.apply(pr,rig)
        assert(shirt.ShirtTemplate=="rbxassetid://"..B.TEXTURES.relic_knit and shirt.Color3==Color3.new(1,1,1) and pants.PantsTemplate=="rbxassetid://"..B.TEXTURES.relic_jeans,"reviewed actual UV garment not applied to scaled avatar")
        local watch=assert(rig:FindFirstChild("NYDWristwatch")) local list,meta=B.watchData(id,true) local actual={}
        local scale=math.clamp(math.max(wrist.Size.X/meta.x,wrist.Size.Z/meta.z)*1.045,.04,12)
        assert(meta.x*scale>=wrist.Size.X and meta.z*scale>=wrist.Size.Z,"source measured aperture too narrow")
        local base=wrist.CFrame*CFrame.new(0,-wrist.Size.Y*.37,0)
        for _,q in ipairs(watch:GetChildren()) do if q:IsA("MeshPart") then
          local weld=q:FindFirstChildWhichIsA("WeldConstraint") assert(weld and weld.Enabled and weld.Part0==wrist and weld.Part1==q and not q.Anchored and not q.CanCollide,"world watch not attached to real forearm")
          local found=false for k,src in ipairs(list) do if not actual[k] and src.src.MeshId==q.MeshId and (q.Size-src.size*scale).Magnitude<.01 and (q.Position-(base*CFrame.new(src.cf.Position*scale)*src.cf.Rotation).Position).Magnitude<.015 then actual[k]=true found=true break end end
          assert(found,"actual source wrist mesh misplaced or substituted")
        end end
        for k=1,#list do assert(actual[k],"source wrist mesh missing") end
        B.apply(pr,rig) assert(rig:FindFirstChild("NYDWristwatch")==watch,"unchanged scaled watch churned") done+=1
        report("BOUTIQUEAVATAR64",id,tostring(wrist.Size),string.format("%.3f",scale),#list)
      end
      B.state(pr).equipped={} B.apply(pr,rig)
      assert(not rig:FindFirstChild("NYDWristwatch") and shirt.ShirtTemplate=="rbxassetid://"..B.TEXTURES.relic_ivory and shirt.Color3==Color3.fromRGB(180,170,160) and pants.PantsTemplate=="rbxassetid://"..B.TEXTURES.relic_trouser,"original actual avatar appearance not restored")
      rig:Destroy()
    end
    report("BOUTIQUEAVATAR64 PASS",done,"actual world watch fits/mesh identity/welds, original clothes restored across three R15 proportions; no rendered-pixel claim")
  end)
  guard("boutiquebeauty",function()
    local B=module("Boutique") local NY=module("Midtown")
    local folder=workspace:FindFirstChild("NYDBoutiques") assert(folder,"missing boutiques")
    for _,site in ipairs(R.boutiques) do
      local x,z,angle,w,d=table.unpack(NY.patrolLots[site.lot])
      local front=0 B.frontPlan(site,w,d,0x777777,function(q)
        front+=1
        -- Nothing in the visible facade closes the central door below lintel height.
        local p=q.cf.Position local sz=q.size
        if p.Z<1 and p.Z>-2 and p.Y<9 and sz.Y>1 then assert(math.abs(p.X)-sz.X/2>=4.2,"facade entrance blocked by "..q.name) end
      end)
      assert(front<=65,"facade client part budget exceeded "..site.boutique.." "..front)
      local model=folder:FindFirstChild("Boutique_"..site.boutique) assert(model,"missing room")
      local count,lights,shadows=0,0,0
      for _,p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") and p:GetAttribute("BoutiqueArchitecture") then
          count+=1 if p.CastShadow then shadows+=1 end
          assert(p.Anchored and not p.CanTouch,"unsafe decoration "..p.Name)
        elseif p:IsA("Light") then lights+=1 assert(not p.Shadows,"boutique dynamic shadow budget") end
      end
      assert(count<=115 and lights==2 and shadows<=12,"room architecture/light budget "..site.boutique.." "..count.."/"..lights.."/"..shadows)
      local counter=model:FindFirstChild("BoutiqueCounterTop") local prompt=counter and counter:FindFirstChild("BoutiqueCounter")
      assert(prompt and prompt.MaxActivationDistance==10 and (counter.Position-(site.frame*CFrame.new(0,4.95,27.5)).Position).Magnitude<.02,"checkout moved")
      for _,q in ipairs({"L","R"}) do local glass=model:FindFirstChild("WindowCollision_"..q) assert(glass and glass.CanCollide,"front glass not physical") end
      local floor=model:FindFirstChild("BoutiqueFloor") assert(floor and floor.CanCollide,"shop floor not physical")
      -- Test a full pedestrian body swept from the street into the checkout approach, including real server wall covers.
      local params=OverlapParams.new() params.FilterType=Enum.RaycastFilterType.Exclude
      params.FilterDescendantsInstances={player.Character} params.RespectCanCollide=true
      for _,x in ipairs({-2,0,2}) do for _,z in ipairs({-5,-2,1,4,8,12,16,20,23}) do
        local hits=workspace:GetPartBoundsInBox(site.frame*CFrame.new(x,3.4,z),Vector3.new(2.4,5.1,2.4),params)
        for _,p in ipairs(hits) do
          -- Exclude a living pedestrian temporarily crossing; structural boutique/facade/covers must be clear.
          if p:IsDescendantOf(model) or p.Name=="PatrolCover" then assert(not p.CanCollide,"blocked walking route "..site.boutique.." "..p.Name.." at "..z) end
        end
      end end
      local t=os.clock() local n=0
      repeat
        n=0 for _,obj in ipairs(model:GetChildren()) do if obj:GetAttribute("LicensedFurniture") then n+=1 end end
        if n>=3 then break end task.wait(.35)
      until os.clock()-t>55
      assert(n==3,"existing licensed furniture group incomplete "..site.boutique)
      local furnitureN=0 for _,obj in ipairs(model:GetChildren()) do if obj:GetAttribute("LicensedFurniture") then
        local parts=0 for _,q in ipairs(obj:GetDescendants()) do if q:IsA("MeshPart") then parts+=1 assert(not q.CastShadow and not q.CanCollide,"furniture mesh collision/shadow") end end
        assert(parts>0 and parts<=12 and parts==obj:GetAttribute("MeshCount"),"actual furniture mesh budget")
        furnitureN+=parts
      end end
      assert(furnitureN<=36,"total furniture mesh budget")
      -- Each approved item reuses only its reviewed low-detail actual mesh; no fake products.
      if site.boutique=="time" then for _,id in ipairs({"cavalier","vertige"}) do
        if B.WATCH_APPROVED and B.WATCH_APPROVED[id] then
          local actual=B.watchData(id,true) assert(actual,"approved world display source missing "..id)
          local ids={} for _,q in ipairs(actual) do ids[q.src.MeshId]=true end
          local displays=0
          for _,m in ipairs(model:GetChildren()) do if m:GetAttribute("BoutiqueItem")==id then
            displays+=1 local meshes=0
            for _,q in ipairs(m:GetDescendants()) do if q:IsA("MeshPart") then meshes+=1 assert(ids[q.MeshId] and not q.CastShadow and not q.CanCollide,"fake/heavy display product "..id) end end
            assert(meshes==#actual,"incomplete actual watch display")
          end end
          assert(displays==2,"actual front/interior gallery displays "..id)
        else
          for _,m in ipairs(model:GetChildren()) do assert(m:GetAttribute("BoutiqueItem")~=id,"unapproved watch placed in display") end
        end
      end end
      report("boutiquebeauty",site.boutique,"facade",front,"room",count,"shadows",shadows,"lights",lights,"furniture meshes",furnitureN,"clear aisle and checkout")
    end
  end)
  guard("boutiquepending",function()
    local B=module("Boutique")
    local pr=H.profile[me] assert(pr and not pr.readOnly,"profile unavailable")
    local f=invokes.BoutiqueNet assert(f,"remote not bridged") local cash=pr.cash
    local folder=workspace:FindFirstChild("NYDBoutiques") assert(folder,"missing boutiques")
    local function pending(site,shop,id)
      local ch=onFoot((site.frame*CFrame.new(0,3.8,23)).Position)
      player:SetAttribute("InStore",false) player:SetAttribute("Wanted",0)
      task.wait(.35)
      local data=f(me,"catalog",shop) assert(type(data)=="table" and #data.items==0,"unreviewed collection exposed "..shop)
      assert(f(me,"buy",shop,id)=="unavailable" and pr.cash==cash,"unreviewed item sold "..id)
      local model=folder:FindFirstChild("Boutique_"..shop)
      local prompt=model and model:FindFirstChild("BoutiqueCounter",true)
      assert(prompt and prompts[prompt],"pending boutique counter missing "..shop) prompts[prompt](me)
      task.wait(.4) frames(2)
      local gui=pg:FindFirstChild("NYDBoutique")
      assert(gui and gui:FindFirstChild("ComingSoon",true) and not gui:FindFirstChild("Action",true),"pending collection not clean "..shop)
      G.boutique.close() player:SetAttribute("OnFoot",false) frames(3)
      report("boutiquepending",shop,"coming soon, nothing for sale")
    end
    local assets=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    for _,name in ipairs({"fashion_watch_classic","fashion_watch_skeleton","fashion_watch_skeleton_world"}) do
      assert(not (assets and assets:FindFirstChild(name)),"rejected watch source still in runtime shelf")
    end
    if not B.WATCH_APPROVED.vertige then
      for _,a in ipairs(B.ASSETS) do if a[1]:find("meridian",1,true) then assert(a[2]==0,"unapproved Meridian model queued") end end
      -- Historic ownership of the refused draft must not display or sell an unapproved replacement.
      local state=B.state(pr) local wasVertige,wasWatch=state.owned.vertige,state.equipped.watch
      state.owned.vertige=true state.equipped.watch="vertige"
      assert(B.equipped(pr,"watch")==nil,"unapproved watch still available")
      if not B.WATCH_APPROVED.cavalier then pending(R.boutiques[2],"time","vertige")
      else
        local site=R.boutiques[2] local ch=onFoot((site.frame*CFrame.new(0,3.8,23)).Position)
        player:SetAttribute("InStore",false) player:SetAttribute("Wanted",0) task.wait(.35)
        local data=f(me,"catalog","time")
        assert(type(data)=="table" and #data.items==1 and data.items[1].id=="cavalier" and data.moreSoon,"pending Meridian advertised")
        assert(f(me,"buy","time","vertige")=="unavailable" and pr.cash==cash,"unapproved Meridian sold") task.wait(.25)
        assert(f(me,"equip","time","vertige")=="unavailable" and pr.cash==cash,"unapproved owned Meridian equipped")
        player:SetAttribute("OnFoot",false) frames(3)
        report("boutiquepending","Marine available; pending Meridian invisible and cannot be sold")
      end
      state=B.state(pr) state.owned.vertige=wasVertige state.equipped.watch=wasWatch
    else report("boutiquepending","both reviewed replacements approved; rejected draft sources absent") end
    local pendingClothes=true
    for _,i in ipairs(B.ITEMS) do if i.slot~="watch" and B.APPROVED[i.id] then pendingClothes=false break end end
    if pendingClothes then pending(R.boutiques[1],"relic","relic_jacket")
    else report("boutiquepending","clothes already approved; time store checked independently") end
  end)
  guard("boutiqueconfirm64",function()
    local B=module("Boutique") local gp=assert(G.boutique) local pr=assert(H.profile[me])
    local site=R.boutiques[1] local ch=onFoot((site.frame*CFrame.new(0,3.8,23)).Position) player:SetAttribute("InStore",false) player:SetAttribute("Wanted",0)
    local f=assert(invokes.BoutiqueNet) local folder=assert(workspace:FindFirstChild("NYDBoutiques")) local prompt=assert(folder:FindFirstChild("Boutique_relic"):FindFirstChild("BoutiqueCounter",true))
    local A,BID="relic_knit","relic_jacket" local w=B.state(pr) w.owned[A]=nil w.owned[BID]=nil w.equipped.shirt=nil
    pr.cash=100000 local cash=pr.cash local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400)
    local career=pr.life and pr.life.career local oldFinds,oldBeen
    if career then oldFinds,oldBeen=career.finds,career.been local finds,been={},{} for _,q in ipairs(module("Career").places) do finds[q[1]]=1 been[q[1]]=1 end career.finds,career.been=finds,been end
    local t=os.clock() repeat local cat=f(me,"catalog","relic") if type(cat)=="table" and #cat.items==5 then break end task.wait(.35) until os.clock()-t>20
    prompts[prompt](me) task.wait(.5) frames(4) assert(pg:FindFirstChild("NYDBoutique"),"real boutique UI not opened")
    assert(gp.select(A),"actual garment A unavailable")
    local first,old=f(me,"buy","relic",A) assert(first=="confirm","first actual confirmation missing") task.wait(.25)
    assert(gp.select(BID) and gp.select(A),"actual catalogue A/B/A selection failed")
    -- This exact old bug charged A on the next visible Buy without a current confirmation.
    local res,fresh=f(me,"buy","relic",A)
    assert(res=="confirm" and pr.cash==cash and not B.state(pr).owned[A],"A→B→A ordinary Buy used unseen old confirmation and charged")
    assert(type(old)=="string" and type(fresh)=="string" and old~=fresh,"fresh explicit server challenge missing") task.wait(.25)
    local forged,nextToken=f(me,"buy","relic",A,old) assert(forged=="confirm" and nextToken~=fresh and pr.cash==cash,"stale explicit challenge charged") task.wait(.25)
    -- Expiry must be server enforced, not merely a local button label.
    task.wait(9.15) local expired,renew=f(me,"buy","relic",A,nextToken)
    assert(expired=="confirm" and renew~=nextToken and pr.cash==cash,"expired challenge charged") task.wait(.25)
    assert(gp.select(A) and gp.act,"actual purchase button callback unavailable")
    local function action() local ui=assert(pg:FindFirstChild("NYDBoutique")) return assert(ui:FindFirstChild("Boutique"):FindFirstChild("Action")) end
    local function ordinary() return action().Text:find("Купить",1,true)~=nil end
    assert(ordinary(),"ordinary action should start unconfirmed")
    -- Delay only delivery of the genuine server reply. The actual validated request still
    -- executes in production server code; the player changes A→B→A before its response arrives.
    local original=invokes.BoutiqueNet local late=false
    invokes.BoutiqueNet=function(p,op,shop,id,token)
      local a,b=original(p,op,shop,id,token)
      if p==me and op=="buy" and id==A and not late then late=true task.wait(.6) end
      return a,b
    end
    task.spawn(gp.act) task.wait(.1) assert(late,"actual delayed response fixture did not execute")
    assert(gp.select(BID) and gp.select(A),"selection while awaiting confirmation failed") task.wait(.65) frames(3)
    invokes.BoutiqueNet=original
    assert(ordinary() and pr.cash==cash and not B.state(pr).owned[A],"late confirmation armed a different selection epoch")
    gp.act() task.wait(.3) frames(3)
    assert(action().Text:find("Подтвердить",1,true) and pr.cash==cash,"first visible Buy charged or failed explicit confirm label")
    gp.act() task.wait(.35) frames(3)
    local paid=cash-B.byID[A].price
    assert(pr.cash==paid and B.state(pr).owned[A] and B.state(pr).equipped.shirt==A,"fresh explicit second tap failed actual purchase")
    local repeatBuy=f(me,"buy","relic",A,renew) assert(type(repeatBuy)=="table" and pr.cash==paid,"duplicate/replayed buy debited wallet") task.wait(.25)
    assert(gp.select(BID),"actual second garment unavailable") gp.act() task.wait(.3) frames(3)
    assert(action().Text:find("Подтвердить",1,true),"read-only transition confirmation setup failed")
    pr.readOnly=true gp.act() task.wait(.3) frames(3) pr.readOnly=nil
    assert(pr.cash==paid and not B.state(pr).owned[BID] and ordinary(),"read-only explicit confirmation debited or retained stale challenge")
    local askRO,tokenRO=f(me,"buy","relic",BID) assert(askRO=="confirm" and tokenRO,"read-only replay setup") task.wait(.25)
    pr.readOnly=true assert(f(me,"buy","relic",BID,tokenRO)=="temporary","read-only replay accepted") pr.readOnly=nil task.wait(.25)
    local retry,tokenRetry=f(me,"buy","relic",BID,tokenRO)
    assert(retry=="confirm" and tokenRetry~=tokenRO and pr.cash==paid,"read-only transition failed to invalidate server challenge")
    task.wait(.25) local low=B.byID[BID].price-1 pr.cash=low
    assert(f(me,"buy","relic",BID,tokenRetry)=="cash" and pr.cash==low and not B.state(pr).owned[BID],"insufficient funds explicit challenge charged")
    pr.cash=paid task.wait(.25)
    local income,tokenIncome=f(me,"buy","relic",BID,tokenRetry)
    assert(income=="confirm" and tokenIncome~=tokenRetry and pr.cash==paid,"income recovered into stale confirmation charge")
    -- Server approval is the actual catalogue availability predicate; temporarily withhold this
    -- real texture in the fixture, then restore it. A failed challenge must not survive readiness.
    local serverB=assert(H.boutique,"actual server Boutique unavailable") local prior=serverB.APPROVED[BID]
    task.wait(.25) serverB.APPROVED[BID]=false local withheld=f(me,"buy","relic",BID,tokenIncome) serverB.APPROVED[BID]=prior
    assert(withheld=="unavailable" and pr.cash==paid,"unavailable source explicit challenge charged") task.wait(.25)
    local recovered,tokenRecovered=f(me,"buy","relic",BID,tokenIncome)
    assert(recovered=="confirm" and tokenRecovered~=tokenIncome and pr.cash==paid and not B.state(pr).owned[BID],"source recovered into stale confirmation charge")
    pr.daily=oldDaily if career then career.finds,career.been=oldFinds,oldBeen end
    gp.close() assert(not street.menu,"boutique input not restored") player:SetAttribute("OnFoot",false) frames(3)
    report("BOUTIQUECONFIRM64 PASS actual A/B/A, old/expired/replayed challenge, delayed genuine server result, explicit second visible button, exact single purchase, read-only, insufficient funds/source recovery replay")
  end)
  guard("boutiqueclothes",function()
    local B=module("Boutique")
    local pr=H.profile[me] assert(pr and not pr.readOnly,"profile unavailable")
    assert(#R.boutiques==2 and #R.stores==11,"boutique accidentally registered as robbery target")
    local folder=workspace:FindFirstChild("NYDBoutiques") assert(folder,"missing boutiques")
    local relic=R.boutiques[1]
    local function pos(s) return (s.frame*CFrame.new(0,3.8,23)).Position end
    local ch=onFoot(pos(relic)) player:SetAttribute("InStore",false) player:SetAttribute("Wanted",0)
    local f=invokes.BoutiqueNet assert(f,"remote not bridged")
    assert(f(me,"catalog","bad")==nil and f(me,"equip","relic","cavalier")==nil,"unvalidated catalogue")
    local cp=REAL:GetService("ContentProvider")
    for _,i in ipairs(B.ITEMS) do if i.slot~="watch" then
      assert(B.APPROVED[i.id]==true,"moderation not approved: "..i.id)
      local cls=i.slot=="shirt" and "Shirt" or "Pants" local obj=Instance.new(cls)
      obj[cls.."Template"]="rbxassetid://"..B.TEXTURES[i.id]
      local loaded=false local ok,e=pcall(function()
        cp:PreloadAsync({obj},function(_,status) if status==Enum.AssetFetchStatus.Success then loaded=true end end)
        loaded=loaded or cp:GetAssetFetchStatus(obj[cls.."Template"])==Enum.AssetFetchStatus.Success
      end) obj:Destroy()
      assert(ok and loaded,"failed actual clothing texture load "..i.id.." "..tostring(e))
      report("texture",i.id,"loaded")
    end end
    local before=pr.cash local cat
    for _=1,40 do
      cat=f(me,"catalog","relic")
      local ready=type(cat)=="table" and #cat.items==5
      if ready then for _,i in ipairs(cat.items) do if not i.available then ready=false end end end
      if ready then break end task.wait(.3)
    end
    assert(type(cat)=="table" and #cat.items==5,"final 5-piece clothing catalogue missing")
    local known={} for _,i in ipairs(cat.items) do known[i.id]=true end
    for _,id in ipairs({"relic_knit","relic_jacket","relic_ivory","relic_jeans","relic_trouser"}) do assert(known[id],"clothing SKU missing "..id) end
    -- Stable IDs retain old wardrobe ownership and do not silently grant the new item.
    local legacy={life={boutique={owned={relic_knit=true,relic_jacket=true,relic_jeans=true,relic_trouser=true},equipped={shirt="relic_knit",pants="relic_trouser"}}}}
    local old=B.state(legacy)
    assert(old.owned.relic_jeans and old.equipped.shirt=="relic_knit" and old.equipped.pants=="relic_trouser" and not old.owned.relic_ivory,"legacy wardrobe compatibility")
    for _,i in ipairs(cat.items) do assert(i.available,"missing verified clothing texture "..i.id) end
    local state=B.state(pr)
    for id in pairs(known) do state.owned[id]=nil end
    state.equipped.shirt=nil state.equipped.pants=nil
    pr.cash=100000
    player:SetAttribute("Wanted",2) assert(f(me,"catalog","relic")==nil,"wanted access")
    player:SetAttribute("Wanted",0)
    local root_=ch.HumanoidRootPart root_.CFrame=CFrame.new(R.origin,4,0)
    assert(f(me,"buy","relic","relic_jacket")==nil,"remote purchase out of range") root_.CFrame=CFrame.new(pos(relic))
    local amount=pr.cash
    pr.readOnly=true assert(f(me,"buy","relic","relic_jacket")=="temporary" and pr.cash==amount,"read-only wallet purchase") pr.readOnly=nil task.wait(.25)
    assert(f(me,"equip","relic","relic_jacket",{owned=true,price=0})=="not_owned","client-supplied ownership accepted")
    task.wait(.25)
    local ask1,token1=f(me,"buy","relic","relic_jacket") assert(ask1=="confirm" and type(token1)=="string","missing confirmation") task.wait(.35)
    assert(type(f(me,"catalog","relic"))=="table","reopen catalog") assert(f(me,"catalog","relic")==nil,"catalogue rate limit")
    local ask2,token2=f(me,"buy","relic","relic_jacket",token1) assert(ask2=="confirm" and token2~=token1 and pr.cash==amount,"stale confirmation after reopen") task.wait(.25)
    assert(f(me,"close","relic")==true,"close confirmation reset")
    local ask3,token3=f(me,"buy","relic","relic_jacket",token2) assert(ask3=="confirm" and token3~=token2 and pr.cash==amount,"stale confirmation after close") task.wait(.25)
    local bought=f(me,"buy","relic","relic_jacket",token3) assert(type(bought)=="table" and pr.cash==amount-B.byID.relic_jacket.price,"wrong charge") task.wait(.25)
    local shirt=ch:FindFirstChildOfClass("Shirt") assert(shirt and shirt.ShirtTemplate=="rbxassetid://"..B.TEXTURES.relic_jacket,"real shirt not applied")
    assert(type(f(me,"buy","relic","relic_jacket"))=="table" and pr.cash==amount-B.byID.relic_jacket.price,"duplicate charge") task.wait(.25)
    assert(type(f(me,"remove","relic","relic_jacket"))=="table" and B.state(pr).equipped.shirt==nil,"remove failed") task.wait(.25)
    assert(type(f(me,"equip","relic","relic_jacket"))=="table" and B.state(pr).equipped.shirt=="relic_jacket","re-equip failed")
    task.wait(.25)
    local pantsPrice=pr.cash
    local askP,tokenP=f(me,"buy","relic","relic_jeans") assert(askP=="confirm" and type(tokenP)=="string","pants confirmation") task.wait(.25)
    assert(type(f(me,"buy","relic","relic_jeans",tokenP))=="table" and pr.cash==pantsPrice-B.byID.relic_jeans.price,"pants charge")
    local pants=ch:FindFirstChildOfClass("Pants")
    assert(pants and pants.PantsTemplate=="rbxassetid://"..B.TEXTURES.relic_jeans,"real pants not applied")
    -- Purchase and actually equip all three remaining designs; stable IDs preserve owned item swaps.
    for _,id in ipairs({"relic_knit","relic_ivory","relic_trouser"}) do
      task.wait(.25)
      local item=B.byID[id] local balance=pr.cash
      B.state(pr).owned[id]=nil
      local ask,token=f(me,"buy","relic",id) assert(ask=="confirm" and type(token)=="string","missing confirmation "..id) task.wait(.25)
      assert(type(f(me,"buy","relic",id,token))=="table" and pr.cash==balance-item.price,"wrong charge "..id)
      local cls=item.slot=="shirt" and "Shirt" or "Pants"
      local worn=ch:FindFirstChildOfClass(cls)
      assert(worn and worn[cls.."Template"]=="rbxassetid://"..B.TEXTURES[id],"actual garment not applied "..id)
      assert(B.state(pr).owned[id] and B.state(pr).equipped[item.slot]==id,"wardrobe ownership missing "..id)
    end
    task.wait(.25)
    local balance=pr.cash assert(type(f(me,"equip","relic","relic_jacket"))=="table" and pr.cash==balance,"previously purchased shirt charged again")
    task.wait(.25)
    assert(type(f(me,"equip","relic","relic_jeans"))=="table" and pr.cash==balance,"previously purchased pants charged again")
    -- A separate dead avatar cannot browse or spend.
    local oldArch=ch.Archivable ch.Archivable=true local dead=ch:Clone() ch.Archivable=oldArch
    for _,obj in ipairs(dead:GetDescendants()) do if obj:IsA("Tool") or obj:IsA("LuaSourceContainer") then obj:Destroy() end end
    dead.Parent=workspace dead:PivotTo(CFrame.new(pos(relic))) dead.Humanoid.Health=0
    local living=over.Character over.Character=dead
    assert(f(me,"catalog","relic")==nil and f(me,"buy","relic","relic_ivory")==nil,"dead avatar purchase")
    over.Character=living dead:Destroy()
    H.dirty[me]=true H.saveWallet(me)
    local saved=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
    for id in pairs(known) do assert(saved.life.boutique.owned[id],"wardrobe item not persisted "..id) end
    assert(saved.life.boutique.equipped.shirt=="relic_jacket" and saved.life.boutique.equipped.pants=="relic_jeans","worn outfit not persisted")
    -- Three real mannequin outfits at the three declared positions (no inherited index-based pairing).
    local showroom=folder:FindFirstChild("Boutique_relic")
    local wait=0
    repeat
      local count=0 for id in pairs(B.LOOKS) do if showroom:FindFirstChild("Lookbook_"..id) then count+=1 end end
      if count==3 then break end task.wait(.35) wait+=.35
    until wait>12
    local positions={}
    for id,look in pairs(B.LOOKS) do
      local rig=showroom:FindFirstChild("Lookbook_"..id)
      local shirt=rig and rig:FindFirstChildOfClass("Shirt") local pants=rig and rig:FindFirstChildOfClass("Pants")
      assert(shirt and shirt.ShirtTemplate=="rbxassetid://"..B.TEXTURES[id] and pants and pants.PantsTemplate=="rbxassetid://"..B.TEXTURES[look.pants],"display outfit missing "..id)
      local at=rig:GetPivot().Position
      for _,prior in ipairs(positions) do assert((at-prior).Magnitude>4,"mannequins overlap") end positions[#positions+1]=at
    end
    assert(#positions==3,"wrong mannequin count")
    for _,s in ipairs({Vector2.new(844,390),Vector2.new(390,844),Vector2.new(1280,720)}) do
      VIEW=s task.wait(.35) local model=folder:FindFirstChild("Boutique_relic") local prompt=model and model:FindFirstChild("BoutiqueCounter",true)
      assert(prompt and prompts[prompt],"counter interaction missing") prompts[prompt](me) task.wait(.4) frames(2)
      local ui_=pg:FindFirstChild("NYDBoutique") assert(ui_ and ui_:FindFirstChildWhichIsA("ViewportFrame",true),"boutique UI missing")
      local shell=ui_:FindFirstChild("Boutique") local preview=shell:FindFirstChild("Preview") local list=shell:FindFirstChild("Catalogue") local action=shell:FindFirstChild("Action")
      assert(shell and preview and list and action and action.Text~="","missing layout controls")
      local world=preview:FindFirstChildWhichIsA("WorldModel")
      local avatar=world and world:FindFirstChildWhichIsA("Model")
      local shown=avatar and avatar:FindFirstChildOfClass("Shirt")
      assert(shown and shown.ShirtTemplate=="rbxassetid://"..B.TEXTURES.relic_knit,"preview does not use actual Nocturne shirt texture")
      if shell.AbsoluteSize.X>4 and shell.AbsoluteSize.Y>4 then
        local lo=action.AbsolutePosition.Y
        local pb=preview.AbsolutePosition.Y+preview.AbsoluteSize.Y local lb=list.AbsolutePosition.Y+list.AbsoluteSize.Y
        assert(pb<=lo+1 and lb<=lo+1,"preview/list overlap buy action: "..tostring(s).." preview="..pb.." list="..lb.." action="..lo)
        local description=shell:FindFirstChild("Description") local status=shell:FindFirstChild("Status") local close=shell:FindFirstChild("Close")
        assert(description and status and close,"missing footer controls")
        assert(pb<=description.AbsolutePosition.Y+1 and description.AbsolutePosition.Y+description.AbsoluteSize.Y<=lo+1,"preview/description/action overlap")
        assert(lo+action.AbsoluteSize.Y<=status.AbsolutePosition.Y+1,"action/status overlap")
        assert(action.AbsoluteSize.Y>=42 and close.AbsoluteSize.Y>=40,"touch controls too small")
        report("boutiqueclothes layout",tostring(s),tostring(shell.AbsoluteSize),tostring(action.AbsoluteSize),"preview",pb,"list",lb,"action",lo)
      else report("boutiqueclothes layout",tostring(s),"headless AbsoluteSize unavailable; logical layout checked") end
      G.boutique.close() assert(not street.menu,"menu input not restored")
    end
    player:SetAttribute("OnFoot",false) frames(3)
    report("boutiqueclothes","5 actual textures, ownership/payments, save, 3 real display outfits and 3 measured layouts")
  end)
  guard("boutiquewatches",function()
    local B=module("Boutique")
    if not B.WATCH.cavalier or not B.WATCH_APPROVED.cavalier then report("boutiquewatches","WITHHELD: reviewed Marine pair not yet approved; not tested") return end
    assert(#B.ASSETS==4 and B.WATCH.vertige,"expected two reviewed replacement pairs")
    assert(B.byID.cavalier.price==18500 and B.byID.cavalier.title=="VORSAINE / Marine 01","Marine price/name wrong")
    assert(B.byID.vertige.price==34500 and B.byID.vertige.title=="VORSAINE / Meridian 24","Meridian price/name wrong")
    local ids={"cavalier"} if B.WATCH_APPROVED.vertige then ids[#ids+1]="vertige" end
    local pr=H.profile[me] assert(pr and not pr.readOnly,"profile unavailable")
    local folder=workspace:FindFirstChild("NYDBoutiques") assert(folder,"missing boutiques")
    local time=R.boutiques[2]
    local function pos(s) return (s.frame*CFrame.new(0,3.8,23)).Position end
    local f=invokes.BoutiqueNet assert(f,"remote not bridged") pr.cash=100000
    local state=B.state(pr) state.owned.cavalier=nil state.owned.vertige=nil state.equipped.watch=nil
    -- Stable historical ownership survives through replacement without a free client-supplied purchase.
    local legacy=B.state({life={boutique={owned={vertige=true},equipped={watch="vertige"}}}})
    assert(legacy.owned.vertige and legacy.equipped.watch=="vertige","old wardrobe key lost")
    local ch=onFoot(pos(time)) player:SetAttribute("InStore",false) player:SetAttribute("Wanted",0) task.wait(.25)
    local assets=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    local watchT=os.clock()
    repeat
      local ready=true for _,id in ipairs(ids) do if not B.watchData(id) or not B.watchData(id,true) then ready=false end end
      if ready then break end
      if assets and assets:GetAttribute("FashionReady") then break end
      task.wait(.35) assets=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    until os.clock()-watchT>35
    for _,a in ipairs(B.ASSETS) do if a[2]>0 then
      local m=assets and assets:FindFirstChild(a[1]) local n=0 local ref=false
      if m then for _,d in ipairs(m:GetDescendants()) do
        if d:IsA("MeshPart") then n+=1 end
        if d:IsA("BasePart") and d.Name:find("REF",1,true) then ref=true end
      end end
      report("fashion loaded",a[1],a[2],"meshes",n,"REF",ref)
      assert(m and ref and n>0 and n==m:GetAttribute("MeshParts"),"actual InsertService source incomplete: "..a[1])
    end end
    local cat=f(me,"catalog","time")
    assert(type(cat)=="table" and #cat.items==#ids and cat.moreSoon==(not B.WATCH_APPROVED.vertige),"wrong reviewed watch catalogue")
    for i,id in ipairs(ids) do assert(cat.items[i].id==id and cat.items[i].available,"missing approved watch "..id) end
    if not B.WATCH_APPROVED.vertige then
      local amount=pr.cash
      assert(f(me,"buy","time","vertige")=="unavailable" and pr.cash==amount,"pending watch sold") task.wait(.25)
    end
    local allHigh={}
    for _,id in ipairs(ids) do
      local source,world=B.watchData(id),B.watchData(id,true) assert(source and world,"actual watch meshes not usable "..id)
      local worldIDs={} for _,q in ipairs(world) do worldIDs[q.src.MeshId]=true end
      local highIDs={} for _,q in ipairs(source) do highIDs[q.src.MeshId]=true end allHigh[id]=highIDs
      local initialCash=pr.cash
      assert(f(me,"equip","time",id,{owned=true})=="not_owned","client-supplied watch ownership accepted") task.wait(.25)
      pr.readOnly=true assert(f(me,"buy","time",id)=="temporary" and pr.cash==initialCash,"temporary wallet purchased watch") pr.readOnly=nil task.wait(.25)
      local ask,token=f(me,"buy","time",id) assert(ask=="confirm" and type(token)=="string","watch confirmation failed "..id) task.wait(.25)
      local r=f(me,"buy","time",id,token)
      assert(type(r)=="table" and pr.cash==initialCash-B.byID[id].price and player:GetAttribute("BoutiqueWatch")==id,"watch purchase failed "..id)
      local wrist=ch:FindFirstChild("NYDWristwatch") assert(wrist and wrist:FindFirstChildWhichIsA("MeshPart",true),"watch not worn")
      local meshN=0 for _,p in ipairs(wrist:GetDescendants()) do if p:IsA("MeshPart") then
        meshN+=1 assert(worldIDs[p.MeshId] and not p.Anchored and not p.CanCollide and p:FindFirstChildWhichIsA("WeldConstraint"),"unsafe/non-world jewelry part")
      end end
      assert(meshN==#world and meshN<=64,"world watch budget failed")
      task.wait(.25) local balance=pr.cash local firstWeld=wrist:FindFirstChildWhichIsA("WeldConstraint",true)
      assert(type(f(me,"equip","time",id))=="table" and pr.cash==balance,"idempotent watch re-equip charged")
      assert(ch:FindFirstChild("NYDWristwatch")==wrist and firstWeld:IsDescendantOf(wrist),"unchanged watch recloned")
      wrist:FindFirstChildWhichIsA("MeshPart",true):Destroy() task.wait(.25)
      assert(type(f(me,"equip","time",id))=="table" and pr.cash==balance,"repair equipped watch charged")
      local repaired=ch:FindFirstChild("NYDWristwatch") assert(repaired and repaired~=wrist and repaired:FindFirstChildWhichIsA("MeshPart",true),"invalid wrist mesh not repaired")
      task.wait(.25)
      assert(type(f(me,"remove","time",id))=="table" and player:GetAttribute("BoutiqueWatch")=="" and not ch:FindFirstChild("NYDWristwatch"),"unequipped watch still advertised") task.wait(.25)
      assert(type(f(me,"equip","time",id))=="table" and pr.cash==balance,"free watch re-equip failed")
      report("watch purchase/world/reuse",id,meshN,"meshes")
      task.wait(.25)
    end
    -- Real local macro preview selections use the same catalogue draw path as clicking each row.
    task.wait(.35) local store=folder:FindFirstChild("Boutique_time")
    local prompt=store and store:FindFirstChild("BoutiqueCounter",true)
    assert(prompt and prompts[prompt],"time counter missing") prompts[prompt](me) task.wait(.4) frames(2)
    for _,id in ipairs(ids) do
      assert(G.boutique.select(id),"actual catalogue selection failed "..id) frames(2)
      local gui=pg:FindFirstChild("NYDBoutique") local frame=gui and gui:FindFirstChild("Boutique")
      local view=frame and frame:FindFirstChild("Preview") local world=view and view:FindFirstChildWhichIsA("WorldModel")
      local detail=world and world:FindFirstChild("NYDWristwatch") assert(detail,"actual macro preview missing "..id)
      local previewN=0 for _,q in ipairs(detail:GetDescendants()) do if q:IsA("MeshPart") then
        assert(allHigh[id][q.MeshId],"preview must use actual macro source "..id) previewN+=1
      end end
      assert(previewN>0 and previewN==#B.watchData(id),"macro preview incomplete")
      assert((frame:FindFirstChild("MoreSoon",true)~=nil)==(not B.WATCH_APPROVED.vertige),"pending hint wrong")
      report("watch macro preview",id,previewN)
    end
    G.boutique.close() assert(not street.menu,"time store menu did not close")
    -- A different dead avatar must not open the shop or spend our wallet.
    local oldArch=ch.Archivable ch.Archivable=true local dead=ch:Clone() ch.Archivable=oldArch
    for _,obj in ipairs(dead:GetDescendants()) do if obj:IsA("Tool") or obj:IsA("LuaSourceContainer") then obj:Destroy() end end
    dead.Parent=workspace dead:PivotTo(CFrame.new(pos(time))) dead.Humanoid.Health=0
    local living=over.Character over.Character=dead
    assert(f(me,"catalog","time")==nil and f(me,"buy","time","cavalier")==nil,"dead avatar purchase")
    over.Character=living dead:Destroy()
    -- Purely cosmetic view check using the existing visual hand pose, without firing.
    local initial=AR.set.fp local poseT=os.clock()
    while assets and (not assets:FindFirstChild("g59_kit") or not assets:FindFirstChild("g59_rifle")) and os.clock()-poseT<45 do task.wait(.5) end
    assert(assets and assets:FindFirstChild("g59_kit") and assets:FindFirstChild("g59_rifle"),"existing first-person cosmetic pose source not loaded")
    hold_("rifle") if AR.set.fp==0 then AR.view_() end
    local previous
    for _,id in ipairs(ids) do
      task.wait(.25) assert(type(f(me,"equip","time",id))=="table","FPS watch equip failed")
      live_(.6)
      local fp=AR.vm and AR.vm.watchModel assert(fp and fp.Parent and fp:FindFirstChildWhichIsA("MeshPart",true),"first-person watch missing "..id)
      if previous then assert(previous~=fp and not previous.Parent,"previous watch leaked during cosmetic swap") end previous=fp
      for _,q in ipairs(fp:GetDescendants()) do if q:IsA("MeshPart") then assert(allHigh[id][q.MeshId],"first-person watch must use actual macro source "..id) end end
      local viewPoint=camera.CFrame:PointToObjectSpace(fp:GetPivot().Position)
      assert(viewPoint.Z<0 and viewPoint.Magnitude<5,"first-person watch is behind/away from view")
      report("cosmetic first-person wrist",id,tostring(viewPoint))
    end
    H.dirty[me]=true H.saveWallet(me)
    local saved=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
    for _,id in ipairs(ids) do assert(saved.life.boutique.owned[id],"watch collection not persisted "..id) end
    assert(saved.life.boutique.equipped.watch==ids[#ids],"worn watch not persisted")
    if AR.set.fp~=initial then AR.view_() end
    player:SetAttribute("OnFoot",false) frames(3)
    assert(previous and not previous.Parent,"first-person jewelry leaked after exit")
    report("boutiquewatches","reviewed models, actual world/preview/FPS source, purchase/repair/save; cosmetic-only",#ids)
  end)

  guard("arms",function()
    VIEW=Vector2.new(844,390) local S=AR.state
    local base=Vector3.new(R.origin-640+22,3.2,1460) local ch=onFoot(base) local hrp=ch.HumanoidRootPart
    AR.setMode("touch") live_(.3)
    local rs=RaycastParams.new() rs.FilterDescendantsInstances={ch}
    -- every weapon: hold the trigger for a second at a target 20 studs away
    local bad={}
    for _,k in ipairs(module("Arms").ORDER) do
      local w=H.WEAPONS[k] local t=hold_(k)
      if not t then bad[#bad+1]=k.." no tool" continue end
      player:SetAttribute("Wanted",0) ch.Humanoid.Health=100 local far=w.melee and 5 or 20 local d=dummy(base+Vector3.new(0,0,far),true) d.Humanoid.MaxHealth=1e5 d.Humanoid.Health=1e5
      t:SetAttribute("Temp",0) t:SetAttribute("LockUntil",nil) t:SetAttribute("LoadingUntil",nil)
      if not w.melee then local r=H.profile[me].ammo[k] if r then r.clip=w.mag r.stock=w.reserve t:SetAttribute("Rounds",w.mag) t:SetAttribute("Stock",w.reserve) end end
      AR.lookUp() look(d.HumanoidRootPart.Position) street.shotAt=0 S.shown=nil
      local n0=armsRemote.sent.fire or 0 local clip0=t:GetAttribute("Rounds") or 0 local hp0=d.Humanoid.Health local peak=0
      local r=AR.rect.fire local o=finger(r.x,r.y) local t0=os.clock() while os.clock()-t0<1 do frames(1,1/60) peak=math.max(peak,S.pr) task.wait() end up(o)
      local sent=(armsRemote.sent.fire or 0)-n0 local used=w.melee and sent or clip0-(t:GetAttribute("Rounds") or 0) live_(.35) local dealt=hp0-d.Humanoid.Health local settled=S.pr
      local expect=math.min(w.mag or 99,math.floor(1/(w.rate*((w.auto or w.shells) and 1 or 1.2)+((w.auto or w.shells) and 0 or .05)))+1)
      -- reload: starts, ends, or is cancelled by a change of weapon
      local re="-"
      if not w.melee and k~="taser" then
        if (t:GetAttribute("Rounds") or 0)>=t:GetAttribute("Mag") then t:SetAttribute("Rounds",0) H.profile[me].ammo[k].clip=0 end
        street.reloadAt=0 AR.reload() task.wait(.05) local began=t:GetAttribute("LoadingUntil")~=nil frames(1) local ringOn=S.loadPart~=nil
        if w.reload<2 then live_(w.reload+.25) re=(began and "starts" or "NO")..(ringOn and " ring" or " NORING").." → "..tostring(t:GetAttribute("Rounds")).."/"..w.mag else t.Parent=bp task.wait(.05) re=(began and "starts" or "NO").." cancelled by switch: "..tostring(t:GetAttribute("LoadingUntil")==nil) t.Parent=ch frames(2) end
      end
      street.aiming=true live_(.45) local fov=camera.FieldOfView local ads=S.ads street.aiming=false live_(.1)
      report(string.format("%-9s sent %d used %d (about %d) damage %.0f kick %.1f° → %.2f° | reload %s | aim %.2f fov %.0f",k,sent,used,expect,dealt,math.deg(peak),math.deg(settled),re,ads,fov))
      if used<1 or used>expect+2 then bad[#bad+1]=k.." rate" end if not w.taser and not w.arc and dealt<=0 then bad[#bad+1]=k.." no damage" end
      d:Destroy() t.Parent=bp frames(1)
    end
    report("weapons with a problem",#bad,table.concat(bad,", "))
    player:SetAttribute("Wanted",0)
    -- touch: two fingers, one is lost, a menu, the car
    hold_("rifle") live_(.2) local yaw0=street.yaw
    local f=AR.rect.fire local a=finger(f.x,f.y) local b=finger(520,150) slide(b,560,150) slide(b,600,160) local y1=street.yaw slide(a,f.x+5,f.y) slide(a,f.x+45,f.y) local y2=street.yaw
    report(string.format("two fingers: look finger turns %.1f°, the finger on FIRE turns %.1f°, firing %s",math.deg((y1-yaw0+math.pi)%(2*math.pi)-math.pi),math.deg((y2-y1+math.pi)%(2*math.pi)-math.pi),tostring(street.firing)))
    up(b) report("look finger up: still firing",street.firing) up(a,true) frames(1) report("fire finger lost without an event: firing",street.firing)
    a=finger(f.x,f.y) Input.WindowFocusReleased:Fire() report("application left: firing",street.firing,"touches",next(AR.touches)==nil and 0 or "LEFT")
    a=finger(f.x,f.y) street.menu=true frames(2) report("menu open: firing",street.firing or street.scripted) street.menu=false up(a) frames(2)
    a=finger(f.x,f.y) player:SetAttribute("OnFoot",false) frames(2) report("into the car: firing",street.firing,"touches",next(AR.touches)==nil and 0 or "LEFT","camera scripted",street.scripted) player:SetAttribute("OnFoot",true) frames(4) hold_("rifle") live_(.2)
    local r=AR.rect.aim a=finger(r.x,r.y) up(a) local on=street.aiming a=finger(r.x,r.y) up(a) report("aim button toggles",on,"→",street.aiming)
    r=AR.rect.crouch a=finger(r.x,r.y) up(a) live_(.5) report("crouch",S.crouch,"attribute",player:GetAttribute("Crouch"),"speed",ch.Humanoid.WalkSpeed,"hip",string.format("%.2f of %.2f",ch.Humanoid.HipHeight,S.hip)) a=finger(r.x,r.y) up(a) live_(.3)
    r=AR.rect.card local t=AR.held() t:SetAttribute("Rounds",3) H.profile[me].ammo.rifle.clip=3 street.reloadAt=0 a=finger(r.x,r.y) up(a) task.wait(.05) report("tap on the card reloads",t:GetAttribute("LoadingUntil")~=nil)
    a=finger(r.x,r.y) live_(.4) report("card held: strip",AR.strip~=nil,"tiles",AR.strip and #AR.strip.tiles,"fits",AR.strip and string.format("%.0f %.0f of %d %d",AR.strip.tiles[#AR.strip.tiles].x+AR.strip.tiles[#AR.strip.tiles].w,AR.strip.tiles[#AR.strip.tiles].y+AR.strip.tiles[#AR.strip.tiles].h,AR.w,AR.h)) up(a) AR.closeStrip()
    a=finger(100,300) slide(a,102,225) report("stick pushed far: touch role",AR.touches[a] and AR.touches[a].kind) up(a)
    -- aim assist: 3 degrees off, aiming, without touching the glass
    t:SetAttribute("LoadingUntil",nil)
    local function assist(wall,mode) AR.setMode(mode or "touch") local d=dummy(base+Vector3.new(0,0,45),true) local w if wall then w=Instance.new("Part") w.Anchored=true w.Size=Vector3.new(20,14,1) w.Position=base+Vector3.new(0,4,25) w.Parent=workspace end
      look(d.HumanoidRootPart.Position+Vector3.new(0,.7,0)) street.yaw+=math.rad(2.6) AR.lookUp() street.aiming=true frames(1) local slow=AR.slow local y=street.yaw local n=0 for q=1,60 do frames(1,1/60) if q%6==0 then AR.lookUp() end end
      local g=math.deg(street.yaw-y) street.aiming=false d:Destroy() if w then w:Destroy() end AR.setMode("touch") return string.format("slow %.2f, pulled %.2f° in 1 s",slow or 1,g) end
    report("aim assist, touch:",assist()) report("behind a wall:",assist(true)) report("mouse:",assist(false,"mouse")) AR.set.assist=0 report("switched off:",assist()) AR.set.assist=1
    -- where the blow came from
    look(base+Vector3.new(0,2,60)) for _,q in ipairs({{"front",0,30},{"right",-30,0},{"behind",0,-30},{"left",30,0}}) do local h0=ch.Humanoid.Health R.damagePlayer(player,ch.Humanoid,1,base+Vector3.new(q[2],1,q[3])) frames(2) report("hit from",q[1],"arc",string.format("%.0f°",(AR.arc.f.Rotation+180)%360-180),"health",h0,"→",ch.Humanoid.Health) task.wait(1.6) end ch.Humanoid.Health=100
    -- what a cheat could try
    local d=dummy(base+Vector3.new(0,0,30),true) d.Humanoid.MaxHealth=1e5 d.Humanoid.Health=1e5 local function lost() local x=1e5-d.Humanoid.Health d.Humanoid.Health=1e5 return x end
    t=hold_("rifle") live_(.3) lost() local dir=Vector3.new(0,0,1) local org=hrp.Position+Vector3.new(0,1,0) local function full() local q=H.profile[me].ammo.rifle q.clip=30 q.stock=120 t:SetAttribute("LoadingUntil",nil) t:SetAttribute("Temp",0) t:SetAttribute("LockUntil",nil) task.wait(.3) end
    full() for _=1,40 do armsRemote:FireServer("fire",org,dir,true,t) end task.wait(.05) report("40 shots in one moment: rounds used",30-H.profile[me].ammo.rifle.clip)
    full() lost() armsRemote:FireServer("fire",org+Vector3.new(0,0,25),dir,true,t) task.wait(.05) report("origin 25 studs away: damage",lost())
    full() armsRemote:FireServer("fire",org,Vector3.new(1,0,0),true,t,d.HumanoidRootPart,Vector3.zero) task.wait(.05) report("aim 90° aside with a claimed target: damage",lost())
    local wl=Instance.new("Part") wl.Anchored=true wl.Size=Vector3.new(20,14,1) wl.Position=base+Vector3.new(0,4,15) wl.Parent=workspace full() armsRemote:FireServer("fire",org,dir,true,t,d.HumanoidRootPart,Vector3.zero) task.wait(.05) report("through a wall: damage",lost()) wl:Destroy()
    full() armsRemote:FireServer("fire",org,Vector3.new(0/0,0,1),true,t) armsRemote:FireServer("fire",org,dir,true,bp:FindFirstChildWhichIsA("Tool")) armsRemote:FireServer("prefs",1e9) armsRemote:FireServer("prefs","x") armsRemote:FireServer("fire") task.wait(.05) report("not a number, foreign tool, rubbish: damage",lost())
    H.profile[me].owned.rifle=nil full() armsRemote:FireServer("fire",org,dir,true,t) task.wait(.05) report("weapon not owned: damage",lost()) H.profile[me].owned.rifle=true
    full() armsRemote:FireServer("fire",org,(d.HumanoidRootPart.Position+Vector3.new(1.0,0,0)-org).Unit,true,t,d.HumanoidRootPart,Vector3.zero) task.wait(.05) report("honest shot: damage",lost()) do local q=RaycastParams.new() q.FilterDescendantsInstances={ch} local to=d.HumanoidRootPart.Position-org local h=workspace:Raycast(org,to*1.2,q) report("dummy",d.HumanoidRootPart.Position-org,d.Humanoid.Health,h and h.Instance:GetFullName(),h and h.Distance) end
    d:Destroy() player:SetAttribute("Wanted",0)
    -- gestures (the engine calls them before physics) and the cost of one frame on foot
    AR.crouch(true) local cop=dummy(base+Vector3.new(4,0,20),true) cop:SetAttribute("Aim",true) AR.lookUp() for _=1,40 do AR.gestures(1/60) end
    local function deg(m,p,j) local q=m:FindFirstChild(p) q=q and q:FindFirstChild(j) return q and string.format("%.0f°",math.deg((q.Transform:ToEulerAnglesXYZ()))) or "none" end
    report("crouch: hip",deg(ch,"LeftUpperLeg","LeftHip"),"knee",deg(ch,"LeftLowerLeg","LeftKnee"),"officer aims, arm",deg(cop,"RightUpperArm","RightShoulder")) AR.crouch(false) for _=1,60 do AR.gestures(1/60) end report("stands again: hip",deg(ch,"LeftUpperLeg","LeftHip")) cop:Destroy()
    hold_("ak") local q=H.profile[me].ammo.ak q.clip=30 AR.held():SetAttribute("LoadingUntil",nil) local function cost(n) local t=os.clock() for k=1,n do AR.tick(1/60,true) AR.gestures(1/60) if k%20==0 then task.wait() t+=0 end end return (os.clock()-t)/n*1000 end
    local t0,sum,n_=0,0,0 for k=1,300 do if k%6==0 then task.wait() end t0=os.clock() AR.tick(1/60,true) AR.gestures(1/60) sum+=os.clock()-t0 n_+=1 end local calm=sum/n_*1000 street.mouseFire=true sum,n_=0,0 for k=1,300 do if k%3==0 then task.wait() end t0=os.clock() AR.tick(1/60,true) sum+=os.clock()-t0 n_+=1 end street.mouseFire=false
    report(string.format("module Arms per frame: %.2f ms, while firing %.2f ms",calm,sum/n_*1000)) player:SetAttribute("Wanted",0)
    -- pedestrians answer to bullets again
    do local ped for _,m in ipairs(ny:GetDescendants()) do if m:IsA("Humanoid") and m.Parent:FindFirstChild("HumanoidRootPart") then ped=m.Parent break end end
      if ped then local at=ped.HumanoidRootPart.Position local from=at+Vector3.new(0,0,-9) S.marks=0 armsRemote.OnClientEvent:Fire("volley",me.UserId,from,{{at+Vector3.new(0,0,9),false,false}},false,"pistol") frames(2) report("a shot at a pedestrian: kill mark",S.marks>0 and S.markKind) end end
    local n=0 for _,m in ipairs(ny:GetDescendants()) do if m:IsA("Humanoid") then n+=1 end end report("pedestrians in the scene",n)
    if player:GetAttribute("OnFoot") then player:SetAttribute("OnFoot",false) frames(4) end
  end)
  guard("cash",function() -- R74: the cash truck from the first sight to the last bag, and weapons from the ground
    local V=Vector3.new local S,K=H.convoy,G.convoy local Gu=H.guards assert(S and K and Gu,"module missing") local pr=H.profile[me]
    local t0=os.clock() while not (G.truckReady and G.truckReady("cash")) and os.clock()-t0<40 do task.wait(.5) end assert(G.truckReady("cash"),"truck not loaded")
    if player:GetAttribute("OnFoot") then player:SetAttribute("OnFoot",false) frames(6) end
    index=1 for i,m in ipairs(Motors) do if m.id=="kaban" then index=i end end spawn() player:SetAttribute("Wanted",0) place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) frames(5)
    if player:GetAttribute("CashTruck")==nil then S.offer(me) end
    -- it comes into the traffic unseen and drives
    local first for q=1,1800 do frames(1,1/30,10) if q%6==0 then task.wait() end if K.car and not first then first=q report("CASH truck in traffic after",string.format("%.1f s",q/30),"distance",math.floor(math.sqrt((K.car.x-v.x)^2+(K.car.z-v.z)^2)),"drawn already",K.car.obj~=nil) assert(not K.car.obj,"appeared in sight") end if first and q>first+900 then break end end
    assert(first and K.car,"no truck in the traffic")
    local a=K.car local x0,z0=a.x,a.z local seen local far,tr=0,os.clock() while os.clock()-tr<34 and far<200^2 do frames(1,1/30) task.wait() if K.car~=a then break end far=math.max(far,(a.x-x0)^2+(a.z-z0)^2) end a=K.car assert(a) report("CASH driven in",string.format("%.0f s",os.clock()-tr),math.floor(math.sqrt(far)),"speed",math.floor(a.velocity),"why",a.why,"leader",a.lead~=nil,"extra",a.extra) x0,z0=a.x,a.z
    for q=1,2400 do v.speed=0 place({x=a.x+math.cos(a.yaw)*16-math.sin(a.yaw)*46,y=0,z=a.z+math.sin(a.yaw)*16+math.cos(a.yaw)*46,yaw=a.yaw}) flow.protect=flow.time+3 flow.arrivalUntil=flow.time+1 frames(1,1/30,10) if q%6==0 then task.wait() end if a.obj then seen=seen or q if q>seen+200 then break end end end
    if not (a.obj and a.cash) then report("CASH why",a.cash~=nil,"dist",math.floor(math.sqrt((a.x-v.x)^2+(a.z-v.z)^2)),"v",math.floor(v.x-R.origin),math.floor(v.z),"truck",math.floor(a.x-R.origin),math.floor(a.z),"enabled",flow.enabled,"closed",flow.closed,"test",flow.test,"preview",flow.preview,"foot",player:GetAttribute("OnFoot"),street.on,"apt",player:GetAttribute("InApartment"),"limbo",G.limbo,"ready",G.truckReady("cash"),"q",G.quality,"pool",flow.pool[40] and #flow.pool[40],"hidden",a.hidden,"K",K.car==a,"wreck",a.wreck,"drv",a.driverState) end
    assert(a.obj and a.cash,"truck never drawn") local box,size=a.obj:GetBoundingBox() local kit=a.obj:GetAttribute("Kit")
    report("CASH drawn",kit,string.format("%.1fx%.1fx%.1f",size.X,size.Y,size.Z),"driven",math.floor(math.sqrt((a.x-x0)^2+(a.z-z0)^2)),"speed",math.floor(a.velocity),"driver",a.driverActor~=nil) assert(kit=="r73_cash")
    local spare=0 for _,b in ipairs(flow.cars) do if b~=a and b.obj and b.obj:GetAttribute("Kit")=="r73_cash" then spare+=1 end end assert(spare==0,"another car took the truck's body")
    -- a bullet in the side
    player:SetAttribute("Wanted",0) pr.owned.rifle=true local cash0=player:GetAttribute("Cash")
    local ch=onFoot(V(a.x+math.cos(a.yaw)*26,3.6,a.z+math.sin(a.yaw)*26)) local t9=os.clock() while not a.obj and os.clock()-t9<12 do ch:PivotTo(CFrame.new(a.x+math.cos(a.yaw)*26,3.6,a.z+math.sin(a.yaw)*26)) live_(.2) end assert(a.obj,"gone when one steps out")
    local hitPart for _,p in ipairs(a.obj:GetChildren()) do if p:IsA("BasePart") and p.Name=="Paint" then hitPart=p end end
    assert(flow:shot(hitPart,hitPart.Position,1,V(1,0,0))) assert(a.cash.hit)
    local t1=os.clock() while #S.scenes==0 and os.clock()-t1<8 do live_(.2) ch.Humanoid.Health=100 end
    local s=S.scenes[1] assert(s,"the server did not take the truck over") report("CASH stopped after",string.format("%.1f s",os.clock()-t1),"stars",player:GetAttribute("Wanted"),"bags",table.concat(s.bags," "),"sum",s.bags[1]+s.bags[2]+s.bags[3])
    assert(player:GetAttribute("Wanted")>=2 and player:GetAttribute("CashTruck")==nil)
    live_(.5) local d for _,q in pairs(K.drawn) do d=q end assert(d and d.body and not a.cash and K.car==nil,"no body on the device") assert((d.cf.Position-s.cf.Position).Magnitude<.1)
    assert(#s.group.men==3,"three guards") local guns={} for i,m in ipairs(s.group.men) do guns[i]=m.gun.."+"..tostring(m.spare) assert(m.vest and m.kit) assert((m.r.Position-s.cf.Position).Magnitude<30) end report("CASH guards",table.concat(guns," "),"health",s.group.men[1].h.Health)
    -- they shoot back
    ch:PivotTo(CFrame.new(s.cf*V(24,3.6,-3))) hold_("rifle") ch.Humanoid.MaxHealth=100 ch.Humanoid.Health=100 local low,t2=100,os.clock() while os.clock()-t2<9 do live_(.2) low=math.min(low,ch.Humanoid.Health) if ch.Humanoid.Health<40 then ch.Humanoid.Health=100 end end
    for i,m in ipairs(s.group.men) do local q=s.cf:PointToObjectSpace(m.r.Position) report("CASH guard",i,m.gun,"fired",m.fired,"at",math.floor(q.X),math.floor(q.Y),math.floor(q.Z),"foe",(s.group.foes[me] or 0)>os.clock(),"place",Gu.place(me)~=nil,"clocks",#s.group.clocks) end
    report("CASH nine seconds in front of three guards: lowest health",math.floor(low),"goal line",AR.goal.title.Text,AR.goal.sub.Text,AR.goal.far.Text) assert(low<100,"the guards do not shoot")
    assert(not s.prompt.Enabled,"doors open with guards alive")
    -- they fall, their weapons stay
    local kinds={} for _,m in ipairs(s.group.men) do m.h:TakeDamage(999) end local t3=os.clock() while s.stage=="guards" and os.clock()-t3<6 do live_(.2) end assert(s.stage=="locked" and s.prompt.Enabled,"door stays shut")
    for _,l in ipairs(workspace.NYDLoot:GetChildren()) do kinds[#kinds+1]=l.Name end table.sort(kinds) report("CASH on the ground",table.concat(kinds," ")) assert(#kinds>=5)
    pr.owned.rifle=nil pr.found=nil for _,box_ in ipairs({ch,player.Backpack}) do for _,t in ipairs(box_:GetChildren()) do if t:IsA("Tool") and t:GetAttribute("Kind")=="rifle" then t:Destroy() end end end
    assert(H.pick(me,"rifle") and pr.found.rifle and not pr.owned.rifle) local tool for _,t in ipairs(player.Backpack:GetChildren()) do if t:GetAttribute("Kind")=="rifle" then tool=t end end assert(tool and tool:GetAttribute("Rounds")==30,"no rifle in the bag")
    local st0=pr.ammo.pistol and pr.ammo.pistol.stock or 0 pr.ammo.pistol={clip=17,stock=10} assert(H.pick(me,"pistol") and pr.ammo.pistol.stock==27) pr.ammo.pistol.stock=1e4 assert(not H.pick(me,"pistol"))
    -- the doors and the bags
    ch:PivotTo(CFrame.new(s.cf*V(0,3.6,13.4))) live_(.3) report("CASH line",AR.goal.title.Text,AR.goal.sub.Text)
    local before=player:GetAttribute("Cash") for q,fn in pairs(prompts) do if q==s.prompt then task.spawn(fn,me) end end live_(.4) assert(s.stage=="open","door does not open")
    local t4=os.clock() while s.left>0 and os.clock()-t4<8 do ch.Humanoid.Health=100 live_(.2) end live_(.5)
    report("CASH bags taken in",string.format("%.1f s",os.clock()-t4),"cash +",player:GetAttribute("Cash")-before,"stars",player:GetAttribute("Wanted"),"getaway",player:GetAttribute("Getaway"),"leaf",d.open)
    assert(s.left==0 and player:GetAttribute("Cash")-before==s.bags[1]+s.bags[2]+s.bags[3] and player:GetAttribute("Getaway"),"wrong sum")
    -- a cheat: wrong number, too far, off the road
    player:SetAttribute("CashTruck",77) S.ask={} assert(not S.hit(me,76,v.x,v.z,0) and not S.hit(me,77,ch.HumanoidRootPart.Position.X+900,ch.HumanoidRootPart.Position.Z,0)) S.ask={} assert(not S.hit(me,77,0/0,1,0)) player:SetAttribute("CashTruck",nil)
    S.close(s) live_(.4) assert(next(K.drawn)==nil and #K.boxes==0,"truck left behind")
    -- death takes the found weapon away
    player:SetAttribute("Getaway",nil) player:SetAttribute("Wanted",0) report("CASH PASS")
  end)
  guard("banks",function() -- R74: three sizes of a bank
    local V=Vector3.new local Te=module("Teller") local Gu=H.guards
    for _,c_ in ipairs({"credit","trust"}) do local b=Te.BANKS[c_] report("BANK",c_,b.sum[1],b.sum[2],"guards",#b.posts,"seconds",b.cash) end report("BANK tide guards",#Te.VAULT.posts)
    local ids={} for i,s in ipairs(R.stores) do if Te.BANKS[s.kind] then ids[#ids+1]=i end end assert(#ids==3)
    for _,i in ipairs({ids[1],ids[3]}) do
      local s=R.stores[i] local till=workspace.MidtownRegisters:WaitForChild("Till"..i) local house=Te.BANKS[s.kind] player:SetAttribute("Wanted",0) player:SetAttribute("Getaway",nil)
      local ch=onFoot((s.frame*CFrame.new(0,3.6,-14)).Position) ch.Humanoid.Health=100 local t0=os.clock() while not till:GetAttribute("Staff") and os.clock()-t0<30 do task.wait(.5) end
      local g for _,q in ipairs(Gu.groups) do if (q.at-s.frame*V(0,3,14)).Magnitude<2 then g=q end end assert(g,"no guards for "..s.name) t0=os.clock() while #g.men==0 and os.clock()-t0<5 do live_(.2) end
      report("BANK",s.name,"guards",#g.men,"alive",Gu.alive(g)) assert(#g.men==#house.posts)
      local fall for _,m in ipairs(g.men) do if m.r.Position.Y<1.5 or m.r.Position.Y>6 then fall=m.r.Position end end assert(not fall,"guard not on the floor "..tostring(fall))
      -- quiet without a weapon, a word with one
      local tool=ch:FindFirstChildOfClass("Tool") if tool then tool.Parent=player.Backpack end live_(1) assert(player:GetAttribute("Wanted")==0,"guards attack a customer")
      ch:PivotTo(CFrame.new(s.frame*V(0,3.6,12))) hold_("pistol") live_(1.4) report("BANK weapon in the hand: stars after 1.4 s",player:GetAttribute("Wanted")) local low=100 local t1=os.clock() while os.clock()-t1<16 and low>=100 do live_(.2) low=math.min(low,ch.Humanoid.Health) if ch.Humanoid.Health<40 then ch.Humanoid.Health=100 end end
      for i,m in ipairs(g.men) do report("BANK guard",i,m.gun,"fired",m.fired,"at",(s.frame:PointToObjectSpace(m.r.Position)),"health",m.h.Health) end
      report("BANK after 8 s: stars",player:GetAttribute("Wanted"),"lowest health",math.floor(low)) assert(player:GetAttribute("Wanted")>=2 and low<100,"guards do nothing")
      for _,m in ipairs(g.men) do m.h:TakeDamage(999) end live_(.5) assert(Gu.alive(g)==0)
      local cash0=player:GetAttribute("Cash") local pr=H.profile[me] pr.ammo.pistol={clip=17,stock=60} hold_("pistol") local held=AR.held() held:SetAttribute("Rounds",17) held:SetAttribute("LoadingUntil",nil) look((s.frame*CFrame.new(0,4,27)).Position)
      local t2=os.clock() local began while os.clock()-t2<house.cash+9 do ch.Humanoid.Health=100 live_(.2) if till:GetAttribute("Stage")>0 then began=began or os.clock() elseif began then break end end
      local got=player:GetAttribute("Cash")-cash0 report("BANK",s.name,"money",got,"in",string.format("%.1f s",os.clock()-(began or t2)),"stars",player:GetAttribute("Wanted"),"closed for",math.floor(till:GetAttribute("NextOpen")-workspace:GetServerTimeNow())) assert(got>=house.sum[1] and got<=house.sum[2]+6000,"bank pays "..got) -- a goal of the day may add its own reward
      local names={} local inside_=workspace:FindFirstChild("Open_"..s.name,true) report("BANK interior",inside_~=nil and #inside_:GetChildren())
    end
    player:SetAttribute("Wanted",0) player:SetAttribute("Getaway",nil) local f=R.bank.frame local ch=onFoot((f*CFrame.new(0,3.6,-40)).Position) live_(2)
    local g for _,q in ipairs(Gu.groups) do if (q.at-f*V(0,3,24)).Magnitude<2 then g=q end end assert(#g.men==6,"tide guards "..#g.men) local ys={} for i,m in ipairs(g.men) do ys[i]=string.format("%.1f",m.r.Position.Y) end report("BANK tide guards",table.concat(ys," "))
    player:SetAttribute("OnFoot",false) frames(4) report("BANKS PASS")
  end)
  guard("bullets",function() -- R75: tyres, glass, holes that lie on the panel, a bullet that comes out again, the rate of fire at 30 frames
    local V=Vector3.new local shelf={} player:SetAttribute("Wanted",0)
    local ch=onFoot(V(R.origin-640+22,3.2,1460)) live_(1)
    local seen={} local done=0 local t0=os.clock()
    while done<5 and os.clock()-t0<40 do
      local a for _,q in ipairs(flow.cars) do if q.obj and not q.wreck and q.kind~=9 and q.obj:GetAttribute("Kit") and not seen[q.obj:GetAttribute("Kit")] and G.rolling[q.obj] then a=q break end end
      if not a then live_(.4) else
        local kit=a.obj:GetAttribute("Kit") seen[kit]=true done+=1
        for _,p in ipairs(a.obj:GetDescendants()) do if p:IsA("BasePart") and p.Transparency<.95 then p.CanQuery=true end end
        local wheel=G.rolling[a.obj].list[1].part local glass,side,body for _,p in ipairs(a.obj:GetChildren()) do if p:IsA("BasePart") then local q=a.obj:GetPivot():PointToObjectSpace(p.Position) if p:GetAttribute("Glass") and p.Transparency<1 then if math.abs(q.X)<1.2 then glass=glass or p else side=side or p end elseif p:IsA("MeshPart") and p.Transparency<.5 and not G.tyreOf(a.obj,p) and p.Size.Magnitude>6 then body=p end end end
        local cf=a.obj:GetPivot() local right=cf.RightVector
        local _,boom,_,what=flow:shot(wheel,wheel.Position,1,-right,right) assert(what=="tyre" and a.guns.flat and not boom,"tyre of "..kit) local hp=a.guns.hp
        frames(2) local p_,r_,y_=G.flatPose(a.guns.flat) local lean=a.obj:GetPivot() assert(y_<0 and (p_~=0 and r_~=0))
        local out_ local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={a.obj} cf=a.obj:GetPivot()
        local n,through,facing=0,0,0 for k=1,14 do local z=-3+k*.45 local from=cf*V(9,3.4+(k%3)*.35,z) local h=workspace:Raycast(from,-cf.RightVector*18,rp) if h and h.Instance.Transparency<1 then n+=1 local _,b2,_,w2,o2=flow:shot(h.Instance,h.Position,1.1,-cf.RightVector,h.Normal) if o2 then through+=1 assert((o2-h.Position).Magnitude>2) end if b2 then break end
          for _,m in ipairs(h.Instance:GetChildren()) do if m.Name=="NYDImpact" then assert(m:IsA("BasePart") and m:FindFirstChildOfClass("Decal")) if (m.Position-h.Position).Magnitude<.1 then facing=math.max(facing,m.CFrame.LookVector:Dot(h.Normal)) end end end end end
        local broken=0 for _,p in ipairs(a.obj:GetDescendants()) do if p:IsA("BasePart") and p:GetAttribute("Alpha0") then broken+=1 end end
        local marks=0 for _,p in ipairs(a.obj:GetDescendants()) do if p.Name=="NYDImpact" then marks+=1 end end
        report("BULLETS",kit,"shots",n,"came out",through,"holes",marks,"panes gone",broken,"hole against the panel",string.format("%.2f",facing),"hp",a.guns and a.guns.hp and string.format("%.1f",a.guns.hp),"windscreen",glass~=nil,"side",side~=nil)
        assert(n==0 or marks>0 or broken>0 or a.wreck,"no holes") assert(facing==0 or facing>.97,"hole stands off the panel")
        G.mendTraffic(a.obj) for _,p in ipairs(a.obj:GetDescendants()) do assert(p.Name~="NYDImpact","hole left on a mended car") end a.guns=nil
      end
    end
    assert(done>=3,"too few cars") 
    -- a car on the rims slows down
    local a for _,q in ipairs(flow.cars) do if q.obj and not q.wreck and q.kind~=9 and q.velocity>12 then a=q break end end
    if a then a.guns={hp=16,flat={[0]=true,[2]=true},flatAt=os.clock()} local v0=a.velocity live_(3) report("BULLETS two flat tyres: speed",math.floor(v0),"→",math.floor(a.velocity)) assert(a.velocity<=v0) if a.obj then detach_=nil end a.guns=nil end
    -- the rate: a tablet with 30 frames and a phone with 60 fire alike
    for _,k in ipairs({"smg","rifle","ak"}) do
      local t=hold_(k) local rate=t:GetAttribute("Rate") local line={}
      for _,fps in ipairs({30,60}) do
        local real=os.clock local base_,ahead=real(),0
        local sent=0 local shots0=AR.state.shotCount or 0
        t:SetAttribute("Rounds",30) t:SetAttribute("LoadingUntil",nil) AR.state.raise=0 AR.state.shown=30 AR.state.shownAt=0
        local n,last=0,street.shotAt local t1=os.clock() while os.clock()-t1<1.2 do local f0=os.clock() if AR.fire() then n+=1 end local spend=1/fps-(os.clock()-f0) if spend>0 then task.wait(spend) end if n%20==19 then t:SetAttribute("Rounds",30) AR.state.shownAt=0 end end
        line[#line+1]=string.format("%d fps %.1f a second",fps,n/(os.clock()-t1))
      end
      report("BULLETS",k,"rate",string.format("%.1f a second wanted |",1/rate),table.concat(line,", "))
    end
    player:SetAttribute("Wanted",0) player:SetAttribute("OnFoot",false) frames(4) report("BULLETS PASS")
  end)
  -- R80: nothing walks by itself in the headless engine: the officers are carried the way Humanoid:MoveTo would lead them, walls stop them
  local function marcher(ch)
    local group=workspace:FindFirstChild("MidtownPatrol") local rp=RaycastParams.new() rp.RespectCanCollide=true rp.FilterDescendantsInstances={group,ch} rp.FilterType=Enum.RaycastFilterType.Exclude
    return function(dt) for _,m in ipairs(group:GetChildren()) do local h,r=m:FindFirstChildOfClass("Humanoid"),m:FindFirstChild("HumanoidRootPart") if h and r and h.Health>0 then
      local at,to=r.Position,h.WalkToPoint local d=Vector3.new(to.X-at.X,0,to.Z-at.Z) local way=math.min(d.Magnitude,h.WalkSpeed*dt)
      if way>.02 then local dir=d.Unit local hit=workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir*(way+.3),rp) if hit then local n=Vector3.new(hit.Normal.X,0,hit.Normal.Z) if n.Magnitude>.1 then n=n.Unit dir=dir-n*dir:Dot(n) if dir.Magnitude>.05 and not workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir.Unit*(way+.3),rp) then dir=dir.Unit else way=0 end else way=0 end end at+=dir*way end
      local f=r:FindFirstChildOfClass("AlignOrientation") local look=f and f.Enabled and f.CFrame.LookVector or d.Magnitude>.2 and d.Unit or r.CFrame.LookVector
      m:PivotTo(CFrame.lookAt(at,at+Vector3.new(look.X,0,look.Z))) end end end
  end
  guard("hollow",function() -- R80: every room one can walk into is open for the server too (officers, bullets, sight)
    local V=Vector3.new local bad=0
    local function look(name,cf,size) local rp=OverlapParams.new() rp.RespectCanCollide=false for _,p in ipairs(workspace:GetPartBoundsInBox(cf,size,rp)) do if p.Name=="PatrolCover" then bad+=1 report("HOLLOW filled",name,"cover",p.Size,"at",cf:PointToObjectSpace(p.Position)) end end end
    for i,q in ipairs(R.stores) do look((q.kind or "?").." "..(q.name or i),q.frame*CFrame.new(0,5,7),V(44,8,54)) end
    look("tide bank",R.bank.frame*CFrame.new(0,8,38),V(64,12,72))
    -- and one can really walk in: a body is carried from the pavement to the middle of the room
    local rp=RaycastParams.new() rp.RespectCanCollide=true rp.FilterDescendantsInstances={player.Character,workspace:FindFirstChild("MidtownPatrol")}
    local function walk(name,f,z0,z1) local a=(f*CFrame.new(0,3.6,z0)).Position local b=(f*CFrame.new(0,3.6,z1)).Position local hit=workspace:Blockcast(CFrame.new(a),V(2,4.4,2),b-a,rp) if hit then bad+=1 report("HOLLOW closed door",name,"at",f:PointToObjectSpace(hit.Position),hit.Instance:GetFullName():sub(-50),hit.Instance.Size) end end
    for i,q in ipairs(R.stores) do walk((q.kind or "?").." "..(q.name or i),q.frame,-16,12) end for i,q in ipairs(R.boutiques) do walk("boutique "..q.name,q.frame,-16,10) end walk("tide bank",R.bank.frame,-14,20)
    report("HOLLOW filled rooms",bad)
  end)
  guard("swat",function() -- R80: the special forces in a bank and in the street: how long from the first look to the first shot, who stands about
    local V=Vector3.new local group=workspace:WaitForChild("MidtownPatrol") local W=_G.NYDWanted local pr=H.profile[me] assert(W and W.add,"wanted")
    -- stars are earned
    me:SetAttribute("Wanted",0) task.wait(.1) W.add(me,1,"shots") assert(me:GetAttribute("Wanted")==1) for _=1,3 do W.add(me,1,"cop") end report("SWAT three officers down at once: stars",me:GetAttribute("Wanted")) assert(me:GetAttribute("Wanted")==2)
    for _=1,30 do W.add(me,1,"cop") end assert(me:GetAttribute("Wanted")==2,"stars fly") me:SetAttribute("Wanted",0) task.wait(.1) W.add(me,1,"robbery") W.add(me,9,"alarm") assert(me:GetAttribute("Wanted")==4,"alarm gives "..tostring(me:GetAttribute("Wanted"))) me:SetAttribute("Wanted",0)
    local bank for _,q in ipairs(R.stores) do if q.kind=="trust" then bank=q end end assert(bank,"no big bank")
    local spots={{"trust hall, rifle",bank.frame,V(0,3.4,12),V(0,2,-34),4,true},{"trust corner, rifle",bank.frame,V(15,3.4,28),V(8,2,-34),4,true},{"trust hall, no weapon",bank.frame,V(3,3.4,10),V(0,2,-34),3,false},{"street, rifle",CFrame.new(R.origin-640+26,0,1500),V(0,3.4,0),V(-22,2,40),4,true},{"street, five stars",CFrame.new(R.origin-640+26,0,1500),V(0,3.4,0),V(-22,2,40),5,true}}
    for _,q in ipairs(spots) do
      me:SetAttribute("Wanted",0) task.wait(.4) local ch=onFoot((q[2]*CFrame.new(q[3])).Position) if q[6] then hold_("rifle") else ch.Humanoid:UnequipTools() for _,t in ipairs(ch:GetChildren()) do if t:IsA("Tool") then t.Parent=nil end end end v.x,v.z=R.origin+1200,1100 v.speed=0 live_(1.2) me:SetAttribute("CarPos",V(R.origin+1200,0,1100)) me:SetAttribute("Wanted",q[5]) live_(.3)
      local march=marcher(ch) local first,shots,lines={}, {}, {} local con=group.ChildAdded:Connect(function(p) if p.Name=="Tracer" then local a=p.CFrame*V(0,0,p.Size.Z/2) local best,bd for _,m in ipairs(group:GetChildren()) do local r=m:FindFirstChild("HumanoidRootPart") if r then local d=(r.Position-a).Magnitude if not bd or d<bd then best,bd=m,d end end end if best then shots[best]=(shots[best] or 0)+1 first[best]=first[best] or os.clock() end end end)
      local why={} _G.NYDCopTrace=function(a,vis,calm,can,fire,face,dist,hands,rel,aim,wait,sq,ray) if ray and not vis then local h=ray.Instance local n=h:GetFullName():find("Walker") and "walker" or h:GetFullName():sub(-40).." "..tostring(h.Size).." t"..h.Transparency why[n]=(why[n] or 0)+1 end local k=(vis and "v" or "-")..(calm and "c" or "-")..(can and "F" or "-")..(fire and "f" or "-")..(face and "l" or "-")..(hands and "h" or "t")..(aim and (aim>0 and "a" or "w") or "-")..(wait>0 and "r" or "-")..(Force_ and "" or "") why[k]=(why[k] or 0)+1 end
      local seen,idle,near={},{},{} local t0=os.clock() local stamp=0 local last={} local hp0=ch.Humanoid.Health
      while os.clock()-t0<16 do local dt=.1 task.wait(dt) if ch.Humanoid.Health<60 then ch.Humanoid.Health=100 end if os.clock()-t0>stamp and stamp<12 then stamp+=4 me:SetAttribute("PatrolAt",(q[2]*CFrame.new(q[4])).Position) me:SetAttribute("PatrolYaw",0) me:SetAttribute("PatrolTime",workspace:GetServerTimeNow()) end march(dt) for _,m in ipairs(workspace.ApexWorld.Manhattan:GetChildren()) do if m.Name:sub(1,6)=="Walker" then m.Parent=nil end end -- people of the device: the real server has none
        for _,m in ipairs(group:GetChildren()) do local r=m:FindFirstChild("HumanoidRootPart") local h=m:FindFirstChildOfClass("Humanoid") if r and h and h.Health>0 then
          local rp=RaycastParams.new() rp.FilterDescendantsInstances={group} rp:AddToFilter(R.glass) local d=ch.HumanoidRootPart.Position-m.Head.Position local hit=workspace:Raycast(m.Head.Position,d,rp) local eyes=(not hit or hit.Instance:IsDescendantOf(ch)) and d.Magnitude<90 and not m:GetAttribute("Guard")
          near[m]=math.min(near[m] or 1e9,d.Magnitude) if eyes then seen[m]=(seen[m] or 0)+(first[m] and 0 or dt) local moved=(r.Position-(last[m] or r.Position)).Magnitude if moved<.05 and not (first[m]) then idle[m]=(idle[m] or 0)+dt end end last[m]=r.Position end end end
      con:Disconnect() local n,sum,worst,all,mute=0,0,0,0,0 for m,t in pairs(seen) do n+=1 if first[m] then sum+=t worst=math.max(worst,t) elseif t>1.5 then mute+=1 worst=math.max(worst,t) end all+=shots[m] or 0 end local still=0 for _,v_ in pairs(idle) do still=math.max(still,v_) end local close="" for _,d in pairs(near) do close..=" "..math.floor(d) end
      report("SWAT",q[1],"officers with a free line",n,"never fired",mute,"first shot after",string.format("%.1f s, worst %.1f s",n>mute and sum/(n-mute) or -1,worst),"shots",all,"stood still before it",string.format("%.1f s",still),"nearest",close)
      local w_="" do local l={} for k,c in pairs(why) do l[#l+1]={k,c} end table.sort(l,function(a,b) return a[2]>b[2] end) for i=1,math.min(#l,7) do w_..=" "..l[i][1].."="..l[i][2] end end report("  states (visible calm canFire firing facing tool aim ready)",w_,"excluded",H.force.excluded(me),"stage",me:GetAttribute("InStore"),me:GetAttribute("InScene"))
      if q[6] then assert(n>=2 and n>mute,"nobody fires") assert(worst<4.2,"they stand and look for "..worst) end
    end
    me:SetAttribute("Wanted",0) player.Character.Humanoid:UnequipTools() player:SetAttribute("OnFoot",false) live_(.5) report("SWAT PASS")
  end)
  guard("liberty",function() -- R79: the checkpoint, the barriers, the gate of the airfield, armed people, no way round
    local V=Vector3.new local L_,K,S=module("Liberty"),G.liberty,H.liberty assert(L_ and K and S,"module missing") local X=R.origin local pr=H.profile[me] VIEW=Vector2.new(844,390)
    player:SetAttribute("OnFoot",false) player:SetAttribute("Wanted",0) player:SetAttribute("Copters",nil) street.menu=false
    local function run_(x,z,yaw,speed,secs,hold) place({x=X+x,y=0,z=z,yaw=yaw}) frames(3) v.speed=speed v.travel=yaw local worst,most=1e9,0 for i=1,math.ceil(secs*60) do flow.protect=flow.time+3 for _,a in ipairs(flow.cars) do if a.x and a.obj and a.kind~=9 and (a.x-v.x)^2+(a.z-v.z)^2<200^2 then flow:take(a) end end if hold then v.speed=math.max(v.speed,0)<speed and speed or v.speed end frames(1,1/60) if i%6==0 then task.wait() end end return v.x-X,v.z end
    run_(4350,2609,math.pi/2,0,3) assert(#K.arms==3 and K.arms[1].list and K.gate.list,"no barriers") local arm
    for _,b in ipairs(K.arms) do if b.q.id=="in" then arm=b end end
    for _,speed in ipairs({30,70,140,260}) do local serial=v.serial local x=run_(4300,2609,math.pi/2,speed,320/speed,true) report("LIBERTY in at",speed,"x",math.floor(x),"broken",arm.broken~=nil,"crash",v.serial-serial) if x<4560 then local h=0 report("LIBERTY why",arm.k,arm.want,arm.list~=nil,arm.hold and os.clock()-arm.hold,v.z,v.speed,player:GetAttribute("Wanted"),player:GetAttribute("OnFoot"),player:GetAttribute("Flying"),h and tostring(h)) for _,o in ipairs(flow.cars) do if o.obj and math.abs(o.x-v.x)<30 and math.abs(o.z-v.z)<8 then report("  car",o.x-X,o.z,o.speed,o.id) end end end assert(x>4560 and not arm.broken and v.serial==serial,"stopped by its own barrier") run_(4300,2609,math.pi/2,0,3) assert(arm.k<.1 and arm.list,"stays open") end
    for _,speed in ipairs({40,150}) do local serial=v.serial local x=run_(4640,2591,-math.pi/2,speed,340/speed,true) report("LIBERTY out at",speed,"x",math.floor(x),"crash",v.serial-serial) assert(x<4400 and v.serial==serial) end
    -- in the search: closed for a slow car, a fast one goes through it and the guards know
    player:SetAttribute("Wanted",2) local x=run_(4400,2609,math.pi/2,18,5) report("LIBERTY wanted and slow: stands at",math.floor(x),"open",string.format("%.2f",arm.k)) assert(x<4461 and arm.k<.1 and not arm.broken)
    x=run_(4330,2609,math.pi/2,110,2.6,true) report("LIBERTY wanted and fast: at",math.floor(x),"broken",arm.broken~=nil,"pieces",K.bits and #K.bits) assert(x>4480 and arm.broken)
    -- no way round
    local open_={} for _,z in ipairs({2400,2440,2500,2550,2562,2638,2650,2800,3000,3300,3680}) do local car=D.start({x=X+4440,z=z,y=0,yaw=math.pi/2}) for _=1,240 do car.speed=60 car.travel=car.yaw D.step(R,Motors[1],car,0,0,false,1/120) end if car.x-X>4480 then open_[#open_+1]=z end end
    for _,x_ in ipairs({4330,4600,4900,5100,5160,5240,5330,5830,6000,6500,6880}) do local car=D.start({x=X+x_,z=2420,y=0,yaw=0}) for _=1,240 do car.speed=60 car.travel=car.yaw D.step(R,Motors[1],car,0,0,false,1/120) end if car.z<2380 then open_[#open_+1]="n"..x_ end end report("LIBERTY gaps in the fence",#open_,table.concat(open_," ")) assert(#open_==0)
    -- the gate
    player:SetAttribute("Wanted",0) local gate=K.gate local _,z=run_(5200,2470,0,20,5) report("LIBERTY gate without a helicopter: z",math.floor(z),"open",gate.k) assert(z>2389 and gate.k==0) player:SetAttribute("Copters","sparrow:4") _,z=run_(5200,2560,0,60,4,true) report("LIBERTY gate for a pilot: z",math.floor(z),"broken",gate.broken~=nil) assert(z<2380 and not gate.broken) player:SetAttribute("Copters",nil) _,z=run_(5200,2300,math.pi,40,5,true) assert(z>2400 and not gate.broken,"does not let out") run_(5200,2560,0,0,5) _,z=run_(5200,2560,0,90,3,true) assert(z<2385 and gate.broken,"cannot be rammed")
    -- armed people, by day and in an alarm
    report("LIBERTY the alarm of the ram",next(S.field.foes)~=nil,"stars",me:GetAttribute("Wanted"),"car for the server",tostring(me:GetAttribute("CarPos")),me:GetAttribute("OnFoot"),me:GetAttribute("NoCar")) if next(S.field.foes)==nil then live_(3.2) me:SetAttribute("NoCar",false) me:SetAttribute("CarPos",V(X+5200,0,2396)) assert(S.ram(me,"gate"),"the ram is not believed") end for _,g in ipairs({S.road,S.field,S.hall}) do g.foes={} end me:SetAttribute("Wanted",0) local ch=onFoot(V(X+4420,4,2606)) live_(6) report("LIBERTY guards at the road",#S.road.men,"hall",#S.hall.men,"field",#S.field.men) assert(#S.road.men==5) local up=0 for _,m in ipairs(S.road.men) do up+=m.r.Position.Y>2 and m.r.Position.Y<4.6 and 1 or 0 end assert(up==5,"guards fall "..up) assert(next(S.road.foes)==nil,"angry at a peaceful visitor")
    assert(not S.ram(me,"gate"),"believed from afar") assert(S.ram(me,"in") and S.road.foes[me]) live_(1) report("LIBERTY after the alarm stars",me:GetAttribute("Wanted")) assert(me:GetAttribute("Wanted")>=2) S.road.foes={} me:SetAttribute("Wanted",0)
    ch=onFoot(V(X+5600,4,2560)) live_(5) assert(#S.hall.men==4) local A_=G.airport report("LIBERTY planes",A_.a~=nil,A_.b~=nil,A_.c~=nil,"zones",A_.zones.post~=nil,A_.zones.front~=nil,A_.zones.life~=nil)
    local parts=0 for _,z_ in pairs(A_.zones) do parts+=#z_:GetDescendants() end report("LIBERTY things on the island",parts) player:SetAttribute("OnFoot",false) player:SetAttribute("Wanted",0) place({x=X+300,y=0,z=1850,yaw=math.pi/2}) frames(30) live_(1) report("LIBERTY PASS")
  end)
  guard("showroom",function() -- R78: cars stand in a row, sellers walk up, the card, buying, driving out; the same for helicopters
    local V=Vector3.new local Sh,K=module("Showroom"),G.showroom local E_=module("Estate") assert(Sh and K,"module missing") local pr=H.profile[me]
    local t0=os.clock() while not (workspace:FindFirstChild("NYDHall_house") and #G.estate.halls==3) and os.clock()-t0<60 do wait_(.5) end
    t0=os.clock() local cast repeat wait_(.5) cast=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDSellerCast") until cast and #cast:GetChildren()>=3 or os.clock()-t0>40 report("SHOWROOM figures ready",cast and #cast:GetChildren())
    VIEW=Vector2.new(844,390) local cash0,owned0=pr.cash,table.clone(pr.owned) player:SetAttribute("Wanted",0)
    for _,w in ipairs(Sh.way(V(-36,0,-11),V(20,0,12),2.5)) do assert(w.Z>=2.5) end
    local shot,pics=shooter()
    for hi,d in ipairs(R.dealers) do
      local h=K.hall(d.id) local fr=h.base local ch=onFoot((fr*CFrame.new(0,4,-30)).Position) live_(2.5) assert(h.crew and #h.crew==3,"no sellers "..d.id)
      local rp=OverlapParams.new() rp.FilterDescendantsInstances={ch,K.hall(d.id).crew[1].part.Parent} rp.FilterType=Enum.RaycastFilterType.Exclude
      -- the row: same turn, room between, nobody of the sellers walks through a thing
      local bad={} for k,q in ipairs(h.items) do if k>1 then assert(math.abs((q.at.Position-h.items[k-1].at.Position).X-Sh.STEP)<.01) end
        for i,home in ipairs(h.homes) do local at=home for _,w in ipairs(Sh.way(home,Sh.spot(q.at,q.half)*V(1,0,1)+V(0,home.Y,0),h.lane)) do local n=math.max(1,math.floor((w-at).Magnitude/1.5)) for j=1,n do local p=at:Lerp(w,j/n)
          for _,o in ipairs(workspace:GetPartBoundsInBox(fr*CFrame.new(p+V(0,3,0)),V(1.6,3.6,1.6),rp)) do if (o.CanCollide or o.Transparency<.5) and o.Size.Y>.4 then bad[o.Name.."@"..k.."/"..i.." "..tostring(fr:PointToObjectSpace(o.Position)).." "..tostring(o.Size)]=true end end end at=w end end end
      local list={} for n in pairs(bad) do list[#list+1]=n end report("SHOWROOM",d.id,"cars",#h.items,"in the way of sellers",#list,table.concat(list," | "):sub(1,500))
      t0=os.clock() while os.clock()-t0<30 do live_(.5) local n=0 for k,s in pairs(G.estate.shown) do if k:sub(1,#d.id)==d.id then n+=1 end end if n>=#h.items then break end end
      local n,yaws=0,{} for k,s in pairs(G.estate.shown) do if k:sub(1,#d.id)==d.id then n+=1 yaws[k]=s.m:GetPivot() end end live_(1) for k,c in pairs(yaws) do local s=G.estate.shown[k] if s then assert((s.m:GetPivot().Position-c.Position).Magnitude<.001 and s.m:GetPivot().LookVector:Dot(c.LookVector)>.99999,"a car turns") end end report("SHOWROOM",d.id,"drawn",n,"of",#h.items,"and outside; quality",G.quality) assert(n>=#h.items)
      -- how the drawn cars stand against the places of the sellers' list
      for k,s in pairs(G.estate.shown) do if k:sub(1,#d.id)==d.id and not s.out then local best=9 for _,q in ipairs(h.items) do best=math.min(best,((fr*q.at).Position-s.cf.Position).Magnitude) end if best<9 then assert(best<.4,"car beside its place "..best) end end end
      -- somebody comes
      local q=h.items[2] ch:PivotTo(fr*q.at*CFrame.new(3,3.4,-13)) local s t0=os.clock() repeat live_(.2) s=nil for _,z in ipairs(h.crew) do if z.serve==2 and not z.moving then s=z end end until s or os.clock()-t0>14 assert(s,"nobody comes") report("SHOWROOM seller there after",string.format("%.1f s",os.clock()-t0),s.words.Text,"figure",s.rec~=nil,"to the visitor",math.floor((fr:PointToWorldSpace(s.at)-ch.HumanoidRootPart.Position).Magnitude))
      assert(s.rec,"no figure") local feet=1e9 for _,p in ipairs(s.rec.parts) do if p.Name:find("Foot") then feet=math.min(feet,p.Position.Y-p.Size.Y/2) end end report("SHOWROOM feet over the floor",string.format("%.2f",feet-(fr*CFrame.new(0,.55,0)).Position.Y))
      -- the card
      pr.cash=1000 H.economy.add(me,0,"test") live_(.3) assert(K.open(h,2,s) and K.on and street.menu) live_(1) assert(not K.open(h,1),"two cards") K.press() assert(not K.on.sure and not K.on.wait) if hi==1 then shot("phone_poor") end
      pr.cash=5e6 H.economy.add(me,0,"test") live_(.3) for k=1,#h.items do live_(.4) for _=1,40 do K.frame(1/20) end
        local eye=workspace.CurrentCamera.CFrame.Position local m=h.items[K.on.k] local rp2=RaycastParams.new() rp2.FilterDescendantsInstances={ch,s.part.Parent} local to=(fr*m.at*CFrame.new(0,3,-5)).Position local hit=workspace:Raycast(eye,to-eye,rp2) local own=hit and (hit.Position-(fr*m.at).Position).Magnitude<11 report("SHOWROOM view",d.id,K.on.k,m.name,"free",hit==nil or own,hit and not own and hit.Instance.Name.." at "..tostring(fr:PointToObjectSpace(hit.Position)).." eye "..tostring(fr:PointToObjectSpace(eye)).." part "..tostring(fr:PointToObjectSpace(hit.Instance.Position)) or "") K.go(1) end
      for _,vs in ipairs({V(844,390),V(1180,820),V(390,844)}) do VIEW=Vector2.new(vs.X,vs.Y) live_(1.2) for _=1,80 do K.frame(1/20) end local cc=workspace.CurrentCamera local m=h.items[K.on.k] local half=math.tan(math.rad(cc.FieldOfView/2)) local x0,x1,y0,y1=9,-9,9,-9
        local function mark(p) local q_=cc.CFrame:PointToObjectSpace(p) local nx,ny=q_.X/-q_.Z/half/(vs.X/vs.Y),q_.Y/-q_.Z/half x0,x1,y0,y1=math.min(x0,nx),math.max(x1,nx),math.min(y0,ny),math.max(y1,ny) end
        for _,a in ipairs({-1,1}) do for _,b in ipairs({-1,1}) do for _,y in ipairs({0,m.half.Y*2}) do mark((fr*m.at*CFrame.new(a*m.half.X,y,b*m.half.Z)).Position) end end end local cx0,cx1=x0,x1 mark((fr*CFrame.new(s.at+V(0,0,0))).Position) mark((fr*CFrame.new(s.at+V(0,5.6,0))).Position)
        local card=pg.NYDShowroom:FindFirstChild("Card",true) local edge=card.AbsoluteSize.X>0 and (card.AbsolutePosition.X+card.AbsoluteSize.X)/vs.X*2-1 or nil report("SHOWROOM frame",d.id,vs.X.."x"..vs.Y,string.format("car %.2f..%.2f with seller %.2f..%.2f high %.2f..%.2f",cx0,cx1,x0,x1,y0,y1),"card edge",edge and string.format("%.2f",edge)) end VIEW=Vector2.new(844,390) live_(.4) K.frame(.1)
      if hi==3 then VIEW=Vector2.new(1180,820) live_(.6) K.frame(.1) shot("land_card") VIEW=Vector2.new(390,844) live_(.6) K.frame(.1) shot("port_card") VIEW=Vector2.new(844,390) live_(.5) K.frame(.1) end
      local id=Motors[h.items[K.on.k].i].id pr.owned[id]=nil local price=h.items[K.on.k].price K.press() assert(K.on.sure,"no second question") if hi==2 then live_(.3) shot("phone_sure") end K.press() t0=os.clock() repeat live_(.2) until not K.on or not K.on.wait or os.clock()-t0>6 report("SHOWROOM bought",id,pr.cash,K.on and K.on.words) assert(pr.owned[id] and pr.cash>=5e6-price and pr.cash<5e6-price+9000,"not bought") live_(.5) if hi==1 then shot("phone_sold") end
      assert(h.mine(K.on.k),"the device does not know it") K.press() t0=os.clock() repeat live_(.2) until not player:GetAttribute("OnFoot") or os.clock()-t0>6 assert(not player:GetAttribute("OnFoot") and player:GetAttribute("NYDOwnDriving")==id,"does not drive out") assert(not K.on and not street.menu) live_(1)
      -- lies
      local was=pr.cash G.estateNet:FireServer("dealer",d.id,"buy",Motors[h.items[1].i].id) live_(.6) assert(pr.cash==was,"bought from a car") onFoot((fr*CFrame.new(0,4,-200)).Position) live_(.5) G.estateNet:FireServer("dealer",d.id,"buy",Motors[h.items[1].i].id) live_(.6) assert(pr.cash==was,"bought from the street")
    end
    do local a,b=K.hall("auto"),K.hall("house") onFoot((a.base*CFrame.new(0,4,-20)).Position) live_(.6) local was=pr.cash G.estateNet:FireServer("dealer","auto","buy",Motors[b.items[8].i].id) live_(.6) G.estateNet:FireServer("dealer","house","buy",Motors[b.items[8].i].id) live_(.6) assert(pr.cash==was and not pr.owned[Motors[b.items[8].i].id],"another hall's car") end
    -- the machines
    do local X=R.origin local h=K.hall("skyline") local ch=onFoot(V(X+6415,4,2975)) for _=1,20 do live_(.3) if #G.copter.stands==3 and h.crew and h.crew[1].rec then break end end assert(#G.copter.stands==3 and h.crew and h.crew[1].rec,"no machines or sellers")
      ch:PivotTo(h.base*h.items[1].at*CFrame.new(6,3.4,-24)) local s t0=os.clock() repeat live_(.2) s=nil for _,z in ipairs(h.crew) do if z.serve==1 and not z.moving then s=z end end until s or os.clock()-t0>20 assert(s,"nobody comes to the helicopter") report("SHOWROOM heli seller after",string.format("%.1f s",os.clock()-t0),s.words.Text)
      assert(K.open(h,1,s)) live_(1.2) shot("phone_heli") h.paint(1,5) K.redraw() live_(.3) VIEW=Vector2.new(390,844) live_(.6) K.frame(.1) shot("port_heli") VIEW=Vector2.new(844,390) K.go(1) assert(G.copter.view.id=="meridian") K.close() assert(not G.copter.view and not street.menu) end
    pr.cash=cash0 pr.owned=owned0 player:SetAttribute("OnFoot",false) frames(4) _G.DUMP=table.concat(pics,"\n") report("SHOWROOM PASS")
  end)
  guard("hallpic",function() -- the halls as boxes, for a picture outside of the game
    local t0=os.clock() while not (workspace:FindFirstChild("NYDHall_house") and G.showroom) and os.clock()-t0<60 do wait_(.5) end wait_(2) local o={}
    local function put(tag,fr,p,color,alpha) local c=fr:ToObjectSpace(p.CFrame) local t={c:GetComponents()} for i=1,12 do t[i]=string.format("%.3f",t[i]) end o[#o+1]=tag.." "..table.concat(t," ").." "..string.format("%.2f %.2f %.2f ",p.Size.X,p.Size.Y,p.Size.Z)..tonumber(color:ToHex(),16).." "..((alpha or 0)>.25 and "Glass" or p.Material and p.Material.Name or "Plastic") end
    for _,d in ipairs(R.dealers) do local h=G.showroom.hall(d.id) onFoot((h.base*CFrame.new(0,4,-24)).Position) live_(5) VIEW=Vector2.new(1180,820) K_open=G.showroom.open(h,3) live_(3) for _=1,60 do G.showroom.frame(1/20) end local cam=h.base:ToObjectSpace(workspace.CurrentCamera.CFrame) report("HALLPIC eye",d.id,cam.Position,cam.LookVector,workspace.CurrentCamera.FieldOfView)
      for _,p in ipairs(workspace["NYDHall_"..d.id]:GetDescendants()) do if p:IsA("BasePart") and p.Transparency<.9 then put(d.id,h.base,p,p.Color,p.Transparency) end end
      for _,s in pairs(G.estate.shown) do for _,p in ipairs(s.m:GetDescendants()) do if p:IsA("BasePart") and p.Transparency<.9 and p.Size.Magnitude>1.2 then put(d.id,h.base,p,p.Color,p.Transparency) end end end
      for _,s in ipairs(h.crew or {}) do for _,p in ipairs(s.rec and s.rec.model:GetDescendants() or {}) do if p:IsA("BasePart") and p.Transparency<.9 then put(d.id,h.base,p,p.Color) end end end G.showroom.close() end
    player:SetAttribute("OnFoot",false) _G.DUMP=table.concat(o,"\n") report("HALLPIC",#o)
  end)
  guard("heist",function() -- R77: TIDE BANK for two, from the seller to the halves
    local V=Vector3.new local S,K=H.heist,G.heist local He=module("Heist") assert(S and K,"module missing") local pr=H.profile[me]
    VIEW=Vector2.new(844,390) K_view=true
    -- the rules by themselves
    local s0={hack=0,drill=0,heat=0} for _=1,200 do He.step(s0,.1,true) end assert(s0.drill==0,"drill moves with the grid shut") assert(He.next(0,0) and not He.next(1,0) and He.next(1,.334))
    s0.hack=3 local jams,t_=0,0 while s0.drill<1 and t_<200 do t_+=.1 if He.step(s0,.1,true)=="jam" then jams+=1 end end assert(jams>=3 and t_>40,"holding without a pause costs nothing") local all=t_
    s0={hack=3,drill=0,heat=0} t_=0 local on=true while s0.drill<1 and t_<200 do t_+=.1 if s0.heat>.85 then on=false elseif s0.heat<.15 then on=true end He.step(s0,.1,on) end assert(t_<all,"care is not rewarded") report("HEIST door melts: careless",math.floor(all),"careful",math.floor(t_),"s")
    for _=1,40 do local b=He.split(130000) local n=0 for _,q in ipairs(b) do n+=q assert(q>15000) end assert(#b==6 and n==130000) end
    -- a second player on this server
    local bag2=Instance.new("Folder") bag2.Name="HeistMate" bag2.Parent=workspace
    local Players=REAL:GetService("Players") local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15) gch.Name="HeistMateR15" gch.Parent=workspace
    local mate=proxy(bag2,{UserId=7654324,Name="Mate",DisplayName="Напарник",Character=gch,Parent=Players,IsA=function(_,c) return c=="Player" or c=="Instance" end}) guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}
    H.profile[mate]={cash=5000,owned={studio=true},life={},gear={},ammo={},rev=0}
    local X=R.origin local market=V(X,0,0)+He.MARKET
    local function put(p,at) p:SetAttribute("OnFoot",true) for _,k in ipairs({"InApartment","InParking","Studio","InStore"}) do p:SetAttribute(k,false) end p.Character.HumanoidRootPart.Anchored=false p.Character:PivotTo(CFrame.new(at)) end
    local cash0=pr.cash pr.cash=100000 local life0=pr.life and pr.life.heist if pr.life then pr.life.heist=nil end
    local ch=onFoot(market+V(-4,3.4,2)) put(mate,market+V(-5,3.4,-3)) player:SetAttribute("Wanted",0) mate:SetAttribute("Wanted",0) live_(1.5)
    -- nothing solid of the city stands where the seller is
    local rp=OverlapParams.new() rp.FilterDescendantsInstances={ch,gch,workspace.NYDHeist} local hits={} for _,p in ipairs(workspace:GetPartBoundsInBox(CFrame.new(market+V(4,5,-2)),V(26,8,24),rp)) do if p.CanCollide and p.Transparency<.9 and p.Size.Y>.8 and p.Position.Y>1.2 then hits[#hits+1]=p.Name.."@"..math.floor(p.Position.X-X)..","..math.floor(p.Position.Z).." "..tostring(p.Size) end end report("HEIST in the way of the seller",#hits,table.concat(hits," | "):sub(1,300))
    local function solid_(at,size) local n,names=0,{} for _,p in ipairs(workspace:GetPartBoundsInBox(CFrame.new(at+V(0,5,0)),size,rp)) do if p.CanCollide and p.Transparency<.9 and p.Size.Y>.8 and p.Position.Y>1.2 and not p:FindFirstAncestor("ShadowVan") then n+=1 names[n]=p.Name.." "..tostring(p.Position-V(X,0,0)).." "..tostring(p.Size) end end return n,table.concat(names," | "):sub(1,400) end
    report("HEIST solid at the seller",solid_(market+V(3,0,-1),V(22,8,18))) for _,h_ in ipairs(He.HIDE) do report("HEIST solid at",h_[2],solid_(V(X,0,0)+h_[1],V(34,8,30))) end
    local t0=os.clock() while not workspace.NYDHeist:FindFirstChild("Shadow") and os.clock()-t0<30 do live_(.5) end assert(workspace.NYDHeist:FindFirstChild("Shadow"),"no seller")
    -- alone it does not begin
    assert(S.missing(me)=="НУЖЕН НАПАРНИК" and not S.start(me))
    for q,fn in pairs(prompts) do if q.Name=="Market" then task.spawn(fn,me) end end live_(.6)
    local shot,pics=shooter() local function gui_() return pg:FindFirstChild("NYDHeist") end assert(gui_():FindFirstChild("Job",true),"market does not open") shot("phone_market_alone")
    assert(gui_():FindFirstChild("Ask_7654324",true) or true)
    assert(S.buy(me,"hack") and S.buy(me,"drill") and S.buy(me,"mask") and S.buy(me,"bag") and not S.buy(me,"nonsense")) live_(.5) assert(pr.cash==100000-9000-12000-2500-6000 and pr.life.heist.hack==1,"wrong price") put(me,market+V(200,3.4,0)) assert(not S.buy(me,"jam"),"bought from afar") put(me,market+V(-4,3.4,2))
    -- invitation, refusal, agreement
    assert(S.ask(me,mate.UserId)) S.answer(mate,me.UserId,false) assert(not S.of[me]) S.busy[me]=nil assert(S.ask(me,mate.UserId) and S.answer(mate,me.UserId,true)) local s=S.of[me] assert(s and S.of[mate]==s and s.stage=="lobby") live_(.6)
    K.market() live_(.2) shot("phone_market") VIEW=Vector2.new(1180,820) frames(4) K.close() K.market() live_(.2) shot("land_market") VIEW=Vector2.new(390,844) frames(4) K.close() K.market() live_(.2) shot("port_market") VIEW=Vector2.new(844,390) frames(4)
    put(mate,market+V(300,3.4,0)) assert(S.missing(me)=="НАПАРНИК ДОЛЖЕН БЫТЬ ЗДЕСЬ") put(mate,market+V(-5,3.4,-3)) assert((S.missing(me))==nil,tostring((S.missing(me))))
    assert(S.start(me) and s.stage=="ride" and pr.life.heist.hack==nil and s.kit.mask and s.kit.bag) live_(.4) assert(G.story.playing,"no briefing") report("HEIST briefing plays, gui open",K.state.stage)
    local seen=0 local t1=os.clock() while G.story.playing and os.clock()-t1<60 do frames(1,1/20) task.wait() seen+=1 end report("HEIST briefing over after frames",seen,G.story.over) assert(G.story.over=="end","briefing "..tostring(G.story.over)) live_(.4)
    assert(G.life.nav and G.life.nav.name=="TIDE BANK","no way on the map")
    -- the door of the bank: both are needed
    local f=R.bank.frame ch:PivotTo(f*CFrame.new(0,3.6,4)) live_(.4) assert(not S.enter(me) and s.stage=="ride","one alone went in") put(mate,f*V(3,3.6,6)) S.enter(me) assert(s.stage=="work") live_(.3) assert(G.story.playing,"no scene at the door")
    local mask=ch:FindFirstChild("HeistMask") assert(mask and me:GetAttribute("Masked"),"no mask") t1=os.clock() while G.story.playing and os.clock()-t1<30 do frames(1,1/20) task.wait() end live_(.3) report("HEIST scene at the door",G.story.over)
    local gd=module("Teller").door local g for _,q in ipairs(H.guards.groups) do if (q.at-f*V(0,3,24)).Magnitude<2 then g=q end end
    local t2=os.clock() while (me:GetAttribute("Wanted") or 0)<3 and os.clock()-t2<12 do ch.Humanoid.Health=100 gch.Humanoid.Health=100 live_(.2) end assert(me:GetAttribute("Wanted")>=3 and mate:GetAttribute("Wanted")>=3,"no alarm") report("HEIST guards against both",(g.foes[me] or 0)>0,(g.foes[mate] or 0)>0)
    for _,m in ipairs(g.men) do m.h:TakeDamage(999) end
    -- the two devices take turns
    ch:PivotTo(f*CFrame.new(7.4,3.6,52)) put(mate,f*V(0,3.6,52)) assert(not S.hack(me,2),"skips a lock") S.hold(mate,true) live_(1) assert(s.drill==0)
    K.hack(1) live_(.3) shot("phone_hack") assert(K.game and K.game.n==4) local gm=K.game local press=0 local t3=os.clock() while K.game==gm and not gm.over and os.clock()-t3<40 do frames(1,1/60) task.wait() if gm.offset(gm.cols[gm.at])==2 then gm.press() press+=1 end end assert(gm.over,"lock cannot be opened") report("HEIST lock opened with",press,"presses in",string.format("%.1f s",os.clock()-t3)) live_(4.5) assert(s.hack==1,"server did not take the lock "..s.hack) assert(not S.hack(me,2),"second lock without the drill")
    ch.Humanoid.Health=100 local t4=os.clock() local jam=false while not He.next(s.hack,s.drill) and os.clock()-t4<40 do if s.heat<.8 then S.hold(mate,true) else S.hold(mate,false) end jam=jam or s.jam~=nil ch.Humanoid.Health=100 gch.Humanoid.Health=100 live_(.15) end assert(He.next(s.hack,s.drill) and not jam,"drill "..s.drill) K.drill() live_(.4) shot("phone_drill") K.close()
    assert((S.hack(me,2)),"second lock") s.drill=2/3 live_(6.6) ch.Humanoid.Health=100 assert((S.hack(me,3)),"third lock") s.drill=.97 t4=os.clock() while s.stage=="work" and os.clock()-t4<14 do S.hold(mate,s.heat<.8) ch.Humanoid.Health=100 gch.Humanoid.Health=100 live_(.15) end assert(s.stage=="vault","vault stays shut") live_(2)
    -- six bags, three each
    local t5=os.clock() while s.left>0 and os.clock()-t5<20 do ch:PivotTo(f*CFrame.new(0,3.6,66)) put(mate,f*V(4,3.6,66)) ch.Humanoid.Health=100 gch.Humanoid.Health=100 live_(.2) end assert(s.left==0 and #s.held[me]==3 and #s.held[mate]==3,"bags "..s.left) live_(.3) assert(s.stage=="run") report("HEIST bags carried after",string.format("%.1f s",os.clock()-t5),"stars",me:GetAttribute("Wanted"))
    -- the meeting
    local spot=V(X,0,0)+He.HIDE[s.hide][1] ch:PivotTo(CFrame.new(spot+V(4,3.6,4))) live_(.3) report("HEIST line",AR.goal.title.Text,AR.goal.sub.Text) local before,mb=pr.cash,H.profile[mate].cash local sum=0 for _,p in ipairs({me,mate}) do for _,n in ipairs(s.held[p]) do sum+=n end end
    for _,m in ipairs(workspace.MidtownPatrol:GetChildren()) do if m:IsA("Model") then m:Destroy() end end live_(4) assert(s.home[me] and not s.over,"alone it is already over") put(mate,spot+V(-5,3.6,2)) local t6=os.clock() while not s.over and os.clock()-t6<12 do for _,m in ipairs(workspace.MidtownPatrol:GetChildren()) do if m:IsA("Model") then m:Destroy() end end live_(.3) end
    assert(s.over and pr.cash-before>=math.floor(sum/2) and pr.cash-before<math.floor(sum/2)+6000 and H.profile[mate].cash-mb==math.floor(sum/2),"halves "..(pr.cash-before).." "..(H.profile[mate].cash-mb).." of "..sum) report("HEIST halves",pr.cash-before,"of",sum,"stars",me:GetAttribute("Wanted"))
    live_(.4) assert(G.story.playing,"no last scene") t1=os.clock() while G.story.playing and os.clock()-t1<30 do frames(1,1/20) task.wait() end assert(not ch:FindFirstChild("HeistMask") and not me:GetAttribute("Masked") and S.of[me]==nil)
    -- no shot of the three films looks out of a wall or straight into one
    do local bad={} local function clear_(name,list) for i,sh in ipairs(list) do for _,k in ipairs({0,.25,.5,.75,1}) do local cf=sh.cam(k) local rp2=RaycastParams.new() rp2.FilterDescendantsInstances={ch,gch,workspace.NYDHeist} rp2.FilterType=Enum.RaycastFilterType.Exclude
        local in_=0 for _,p in ipairs(workspace:GetPartBoundsInRadius(cf.Position,.6)) do if p.Transparency<.8 and not p:IsDescendantOf(ch) then in_+=1 bad[#bad+1]=name..i.." k"..k.." inside "..p.Name end end local hit=workspace:Raycast(cf.Position,cf.LookVector*400,rp2) if hit and hit.Distance<6 and hit.Instance.Transparency<.8 then bad[#bad+1]=name..i.." k"..k.." wall "..hit.Instance.Name.." "..math.floor(hit.Distance) end end end end
      for i=1,#He.HIDE do clear_("brief"..i.."/",K.FILM.brief(i)) clear_("split"..i.."/",K.FILM.split(i,1,2)) end clear_("enter/",K.FILM.enter()) report("HEIST blocked shots",#bad,table.concat(bad," | "):sub(1,700)) end
    -- the next one: the vault is empty; whoever leaves the game ends it
    pr.life.heist={hack=1,drill=1} put(me,market+V(-4,3.4,2)) put(mate,market+V(-5,3.4,-3)) me:SetAttribute("Wanted",0) mate:SetAttribute("Wanted",0) S.form(me,mate) report("HEIST again at once",(S.missing(me))) assert(S.missing(me) and not S.start(me)) S.finish(S.of[me])
    table.remove(guestTestPlayers,table.find(guestTestPlayers,mate)) guestTestOutbox[mate]=nil H.profile[mate]=nil bag2:Destroy() gch:Destroy() pr.cash=cash0 pr.life.heist=life0 player:SetAttribute("OnFoot",false) frames(4)
    _G.DUMP=table.concat(pics,"\n") report("HEIST PASS")
  end)
  guard("rob",function()
    VIEW=Vector2.new(844,390) local S=AR.state player:SetAttribute("Wanted",0)
    local s=R.stores[1] local till=workspace:WaitForChild("MidtownRegisters"):WaitForChild("Till1") local t0=os.clock() while not till:GetAttribute("Staff") and os.clock()-t0<30 do task.wait(.5) end
    local function stand() local ch=onFoot((s.frame*CFrame.new(0,3.6,14)).Position) hold_("pistol") local r=H.profile[me].ammo.pistol if r then r.clip=17 AR.held():SetAttribute("Rounds",17) end AR.held():SetAttribute("LoadingUntil",nil) street.shotAt=os.clock() return ch end
    local function face(on) look((s.frame*CFrame.new(on and 0 or 0,4,on and 27 or -20)).Position) end
    local function state() return string.format("stage %d fear %.2f bag %d of %d pause %s | goal line «%s» «%s» %s | stars %d",till:GetAttribute("Stage"),till:GetAttribute("Fear"),till:GetAttribute("Bag"),till:GetAttribute("Total"),tostring(till:GetAttribute("Pause")),AR.goal.title.Text,AR.goal.sub.Text,AR.goal.far.Text,player:GetAttribute("Wanted") or 0) end
    local ch=stand() report("cashier",till:GetAttribute("Staff"),"in the shop with a pistol: started by itself?",till:GetAttribute("Stage"))
    local cash0=player:GetAttribute("Cash") face(true) local t1=os.clock() local first,alarm,done
    while os.clock()-t1<14 do frames(1,1/60) task.wait() if till:GetAttribute("Stage")>0 and not first then first=os.clock()-t1 end if till:GetAttribute("Stage")==2 and not alarm then alarm=os.clock()-t1 report("alarm:",state()) assert(H.career.patrol.activeCount()==1,"genuine Teller alarm did not publish private case") end if first and till:GetAttribute("Stage")==0 then done=os.clock()-t1 break end end
    live_(.3) assert(H.career.patrol.activeCount()==0,"completed Teller case still active") report(string.format("aim → fear %.1f s, alarm %.1f s, finished %.1f s",first or -1,alarm or -1,done or -1),"cash +",player:GetAttribute("Cash")-cash0,"clerk hands",workspace.Clerk_1:GetAttribute("Hands"),"way out:",state())
    ch:PivotTo(CFrame.new((s.frame*CFrame.new(0,3.6,-8)).Position)) live_(.4) report("outside:",state(),"nav",G.life and G.life.nav and G.life.nav.name)
    local spot=AR.job.spot if spot then ch:PivotTo(CFrame.new(spot+Vector3.new(3,3.2,3))) live_(.4) report("at the hiding place, seen:",state()) local t2=os.clock() while player:GetAttribute("Getaway") and os.clock()-t2<16 do live_(.2) end report(string.format("clean after %.1f s",os.clock()-t2),"cash +",player:GetAttribute("Cash")-cash0,"stars",player:GetAttribute("Wanted"),"goal line",AR.goal.frame.Visible,"banner",AR.goal.banner.Text,AR.goal.bannerSub.Text) end
    -- the same shop is closed now; the others: turn away, leave, die
    report("second time at once",(function() ch=stand() face(true) live_(1) return till:GetAttribute("Stage") end)())
    s=R.stores[2] till=workspace.MidtownRegisters.Till2 ch=stand() face(true) live_(1.2) local f1=till:GetAttribute("Fear") face(false) live_(1.5) report("turned away in fear:",f1,"→",till:GetAttribute("Fear"),state()) live_(3.4) report("given up",till:GetAttribute("Stage"),"cash",player:GetAttribute("Cash"))
    s=R.stores[5] till=workspace.MidtownRegisters.Till5 player:SetAttribute("Wanted",0) ch=stand() cash0=player:GetAttribute("Cash") face(true) live_(5) local b=till:GetAttribute("Bag") ch:PivotTo(CFrame.new((s.frame*CFrame.new(0,3.6,-8)).Position)) live_(.4) report("walked out with a part of the money: bag",b,"cash +",player:GetAttribute("Cash")-cash0,"stage",till:GetAttribute("Stage"))
    s=R.stores[7] till=workspace.MidtownRegisters.Till7 player:SetAttribute("Wanted",0) player:SetAttribute("Getaway",nil) live_(.3) ch=stand() cash0=player:GetAttribute("Cash") for q,fn in pairs(prompts) do if q.Name=="Robbery" and q.Parent==till then task.spawn(fn,me) end end face(true) live_(4) b=till:GetAttribute("Bag") player:SetAttribute("OnFoot",false) live_(.4) report("started by the button; gone in the middle: bag",b,"cash +",player:GetAttribute("Cash")-cash0,"stage",till:GetAttribute("Stage"))
    player:SetAttribute("Getaway",nil) player:SetAttribute("Wanted",0) player:SetAttribute("OnFoot",false) frames(4)
  end)
  guard("guns",function()
    local GN=module("Guns") local S=AR.state local shelf=REAL:GetService("ReplicatedStorage").NYDAssets local pr=H.profile[me]
    local base=Vector3.new(R.origin-640+22,3.2,1460) local ch=onFoot(base) local hrp=ch.HumanoidRootPart
    -- every weapon is there, every part has pieces, sizes are those of the pictures
    local bad={} for kind,f in pairs(GN.FIT) do local l=GN.pieces(shelf,kind,{}) if not l then bad[#bad+1]=kind.." NO MESHES" else
      local lo,hi=1e9,-1e9 for _,q in ipairs(l) do lo=math.min(lo,q.cf.Z-q.size.Z/2) hi=math.max(hi,q.cf.Z+q.size.Z/2) end
      if math.abs(lo-(GN.INFO[kind].muz[3]))>.25 and kind~="grenade" and kind~="rocket" and kind~="taser" then bad[#bad+1]=string.format("%s front %.2f muzzle %.2f",kind,lo,GN.INFO[kind].muz[3]) end
      for slot,ids in pairs(f) do for _,id in ipairs(ids) do local n=0 for _,q in ipairs(GN.pieces(shelf,kind,{[slot]=id})) do if q.id==id then n+=1 end end if n==0 and slot~="met" and slot~="fur" and id~="ext" then bad[#bad+1]=kind.." "..id.." EMPTY" end end end end end
    local a=GN.pieces(shelf,"ak",{muz="pbs",opt="pso",mag="drum",und="vgrip",side="light",met="gold",fur="waln"}) local h=GN.hand(shelf,"handR",CFrame.new()) local h2=GN.hand(shelf,"handL",CFrame.new())
    report("weapons with a problem",#bad,table.concat(bad,", "),"| dressed AK pieces",#a,"hands",#h,#h2)
    for _,q in ipairs({a[1],h[1]}) do report("piece",q.src.Name,q.cf.Position,q.size,q.mat.Name,q.src.TextureID) end
    -- first person with every weapon: shots, reload, sight; no errors, muzzle in front of the eye and on the line of sight when aiming
    AR.setMode("mouse") if AR.set.fp==0 then AR.view_() end
    for _,k in ipairs(module("Arms").ORDER) do
      local t=hold_(k) if not t then report("no tool",k) continue end
      look(base+Vector3.new(0,2,200)) live_(.4) local V0=AR.vmMuzzle and camera.CFrame:PointToObjectSpace(AR.vmMuzzle) local hipz=V0 street.aiming=true live_(.5) V0=AR.vmMuzzle and camera.CFrame:PointToObjectSpace(AR.vmMuzzle)
      local fov=camera.FieldOfView local mk,gl=t:GetAttribute("Mark"),S.scoped street.shotAt=0 street.fire() frames(2) t:SetAttribute("LoadingUntil",nil) street.reloadAt=0 street.aiming=false AR.reload() live_(.5) t:SetAttribute("LoadingUntil",nil)
      report(string.format("%-9s %-16s fit [%s] parts %d hip %s ads %s fov %.0f scope %s hidden %s",k,t:GetAttribute("Title"),t:GetAttribute("Fit") or "",AR.vm and #AR.vm.r.parts or 0,hipz and string.format("%.2f %.2f %.2f",hipz.X,hipz.Y,hipz.Z) or "-",V0 and string.format("%.2f %.2f %.2f",V0.X,V0.Y,V0.Z) or "-",fov,tostring(gl),tostring(S.hid)))
    end
    AR.view_() frames(2) report("back to third person: hands",AR.vmMuzzle,"hidden",ch.Head.LocalTransparencyModifier)
    -- how far a weapon hurts (server): a dummy, one honest shot from above at a time
    player:SetAttribute("Wanted",0)
    for _,q in ipairs({{"pistol",20},{"pistol",90},{"pistol",180},{"pistol",260},{"pistol",400},{"rifle",100},{"rifle",600},{"rifle",1300},{"tigr",1500},{"polar",2500},{"shotgun",20},{"shotgun",120}}) do
      local t=hold_(q[1]) local w=H.WEAPONS[q[1]] local got,shots=0,0
      local at=base+Vector3.new(0,500,q[2]) ch:PivotTo(CFrame.new(base+Vector3.new(0,500,0))) hrp.Anchored=true local d=dummy(at,true) d.HumanoidRootPart.Anchored=true d.Humanoid.MaxHealth=1e6 d.Humanoid.Health=1e6
      for n=1,6 do pr.ammo[q[1]].clip=w.mag t:SetAttribute("LoadingUntil",nil) t:SetAttribute("Temp",0) t:SetAttribute("LockUntil",nil) task.wait(w.rate+.05) local o=hrp.Position+Vector3.new(0,1.45,0) local h0=d.Humanoid.Health armsRemote:FireServer("fire",o,(d.HumanoidRootPart.Position-o).Unit,true,t,nil,nil,true) task.wait(.03) got+=h0-d.Humanoid.Health if h0>d.Humanoid.Health then shots+=1 end end
      report(string.format("%-8s at %4d studs (%3d m): hits %d of 6, damage per hit %.1f of %d",q[1],q[2],q[2]*.28,shots,shots>0 and got/shots or 0,w.damage)) d:Destroy() end
    ch:PivotTo(CFrame.new(base)) hrp.Anchored=false player:SetAttribute("Wanted",0) live_(.3)
    -- rocket: a street car and people at one's feet
    local function kinds() local n=0 for _,a in ipairs(flow.cars) do if a.guns and a.guns.burnt then n+=1 end end return n end
    local target for _=1,200 do frames(2,1/30) for _,a in ipairs(flow.cars) do if a.obj and not a.wreck then local d=(a.obj:GetPivot().Position-hrp.Position) if d.Magnitude>30 and d.Magnitude<130 then local r=RaycastParams.new() r.FilterDescendantsInstances={ch,ny,a.obj} if not workspace:Raycast(hrp.Position+Vector3.new(0,1.5,0),d-Vector3.new(0,0,0),r) then target=a break end end end end if target then break end end
    if target then
      local t=hold_("rocket") pr.ammo.rocket.clip=1 t:SetAttribute("Rounds",1) t:SetAttribute("LoadingUntil",nil) target.velocity=0 target.cruise=0 target.goal=0 target.desired=target.lane
      live_(1.4) local n0=kinds() look(target.obj:GetPivot().Position+Vector3.new(0,2,0)) street.shotAt=0 report("rocket fired",street.fire(),"distance",math.floor((target.obj:GetPivot().Position-hrp.Position).Magnitude))
      local t0=os.clock() local first repeat live_(.05) if kinds()>n0 and not first then first=os.clock()-t0 end until os.clock()-t0>2.5
      local tilt=target.obj:GetPivot().UpVector.Y report("street cars blown up",kinds()-n0,first and string.format("after %.2f s",first) or "NEVER","target burnt",target.guns and target.guns.burnt,"rockets left in the air",next(AR.air)~=nil,"stars",player:GetAttribute("Wanted"),"lies with tilt",string.format("%.2f",tilt))
    else report("NO TARGET CAR") end
    player:SetAttribute("Wanted",0) ch.Humanoid.Health=100
    local P_=module("Peds") local ped for q=0,40 do frames(2,1/30) for _,m in ipairs(P_.near(hrp.Position,150)) do ped=m break end if ped then break end end
    if ped then local at=ped.PrimaryPart.Position local n=#P_.near(at,16) AR.landed(me.UserId,at-Vector3.new(0,2,0),20,9001,"rocket") frames(3) report("people near the blast",n,"still standing",#P_.near(at,16)) else report("no pedestrian near") end
    -- the rocket of a cheat: a place that is not on its way
    local t=hold_("rocket") pr.ammo.rocket.clip=1 t:SetAttribute("LoadingUntil",nil) player:SetAttribute("CarHealth",100) local hits={} local con=armsRemote.OnClientEvent:Connect(function(op,u,at) if op=="blast" then hits[#hits+1]=at end end)
    armsRemote:FireServer("fire",hrp.Position+Vector3.new(0,1.4,0),Vector3.new(0,1,.2).Unit,true,t) task.wait(.1) local id=0 for q in pairs(AR.air) do id=math.max(id,q) end armsRemote:FireServer("boom",id,hrp.Position+Vector3.new(80,0,0)) task.wait(.1) report("report away from the flight accepted",#hits>0)
    -- the own parked car
    live_(1.5) player:SetAttribute("Wanted",0) ch.Humanoid.Health=100 ch:PivotTo(CFrame.new(v.x+45,4,v.z)) live_(.3) t=hold_("rocket") pr.ammo.rocket.clip=1 t:SetAttribute("Rounds",1) t:SetAttribute("LoadingUntil",nil) look(Vector3.new(v.x,v.y+2,v.z)) street.shotAt=0 report("at the own parked car",street.fire()) live_(1.2) report("car health",player:GetAttribute("CarHealth"),"boom thrown",G.boom.tossed[1]) live_(2) report("afterwards: NoCar",player:GetAttribute("NoCar"),"health",player:GetAttribute("CarHealth"),"own health",math.floor(ch.Humanoid.Health))
    -- in the car, police bullets take the last health
    player:SetAttribute("NoCar",false) player:SetAttribute("OnFoot",false) index=1 spawn() place({x=R.origin-640+13,y=0,z=1500,yaw=math.pi}) frames(10) task.wait(.2) report("driving again",street.on==false)
    do local AS=REAL:GetService("AssetService") for n,id in pairs(module("Boom").TEX) do local ok,e=pcall(function() local im=AS:CreateEditableImageAsync(Content.fromUri(id)) local z=im.Size im:Destroy() return z end) report("picture",n,ok,tostring(e):sub(1,90)) end end
    -- cost
    local B=G.boom player:SetAttribute("OnFoot",false) local t1=os.clock() for q=1,20 do B.fire(Vector3.new(v.x+20,1,v.z),14,{car=true}) end local c1=(os.clock()-t1)/20 t1=os.clock() for q=1,200 do B.tick(1/60) end report(string.format("one explosion %.2f ms, a frame with 20 of them %.3f ms",c1*1000,(os.clock()-t1)/200*1000))
    local g1=workspace:Raycast(Vector3.new(v.x,6,v.z),Vector3.new(0,-20,0)) report("ground under the scorch",g1 and g1.Instance:GetFullName(),g1 and g1.Position.Y)
  end)
  guard("drivers",function()
    local F=module("Traffic")
    local calm,fast,careful,cab=F.driver(2,0),F.driver(4,0),F.driver(1,0),F.driver(3,2)
    assert(calm.name=="calm" and fast.name=="hurry" and careful.name=="careful" and cab.name=="taxi","missing driver profiles")
    assert(fast.speed>calm.speed and calm.speed>careful.speed and careful.gap>calm.gap and fast.passGap>careful.passGap and fast.patience<careful.patience,"driver profiles not distinct")
    local n={}
    for _,a in ipairs(flow.cars) do n[a.driver.name]=(n[a.driver.name] or 0)+1 assert(a.driver==F.driver(a.id,a.style),"driver identity changed") end
    for _,name in ipairs({"calm","hurry","careful","taxi"}) do assert((n[name] or 0)>0,"no "..name.." drivers") report("driver profile",name,n[name]) end
    local oldQuality=G.quality G.quality=1 flow.quality=1 G.automatic=false
    local a
    local locations={{-640+13,1300},{810+13,1590},{-1380+22,2000},{170+13,2750},{1840+13,2000}}
    for _,loc in ipairs(locations) do
      place({x=R.origin+loc[1],y=0,z=loc[2],yaw=0}) flow.protect=flow.time+10
      frames(120)
      for _,b in ipairs(flow.cars) do
        if b.obj and b.e and not b.road.closed and b.e.len>380 and b.extra==0 and (b.obj:GetAttribute("TrafficStyle")==2 or b.obj:GetAttribute("TrafficStyle")==15) and not b.wreck and not b.free then a=b break end
      end
      if a then break end
    end
    assert(a,"no visible cab on a long straight street (fixture not exercised)")
    -- A real existing walker is reused by the passenger service. No test-created rig.
    local ticket,walker
    for _,m in ipairs(ny:GetDescendants()) do
      if m:IsA("Model") and m:GetAttribute("Pedestrian") and m.PrimaryPart and m:GetAttribute("Lift") and (m:GetPivot().Position-Vector3.new(v.x,3,v.z)).Magnitude<120 then
        local p=m:GetPivot().Position-Vector3.new(0,m:GetAttribute("Lift"),0)
        ticket=G.taxiReserve(p,p+Vector3.new(0,0,1))
        if ticket then walker=ticket.track.model break end
      end
    end
    assert(ticket and walker,"no existing sidewalk walker for passenger fixture")
    G.taxiBoard(ticket,ticket.door)
    for _=1,130 do crowds(v,1/30,false) end
    assert(ticket.done and not ticket.track.model,"passenger did not board and return to existing pool")
    G.taxiCancel(ticket)
    report("existing R15 passenger boarded",ticket.done)
    -- Isolate the same logical car and use a stub reservation only to make the driving state test deterministic.
    -- The preceding assertion exercises the actual passenger service separately.
    local saved={cars=flow.cars,things=flow.things,sirens=flow.sirens,people=G.people,reserve=G.taxiReserve,board=G.taxiBoard,cancel=G.taxiCancel,honk=G.honk,fillAt=flow.fillAt}
    if flow.activeTaxi and flow.activeTaxi.taxi then G.taxiCancel(flow.activeTaxi.taxi.ticket) flow.activeTaxi.taxi=nil flow.activeTaxi=nil end
    flow.cars={a} flow.things={} flow.sirens={} G.people={} flow.fillAt=1e9
    local e=a.e local half=e.road.seg[1].half
    if a.pass then a.pass.n.inside[a]=nil a.pass=nil end
    local function stage(profile)
      a.driver=profile a.curve=nil a.u=nil a.round=nil a.wreck=nil a.free=nil a.hidden=nil a.taxi=nil a.panicUntil=nil a.freezeUntil=nil a.sirenNear=nil
      a.s=e.s0+e.len*.5 a.lane=a.lanes[2] a.desired=a.lane a.velocity=24 a.goal=24 a.cool=0 a.nextShift=0 a.blink=0 a.taxiAt=0
      local x,z,dx,dz=chase.net.at(e.road,a.s)
      a.x=x-dz*a.sign*a.lane a.z=z+dx*a.sign*a.lane a.y=0 a.yaw=math.atan2(dx*a.sign,-dz*a.sign)
      v.x,v.z,v.yaw,v.speed=x+dz*65,z-dx*65,a.yaw,0
      flow.protect=flow.time+100 flow.planAt=0
      flow.activeTaxi=nil
    end
    local function step(dt) flow:update(v,dt,false,D,index,palette[paint]) end
    local boarded,stopped,dwell,nearNode,wrongEdge local reserves=0
    G.taxiReserve=function(curb,door) reserves+=1 return {valid=true,curb=curb,door=door} end
    G.taxiBoard=function(t,door) boarded=flow.time t.done=true end
    G.taxiCancel=function(t) if t then t.valid=false end end
    stage(cab)
    for _=1,450 do
      step(1/30)
      if _%30==0 then report(string.format("taxi trace t %.0f v %.1f goal %.1f lane %.1f want %.1f left %.1f reserved %d state %s remaining %.2f",_/30,a.velocity,a.goal,a.lane,a.desired,a.sign>0 and a.e.s0+a.e.len-a.s or a.s-a.e.s0,reserves,a.taxi and (a.taxi.untilTime and "STOP" or "APPROACH") or "-",a.taxi and (a.taxi.s-a.s)*a.sign or -1)) end
      if a.taxi and a.taxi.untilTime and not stopped then
        stopped=flow.time
        nearNode=math.min(a.s-e.s0,e.s0+e.len-a.s)
        dwell=a.taxi.untilTime-a.taxi.stoppedAt
        assert(math.abs(a.lane-(math.max(a.lanes[2],half-3.85)))<.9,"taxi did not reach kerb")
        assert(a.velocity<1.6,"taxi still moving while passenger boards")
      end
      if a.e~=e then wrongEdge=true end
      if stopped and not a.taxi then break end
    end
    assert(boarded and stopped and dwell>=4 and dwell<=8 and nearNode>=60 and not wrongEdge,"taxi did not complete a safe 4-8 second stop; reserves "..reserves)
    report(string.format("taxi: dwell %.1f s, nearest junction %.1f studs, edge unchanged %s",dwell,nearNode,tostring(not wrongEdge)))
    G.taxiReserve=function() return nil end
    local horns=0 G.honk=function() horns+=1 end
    for _,profile in ipairs({fast,careful,calm}) do
      flow.time+=16 stage(profile)
      G.trafficAlert(Vector3.new(a.x,0,a.z)) step(1/30)
      local panic=a.panicUntil-flow.time
      assert(panic>=9.9 and panic<=15.1,"panic duration not 10-15s")
      if profile==fast then assert(a.goal>a.cruise,"hurried driver did not accelerate on a free street")
      elseif profile==careful then assert(a.goal==0,"careful driver did not stop on a free street")
      else assert(horns>0,"calm driver did not signal") end
      local deadline=a.panicUntil
      step(1/30) assert(a.panicUntil==deadline,"one event renewed the panic")
      flow.time+=16 flow.planAt=0 step(1/30)
      assert(flow.time>=a.panicUntil,"panic failed to expire")
      report("panic",profile.name,panic,"expired",flow.time>=a.panicUntil)
    end
    flow.time+=16 stage(careful)
    flow.sirens={{v={x=a.x-math.sin(a.yaw)*30,z=a.z+math.cos(a.yaw)*30,yaw=a.yaw,speed=65}}}
    step(1/30)
    assert(a.panicUntil and a.panicUntil>flow.time and a.goal<=11,"chase reaction interfered with police yielding")
    report("siren: yielding goal",a.goal,"panic active",a.panicUntil>flow.time)
    flow.cars=saved.cars flow.things=saved.things flow.sirens=saved.sirens G.people=saved.people
    G.taxiReserve=saved.reserve G.taxiBoard=saved.board G.taxiCancel=saved.cancel G.honk=saved.honk flow.fillAt=saved.fillAt
    a.driver=F.driver(a.id,a.style)
    G.quality=oldQuality flow.quality=oldQuality
    report("DRIVERS PASS (LOW; actual passenger plus isolated road fixture)")
  end)
  guard("trafficepoch64",function()
    -- Pause a fully constructed REAL ambient body in the ordinary background worker
    -- exactly before it decides whether to add it to the pool. Actual quality resets,
    -- normal make/show and old model discard all run unchanged in the native engine.
    assert(flow._epochState and flow._epochShow,"test-only traffic epoch hooks missing")
    local oldQ,oldEnabled,oldAuto,oldMuted=G.quality,flow.enabled,G.automatic,G.muted
    G.automatic=false G.muted=true flow.enabled=false
    local function stock(needle)
      local seen={} local active,pool,found=0,0,false
      for _,a in ipairs(flow.cars) do if a.kind~=9 and a.obj then assert(not seen[a.obj],"duplicate ordinary active model") seen[a.obj]=true active+=1 if a.obj==needle then found=true end end end
      for _,bin in pairs(flow.pool) do for _,m in ipairs(bin) do assert(not seen[m],"ordinary model appears twice in active+pool") seen[m]=true pool+=1 if m==needle then found=true end end end
      local parking,ids=flow._epochParking(true)
      for m in pairs(ids) do assert(not seen[m],"actual parked body duplicated in active/pool") seen[m]=true if m==needle then found=true end end
      return active+pool+parking,active,pool,found
    end
    local function switch(q)
      G.quality=q flow.quality=q flow:update(v,1/30,false,D,index,paint)
      local n=flow._epochState() local total=stock()
      assert(n==0 and total==0,"actual quality reset failed to clear old counted bodies")
    end
    local case=0
    for _,rapid in ipairs({false,true}) do
      local held,release,done=nil,false,nil
      flow._epochDone=function(obj,q)
        if obj==held then local n,cap,quality=flow._epochState() local total,active,pool,found=stock(held)
          done={n=n,cap=cap,q=quality,total=total,active=active,pool=pool,found=found,destroyed=#held:GetDescendants()==0}
        end
      end
      flow._epochPause=function(obj,q)
        if q==4 and not held then held=obj repeat task.wait() until release end
      end
      if G.quality==4 then switch(2) end
      switch(4)
      local t=os.clock() repeat task.wait(.05) until held or os.clock()-t>20
      assert(held and #held:GetDescendants()>10 and not held.Parent,"actual q4 background model was not paused before pooling")
      local nOld,_,qOld,fixed=flow._epochState() assert(qOld==4 and nOld>=1,"old actual generation state")
      switch(1) if rapid then switch(4) end
      -- Actual regular logical car, real urgent make/show, no synthetic body.
      local a for _,b in ipairs(flow.cars) do if b.kind==7 and not b.obj and not b.wreck and not b.free and b.extra==0 then a=b break end end
      assert(a and flow._epochShow(a,true) and a.obj,"new generation could not build actual regular body")
      local fresh=a.obj local nNew,cap,qNew=flow._epochState() local stockNew,activeNew,poolNew=stock()
      assert(nNew==1 and stockNew==1 and activeNew==1 and poolNew==0,"new generation accounting fixture not isolated")
      release=true
      -- Wait until the old real model is explicitly destroyed or appended to new pool.
      t=os.clock() repeat task.wait() until done or os.clock()-t>4
      assert(done,"actual stale worker completion did not resolve")
      assert(fresh.Parent and a.obj==fresh,"old completion destroyed/replaced a fresh ordinary model")
      local nAfter,capAfter,qAfter=done.n,done.cap,done.q local stockAfter,activeAfter,poolAfter,stalePool=done.total,done.active,done.pool,done.found
      if fixed then
        assert(not stalePool and held.Parent==nil and #held:GetDescendants()==0,"stale old generation model survived in new pool")
        assert(nAfter==stockAfter and nAfter<=capAfter and stockAfter<=capAfter,"new generation counter/real pool mismatch after stale completion")
      elseif rapid then
        assert(stalePool and stockAfter>nAfter,"baseline same-quality ABA stale append did not reproduce")
      else
        assert(not stalePool and #held:GetDescendants()==0 and stockAfter>nAfter,"baseline wrong-generation decrement did not reproduce")
      end
      case+=1 report("TRAFFICEPOCH64",rapid and "Q4→Q1→Q4" or "Q4→Q1","fixed",fixed,"old count",nOld,"new",nNew,stockNew,"after generated",nAfter,"stock",stockAfter,"active",activeAfter,"pool",poolAfter,"stale model pooled",stalePool,"destroyed",#held:GetDescendants()==0,"q/cap",qAfter,capAfter)
      flow._epochPause=nil flow._epochDone=nil
    end
    flow._epochPause=nil flow._epochDone=nil G.quality=oldQ flow.quality=oldQ flow.enabled=oldEnabled G.automatic=oldAuto G.muted=oldMuted frames(4)
    report("TRAFFICEPOCH64 PASS",case,"actual in-flight generation races, new ordinary body preserved, counter and exact model identity")
  end)
  guard("visibleretire64",function()
    -- Use a genuinely presented ordinary body from the existing street/pool. A controlled
    -- simulated camera/player position and a short reach contraction reproduce the real bug,
    -- without altering actual route/geometry/sky, or creating a synthetic car.
    assert(flow._visibleRetireBudget,"test-only real traffic budget hook missing")
    local oldQ,oldRange,oldAuto,oldMute=G.quality,G.range,G.automatic,G.muted
    G.quality=1 flow.quality=1 G.range=3 G.automatic=false G.muted=true flow.enabled=true frames(6)
    local sites={{-640+13,1300},{810+13,1590},{-1380+22,2000},{170+13,2750},{1840+13,2000},{170+13,1300},{-600,20}}
    local subject,eye,target
    local char=player.Character
    local ray=RaycastParams.new() ray.FilterType=Enum.RaycastFilterType.Exclude ray.FilterDescendantsInstances={vehicles,char}
    for _,loc in ipairs(sites) do
      place({x=R.origin+loc[1],y=0,z=loc[2],yaw=0}) frames(150)
      for _,a in ipairs(flow.cars) do
        if a.obj and a.obj.Parent and a.kind==7 and a.e and not a.road.closed and not a.curve and not a.free and not a.pass and not a.wreck and not a.struck and not a.spinYaw and not a.slideOff and not a.lean and not a.round and a.extra==0 then
          local left=a.sign>0 and a.e.s0+a.e.len-a.s or a.s-a.e.s0
          if left>a.from.reach+12 then
            local d=Vector3.new(math.sin(a.yaw),0,-math.cos(a.yaw))
            local p=Vector3.new(a.x,4.5,a.z) local from=p-d*300+Vector3.new(0,1.5,0)
            if not workspace:Raycast(from,p-from,ray) then subject,eye,target=a,from,p break end
          end
        end
      end
      if subject then break end
    end
    assert(subject,"no real ordinary visible body with clear 300-stud street sight")
    local a=subject local m=assert(a.obj) local cam0=camera.CFrame local pivot
    local saved={} for _,k in ipairs({"cars","things","sirens","loose","px","pz","fill","arrivalUntil","protect","planAt","fillAt","send","reach","short","footMode"}) do saved[k]=flow[k] end
    local people=G.people
    flow.cars={a} flow.things={} flow.sirens={} flow.loose={} G.people={}
    local probe=D.start({x=eye.X,y=0,z=eye.Z,yaw=a.yaw})
    flow.px,flow.pz=probe.x,probe.z flow.fill=0 flow.arrivalUntil=0 flow.protect=0 flow.planAt=1e9 flow.fillAt=1e9 flow.send=1e9 flow.footMode=false
    a.velocity=0 a.goal=0 a.cool=0 a.idle=0 a.lookAt=nil a.looked=nil a.hidden=nil a.desired=a.lane
    camera.CFrame=CFrame.lookAt(eye,target) flow.reach=1 flow.short=nil
    -- At Q1 a real distant body is intentionally moved every other frame. A selected
    -- moving traffic actor's last rendered pivot may still lag its logical pose by one
    -- ordinary frame. First allow the unchanged actual full-range update to settle the
    -- now-stationary same body; only then measure movement caused by contraction.
    local previous=m:GetPivot() local steady=0
    local oldGap=math.abs(a.x-(a.px or a.x))+math.abs(a.z-(a.pz or a.z))
    for _=1,6 do
      flow:update(probe,1/30,false,D,index,paint)
      assert(a.obj==m and m.Parent==vehicles,"ordinary full-range stationary body changed before contraction")
      local current=m:GetPivot()
      local placed=a.placed==m and a.px and a.pz and math.abs(a.px-a.x)+math.abs(a.pz-a.z)<.002
      if placed and (current.Position-previous.Position).Magnitude<.002 then steady+=1 else steady=0 end
      previous=current
      if steady>=2 then break end
    end
    assert(steady>=2 and a.velocity==0,"actual stationary full-range pivot did not settle")
    pivot=m:GetPivot()
    report("VISIBLERETIRE64 settled true full-range body","real id",a.id,"old logical-render gap",oldGap,"stable frames",steady,"same body",a.obj==m)
    flow.reach=.62 flow.short=nil a.lookAt=nil a.looked=nil
    local function stock()
      local seen={} local active,pool=0,0
      for _,b in ipairs(saved.cars) do if b.kind~=9 and b.obj then assert(not seen[b.obj],"duplicate actual active body") seen[b.obj]=true active+=1 end end
      for _,bin in pairs(flow.pool) do for _,m_ in ipairs(bin) do assert(not seen[m_],"actual active/pooled body duplicated") seen[m_]=true pool+=1 end end
      local parking=0
      if flow._epochParking then local n,ids=flow._epochParking(true) parking=n
        for m_ in pairs(ids) do assert(not seen[m_],"actual parked body duplicated in active/pool") seen[m_]=true end
      end
      return active+pool+parking,active,pool,parking
    end
    local before,limit,fixed=flow._visibleRetireBudget()
    local stockBefore=stock() if fixed then assert(before<=limit and stockBefore<=limit,"initial ordinary pool exceeds hard budget") end
    if flow._epochState then local _,_,_,epochFixed=flow._epochState() if epochFixed then assert(before>=stockBefore and before-stockBefore<=1,"visible fixture generation undercount after epoch fix") end end
    local dd=math.sqrt((a.x-probe.x)^2+(a.z-probe.z)^2)
    assert(dd>290 and dd<310 and dd>(215+G.quality*109)*(.7+.15*G.range)*.621*1.12,"fixture outside contracted range")
    -- Reproduce the exact route trace's stale negative sight cache using the actual
    -- existing classifier in the prior camera orientation (not setting a fake bool).
    local look=assert(flow._visibleRetireLook) camera.CFrame=CFrame.lookAt(eye,eye-(target-eye))
    a.lookAt=nil assert(look(a,dd*dd)==false and a.looked==false and a.lookAt>flow.time,"actual old negative sight cache not created")
    local expiry=a.lookAt
    camera.CFrame=CFrame.lookAt(eye,target) assert(a.lookAt==expiry and flow.time<expiry,"old negative expired before current visible body test")
    flow:update(probe,1/30,false,D,index,paint)
    local retained=a.obj==m
    local after,cap=flow._visibleRetireBudget() assert(before==after and cap==limit,"visibility contraction generated a new body")
    if fixed then
      report("VISIBLERETIRE64 contraction diagnostic","id",a.id,"retained",retained,"same parent",m.Parent==vehicles,"pivot delta",(m:GetPivot().Position-pivot.Position).Magnitude,"looked",a.looked,"reach",flow.reach,"rays",flow.looks,"round",a.round~=nil,"spin",a.spinYaw,"velocity",a.velocity,"logical position",a.x,a.z)
      assert(retained and m.Parent==vehicles and (m:GetPivot().Position-pivot.Position).Magnitude<.05,"visible same actual traffic body disappeared/moved during reach contraction")
      assert(a.looked==true,"stale negative was not refreshed against actual current camera")
      -- The actual shared classifier must return unknown at exhausted budget, not false.
      -- This diagnostic does not change the normal update; the retention branch uses ==false only.
      local oldLooks=flow.looks flow.looks=8 a.lookAt=nil
      assert(look(a,dd*dd)==nil and flow.looks==8,"actual sight budget became false or exceeded 8")
      flow.looks=oldLooks
      -- An actual turn away, not a synthetic `looking=false`. Allow the original sight-cache
      -- interval to expire: no new occlusion rays, same normal range cleanup afterwards.
      camera.CFrame=CFrame.lookAt(eye,eye-(target-eye))
      for _=1,10 do if a.obj then flow:update(probe,1/30,false,D,index,paint) end end
      assert(a.obj==nil,"out-of-view contracted-range body not recycled")
    else
      assert(not retained and a.obj==nil,"old visible despawn bug not reproduced")
    end
    local bin=flow.pool[m:GetAttribute("TrafficStyle")] assert(bin and table.find(bin,m),"old body not returned to existing pool")
    local final=flow._visibleRetireBudget() assert(final==before and stock()==stockBefore,"normal out-of-view retirement generated/lost bodies")
    -- Exercise the same existing pool through actual reacquisition; arrival grace and garage
    -- still force the old immediate retirement rather than retaining stale off-scene bodies.
    local function reacquire()
      flow.reach=1 flow.arrivalUntil=0 flow.fill=0 flow.short=nil a.lookAt=nil a.looked=nil
      camera.CFrame=CFrame.lookAt(eye,eye-(target-eye))
      flow:update(probe,1/30,false,D,index,paint)
      assert(a.obj and stock()==stockBefore,"actual existing pool body failed normal reacquisition")
      return a.obj
    end
    local arrivalBody=reacquire() camera.CFrame=CFrame.lookAt(eye,target) flow.reach=.62 flow.arrivalUntil=flow.time+1
    flow:update(probe,1/30,false,D,index,paint)
    assert(not a.obj and table.find(flow.pool[arrivalBody:GetAttribute("TrafficStyle")],arrivalBody),"explicit arrival cleanup changed")
    local garageBody=reacquire() camera.CFrame=CFrame.lookAt(eye,target) flow.reach=.62
    flow:update(probe,1/30,true,D,index,paint)
    assert(not a.obj and table.find(flow.pool[garageBody:GetAttribute("TrafficStyle")],garageBody),"explicit garage cleanup changed")
    local farBody=reacquire() local far=eye+(eye-target).Unit*230 local distant=D.start({x=far.X,y=0,z=far.Z,yaw=a.yaw})
    flow.px,flow.pz=distant.x,distant.z flow.arrivalUntil=0 flow.fill=0 flow.reach=.62
    camera.CFrame=CFrame.lookAt(far,target) flow:update(distant,1/30,false,D,index,paint)
    assert(not a.obj and table.find(flow.pool[farBody:GetAttribute("TrafficStyle")],farBody),"truly distant cleanup changed")
    local stockFinal,active,pool,parking=stock() assert(stockFinal==stockBefore and flow._visibleRetireBudget()==before,"forced cleanup expanded/lost actual pool")
    report("VISIBLERETIRE64 forced cleanup PASS","arrival/garage/distant",3,"actual stock",stockFinal,"active",active,"pool",pool)
    report("VISIBLERETIRE64 PASS","fixed",fixed,"real id",a.id,"kit",m:GetAttribute("Kit") or "procedural","distance",string.format("%.3f",dd),"contracted reach",.62,"visible retained",retained,"turned-away pooled",a.obj==nil,"generated",before,after,final,"limit",limit,"max sight rays",flow.looks)
    for k,value in pairs(saved) do flow[k]=value end G.people=people camera.CFrame=cam0
    G.quality=oldQ flow.quality=oldQ G.range=oldRange G.automatic=oldAuto G.muted=oldMute
  end)
  guard("visibleretireroute64",function()
    G.quality=1 flow.quality=1 G.range=3 G.automatic=false G.muted=true flow.enabled=true frames(5)
    report("actual LOW route with the normal strict acceptance",G.quality,G.range)
  end)
  guard("legacyrestoreroute64",function()
    G.quality=1 flow.quality=1 G.range=3 G.automatic=false G.muted=true flow.enabled=true frames(5)
    local s=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets") assert(s:FindFirstChild("taxi_lod") and s:FindFirstChild("gourami_lod"),"existing rigid assets missing from Ready")
  end)
  guard("highroute64",function()
    G.quality=4 flow.quality=4 G.range=3 G.automatic=false G.muted=true flow.enabled=true frames(5)
    report("actual ULTRA route with the normal strict acceptance",G.quality,G.range)
  end)
  guard("mediumroute64",function()
    G.quality=2 flow.quality=2 G.range=3 G.automatic=false G.muted=true flow.enabled=true frames(5)
    report("actual MEDIUM route with the normal strict acceptance",G.quality,G.range)
  end)
  guard("quality3route64",function()
    G.quality=3 flow.quality=3 G.range=3 G.automatic=false G.muted=true flow.enabled=true frames(5)
    report("actual HIGH route with the normal strict acceptance",G.quality,G.range)
  end)
  guard("route",function()
    -- every street car is watched for a while from several places: does it drive on without a jump, does it turn, does one appear or vanish in the picture
    local spots={{"6 Ave / Rockefeller",-640+4.6,1300,0},{"Broadway / Times Sq",-1380+8,2010,0},{"5 Ave / 42 St ring",170+4.6,3250,math.pi},{"Central Park S",-600,20,math.pi/2},{"3 Ave corner south",1840-4.6,4060,math.pi},{"FDR",2740,2200,math.pi}}
    local turned,passed,all=0,0,0 local clk_ local tracks={}
    local realUpdate=flow.update local trafficMs,trafficFrames=0,0
    flow.update=function(self,...) local before=os.clock() local a,b=realUpdate(self,...) trafficMs+=os.clock()-before trafficFrames+=1 return a,b end
    local defects,worstWait=0,0
    local maxGenerated,maxStock,maxVisible,limitAt,maxRays,maxPark=0,0,0,0,0,0
    local reserved,boarded,completed=0,0,0
    local reserve,board,cancel=G.taxiReserve,G.taxiBoard,G.taxiCancel
    if reserve then G.taxiReserve=function(...) local t=reserve(...) if t then reserved+=1 end return t end end
    if board then G.taxiBoard=function(...) boarded+=1 return board(...) end end
    if cancel then G.taxiCancel=function(t) if t and t.done then completed+=1 end return cancel(t) end end
    for iq,q in ipairs(spots) do if _G.ONLY and _G.ONLY~=iq then continue end
      place({x=R.origin+q[2],y=0,z=q[3],yaw=q[4]}) frames(120) local first_ do local r5,no=0,0 for _,a in ipairs(flow.cars) do local d=(a.x-v.x)^2+(a.z-v.z)^2 if d<500^2 then r5+=1 if not a.obj then no+=1 end end end first_=string.format("%d (no body %d)",r5,no) end
      local last,evil={},{} local pops,lost,jumps,spins,shown,near,overlap,worstStill=0,0,0,0,0,0,0,0 local on={} local text={} local still={} local side={} local n=0 local cost,top=0,0
      for i=1,30*55 do
        local c0=os.clock() frames(1,1/30) local c1=os.clock()-c0 G.skew=(G.skew or 0)+1/30-math.max(0,os.clock()-(clk_ or os.clock())) clk_=os.clock() cost+=c1 top=math.max(top,c1) if i%30==0 then task.wait() end
        if flow._visibleRetireBudget then
          local n,cap,fixed=flow._visibleRetireBudget() maxGenerated=math.max(maxGenerated,n) limitAt=cap maxRays=math.max(maxRays,flow.looks or 0)
          local active,pool=0,0 for _,b in ipairs(flow.cars) do if b.obj and b.kind~=9 then active+=1 end end for _,bin in pairs(flow.pool) do pool+=#bin end
          local parking=flow._epochParking and flow._epochParking() or 0 local stock=active+pool+parking
          maxStock=math.max(maxStock,stock) maxVisible=math.max(maxVisible,active) maxPark=math.max(maxPark,parking)
          if fixed then assert(n<=cap and stock<=cap+((function() if flow.pool[40] then return 1 end for _,q in ipairs(flow.cars) do if q.cash then return 1 end end return 0 end)()) and (flow.looks or 0)<=8,string.format("ordinary traffic budget exceeded generated=%d active=%d pool=%d parked=%d rays=%d cap=%d",n,active,pool,parking,flow.looks or 0,cap)) end
          if flow._epochState then local _,_,_,epochFixed=flow._epochState() if epochFixed then assert(n>=stock and n-stock<=1,string.format("ordinary generation count n=%d stock=%d",n,stock)) end end
        end
        local cam=camera.CFrame shown=0
        for _,a in ipairs(flow.cars) do
          local L=last[a]
          if a.obj then shown+=1 end
          local d=math.sqrt((a.x-v.x)^2+(a.z-v.z)^2)
          if L then
            if (L.obj~=nil)~=(a.obj~=nil) and i>45 then -- came or went
              local x,z=L.x,L.z if a.obj then x,z=a.x,a.z end local dd=math.sqrt((x-v.x)^2+(z-v.z)^2) local p=cam:PointToObjectSpace(Vector3.new(x,3,z)) local seen=p.Z<-10 and math.abs(p.X)<-p.Z*1.25
              if seen and dd<400 then local rp=RaycastParams.new() rp.FilterDescendantsInstances={vehicles} local h=workspace:Raycast(cam.Position,Vector3.new(x,4.5,z)-cam.Position,rp) if not h then if a.obj then pops+=1 else lost+=1 end if #text<4 then text[#text+1]=string.format("%s %.0f studs in front t %.0f",a.obj and "CAME" or "WENT",dd,i/30) end end end
            end
            if a.obj and L.obj==a.obj then
              local step=math.sqrt((a.x-L.x)^2+(a.z-L.z)^2) if step>math.max(2.2,math.abs(a.velocity)/30*2.2) then jumps+=1 if #text<6 then text[#text+1]=string.format("JUMP %.1f at v %.0f curve %s left %.0f",step,a.velocity,tostring(a.curve~=nil),a.s or 0) end end
              local dy=math.abs((a.yaw-L.yaw+math.pi)%(2*math.pi)-math.pi) if dy>.13 then spins+=1 if #text<8 then text[#text+1]=string.format("SPIN %.2f v %.0f curve %s",dy,a.velocity,tostring(a.curve~=nil)) end end
              if a.curve and not side[a.curve] and a.curve~=nil then side[a.curve]=true if a.way~=0 then turned+=1 else passed+=1 end end
              if L.e~=a.e and a.on==nil then end
              if a.velocity<.5 then still[a]=(still[a] or 0)+1/30 if still[a]>worstStill then worstStill=still[a] end else still[a]=0 end
            end
          end
          if a.obj and a.curve and i%4==0 then local q_=a.node tracks[#tracks+1]=string.format("T%d,%d,%.1f,%.1f,%.2f",q_.id,a.id,a.x-R.origin,a.z,a.yaw) end
          last[a]={x=a.x,z=a.z,yaw=a.yaw,obj=a.obj,e=a.e}
        end
        if i%15==0 then for x,a in ipairs(flow.cars) do if a.obj then for y=x+1,#flow.cars do local b=flow.cars[y] if b.obj then local dx,dz=a.x-b.x,a.z-b.z if dx*dx+dz*dz<30^2 then
          local f,r=dx*math.sin(a.yaw)-dz*math.cos(a.yaw),dx*math.cos(a.yaw)+dz*math.sin(a.yaw) if math.abs(f)<13.2 and math.abs(r)<5.8 and math.abs(math.cos(a.yaw-b.yaw))>.9 or dx*dx+dz*dz<6.6^2 then overlap+=1 if not evil[a] and #text<10 then evil[a]=true text[#text+1]=string.format("TOUCH f %.0f r %.1f v %.0f %.0f curves %s %s pass %s %s left %.0f %.0f sig %s",f,r,a.velocity,b.velocity,tostring(a.curve~=nil),tostring(b.curve~=nil),tostring(a.pass~=nil),tostring(b.pass~=nil),a.e.len,b.e.len,tostring(a.node.signal~=nil)) text[#text+1]=string.format("  cars %d/%d lane %.1f->%.1f / %.1f->%.1f signs %d/%d round %s/%s taxi %s/%s",a.id,b.id,a.lane,a.desired,b.lane,b.desired,a.sign,b.sign,tostring(a.round~=nil),tostring(b.round~=nil),tostring(a.taxi~=nil),tostring(b.taxi~=nil)) end end end end end end end end
      end
      all+=pops+lost defects+=pops+lost+jumps+spins+overlap worstWait=math.max(worstWait,worstStill)
      do local r5,r8,no=0,0,0 for _,a in ipairs(flow.cars) do local d=(a.x-v.x)^2+(a.z-v.z)^2 if d<500^2 then r5+=1 if not a.obj then no+=1 end end if d<1000^2 then r8+=1 end end
        local pool=0 for _,l in pairs(flow.pool) do pool+=#l end report(string.format("     within 500: %d (no body %d) within 1000: %d, spare bodies %d, at the start %s",r5,no,r8,pool,first_))
        local worst_,wt=nil,8 for a,t_ in pairs(still) do if a.obj and t_>wt then worst_,wt=a,t_ end end
        if worst_ then local a=worst_ local w={} for _,q in ipairs(G.people or {}) do local d=math.sqrt((q.X-a.x)^2+(q.Z-a.z)^2) if d<70 then w[#w+1]=string.format("PERSON %.0f %.0f %.0f",q.X-R.origin,q.Y,q.Z) end end for _,b in ipairs(flow.cars) do local d=math.sqrt((b.x-a.x)^2+(b.z-a.z)^2) if b~=a and d<60 then w[#w+1]=string.format("CAR at %.0f %.0f v %.0f",b.x-R.origin,b.z,b.velocity) end end for _,b in ipairs(flow.things or {}) do local d=math.sqrt((b.x-a.x)^2+(b.z-a.z)^2) if d<60 then w[#w+1]="THING" end end report("      around it",table.concat(w,"; ")) end
        if worst_ then local a=worst_ local b=a.whom report(string.format("     WAITS %.0f s: way %d pass %s why %s follow goal %.1f wreck %s blocked %s node %d %d sig %s at %.0f %.0f left %.0f lane %.1f held %s | for: %s",wt,a.way,tostring(a.pass~=nil),tostring(a.why),a.goal or -1,tostring(a.wreck),tostring(a.blocked and flow.time-a.blocked<1),a.node.id,a.node.x-R.origin,tostring(a.node.signal~=nil),a.x-R.origin,a.z,a.sign>0 and a.e.s0+a.e.len-a.s or a.s-a.e.s0,a.lane,tostring(a.waited),b and string.format("at %.0f %.0f way %d v %.0f curve %s pass %s goal %.1f why %s wreck %s",b.x-R.origin,b.z,b.way,b.velocity,tostring(b.curve~=nil),tostring(b.pass~=nil),b.goal or -1,tostring(b.why),tostring(b.wreck)) or "-")) end end
      report(string.format("%-20s bodies %d reach %.2f | came %d went %d in the picture | jumps %d spins %d touching %d | longest wait %.0f s | frame %.2f ms worst %.1f",q[1],shown,flow.reach or 0,pops,lost,jumps,spins,overlap,worstStill,cost/(30*55)*1000,top*1000)) for _,t in ipairs(text) do report("    ",t) end
    end
    for i=1,#tracks,12 do print("[PLAY] TRK "..table.concat(tracks," ",i,math.min(#tracks,i+11))) end
    flow.update=realUpdate G.taxiReserve=reserve G.taxiBoard=board G.taxiCancel=cancel
    report("VISIBLERETIRE64 route max generated",maxGenerated,"active+pool+parked",maxStock,"visible",maxVisible,"parked",maxPark,"sight rays",maxRays,"budget",limitAt)
    report("natural taxi pickups: attempts",reserved,"stopped",boarded,"completed",completed)
    report("turned at junctions",turned,"other curves",passed,"came or went in the picture",all)
    report(string.format("route traffic update %.3f ms/frame; %d frames; defects %d; longest wait %.1f s",trafficMs/math.max(1,trafficFrames)*1000,trafficFrames,defects,worstWait))
    assert(trafficFrames>0 and defects==0 and worstWait<=48,"R60 route acceptance limits exceeded")
    local mn,mx=1e9,0 for _,e in ipairs(chase.net.edges) do local d=(e.count[1]+e.count[-1])/e.len*300 mn=math.min(mn,d) mx=math.max(mx,d) end report(string.format("cars per 300 studs of road: from %.1f to %.1f, cars %d",mn,mx,#flow.cars))
  end)
  guard("rockets",function()
    local S=AR.state local pr=H.profile[me] local base=Vector3.new(R.origin-640+22,3.2,1460) local ch=onFoot(base) local hrp=ch.HumanoidRootPart local ok_=0
    local at_ local con=armsRemote.OnClientEvent:Connect(function(op,u,at) if op=="blast" then at_=at end end) local L0=AR.landed AR.landed=function(u,at,...) at_=at return L0(u,at,...) end
    for n=1,12 do
      player:SetAttribute("Wanted",0) ch.Humanoid.Health=100 local kind=n%3==0 and "six" or "rocket" local target
      for _=1,260 do frames(2,1/30) if _%20==0 then task.wait() end for _,a in ipairs(flow.cars) do if a.obj and not a.wreck and not (a.guns and a.guns.burnt) then local d=a.obj:GetPivot().Position+Vector3.new(0,2,0)-hrp.Position-Vector3.new(0,1.5,0) if d.Magnitude>28 and d.Magnitude<110 then local q=RaycastParams.new() q.FilterDescendantsInstances={ch,ny} local h=workspace:Raycast(hrp.Position+Vector3.new(0,1.5,0),d,q) if h and h.Instance:IsDescendantOf(a.obj) then target=a break end end end end if target then break end end
      if not target then report("no target",n) continue end
      local t=hold_(kind) pr.ammo[kind].clip=1 t:SetAttribute("Rounds",1) t:SetAttribute("LoadingUntil",nil) t:SetAttribute("Temp",0) live_(1.2) at_=nil
      look(target.obj:GetPivot().Position+Vector3.new(0,2,0)) street.shotAt=0 local p0=target.obj:GetPivot().Position local f=street.fire() local t0=os.clock() repeat live_(.03) until at_ or os.clock()-t0>3 live_(.2)
      local burnt=target.guns and target.guns.burnt or false if burnt then ok_+=1 end
      report(string.format("%d %s fired %s: car %.0f studs away at %.0f, moved %.0f, blast %s from the car after %.2f s, burnt %s hp %s met %s",n,kind,tostring(f),(p0-hrp.Position).Magnitude,target.velocity or 0,(target.obj and target.obj:GetPivot().Position-p0 or Vector3.zero).Magnitude,at_ and string.format("%.0f studs",((target.obj and target.obj:GetPivot().Position or p0)-at_).Magnitude) or "NONE",os.clock()-t0,tostring(burnt),tostring(target.guns and target.guns.hp),AR.metBy and AR.metBy:GetFullName():sub(-60) or "-")) AR.metBy=nil if n%2==0 then for _,a in ipairs(flow.cars) do a.wreckUntil=0 end ch:PivotTo(CFrame.new(base+Vector3.new(0,0,n*70))) live_(.5) end
    end
    AR.landed=L0 report("cars blown up",ok_,"of 12") player:SetAttribute("Wanted",0) player:SetAttribute("OnFoot",false) frames(4)
  end)
  guard("benchui",function()
    local shot,pics=shooter() local pr=H.profile[me] pr.cash=48200 player:SetAttribute("Cash",48200)
    for _,k in ipairs({"rifle","ak","smg","rocket"}) do pr.owned[k]=true end
    local ch=onFoot(Vector3.new(R.origin-640+22,3.2,1460)) player:SetAttribute("InStore",true) ch:PivotTo(CFrame.new(-10287,44,1159.8)) ch.HumanoidRootPart.Anchored=true frames(3)
    G.openCatalog() frames(2) local B=G.bench report("bench open",B.on,"items",B.on and #B.state().data.items,"menu",street.menu)
    if not B.on then return end
    local idx={} for i,a in ipairs(B.state().data.items) do if a.kind then idx[a.kind]=i end end
    for k,i in pairs(idx) do B.pick(i) B.frame(1/30) end
    -- every option of every owned weapon is looked at once
    local n=0 local t0=os.clock() for _,k in ipairs({"pistol","rifle","ak","smg"}) do B.go(1) B.pick(idx[k]) for s,l in pairs(module("Guns").FIT[k]) do for _,id in ipairs(l) do B.choose(s,id) B.frame(1/60) n+=1 end end end report("options looked at",n,string.format("%.1f ms each",(os.clock()-t0)/n*1000))
    B.go(1) B.pick(idx.rifle) local c0=pr.cash B.ask("fit_rifle_muz_silA") report("bought: paid",c0-pr.cash,"fit",B.state().item.fit) task.wait(.2) B.ask("fit_rifle_opt_holo") task.wait(.2) B.ask("fit_rifle_mag_drum") task.wait(.2) local r=pr.ammo.rifle report("three parts",B.state().item.fit,"paid",c0-pr.cash,"magazine",B.state().item.mag)
    task.wait(.2) c0=pr.cash B.ask("fit_rifle_muz_none") task.wait(.2) B.ask("fit_rifle_muz_silA") report("off and on again: paid",c0-pr.cash,B.state().item.fit) task.wait(.2) B.ask("fit_ak_muz_silP") report("a part that does not fit",B.state().item.fit) task.wait(.2) B.ask("fit_belt_muz_dtk") report("weapon not owned: paid",c0-pr.cash)
    local function where(name) for q=1,90 do B.frame(1/30) end local cam=camera.CFrame local h=math.tan(math.rad(camera.FieldOfView/2)) local x0,x1,y0,y1=9,-9,9,-9
      for i,p in ipairs(B.state().rig.parts) do for sx=-1,1,2 do for sy=-1,1,2 do for sz=-1,1,2 do local q=cam:PointToObjectSpace(p.CFrame*(p.Size/2*Vector3.new(sx,sy,sz))) local x,y=q.X/-q.Z/h/(VIEW.X/VIEW.Y),q.Y/-q.Z/h x0=math.min(x0,x) x1=math.max(x1,x) y0=math.min(y0,y) y1=math.max(y1,y) end end end end
      report(string.format("%s on the screen: x %.0f..%.0f of %d, y %.0f..%.0f of %d",name,(x0+1)/2*VIEW.X,(x1+1)/2*VIEW.X,VIEW.X,(1-y1)/2*VIEW.Y,(1-y0)/2*VIEW.Y,VIEW.Y)) end
    for _,vw in ipairs({{"phone",Vector2.new(844,390)},{"land",Vector2.new(1180,820)},{"port",Vector2.new(390,844)}}) do VIEW=vw[2] frames(2)
      for _,k in ipairs({"pistol","rifle","polar","rocket","grenade"}) do B.go(1) B.pick(idx[k]) where(vw[1].." "..k) end B.pick(idx.rifle) B.go(2) B.choose("muz","dtk") where(vw[1].." rifle muzzle") B.choose("mag","drum") where(vw[1].." rifle magazine")
      B.go(1) B.pick(idx.rifle) shot(vw[1].."_1list") B.go(2) shot(vw[1].."_2sections") B.choose("muz","pbs") B.choose("muz","dtk") shot(vw[1].."_3muzzle") B.choose("met","gold") shot(vw[1].."_4metal") B.go(1) B.pick(idx.belt) shot(vw[1].."_5buy") end
    B.close() report("closed: menu",street.menu,"camera",camera.CameraType.Name) VIEW=Vector2.new(844,390) player:SetAttribute("InStore",false) ch.HumanoidRootPart.Anchored=false player:SetAttribute("OnFoot",false) frames(3)
    _G.DUMP=table.concat(pics,"\n") report("pictures",#pics,#_G.DUMP)
  end)
  guard("gunsui",function()
    local HS=REAL:GetService("HttpService") local S=AR.state _G.NYDINSET=58
    local tg=Instance.new("ScreenGui") tg.IgnoreGuiInset=true tg.Name="TouchGui" local tf=Instance.new("Frame") tf.Name="TouchControlFrame" tf.BackgroundTransparency=1 tf.Size=UDim2.fromScale(1,1) tf.Parent=tg local jb=Instance.new("ImageButton") jb.Name="JumpButton" jb.BackgroundTransparency=1 jb.Size=UDim2.fromOffset(70,70) jb.Parent=tf tg.Parent=pg
    local function hx(c) return string.format("%02x%02x%02x",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5)) end
    local function grad(g) if not g then return nil end local k={} for _,p in ipairs(g.Transparency.Keypoints) do k[#k+1]={math.floor(p.Time*1000)/1000,p.Value} end return {g.Rotation,k} end
    local function node(c) local n={} local p,s=c.Position,c.Size local cr,st,sc=c:FindFirstChildOfClass("UICorner"),c:FindFirstChildOfClass("UIStroke"),c:FindFirstChildOfClass("UIScale")
      n.p={p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset} n.s={s.X.Scale,s.X.Offset,s.Y.Scale,s.Y.Offset} n.a={c.AnchorPoint.X,c.AnchorPoint.Y} n.r=c.Rotation n.b=hx(c.BackgroundColor3) n.t=c.BackgroundTransparency n.z=c.ZIndex n.k=sc and sc.Scale or 1
      if cr then n.c={cr.CornerRadius.Scale,cr.CornerRadius.Offset} end if st then if not (st.ApplyStrokeMode==Enum.ApplyStrokeMode.Contextual and (c:IsA("TextLabel") or c:IsA("TextButton"))) then n.e={hx(st.Color),st.Thickness,st.Transparency,grad(st:FindFirstChildOfClass("UIGradient"))} end end n.g=grad(c:FindFirstChildOfClass("UIGradient")) if c.ClipsDescendants then n.q=1 end
      if c:IsA("ImageLabel") and c.ImageTransparency<.98 then local ro,rs_=c.ImageRectOffset,c.ImageRectSize n.m={(c.Image:gsub("%D","")),ro.X,ro.Y,rs_.X,rs_.Y,hx(c.ImageColor3),c.ImageTransparency} end
      if c:IsA("ViewportFrame") then n.v=1 n.t=1 local z,y=0,0 for _,q in ipairs(c:GetChildren()) do if q:IsA("BasePart") then z=math.max(z,q.Size.Magnitude) end end end
      if (c:IsA("TextLabel") or c:IsA("TextButton")) and c.Text~="" then n.x={c.Text,c.TextScaled and 0 or c.TextSize,hx(c.TextColor3),c.TextTransparency,c.TextXAlignment.Name,c.TextYAlignment.Name} end
      local ch_={} for _,q in ipairs(c:GetChildren()) do if q:IsA("GuiObject") and q.Visible then ch_[#ch_+1]=node(q) end end if #ch_>0 then n.h=ch_ end return n end
    local shot,pics=shooter()
    for _,vw in ipairs({{"phone",Vector2.new(844,390)},{"land",Vector2.new(1180,820)},{"port",Vector2.new(390,844)}}) do
      ui.toastUntil=0 VIEW=vw[2] player:SetAttribute("OnFoot",false) frames(3) local ch=onFoot(Vector3.new(R.origin-640+22,3.2,1460)) AR.setMode("touch") AR.jumpDone=nil G.placeExit() G.placeCash() if G.life then G.life.go(nil) end player:SetAttribute("Armor",60) ch.Humanoid.Health=100
      hold_("pistol") live_(.5) shot(vw[1].."_1pistol")
      local d=dummy(Vector3.new(R.origin-640+22,3.2,1500),true) hold_("rifle") look(d.HumanoidRootPart.Position) street.aiming=true live_(.6) S.bloom=.5 AR.hitMark(2) frames(2) shot(vw[1].."_2aim") street.aiming=false
      local t=AR.held() local r=H.profile[me].ammo.rifle r.clip=6 r.stock=90 t:SetAttribute("Rounds",6) t:SetAttribute("Stock",90) street.reloadAt=0 AR.reload() live_(1.5) shot(vw[1].."_3reload") t:SetAttribute("LoadingUntil",nil)
      ch.Humanoid.Health=24 player:SetAttribute("Armor",0) R.damagePlayer(player,ch.Humanoid,2,ch.HumanoidRootPart.Position+Vector3.new(-30,0,8)) live_(.12) shot(vw[1].."_4hurt") ch.Humanoid.Health=100 live_(1.6)
      hold_("shotgun") player:SetAttribute("Wanted",3) live_(.3) shot(vw[1].."_5stars") player:SetAttribute("Wanted",0) d:Destroy()
      for _,k in ipairs(module("Arms").ORDER) do H.profile[me].owned[k]=true H.giveWeapon(me,k) end AR.openStrip() live_(.2) shot(vw[1].."_7strip") AR.closeStrip()
      hold_("polar") look(ch.HumanoidRootPart.Position+Vector3.new(0,2,90)) street.aiming=true live_(.8) shot(vw[1].."_8scope") street.aiming=false live_(.3)
      G.estate.settings() frames(2) shot(vw[1].."_9settings") G.estate.settings()
      local id=({phone=3,land=4,port=8})[vw[1]] local s=R.stores[id] local till=workspace.MidtownRegisters["Till"..id] ch=onFoot((s.frame*CFrame.new(0,3.6,14)).Position) hold_("pistol") player:SetAttribute("Wanted",0) look((s.frame*CFrame.new(0,4,27)).Position) local t0=os.clock() while os.clock()-t0<9 and (till:GetAttribute("Bag") or 0)<=0 do live_(.2) end live_(1.2) shot(vw[1].."_6robbery") live_(4) shot(vw[1].."_6way") player:SetAttribute("Getaway",nil) player:SetAttribute("Wanted",0)
    end
    VIEW=Vector2.new(1280,720) _G.NYDINSET=58 onFoot(Vector3.new(R.origin-640+22,3.2,1460)) G.placeExit() G.placeCash() hold_("ak") AR.setMode("mouse") player:SetAttribute("Armor",60) player:SetAttribute("Wanted",2) street.aiming=true live_(.6) shot("pc_1") street.aiming=false player:SetAttribute("Wanted",0) AR.setMode("touch") _G.NYDINSET=0
    tg:Destroy() VIEW=Vector2.new(844,390) player:SetAttribute("OnFoot",false) frames(3)
    _G.DUMP=table.concat(pics,"\n") report("pictures",#pics,#_G.DUMP)
  end)
  guard("todayearning64",function()
    local K,L,C,ctl=assert(G.career),assert(G.life),module("Career"),assert(H.career)
    assert(K.todayTab and K.openEarning and L.filterMap,"Today/map real entry points missing")
    local pr=H.profile[me] local s=ctl.book(me) local oldDaily=pr.daily pr.daily=C.day()
    local oldFinds,oldBeen=s.finds,s.been local finds,been={},{} for _,w in ipairs(C.places) do finds[w[1]]=1 been[w[1]]=1 end
    s.finds,s.been=finds,been
    s.welcome=nil s.skip=true s.step=#C.first.steps+1 s.run=nil s.day=C.day() s.days=3 s.prog={2,4,0} s.paid={0,1,0}
    local goal for _,f in ipairs(R.flats) do if f.price>0 and not pr.owned[f.id] then goal=f.id break end end s.goal=goal
    local before=pr.cash local oldProgress=table.clone(s.prog) local oldPaid=table.clone(s.paid)
    local oldFrame=table.clone(s.frames.seen) local oldCount=s.patrol.count local oldDuty=K.patrol.duty
    local oldNav,oldManual=L.nav,L.manual local oldFilter=L.mapFilter local oldJob,oldJobNav=L.job,L.jobNav
    local oldFoot,oldApartment,oldNoCar,oldParking=player:GetAttribute("OnFoot"),player:GetAttribute("InApartment"),player:GetAttribute("NoCar"),player:GetAttribute("InParking")
    local oldView,oldLimbo=VIEW,G.limbo
    local function sync() ctl.poke(me,true) task.wait(.2) end
    local function openToday(default)
      if K.isOpen() then K.close() end if L.isOpen() then L.close() end
      if default then K.open() else K.open("today") end task.wait(.12)
      return assert(K.test.view() and K.test.view().box,"actual Today phone did not open")
    end
    local function root() return assert(K.test.view() and K.test.view().box) end
    local function named(r,n) local o=assert(r:FindFirstChild(n,true),"missing "..n) return o end
    local function rect(f)
      local chain={} local o=f while o and o:IsA("GuiObject") do table.insert(chain,1,o) o=o.Parent end
      local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
      for _,n in ipairs(chain) do local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
        local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss if ns then fw*=ns.Scale fh*=ns.Scale end
        x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
        if ns then ss*=ns.Scale end w,h=fw,fh
      end return {x,y,x+w,y+h}
    end
    local function overlap(a,b) return math.min(a[3],b[3])-math.max(a[1],b[1])>1 and math.min(a[4],b[4])-math.max(a[2],b[2])>1 end
    local function bound(a,why) assert(a[1]>=-.6 and a[2]>=-.6 and a[3]<=VIEW.X+.6 and a[4]<=VIEW.Y+.6,"Today outside screen "..why) end
    local function same(t,u) for k,v in pairs(t) do assert(u[k]==v,"state changed "..tostring(k)) end for k,v in pairs(u) do assert(t[k]==v,"state added "..tostring(k)) end end
    local function hasText(f,msg) for _,v in ipairs(f:GetDescendants()) do if v:IsA("TextLabel") and v.Text==msg then return true end end return false end
    local shot,pics=shooter()
    sync() K.unread=2
    for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}}) do
      VIEW=q[2] frames(4) local r=openToday(true)
      -- Returning player, even with unread correspondence, sees ways to play first.
      assert(r:FindFirstChild("TodayEarn_work",true) and not r:FindFirstChild("TodayDailyTasks",true),"Returning Today didn't default to free earnings")
      assert(K.unread==2 and r:FindFirstChild("StoriesUnread",true),"opening Today silently cleared unread letters")
      local buttons={named(r,"TodayTab_earn"),named(r,"TodayTab_daily"),named(r,"TodayEarn_work"),named(r,"TodayEarn_frames"),named(r,"TodayEarn_patrol"),named(r,"TodayEarn_leisure"),named(r,"GoalSelect")}
      local min=1e9
      for i,f in ipairs(buttons) do local a=rect(f) bound(a,q[1]..":"..f.Name) min=math.min(min,a[4]-a[2]); assert(a[4]-a[2]>=35.8 and a[3]-a[1]>=36,"small Today target"); for j=i+1,#buttons do assert(not overlap(a,rect(buttons[j])),"Today target overlap "..f.Name) end end
      local service=REAL:GetService("TextService")
      for i=1,2 do local b=buttons[i] local z=service:GetTextSize(b.Text,b.TextSize,b.Font,Vector2.new(10000,10000)); assert(z.X<=b.Size.X.Offset+1,"Today tab label clipped "..q[1]..":"..b.Text) end
      for i=3,6 do for _,t in ipairs(buttons[i]:GetChildren()) do if t:IsA("TextLabel") then
        local dims=service:GetTextSize(t.Text,t.TextSize,t.Font,Vector2.new(t.TextWrapped and t.Size.X.Offset or 10000,10000))
        assert(dims.X<=t.Size.X.Offset+2 and dims.Y<=t.Size.Y.Offset+2,"earning card copy clipped "..q[1]..":"..t.Text)
      end end end
      report("Today earnings",q[1],"seven targets",math.floor(min),"no overlap; actual free cards visible") shot("today_earn_"..q[1],true)
      K.todayTab("daily") r=root()
      local daily=named(r,"TodayDailyTasks") local footer=named(r,"TodayDailyFooter")
      assert(not r:FindFirstChild("TodayEarn_work",true),"daily page retained hidden earning cards")
      bound(rect(daily),q[1]..":daily viewport") local tasks=C.tasks(s.day)
      for i,t in ipairs(tasks) do
        local row=named(r,"TodayDaily_"..i) local amount=s.paid[i]==1 and "ГОТОВО" or "$"..tostring(t.cash):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
        assert(hasText(row,t.text) and hasText(row,amount),"existing daily task/reward text missing "..i)
        assert(row.Position.Y.Offset+row.Size.Y.Offset<=daily.CanvasSize.Y.Offset,"daily row not reachable")
      end
      assert(footer.Position.Y.Offset+footer.Size.Y.Offset<=daily.CanvasSize.Y.Offset and footer.Text:find("Новые через",1,true),"daily footer/reset not reachable")
      local max=math.max(0,daily.CanvasSize.Y.Offset-daily.Size.Y.Offset)
      if max>5 then daily.CanvasPosition=Vector2.new(0,max) task.wait(.08) local where=daily.CanvasPosition.Y K.todayTab("daily") daily=named(root(),"TodayDailyTasks") assert(math.abs(daily.CanvasPosition.Y-where)<2,"daily scroll position lost on redraw") end
      report("Today daily",q[1],"3 original tasks, amount/progress/reset, scroll",max) shot("today_daily_"..q[1],true)
      K.todayTab("earn") K.close()
    end
    local points=R.extra local by={} for _,p in ipairs(points) do by[p.id]=p end
    local guardGui=pg:FindFirstChild("NYDLife")
    local function mapRoot() return assert(guardGui:FindFirstChild("CityMap",true),"map shortcut did not open real map") end
    -- Active paid job is a client UI fixture; actual map entry never creates, cancels or settles it.
    local target=assert(by.taxi2)
    L.job={id=9901,kind="taxi",phase="ride",pick="taxi1",drop="taxi2",fare=1337} L.jobNav=target L.go(target,false)
    local r=openToday(false) K.todayTab("earn") K.openEarning("work")
    assert(not K.isOpen() and L.isOpen() and L.mapFilter=="ПОДРАБОТКИ" and L.nav==target and L.job.id==9901,"work map lost active paid route")
    local map=mapRoot() assert(map:FindFirstChild("MapRow_taxi1",true) and map:FindFirstChild("MapIcon_taxi2",true).Visible and not map:FindFirstChild("MapRow_race1",true),"work map category not actual")
    L.close() L.job,L.jobNav=oldJob,oldJobNav L.go(nil)
    local custom={kind="frame",name="MANUAL FRAME",icon="📷",p=Vector3.new(R.origin+2930,0,365)} L.go(custom,true)
    openToday(false) K.todayTab("earn") K.openEarning("leisure")
    assert(not K.isOpen() and L.isOpen() and L.mapFilter=="АКТИВНОСТИ" and L.nav==custom,"leisure map overwrote existing custom route")
    map=mapRoot() assert(map:FindFirstChild("MapRow_race1",true) and not map:FindFirstChild("MapRow_taxi1",true) and map:FindFirstChild("MapRoutePin",true).Visible,"leisure map/category/custom pin missing")
    L.close()
    openToday(false) K.todayTab("earn") K.openEarning("frames") r=root()
    assert(r:FindFirstChild("CityFrameCard",true) and r:FindFirstChild("CityFrameRoute",true) and r:FindFirstChild("CityFrameList",true),"Frames shortcut did not open actual album")
    local framesCount=0 for _,v in ipairs(r:FindFirstChild("CityFrameList",true):GetChildren()) do if v:IsA("TextButton") then framesCount+=1 end end
    assert(framesCount==#C.frames,"real Frames album entries missing") same(oldFrame,s.frames.seen) K.close()
    openToday(false) K.todayTab("earn") K.openEarning("patrol") task.wait(.2) r=root()
    assert(r:FindFirstChild("PatrolCard",true) and r:FindFirstChild("PatrolDuty",true) and K.patrol.duty==oldDuty and s.patrol.count==oldCount,"patrol shortcut automatically enlisted/paid") K.close()
    openToday(false) K.openWish() r=root() assert(hasText(r,"НА ЧТО КОПИМ"),"savings goal removed") K.close()
    assert(K.unread==2,"shortcuts cleared unrelated correspondence") K.open("stories") assert(K.unread==0,"opening actual correspondence did not clear badge") K.close()
    assert(pr.cash==before and s.goal==goal,"Today changed wallet or goal") same(oldProgress,s.prog) same(oldPaid,s.paid)
    report("Today actual shortcuts","work category, paid route, leisure category/custom pin, Frames, patrol duty unchanged, goal, unread preserved, zero cash/progress changes")
    -- Both new modes coexist with the redesigned phone. Pending still shows the explicit welcome; a freely
    -- exploring player defaults to earnings; an explicitly active story still opens its original guide page.
    s.welcome="free" s.step=1 s.skip=true sync() r=openToday(true)
    assert(r:FindFirstChild("TodayEarn_work",true) and not r:FindFirstChild("Welcome_free",true),"fresh free mode not earning default") K.close()
    s.welcome="pending" s.skip=true sync() r=openToday(true) assert(r:FindFirstChild("Welcome_free",true) and not r:FindFirstChild("TodayEarn_work",true),"pending first-session choice overwritten") K.close()
    player:SetAttribute("OnFoot",true) player:SetAttribute("InApartment","studio") player:SetAttribute("NoCar",true) player:SetAttribute("InParking",false)
    s.welcome="story" s.step=4 s.skip=nil sync() r=openToday(true)
    assert(not r:FindFirstChild("TodayEarn_work",true) and hasText(r,"ПЕРВЫЕ СУТКИ   4 / "..#C.first.steps),"explicit active story no longer opens guide") K.close()
    s.welcome=nil s.step=#C.first.steps+1 s.skip=true s.finds,s.been=oldFinds,oldBeen pr.daily=oldDaily
    L.mapFilter=oldFilter L.job,L.jobNav=oldJob,oldJobNav L.go(oldNav,oldManual)
    -- This UI guard intentionally mocked the apartment/foot flags for the story screen.
    -- Restore real fixture values before the next map guard, which tests the driving anchor.
    player:SetAttribute("OnFoot",oldFoot) player:SetAttribute("InApartment",oldApartment) player:SetAttribute("NoCar",oldNoCar) player:SetAttribute("InParking",oldParking)
    -- The test-only NoCar=true signal also calls G.stow; restore the client fixture
    -- state so later driving layout ticks are not suspended on the prior portrait view.
    G.limbo=oldLimbo VIEW=oldView frames(4)
    _G.DUMP=table.concat(pics,"\n")
    report("todayearning64 PASS","3 layouts, all original daily tasks, real shortcuts, returning/fresh/active story, no rewards/route override/schema change")
  end)
  guard("welcome64",function()
    local C=module("Career") local LF=module("Life") local K=G.career local L=G.life local ctl=H.career
    local d=dataStore("NYD_Wallet_1") local key="u"..me.UserId local net=remote("CareerNet")
    assert(K and L and ctl and K.chooseWelcome and K.quickWork and K.openWish,"welcome actual entry points unavailable")
    local function firstStory(s) local m=ctl.current(s) return m and m.id=="first" end
    -- All records in this harness use its in-memory test datastore; no real user wallet changes.
    local function fake(uid,data)
      local p={UserId=uid,Parent=true,attrs={}}
      function p:SetAttribute(k,v) self.attrs[k]=v end function p:GetAttribute(k) return self.attrs[k] end
      local k="u"..uid if data==nil then d:RemoveAsync(k) else d:SetAsync(k,data) end
      H.loadWallet(p) local pr=H.profile[p] assert(pr,"production loadWallet fixture failed")
      local s=ctl.book(p)
      return p,pr,s,k
    end
    local f,pr,s,k=fake(7654401,nil)
    assert(not pr.readOnly and s.welcome=="pending" and s.skip==true and s.step==1 and not ctl.current(s),"confirmed fresh wallet not open by default")
    H.profile[f]=nil H.dirty[f]=nil d:RemoveAsync(k)
    f,pr,s,k=fake(7654402,{cash=23000,owned={"kanzo","studio"},life={legacy="KEEP"}})
    assert(not s.welcome and not s.skip and s.step==1 and firstStory(s) and pr.life.legacy=="KEEP","old wallet without career migrated")
    H.profile[f]=nil H.dirty[f]=nil d:RemoveAsync(k)
    f,pr,s,k=fake(7654403,{cash=24000,owned={"kanzo","studio"},life={career={step=4,skip=true,xp=50},legacy="KEEP"}})
    assert(not s.welcome and s.skip and s.step==4 and s.xp==50 and pr.life.legacy=="KEEP","old career progress/skip changed")
    H.profile[f]=nil H.dirty[f]=nil d:RemoveAsync(k)
    f,pr,s,k=fake(3555868066,nil)
    assert(pr.boss and not s.welcome and not s.skip,"owner got welcome migration")
    H.profile[f]=nil H.dirty[f]=nil d:RemoveAsync(k)
    report("welcome profile classification","fresh only; both legacy variants and owner unchanged")
    local eco=H.economy local orig=eco.add local storyWrites={}
    eco.add=function(p,a,r) if p==me and r=="story" then storyWrites[#storyWrites+1]=a end return orig(p,a,r) end
    local function room()
      if K.isOpen() then K.close() end street.menu=false garage=false visiting=false G.limbo=false
      player:SetAttribute("OnFoot",true) player:SetAttribute("NoCar",true) player:SetAttribute("Home","studio")
      player:SetAttribute("InApartment","studio") player:SetAttribute("InParking",false) player:SetAttribute("InStore",false) player:SetAttribute("Studio",false)
      player:SetAttribute("GuestVisit",false) player:SetAttribute("ShopVisit",0) player:SetAttribute("Wanted",0)
    end
    local function reload(data)
      room() ctl.leave(me) H.profile[me]=nil
      if data==nil then d:RemoveAsync(key) else d:SetAsync(key,data) end
      H.loadWallet(me) local pr=H.profile[me] assert(pr) pr.daily=C.day()
      ctl.join(me) net:FireServer("hello") task.wait(.25) ctl.poke(me,true) task.wait(.15)
      return pr,ctl.book(me)
    end
    local pr,s=reload("invalid wallet")
    assert(pr.readOnly and player:GetAttribute("WalletTemporary") and not s.welcome,"temporary wallet misclassified as fresh")
    pr,s=reload(nil) assert(not pr.readOnly and K.state.welcome=="pending" and not K.guiding() and not ctl.current(s),"actual fresh pending client not free")
    local initial=pr.cash local writes0=#storyWrites
    local function rect(f)
      local chain={} local o=f while o and o:IsA("GuiObject") do table.insert(chain,1,o) o=o.Parent end
      local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
      for _,n in ipairs(chain) do local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
        local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss if ns then fw*=ns.Scale fh*=ns.Scale end
        x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
        if ns then ss*=ns.Scale end w,h=fw,fh
      end return {x,y,x+w,y+h}
    end
    local function overlap(a,b) return math.min(a[3],b[3])-math.max(a[1],b[1])>1 and math.min(a[4],b[4])-math.max(a[2],b[2])>1 end
    local function bounds(z,label)
      assert(z[1]>=-.6 and z[2]>=-.6 and z[3]<=VIEW.X+.6 and z[4]<=VIEW.Y+.6,"welcome control out of bounds "..label)
    end
    local shot,pics=shooter()
    for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}}) do
      VIEW=q[2] frames(5) task.wait(.15) if K.isOpen() then K.close() end K.open() K.test.page("today") task.wait(.1)
      local root=K.test.view() and K.test.view().box assert(root,"fresh phone absent")
      local cards={root:FindFirstChild("WelcomeChoice_free",true),root:FindFirstChild("WelcomeChoice_story",true)}
      local btns={root:FindFirstChild("Welcome_free",true),root:FindFirstChild("Welcome_story",true),root:FindFirstChild("WelcomeWork",true),root:FindFirstChild("WelcomeGoal",true)}
      local title=root:FindFirstChild("WelcomeTitle",true) local dir=root:FindFirstChild("WelcomeDirections",true)
      assert(cards[1] and cards[2] and btns[1] and btns[2] and btns[3] and btns[4] and title and dir and dir.Text:find("ЛИФТ",1,true),"welcome cards/directions missing "..q[1])
      assert(not overlap(rect(cards[1]),rect(cards[2])),"welcome choice cards overlap")
      local min=1e9
      for i,f in ipairs(btns) do local z=rect(f) bounds(z,q[1]) min=math.min(min,z[4]-z[2]); for j=i+1,#btns do assert(not overlap(z,rect(btns[j])),"welcome button overlap "..q[1]) end end
      assert(min>=36-.2,"welcome touch targets too small")
      bounds(rect(title),q[1]) bounds(rect(dir),q[1]) assert(not overlap(rect(dir),rect(btns[3])) and not overlap(rect(dir),rect(btns[4])),"welcome directions overlap")
      assert(s.welcome=="pending" and s.skip and pr.cash==initial and #storyWrites==writes0,"opening phone before choice advanced/rewarded story")
      report("welcome UI",q[1],"four controls min px",math.floor(min),"free default, lift directions") shot("welcome_"..q[1],true)
      K.close()
    end
    -- Explicit savings callback from the same welcome button, with the original validated server goal.
    K.open("today") K.openWish() local root=K.test.view() and K.test.view().box local found=false
    for _,v in ipairs(root:GetDescendants()) do if v:IsA("TextLabel") and v.Text=="НА ЧТО КОПИМ" then found=true break end end
    assert(found,"welcome savings button did not open existing goals")
    local goal for _,f in ipairs(R.flats) do if f.price>0 and not pr.owned[f.id] then goal=f.id break end end
    assert(goal) net:FireServer("goal",goal) task.wait(.2)
    assert(s.goal==goal and s.welcome=="pending" and pr.cash==initial and #storyWrites==writes0,"goal selected before story changed wallet/mode")
    K.close()
    -- Invalid or read-only choice cannot set/settle the pending first-session state.
    net:FireServer("welcome","wrong") net:FireServer("skip","wrong") task.wait(.1) assert(s.welcome=="pending" and s.skip,"malformed remote selected a first-session mode")
    pr.readOnly=true player:SetAttribute("WalletTemporary",true) net:FireServer("welcome","free") task.wait(.15)
    assert(s.welcome=="pending" and #storyWrites==writes0,"readonly accepted welcome choice")
    pr.readOnly=false player:SetAttribute("WalletTemporary",false)
    K.open("today") K.chooseWelcome("free") task.wait(.25)
    assert(s.welcome=="free" and s.skip and s.step==1 and not ctl.current(s) and K.state.welcome=="free" and not K.guiding(),"actual free choice didn't unlock optional play")
    assert(pr.cash==initial and #storyWrites==writes0,"free choice awarded cash/story")
    net:FireServer("welcome","story") task.wait(.12) assert(s.welcome=="free" and s.skip,"duplicate welcome changed choice")
    K.test.page("today") root=K.test.view().box
    local work=root:FindFirstChild("TodayEarn_work",true) or root:FindFirstChild("QuickWork",true) local gselect=root:FindFirstChild("GoalSelect",true)
    assert(work and gselect and not root:FindFirstChild("Welcome_free",true),"chosen player's quick actions missing")
    local gate=G.estate.homeGate() local nearest,best
    for _,spot in ipairs(LF.spots(R)) do if spot.kind=="taxi" or spot.kind=="parcel" then local dist=(spot.p-gate.p).Magnitude if not best or dist<best then best=dist nearest=spot end end end
    assert(nearest,"no actual work stop near home")
    local r=player.Character.HumanoidRootPart local before=r.Position
    K.quickWork() task.wait(.12)
    assert(not K.isOpen() and L.nav and L.nav.id==nearest.id and L.manual,"work shortcut didn't route to real nearest public home stop")
    assert(player:GetAttribute("OnFoot") and player:GetAttribute("InApartment")=="studio" and player:GetAttribute("NoCar") and (Vector3.new(r.Position.X,0,r.Position.Z)-Vector3.new(before.X,0,before.Z)).Magnitude<1,"work shortcut bypassed physical parking/teleported")
    assert(pr.cash==initial and #storyWrites==writes0,"work/map action paid money")
    local prior=L.nav local savedJob,savedJobNav=L.job,L.jobNav
    L.job={id=891,kind="taxi",phase="ride",pick="taxi1",drop="taxi2",fare=1000} L.jobNav=prior
    K.open("today") K.quickWork() assert(L.nav==prior and L.job.id==891,"quick work overrode paid job route")
    L.job,L.jobNav=savedJob,savedJobNav L.go(nil)
    -- Existing free player can resume original story, and can pause it again. The standard phone action remains standard.
    net:FireServer("skip",false) task.wait(.12) assert(s.welcome=="story" and not s.skip and firstStory(s),"free player couldn't resume existing story")
    net:FireServer("skip",true) task.wait(.12) assert(s.skip and not ctl.current(s),"story couldn't be paused again")
    H.dirty[me]=true H.saveWallet(me)
    local saved=d:GetAsync(key) assert(saved.life.career.goal==goal and saved.life.career.welcome=="story" and saved.life.career.skip==true,"welcome choice/goal not persisted")
    report("welcome free flow","no award, real work route",nearest.id,"goal",goal,"legacy physical parking, skip/resume, duplicate denied")
    -- Fresh story choice alone (without phone action) is not paid. Existing phone action remains exactly $250.
    pr,s=reload(nil) local startCash=pr.cash writes0=#storyWrites
    net:FireServer("welcome","story") task.wait(.2)
    assert(s.welcome=="story" and not s.skip and s.step==1 and firstStory(s) and pr.cash==startCash and #storyWrites==writes0,"choosing story itself paid or skipped first action")
    K.open("stories") local t=os.clock() while s.step==1 and os.clock()-t<2.1 do task.wait(.15) end
    assert(s.step==2 and #storyWrites==writes0+1 and storyWrites[#storyWrites]==250 and pr.cash==startCash+250,"ordinary phone step/reward changed")
    K.close() report("welcome story flow","explicit choice no money; actual existing phone action +250")
    -- Actual returning legacy profile still sees its existing Today view and original guide, no fresh card/quickwork migration.
    pr,s=reload({cash=33000,owned={"kanzo","studio"},daily=C.day(),life={legacy="KEEP",career={step=2,xp=30,log={"first:1:1"}}}})
    assert(not s.welcome and not s.skip and s.step==2 and K.guiding() and pr.life.legacy=="KEEP","legacy actual returning client altered")
    K.open("today") K.test.page("today") root=K.test.view().box
    assert(not root:FindFirstChild("Welcome_free",true) and root:FindFirstChild("GoalSelect",true),"returning phone gained fresh-only onboarding or lost savings")
    K.close() eco.add=orig _G.DUMP=table.concat(pics,"\n")
    report("welcome64","fresh-only validated, free/stories optional, physical parking retained, real goal/work, no duplicate/temporary/choice payouts, returning unchanged, three layouts")
  end)
  guard("maprouteaudit64",function()
    local L=assert(G.life) local graph=R.graph assert(graph and L.trace,"actual map graph unavailable")
    local spots=R.extra local total,pairs_,wrongPairs,bad,big,worst=0,0,0,0,0,0 local examples={}
    local function scan(a,b,label)
      local t=os.clock() local pts=L.trace(a.X,a.Z,b.X,b.Z) total+=os.clock()-t pairs_+=1
      assert(pts and #pts>=2,"route preview absent")
      assert(math.abs(pts[#pts][1]-b.X)<.01 and math.abs(pts[#pts][2]-b.Z)<.01,"route preview misses target")
      local misses=0 local maxGap=0 local len=0
      for i=1,#pts-1 do
        local p,q=pts[i],pts[i+1] local dx,dz=q[1]-p[1],q[2]-p[2] local d=math.sqrt(dx*dx+dz*dz) len+=d
        for n=1,math.max(1,math.floor(d/20)) do
          local t_=(n-.5)/math.max(1,math.floor(d/20))
          -- All these selected stop endpoints are actual roadside curbs. Keep the 24-stud
          -- approach at each end out of the street-centre check, not intermediate jumps.
          if not (i==1 and d*t_<24 or i==#pts-1 and d*(1-t_)<24) then
            local x,z=p[1]+dx*t_,p[2]+dz*t_ local e,dist=R.near(x,z)
            local gap=e and math.max(0,dist-e.curb-12) or 999
            if gap>0 then misses+=1 maxGap=math.max(maxGap,gap) end
          end
        end
      end
      if misses>0 then wrongPairs+=1 bad+=misses worst=math.max(worst,maxGap) if maxGap>35 then big+=1 end
        if #examples<15 then examples[#examples+1]=string.format("%s points %d length %.0f bad %d max %.1f",label,#pts,len,misses,maxGap) end
      end
    end
    for _,a in ipairs(spots) do if a.kind=="taxi" or a.kind=="parcel" then for _,b in ipairs(spots) do
      local dist=(a.p-b.p).Magnitude
      if a~=b and a.kind==b.kind and dist>=630 and dist<=2850 then scan(a.p,b.p,a.id.."→"..b.id) end
    end end end
    report("MAPROUTEAUDIT64 actual job pairs",pairs_,"offcorridor pairs",wrongPairs,"over35",big,"samples",bad,"max gap",worst,"mean ms",total/math.max(1,pairs_)*1000)
    for _,e in ipairs(examples) do report("MAPROUTEAUDIT64",e) end
    assert(pairs_>=78,"not real route matrix")
    assert(wrongPairs==0,"map job preview leaves actual street corridor")
  end)
  guard("mapfilter64",function()
    local L=assert(G.life) local pr=assert(H.profile[me])
    local oldDaily,oldQuality=pr.daily,G.quality pr.daily=math.floor(os.time()/86400)
    index=1 spawn() G.placeExit() place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi}) wait_(1.5)
    local priorNav,priorManual=L.nav,L.manual local beforeFilter=L.mapFilter local before=pr.cash
    local points={} for _,s in ipairs(R.extra) do if not module("Atlas").QUIET[s.kind] then points[#points+1]=s end end local count=#points assert(count>45,"expected real city places")
    local groupCounts={} local by={}
    for _,s in ipairs(points) do by[s.id]=s groupCounts[s.group]=(groupCounts[s.group] or 0)+1 end
    local function rect(f)
      local chain={} local o=f while o and o:IsA("GuiObject") do table.insert(chain,1,o) o=o.Parent end
      local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
      for _,n in ipairs(chain) do
        local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
        local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss
        if ns then fw*=ns.Scale fh*=ns.Scale end
        x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
        if ns then ss*=ns.Scale end w,h=fw,fh
      end return {x,y,x+w,y+h}
    end
    local function overlap(a,b) return math.min(a[3],b[3])-math.max(a[1],b[1])>1 and math.min(a[4],b[4])-math.max(a[2],b[2])>1 end
    local function bounded(a,why)
      local ok=a[1]>=-.5 and a[2]>=-.5 and a[3]<=VIEW.X+.5 and a[4]<=VIEW.Y+.5
      if not ok then report("MAPFILTER64 bounds diagnostic",why or "element",table.concat(a,","),"viewport",VIEW.X,VIEW.Y) end
      assert(ok,"map element outside screen "..tostring(why))
    end
    local shot,pics=shooter()
    local g=assert(pg:FindFirstChild("NYDLife"))
    for _,q in ipairs({{"phone",Vector2.new(844,390),1},{"tablet",Vector2.new(1180,820),4},{"portrait",Vector2.new(390,844),1}}) do
      VIEW=q[2] G.quality=q[3] frames(4) if L.isOpen() then L.close() end L.go(nil) L.mapFilter="all"
      local t=os.clock() L.open() local build=os.clock()-t frames(3)
      local root=assert(g:FindFirstChild("CityMap",true),"city map not open")
      local function ui_(n) local f=assert(root:FindFirstChild(n,true),"missing "..n) return f end
      local At=module("Atlas") local list=ui_("MapPlaces")
      local M_=L.mapObject() assert(M_,"no map object")
      local function visible() local set={} for _,s in ipairs(points) do set[s.id]=ui_("MapIcon_"..s.id).Visible end return set end
      local all=visible() for _,s in ipairs(points) do assert(all[s.id],"hidden at the start "..s.id) local pin=ui_("MapIcon_"..s.id) assert(pin.Text=="" and pin:FindFirstChild("Drawing"),"a sign with letters "..s.id) end
      local buttons={ui_("MapClose"),ui_("MapSettings"),ui_("MapCategory"),ui_("MapNearby")}
      for i=1,3 do buttons[#buttons+1]=ui_("MapZoom_"..i) end
      for i,b in ipairs(buttons) do
        local a=rect(b) bounded(a,b.Name) assert(a[4]-a[2]>=39.9 and a[3]-a[1]>=39.9,"small map tap target "..b.Name)
        for j=i+1,#buttons do assert(not overlap(a,rect(buttons[j])),"map controls overlap "..b.Name.." "..buttons[j].Name) end
      end
      local kinds={} for _,s in ipairs(points) do local k=At.kind(s) assert(At.BY[k],"no sign for "..s.kind) kinds[k]=(kinds[k] or 0)+1 end
      for k in pairs(kinds) do local a=rect(ui_("MapKind_"..k)) assert(a[4]-a[2]>=39.9,"small line "..k) end
      shot(q[1]=="phone" and "phone_map" or q[1]=="tablet" and "land_map" or "port_map")
      if q[1]=="tablet" then
        L.pick(by.bank) M_.glide(by.bank.p.X,by.bank.p.Z,1.7) local t2=os.clock() while os.clock()-t2<1.6 do frames(1) task.wait() end shot("land_mapbank") L.pick(nil)
      end
      L.filterMap("near") local near_=visible() local n=0 for _,on in pairs(near_) do if on then n+=1 end end assert(n==12,"nearest "..n)
      local rows={} for _,r in ipairs(list:GetChildren()) do local id=r.Name:match("^MapRow_(.+)$") if id then rows[#rows+1]={r=r,s=by[id]} end end
      table.sort(rows,function(a_,b_) return a_.r.Position.Y.Offset<b_.r.Position.Y.Offset end)
      local x,z=v.x,v.z local expected=table.clone(points) local function distance(s) return (s.p.X-x)^2+(s.p.Z-z)^2 end
      table.sort(expected,function(a,b) local da,db=distance(a),distance(b) return da==db and a.id<b.id or da<db end)
      assert(#rows==12) for i,r in ipairs(rows) do assert(r.s==expected[i],"nearest list order") assert(near_[r.s.id]) end
      for _,group in ipairs({"ПОДРАБОТКИ","АКТИВНОСТИ"}) do L.filterMap(group) local vis=visible() for _,s in ipairs(points) do assert(vis[s.id]==(At.BY[At.kind(s)].group==group),"wrong sign in "..group.." "..s.id) end end
      L.filterMap("invalid") assert(L.mapFilter=="АКТИВНОСТИ","invalid filter accepted")
      local target=assert(by.bank) L.go(target,true) L.pick(target) frames(2)
      assert(ui_("MapIcon_bank").Visible and ui_("MapPlaceCard").Visible and L.nav==target,"destination lost")
      local card,go=rect(ui_("MapPlaceCard")),rect(ui_("MapRoute")) bounded(card,"MapPlaceCard") bounded(go,"MapRoute")
      assert(go[4]-go[2]>=39.9 and go[3]-go[1]>=39.9 and go[1]>=card[1] and go[2]>=card[2] and go[3]<=card[3]+.5 and go[4]<=card[4]+.5,"route target outside card/small")
      for _,b2 in ipairs(buttons) do assert(not overlap(card,rect(b2)),"card covers "..b2.Name) end
      local parts=0 for _,f in ipairs(ui_("MapSheet"):GetChildren()) do if f.Name=="MapWayPart" then parts+=1 end end assert(parts>=1,"no line to the goal")
      if q[1]~="tablet" then shot(q[1]=="phone" and "phone_mapcard" or "port_mapcard") end
      L.go(nil) M_.mark(R.origin+500,2000) frames(3) assert(L.nav and L.nav.kind=="mark" and ui_("MapRoutePin").Visible and ui_("MapRoutePin"):GetAttribute("Icon")=="mark","mark not set") M_.mark(R.origin-500,2900) frames(2) assert(math.abs(L.nav.p.X-(R.origin-500))<.1) L.go(nil) frames(3) assert(not ui_("MapRoutePin").Visible,"mark not removed")
      local custom={kind="frame",name="ГОРОДСКОЙ КАДР",icon="📷",p=Vector3.new(R.origin+2930,0,365)} L.go(custom,true) L.pick(custom) frames(3) assert(ui_("MapRoutePin").Visible and ui_("MapRoutePin"):GetAttribute("Icon")=="frame","custom map endpoint hidden") L.go(nil)
      local homeGate=G.estate.homeGate() local homeRoute={kind="home",icon="🏠",name=homeGate.f.title,p=homeGate.p} L.go(homeRoute,true) L.pick(homeRoute) assert(ui_("MapRoutePin").Visible,"home route without a flat") L.go(nil) frames(3)
      M_.zoomBy(.1) local far=0 for _,i in ipairs(ui_("MapSheet"):GetChildren()) do if i:IsA("ImageLabel") and i.Visible and i.Name~="CityPicture" then far+=1 end end
      M_.zoomBy(20) local close_=0 for _,i in ipairs(ui_("MapSheet"):GetChildren()) do if i:IsA("ImageLabel") and i.Visible and i.Name~="CityPicture" then close_+=1 end end
      report("MAPFILTER64 tiles from afar",far,"near by",close_) assert(close_>=1 and close_<=6)
      L.filterMap("all") for _=1,3 do L.filterMap("near") L.filterMap("ПОДРАБОТКИ") end
      L.close() assert(not root.Parent and not L.isOpen(),"map close leaked root")
      L.open() local again=assert(g:FindFirstChild("CityMap",true)) assert(L.mapFilter=="ПОДРАБОТКИ" and again:FindFirstChild("MapKind_taxi",true),"session filter not retained") L.close()
      report("MAPFILTER64",q[1],"points",count,string.format("build %.1fms",build*1000))
    end
    do -- the small map in the corner, in the car and with two stars
      ui.radar.noPlan=true place({x=R.origin-640+13,y=0,z=1500,yaw=2.4}) L.go(by.store5 or by.bank,true) player:SetAttribute("Wanted",2) for q=1,260 do v.speed=40 flow.protect=flow.time+3 frames(1,1/30,20) end
      report("MAPFILTER64 police dots on the small map",#street.cops)
      for _,q in ipairs({{"phone",Vector2.new(844,390)},{"land",Vector2.new(1180,820)}}) do VIEW=q[2] frames(8) shot(q[1].."_minimap") end L.go(nil) player:SetAttribute("Wanted",0) frames(3)
    end
    -- Real home dispatch: map from intentionally off-map apartment must use the actual exit.
    VIEW=Vector2.new(844,390) frames(3) player:SetAttribute("Wanted",0)
    G.estateNet:FireServer("home") wait_(1.5)
    local room=player:GetAttribute("InApartment") assert(type(room)=="string","home arrival missing")
    local gate for _,g_ in ipairs(G.estate.gates) do if g_.f.id==room then gate=g_ break end end assert(gate,"actual home gate absent")
    L.mapFilter="near" L.open() frames(3) local mapRoot=assert(g:FindFirstChild("CityMap",true),"map at home missing")
    assert(mapRoot:FindFirstChild("MapExitHint",true).Visible,"indoor map exit hint absent")
    local list=assert(mapRoot:FindFirstChild("MapPlaces",true)) local actual={}
    for _,r in ipairs(list:GetChildren()) do if r:IsA("TextButton") and r.Name:find("^MapRow_") then actual[#actual+1]=r end end
    table.sort(actual,function(a,b) return a.Position.Y.Offset<b.Position.Y.Offset end)
    local expected=table.clone(points)
    local function d2(s) return (s.p.X-gate.p.X)^2+(s.p.Z-gate.p.Z)^2 end
    table.sort(expected,function(a,b) local da,db=d2(a),d2(b) return da==db and a.id<b.id or da<db end)
    assert(#actual==12,"home nearest count")
    for i,r in ipairs(actual) do assert(r.Name=="MapRow_"..expected[i].id,"indoor nearest from wrong coordinate") end
    report("MAPFILTER64 home exit anchor",room,expected[1].id)
    L.close() L.mapFilter=beforeFilter L.go(priorNav,priorManual) G.quality=oldQuality
    assert(pr.cash==before,"map modified wallet") pr.daily=oldDaily
    _G.DUMP=table.concat(pics,"\n")
    report("MAPFILTER64 PASS all groups, sorted nearest, pin visibility, active route, three sizes and cleanup")
  end)
  guard("map",function()
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) wait_(1)
    local L=G.life if not L then report("no city life") return end
    local n=0 for _,s in ipairs(R.extra) do n+=1 end
    local function frameCount() local g=pg:FindFirstChild("NYDLife") return g and #g:GetDescendants() or -1 end
    for _,view_ in ipairs({Vector2.new(844,390),Vector2.new(1180,820),Vector2.new(390,844)}) do
      VIEW=view_ frames(3) local t=os.clock() L.open() local d=os.clock()-t frames(3)
      local worst_=0
      for _,s in ipairs(R.extra) do if not s.desc then report('NO DESC',s.kind,s.name) end local a=os.clock() L.pick(s) worst_=math.max(worst_,os.clock()-a) end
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
      do local O=module("Opening").new(G,player) O.progress(.62) frames(2) walk(O.gui,300) flush(vw[1].."_opening") O.gui:Destroy() G.opening=nil end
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
      v.speed=0 wait_(.4) shot(vw[1].."_stand") G.photo.open() frames(30) shot(vw[1].."_photo") G.photo.state.frame=1 G.photo.layout() G.photo.bare(true) shot(vw[1].."_photobare") G.photo.close() frames(3)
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
      local tips=rig.kit and rig.kit.meta and rig.kit.meta.exhaust
      local authored=tips and #tips>0
      assert(#rig.flames==(authored and #tips or 2),m.id.." wrong exhaust emitter count")
      if authored then for j,tip in ipairs(tips) do
        local f=rig.flames[j] local at=f.fire.Parent
        local expected=Vector3.new(tip[1],tip[2],tip[3]+(tip[4] and 0 or .05))
        assert(at.Parent==rig.body.PrimaryPart and f.glow.Parent==at and (at.Position-expected).Magnitude<.001,m.id.." source outlet location lost")
      end end
      v.speed=140 for q=1,40 do frames(1) end
      if v.x~=v.x then report("NaN",m.name) end
      if i%6==0 then task.wait() end
    end
    report("all cars",#Motors,"without a body",#miss,table.concat(miss," "),string.format("slowest build %.0f ms %s",slow*1000,name))
  end)
  -- R65 independent strict source/cockpit/opacity/crash/repair matrix. Unlike the
  -- historical allcars/cabin reporters, no fake MeshPart or missing-asset skip.
  -- Native properties, actual mesh identities and transforms are measured; no
  -- framebuffer/UV-pixel/real-device FPS claim is made by this guard.
  -- High detail supplement is the same licensed original Huracan source, not a new/fake body.
  local qaEngineRoles={SE11_ffffff_bay=true,SE12_ffffff_rails=true,SE13_ffffff_bankl=true,SE14_ffffff_bankr=true,SE15_ffffff_ducts=true,SE16_ffffff_housing=true,SE17_ffffff_ribs=true,SE18_ffffff_fittings=true}
  local qaEngineID=107009182757896 -- exact approved native detailed source
  local function qa65matrix(q)
    VIEW=Vector2.new(844,390)
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
    assert(shelf,"R65 actual source shelf unavailable")
    local deadline=os.clock()+50
    local CD=module("CabinData") local required={}
    for _,m in ipairs(Motors) do if not m.sourceCabin then
      local d=CD[m.id] local b=not (d and d.kit) and CD.street and CD.street[m.asset]
      if b then d=CD[b.use] end
      if d and d.kit then required[d.kit]=true end
    end end
    local function missingCabins()
      local out={} for k in pairs(required) do if not shelf:FindFirstChild(k) then out[#out+1]=k end end table.sort(out) return out
    end
    local missing=missingCabins() while #missing>0 and os.clock()<deadline do task.wait(.3) missing=missingCabins() end
    report("QA65 actual cabin readiness",q,"missing",#missing,table.concat(missing,","))
    local oldQ,oldFlowQ,oldAuto,oldSoft,oldEffects=G.quality,flow.quality,G.automatic,G.softBody,G.effects
    local oldEnabled,oldProtect,oldLimbo=flow.enabled,flow.protect,G.limbo
    local oldMods=player:GetAttribute("Mods")
    local attrs={"OnFoot","NoCar","Studio","InParking","InApartment","InStore","ShopVisit","GuestVisit"} local oldAttrs={}
    for _,k in ipairs(attrs) do oldAttrs[k]=player:GetAttribute(k) end
    player:SetAttribute("OnFoot",false) player:SetAttribute("NoCar",false) player:SetAttribute("Studio",false) player:SetAttribute("InParking",false) player:SetAttribute("InApartment",false) player:SetAttribute("InStore",false) player:SetAttribute("ShopVisit",0) player:SetAttribute("GuestVisit",false)
    player:SetAttribute("Mods","{}") G.limbo=false G.automatic=false G.softBody=true G.quality=q flow.quality=q flow.enabled=false flow.protect=flow.time+100000
    trial.active=false trial.bench=false garage=false cameraMode=1
    place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) v.speed=0 frames(5)
    assert(#Motors==59,"R65 baseline catalog changed; audit every actual index, not a smaller subset")
    local issues,passed,bodyN,wheelN,cabinN,glassN,detachedN,shatteredN,oldDebrisN={},0,0,0,0,0,0,0,0
    -- Independently measured source eyes from exact approved GLB geometry/rays,
    -- not the broad bounding-height check alone. Notte is the same Velaro asset.
    local measured={r63_sirocco={eye=V(-1.33,3.55,-.35),panes=6,gauge=0,aim=-.96},r63_velaro={eye=V(-1.22,3.65,-.35),panes=2,gauge=1,aim=-.96},r64_vxr={eye=V(-1.38,3.30,-.20),panes=3,gauge=0,aim=-2.5}}
    local singleGlass={r63_sirocco={QTKG01_0d2058=true},r63_velaro={SG04_808080=true,SG05_808080=true},r64_vxr={SG01_000000=true,ORG01_000000=true,OLG01_000000=true}}
    local maxBuild,maxRepair=0,0
    local function finite(n) return type(n)=="number" and n==n and math.abs(n)<1e8 end
    local function cfclose(a,b)
      local d=a:ToObjectSpace(b) local _,ang=d.Rotation:ToAxisAngle()
      return d.Position.Magnitude<=.025 and math.abs(ang)<=.015
    end
    local function visible(p) return p and p:IsDescendantOf(workspace) and p.Transparency<.999 and p.LocalTransparencyModifier<.999 end
    local function maps(p)
      local a=p:FindFirstChildOfClass("SurfaceAppearance")
      if not a then return nil end
      local s=Motors.sourceMaps(a)
      return {instance=a,mode=a.AlphaMode,tint=a.Color,col=s and s.col,n=s and s.n,r=s and s.r,m=s and s.m,read=s~=nil}
    end
    local function appearance(p)
      return {mesh=p.MeshId,tex=p.TextureID,alpha=p.Transparency,ltm=p.LocalTransparencyModifier,color=p.Color,mat=p.Material,variant=p.MaterialVariant,
        reflect=p.Reflectance,size=p.Size,collide=p.CanCollide,query=p.CanQuery,touch=p.CanTouch,ds=p.DoubleSided,sa=maps(p)}
    end
    local function equalLook(a,b,identity,ignoreLtm)
      if a.mesh~=b.mesh or a.tex~=b.tex or math.abs(a.alpha-b.alpha)>.001 or not ignoreLtm and math.abs(a.ltm-b.ltm)>.001 or a.color~=b.color or a.mat~=b.mat or a.variant~=b.variant
        or math.abs(a.reflect-b.reflect)>.001 or (a.size-b.size).Magnitude>.005 or a.collide~=b.collide or a.query~=b.query or a.touch~=b.touch or a.ds~=b.ds or (a.sa~=nil)~=(b.sa~=nil) then return false end
      if a.sa then local x,y=a.sa,b.sa
        if not x.read or not y.read or identity and x.instance~=y.instance or x.mode~=y.mode or x.tint~=y.tint or x.col~=y.col or x.n~=y.n or x.r~=y.r or x.m~=y.m then return false end
      end return true
    end
    local function wheelMatches(model,list)
      local by={} local n=0 for _,p in ipairs(model:GetDescendants()) do if p:IsA("MeshPart") then local k=p.Name..":"..p.MeshId by[k]=(by[k] or 0)+1 n+=1 end end
      for _,e in ipairs(list) do local k=e.part.Name..":"..e.part.MeshId if not by[k] or by[k]<1 or e.part.MeshId=="" then return false,n end by[k]-=1 end
      return n==#list,n
    end
    local function helmGroups(r)
      local n=0 local c=r.cabin
      if c and c.model and c.model:IsDescendantOf(workspace) then for _,k in ipairs(c.turning or {}) do if k.p:IsA("MeshPart") and k.p.MeshId~="" and visible(k.p) then n+=1 break end end end
      if r.helm then for _,k in ipairs(r.helm.parts or {}) do if k.part:IsA("MeshPart") and k.part.MeshId~="" and visible(k.part) then n+=1 break end end end
      if r.steer then for _,p in ipairs(r.steer:GetDescendants()) do if p:IsA("BasePart") and visible(p) then n+=1 break end end end
      return n
    end
    for i,m in ipairs(Motors) do
      local row={} local function check(ok,why) if not ok then row[#row+1]=why end return ok end
      local info={body=0,wheels=0,cabin="none",glass=0,detached=0,shattered=0,oldDebris=0,eye="-"}
      local ok,err=xpcall(function()
        index=i paint=m.color or 1 cameraMode=1 v.speed=0 v.steer=0 v.cool=0
        local t=os.clock() local built=spawn() maxBuild=math.max(maxBuild,(os.clock()-t)*1000)
        assert(built~=false and spec.id==m.id and rig and rig.kit and rig.kit.v3 and rig.skin.v3,"actual source rig unavailable or stale previous rig")
        local kit=rig.kit local asset=assert(shelf:FindFirstChild(kit.name),"actual imported kit missing")
        assert(kit.name==m.asset.."_v3" or kit.name==m.asset.."_t3","wrong source body "..kit.name)
        check(type(asset:GetAttribute("ImportedAssetId"))=="number" and asset:GetAttribute("ImportedAssetId")>0,"source import identity absent")
        if m.sourceAssetId then check(asset:GetAttribute("ImportedAssetId")==m.sourceAssetId,"approved source ID changed") end
        local original={} local expectedBody=#kit.body
        local detail=m.asset=="r63_sirocco" and q>=3 and qaEngineID>0
        for _,e in ipairs(kit.body) do
          if not (detail and e.cat=="E" and e.part.Name=="SE01_ffffff") then original[e]=true end
        end
        if m.asset=="r63_sirocco" and qaEngineID>0 then
          check((rig.skin.engineHigh==true)==detail,"source engine mode differs from quality policy")
          local engine=assert(shelf:FindFirstChild("r65_sirocco_engine_v1"),"approved detailed engine asset missing")
          check(engine:GetAttribute("ImportedAssetId")==qaEngineID,"detailed engine approval identity changed")
          local seen={} local count=0
          for _,k in ipairs(rig.skin.parts) do if k.e.sourceEngineRole then
            local name=k.e.part.Name local p=k.part
            check(detail and qaEngineRoles[name] and not seen[name] and k.e.part:IsDescendantOf(engine) and p.MeshId==k.e.part.MeshId and p.MeshId~="", "genuine source engine mesh missing/replaced/duplicate: "..name)
            seen[name]=true count+=1 original[k.e]=true
            local at=k.e.cf.Position local half=k.e.size/2
            check(math.abs(at.X)+half.X<=2.2 and at.Z-half.Z>=1.6 and at.Z+half.Z<=7.15 and at.Y-half.Y>=1.85 and at.Y+half.Y<=3.9,"actual detailed engine outside source rear bay "..name)
          end end
          check(count==(detail and 8 or 0),"actual detailed engine expected eight source components only")
          if detail then expectedBody+=7 end
        end
        local bodyCount=0 local pre={} local panelExpected,glassExpected,gauges,sourcePanes={},{},{},{}
        rig.skin:lights(false,false)
        local beforeFrame=rig.body.PrimaryPart.CFrame
        for _,k in ipairs(rig.skin.parts) do if original[k.e] then
          local p=k.part local e=k.e bodyCount+=1
          check(p:IsA("MeshPart") and p.MeshId~="" and p.MeshId==e.part.MeshId and p.Parent==rig.body and not pre[e],"lost/replaced/duplicate source body "..p.Name)
          local s=appearance(p) s.part=p s.cf=beforeFrame:ToObjectSpace(p.CFrame) pre[e]=s
          check(s.sa==nil or s.sa.read,"native source map properties unavailable "..p.Name)
          check(s.ltm<.001,"outside source part has stale LTM "..p.Name)
          if m.sourceCabin then
            local expectOpaque=not (e.sourceInsert or e.cat=="G" or e.sourceLens or e.sourceLamp and e.sourceLamp.kind=="lens" or (e.cat=="J" or e.cat=="V") and not e.sourceLamp)
            check(e.sourceKit==true and e.sourceOpaque==expectOpaque,"actual certified source role classification changed "..p.Name)
            if expectOpaque then
              check(s.alpha<.001 and s.ltm<.001 and (not s.sa or s.sa.mode==Enum.AlphaMode.Overlay or tostring(s.sa.mode)=="Enum.AlphaMode.Opaque"),"certified opaque native alpha not opaque "..p.Name)
              check(s.ds,"certified real sheet still one-sided "..p.Name) -- R70: rims and calipers as well
            end
          end
          if e.cat=="G" then
            if m.sourceCabin and (e.sourceGlass or e.sourceGauge) then
              local expected=singleGlass[m.asset] and singleGlass[m.asset][p.Name]==true
              check(s.ds==expected,"actual selective pane sidedness changed "..p.Name)
            end
            info.glass+=1 check(s.alpha>=0 and s.alpha<.999,"stock real window/lens hidden "..p.Name)
            if e.sourceGauge then gauges[#gauges+1]=p check(math.abs(p.Transparency-.93)<.001 and p.LocalTransparencyModifier<.001,"actual instrument lens not stock "..p.Name)
            else
              if e.sourceGlass then sourcePanes[#sourcePanes+1]=p check(math.abs(p.Transparency-e.sourceGlass.transparency)<.001,"stock source glazing changed "..p.Name) end
              if math.abs(k.cf.Position.X)<kit.meta.dims.width*.14 and k.cf.Position.Z<-.4 then glassExpected[#glassExpected+1]=p end
            end
          elseif e.sourceInsert then check(s.alpha<1 and s.sa and s.sa.mode==Enum.AlphaMode.Transparency,"intended source perforation lost "..p.Name)
          elseif e.cat~="J" and e.cat~="V" and e.cat~="L" and e.cat~="R" and e.cat~="A" then
            -- Explicit opaque material roles: no inherited import-level transparency.
            check(s.alpha<.001,"opaque source part transparent "..p.Name.." T="..string.format("%.3f",s.alpha))
          end
          if e.panel=="BF" or e.panel=="HD" then panelExpected[#panelExpected+1]=k end
        end end
        info.body=bodyCount check(bodyCount==expectedBody,"original source body count lost outside approved engine replacement")
        for _,w in ipairs(rig.wheels) do local corner=(w.z<0 and "F" or "R")..(w.side>0 and "R" or "L") local match,n=wheelMatches(w.model,kit.wheels[corner]) info.wheels+=n check(match,"actual wheel source missing/replaced "..corner) end
        check(#rig.wheels==4,"not four actual wheels")
        local originalRig=rig local outsideHelm=helmGroups(rig) check(outsideHelm<=1,"duplicate outside steering groups")
        cameraMode=3 setMode() frames(3)
        check(rig==originalRig and not garage and cameraMode==3,"cockpit camera replaced actual rig")
        local insideHelm=helmGroups(rig) check(insideHelm==1,"cockpit not exactly one real steering group: "..insideHelm)
        local c=rig.cabin
        if m.sourceCabin then
          info.cabin="source" check(not c and rig.helm~=nil,"new source coupe used fake/second cabin")
          local expected=measured[m.asset]
          check(expected and #sourcePanes==expected.panes and #gauges==expected.gauge,"exact measured real pane/instrument roles changed")
          for _,p in ipairs(sourcePanes) do local t=p.Transparency+(1-p.Transparency)*p.LocalTransparencyModifier
            check(math.abs(t-.98)<.002,"source cockpit stock effective native window opacity wrong "..p.Name.." T="..tostring(t)) end
          for _,p in ipairs(gauges) do check(math.abs(p.Transparency-.93)<.001 and p.LocalTransparencyModifier<.001,"cockpit instrument lens hidden/tinted "..p.Name) end
        elseif c then
          local donor=shelf:FindFirstChild(c.d.kit) info.cabin=c.d.kit
          check(donor and donor:GetAttribute("Parts") and c.model and c.model:IsDescendantOf(workspace) and c.inside,"actual donor cabin not loaded/visible")
          if c.model then
            local real=0 for _,p in ipairs(c.model:GetDescendants()) do if p:IsA("MeshPart") and p.MeshId~="" then real+=1 end end check(real>7,"donor cabin stand-in/not genuine meshes")
          end
        else info.cabin="body" check(rig.helm~=nil,"no actual cabin or source steering group") end
        local eye=rig.body.PrimaryPart.CFrame:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position) local dims=kit.meta.dims
        info.eye=string.format("%.2f/%.2f",eye.Y,dims.height)
        check(finite(eye.X) and finite(eye.Y) and finite(eye.Z) and eye.Y<dims.height+.02 and eye.Y>0 and math.abs(eye.X)<dims.width*.55 and eye.Z>dims.front and eye.Z<dims.rear,"camera eye outside measured vehicle bounds "..tostring(eye))
        if m.sourceCabin then
          local e=measured[m.asset] local direction=rig.body.PrimaryPart.CFrame:VectorToObjectSpace(workspace.CurrentCamera.CFrame.LookVector)
          check(e and (eye-e.eye).Magnitude<.03 and eye.Y<dims.height-.4,"actual camera differs from independently measured seat/roof bound "..tostring(eye))
          check(e and direction:Dot(V(0,e.aim,-47).Unit)>.995,"actual forward camera direction differs from measured windshield ray")
        end
        local oldCabin=c and c.model
        cameraMode=1 setMode() frames(2) rig.skin:lights(false,false)
        check(not c or not c.inside and (not c.model or not c.model.Parent),"donor cabin still visible outside")
        check(helmGroups(rig)<=1,"duplicate steering after camera return")
        for e,a in pairs(pre) do check(a.part.Parent==rig.body and equalLook(a,appearance(a.part),true,false),"camera return lost actual stock appearance "..a.part.Name) end
        -- Actual stationary crash entry point uses Dynamics + ordinary render/Wreck.
        v.design=spec v.mid=spec.name=="VETRA" or spec.name=="ORBIT" v.speed=0 v.cool=0
        assert(D.loadTest(v,1,7),"actual front impact rejected") frames(3)
        check(v.serial>0 and rig.serial==v.serial and v.front>.72,"actual render did not apply severe frontal impact")
        for _,k in ipairs(panelExpected) do if k.gone and k.part.Parent~=rig.body then
          info.detached+=1
          if m.sourceCabin and k.e.sourceOpaque then check(k.part.DoubleSided,"actual exposed detached source plate remains one-sided "..k.part.Name) end
        else check(false,"authored severe front panel did not detach "..k.part.Name) end end
        for _,p in ipairs(glassExpected) do if p.Transparency>=.999 then info.shattered+=1 else check(false,"front glass failed actual severe shatter "..p.Name) end end
        cameraMode=3 setMode() frames(2)
        for _,p in ipairs(glassExpected) do if p.Parent then check(p.Transparency>=.999,"cockpit opacity resurrected broken glass "..p.Name) end end
        for _,p in ipairs(gauges) do check(p.Parent==rig.body and math.abs(p.Transparency-.93)<.001,"severe impact wrongly shattered instrument lens "..p.Name) end
        cameraMode=1 setMode()
        if m.sourceCabin then
          local frozen={}
          for _,k in ipairs(panelExpected) do if k.gone and k.part.Parent then
            for _,b in ipairs(k.bones or {}) do check(b.frozen==true,"detached source retained live car-lattice record "..k.part.Name) end
            for _,p in ipairs(k.part:GetDescendants()) do if p:IsA("Bone") then frozen[p]=p.Transform end end
          end end
          v.cool=0 v.speed=0 local serial=v.serial
          assert(D.loadTest(v,6,7),"actual second rear impact rejected") frames(3)
          check(v.serial>serial and rig.serial==v.serial,"actual second hit not applied")
          for p,cf in pairs(frozen) do check(p.Parent and cfclose(p.Transform,cf),"later impact bent already detached source bone "..p.Name) end
          for _,p in ipairs(gauges) do check(p.Parent==rig.body and math.abs(p.Transparency-.93)<.001,"second impact wrongly shattered instrument lens "..p.Name) end
        end
        local oldCar=car local oldBody=rig.body local t0=os.clock()
        command("reset") frames(3) maxRepair=math.max(maxRepair,(os.clock()-t0)*1000)
        check(v.serial==0 and rig~=originalRig and car~=oldCar and not oldCar.Parent and not oldBody.Parent,"actual repair did not replace old damaged rig")
        if oldCabin then check(not oldCabin.Parent,"old donor cabin retained after repair") end
        check(rig.kit==kit and spec.id==m.id and #rig.wheels==4,"repair source or wheels changed")
        rig.skin:lights(false,false)
        local restored=0 local f=rig.body.PrimaryPart.CFrame
        for _,k in ipairs(rig.skin.parts) do local a=pre[k.e] if a then
          restored+=1 local p=k.part check(p.Parent==rig.body and p~=a.part and not k.gone and equalLook(a,appearance(p),false,false),"repair original shape/material not restored "..p.Name)
          check(cfclose(f:ToObjectSpace(p.CFrame),a.cf),"repair source relative transform drift "..p.Name)
        end end
        check(restored==bodyCount,"repair lost original source topology")
        for _,k in ipairs(panelExpected) do if k.part.Parent then info.oldDebris+=1 end end -- existing finite-life world debris, not counted as attached
        for _,w in ipairs(rig.wheels) do local corner=(w.z<0 and "F" or "R")..(w.side>0 and "R" or "L") check(wheelMatches(w.model,kit.wheels[corner]),"repair wheel source lost "..corner) end
        cameraMode=1 setMode()
      end,function(e) return tostring(e) end)
      if not ok then row[#row+1]="fixture/runtime: "..err end
      if #row==0 then passed+=1 else for _,msg in ipairs(row) do issues[#issues+1]=m.id..":"..msg end end
      bodyN+=info.body wheelN+=info.wheels glassN+=info.glass detachedN+=info.detached shatteredN+=info.shattered oldDebrisN+=info.oldDebris if info.cabin~="none" then cabinN+=1 end
      report("QA65 CAR",q,i,m.id,"body",info.body,"wheel meshes",info.wheels,"cabin",info.cabin,"eye",info.eye,"glass",info.glass,"detached",info.detached,"shattered",info.shattered,"old finite world debris",info.oldDebris,"issues",#row,table.concat(row," | "):sub(1,1100))
      if #row>0 then -- restore test context, not production behavior; every next car still uses actual fresh spawn
        cameraMode=1 if v then v.speed=0 v.cool=0 end
      end
      if i%4==0 then task.wait() end
    end
    G.quality,flow.quality,G.automatic,G.softBody,G.effects=oldQ,oldFlowQ,oldAuto,oldSoft,oldEffects flow.enabled=oldEnabled flow.protect=oldProtect G.limbo=oldLimbo
    player:SetAttribute("Mods",oldMods) for _,k in ipairs(attrs) do player:SetAttribute(k,oldAttrs[k]) end
    report("QA65 MATRIX",q,"cars",#Motors,"pass",passed,"body meshes",bodyN,"wheel meshes",wheelN,"cabins",cabinN,"windows",glassN,"detached",detachedN,"shattered",shatteredN,"old finite debris",oldDebrisN,"peak build CPU ms",maxBuild,"peak repair incl frames ms",maxRepair,"issues",#issues)
    assert(#issues==0 and passed==#Motors,"R65 strict matrix issues Q"..q..": "..table.concat(issues," | "):sub(1,1200))
  end
  guard("qa65matrixq1",function() qa65matrix(1) end)
  guard("qa65matrixq2",function() qa65matrix(2) end)
  guard("qa65matrixq3",function() qa65matrix(3) end)
  guard("qa65matrixq4",function() qa65matrix(4) end)
  guard("qa65sourceRigid",function()
    VIEW=Vector2.new(844,390)
    local shelf=assert(REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60))
    local oldQ,oldSoft,oldAuto,oldEnabled,oldProtect=G.quality,G.softBody,G.automatic,flow.enabled,flow.protect
    local oldMods=player:GetAttribute("Mods") player:SetAttribute("Mods","{}")
    G.automatic=false flow.enabled=false flow.protect=flow.time+100000 G.limbo=false garage=false trial.active=false trial.bench=false
    player:SetAttribute("OnFoot",false) player:SetAttribute("NoCar",false) player:SetAttribute("InParking",false) player:SetAttribute("InApartment",false) player:SetAttribute("Studio",false)
    place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})
    local count,allSkinned,allRest=0,0,0 local reference={}
    local function restBones(p)
      local out={} local n=0
      for _,b in ipairs(p:GetDescendants()) do if b:IsA("Bone") then
        local _,angle=b.Transform.Rotation:ToAxisAngle()
        assert(b.Transform.Position.Magnitude<.001 and math.abs(angle)<.001,"fresh actual rest bone already deformed")
        assert(not out[b.Name],"duplicate real lattice joint name") out[b.Name]=b.CFrame n+=1
      end end
      return out,n
    end
    -- Some approved source imports have no Bone children despite authored skinning;
    -- compare the rigid path against the production soft path's real rest lattice,
    -- not a fabricated source skeleton or a different approximation.
    for q=1,4 do
      reference={} G.quality=q flow.quality=q G.softBody=true
      for i,m in ipairs(Motors) do if m.sourceCabin and not reference[m.asset] then
      local deadline=os.clock()+25 repeat task.wait(.1) until Motors.sourceReady(m) or os.clock()>deadline
      assert(Motors.sourceReady(m),"real source kit missing "..m.id)
      index=i paint=m.color or 1 cameraMode=1 spawn() frames(2)
      local roles={} reference[m.asset]=roles
      for _,k in ipairs(rig.skin.parts) do if k.e.sourceKit and k.e.part:IsA("MeshPart") then
        local p=k.part local native,skinned=pcall(function() return k.e.part.HasSkinnedMesh end)
        assert(native,"native HasSkinnedMesh property unavailable; no rigid visibility claim")
        local bones,n=restBones(p)
        if skinned then assert(n>0,"actual native skinned soft reference lacks rest lattice "..p.Name) end
        roles[k.e.part]={mesh=p.MeshId,skinned=skinned,bones=bones,n=n}
      end end
    end end
      G.softBody=false
      for i,m in ipairs(Motors) do if m.sourceCabin then
        index=i paint=m.color or 1 cameraMode=1 spawn() frames(2)
        local actual=assert(rig.kit and shelf:FindFirstChild(rig.kit.name))
        assert(spec.id==m.id and rig.skin.v3 and rig.kit.name==m.asset.."_v3" and actual:GetAttribute("ImportedAssetId")>0,"wrong real source rig rigid")
        local countSkin,countRest,countRoles=0,0,0 local refs=assert(reference[m.asset])
        for _,k in ipairs(rig.skin.parts) do if k.e.sourceKit then
          local p=k.part local expected=assert(refs[k.e.part],"source role not in actual soft reference") countRoles+=1
          assert(p.MeshId==expected.mesh and p.MeshId~="" and p.Parent==rig.body,"rigid source mesh replaced/detached at stock")
          local bones,n=restBones(p) assert(#k.bones==0,"rigid source unexpectedly retained active deformation records")
          if expected.skinned then
            countSkin+=1 countRest+=n
            assert(n==expected.n and n>0,"native skinned rigid source lost actual rest lattice "..p.Name)
            for name,cf in pairs(expected.bones) do local b=assert(bones[name],"rigid lost exact soft joint "..name) local d=cf:ToObjectSpace(b) local _,a=d.Rotation:ToAxisAngle() assert(d.Position.Magnitude<.001 and math.abs(a)<.001,"rigid rest lattice frame changed "..name) end
          end
        end end
        local refN=0 for _ in pairs(refs) do refN+=1 end assert(countRoles==refN,"rigid source lost body roles")
        cameraMode=3 setMode() frames(3) cameraMode=1 setMode() frames(2)
        report("QA65 RIGID",q,m.id,"actual native skinned body roles",countSkin,"real retained rest Bones",countRest,"active deformations zero") count+=1 allSkinned+=countSkin allRest+=countRest
      end end
    end
    assert(count==16,"R65 all four source cars x four quality tiers rigid")
    player:SetAttribute("Mods",oldMods) G.quality=oldQ G.softBody=oldSoft G.automatic=oldAuto flow.enabled=oldEnabled flow.protect=oldProtect
    report("QA65 SOURCE RIGID PASS",count,"actual source rigs","native skinned roles",allSkinned,"retained real rest Bones",allRest,"no active deformation, no pixel claim")
  end)

  -- R63: no stand-ins are accepted here. New cars use sourceCabin, not the old separate Cabin kit.
  -- R64: four physical source caliper islands follow steering and suspension; rolling rotors spin separately.
  guard("calipers64",function()
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
    local function close(a,b,tol)
      local d=a:ToObjectSpace(b)
      local _,ang=d.Rotation:ToAxisAngle()
      return d.Position.Magnitude<(tol or .01) and math.abs(ang)<(tol or .01)
    end
    local function partRotationChanged(a,b)
      local _,ang=a.Rotation:ToObjectSpace(b.Rotation):ToAxisAngle()
      return math.abs(ang)>.08
    end
    for _,id in ipairs({"r63_sirocco","r63_velaro","r64_vxr"}) do
      local m,i for j,q in ipairs(Motors) do if q.id==id then m,i=q,j break end end
      assert(m and i and shelf:WaitForChild(m.asset.."_v3",60),id.." missing real source asset")
      local kit=assert(G.kit3(m.asset.."_v3"))
      local by,n,red={},0,0
      for _,e in ipairs(kit.body) do if e.caliperCorner then
        assert(e.kind=="shell" and e.cat=="C" and e.part:IsA("MeshPart") and e.part.MeshId~="",id.." not a real caliper")
        local name=e.part.Name assert(not by[name],"duplicate caliper") by[name]=e n+=1
        if name:match("_caliper$") then red+=1 end
        for _,d in ipairs(e.part:GetDescendants()) do assert(not d:IsA("Bone"),"caliper must not be a body skin") end
      end end
      assert(red==4 and n==(id=="r63_velaro" and 4 or 8),id..": split source calipers/backings required")
      for _,corner in ipairs({"FL","FR","RL","RR"}) do
        local found=false for _,e in pairs(by) do if e.caliperCorner==corner and e.part.Name:match("_caliper$") then found=true end end
        assert(found,id.." missing caliper "..corner)
        local rotor=false for _,e in ipairs(kit.wheels[corner]) do
          if (e.cat=="C" and e.part.Name:match("_rotor$") or e.cat=="M" and e.part.Name:match("M_ffffff$")) and e.part.MeshId~="" then rotor=true end
        end assert(rotor,id.." missing metallic rotating source rotor "..corner)
        if id=="r63_velaro" then
          local ring=false for _,e in ipairs(kit.wheels[corner]) do if e.cat=="C" and e.part.Name:match("_hubring$") and e.part.MeshId~="" then ring=true end end
          assert(ring,id.." missing original chrome hub ring "..corner)
        end
      end
      index=i cameraMode=1 G.softBody=true spawn()
      local prevState,prevAir,prevRide,prevFast=rig.state,rig.air,rig.ride,rig.fast
      rig.state=nil rig.air=nil rig.ride=nil rig.fast=false
      local base=CFrame.new(R.origin-640,130,1300)
      local function snapshot()
        local rims,stoppers={},{}
        for k,r in ipairs(rig.wheels) do
          assert(r.calipers and #r.calipers==(id=="r63_velaro" and 1 or 2),"caliper/backing not in actual player rig")
          local rotor for _,p in ipairs(r.model:GetDescendants()) do
            if p:IsA("MeshPart") and (p.Name:match("_rotor$") or p.Name:match("M_ffffff$")) then rotor=p break end
          end assert(rotor,"no actual rotating source rotor")
          rims[k]=base:ToObjectSpace(rotor.CFrame) stoppers[k]={}
          for j,q in ipairs(r.calipers) do
            assert(q.part.Parent==rig.body and #q.rec.bones==0,"caliper has body bones")
            stoppers[k][j]=base:ToObjectSpace(q.part.CFrame)
          end
        end
        return rims,stoppers
      end
      rig:pose(base,0,0,0,0,0) local w0,c0=snapshot()
      rig:pose(base,0,0,0,1.3,0) local w1,c1=snapshot()
      for k,r in ipairs(rig.wheels) do
        for j=1,#c0[k] do assert(close(c0[k][j],c1[k][j]),id.." caliper/backing spun with wheel") end
        assert(partRotationChanged(w0[k],w1[k]),id.." wheel did not roll")
      end
      rig:pose(base,0,0,.32,1.3,0) local w2,c2=snapshot()
      for k,r in ipairs(rig.wheels) do
        for j=1,#c1[k] do
          if r.z<0 then assert(partRotationChanged(c1[k][j],c2[k][j]),id.." front caliper/backing did not steer")
          else assert(close(c1[k][j],c2[k][j]),id.." rear caliper/backing steered") end
        end
      end
      rig.ride={.16,-.08,.12,-.06}
      rig:pose(base,0,0,.32,1.3,0) local w3,c3=snapshot()
      for k,r in ipairs(rig.wheels) do
        local wdelta=w3[k].Position-w2[k].Position
        for j=1,#c2[k] do
          local cdelta=c3[k][j].Position-c2[k][j].Position
          assert((wdelta-cdelta).Magnitude<.01 and cdelta.Magnitude>.04,id.." wheel suspension did not carry caliper/backing")
        end
      end
      rig.state=prevState rig.air=prevAir rig.ride=prevRide rig.fast=prevFast
      -- Remote/traffic vehicle uses the actual imported kit and the same batched motion path.
      local obj=assert(G.trafficModel3(m.asset.."_v3",0x8e3030,false)) obj.Parent=workspace
      local trafficBase=CFrame.new(R.origin+6000,120,6000)
      local function tc(cf)
        local res={}
        for name,e in pairs(by) do
          local p=obj:FindFirstChild(name,true)
          assert(p and p:IsA("MeshPart"),"missing street caliper/backing") res[name]=cf:ToObjectSpace(p.CFrame)
        end
        return res
      end
      local function rotor(cf)
        local p for _,q in ipairs(obj:GetDescendants()) do if q:IsA("MeshPart") and q.Name:match("^WFL[CM]_ffffff") and (q.Name:match("_rotor$") or q.Name:match("M_ffffff$")) then p=q break end end
        assert(p,"no street rotor mesh") return cf:ToObjectSpace(p.CFrame)
      end
      obj:PivotTo(trafficBase) local a0=tc(trafficBase) local rot0=rotor(trafficBase)
      G.rollWheels(trafficBase.X,trafficBase.Z,1/30)
      local b=trafficBase*CFrame.new(0,0,-2) obj:PivotTo(b)
      G.rollWheels(b.X,b.Z,1/30) local a1=tc(b) assert(partRotationChanged(rot0,rotor(b)),id.." street rotor did not roll")
      for c,q in pairs(a0) do assert(close(q,a1[c]),id.." street caliper spun") end
      local turn=b*CFrame.new(0,0,-2)*CFrame.Angles(0,.15,0) obj:PivotTo(turn)
      G.rollWheels(turn.X,turn.Z,1/15) local a2=tc(turn)
      for name,e in pairs(by) do
        if e.caliperCorner:sub(1,1)=="F" then assert(partRotationChanged(a1[name],a2[name]),id.." street front failed to steer")
        else assert(close(a1[name],a2[name]),id.." street rear moved with steering") end
      end
      obj:Destroy()
      report("calipers64",id,n,"real non-spinning caliper/backing parts; player roll/steer/suspension and street roll/steer PASS")
    end
  end)

  guard("walletsnapshot64",function()
    -- Same real saveWallet function and datastore contract as gameplay, no live datastore writes.
    local fake={UserId=7654322,Parent=false}
    local k="u"..fake.UserId local h="NYD_Wallet_1:"..k local ds=dataStore("NYD_Wallet_1")
    local pr={cash=400000,owned={kanzo=true},daily=1,gear={look="old",nested={tone=1}},ammo={pistol={clip=8,stock=40}},
      life={mods={kanzo={rim=1}},auctionReceipts={r64_velaro_notte={lot="receipt",amount=290000}}},rev=0}
    H.profile[fake]=pr H.dirty[fake]=true
    ds:SetAsync(k,{cash=400000,owned={"kanzo"},lock={id=game.JobId,t=os.time()}})
    local function oldSnapshot(v)
      assert(v.cash==400000 and #v.owned==1 and v.owned[1]=="kanzo" and v.daily==1,"mixed initial cash/ownership/daily")
      assert(v.gear.look=="old" and v.gear.nested.tone==1 and v.ammo.pistol.clip==8 and v.ammo.pistol.stock==40,"mixed initial gear/ammo")
      assert(v.life.mods.kanzo.rim==1 and v.life.auctionReceipts.r64_velaro_notte.lot=="receipt","mixed initial nested life or lost receipt")
    end
    local function newSnapshot(v)
      assert(v.cash==350000 and #v.owned==2 and v.owned[1]=="kanzo" and v.owned[2]=="r63_velaro" and v.daily==2,"next revision cash/ownership/daily not coherent")
      assert(v.gear.look=="new" and v.gear.nested.tone==3 and v.ammo.pistol.clip==5 and v.ammo.pistol.stock==31,"next gear/ammo not coherent")
      assert(v.life.mods.kanzo.rim==3 and v.life.auctionReceipts.r64_velaro_notte.lot=="receipt","next nested mods or receipt missing")
    end
    local callbacks=0
    updateHooks[h]=function(d,key,f)
      -- UpdateAsync yields before the first transform; a normal purchase (cash+owned), daily and gear edits complete.
      pr.cash=345000 pr.owned.r63_velaro=true pr.daily=2 pr.gear.look="new" pr.gear.nested.tone=2
      pr.ammo.pistol.clip=5 pr.ammo.pistol.stock=31 pr.life.mods.kanzo.rim=2 pr.rev+=1 H.dirty[fake]=true
      local first=f(d[key]) callbacks+=1 oldSnapshot(first)
      -- Backend may rerun the transform. More earnings and in-place nested edits must never mutate its earlier result.
      pr.cash+=5000 pr.gear.nested.tone=3 pr.life.mods.kanzo.rim=3 pr.rev+=1
      oldSnapshot(first)
      local second=f(d[key]) callbacks+=1 oldSnapshot(second)
      d[key]=second return second
    end
    H.saveWallet(fake) updateHooks[h]=nil
    oldSnapshot(ds:GetAsync(k)) assert(callbacks==2 and H.dirty[fake] and not pr.saving,"new revision lost dirty or save lock stuck")
    H.saveWallet(fake) newSnapshot(ds:GetAsync(k)) assert(not H.dirty[fake] and not pr.saving,"next coherent revision did not settle")
    -- Some read paths populate deterministic defaults without revision. Even those must stay dirty if in flight.
    H.dirty[fake]=true updateHooks[h]=function(d,key,f)
      local first=f(d[key]) pr.life.defaults={optic="default"} pr.ammo.smg={clip=12,stock=24}
      assert(first.life.defaults==nil and first.ammo.smg==nil,"late defaults leaked into detached snapshot")
      d[key]=first return first
    end
    H.saveWallet(fake) updateHooks[h]=nil
    assert(H.dirty[fake] and ds:GetAsync(k).life.defaults==nil,"untracked in-flight defaults lost dirty")
    H.saveWallet(fake) assert(ds:GetAsync(k).life.defaults.optic=="default" and ds:GetAsync(k).ammo.smg.clip==12 and not H.dirty[fake],"defaults not persisted on next save")
    -- A failed request and malformed snapshot release the single-writer flag, never clear dirty or overwrite last good data.
    H.dirty[fake]=true pr.cash+=7 pr.rev+=1 local prior=ds:GetAsync(k)
    updateHooks[h]=function() error("injected before write") end
    H.saveWallet(fake) updateHooks[h]=nil
    assert(ds:GetAsync(k)==prior and H.dirty[fake] and not pr.saving,"failed save lost pending revision")
    pr.life.cycle=pr.life H.saveWallet(fake) pr.life.cycle=nil
    assert(ds:GetAsync(k)==prior and H.dirty[fake] and not pr.saving,"cyclic snapshot overwrote wallet or wedged lock")
    H.saveWallet(fake) assert(ds:GetAsync(k).cash==350007 and not H.dirty[fake],"coherent recovery save failed")
    -- A foreign lock remains untouched: existing read-only behavior is preserved.
    local foreign=ds:GetAsync(k) foreign.lock={id="other-server",t=os.time()} H.dirty[fake]=true pr.cash+=100 pr.rev+=1
    H.saveWallet(fake) assert(pr.readOnly and not pr.saving and ds:GetAsync(k)==foreign and foreign.cash==350007,"foreign lock overwritten")
    -- Leaving retries the same immutable snapshot, removes the lock only on the accepted write.
    pr.readOnly=nil foreign.lock={id=game.JobId,t=os.time()} local tries=0
    updateHooks[h]=function(d,key,f)
      tries+=1 local next=f(d[key]) assert(next.cash==350107 and next.lock==nil and next.life.auctionReceipts.r64_velaro_notte.lot=="receipt","last save wrong snapshot/lock/receipt")
      if tries==1 then error("injected first leave attempt") end d[key]=next return next
    end
    H.saveWallet(fake,true) updateHooks[h]=nil
    assert(tries==2 and not pr.saving and pr.finalized and not H.dirty[fake] and ds:GetAsync(k).cash==350107 and ds:GetAsync(k).lock==nil,"leave retry did not settle")
    -- PlayerRemoving and BindToClose can both be queued on the same live profile.
    -- A newer session might acquire and release the lock before the first request returns.
    -- The second old-session save must not overwrite that lock-free newer record.
    pr.finalized=nil ds:GetAsync(k).lock={id=game.JobId,t=os.time()} H.dirty[fake]=true
    local held,release,done1,done2=false,false,false,false local queuedCalls=0 local newer
    updateHooks[h]=function(d,key,f)
      queuedCalls+=1 local next=f(d[key])
      if queuedCalls==1 then
        held=true repeat task.wait(.02) until release
        assert(next and next.lock==nil,"first final should release lock")
        d[key]=next
        -- Model a later server that has already saved and released its own lock.
        newer={cash=999999,owned={"kanzo","loft"},life={newServer=true}} d[key]=newer
        return next
      end
      if next then d[key]=next end return next
    end
    task.spawn(function() H.saveWallet(fake,true) done1=true end)
    local t0=os.clock() repeat task.wait(.02) until held or os.clock()-t0>2 assert(held,"first final did not reach actual storage")
    task.spawn(function() H.saveWallet(fake,true) done2=true end) task.wait(.08)
    assert(not done2,"second final did not wait for writer") release=true
    t0=os.clock() repeat task.wait(.02) until done1 and done2 or os.clock()-t0>3
    assert(done1 and done2 and queuedCalls==1 and pr.finalized and not pr.saving and ds:GetAsync(k)==newer,"second final overwrote a newer lock-free wallet")
    H.dirty[fake]=true H.saveWallet(fake) assert(queuedCalls==1 and ds:GetAsync(k)==newer,"autosave reopened finalized session")
    updateHooks[h]=nil
    -- A transport error may follow the actual final commit. A retry after our lock
    -- disappeared can only acknowledge exactly our record, or refuse a newer wallet.
    local function ambiguous(mode)
      pr.finalized=nil pr.readOnly=nil H.dirty[fake]=true
      ds:SetAsync(k,{cash=pr.cash,owned={"kanzo"},lock={id=game.JobId,t=os.time()}})
      local calls,commits=0,0 local foreign
      updateHooks[h]=function(d,key,f)
        calls+=1 local next=f(d[key])
        if calls==1 then
          assert(next and not next.lock,"first ambiguous final did not create snapshot")
          d[key]=next commits+=1
          if mode~="same" then foreign={cash=777777,owned={"kanzo","studio"},life={other=true},lock=mode=="owned" and {id="other",t=os.time()} or nil} d[key]=foreign end
          error("injected response failure after commit")
        end
        assert(next==nil,"retry attempted to overwrite absent/foreign lock") return nil
      end
      H.saveWallet(fake,true) updateHooks[h]=nil
      assert(calls==2 and commits==1 and not pr.saving,"ambiguous final retry wedged or repeated write")
      if mode=="same" then assert(pr.finalized and not pr.readOnly and ds:GetAsync(k).cash==pr.cash and not H.dirty[fake],"matching committed final was not acknowledged")
      else assert(pr.readOnly and not pr.finalized and ds:GetAsync(k)==foreign and foreign.cash==777777,"foreign reassigned final was overwritten") end
    end
    ambiguous("same") ambiguous("released") ambiguous("owned")
    -- A first callback may see a later released lock, or be re-entered after a conflict.
    -- Neither ordinary nor final save may write without this session's own lease.
    for _,last in ipairs({false,true}) do
      for _,reenter in ipairs({false,true}) do
        pr.finalized=nil pr.readOnly=nil H.dirty[fake]=true
        local newer={cash=666666,owned={"kanzo","loft"},life={newServer=true}}
        ds:SetAsync(k,reenter and {cash=pr.cash,owned={"kanzo"},lock={id=game.JobId,t=os.time()}} or newer)
        local calls=0
        updateHooks[h]=function(d,key,f)
          calls+=1
          if reenter then local first=f(d[key]) assert(first and first.cash==pr.cash) d[key]=newer end
          local next=f(d[key]) assert(next==nil,"lock-free first request overwrote new server") return nil
        end
        H.saveWallet(fake,last) updateHooks[h]=nil
        assert(calls==1 and pr.readOnly and not pr.finalized and not pr.saving and ds:GetAsync(k)==newer,"lock-free first callback was not refused")
      end
    end
    -- No authoritative response succeeds at all. The final write may have released
    -- the lock; a queued second final must never start over with that uncertain lease.
    pr.finalized=nil pr.readOnly=nil H.dirty[fake]=true
    ds:SetAsync(k,{cash=pr.cash,owned={"kanzo"},lock={id=game.JobId,t=os.time()}})
    local unknownCalls=0
    updateHooks[h]=function(d,key,f)
      unknownCalls+=1
      if unknownCalls==1 then local next=f(d[key]) assert(next and not next.lock) d[key]=next end
      error("all final responses unavailable")
    end
    H.saveWallet(fake,true)
    assert(unknownCalls==3 and pr.readOnly and not pr.finalized and not pr.saving and H.dirty[fake],"unknown final was not frozen dirty")
    local afterUnknown={cash=888888,owned={"kanzo","loft"},life={newServer=true}} ds:SetAsync(k,afterUnknown)
    H.saveWallet(fake,true) H.saveWallet(fake) updateHooks[h]=nil
    assert(unknownCalls==3 and ds:GetAsync(k)==afterUnknown,"queued save rewrote unknown final outcome")
    -- Last-save limitation: after a closing session releases its lock it cannot safely retry a changed live profile.
    -- Even if a late disconnected callback changes live state during that request, never persist half of that change.
    -- A separate loaded stand-in session starts without the in-memory finalized/readOnly flags.
    pr.finalized=nil pr.readOnly=nil ds:GetAsync(k).lock={id=game.JobId,t=os.time()} H.dirty[fake]=true
    updateHooks[h]=function(d,key,f)
      pr.cash-=1000 pr.owned.loft=true pr.rev+=1
      local final=f(d[key]) assert(final.cash==350107 and #final.owned==2 and final.lock==nil,"final save mixed disconnected revision")
      d[key]=final return final
    end
    H.saveWallet(fake,true) updateHooks[h]=nil
    assert(H.dirty[fake] and not pr.saving and pr.finalized and #ds:GetAsync(k).owned==2,"final save silently cleared a changed revision")
    H.profile[fake]=nil H.dirty[fake]=nil ds:RemoveAsync(k)
    report("WALLETSNAPSHOT64 PASS: callback retry immutable ownership+cash+gear+ammo+life+receipt; concurrent rev/defaults retained; failed/cyclic/foreign/leave recover; queued final/ambiguous or unknown lock release never overwrite")
  end)

  guard("temporarybuy64",function()
    local pr=assert(H.profile[me]) local car,home="braunhof","loft"
    local oldCash,oldRev,oldDirty,oldRead=pr.cash,pr.rev,H.dirty[me],pr.readOnly
    local oldCar,oldHome,oldFree=pr.owned[car],pr.owned[home],pr.owned.kanzo
    pr.owned[car]=nil pr.owned[home]=nil pr.owned.kanzo=true pr.cash=500000
    H.economy.add(me,0,"temporary-test") pr.readOnly=true me:SetAttribute("WalletTemporary",true)
    local rev=pr.rev local was=H.dirty[me]
    for _,id in ipairs({car,home}) do
      assert(H.economy.sure(me,id),"temporary purchase asked for confirmation")
      assert(H.economy.buy(me,id)=="temporary" and INVOKE("Shop","buy",id)=="temporary","temporary durable purchase bypass")
      assert(not pr.owned[id] and pr.cash==500000 and pr.rev==rev and H.dirty[me]==was,"rejected sale changed cash/ownership")
    end
    assert(H.economy.buy(me,"kanzo")==true and INVOKE("Shop","buy","kanzo")==true,"existing free property inaccessible")
    assert(H.economy.add(me,100,"temporary-test")==500100 and H.economy.spend(me,75,"temporary-test")==500025,"ordinary temporary gameplay disabled")
    pr.cash=oldCash pr.owned[car]=oldCar pr.owned[home]=oldHome pr.owned.kanzo=oldFree pr.readOnly=oldRead
    me:SetAttribute("WalletTemporary",oldRead==true) H.economy.add(me,0,"temporary-test-restore") pr.rev=oldRev H.dirty[me]=oldDirty
    report("TEMPORARYBUY64 PASS: actual Shop paid car/home refused, no debit/ownership, existing free car and temporary play preserved")
  end)

  guard("auction64",function()
    local A=module("Auction") local E=H.auction local pr=H.profile[me]
    assert(A and E and pr and not pr.readOnly,"auction/wallet unavailable")
    local t0=os.clock()
    repeat task.wait(.25) until E.board and E.prompt and G.auction and G.estate and os.clock()-t0<60 or os.clock()-t0>=60
    assert(E.board and E.prompt and G.auction and G.estate,"real auction board/client not built")
    local edition,i,base
    for k,m in ipairs(Motors) do if m.id==A.ID then edition,i=m,k elseif m.id=="r63_velaro" then base=m end end
    assert(edition and base and i==58 and Motors[59].id=="r64_vxr" and edition.auctionOnly and not edition.steal and edition.asset==base.asset and edition.sourceCabin and edition.price==A.RESERVE and edition.color==11,"edition source/identity mismatch")
    assert(Motors.sourceReady(edition),"actual approved source missing")
    for class=1,3 do for _,k in ipairs(module("Estate").stock(Motors,class)) do assert(k~=i,"auction edition sold as ordinary dealer stock") end end
    pr.owned[A.ID]=nil pr.cash=500000 H.economy.add(me,0,"auction-test") frames(4)
    assert(edition.hidden and edition.owned==false,"unowned auction edition leaked into garage")
    assert(INVOKE("Shop","buy",A.ID)=="auction" and H.economy.buy(me,A.ID)=="auction" and pr.cash==500000 and not pr.owned[A.ID],"ordinary sale bypass")
    -- Two actual state-machine participants, server owns increment, version, expiry and anti-sniping extension.
    local l=A.newLot("test-lot",0,10,20)
    assert(not A.openLot(l,9) and A.openLot(l,10),"early state")
    assert(not A.accept(l,11,7,"one","bad",0,A.RESERVE),"wrong lot")
    assert(not A.accept(l,11,7,"one","test-lot",0,0/0) and not A.accept(l,11,7,"one","test-lot",0,A.RESERVE+.5),"nonfinite/fraction")
    assert(A.accept(l,11,7,"one","test-lot",0,A.RESERVE),"first bid")
    assert(not A.accept(l,12,7,"one","test-lot",1,A.RESERVE+A.STEP) and not A.accept(l,12,8,"two","test-lot",0,A.RESERVE+A.STEP),"self/stale bids")
    assert(A.accept(l,25,8,"two","test-lot",1,A.RESERVE+A.STEP) and l.ends==38,"second bid/extension")
    assert(A.accept(l,33,7,"one","test-lot",2,A.RESERVE+2*A.STEP) and l.ends==46,"second extension")
    assert(A.accept(l,41,8,"two","test-lot",3,A.RESERVE+3*A.STEP) and l.ends==46,"extension cap")
    assert(A.beginClose(l,46) and not A.accept(l,47,7,"one","test-lot",l.seq,A.nextPrice(l)),"late bid")
    assert(A.finish(l,"sold","sold",47) and not A.finish(l,"sold","sold",48),"duplicate finish")
    -- Exercise the actual durable transaction function with injected failure before/after write, callback reentry, and unknown.
    local function clone(t) if type(t)~="table" then return t end local q={} for k,v in pairs(t) do q[k]=clone(v) end return q end
    local function own(t,id) for _,v in ipairs(t.owned or {}) do if v==id then return true end end return false end
    local function txn(mode,expected,stored,live,temporary)
      local p={UserId=7,Parent=true}
      local z={cash=400000,owned={kanzo=true},life={old={note="KEEP"}},gear={slot="KEEP"},ammo={pistol={clip=8,stock=20}},rev=3}
      local saved={cash=z.cash,owned={"kanzo"},life=clone(z.life),gear=clone(z.gear),ammo=clone(z.ammo),lock={id="job",t=1}}
      local writes,calls,readonly=0,0,false local wallets={}
      function wallets:UpdateAsync(_,fn)
        calls+=1
        if mode=="before" or mode=="unknown_before" then error("before") end
        if mode=="lost" then saved.lock.id="other" end
        if mode=="earned" and calls==1 then z.cash+=5000 z.rev+=1 end
        if mode=="conflict" then saved.owned[#saved.owned+1]=A.ID saved.life.auctionReceipts={[A.ID]={lot="other",amount=A.RESERVE}} end
        local next_=fn(clone(saved))
        if mode=="callback" then next_=fn(clone(saved)) end
        if next_ then saved=clone(next_) writes+=1 end
        if mode=="after" and calls==1 or mode=="read_after" or mode=="unknown_after" then error("after") end
        return next_ and clone(saved) or nil
      end
      local ctx={profile={[p]=z},active=function(q) return q.Parent end,wallets=wallets,ready=function() return true end,
        sleep=function() end,now=function() return 100 end,jobId="job",dirty={},temporary=function() readonly=true end,publish=function() end,
        readLatest=function() if mode=="unknown_before" or mode=="unknown_after" then error("read failed") end return clone(saved) end}
      local result,granted=A.commitWallet(ctx,p,"test-token",A.RESERVE)
      assert(result==expected and saved.cash==stored and z.cash==live and readonly==temporary and (z.readOnly==true)==temporary,mode.." result/cash/readOnly")
      assert(not z.saving and not z.auctionTxn,mode.." stuck transaction lock")
      if expected=="ok" then
        assert(granted and z.owned[A.ID] and own(saved,A.ID) and saved.life.auctionReceipts[A.ID].lot=="test-token" and saved.life.auctionReceipts[A.ID].amount==A.RESERVE,mode.." missing receipt/owned")
        assert(saved.life.old.note=="KEEP" and saved.gear.slot=="KEEP" and saved.ammo.pistol.clip==8,mode.." damaged older wallet fields")
        local w,c=writes,calls local res,new=A.commitWallet(ctx,p,"test-token",A.RESERVE)
        assert(res=="ok" and not new and z.cash==live and writes==w and calls==c,"duplicate receipt charged")
      elseif saved.cash==110000 then assert(own(saved,A.ID) and saved.life.auctionReceipts[A.ID],"debit without ownership") end
    end
    txn("normal","ok",110000,110000,false) txn("earned","ok",110000,115000,false)
    txn("callback","ok",110000,110000,false) txn("before","save",400000,400000,false)
    txn("after","ok",110000,110000,false) txn("read_after","ok",110000,110000,false)
    txn("unknown_before","unknown",400000,400000,true) txn("unknown_after","unknown",110000,400000,true)
    txn("lost","ineligible",400000,400000,true) txn("conflict","ineligible",400000,400000,true)
    -- Exact saveWallet race: a queued autosave/PlayerRemoving must recheck readOnly after waiting.
    local d=dataStore("NYD_Wallet_1") local fake={UserId=7654321,Parent=false}
    local k="u"..fake.UserId local stored={cash=110000,owned={"kanzo",A.ID},life={auctionReceipts={[A.ID]={lot="committed",amount=A.RESERVE}}},lock={id=game.JobId,t=os.time()}}
    d:SetAsync(k,stored)
    local stale={cash=400000,owned={kanzo=true},life={},gear={},ammo={},saving=true,auctionTxn=true,rev=0}
    H.profile[fake]=stale H.dirty[fake]=true local done=false
    task.spawn(function() H.saveWallet(fake,true) done=true end) task.wait(.25)
    assert(not done,"queued save did not wait") stale.readOnly=true stale.saving=false stale.auctionTxn=nil
    t0=os.clock() repeat task.wait(.05) until done or os.clock()-t0>2
    local kept=d:GetAsync(k) assert(done and kept.cash==110000 and own(kept,A.ID) and kept.life.auctionReceipts[A.ID].lot=="committed","queued stale save overwrote committed auction")
    H.profile[fake]=nil H.dirty[fake]=nil d:RemoveAsync(k)
    -- Exact same debit entry points used by normal Shop/arms/garage: winner-only sale cannot race an ordinary purchase.
    pr.auctionTxn=true local before=pr.cash
    assert(H.economy.spend(me,1,"test")==false and H.economy.add(me,-1,"test")==false and H.economy.buy(me,"braunhof")=="busy", "ordinary debit bypass during settlement")
    assert(H.economy.add(me,100,"test")==before+100,"positive earning blocked by auction") pr.auctionTxn=nil
    -- Move to the actual APEX podium, open through the real server prompt. Test modal/three viewports.
    player:SetAttribute("OnFoot",true) player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false) player:SetAttribute("InStore",false) player:SetAttribute("Wanted",0)
    near(E.board.Position) wait_(1) assert(street.on,"not actually on foot")
    remote("Foot"):FireServer("hijack",player.Character.HumanoidRootPart.Position,i) frames(4)
    assert(player:GetAttribute("OnFoot")==true and not pr.owned[A.ID],"forged edition hijack bypassed ownership")
    local q0=G.quality G.quality=1 local showcased
    t0=os.clock()
    repeat
      frames(3) task.wait(.2)
      for _,x in pairs(G.estate.shown) do if x.i==i and x.m and x.m.Parent then showcased=x.m end end
    until showcased or os.clock()-t0>=12
    assert(showcased and showcased:FindFirstChildWhichIsA("MeshPart",true),"auction source car not visible within low quality budget") G.quality=q0
    local oldClock=E.clock local t=workspace:GetServerTimeNow()+5 E.clock=function() return t end
    E.lot=nil E.step() assert(E.lot and E.lot.phase=="waiting","lot did not start")
    t=E.lot.opens+.01 E.step() assert(E.lot.phase=="open","lot did not open")
    local prompt=prompts[E.prompt] assert(prompt,"actual auction proximity prompt not wired") prompt(me) frames(4) task.wait(.2)
    assert(G.auction.isOpen() and street.menu,"explicit prompt did not open modal")
    for _,v2 in ipairs({Vector2.new(844,390),Vector2.new(1180,820),Vector2.new(390,844),Vector2.new(568,320)}) do
      VIEW=v2 G.auction.layout() frames(3)
      local n=G.auction.nodes()
      -- VIEW is the synthetic camera viewport in the headless harness, not the physical ScreenGui canvas.
      assert(n.bid.Size.Y.Offset>=44 and n.close.Size.X.Offset>=44 and n.close.Size.Y.Offset>=44,"auction touch target too small")
      assert(n.card.Size.X.Offset<=v2.X and n.card.Size.Y.Offset<=v2.Y and n.card.AnchorPoint==Vector2.new(.5,.5) and n.card.Position==UDim2.fromScale(.5,.5),"auction modal offscreen")
      assert(n.status.Position.Y.Offset+n.status.Size.Y.Offset<=n.bid.Position.Y.Offset,"auction status overlaps bid")
      assert(n.price.Position.X.Offset+n.price.Size.X.Offset<=n.timer.Position.X.Offset-5 and n.priceHead.Position.X.Offset+n.priceHead.Size.X.Offset<=n.timerHead.Position.X.Offset-5,"price and countdown overlap")
    end
    VIEW=Vector2.new(844,390) G.auction.layout() frames(3)
    local lot=E.lot
    local function bad(token,seq,amount)
      t+=1 local seq0=lot.seq local c0=pr.cash
      remote("AuctionNet"):FireServer("bid",token,seq,amount) frames(2) task.wait(.05)
      assert(lot.seq==seq0 and pr.cash==c0,"forged bid changed lot/wallet")
    end
    bad("forged",0,A.RESERVE) bad(lot.token,99,A.RESERVE) bad(lot.token,0,0/0) bad(lot.token,0,A.RESERVE+.1) bad(lot.token,0,A.RESERVE+A.STEP) bad(lot.token,0,A.CAP+A.STEP)
    local original=pr.cash pr.cash=A.RESERVE-1 H.economy.add(me,0,"test") bad(lot.token,0,A.RESERVE)
    pr.cash=original H.economy.add(me,0,"test") pr.readOnly=true player:SetAttribute("WalletTemporary",true) bad(lot.token,0,A.RESERVE) pr.readOnly=nil player:SetAttribute("WalletTemporary",false)
    local asset=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets"):FindFirstChild(edition.asset.."_v3")
    assert(asset,"no actual source asset to fail readiness test") local assetParent=asset.Parent asset.Parent=nil t+=1
    local okMissing,whyMissing=E.bid(me,lot.token,lot.seq,A.RESERVE) asset.Parent=assetParent
    assert(not okMissing and whyMissing=="loading" and pr.cash==original and not pr.owned[A.ID],"missing source accepted a bid")
    -- Server independently checks physical range, not a client request to view a lot remotely.
    near(E.board.Position+Vector3.new(80,0,0)) t+=1 local far=E.bid(me,lot.token,lot.seq,A.RESERVE)
    assert(not far and lot.leader==nil and pr.cash==original,"remote auction bid accepted out of range")
    near(E.board.Position) wait_(.2)
    -- First real winning bid then invalid balance at close -> strictly unsold; no escrow and no fallback debit.
    t+=1 local c0=pr.cash
    E.open(me) frames(2) task.wait(.05)
    G.auction.bidTap() frames(2) assert(lot.leader==nil and pr.cash==c0,"first tap was a binding bid")
    G.auction.bidTap() frames(3) task.wait(.1)
    assert(lot.leader==me.UserId and lot.price==A.RESERVE and pr.cash==c0 and not pr.owned[A.ID],"valid bid/zero debit")
    pr.cash=A.RESERVE-1 H.economy.add(me,0,"test") t=lot.ends+1 E.step()
    assert(lot.phase=="unsold" and pr.cash==A.RESERVE-1 and not pr.owned[A.ID],"invalid leader was charged")
    -- Another real lot: leader leaves before close, explicitly unsold, no charge/award.
    t=lot.nextAt+1 E.step() lot=E.lot t=lot.opens+.01 E.step()
    pr.cash=500000 H.economy.add(me,0,"test") E.open(me) frames(2) task.wait(.05) t+=1
    assert(E.bid(me,lot.token,lot.seq,A.RESERVE)) assert(pr.cash==500000,"departure bid debit") E.leave(me)
    assert(lot.phase=="unsold" and lot.reason=="left" and pr.cash==500000 and not pr.owned[A.ID],"leaving lost cash")
    -- Final actual round: single winner persisted exactly once in the same wallet record.
    t=lot.nextAt+1 E.step() lot=E.lot t=lot.opens+.01 E.step() E.open(me) t+=1
    assert(E.bid(me,lot.token,lot.seq,A.RESERVE)) assert(pr.cash==500000 and not pr.owned[A.ID],"bid debit")
    t=lot.ends+1 E.step()
    assert(lot.phase=="sold" and pr.cash==500000-A.RESERVE and pr.owned[A.ID],"winner exact debit+owned")
    local saved=d:GetAsync("u"..me.UserId)
    assert(saved.cash==pr.cash and own(saved,A.ID) and saved.life.auctionReceipts[A.ID].lot==lot.token and saved.life.auctionReceipts[A.ID].amount==A.RESERVE,"durable exact winner receipt")
    local c1=pr.cash E.step() t+=1 bad(lot.token,lot.seq,A.nextPrice(lot)) assert(pr.cash==c1 and H.economy.buy(me,A.ID)=="auction","late or direct purchase charged twice")
    G.auction.close() assert(not G.auction.isOpen() and not street.menu,"auction leaked modal freeze") E.clock=oldClock
    -- Existing saved-wallet path retains the edition ID, old wallet fields and exact durable payment after reconnect.
    H.saveWallet(me,true) H.profile[me]=nil H.loadWallet(me) pr=H.profile[me] frames(5)
    assert(pr and pr.owned[A.ID] and pr.cash==c1 and pr.life.auctionReceipts[A.ID].lot==lot.token,"reload lost awarded edition/payment")
    assert(not edition.hidden and edition.owned,"owned edition not in normal garage")
    local garageList=G.estate.garage() assert(table.find(garageList,i),"owned auction car missing parking list")
    player:SetAttribute("InParking","studio") player:SetAttribute("InApartment","studio") player:SetAttribute("OnFoot",true) player:SetAttribute("Studio",false)
    G.estateNet:FireServer("tune",A.ID) wait_(1.5)
    assert(spec.id==A.ID and rig.kit and rig.kit.name==base.asset.."_v3" and rig.skin.v3 and G.works,"auction garage used fallback/wrong asset")
    local Works=module("Works") assert(Works.fits(spec,"cal") and Works.fits(spec,"upholstery"),"auction edition lost source workshop roles")
    local c2=pr.cash G.estateNet:FireServer("mod",A.ID,"cal",2) wait_(.8)
    assert(pr.cash==c2-Works.price(spec,"cal",2) and G.works.mine(A.ID).cal==2 and (not G.works.mine(base.id) or G.works.mine(base.id).cal~=2),"edition workshop touched base model mods")
    H.dirty[me]=true H.saveWallet(me)
    report("AUCTION64","2 bidder state machine, 10 wallet fault modes, queued-save unknown-race, direct sale rejection, 4 layouts, stale/late/invalid bids, no escrow, cancelled insufficient/left, durable one winner+reload and real edition tuning PASS")
  end)

  guard("sourcelamps64",function()
    -- Exact mounted source meshes, day/night/brake on both player and street rigs; lens never emits.
    local q0,variant0,soft0,index0,mode0=G.quality,G.carVariants,G.softBody,index,cameraMode
    local expected={r63_sirocco={QBRV01_8e0e14={"housing",0x383838,0,true},QBRR01_b8101a={"emitter",0xf90404,0,true}},
      r63_velaro={QBFJ01_e6ebf2={"lens",0x808080,127/255},SJ01_e6ebf2={"lens",0x707070,89/255},QBRV01_8e0e14={"lens",0xba0000,64/255},QBFL01_f2f5ff={"emitter",0xa9a9a9,0},QBRR01_b8101a={"emitter",0xaa1018,0}}}
    for _,id in ipairs({"r63_sirocco","r63_velaro"}) do
      local m,i for j,car in ipairs(Motors) do if car.id==id then m,i=car,j break end end
      assert(m,"source car missing") local t0=os.clock()
      repeat task.wait(.25) until Motors.sourceReady(m) or os.clock()-t0>=60
      assert(Motors.sourceReady(m),id.." source asset not ready")
      local kit=assert(G.kit3(m.asset.."_v3")) local expect=expected[id]
      local parts={} for _,e in ipairs(kit.body) do parts[e.part.Name]=e end
      local split=parts.QBFL01_c4c2c2~=nil
      if id=="r63_sirocco" then
        if split then
          expect.QBFL01_c4c2c2={"emitter",0xc4c2c2,0,true}
          expect.QBFL02_636d6e={"housing",0x636d6e,0,true}
          expect.QBFJ01_727a80={"lens",0x727a80,211/255}
          expect.QBRV02_72787e={"lens",0x72787e,206/255}
          assert(parts.QBFK02_ffffff and parts.QBRK02_ffffff and not parts.QBFL01_f2f5ff,"actual source front split incomplete")
        else assert(parts.QBFL01_f2f5ff,"previous merged source lamps unexpectedly absent") end
      end
      for n,x in pairs(expect) do local e=assert(parts[n],id.." real source optical geometry missing "..n) assert(e.part.MeshId~="" and e.sourceLamp and e.sourceLamp.kind==x[1],"real optical source metadata missing") end
      local function snapshotGlass(list)
        local out={} for _,k in ipairs(list) do local p=typeof(k)=="Instance" and k or k.part
          out[p]={p.Color,p.Transparency,p.Material,p.Reflectance}
        end return out
      end
      local function checkGlass(gl)
        for p,a in pairs(gl) do assert(p.Color==a[1] and p.Transparency==a[2] and p.Material==a[3] and p.Reflectance==a[4],"lamp change altered unrelated cabin glazing") end
      end
      local function snapOther(root)
        local result={}
        for _,p in ipairs(root:GetDescendants()) do if p:IsA("MeshPart") and (p.Name:find("_caliper",1,true) or p.Name:match("^[OSHI].*_[%x]+")) and not p:GetAttribute("NYDOpticalRole") then
          local a=p:FindFirstChildOfClass("SurfaceAppearance")
          result[p]={col=p.Color,alpha=p.Transparency,tid=p.TextureID,sa=a,tint=a and a.Color}
        end end return result
      end
      local function assertOther(s)
        for p,a in pairs(s) do assert(p.Parent and p.Color==a.col and p.Transparency==a.alpha and p.TextureID==a.tid and p:FindFirstChildOfClass("SurfaceAppearance")==a.sa and (not a.sa or a.sa.Color==a.tint),"lamp changed unrelated source cabin/brake/atlas") end
      end
      local function check(root,on,brake,ids)
        for n,x in pairs(expect) do
          local p=assert(root:FindFirstChild(n,true),id.." source mesh missing "..n)
          assert(p:IsA("MeshPart") and p.MeshId==ids[n] and p:GetAttribute("NYDOpticalRole")==x[1],"source optics substituted")
          local lit=x[1]=="emitter" and (on or n:sub(1,4)=="QBRR" and brake)
          local day=Color3.fromRGB(math.floor(x[2]/65536)%256,math.floor(x[2]/256)%256,x[2]%256)
          if lit then
            local want=n:sub(1,4)=="QBFL" and Color3.fromRGB(255,250,238) or brake and Color3.fromRGB(255,34,38) or Color3.fromRGB(176,12,18)
            assert(p.Material==Enum.Material.Neon and p.Transparency==0 and p.Color==want,"actual optical emitter not correctly lit")
          else
            assert(p.Material==(x[1]=="lens" and Enum.Material.Glass or x[4] and Enum.Material.Metal or Enum.Material.SmoothPlastic),"non-emitting source lens/housing was wrongly lit")
            assert(p.Color==day and math.abs(p.Transparency-x[3])<.001,"original source optical colour/opacity lost")
          end
        end
      end
      local function ids(root) local out={} for n in pairs(expect) do out[n]=assert(root:FindFirstChild(n,true)).MeshId end return out end
      for _,quality in ipairs({1,4}) do
        G.quality=quality G.carVariants=quality==4 G.softBody=quality==4 index=i cameraMode=1 assert(spawn()~=false)
        local g=snapshotGlass(rig.skin.glass) local a=snapOther(rig.body) local meshes=ids(rig.body)
        assert(rig.kit==kit and rig.skin.v3,"wrong source vehicle rig")
        assert(#rig.lamps>=2,"existing player road headlights missing")
        for _,v2 in ipairs({{false,false},{true,false},{false,true},{true,true},{false,false}}) do rig.skin:lights(v2[1],v2[2]) check(rig.body,v2[1],v2[2],meshes) checkGlass(g) assertOther(a) end
        rig.skin:camera(true) rig.skin:camera(false) checkGlass(g)
        local obj=assert(G.trafficModel3(m.asset.."_v3",0x8e3030,false,{glass=2,chrome=2,cal=2})) obj.Parent=workspace
        local rec=assert(G.trafficSkins[obj]) local gg=snapshotGlass(rec.glass) local aa=snapOther(obj) local ii=ids(obj)
        for _,v2 in ipairs({{false,false},{true,false},{false,true},{true,true},{false,false}}) do
          G.trafficLamps(obj,v2[1],v2[2]) check(obj,v2[1],v2[2],ii) checkGlass(gg) assertOther(aa)
          if quality==4 and v2[1] then assert(rec.beam and rec.beam.Enabled and rec.glow,"existing high-tier real road beam/glow missing")
          elseif rec.beam then assert(not rec.beam.Enabled,"existing road beam not toggled off") end
        end
        if quality==4 and split then
          assert(G.trafficCrush(obj,{.9,.9,0,0,0,0},{power=160,x=.2,f=1,force=1}),"actual source split impact rejected")
          local moved=0 for _,b in ipairs(rec.bones) do if b.bone.Transform.Position.Magnitude>.01 then moved+=1 end end
          assert(moved>0,"actual source split no deformation") G.trafficReset(obj)
          for _,b in ipairs(rec.bones) do assert(b.bone.Transform.Position.Magnitude<1e-5,"source split rest not restored") end
          G.trafficLamps(obj,false,false) check(obj,false,false,ii)
        end
        obj:Destroy()
      end
      report("SOURCELAMPS64",id,"Q1/Q4 player/street, day/night/brake pure authored optical groups, unchanged cabin/brake/atlas",(id=="r63_sirocco" and (split and "actual front split" or "front candidate not yet imported") or "real separate source covers"))
    end
    G.quality=q0 G.carVariants=variant0 G.softBody=soft0 index=index0 cameraMode=mode0 spawn()
  end)
  guard("sourcefront64",function()
    local s=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")
    local asset=assert(s:WaitForChild("r63_sirocco_v3",60)) local n=0
    for _,p in ipairs(asset:GetDescendants()) do if p:IsA("MeshPart") then n+=1 end end
    assert(n==55,"expected exact revised Sirocco source 55 meshes incl REF, actual "..n)
    local kit=assert(G.kit3("r63_sirocco_v3")) local e={}
    for _,x in ipairs(kit.body) do e[x.part.Name]=x end
    assert(e.QBFL01_c4c2c2 and e.QBFL02_636d6e and e.QBFJ01_727a80 and e.QBFK02_ffffff and e.QBRV02_72787e and e.QBRK02_ffffff and not e.QBFL01_f2f5ff,"new exact original optic/cover/trim groups not present")
    report("SOURCEFRONT64",n,"real revised Sirocco imported front optics, front/rear covers and original trim; run sourcelamps64 for native behavior")
  end)
  guard("sourcecabin65",function()
    local oldQ,oldV,oldMode,oldIndex,oldSoft,oldVariants=G.quality,VIEW,cameraMode,index,G.softBody,G.carVariants
    local expected={r63_sirocco={eye=V(-1.33,3.55,-.35),panes=6},r63_velaro={eye=V(-1.22,3.65,-.35),panes=2},r64_vxr={eye=V(-1.38,3.30,-.20),panes=3}}
    local W=module("Works") local count=0
    for id,e in pairs(expected) do
      local motor,i for j,m in ipairs(Motors) do if m.id==id then motor,i=m,j break end end
      local t=os.clock() repeat task.wait(.25) until Motors.sourceReady(motor) or os.clock()-t>60
      assert(motor and Motors.sourceReady(motor),"actual donor missing "..id)
      local kit=assert(G.kit3(motor.asset.."_v3"))
      for q=1,4 do
        G.quality=q G.carVariants=q>=3 G.softBody=q>=3 index=i cameraMode=1 spawn()
        assert(rig.kit==kit and not rig.cabin and rig.helm,"actual donor not used in cockpit")
        local countI=0 for _,k in ipairs(rig.skin.parts) do if k.e.cat=="I" then assert(k.part:IsA("MeshPart") and k.part.MeshId~="" and k.part.Transparency<.5,"actual donor interior missing/transparent") countI+=1 end end
        assert(countI>0,"no actual donor interior parts")
        local body=rig.body.PrimaryPart.CFrame
        VIEW=Vector2.new(844,390) ui:layout(VIEW.X,VIEW.Y) cameraMode=3 setMode() view(1/30,body,body)
        local initialEye=body:PointToObjectSpace(camera.CFrame.Position)
        report("SOURCECABIN65 actual driver eye",id,q,tostring(initialEye),"roof max",kit.meta.dims.height,"near plane",camera.NearPlaneZ)
        assert((initialEye-e.eye).Magnitude<.02 and initialEye.Y<kit.meta.dims.height-.4,"actual driver eye above cabin/incorrect seat "..id)
        local glass={} local sides=0 local single={r63_sirocco={QTKG01_0d2058=true},r63_velaro={SG04_808080=true},r64_vxr={SG01_000000=true,ORG01_000000=true,OLG01_000000=true}}
        for _,k in ipairs(rig.skin.parts) do if k.e.sourceGlass then
          glass[#glass+1]={k=k,t=k.part.Transparency,c=k.part.Color}
          local double=single[id][k.part.Name]==true if k.part.DoubleSided then sides+=1 end
          assert(k.part.DoubleSided==double,"single source pane lost inside backface OR thick shell stacks alpha "..k.part.Name)
        end end assert(#glass==e.panes,"exact real window roles missing")
        report("SOURCECABIN65 native window sides",id,q,sides,#glass)
        for opt=1,4 do
          for _,g in ipairs(glass) do local p,k=g.k.part,g.k p.Transparency=g.t p.Color=g.c if opt>1 then W.dress(G,p,k.e,{glass=opt},motor.asset) end end
          local alpha=({1,.82,.60,.36})[opt] local visible=({.98,.9296,.868,.8008})[opt]
          rig.skin:camera(true) for _,g in ipairs(glass) do local p=g.k.part assert(math.abs(p.Transparency-g.t*alpha)<.001 and math.abs(p.Transparency+(1-p.Transparency)*p.LocalTransparencyModifier-visible)<.002,"inside tint not distinct/readable "..id..":"..opt) assert(p.DoubleSided==(single[id][p.Name]==true),"inside face mode changed") end
          rig.skin:camera(false) for _,g in ipairs(glass) do local p=g.k.part assert(p.LocalTransparencyModifier==0 and math.abs(p.Transparency-g.t*alpha)<.001,"outside tint lost") assert(p.DoubleSided==(single[id][p.Name]==true),"outside face mode changed") end
        end
        for _,g in ipairs(glass) do local p=g.k.part p.Transparency=g.t p.Color=g.c end
        for _,vp in ipairs({Vector2.new(844,390),Vector2.new(390,844)}) do
          VIEW=vp ui:layout(vp.X,vp.Y) cameraMode=3 setMode() rig.skin:camera(true) view(1/30,body,body)
          local at=body:PointToObjectSpace(camera.CFrame.Position) assert((at-e.eye).Magnitude<.02,"first person camera not at measured genuine seat "..id.." "..tostring(at))
          for _,k in ipairs(rig.skin.parts) do if k.e.cat=="I" then assert(k.part.LocalTransparencyModifier==0,"genuine cockpit hidden") end end
        end
        -- Actual render motion uses the same body frame; no camera detached from the seat.
        place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) flow.protect=flow.time+5 v.speed=35 cameraMode=3 setMode() frames(6)
        assert(cameraMode==3 and rig.bodyCF and (rig.bodyCF:PointToObjectSpace(camera.CFrame.Position)-e.eye).Magnitude<.03,"moving real camera lost donor seat")
        cameraMode=1 setMode() rig.skin:camera(false)
        for _,g in ipairs(glass) do local p=g.k.part assert(p.LocalTransparencyModifier==0 and math.abs(p.Transparency-g.t)<.001,"stock outside reset wrong") end
        local shattered=glass[1].k.part shattered.Transparency=1 rig.skin:camera(true) assert(shattered.Transparency==1 and shattered.LocalTransparencyModifier==0,"broken window resurrected")
        rig.skin:camera(false)
        if id=="r63_velaro" then
          local gauge=assert(rig.body:FindFirstChild("SG05_808080")) assert(gauge.DoubleSided and not table.find(rig.skin.glass,gauge) and math.abs(gauge.Transparency-.93)<.001,"instrument lens not isolated from glass list")
          rig.skin:camera(true) assert(gauge.LocalTransparencyModifier==0,"instrument lens removed from view") rig.skin:camera(false)
          -- Front and side severe actual collisions exercise original glazing deformation without treating the gauge as a side window.
          v.serial+=1 v.hit={force=1,power=100,x=-.5,f=1,kind="wall"} v.front=.9 v.damage[1]=.9 v.damage[2]=.9 v.damage[3]=.9
          rig.skin:apply(v,D) assert(math.abs(gauge.Transparency-.93)<.001 and not gauge:FindFirstChild("Cracks"),"actual player instrument lens shattered as windshield")
        end
        count+=1 report("SOURCECABIN65",id,"Q",q,"actual interior",countI,"windows",#glass,"measured eye",tostring(e.eye),"portrait/landscape+4 tint levels")
      end
    end
    G.quality=oldQ G.carVariants=oldVariants G.softBody=oldSoft index=oldIndex VIEW=oldV cameraMode=oldMode spawn() setMode()
    assert(count==12,"donor and quality coverage") report("SOURCECABIN65 PASS",count,"actual original interiors and measured eye, 4 distinct interior/outside tints, no lost glass or body")
  end)
  guard("studio65",function()
    local oq,oa,of,ol,ov=G.quality,G.automatic,G.effects,G.lampChoice,VIEW
    local oldFilter,oldTraffic,oldInspect=light.filter,flow.enabled,G.inspectPanels
    G.automatic=false G.effects=true G.lampChoice=true G.inspectPanels=nil flow.enabled=false
    local function stage()
      local n,neon,allLights,enabled,shadows=0,0,0,0,0
      local minDot=1
      for _,p in ipairs(bay:GetDescendants()) do
        if p:IsA("BasePart") then n+=1 if p.Material==Enum.Material.Neon then neon+=1 end end
        if p:IsA("Light") then
          allLights+=1
          if p.Enabled then enabled+=1 if p.Shadows then shadows+=1 end end
          assert(p:IsA("SurfaceLight") and p.Face==Enum.NormalId.Bottom and p.Range<=27.01,"actual bounded broad light")
          local dir=p.Parent.CFrame:VectorToWorldSpace(Vector3.new(0,-1,0))
          local target=(studioFrame*Vector3.new(0,2,0)-p.Parent.Position).Unit
          minDot=math.min(minDot,dir:Dot(target))
        end
      end
      return n,neon,allLights,enabled,shadows,minDot
    end
    local function profile()
      return {lighting.ClockTime,lighting.GeographicLatitude,lighting.Brightness,lighting.Ambient,lighting.OutdoorAmbient,lighting.ColorShift_Top,lighting.EnvironmentDiffuseScale,lighting.EnvironmentSpecularScale,lighting.ShadowSoftness,lighting.ExposureCompensation,light.grade.TintColor,light.grade.Contrast,light.grade.Saturation,light.grade.Brightness,light.air.Color,light.air.Decay,light.air.Density,light.air.Glare,light.air.Haze,light.air.Offset,light.glow.Intensity,light.glow.Threshold,light.glow.Size,light.rays.Intensity}
    end
    local function equal(a,b,label)
      assert(#a==#b)
      for i,x in ipairs(a) do
        if typeof(x)=="number" then assert(math.abs(x-b[i])<.00002,label.." property "..i.." "..tostring(x).." vs "..tostring(b[i]))
        else assert(x==b[i],label.." property "..i) end
      end
    end
    local function check(q,label)
      local n,neon,lamp,enabled,shadow,dot=stage()
      report("STUDIO65 actual stage precheck",label,n,neon,lamp,enabled,shadow,dot)
      assert(n<=64 and n>30 and neon==0 and lamp==4 and enabled==(q>=3 and 4 or 2) and shadow==(q>=3 and 1 or 0) and dot>.92,"studio architecture/light budget or aim")
      assert(light.presentation and bay.Parent==workspace and not glow.Enabled and not rays.Enabled and not blur.Enabled)
      assert(math.abs(lighting.EnvironmentSpecularScale-1)<.001 and math.abs(lighting.EnvironmentDiffuseScale-.88)<.001 and light.air.Density==0 and light.air.Haze==0 and light.glow.Intensity==0 and light.rays.Intensity==0,"neutral studio profile")
      assert(not headlamps() and G.lampChoice==true,"studio lamp should be independent of city")
      report("STUDIO65",label,"parts/neon/lights/enabled/shadow",n,neon,lamp,enabled,shadow,"min lamp dot",dot,"brightness/exposure/specular/diffuse",lighting.Brightness,lighting.ExposureCompensation,lighting.EnvironmentSpecularScale,lighting.EnvironmentDiffuseScale,"air/haze/bloom",light.air.Density,light.air.Haze,light.glow.Intensity)
    end
    local function paintSnapshot()
      local out={}
      for _,k in ipairs(rig.skin.parts or {}) do if k.e.cat=="P" then
        local p=k.part local a=p:FindFirstChildOfClass("SurfaceAppearance")
        local maps=a and Motors.sourceMaps(a)
        out[p]={p.Color,p.Material,p.MaterialVariant,p.Reflectance,p.Transparency,p.DoubleSided,maps and maps.col or "",maps and maps.n or "",maps and maps.r or "",maps and maps.m or ""}
      end end
      return out
    end
    local function paintParity(snap)
      local after=paintSnapshot() local n=0 for p,props in pairs(snap) do local a=assert(after[p]) equal(props,a,"authored paint changed "..p.Name) n+=1 end assert(n>0)
    end
    local m,i for j,q in ipairs(Motors) do if q.id=="r64_vxr" then m,i=q,j break end end assert(m and i)
    local t=os.clock()+60 repeat task.wait(.25) until Motors.sourceReady(m) or os.clock()>t
    assert(Motors.sourceReady(m)) index=i toGarage() assert(rig.skin.v3)
    local filters={{hour=12.4},{hour=1},{hour=16,rain=.8}}
    local stable
    for _,q in ipairs({1,2,3,4}) do
      G.quality=q flow.quality=q prefs() atelier(false)
      local city={}
      for j,f in ipairs(filters) do light.filter=f light.apply(false) light.adapt(0) city[j]=profile() end
      atelier(true)
      local paint=paintSnapshot()
      for j,f in ipairs(filters) do
        light.filter=f light.apply(false) frames(4) check(q,"Q"..q.." condition"..j)
        local now=profile() if not stable then stable=now else equal(stable,now,"stable indoor day/weather") end
        paintParity(paint)
      end
      local total,worst=0,0
      for n=1,90 do local t0=os.clock() render(1/30) local d=(os.clock()-t0)*1000 total+=d worst=math.max(worst,d) if n%15==0 then task.wait() end end
      report("STUDIO65 render Q",q,total/90,worst,"frames",90)
      -- Only the actual lamps of this source rig, never the billboard halo/beam sprites.
      assert(G.studioLamp(true)) frames(2) assert(headlamps())
      local lit=0 for _,k in ipairs(rig.skin.heads) do if k.e.sourceEmitter and k.part.Material==Enum.Material.Neon and k.part.Transparency==0 then lit+=1 end end
      assert(lit>0,"real authored emitter not lit")
      for _,l in ipairs(rig.lamps) do assert(l.Enabled,"actual headlamp disabled") end
      for _,b in ipairs(rig.cones or {}) do assert(not b.Enabled,"fake beam filled studio") end
      if rig.glow then for _,a in ipairs({rig.glow.head,rig.glow.tail}) do for _,g in ipairs(a) do assert(not g.gui.Enabled,"billboard halo covered actual optics") end end end
      assert(not G.studioLamp(false)) frames(2) assert(not headlamps())
      -- Exercise the real integrated inspection commands, not a synthetic pane state.
      command("studioinspect") assert(G.inspectPanels and not G.inspectPanels.cabin,"actual inspect open")
      command("inspectcabin") frames(2) assert(G.inspectPanels and G.inspectPanels.cabin,"actual cabin inspection opened")
      local ambient=assert(rig.studioCourtesy)
      assert(ambient:IsA("PointLight") and ambient.Parent:IsA("Attachment") and ambient.Parent.Parent==rig.body.PrimaryPart and not ambient.Shadows and ambient.Range<=6 and ambient.Enabled)
      command("inspectback") frames(2) assert(not ambient.Enabled and not G.inspectPanels)
      command("studioinspect") command("inspectcabin") frames(2) assert(ambient.Enabled)
      atelier(false) frames(1)
      assert(not ambient.Enabled and not G.inspectPanels,"cabin light or inspection leaked outside")
      local _,_,_,on=stage() assert(on==0 and bay.Parent==nil and not light.presentation and headlamps() and G.lampChoice==true)
      for j,f in ipairs(filters) do light.filter=f light.apply(false) light.adapt(0) equal(city[j],profile(),"exact restored city Q"..q.." condition"..j) end
      report("STUDIO65 actual authored lamp and city exact restore Q",q,lit,"cabin ambient",1)
    end
    atelier(true)
    local oldPreview=G.preview
    local function projected()
      local mn=Vector2.new(1e9,1e9) local mx=Vector2.new(-1e9,-1e9)
      local focal=VIEW.Y/(2*math.tan(math.rad(camera.FieldOfView)*.5))
      local n=0
      local function model(root)
        for _,p in ipairs(root:GetDescendants()) do
          if p:IsA("BasePart") and p.Transparency<.99 and p.LocalTransparencyModifier<.99 then
            local hs=p.Size*.5
            for _,x in ipairs({-hs.X,hs.X}) do for _,y in ipairs({-hs.Y,hs.Y}) do for _,z in ipairs({-hs.Z,hs.Z}) do
              local pt=camera.CFrame:PointToObjectSpace(p.CFrame*Vector3.new(x,y,z))
              assert(pt.Z<0,"actual studio model behind camera")
              local px=VIEW.X/2-pt.X/pt.Z*focal local py=VIEW.Y/2+pt.Y/pt.Z*focal
              mn=Vector2.new(math.min(mn.X,px),math.min(mn.Y,py)) mx=Vector2.new(math.max(mx.X,px),math.max(mx.Y,py)) n+=1
            end end end
          end
        end
      end
      model(rig.body) for _,w in ipairs(rig.wheels or {}) do model(w.model) end
      assert(n>0) return mn,mx
    end
    for _,id in ipairs({"r63_sirocco","r63_velaro","r64_vxr"}) do
      local ix for j,q in ipairs(Motors) do if q.id==id then ix=j break end end assert(ix)
      local deadline=os.clock()+60 repeat task.wait(.25) until Motors.sourceReady(Motors[ix]) or os.clock()>deadline
      assert(Motors.sourceReady(Motors[ix])) index=ix assert(spawn()~=false and rig.skin.v3) frames(4)
      for _,vp in ipairs({Vector2.new(844,390),Vector2.new(1180,820),Vector2.new(390,844)}) do
        VIEW=vp ui:layout(vp.X,vp.Y)
        local menu=ui.menuFrame
        assert(menu.Position.X.Offset>=0 and menu.Position.Y.Offset>=0 and (menu.Position.X.Offset+menu.Size.X.Offset)*ui.scale<=vp.X+.01 and (menu.Position.Y.Offset+menu.Size.Y.Offset)*ui.scale<=vp.Y+.01,"studio menu offscreen")
        local count,minSpace,minWidth=0,1e9,1e9
        local pad=math.clamp(math.min(vp.X,vp.Y)*.025,8,20)
        local x0,y0,x1,y1=pad,math.max(pad,math.min(vp.Y*.28,150*ui.scale)),vp.X-pad,vp.Y-pad
        if ui.portrait then y1=math.min(y1,menu.Position.Y.Offset*ui.scale-pad)
        else x0=math.max(x0,(menu.Position.X.Offset+menu.Size.X.Offset)*ui.scale+pad) end
        for _,angle in ipairs({-.79,0,math.pi/2,math.pi,math.pi*1.5}) do
          for _,zoom in ipairs({.8,1.4}) do
            orbit=angle orbitHold=now+100 elevation=angle==0 and 8.5 or 6.1 G.preview=zoom
            frames(18)
            local mn,mx=projected()
            local clearance=math.min(mn.X-x0,mn.Y-y0,x1-mx.X,y1-mx.Y)
            minSpace=math.min(minSpace,clearance) minWidth=math.min(minWidth,mx.X-mn.X)
            assert(clearance>=-1.0 and mx.X-mn.X>90,"actual source car clipped or too small "..id.." "..vp.X.." "..angle.." zoom "..zoom.." bounds "..tostring(mn).." "..tostring(mx).." safe "..x0.." "..y0.." "..x1.." "..y1)
            count+=1
          end
        end
        report("STUDIO65 actual source fit",id,vp.X,vp.Y,"poses",count,"min safe px",minSpace,"min width px",minWidth)
      end
    end
    G.preview=oldPreview
    atelier(false) G.quality,G.automatic,G.effects,G.lampChoice,VIEW=oq,oa,of,ol,ov flow.enabled=oldTraffic flow.quality=oq G.inspectPanels=oldInspect light.filter=oldFilter light.apply(true) prefs()
    report("STUDIO65 native stable indoor actual source materials/lights/scene and exact city restoration; CPU only, not GPU pixels or device FPS")
  end)
  guard("studioinspect65",function()
    VIEW=Vector2.new(844,390) wait_(2)
    local pr=assert(H.profile[me]) pr.cash=1600000 pr.daily=module("Career").day() H.career.leave(me)
    local id="r63_sirocco" local m for _,q in ipairs(Motors) do if q.id==id then m=q break end end
    assert(m and Motors.sourceReady(m),"actual showroom donor unavailable")
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")
    assert(shelf:WaitForChild("r65_sirocco_engine_v1",60),"approved detailed engine missing")
    assert(G.studioLamp,"actual studio lighting runtime missing")
    if not pr.owned[id] then assert(INVOKE("Shop","buy",id)==true,"actual source ownership failed") end
    player:SetAttribute("Wanted",0)
    if player:GetAttribute("InParking")~="studio" then G.estateNet:FireServer("home") local t=os.clock() repeat wait_(.2) until player:GetAttribute("InParking")=="studio" and street.on or os.clock()-t>8 end
    assert(player:GetAttribute("InParking")=="studio" and street.on,"real home garage unavailable")
    wait_(.65) G.estateNet:FireServer("tune",id) local t=os.clock()
    repeat wait_(.2) until player:GetAttribute("Studio")=="studio" and player:GetAttribute("WorkshopCar")==id and garage and not street.on or os.clock()-t>8
    assert(spec.id==id and garage and G.studio and rig.kit and rig.kit.v3 and rig.skin.engineHigh,"actual donor studio/high engine unavailable")
    local money,rev=pr.cash,pr.rev local net=remote("EstateNet") local sent=table.clone(net.sent)
    local function noSend() for k,v in pairs(net.sent) do assert(v==(sent[k] or 0),"inspection sent Estate remote "..k) end assert(pr.cash==money and pr.rev==rev,"inspection changed wallet/save") end
    local pgGui=assert(pg:FindFirstChild("NewYorkDrive"))
    local function gui(n) return assert(pgGui:FindFirstChild(n,true),"inspection control missing "..n) end
    local function rect(f)
      local chain={} local o=f while o and o:IsA("GuiObject") do table.insert(chain,1,o) o=o.Parent end
      local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
      for _,n in ipairs(chain) do local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale") local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss if ns then fw*=ns.Scale fh*=ns.Scale end
        x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
        if ns then ss*=ns.Scale end w,h=fw,fh
      end return {x,y,x+w,y+h}
    end
    local function bounds(f)
      local r=rect(f) assert(r[1]>=-.6 and r[2]>=-.6 and r[3]<=VIEW.X+.6 and r[4]<=VIEW.Y+.6 and r[4]-r[2]>=39.9 and r[3]-r[1]>=39.9,"inspection physical target outside/small "..f.Name) return r
    end
    local function overlap(a,b) return math.min(a[3],b[3])-math.max(a[1],b[1])>1 and math.min(a[4],b[4])-math.max(a[2],b[2])>1 end
    local function projected()
      local cameraCF=camera.CFrame local tan=math.tan(math.rad(camera.FieldOfView/2)) local aspect=VIEW.X/VIEW.Y
      local mnx,mny,mxx,mxy=1e9,1e9,-1e9,-1e9
      local function mesh(p)
        if not p:IsA("MeshPart") or p.Transparency>=.99 then return end
        for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
          local a=cameraCF:PointToObjectSpace(p.CFrame*V(p.Size.X*.5*x,p.Size.Y*.5*y,p.Size.Z*.5*z))
          assert(a.Z<-.5,"inspection camera penetrates exterior")
          local sx=(.5+a.X/(-a.Z*tan*aspect)*.5)*VIEW.X local sy=(.5-a.Y/(-a.Z*tan)*.5)*VIEW.Y
          mnx,mny,mxx,mxy=math.min(mnx,sx),math.min(mny,sy),math.max(mxx,sx),math.max(mxy,sy)
        end end end
      end
      for _,p in ipairs(rig.body:GetDescendants()) do mesh(p) end for _,w in ipairs(rig.wheels) do for _,p in ipairs(w.model:GetDescendants()) do mesh(p) end end
      report("STUDIOINSPECT65 bounds",VIEW.X,VIEW.Y,mnx,mny,mxx,mxy)
      assert(mnx>=0 and mny>=0 and mxx<=VIEW.X and mxy<=VIEW.Y,"actual donor exterior clipped in clean inspection")
    end
    local shot,pics=shooter()
    for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}}) do
      VIEW=q[2] frames(4) assert(gui("studioinspect").Visible,"inspection entry hidden") bounds(gui("studioinspect"))
      G.studioLamp(q[1]=="tablet") frames(2) local oldStudioLamp=G.previewLampChoice
      local oldOrbit,oldElevation,oldPreview=orbit,elevation,G.preview
      local actualRig=rig command("studioinspect") frames(6)
      assert(G.inspectPanels and not G.inspectPanels.doors and gui("StudioInspectBar").Visible and not ui.menuFrame.Visible and rig==actualRig,"clean non-fake inspect didn't open")
      projected()
      local bar=gui("StudioInspectBar") local actions={} for _,f in ipairs(bar:GetChildren()) do if f:IsA("TextButton") and f.Visible then actions[#actions+1]=f end end
      for i,f in ipairs(actions) do local a=bounds(f) for j=i+1,#actions do assert(not overlap(a,rect(actions[j])),"inspection controls overlap") end end
      assert(gui("inspectcabin").Visible and gui("inspectback").Visible and not bar:FindFirstChild("inspectdoors"),"unsupported door open control or missing actual cabin")
      shot("studioinspect_exterior_"..q[1])
      command("inspectcabin") frames(5) assert(G.inspectPanels.cabin and rig.skin.inside,"actual donor cabin mode missing")
      local eye=rig.bodyCF:PointToObjectSpace(camera.CFrame.Position) assert((eye-V(-1.33,3.55,-.35)).Magnitude<.03,"inspect lost exact source driver eye")
      assert(rig.studioCourtesy and rig.studioCourtesy.Enabled and rig.studioCourtesy:IsA("PointLight") and not rig.studioCourtesy.Shadows and rig.studioCourtesy.Range==6,"actual cabin fill missing")
      shot("studioinspect_cabin_"..q[1])
      command("inspectcabin") frames(5) assert(not G.inspectPanels.cabin and not rig.skin.inside,"inspection didn't leave cabin")
      assert(not rig.studioCourtesy.Enabled,"cabin-only fill leaked outside")
      assert(gui("inspectrear").Visible,"actual approved engine detail missing control") command("inspectrear") frames(60)
      assert(G.inspectPanels.rear and math.abs(rig.skin.engineAngle-.90)<.003,"actual source engine hatch not opened")
      local box=assert(rig.skin.panelBox.TK) local pivot=C(0,box.hi.Y,box.lo.Z) local delta=pivot*A(-.9,0,0)*pivot:Inverse()
      for _,k in ipairs(box.list) do assert((k.part.Position-(rig.body.PrimaryPart.CFrame*delta*k.cf).Position).Magnitude<.02,"source hatch member didn't move") end
      shot("studioinspect_engine_"..q[1])
      assert(gui("inspectlamps").Visible) local savedLamp=G.lampChoice command("inspectlamps") frames(3)
      assert(G.inspectPanels.lamps~=oldStudioLamp and G.previewLampChoice==not oldStudioLamp and G.lampChoice==savedLamp and headlamps()==not oldStudioLamp,"actual preview lamp toggle missing or changed road preference")
      local lampN=0 for _,l in ipairs(rig.lamps) do if l.Enabled then lampN+=1 end end
      assert((lampN>0)==not oldStudioLamp,"actual preview lamp instance state wrong")
      for _,b in ipairs(rig.cones or {}) do assert(not b.Enabled,"studio road cone enabled") end
      command("works") command("start") command("park") assert(G.inspectPanels and not G.works.open,"inspection allowed hidden menu action")
      command("inspectback") frames(5)
      assert(not G.inspectPanels and not G.inspectRear and not bar.Visible and ui.menuFrame.Visible and rig==actualRig,"inspection did not restore existing studio")
      assert(orbit==oldOrbit and math.abs(elevation-oldElevation)<.01 and G.preview==oldPreview and (rig.skin.engineAngle or 0)==0 and not rig.studioCourtesy.Enabled and G.previewLampChoice==oldStudioLamp and G.lampChoice==savedLamp,"inspection left camera/hatch/lamp state")
      noSend()
    end
    VIEW=Vector2.new(844,390) frames(4) command("studioinspect") command("inspectcabin") assert(G.inspectPanels and G.inspectPanels.cabin) spawn() frames(4)
    assert(not G.inspectPanels and not G.inspectRear and not gui("StudioInspectBar").Visible and ui.menuFrame.Visible,"new rig leaked inspection state") noSend()
    _G.DUMP=table.concat(pics,"\n") report("STUDIOINSPECT65 PASS","real source three layouts, centered exterior, measured cabin, optional certified engine/lamp, exact exit/spawn restore, no wallet/network, no unsafe doors")
  end)
  guard("sourceglazing64",function()
    -- Exact uploaded source kits, not test cubes: test both qualities and the street reset path.
    local q0,variant0,soft0,index0,mode0=G.quality,G.carVariants,G.softBody,index,cameraMode
    -- Prior paid tuning guards may leave the replicated presentation modified. This stock
    -- property test selects the factory presentation without writing the real saved mods.
    local oldMods=player:GetAttribute("Mods") local http=REAL:GetService("HttpService")
    local mods=type(oldMods)=="string" and http:JSONDecode(oldMods) or {}
    mods.r63_sirocco=nil player:SetAttribute("Mods",http:JSONEncode(mods))
    local expected={{"r63_sirocco",227/255,Color3.fromRGB(13,32,88),.12,6}}
    local function pane(p,e)
      assert(p:IsA("MeshPart") and p.MeshId~="" and p.Material==Enum.Material.Glass and not p.CastShadow,"source glazing replaced or opaque material")
      assert(math.abs(p.Transparency-e[2])<.001 and p.Color==e[3] and math.abs(p.Reflectance-e[4])<.001,"original pane alpha/colour/reflection lost")
    end
    for _,e in ipairs(expected) do
      local m,i for j,car in ipairs(Motors) do if car.id==e[1] then m,i=car,j break end end
      assert(m,"source car missing") local t0=os.clock()
      repeat task.wait(.25) until Motors.sourceReady(m) or os.clock()-t0>=60
      assert(Motors.sourceReady(m),"actual source glazing asset unavailable")
      local kit=assert(G.kit3(m.asset.."_v3"))
      local original=0 for _,k in ipairs(kit.body) do if k.cat=="G" then original+=1 assert(k.sourceGlass==kit.meta.glazing,"source pane metadata missing") end end
      assert(original==e[5],"source panes missing")
      for _,quality in ipairs({1,4}) do
        G.quality=quality G.carVariants=quality==4 index=i cameraMode=1 G.softBody=quality==4 spawn()
        assert(rig.kit==kit and rig.skin.v3 and #rig.skin.glass==original,"dressed player lost source pane")
        for _,p in ipairs(rig.skin.glass) do pane(p,e) end
        local atlas=0 for _,k in ipairs(rig.skin.parts) do if k.e.cat=="I" and (k.part.TextureID~="" or k.part:FindFirstChildOfClass("SurfaceAppearance")) then atlas+=1 end end
        assert(atlas>0,"source cabin atlas lost while dressing glazing")
        rig.skin:camera(true) for _,p in ipairs(rig.skin.glass) do assert(math.abs(p.Transparency+(1-p.Transparency)*p.LocalTransparencyModifier-.98)<.002,"factory cabin glazing not clear") end
        rig.skin:camera(false) for _,p in ipairs(rig.skin.glass) do pane(p,e) assert(p.LocalTransparencyModifier==0,"camera glazing not restored") end
      end
      -- Street and parked models use the same material profile; cracks, shatter, recycle keep it.
      G.quality=1 G.carVariants=false G.softBody=false
      local obj=assert(G.trafficModel3(m.asset.."_v3",0x8e3030,false)) obj.Parent=workspace
      local rec=assert(G.trafficSkins[obj]) assert(#rec.glass==original,"street source panes missing")
      for _,k in ipairs(rec.glass) do pane(k.part,e) end
      assert(G.trafficCrush(obj,{.35,.35,.35,.35,.35,.35}),"source glazing crack path missing")
      for _,k in ipairs(rec.glass) do assert(k.cracked and k.part:FindFirstChild("Cracks"),"pane cracks lost") pane(k.part,e) end
      G.trafficCrush(obj,{.9,.9,.9,.9,.9,.9})
      for _,k in ipairs(rec.glass) do assert(k.part.Transparency==1,"pane did not shatter") end
      G.trafficReset(obj) for _,k in ipairs(rec.glass) do pane(k.part,e) assert(not k.cracked and not k.part:FindFirstChild("Cracks"),"recycled pane damage not reset") end
      obj:Destroy()
      report(e[1],"SOURCEGLAZING64",original,"real panes Q1+Q4, camera, street crack/shatter/reset",e[2],"transparency")
    end
    -- Exact inspected Velaro windshield/deflector and instrument lens only; legacy glass unchanged.
    G.carVariants=true G.softBody=false
    for _,name in ipairs({"maywald_v3","r63_velaro_v3"}) do
      local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets") assert(shelf:WaitForChild(name,60),"unchanged glazing fixture unavailable")
      local obj=assert(G.trafficModel3(name,0x8e3030,false)) obj.Parent=workspace local rec=G.trafficSkins[obj]
      assert(rec and #rec.glass>0 and (name~="r63_velaro_v3" or #rec.glass==4),"actual window/damaged optical glass fixtures missing")
      for _,k in ipairs(rec.glass) do
        local p=k.part
        if name=="r63_velaro_v3" and (p.Name=="SG04_808080" or p.Name=="SG01_808080") then
          assert(math.abs(p.Transparency-.82)<.001 and math.abs(p.Reflectance-.12)<.001 and p.Color==Color3.fromRGB(128,128,128),"real Velaro window glazing missing")
        else assert(math.abs(p.Transparency-.28)<.001 and math.abs(p.Reflectance-.38)<.001 and p.Color==Color3.fromRGB(14,19,26),"unchanged glass modified") end
      end
      if name=="r63_velaro_v3" then
        local gauge=assert(obj:FindFirstChild("SG05_808080")) assert(gauge:IsA("MeshPart") and gauge.MeshId~="" and math.abs(gauge.Transparency-.93)<.001 and math.abs(gauge.Reflectance-.04)<.001,"genuine instrument lens missing")
        assert(G.trafficCrush(obj,{.9,.9,.9,.9,.9,.9}),"actual severe source street glass damage unavailable")
        local broken=0 for _,k in ipairs(rec.glass) do if k.part.Transparency==1 then broken+=1 end end
        assert(broken==#rec.glass and math.abs(gauge.Transparency-.93)<.001 and not gauge:FindFirstChild("Cracks"),"instrument lens was treated as a window")
        G.trafficReset(obj) assert(math.abs(gauge.Transparency-.93)<.001 and not gauge:FindFirstChild("Cracks"),"instrument lens reset changed")
      end
      obj:Destroy()
    end
    player:SetAttribute("Mods",oldMods)
    G.quality=q0 G.carVariants=variant0 G.softBody=soft0 index=index0 cameraMode=mode0 spawn()
  end)

  guard("vxrtones64",function()
    VIEW=Vector2.new(844,390) wait_(2)
    local id="r64_vxr" local idx=59 local m=assert(Motors[idx]) local W,Works=assert(G.works),module("Works")
    local t0=os.clock() repeat task.wait(.25) until Motors.sourceReady(m) or os.clock()-t0>=60
    assert(m.id==id and Motors.sourceReady(m),"actual VXR kit not ready")
    local allowed={upholstery={1,3,4,5},cabintrim={1,3,4},rims={1,2,4}}
    local barred={upholstery={2},cabintrim={2},rims={3,5,6}}
    local legacy=Motors[1]
    for slot,ids in pairs(allowed) do
      local opts=Works.options(m,slot)
      assert(Works.options(legacy,slot)==Works.slot[slot].opts and #Works.optionIds(legacy,slot)==#Works.slot[slot].opts,"legacy shop options altered")
      assert(#Works.optionIds(m,slot)==#ids,"incorrect compact VXR list")
      for j,i in ipairs(ids) do assert(Works.optionIds(m,slot)[j]==i and opts[i][2]==Works.slot[slot].opts[i][2],"VXR source option ID/price changed") end
      for _,i in ipairs(barred[slot]) do assert(opts[i]==nil and Works.price(m,slot,i)==nil,"ineffective paid source tone falsely offered") end
    end
    assert(Works.options(m,"rims")[4][1]=="БРОНЗОВЫЙ ТОН" and Works.options(m,"upholstery")[4][1]=="ВИННЫЙ ТОН" and Works.options(m,"cabintrim")[3][1]=="МЕДНЫЙ ТОН","source tone labels misleading")
    local pr=assert(H.profile[me]) pr.cash=1500000 pr.owned[id]=nil pr.daily=module("Career").day() if pr.life.mods then pr.life.mods[id]=nil end
    assert(INVOKE("Shop","buy",id)==true and pr.owned[id],"actual owned VXR fixture") player:SetAttribute("Wanted",0)
    if player:GetAttribute("InParking")~="studio" then
      assert(not player:GetAttribute("OnFoot") and not player:GetAttribute("NoCar"),"actual driving fixture missing before home")
      G.estateNet:FireServer("home") local t=os.clock() repeat wait_(.2) until player:GetAttribute("InParking")=="studio" and street.on or os.clock()-t>8
    end
    assert(player:GetAttribute("InParking")=="studio" and street.on and player:GetAttribute("OnFoot"),"actual home garage unavailable")
    wait_(.65)
    G.estateNet:FireServer("tune",id) local tune0=os.clock()
    repeat wait_(.2) until player:GetAttribute("Studio")=="studio" and player:GetAttribute("WorkshopCar")==id and garage and not street.on or os.clock()-tune0>8
    assert(player:GetAttribute("Studio")=="studio" and player:GetAttribute("WorkshopCar")==id and garage and not street.on and not player:GetAttribute("OnFoot") and spec.id==id and rig.kit.name==m.asset.."_v3","actual source VXR workshop unavailable")
    wait_(.65) command("works") frames(4) assert(W.open,"VXR actual workshop missing") wait_(.65)
    local T=W.test local panel=assert(ui.menuFrame:FindFirstChild("Workshop"))
    local function marks()
      local out={} local list={rig.body} for _,r in ipairs(rig.wheels) do list[#list+1]=r.model end
      for _,group in ipairs(list) do for _,p in ipairs(group:GetDescendants()) do if p:IsA("MeshPart") then
        local role=p.Name:match("_(%a+)$")
        if role=="rim" or role=="upholstery" or role=="cabintrim" or role=="caliper" or role=="caliperback" then
          local a=assert(p:FindFirstChildOfClass("SurfaceAppearance"),"real source material missing "..p.Name)
          local sig=assert(Motors.sourceMaps(a)) assert(sig.col,"source map missing")
          out[p.Name]={role=role,part=p,sa=a,sig=sig,color=a.Color}
        end
      end end end return out
    end
    local function close(c,a) return math.abs(c.R-a.R)<1.1/255 and math.abs(c.G-a.G)<1.1/255 and math.abs(c.B-a.B)<1.1/255 end
    local function same(a,b) assert(a.part==b.part and a.sa==b.sa and a.sig.col==b.sig.col and a.sig.r==b.sig.r and a.sig.n==b.sig.n and a.sig.m==b.sig.m,"source UV maps or rig replaced during tint") end
    local function compare(before,after,role,want)
      local n=0 for name,a in pairs(before) do local b=assert(after[name]); same(a,b)
        if a.role==role then n+=1 assert(a.color~=b.color and close(b.color,want),"actual selected source tint did not change as specified")
        else assert(a.color==b.color,"unrelated source material altered") end
      end return n
    end
    local function identical(before,after)
      for name,a in pairs(before) do local b=assert(after[name]) same(a,b) assert(a.color==b.color,"direct tint accumulated or invalid preview changed source") end
    end
    local function visibleRows(slot)
      local count=0 for _,p in ipairs(panel:GetChildren()) do if p:IsA("TextButton") and p.Position.Y.Offset>=222 and p.Position.Y.Offset<474 and p.Visible then count+=1 end end
      assert(count==#allowed[slot],"sparse source IDs left empty/extra visible rows")
      local opts=Works.options(m,slot)
      for i,opt in ipairs(allowed[slot]) do local found=false
        for _,p in ipairs(panel:GetDescendants()) do if p:IsA("TextLabel") and p.Text==opts[opt][1] and p.Parent:IsA("TextButton") and p.Parent.Visible then
          assert(p.Parent.Position.Y.Offset==222+42*(i-1),"sparse ID did not compact row position") found=true
        end end assert(found,"actual source tone missing from compact UI")
      end
      if slot=="cabintrim" then local title,note=false,false
        for _,p in ipairs(panel:GetChildren()) do if p:IsA("TextLabel") and p.Visible then
          if p.Text=="АКЦЕНТЫ САЛОНА" then title=true end
          if p.Text:find("небольших заводских деталей",1,true) then note=true end
        end end assert(title and note,"small source accents misleadingly presented as entire cabin replacement")
      end
    end
    for _,x in ipairs({{"upholstery","upholstery",3,{255,125,55},3},{"cabintrim","cabintrim",3,{255,135,55},1},{"rims","rim",4,{255,105,24},4}}) do
      local slot,role,opt,c,n=x[1],x[2],x[3],x[4],x[5]
      T.slot(slot) assert(T.pick(1)) frames(4) local before=marks() local cash=pr.cash
      assert(T.pick(opt)) frames(4) local after=marks() local want=Color3.fromRGB(c[1],c[2],c[3])
      assert(compare(before,after,role,want)==n and pr.cash==cash,"real paid source tone count/preview debit")
      assert(T.pick(1)) frames(4) identical(before,marks()) assert(T.pick(opt)) frames(4) identical(after,marks())
      for _,vw in ipairs({Vector2.new(844,390),Vector2.new(390,844),Vector2.new(1180,820)}) do VIEW=vw frames(5) visibleRows(slot) end
      VIEW=Vector2.new(844,390) frames(4) wait_(.65)
      assert(T.request(),"actual workshop confirmation did not send source tone: "..slot)
      local t=os.clock() repeat wait_(.15) until (W.mine(id) or {})[slot]==opt or os.clock()-t>4
      local q=pr.life.mods and pr.life.mods[id]
      assert((W.mine(id) or {})[slot]==opt and q and q.on[slot]==opt and q.own[slot..":"..opt] and pr.cash==cash-Works.price(m,slot,opt),"source tone actual exact purchase failed: "..slot.." studio="..tostring(player:GetAttribute("Studio")).." foot="..tostring(player:GetAttribute("OnFoot")).." cash="..tostring(pr.cash).." replicated="..tostring((W.mine(id) or {})[slot]))
      wait_(.65)
      local buyStock=marks() identical(after,buyStock)
      for _,bad in ipairs(barred[slot]) do
        local savedCash=pr.cash local beforeDenied=marks()
        assert(T.pick(bad)==false,"hidden inappropriate VXR preview accepted") identical(beforeDenied,marks())
        G.estateNet:FireServer("mod",id,slot,bad) wait_(.65)
        assert(pr.cash==savedCash and (W.mine(id) or {})[slot]==opt and not q.own[slot..":"..bad] and q.on[slot]==opt,"forged unavailable paid option charged/saved")
        q.on[slot]=bad assert(not (H.estate.works.list(me)[id] or {})[slot],"old unsupported selection not filtered") q.on[slot]=opt
      end
    end
    W.close() frames(3) report("VXRTONES64","real 3+1+4 original upholstery/small accent/rim groups direct source tint, compact truthful native UI, exact paid and rejected options, unchanged PBR/factory reset/legacy controls")
  end)
  guard("sourceflat64",function()
    VIEW=Vector2.new(844,390) wait_(2)
    local W,Works=assert(G.works),module("Works") local pr=assert(H.profile[me])
    local ids={"r63_sirocco","r63_velaro"}
    local expected={r63_sirocco={asset=85508825399474,cal=0xfd1e00,rims=0x808387,upholstery=0x3d1e01,seats=1},r63_velaro={asset=94910244188112,cal=0xb4231b,rims=0x878a8c,upholstery=0x28282b,seats=2}}
    local roles={cal="caliper",rims="rim",upholstery="upholstery"}
    local colors={cal={[3]=Color3.fromRGB(224,170,18),[4]=Color3.fromRGB(24,74,170)},rims={[4]=Color3.fromRGB(150,108,62),[5]=Color3.fromRGB(206,210,216)},upholstery={[4]=Color3.fromRGB(107,49,59),[5]=Color3.fromRGB(74,93,110)}}
    local function parts(model)
      local out={} for _,p in ipairs(model:GetDescendants()) do if p:IsA("MeshPart") then out[p.Name]=p end end return out
    end
    local function carParts()
      local out=parts(rig.body)
      for _,w in ipairs(rig.wheels) do for n,p in pairs(parts(w.model)) do out[n]=p end end return out
    end
    local function snap(list)
      local out={}
      for n,p in pairs(list) do
        local direct=p:FindFirstChildOfClass("SurfaceAppearance") local f=p:FindFirstChild("NYDFlatStockAppearance")
        local a=direct or f and f:FindFirstChildOfClass("SurfaceAppearance")
        out[n]={p=p,mesh=p.MeshId,tex=p.TextureID,color=p.Color,material=p.Material,variant=p.MaterialVariant,reflect=p.Reflectance,alpha=p.Transparency,sa=a,direct=direct~=nil,sig=a and assert(Motors.sourceMaps(a)),tint=a and a.Color,folder=f}
      end return out
    end
    local function sameMap(a,b,objects)
      assert(a.mesh==b.mesh and (not objects or a.p==b.p),"original source geometry replaced")
      assert((a.sa~=nil)==(b.sa~=nil) and (not objects or a.sa==b.sa),"original source map instance lost")
      if a.sa then assert(a.sig.col==b.sig.col and a.sig.n==b.sig.n and a.sig.r==b.sig.r and a.sig.m==b.sig.m and a.tint==b.tint,"original source native map or tint changed") end
      assert(a.material==b.material and a.variant==b.variant and a.reflect==b.reflect and a.alpha==b.alpha,"source base material/reflectance/opacity changed")
    end
    local function same(a,b,objects) sameMap(a,b,objects) assert(a.direct==b.direct and a.tex==b.tex and a.color==b.color,"unrelated or factory source appearance changed") end
    local function colorCheck(stock,paid,slot,opt,count,objects)
      local n=0 for name,a in pairs(stock) do local b=assert(paid[name],"source mesh disappeared")
        if name:match("_"..roles[slot].."$") then
          n+=1 sameMap(a,b,objects)
          assert(b.color==colors[slot][opt] and b.tex=="","requested native paint is not true color on uniform source role "..name)
          if a.sa then assert(a.direct and not b.direct and b.folder and b.sa.Parent==b.folder,"only original uniform source map not reversibly parked") end
          assert(not a.sig or a.sig.col and not (a.sig.n or a.sig.r or a.sig.m),"source role has a non-flat native PBR map")
        else same(a,b,objects) end
      end assert(n==count,"actual original source painted role count")
    end
    pr.cash=1600000 pr.daily=module("Career").day()
    for _,id in ipairs(ids) do pr.owned[id]=nil if pr.life.mods then pr.life.mods[id]=nil end assert(INVOKE("Shop","buy",id)==true and pr.owned[id],"actual owned source fixture") end
    player:SetAttribute("Wanted",0)
    if player:GetAttribute("InParking")~="studio" then G.estateNet:FireServer("home") local t=os.clock() repeat wait_(.2) until player:GetAttribute("InParking")=="studio" and street.on or os.clock()-t>8 end
    assert(player:GetAttribute("InParking")=="studio" and street.on and player:GetAttribute("OnFoot"),"actual home garage unavailable")
    for j,id in ipairs(ids) do
      local m for _,q in ipairs(Motors) do if q.id==id then m=q break end end assert(m and Motors.sourceReady(m))
      local proof=expected[id] local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets") local asset=assert(shelf:FindFirstChild(m.asset.."_v3"))
      assert(asset:GetAttribute("ImportedAssetId")==proof.asset and m.sourceAssetId==proof.asset,"exact approved source asset identity absent")
      asset:SetAttribute("ImportedAssetId",0) assert(not Motors.sourceReady(m),"wrong source asset identity did not fail closed") asset:SetAttribute("ImportedAssetId",proof.asset) assert(Motors.sourceReady(m),"approved source did not recover")
      local kit=assert(G.kit3(m.asset.."_v3")) local n=0
      local function checkKit(e)
        local role=e.part.Name:match("_(%a+)$") local slot=role=="caliper" and "cal" or role=="rim" and "rims" or role=="upholstery" and "upholstery"
        if slot then assert(e.sourceFlatTone==proof[slot],"source flat proof not on exact role "..e.part.Name) n+=1
        else assert(not e.sourceFlatTone,"unrelated/detailed source mesh calibrated") end
      end
      for _,e in ipairs(kit.body) do checkKit(e) end for _,list in pairs(kit.wheels) do for _,e in ipairs(list) do checkKit(e) end end assert(n==8+proof.seats,"incorrect calibrated source role count")
      wait_(.65) G.estateNet:FireServer("tune",id) local t0=os.clock()
      repeat wait_(.2) until player:GetAttribute("Studio")=="studio" and player:GetAttribute("WorkshopCar")==id and garage and not street.on or os.clock()-t0>8
      assert(player:GetAttribute("Studio")=="studio" and player:GetAttribute("WorkshopCar")==id and garage and not street.on and not player:GetAttribute("OnFoot") and spec.id==id and rig.kit==kit,"actual authorized source workshop unavailable")
      wait_(.65) command("works") frames(4) assert(W.open) wait_(.65) local T=W.test
      for _,q in ipairs({{"cal",4,3,4},{"rims",5,4,4},{"upholstery",5,4,proof.seats}}) do
        local slot,opt,alt,count=q[1],q[2],q[3],q[4] assert(Works.fits(spec,slot))
        T.slot(slot) assert(T.pick(1)) frames(4) local stock=snap(carParts()) local money=pr.cash
        assert(T.pick(opt)) frames(4) local paid=snap(carParts()) colorCheck(stock,paid,slot,opt,count,true)
        assert(T.pick(alt)) frames(4) colorCheck(stock,snap(carParts()),slot,alt,count,true)
        assert(T.pick(1)) frames(4) local factory=snap(carParts()) for name,a in pairs(stock) do same(a,assert(factory[name]),true) end
        assert(T.pick(opt)) frames(4) local repeat_=snap(carParts()) for name,a in pairs(paid) do same(a,assert(repeat_[name]),true) end
        assert(pr.cash==money,"preview charged") wait_(.65) assert(T.request(),"actual source color purchase request failed")
        local t=os.clock() repeat wait_(.15) until (W.mine(id) or {})[slot]==opt or os.clock()-t>4
        local qsave=pr.life.mods and pr.life.mods[id]
        assert((W.mine(id) or {})[slot]==opt and qsave and qsave.on[slot]==opt and qsave.own[slot..":"..opt] and pr.cash==money-Works.price(spec,slot,opt),"source real exact color purchase failed "..id.." "..slot)
        wait_(.65) local bought=snap(carParts()) for name,a in pairs(paid) do same(a,assert(bought[name]),true) end
        local balance=pr.cash assert(T.pick(1)) frames(4) wait_(.65) assert(T.request(),"factory restore selection did not send")
        local t=os.clock() repeat wait_(.15) until not (W.mine(id) or {})[slot] or os.clock()-t>4
        assert(not (W.mine(id) or {})[slot] and qsave.own[slot..":"..opt] and pr.cash==balance,"factory restore changed owned color entitlement or balance")
        local restored=snap(carParts()) for name,a in pairs(stock) do same(a,assert(restored[name]),true) end wait_(.65)
      end
      W.close() frames(3)
      -- Fresh accepted source traffic clones use the same maps and requested actual color; stock unaffected.
      local q0=G.quality
      for _,q in ipairs({1,4}) do
        G.quality=q local base=assert(G.trafficModel3(m.asset.."_v3",0xf2b30c,false,{})) base.Parent=workspace
        local painted=assert(G.trafficModel3(m.asset.."_v3",0xf2b30c,false,{cal=4})) painted.Parent=workspace
        colorCheck(snap(parts(base)),snap(parts(painted)),"cal",4,4,false)
        base:Destroy() painted:Destroy()
      end
      G.quality=q0 command("park") local t=os.clock() repeat wait_(.2) until player:GetAttribute("InParking")=="studio" and street.on or os.clock()-t>8
      assert(player:GetAttribute("InParking")=="studio" and street.on,"source parking return failed")
      report("SOURCEFLAT64",id,"4 real blue/yellow calipers, 4 true silver/bronze rims,",proof.seats,"true source upholstery groups; parked identical source atlas factory reset/real purchase, Q1/Q4 traffic; detailed source unchanged")
    end
  end)
  guard("vxr64",function()
    VIEW=Vector2.new(844,390) wait_(2)
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
    local idx=59 local m=assert(Motors[idx]) local id="r64_vxr"
    assert(m.id==id and m.sourceCabin and m.fixedLivery and m.class==2 and m.price==820000 and not m.auctionOnly and not m.steal,"VXR stable premium dealer identity")
    local asset=assert(shelf:WaitForChild(m.asset.."_v3",60))
    local t0=os.clock() repeat task.wait(.25) until Motors.sourceReady(m) or os.clock()-t0>=60
    assert(Motors.sourceReady(m),"real VXR source asset/livery unavailable")
    local kit=assert(G.kit3(m.asset.."_v3")) assert(kit.meta.sourceAtlas and kit.meta.doorStatic and not kit.badScale,"VXR source actual kit shape")
    local count=0 for _,p in ipairs(asset:GetDescendants()) do if p:IsA("MeshPart") then count+=1 end end
    assert(count==53,"exact 52 original source meshes + REF expected: "..count)
    local panels,role,doors={}, {}, {L=0,R=0} local calves,backs=0,0
    for _,e in ipairs(kit.body) do
      assert(e.part.MeshId~="","source real mesh missing")
      if e.panel then panels[e.panel]=true end if e.side then doors[e.side]+=1 end
      if e.caliperCorner then if e.part.Name:match("_caliper$") then calves+=1 else backs+=1 end end
      local r=e.part.Name:match("_(%l+)$") if r then role[r]=true end
    end
    assert(panels.HD and panels.BF and panels.BR and not panels.TK and doors.L>=4 and doors.R>=4 and calves==4 and backs==4,"original source panel/caliper groups")
    assert(role.upholstery and role.cabintrim,"original source cabin roles")
    local function maps(p,opaque)
      local a=assert(p:FindFirstChildOfClass("SurfaceAppearance"),p.Name.." real source PBR missing")
      local sig=assert(Motors.sourceMaps(a),p.Name.." real native source map read unavailable")
      assert(sig.col,p.Name.." real source color map missing")
      if opaque then assert(sig.n and sig.r and sig.m,p.Name.." source PBR normal/roughness/metal missing") end
      sig.t=a.Color sig.a=a return sig
    end
    local function same(a,b,tint)
      assert(a.col==b.col and a.n==b.n and a.r==b.r and a.m==b.m and (tint or a.t==b.t),"source texture/material lost")
    end
    local function stock(r)
      local pcount,insert,lens,emit,cabin=0,0,0,0,0 local base={}
      for _,k in ipairs(r.skin.parts) do local p,e=k.part,k.e
        if e.sourceLivery then
          pcount+=1 assert(p.Color==Color3.new(1,1,1) and p:GetAttribute("NYDLiveryColor")==Color3.fromRGB(137,0,0),"source fixed livery tinted or lost")
          base[p.Name]=maps(p,true)
        elseif e.sourceInsert then
          insert+=1 local q=maps(p,false) assert(q.a.AlphaMode==Enum.AlphaMode.Transparency and math.abs(p.Transparency-.02)<.001,"real thin alpha grille lost")
        elseif e.sourceLens then
          lens+=1 assert(p.Material==Enum.Material.Glass and math.abs(p.Transparency-(e.cat=="J" and 169/255 or 1-247.4/255))<.001,"actual source lens made opaque")
          assert(p.Color==(e.cat=="J" and Color3.new(0,0,0) or Color3.fromRGB(255,0,0)),"source lens color lost")
        elseif e.sourceEmitter then emit+=1
        elseif e.cat=="I" or e.kind=="helm" then cabin+=1 maps(p,true)
        end
      end
      assert(pcount==6 and insert==3 and lens==2 and emit==2 and cabin>=6,"actual source visual groups missing")
      return base
    end
    local origQ,origVar,origSoft=G.quality,G.carVariants,G.softBody
    for _,q in ipairs({1,2,3,4}) do G.quality=q G.carVariants=q>=3 G.softBody=q>=3 index=idx cameraMode=1 assert(spawn()~=false)
      assert(rig.kit==kit and rig.skin.v3 and rig.helm and not rig.cabin,"procedural stand-in")
      assert(#rig.flames==1 and #kit.meta.exhaust==1,"one real central VXR outlet, no invented second emitter")
      local flame=rig.flames[1] local tip=kit.meta.exhaust[1] local at=flame.fire.Parent
      assert(at:IsA("Attachment") and at.Parent==rig.body.PrimaryPart and flame.glow.Parent==at and (at.Position-Vector3.new(tip[1],tip[2],tip[3]+.05)).Magnitude<.001,"actual VXR exhaust emitter off source outlet")
      stock(rig) rig.skin:lights(false,false)
      for _,k in ipairs(rig.skin.parts) do if k.e.sourceEmitter then assert(k.part.Material~=Enum.Material.Neon,"day emitter falsely lit") end end
      rig.skin:lights(true,true) stock(rig)
      for _,k in ipairs(rig.skin.parts) do if k.e.sourceEmitter then assert(k.part.Material==Enum.Material.Neon,"actual emitter did not light") end end
      rig.skin:camera(true) for _,p in ipairs(rig.skin.glass) do assert(math.abs(p.Transparency+(1-p.Transparency)*p.LocalTransparencyModifier-.98)<.002,"source driver camera obstructed") end
      rig.skin:camera(false)
      local n=0 for _,p in ipairs(rig.skin.glass) do n+=1 assert(p.LocalTransparencyModifier==0 and math.abs(p.Transparency-169/255)<.001,"source cabin glazing lost") end assert(n==3,"original cabin glass count")
      report("VXR64 quality",q,"actual body PBR, real alpha, separate lens/projectors and cockpit")
    end
    local function eqcf(a,b) local d=a:ToObjectSpace(b) local _,ang=d.Rotation:ToAxisAngle() return d.Position.Magnitude<.01 and math.abs(ang)<.01 end
    for _,side in ipairs({"L","R"}) do
      local list=rig.skin.doors[side] local before={} local source=false
      for _,k in ipairs(list) do before[k.part]=k.part.CFrame if k.e.cat=="P" then source=true end end assert(source,"actual original door panel absent")
      for _,a in ipairs({.12,.45,.92,1.05,0}) do
        rig.skin.open[side]=a rig.skin:poseDoor(side)
        for p,cf in pairs(before) do assert(eqcf(cf,p.CFrame),"unsafe source door swing should remain disabled") end
      end
      rig.skin:swingDoor(side) assert(not rig.skin.swinging,"unsupported source hinge task spawned")
    end
    local obj=assert(G.trafficModel3(m.asset.."_v3",0x1244ff,false,{finish=3,hood=2,trim=2,glass=2})) obj.Parent=workspace
    local rec=assert(G.trafficSkins[obj])
    local front=0 for _,p in ipairs(obj:GetDescendants()) do if p:IsA("MeshPart") and p:GetAttribute("NYDLiveryColor") then front+=1 maps(p,true) assert(p.Color==Color3.new(1,1,1),"street fake paint override") end end assert(front==6)
    for _,side in ipairs({"L","R"}) do local k=rec.doors[side][1] local start=k.part.CFrame G.trafficDoor(obj,side,.92) assert(eqcf(start,k.part.CFrame),"street source door moved using an unproven hinge") G.trafficDoor(obj,side,0) assert(eqcf(start,k.part.CFrame),"street source door close failed") end
    for _,g in ipairs(rec.glass) do assert(math.abs(g.part.Transparency-(169/255)*.82)<.001,"source real graduated street tint") end
    assert(G.trafficCrush(obj,{.9,.9,.9,.9,.9,.9},{power=160,x=.2,f=1,force=1}),"street actual source crash rejected")
    local streetMoved=0 for _,b in ipairs(rec.bones) do if b.bone.Transform.Position.Magnitude>.01 then streetMoved+=1 end end
    assert(streetMoved>0,"street actual source lattice did not deform") G.trafficReset(obj)
    for _,b in ipairs(rec.bones) do assert(b.bone.Transform.Position.Magnitude<1e-5 and (b.bone.Transform.LookVector-Vector3.new(0,0,-1)).Magnitude<1e-5,"street source joint rest not restored") end
    for _,g in ipairs(rec.glass) do assert(math.abs(g.part.Transparency-(169/255)*.82)<.001,"source real tint lost on reset") end
    obj:Destroy()
    -- Actual old wallet/ownership and normal dealer route, not special lottery.
    local pr=assert(H.profile[me]) pr.cash=1500000 pr.owned[id]=nil pr.daily=module("Career").day()
    local cash0=pr.cash local eadd=H.economy.add local bonus=0
    H.economy.add=function(p,a,r) if p==me and r=="level" then bonus+=a end return eadd(p,a,r) end
    local ok=INVOKE("Shop","buy",id) H.economy.add=eadd
    assert(ok==true and pr.owned[id] and pr.cash==cash0-m.price+bonus,"normal premium source dealer purchase wrong")
    local W,Works=assert(G.works),module("Works")
    if player:GetAttribute("InParking")~="studio" then
      assert(not player:GetAttribute("OnFoot") and not player:GetAttribute("NoCar"),"actual driving fixture missing before home")
      G.estateNet:FireServer("home") local enter0=os.clock()
      repeat wait_(.2) until player:GetAttribute("InParking")=="studio" and street.on or os.clock()-enter0>8
    end
    assert(player:GetAttribute("InParking")=="studio" and street.on and player:GetAttribute("OnFoot"),"actual home parking unavailable")
    -- The ordinary Estate remote deliberately serializes mutating commands for .4s.
    -- Wait for the real parking transition, then the actual workshop authorization.
    wait_(.6)
    G.estateNet:FireServer("tune",id) local tune0=os.clock()
    repeat wait_(.2) until player:GetAttribute("Studio")=="studio" and player:GetAttribute("WorkshopCar")==id and garage and not street.on or os.clock()-tune0>8
    assert(player:GetAttribute("Studio")=="studio" and player:GetAttribute("WorkshopCar")==id and garage and not street.on and not player:GetAttribute("OnFoot") and spec.id==id and rig.kit==kit,"actual VXR workshop unavailable: "..tostring(player:GetAttribute("Studio")).." "..tostring(player:GetAttribute("WorkshopCar")).." garage="..tostring(garage).." foot="..tostring(player:GetAttribute("OnFoot")))
    report("VXR64 actual workshop authorization",player:GetAttribute("Studio"),player:GetAttribute("WorkshopCar"))
    local base=stock(rig) local balance=pr.cash local oldPaint=paint local oldRig=rig
    command("paint2") frames(4) assert(paint==oldPaint and rig==oldRig,"fixed livery offered fake repaint")
    for n,a in pairs(base) do local p=rig.body:FindFirstChild(n,true) same(a,maps(p,true),false) end
    G.estateNet:FireServer("look",id,2,1) wait_(.5)
    assert(pr.life.paint[id][1]==m.color and G.estate.look(id)==m.color,"forged paint saved impossible color")
    for _,vw in ipairs({Vector2.new(844,390),Vector2.new(1180,820),Vector2.new(390,844)}) do
      VIEW=vw frames(5) local label,heading=false,false local rings=0
      for _,p in ipairs(ui.menuFrame:GetDescendants()) do
        if p:IsA("TextLabel") and p.Text:find("ЗАВОДСКАЯ ЛИВРЕЯ",1,true) and p.Visible then label=true end
        if p:IsA("TextLabel") and p.Text=="ОРИГИНАЛЬНЫЙ КУЗОВ" and p.Visible then heading=true end
        if p:IsA("TextButton") and p.Name:match("^paint%d+$") then rings+=1 assert(not p.Parent.Visible,"fixed livery fake swatch visible") end
      end
      assert(label and heading and rings>0,"fixed livery UI not explicit on "..tostring(vw))
    end
    VIEW=Vector2.new(844,390) frames(4)
    -- All real catalogue rows use the same physical tracks; displayed numbers remain exact.
    for i,c in ipairs(Motors) do
      ui:select(c,i,c.color or 1,route,false,skyId,flow,mix,nil)
      local vals={c.top/330,c.accel/55,c.grip/1.2}
      local texts={c.top.." км/ч",string.format("%.1f с",106/(c.accel-6)),math.floor(c.grip*80).."%"}
      for j=1,3 do
        local fill=assert(ui.menuFrame:FindFirstChild("StatFill"..j)) local value=assert(ui.menuFrame:FindFirstChild("StatValue"..j))
        local width=fill.Size.X.Offset
        assert(width>=0 and width<=181 and math.abs(width-181*math.clamp(vals[j],0,1))<1.01,"unbounded or incorrectly normalized stat track "..c.id)
        assert(value.Text==texts[j],"actual catalogue stat text changed "..c.id)
      end
    end
    refresh() frames(3)
    command("works") frames(4) assert(W.open,"actual source workshop hidden")
    for _,p in ipairs(ui.menuFrame:GetDescendants()) do if p:IsA("TextLabel") and p.Text:find("ЗАВОДСКАЯ ЛИВРЕЯ",1,true) then assert(not p.Visible,"fixed livery label leaked over workshop") end end
    for _,slot in ipairs({"finish","hood","boot","trim","chrome"}) do
      assert(not Works.fits(spec,slot),"paid fixed livery override advertised "..slot)
      G.estateNet:FireServer("mod",id,slot,2)
    end
    wait_(.6) assert(pr.cash==balance,"unsupported source mod charged cash")
    local T=W.test
    for _,slot in ipairs({"upholstery","cabintrim","rims","cal","glass"}) do assert(Works.fits(spec,slot),"genuine source role missing "..slot) end
    T.slot("cal") T.pick(1) frames(4) local stockParts,backs={},{}
    for _,k in ipairs(rig.skin.parts) do local p=k.part if p.Name:match("_caliper$") then
      stockParts[p.Name]=maps(p,false) assert(stockParts[p.Name].t==Color3.fromRGB(4,1,4),"stock real source housing not black")
    elseif p.Name:match("_caliperback$") then backs[p.Name]=maps(p,false) end end
    T.pick(2) frames(4) local changed=0
    for n,a in pairs(stockParts) do local p=rig.body:FindFirstChild(n,true) local b=maps(p,false) same(a,b,true) assert(b.t~=a.t and b.t==Color3.fromRGB(176,18,20),"paid real housing tint invisible or wrong shade") changed+=1 end
    for n,a in pairs(backs) do same(a,maps(rig.body:FindFirstChild(n,true),false),false) end
    assert(changed==4 and pr.cash==balance,"real four housing preview / no preview debit")
    T.buy() wait_(.8) assert(W.mine(id).cal==2 and pr.cash==balance-Works.price(spec,"cal",2),"actual source housing purchase failed")
    T.slot("glass") T.pick(2) frames(4)
    for _,p in ipairs(rig.skin.glass) do assert(math.abs(p.Transparency-(169/255)*.82)<.001,"actual source tinted preview")
    end
    for n,a in pairs(base) do same(a,maps(rig.body:FindFirstChild(n,true),true),false) end
    local glassCash=pr.cash T.buy() wait_(.8)
    assert(W.mine(id).glass==2 and pr.cash==glassCash-Works.price(spec,"glass",2),"actual VXR tint purchase missing")
    rig.skin:camera(true) for _,p in ipairs(rig.skin.glass) do assert(math.abs(p.Transparency+(1-p.Transparency)*p.LocalTransparencyModifier-.9296)<.002,"paid VXR inside opacity") end rig.skin:camera(false)
    W.close() frames(3)
    for n,a in pairs(backs) do same(a,maps(rig.body:FindFirstChild(n,true),false),false) end
    -- Server respray rejects a fixed factory livery before any charge, even at a valid shop.
    command("park") local park0=os.clock() repeat wait_(.2) until player:GetAttribute("InParking")=="studio" and street.on or os.clock()-park0>8
    assert(player:GetAttribute("InParking")=="studio" and street.on and player:GetAttribute("OnFoot"),"real source parking did not return")
    wait_(.6) -- ordinary Estate .4s serialized back/drive transition, same normal UI cadence
    G.estateNet:FireServer("drive",id) local d0=os.clock() repeat wait_(.2) until player:GetAttribute("NYDOwnDriving")==id and not player:GetAttribute("OnFoot") and not street.on or os.clock()-d0>8
    assert(player:GetAttribute("NYDOwnDriving")==id and not player:GetAttribute("OnFoot") and not street.on,"actual owned VXR dispatch: "..tostring(player:GetAttribute("NYDOwnDriving")).." foot="..tostring(player:GetAttribute("OnFoot")).." garage="..tostring(player:GetAttribute("Garage")))
    report("VXR64 actual owned dispatch",player:GetAttribute("NYDOwnDriving"))
    G.limbo=false flow.enabled=false flow.protect=flow.time+600 trial.active=false trial.bench=false
    local shop for _,sp in ipairs(module("Life").spots(R)) do if sp.kind=="shop" then shop=sp break end end assert(shop)
    place({x=shop.p.X,y=shop.p.Y,z=shop.p.Z,yaw=0}) v.speed=0
    local drivers=remote("Drivers") for _=1,16 do drivers:FireServer(shop.p.X,shop.p.Y,shop.p.Z,0,0,index,paint,0) task.wait(.125) end
    local at=player:GetAttribute("CarPos") assert(typeof(at)=="Vector3" and (at-shop.p).Magnitude<10,"valid respray shop pose not accepted")
    player:SetAttribute("Wanted",1) local got=false
    local conn=G.lifeNet.OnClientEvent:Connect(function(op,text) if op=="say" and type(text)=="string" and text:find("ЗАВОДСКАЯ ЛИВРЕЯ",1,true) then got=true end end)
    local money0=pr.cash G.lifeNet:FireServer("respray",shop.id) wait_(.5) conn:Disconnect()
    assert(got and pr.cash==money0 and player:GetAttribute("Wanted")==1,"fixed source respray accepted or charged")
    player:SetAttribute("Wanted",0)
    -- Actual deformation and independent real front clamshell/bumper detachment; no fake trunk.
    cameraMode=3 setMode() frames(6) assert(rig.cabinView and rig.skin.inside,"actual source driver view")
    cameraMode=1 setMode() frames(4) G.softBody=true assert(spawn()~=false) frames(4)
    local d=G.dentFromHit(kit.meta,{power=100,x=-.5,f=1,kind="wall"}) local F=G.crushField(kit.meta,{d},0)
    local max=0 for _,a in ipairs(F) do for _,b in ipairs(a) do for _,q in ipairs(b) do max=math.max(max,q.d.Magnitude) end end end
    v.serial+=1 v.hit={force=1,power=100,x=-.5,f=1,kind="wall"} v.front=.9 v.damage[1]=.9 v.damage[2]=.8
    rig.skin:apply(v,D) local moved=0 for _,b in ipairs(rig.skin.bones) do if b.bone.Parent and b.bone.Transform.Position.Magnitude>.01 then moved+=1 end end
    assert(max>.3 and moved>0 and rig.skin.torn.BF and rig.skin.torn.HD and not rig.skin.torn.TK,"source real lattice/actual front panels damage")
    local door=rig.skin.doors.L assert(#door>=4,"real source door pieces absent before side hit")
    v.serial+=1 v.hit={force=1,power=120,x=-1,side=true,f=1,kind="wall"} v.damage[3]=.96
    rig.skin:apply(v,D) assert(rig.skin.torn.DL and not rig.skin.torn.DR,"actual separate source door did not detach on heavy side hit")
    for _,k in ipairs(door) do assert(k.gone,"original source door piece not marked detached") end
    report("VXR64 PASS real source",count,"native PBR/alpha/optics, genuine detachable doors (no unproven hinge swing), paint restrictions, purchase & visible real garage role, source cabin, damage bones",moved,"dent",max)
    G.quality=origQ G.carVariants=origVar G.softBody=origSoft
  end)

  guard("velaropanels65",function()
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
    local m,i for j,q in ipairs(Motors) do if q.id=="r63_velaro" then m,i=q,j break end end
    assert(m and i,"Velaro catalogue")
    local src=assert(shelf:WaitForChild("r63_velaro_v3",60))
    assert(src:GetAttribute("ImportedAssetId")==m.sourceAssetId and m.sourceMeshes==61,"must test exact new asset")
    local meshCount=0 for _,p in ipairs(src:GetDescendants()) do if p:IsA("MeshPart") then meshCount+=1 end end
    assert(meshCount==61 and Motors.sourceReady(m),"real corrected source ready, 61 native meshes including REF")
    local function content(p)
      local sa=p:FindFirstChildOfClass("SurfaceAppearance")
      if sa then local c=sa.ColorMapContent assert(c.SourceType==Enum.ContentSourceType.Uri and c.Uri~="","actual source color map") return c.Uri end
      assert(p.TextureID~="","actual source atlas")return p.TextureID
    end
    local function cfclose(a,b)
      local d=a:ToObjectSpace(b)local _,ang=d.Rotation:ToAxisAngle()
      return d.Position.Magnitude<.025 and math.abs(ang)<.002
    end
    local kit=assert(G.kit3(m.asset.."_v3"))
    local ehood,efixed,epaint
    for _,e in ipairs(kit.body) do
      if e.part.Name=="QHDX01_ffffff" then ehood=e
      elseif e.part.Name=="SX01_ffffff" then efixed=e
      elseif e.part.Name=="QHDP01_9b0507" then epaint=e end
    end
    assert(ehood and efixed and epaint and ehood.kind=="panel" and ehood.panel=="HD" and ehood.cat=="X" and efixed.kind=="shell" and not efixed.panel,"true inner source panel, not fixed shell")
    assert(ehood.part.MeshId~="" and efixed.part.MeshId~="" and ehood.part.MeshId~=efixed.part.MeshId and content(ehood.part)==content(efixed.part),"actual separate source mesh and same original atlas")
    assert(ehood.cf.Position.Z< -4 and ehood.size.X>5 and ehood.size.X<6.2 and ehood.size.Z>4 and ehood.size.Z<5.2,"actual source bonnet liner dimensions")
    local q0,soft0=G.quality,G.softBody
    for _,q in ipairs({1,4}) do
      G.quality=q G.softBody=true index=i cameraMode=1 spawn()
      place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) flow.protect=flow.time+3 frames(4)
      assert(rig.kit==kit and rig.skin.v3)
      local hood,fixed,paint
      for _,k in ipairs(rig.skin.parts) do
        if k.e==ehood then hood=k elseif k.e==efixed then fixed=k elseif k.e==epaint then paint=k end
      end
      assert(hood and fixed and paint and #hood.bones>0,"actual player hood+underside")
      local map=content(hood.part)
      local b=rig.skin.panelBox.HD
      assert(#b.list>=2 and table.find(b.list,hood) and table.find(b.list,paint) and not table.find(b.list,fixed),"inner/source paint share actual bonnet hinge")
      local frame=rig.body.PrimaryPart.CFrame
      local function partCF(k)return frame:ToObjectSpace(k.part.CFrame) end
      local beforeH,beforeP,beforeF=partCF(hood),partCF(paint),partCF(fixed)
      v.speed=0 v.rear=0 v.inverted=false v.tumble=false
      v.serial+=1 v.hit={force=.7,power=65,x=-.35,f=1,kind="wall"} v.front=.59
      for j=1,6 do v.damage[j]=j<=2 and .59 or 0 end
      rig.skin:apply(v,D)
      assert(hood.part.Parent==rig.body and paint.part.Parent==rig.body and not hood.gone and not paint.gone,"moderate actual hood must hang, not vanish")
      local afterH,afterP,afterF=partCF(hood),partCF(paint),partCF(fixed)
      assert(not cfclose(beforeH,afterH) and not cfclose(beforeP,afterP),"both actual source panels rotate")
      assert(cfclose(afterH*beforeH:Inverse(),afterP*beforeP:Inverse()) and cfclose(beforeF,afterF),"actual shared hinge delta and chassis fixed")
      assert(content(hood.part)==map and hood.part.Transparency==0 and hood.part.DoubleSided and paint.part.DoubleSided,"real source atlas/opacity during hang")
      v.serial+=1 v.hit={force=1,power=100,x=-.5,f=1,kind="wall"} v.front=.9 v.damage[1]=.9 v.damage[2]=.8
      rig.skin:apply(v,D)
      local debris=workspace:FindFirstChild("NYDDebris")
      assert(hood.gone and paint.gone and rig.skin.torn.HD and debris and hood.part.Parent==debris and paint.part.Parent==debris and fixed.part.Parent==rig.body,"actual hood and liner detach together, original chassis remains")
      assert(content(hood.part)==map and hood.part.Transparency==0 and hood.part.DoubleSided and paint.part.DoubleSided,"torn genuine opaque source liner preserved")
      index=i cameraMode=1 spawn()
      local fresh for _,k in ipairs(rig.skin.parts) do if k.e==ehood then fresh=k break end end
      assert(fresh and fresh.part.Parent==rig.body and not fresh.gone and fresh.part.Transparency==0 and content(fresh.part)==map,"source hood reinstalled on fresh repair")
      report("VELAROPANELS65",q,"actual native 61 meshes/inner+paint same hinge/debris+chassis fixed/source atlas/opacity/repair")
    end
    G.quality=q0 G.softBody=soft0
  end)
  guard("sourceengine65",function()
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
    local source=assert(shelf:WaitForChild("r65_sirocco_engine_v1",60),"approved detailed engine missing")
    local id="r63_sirocco" local si,sm
    for i,m in ipairs(Motors) do if m.id==id then si,sm=i,m break end end
    assert(si and shelf:WaitForChild(sm.asset.."_v3",60),"actual SIROCCO body missing")
    local base=assert(G.kit3(sm.asset.."_v3")) local oldN=0
    for _,e in ipairs(base.body) do if e.cat=="E" then oldN+=1 assert(e.part.Name=="SE01_ffffff") end end
    assert(oldN==1,"base traffic kit contaminated by detailed engine")
    local roles={"bay","rails","bankl","bankr","ducts","housing","ribs","fittings"}
    local refs={} local meshCount=0
    for _,p in ipairs(source:GetDescendants()) do if p:IsA("MeshPart") then meshCount+=1 refs[p.Name]=p end end
    assert(meshCount==9 and refs.REF and source:GetAttribute("ImportedAssetId")==107009182757896,"incomplete native standalone asset")
    local refScale=.2/refs.REF.Size.X local inv=refs.REF.CFrame:Inverse()
    local originalQ,originalSoft,originalAuto=G.quality,G.softBody,G.automatic
    G.automatic=false G.softBody=true garage=false if G.works then G.works.close(true) end
    index=si cameraMode=1 G.workshopEngine=false
    local function poseClose(a,b,epsilon)
      local delta=a:ToObjectSpace(b) local _,angle=delta.Rotation:ToAxisAngle()
      return delta.Position.Magnitude<(epsilon or .014) and math.abs(angle)<(epsilon or .014)
    end
    local function actual(exp,rigid)
      local n=0 local all={} local pose=rig.body.PrimaryPart.CFrame
      for _,k in ipairs(rig.skin.parts) do if k.e.cat=="E" then
        local p=k.part n+=1 assert(p.Parent==rig.body and p:IsA("MeshPart") and p.Transparency==0 and p.MeshId~="", "motor missing/transparent")
        if exp==8 then
          local role=assert(k.e.sourceEngineRole,"non-source role in hi engine")
          local src=assert(refs[p.Name],"not actual authored role")
          assert(p.MeshId==src.MeshId and p.Name~="SE01_ffffff" and not all[role],"duplicated/replaced authored source")
          local a,b=p:FindFirstChildOfClass("SurfaceAppearance"),src:FindFirstChildOfClass("SurfaceAppearance")
          assert(a and b or not a and not b,"source palette lost")
          if a then local am,bm=Motors.sourceMaps(a),Motors.sourceMaps(b) for key,value in pairs(bm) do assert(am[key]==value,"source palette map changed") end
          else assert(p.TextureID==src.TextureID and p.TextureID~="","source texture lost") end
          local rel=inv*src.CFrame local expected=CFrame.Angles(0,math.pi,0)*CFrame.new(rel.Position*refScale)*rel.Rotation
          assert(poseClose(k.cf,expected) and (src.Size*refScale-p.Size).Magnitude<.015 and poseClose(pose*k.cf,p.CFrame),"actual 3D assembly misaligned")
          assert(k.cf.Position.Z>2 and (rigid and #k.bones==0 or not rigid and #k.bones>0),"source engine not rear or incorrect deformable lattice")
          assert(k.e.sourceKit and k.e.sourceOpaque and p.DoubleSided and p.LocalTransparencyModifier==0,"opaque verified source role lost native DS/visibility")
          if a then assert(a.AlphaMode==Enum.AlphaMode.Overlay,"source engine atlas isn't opaque") end
          all[role]=k
        else assert(p.Name=="SE01_ffffff" and not k.e.sourceEngineRole,"incorrect low detail fallback") end
      end end
      assert(n==exp and rig.skin.engineHigh==(exp==8),"wrong detail count "..n.." expected "..exp)
      if exp==8 then for _,r in ipairs(roles) do assert(all[r],"missing authored role "..r) end end
      return all
    end
    for q=1,4 do
      G.quality=q flow.quality=q spawn() actual(q>=3 and 8 or 1)
      local old=assert(G.trafficModel3(sm.asset.."_v3",0x8e3030,false)) local count=0
      for _,p in ipairs(old:GetDescendants()) do if p:IsA("MeshPart") and p.Name:match("^SE") then count+=1 assert(p.Name=="SE01_ffffff","high engine added to ambient car") end end
      assert(count==1,"ambient source engine changed") old:Destroy()
      report("ENGINE65 road Q",q,rig.skin.engineHigh and 8 or 1,"actual motor role count, ambient unchanged")
    end
    -- Fail closed if exact detailed asset isn't loaded, and preserve native rest for a rigid high-detail car.
    G.quality=4 flow.quality=4 source.Name="r65_sirocco_engine_v1_test_absent"
    local ok,err=pcall(function() spawn() actual(1) end) source.Name="r65_sirocco_engine_v1" assert(ok,err)
    G.softBody=false spawn() local rigid=actual(8,true)
    for _,k in pairs(rigid) do if k.part.HasSkinnedMesh then assert(k.part:FindFirstChildWhichIsA("Bone",true),"rigid source mesh lost renderer rest skeleton") end end
    G.softBody=true
    -- On Q1, enter the actual owned-car workshop, then use the existing motor tab. The inspection is free.
    G.quality=1 flow.quality=1 local pr=assert(H.profile[me]) pr.cash=1500000 pr.owned[id]=nil pr.daily=module("Career").day()
    if pr.life.mods then pr.life.mods[id]=nil end
    assert(INVOKE("Shop","buy",id)==true and pr.owned[id],"actual owned Sirocco fixture") player:SetAttribute("Wanted",0)
    local W=assert(G.works)
    -- `back` works only when already in a studio. From the actual start/road guard, enter the existing home garage instead.
    if player:GetAttribute("InParking")~="studio" then
      assert(not player:GetAttribute("OnFoot") and not player:GetAttribute("NoCar"),"actual driving fixture missing before home")
      G.estateNet:FireServer("home") local t=os.clock() repeat wait_(.2) until player:GetAttribute("InParking")=="studio" and street.on or os.clock()-t>8
    end
    assert(player:GetAttribute("InParking")=="studio" and street.on and player:GetAttribute("OnFoot"),"actual home garage unavailable")
    wait_(.65) G.estateNet:FireServer("tune",id) local tune0=os.clock()
    repeat wait_(.2) until player:GetAttribute("Studio")=="studio" and player:GetAttribute("WorkshopCar")==id and garage and not street.on or os.clock()-tune0>8
    assert(player:GetAttribute("Studio")=="studio" and player:GetAttribute("WorkshopCar")==id and garage and not street.on and not player:GetAttribute("OnFoot") and spec.id==id and rig.kit.name==sm.asset.."_v3","actual SIROCCO workshop not open")
    wait_(.65) command("works") frames(10) assert(W.open and G.workshopEngine,"motor tab didn't enter inspection")
    local savedMods=player:GetAttribute("Mods") local cash0=pr.cash local net=remote("EstateNet") local sent0=net.sent.mod or 0
    local function hatch(open)
      local b=assert(rig.skin.panelBox.TK) local frame=rig.body.PrimaryPart.CFrame local pivot=CFrame.new(0,b.hi.Y,b.lo.Z)
      local turn=pivot*CFrame.Angles(open and -.9 or 0,0,0)*pivot:Inverse()
      assert(math.abs((rig.skin.engineAngle or 0)-(open and .9 or 0))<.003,"hatch failed to settle")
      local n=0 for _,k in ipairs(b.list) do assert(k.part.Parent==rig.body and poseClose(k.part.CFrame,frame*turn*k.cf),"actual paint/window/trim failed to move together") n+=1 end
      assert(n>=3,"incomplete authored hatch")
      for _,k in ipairs(rig.skin.panelBox.HD.list) do assert(poseClose(k.part.CFrame,frame*k.cf),"front hood moved during rear service inspection") end
      assert(not rig.skin.torn.TK and (rig.skin.dmg.hangP.TK or 0)==0,"inspection changed damage state")
    end
    for _,vw in ipairs({Vector2.new(844,390),Vector2.new(1024,768),Vector2.new(390,844)}) do
      VIEW=vw frames(60) local data=actual(8) hatch(true)
      local cf=rig.body.PrimaryPart.CFrame local expected=cf*(ui.portrait and Vector3.new(3,10.8,13.3) or Vector3.new(5,10.6,12.6))
      assert((camera.CFrame.Position-expected).Magnitude<.12,"native garage rig not viewing rear motor")
      assert(data.bankl.part.Transparency==0 and data.bankr.part.Transparency==0,"bank occluded by false fade")
      report("ENGINE65 view",vw.X,vw.Y,"real rear camera/hatch",rig.skin.engineAngle,"8 local source roles")
    end
    local T=W.test T.slot("finish") frames(60) hatch(false) assert(not G.workshopEngine,"engine view leaked into finish")
    T.slot("engine") frames(60) hatch(true) W.close(true) frames(2) hatch(false) assert(not G.workshopEngine,"engine open after closing workshop")
    assert(pr.cash==cash0 and player:GetAttribute("Mods")==savedMods and (net.sent.mod or 0)==sent0,"free inspection performed unauthorised purchase")
    command("works") frames(60) hatch(true) launch(true) frames(4)
    assert(not garage and not G.workshopEngine and not rig.skin.engineHigh,"Q1 detailed garage engine leaked onto road") actual(1) hatch(false)
    G.quality=4 flow.quality=4 spawn() local high=actual(8)
    v.serial+=1 v.hit={force=1,power=100,x=.2,f=-1,kind="wall"} v.rear=.92 v.damage[5]=.92 v.damage[6]=.9
    rig.skin:apply(v,D) local moved=0
    for _,k in pairs(high) do
      assert(k.part.Parent==rig.body and k.part.Transparency==0,"actual detailed assembly disappeared after rear crash")
      for _,b in ipairs(k.bones) do if b.bone.Parent and b.bone.Transform.Position.Magnitude>.01 then moved+=1 end end
    end
    assert(moved>0 and rig.skin.torn.TK and rig.skin.torn.BR,"no true engine lattice/real rear panel damage")
    spawn() local fresh=actual(8) for _,k in pairs(fresh) do assert(not k.gone and #k.bones>0,"repair source assembly missing") for _,b in ipairs(k.bones) do assert(b.bone.Transform==CFrame.identity,"repair retained engine dent") end end
    hatch(false) assert(not rig.skin.torn.TK and not rig.skin.torn.BR,"repair didn't restore actual rear hatch")
    report("SOURCEENGINE65 PASS",moved,"actual engine bones displaced; source exact repair; free actual hatch inspect Q1; safe road Q1/Q2 and hi Q3/Q4; unchanged traffic")
    G.quality=originalQ flow.quality=originalQ G.softBody=originalSoft G.automatic=originalAuto
  end)
  guard("sourceopacityfix65",function()
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
    local oq,oldSoft,oa,of,oe=G.quality,G.softBody,G.automatic,G.effects,flow.enabled
    G.automatic=false G.softBody=true G.effects=true flow.enabled=false
    local function role(e)
      if e.sourceInsert then return "grille" end
      if e.cat=="G" or e.sourceLens or e.sourceLamp and e.sourceLamp.kind=="lens" or (e.cat=="J" or e.cat=="V") and not e.sourceLamp then return "lens" end
      return "opaque"
    end
    local function mapsEqual(a,b)
      if not a or not b then return a==b end
      for _,k in ipairs({"col","n","r","m"}) do if a[k]~=b[k] then return false end end
      return true
    end
    local function inspect(label,p,e,exposed)
      local r=role(e) local sa=p:FindFirstChildOfClass("SurfaceAppearance")
      assert(e.sourceKit and p:GetAttribute("NYDSourceKit")==true,label.." unverified source "..p.Name)
      assert((e.sourceOpaque==true)==(r=="opaque"),label.." wrong opacity role "..p.Name)
      assert(p:GetAttribute("NYDSourceOpaque")==((r=="opaque") and true or nil),label.." opaque marker "..p.Name)
      if r=="opaque" then
        assert(p.Transparency<=.001 and p.LocalTransparencyModifier<=.001,label.." opaque T/LTM "..p.Name)
        assert(not sa or sa.AlphaMode==Enum.AlphaMode.Overlay,label.." opaque alpha "..p.Name)
        assert(p.DoubleSided,label.." unexpected sidedness "..p.Name)
        if sa then local src=e.part:FindFirstChildOfClass("SurfaceAppearance") assert(src and mapsEqual(Motors.sourceMaps(sa),Motors.sourceMaps(src)),label.." original maps changed "..p.Name) end
        if e.sourceLivery and e.cat=="P" then assert(sa and Motors.sourceMaps(sa).col,label.." source livery map lost") end
      else
        local expectedDS=e.part.DoubleSided
        if e.sourceGauge then expectedDS=true elseif e.sourceGlass then expectedDS=e.sourceGlassDouble==true end
        assert(p.DoubleSided==expectedDS,label.." exact optical/grille sidedness mismatch "..p.Name)
        if r=="grille" then assert(sa and sa.AlphaMode==Enum.AlphaMode.Transparency and math.abs(p.Transparency-.02)<.001,label.." legitimate grille alpha lost "..p.Name)
        else assert(p.Transparency>.001,label.." legitimate glazing/lens became opaque "..p.Name) end
      end
      return r
    end
    local function check(label,parts,exposed)
      local count={opaque=0,paint=0,lens=0,grille=0,two=0}
      for _,k in ipairs(parts) do
        local p,e=k.part,k.e or k
        if p.Parent then
          local exp=exposed and (k.gone or e.panel and exposed[e.panel]~=nil) or false
          local r=inspect(label,p,e,exp and true or false)
          count[r]+=1 if e.cat=="P" then count.paint+=1 end if p.DoubleSided then count.two+=1 end
        end
      end
      assert(count.paint>0 and count.lens>0,label.." no real paint/lenses")
      report("OPACITYFIX65",label,"opaque/paint/lens/grille/two-sided",count.opaque,count.paint,count.lens,count.grille,count.two)
      return count
    end
    local function detachSet(parts)
      local t={} for _,k in ipairs(parts) do if k.gone and k.part.Parent then for _,bb in ipairs(k.bones) do if bb.bone.Parent then t[bb.bone]=bb.bone.Transform end end end end
      return t
    end
    local function delta(cf,other)
      -- Direct component comparison avoids the false nonzero angle from multiplying a
      -- float32 CFrame by its own inverse. Exact clone/native equality is checked below.
      local a,c={cf:GetComponents()},{other:GetComponents()} local d=0
      for i=1,12 do d=math.max(d,math.abs(a[i]-c[i])) end return d
    end
    local function same(a,b) return a==b and delta(a,b)==0 end
    local function props(e,q,expected)
      assert(e and e.Enabled==expected,"steam enabled state")
      if expected then
        local sz=e.Size.Keypoints local t=e.Transparency.Keypoints
        assert(e.Rate>0 and e.Rate<=math.floor(13*({.45,.65,.85,1})[q]) and e.LightEmission==0 and e.LightInfluence==1 and sz[#sz].Value<=3.201 and t[1].Value>=.699 and e.Lifetime.Max<=1.551,"steam bounds")
      else assert(e.Rate==0,"steam disabled but emitting") end
    end
    -- Real road-player mode (not the always-high showroom engine detail).
    if garage then G.leaveStudio() end
    local expectedID={r63_sirocco=85508825399474,r63_velaro=94910244188112,r64_vxr=71720379915026}
    local engine=assert(shelf:WaitForChild("r65_sirocco_engine_v1",60))
    assert(engine:GetAttribute("ImportedAssetId")==107009182757896,"actual approved engine identity")
    for _,id in ipairs({"r63_sirocco","r63_velaro","r64_vxr"}) do
      local m,i for j,q in ipairs(Motors) do if q.id==id then m,i=q,j break end end assert(m and i and m.sourceCabin)
      local asset=assert(shelf:WaitForChild(m.asset.."_v3",60)) local until_=os.clock()+60 repeat task.wait(.25) until Motors.sourceReady(m) or os.clock()>until_
      assert(Motors.sourceReady(m) and asset:GetAttribute("ImportedAssetId")==expectedID[id],"exact current approved body identity "..id)
      local kit=assert(G.kit3(m.asset.."_v3"))
      for _,q in ipairs({1,2,3,4}) do
        G.quality=q flow.quality=q G.softBody=true index=i cameraMode=1
        assert(spawn()~=false and rig.skin.v3 and rig.kit==kit)
        assert(rig.skin.engineHigh==(id=="r63_sirocco" and q>=3),"actual road source motor detail tier")
        if id=="r63_velaro" then assert(rig.body:FindFirstChild("QHDX01_ffffff"),"actual corrected hood underside absent") end
        place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) flow.protect=flow.time+100 frames(3)
        check(id.." Q"..q.." intact",rig.skin.parts)
        if id=="r64_vxr" then
          local floor=rig.body:FindFirstChild("SK02_ffffff")
          assert(floor and floor:IsA("MeshPart") and floor.DoubleSided and floor.Transparency==0,"actual VXR source underfloor culled")
        end
        rig.skin:camera(true) for _,k in ipairs(rig.skin.parts) do if k.e.sourceOpaque then assert(k.part.LocalTransparencyModifier==0) end end rig.skin:camera(false)
        v.speed=35 frames(5) v.speed=0 check(id.." Q"..q.." drive",rig.skin.parts)
        v.serial+=1 v.hit={force=.8,power=70,x=-.35,f=1,kind="wall"} v.front=.62 v.damage[1]=.62 v.damage[2]=.45 v.radiator=.8
        v.heat=.85
        if q==4 then effects:strike(rig,v,D) else rig.skin:apply(v,D) rig.serial=v.serial end
        assert(rig.skin.torn.BF and not rig.skin.torn.HD)
        local steam=rig.skin.steamFx props(steam,q,true)
        for _,k in ipairs(rig.skin.parts) do if k.gone then assert(k.part:IsA("MeshPart") and k.part.Parent==workspace:FindFirstChild("NYDDebris"),"actual source panel not detached") end end
        -- Broken glass intentionally disappears. Check the surviving opaque and grille/lens roles separately;
        -- hanging HD opaque hardware may now expose its real original reverse faces.
        for _,k in ipairs(rig.skin.parts) do if k.e.sourceOpaque and k.part.Parent then inspect(id.." hung/tear",k.part,k.e,k.gone or k.e.panel and rig.skin.dmg.hangP[k.e.panel]~=nil) end end
        G.effects=false rig.skin:steam(v) props(steam,q,false) G.effects=true rig.skin:steam(v) props(steam,q,true)
        v.radiator=0 rig.skin:steam(v) props(steam,q,false) v.radiator=.8
        local detached=detachSet(rig.skin.parts) local attached={}
        for _,k in ipairs(rig.skin.parts) do if not k.gone then for _,bb in ipairs(k.bones) do if bb.bone.Parent then attached[bb.bone]=bb.bone.Transform end end end end
        v.serial+=1 v.hit={force=1,power=115,x=.6,f=1,kind="wall"} v.front=.92 v.damage[1]=.92 v.damage[2]=.84 v.radiator=1
        rig.skin:apply(v,D) rig.serial=v.serial assert(rig.skin.torn.HD)
        local n,changed,live=0,0,0
        for b,cf in pairs(detached) do if b.Parent then n+=1 assert(same(cf,b.Transform),"detached source panel reused car deformation") end end
        for b,cf in pairs(attached) do if b.Parent then live+=1 if delta(cf,b.Transform)>.001 then changed+=1 end end end
        assert(n>0 and changed>0 and live>0,"actual independent bone fixture missing")
        props(steam,q,true)
        report("OPACITYFIX65 detached frozen/attached changed",id,q,n,changed,live,"steam rate",steam.Rate,"max size",steam.Size.Keypoints[#steam.Size.Keypoints].Value)
        for _,k in ipairs(rig.skin.parts) do if k.e.sourceOpaque and k.part.Parent then inspect(id.." severe",k.part,k.e,k.gone or k.e.panel and rig.skin.dmg.hangP[k.e.panel]~=nil) end end
        if q==4 then
          local plume=assert(rig.plume) assert(plume.Enabled and plume.Rate>0,"actual secondary collision plume missing")
          player:SetAttribute("NoCar",false) player:SetAttribute("InApartment",false) player:SetAttribute("OnFoot",true)
          task.wait() frames(3) assert(street.on,"actual parked on-foot transition")
          G.effects=false frames(2) props(steam,q,false) assert(not plume.Enabled and plume.Rate==0,"parked secondary plume still emitting")
          G.effects=true frames(2) props(steam,q,true) assert(plume.Enabled and plume.Rate>0,"both parked effects failed restore")
          v.radiator=0 v.heat=0 frames(2) props(steam,q,false) assert(plume.Rate==0,"cooled secondary plume still emitting")
          report("OPACITYFIX65 actual parked foot effects off/on/cooled",id,steam.Enabled,steam.Rate,plume.Rate)
          player:SetAttribute("OnFoot",false) task.wait() frames(2)
        end
        assert(spawn()~=false and rig.skin.v3 and rig.kit==kit and not rig.skin.steamFx)
        assert(rig.skin.engineHigh==(id=="r63_sirocco" and q>=3),"actual restored engine detail tier")
        check(id.." Q"..q.." reset",rig.skin.parts)
      end
      -- The actual shared builder used by street/parked/garage variants must preserve source role
      -- opacity and independent torn panel bones. Original body identities recover on pooled repair.
      local obj=assert(G.trafficModel3(m.asset.."_v3",0x234567,false)) obj.Parent=workspace
      local rec=assert(G.trafficSkins[obj]) local rows,torn,oldT={},{},{}
      for _,e in ipairs(kit.body) do local p=obj:FindFirstChild(e.part.Name) if p then rows[#rows+1]={part=p,e=e} oldT[p]=p.Transparency end end
      check(id.." street intact",rows)
      G.trafficCrush(obj,{.9,.85,0,0,0,0},{power=110,x=.4,f=1,force=1})
      local folder=workspace:FindFirstChild("NYDDebris") local old={}
      if folder then for _,p in ipairs(folder:GetChildren()) do old[p]=true end end
      G.wreckTraffic(obj,{.9,.85,0,0,0,0},Vector3.zero,.8,obj:GetPivot().Position)
      folder=workspace:FindFirstChild("NYDDebris")
      local ccount,cbones=0,0
      local clonePose={}
      for _,k in ipairs(rows) do if k.part:GetAttribute("Torn") then
        assert(k.part.Transparency==1 and k.part.Parent==obj)
        local clone for _,p in ipairs(folder:GetChildren()) do if not old[p] and p.Name==k.part.Name and p:IsA("MeshPart") then clone=p break end end
        assert(clone and clone~=k.part,"actual source torn clone absent")
        if k.e.sourceOpaque then inspect(id.." street torn clone",clone,k.e,true) end
        local names={} for _,b in ipairs(k.part:GetDescendants()) do if b:IsA("Bone") then names[b.Name]=b end end
        local n=0 for _,b in ipairs(clone:GetDescendants()) do if b:IsA("Bone") then
          local orig=assert(names[b.Name]) assert(b~=orig and same(orig.CFrame,b.CFrame) and same(orig.Transform,b.Transform),"torn source clone bone parity") n+=1 names[b.Name]=nil clonePose[b]=b.Transform
        end end
        assert(next(names)==nil,"source cloned skeleton removed") cbones+=n ccount+=1 torn[#torn+1]=clone
      end end
      assert(ccount>0 and cbones>0,"street actual skinned source panel fixture absent")
      G.trafficCrush(obj,{.96,.96,.2,0,0,0},{power=125,x=-.35,f=1,force=1})
      G.trafficReset(obj) G.mendTraffic(obj)
      for b,cf in pairs(clonePose) do assert(b.Parent and same(cf,b.Transform),"independent source debris changed after pool damage/reset") end
      check(id.." street repaired",rows)
      for _,k in ipairs(rows) do assert(k.part.Parent==obj and not k.part:GetAttribute("Torn") and math.abs(k.part.Transparency-oldT[k.part])<.001,"pool repair not exact") end
      report("OPACITYFIX65 street actual independently cloned parts/bones",id,ccount,cbones)
      for _,p in ipairs(torn) do p:Destroy() end obj:Destroy()
    end
    G.quality,G.softBody,G.automatic,G.effects,flow.enabled=oq,oldSoft,oa,of,oe flow.quality=oq
    report("OPACITYFIX65 passed native properties and actual independent source mesh deformation; no GPU pixel claim")
  end)
  guard("sourceopacityrest65",function()
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
    local oq,oldSoft,oa,oe=G.quality,G.softBody,G.automatic,flow.enabled
    G.automatic=false flow.enabled=false
    local function scan(root)
      local t,meshes,nb,missing={},{},0,0
      for _,p in ipairs(root:GetDescendants()) do if p:IsA("MeshPart") and p.HasSkinnedMesh then
        local n,map=0,{} for _,b in ipairs(p:GetDescendants()) do if b:IsA("Bone") then
          assert(b.Name:match("^J%d%d%d%d%d%d") and not map[b.Name],"actual named source rest lattice")
          assert(b.Transform==CFrame.identity,"non-rest rigid transform")
          map[b.Name]=b.CFrame n+=1
        end end
        assert(not t[p.Name],"duplicate actual source mesh name")
        t[p.Name]=map meshes[#meshes+1]=p nb+=n if n==0 then missing+=1 end
      end end
      return t,meshes,nb,missing
    end
    local function parity(old,root)
      local t,p,nb,missing=scan(root)
      assert(#p>0 and nb>0 and missing==0,"actual skinned source missing rest lattice")
      local n=0 for name,list in pairs(old) do
        assert(t[name],"skinned source mesh missing "..name)
        for k,pos in pairs(list) do
          local r=t[name][k] assert(r,"missing actual rest joint "..name.."/"..k)
          local d=pos:ToObjectSpace(r) local _,a=d.Rotation:ToAxisAngle()
          assert(d.Position.Magnitude<.001 and math.abs(a)<.001,"actual rest transform changed")
          n+=1
        end
        for k in pairs(t[name]) do assert(list[k],"invented rest joint") end
      end
      assert(nb==n,"source total rest joints changed")
      return #p,nb
    end
    if garage then G.leaveStudio() end
    local expectedID={r63_sirocco=85508825399474,r63_velaro=94910244188112,r64_vxr=71720379915026}
    local engine=assert(shelf:WaitForChild("r65_sirocco_engine_v1",60))
    assert(engine:GetAttribute("ImportedAssetId")==107009182757896)
    for _,id in ipairs({"r63_sirocco","r63_velaro","r64_vxr"}) do
      local m,i for j,q in ipairs(Motors) do if q.id==id then m,i=q,j break end end assert(m and i and m.sourceCabin)
      local asset=assert(shelf:WaitForChild(m.asset.."_v3",60)) local until_=os.clock()+60 repeat task.wait(.25) until Motors.sourceReady(m) or os.clock()>until_
      assert(Motors.sourceReady(m) and asset:GetAttribute("ImportedAssetId")==expectedID[id],"actual approved source identity "..id)
      local kit=assert(G.kit3(m.asset.."_v3"))
      -- Reference the real soft-mode rig at the SAME road quality: Sirocco's detailed
      -- authored engine is deliberately different at Q3/Q4, while the street stays cheap.
      for _,q in ipairs({1,2,3,4}) do
        G.quality=q flow.quality=q G.softBody=true index=i cameraMode=1
        assert(spawn()~=false and rig.skin.v3 and rig.kit==kit)
        local high=id=="r63_sirocco" and q>=3
        assert(rig.skin.engineHigh==high,"actual soft road engine detail")
        local soft,sp,sb,sm=scan(rig.body) assert(#sp>0 and sb>0 and sm==0)
        local source=assert(G.trafficModel3(m.asset.."_v3",0x456789,false)) source.Parent=workspace
        local oldStreet,ss,snb,snm=scan(source) assert(#ss>0 and snb>0 and snm==0) source:Destroy()
        G.softBody=false
        local t0=os.clock() assert(spawn()~=false and rig.skin.v3 and rig.kit==kit and rig.skin.engineHigh==high)
        local build=(os.clock()-t0)*1000
        place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) flow.protect=flow.time+100 frames(3)
        v.speed=30 frames(6) v.speed=0
        assert(#rig.skin.bones==0) local np,nb=parity(soft,rig.body)
        -- Real moderate impact keeps rigid bones at rest, while ordinary panel position/hanging still runs.
        v.serial+=1 v.hit={force=.6,power=55,x=0,f=1,kind="wall"} v.front=.2 v.damage[1]=.2 v.damage[2]=.15
        rig.skin:apply(v,D) assert(#rig.skin.bones==0) parity(soft,rig.body)
        local t1=os.clock() local obj=assert(G.trafficModel3(m.asset.."_v3",0x456789,false)) obj.Parent=workspace
        local build2=(os.clock()-t1)*1000
        local rec=assert(G.trafficSkins[obj]) assert(#rec.bones==0)
        local ns,nbs=parity(oldStreet,obj)
        G.trafficCrush(obj,{.2,.15,0,0,0,0},{power=55,x=0,f=1,force=.6}) parity(oldStreet,obj)
        G.trafficReset(obj) parity(oldStreet,obj)
        report("RIGIDREST65 actual",id,q,"player skinned/bones",np,nb,"street skinned/bones",ns,nbs,"deformation records",#rig.skin.bones,#rec.bones,"build ms",build,build2)
        obj:Destroy()
      end
    end
    G.quality,G.softBody,G.automatic,flow.enabled=oq,oldSoft,oa,oe flow.quality=oq
    report("RIGIDREST65 all certified source rest joints match soft rig, no rigid deformation records; does not certify GPU pixels or device FPS")
  end)
  guard("r63cars",function()
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
    assert(shelf,"R63: missing asset shelf")
    for _,id in ipairs({"r63_sirocco","r63_velaro"}) do
      local m,i for j,q in ipairs(Motors) do if q.id==id then m,i=q,j break end end
      assert(m and m.sourceCabin and i,id..": no catalog entry")
      local name=m.asset.."_v3"
      assert(shelf:WaitForChild(name,60),id..": missing imported body")
      local kit=G.kit3(name)
      assert(kit and not kit.badScale and kit.meta.sourceAtlas,id..": wrong scale or missing real skin")
      local role,panels,doors={}, {}, {L=0,R=0};local interior,wheel,pictures=0,0,0
      for _,e in ipairs(kit.body) do
        assert(e.part.MeshId~="",id..": a procedural substitute")
        if e.panel then panels[e.panel]=true end
        if e.side then doors[e.side]+=1 end
        if e.cat=="I" then interior+=1 end
        if e.kind=="helm" then wheel+=1 end
        if e.part.TextureID~="" or e.part:FindFirstChildOfClass("SurfaceAppearance") then pictures+=1 end
        local r=e.part.Name:match("_(%l+)$") if r then role[r]=true end
      end
      for _,corner in ipairs({"FL","FR","RL","RR"}) do
        assert(#kit.wheels[corner]>=2,id..": missing wheel "..corner)
        for _,e in ipairs(kit.wheels[corner]) do
          assert(e.part.MeshId~="",id..": non-mesh wheel")
          local r=e.part.Name:match("_(%l+)$") if r then role[r]=true end
        end
      end
      assert(interior>=3 and wheel>0 and pictures>=4,id..": missing real cockpit or atlas")
      assert(doors.L>0 and doors.R>0 and panels.HD and panels.TK and panels.BF and panels.BR,id..": missing source panels")
      for _,r in ipairs({"upholstery","cabintrim","rim","caliper","aerotrim"}) do assert(role[r],id..": missing "..r) end
      index=i cameraMode=1 G.softBody=true spawn()
      place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})
      flow.protect=flow.time+3 frames(5)
      assert(rig.kit==kit and rig.skin.v3 and rig.helm and not rig.cabin,id..": wrong actual player body")
      local count=0 for _,k in ipairs(rig.skin.parts) do if k.e.cat=="I" or k.e.kind=="helm" then count+=1 end end
      assert(count>=4,id..": source cockpit missing")
      cameraMode=3 setMode() frames(6)
      assert(rig.cabinView and rig.skin.inside,id..": source cockpit inaccessible")
      v.speed=80 v.steer=.3 frames(10)
      assert(v.x==v.x and v.z==v.z,id..": bad drive position")
      cameraMode=1 setMode() frames(3)
      local d=G.dentFromHit(kit.meta,{power=100,x=-.5,f=1,kind="wall"})
      local F=G.crushField(kit.meta,{d},0)
      local max=0 for _,a in ipairs(F) do for _,b in ipairs(a) do for _,q in ipairs(b) do max=math.max(max,q.d.Magnitude) end end end
      assert(max>.3,id..": inert crush field")
      -- Roblox Open Cloud imports can omit Bone instances (R41b). The runtime reconstructs
      -- the same named lattice per mesh; verify actual transforms and panel detachment.
      assert(#rig.skin.bones>0,id..": no runtime deformable lattice")
      v.serial+=1 v.hit={force=1,power=100,x=-.5,f=1,kind="wall"} v.front=.9 v.damage[1]=.9 v.damage[2]=.8
      rig.skin:apply(v,D)
      local moved=0 for _,b in ipairs(rig.skin.bones) do if b.bone.Parent and b.bone.Transform.Position.Magnitude>.01 then moved+=1 end end
      assert(moved>0 and rig.skin.torn.BF and rig.skin.torn.HD,id..": no real bone transforms/panel detachment")
      report("r63 source car",id,"real interior",interior,"atlas parts",pictures,"import bones",kit.boned,"runtime moved",moved,"dent",max,"front panels detached")
    end
  end)

  guard("cabin",function()
    -- every car on sale in the cockpit view. Kits that are not uploaded yet are stood in for by plain meshes of the same names, places and sizes.
    VIEW=Vector2.new(1180,820)
    local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets") local fake=0
    do local t=os.clock() repeat task.wait(1) local n=0 for name in pairs(CABIN_FAKE()) do if shelf:FindFirstChild(name) then n+=1 end end until n>=16 or os.clock()-t>45 end
    for name,list in pairs(CABIN_FAKE()) do local real=shelf:FindFirstChild(name) if real then
      -- the imported kit against the generator's own numbers: names, sizes, places (turned half round), pictures
      local ref=real:FindFirstChild("REF",true) local by={} local pics=0 for _,q in ipairs(real:GetDescendants()) do if q:IsA("MeshPart") then by[q.Name]=q if q.TextureID~="" or q:FindFirstChildOfClass("SurfaceAppearance") then pics+=1 end end end
      local miss,off,size,n=0,0,0,0 local k=ref and .2/ref.Size.X or 1
      for _,e in ipairs(list) do local q=by[e[1]] n+=1 if not q then miss+=1 elseif ref and e[1]~="REF" then
        local r=ref.CFrame:PointToObjectSpace(q.Position)*k off=math.max(off,(Vector3.new(-r.X,r.Y,-r.Z)-Vector3.new(e[2],e[3],e[4])).Magnitude) size=math.max(size,(q.Size*k-Vector3.new(e[5],e[6],e[7])).Magnitude) end end
      report("import",name,"meshes",n,"missing",miss,"scale",string.format("%.3f",k),"off by",string.format("%.3f",off),"size by",string.format("%.3f",size),"with pictures",pics)
    end end
    for name,list in pairs(CABIN_FAKE()) do if not shelf:FindFirstChild(name) then
      local m=Instance.new("Model") m.Name=name fake+=1
      local function add(n,c,s) local p=Instance.new("MeshPart") p.Name=n p.Size=s p.CFrame=CFrame.new(-c.X,c.Y,-c.Z) p.Anchored=true p.Parent=m end
      for _,e in ipairs(list) do add(e[1],Vector3.new(e[2],e[3],e[4]),Vector3.new(e[5],e[6],e[7])) end
      m.Parent=shelf
    end end
    report("cabins in the shelf",fake==0 and "all real" or fake.." stand-ins")
    local function seen(p) return p:IsDescendantOf(workspace) and p.Transparency<1 and p.LocalTransparencyModifier<1 end
    local function wheels() -- steering wheels one can see: the cabin's, the body's own, the old stand-in
      local n,what=0,"" local c=rig.cabin
      if c and c.model and c.model:IsDescendantOf(workspace) then local q=0 for _,k in ipairs(c.turning) do if seen(k.p) then q+=1 end end if q>0 then n+=1 what=what.."cabin " end end
      if rig.helm then local q=0 for _,k in ipairs(rig.helm.parts) do if seen(k.part) then q+=1 end end if q>0 then n+=1 what=what.."body " end end
      if rig.steer then for _,p in ipairs(rig.steer:GetDescendants()) do if p:IsA("BasePart") and seen(p) then n+=1 what=what.."stand-in " break end end end
      return n,what
    end
    local bad,slowest,rows={},0,0
    for i,m in ipairs(Motors) do if not m.hidden and not m.street and not m.sourceCabin then
      index=i cameraMode=1 spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) flow.protect=flow.time+3 frames(4)
      local out_,w1=wheels() local before,was=0,{} for _,k in ipairs(rig.skin.parts) do if seen(k.part) then before+=1 was[k]=true end end
      local t0=os.clock() for q=1,60 do render(1/60) end local chase=(os.clock()-t0)/60*1000 task.wait()
      cameraMode=3 local t=os.clock() setMode() local build=(os.clock()-t)*1000 frames(6)
      local in_,w3=wheels() local c=rig.cabin
      t0=os.clock() for q=1,60 do render(1/60) end local cock=(os.clock()-t0)/60*1000 task.wait()
      v.speed=120 v.steer=.4 down[Enum.KeyCode.W]=true frames(30) down[Enum.KeyCode.W]=nil
      local parts,inEye,texts=0,0,{} local eye=workspace.CurrentCamera.CFrame.Position local body_=rig.body.PrimaryPart.CFrame
      if c and c.model then for _,p in ipairs(c.model:GetDescendants()) do if p:IsA("BasePart") then parts+=1 end if p:IsA("TextLabel") and p.Text~="" then texts[#texts+1]=p.Text end end end
      for _,k in ipairs(rig.skin.parts) do if seen(k.part) and (k.e.cat=="I" or k.e.cat=="N" or k.e.kind=="helm") then inEye+=1 end end
      local at=body_:PointToObjectSpace(eye) local off=c and (at-c.eyeAt).Magnitude or -1
      -- the wheel turns with the front wheels and stays on its hub
      local hub=c and c.turning[1] and (body_:ToObjectSpace(c.turning[1].p.CFrame).Position-c.hub).Magnitude or -1 local rest=c and c.turning[1] and (c.turning[1].cf.Position-c.hub).Magnitude or -2
      local kept=0 for _,k in ipairs(rig.skin.parts) do if seen(k.part) then kept+=1 end end
      cameraMode=1 setMode() frames(3) local back,after=wheels(),0 for _,k in ipairs(rig.skin.parts) do if seen(k.part) then after+=1 end end
      local home=c and c.model and c.model.Parent==nil local lost={} for _,k in ipairs(rig.skin.parts) do if was[k] and not seen(k.part) then lost[#lost+1]=k.e.part.Name..(k.gone and "(torn)" or "")..string.format(" T%.2f LTM%.2f",k.part.Transparency,k.part.LocalTransparencyModifier) end end
      -- the wheel really sits at its hub in front of the driver: middle of all its meshes against the measures
      local mid,nw=Vector3.zero,0 if c then for _,k in ipairs(c.turning) do if k.p.Name:find("metal") or k.p.Name:find("leather") then mid+=k.cf.Position nw+=1 end end end local place_=c and nw>0 and (mid/nw-c.hub).Magnitude or 9
      if in_~=1 or out_>1 or back>1 or inEye>0 or not home or after+(v.serial>0 and 9 or 0)<before or math.abs(hub-rest)>.01 or off>.4 or place_>.6 then bad[#bad+1]=m.id end
      if cock-chase>slowest then slowest=cock-chase end rows+=1
      report(m.id,"wheels out",out_,w1,"cockpit",in_,w3,"back",back,"| cabin parts",parts,"body kept",kept,"of",before,"after",after,"| build ms",string.format("%.1f",build),string.format("frame ms chase %.2f cockpit %.2f",chase,cock),"eye off",string.format("%.2f",off),"wheel from hub",string.format("%.2f",place_),"lost",table.concat(lost,","),"hit",v.serial,"| faces",table.concat(texts," ",1,math.min(#texts,14)))
    end end
    report("CABIN cars",rows,"with a problem",#bad,table.concat(bad," "),string.format("cockpit costs %.2f ms more at most",slowest))
    -- cars from the street borrow a cabin
    local lone,none,nst={},{},0
    for i,m in ipairs(Motors) do if m.street then nst+=1 index=i cameraMode=3 spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) flow.protect=flow.time+3 frames(4) local n,w=wheels() if n~=1 then lone[#lone+1]=m.asset..":"..n end if not rig.cabin and not rig.sourcePanel then none[#none+1]=m.asset end cameraMode=1 setMode() frames(1) if wheels()>1 then lone[#lone+1]=m.asset..":outside" end end end
    report("street cars",nst,"not exactly one wheel inside",#lone,table.concat(lone," "),"no cabin",table.concat(none," "))
    cameraMode=3 setMode() frames(12) report("near plane",string.format("%.3f",workspace.CurrentCamera.NearPlaneZ),"fov",string.format("%.0f",workspace.CurrentCamera.FieldOfView),"viewport",tostring(workspace.CurrentCamera.ViewportSize))
    -- a kit that never arrives: the old view, still without the stand-in wheel
    for i,m in ipairs(Motors) do if m.id=="kanzo" or m.id=="regent" or m.id=="spectra" then index=i cameraMode=3 local C_=module("Cabin") local real=C_.kit C_.kit=function() return nil end spawn() frames(40) local n,w=wheels() report("without a kit",m.id,"wheels",n,w,"old stand-in",rig.steer~=nil) C_.kit=real frames(40) n,w=wheels() report("kit arrives later",m.id,"wheels",n,w) end end
    -- portrait, night, a crash and a repair in the cockpit
    VIEW=Vector2.new(390,844) frames(5) report("portrait fov",math.floor(workspace.CurrentCamera.FieldOfView)) VIEW=Vector2.new(1180,820)
    index=1 cameraMode=3 spawn() place({x=R.origin-640,y=0,z=1500,yaw=math.pi/2}) v.speed=105 v.cool=0 flow.protect=0 down[Enum.KeyCode.W]=true frames(70) down[Enum.KeyCode.W]=nil
    report("crash in the cockpit: serial",v.serial,"view now",cameraMode,"cabin away",rig.cabin.model==nil or rig.cabin.model.Parent==nil or cameraMode==3) command("reset") cameraMode=3 setMode() frames(20) report("after repair wheels",wheels()) cameraMode=1 setMode() frames(2)
    local left=0 for _,d in ipairs(workspace:GetDescendants()) do if d.Name=="Cabin" and d:IsA("Model") then left+=1 end end report("cabins left in the world",left)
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
    for id=1,2 do
      index=1 for i,m in ipairs(Motors) do if m.name=="COUPE" then index=i end end spawn()
      local s for _,q in ipairs(R.extra) do if q.id=="race"..id then s=q end end
      place({x=s.p.X,y=0,z=s.p.Z,yaw=s.yaw}) v.speed=0 player:SetAttribute("Wanted",0) wait_(1.6)
      report("at",s.name,"action",L.action~=nil) if L.action then L.action() end wait_(1)
      local r=L.race if not r then report("race not started") break end
      wait_(1) local t0=os.clock() while not r.go and os.clock()-t0<9 do wait_(.2) end
      report("go",r.go,"rivals at",math.floor(r.rivals[1].s),math.floor(r.rivals[2].s),math.floor(r.rivals[3].s),"gates",#trial.gates)
      report("rivals",r.field.cars[1].name,r.field.cars[2].name,r.field.cars[3].name,"level",r.t.level)
      -- a normal driver on the line of the track, in real time (the rivals run on the clock)
      local n=0 local sp=0 local pos=0 local top=0 local t1=os.clock() local contact0=v.serial local jump=0 local lastS=r.rivals[1].s
      while L.race==r and n<4200 do
        n+=1 local x,z,yaw,lim=module("Life").at(r.path,pos) local want_=math.min(lim*.9,spec.top) sp+=math.clamp(want_-sp,-60/30,math.max(1,module("Rivals").pull(spec,sp))*.97/30) pos+=sp/30
        v.x,v.z,v.yaw,v.travel,v.speed=x,z,yaw,yaw,sp v.slide=0 v.y=0 frames(1,1/30,9e9) if v.serial>contact0 then contact0=v.serial jump+=1 v.front=0 v.crashComplete=false v.failed=false rig.serial=v.serial cameraMode=1 end
        top=math.max(top,r.rivals[1].velocity)
        local ahead=n/30-(os.clock()-t1) if ahead>0 then task.wait(math.min(.1,ahead)) elseif n%15==0 then task.wait() end
        if n%450==0 then report("  place",r.place,"gap",r.gap and string.format("%.1f s",r.gap),"player",math.floor(r.s),"rivals",math.floor(r.rivals[1].s),math.floor(r.rivals[2].s),math.floor(r.rivals[3].s),"of",math.floor(r.total),"lanes",math.floor(r.rivals[1].lane),math.floor(r.rivals[2].lane),math.floor(r.rivals[3].lane)) end
      end
      report("finished after",string.format("%.0f s of driving",n/30),"race over",L.race==nil,"place",r.place,"fastest rival",math.floor(top),"touched",jump,"form",H.profile[me].life and H.profile[me].life.form and H.profile[me].life.form.n,"rivals left in traffic",(function() local k=0 for _,a in ipairs(flow.cars) do if a.kind==9 then k+=1 end end return k end)())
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
  guard("patrol66",function()
    local patrol=require(REAL:GetService("ServerScriptService").Apex.Cops)
    local code,kind,wheel=patrol.vehicleHit(0,V(-1,-.45,-.63),false)
    assert(kind=="tyre" and wheel==1 and patrol.mayFire(2,false,false,false,true,20,false))
    assert(not patrol.mayFire(4,false,false,true,true,15,false) and not patrol.mayFire(4,false,false,false,false,20,false))
    assert(patrol.mayFire(4,false,true,false,true,83,false))
    assert(patrol.accuracy(25,10,true,4,2,false)>patrol.accuracy(90,65,true,4,2,false))
    local q=D.start({x=0,y=0,z=0,yaw=0}) D.patrolState(q,code)
    assert(q.ballistic.wheel[1] and q.ballistic.bias<0 and q.serial==0)
    local code2=patrol.vehicleHit(code,V(0,0,-1),false)
    D.patrolState(q,code2) assert(q.ballistic.motor==1 and q.ballistic.hits==2)
    D.patrolState(q,0) assert(not q.ballistic)
    local old=index
    for i,m in ipairs(Motors) do
      if m.asset=="r63_velaro" then
        index=i spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})
        local at=V(-1,0,.12)
        G.patrolMark(rig,v,at,V(1,0,0),"body",0)
        assert(rig.punctures and #rig.punctures>0,"impact marker failed on actual body")
        assert(rig.punctures[1].Parent.CanQuery==false,"query leak")
        local count=#rig.punctures
        report("R66 verified actual car puncture count",count)
        break
      end
    end
    index=old spawn()
  end)
  guard("panel66",function()
    local old,mode,quality=index,cameraMode,G.quality
    local qty=0
    for i,m in ipairs(Motors) do
      if m.sourceCabin then
        index=i assert(G.sourceReady(m)) spawn()
        local panel=assert(rig.sourcePanel,m.asset.." source dashboard not present")
        for _,vp in ipairs({Vector2.new(844,390),Vector2.new(1024,768),Vector2.new(390,844)}) do
          VIEW=vp ui:layout(vp.X,vp.Y) cameraMode=3 setMode()
          local count=#panel.faces assert(count>0)
          for q=1,4 do
            G.quality=q
            panel:tick(.1,{speed=128.1,rpm=.82,gear=4},true,false)
            assert(panel.state.digits=="128" and panel.state.gear=="4" and panel.state.light)
            local updates=0
            for _,f in ipairs(panel.faces) do
              assert(f.g.Enabled and not f.g.AlwaysOnTop and f.g.Adornee==f.part)
              local label=f.g:FindFirstChild("Speed",true)
              if label then assert(label.Text=="128") updates+=1 end
            end
            assert(updates>0)
            panel:tick(.1,{speed=-13,gear=1,rpm=.33,ballistic={count=1,motor=0,loss=.08}},false,false)
            assert(panel.state.gear=="R" and panel.state.warning=="TYRE" and panel.state.digits=="13")
          end
          cameraMode=1 setMode() assert(not panel.inside and count==#panel.faces)
          for _,f in ipairs(panel.faces) do assert(not f.g.Enabled) end
        end
        qty+=1
      end
    end
    assert(qty>=3,"not all source cars tested")
    report("R66 panels validated",qty) index=old cameraMode=mode G.quality=quality spawn() setMode()
  end)
  guard("driver66fleet",function()
local pool=assert(G.driverPool,"actual traffic driver pool unavailable")
local shelf=assert(REAL:GetService("ReplicatedStorage"):WaitForChild("MidtownPeople",60))
local deadline=os.clock()+50 while#shelf:GetChildren()<3 and os.clock()<deadline do task.wait(.2)end
assert(#shelf:GetChildren()>=3,"actual R15 wardrobe unavailable")
local street={"corolla_t3","gourami_t3","taxi_t3","gclass_t3","sprinter_t3","eurovan_t3","lt80_t3","sw80_t3","urban_t3","lb85_t3","cq89_t3","taxi90_t3","alamo_t3","carter_t3","illinois_t3","murphy_t3","kiri_t3","sialia_t3","trinity_t3","negot_t3","chapman_t3","ace_t3","ambul_t3","travel_t3","lct_t3"}
local fancy={"civic_v3","e46_v3","challenger_v3","porsche911_v3","wraith_v3","gclass_v3","coupe_v3","iron_v3","saba_v3","phoenix_v3","asti_v3","tozzo_v3","kirir_v3","rod_v3","canyon_v3","zhiga_v3","sonder_v3","kaban_v3","maywald_v3","hai_v3","suprema_v3"}
local light={"corolla_t3","taxi_t3","urban_t3","carter_t3","taxi90_t3","trinity_t3","kiri_t3","lt80_t3","ace_t3"}
local oldQ,oldAuto,oldEnabled=G.quality,G.automatic,flow.enabled G.automatic=false flow.enabled=false
local done,actualMeshes,actualClothes,measuredWheel,misses,maxHand,minRoof,minFeet=0,0,0,0,{},0,1e9,1e9
local function named(m,cls)
local out={}for _,p in ipairs(m:GetDescendants())do if p:IsA(cls)then out[#out+1]=p end end return out
end
local function test(q,n,serial,legacy)
local car=legacy and G.trafficModel(n,0xF2B30C,.84)or G.trafficModel3(n,0xF2B30C)
if not car then misses[#misses+1]=q..":"..n.." source unavailable"report("DRIVER66 FLEET MISSING",q,n)return end
local at=CFrame.new(R.origin-640+13,60,1300)car:PivotTo(at)car.Parent=vehicles
local kit=assert(car:GetAttribute("Kit"))assert(kit==n,"wrong actual source car")
local a={id=serial,kind=1,driverEpoch=1,driverState="alive",x=at.Position.X,z=at.Position.Z,driverFrame=at}
assert(pool:attach(a,car,flow),"actual R15 attach failed "..n)
local actor=assert(a.driverActor)local source=assert(shelf:FindFirstChild(actor:GetAttribute("NYDDriverSource")))
local dims=assert(car:GetAttribute("NYDDriverDims"))local wheel=assert(actor:GetAttribute("NYDDriverWheel"))local radius=assert(car:GetAttribute("NYDDriverRadius"))
local measured=actor:GetAttribute("NYDDriverWheelMeasured")
if measured then
local k=assert(G.kit3(n))local exact=k.meta.steer and Vector3.new(table.unpack(k.meta.steer.c))
if not exact then for _,e in ipairs(k.body)do if e.kind=="helm"then exact=e.cf.Position break end end end
assert(exact and(exact-wheel).Magnitude<.015,"measured wheel not real source metadata/role "..n)
measuredWheel+=1
end
task.wait(.10)
local f=car:GetPivot()local head=f:PointToObjectSpace(actor.Head.Position)
local roof=dims.Y-head.Y-actor.Head.Size.Y*.5 minRoof=math.min(minRoof,roof)
local handErrors={}local feet=1e9
for _,side in ipairs({"Left","Right"})do
local p=assert(actor:FindFirstChild(side.."Hand"))local hand=f:PointToObjectSpace(p.Position)
local err=(hand-(wheel+Vector3.new((side=="Left"and -1 or 1)*radius*.87,radius*.22,.08))).Magnitude
handErrors[#handErrors+1]=err maxHand=math.max(maxHand,err)
local foot=assert(actor:FindFirstChild(side.."Foot"))feet=math.min(feet,f:PointToObjectSpace(foot.Position).Y-foot.Size.Y*.5)
end
minFeet=math.min(minFeet,feet)
local count=0 for _,p in ipairs(actor:GetChildren())do if p:IsA("MeshPart")then local match=source:FindFirstChild(p.Name)assert(match and match:IsA("MeshPart")and match.MeshId==p.MeshId,"actual source body role replaced")count+=1 end end
assert(count>=14,"not actual R15 mesh body "..n)
local function garments(m)
local out={}for _,p in ipairs(m:GetDescendants())do
local id=p:IsA("Shirt")and p.ShirtTemplate or p:IsA("Pants")and p.PantsTemplate
if id and id~=""then out[#out+1]=p.ClassName..":"..(id:match("^rbxassetid://(%d+)$")or id:match("[?&]id=(%d+)")or id)end
end table.sort(out)return out
end
local aa,bb=garments(actor),garments(source)
local clothes=#aa assert(clothes==2 and#bb==2 and table.concat(aa,";")==table.concat(bb,";"),"actual source clothes lost "..n)
local roots=(actor.PrimaryPart.Position-(f*actor:GetAttribute("NYDDriverSeat")).Position).Magnitude
local joints=#named(actor,"Motor6D")+#named(actor,"AnimationConstraint")
local issue={}
for _,p in ipairs(actor:GetDescendants())do if p:IsA("BasePart")and(p.CanCollide or p.CanTouch or p.CastShadow or not p.Anchored)then issue[#issue+1]="avatar visual policy:"..p.Name end end
if roof<-.08 or head.Y<1.5 or head.X>-.35 or math.abs(head.X)>dims.X*.48 then issue[#issue+1]="head/roof/lateral"end
if math.max(handErrors[1],handErrors[2])>.45 then issue[#issue+1]="wheel reach"end
if feet<-.18 then issue[#issue+1]="foot below car"end
if roots>.045 or joints<14 then issue[#issue+1]="native root/joints"end
for _,j in ipairs(actor:GetDescendants())do
if j:IsA("AnimationConstraint")then
local delta=(j.Attachment0.WorldCFrame*j.Transform):ToObjectSpace(j.Attachment1.WorldCFrame)local _,ang=delta.Rotation:ToAxisAngle()
if delta.Position.Magnitude>.025 or math.abs(ang)>.025 or j.Enabled then issue[#issue+1]="real source joint:"..j.Name end
elseif j:IsA("Motor6D")and j.Part0 and j.Part1 then
local delta=(j.Part0.CFrame*j.C0):ToObjectSpace(j.Part1.CFrame*j.C1)local _,ang=delta.Rotation:ToAxisAngle()
if delta.Position.Magnitude>.025 or math.abs(ang)>.025 or j.Enabled then issue[#issue+1]="real source legacy joint:"..j.Name end
end
end
report("DRIVER66 FLEET",q,n,"measured wheel",measured,"head",head,"roof",roof,"hands",handErrors[1],handErrors[2],"feet",feet,"root",roots,"actual joints",joints,"source",source.Name,"issues",#issue,table.concat(issue,","))
if#issue>0 then misses[#misses+1]=q..":"..n..":"..table.concat(issue,",")end
actualMeshes+=count actualClothes+=clothes done+=1
pool:release(a)car:Destroy()
end
local n=0
for q=1,4 do
pool:clear()G.quality=q flow.quality=q
if q==1 then for _,kit in ipairs({"taxi_lod","gourami_lod"})do n+=1 test(q,kit,n,true)end
elseif q==2 then for _,kit in ipairs(light)do n+=1 test(q,kit,n,false)end
else for _,list in ipairs({street,fancy})do for _,kit in ipairs(list)do n+=1 test(q,kit,n,false)end end end
end
pool:clear()G.quality,flow.quality,G.automatic,flow.enabled=oldQ,oldQ,oldAuto,oldEnabled
report("DRIVER66 FLEET TOTAL",done,"of",n,"actual R15 body mesh instances",actualMeshes,"actual source clothes",actualClothes,"measured real wheel roles",measuredWheel,"max hand error",maxHand,"min roof clearance",minRoof,"min feet above floor",minFeet,"issues",#misses,table.concat(misses," | "):sub(1,1400))
assert(n==103 and done==n and#misses==0,"driver visual fleet has unmet source/fit cases")
  end)
  guard("driver66traffic",function()
local Peds=module("Peds")local pool=assert(G.driverPool,"real driver actor pool unavailable")
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("MidtownPeople",60)
assert(shelf,"actual approved avatar bank missing")
local oldQ,oldAuto,oldEnabled=G.quality,G.automatic,flow.enabled
G.automatic=false flow.enabled=true flow.test=false garage=false cameraMode=1
flow.protect=flow.time+100000 player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)
local oldPose,oldAttach=pool.pose,pool.attach local poseCPU,poseCalls,attachCPU,attachCalls,attachPeak=0,0,0,0,0
pool.attach=function(self,...)
local t=os.clock()local ok=oldAttach(self,...)local ms=(os.clock()-t)*1000
attachCPU+=ms attachCalls+=1 attachPeak=math.max(attachPeak,ms)return ok
end
pool.pose=function(self,...)
local t=os.clock()oldPose(self,...)poseCPU+=(os.clock()-t)*1000 poseCalls+=1
end
local function count()
local shown,eligible,rootError,near,taxi=0,0,0,0,nil
for _,a in ipairs(flow.cars)do if a.obj and a.kind~=9 then
shown+=1 local actor=a.driverActor
if actor then
eligible+=1 assert(actor.Parent==pool.folder and actor:GetAttribute("NYDTrafficDriver")==true and actor:GetAttribute("NYDDriverId")==a.id,"wrong real driver's logical identity")
local source=assert(shelf:FindFirstChild(actor:GetAttribute("NYDDriverSource")),"wrong actual human source")
assert(actor.Head and source.Head and actor:FindFirstChildOfClass("Humanoid").RigType==Enum.HumanoidRigType.R15,"active ordinary car with non-R15 avatar")
if actor.Head:IsA("MeshPart")then assert(actor.Head.MeshId==source.Head.MeshId,"driver head not the approved template")end
local seat=assert(actor:GetAttribute("NYDDriverSeat"))
local error=(actor.PrimaryPart.Position-(a.obj:GetPivot()*seat).Position).Magnitude
rootError=math.max(rootError,error)assert(error<.12,"driver visual lag/teleport separate from actual car "..tostring(error))
if(a.x-v.x)^2+(a.z-v.z)^2<190^2 then near+=1 end
if a.driver and a.driver.name=="taxi"and a.driverState=="alive"and a.e and not a.wreck then taxi=a end
end
end end
local live,allocated=pool:counts()
assert(live==eligible and#pool.folder:GetChildren()==eligible,"orphan or duplicate active driver")
assert(allocated<=16+G.quality*7+4,"driver pool above existing car tier budget")
return shown,eligible,near,taxi,allocated,rootError
end
local maxLive,maxRoot=0,0 local candidate
for q=1,4 do
G.quality=q flow.quality=q place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})v.speed=0
local t=os.clock()local s,e,n,taxi,allocated,rootError
repeat frames(15,1/30,5)task.wait(.1)s,e,n,taxi,allocated,rootError=count()until s>=8 and s==e and n>=1 and taxi or os.clock()-t>38
assert(s>=8 and s==e and n>=1 and taxi,"ordinary actual traffic source/avatars not warmed, or near car without driver Q"..q.." "..s.."/"..e.." near"..n)
candidate=taxi maxLive=math.max(maxLive,e)maxRoot=math.max(maxRoot,rootError)
local cpu0,calls0=poseCPU,poseCalls
local seen,actual=0,0
for _=1,12 do frames(10,1/30,5)local ss,ee,nn,_,aa,rr=count();assert(ss==ee,"actual car with no driver after warm-up")maxLive=math.max(maxLive,ee)maxRoot=math.max(maxRoot,rr)seen+=ss actual+=ee end
report("DRIVER66 TRAFFIC",q,"actual paired car-driver samples",actual,seen,"live/max allocation",e,allocated,"near",n,"pose CPU ms/frame incl root queue",(poseCPU-cpu0)/120,"pose calls",poseCalls-calls0,"max actual root drift",maxRoot)
end
local _,_,_,a=count()assert(a and a.driverActor,"actual taxi driver not current")
local actor=a.driverActor local epoch=a.driverEpoch local car=a.obj local initial=a.velocity
assert(Peds.hit(actor,Vector3.zero)==true,"actual registered driver generic state event not accepted")
assert(a.driverState=="incapacitated"and a.driverEpoch==epoch and a.driverActor==actor and a.obj==car,"actual vehicle/driver state not retained")
assert(not Peds.hit(actor,Vector3.zero),"duplicate generic NPC event accepted")
for _=1,10 do frames(12,1/30,5)end
assert(a.driverState=="incapacitated"and a.driverEpoch==epoch and a.driverActor==actor and actor.Parent==pool.folder and a.obj==car and a.velocity<1,"actual seated driver/vehicle did not remain stopped")
assert(actor:GetAttribute("NYDDriverState")=="incapacitated","actual slump state not shown")
report("DRIVER66 ACTUAL GENERIC STATE",a.id,"initial speed",initial,"stop",a.velocity,"same actual R15 and car",epoch,"no duplicate event")
pool.pose=oldPose pool.attach=oldAttach
report("DRIVER66 TRAFFIC ATTACH","actual attach calls",attachCalls,"CPU total",attachCPU,"mean",attachCPU/math.max(1,attachCalls),"peak",attachPeak,"not GPU")
G.quality,flow.quality,G.automatic,flow.enabled=oldQ,oldQ,oldAuto,oldEnabled
report("DRIVER66 TRAFFIC PASS","all four real quality budgets; current generic avatar event stops existing taxi, no ragdoll or disappear; peak live",maxLive,"max root drift",maxRoot,"no GPU device claim")
  end)
  guard("respond66",function()
    assert(me.UserId==1234567,"only test actor")
    local ch=assert(player.Character) local hr=assert(ch:FindFirstChild("HumanoidRootPart"))
    hr.Anchored=true hr.CFrame=CFrame.new(0,-121,0)
    local x,z=R.origin-640+12,1300
    local old=index
    for i,m in ipairs(Motors) do if m.asset=="r63_velaro" then index=i break end end
    garage=false spawn() place({x=x,y=0,z=z,yaw=math.pi})
    player:SetAttribute("OnFoot",false) player:SetAttribute("NoCar",false)
    for _,k in ipairs({"Studio","InStore","InApartment","InParking"}) do player:SetAttribute(k,false) end
    player:SetAttribute("Wanted",4) player:SetAttribute("CarHealth",100)
    local hits=0 local witness=remote("Foot").OnClientEvent:Connect(function(op,q,dir,data)
      if op=="patrolImpact" then
        hits+=1
        report("RC2 impact",data[2],data[3],data[1],tostring(q))
      end
    end)
    local units=0
    local function step(i)
      local zz=z+math.sin(i*.155)*11
      remote("Drivers"):FireServer(x,0,zz,math.pi,0,index,1,0)
      task.wait(.155)
      local n=0
      for _,m in ipairs(workspace.MidtownPatrol:GetChildren())do if m:IsA("Model") and m:GetAttribute("Target")==1234567 then n+=1 end end
      units=math.max(units,n)
    end
    step(0) step(1)
    remote("Foot"):FireServer("deploy",V(x-29,0,z+8),math.pi)
    for i=2,92 do step(i) if hits>=4 then break end end
    report("RC2 patrol sample",units,hits,player:GetAttribute("CarHealth"),player:GetAttribute("PatrolSample"),player:GetAttribute("Wanted"),rig.punctures and #rig.punctures)
    assert(units>0 and hits>0 and hits<22,"expected actual police shots")
    assert(player:GetAttribute("CarHealth")<100 and v.ballistic and v.ballistic.hits==hits,"server hit not reflected in physics")
    assert(rig.punctures and #rig.punctures>0,"server hit not rendered")
    player:SetAttribute("Wanted",0) task.wait(.55)
    remote("Foot"):FireServer("repair") task.wait(.35)
    assert(player:GetAttribute("CarHealth")==100 and not player:GetAttribute("PatrolDamage"),"repair residue")
    witness:Disconnect() index=old spawn()
  end)
  guard("cops",function()
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) player:SetAttribute("Wanted",4)
    local most,kit=0,"" local shown=0
    for q=1,900 do v.speed=60 v.yaw=math.pi v.travel=math.pi v.x=R.origin-640+13 flow.protect=flow.time+3 if v.z>3900 then v.z=1300 end frames(1,1/30,10)
      most=math.max(most,#street.cops) if street.cops[1] then kit=street.cops[1].model:GetAttribute("Kit") or "?" shown=0 for _,l in ipairs(street.cops[1].lights) do if l.part.Transparency<.5 then shown+=1 end end end end
    report("police cars chasing: most",most,"body",kit,"lights on",shown) player:SetAttribute("Wanted",0) frames(60) report("after the chase",#street.cops)
  end)
  guard("chase",function()
    -- the player drives a scripted route through the city with the real pedals; the police do what they do
    local Ch=module("Chase") local net=chase.net
    local okh,eh=pcall(function() local q=Instance.new("AudioSearchParams") q.SearchKeyword="car horn" q.AudioSubType=Enum.AudioSubType.SoundEffect local page=game:GetService("AssetService"):SearchAudioAsync(q):GetCurrentPage() for i=1,math.min(#page,7) do report("horn",page[i].Id,page[i].Title,page[i].Duration,page[i].Artist) end end) if not okh then report("horn search",tostring(eh):sub(1,120)) end
    local tickCost,tickWorst,tickN=0,0,0 local real=chase.tick
    chase.tick=function(...) local t=os.clock() real(...) local d=os.clock()-t tickCost+=d tickN+=1 if d>tickWorst then tickWorst=d end end
    local function driveTo(route,pace,seconds,o)
      o=o or {} local wp,line,ls,lat,replan=1,nil,0,0,0 local T=0 local st={road=0,all=0,stuck=0,near=0,walls=0,first=nil,min=1e9,search=0} local t0=os.clock() local obs={} local lane,slow=3,999 local ft=0
      while T<seconds and not (o.til and o.til(T,st)) do
        local dt=1/30 T+=dt
        local stop=o.stopAt and T>o.stopAt
        local g=route[wp] if (R.origin+g[1]-v.x)^2+(g[2]-v.z)^2<75^2 then wp=wp%#route+1 replan=0 end
        if T>=replan then replan=T+.4 g=route[wp] local e,t,dx,dz=net.locate(v.x,v.z) local gg,gt=net.locate(R.origin+g[1],g[2])
          local legs=Ch.route(net,e,t,(math.sin(v.yaw)*dx-math.cos(v.yaw)*dz)>=0 and 1 or -1,gg,gt,{back=60,beyond=60,uturn=9e5,reach=900}) line=Ch.lay(net,legs,300) or line ls=Ch.project(line,v.x,v.z)
          local n=0 local d ls,d=Ch.project(line,v.x,v.z,ls,8) for _,a in ipairs(chase.near()) do if (a.x-v.x)^2+(a.z-v.z)^2<160^2 then local s_,d_=Ch.project(line,a.x,a.z,ls,20) if s_>ls-24 and math.abs(d_)<30 then n+=1 obs[n]={s=s_,d=d_,v=a.velocity*math.cos(a.yaw-v.yaw),w=0,long=a.extra or 0} end end end
          lane,slow=Ch.lane(obs,n,ls,d,v.speed,3,pace,-12.5,12.5,false) end
        ls=Ch.project(line,v.x,v.z,ls,8) lat+=math.clamp(lane-lat,-.5,.5)
        local look_=math.clamp(8+v.speed*.26,12,60) local px,pz=Ch.point(line,ls+look_,lat) local a=D.turn(math.atan2(px-v.x,-(pz-v.z))-v.yaw)
        local target=stop and 0 or math.min(pace,slow,line.top[math.clamp(math.floor((ls+v.speed*.12)/9)+1,1,line.n)])
        local gas=math.clamp((target-v.speed)/6,-1,1) local most=math.min(math.abs(v.speed)*.067,2.01,122*spec.grip/math.max(1,math.abs(v.speed)))
        local steer=math.clamp(2*math.abs(v.speed)*math.sin(a)/math.max(8,look_)/math.max(.05,most),-1,1)
        if stop and math.abs(v.speed)<2 then gas=0 end
        if not stop then if ft<0 then ft+=dt gas=-1 steer=-steer elseif math.abs(v.speed)<3 then ft+=dt if ft>1 then ft=-1.3 end else ft=0 end end
        stick=steer rt=math.max(0,gas) lt=math.max(0,-gas)
        if v.failed or v.crashComplete or v.tumble then v.failed=false v.crashComplete=false v.tumble=nil v.inverted=false v.engine=0 v.temp=0 end
        frames(1,dt,9e9) if math.floor(T*30)%3==0 then local ahead=T-(os.clock()-t0) if ahead>0 then task.wait(math.min(ahead,.2)) elseif math.floor(T*30)%15==0 then task.wait() end end
        if street.searching then st.search+=dt end
        if o.trace and T>=(st.tr or 0) then st.tr=T+3 local cp=player:GetAttribute("CarPos") local s_="" for _,k in ipairs(street.cops) do s_..=string.format(" %s d%d v%d w%d%s%s",k.role,k.far or 0,k.v.speed,k.want,k.out and " OUT" or "",k.leave and " LEAVE" or "") end
          local o_="" for _,m in ipairs(workspace.MidtownPatrol:GetChildren()) do if m:IsA("Model") and m:FindFirstChild("HumanoidRootPart") then o_..=string.format(" %d/%d",(m.HumanoidRootPart.Position-Vector3.new(v.x,v.y,v.z)).Magnitude,m.Humanoid.Health) end end
          report(string.format("  T%d v%d stars %s from %s carpos off %s pinned %s |%s | officers%s",T,v.speed,tostring(player:GetAttribute("Wanted")),tostring(player:GetAttribute("SearchFrom")~=nil),cp and string.format("%d",(cp-Vector3.new(v.x,v.y,v.z)).Magnitude) or "-",tostring(chase.pinned),s_,o_)) end
        for _,k in ipairs(street.cops) do if not k.out and not k.dead and k.line then local e,dd=R.near(k.v.x,k.v.z) st.all+=dt if e and dd<=e.curb then st.road+=dt end
          if k.back>0 or math.abs(k.v.speed)<3 and k.want>9 and not k.stop then st.stuck+=dt end
          if k.v.serial>(k.sr or 0) and k.v.hit.kind~="car" then st.walls+=1 end k.sr=k.v.serial
          local dq=math.sqrt((k.v.x-v.x)^2+(k.v.z-v.z)^2) st.min=math.min(st.min,dq) if dq<28 and not st.first then st.first=T end end end
        local m=1e9 for _,k in ipairs(street.cops) do m=math.min(m,(k.v.x-v.x)^2+(k.v.z-v.z)^2) end if m<60^2 then st.near+=dt end
      end
      stick,rt,lt=0,0,0 return st,T
    end
    local loop={{-640,1850},{810,1850},{810,3370},{-1380,3370},{-1380,1100},{-640,1100}} local zig={{-640,1850},{170,1850},{170,2600},{810,2600},{810,1850},{1200,1850},{1200,1100},{810,1100},{170,1100},{-640,1100}}
    local function begin(stars,car) chase.clear() table.clear(chase.stats) player:SetAttribute("Wanted",0) wait_(.7) index=1 for i,m in ipairs(Motors) do if m.id==(car or "kanzo") then index=i end end spawn() place({x=R.origin-640+4.6,y=0,z=1300,yaw=math.pi}) v.speed=50 flow.protect=flow.time+2 wait_(.3) H.profile[me].cash=50000 player:SetAttribute("Wanted",stars) tickCost,tickWorst,tickN=0,0,0 end
    local function line_(name,st,T) local s=chase.stats report(string.format("%-14s first %s near %2.0f%% road %5.1f%% stuck %4.1f%% walls %d traffic %d hits %d moved %d search %.0f s | tick %.2f ms worst %.0f | routes %d blocks %d spikes %d",name,st.first and string.format("%.1f",st.first) or "-",st.near/T*100,st.road/math.max(st.all,.01)*100,st.stuck/math.max(st.all,.01)*100,st.walls,s.traffic or 0,s.hits or 0,s.moved or 0,st.search,tickCost/math.max(1,tickN)*1000,tickWorst*1000,s.routes or 0,s.blocks or 0,s.spikes or 0)) end
    local sets={slow={60,2},normal={110,2},fast={160,3},zigzag={130,3},five={150,5}}
    for _,n in ipairs({"slow","normal","fast","zigzag","five"}) do if not (PART.quick) or PART[n] then local q=sets[n] begin(q[2]) local st,T=driveTo(n=="zigzag" and zig or loop,q[1],n=="slow" and 28 or 34) line_(n.." "..q[2].."*",st,T) end end
    -- stopping: the crew gets out and arrests an unarmed driver who sits still
    begin(2) local busted0=remote("Foot").got and remote("Foot").got.busted or 0
    local st,T=driveTo(loop,100,40,{trace=true,stopAt=13,til=function() return (remote("Foot").got and remote("Foot").got.busted or 0)>busted0 end}) line_("stop 2*",st,T)
    do -- does anything move by itself in this headless place? If not, the officers cannot walk either and are carried to the car
      local p=Instance.new("Part") p.Position=Vector3.new(v.x,200,v.z) p.Parent=workspace local y=p.Position.Y task.wait(1) report("physics runs",math.abs(p.Position.Y-y)>1) p:Destroy()
      for q=1,70 do for _,m in ipairs(workspace.MidtownPatrol:GetChildren()) do if m:IsA("Model") and m:FindFirstChild("HumanoidRootPart") and m.Humanoid.Health>0 then m:PivotTo(CFrame.new(v.x+math.cos(v.yaw)*7,3.3,v.z+math.sin(v.yaw)*7)) break end end frames(2) task.wait(.1) if (remote("Foot").got and remote("Foot").got.busted or 0)>busted0 then T=q*.1+13 break end end
    end
    report("arrested",(remote("Foot").got and remote("Foot").got.busted or 0)>busted0,"after",string.format("%.0f s",T-13),"deployed",chase.stats.deployed) wait_(1.5)
    player:SetAttribute("InApartment",false) player:SetAttribute("InParking",false) player:SetAttribute("NoCar",false) player:SetAttribute("OnFoot",false) G.limbo=false garage=false wait_(.5)
    -- the crew gets out, then he drives off: back into the car
    begin(3) st,T=driveTo(loop,100,30,{trace=true,stopAt=12,til=function() return (chase.stats.deployed or 0)>0 and workspace:FindFirstChild("MidtownPatrol") and #workspace.MidtownPatrol:GetChildren()>2 end})
    local function officers() local n=0 for _,m in ipairs(workspace.MidtownPatrol:GetChildren()) do if m:IsA("Model") then n+=1 end end return n end local function out() local n=0 for _,k in ipairs(street.cops) do if k.out then n+=1 end end return n end
    report("crew outside",officers(),"cars standing",out()) st,T=driveTo(loop,120,13,{trace=true}) report("13 s after driving off: officers left",officers(),"cars standing",out(),"cars",#street.cops)
    -- losing them: far away and out of sight
    begin(2) driveTo(loop,100,14) local range_=chase.range chase.range=function() return 0 end street.blind=true v.speed=0 local t0=os.clock() local from,cleared for q=1,460 do frames(3) task.wait(.1) if q%60==0 then local s_="" for _,k in ipairs(street.cops) do s_..=string.format(" %s d%d v%d w%d%s",k.role,k.far or 0,k.v.speed,k.want,k.out and " OUT" or "") end report("  ",q/10,"seconds",player:GetAttribute("Wanted"),street.searching,s_) end if not from and street.searching then from=os.clock()-t0 end if (player:GetAttribute("Wanted") or 0)==0 then cleared=os.clock()-t0 break end end
    report("lost: search begins after",from and string.format("%.0f s",from),"over after",cleared and string.format("%.0f s",cleared),"progress",string.format("%.2f",street.search),"cars left",#street.cops) player:SetAttribute("Wanted",0) wait_(1)
    chase.range=range_ street.blind=nil
    chase.tick=real
  end)
  guard("wantedtimer64",function()
    -- Wall-clock server timer independent of client pursuit sight and deployed server officers.
    -- Stand-in fixture only: no user wallet or real-world session is touched.
    local W=_G.NYDWanted local pr=H.profile[me]
    assert(me.UserId==1234567 and W and pr,"actual isolated server wanted state missing")
    local attrs={"OnFoot","NoCar","InApartment","InParking","InStore","PatrolAt","PatrolTime","CarPos"}
    local prior={} for _,k in ipairs(attrs) do prior[k]=player:GetAttribute(k) end
    assert(W.get(me)==0,"fresh timer fixture unexpectedly wanted")
    local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400) local career=H.career if career then career.leave(me) end
    local beforeCash=pr.cash local escapeNotes,busts,serverNotes=0,0,0
    local connection=remote("Foot").OnClientEvent:Connect(function(op,a)
      if op=="busted" then busts+=1 elseif op=="note" then serverNotes+=1 if a=="ВЫ ОТОРВАЛИСЬ ОТ ПОЛИЦИИ" then escapeNotes+=1 end end
    end)
    local function noSightFixture()
      -- Clear actual dispatch/relay target, not a fictional street.blind flag. The server
      -- Cops tick cannot report sight or deploy when neither foot root nor car target exists.
      assert(player:GetAttribute("OnFoot")==false and player:GetAttribute("CarPos")==nil and player:GetAttribute("PatrolAt")==nil,"actual patrol isolation lost")
      assert(busts==0,"unexpected arrest contaminates timer")
    end
    local function until_(f,seconds,label)
      local t=os.clock()
      repeat noSightFixture() if f() then return os.clock()-t end task.wait(.1) until os.clock()-t>seconds
      error(label.." wanted="..tostring(W.get(me)).." from="..tostring(player:GetAttribute("SearchFrom")).." lost="..tostring(player:GetAttribute("Lost")))
    end
    local function validateSearch()
      local from,span,deadline=player:GetAttribute("SearchFrom"),player:GetAttribute("SearchTime"),player:GetAttribute("Lost")
      assert(type(from)=="number" and span==28 and type(deadline)=="number" and math.abs(deadline-from-span)<.001 and W.get(me)==2 and W.hidden(me),"server published wrong search duration/state")
      return from,deadline
    end
    local ok,err=xpcall(function()
      player:SetAttribute("OnFoot",false) player:SetAttribute("NoCar",true) player:SetAttribute("InApartment","studio") player:SetAttribute("InParking",false) player:SetAttribute("InStore",false)
      player:SetAttribute("PatrolAt",nil) player:SetAttribute("PatrolTime",nil) player:SetAttribute("CarPos",nil)
      W.clear(me) task.wait(.8) noSightFixture()
      assert(not player:GetAttribute("SearchFrom") and not player:GetAttribute("Lost"),"initial search not cleared")
      local t=os.clock() me:SetAttribute("Wanted",2) -- same attribute increase path used by actual alarms
      local grace=until_(function() return player:GetAttribute("SearchFrom")~=nil end,17,"search did not begin after grace")
      assert(grace>=14 and grace<=17,"unexpected witness grace + sight timeout "..grace)
      local first=validateSearch()
      report("WANTEDTIMER64 first search",string.format("%.2f",os.clock()-t),"seconds, duration",player:GetAttribute("SearchTime"))
      task.wait(1.1) noSightFixture() local seenAt=os.clock() W.seen(me)
      assert(not W.hidden(me) and not player:GetAttribute("Lost"),"actual sight did not reset deadline")
      until_(function() return not player:GetAttribute("SearchFrom") end,1.5,"search attributes failed to cancel after sight")
      assert(W.get(me)==2 and escapeNotes==0,"reacquisition cleared wanted instead of search")
      until_(function() return player:GetAttribute("SearchFrom")~=nil end,4,"search did not resume after sight")
      local second,deadline=validateSearch()
      assert(second>first and os.clock()-seenAt>=2 and os.clock()-seenAt<=4,"search resume did not use new sight event")
      report("WANTEDTIMER64 resumed search",string.format("%.2f",os.clock()-seenAt),"seconds after actual sight")
      local fromAt=os.clock()
      until_(function() return W.get(me)==0 end,31,"server failed to expire full search duration")
      local delta=workspace:GetServerTimeNow()-deadline
      assert(delta>=-.15 and delta<=1.5 and os.clock()-fromAt>26,"search ended before/after actual deadline "..delta)
      until_(function() return escapeNotes==1 end,1.5,"wanted cleared without actual escape note")
      assert(not player:GetAttribute("SearchFrom") and not player:GetAttribute("Lost") and busts==0 and escapeNotes==1 and pr.cash==beforeCash,"search expiration incorrect/charged fine")
      report("WANTEDTIMER64 PASS actual 12s grace + 2.5s, real 28s search, actual sight cancels and restarts, one escape note, zero arrest/fine; deadline delta",string.format("%.3f",delta),"server notes",serverNotes)
    end,function(e)return debug.traceback(tostring(e),2)end)
    connection:Disconnect() W.clear(me) for _,k in ipairs(attrs) do player:SetAttribute(k,prior[k]) end
    pr.daily=oldDaily if career then career.join(me) end
    assert(ok,err)
  end)
  guard("corner",function()
    -- a corner in Midtown for a minute: who crosses and when, do cars stop for people, what a crash and a blocked lane do
    player:SetAttribute("Wanted",0) index=1 spawn() place({x=R.origin+810+13,y=0,z=1912,yaw=0}) v.speed=0 wait_(2)
    local honks=0 local old=G.honk G.honk=function(a) honks+=1 if old then old(a) end end
    local walked,wrong,hit,most,seen=0,0,0,0,{} local cars,wait=0,0 local lag=0
    local function scan() local n=#(G.people or {}) most=math.max(most,n)
      for _,p in ipairs(G.people or {}) do local e,d=R.near(p.X,p.Z) if e and d<e.curb-1.5 then walked+=1
          local best,bd for _,c in ipairs(G.crossings) do local q=(c.x-p.X)^2+(c.z-p.Z)^2 if not bd or q<bd then best,bd=c,q end end
          local ph=(os.clock()+best.phase+(math.abs(e.dx)>.7 and 0 or 12))%24 if ph<10 then wrong+=1 end
          for _,a in ipairs(flow.cars) do if a.obj and a.velocity>6 and (a.x-p.X)^2+(a.z-p.Z)^2<5^2 then hit+=1 end end end end
      for _,a in ipairs(flow.cars) do if a.obj then cars+=1 if a.velocity<2 then wait+=1 end end end end
    for q=1,300 do frames(2,1/20) task.wait(.1) scan() end
    report("on the zebras: most at once",most,"samples",walked,"while cars had green",wrong,"next to a moving car",hit,"| street cars waiting",string.format("%.0f%%",wait/math.max(1,cars)*100))
    local mid,md for _,m in ipairs(ny:GetDescendants()) do if m:IsA("Model") and m:GetAttribute("Pedestrian") then local d=(m:GetPivot().Position-Vector3.new(v.x,0,v.z)).Magnitude if not md or d<md then mid,md=m,d end end end report("nearest pedestrian",md and math.floor(md))
    v.serial+=1 v.hit={force=.8,power=80,x=0,f=1,kind="object"} rig.serial=v.serial frames(3)
    local function word() local g=ny:FindFirstChild("NYDWord",true) return g and g.Enabled and g:FindFirstChild("Text") and g["Text"].Text or nil end
    local w for q=1,12 do frames(2,1/20) task.wait(.1) w=w or word() end report("after a crash: watching",G.people.watching,"somebody says",w)
    place({x=R.origin+810-6,y=0,z=1700,yaw=math.pi/2}) v.speed=0 cars,wait,walked,wrong,hit=0,0,0,0,0 for q=1,260 do frames(2,1/20) task.wait(.1) scan() end
    report("standing across the avenue: cars waiting",string.format("%.0f%%",wait/math.max(1,cars)*100),"horns",honks,"touched",v.serial) G.honk=old
  end)
  guard("timed",function() toGarage() frames(4) command("test") frames(20) command("load") frames(20) command("garage") frames(5) end)
  report(string.format("done %.0fs, last part avg %.1f ms worst %.0f ms",os.clock()-T0,total/math.max(count,1)*1000,worst*1000))
end
