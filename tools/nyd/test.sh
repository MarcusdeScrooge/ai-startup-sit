#!/bin/bash
# Runs the game with the scripts of THIS checkout inside the real Roblox engine (Luau execution). The live game is not changed.
# usage: NYD_NAME=igor PARTS="start,route start,arms,foot" bash tools/nyd/test.sh "label"
#   space = parallel runs (3 at most), comma = one run; about 5 minutes is the limit of one run. Parts: guard("name" in tools/play/test.luau
# needs: git push rights, gh signed in, node 22+, python3. Result: .tools/out.txt (raw log .tools/raw.txt)
R=$(cd "$(dirname "$0")/../.." && pwd); cd "$R"; bash tools/nyd/setup.sh || exit 1
NAME=${NYD_NAME:?set NYD_NAME to your own short name (igor, kollega, astra): it names the probe branch, two people with one name overwrite each other}; REPO=${NYD_REPO:-MarcusdeScrooge/ai-startup-sit}; W="$R/.tools/probe"
if [ ! -d "$W" ]; then
  git worktree prune; git fetch -q origin +refs/heads/nyd/assets:refs/remotes/origin/nyd/assets && git worktree add -q -f -B "nyd/probe-$NAME" "$W" origin/nyd/assets || exit 1
  sed -i "s#branches: \['nyd/assets'\]#branches: ['nyd/probe-*']#" "$W/.github/workflows/probe.yml"
fi
rm -f "$R/.tools/out.txt" "$R/.tools/raw.txt" "$W"/.github/probe/p_*.luau; mkdir -p "$W/.github/probe"
for part in ${PARTS:-start}; do
  python3 tools/play/mkplay.py "$W/.github/probe/p_${part//,/_}.luau" "$part" >/dev/null || exit 1
  echo "-- $(date +%s)" >> "$W/.github/probe/p_${part//,/_}.luau" # the same code again must still start a run
  printf 'local ok,e=pcall(require("@lune/luau").compile,require("@lune/fs").readFile("%s")) if not ok then print("SYNTAX",e) end\n' "$W/.github/probe/p_${part//,/_}.luau" > .tools/one.luau; .tools/lune run .tools/one.luau
done
cd "$W"; git add -Af .github; git commit -qm "Probe $NAME: ${1:-run}"; sha=$(git rev-parse HEAD); git push -q -f origin "HEAD:nyd/probe-$NAME" || exit 1
id=; for i in $(seq 1 25); do sleep 4; id=$(gh run list --repo $REPO --workflow probe.yml --branch "nyd/probe-$NAME" --limit 5 --json databaseId,headSha -q ".[]|select(.headSha==\"$sha\")|.databaseId" | head -1); [ -n "$id" ] && break; done
[ -z "$id" ] && { echo "no run started"; exit 1; }
for i in $(seq 1 110); do s=$(gh run view $id --repo $REPO --json status -q .status); [ "$s" = completed ] && break; sleep 7; done
gh run view $id --repo $REPO --log > "$R/.tools/raw.txt"
grep -E "^.*(== task|state|results|LOG)" "$R/.tools/raw.txt" | sed 's/^.*Z //' | grep -v "NYD\] asset\|NYD\] kit3" > "$R/.tools/out.txt"; cut -c1-300 "$R/.tools/out.txt" | grep -v "TRK\|DUMPZ"
