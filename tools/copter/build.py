"""Prepares the three helicopters of SKYLINE HELI. Original textures, liveries, lettering and people are removed; every surface gets a role:
Paint, Accent, Glass, Dark, Metal, Seat, Rotor, Tail. Game space: studs, Y up, nose to -Z, skids at y=0, main rotor axis at x=z=0.
python3 build.py SRC_DIR OUT_DIR  (sources: CREDITS.md)"""
import sys,os,json,struct,collections,numpy as np
sys.path.insert(0,'/home/claude/work')
from glbv import load
def comps(T):
    u,inv=np.unique(T.reshape(-1,3).round(3),axis=0,return_inverse=True);F=inv.reshape(-1,3)
    from scipy.sparse import coo_matrix;from scipy.sparse.csgraph import connected_components
    n=len(u);e=np.concatenate([F[:,[0,1]],F[:,[1,2]]]);_,l=connected_components(coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),(n,n)),False);return l[F[:,0]]
def sample(p,tex):
    a=tex[p['tex']][:,:,:3]/255.;uv=p['U'].mean(1);uv=uv-np.floor(uv);h,w=a.shape[:2];return a[np.minimum((uv[:,1]*h).astype(int),h-1),np.minimum((uv[:,0]*w).astype(int),w-1)]
def cluster(T,N,cell): # coarse copy for things seen only through glass
    q=np.round(T/cell)*cell;k=(np.linalg.norm(np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]),axis=1)>1e-6);q,N=q[k],N[k]
    key=np.sort(np.unique(q.reshape(-1,3).round(4),axis=0,return_inverse=True)[1].reshape(-1,3),axis=1);_,i=np.unique(key,axis=0,return_index=True);return q[i],N[i]
def light(p,tex):
    R={'Body':'Paint','Body_2':'Dark','Main_Rotor':'Blade','Window':'Glass','Frame':'Dark','Interior':'Seat','Interior_2':'Seat','Interior_3':'Dark'}
    G=collections.defaultdict(list)
    for x in p:
        r=R.get(x['mat'],'Metal');n=x['name']
        if n.startswith('Main Rotor'):r='Rotor'
        if n.startswith('Tail Rotor'):r='Tail'
        G[r].append((x['T'],x['N']))
    return G
def mid(p,tex):
    G=collections.defaultdict(list)
    for x in p:
        m=x['mat'];T,N=x['T'],x['N'];c=T.mean(1)
        if m.startswith('EC135_Rotor'):G['Tail' if len(T)<1000 else 'Rotor'].append((T,N))
        elif 'Glass' in m:G['Glass'].append((T,N))
        elif 'Body_Outer' in m:
            k=sample(x,tex);l=comps(T);shell=l==collections.Counter(l).most_common(1)[0][0]
            dark=np.where(shell,(k.max(1)<.2)&(c[:,2]<-4)&(c[:,1]>-822.5),k.max(1)<.3)
            G['Dark'].append((T[dark],N[dark]));G['Paint'].append((T[~dark],N[~dark]))
        elif 'Body_Back' in m:
            l=comps(T);k=sample(x,tex);skid=np.zeros(len(T),bool)
            for q in set(l):
                V=T[l==q].reshape(-1,3)
                if V[:,1].max()<-824.5 or k[l==q].max(1).mean()<.25:skid[l==q]=True
            G['Dark'].append(cluster(T[skid],N[skid],.12));G['Paint'].append((T[~skid],N[~skid]))
        elif 'Body_Inner' in m:G['Trim'].append((T,N))
        elif 'PilotSeat' in m:G['Seat'].append(cluster(T,N,.3 if len(T)>5000 else .2))
    return G
def big(p,tex):
    G=collections.defaultdict(list)
    for x in p:
        T,N=x['T'],x['N'];c=sample(x,tex);l=comps(T)
        for q in set(l):
            k=l==q;V=T[k].reshape(-1,3);lo,hi=V.min(0),V.max(0);n=k.sum();col=c[k];mean=col.mean(0)
            if lo[1]>=290 and lo[0]>-60 and hi[0]<230:G['Rotor'].append((T[k],N[k]));continue
            if lo[0]>835 and hi[0]<930 and lo[2]>-60 and (hi[1]-lo[1]>90 or lo[2]>2 or hi[2]<-2) and n<700:G['Tail'].append((T[k],N[k]));continue
            if hi[1]<-20 :G['Dark'].append((T[k],N[k]));continue
            if n>=700 or n>=150 and mean.max()>.24:
                g=col.max(1)<.16;w=np.zeros(k.sum(),bool)
                if lo[1]>150:g[:]=False;g=col.max(1)<.05 # engine cowling has no windows
                G['Glass'].append((T[k][g],N[k][g]));G['Accent'].append((T[k][w],N[k][w]));r=~(g|w);G['Paint'].append((T[k][r],N[k][r]))
            elif lo[1]>150 and n>=150:G['Paint'].append((T[k],N[k]))
            else:G['Metal' if mean.min()>.35 else 'Dark'].append((T[k],N[k]))
    return G
