"""Static, offline GLB invariants for the two real source-body kits (not a Roblox run)."""
import hashlib,json,re,sys
from pathlib import Path
import numpy as np
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'tools'))
import gltf

def verify(kind,out):
    base=Path(out)/('r63_'+kind)
    path=base.with_name(base.name+'_v3.glb')
    meta=json.loads(base.with_name(base.name+'_meta.json').read_text())
    j,b,ps=gltf.prims(path)
    assert hashlib.sha256(path.read_bytes()).hexdigest()==meta['sha256']
    assert len(j['skins'])==1 and len(j['skins'][0]['joints'])==5*4*12
    assert j['asset']['extras']['license'].startswith('CC-BY-4.0')
    assert len(j['images'])==1
    meshes={p['names'][-1]:p for p in ps}
    assert len(meshes)==len(ps)==len(meta['meshes'])+1
    assert np.allclose(np.ptp(meshes['REF']['v'],axis=0),.2)
    assert meta['total_tris']==sum(meta['meshes'].values())<=50000
    for name,p in meshes.items():
        v=p['v'];f=p['f'];a=p['p']['attributes']
        assert np.isfinite(v).all() and f.min()>=0 and f.max()<len(v)
        assert np.isfinite(gltf.acc(j,b,a['NORMAL'])).all()
        if 'TEXCOORD_0' in a:
            uv=gltf.acc(j,b,a['TEXCOORD_0'])
            assert np.isfinite(uv).all()
            if "baseColorTexture" in j["materials"][p["mat"]]["pbrMetallicRoughness"]:
                assert uv.min()>=-1e-5 and uv.max()<=1.00001
        if name=='REF':continue
        assert len(f)==meta['meshes'][name] and 0<len(f)<=8800
        assert re.match(r'^(S[A-Z]\d+|Q[A-Z]{3}\d+|O[LR][A-Z]\d+|W[FR][RL][A-Z]|H[A-Z]\d+)_[0-9a-f]{6}',name)
        is_skin=name[0] in 'SQ'
        assert (j['nodes'][p['node']].get('skin')==0)==is_skin
        if is_skin:
            weights=gltf.acc(j,b,a['WEIGHTS_0']);joints=gltf.acc(j,b,a['JOINTS_0'])
            assert np.isfinite(weights).all() and weights.min()>=0 and np.allclose(weights.sum(1),1,atol=1e-5)
            assert joints.max()<240
        if 'baseColorTexture' in j['materials'][p['mat']]['pbrMetallicRoughness']:
            assert 'TEXCOORD_0' in a
    for side in 'LR':
        assert any(n.startswith('O'+side+'P') for n in meshes)
        for corner in 'FR':
            p=meshes['W'+corner+side+'T_ffffff']
            v=p['v']; c=(v.min(0)+v.max(0))/2
            assert np.sign(c[0])==(-1 if side=='L' else 1)
            assert np.sign(c[2])==(-1 if corner=='F' else 1)
            assert abs(abs(c[0])-meta['dims']['track'])<.12
            assert abs(abs(c[2])-meta['dims']['axle'])<.12
    for prefix in ('SI','HI','QHD','QTK','QBF','QBR','SP'):
        assert any(n.startswith(prefix) for n in meshes),prefix
    for role in ('upholstery','cabintrim','rim','caliper','aerotrim'):
        assert any(n.endswith('_'+role) for n in meshes),role
    for name in ('hood','boot'):
        assert meta['workshop'][name]
    print(kind,'parts',len(meshes)-1,'triangles',meta['total_tris'],'240 joints; finite positions/UV/skin; all panel/wheel/cabin/workshop groups; source metadata and exact SHA: PASS')
if __name__=='__main__':
    out=sys.argv[1] if len(sys.argv)>1 else ROOT/'r63-output'
    for k in ('sirocco','velaro'):verify(k,out)
