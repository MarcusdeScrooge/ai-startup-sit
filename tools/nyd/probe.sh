#!/bin/bash
# Runs one small script of tools/probes in the engine (reads the live game's logs, changes nothing). usage: NYD_NAME=igor bash tools/nyd/probe.sh tools/probes/g_phones.luau
R=$(cd "$(dirname "$0")/../.." && pwd); cd "$R"; W="$R/.tools/probe"; REPO=${NYD_REPO:-MarcusdeScrooge/ai-startup-sit}; NAME=${NYD_NAME:?}
[ -d "$W" ] || { echo "run tools/nyd/test.sh once first"; exit 1; }
rm -f "$W"/.github/probe/p_*.luau; cp "$1" "$W/.github/probe/p_one.luau"; echo "-- $(date +%s)" >> "$W/.github/probe/p_one.luau"
cd "$W"; git add -Af .github; git commit -qm "Probe $NAME: $1"; sha=$(git rev-parse HEAD); git push -q -f origin "HEAD:nyd/probe-$NAME" || exit 1
for i in $(seq 1 25); do sleep 4; id=$(gh run list --repo $REPO --workflow probe.yml --branch "nyd/probe-$NAME" --limit 5 --json databaseId,headSha -q ".[]|select(.headSha==\"$sha\")|.databaseId" | head -1); [ -n "$id" ] && break; done
for i in $(seq 1 60); do [ "$(gh run view $id --repo $REPO --json status -q .status)" = completed ] && break; sleep 5; done
gh run view $id --repo $REPO --log | sed 's/^.*Z //' | grep -E "^ *LOG|state|results" > "$R/.tools/probe.txt"; wc -l "$R/.tools/probe.txt"
