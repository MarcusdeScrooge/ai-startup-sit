"""carprep v3: classify a Sketchfab car into categories (per material name, per texture texel, or per island for
wheels), orient (nose -Z), scale to a real length in studs, ground it, and return merged nodes like carprep.prep."""
import sys,re,numpy as np
sys.path.insert(0,'/home/claude/tools'); import gltf,carprep,islands
FLIP=[[-1,0,0],[0,1,0],[0,0,-1]]
def texel_classes(img,uv,f,cfg,front):
    h,w=img.shape[:2]; tuv=uv[f].mean(1)
    px=img[np.clip((tuv[:,1]%1)*h,0,h-1).astype(int),np.clip((tuv[:,0]%1)*w,0,w-1).astype(int)].astype(float)/255
    lum=px.mean(1); sat=px.max(1)-px.min(1)
    tc=np.full(len(px),'K',dtype=object)
    pl=cfg.get('paint_lum'); 
    if cfg.get('paint_rule')=='sat': tc[(sat>.25)&(lum>cfg.get('sat_lum',.25))]='P'
    elif pl is not None: tc[lum<pl]='P'
    else: tc[lum>=cfg.get('dark',.13)]='P'
    white=(lum>.72)&(sat<.18)
    tc[white]=cfg.get('white_as','C')
    if cfg.get('tex_lights',True): tc[white&(lum>.8)&front]='L'
    if cfg.get('tex_red',True): tc[(px[:,0]>.45)&(px[:,0]>px[:,1]*1.8)&(px[:,0]>px[:,2]*1.8)]='R'
    tc[(px[:,0]>.6)&(px[:,1]>.35)&(px[:,2]<.25)&(px[:,0]>px[:,1]*1.25)&cfg.get('amber',False)]='A'
    for u0,v0,u1,v1,c in cfg.get('uvcat',()):       # parts of the body picture with a known meaning (lamps)
        U=tuv%1; tc[(U[:,0]>u0)&(U[:,0]<u1)&(U[:,1]>v0)&(U[:,1]<v1)]=c
    return tc,px
