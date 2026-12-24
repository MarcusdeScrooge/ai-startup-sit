"""Visibility clean-up for game cars: render the car from many directions with an ID buffer (glass does not
occlude), then per triangle: keep if seen from its front, flip if only seen from its back, add a reversed copy if
seen from both sides (thin sheets), drop if never seen. Fixes see-through panels caused by back-face culling."""
import numpy as np, subprocess
IDR='/home/claude/tools/idr'
def dirs(n=96):
    i=np.arange(n)+.5; phi=np.arccos(1-2*i/n); th=np.pi*(1+5**.5)*i
    d=np.stack([np.cos(th)*np.sin(phi),np.cos(phi),np.sin(th)*np.sin(phi)],1)
    return d
def basis(d):
    z=-d/np.linalg.norm(d); up=np.array([0,1,0.]) if abs(z[1])<.95 else np.array([1,0,0.])
    x=np.cross(up,z); x/=np.linalg.norm(x); y=np.cross(z,x); return np.stack([x,y,z])
def raster(T,ids,R,W,lo,scale):
    t=T@R.T
    sx=(t[:,:,0]-lo[0])*scale; sy=(t[:,:,1]-lo[1])*scale
    rec=np.zeros(len(T),dtype=[('v','<f4',(9,)),('id','<i4')])
    rec['v']=np.stack([sx,sy,t[:,:,2]],-1).reshape(-1,9); rec['id']=ids
    out=subprocess.run([IDR,str(W),str(W)],input=rec.tobytes(),capture_output=True).stdout
    ib=np.frombuffer(out[:W*W*4],np.int32); zb=np.frombuffer(out[W*W*4:],np.float32)
    return ib,zb
def analyse(T,transparent,W=1024,ndir=96):
    """T: (N,3,3) triangles. transparent: bool mask (glass). Returns front, back hit counts per triangle."""
    N=len(T); front=np.zeros(N,np.int32); back=np.zeros(N,np.int32); backup=np.zeros(N,np.int32)
    nrm=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); cen=T.mean(1)
    rad=np.linalg.norm(T.reshape(-1,3)-T.reshape(-1,3).mean(0),axis=1).max()*1.02
    opaque=np.where(~transparent)[0]; allidx=np.arange(N)
    for d in dirs(ndir):
        R=basis(d); scale=(W-2)/(2*rad); c=T.reshape(-1,3).mean(0)@R.T; lo=c[:2]-rad
        nz=nrm@R.T[:,2]
        for idx,which in ((opaque,~transparent),(allidx,transparent)):
            if which.sum()==0 or len(idx)==0: continue
            ib,zb=raster(T[idx],idx.astype(np.int32),R,W,lo,scale)
            hit=np.unique(ib[ib>=0]); hit=hit[which[hit]]
            seen=np.zeros(N,bool); seen[hit]=True
            # tiny triangles: centroid depth test
            cand=np.where(which & ~seen)[0]
            if len(cand):
                p=cen[cand]@R.T; px=((p[:,0]-lo[0])*scale).astype(int); py=((p[:,1]-lo[1])*scale).astype(int)
                ok=(px>=0)&(px<W)&(py>=0)&(py<W)
                cand=cand[ok]; p=p[ok]; px=px[ok]; py=py[ok]
                vis=p[:,2]<=zb[py*W+px]+.03
                seen[cand[vis]]=True
            s=np.where(seen)[0]
            fr=nz[s]<0; front[s[fr]]+=1; back[s[~fr]]+=1
            if d[1]>-.25: backup[s[~fr]]+=1
    analyse.backup=backup
    return front,back
