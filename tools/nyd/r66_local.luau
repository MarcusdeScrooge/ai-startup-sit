-- Targeted deterministic checks. Does not emulate Roblox replication, rendering or streaming.
local fs=require("@lune/fs")
local r=require("@lune/roblox")
local lu=require("@lune/luau")
local serde=require("@lune/serde")
local env={math=math,table=table,string=string,type=type,typeof=typeof,tonumber=tonumber,tostring=tostring,ipairs=ipairs,pairs=pairs,setmetatable=setmetatable,bit32=bit32,assert=assert,print=print,os=os,pcall=pcall}
for _,k in {"CFrame","Vector3","Vector2","Color3","UDim","UDim2","Instance","Enum","ColorSequence","ColorSequenceKeypoint","NumberSequence","NumberRange"} do env[k]=r[k] end
local function read(n)
    local src=fs.readFile("src_r55/"..n..".lua")
    if n=="Cabin" then
        src=src:gsub('local Data=require%b()','local Data=CabinData'):gsub('local Works=require%b()','local Works={}')
        src=src:gsub("return Cabin%s*$","Cabin.testFaces=SOURCE_PANEL Cabin.testStyles=sourceFace return Cabin")
    end
    return lu.load(src,{environment=env,injectGlobals=false,debugName=n})()
end
local D,P,M=read("Dynamics"),read("Cops"),read("Motors")
env.CabinData=read("CabinData")
local H=read("Cabin")
local V=r.Vector3.new
local function run(m,code)
    local v=D.start({x=0,y=0,z=0,yaw=0})
    D.patrolState(v,code)
    local road={near=function()return nil end}
    for _=1,360 do D.step(road,m,v,1,0,false,1/120) end
    return v
end
local lf=P.vehicleHit(0,V(-1,-.47,-.66),false)
local rf=P.vehicleHit(0,V(1,-.47,-.66),false)
local motor=0
for i=1,4 do motor=P.vehicleHit(motor,V(.2,.07,-1),false) end
local total=0
for _,m in ipairs(M) do
    local ok=run(m,0) local bad=run(m,motor)
    local l=run(m,lf) local right=run(m,rf)
    assert(ok.speed>bad.speed and bad.speed>0 and l.speed<ok.speed,m.name)
    assert(l.x<0 and right.x>0 and math.abs(l.x+right.x)<.01)
    assert(l.serial==0 and l.hit==nil)
    D.patrolState(l,nil) assert(l.ballistic==nil)
    if total==0 then print(string.format("%s after 3s: %.2f, motor x4 %.2f, flat %.2f; side drift %.2f studs",m.name,ok.speed,bad.speed,l.speed,l.x)) end
    total+=1
end
print("physics across fleet",total)
for i,p in {V(-1,-.4,-.62),V(-1,-.4,.62),V(1,-.4,-.62),V(1,-.4,.62)} do
    local code,kind,w=P.vehicleHit(0,p,false)
    assert(w==i and kind=="tyre")
    local v={} D.patrolState(v,P.vehicleHit(code,p,false)) assert(v.ballistic.count==1 and v.ballistic.hits==2)
end
local function kind(q,mid) local _,k=P.vehicleHit(0,q,mid) return k end
assert(kind(V(.4,0,1),true)=="motor" and kind(V(.4,0,-1),true)=="body")
assert(kind(V(1,.35,0),true)=="glass")
for stars=1,5 do
    for _,foot in {true,false} do
        assert(not P.mayFire(stars,foot,false,false,false,20,false))
        assert(not P.mayFire(stars,foot,false,false,true,20,true))
        assert(not P.mayFire(stars,foot,true,true,true,15,false))
        assert(P.mayFire(stars,foot,true,false,true,52,false)==(stars>=3))
        assert(not P.mayFire(stars,foot,false,false,true,155,false))
    end
end
assert(P.accuracy(20,5,true,4,2,false)>P.accuracy(85,75,true,4,2,false))
math.randomseed(724)
local squad={}
for i=1,6 do squad[i]={slot=i,arm=true,fire=0} end
local first,shots=nil,0
for tick=1,90 do
    local t=tick*.15
    local active=0
    for _,a in ipairs(squad) do
        local hot=t<5 or t>7
        if P.trigger(a,squad,t,hot,3) then
            first=first or t
            assert(hot and (t<5 or t>7.72))
            shots+=1
        end
        if (a.turn or 0)>t then active+=1 end
    end
    assert(active<=2)