SPEC={'light':(light,'r71_light',2.33,0),'mid':(mid,'r71_mid2',.60,0),'big':(big,'r71_big',.0475,1)}
def build(name,src):
    fn,f,k,turn=SPEC[name];p,t=load(f'{src}/{f}.glb');G={r:(np.concatenate([a for a,_ in v]),np.concatenate([b for _,b in v])) for r,v in fn(p,t).items() if sum(len(a) for a,_ in v)}
    if turn: # nose along -X -> -Z
        M=np.array([[0,0,-1],[0,1,0],[1,0,0.]]);G={r:(T@M.T,N@M.T) for r,(T,N) in G.items()}
    lo=min(T[:,:,1].min() for T,_ in G.values());V=G['Rotor'][0].reshape(-1,3);top=V[V[:,1]>np.percentile(V[:,1],40)];c=(top.min(0)+top.max(0))/2
    if name=='big':c=np.array([0,0,0.])+[(V.min(0)[0]+V.max(0)[0])/2,0,(V.min(0)[2]+V.max(0)[2])/2]
    G={r:((T-[c[0],lo,c[2]])*k,N/(np.linalg.norm(N,axis=2,keepdims=True)+1e-9)) for r,(T,N) in G.items()}
    if 'Blade' in G:G.pop('Blade')
    return G
def export(G,path):
    REF=np.array([[x,y,z] for x in(-.1,.1) for y in(-.1,.1) for z in(-.1,.1)]);F=[[0,1,3],[0,3,2],[4,6,7],[4,7,5],[0,4,5],[0,5,1],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]]
    T=REF[F];n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]);G=dict(G,REF=(T,np.repeat(n[:,None]/np.linalg.norm(n,axis=1)[:,None,None],3,1)))
    gl=dict(asset={'version':'2.0','generator':'NYD copter'},scene=0,scenes=[{'nodes':[]}],nodes=[],meshes=[],accessors=[],bufferViews=[],buffers=[],materials=[{'name':'m'}]);b=bytearray()
    def add(a,target,comp,typ,mm=False):
        while len(b)%4:b.append(0)
        gl['bufferViews'].append(dict(buffer=0,byteOffset=len(b),byteLength=a.nbytes,target=target));b.extend(a.tobytes());q=dict(bufferView=len(gl['bufferViews'])-1,componentType=comp,count=len(a) if a.ndim>1 else a.size,type=typ)
        if mm:q.update(min=a.min(0).tolist(),max=a.max(0).tolist())
        gl['accessors'].append(q);return len(gl['accessors'])-1
    for r,(T,N) in G.items():
        V=np.concatenate([T.reshape(-1,3)*[-1,1,-1],N.reshape(-1,3)*[-1,1,-1]],1).astype(np.float32);u,inv=np.unique(V.round(4),axis=0,return_inverse=True) # Roblox turns an import half round
        gl['meshes'].append(dict(name=r,primitives=[dict(attributes=dict(POSITION=add(u[:,:3].astype('<f4').copy(),34962,5126,'VEC3',True),NORMAL=add(u[:,3:].astype('<f4').copy(),34962,5126,'VEC3')),indices=add(inv.reshape(-1).astype('<u4'),34963,5125,'SCALAR'),material=0)]))
        gl['nodes'].append(dict(name=r,mesh=len(gl['meshes'])-1));gl['scenes'][0]['nodes'].append(len(gl['nodes'])-1)
    while len(b)%4:b.append(0)
    gl['buffers']=[dict(byteLength=len(b))];j=json.dumps(gl,separators=(',',':')).encode();j+=b' '*(-len(j)%4)
    open(path,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(j)+len(b))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(b),b'BIN\0')+bytes(b))
COL=dict(Paint=(.02,.12,.35),Accent=(.8,.8,.8),Glass=(.03,.05,.07),Dark=(.03,.03,.035),Metal=(.5,.5,.52),Seat=(.35,.18,.08),Trim=(.06,.06,.07),Rotor=(.05,.05,.055),Tail=(.05,.05,.055))
if __name__=='__main__':
    from glbv import view;import cv2
    src,out=sys.argv[1],sys.argv[2];rows=[]
    for n in SPEC:
        G=build(n,src);export(G,f'{out}/r71_{n}.glb');A=np.concatenate([T.reshape(-1,3) for T,_ in G.values()]);print(n,{r:len(T) for r,(T,_) in G.items()},'size',A.min(0).round(1),A.max(0).round(1),'rotor y',G['Rotor'][0][:,:,1].max().round(1))
        P=[dict(T=T,N=N,U=np.zeros((len(T),3,2)),c=[*COL[r],.5 if r=='Glass' and n!='big' else 1],tex=-1) for r,(T,N) in G.items()]
        rows.append(np.hstack([view(P,[],y,q,480,300) for y,q in((35,14),(90,0),(215,14))]))
    cv2.imwrite(out+'/check.png',np.vstack(rows))