def clean(merged,keep_all=lambda name: False,min_both=2,inner_paint=True):
    """merged: name -> (v,f,n,col). Returns new dict and stats."""
    names=[k for k in merged if k!='REF']
    T=[];own=[];tri=[]
    for k,name in enumerate(names):
        v,f,n,col=merged[name]
        T.append(v[f]); own.append(np.full(len(f),k)); tri.append(np.arange(len(f)))
    T=np.concatenate(T).astype(np.float64); own=np.concatenate(own); tri=np.concatenate(tri)
    glass=np.array([names[o].lstrip('SQODW')[:1] in ('G','J') or names[o][:1] in ('G','J') for o in own])
    front,back=analyse(T,glass); backup=analyse.backup
    allp=T.reshape(-1,3); center=(allp.min(0)+allp.max(0))/2
    out={}; st=dict(kept=0,flipped=0,doubled=0,dropped=0)
    for k,name in enumerate(names):
        v,f,n,col=merged[name]; sel=own==k; fr=front[sel]; bk=back[sel]; bu=backup[sel]
        if keep_all(name): fr=np.where((fr==0)&(bk==0),1,fr)
        keepf=fr>0; flip=(fr==0)&(bk>0); both=(fr>=min_both)&(bk>=min_both)
        if name.lstrip('SQODW')[:1]=='G' or name[:1]=='G':
            # glass seen from both sides but not doubled (traffic bodies): it must face out of the car
            tc=v[f].mean(1); tn=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])
            outward=((tc-center)*tn).sum(1)>0
            twoway=(fr>0)&(bk>0)&~both
            keepf=keepf&~(twoway&~outward); flip=flip|(twoway&~outward)
        drop=(fr==0)&(bk==0)
        if name[:1]=='P' and inner_paint:
            # every painted panel gets an inner side (separate node, darker in game): nothing looks hollow when it bends
            both=np.zeros_like(both)
            sel_in=keepf|flip
            # no inner side where the back of a panel shows from outside above the car (flanges poking through a
            # wing): the source hid those with back-face culling, a painted inner copy would stand out as a fin
            fin=np.concatenate([f[keepf&(bu==0)],f[flip][:,::-1]])[:, ::-1]
            if len(fin):
                u,inv=np.unique(fin.reshape(-1),return_inverse=True)
                out['N'+name[1:]]=(v[u],inv.reshape(-1,3),None if n is None else -n[u],col)
        st['kept']+=int((keepf&~both).sum()); st['flipped']+=int(flip.sum()); st['doubled']+=int(both.sum()); st['dropped']+=int(drop.sum())
        F=[f[keepf],f[flip][:,::-1]]; dup=f[both][:,::-1]
        V=v; Nn=n
        if len(dup):
            # reversed copies get their own vertices with negated normals
            u,inv=np.unique(dup.reshape(-1),return_inverse=True)
            V=np.concatenate([v,v[u]]); Nn=None if n is None else np.concatenate([n,-n[u]])
            F.append(len(v)+inv.reshape(-1,3))
        ff=np.concatenate(F) if len(F) else np.zeros((0,3),int)
        if len(ff)==0: continue
        # flipped triangles whose vertex normals now disagree with the winding get negated normals
        if Nn is not None and flip.sum():
            fl=ff[keepf.sum():keepf.sum()+flip.sum()]
            wn=np.cross(V[fl[:,1]]-V[fl[:,0]],V[fl[:,2]]-V[fl[:,0]])
            vn=Nn[fl].mean(1)
            bad=(wn*vn).sum(1)<0
            if bad.any():
                u,inv=np.unique(fl[bad].reshape(-1),return_inverse=True)
                base=len(V); V=np.concatenate([V,V[u]]); Nn=np.concatenate([Nn,-Nn[u]])
                fl2=fl.copy(); fl2[bad]=base+inv.reshape(-1,3)
                ff[keepf.sum():keepf.sum()+flip.sum()]=fl2
        used=np.unique(ff); remap=-np.ones(len(V),np.int64); remap[used]=np.arange(len(used))
        out[name]=(V[used],remap[ff],None if Nn is None else Nn[used],col)
    if 'REF' in merged: out['REF']=merged['REF']
    return out,st
