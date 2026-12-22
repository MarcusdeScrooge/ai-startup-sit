"""R49: vertex normals and lamp lenses for the final car meshes.
Simplified bodies used to get averaged normals over big triangles: dark blotches and "dents" on flat doors. Here every
corner of every final triangle takes the smooth normal of the nearest original surface that faces the same way."""
import numpy as np, sys
sys.path.insert(0,'/home/claude/tools'); import gltf, texbake
from scipy.spatial import cKDTree
def source_normals(src,path,R,cfg,mode=None):
    """vertex normals of the source triangles, same order as texbake.Source.T; mode=angle: recomputed from the geometry
    (area weighted, so flat panels stay flat) for models whose own smoothing is broken"""
    if mode: return crease(src.T.reshape(-1,3),np.arange(len(src.T)*3).reshape(-1,3),mode)
    j,b,P=gltf.prims(path); out=[]
    for p in P:
        cat=cfg['classify'](p['matname'] or '',' '.join(p['names']),p)
        if cat is None or len(p['f'])==0: continue
        a=p['p']['attributes'].get('NORMAL')
        if a is None: out.append(np.full((len(p['f']),3,3),np.nan)); continue
        n=gltf.acc(j,b,a).astype(float); M=np.linalg.inv(p['M'][:3,:3]).T
        n=(n@M.T)@np.asarray(R,float).T; n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12
        out.append(n[p['f']])
    N=np.concatenate(out); assert len(N)==len(src.T); return N
def crease(v,f,ang=38):
    """fallback: angle limited smoothing on welded positions, per corner"""
    t=v[f]; fn=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); ar=np.linalg.norm(fn,axis=1,keepdims=True); u=fn/(ar+1e-12)
    _,w=np.unique(np.round(v*2000).astype(np.int64),axis=0,return_inverse=True); w=w.reshape(-1)[f]
    order=np.argsort(w.ravel(),kind='stable'); ws=w.ravel()[order]; tri=order//3
    st=np.r_[0,np.where(np.diff(ws))[0]+1,len(ws)]; out=np.zeros((len(f)*3,3)); c=np.cos(np.radians(ang))
    for a,b in zip(st[:-1],st[1:]):
        k=tri[a:b]
        if b-a==1: out[order[a]]=u[k[0]]; continue
        U=u[k]; m=(U@U.T)>c; s=m@fn[k]; out[order[a:b]]=s/(np.linalg.norm(s,axis=1,keepdims=True)+1e-12)
    return out.reshape(-1,3,3)
def transfer(src,SN,v,f,tol=.12):
    t=v[f]; fn=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); fn/=np.linalg.norm(fn,axis=1,keepdims=True)+1e-12
    own=crease(v,f); cen=t.mean(1,keepdims=True); pts=(t+(cen-t)*.04).reshape(-1,3); F=np.repeat(fn,3,0)
    k=20; out=own.reshape(-1,3).copy(); hit=np.zeros(len(pts),bool)
    for i in range(0,len(pts),60000):
        p=pts[i:i+60000]; ff=F[i:i+60000]
        _,ix=src.tree.query(p,k=k); cand=src.own[ix]
        A=src.T[cand]; d=texbake.pt_tri_dist(np.repeat(p[:,None],k,1).reshape(-1,3),A.reshape(-1,3,3)).reshape(-1,k)
        dot=(src.N[cand]*ff[:,None]).sum(2); ad=np.abs(dot)
        best=(d+.12*(1-ad)+np.where(ad<.45,1,0)).argmin(1); r=np.arange(len(p)); bi=cand[r,best]
        w=texbake.bary(p,src.T[bi]); w=np.clip(w,0,1); w/=w.sum(1,keepdims=True)+1e-12
        n=(SN[bi]*w[:,:,None]).sum(1); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12
        n*=np.where((n*ff).sum(1,keepdims=True)<0,-1,1)
        ok=(d[r,best]<tol)&(ad[r,best]>=.45)&np.isfinite(n).all(1)&((n*ff).sum(1)>.2)
        out[i:i+60000][ok]=n[ok]; hit[i:i+60000]=ok
    return out.reshape(-1,3,3),hit.mean()
def rebuild(v,f,uv,cn):
    """one vertex per (vertex, normal cluster)"""
    q=np.round(cn.reshape(-1,3)*5).astype(np.int64); key=np.c_[f.reshape(-1),q]
    _,first,inv=np.unique(key,axis=0,return_index=True,return_inverse=True); inv=inv.reshape(-1)
    vi=f.reshape(-1)[first]; n=np.zeros((len(first),3)); np.add.at(n,inv,cn.reshape(-1,3)); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12
    return v[vi],inv.reshape(-1,3),None if uv is None else uv[vi],n
