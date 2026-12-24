#!/bin/bash
# 1. syntax of every script in src_r55, 2. builds the place file, 3. the same verification as before publishing. Publishes nothing.
set -e; R=$(cd "$(dirname "$0")/../.." && pwd); cd "$R"; bash tools/nyd/setup.sh; L="$R/.tools/lune"
{ echo 'local fs=require("@lune/fs") local l=require("@lune/luau") local bad=0'; for f in src_r55/*.lua; do echo "do local ok,e=pcall(l.compile,fs.readFile(\"$f\")) if not ok then bad+=1 print(\"$f\",e) end end"; done; echo 'if bad>0 then require("@lune/process").exit(1) end'; } > .tools/syn.luau
"$L" run .tools/syn.luau; python3 tools/nyd/build_place.py; "$L" run .github/build-place.luau
