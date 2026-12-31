"""R150: TITAN, a pickup of 85 on a big chassis. python3 titan150.py  -> clean/titan.glb for build4.
The body is the lifted pickup (DanielZhabotinsky, CC BY), frame, axles and dampers come from a big truck (aleksandr.yatsenco, CC BY), tyres and rims are ours."""
import sys; sys.path[:0]=['/home/claude/tools','/home/claude/tools/cars']
import numpy as np,prep6,prep88,gltf
G=[]; keep=prep6.write; prep88.prep6.write=lambda path,out,node='car': G.append(out)
S=1.12; UP=.97; M=.0069; WX=.80      # body scale and lift, metres per unit of the chassis, how much its track is drawn in
prep88.CAR['titanbody']=dict(prep88.CAR['haul85'],src=prep88.C150%'lift85',rules=[(r'RO1a_Tire|Object_7\||Object_52\|',None)]+prep88.CAR['haul85']['rules'])
prep88.run('titanbody'); body=G.pop()
out=[]
for c,h,v,f,n,k in body:
    v=np.array(v,float); q=np.c_[v[:,0]*S,v[:,1]*S+UP,(v[:,2]-.137)*S]; out.append((c,h,q,f,n,k))
# the chassis: its nose looks along +x
lin=prep6.lin; J,B,P=gltf.prims(prep88.C150%'monst'); zc=-15.
for p in P:
    nd=p['names'][-2]
    if nd!='Object_31': continue
    v,f=p['v'].astype(float),p['f']; col=prep88.texcol(J,B,p); l,T=prep6.comps(v,f); lo,hi=prep6.boxes(l,T); big=(hi-lo).max(1)
    n=gltf.acc(J,B,p['p']['attributes']['NORMAL']).astype(float)@np.linalg.inv(p['M'][:3,:3]) if 'NORMAL' in p['p']['attributes'] else np.zeros_like(v)
    q=np.c_[-(v[:,2]-zc)*M*WX,(v[:,1]-115)*M,(v[:,0]+235.5)*M]; N=np.c_[-n[:,2],n[:,1],n[:,0]]; N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9
    ok=lo[l,1]<372; T_,N_,c_,g=q[f][ok],N[f][ok],col[ok],l[ok]
    m=np.array([np.median(c_[g==i],0) for i in range(len(lo)) if (g==i).any()]); idx={i:j for j,i in enumerate([i for i in range(len(lo)) if (g==i).any()])}; mc=np.array([m[idx[i]] for i in g])
    yellow=(c_[:,0]>.45)&(c_[:,2]<.62*c_[:,0]); red=(c_[:,0]>.42)&(c_[:,1]<.5*c_[:,0]); spring=np.array([(hi[i,1]-lo[i,1])>60 and max(hi[i,0]-lo[i,0],hi[i,2]-lo[i,2])<30 for i in g]); light=mc.mean(1)>.37
    w=np.where(yellow|spring&~light,'Y',np.where(red,'E',np.where(light,'C','K')))
    for a,cl,hx in (('Y','X','d79a1c'),('E','X','b02018'),('C','C','b9bdc3'),('K','K','1c1e21')):
        t=T_[w==a]; nn=N_[w==a]
        if len(t):
            t,nn=prep88.cutplane(t,nn,1,(392-115)*M); s=t.mean(1)[:,1]<(392-115)*M; t,nn=t[s],nn[s]; out.append((cl,np.array(lin(hx)),t.reshape(-1,3),np.arange(len(t)*3).reshape(-1,3),nn.reshape(-1,3),'chassis_'+a))
# wheels: only the measure, build4 makes the tyre with its lugs and the rim
R=120*M; W=.5*155*M*WX; X=(290-135)/2*M*WX; X0=(212.5+zc)*M*WX
def drum(x0,x1,r,y,z,n=48):
    a=np.linspace(0,2*np.pi,n,endpoint=False); A=np.c_[np.full(n,x0),y+r*np.sin(a),z+r*np.cos(a)]; B=np.c_[np.full(n,x1),y+r*np.sin(a),z+r*np.cos(a)]; V=np.r_[A,B,[[x0,y,z],[x1,y,z]]]; F=[]
    for i in range(n): j=(i+1)%n; F+=[(i,j,n+j),(i,n+j,n+i),(2*n,j,i),(2*n+1,n+i,n+j)]
    return V,np.array(F)
for sx in (-1,1):
    for z in (-235.5*M,235.5*M):
        v,f=drum(sx*X0-W,sx*X0+W,R,R,z); out.append(('T',np.array(lin('15161a')),v,f,None,'tyre')); v,f=drum(sx*X0-W*.6,sx*X0+W*.6,R*.45,R,z,24); out.append(('M',np.array(lin('b9bdc3')),v,f,None,'rim'))
keep(prep88.OUT%'titan',out); V=np.concatenate([o[2] for o in out]); print('titan',V.min(0).round(2),V.max(0).round(2),sum(len(o[3]) for o in out),'length',round(float(np.ptp(V[:,2])),2))
