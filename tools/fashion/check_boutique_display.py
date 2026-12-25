"""Check actual authored GLB vertex bounds against exact in-game display cases.
Usage: python tools/fashion/check_boutique_display.py geometry.json marine_world.glb meridian_world.glb
Geometry comes from boutique_preview.luau. Uses the same scaling law as Boutique.watch.
"""
import json, sys
from pathlib import Path
import numpy as np
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import gltf

if len(sys.argv)!=4:
    raise SystemExit(__doc__)
data=json.loads(Path(sys.argv[1]).read_text())
worlds=dict(zip(('cavalier','vertige'),sys.argv[2:]))
room={q['name']:q for s in data['sites'] if s['key']=='time' for q in s['room']}
for key,source in worlds.items():
    meta=data['watches'][key]
    _,_,parts=gltf.prims(source)
    vertices=np.concatenate([q['v'] for q in parts if not any('REF' in n.upper() for n in q['names'])])
    for i,at in enumerate(data['watchPlaces'][key]):
        x,y,z=at['x'],at['y'],at['z']; t=at['tilt']
        scale=max(at['aperture']/meta['x'],at['aperture']/meta['z'])*1.045
        rotate=np.array([[1,0,0],[0,np.cos(t),-np.sin(t)],[0,np.sin(t),np.cos(t)]])
        transformed=vertices@rotate.T*scale+np.array([x,y,z]);lo=transformed.min(0);hi=transformed.max(0)
        case='TimeGalleryCase' if i else ('MarineWindowCase' if key=='cavalier' else 'MeridianWindowCase')
        pad=('TimeGalleryPedestal'+('1' if key=='vertige' else '-1')) if i else ('TimeWindowPedestal'+('1' if key=='cavalier' else '-1'))
        base=room[pad];top=base['cf'][1]+base['size'][1]/2
        lid=room[case+'Lid'];lid_inner=lid['cf'][1]-lid['size'][1]/2
        side=room[case+'Side1'];back=room[case+'Rear'];front=room[case+'Front']
        right=side['cf'][0]-side['size'][0]/2;left=room[case+'Side-1']['cf'][0]+side['size'][0]/2
        zmin=front['cf'][2]+front['size'][2]/2;zmax=back['cf'][2]-back['size'][2]/2
        assert abs(lo[1]-top)<.025, f'{key} {case} watch floating or clipping pad: {lo[1]} vs {top}'
        assert hi[1]<lid_inner-.03, f'{key} {case} watch clipping lid: {hi[1]} vs {lid_inner}'
        assert lo[0]>left+.03 and hi[0]<right-.03 and lo[2]>zmin+.03 and hi[2]<zmax-.03,(key,case,lo,hi)
        print(f'{key} {case}: lo={lo.round(3)} hi={hi.round(3)}; pad={top:.3f} lid={lid_inner:.3f}')
