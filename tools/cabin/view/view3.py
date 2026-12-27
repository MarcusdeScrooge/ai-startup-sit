# the new cabins inside their bodies, as the driver sees them (sheets as the engine draws them)
import sys,re,os,json; sys.path[:0]=['/home/claude/work','/home/claude/work/crash80','/home/claude/view_cabin']
A=sys.argv; sys.argv=['x']
import numpy as np,cv2,holes,glbv,eng,cockpit as c,bodies
OUT='/home/claude/out_cabin/'
def both(P):
    out=[]
    for p in P: q=dict(p); q['T']=p['T'][:,[0,2,1]]; q['N']=-p['N'][:,[0,2,1]]; q['U']=p['U'][:,[0,2,1]]; out+=[p,q]
    return out
def cab(car):
    m=json.load(open(OUT+f'cab_{car}.json')); p,t=glbv.load(OUT+f'cab_{car}.glb'); out=[]
    for x in p:
        g=re.match(r'^([CWLR])_([a-zA-Z]+)_\w+_([0-9a-f]{6})',x['name'])
        if not g: continue
        col=[int(g[3][i:i+2],16)/255 for i in (0,2,4)]; x['c']=[q**2.2 for q in col]+[1] if x['tex']<0 else [1,1,1,1]
        if g[2]=='paint': x['c']=[.03,.07,.26,1]; x['tex']=-1
        if g[2]=='glass': x['c'][3]=.2
        if g[2] in c.ALPHA: x['c'][3]=c.ALPHA[g[2]]
        out.append(x)
    return out,t,m
HIDE={k:tuple(json.load(open(OUT+f'cab_{k}.json')).get('hide') or ('OP',)) for k in bodies.BODY if os.path.exists(OUT+f'cab_{k}.json')}
def scene(car):
    f=bodies.BODY[car]; n=os.path.basename(f)[:-4]; g_='/home/claude/out_body/'+n+'.glb'; f=g_ if os.path.exists(g_) else f; parts,tex=holes.prep(f); paint=any(p['cat']=='P' for p in parts); keep=[]
    for p in parts:
        cd,g=c.code(p['name'])
        if g=='W': keep.append(p); continue
        if g=='H' or p['cat'] in 'INGEU' or cd in HIDE.get(car,('OP',)): continue
        if p['cat']=='X' and not paint: keep.append(p); continue
        if p['cat'] in 'PLJARV' or g[0]=='Q': keep.append(p)
    keep=eng.engine(n,keep) if paint else both(keep); ck,ct,m=cab(car); ck=[q for p in ck for q in (both([p]) if p['c'][3]>=.95 else [p])]
    for p in ck:
        if p['tex']>=0: p['tex']+=len(tex)
    return keep+ck,tex+ct,np.array(m['eye']),m
def shots(car,W=420,H=320,views=((0,5,71),(50,6,71),(-50,6,71))):
    Q,tex,eye,m=scene(car); row=[holes.view(Q,tex,yaw,pitch,W,H,2,persp=(eye,H/2/np.tan(np.radians(fov/2)))).copy() for yaw,pitch,fov in views]
    t=np.hstack(row); cv2.putText(t,car,(6,16),0,.5,(0,0,255),1,cv2.LINE_AA); return t
if __name__=='__main__':
    n=A[2:]; k=int((len(n)+1)//2); R=[shots(x) for x in n]
    if len(R)%2: R.append(np.zeros_like(R[0]))
    cv2.imwrite('/home/claude/work/shell81/'+A[1],np.vstack([np.hstack(R[i:i+2]) for i in range(0,len(R),2)]),[1,86])
