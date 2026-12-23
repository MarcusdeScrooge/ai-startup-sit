"""original source models in kit coordinates: python3 -I srclook.py out.png ids views [WxH] [cols]"""
import sys; sys.path[:0]=['/home/claude/view_cars','/home/claude/tools']
import look,numpy as np,cv2,json,os,pickle
SRC={'ghostk':'/home/claude/cand4/glb/ghostk.glb'}
def path(m):
    for p in (f'/home/claude/cand4/glb/{m}.glb',f'/home/claude/cand/{m}.glb',f'/home/claude/cand2/{m}.glb',f'/home/claude/src/{m}.glb'):
        if os.path.exists(p): return p
def frame(m):
    f=f'/home/claude/view_cars/frames.json'; F=json.load(open(f)) if os.path.exists(f) else {}
    if m not in F:
        import debadge,build_all; src=build_all.ORIG.get((m,'full')) or build_all.ORIG.get((m,'lod')) or path(m)
        R,s,t,_=debadge.frame(m,src); F[m]=[R.tolist(),s,t.tolist()]; json.dump(F,open(f,'w'))
    R,s,t=F[m]; return np.array(R),s,np.array(t)
def load(m,**k):
    R,s,t=frame(m); r,L=look.source(path(m),rot=R,length=1.,**k)
    # undo the viewer's own centring: recompute from the file
    import gltf; j,b,P=gltf.prims(path(m)); skip=k.get('skip'); import re
    V=np.concatenate([p['v'][p['f']].reshape(-1,3) for p in P if len(p['f']) and not(skip and re.search(skip,(p['matname'] or '')+' | '+' '.join(p['names'])))])@R.T; lo,hi=V.min(0),V.max(0); q=r['p'].reshape(-1,3)*(hi[2]-lo[2])+[(lo[0]+hi[0])/2,lo[1],(lo[2]+hi[2])/2]
    r['p']=(q*s-t).reshape(-1,9); return r,L
if __name__=='__main__':
    out,ids,vs=sys.argv[1:4]; W,H=map(int,(sys.argv[4] if len(sys.argv)>4 else '560x350').split('x')); cols=int(sys.argv[5]) if len(sys.argv)>5 else None
    cs=[]
    for i in ids.split(','):
        m=look.ID.get(i,i); cs.append((i+' src',load(m),look.info(m,'/home/claude/cars3_v54')))
    cv2.imwrite(out,look.sheet(cs,vs,W=W,H=H,cols=cols))
