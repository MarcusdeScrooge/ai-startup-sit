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
  guard("garage",function()
    frames(3) VIEW=Vector2.new(844,390) frames(20)
    local names={}
    for i=1,#Motors do if not Motors[i].hidden then index=i paint=Motors[i].color spawn() frames(6) names[#names+1]=Motors[i].name..(rig.kit and rig.kit.v3 and "" or "(NO KIT)") end end
    report("garage cars",table.concat(names,", "))
    for _,k in ipairs({"paint3","rims","soft","soft","effects","effects","stats","stats","zoom","traffic","traffic","cityNext","cityPrev","mode","mode","bay","bay","tune","credits","credits","tune"}) do command(k) frames(2) end
    for i=1,#R.places do command("cityNext") frames(2) end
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
  local function wait_(s) for _=1,math.ceil(s*10) do frames(2) task.wait(.1) end end
  local function near(p) local c=player.Character c:PivotTo(CFrame.new(p+Vector3.new(0,3,0))) end
  guard("economy",function()
    report("wallet",player:GetAttribute("Cash"),"owned",#(player:GetAttribute("Owned") or ""),"wanted",player:GetAttribute("Wanted"))
    index=1 spawn() place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi}) wait_(.6)
    local before=player:GetAttribute("Cash")
    for run_=1,5 do
      G.work() wait_(.8)
      if not G.job then report("job not given") break end
      for leg=1,2 do
        local j=G.job if not j then break end
        report("job",run_,"stage",j.stage,j.title,j.street,math.floor(j.x-R.origin),math.floor(j.z),"pay",j.pay,"time",j.ends and math.floor(j.ends-os.clock()) or "-")
        
        place({x=j.x,y=j.y,z=j.z,yaw=0}) v.speed=0 wait_(1.6)
        if leg==2 then local w0=os.clock() while G.job==j and os.clock()-w0<14 do wait_(.4) end report('paid after',string.format('%.1f',os.clock()-w0+1.6),'s at the marker') end
      end
      wait_(.5) report("cash",player:GetAttribute("Cash"),"job now",G.job and G.job.title or "none")
      if G.job then G.work() wait_(1.6) end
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
    player:SetAttribute("Wanted",4) wait_(6) report("cop cars",#street.cops) player:SetAttribute("Wanted",0) wait_(1)
  end)
  guard("timed",function() command("garage") frames(4) command("race") frames(2) command("start") frames(60) command("garage") frames(5) command("free") command("test") frames(20) command("load") frames(20) command("garage") frames(5) end)
  report(string.format("done %.0fs, last part avg %.1f ms worst %.0f ms",os.clock()-T0,total/math.max(count,1)*1000,worst*1000))
end
