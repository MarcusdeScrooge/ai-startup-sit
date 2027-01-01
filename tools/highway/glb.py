"""R176. A small writer of GLB files with colour, roughness and relief for each page (the older one, view_cabin/kit3d.py, knows colour only and everything made with it shines a little)."""
import json,struct,numpy as np,cv2
def write(out,meshes,pages,q=90): # meshes: name, points, faces, normals, uv, page (None: plain); pages: {k: (rgb, rough, normal or None)}
    gl={'asset':{'version':'2.0','generator':'NYD'},'scene':0,'scenes':[{'nodes':[]}],'nodes':[],'meshes':[],'materials':[],'accessors':[],'bufferViews':[],'images':[],'textures':[],'samplers':[{'magFilter':9729,'minFilter':9987,'wrapS':10497,'wrapT':10497}]}; blob=bytearray(); mats={}
    def view(b,tg=None):
        while len(blob)%4: blob.append(0)
        d={'buffer':0,'byteOffset':len(blob),'byteLength':len(b)}; blob.extend(b)
        if tg: d['target']=tg
        gl['bufferViews'].append(d); return len(gl['bufferViews'])-1
    def acc(a,tg,ct,ty,mm=False):
        d={'bufferView':view(np.ascontiguousarray(a).tobytes(),tg),'componentType':ct,'count':len(a),'type':ty}
        if mm: d['min']=a.min(0).tolist(); d['max']=a.max(0).tolist()
        gl['accessors'].append(d); return len(gl['accessors'])-1
    def tex(im,name): enc=cv2.imencode('.jpg',im[...,::-1],[cv2.IMWRITE_JPEG_QUALITY,q])[1].tobytes(); gl['images'].append({'bufferView':view(enc),'mimeType':'image/jpeg','name':name}); gl['textures'].append({'source':len(gl['images'])-1,'sampler':0}); return {'index':len(gl['textures'])-1}
    for k,(rgb,rough,nor) in pages.items():
        mr=np.dstack([np.zeros_like(rough),rough,np.zeros_like(rough)]); m={'name':'page%s'%k,'pbrMetallicRoughness':{'baseColorTexture':tex(rgb,'c%s'%k),'metallicRoughnessTexture':tex(mr,'r%s'%k),'metallicFactor':1,'roughnessFactor':1}}
        if nor is not None: m['normalTexture']=tex(nor,'n%s'%k)
        gl['materials'].append(m); mats[k]=len(gl['materials'])-1
    gl['materials'].append({'name':'plain','pbrMetallicRoughness':{'baseColorFactor':[1,1,1,1],'metallicFactor':0,'roughnessFactor':.8}}); plain=len(gl['materials'])-1
    o=.1; rv=np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]],float); rf=np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]])
    for nm,v,f,n,uv,pg in meshes+[('REF',rv,rf,rv/o,np.zeros((6,2)),None)]:
        at={'POSITION':acc(v.astype(np.float32),34962,5126,'VEC3',True),'NORMAL':acc(n.astype(np.float32),34962,5126,'VEC3'),'TEXCOORD_0':acc(uv.astype(np.float32),34962,5126,'VEC2')}
        gl['meshes'].append({'name':nm,'primitives':[{'attributes':at,'indices':acc(f.astype(np.uint32).reshape(-1),34963,5125,'SCALAR'),'material':mats.get(pg,plain)}]}); gl['nodes'].append({'name':nm,'mesh':len(gl['meshes'])-1}); gl['scenes'][0]['nodes'].append(len(gl['nodes'])-1)
    while len(blob)%4: blob.append(0)
    gl['buffers']=[{'byteLength':len(blob)}]; js=json.dumps(gl,separators=(',',':')).encode()
    while len(js)%4: js+=b' '
    open(out,'wb').write(struct.pack('<III',0x46546C67,2,20+len(js)+8+len(blob))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(blob),0x004E4942)+bytes(blob))
