#!/bin/bash
# usage: PARTS="home cops,theft" play/go.sh "label" [width]   (max 3 parallel parts; result in play/out.txt)
# Builds the autoplay out of THIS checkout's src/, pushes it on this checkout's own branch, waits, prints the log.
HERE=$(cd "$(dirname "$0")" && pwd); LAB=$(dirname "$HERE"); NAME=$(basename "$LAB"); W=/home/claude/pw/$NAME
REPO=MarcusdeScrooge/ai-startup-sit
[ -d $W ] || { cd /home/claude/wt; git worktree add -q -B nyd/probe-$NAME $W nyd/assets; cd $W; sed -i "s#branches: \['nyd/assets'\]#branches: ['nyd/probe-*']#" .github/workflows/probe.yml; git add -A; git commit -qm "probe branch $NAME"; }
cd $HERE && python3 mkplay.py play.luau >/dev/null && printf 'local fs=require("@lune/fs") local l=require("@lune/luau") local ok,e=pcall(l.compile,fs.readFile("%s/play.luau")) if not ok then print("SYNTAX",e) end\n' "$HERE" > /tmp/one_$NAME.luau && /home/claude/tools/lune run /tmp/one_$NAME.luau
python3 - "$W" <<'PY'
import sys,glob,os
for f in glob.glob(sys.argv[1]+'/.github/probe/p_*.luau'): os.remove(f)
os.makedirs(sys.argv[1]+'/.github/probe',exist_ok=True)
PY
for part in ${PARTS:-home}; do python3 mkplay.py $W/.github/probe/p_${part//,/_}.luau $part >/dev/null; done
cd $W; git add -Af .github/probe; git commit -qm "Probe $NAME: ${1:-run}"; sha=$(git rev-parse HEAD); git push -q -f origin nyd/probe-$NAME
id=; for i in $(seq 1 20); do sleep 4; id=$(gh run list --repo $REPO --workflow probe.yml --branch nyd/probe-$NAME --limit 5 --json databaseId,headSha -q ".[]|select(.headSha==\"$sha\")|.databaseId" | head -1); [ -n "$id" ] && break; done
[ -z "$id" ] && { echo "no run started"; exit 1; }
for i in $(seq 1 100); do s=$(gh run view $id --repo $REPO --json status -q .status); [ "$s" = completed ] && break; sleep 7; done
gh run view $id --repo $REPO --log > $HERE/raw.txt
grep -E "^.*(== task|state|results|LOG)" $HERE/raw.txt | sed 's/^.*Z //' | grep -v "NYD\] asset\|NYD\] kit3" > $HERE/out.txt; cut -c1-${2:-420} $HERE/out.txt | head -400
