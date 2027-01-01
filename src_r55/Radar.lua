-- R55: the round map in the corner, and the arrow of the player for both maps. The city is drawn once as a sheet of plain
-- frames (streets with their width, blocks, parks, river, piers) cut into tiles; afterwards only the sheet moves and scales.
local Radar={}
local V2,U=Vector2.new,UDim2.fromOffset
local function rgb(h) return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256) end
local function frame(parent,x,y,w,h,color,alpha,z)
    local f=Instance.new("Frame") f.BorderSizePixel=0 f.Position=U(x,y) f.Size=U(w,h) f.BackgroundColor3=rgb(color) f.BackgroundTransparency=alpha or 0 f.ZIndex=z or 1 f.Parent=parent
    return f
end
-- any polygon out of rows of frames: sharp at every size and turned together with its holder
local function poly(parent,pts,color,z,step)
    step=step or 1
    local lo,hi=1e9,-1e9
    for _,p in ipairs(pts) do lo=math.min(lo,p[2]) hi=math.max(hi,p[2]) end
    local n=0
    for y=lo,hi-step*.5,step do
        local m=math.min(y+step/2,hi-.01)
        local xs={}
        for i,p in ipairs(pts) do local q=pts[i%#pts+1] if (p[2]<=m)~=(q[2]<=m) then xs[#xs+1]=p[1]+(q[1]-p[1])*(m-p[2])/(q[2]-p[2]) end end
        table.sort(xs)
        for i=1,#xs-1,2 do if xs[i+1]-xs[i]>.05 then n+=1 frame(parent,xs[i],y,xs[i+1]-xs[i],step+.9,color,0,z) end end
    end
    return n
end
Radar.poly=poly
-- a navigation arrow: long nose, notched tail, dark edge. s: length in pixels. Turn the returned frame (0 = north).
function Radar.arrow(parent,s,color,z)
    local f=Instance.new("Frame") f.Name="Arrow" f.BackgroundTransparency=1 f.AnchorPoint=V2(.5,.5) f.Size=U(s*1.3,s*1.3) f.ZIndex=z or 6 f.Parent=parent
    local c=s*.65
    local e=math.max(1.6,s*.085)
    local function shape(o) return {{c,c-s*.54-o*1.9},{c+s*.36+o*1.25,c+s*.42+o},{c+o*.1,c+s*.2+o*1.1},{c-s*.36-o*1.25,c+s*.42+o}} end
    local step=s>30 and 1.25 or 1
    poly(f,shape(e),0x0A0E14,1,step) poly(f,shape(0),color or 0xFFFFFF,2,step)
    return f
end
-- the direction of view: a fan of light
function Radar.fan(parent,len,z)
    local f=Instance.new("Frame") f.Name="View" f.BackgroundTransparency=1 f.AnchorPoint=V2(.5,.5) f.Size=U(len*2,len*2) f.ZIndex=z or 5 f.Parent=parent
    local n,wide=9,.46
    for i=1,n do
        local a=((i-.5)/n*2-1)*wide
        local r=frame(f,len+math.sin(a)*len/2,len-math.cos(a)*len/2,2*wide/n*len*1.15,len,0xCFEBFF,0,1) r.AnchorPoint=V2(.5,.5) r.Rotation=math.deg(a)
        local g=Instance.new("UIGradient") g.Rotation=90 g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.6,.78),NumberSequenceKeypoint.new(1,.5)}) g.Parent=r
    end
    return f
