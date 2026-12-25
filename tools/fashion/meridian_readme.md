# VORSAINE MERIDIAN 24
Source `Rolex batgirl`, pistolgripmedia, CC BY 4.0; official Sketchfab model [6b75cd3a4c6d407cbb9202c5085ea326](https://sketchfab.com/3d-models/rolex-batgirl-6b75cd3a4c6d407cbb9202c5085ea326). License: https://creativecommons.org/licenses/by/4.0/. Original GLB acquired through the repository's authorized download workflow; source SHA `b080bef5d13502d972fea6a9659b20b86c6ed7d0f5c16228db5b9c2d2b0de833`. Asset extras preserve exact original author/title/source/license, distinguish adaptation. Source geometry is not AI/scan lump: 256 original watch surface primitives, total 110,598 source watch triangles, 160 independent bracelet links, full real clasp, geometry dial/hands/date, complete case. Author's production method independently unverified. No affiliation or endorsement implied; mesh license does not alone clear third-party product shape or branding. No original wordmark, crown, paperwork or branding on visible derivative.

## Reproduction
With repo root and exact input GLB:
```sh
cc -O3 -shared -fPIC tools/cars/mesh.c -o /tmp/mesh.so -lm
NYD_MESH_LIB=/tmp/mesh.so python tools/fashion/prepare_meridian.py batgirl-official.glb output/
python tools/fashion/verify_meridian.py output/
blender -b -t 4 -P tools/fashion/render_meridian_qa.py -- output/fashion_watch_meridian.glb meridian-final output/
blender -b -t 4 -P tools/fashion/render_meridian_qa.py -- output/fashion_watch_meridian_world.glb meridian-world-exact output/
```
The prep script transforms only source geometry/UVs/textures/materials, no invented wearable geometry; source packaging removed, 32 rows x5 individual original links rigidly articulated, genuine original clasp shifted, 3 original signature hand dividers removed; new distinct silver dial, burgundy/graphite bezel and champagne center link PBR. Exact original printed bezel and dial geometry kept intact in both LODs to avoid QEM distortion. Central link source geometry retains additional budget to preserve real 3D closed wrist opening; side slits are normal segmented bracelet gaps. Macro 22,602 vs world 15,678 triangles (source watch 110,598), 12 visible MeshParts (plus hidden REF); mechanically articulated pose only, not functioning real watch mechanism. Use `B.watchData` `x=1.4254534294640964,z=.8715694546699524`, node and mesh `REF` .2; actual full hole spans ~57×35mm. Source geometry faces -Z glTF, bracelet axis +Y. Physical aperture measured separately on both exported meshes. Static verification only; Roblox asset import/Studio/runtime/device FPS not verified here.
