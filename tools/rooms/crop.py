"""R162. The page of a small model is mostly empty: cut it to the part that is used (powers of two), the places on it are counted anew. python3 crop.py file.glb ..."""
import sys,json,struct,numpy as np,cv2
def run(f):
    b=open(f,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); bn=bytearray(b[28+n:]); V=j['bufferViews']; data=[bytes(bn[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']]) for v in V]; box={}
    prim=[p for m in j['meshes'] for p in m['primitives']]; tex=lambda p:j['textures'][j['materials'][p['material']]['pbrMetallicRoughness']['baseColorTexture']['index']]['source'] if 'material' in p and 'baseColorTexture' in j['materials'][p['material']].get('pbrMetallicRoughness',{}) and 'TEXCOORD_0' in p['attributes'] else None
    uv={}
    for p in prim:
        i=tex(p)
        if i is None: continue
        a=j['accessors'][p['attributes']['TEXCOORD_0']]; assert a['componentType']==5126 and 'byteStride' not in V[a['bufferView']]; o=a.get('byteOffset',0); q=np.frombuffer(data[a['bufferView']],'<f4',a['count']*2,o).reshape(-1,2).copy(); uv[p['attributes']['TEXCOORD_0']]=(q,i); m=q.max(0); box[i]=np.maximum(box.get(i,m),m)
    P2=(64,128,256,512,1024); said=[]
    for i,m in box.items():
        im=j['images'][i]; pic=cv2.imdecode(np.frombuffer(data[im['bufferView']],np.uint8),1); H,W=pic.shape[:2]; w=next((k for k in P2 if k>=m[0]*W+1.5),W); h=next((k for k in P2 if k>=m[1]*H+1.5),H); w,h=min(w,W),min(h,H); pic=pic[:h,:w]; im['mimeType']='image/png'; data[im['bufferView']]=cv2.imencode('.png',pic)[1].tobytes(); box[i]=np.array([W/w,H/h]); said.append((w,h))
    for k,(q,i) in uv.items(): a=j['accessors'][k]; o=a.get('byteOffset',0); d=bytearray(data[a['bufferView']]); q=(q*box[i]).astype('<f4'); d[o:o+q.nbytes]=q.tobytes(); data[a['bufferView']]=bytes(d); a.pop('min',None); a.pop('max',None)
    out=bytearray()
    for v,d in zip(V,data):
        while len(out)%4: out.append(0)
        v['byteOffset']=len(out); v['byteLength']=len(d); out+=d
    while len(out)%4: out.append(0)
    j['buffers']=[dict(byteLength=len(out))]; js=json.dumps(j,separators=(',',':')).encode(); js+=b' '*(-len(js)%4); open(f,'wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(out))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(out),0x004E4942)+bytes(out)); print(f.split('/')[-1],said)
for f in sys.argv[1:]: run(f)
