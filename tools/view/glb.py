"""Export one car's high-detail Blender surfaces (from Cage/Orbit/Lynx/Nord LOD0 modules) to a binary glTF.
Each panel becomes its own mesh node so Roblox imports one MeshPart per panel; smooth vertex normals per panel."""
import json,struct,sys,numpy as np
sys.path.insert(0,'/home/claude/tools')
from mesh import load
MAT={'Paint':[0.93,0.35,0.05,1],'Glass':[0.05,0.07,0.09,1],'Basalt':[0.06,0.06,0.07,1],'Inox':[0.75,0.75,0.78,1],
     'Lens':[0.7,0.05,0.03,1],'Diode':[1,0.95,0.85,1],'Xenon':[0.9,0.93,1,1]}
METAL={'Inox':1.0,'Paint':0.3}
ROUGH={'Paint':0.25,'Glass':0.05,'Inox':0.2,'Basalt':0.6}
def export(prefix,out,scale=1.0):
    parts=load(prefix,0)
    groups={}
    for r in parts:
        key=f"{r[0]}_{r[1]}"
        g=groups.setdefault(key,{'mat':r[1],'v':[],'f':[]})
        off=sum(len(v) for v in g['v'])
        v=np.array(r[2],np.float32).reshape(-1,3); f=np.array(r[3],np.uint32).reshape(-1,3)-1+off
        g['v'].append(v); g['f'].append(f)
    mats=sorted(set(g['mat'] for g in groups.values()))
    gl={'asset':{'version':'2.0','generator':'NYD exporter'},'scene':0,'scenes':[{'nodes':[]}],'nodes':[],'meshes':[],
        'materials':[{'name':m,'pbrMetallicRoughness':{'baseColorFactor':MAT.get(m,[.5,.5,.5,1]),'metallicFactor':METAL.get(m,0.0),'roughnessFactor':ROUGH.get(m,0.5)}} for m in mats],
        'accessors':[],'bufferViews':[],'buffers':[]}
    blob=bytearray()
    def add(arr,target,comp,typ,mm=False):
        while len(blob)%4: blob.append(0)
        off=len(blob); b=arr.tobytes(); blob.extend(b)
        gl['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(b),'target':target})
        acc={'bufferView':len(gl['bufferViews'])-1,'componentType':comp,'count':len(arr),'type':typ}
        if mm: acc['min']=arr.min(0).tolist(); acc['max']=arr.max(0).tolist()
        gl['accessors'].append(acc); return len(gl['accessors'])-1
    tris=0
    for name,g in sorted(groups.items()):
        v=np.concatenate(g['v'])*scale; f=np.concatenate(g['f'])
        if len(f)==0: continue
        # Roblox chassis: +Z is rear. glTF forward is +Z too; keep as is.
        n=np.zeros_like(v); fn=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])
        for k in range(3): np.add.at(n,f[:,k],fn)
        n/= (np.linalg.norm(n,axis=1)[:,None]+1e-9)
        pa=add(v.astype(np.float32),34962,5126,'VEC3',True); na=add(n.astype(np.float32),34962,5126,'VEC3')
        ia=add(f.astype(np.uint32).reshape(-1),34963,5125,'SCALAR')
        gl['meshes'].append({'name':name,'primitives':[{'attributes':{'POSITION':pa,'NORMAL':na},'indices':ia,'material':mats.index(g['mat'])}]})
        gl['nodes'].append({'name':name,'mesh':len(gl['meshes'])-1}); gl['scenes'][0]['nodes'].append(len(gl['nodes'])-1)
        tris+=len(f)
    while len(blob)%4: blob.append(0)
    gl['buffers'].append({'byteLength':len(blob)})
    js=json.dumps(gl,separators=(',',':')).encode()
    while len(js)%4: js+=b' '
    data=struct.pack('<III',0x46546C67,2,12+8+len(js)+8+len(blob))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(blob),0x004E4942)+bytes(blob)
    open(out,'wb').write(data)
    return len(gl['meshes']),tris,len(data)
if __name__=='__main__':
    print(export(sys.argv[1],sys.argv[2]))
