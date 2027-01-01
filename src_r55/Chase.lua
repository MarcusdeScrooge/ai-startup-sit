-- R55: the police behind the wheel. A road graph made from Region, routes on it, cars that follow a reference line with
-- rounded corners and choose a lane on it, roles for a chase, road blocks, a search after losing sight, and the way they
-- arrive and leave. The physics is that of the player's car (Dynamics); money, stars and arrests stay on the server.
local Force=require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Force"))
local Chase={}
local sin,cos,abs,sqrt,min,max,floor,clamp=math.sin,math.cos,math.abs,math.sqrt,math.min,math.max,math.floor,math.clamp
local pi=math.pi
local STEP=9          -- studs between two points of a reference line
local BRAKE=58        -- studs/s2 a police car plans its braking with
local LATERAL=98     -- what it dares in a corner: speed^2/radius
local HALF=4.9        -- half a car and a hand's breadth: no closer to the kerb
local function turn(a) return math.atan2(sin(a),cos(a)) end

-- ===================================================================== the road graph
function Chase.graph(R)
    if R.graph then return R.graph end
    local roads,owner={},{}
    -- the ring first (a closed chain of short pieces), then the straight streets
    local ring={closed=true,len=0,seg={}}
    for _,e in ipairs(R.roads[3].segs) do
        ring.seg[#ring.seg+1]={x=e.a.x,z=e.a.z,dx=e.dx,dz=e.dz,len=e.len,s=ring.len,half=e.curb}
        owner[e]={ring,ring.len} ring.len+=e.len
    end
    roads[1]=ring
    if R.skyline then -- R107: SKYLINE DRIVE: open, but not straight
        local way={path=true,hill=true,len=0,seg={}} for _,e in ipairs(R.skyline.segs) do way.seg[#way.seg+1]={x=e.a.x,z=e.a.z,dx=e.dx,dz=e.dz,len=e.len,s=way.len,half=e.curb,y=e.a.y,g=e.grade} owner[e]={way,way.len} way.len+=e.len end roads[#roads+1]=way
    end
    for _,p in ipairs(R.paths or {}) do -- R154: the parkway and its kind
        local way={path=true,len=0,seg={},lanes=p.lanes,cars=p.cars,name=p.name,fast=p.fast,spur=p.spur} for _,e in ipairs(p.segs) do way.seg[#way.seg+1]={x=e.a.x,z=e.a.z,dx=e.dx,dz=e.dz,len=e.len,s=way.len,half=e.curb,y=e.a.y,g=e.grade} owner[e]={way,way.len} way.len+=e.len end roads[#roads+1]=way
    end
    for _,e in ipairs(R.edges) do if not owner[e] then
        local r={len=e.len,seg={{x=e.a.x,z=e.a.z,dx=e.dx,dz=e.dz,len=e.len,s=0,half=e.curb}},cross=e.cross}
        owner[e]={r,0} roads[#roads+1]=r
    end end
    -- where two roads meet: crossings, and ends that stop just short of another road
    local nodes={}
    local function node(x,z)
        for _,n in ipairs(nodes) do if (n.x-x)^2+(n.z-z)^2<34^2 then return n end end
        local n={x=x,z=z,links={},id=#nodes+1} nodes[#nodes+1]=n
        return n
    end
    local function mark(r,s,n)
        r.marks=r.marks or {}
        for _,m in ipairs(r.marks) do if m.n==n and abs(m.s-s)<80 then return end end
        r.marks[#r.marks+1]={s=s,n=n}
    end
    for i,r in ipairs(roads) do for a,p in ipairs(r.seg) do for j=i,#roads do local o=roads[j] for b,q in ipairs(o.seg) do
        if i~=j or r.closed and b>a+1 and not (a==1 and b==#o.seg) then
            local det=p.dx*q.dz-p.dz*q.dx
            if abs(det)>.2 then
                local ux,uz=q.x-p.x,q.z-p.z
                local s,t=(ux*q.dz-uz*q.dx)/det,(ux*p.dz-uz*p.dx)/det
                local ps,qs=(i==1 or r.path and a>1 and a<#r.seg) and 1 or 60,(j==1 or o.path and b>1 and b<#o.seg) and 1 or 60
                if s>-ps and s<p.len+ps and t>-qs and t<q.len+qs then
                    s,t=clamp(s,0,p.len),clamp(t,0,q.len)
                    local n=node(j==1 and q.x+q.dx*t or p.x+p.dx*s,j==1 and q.z+q.dz*t or p.z+p.dz*s)
                    mark(r,p.s+s,n) mark(o,q.s+t,n)
                end
            end
        end
    end end end end
    -- pieces of road between two nodes
    local edges={}
    local function link(r,m,k,len)
        if m.n==k.n and len<120 then return end
        local e={id=#edges+1,road=r,a=m.n,b=k.n,s0=m.s,len=len}
        edges[#edges+1]=e
        m.n.links[#m.n.links+1]=e k.n.links[#k.n.links+1]=e
    end
    for _,r in ipairs(roads) do
        local M=r.marks or {}
        table.sort(M,function(a,b) return a.s<b.s end)
        if not r.closed then
            -- a street that ends in nothing still has an end to turn round at
            if #M==0 or M[1].s>60 then local p=r.seg[1] table.insert(M,1,{s=0,n=node(p.x,p.z)}) end
            if M[#M].s<r.len-60 then local p=r.seg[#r.seg] M[#M+1]={s=r.len,n=node(p.x+p.dx*p.len,p.z+p.dz*p.len)} end
        end
        r.marks=M
        for i=1,#M-1 do link(r,M[i],M[i+1],M[i+1].s-M[i].s) end
        if r.closed then link(r,M[#M],M[1],r.len-M[#M].s+M[1].s) end
    end
    local net={roads=roads,nodes=nodes,edges=edges,owner=owner}
    for _,e in ipairs(edges) do e.road.pieces=e.road.pieces or {} table.insert(e.road.pieces,e) end
    -- point of a road: position, direction, half width between the kerbs
    function net.at(r,s)
        local seg=r.seg
        if r.closed or r.path then
            s=r.closed and s%r.len or clamp(s,0,r.len)
            local lo,hi=1,#seg
            while lo<hi do local m=floor((lo+hi+1)/2) if seg[m].s<=s then lo=m else hi=m-1 end end
            local p=seg[lo] local t=s-p.s
            return p.x+p.dx*t,p.z+p.dz*t,p.dx,p.dz,p.half,(p.y or 0)+(p.g or 0)*t,p.g or 0
        end
        local p=seg[1]
        return p.x+p.dx*s,p.z+p.dz*s,p.dx,p.dz,p.half
    end
    -- position on the graph: the piece of road, how far along it from a to b, and the direction of the road there
    function net.locate(x,z)
        local e,_,along=R.near(x,z)
        if not e then
            local bd=1e18
            for _,q in ipairs(R.edges) do
                local t=clamp((x-q.a.x)*q.dx+(z-q.a.z)*q.dz,0,q.len)
                local d=(q.a.x+q.dx*t-x)^2+(q.a.z+q.dz*t-z)^2
                if d<bd then bd,e,along=d,q,t end
            end
        end
        local o=owner[e] local r,s=o[1],o[2]+along
        local best,t
        for _,p in ipairs(r.pieces) do
            local u=s-p.s0
            if r.closed then u=u%r.len end
            if u>=0 and u<=p.len then best,t=p,u break end
            if not best or abs(clamp(u,0,p.len)-u)<abs(clamp(t,0,best.len)-t) then best,t=p,u end
        end
        return best,clamp(t,0,best.len),e.dx,e.dz,e.curb
    end
    -- way to a point (piece g, t from its start) from every node; `shy` is a road one would rather not use
    local memo={}
    function net.tree(g,t,shy)
        local key=g.id*100+floor(t/30)*100000+(shy and 1 or 0)*7e8
        local m=memo[key]
        if m and m.shy==shy then return m end
        local dist,done={},{}
        for i=1,#nodes do dist[i]=1e9 end
        dist[g.a.id]=t dist[g.b.id]=min(dist[g.b.id],g.len-t)
        for _=1,#nodes do
            local u,ud=nil,1e9
            for i=1,#nodes do if not done[i] and dist[i]<ud then u,ud=i,dist[i] end end
            if not u then break end
            done[u]=true
            for _,e in ipairs(nodes[u].links) do
                local w=e.a.id==u and e.b.id or e.a.id
                local cost=ud+e.len*(e.road==shy and 3 or 1)+28
                if cost<dist[w] then dist[w]=cost end
            end
        end
        net.count=(net.count or 0)+1
        if net.count%40==0 then table.clear(memo) end
        dist.shy=shy memo[key]=dist
        return dist
    end
    -- next piece at node n when coming along `from`: the one that leads on to the goal, never straight back unless it is a dead end
    function net.follow(n,from,dist,g,t,shy)
        local best,bd=nil,1e9
        for _,e in ipairs(n.links) do if e~=from or #n.links==1 then
            local d
            if e==g then d=e.a==n and t or e.len-t end
            local w=e.a==n and e.b or e.a
            local through=e.len*(e.road==shy and 3 or 1)+dist[w.id]
            d=min(d or 1e9,through)
            if d<bd then best,bd=e,d end
        end end
        return best,bd
    end
    -- straight on at node n: the piece whose direction changes least
    function net.ahead(n,from,dx,dz)
        local best,bs=nil,-2
        for _,e in ipairs(n.links) do if e~=from or #n.links==1 then
            local _,_,ex,ez=net.at(e.road,e.a==n and e.s0+2 or e.s0+e.len-2)
            if e.a~=n then ex,ez=-ex,-ez end
            local c=ex*dx+ez*dz
            if c>bs then best,bs=e,c end
        end end
        return best,bs
    end
    -- the next corner on the way from one point to another (for the route line on the map and the arrow)
    function net.corner(px,pz,tx,tz)
        local g,t=net.locate(tx,tz)
        local e,s=net.locate(px,pz)
        if e==g then return tx,tz end
        local dist=net.tree(g,t)
        local n=s+dist[e.a.id]<e.len-s+dist[e.b.id] and e.a or e.b
        if (n.x-px)^2+(n.z-pz)^2<42^2 then
            local q=net.follow(n,nil,dist,g,t)
            if q==g then return tx,tz end
            e,n=q,q.a==n and q.b or q.a
        end
        for _=1,12 do
            local q=net.follow(n,e,dist,g,t)
            if not q or q==g and q.road==e.road and abs(tx-n.x)+abs(tz-n.z)<1 then return tx,tz end
            if q.road~=e.road then return n.x,n.z end
            if q==g then return tx,tz end
            e,n=q,q.a==n and q.b or q.a
            if e.road.closed or e.road.path then return n.x,n.z end
        end
        return n.x,n.z
    end
    -- R80: the whole way as a line along the streets (map and radar): from the road next to the start to the road next to the goal
    function net.way(px,pz,tx,tz)
        local g,t=net.locate(tx,tz)
        local e,s=net.locate(px,pz)
        local out={}
        local function put(x,z)
            local l,k=out[#out],out[#out-1]
            if l and abs(l[1]-x)+abs(l[2]-z)<3 then return end
            if l and k then -- straight on: one long piece instead of two
                local ax,az,bx,bz=l[1]-k[1],l[2]-k[2],x-l[1],z-l[2]
                if ax*bx+az*bz>0 and abs(ax*bz-az*bx)<.012*sqrt((ax*ax+az*az)*(bx*bx+bz*bz)) then l[1],l[2]=x,z return end
            end
            out[#out+1]={x,z}
        end
        local function along(p,a,b)
            if p.road.closed or p.road.path then
                local d=b>a and 1 or -1 local k=a+d*45
                while (b-k)*d>30 do local x,z=net.at(p.road,p.s0+k) put(x,z) k+=d*45 end
            end
            local x,z=net.at(p.road,p.s0+b) put(x,z)
        end
        local sx,sz,_,_,half=net.at(e.road,e.s0+s)
        if (sx-px)^2+(sz-pz)^2>((half or 22)+8)^2 then put(px,pz) out.lead=true end -- from a house or a park: the way to the street first
        put(sx,sz)
        if e==g then along(e,s,t) else
            local dist=net.tree(g,t)
            local n=s+dist[e.a.id]<e.len-s+dist[e.b.id] and e.a or e.b
            along(e,s,n==e.a and 0 or e.len)
            for _=1,80 do
                local q=net.follow(n,e,dist,g,t)
                if not q then break end
                local from=q.a==n and 0 or q.len
                if q==g then along(q,from,t) break end
                along(q,from,q.len-from)
                e,n=q,q.a==n and q.b or q.a
            end
        end
        local ex,ez=out[#out][1],out[#out][2]
        if (ex-tx)^2+(ez-tz)^2>12^2 then local n=#out put(tx,tz) out.tail=#out>n and (ex-tx)^2+(ez-tz)^2>34^2 or nil end
        if #out<2 then out={{px,pz},{tx,tz}} end
        return out
    end
    R.graph=net
    return net
end

-- ===================================================================== a line to drive along
-- legs: roads one after another, from s0 to s1 on each (x,z of the junction where a leg begins). The corners become
-- curves as wide as the kerbs allow; every point knows its direction, bend, kerb distance and the speed it allows.
function Chase.lay(net,legs,cap)
    local X,Z,H,S,n={},{},{},{},0
    local function put(x,z,h)
        if n>0 then
            local d=sqrt((x-X[n])^2+(z-Z[n])^2)
            if d<1 then H[n]=min(H[n],h) return end
            S[n+1]=S[n]+d
        else S[1]=0 end
        n+=1 X[n],Z[n],H[n]=x,z,h
    end
    local C={}
    for i,l in ipairs(legs) do
        local r,a,b=l.road,l.s0,l.s1
        local x,z,_,_,h=net.at(r,a)
        if i>1 then put(l.x,l.z,h) C[#C+1]=n else put(x,z,h) end
        if r.closed or r.path then
            local d=b>a and 1 or -1
            local k=a+d*34
            while (b-k)*d>34 do local u,w,_,_,q=net.at(r,k) put(u,w,q) k+=d*34 end
        end
        if i==#legs then x,z,_,_,h=net.at(r,b) put(x,z,h) end
    end
    if n<2 then return nil end
    local total=S[n]
    local function pt(s)
        s=clamp(s,0,total)
        local i=1
        while i<n-1 and S[i+1]<s do i+=1 end
        local f=(s-S[i])/(S[i+1]-S[i])
        return X[i]+(X[i+1]-X[i])*f,Z[i]+(Z[i+1]-Z[i])*f,min(H[i],H[i+1])
    end
    local bends={}
    for q,i in ipairs(C) do
        local sc=S[i]
        local ax,az=pt(sc-22) local bx,bz=pt(sc+22)
        local bend=abs(turn(math.atan2(bx-X[i],-(bz-Z[i]))-math.atan2(X[i]-ax,-(Z[i]-az))))
        if bend>.3 then
            local before=q>1 and (sc-S[C[q-1]])*.5 or sc
            local after=C[q+1] and (S[C[q+1]]-sc)*.5 or total-sc
            local T=min(28+min(H[i-1] or H[i],H[i+1] or H[i]),before,after)
            if T>4 then
                local x0,z0=pt(sc-T) local x1,z1=pt(sc+T)
                bends[#bends+1]={from=sc-T,to=sc+T,x0=x0,z0=z0,x=X[i],z=Z[i],x1=x1,z1=z1}
            end
        end
    end
    local L={x={},z={},yaw={},half={},k={},top={},len=total,corners=#bends}
    local m=max(2,floor(total/STEP)+1)
    local q,i=1,1
    for j=1,m do
        local s=(j-1)*STEP
        while i<n-1 and S[i+1]<s do i+=1 end
        while bends[q] and bends[q].to<s do q+=1 end
        local b=bends[q]
        L.half[j]=min(H[i],H[i+1])
        if b and s>b.from then
            local t=(s-b.from)/(b.to-b.from) local u=1-t
            L.x[j]=u*u*b.x0+2*u*t*b.x+t*t*b.x1 L.z[j]=u*u*b.z0+2*u*t*b.z+t*t*b.z1
        else
            local f=(s-S[i])/(S[i+1]-S[i])
            L.x[j]=X[i]+(X[i+1]-X[i])*f L.z[j]=Z[i]+(Z[i+1]-Z[i])*f
        end
    end
    L.n=m
    for j=1,m-1 do L.yaw[j]=math.atan2(L.x[j+1]-L.x[j],-(L.z[j+1]-L.z[j])) end
    L.yaw[m]=L.yaw[m-1]
    for j=1,m do
        local a,b=max(1,j-2),min(m,j+2)
        local d=max(8,sqrt((L.x[b]-L.x[a])^2+(L.z[b]-L.z[a])^2))
        L.k[j]=turn(L.yaw[b]-L.yaw[a])/d
        L.top[j]=min(cap,sqrt(LATERAL/max(abs(L.k[j]),1e-4)))
    end
    for j=m-1,1,-1 do L.top[j]=min(L.top[j],sqrt(L.top[j+1]^2+2*BRAKE*STEP)) end
    return L
end
-- where a point stands on the line: how far along and how far to the right of it
function Chase.project(L,x,z,from,span)
    local a,b=1,L.n
    if from then a,b=clamp(floor(from/STEP)-2,1,L.n),clamp(floor(from/STEP)+(span or 6),1,L.n) end
    local best,bd=a,1e18
    for i=a,b do
        local d=(L.x[i]-x)^2+(L.z[i]-z)^2
        if d<bd then best,bd=i,d end
    end
    local yaw=L.yaw[best]
    local ox,oz=x-L.x[best],z-L.z[best]
    local u,w=sin(yaw),cos(yaw)
    return (best-1)*STEP+ox*u-oz*w,ox*w+oz*u,best
end
function Chase.point(L,s,lane)
    local f=clamp(s/STEP,0,L.n-1.001)
    local i=floor(f) f-=i i+=1
    local yaw=L.yaw[i]+turn(L.yaw[i+1]-L.yaw[i])*f
    local over=s-(L.n-1)*STEP -- past the end the line goes on straight
    local x,z=L.x[i]+(L.x[i+1]-L.x[i])*f+cos(yaw)*lane,L.z[i]+(L.z[i+1]-L.z[i])*f+sin(yaw)*lane
    if over>0 then x+=sin(yaw)*over z-=cos(yaw)*over end
    return x,z,yaw,i
end
-- the way from a car (piece e, t along it, direction dir) to a goal (piece g, gt along it), some of the road behind the
-- car and beyond the goal included. Returns the legs and the length to the goal.
function Chase.route(net,e,t,dir,g,gt,o)
    local shy=o.shy
    local dist=net.tree(g,gt,shy)
    local s=e.s0+t
    local uturn=false
    local function cost(d)
        if e==g and (gt-t)*d>=-6 then return abs(gt-t) end
        return (d>0 and e.len-t or t)+dist[(d>0 and e.b or e.a).id]
    end
    if cost(-dir)+(o.uturn or 230)<cost(dir) then dir=-dir uturn=true end
    local legs={{road=e.road,s0=s-dir*(o.back or 60),s1=s}}
    local leg=legs[1]
    local len,there=0,false
    local d=dir
    local piece,at=e,t
    for _=1,24 do
        if piece==g and (gt-at)*d>=-6 then
            leg.s1+=(gt-at) len+=abs(gt-at) there=true
            break
        end
        local rest=d>0 and piece.len-at or at
        local n=d>0 and piece.b or piece.a
        leg.s1+=d*rest len+=rest
        if len>(o.reach or 520) then break end
        local q=net.follow(n,piece,dist,g,gt,shy)
        if not q then break end
        local qd=q.a==n and 1 or -1
        if q.a==q.b then qd=d end
        if q.road~=piece.road or qd~=d then
            leg={road=q.road,s0=qd>0 and q.s0 or q.s0+q.len,x=n.x,z=n.z} leg.s1=leg.s0
            legs[#legs+1]=leg
        end
        piece,d,at=q,qd,qd>0 and 0 or q.len
    end
    leg.s1+=d*(o.beyond or 0)
    for _,l in ipairs(legs) do if not l.road.closed then l.s0=clamp(l.s0,0,l.road.len) l.s1=clamp(l.s1,0,l.road.len) end end
    return legs,len,uturn,there
end

-- Which lane? obs[1..n]: things on the line with s,d (along, right), v,w (their speed along and across), long (extra length).
-- Returns the lane and the speed that keeps clear of what is in it. `want`: speed, `lane`: where one would like to be.
function Chase.lane(obs,n,s,d,speed,lane,want,lo,hi,close)
    local count=clamp(math.ceil((hi-lo)/4.5),1,11)
    local pick,cheap,limit=lane,1e9,want
    for i=0,count+1 do
        local q=i<=count and lo+i/count*(hi-lo) or lane
        local cost=abs(q-lane)*(close and .9 or .34)+abs(q-d)*.22+(q<-3 and not close and 2.4 or 0)
        local hold=want
        for j=1,n do
            local o=obs[j]
            local space=o.s-s-16.4-o.long
            local closing=speed-o.v
            local t=space>0 and (closing>1 and space/closing or 99) or 0
            local side=abs(o.d+o.w*min(t,2.5)-q)
            if side<7.7+(o.long>3 and 1.5 or 0) then
                if space>-30 and space<=0 then
                    -- beside us: do not move into it
                    if abs(o.d-q)<abs(o.d-d)-.3 or abs(o.d-q)<6.2 then cost+=26*(1-side/9.5)+4 end
                elseif t<3.4 then
                    cost+=34*(1-t/3.4)+3
                    hold=min(hold,max(0,o.v)+max(0,space-5)*1.25)
                elseif space<70 and o.v<want-20 then cost+=6*(1-space/70) hold=min(hold,max(0,o.v)+space*1.25) end
            end
        end
        if cost<cheap then pick,cheap,limit=q,cost,hold end
    end
    return pick,limit
end

-- ===================================================================== the police of one player
-- c: R,D,G,flow,street,spec (police car), make(kind)->body, sight(from,body), state()->v,spec,index,paint, wanted(), searching(),
-- say(op,...) to the server, note(text), view()->position and look of the camera, clear(pos,pos) free line, label (stars)
-- spikes: one tyre is gone, the others are hurt: the car still drives, but no longer runs away
function Chase.burst(v,first)
    if v.run==3 then return false end -- R148: bulletproof tyres: spikes break on them
    if v.run==2 then v.corners[first]=max(v.corners[first],.5) v.drag=max(v.drag or 0,3) return true end -- run-flat: one of them limps
    local cr=v.corners cr[first]=max(cr[first],.94)
    for i=1,4 do if i~=first then cr[i]=max(cr[i],.55) end end
    v.limp=0 for i=1,4 do if cr[i]>=.92 then v.limp+=1 end end
    v.toe=(cr[3]-cr[1])*.125+(cr[4]-cr[2])*.044
    v.drag=max(v.drag or 0,(cr[1]^2+cr[2]^2+cr[3]^2+cr[4]^2)*2.12+v.limp*4.8)
    return true
end
function Chase.new(c)
    local R,D,flow,street=c.R,c.D,c.flow,c.street
    local net=Chase.graph(R)
    local M={net=net,stats={}}
    local cops=street.cops
    local now=0
    local rnd=c.random or math.random
    local know={x=0,z=0,yaw=0,speed=0,at=0}   -- what the police know about the suspect
    local near={}                              -- street cars around the chase, refreshed ten times a second
    local pool={}                              -- finished police cars waiting for the next chase
    local spawnAt,scanAt,seenAt,orderAt,sentAt,noteAt,turnOf=0,0,-99,0,-99,-99,0
    local stopped,dt_=0,0
    street.searching=false street.search=0

    local function release(cop)
        if cop.siren then cop.siren:Destroy() cop.siren=nil end
        if cop.model then
            if c.store and not cop.dead and not cop.guns and cop.v.serial==0 and #pool<4 then c.store(cop) pool[#pool+1]=cop
            else cop.model:Destroy() cop.model=nil end
        end
    end
    local function drop(i) release(cops[i]) table.remove(cops,i) end
    function M.clear()
        for i=#cops,1,-1 do drop(i) end
        M.unblock()
        street.searching=false street.search=0
    end
    -- would the player see a car appear here?
    local function inView(x,z,far)
        local eye,look=c.view()
        local dx,dz=x-eye.X,z-eye.Z
        local d=sqrt(dx*dx+dz*dz)
        if d>(far or 620) then return false end
        if d>60 and (dx*look.X+dz*look.Z)/(d*max(.05,sqrt(look.X^2+look.Z^2)))<.42 then return false end
        return c.clear(eye,Vector3.new(x,3.4,z))
    end
    M.inView=inView

    -- ---------- arriving ----------
    local function crowded(x,z,r)
        for _,a in ipairs(near) do if (a.x-x)^2+(a.z-z)^2<r*r then return true end end
        for _,k in ipairs(cops) do if (k.v.x-x)^2+(k.v.z-z)^2<26^2 then return true end end
        return false
    end
    -- R125: a patrol car is put together ahead of time, a little every frame (client: the builder); made in the frame it was needed in it
    -- took 9 ms of it. How many of a kind stand ready, what is missing for these stars and for the next ones:
    local asked={}
    local function ready(unit) local n=0 for _,p in ipairs(pool) do if (p.unit or "patrol")==unit then n+=1 end end return n end
    function M.stock()
        for unit,a in pairs(asked) do if ready(unit)<a.n then return unit end end
        local stars=street.stars or 0
        for _,k in ipairs({stars,min(5,stars+1)}) do
            local need={} for _,u in ipairs(Force.tier(k).cars) do need[u]=(need[u] or 0)+1 end
            for _,u in ipairs(Force.tier(k).cars) do
                local have=ready(u) for _,q in ipairs(cops) do if (q.unit or "patrol")==u and not q.dead and not q.leave then have+=1 end end
                if have<need[u] and #pool<6 then return u end
            end
        end
    end
    function M.keep(unit,cop) cop.unit=unit cop.heavy=unit=="heavy" or unit=="swat" or unit=="army" pool[#pool+1]=cop end
    local function soon(unit,n) -- true: it is being put together, come again a moment later
        if ready(unit)>=n then asked[unit]=nil return false end
        if not c.builds or not c.builds() then return false end
        local a=asked[unit] if not a then a={n=n,at=now} asked[unit]=a end a.n=max(a.n,n)
        if now-a.at>4 then return false end -- R131: the asking stays until a car is there: without a place in the street the four seconds began anew each time
        return true
    end
    local misses=0
    local function spawnSpot(again)
        -- R133: a car that is called drives here from 170-290 m away (before: 60-120 m, it was simply there); one that takes the next street
        -- comes from nearer. Round a corner or behind the back. No street that far (the edge of the city): the old ring.
        local far=not again and misses<14
        local lead=min(know.speed*2.6,420)
        local kx,kz=know.x+sin(know.yaw)*lead,know.z-cos(know.yaw)*lead
        local g,gt=net.locate(kx,kz)
        local dist=net.tree(g,gt)
        local best,score=nil,1e9
        for _=1,9 do
            local a,r=rnd()*2*pi,(far and 640 or again and 330 or 230)+rnd()*(far and 330 or 230)
            -- a runaway is met from the front and from the side streets ahead of him
            local e,t,dx,dz,half=net.locate(know.x+(kx-know.x)*.55+cos(a)*r,know.z+(kz-know.z)*.55+sin(a)*r)
            t=clamp(t,20,max(20,e.len-20))
            local x,z=net.at(e.road,e.s0+t)
            local d=sqrt((x-know.x)^2+(z-know.z)^2)
            local way=e==g and abs(gt-t) or min(t+dist[e.a.id],e.len-t+dist[e.b.id])
            local dir=(e==g and gt>t or e~=g and e.len-t+dist[e.b.id]<t+dist[e.a.id]) and 1 or -1
            local cost=far and abs(way-950) or way
            if d>(far and 560 or again and 300 or 190) and d<(far and 1050 or 660) and cost<score and way<(far and 1900 or 1200) then
                x,z,dx,dz=net.at(e.road,e.s0+t)
                local lane=min(half*.28,8)
                x-=dz*dir*lane z+=dx*dir*lane
                if not crowded(x,z,30) and not inView(x,z) then best,score={x=x,y=0,z=z,yaw=math.atan2(dx*dir,-dz*dir)},cost end
            end
        end
        return best,score
    end
    local function spawnCop(unit)
        if soon(unit,1) then return false end
        local at=spawnSpot()
        if not at then misses+=1 return false end
        misses=0
        local heavy=unit=="heavy" or unit=="swat" or unit=="army"
        local cop
        for i,p in ipairs(pool) do if (p.unit or "patrol")==unit then cop=table.remove(pool,i) break end end
        if not cop then cop=c.make(unit) if not cop then return false end end
        cop.unit=unit cop.heavy=heavy cop.retire=nil cop.check=nil
        cop.v=D.start(at) cop.v.y=R.lift(at.x,at.z) cop.v.speed=65
        cop.spec=(unit=="swat" or unit=="army") and c.swatSpec or heavy and c.heavySpec or unit=="fast" and c.fastSpec or c.spec
        cop.serial=0 cop.stuck=0 cop.back=0 cop.lat=0 cop.lane=0 cop.want=60 cop.s=0 cop.fails=0
        cop.thinkAt=0 cop.routeAt=0 cop.line=nil cop.out=nil cop.parked=nil cop.leave=nil cop.role="tail" cop.pit=nil cop.goal=nil cop.lost=nil cop.met=nil cop.missed=nil cop.born=now cop.hitAt=-9
        cop.box=cop.box or {cool=0,extra=0}
        local big=unit=="swat" or unit=="army" cop.box.mass=big and 5600 or heavy and 2600 or 1750 cop.box.extra=big and 2 or 0 cop.box.half=big and 4.1 or nil cop.slide=nil cop.pushed=nil
        if c.show then c.show(cop) end
        cops[#cops+1]=cop
        M.stats.spawned=(M.stats.spawned or 0)+1
        return true
    end

    -- ---------- the way ----------
    local function way(cop)
        local cv=cop.v
        local e,t,dx,dz=net.locate(cv.x,cv.z)
        local vx,vz=sin(cv.yaw),-cos(cv.yaw)
        local dir=vx*dx+vz*dz>=0 and 1 or -1
        local g,gt,legs,len,uturn
        local there=true
        cop.lead=false
        local o={back=60,beyond=190,uturn=cop.v.speed>70 and 330 or 200}
        local cap=300
        if cop.leave or street.searching then
            local q=cop.goal
            if not q then return end
            g,gt=net.locate(q.x,q.z) o.beyond=40
        else
            g,gt=net.locate(know.x,know.z)
            if cop.role=="cut" and cop.cut then
                g,gt=net.locate(cop.cut.x,cop.cut.z) o.shy=know.piece and know.piece.road o.beyond=30
            end
            -- ahead of the suspect and going the same way: stay in front of him instead of turning round
            local rx,rz=know.x-cv.x,know.z-cv.z
            local kx,kz=sin(know.yaw),-cos(know.yaw)
            local behind=-(rx*vx+rz*vz)
            if know.speed>14 and vx*kx+vz*kz>.75 and behind>6 and behind<170 and abs(rx*vz-rz*vx)<40 then
                cop.lead=true
                local r=e.road
                legs={{road=r,s0=e.s0+t-dir*230,s1=e.s0+t+dir*380}}
                if not r.closed then
                    legs[1].s0=clamp(legs[1].s0,0,r.len) legs[1].s1=clamp(legs[1].s1,0,r.len)
                    if abs(legs[1].s1-e.s0-t)<90 then cop.lead=false legs=nil end
                end
            end
        end
        if not legs then legs,len,uturn,there=Chase.route(net,e,t,dir,g,gt,o) end
        cop.dist=len or 0 cop.there=there -- does the line reach him already?
        local L=Chase.lay(net,legs,cap)
        if not L then return end
        if cop.line then
            -- the new line may run the other way: right becomes left
            local a=cop.line.yaw[clamp(floor(cop.s/STEP)+1,1,cop.line.n)]
            local b=L.yaw[clamp(floor(Chase.project(L,cv.x,cv.z)/STEP)+1,1,L.n)]
            if cos(a-b)<-.5 then cop.lat=-cop.lat cop.lane=-cop.lane end
        end
        cop.line=L cop.uturn=uturn
        cop.s=Chase.project(L,cv.x,cv.z)
        cop.ps=nil
        M.stats.routes=(M.stats.routes or 0)+1
    end

    -- ---------- who does what ----------
    local function orders(stars)
        local list={}
        for _,k in ipairs(cops) do if not k.dead and not k.leave and not k.out then list[#list+1]=k end end
        table.sort(list,function(a,b) return (a.far or 1e9)<(b.far or 1e9) end)
        local roles=Force.tier(max(1,stars)).roles
        local free={} for i=1,#roles do free[i]=roles[i] end
        -- the big car rams, the one farthest away cuts off; the rest take what is left, near ones first
        for _,k in ipairs(list) do k.next=nil end
        local function give(k,i) k.next=table.remove(free,i) end
        for i=#free,1,-1 do if free[i]=="heavy" then for _,k in ipairs(list) do if k.heavy and not k.next then give(k,i) break end end end end
        if #list>=3 then
            local i=table.find(free,"cut")
            if i then
                local k=list[#list]
                if not k.next and (k.far or 0)>130 then give(k,i) end
            end
        end
        for _,k in ipairs(list) do if not k.next then
            local i=1
            while free[i]=="cut" or free[i]=="heavy" do i+=1 end
            if free[i] then
                -- keep the side one is already on
                if (free[i]=="left" and k.role=="right" or free[i]=="right" and k.role=="left") then local j=table.find(free,k.role) if j then i=j end end
                give(k,i)
            else k.next="tail" end
        end end
        for _,k in ipairs(list) do
            if k.role~=k.next then k.role=k.next k.pit=nil k.cut=nil k.routeAt=min(k.routeAt,now) end
            if k.role=="cut" then
                -- the first junction ahead of the suspect that this car reaches before him
                local e,t,dx,dz=net.locate(know.x,know.z)
                local ux,uz=sin(know.yaw),-cos(know.yaw)
                local d=ux*dx+uz*dz>=0 and 1 or -1
                local n=d>0 and e.b or e.a
                local s=d>0 and e.len-t or t
                local cut
                for _=1,5 do
                    if s>110 then
                        local g,gt=net.locate(k.v.x,k.v.z)
                        local dist=net.tree(g,gt,e.road)
                        cut={x=n.x,z=n.z}
                        if dist[n.id]/max(90,min(150,know.speed+30))<s/max(30,know.speed)+.5 then break end
                    end
                    local q=net.ahead(n,e,ux,uz)
                    if not q or s>1500 then break end
                    s+=q.len n=q.a==n and q.b or q.a e=q
                end
                if cut and (not k.cut or (k.cut.x-cut.x)^2+(k.cut.z-cut.z)^2>40^2) then k.cut=cut k.routeAt=min(k.routeAt,now) end
            end
        end
    end
    local function searchPoint(cop,spread)
        -- another street round the place where he was last seen, not one a colleague is already looking at
        local best,score=nil,-1e9
        for _=1,6 do
            local a,r=rnd()*2*pi,spread*(.35+.65*rnd())
            local e,t=net.locate(know.x+cos(a)*r,know.z+sin(a)*r)
            local x,z=net.at(e.road,e.s0+t)
            local s=-.3*sqrt((x-cop.v.x)^2+(z-cop.v.z)^2)
            for _,k in ipairs(cops) do if k~=cop and k.goal then s+=min(300,sqrt((k.goal.x-x)^2+(k.goal.z-z)^2)) end end
            if s>score and (x-cop.v.x)^2+(z-cop.v.z)^2>90^2 then best,score={x=x,z=z},s end
        end
        return best
    end

    -- ---------- decisions of one car, eight times a second ----------
    local function think(cop,stars,foot)
        local cv=cop.v
        local dx,dz=know.x-cv.x,know.z-cv.z
        local dist=sqrt(dx*dx+dz*dz)
        cop.far=dist if dist<200 then cop.met=true end
        local hunting=not street.searching and not cop.leave
        if not hunting then
            local q=cop.goal
            if q and (q.x-cv.x)^2+(q.z-cv.z)^2<48^2 then q=nil end
            if not q then
                if cop.leave then
                    local e,t=net.locate(cv.x,cv.z)
                    local u=cv.x*2-know.x local w=cv.z*2-know.z
                    local l=max(1,sqrt((u-cv.x)^2+(w-cv.z)^2))
                    q={x=cv.x+(u-cv.x)/l*700,z=cv.z+(w-cv.z)/l*700}
                    q.x=clamp(q.x,R.origin-2700,R.origin+6800) q.z=clamp(q.z,50,4200)
                elseif not cop.been then
                    cop.been=true
                    local e,t=net.locate(know.x+sin(know.yaw)*know.speed*1.6,know.z-cos(know.yaw)*know.speed*1.6)
                    local x,z=net.at(e.road,e.s0+t) q={x=x,z=z}
                else q=searchPoint(cop,min(700,150+(now-know.at)*24)) end
                cop.goal=q cop.routeAt=now
            end
        else cop.goal=nil end
        if now>=cop.routeAt or not cop.line then
            cop.routeAt=now+(dist<160 and .28 or .55)+rnd()*.08
            way(cop)
        end
        local L=cop.line
        if not L then return end
        local s,d=Chase.project(L,cv.x,cv.z,cop.s,8)
        cop.s=s
        local half=L.half[clamp(floor(s/STEP)+3,1,L.n)]
        local room=max(2,half-HALF)
        local speed=cv.speed
        local tier=Force.tier(max(1,stars))
        local cap=min(tier.limit,max(168,(street.top or 230)*tier.share)+(cop.unit=="fast" and 18 or 0))
        if cop.guns and cop.guns.flat then local n=0 for _ in pairs(cop.guns.flat) do n+=1 end cap*=max(.1,1-.28*n) end -- R75: shot tyres
        if not cop.met then cap=min(cap,max(125,know.speed+60)) end -- R133: on the way here it drives like a car, and can be watched on the map
        cop.cap=cap
        local want,lane=cap,min(half*.16,5)
        local close=false
        local ram=false
        cop.stop=false
        if hunting and not cop.there then cop.ps=nil
        elseif hunting then
            local ps,pd=Chase.project(L,know.x,know.z)
            cop.ps,cop.pd=ps,pd
            local pl=L.yaw[clamp(floor(ps/STEP)+1,1,L.n)]
            local along=know.speed*cos(know.yaw-pl)
            local gap=ps-s
            if foot or stopped>.7 then
                -- he stands: pull up on this side of him, the next car beside or behind the first
                local rank=0
                for _,k in ipairs(cops) do if k~=cop and not k.dead and not k.leave and k.far and (k.out or k.far<dist) and (k.far<120) then
                    local side=(k.v.x-know.x)*(cv.x-know.x)+(k.v.z-know.z)*(cv.z-know.z)
                    if side>0 then rank+=1 end
                end end
                lane=clamp((foot and 0 or clamp(pd,-room,room))+({0,8.6,-8.6,0})[min(rank,3)+1],-room,room)
                local hold=ps-(foot and 34 or 21)-(rank>=3 and 19 or 0)-(rank>0 and 3 or 0)
                want=min(cap,sqrt(2*44*max(0,hold-s)))
                close=gap<90
                cop.stop=hold-s<6 or dist<(foot and 30 or 19) or dist<44 and speed<9
                if cop.stop then want=0 end
            elseif cop.role=="cut" and cop.cut and dist>95 then
                local cs=Chase.project(L,cop.cut.x,cop.cut.z)
                want=min(cap,30+sqrt(2*46*max(0,cs-14-s)))
                if cs-s<70 then want=min(cap,sqrt(2*46*max(0,cs-12-s))) end
                lane=0
            elseif cop.lead then
                -- in front of him: let him come, then slow him down
                want=clamp(along-(gap>-60 and 14 or 26),18,cap)
                lane=clamp(pd,-room,room) close=true
                if tier.soft then lane=clamp(pd>0 and pd-10 or pd+10,-room,room) want=max(want,along) end
            elseif along<-12 and gap<260 then
                -- he comes towards us: slow down, keep to the right, turn behind him
                want=max(38,min(cap,gap*.55)) lane=room*.62 close=true
            elseif gap<150 then
                close=gap<70
                local back,side=30,0
                local role=cop.role
                if role=="cut" then role="tail" end
                if along<40 then role="tail" end
                if role=="tail" then 
                    -- one behind the other, each a little to its own side
                    local rank=0
                    for _,k in ipairs(cops) do if k~=cop and k.ps and not k.out and not k.leave and (k.role=="tail" or along<40) and k.ps-k.s>0 and k.ps-k.s<gap then rank+=1 end end
                    back=(tier.soft and 36 or 25)+min(rank,3)*19 side=tier.soft and 0 or (rank%2==0 and 4 or -4)
                elseif role=="left" then back=-3 side=-9.4
                elseif role=="right" then back=-3 side=9.4
                elseif role=="heavy" then back=21 end
                if role=="pit" then
                    -- beside his rear wheel, then a short pull into it; then drop back and do it again
                    local p=cop.pit
                    if not p then p={side=d<pd and -1 or 1,wait=now+.8} cop.pit=p end
                    if p.strike and now>p.strike then p.strike=nil p.wait=now+3.2+rnd()*1.6 p.side=-p.side end
                    if p.strike then back,side=8,-p.side*3 ram=true
                    elseif now<p.wait then back,side=26,p.side*5
                    else
                        back,side=11.5,p.side*8.8
                        if abs(gap-11.5)<5 and abs(d-pd-side)<2.6 and abs(speed-along)<24 and along>50 then p.strike=now+.95 end
                    end
                elseif role=="heavy" then
                    local p=cop.pit
                    if not p then p={wait=now+1} cop.pit=p end
                    if p.strike and (now>p.strike or cop.hitAt>p.wait) then p.strike=nil p.wait=now+2.6+rnd() end
                    if p.strike then back=4 ram=true elseif now>p.wait and gap<44 and abs(d-pd)<4 then p.strike=now+1.6 end
                end
                lane=pd+side
                if abs(lane)>room then
                    -- no room on that side: stay behind him instead of driving on the pavement
                    if role=="left" or role=="right" or role=="pit" and not ram then
                        if side~=0 and abs(pd-side)<=room and cop.pit then cop.pit.side=-cop.pit.side lane=pd-side
                        else back=max(back,25) end
                    end
                    lane=clamp(lane,-room,room)
                end
                local err=gap-back
                want=clamp(along+clamp(err*(ram and 1.6 or .95),-42,46),0,cap)
                if err>60 then want=cap end
            end
        elseif cop.leave then want=62 lane=half*.3
        else want=min(cap,(now-know.at<7 or dist>420) and 170 or 92) lane=half*.2 end
        -- ---------- the lane: what stands or drives in the way ----------
        -- through a corner everybody keeps near the middle line: the posts stand on the inside
        local lo,hi=-room,room
        do
            local a=clamp(floor(s/STEP),1,L.n) local b=min(L.n,a+max(4,floor(speed*.55/STEP)))
            for i=a,b,2 do
                local k=L.k[i]
                if k>.011 then lo,hi=max(lo,-8),min(hi,.5) elseif k<-.011 then lo,hi=max(lo,-.5),min(hi,8) end
            end
        end
        lane=clamp(lane,lo,hi)
        local obs=cop.obs or {} cop.obs=obs
        local n=0
        local function add(x,z,yaw,vel,extra,who)
            local ox,oz=x-cv.x,z-cv.z
            if ox*ox+oz*oz>170^2 then return end
            local os,od,oi=Chase.project(L,x,z,s,20)
            if os<s-24 or os>s+165 or abs(od)>half+26 then return end
            n+=1
            local o=obs[n] or {} obs[n]=o
            local rel=turn(yaw-L.yaw[oi])
            o.s,o.d,o.v,o.w,o.long,o.who=os,od,vel*cos(rel),vel*sin(rel),extra+abs(sin(rel))*4.2,who
        end
        for _,a in ipairs(near) do add(a.x,a.z,a.yaw,a.velocity,a.extra or 0) end
        for _,k in ipairs(cops) do if k~=cop then add(k.v.x,k.v.z,k.v.yaw,k.v.speed,0,"cop") end end
        if hunting and not ram and not street.on then add(know.x,know.z,know.yaw,know.speed,0,"him") end
        if M.block then for _,b in ipairs(M.block.cars) do add(b.x,b.z,b.yaw,0,2) end end
        local slowest=want
        if n>0 then lane,slowest=Chase.lane(obs,n,s,d,speed,lane,want,lo,hi,close) end
        if hunting and dist<34 and know.speed<14 and not ram then slowest=min(slowest,max(0,(dist-20)*1.6)) end
        cop.lane=lane cop.want=min(want,slowest) cop.ram=ram
        -- the siren clears the street ahead; when searching only the lamps turn
        cop.quiet=not hunting
    end

    -- ---------- driving, every frame ----------
    local function reposition(cop)
        if inView(cop.v.x,cop.v.z,900) then return false end
        local at=spawnSpot(true)
        if not at then return false end
        cop.v=D.start(at) cop.v.y=R.lift(at.x,at.z) cop.v.speed=60 cop.serial=0 cop.line=nil cop.routeAt=0 cop.stuck=0 cop.back=0 cop.fails=0 cop.lat=0
        M.stats.moved=(M.stats.moved or 0)+1
        return true
    end
    local function drive(cop,dt)
        local cv=cop.v
        local L=cop.line
        local gas,steer,lock=0,0,false
        if L then
            local s,d=Chase.project(L,cv.x,cv.z,cop.s,5)
            cop.s=s cop.off=d
            local speed=abs(cv.speed)
            local rate=(cop.ram and 34 or clamp(speed*.24,7,19))*dt
            cop.lat+=clamp(cop.lane-cop.lat,-rate,rate)
            local j=clamp(floor(s/STEP)+1,1,L.n)
            local curve=max(abs(L.k[j]),abs(L.k[min(L.n,j+2)]),abs(L.k[min(L.n,j+4)]))
            local look=curve>.011 and clamp(6+speed*.19,10,30) or clamp(9+speed*.3,14,64)
            local tx,tz=Chase.point(L,s+look,cop.lat)
            local a=turn(math.atan2(tx-cv.x,-(tz-cv.z))-cv.yaw)
            local i=clamp(floor((s+speed*.12)/STEP)+1,1,L.n)
            local bend=L.k[i]
            local limit=L.top[i]*(1-clamp(bend*cop.lat,-.35,.35)*.5)
            local target=min(cop.want,limit)
            local wrong=abs(turn(L.yaw[clamp(floor(s/STEP)+1,1,L.n)]-cv.yaw))
            local reach=sqrt((tx-cv.x)^2+(tz-cv.z)^2)
            local most=min(speed*.067,2.01,122*cop.spec.grip/max(1,speed))
            steer=clamp(2*speed*sin(a)/max(8,reach)/max(.05,most),-1,1)
            if wrong>1.75 and abs(a)>1.2 then
                -- facing the wrong way: brake, then swing the tail round towards the free side of the road
                if not cop.swing and speed>44 then steer=clamp(-turn(cv.yaw-L.yaw[clamp(floor(s/STEP)+1,1,L.n)]-pi)*1.6,-.5,.5) target=20
                else
                    if not cop.swing then cop.swing=d<0 and -1 or 1 end
                    steer=cop.swing target=min(target,30) lock=speed>20
                end
            elseif abs(a)>1.1 then cop.swing=nil target=min(target,30) steer=a>0 and 1 or -1
            else cop.swing=nil if abs(a)>.5 then target=min(target,62) end end
            gas=clamp((target-cv.speed)/(target<cv.speed and 5 or 9),-1,1)
            if target<1 and speed<2.5 then gas=0 lock=true end
            if cop.back>0 then
                cop.back-=dt gas=-1 lock=false
                steer=-(a>0 and 1 or -1)
                if cop.back<=0 then cop.swing=nil end
            elseif target>9 and speed<4 then
                cop.stuck+=dt
                -- against the suspect's car or behind a colleague one waits a moment longer before backing out
                if cop.stuck>((cop.far or 99)<30 and 1.1 or .45) then
                    cop.stuck=0 cop.fails+=1 cop.back=.5+.25*min(cop.fails,3) cop.routeAt=0
                    M.stats.reversed=(M.stats.reversed or 0)+1
                    if cop.fails>=3 and reposition(cop) then return end
                end
            else cop.stuck=max(0,cop.stuck-dt) if speed>30 then cop.fails=0 end end
        end
        local steps=max(1,floor(dt*((cop.far or 0)>170 and 60 or 90)+.5))
        for _=1,steps do
            if not D.step(R,cop.spec,cv,gas,steer,lock,dt/steps) then cop.lost=true return end
        end
        cv.noLift=true -- a patrol car that lies on its back stays there
        if cv.failed and not cop.dead then cop.lost=cop.lost or not inView(cv.x,cv.z,500) end
    end
    local function bodies(cop,v,foot)
        -- street cars and colleagues are solid; the suspect's car is met through the normal crash model
        local cv=cop.v
        for _,a in ipairs(near) do
            local ox,oz=a.x-cv.x,a.z-cv.z
            if ox*ox+oz*oz<(22+(a.extra or 0))^2 then
                -- R58: shoved out of the way by its weight; the patrol car loses speed but does not stop
                if flow:shove(cv,a,D)>16 then M.stats.traffic=(M.stats.traffic or 0)+1 end
            end
        end
        for _,k in ipairs(cops) do if k~=cop then
            local o=k.v
            -- right of way: whoever is nearer to the suspect drives on, the other one gives way
            if (o.x-cv.x)^2+(o.z-cv.z)^2<19^2 and (k.out or (k.far or 0)<=(cop.far or 0)) then
                local b=k.box b.x,b.y,b.z,b.yaw,b.velocity=o.x,o.y,o.z,o.yaw,o.speed
                if D.separate(cv,b) then M.stats.cops=(M.stats.cops or 0)+dt_ end
            end
        end end
        if M.block then for _,b in ipairs(M.block.cars) do if (b.x-cv.x)^2+(b.z-cv.z)^2<20^2 then D.separate(cv,b) end end end
        for _,b in ipairs(street.solid or {}) do if (b.x-cv.x)^2+(b.z-cv.z)^2<26^2 then D.separate(cv,b) end end
        if foot then return end
        local ox,oz=v.x-cv.x,v.z-cv.z
        if ox*ox+oz*oz<26^2 then
            local b=cop.box b.x,b.y,b.z,b.yaw,b.velocity=cv.x,cv.y,cv.z,cv.yaw,cv.speed
            local closing=sqrt((sin(cv.travel)*cv.speed-sin(v.travel)*v.speed)^2+(cos(cv.travel)*cv.speed-cos(v.travel)*v.speed)^2)
            local truck=(b.mass or 0)>4000 -- six tons do not give way to a car, not even at walking pace
            if (truck or v.cool<=0 and closing>19) and not Force.tier(street.stars).soft then
                local struck=D.contact(v,b,0,0)
                if truck and not struck then
                    local o=b.out b.out=nil
                    if o then D.setVelocity(cv,o.vx,o.vz) cv.twist=clamp(o.w,-1.2,1.2) end
                    return
                end
                if struck then
                    local u,w=sin(cv.yaw),cos(cv.yaw)
                    D.impact(cv,max(8,closing*.7),clamp((ox*w+oz*u)/4,-1,1),clamp((ox*u-oz*w)/8,-1,1),"car")
                    local o=b.out b.out=nil
                    if o then D.setVelocity(cv,o.vx,o.vz) cv.twist=clamp(o.w,-2.6,2.6) end
                    cop.hitAt=now
                    M.stats.hits=(M.stats.hits or 0)+1
                    M.stats.first=M.stats.first or now
                    return
                end
            end
            -- a soft touch: the patrol car gives way, the suspect's car is not pushed about
            local h=street.mine or {extra=0} street.mine=h
            h.x,h.y,h.z,h.yaw,h.velocity=v.x,v.y,v.z,v.yaw,v.speed
            local before=cv.speed
            if D.separate(cv,h) then
                -- pushing a patrol car out of the way is possible, but slow work
                cv.speed=before*.9+v.speed*cos(v.yaw-cv.yaw)*.1
                if v.speed>9 and (cv.x-v.x)*sin(v.yaw)-(cv.z-v.z)*cos(v.yaw)>5 then v.speed-=min(v.speed-8,dt_*70) end
            end
        end
    end

    -- R73: a police car whose crew is outside, or a wrecked one, was never asked for a collision: one drove straight through it.
    -- It is a heavy body that stands there: it stops the suspect, and a strong blow pushes it a little way.
    local function standing(k,v,foot,dt)
        local cv=k.v
        local f=k.slide
        if f then -- R81: it slides like every other car that was hit: handbrake on, tyres locked, walls stop it
            local sp=sqrt(f.vx^2+f.vz^2)
            if sp>.01 then
                local q=max(0,sp-(42+12*abs(f.vx*cos(cv.yaw)+f.vz*sin(cv.yaw))/sp)*dt)/sp
                f.vx*=q f.vz*=q sp*=q
            end
            f.w-=clamp(f.w,-5.6*dt,5.6*dt)
            cv.x+=f.vx*dt cv.z+=f.vz*dt cv.yaw+=f.w*dt
            if sp>2 and R.space and R.space.push then
                local push,nx,nz=R.space.push(cv.x,cv.z,cv.y,cv.yaw,7.7+(k.box.extra or 0),f.vx,f.vz)
                if push>0 then
                    cv.x+=nx*push cv.z+=nz*push
                    local into=f.vx*nx+f.vz*nz
                    if into<0 then f.vx-=1.15*into*nx f.vz-=1.15*into*nz f.w*=.6 end
                end
            end
            if sp<1 and abs(f.w)<.12 then k.slide=nil end
        end
        if foot or abs(v.y-cv.y)>6 then return end
        local ox,oz=v.x-cv.x,v.z-cv.z
        if ox*ox+oz*oz>28^2 then return end
        local b=k.box b.x,b.y,b.z,b.yaw,b.velocity,b.free=cv.x,cv.y,cv.z,cv.yaw,0,k.slide
        local px,pz,ps=v.x,v.z,v.speed
        if D.contact(v,b,0,0) then M.stats.hits=(M.stats.hits or 0)+1 end
        local o=b.out b.out=nil b.free=nil
        if not o and (px~=v.x or pz~=v.z) then
            -- leaning on it at walking pace: it can be pushed aside slowly, a truck cannot
            local pace=b.mass>4000 and 0 or b.mass>2000 and 4.5 or 7
            local mx,mz=px-v.x,pz-v.z local far=sqrt(mx*mx+mz*mz)
            if pace>0 and far<.6 and (k.pushed or 0)<22 then -- not for ever: behind it there may be a house
                k.pushed=(k.pushed or 0)+far
                cv.x+=mx cv.z+=mz v.x,v.z=px,pz v.speed=clamp(ps,-pace,pace)
            end
        elseif o then
            k.slide={vx=clamp(o.vx,-120,120),vz=clamp(o.vz,-120,120),w=clamp(o.w,-3,3)} -- the masses are already in it
            cv.x+=o.x cv.z+=o.z
        end
    end
    -- ---------- sight and memory ----------
    -- A parked car among parked cars, another car or another colour than the one they are after: they have to come close.
    function M.range(v,foot)
        local r=foot and 150 or 330
        if street.disguise then r=min(r,75) end
        if not foot and abs(v.speed)<3 then
            for _,g in ipairs(R.greens or {}) do
                local x,z=v.x-R.origin,v.z
                if x>g[1] and x<g[3] and z>g[2] and z<g[4] then r=min(r,42) break end
            end
        end
        return r
    end
    local function look(v,tx,tz,foot,look_)
        if now<scanAt then return end
        scanAt=now+(street.searching and .22 or .4)
        local range=M.range(v,foot)
        local n=#cops
        for _=1,n do
            turnOf=turnOf%n+1
            local k=cops[turnOf]
            if k and not k.dead then
                local dx,dz=tx-k.v.x,tz-k.v.z
                local d=dx*dx+dz*dz
                -- ahead they see far, at their back only what is near
                local front=(dx*sin(k.v.yaw)-dz*cos(k.v.yaw))/max(1,sqrt(d))
                if d<(front>-.25 and range or range*.4)^2 then
                    if c.sight(k) then M.spot(tx,tz) end
                    return -- one ray at a time
                end
            end
        end
    end
    function M.spot()
        seenAt=now
        if street.searching then M.stats.found=(M.stats.found or 0)+1 end
        if now-sentAt>.7 then sentAt=now c.say("seen") end
    end
    M.log=function() return M.stats end

    -- ---------- somebody on foot takes one of their cars (R83) ----------
    -- which of them can be taken: it stands or crawls, is no wreck and there is a car of that body to drive
    function M.takable(k,x,z)
        local cv=k.v
        if k.dead or not k.model or k.guns and k.guns.burnt or not cv or abs(cv.speed)>14 or cv.tumble then return false end
        local far=(cv.x-x)^2+(cv.z-z)^2
        return far<30^2,far
    end
    function M.steal(k)
        for i,q in ipairs(cops) do if q==k then
            if not k.out then c.say("deploy",Vector3.new(k.v.x,k.v.y,k.v.z),k.v.yaw) end -- the crew jumps out
            local at={x=k.v.x,y=k.v.y,z=k.v.z,yaw=k.v.yaw}
            drop(i) spawnAt=max(spawnAt,now+4) orderAt=0
            M.stats.stolen=(M.stats.stolen or 0)+1
            return at
        end end
        local b=M.block
        for i,q in ipairs(b and b.cars or {}) do if q.cop==k then
            local at={x=q.x,y=q.y or 0,z=q.z,yaw=q.yaw}
            q.gone=true table.remove(b.cars,i) release(k)
            M.stats.stolen=(M.stats.stolen or 0)+1
            return at
        end end
    end

    -- ---------- the road block ----------
    local blockAt=0
    function M.unblock()
        local b=M.block
        if not b then return end
        for _,k in ipairs(b.cars) do k.gone=true k.cop.v=k.cop.v or {serial=0} release(k.cop) end
        if c.spikes then c.spikes(nil) end
        M.block=nil
    end
    local function roadBlock(stars,v)
        local b=M.block
        if b then
            if not Force.tier(stars).block then
                if not b.depart and c.spikes then c.spikes(nil) end
                b.depart=b.depart or now
                b.done=true
                if not inView(b.x,b.z,700) or now-b.depart>=120 then M.unblock() blockAt=now+24 end
                return
            end
            local dx,dz=v.x-b.x,v.z-b.z
            local along,side=dx*sin(b.yaw)-dz*cos(b.yaw),dx*cos(b.yaw)+dz*sin(b.yaw)
            -- the strip: 34 studs before the cars, everything but the gap
            -- A staffed checkpoint can engage a moving suspect. Send once
            -- from an actual stopped unit, within the server dispatch radius.
            if Force.tier(stars).block and not b.staffed and not street.searching and along<0
                and dx*dx+dz*dz<148^2 and math.abs(v.y)<6 and c.say then
                local unit=b.cars[1]
                if unit then
                    c.say("deploy",Vector3.new(unit.x,unit.y,unit.z),unit.yaw)
                    b.staffed=true
                    M.stats.staffed=(M.stats.staffed or 0)+1
                end
            end
            local q=along+34
            if b.last and (b.last<0)~=(q<0) and abs(q-b.last)<60 and not b.done then
                local l,r=side-3,side+3
                local a0,a1=b.s0,b.s1
                if r>a0 and l<a1 and abs(v.y)<2 then
                    b.done=true
                    local flat=Chase.burst(v,l>a0-1.5 and l<a1 and 1 or 3)
                    M.stats.spikes=(M.stats.spikes or 0)+1
                    if c.burst then c.burst(not flat) end
                end
            end
            b.last=q
            local d2=dx*dx+dz*dz
            for _,k in ipairs(b.cars) do
                if (v.x-k.x)^2+(v.z-k.z)^2<26^2 then
                    if D.contact(v,k,0,0) then M.stats.block=(M.stats.block or 0)+1 end
                    flow:loosen(k)
                end
            end
            local over=not Force.tier(stars).block or street.searching or now-b.at>45 or along>110 or d2>820^2
            if over and (d2>300^2 or now-b.at>70 or stars==0) and not inView(b.x,b.z,700) then M.unblock() blockAt=now+24 end
            return
        end
        if not Force.tier(stars).block or street.searching or street.on or now<blockAt or know.speed<62 or #cops<2 then return end
        blockAt=now+1.5
        local e,t,dx,dz=net.locate(v.x,v.z)
        local r=e.road
        if r.closed or r.cross or r.path then return end
        local d=(sin(v.yaw)*dx-cos(v.yaw)*dz)
        if abs(d)<.9 then return end
        d=d>0 and 1 or -1
        local s=e.s0+t
        for _,far in ipairs({470,540,610}) do
            local q=s+d*(far+v.speed*.6)
            local ok=q>90 and q<r.len-90
            for _,m in ipairs(r.marks) do if abs(m.s-q)<86 then ok=false end end
            if ok then
                local x,z,ux,uz,half=net.at(r,q)
                if not crowded(x,z,44) and not inView(x,z,430) then
                    if soon("patrol",2) then return end
                    local yaw=math.atan2(ux*d,-uz*d)
                    local gapSide=rnd()<.5 and -1 or 1
                    -- the gap runs along one side: as wide as a car and a half, in the strip and between the cars
                    local wide=13.5
                    local free0=gapSide>0 and half-wide or -half
                    local a0,a1=gapSide>0 and -half or -half+wide,gapSide>0 and half-wide or half
                    b={x=x,z=z,yaw=yaw,half=half,s0=a0,s1=a1,at=now,cars={}}
                    local mid=(a0+a1)/2
                    local span=a1-a0
                    for i=1,2 do
                        local lane=mid+(i==1 and -1 or 1)*max(0,span/2-7.6)
                        local cop
                        for j,p in ipairs(pool) do if not p.heavy then cop=table.remove(pool,j) break end end
                        cop=cop or c.make("patrol")
                        if cop then
                            local back=i==1 and 0 or 9
                            local ka={x=x+cos(yaw)*lane+sin(yaw)*back,y=0,z=z+sin(yaw)*lane-cos(yaw)*back,yaw=yaw+(i==1 and 1.25 or -1.35),velocity=0,cool=0,extra=0,mass=1750,cop=cop}
                            cop.v={x=ka.x,y=0,z=ka.z,yaw=ka.yaw,grade=0,speed=0,serial=0}
                            if c.show then c.show(cop,true) end
                            b.cars[i]=ka
                        end
                    end
                    if #b.cars<2 then M.block=b M.unblock() return end
                    M.block=b
                    if c.spikes then c.spikes({x=x-sin(yaw)*34,z=z+cos(yaw)*34,yaw=yaw,s0=a0,s1=a1,free=free0}) end
                    M.stats.blocks=(M.stats.blocks or 0)+1
                    return
                end
            end
        end
    end

    -- ---------- everything, every frame ----------
    local shownStars,blink=-1,-1
    local function stars_(n)
        local label=c.label
        if not label then return end
        local phase=street.searching and floor(now*2.6)%2 or 0
        local key=n*10+phase+(street.searching and 5 or 0)
        if key==shownStars then return end
        shownStars=key
        label.Text=n>0 and (string.rep("★",n)..string.rep("☆",5-n)) or ""
        label.TextTransparency=phase==1 and .62 or 0
    end
    function M.tick(dt,v,tx,tz,foot,stars,time)
        now=time
        dt_=dt
        if stars~=street.stars then
            if street.stars==0 and stars>0 then spawnAt=now+(Force.tier(stars).first or 14) misses=0 know.x,know.z,know.at,know.yaw,know.speed=tx,tz,now,v.yaw,v.speed seenAt=now end
            if stars>street.stars then
                if street.stars>0 then spawnAt=max(spawnAt,now+5) end
                M.hints=M.hints or {}
                if c.note and not M.hints[stars] then M.hints[stars]=true c.note(Force.tier(stars).hint) end
            end
            M.sampleAt=nil
            street.stars=stars orderAt=0
        end
        if stars==0 and #cops==0 and not M.block then
            if street.searching then street.searching=false street.search=0 end
            stars_(0) flow.sirens=nil flow.things=nil
            return
        end
        -- one truth about the search for the client and the server: the server's attributes
        local searching,progress=c.searching()
        if stars==0 then searching,progress=false,0 end
        if searching and not street.searching then know.at=now for _,k in ipairs(cops) do k.goal=nil k.been=nil k.routeAt=0 end end
        if not searching and street.searching then for _,k in ipairs(cops) do k.goal=nil k.routeAt=0 end orderAt=0 end
        street.searching,street.search=searching,progress
        -- another car or another colour while nobody was looking: they do not know it yet
        local mine=c.look and c.look() or 0
        if not searching then know.look=mine street.disguise=false
        elseif know.look~=mine then street.disguise=true end
        if not searching then
            know.x,know.z,know.yaw,know.speed=tx,tz,foot and know.yaw or v.travel or v.yaw,foot and 0 or abs(v.speed)
            if not foot and v.speed<-3 then know.yaw=turn(know.yaw+pi) end
        end
        -- standing, or pinned: hardly any way made in the last two seconds although the engine runs
        if now>=(M.markAt or 0) then
            M.pinned=M.markX~=nil and (v.x-M.markX)^2+(v.z-M.markZ)^2<11^2
            M.markAt,M.markX,M.markZ=now+2,v.x,v.z
        end
        stopped=(foot or abs(v.speed)<6 or M.pinned) and stopped+dt or 0
        if now>=(M.nearAt or 0) then
            M.nearAt=now+.1
            table.clear(near)
            for _,a in ipairs(flow.cars) do
                if a.x and (a.x-know.x)^2+(a.z-know.z)^2<620^2 and not (a.hidden and flow.time<a.hidden) and not (flow.closed and a.kind~=9) and flow.enabled then near[#near+1]=a end
            end
            know.piece=net.locate(know.x,know.z)
        end
        -- come and go
        local tier=Force.tier(stars)
        local want=#tier.cars
        local missing=Force.roster(cops,tier)
        local active=0
        for i=#cops,1,-1 do
            local k=cops[i]
            local d2=(k.v.x-tx)^2+(k.v.z-tz)^2
            if k.retire and not k.leave and not k.dead then
                k.leave=true k.goal=nil k.routeAt=0
                if k.out then k.out=nil k.parked=nil if c.doors then c.doors(k,false) end end
                k.gone=now+26
            end
            if k.dead and not k.missed then k.missed=true spawnAt=max(spawnAt,now+(tier.gap or 12)) end -- R133: a lost car is not made good at once
            if k.lost or k.dead and d2>260^2 or d2>(k.met and 1100 or 1700)^2 or k.out and d2>560^2
                or k.leave and (d2>230^2 and not inView(k.v.x,k.v.z,700)) then if not k.leave and not k.dead then spawnAt=max(spawnAt,now+(tier.gap or 12)*.5) end drop(i)
            elseif not k.leave and not k.dead then active+=1 end
        end
        if missing and active<want and now>=spawnAt and (not searching or active==0) then
            if spawnCop(missing) then spawnAt=now+tier.gap else spawnAt=now+.35 end
        end
        -- whoever was left far behind takes the next street: he comes back into play ahead of the runaway, never in view
        if stars>0 and not searching and now>=(M.recallAt or 0) then
            M.recallAt=now+1.1
            for _,k in ipairs(cops) do
                if not k.leave and not k.dead and not k.out and (k.far or 0)>340 and now-k.born>({45,32,26,22,18})[stars] and not (k.role=="cut" and k.far<700 and (k.cut and (k.cut.x-k.v.x)^2+(k.cut.z-k.v.z)^2<240^2)) and reposition(k) then k.born=now M.recallAt=now+({24,18,14,12,10})[stars] break end
            end
        end
        if stars>0 and now>=orderAt then orderAt=now+.8 if not searching then orders(stars) end end
        local hard=stars>0 and c.blocked and c.blocked() and max(stars,4) or stars -- R104: a lieutenant of the squad has closed the road
        if M.block or not foot and Force.tier(hard).block then roadBlock(hard,v) end
        if stars>0 then look(v,tx,tz,foot) end
        -- for the street traffic: who drives with a siren, and what stands in the way
        local sirens=street.sirens or {} street.sirens=sirens table.clear(sirens) flow.sirens=sirens
        local things=flow.things or {} flow.things=things table.clear(things)
        for _,k in ipairs(cops) do
            local b=k.thing or {kind=0,extra=0,mass=1750,lane=0} k.thing=b
            b.x,b.z,b.yaw,b.velocity,b.wreck=k.v.x,k.v.z,k.v.yaw,k.v.speed,abs(k.v.speed)<4 and (k.out~=nil or k.dead==true)
            things[#things+1]=b
        end
        Force.obstacle(street,things,D,v,foot)
        for _,b in ipairs(street.solid or {}) do -- R74: a cash truck that was stopped
            things[#things+1]=b
            if not foot and abs(v.y-b.y)<6 and (b.x-v.x)^2+(b.z-v.z)^2<26^2 then D.contact(v,b,0,0) b.out=nil end
        end
        if M.block then for _,b in ipairs(M.block.cars) do b.kind=0 b.wreck=true things[#things+1]=b end end
        for i,k in ipairs(cops) do
            if k.dead or k.out then standing(k,v,foot,dt) end
            if k.dead then continue end
            local cv=k.v
            local d=sqrt((tx-cv.x)^2+(tz-cv.z)^2)
            if k.out then
                -- the crew is outside; when the suspect drives off they run back and the car joins in again
                if not foot and stars>0 and (d>74 and abs(v.speed)>18 or d>150) and now>k.out+2 then
                    k.returnAt=k.returnAt or now+2.4
                    if now>k.returnAt then k.out=nil k.parked=nil k.returnAt=nil k.line=nil k.routeAt=0 if c.doors then c.doors(k,false) end end
                else k.returnAt=nil end
                cv.speed=0
            else
                if now>=k.thinkAt or not k.line then k.thinkAt=now+.115+.01*(i%3) think(k,stars,foot) end
                drive(k,dt)
                if not foot and not searching and not k.leave and not k.dead and abs(v.y-cv.y)<9 then
                    Force.windowStep(M,k,c,tier,now,d)
                end
                if not k.lost then bodies(k,v,foot) end
                if k.stop and abs(cv.speed)<3 and not searching and not k.leave and d<62 and (foot or stopped>1.1) then
                    k.out=now k.parked=true cv.speed=0
                    c.say("deploy",Vector3.new(cv.x,cv.y,cv.z),cv.yaw)
                    if c.doors then c.doors(k,true) end
                    M.stats.deployed=(M.stats.deployed or 0)+1
                    M.stats.stopped=M.stats.stopped or now
                end
                if not k.leave and not searching and abs(cv.speed)>12 then sirens[#sirens+1]=k end
                if tier.soft and not foot and not searching and d<95 and now-noteAt>14 and abs(v.speed)>20 then
                    noteAt=now if c.note then c.note("ПОЛИЦИЯ: ПРИМИТЕ ВПРАВО И ОСТАНОВИТЕСЬ") end
                end
            end
        end
        if c.pose then c.pose(cops,M.block,now) end
        stars_(stars)
    end
    function M.near() return near end
    function M.known() return know end
    return M
end

-- R83: the working light bar, right where the body has its own; the same for theirs and for one that was stolen
local BAR={police97_t3={w=3.4,y=5.12,z=1.15,h=.36,d=1.05},police_t3={w=4.15,y=5.34,z=1.40,h=.42,d=1.15},gclass_t3={w=4.7,y=6.99,z=.82,h=.34,d=1.05}}
BAR.gclass_v3=BAR.gclass_t3 BAR.bolide_t3={w=2.9,y=4.12,z=0,h=.24,d=.62} BAR.bolide_v3=BAR.bolide_t3 BAR.bastion_t3={w=4.4,y=8.06,z=-2,h=.42,d=1.15} BAR.bastion_v3=BAR.bastion_t3
function Chase.bar(m,kit,frame)
    local b=BAR[kit] if not b then return nil end
    local C,V=CFrame.new,Vector3.new
    local function put(size,cf,color,material,name)
        local p=Instance.new("Part") p.Name=name or "Bar"
        p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
        p.Size=size p.CFrame=cf p.Color=color p.Material=material p.Parent=m
        return p
    end
    local at=frame*C(0,b.y,b.z)
    put(V(b.w+.24,.14,b.d+.14),at*C(0,-b.h/2-.05,0),Color3.fromRGB(18,18,20),Enum.Material.Metal)
    put(V(b.w+.1,.07,b.d+.04),at*C(0,b.h/2+.03,0),Color3.fromRGB(24,25,28),Enum.Material.SmoothPlastic)
    local lights={}
    for i=1,4 do
        local col=i<=2 and Color3.fromRGB(255,36,36) or Color3.fromRGB(40,90,255)
        local p=put(V(b.w/4-.1,b.h,b.d),at*C((i-2.5)*b.w/4,0,0),col,Enum.Material.Neon,"Lens"..i)
        local l=Instance.new("PointLight") l.Color=i<=2 and Color3.fromRGB(255,120,104) or Color3.fromRGB(120,158,255) l.Range=21 l.Brightness=0 l.Parent=p
        p.Transparency=.72
        lights[i]={part=p,light=l,red=i<=2}
    end
    put(V(.5,.2,.08),at*C(0,0,-b.d/2-.03),Color3.fromRGB(255,255,240),Enum.Material.Neon)
    return lights
end
-- the rhythm of the lamps: 1 red, 2 blue, 0 dark
function Chase.beat(now) local b=floor(now*10)%8 return (b==0 or b==2) and 1 or (b==4 or b==6) and 2 or 0 end
function Chase.flash(lights,p)
    for _,l in ipairs(lights) do
        local on=p==(l.red and 1 or 2)
        l.part.Transparency=on and 0 or p==-1 and .8 or .72 l.light.Brightness=on and 1.25 or 0 -- R96: a glow that sweeps the street, not a blue carpet on it
    end
end
-- ===================================================================== on the player's device: bodies, lamps, sound
-- c: G,R,D,Motors,flow,street,player,ui,scene,ny,sound,foot (remote),label,character,look
function Chase.client(c)
    local G,street,player=c.G,c.street,c.player
    local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
    local function part(model,size,cf,color,material,o)
        local p=Instance.new("Part")
        p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
        p.Size=size p.CFrame=cf p.Color=color p.Material=material
        if o then for k,v in pairs(o) do p[k]=v end end
        p.Parent=model
        return p
    end
    local function make(kind,rest)
        local model3=G.trafficModel3
        if model3 and rest then local whole=model3 model3=function(name,paint) return whole(name,paint,nil,nil,rest) end end
        local heavy=kind=="heavy"
        local army=kind=="army"
        if (army or kind=="swat") and model3 then -- R89: one armoured car for both, one can drive it away
            local m=model3("bastion_t3",army and 0x4B5238 or 0x15181D)
            if m then
                c.armour.boards(m,m:GetPivot(),army and "army" or "swat") m.Name="PoliceCar"
                return {model=m,lights=army and {} or Chase.bar(m,"bastion_t3",m:GetPivot()),serial=0}
            end
        end
        if army and model3 then
            local m=model3("gclass_t3",0x4B5238)
            if m then for _,p in ipairs(m:GetChildren()) do if p:IsA("BasePart") and p.Name:match("^S?Q?O?[A-Z]*C%d") then p.Color=Color3.fromRGB(52,56,42) p.Reflectance=.02 end end m.Name="PoliceCar" return {model=m,lights={},serial=0} end
        end
        if kind=="swat" then heavy=true end -- the armoured car has not arrived yet: a big car instead
        local m=heavy and model3 and model3("gclass_t3",0x15181F)
            or kind=="fast" and model3 and model3("police_t3",0x182941)
            or model3 and (model3("police97_t3",0xFFFFFF) or model3("police_t3",0x0F1113))
            or G.trafficModel and (G.trafficModel("challenger_skin",0x0E1014,1) or G.trafficModel("gourami_lod",0x15181F,.92))
        if not m then return nil end
        local kit=m:GetAttribute("Kit") or ""
        local meta=G.V3 and G.V3[kit]
        -- the imported cruiser's own roof bar gives way to the working light bar below
        if meta then
            for _,p in ipairs(m:GetChildren()) do
                if p:IsA("BasePart") and p.Name:match("^SX") and m:GetPivot():PointToObjectSpace(p.Position).Y>meta.dims.height*.84 then p:Destroy() end
            end
        end
        for _,p in ipairs(m:GetChildren()) do
            local panel=p:IsA("BasePart") and p:GetAttribute("Panel")
            if (panel=="DL" or panel=="DR") and (kit=="police_t3" or heavy) then p.Color=Color3.fromRGB(236,238,240) end
        end
        m.Name="PoliceCar"
        local bar=Chase.bar(m,kit,m:GetPivot())
        if bar then return {model=m,lights=bar,serial=0} end
        local box,size=m:GetBoundingBox()
        local roof=m:GetPivot()*m:GetPivot():ToObjectSpace(box)*C(0,size.Y/2+.05,.6)
        local bar=part(m,V(min(5.4,size.X*.72),.32,1.1),roof,Color3.fromRGB(18,18,20),Enum.Material.Metal)
        local w=bar.Size.X
        local lights={}
        for i=1,4 do
            local col=i<=2 and Color3.fromRGB(255,36,36) or Color3.fromRGB(40,90,255)
            local p=part(m,V(w/4-.12,.36,1),roof*C((i-2.5)*w/4,.06,0),col,Enum.Material.Neon,{Name="Lens"..i})
            local l=Instance.new("PointLight") l.Color=col l.Range=24 l.Brightness=0 l.Parent=p
            lights[i]={part=p,light=l,red=i<=2}
        end
        part(m,V(.5,.2,.08),roof*C(0,.02,-.56),Color3.fromRGB(255,255,240),Enum.Material.Neon)
        return {model=m,lights=lights,serial=0}
    end
    local params=RaycastParams.new()
    local omit={}
    local function clear(a,b)
        table.clear(omit)
        omit[1]=c.vehicles omit[2]=c.ny omit[3]=c.scene
        if player.Character then omit[4]=player.Character end
        params.FilterDescendantsInstances=omit
        return workspace:Raycast(a,b-a,params)==nil
    end
    local strip
    local function spikes(d)
        if strip then strip:Destroy() strip=nil end
        if not d then return end
        strip=Instance.new("Model") strip.Name="NYDSpikes"
        local base=C(d.x,0,d.z)*A(0,-d.yaw,0)
        local mid,w=(d.s0+d.s1)/2,d.s1-d.s0
        part(strip,V(w,.12,2.2),base*C(mid,.1,0),Color3.fromRGB(26,28,32),Enum.Material.DiamondPlate)
        for i=0,floor(w/2.2) do
            part(strip,V(.22,.55,.22),base*C(d.s0+.6+i*2.2,.36,(i%2)*1.1-.55)*A(0,pi/4,0),Color3.fromRGB(206,210,214),Enum.Material.Metal)
        end
        for _,x in ipairs({d.s0+.4,d.s1-.4}) do part(strip,V(.7,.24,2.4),base*C(x,.16,0),Color3.fromRGB(255,120,30),Enum.Material.Neon) end
        strip.Parent=c.scene
    end
    local M,builder
    M=Chase.new({blocked=function() return (player:GetAttribute("SwatBlock") or 0)>workspace:GetServerTimeNow() end,R=c.R,D=c.D,flow=c.flow,street=street,label=c.label,look=c.look,make=make,clear=clear,spikes=spikes,
        spec=setmetatable({top=300,accel=50,grip=1.08},{__index=c.Motors[3]}),
        fastSpec=setmetatable({top=314,accel=64,grip=1.15},{__index=c.Motors[3]}),
        swatSpec=setmetatable({top=262,accel=44,grip=1.02},{__index=c.Motors[5]}),
        heavySpec=setmetatable({top=292,accel=56,grip=1.04},{__index=c.Motors[5]}),
        sight=function(k) return street.visibleFrom(V(k.v.x,k.v.y+3.7,k.v.z),k.model) end,
        view=function() local f=workspace.CurrentCamera.CFrame return f.Position,f.LookVector end,
        searching=function()
            local from=player:GetAttribute("SearchFrom")
            if not from then return false,0 end
            return true,clamp((workspace:GetServerTimeNow()-from)/max(1,player:GetAttribute("SearchTime") or 20),0,1)
        end,
        say=function(op,...) c.foot:FireServer(op,...) end,
        windowFire=function(k)
            local cf=C(k.v.x,k.v.y,k.v.z)*A(0,-k.v.yaw,0)
            c.foot:FireServer("windowshot",cf*V(3.7,3.7,-1.7))
        end,
        note=function(text) c.ui:message(text,3,M and M.time or 0) end,
        burst=function(held) if held then c.ui:message("БРОНИРОВАННЫЕ ШИНЫ   •   ШИПЫ НЕ ВЗЯЛИ",2.6,M.time) return end c.ui:message("ШИНА ПРОБИТА",2.6,M.time) if c.pop then c.pop() end end,
        store=function(k) k.model.Parent=nil end,
        builds=function() return builder~=nil and coroutine.status(builder)~="dead" and G.trafficReady~=nil and G.trafficReady() end,
        show=function(k,quiet)
            k.model.Parent=c.scene k.lit=nil k.doorsOpen=nil k.px=nil k.heads=nil
            if k.guns and not k.dead then k.guns=nil if G.mendTraffic then G.mendTraffic(k.model) end end -- a fresh car, not the shot one
            if not k.dead and G.trafficReset and G.trafficSkins and G.trafficSkins[k.model] and G.trafficSkins[k.model].bent then G.trafficReset(k.model) end
            if G.trafficDoor then G.trafficDoor(k.model,"L",0) G.trafficDoor(k.model,"R",0) end
            if not quiet and not k.siren then k.siren=c.sound(1,8,.9,k.model.PrimaryPart or k.model:FindFirstChildWhichIsA("BasePart"),true) end
        end,
        doors=function(k,open)
            if not G.trafficDoor or not k.model then return end
            task.spawn(function()
                for i=1,10 do
                    if not k.model or not k.model.Parent then return end
                    local a=open and i*.1 or 1-i*.1
                    G.trafficDoor(k.model,"L",a) G.trafficDoor(k.model,"R",a)
                    k.px=nil task.wait(.03)
                end
            end)
        end,
        pose=function(cops,block,now)
            local phase=Chase.beat(now)
            local function lamps(k,p)
                if k.lit==p then return end
                k.lit=p Chase.flash(k.lights,p)
            end
            for _,k in ipairs(cops) do
                local v=k.v
                lamps(k,(k.dead or k.leave) and -1 or phase)
                -- R80: at night they drive with their headlamps on like everybody else
                local night,stop=G.lightsOn==true and not k.dead,v.brake==true and not k.dead
                local heads=(night and 2 or 0)+(stop and 1 or 0)
                if k.heads~=heads then k.heads=heads if G.trafficLamps then pcall(G.trafficLamps,k.model,night,stop) end end
                if k.siren then
                    local loud=(k.leave or k.quiet or k.out or k.unit=="army") and 0 or .9
                    if k.siren.Volume~=loud then k.siren.Volume=loud end
                end
                if v.serial~=k.serial then
                    k.serial=v.serial
                    local d={v.front or 0,v.front or 0,v.damage[3] or 0,v.damage[4] or 0,v.rear or 0,v.rear or 0}
                    local fwd=V(sin(v.yaw),0,-cos(v.yaw))
                    pcall(G.wreckTraffic,k.model,d,fwd*v.speed*.4,clamp((v.hit and v.hit.force or .5),.2,1),V(v.x,v.y+2,v.z)+fwd*(v.hit and v.hit.f or 1)*7)
                    if v.hit and G.trafficCrush and not k.dead then pcall(G.trafficCrush,k.model,d,{power=v.hit.power,x=v.hit.x,f=v.hit.f,side=v.hit.side,kind=v.hit.kind,vel=fwd*v.speed}) end -- R119: patrol cars crumple like the rest of the street
                end
                if k.guns and k.guns.flatAt~=k.flatSeen then k.flatSeen=k.guns.flatAt k.px=nil end
                if v.tumble and not v.tumble.dead then k.px=nil end -- R80: it rolls (Dynamics.rolling)
                if k.px==nil or abs(v.x-k.px)+abs(v.z-k.pz)+abs(v.yaw-k.pw)+abs(v.y-k.py)>.004 then
                    k.px,k.py,k.pz,k.pw=v.x,v.y,v.z,v.yaw
                    local fp,fr,fy=0,0,0 if k.guns and k.guns.flat then fp,fr,fy=G.flatPose(k.guns.flat) end
                    k.model:PivotTo(v.tumble and v.tumble.frame*C(0,.055,0) or C(v.x,v.y+.055+fy,v.z)*A(0,-v.yaw,0)*A(math.atan(v.grade)+fp,0,fr))
                end
            end
            if block then for _,b in ipairs(block.cars) do
                lamps(b.cop,phase)
                local night=G.lightsOn==true if b.cop.heads~=night then b.cop.heads=night if G.trafficLamps then pcall(G.trafficLamps,b.cop.model,night,false) end end
                if not b.set or b.free and b.free.rest<.5 then b.set=true b.cop.model:PivotTo(b.roll and c.D.Roll.frame(b.roll)*C(0,.055,0) or C(b.x,.055,b.z)*A(0,-b.yaw,0)) end
            end end
        end})
    local tick=M.tick
    function M.tick(dt,v,tx,tz,foot,stars,time) M.time=time return tick(dt,v,tx,tz,foot,stars,time) end
    builder=task.spawn(function() -- R125: see M.stock
        task.wait(6)
        while true do
            task.wait(.35)
            local unit=G.trafficReady and G.trafficReady() and M.stock()
            if unit then
                local t=os.clock()
                local good,cop=pcall(make,unit,function() if os.clock()-t>.0014 then task.wait() t=os.clock() end return true end)
                if good and cop then M.keep(unit,cop) else if not good and not M.warned then M.warned=true warn("[NYD] patrol builder:",cop) end task.wait(4) end
            end
        end
    end)
    street.waypoint=M.net.corner
    street.way=M.net.way
    street.clearCops=M.clear
    return M
end
return Chase
