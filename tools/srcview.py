"""srcview.py src.glb out.png: quick look at a source model, per-triangle texture colour, four views (auto-fit)"""
import sys;sys.path.insert(0,'/home/claude/tools');import gltf,texbake,numpy as np,cv2,zrender
j,b,P=gltf.prims(sys.argv[1]); cache={}
T=[];C=[]
for p in P:
    m=p['mat']; key=-1 if m is None else m
    if key not in cache:
        md=dict(img=None,fac=np.array([.6,.6,.6]))
        if m is not None:
            mat=j['materials'][m]; pbr=mat.get('pbrMetallicRoughness',{})
            md['fac']=np.array((pbr.get('baseColorFactor') or [1,1,1,1])[:3])**(1/2.2)
            t=pbr.get('baseColorTexture')
            if t:
                d=texbake.decode(j,b,t['index'])
                if d is not None: md['img']=d[0]; md['tc']=t.get('texCoord',0)
        cache[key]=md
    md=cache[key]; t=p['v'][p['f']]; T.append(t)
    a=p['p']['attributes'].get('TEXCOORD_%d'%md.get('tc',0))
    if md['img'] is not None and a is not None:
        uv=gltf.acc(j,b,a).astype(float)[p['f']].mean(1); im=md['img']; H,W=im.shape[:2]
        C.append(im[np.clip((np.mod(uv[:,1],1)*H).astype(int),0,H-1),np.clip((np.mod(uv[:,0],1)*W).astype(int),0,W-1)]/255*md['fac'])
    else: C.append(np.tile(md['fac'],(len(t),1)))
T=np.concatenate(T); C=np.concatenate(C)
ims=[zrender.render(T,C,y,p,640,360) for y,p in ((0.6,-0.4),(2.5,-0.4),(3.14159,-0.35),(-1.5708,-0.05))]
cv2.imwrite(sys.argv[2],np.vstack([np.hstack(ims[:2]),np.hstack(ims[2:])])[...,::-1])
