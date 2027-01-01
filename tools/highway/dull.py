"""R179. Gives an older GLB (colour only: Roblox imports it as shiny plastic) a roughness map, so that it comes in as a SurfaceAppearance: python3 dull.py IN OUT [value 0..255] [u0:u1:value ...] (strips of the picture, 0..1)."""
import sys, json, struct, numpy as np, cv2
src, out = sys.argv[1:3]; base = int(sys.argv[3]) if len(sys.argv) > 3 else 238; b = open(src, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; g = json.loads(b[20:20+n]); blob = bytearray(b[28+n:])
im = np.full((128, 128), base, np.uint8)
for a in sys.argv[4:]: u0, u1, v = (float(x) for x in a.split(':')); im[:, int(u0*128):int(u1*128)] = int(v)
enc = cv2.imencode('.jpg', np.dstack([np.zeros_like(im), im, np.zeros_like(im)]), [cv2.IMWRITE_JPEG_QUALITY, 95])[1].tobytes() # written blue green red: roughness is the green one
while len(blob) % 4: blob.append(0)
g['bufferViews'].append({'buffer': 0, 'byteOffset': len(blob), 'byteLength': len(enc)}); blob.extend(enc); g['images'].append({'bufferView': len(g['bufferViews'])-1, 'mimeType': 'image/jpeg', 'name': 'rough'}); g['textures'].append({'source': len(g['images'])-1, 'sampler': 0}); k = 0
for m in g['materials']:
    p = m.get('pbrMetallicRoughness', {})
    if 'baseColorTexture' in p: p.update(metallicRoughnessTexture={'index': len(g['textures'])-1}, metallicFactor=1, roughnessFactor=1); m.pop('extensions', None); k += 1
while len(blob) % 4: blob.append(0)
g['buffers'] = [{'byteLength': len(blob)}]; js = json.dumps(g, separators=(',', ':')).encode(); js += b' '*(-len(js) % 4)
open(out, 'wb').write(struct.pack('<III', 0x46546C67, 2, 20+len(js)+8+len(blob))+struct.pack('<II', len(js), 0x4E4F534A)+js+struct.pack('<II', len(blob), 0x004E4942)+bytes(blob)); print(out, k, 'materials', len(blob))
