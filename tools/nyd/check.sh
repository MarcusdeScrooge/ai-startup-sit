#!/bin/bash
# properties that scripts of a LIVE game may not write (the test engine allows it, so tests stay green while the game freezes)
if grep -nE "\.(RenderFidelity|CollisionFidelity|MeshId|HasSkinnedMesh|ShadowMap|Technology) *=[^=]" "$(cd "$(dirname "$0")/../.." && pwd)"/src_r55/*.lua | grep -v pcall; then echo "FORBIDDEN: these properties are closed to scripts of a live game"; exit 1; fi
# 1. syntax of every script in src_r55, 2. builds the place file, 3. the same verification as before publishing. Publishes nothing.
set -e; R=$(cd "$(dirname "$0")/../.." && pwd); cd "$R"; bash tools/nyd/setup.sh; L="$R/.tools/lune"
python3 tools/nyd/scopes.py # every name declared where it is used (R89)
python3 tools/nyd/names.py # names that exist nowhere (they compile and fail only when the line runs)
{ echo 'local fs=require("@lune/fs") local l=require("@lune/luau") local bad=0'; for f in src_r55/*.lua; do echo "do local ok,e=pcall(l.compile,fs.readFile(\"$f\")) if not ok then bad+=1 print(\"$f\",e) end end"; done; echo 'if bad>0 then require("@lune/process").exit(1) end'; } > .tools/syn.luau
"$L" run .tools/syn.luau; python3 tools/nyd/build_place.py; "$L" run .github/build-place.luau
