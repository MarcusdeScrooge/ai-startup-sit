# what of the outer body comes into the picture inside of the cabin, seen from the driver's eyes
import sys; A=sys.argv; sys.argv=['x']; sys.path[:0]=['/home/claude/work/shell81','/home/claude/work','/home/claude/view_cabin']
import numpy as np,view3 as v,rt,holes,bodies,os
def poke(car,verbose=True):
    Q,tex,eye,m=v.scene(car); n_=os.path.basename(bodies.BODY[car]); g_='/home/claude/out_body/'+n_; parts,_=holes.prep(g_ if os.path.exists(g_) else bodies.BODY[car]); G=[p['T'] for p in parts if p['cat']=='G']; ws=m['ws']; F=[np.array(ws[k]) for k in 'pxyz']; w,h=ws['w']/2*1.12,ws['h']/2*1.06
    q=[F[0]+a*w*F[1]+b*h*F[2]-.12*F[3] for a,b in ((-1,-1),(1,-1),(1,1),(-1,1))]; G.append(np.array([[q[0],q[1],q[2]],[q[0],q[2],q[3]]]))
    T=np.concatenate([p['T'] for p in Q if p['c'][3]>=.95]); L=np.concatenate([np.full(len(p['T']),i) for i,p in enumerate(Q) if p['c'][3]>=.95]); S=rt.Scene(T); SG=rt.Scene(np.concatenate(G))
    yaw,pit=np.meshgrid(np.radians(np.arange(-78,78,.6)),np.radians(np.arange(-44,36,.6))); d=np.stack([np.sin(yaw)*np.cos(pit),np.sin(pit),-np.cos(yaw)*np.cos(pit)],-1).reshape(-1,3); i,t,_=S.trace(eye,d); _i,tg,_=SG.trace(eye,d); tg=np.where(_i>=0,tg,1e9); ok=i>=0
    o={}
    for k in np.unique(L[i[ok]]):
        n=Q[k]['name']
        if n[:2] in('C_','W_','L_','R_'): continue
        a=ok&(L[np.maximum(i,0)]==k)&(t<tg-.02); 
        if a.sum()>3: p=eye+d[a]*t[a][:,None]; r=o.setdefault(n,[0,[]]); r[0]+=int(a.sum()); r[1].append(p)
    out=sorted(((c,n,np.concatenate(p)) for n,(c,p) in o.items()),key=lambda x:-x[0])
    if verbose:
        print(car,'nothing' if not out else '')
        for c,n,p in out[:6]: print('    %5d %-18s x %.1f..%.1f y %.1f..%.1f z %.1f..%.1f'%(c,n,*np.array([p.min(0),p.max(0)]).T.ravel()))
    return out
if __name__=='__main__':
    for c in A[1:]: poke(c)
