# R63 Marine 01 source adaptation

This is a derivative of **Invicta Watch** by Víctor Hernández (victorhugohc), made in Blender, published 2018 and re-uploaded 2021, CC BY 4.0:
- [Original creator/model page](https://sketchfab.com/3d-models/invicta-watch-76347eb0081744ef9b46dafb8ebd3d96)
- [Exact licensed source archive GLB](https://huggingface.co/datasets/allenai/objaverse/resolve/main/glbs/000-071/76347eb0081744ef9b46dafb8ebd3d96.glb)
- [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
- Source SHA256: 0087e136c227b1d8882bc0d3431c95f00377b588ead52eeb310352225831ee0a.

Changes: articulate all 30 existing links rigidly, preserve the actual case and dial parts, correct the original cap to transparent crystal, retain original UV geometry and scale with distinct fictional VORSAINE magnetic-navy/teal/copper/ivory identity, remove all original printed branding; source QEM reduction for world LOD; .2 hidden REF marker with exact node and mesh names. The source has no functional clasp; terminal original center links close the visible loop. No additional visible model parts generated. License to source mesh is not permission to claim third-party brand affiliation or rights in trade dress.

From repository root, with local source file downloaded under the original author's terms:

```bash
cc -O3 -shared -fPIC tools/cars/mesh.c -o /tmp/nyd-mesh.so -lm
NYD_MESH_LIB=/tmp/nyd-mesh.so python tools/fashion/prepare_marine.py /path/to/invicta.glb /tmp/nyd-marine
python tools/fashion/verify_marine.py /tmp/nyd-marine
blender -b -t 4 --python tools/fashion/render_marine.py -- /tmp/nyd-marine/fashion_watch_marine.glb marine /tmp/nyd-marine
blender -b -t 4 --python tools/fashion/render_marine.py -- /tmp/nyd-marine/fashion_watch_marine_world.glb marine-world /tmp/nyd-marine
```

Actual outputs: macro 13,354 triangles, 7 visible MeshParts, SHA256 f0d0c1c45b9186734b0fca70e66b589422870db03902c701a5494136adc64e02; world 8,515 triangles, 7 visible MeshParts, SHA256 ced71b8a87c1d9df60dceb728644cc6339f308c26a02dc98b232fb28cf95d6ea. Aperture X=1.015398234889674, Z=.9539634250910003, wrist long axis +Y, face -Z. Independent static and PBR preview QA passed. Roblox runtime and moderation are separate release tests.
