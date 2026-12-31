-- R155. RIVERDALE: the quiet rich end of the island, west of the park between the prison and the hills. Mansions of brick, stone and timber behind
-- hedges along RIVERSIDE AVENUE and PALISADE AVENUE. Eight of them have a garage house behind them with something rare in it: these are the
-- places of THE LIST (module Port). Houses: tools/rooms/boroughs.py; everything that comes and goes: module Quarter.
local Quarter=require(script.Parent:WaitForChild("Quarter"))
local P=Quarter.plan({DATA=require(script.Parent:WaitForChild("BoroughData"))})
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,abs,min,max=math.pi,math.abs,math.min,math.max
P.SIZE={tudor={72,46},manor={102,54},manor2={102,54},stone={80,48},stone2={80,48},carriage={52,38}}
P.LAND={-3960,-1780,-3230,600}
P.LANES={} P.GARAGES={} P.WALKS={}
local Y=-.24
local KERB=17.5+8.4 -- from the middle of a street to the far edge of its pavement
-- a street front: turn 1 looks east, 3 west; street: its x; from a to b; which gaps between two houses hold a garage house
local function side(turn,street,a,b,list,garages,set_)
    local s=turn==1 and -1 or 1 local line=street+s*(KERB+(set_ or 36)) local n0=#P.HOUSES P.row(turn,line,a,b,list) local gates={}
    for i=1,#list do local h=P.HOUSES[n0+i] local w=P.SIZE[h.kind][1]
        P.WALKS[#P.WALKS+1]={street+s*(KERB-.2),h.z,line+s*2} gates[#gates+1]={h.z,4.4}
        local q=P.HOUSES[n0+i+1] if i<#list and q then local z=((h.z+w/2)+(q.z-P.SIZE[q.kind][1]/2))/2
            if garages[i] then local x=line+s*88 local g=P.set("carriage",x,z,turn) P.GARAGES[#P.GARAGES+1]={id=#P.GARAGES+1,h=g,x=x,z=z,turn=turn,street=street+s*10,house=h}
                P.LANES[#P.LANES+1]={street+s*17.3,x-s*16,z,7} gates[#gates+1]={z,9}
            elseif set_==nil or set_>30 then P.LANES[#P.LANES+1]={street+s*17.3,line+s*26,z,6} gates[#gates+1]={z,8} end end
    end
    table.sort(gates,function(p,q) return p[1]<q[1] end) local at=a-14 P.HEDGES=P.HEDGES or {} local x=street+s*(KERB+3)
    for _,g in ipairs(gates) do if g[1]-g[2]-at>5 then P.HEDGES[#P.HEDGES+1]={x,at,g[1]-g[2]} end at=g[1]+g[2] end if b+14-at>5 then P.HEDGES[#P.HEDGES+1]={x,at,b+14} end
end
side(1,-3760,-1742,-150,{"tudor","manor","stone","manor2","tudor","stone2","manor","tudor","stone","manor2"},{[1]=true,[3]=true,[5]=true,[7]=true,[9]=true})
side(3,-3760,-1742,-934,{"stone","tudor","manor2","stone2","tudor"},{}) side(3,-3760,-826,564,{"manor","tudor","stone","manor2","tudor","stone2","manor","tudor"},{})
side(1,-3428,-1742,-934,{"tudor","stone2","manor","tudor","stone"},{}) side(1,-3428,-826,564,{"stone","manor2","tudor","stone2","manor","tudor","stone","tudor"},{})
side(3,-3428,-1742,-742,{"manor2","tudor","stone","manor","tudor","stone2"},{[2]=true,[5]=true}) side(3,-3428,-654,560,{"manor2","tudor","stone","manor","tudor","stone2","manor","tudor"},{[3]=true}) -- R158: W 79 STREET comes in between
for _,h in ipairs(P.HOUSES) do h.cf=C(0,Y,0)*h.cf end
for _,g in ipairs(P.GARAGES) do local m=P.DATA.carriage.marks g.cf=g.h.cf
    g.car=g.cf*C(m.car[1],0,m.car[3])*A(0,pi,0) g.pad=(g.cf*C(m.pad[1],m.pad[2],m.pad[3])).Position g.door=g.cf*C(m.door[1],m.door[2],m.door[3]) g.front=(g.cf*C(0,3,34)).Position end -- the car looks out of the door
-- does something of ours stand there (for whoever plants trees)
local boxes={} for _,h in ipairs(P.HOUSES) do local s=P.SIZE[h.kind] local a,b=s[1]/2+9,s[2]/2+9 if h.turn%2==1 then a,b=b,a end boxes[#boxes+1]={h.x-a,h.z-b,h.x+a,h.z+b} end
for _,l in ipairs(P.LANES) do boxes[#boxes+1]={min(l[1],l[2])-2,l[3]-l[4]-6,max(l[1],l[2])+2,l[3]+l[4]+6} end for _,w in ipairs(P.WALKS) do boxes[#boxes+1]={min(w[1],w[3]),w[2]-7,max(w[1],w[3]),w[2]+7} end
for _,g in ipairs(P.GARAGES) do local s=g.turn==1 and 1 or -1 boxes[#boxes+1]={min(g.x,g.x+s*52),g.z-30,max(g.x,g.x+s*52),g.z+30} end
function P.free(x,z)
    if x<P.LAND[1] or x>P.LAND[3] or z<P.LAND[2] or z>P.LAND[4] then return true end
    for _,b in ipairs(boxes) do if x>b[1] and x<b[3] and z>b[2] and z<b[4] then return false end end
    return (math.floor(x)*7+math.floor(z)*13)%5<2 and abs(abs(x+3594)-138)>7 and abs(x+3795)>8 and abs(x+3393)>8 -- a garden, not a wood; the hedges stay free
end
-- kinds: Drive, Path, Yard (flat), Hedge, House (walls)
function P.deck(emit)
    for _,l in ipairs(P.LANES) do emit("Drive",C((l[1]+l[2])/2,-1.04,l[3]),V(abs(l[2]-l[1]),2,l[4]*2)) end
    for _,w in ipairs(P.WALKS) do emit("Path",C((w[1]+w[3])/2,-1.1,w[2]),V(abs(w[3]-w[1]),2,5)) end
    for _,h in ipairs(P.HEDGES) do emit("Hedge",C(h[1],1.2,(h[2]+h[3])/2),V(2.8,3.4,h[3]-h[2])) end
    for _,g in ipairs(P.GARAGES) do emit("Yard",g.cf*C(0,-1.02,25),V(48,2,17)) emit("Yard",g.cf*C(0,-.87,0),V(46.4,2,34)) end
    Quarter.solids(P,emit)
end
-- c: G,R,Park,Rooms,breathe()
function P.client(c)
    local M=Enum.Material local O=C(c.R.origin,0,0) local part=c.Park.part
    local K=Quarter.client({G=c.G,R=c.R,Park=c.Park,Rooms=c.Rooms,breathe=c.breathe,P=P,name="NYDRiverdale",beat=7,look={Drive={0x55585C,M.Asphalt},Path={0x9A948A,M.Pavement},Yard={0x6E6A64,M.Cobblestone},Hedge={0x37522F,M.Grass,wall=true}}})
    for _,h in ipairs(P.HEDGES) do for _,z in ipairs({h[2]+.9,h[3]-.9}) do part(K.base,O*C(h[1],1.9,z),V(3.2,4.8,3.2),0x8E857A,M.Cobblestone) part(K.base,O*C(h[1],4.5,z),V(3.9,.5,3.9),0xB6AE9F,M.Limestone) end end -- stone posts where a hedge ends
    -- the doors of the garage houses: they go up when somebody has opened the lock (module Port says when)
    K.doors={}
    for i,g in ipairs(P.GARAGES) do local d={g=g,k=0,want=0,list={}} K.doors[i]=d local f=O*g.door d.cf=f
        d.panel=part(K.base,f,V(12.2,10.5,.34),0x33413B,M.WoodPlanks) d.panel.Name="GarageDoor" d.trim={} for k=1,3 do d.trim[k]=part(K.base,f*C(0,-5.25+k*2.6,-.22),V(12.2,.16,.12),0x24302B) end
        d.pad=part(K.base,O*C(g.pad)*g.cf.Rotation,V(1,1.5,.4),0x20262C,M.Metal) d.led=part(K.base,O*C(g.pad)*g.cf.Rotation*C(0,.35,-.24)*A(0,pi,0),V(.6,.3,.08),0xFF4030,M.Neon)
        c.R.space.add(f,V(12.2,10.5,.5),M.Wood,nil,d.list,true) d.shut=true
    end
    function K.door(i,open) local d=K.doors[i] if d then d.want=open and 1 or 0 d.led.Color=open and Color3.fromRGB(110,240,130) or Color3.fromRGB(255,64,48) end end
    function K.swing(dt)
        for _,d in ipairs(K.doors) do if d.k~=d.want then d.k=d.want>d.k and min(d.want,d.k+dt*.42) or max(d.want,d.k-dt*.5) local k=d.k*d.k*(3-2*d.k) -- it rolls up under the ceiling
            local up=k*10.1 d.panel.Size=V(12.2,max(.4,10.5-up),.34) d.panel.CFrame=d.cf*C(0,up/2,0) for i,t in ipairs(d.trim) do local y=-5.25+i*2.6+up t.CFrame=d.cf*C(0,min(y,5.1),-.22) t.Transparency=y>5.1 and 1 or 0 end
            local shut=d.k<.6 if shut~=d.shut then d.shut=shut if shut then c.R.space.add(d.cf,V(12.2,10.5,.5),M.Wood,nil,d.list,true) else c.R.space.clear(d.list) d.list={} end end end end
    end
    return K
end
return P
