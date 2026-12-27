# what of the old body is still to be seen inside of the room: rays from the heads of the people in it
import sys; ARG=sys.argv[1:]; sys.argv=['x']; sys.path[:0]=['/home/claude/view_cabin','/home/claude/tools','/home/claude/work']
import numpy as np,bodies,gltf,rt,json,lod,bodyfit
def left(car,verbose=True):
    import os
    P=[]; n=os.path.basename(bodies.BODY[car]); j,b,Q=gltf.prims('/home/claude/out_body/'+n); names=[p['names'][-1] for p in Q]; T=np.concatenate([p['v'][p['f']] for p in Q]); L=np.concatenate([np.full(len(p['f']),i) for i,p in enumerate(Q)]); S=rt.Scene(T)
    info=json.loads(str(np.load(lod.OUT+car+'.npz')['info'])); c=lod.Full(car); e=np.array(info['eye']); ins=bodyfit.inner(c,info); u=np.random.default_rng(1).normal(size=(9000,3)); u/=np.linalg.norm(u,axis=1)[:,None]; o={}
    for p in (e,e*[-1,1,1],e+[1.25,0,-.3],e+[1.25,-.4,.6],e+[.3,0,.2]):
        i,t,_=S.trace(p,u); k=i>=0; q=p+u[k]*t[k][:,None]; l=L[i[k]]
        for a in np.unique(l):
            nm=names[a]
            if nm[:3] in('SI6','HI0') or nm[1:3] in('LI','RI') or nm[bodyfit.KIND.get(nm[0],1)] in 'PG': continue
            m=(l==a); w=ins(q[m],.12)
            if w.sum()>6: r=o.setdefault(nm,[0,[]]); r[0]+=int(w.sum()); r[1].append(q[m][w])
    out=sorted(((v[0],k,np.concatenate(v[1])) for k,v in o.items()),key=lambda x:-x[0])
    if verbose:
        print(car,'clean' if not out else '')
        for c_,k,q in out[:6]: print('    %5d %-14s x %.1f..%.1f y %.1f..%.1f z %.1f..%.1f (eye %.1f %.1f)'%(c_,k,*np.array([q.min(0),q.max(0)]).T.ravel(),e[1],e[2]))
    return out
if __name__=='__main__':
    for c in (list(bodies.BODY) if ARG[0]=='all' else ARG): left(c)
