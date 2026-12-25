# R64 brake source parts: exact R63 source geometry, real hub motion

## Why
The approved two source car kits grouped all red calipers into one skinned shell across four corners. Sirocco also grouped four circular discs with four gray caliper backings; Velaro grouped four thin hub rings with unrelated body pieces. The spinning wheel proxy never carried these shell meshes, so the calipers/discs did not follow steering/suspension. This change only regroups actual existing source triangles into measured corner-local rigid pieces.

## Sources and byte-for-byte export
Input exact previously approved source-rigged GLBs only. `tools/cars/split_brakes.py` verifies original SHA, connected islands, measured wheel hubs, every source triangle POSITION/NORMAL/TEXCOORD_0/material, all untouched prims/skin, complete source face coverage, original texture bytes. Output `release/r63_sirocco_v3.glb` SHA `3dded62228cc1d79f031eb69c407d136b2777d71613e2d62942c39f0599a483e`, `release/r63_velaro_v3.glb` SHA `abb29d86b80eea92d1d9f466a09a7cc790ab9b3b95561656b66d1e0709509759`; metadata adjacent JSON has measured source IDs, bbox/face counts, gray island classification/centers/spans. The same script reproduced the two files byte-identically.

* Sirocco 42→52 meshes, exact unchanged 38,782 source triangles. Four actual red calipers, four narrow gray backings attached to same non-spinning uprights, four thin circular actual disc islands now on spinning wheel hubs. C chrome metallic category retained (no tire or rim tint). Gray backings keep source atlas and don't take red caliper color.
* Velaro 53→60 meshes, exact unchanged 44,442 triangles. Four actual red calipers on uprights; four circular hub rings centered on source wheel axle now rotate with original existing separate M rotor. Other source SC02 cabin/body geometry unchanged and retains original skin weights; original metallic C category retained.
* No new visible geometry, no new textures/materials, no source changes or asset generation. +10 and +7 low-poly MeshParts (not triangles); old grouped car asset remains supported by runtime until all four named calipers are present. Owner should measure actual phone performance before public rollout.

## Runtime
Apply `caliper_runtime_final.patch` to `src_r55/Geometry.lua`, `src_r55/Coachwork.lua` (small hunks; Estate work may alter neighboring builder callback context, preserve it). Existing shell C `_caliper` role remains for Works; separate `_caliperback` hardware excluded from tint; `W[FR][RL]C_ffffff_rotor/hubring` are regular rigid wheel parts, no tune role. Only enable all 4 red parts as a complete kit. Both player and remote/street use same actual hub transform, steering/yaw, rear static, wheel rotor roll separately; player suspension/camber/toe also carry fixed pieces. For torn wheel, hide remaining unsupported caliper hardware (source does not model a suspension upright). No fake geometry added.

## Verification
`split-brakes-release.log` and `repro.log`: exact source proof / byte-identical build. `offline_motion_final.luau`: local Lune test uses true source-measured hub and backing center positions, actual `Geometry.wheelsOf` and `Geometry.rollWheels` functions, extracts exact `rig:pose` function, deterministic lightweight runtime stubs. Both cars passed independent spin/steer/suspension test; not Roblox engine simulation. `caliper_guard_final.luau`: append guard to `tools/play/test.luau`, with actual imported source MeshParts verifies primary 4 calipers and gray backing complete set, original rotating rotor/hub ring parts, real player rig/remote roll/steer/suspension, no skin bones. Bundled `start,calipers64` compiled successfully. Run after real updated asset imports:

```sh
bash tools/nyd/check.sh
PARTS="start,calipers64 start,r63cars start,works63" bash tools/nyd/test.sh "R64 real source brake assembly"
```

A true engine pass needs `CLIENT true` + `distinct errors 0`; not yet run by this worker because actual new assets were not uploaded. No branch push, root repo edit, Roblox import, or game publishing performed. Visual proof `*-release-rest.png`, `*-release-turned_rolled.png`, `*-release-brake_assembly.png` is offline Blender GLB geometry rendering, not gameplay screenshot. Peer independent full source triangle+normal+UV+material comparison exact, source attribution and atlas unchanged.