LAST={}
def prep(src,cfg):
    j,b,P=gltf.prims(src)
    R=np.array(cfg.get('rot',FLIP),float)
    items=[]
    for p in P:
        mname=p['matname'] or ''; node=' '.join(p['names'])
        cat=mname[4] if mname.startswith('NYD_') else cfg['classify'](mname,node,p)
        if cat and cfg.get('steer') and re.search(cfg['steer'],(mname or '')+' '+node): cat='H'   # steering wheel: its own rigid part
        if cat in ('L','R','A') and p['mat'] is not None and j['materials'][p['mat']].get('alphaMode')=='BLEND':
            cat='J'   # the clear outer lens of a lamp (clear glass, not tinted like windows): the reflector behind lights up
        if cat is None: continue
        v0=p['v']; v=p['v']@R.T; n=carprep.normals_of(j,b,p,p['M']); n=None if n is None else n@R.T
        f=p['f'].copy()
        md=j['materials'][p['mat']] if p['mat'] is not None else {}; pb=md.get('pbrMetallicRoughness',{}); sg_=md.get('extensions',{}).get('KHR_materials_pbrSpecularGlossiness',{})
        tk='TEXCOORD_%d'%((pb.get('baseColorTexture') or sg_.get('diffuseTexture') or {}).get('texCoord',0)); at=p['p']['attributes']
        X_=[gltf.acc(j,b,at[tk]).astype(float) if tk in at else None,-1 if p['mat'] is None else p['mat']]
        col=carprep.tex_mean(j,b,p['mat']) if p['mat'] is not None else np.array([.5,.5,.5])
        if cat=='FACE':
            # R53: one source part that mixes several things (windows and lamp lenses): decided triangle by triangle
            tc=np.array(cfg['faces'](mname,node,v0[f].mean(1)),dtype=object)
            for c in sorted({x for x in tc if x}): items.append([c,v,f[tc==c],n,col,mname,node]+X_)
            continue
        if cat=='PAL':
            # R53: a texture that is only a palette of flat colours: every colour patch is its own part
            img=carprep.tex_image(j,b,p['mat']); uv=gltf.acc(j,b,p['p']['attributes']['TEXCOORD_0']).astype(float)
            H_,W_=img.shape[:2]; c_=uv[f].mean(1)
            px=img[np.clip((np.mod(c_[:,1],1)*H_).astype(int),0,H_-1),np.clip((np.mod(c_[:,0],1)*W_).astype(int),0,W_-1)][:,:3]
            px=px/255. if px.max()>1.01 else px.astype(float)
            tc=np.array(cfg['palette'](mname,node,px,v0[f].mean(1)),dtype=object)
            for c in sorted({x for x in tc if x}):
                sel=tc==c; items.append([c,v,f[sel],n,np.clip(px[sel].mean(0),0,1),mname,node]+X_)
            continue
        if cat=='TEX' and 'TEXCOORD_0' in p['p']['attributes'] and carprep.tex_image(j,b,p['mat']) is not None:
            img=carprep.tex_image(j,b,p['mat']); uv=gltf.acc(j,b,p['p']['attributes']['TEXCOORD_0']).astype(float)
            front=(v[f].mean(1)[:,2]<0)
            tc,px=texel_classes(img,uv,f,cfg,front)
            # R49: door lettering and stripes are part of the body texture; judged by colour they tore the painted doors into
            # black shreds. Outward facing side, bonnet, roof and boot triangles above the sill are always paint.
            t_=v[f]; nn_=np.cross(t_[:,1]-t_[:,0],t_[:,2]-t_[:,0]); nn_/=np.linalg.norm(nn_,axis=1,keepdims=True)+1e-12
            cc_=t_.mean(1); lo_,hi_=v.min(0),v.max(0); hh=(cc_[:,1]-lo_[1])/(hi_[1]-lo_[1]); zz=(cc_[:,2]-lo_[2])/(hi_[2]-lo_[2])
            wide=np.abs(cc_[:,0]-(lo_[0]+hi_[0])/2)/((hi_[0]-lo_[0])/2)
            flank=(np.abs(nn_[:,0])>.55)&(hh>.27)&(hh<cfg.get('flank',.56))&(zz>.09)&(zz<.91)&(wide>.6)
            deck=(nn_[:,1]>.6)&(hh>.42)&(wide<.86)
            tc=np.array(tc,dtype=object)
            if cfg.get('noflank'): pass
            elif cfg.get('livery'): tc[np.isin(tc,['P','K','X','C'])]='X' # taxi, police: the whole body keeps its own livery texture
            else: tc[(flank|deck)&np.isin(tc,['K','X','C'])]='P'
            for c in np.unique(tc):
                sel=tc==c; cc=px[sel].mean(0)
                if c=='P' and cfg.get('paint_rgb') is not None: cc=np.array(cfg['paint_rgb'])
                items.append([c,v,f[sel],n,np.clip(cc,0,1),mname,node]+X_)
            continue
        if cat=='TEX': cat='P'
        if cat=='WHEELS':
            items.append(['?W',v,f,n,col,mname,node]+X_); continue
        items.append([cat,v,f,n,col,mname,node]+X_)
    allv=np.concatenate([it[1][it[2].reshape(-1)] for it in items]); lo,hi=allv.min(0),allv.max(0)
    s=cfg['length']/(hi[2]-lo[2])
    for it in items: it[1]=it[1]*s
    allv=allv*s; lo,hi=allv.min(0),allv.max(0)
    # wheel islands from mixed 'wheels and parts' primitives: round islands low at the four corners
    H=hi[1]-lo[1]
    res=[]
    for it in items:
        if it[0]!='?W': res.append(it); continue
        v,f=it[1],it[2]; lab=islands.islands(v,f,1e-4)
        c=v[f].mean(1); wheel=np.zeros(len(f),bool)
        for l in np.unique(lab):
            sel=lab==l; q=v[np.unique(f[sel])]; a,bq=q.min(0),q.max(0); d=bq-a
            diam=max(d[1],d[2])
            if diam>H*.22 and abs(d[1]-d[2])<diam*.25 and (a[1]+bq[1])/2<lo[1]+H*.4 and d[0]<diam*.9: wheel|=sel
        lum=None
        res.append(['T' if cfg.get('wheel_dark_tyre',True) else 'M',v,f[wheel],it[3],np.array([.08,.08,.09])]+it[5:])
        res.append([cfg.get('parts_cat','K'),v,f[~wheel],it[3],it[4]]+it[5:])
    items=[it for it in res if len(it[2])]
    if cfg.get('lift'):
        # R53: one wheel of the source stands lower than the others
        sx,sz,dy=cfg['lift']; al=np.concatenate([it[1][it[2].reshape(-1)] for it in items if it[0]=='T']); m0=(al.min(0)+al.max(0))/2
        for it in items:
            if it[0] in ('T','M'):
                vv=it[1].copy(); w=(np.sign(vv[:,0]-m0[0])==sx)&(np.sign(vv[:,2]-m0[2])==sz); vv[w,1]+=dy; it[1]=vv
    # split wheel islands into tyre (outer ring) and rim (inner) by radius from the hub
    tyre=np.concatenate([it[1][it[2].reshape(-1)] for it in items if it[0] in ('T',)])
    ground=tyre[:,1].min(); cx=(tyre[:,0].min()+tyre[:,0].max())/2
    zs=tyre[:,2]; zmid=(zs.min()+zs.max())/2
    for it in items: it[1]=it[1]-np.array([cx,ground,zmid])
    LAST.update(src=src,R=R,s=s,t=np.array([cx,ground,zmid]),cfg=cfg)
    for rx,ymin,dy in cfg.get('sink',()):
        # parts that poke through the paint (z-fighting under a bonnet): pushed down out of sight
        for it in items:
            if re.search(rx,it[6]):
                vv=it[1].copy(); vv[vv[:,1]>ymin,1]-=dy; it[1]=vv
    out=[]
    tyre=tyre-np.array([cx,ground,zmid])
    corners={}
    for key,(sx,sz) in {'FR':(1,-1),'FL':(-1,-1),'RR':(1,1),'RL':(-1,1)}.items():
        t=tyre[(np.sign(tyre[:,0])==sx)&(np.sign(tyre[:,2])==sz)]
        corners[key]=dict(center=(t.min(0)+t.max(0))/2,radius=(t[:,1].max()-t[:,1].min())/2)
    rad=np.mean([c['radius'] for c in corners.values()])
    if cfg.get('split_rims',True):
        for it in items:
            if it[0]!='T': out.append(it); continue
            v,f=it[1],it[2]; c=v[f].mean(1); rim=np.zeros(len(f),bool)
            for key,cc in corners.items():
                cen=cc['center']; r=np.hypot(c[:,1]-cen[1],c[:,2]-cen[2])
                near=(np.abs(c[:,0]-cen[0])<rad*1.2)&(r<rad*1.1)
                rim|=near&(r<rad*cfg.get('rim_frac',.68))
            out.append(['T',v,f[~rim],it[3],np.array([.08,.08,.09])]+it[5:])
            out.append(['M',v,f[rim],it[3],np.array(cfg.get('rim_rgb',(.62,.63,.66)))]+it[5:])
        items=[it for it in out if len(it[2])]
    if cfg.get('drop_under_skin',True) and any(it[0]=='P' for it in items):
        # trim that the source hides a hair under the paint (vent bezels, duct lips) z-fights or pokes through in a
        # game engine: non-paint triangles lying just under a parallel paint triangle are removed
        import texbake
        from scipy.spatial import cKDTree
        PT=np.concatenate([it[1][it[2]] for it in items if it[0]=='P'])
        pn=np.cross(PT[:,1]-PT[:,0],PT[:,2]-PT[:,0]); pn/=np.linalg.norm(pn,axis=1,keepdims=True)+1e-12
        pc=PT.mean(1); tree=cKDTree(np.concatenate([pc]+[(2*pc+PT[:,k])/3 for k in range(3)])); npt=len(PT)
        dropped=0
        for it in items:
            if it[0] not in 'KXCMIEU' or len(it[2])==0: continue
            T_=it[1][it[2]]; cc=T_.mean(1); tn=np.cross(T_[:,1]-T_[:,0],T_[:,2]-T_[:,0]); tn/=np.linalg.norm(tn,axis=1,keepdims=True)+1e-12
            _,ix=tree.query(cc,k=8); ix=ix%npt
            d=texbake.pt_tri_dist(np.repeat(cc,8,0),PT[ix].reshape(-1,3,3)).reshape(-1,8)
            sd=((cc[:,None,:]-PT[ix][:,:,0])*pn[ix]).sum(2); dot=(pn[ix]*tn[:,None,:]).sum(2)
            hit=((d<.06)&(sd<.004)&(sd>-.06)&(dot>.9)).any(1)
            if hit.any(): it[2]=it[2][~hit]; dropped+=int(hit.sum())
        items=[it for it in items if len(it[2])]
        LAST['under_skin']=dropped
    if cfg.get('under_paint'):
        # inner parts (ducts, brackets) that the source hid with back-face culling but that stick up through the
        # bonnet: anything above the paint skin seen from above is removed
        import subprocess
        P_=np.concatenate([it[1][it[2]] for it in items if it[0]=='P'])
        lo=P_.reshape(-1,3).min(0); hi=P_.reshape(-1,3).max(0); res=.08
        W_=int((hi[0]-lo[0])/res)+2; H_=int((hi[2]-lo[2])/res)+2
        rec=np.zeros(len(P_),dtype=[('v','<f4',(9,)),('id','<i4')])
        rec['v']=np.stack([(P_[...,0]-lo[0])/res,(P_[...,2]-lo[2])/res,-P_[...,1]],-1).reshape(-1,9); rec['id']=0
        out=subprocess.run(['/home/claude/tools/idr',str(W_),str(H_)],input=rec.tobytes(),capture_output=True).stdout
        zb=-np.frombuffer(out[W_*H_*4:],np.float32).reshape(H_,W_)
        for it in items:
            if it[0]=='P' or not any(re.search(rx,it[6]) for rx in cfg['under_paint']): continue
            cc=it[1][it[2]].mean(1); ix=np.clip(((cc[:,0]-lo[0])/res).astype(int),0,W_-1); iz=np.clip(((cc[:,2]-lo[2])/res).astype(int),0,H_-1)
            top=zb[iz,ix]; it[2]=it[2][~((top>-1e20)&(cc[:,1]>top-.03))]
        items=[it for it in items if len(it[2])]
    if cfg.get('auto_trim',True):
        # small black or chrome materials filed under paint are trim: only the main paint shells take the car colour
        cnt={}
        for it in items:
            if it[0]=='P': cnt[it[5]]=cnt.get(it[5],0)+len(it[2])
        big=max(cnt.values()) if cnt else 0
        for it in items:
            if it[0]!='P' or cnt.get(it[5],0)>=.25*big: continue
            if re.search('chrom|silver',it[5],re.I): it[0]='C'
            elif np.asarray(it[4]).mean()<.12: it[0]='K'
    return items,dict(rad=rad,corners=corners,length=cfg['length'])
