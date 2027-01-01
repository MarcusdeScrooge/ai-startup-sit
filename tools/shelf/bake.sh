#!/bin/bash
# R174: every model of the game (module Stock) made ready in the engine and put into assets/shelf.rbxm, which .github/build-place.luau puts into the place.
# usage: NYD_NAME=igor bash tools/shelf/bake.sh [parts=24]      needs: tools/nyd/test.sh run once (it makes .tools/probe). Run it again when models were added: what is not in the file is fetched by every server.
R=$(cd "$(dirname "$0")/../.." && pwd); cd "$R"; N=${1:-24}; NAME=${NYD_NAME:?set NYD_NAME}; REPO=MarcusdeScrooge/ai-startup-sit; W="$R/.tools/probe"; [ -d "$W" ] || { echo "run tools/nyd/test.sh once first"; exit 1; }
rm -f "$W"/.github/probe/p_*.luau; for k in $(seq 0 $((N-1))); do python3 tools/play/mkplay.py "$W/.github/probe/p_bake$k.luau" "bake${k}_$N" >/dev/null || exit 1; echo "-- $(date +%s)" >> "$W/.github/probe/p_bake$k.luau"; done
python3 - "$W" <<'P'
import sys; w=sys.argv[1]
p=w+'/.github/luau_exec.py'; s=open(p).read(); a='    print("results", json.dumps(s.get("output"))[:3000])\n'
if 'BAKE' not in s:
    assert a in s; s=s.replace(a,'''    for r in ((s.get("output") or {}).get("results") or []):
        if isinstance(r, str) and r.startswith("BAKE"): os.makedirs("out", exist_ok=True); open("out/" + r.split(":", 1)[0], "w").write(r); s["output"] = None # R174
'''+a); open(p,'w').write(s)
p=w+'/.github/workflows/probe.yml'; s=open(p).read(); i=s.find('      - uses: actions/upload-artifact')
if i>0: s=s[:i]
s=s.replace('contents: read','contents: write')
if 'nyd/shelf' not in s: s=s.rstrip()+'''
      - name: Keep the packed models in a branch of their own
        env:
          T: ${{ secrets.GITHUB_TOKEN }}
        run: |
          [ -d out ] || exit 0
          cd out && git init -q && git add -A && git -c user.name=nyd-asset-bot -c user.email=nyd-asset-bot@users.noreply.github.com commit -qm "Shelf"
          git push -q -f "https://x-access-token:$T@github.com/$GITHUB_REPOSITORY" HEAD:refs/heads/nyd/shelf
'''
open(p,'w').write(s)
P
cd "$W"; git add -Af .github; git commit -qm "Shelf $NAME"; sha=$(git rev-parse HEAD); git push -q -f origin "HEAD:nyd/probe-$NAME" || exit 1
id=; for i in $(seq 1 25); do sleep 4; id=$(gh run list --repo $REPO --workflow probe.yml --branch "nyd/probe-$NAME" --limit 5 --json databaseId,headSha -q ".[]|select(.headSha==\"$sha\")|.databaseId" | head -1); [ -n "$id" ] && break; done
for i in $(seq 1 110); do [ "$(gh run view $id --repo $REPO --json status -q .status)" = completed ] && break; sleep 5; done
gh run view $id --repo $REPO --log | grep -E "BAKED|MISSING|state |ERR|not started" | sed 's/^.*Z //' | cut -c1-300
rm -rf "$R/.tools/bake"; mkdir -p "$R/.tools/bake"; git fetch -q -f origin nyd/shelf:refs/remotes/origin/nyd/shelf && git archive origin/nyd/shelf | tar x -C "$R/.tools/bake"; ls "$R/.tools/bake" | wc -l
