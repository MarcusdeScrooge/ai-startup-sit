"""texcheck.py out_prefix file.glb ...: every picture inside the models at full size, plain and with the contrast pulled up, so that
watermarks, links, brand names, faces and printed pages are seen BEFORE anything is uploaded (R53: one was not, the owner got a warning)."""
import sys,json,struct,cv2,numpy as np
T=[]
for f in sys.argv[2:]:
    d=open(f,'rb').read(); n=struct.unpack('<I',d[12:16])[0]; j=json.loads(d[20:20+n]); b=d[20+n+8:]
    for i,im in enumerate(j.get('images',[])):
        bv=j['bufferViews'][im['bufferView']]; a=cv2.imdecode(np.frombuffer(b,np.uint8,bv['byteLength'],bv.get('byteOffset',0)),1)
        if a.std()<1.2: continue      # one flat colour
        use=[m['name'] for m in j['meshes'] if any((j['materials'][p['material']].get('pbrMetallicRoughness',{}).get('baseColorTexture') or {}).get('index')==i for p in m['primitives'])]
        lab=cv2.cvtColor(a,cv2.COLOR_BGR2LAB); lab[...,0]=cv2.createCLAHE(6,(8,8)).apply(lab[...,0]); e=cv2.cvtColor(lab,cv2.COLOR_LAB2BGR)
        s=512/max(a.shape[:2]); t=[cv2.resize(q,None,fx=s,fy=s) for q in (a,e)]; t=np.hstack([cv2.copyMakeBorder(q,18,512-q.shape[0],0,512-q.shape[1],cv2.BORDER_CONSTANT) for q in t])
        cv2.putText(t,f.split('/')[-1][:18]+' %d '%i+','.join(use)[:60],(3,13),0,.42,(0,255,255),1); T.append(t)
while len(T)%2: T.append(np.zeros_like(T[0]))
R=[np.hstack(T[k:k+2]) for k in range(0,len(T),2)]
for q in range(0,len(R),4): cv2.imwrite('%s%d.jpg'%(sys.argv[1],q//4),np.vstack(R[q:q+4]),[cv2.IMWRITE_JPEG_QUALITY,90])
print(len(T),'pictures',-(-len(R)//4),'sheets')