def finish(items,cfg):
    """Same node naming/merging as carprep.prep (cells along the car, wheels per corner), returns info, merged."""
    tyre=np.concatenate([it[1][it[2].reshape(-1)] for it in items if it[0]=='T'])
    corners={}
    for key,(sx,sz) in {'FR':(1,-1),'FL':(-1,-1),'RR':(1,1),'RL':(-1,1)}.items():
        t=tyre[(np.sign(tyre[:,0])==sx)&(np.sign(tyre[:,2])==sz)]
        corners[key]=dict(center=(t.min(0)+t.max(0))/2,radius=(t[:,1].max()-t[:,1].min())/2)
    rad=np.mean([c['radius'] for c in corners.values()]); track=np.mean([abs(c['center'][0]) for c in corners.values()])
    axle=np.mean([abs(c['center'][2]) for c in corners.values()])
    # rims, hubs and brakes in other materials: anything inside a wheel cylinder turns with the wheel
    moved=[]
    for it in items:
        cat,v,f,n,col,mname,node=it[:7]
        if cat in ('T','M','G','J','L','R','A') or len(f)==0: moved.append(it); continue
        cen=v[f].mean(1); inside=np.zeros(len(f),bool)
        for key,cc in corners.items():
            c0=cc['center']; r=np.hypot(cen[:,1]-c0[1],cen[:,2]-c0[2])
            inside|=(r<rad*.93)&(np.abs(cen[:,0]-c0[0])<rad*.42)
        if inside.any():
            moved.append(['M',v,f[inside],n,col,mname,node]); moved.append([cat,v,f[~inside],n,col,mname,node])
        else: moved.append(it)
    items=[it for it in moved if len(it[2])]
    nodes=[]
    def add(name,v,f,n,col):
        if len(f)==0: return
        used=np.unique(f); remap=-np.ones(len(v),np.int64); remap[used]=np.arange(len(used))
        nodes.append((name,v[used],remap[f],None if n is None else n[used],col))
    for cat,v,f,n,col,mname,node,*_x in items:
        cen=v[f].mean(1); hexcol='%02x%02x%02x'%tuple((np.clip(col,0,1)*255).astype(int))
        if cat in ('T','M'):
            # only geometry near a hub belongs to the wheel; the rest (wheel arches, brake lines) stays on the body
            for key,(sx,sz) in {'FR':(1,-1),'FL':(-1,-1),'RR':(1,1),'RL':(-1,1)}.items():
                cc=corners[key]['center']; r=np.hypot(cen[:,1]-cc[1],cen[:,2]-cc[2])
                sel=(np.sign(cen[:,0])==sx)&(np.sign(cen[:,2])==sz)&(r<rad*1.15)&(np.abs(cen[:,0]-cc[0])<rad*1.1)
                add(f"W{key}{cat}_{hexcol}",v,f[sel],n,col)
            continue
        ix=(cen[:,0]>0).astype(int); iy=(cen[:,1]>cfg.get('waist',2.6)).astype(int)
        iz=np.clip(((cen[:,2]+cfg['length']/2)/2.6).astype(int),0,9); cell=ix*100+iy*10+iz
        for c in np.unique(cell):
            sel=np.where(cell==c)[0]
            for k in range(0,len(sel),19000): add(f"{cat}{c:03d}{k//19000}_{hexcol}",v,f[sel[k:k+19000]],n,col)
    merged={}
    for name,v,f,n,col in nodes:
        while name in merged and len(merged[name][1])+len(f)>19500: name=name+'b'
        if name in merged:
            mv,mf,mn,mc=merged[name]
            merged[name]=(np.concatenate([mv,v]),np.concatenate([mf,f+len(mv)]),None if (mn is None or n is None) else np.concatenate([mn,n]),mc)
        else: merged[name]=(v,f,n,col)
    o=0.1; rv=np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]]); rf=np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]])
    merged['REF']=(rv,rf,rv/o,(1,1,1))
    allv=np.concatenate([m[0] for k,m in merged.items() if k!='REF'])
    info=dict(rad=round(float(rad),3),track=round(float(track),3),axle=round(float(axle),3),length=round(float(allv[:,2].max()-allv[:,2].min()),2),
        width=round(float(allv[:,0].max()-allv[:,0].min()),2),height=round(float(allv[:,1].max()),2),front=round(float(allv[:,2].min()),2),rear=round(float(allv[:,2].max()),2))
    return info,merged