end
local Atlas=require(script.Parent:WaitForChild("Atlas"))
local X0,Z0,X1,Z1=-5000,-4800,7400,5600
local K=.2
local TILE=800
function Radar.new(G,R,map,pins)
    local M={}
    local view=frame(map,7,7,186,186,Atlas.WATER,0) view.Name="View" view.ClipsDescendants=true
    -- R146: the map turns with the traveller, like that of a navigator: what lies ahead is at the top. A turned picture is cut at the rim
    -- by a CanvasGroup only (a plain frame lets it out), so the sheet lies in one, on a small frame that turns about the player.
    local glass=Instance.new("CanvasGroup") glass.Name="Glass" glass.BorderSizePixel=0 glass.Size=U(186,186) glass.BackgroundColor3=rgb(Atlas.WATER) glass.ClipsDescendants=true glass.ZIndex=1 glass.Parent=view
    local spin=frame(glass,93,88,2,2,0,1) spin.Name="Spin" spin.AnchorPoint=V2(.5,.5)
    local sheet=frame(spin,0,0,(X1-X0)*K,(Z1-Z0)*K,Atlas.WATER,1) sheet.Name="Sheet"
    local zoomer=Instance.new("UIScale") zoomer.Parent=sheet
    local origin=R.origin
    local function px(x,z) return (x-origin-X0)*K,(z-Z0)*K end
    local function rect(parent,x0,z0,x1,z1,color,z) return frame(parent,(x0-X0)*K,(z0-Z0)*K,(x1-x0)*K,(z1-z0)*K,color,0,z) end
    -- R76: the picture of the city. Until it has arrived (or if it never does) the plain plan of frames takes its place.
    local pic=Atlas.picture(sheet,K,X0,Z0,1)
    local plan,tiles,count=nil,{},0
    local born=os.clock()
    local function plain()
        plan=Instance.new("Folder") plan.Name="Plan" plan.Parent=sheet
        local sheet=plan
        -- ground, parks, beach, piers
        for _,l in ipairs({{-4400,-1800,-2930,3150},{-3900,-3000,-2300,-1800},{-2700,-4400,2500,-1560},{2500,-3700,3900,-1800},{2930,-2900,5000,310},{5000,-1900,6550,560},{5560,560,7100,1500},{6900,1500,7130,4100},{3560,1850,4300,4100},{4300,3700,7000,4170},{-2400,4500,2400,4980}}) do rect(sheet,l[1],l[2],l[3],l[4],0x35573F,1) end -- R154: the island
        rect(sheet,-2940,-1570,2936,4520,0x28323D,1)
        rect(sheet,-1500,-1360,1290,-34,0x2E6347,2)
        for _,l in ipairs({{772,-490,330,230},{538,-627,250,240}}) do local f=rect(sheet,l[1]-l[3],l[2]-l[4],l[1]+l[3],l[2]+l[4],0x1C526C,3) local u=Instance.new("UICorner") u.CornerRadius=UDim.new(.5,0) u.Parent=f end
        for i,g in ipairs(R.greens) do local use=R.greenUse(i) if use~="parking" then rect(sheet,g[1],g[2],g[3],g[4],use=="dealer" and 0x6B5630 or use=="base" and 0x27406E or (use=="fuel" or use=="cargo") and 0x4A4D50 or use=="court" and 0x3C5A66 or 0x2E6347,3) end end
        for _,p in ipairs(R.piers) do rect(sheet,2936,p[1]-p[3]/2,2936+p[2],p[1]+p[3]/2,0x4A5562,3) end
        if R.beach then local b=R.beach rect(sheet,b[1],b[2],b[1]+290,b[4],0x35704F,3) rect(sheet,b[1]+284,b[2],b[3],b[4],0xC9B27C,3) end
        rect(sheet,4300,1500,6900,3700,0x283D40,1) rect(sheet,4600,1680,6600,1830,0x70818A,2) rect(sheet,5390,2390,5810,2510,0x59CCD4,3) -- LIBERTY FIELD
        -- tiles: only what lies near is shown
        local function tile(x,z,layer)
            local i,j=math.floor((x-X0)/TILE),math.floor((z-Z0)/TILE)
            local key=i*100+j
            local t=tiles[key]
            if not t then t={x=X0+(i+.5)*TILE,z=Z0+(j+.5)*TILE,on=false} for k=1,2 do local f=Instance.new("Frame") f.BackgroundTransparency=1 f.Size=UDim2.fromScale(1,1) f.ZIndex=k+3 f.Visible=false f.Parent=sheet t[k]=f end tiles[key]=t end
            return t[layer]
        end
        for _,b in ipairs(R.walls) do
            if b[5]<4 and b[3]>26 and b[4]>26 then rect(tile(b[1],b[2],1),b[1]-b[3]/2,b[2]-b[4]/2,b[1]+b[3]/2,b[2]+b[4]/2,b[6]>300 and 0x51606F or b[6]>130 and 0x445261 or 0x3A4653) count+=1 end
        end
        for _,e in ipairs(R.edges) do
            local w=e.curb*2*K
            local n=math.max(1,math.ceil(e.len/TILE))
            for i=1,n do
                local s=(i-.5)/n*e.len
                local x,z=e.a.x+e.dx*s,e.a.z+e.dz*s
                local a,b=px(x,z)
                local f=frame(tile(x-origin,z,2),a,b,e.len/n*K+(n>1 and 2 or w*.5),w,e.k==3 and 0xA9B4BE or 0x93A0AD) f.AnchorPoint=V2(.5,.5) f.Rotation=math.deg(math.atan2(e.dz,e.dx)) count+=1
            end
        end
        return count
    end
    M.count=0
    -- the way to the goal lies on the sheet
    local way={}
    for i=1,22 do local f=frame(sheet,0,0,1,1,0xFFB03A,0,8) f.AnchorPoint=V2(.5,.5) f.Visible=false local u=Instance.new("UICorner") u.CornerRadius=UDim.new(.5,0) u.Parent=f way[i]=f end
    -- on top: icons, rim, arrow; none of them grows with the map
    local top=frame(view,0,0,186,186,0,1,9)
    local CX,CY=93,88
    local L,Rr,T,B=12,174,32,143 -- where icons at the rim stand
    local icons,dots,folk={},{},{}
    local head,turnTo=0,0 -- where the top of the map looks, and where it should
    local sn,cs=0,1 local function on(dx,dz) return dx*cs+dz*sn,dz*cs-dx*sn end -- from the city to the turned map
    for i=1,12 do
        local f,t=Atlas.sign(top,"home",0x10161E,20) f.ZIndex=2 f.Visible=false
        icons[i]={f=f,t=t}
    end
    local function badge(color,ink,draw)
        local f=frame(top,0,0,20,20,color,0,4) f.AnchorPoint=V2(.5,.5) f.Visible=false local u=Instance.new("UICorner") u.CornerRadius=UDim.new(.5,0) u.Parent=f
        local k=Instance.new("UIStroke") k.Thickness=1.6 k.Color=rgb(0x0A0E14) k.Parent=f
        draw(f,ink) return f
    end
    local home=badge(0x7CF0A8,0x0F2A1B,function(f,ink) poly(f,{{10,3.4},{16.6,10},{14.6,10},{14.6,15.6},{5.4,15.6},{5.4,10},{3.4,10}},ink,2,1) end)
    local goal=badge(0xFFB03A,0x2A1A05,function(f,ink) poly(f,{{6.4,4},{8,4},{8,4.6},{15,7.6},{8,10.6},{8,16},{6.4,16}},ink,2,1) end)
    local fan=Radar.fan(top,46,5) fan.Position=U(CX,CY) fan.Visible=false
    local arrow=Radar.arrow(top,27,0xFFFFFF,6) arrow.Position=U(CX,CY)
    local north=Instance.new("TextLabel") north.BackgroundColor3=rgb(0x0A0E14) north.BackgroundTransparency=.35 north.BorderSizePixel=0 north.Position=U(163,27) north.Size=U(17,17) north.Font=Enum.Font.GothamBlack north.Text="С" north.TextSize=12 north.TextColor3=rgb(0xFF8A5C) north.ZIndex=7 north.Parent=top
    do local u=Instance.new("UICorner") u.CornerRadius=UDim.new(.5,0) u.Parent=north end
    -- strips under the texts of the panel
    frame(view,0,0,186,23,0x090D13,.32,10) frame(view,0,152,186,34,0x090D13,.32,10)
    M.arrow,M.fan,M.sheet,M.zoom,M.view,M.spin=arrow,fan,sheet,.27,view,spin
    M.on=on
    local mine,eyes=0,nil
    local function needles() arrow.Rotation=math.deg(mine-head) fan.Visible=eyes~=nil if eyes then fan.Rotation=math.deg(eyes-head) end end
    function M.turn(yaw,lookYaw) mine,eyes=yaw,lookYaw turnTo=lookYaw or yaw needles() end
    local function steer(dt)
        local d=(turnTo-head+math.pi)%(2*math.pi)-math.pi head=math.abs(d)>2.6 and turnTo or head+d*math.min(1,dt*7) sn,cs=math.sin(head),math.cos(head) M.head=head
        spin.Rotation=-math.deg(head) needles()
        local nx,ny=-sn,-cs local k=math.min(80/math.max(1e-3,math.abs(nx)),(ny<0 and 52 or 54)/math.max(1e-3,math.abs(ny))) north.Position=U(CX+nx*k-8,CY+ny*k-8)
    end
    local shownScale,lastX,lastZ
    local routeAt,routeTo=0,nil
    local function route(x,z,nav,scale)
        local pts=nav and G.life and G.life.trace and G.life.trace(x,z,nav.X,nav.Z) or {}
        for i,f in ipairs(way) do
            local p,q=pts[i],pts[i+1]
            if q and (i==1 and pts.lead or i==#pts-1 and pts.tail) then q=nil end -- R92: no line through houses
            f.Visible=q~=nil
            if q then
                local a,b=px(p[1],p[2]) local c,d=px(q[1],q[2])
                local len=math.sqrt((c-a)^2+(d-b)^2) local w=4.6/scale
                f.Position=U((a+c)/2,(b+d)/2) f.Size=U(len+w,w) f.Rotation=math.deg(math.atan2(d-b,c-a))
            end
        end
        M.way=#pts
    end
    -- x,z: the player; speed: km/h; nav: goal of the route (Vector3), aim: other goal (gate of a race), homeAt: gate at home
    function M.update(x,z,speed,nav,aim,homeAt,dt)
        local want=speed and .27-.14*math.clamp((math.abs(speed)-25)/200,0,1) or .34 -- pixels for a stud
        M.zoom+=(want-M.zoom)*math.min(1,(dt or .05)*1.6)
        local zoom=M.zoom
        local scale=zoom/K
        local rescaled=not shownScale or math.abs(scale-shownScale)>.006
        if rescaled then shownScale=scale zoomer.Scale=scale end
        scale=shownScale zoom=scale*K
        local a,b=px(x,z)
        sheet.Position=U(1-a*scale,1-b*scale) steer(math.clamp(dt or .05,0,.2))
        if rescaled or not lastX or (x-lastX)^2+(z-lastZ)^2>60^2 then
            lastX,lastZ=x,z
            local reach=TILE+140/zoom -- a street may reach half a tile out of its own
            for _,t in pairs(tiles) do
                local on=math.abs(t.x-(x-origin))<reach and math.abs(t.z-z)<reach
                if on~=t.on then t.on=on t[1].Visible=on t[2].Visible=on end
            end
        end
        local now=os.clock()
        pic.near(zoom,x-origin-134/zoom,z-134/zoom,x-origin+134/zoom,z+134/zoom)
        if pic.all.IsLoaded then if plan then plan:Destroy() plan=nil table.clear(tiles) end elseif not plan and now-born>7 and not M.noPlan then M.count=plain() lastX=nil end
        -- the police: cars and men on foot, red and blue by turns
        local n=0
        local function cop(cx,cz,size)
            local dx,dz=on((cx-x)*zoom,(cz-z)*zoom)
            if n>=14 then return end
            if math.abs(dx)>84 or dz< -57 or dz>58 then -- R133: a car farther off waits at the rim: one sees where they come from
                if size<10 then return end
                local k=math.min(84/math.max(1,math.abs(dx)),(dz<0 and 57 or 58)/math.max(1,math.abs(dz))) dx,dz,size=dx*k,dz*k,8
            end
            n+=1 local d=dots[n]
            if not d then d=frame(top,0,0,8,8,0xFFFFFF,0,3) d.AnchorPoint=V2(.5,.5) local u=Instance.new("UICorner") u.CornerRadius=UDim.new(.5,0) u.Parent=d local k=Instance.new("UIStroke") k.Thickness=1.3 k.Color=rgb(0x0A0E14) k.Parent=d dots[n]=d end
            d.Position=U(CX+dx,CY+dz) d.Size=U(size,size) d.BackgroundColor3=rgb((math.floor(now*3)+n)%2==0 and 0xFF4A44 or 0x4C8DFF) d.Visible=true
        end
        for _,k in ipairs(M.cops or {}) do if k.v and not k.dead then cop(k.v.x,k.v.z,10) end end
        if now>(M.menAt or 0) then M.menAt=now+.4 M.men={} local f=workspace:FindFirstChild("MidtownPatrol")
            for _,m in ipairs(f and (M.cops and #M.cops>0 or M.wanted and M.wanted()>0) and f:GetChildren() or {}) do local rt=m:FindFirstChild("HumanoidRootPart") if rt and m:FindFirstChildOfClass("Humanoid") and m.Humanoid.Health>0 and not m:GetAttribute("Guard") then M.men[#M.men+1]=rt end end end
        for _,rt in ipairs(M.men or {}) do if rt.Parent then cop(rt.Position.X,rt.Position.Z,7) end end
        for i=n+1,#dots do if dots[i].Visible then dots[i].Visible=false end end
        -- R146: every player of the city, a friend and one's own gang larger; who is far away waits at the rim, so one sees the way to him
        local m=0
        for _,p in ipairs(G.folk and G.folk() or {}) do if m<18 then
            local dx,dz=on((p.x-x)*zoom,(p.z-z)*zoom) local near_=p.near local size=near_ and 12 or 9 local far=math.abs(dx)>82 or dz<-54 or dz>56
            if far then local k=math.min(82/math.max(1,math.abs(dx)),(dz<0 and 54 or 56)/math.max(1,math.abs(dz))) dx,dz,size=dx*k,dz*k,near_ and 10 or 7 end
            m+=1 local d=folk[m]
            if not d then d=frame(top,0,0,9,9,0xFFFFFF,0,4) d.Name="Player" d.AnchorPoint=V2(.5,.5) local u=Instance.new("UICorner") u.CornerRadius=UDim.new(.5,0) u.Parent=d local k=Instance.new("UIStroke") k.Thickness=1.6 k.Parent=d folk[m]=d end
            d.Position=U(CX+dx,CY+dz) d.Size=U(size,size) d.BackgroundColor3=rgb(p.color) d.UIStroke.Color=rgb(near_ and 0xFFFFFF or 0x0A0E14) d.Visible=true
        end end
        for i=m+1,#folk do if folk[i].Visible then folk[i].Visible=false end end M.folk=m
        if routeTo~=nav or now>routeAt then routeTo=nav routeAt=now+.6 route(x,z,nav,scale) end
        -- the places in the picture, nearest first
        local list={}
        local rx,rz=124/zoom,124/zoom
        local close,near=42^2,nil
        for _,p in ipairs(pins) do
            local dx,dz=p.p.X-x,p.p.Z-z
            if math.abs(dx)<rx and math.abs(dz)<rz then
                local d=dx*dx+dz*dz
                list[#list+1]={d,p,dx,dz} if d<close then close,near=d,p end
            end
        end
        table.sort(list,function(q,w) return q[1]<w[1] end)
        for i,o in ipairs(icons) do
            local e=list[i]
            local on_=e~=nil
            if on_ then
                local ix,iy=on(e[3]*zoom,e[4]*zoom) ix+=CX iy+=CY
                on_=ix>8 and ix<178 and iy>26 and iy<149 and (e[1]>(17/zoom)^2)
                if on_ then
                    o.f.Position=U(ix,iy)
                    if o.p~=e[2] or e[2].house and now>(o.again or 0) then o.p=e[2] o.again=now+1 local n,color=Atlas.look(e[2]) Atlas.setIcon(o.t,n) o.f.BackgroundColor3=rgb(color) end
                end
            end
            if o.f.Visible~=on_ then o.f.Visible=on_ end
        end
        local function rim(f,at,hideNear)
            local on_=at~=nil
            if on_ then
                local dx,dz=on((at.X-x)*zoom,(at.Z-z)*zoom)
                local k=1
                if CX+dx<L then k=math.min(k,(L-CX)/dx) elseif CX+dx>Rr then k=math.min(k,(Rr-CX)/dx) end
                if CY+dz<T then k=math.min(k,(T-CY)/dz) elseif CY+dz>B then k=math.min(k,(B-CY)/dz) end
                on_=not (hideNear and dx*dx+dz*dz<15^2)
                f.Position=U(CX+dx*k,CY+dz*k)
            end
            if f.Visible~=on_ then f.Visible=on_ end
        end
        rim(home,homeAt,true) rim(goal,aim or nav)
        return near
    end
    return M
end
return Radar