end
assert(first>=.74 and shots>4)
print("server target gates and burst timing",shots,"first",first)
local function panelDump(p)
    local out={}
    for _,g in p:GetChildren() do
        if g:IsA("GuiObject") then
            local c=g:IsA("TextLabel") and g.TextColor3 or g.BackgroundColor3
            local function get(n,def)local ok,res=pcall(function()return g[n]end) if ok and res~=nil then return res end return def end
            local function u(v)return {v.X.Scale,v.X.Offset,v.Y.Scale,v.Y.Offset}end
            local st=g:FindFirstChildOfClass("UIStroke")
            local cc=g:FindFirstChildOfClass("UICorner")
            local data={n=g.Name,pos=u(g.Position),size=u(g.Size),a={g.AnchorPoint.X,g.AnchorPoint.Y},rot=get("Rotation",0),color={c.R,c.G,c.B},
                text=get("Text",""),font=get("TextSize",0),alpha=1-(st and 0 or g:IsA("TextLabel") and 0 or get("BackgroundTransparency",0)),stroke=st and st.Thickness or 0,
                round=cc and (cc.CornerRadius.Scale>0 and 900 or cc.CornerRadius.Offset) or 0,children=panelDump(g),z=get("ZIndex",1)}
            if get("Visible",true) then table.insert(out,data) end
        end
    end
    return out
end
local plots={}
local drive={speed=128.1,rpm=.82,gear=4,throttle=.78,temp=.17}
local state=H.readout({},drive,M[1],true,false)
assert(state.gear=="4" and state.digits=="128" and state.light)
for _,data in {{0,"N"},{-11,"R"},{24,"3"}} do
    local v={speed=data[1],gear=3,rpm=.4,ballistic={count=1,motor=0,loss=.07}}
    local s=H.readout({},v,M[1],false,false)
    assert(s.gear==data[2] and s.warning=="TYRE")
end
local function fresh()return r.Instance.new("SurfaceGui")end
local function capture(g,name,w,h)
    plots[name]={w=w,h=h,nodes=panelDump(g)}
end
local seen={}
for _,m in M do
    if type(m)~="table" or not m.asset then continue end
    local d=H.testFaces[m.asset]
    if not d or seen[m.asset] then continue end
    seen[m.asset]=true
    for _,f in d.faces do
        local w,h=math.max(128,math.floor(f.s[1]*720)),math.max(78,math.floor(f.s[2]*720))
        local g=fresh()
        local draw=H.testStyles[f.style](g,w,h,m)
        local hand=g:FindFirstChild("Needle",true)
        draw(H.readout({}, {speed=0,rpm=.105},m,false,false))
        local angle=hand and hand.Rotation
        draw(state)
        if hand then assert(angle~=hand.Rotation)end
        local speed=g:FindFirstChild("Speed",true)
        if speed then assert(speed.Text=="128")end
        capture(g,f.name,w,h)
    end
end
local count=0 for _ in seen do count+=1 end
assert(count==5,"source panels "..count)
for _,m in ipairs(M)do
    local d=env.CabinData[m.id]
    if not d or not d.faces then continue end
    if d.faces.panel then
        local w,h=math.floor(d.faces.panel.w*460),math.floor(d.faces.panel.h*460)
        local g=fresh()
        local draw=(H.FACE[d.dial] or H.FACE.sport)(g,w,h,m,d)
        draw(state)
        capture(g,m.id,w,h)
    end
    if d.faces.screen then
        local g=fresh() local w,h=math.floor(d.faces.screen.w*460),math.floor(d.faces.screen.h*460)
        local draw=H.screen(g,w,h,d,d.screen)
        state.clock="21:03" state.track="" state.played=0 state.beat=0
        draw(state)
        local pg=g:FindFirstChild("DriveMonitor")
        if pg then
            assert(pg.Visible)
            capture(g,m.id.."_screen",w,h)
            state.playing=true draw(state) assert(not pg.Visible)
            state.warning="TYRE" draw(state) assert(pg.Visible)
            state.playing=false state.warning=""
        end
    end
end
fs.writeFile(".tools/faces.json",serde.encode("json",plots))
print("all dashboard checks passed")