def apply(meshes,src,SN,skip=()):
    out=[]; hits=[]
    for name,v,f,n,hexc,sk,uv,isatlas in meshes:
        if name=='REF' or len(f)==0: out.append((name,v,f,n,hexc,sk,uv,isatlas)); continue
        cn,h=transfer(src,SN,v,f); hits.append((h,len(f)))
        v2,f2,uv2,n2=rebuild(v,f,uv,cn); out.append((name,v2,f2,n2,hexc,sk,uv2,isatlas))
    print('  normals from source: %.0f%%'%(100*sum(a*b for a,b in hits)/max(1,sum(b for a,b in hits))))
    return out
# ---------------------------------------------------------------- lamps
def lamps(out,info,boxes=()):
    """Head and tail lamp lenses of the bodies were exported as tinted window glass. Any glass pane low at the nose or the
    tail becomes a lamp lens: J (front, clear) or V (rear, red). Lamp parts are split front/rear, mirrors leave the lamps."""
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    H=info['height']; zf,zr=info['front'],info['rear']; L=zr-zf; new={}
    def put(cat,hexc,v,f,n,c):
        if len(f): new.setdefault((cat,hexc),[]).append((v,f,n,c))
    stat={}
    for name in list(out):
        cat=name[0]
        if name.startswith(('W','REF')) or cat not in 'GLRAJ': continue
        v,f,n,c=out.pop(name); hexc=name.split('_')[-1]
        cen=v[f].mean(1)
        if cat=='G':
            _,w=np.unique(np.round(v*400).astype(np.int64),axis=0,return_inverse=True); w=w.reshape(-1)[f]; nv=w.max()+1
            g=coo_matrix((np.ones(len(f)*2),(np.r_[w[:,0],w[:,1]],np.r_[w[:,1],w[:,2]])),shape=(nv,nv)); _,lab=connected_components(g,directed=False); lab=lab[w[:,0]]
            kind=np.full(len(f),'G')
            for l in np.unique(lab):
                s=lab==l; p=v[f[s]].reshape(-1,3); lo,hi=p.min(0),p.max(0)
                low=hi[1]<H*.66 and (hi[1]-lo[1])<H*.34
                edge=(lo[0]>0 or hi[0]<0) and hi[1]<H*.8 and abs(lo[0]+hi[0])/2>info['width']*.26 and (hi[0]-lo[0])<info['width']*.3 and hi[2]>zr-L*.12
                if low and (lo[2]+hi[2])/2<zf+L*.2 and (lo[0]>.15 or hi[0]<-.15): kind[s]='J' # one side only: a low windscreen spans the car
                elif (low or edge) and (lo[2]+hi[2])/2>zr-L*.2: kind[s]='V'
        else:
            front=cen[:,2]<zf+L*.24; rear=cen[:,2]>zr-L*.24
            f_={'L':'L','J':'J','R':'A','A':'A'}[cat]; r_={'L':'R','J':'V','R':'R','A':'A'}[cat]
            kind=np.where(front,f_,np.where(rear,r_,'C' if cat in 'LJ' else 'X'))
            kind[(cen[:,1]>H*.8)]='X' if cat!='R' else 'R'
        for k in np.unique(kind):
            s=kind==k; put(k,hexc,v,f[s],n,c); stat[k]=stat.get(k,0)+int(s.sum())
    for cat,x0,x1,y0,y1,end in boxes:
        for name in list(out):
            if name[0] not in 'PXKC' or name.startswith(('W','REF')): continue
            v,f,n,c=out[name]; t=v[f]; cen=t.mean(1); nn=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); nn/=np.linalg.norm(nn,axis=1,keepdims=True)+1e-12
            ax=np.abs(cen[:,0]); s=(ax>x0)&(ax<x1)&(cen[:,1]>y0)&(cen[:,1]<y1)
            s&=(cen[:,2]<zf+L*.12)&(nn[:,2]<-.35) if end=='f' else (cen[:,2]>zr-L*.17)&((nn[:,2]>.2)|(np.abs(nn[:,0])>.6))
            if s.any(): put(cat,'8c1512' if cat=='R' else name.split('_')[-1],v,f[s],n,c); out[name]=(v,f[~s],n,c); stat['box '+cat]=stat.get('box '+cat,0)+int(s.sum())
            if not len(out[name][1]): out.pop(name)
    i=0
    for (cat,hexc),lst in new.items():
        for v,f,n,c in lst:
            u,inv=np.unique(f,return_inverse=True); out['%s8%03d_%s'%(cat,i,hexc)]=(v[u],inv.reshape(-1,3),None if n is None else n[u],c); i+=1
    print('  lamps',{k:stat[k] for k in stat if k!='G'}); return out
