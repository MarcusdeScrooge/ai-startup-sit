-- R109. HOMES ONE WALKS INTO: a house that stands in the open world with a real front door, many rooms, stairs and a garage whose shutters open to
-- the road. No button carries anybody inside: where one stands decides whether he is at home (Walk.inside, asked by Estate three times a second).
-- The model comes from tools/rooms (plan.py): house_X is the outside with every solid box, room_X the inside with its painted light. Places are marks:
-- leaf (the hinge of the front door), door, zoneN/sizeN (the rooms), carN (bays, turned as the car stands), out (where a car starts from, if not from its bay),
-- shutN (shutters), lift, pool, fire, scope, secret (a shelf that is a door), vault, fountain. f.gy: the height of the garage floor.
local Walk={}
local Rooms=require(script.Parent:WaitForChild("Rooms"))
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local pi,sin,cos,abs,min,max,floor,clamp=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.clamp
local function data(f) return Rooms.DATA[f.outer] end
-- far: what stands for the house when it is far away; dim: the dark inside behind the glass while the rooms are not drawn. x,y,z,w,h,d,colour
Walk.SHAPE={
    azur={far=nil,dim={{0,10.8,0,71,21,43}}},isle={far=nil,dim={{0,11.8,0,79,23,43}}}, -- R112: from afar their districts draw them (LunaPark, CoralView)
    cedar={far={{-6,6.6,0,48,13.8,34,0xA9744A},{-6,19.8,0,48,11.8,34,0x9C6840},{-6,26.4,0,53,1.2,40,0x2A2B2F},{31,6.6,.5,26,13.4,25,0xE2DDD2},{31,.4,30,24,.7,34,0x9D9A92}},dim={{-6,6.2,0,46.6,12,32.6},{-6,19.6,0,46.6,11.2,32.6},{31,5.6,.5,24.6,11,23.6}}},
    manor={far={{0,13,-1,53,26.4,35,0xEDEAE2},{0,28.6,-1,55,5,26,0x4A5058},{0,33,-1,55,5,12,0x4A5058},{35.6,6,3.5,19,12,23,0xEDEAE2},{35.6,14.6,3.5,20,4,15,0x4A5058},{0,13.6,20.5,21,1.2,9,0xF7F4EC},{35.6,.4,31,18,.7,32,0x9A6350}},dim={{0,6.4,-1,50.6,12.4,32.6},{0,20,-1,50.6,11.4,32.6},{35.6,5.6,3.5,17.6,11,21.6}}},
    ridge={far={{0,6.6,0,88,13.8,44,0x8E8F8D},{9,20.6,-5,70,12.6,34,0xE4E1DA},{9,20.4,12.2,60,9,.6,0x2A3138},{-26.3,20.4,-3,.6,9,24,0x2A3138},{9,27.3,-3,74,1.2,40,0xF0EEE8},{19,33.6,-7,50,11,30,0xE4E1DA},{12,33.6,8.2,34,8,.6,0x2A3138},{35,24,11,18,33,22,0x8A5A33},{35,25,22.2,13,26,.6,0x2A3138},{19,41.6,-3,56,1.4,44,0xF4F2EC},{-35.5,14.4,-4,16,1.6,28,0x49BFD0}},
        dim={{0,6.4,-.5,86,12.4,42},{9,20.4,-5.2,68.6,12,32.6},{19,33.4,-7.2,48.6,11,28.6},{35,20,16.6,16.4,24,9}}},
    dunehouse={far={{-30,7,-4,32,14,52,0xF4F2EC},{0,7,12,28,14,20,0x39424A},{30,7,-4,32,14,52,0xF4F2EC},{16,20.6,12,60,13,20,0xB08556},{30,20.6,-14,32,13,32,0xF4F2EC},{16,27.8,12.4,65,1.6,26,0xF6F4EE},{30,27.8,-19.5,37,1.6,38,0xF6F4EE},{0,1.2,-18,16,2.4,28,0x4FC4D4},{0,-.2,-22,93,.5,49,0xC2A47C},{0,-.2,28,93,.5,12,0xCFC9BB}},
        dim={{-30,6.2,-4,30.4,12,50.4},{0,6.2,12,27,12,18.6},{30,6.2,-4,30.4,12,50.4},{16,20.4,12,58.6,11.8,18.6},{30,20.4,-14,30.4,11.8,30.4}}},
    montauk={far={{0,12,0,48,24,30,0xF3F1EA},{0,26.4,0,51,5,24,0x7A3A2A},{0,31.4,0,51,5,12,0x7A3A2A},{40,30,-9,20,60,20,0xF1EEE6},{40,41,-9,20.4,14,20.4,0x7A3A2A},{40,66,-9,18.4,10,18.4,0xF1EEE6},{40,71.4,-9,29,1.4,29,0x2A2D30},{40,77,-9,17,10,17,0x39424A},{40,85,-9,18,5,18,0x7A3A2A},{40,89.6,-9,9,5,9,0x7A3A2A},{-53,7,-4,50,14,46,0x7F8A4E},{-82,3.4,-6,14,7,44,0x7F8A4E},{-53,4,-35,48,8,18,0x7F8A4E},{0,11.4,20,31,1.4,10,0x7A3A2A},{-31,-.2,28,94,.5,16,0xB3A58C}},
        dim={{0,5.8,0,46.4,11.4,28.4},{0,18.4,0,46.4,10.6,28.4},{40,6,-9,19,11.8,19},{40,77.2,-9,16,10,16},{-53.5,6,-1.5,43.6,11.6,41.6}}},
    alden={far={{0,13.8,0,56,27.6,44,0xDCCFB4},{0,29.4,0,57.4,3.4,45.4,0xE6DCC6},{24.6,32.4,1.4,7.4,9.6,28.6,0xDCCFB4},{0,3.6,-56.4,57.6,7.4,.8,0xCFC2A4},{-28.4,3.6,-39,.8,7.4,34,0xCFC2A4},{28.4,3.6,-39,.8,7.4,34,0xCFC2A4},{0,-.2,-39,56,.46,34,0xD8CFBC},{0,-.2,29,64,.46,13.6,0xCFC8B8},{-16,5.2,22.2,16.5,10.4,.5,0x3A4048},{8.6,5,22.3,5.2,10,.4,0x1F3A30}},
        dim={{0,6.2,0,54.4,12,42.4},{0,20.4,0,54.4,11.8,42.4},{24.6,32,1.4,5.6,8.4,26.6}}},
    larkin={far={{0,13.8,0,56,27.6,44,0x8F4F3D},{0,28.9,0,57.4,2.6,45.4,0xB9AB92},{24.6,32.4,1.4,7.4,9.6,28.6,0x8F4F3D},{0,3.6,-56.4,57.6,7.4,.8,0x8F4F3D},{-28.4,3.6,-39,.8,7.4,34,0x8F4F3D},{28.4,3.6,-39,.8,7.4,34,0x8F4F3D},{0,-.2,-39,56,.46,34,0xB08A5C},{0,-.2,29,64,.46,13.6,0xA59A8C},{-16,5.2,22.2,16.5,10.4,.5,0x3A4048},{8.6,5,22.3,5.2,10,.4,0x5A1F24}},
        dim={{0,6.2,0,54.4,12,42.4},{0,20.4,0,54.4,11.8,42.4},{24.6,32,1.4,5.6,8.4,26.6}}},
    ashford={far={{0,14.2,-23,77,31,47,0xCDBF9F},{0,35.6,-23,66,10,36,0x4A5058},{0,30.6,-23,80,1.6,50,0xE6DCC6},{0,14,8,26,30,2,0x8E8672},{0,31.4,6,29,3,12,0xE9DFCA},{0,34.6,6,15,3.4,11,0xE1D6BE},{48.4,5.4,-19,19,13,30,0xBFD2D4},{0,-8.6,28,124,15,56.6,0xC3B594},{0,-1,28,122,.5,55,0xD4C29C},{0,-9.6,56.6,17,10.8,.6,0x2A2622},{0,.4,34,16,3,16,0xD9CDB2},{-27,42,-12,4,14,7,0xCDBF9F},{27,42,-12,4,14,7,0xCDBF9F},{-27,42,-36,4,14,7,0xCDBF9F},{27,42,-36,4,14,7,0xCDBF9F}},
        dim={{0,14.4,-23,74.6,28,44.6},{0,-9,8,55,11.6,55}}},
}
function Walk.mark(f,key,room) local d=Rooms.DATA[room and f.room or f.outer] local m=d and d.marks[key] return m and f.base*C(m[1],m[2],m[3])*A(0,m[4] or 0,0),m end
function Walk.inside(f,pos,room) -- in one of its rooms (the terraces are the street)
    local z=f.zones if not z then z={} local d=data(f) for i=1,12 do local a,b=d.marks["zone"..i],d.marks["size"..i] if a then z[#z+1]={a[1],a[2],a[3],b[1]/2,b[2]/2,b[3]/2} end end f.zones=z end
    local p=f.base:PointToObjectSpace(pos) for i,q in ipairs(z) do if abs(p.X-q[1])<q[4] and abs(p.Y-q[2])<q[5] and abs(p.Z-q[3])<q[6] then return true,i end end return false
end
function Walk.bays(f) local t=f.bays if t then return t end t={} f.bays=t for i=1,12 do local cf=Walk.mark(f,"car"..i,true) if cf then local q=cf*A(0,0,0) local look=q.LookVector t[i]={cf=q,p=q.Position,yaw=math.atan2(look.X,-look.Z)} end end return t end
function Walk.garage(f,pos) local g=f.garage local p=f.base:PointToObjectSpace(pos) return g~=nil and p.X>g[1] and p.X<g[3] and p.Z>g[2] and p.Z<g[4] and p.Y>(f.gy or 0)-3 and p.Y<(f.gy or 0)+9 end
function Walk.start(f,pos,k) -- where a car of his begins to drive: at the mark "out", else in its own bay (k) or the one next to him
    local cf=Walk.mark(f,"out",true) if cf then local l=cf.LookVector return cf.Position,math.atan2(l.X,-l.Z) end
    local own=type(k)=="number" and Walk.bays(f)[k] if own and (own.p-pos).Magnitude<90 then return own.p,own.yaw end
    local best,bd for _,b in ipairs(Walk.bays(f)) do local d=(b.p-pos).Magnitude if not bd or d<bd then best,bd=b,d end end if best and bd<60 then return best.p,best.yaw end
end
-- ===================================================================== server: the house as Estate expects a home
-- K: tools(model),money
function Walk.build(K,f)
    local model=Instance.new("Model") model.Name="NYDApartment_"..f.id model.Parent=workspace local T=K.tools(model) local base=f.base local d=data(f)
    Rooms.raise(f.room,base,{parent=model}):SetAttribute("Suite",true)
    local portal=Instance.new("Model") portal.Name="NYDPortal_"..f.id portal.Parent=workspace local O=K.tools(portal).outside() Rooms.raise(f.outer,base,{parent=portal})
    local dm=Walk.mark(f,"door") local door=O.part(C(dm.Position)*(base-base.Position),4,6,.6,0,nil,{alpha=1,ghost=true,soft=true})
    if f.plate then local b=O.part(base*f.plate,5.4,2.3,.24,0x14181E,M.SmoothPlastic) O.sign(b,Enum.NormalId.Back,f.title..(f.price>0 and "\n"..K.money(f.price) or ""),0xF4E9D2,Enum.Font.GothamBold) end
    if f.yard then local gx=f.garage and (f.garage[1]+f.garage[3])/2 or 35 -- the way over the pavement, the board with the price at the hedge
        for _,q in ipairs({{0,6.4,0xB7B2A8},{gx,17,0x9D9A92}}) do O.part(base*C(q[1],-.86,56),q[2],.5,24,q[3],M.Concrete,{soft=true}) O.part(base*C(q[1],-.52,48.4),q[2],.5,4.6,q[3],M.Concrete,{soft=true}) end end
    if d.marks.sign then local s=Walk.mark(f,"sign") O.part(s*C(0,2.4,0),.35,4.8,.35,0x2A2320,M.Wood) O.part(s*C(2.2,4.5,0),4.8,.3,.3,0x2A2320,M.Wood) for _,q in ipairs({-1,1}) do O.part(s*C(2.4+q*1.6,4.1,0),.08,.6,.08,0x1A1A1A,M.Metal,{ghost=true}) end
        local board=O.part(s*C(2.4,2.9,0),4.2,2.1,.22,0xF4EFE4,M.Wood) for _,n in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do O.sign(board,n,f.title..(f.price>0 and "\n"..K.money(f.price) or ""),0x27433C,Enum.Font.GothamBold) end end
    local pm,ps=Walk.mark(f,"pool"),d.marks.poolsize if pm then local w=O.part(pm,ps[1],ps[2],ps[3],0x4FC4D4,M.Glass,{alpha=.42,ghost=true,soft=true}) w.Reflectance=.12 w.Name="PoolWater" end
    local vm=Walk.mark(f,"vault",true) local vault if vm then local p=T.part(vm,1,1,1,0,nil,{alpha=1,ghost=true,soft=true}) vault=T.prompt(p,f.isle and "Забрать доход острова" or "Забрать доход семьи",f.isle and "Сейф" or "Семейный сейф",{key=Enum.KeyCode.E,dist=8}) end
    for i=1,48 do local cf=Walk.mark(f,"seat"..i,true) if not cf then break end K.seat(T,cf) end
    for i=1,16 do for _,k in ipairs({"bench","stool"}) do local cf=Walk.mark(f,k..i,k=="stool") if cf then K.seat(k=="stool" and T or O,cf) end end end if not f.garage then K.carGate(O,f.gate,4) end
    local show local fm=Walk.mark(f,"fire") if fm then local p=O.part(fm,1,1,1,0,nil,{alpha=1,ghost=true,soft=true}) show=f.isle and O.prompt(p,"Салют над островом","Для всего города",{key=Enum.KeyCode.G,dist=13}) or nil local flame=Instance.new("Fire") flame.Size=5 flame.Heat=7 flame.Parent=p end
    local lm=Walk.mark(f,"lift",true) or base*C(-42.6,3.4,2) local lift=T.part(lm,1,1,1,0,nil,{alpha=1,ghost=true,soft=true})
    local down=T.prompt(lift,f.isle and "Аэротакси к машинам" or f.garage and "Все ваши машины" or "Спуститься в паркинг",f.isle and "Терминал на REDWATER" or f.garage and "Нижний гараж" or "Ваши машины",{key=Enum.KeyCode.E,dist=9}) local leave=T.prompt(lift,"Выйти","",{key=Enum.KeyCode.G,dist=1}) leave.Enabled=false
    local decks=require(script.Parent:WaitForChild("Copter")).decks local roof=decks[f.id] and T.prompt(T.part(lm*C(.6,0,0),1,1,1,0,nil,{alpha=1,ghost=true,soft=true}),"Выйти к вертолёту","Площадка у дома",{key=Enum.KeyCode.R,dist=9,offset=Vector2.new(0,76)}) or nil
    local function eye(key) local cf=Walk.mark(f,key,true) return cf and C(cf.Position)*(base-base.Position) end
    local tower local cm=Walk.mark(f,"climb",true) if cm then local function p(key,a,b,k) return T.prompt(T.part(Walk.mark(f,key,true),1,1,1,0,nil,{alpha=1,ghost=true,soft=true}),a,b,{key=k,dist=7}) end tower={up=p("climb","Подняться к фонарю","Лифт маяка",Enum.KeyCode.E),down=p("descend","Спуститься","Лифт маяка",Enum.KeyCode.E),colour=p("colour","Сменить цвет луча","Его видит весь город",Enum.KeyCode.G),top=eye("top"),foot=eye("climbed")} end -- R166
    return {tower=tower,vault=vault,show=show,roof=roof,model=model,door=door,leave=leave,down=down,inside=eye("in"),byLift=eye("bylift") or C(lm.Position)*(base-base.Position)*C(3,0,0),porch=C(dm.Position)*(base-base.Position)*C(0,0,2),furnish=function() end}
end
-- ===================================================================== the device
-- c: G,R,player,street,Park (LunaPark),say,owned(id),net() -> EstateNet,car() -> the car he drives or nil,carKind
function Walk.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street local K={homes={}} local part=c.Park.part local top=Instance.new("Folder") top.Name="NYDWalkin" top.Parent=workspace K.top=top
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
    for _,f in ipairs(R.flats) do if f.walk then
        local h={f=f,open=0,shut=0} K.homes[#K.homes+1]=h local d=data(f) local base=f.base
        for _,s in ipairs(d.solids) do local r=s.r local cf=base*C(s.p[1],s.p[2],s.p[3],r[1],r[2],r[3],r[4],r[5],r[6],r[7],r[8],r[9]) local e=abs(r[4])*s.s[1]/2+abs(r[5])*s.s[2]/2+abs(r[6])*s.s[3]/2 local lo,hi=s.p[2]-e,s.p[2]+e local on=false for _,L in ipairs(f.levels or {0}) do if hi>L+1.2 and lo<L+(f.levels and 3.4 or 8) then on=true end end if f.yard and base.Y+hi<=1.12 and base.Y+hi>.6 and s.s[1]>3 and s.s[3]>3 then R.space.add(cf,V(s.s[1],s.s[2],s.s[3]),M.Concrete) elseif on and s.s[1]*s.s[3]>.2 then R.space.add(cf,V(s.s[1],s.s[2],s.s[3]),M.Concrete,nil,nil,true) end end
        local l,q=d.marks.leaf,d.marks.leafsize local w,t=q and q[1] or 4.4,q and q[2] or 8.8 local fo=Instance.new("Folder") fo.Name=f.id fo.Parent=top h.fo=fo
        h.hinge=base*C(l[1],l[2],l[3])*A(0,l[4] or 0,0) h.w,h.t=w,t h.door={} local f0=h.hinge*C(w/2,t/2,0) local tone=f.leaf or 0x7A4A2C
        local function on(p) h.door[#h.door+1]={p=p,rel=f0:ToObjectSpace(p.CFrame)} return p end h.leaf=on(part(fo,f0,V(w-.1,t-.1,.34),tone,M.WoodPlanks)) h.leaf.CanCollide=true h.leaf.Name="Leaf" for _,s in ipairs({-1,1}) do on(part(fo,f0*C(w/2-.7,0,s*.34),V(.22,t*.42,.22),0xC9A052,M.Metal)) for i=-1,1 do on(part(fo,f0*C(-.3,i*t*.29,s*.2),V(w*.62,t*.2,.06),tone,M.Wood)) end end
        -- shutters of the garage: slats that run up under the ceiling
        h.shutters={} for i=1,6 do local m,sz=d.marks["shut"..i],d.marks["shutsize"..i] if m then local sh={at=base*C(m[1],m[2],m[3]),w=sz[1],h=sz[2],p={}} for k=0,4 do local p=part(fo,sh.at*C(0,-sz[2]/2+sz[2]*(k+.5)/5,0),V(sz[1],sz[2]/5-.08,.4),f.shutter and (k%2==0 and f.shutter or f.shutter+0x060403) or k%2==0 and 0x3A4048 or 0x434A53,f.shutter and M.Wood or M.Metal) p.CanCollide=true p.Name="Shutter" sh.p[#sh.p+1]=p end h.shutters[#h.shutters+1]=sh end end
        -- the shelf that is a door: it steps back and slides behind its neighbour
        local sm,ss=d.marks.secret,d.marks.secretsize if sm then local at=base*C(sm[1],sm[2],sm[3]+1) h.case={at=at,k=0,p={},w=ss[1]} local bar=part(fo,at*C(ss[1]/2,ss[2]/2,-.1),V(ss[1]-.1,ss[2]-.1,1.1),0x2A1810,M.Wood,{alpha=1}) bar.CanCollide=true bar.Name="Case" h.case.bar=bar h.case.p[1]={p=bar,rel=at:ToObjectSpace(bar.CFrame)}
            local grip=part(fo,base*C(sm[1]+ss[1]+.8,4.4,sm[3]+2.2),V(1,1,1),0,nil,{alpha=1}) local q=Instance.new("ProximityPrompt") q.Name="SecretBook" q.ActionText="Потянуть книгу" q.ObjectText="Одна стоит не по порядку" q.MaxActivationDistance=5.5 q.HoldDuration=.6 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=grip h.case.grip=grip h.case.prompt=q q.Triggered:Connect(function() K.reveal(h) end) end
        h.list={} for _,sh in ipairs(h.shutters) do R.space.add(sh.at,V(sh.w,sh.h,.8),M.Concrete,nil,h.list,true) end
    end end
    local function mine(f) return f.price==0 or c.owned(f.id) end K.mine=mine
    function K.reveal(h) local s=h.case if not s then return end s.till=os.clock()+14 if not s.told then s.told=true c.say("ТАЙНАЯ КОМНАТА","ШКАФ БЫЛ ДВЕРЬЮ",3) end end
    local function slide(h,dt,pos) local s=h.case if not s then return end if not s.dressed then K.dressCase(h) end local now=os.clock() local near=(pos-(s.at*C(s.w/2,3,0)).Position).Magnitude if s.till and near<13 then s.till=max(s.till,now+4) end local want=s.till and now<s.till and 1 or 0 if s.k==want then return end s.k=want>s.k and min(1,s.k+dt*.62) or max(0,s.k-dt*.62)
        local a,b=clamp(s.k*3.2,0,1),clamp((s.k-.3)/.7,0,1) b=b*b*(3-2*b) local cf=s.at*C(b*(s.w+.2),0,-1.7*a) for _,q in ipairs(s.p) do q.p.CFrame=cf*q.rel end s.bar.CanCollide=s.k<.7 s.prompt.Enabled=want==0 end
    function K.dressCase(h) local s=h.case local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild("case_ash") if not src then return end local m=Instance.new("Model") m.Name="CaseModel" if c.Rooms.dress(m,src,s.at)==0 then return end s.dressed=true m.Parent=h.fo for _,p in ipairs(m:GetChildren()) do s.p[#s.p+1]={p=p,rel=s.at:ToObjectSpace(p.CFrame)} end end
    -- far away: a few boxes; between far and near: the shell of the house with darkness behind its glass
    local stand,shade={},{} local function boxes(f,list,name) local fo=Instance.new("Folder") fo.Name=name..f.id for _,q in ipairs(list or {}) do part(fo,f.base*C(q[1],q[2],q[3]),V(q[4],q[5],q[6]),q[7] or 0x262A2E,M.SmoothPlastic) end return fo end
    local function put(t,id,key,on) local f=R.flatBy[id] local s=f and f.walk and Walk.SHAPE[id] if not s or not s[key] then return false end if on and not t[id] then t[id]=boxes(f,s[key],key=="far" and "Far_" or "Dim_") end local q=t[id] if q and (q.Parent~=nil)~=on then q.Parent=on and top or nil end return true end
    local old=G.farHouse function G.farHouse(id,on) if not put(stand,id,"far",on) and old then old(id,on) end end
    function K.dim(id,on) put(shade,id,"dim",on) end
    local function wanted() return (player:GetAttribute("Wanted") or 0)>0 end
    local function door(h,k) h.open=k local s=k*k*(3-2*k) local cf=h.hinge*A(0,1.52*s,0)*C(h.w/2,h.t/2,0) for _,q in ipairs(h.door) do q.p.CFrame=cf*q.rel end h.leaf.CanCollide=k<.2 end K.door=door
    local function shut(h,k) -- 0 closed, 1 open
        local was=h.shut h.shut=k for _,s in ipairs(h.shutters) do for i,p in ipairs(s.p) do local y=-s.h/2+s.h*(i-.5)/5+s.h*k local over=y-(s.h/2-s.h/10) if over>0 then p.CFrame=s.at*C(0,s.h/2+.5,-over)*A(pi/2,0,0) else p.CFrame=s.at*C(0,y,0) end p.CanCollide=k<.35 end end
        local free=k>.5 if free~=(was>.5) then if free then R.space.clear(h.list) table.clear(h.list) else for _,s in ipairs(h.shutters) do R.space.add(s.at,V(s.w,s.h,.8),M.Concrete,nil,h.list,true) end end end
    end K.shut=shut
    function K.near(pos,reach) local best,bd for _,h in ipairs(K.homes) do local d=(h.f.base.Position-pos).Magnitude if d<(reach or 1e9) and (not bd or d<bd) then best,bd=h,d end end return best,bd end
    -- what the driver is offered in his own garage; the car stays on the place where he left it
    function K.offer(x,y,z)
        if player:GetAttribute("OnFoot") then return end local h=K.near(V(x,y,z),160) if not h or not h.f.garage or not Walk.garage(h.f,V(x,y+1,z)) or not mine(h.f) then return end
        return "🅿  ПОСТАВИТЬ В ГАРАЖ  •  "..h.f.title,function() local best,bd for k,b in ipairs(Walk.bays(h.f)) do local d=(b.p-V(x,y,z)).Magnitude if not bd or d<bd then best,bd=k,d end end if best and G.garage and c.Motors[c.model()] and c.Motors[c.model()].owned then G.garage.put(h.f.id,#Walk.bays(h.f),best,c.Motors[c.model()].id) table.clear(G.garage.fresh) end c.net():FireServer("stow",h.f.id) end
    end
    -- R115: the camera of the driver stays under the ceiling and behind the walls of the garage
    function K.camera(from,pos,car) from=V(car.x,(car.y or 0)+3.7,car.z) local h=K.near(from,170) if not h or not h.f.garage then return pos end local f=h.f local g=f.garage local p=f.base:PointToObjectSpace(from) if p.X<g[1]-8 or p.X>g[3]+8 or p.Z<g[2]-8 or p.Z>g[4]+14 or p.Y<(f.gy or 0)-3 or p.Y>(f.gy or 0)+11 then return pos end
        if not h.look then local a,b=workspace:FindFirstChild("NYDPortal_"..f.id),workspace:FindFirstChild("NYDApartment_"..f.id) if not a or not b then return pos end h.look=RaycastParams.new() h.look.FilterType=Enum.RaycastFilterType.Include h.look.FilterDescendantsInstances={a,b,h.fo} h.look.RespectCanCollide=false end
        local top=(f.gy or 0)+(f.high or 9.6) local d=pos-from local q=f.base:PointToObjectSpace(pos) if q.Y>top and p.Y<top then d=d*((top-p.Y)/(q.Y-p.Y)) end local hit=workspace:Raycast(from,d,h.look) if hit then d=d.Unit*max(1.2,hit.Distance-1) end return from+d
    end
    -- cars that stand in the garages: his own (first where he left them, then the dearest), two of the house for a visitor
    local demo function K.cars(want,pos,list)
        local driven=not player:GetAttribute("NoCar") and player:GetAttribute("NYDOwnDriving") or nil
        for _,h in ipairs(K.homes) do local f=h.f if (f.base.Position-pos).Magnitude<(G.quality<=2 and 210 or 340) then
            local own=mine(f) local bays=Walk.bays(f) local q={}
            if own then q=G.garage and G.garage.arrange(f.id,#bays,list) or {} local at=driven and c.car() -- R116: the place of the car he drives stays free; into whichever place he drives, the car there goes down
                for k,i in pairs(q) do if c.Motors[i].id==driven or at and (bays[k].p-V(at.x,at.y or 0,at.z)).Magnitude<10.5 then q[k]=nil end end
            else if not demo then demo={} for _,id in ipairs({"spectra","serafina"}) do for i,m in ipairs(c.Motors) do if m.id==id then demo[#demo+1]=i end end end end q[2]=demo[1] q[4]=#bays>3 and demo[2] or nil end
            for n,s in ipairs(f.spots or {}) do -- R166: a turning plate behind the glass: a car that has no place in the garage, else the last one of it; a visitor sees one of the house
                local i if own then local used={} for _,x in pairs(q) do used[x]=true end for _,x in ipairs(list) do if not used[x] and c.Motors[x].id~=driven then i=x break end end if not i then for k=#bays,1,-1 do if q[k] then i=q[k] q[k]=nil break end end end else i=demo[1] q[2]=demo[2] q[4]=nil end
                if i then want["plate_"..f.id..n]={i=i,cf=f.base*C(s.x,s.y,s.z)*A(0,.6+n,0),spin=true,mine=own} end end
            for k,i in pairs(q) do local b=bays[k] if b then want[(own and "villa_" or "guest_")..f.id..k]={i=i,cf=b.cf*C(0,.08,0),mine=own} end end
        end end
    end
    -- at the door: to look at it, to buy it, or, for its owner, to make it the home he starts from
    local function signs(h) local f=h.f local own=mine(f) local q=h.prompts if not q then local m=workspace:FindFirstChild("NYDPortal_"..f.id) if not m then return end q={} for _,x in ipairs(m:GetDescendants()) do if x:IsA("ProximityPrompt") then q[#q+1]=x end end if #q==0 then return end h.prompts=q end
        for _,x in ipairs(q) do local e=x.KeyboardKeyCode==Enum.KeyCode.E local on if e then on=own and player:GetAttribute("Home")~=f.id or not own and player:GetAttribute("Viewing")~=f.id local text=own and "Жить здесь" or "Осмотреть дом" if x.ActionText~=text then x.ActionText=text end else on=not own end if x.Enabled~=on then x.Enabled=on end end
    end K.signs=signs
    for _,h in ipairs(K.homes) do local cf=Walk.mark(h.f,"scope") if cf then local p=part(top,C(cf.Position),V(1,1,1),0,nil,{alpha=1}) local q=Instance.new("ProximityPrompt") q.Name="HomeScope" q.ActionText="Смотреть на город" q.ObjectText="Подзорная труба" q.MaxActivationDistance=7 q.HoldDuration=.15 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=p h.scope=p q.Triggered:Connect(function() if G.hills and G.hills.gaze then G.hills.gaze(p) end end) end end
    function K.tick(dt)
        local ch=player.Character local root=ch and ch:FindFirstChild("HumanoidRootPart") local foot=player:GetAttribute("OnFoot")==true local car=c.car() local pos=foot and root and root.Position or car and V(car.x,car.y or 0,car.z) if not pos then return end
        for _,h in ipairs(K.homes) do local f=h.f local d=(f.base.Position-pos).Magnitude if d<220 then
            signs(h) local wanted_=wanted() local own=mine(f) or player:GetAttribute("Viewing")==f.id and not wanted_ local p=f.base:PointToObjectSpace(pos) local at=h.hinge.Position local close=foot and ((pos-at)*V(1,0,1)).Magnitude<12 and abs(pos.Y-at.Y)<9 local inside=foot and Walk.inside(f,pos)
            local want=close and (own or inside) and 1 or 0 if h.open~=want then door(h,want>h.open and min(1,h.open+dt*1.9) or max(0,h.open-dt*1.5)) end
            if h.case then slide(h,dt,pos) end local g=f.garage local up=0 if g and #h.shutters>0 then local x=clamp(p.X,g[1],g[3]) local z=clamp(p.Z,foot and g[4]-8 or g[2],g[4]+(foot and 7 or 34)) local free=own or not foot and Walk.garage(f,pos) if free and (p.X-x)^2+(p.Z-z)^2<(foot and 5 or 12)^2 and p.Y>(f.gy or 0)-4 and p.Y<(f.gy or 0)+9 then up=1 end if h.shut~=up then shut(h,up>h.shut and min(1,h.shut+dt*.85) or max(0,h.shut-dt*.6)) end end
            if inside and not street.scripted then local cam=workspace.CurrentCamera local head=pos+V(0,1.6,0) local q=cam.CFrame.Position-head if q.Magnitude>1 and cam.CameraType==Enum.CameraType.Custom then if not h.rp then local m=workspace:FindFirstChild("NYDPortal_"..f.id) if m then h.rp=RaycastParams.new() h.rp.FilterType=Enum.RaycastFilterType.Include h.rp.FilterDescendantsInstances={m,h.fo} h.rp.RespectCanCollide=true end end local hit=h.rp and workspace:Raycast(head,q,h.rp) if hit then cam.CFrame=CFrame.new(head+q.Unit*max(.6,hit.Distance-.45))*cam.CFrame.Rotation end end end
        end end
    end
    return K
end
return Walk
