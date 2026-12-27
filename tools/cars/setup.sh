#!/bin/bash
# setup.sh DIR: one flat folder with the newest copy of every car tool (tools/*.py under tools/cars/*), ready for build4.py
T=$(cd "$(dirname "$0")/.." && pwd); D=${1:-/home/claude/work/cb}; mkdir -p "$D"; cp "$T"/*.py "$D"/; cp "$T"/cars/*.py "$T"/cars/*.json "$T"/cars/*.jpg "$D"/
gcc -O3 -march=native -shared -fPIC "$T"/cars/mesh.c -o "$D"/mesh.so -lm; sed -i "s#/home/claude/tools#$D#g; s#/home/claude/view_cars#$D#g" "$D"/*.py; echo "$D"
for c in "$T"/*.c "$T"/cars/look.c; do gcc -O3 -march=native -ffast-math "$c" -o "$D"/$(basename "${c%.c}") -lm 2>/dev/null; done
