// Per-material simplification: glTF primitives whose "material mesh-name" matches a rule get their own ratio/error
// (wheels hard, paint gently, hidden parts hard). usage: node simp_mat.mjs in.glb out.glb '[["regex",ratio,error],...]'
import { NodeIO } from '@gltf-transform/core';
import { ALL_EXTENSIONS } from '@gltf-transform/extensions';
import { weld, simplifyPrimitive, prune } from '@gltf-transform/functions';
import { MeshoptSimplifier } from 'meshoptimizer';
const [, , src, out, rulesJson] = process.argv;
const rules = JSON.parse(rulesJson);
await MeshoptSimplifier.ready;
const io = new NodeIO().registerExtensions(ALL_EXTENSIONS);
const doc = await io.read(src);
await doc.transform(weld());
let before = 0, after = 0;
const count = (p) => { const i = p.getIndices(); return (i ? i.getCount() : p.getAttribute('POSITION').getCount()) / 3; };
for (const mesh of doc.getRoot().listMeshes()) {
  for (const prim of mesh.listPrimitives()) {
    const m = prim.getMaterial();
    const key = ((m && m.getName()) || '') + ' ' + (mesh.getName() || '');
    const n0 = count(prim); before += n0;
    let rule = null;
    for (const [rx, ratio, err] of rules) { if (new RegExp(rx, 'i').test(key)) { rule = [ratio, err]; break; } }
    if (rule && rule[0] < 1 && n0 > 60) simplifyPrimitive(prim, { simplifier: MeshoptSimplifier, ratio: rule[0], error: rule[1], lockBorder: false });
    after += count(prim);
  }
}
await doc.transform(prune());
await io.write(out, doc);
console.log(`triangles ${before} -> ${after}`);
