import sys;sys.path.insert(0,'/home/claude/tools');import gltf,texbake,numpy as np,cv2,zrender,os
def load(path,names=False):
    j,b,P=gltf.prims(path); cache={}; T=[];C=[];N=[]
    for p in P:
        m=p['mat']; key=-1 if m is None else m
        if key not in cache:
            md=dict(img=None,fac=np.array([.6,.6,.6]))
            if m is not None:
                mat=j['materials'][m]; pbr=mat.get('pbrMetallicRoughness',{})
                if 'KHR_materials_pbrSpecularGlossiness' in mat.get('extensions',{}):
                    q=mat['extensions']['KHR_materials_pbrSpecularGlossiness']; pbr=dict(baseColorFactor=q.get('diffuseFactor'),baseColorTexture=q.get('diffuseTexture'))
                md['fac']=np.array((pbr.get('baseColorFactor') or [1,1,1,1])[:3])**(1/2.2)
                t=pbr.get('baseColorTexture')
                if t:
                    d=texbake.decode(j,b,t['index'])
                    if d is not None: md['img']=d[0]; md['tc']=t.get('texCoord',0)
            cache[key]=md
        md=cache[key]; t=p['v'][p['f']]; T.append(t); N.append((p['names'],len(t),None if m is None else j['materials'][m].get('name')))
        a=p['p']['attributes'].get('TEXCOORD_%d'%md.get('tc',0))
        if md['img'] is not None and a is not None:
            uv=gltf.acc(j,b,a).astype(float)[p['f']].mean(1); im=md['img']; H,W=im.shape[:2]
            C.append(im[np.clip((np.mod(uv[:,1],1)*H).astype(int),0,H-1),np.clip((np.mod(uv[:,0],1)*W).astype(int),0,W-1)][:,:3]/255*md['fac'])
        else: C.append(np.tile(md['fac'],(len(t),1)))
    return np.concatenate(T),np.concatenate(C),N
def auto(T):
    lo,hi=T.reshape(-1,3).min(0),T.reshape(-1,3).max(0); e=hi-lo; L,H,W=np.argsort(-e)
    return (T-(lo+hi)/2)/e.max(),e,(L,H,W)
if __name__=='__main__':
    rows=[]; W,H=430,240
    for n in sys.argv[2:]:
        f=n if n.endswith('.glb') else f'/home/claude/gsrc/{n}.glb'
        T,C,N=load(f); Q,e,o=auto(T)
        a=[zrender.render(Q,C,y,p,W,H) for y,p in ((.6,-.35),(np.pi/2,-.05),(0,-.05),(-2.4,-.5))]
        a=[np.array(x,dtype=np.uint8,copy=True) for x in a]
        cv2.putText(a[0],f"{os.path.basename(f)[:-4]} tris {len(T)} prims {len(N)} ext {np.round(e,2)}",(4,14),0,.4,(255,0,0),1); rows.append(np.hstack(a))
    cv2.imwrite(sys.argv[1],np.vstack(rows)[...,::-1])
