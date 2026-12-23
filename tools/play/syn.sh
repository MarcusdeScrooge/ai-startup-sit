#!/bin/bash
# syntax of every script of this checkout (prints only errors)
S=$(cd "$(dirname "$0")/../src" && pwd); T=/tmp/syn_$(basename "$(dirname "$S")").luau
{ echo 'local fs=require("@lune/fs") local l=require("@lune/luau")'; for f in $S/*.lua; do echo "do local ok,e=pcall(l.compile,fs.readFile(\"$f\")) if not ok then print(\"$(basename $f)\",e) end end"; done; } > $T; /home/claude/tools/lune run $T
