import holes,glob,os,sys,json,numpy as np,cv2,subprocess,struct
sys.argv=['x'];exec(open('zfight.py').read().split("W,H=360,200")[0]);from zpart import cats
W,H=360,200;pink=lambda im:(im==[255,0,255]).all(2)
# emulate sidedness: single parts are drawn without their back faces -> drop back faces per view
def run(P,tex,single,want=False):
    z=h=0;ims=[]
    for yaw,pi in ((35,14),(215,14),(90,4)):
        a,b=np.radians(yaw),np.radians(pi);R=np.array([[1,0,0],[0,np.cos(b),-np.sin(b)],[0,np.sin(b),np.cos(b)]])@np.array([[np.cos(a),0,np.sin(a)],[0,1,0],[-np.sin(a),0,np.cos(a)]])
        Q=[]
        for p in P:
            if p['name'] in single:
                t=p['T']@R.T;nz=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0])[:,2];k=nz>0
                q=dict(p);q['T']=p['T'][k];q['N']=p['N'][k];q['U']=p['U'][k]
                if len(q['T']):Q.append(q)
            else:Q.append(p)
        a1=pink(view(Q,tex,yaw,pi,W,H,1,-.03));b1=pink(view(Q,tex,yaw,pi,W,H,1,.03));z+=int((a1&~b1).sum())
        # holes left: back faces of single parts seen
        full=pink(view(P,tex,yaw,pi,W,H,1,.03));seen=pink(view(Q,tex,yaw,pi,W,H,1,.03));h+=int((full&~seen).sum())
        if want:ims.append(view(Q,tex,yaw,pi,W,H,1,-.03))
    return z,h
out={};tot=[0,0,0,0]
for f in sorted(glob.glob('cars/*_[tv]3.glb')):
    n=os.path.basename(f)[:-4]
    if n.startswith('r6') or n in ('taxi_t3','police_t3'):continue
    P,tex=holes.prep(f)
    if any(p['cat']=='P' for p in P):P=[p for p in P if p['cat']!='N']
    c=cats(n);best=None
    for thr in (9,.04,.12,.2,.3):
        S={q for a,s_,q in c if a>thr and s_>.3} if thr<9 else set();z,h=run(P,tex,S);k=z*1.0+h*.6
        if best is None or k<best[0]-1:best=(k,thr,z,h,S)
    print(n,best[1:4],len(best[4]),end='  ')
    if best[4]:
        al=[p['name'] for p in P];w=[]
        for q in sorted(best[4]):
            pre=q.split('_')[0]
            w.append(pre if all(x in best[4] for x in al if x.split('_')[0]==pre) else q)
        out[n]=' '.join(sorted(set(w)))
t=',\n'.join(' %s="%s"'%(k,v) for k,v in out.items())
open('/tmp/sheets.lua','w').write(t);print('\n',len(t))
