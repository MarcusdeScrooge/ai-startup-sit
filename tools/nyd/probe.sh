#!/bin/bash
# One script of ours (tools/probes/*.luau or any path) in the engine of the live place, with its data stores. usage: NYD_NAME=igor bash tools/nyd/probe.sh file.luau
R=$(cd "$(dirname "$0")/../.." && pwd); F=$(realpath "$1"); cd "$R"; NAME=${NYD_NAME:?set NYD_NAME}; REPO=MarcusdeScrooge/ai-startup-sit; W="$R/.tools/probe"; [ -d "$W" ] || { echo "run tools/nyd/test.sh once first"; exit 1; }
rm -f "$W"/.github/probe/p_*.luau; cp "$F" "$W/.github/probe/p_one.luau"; echo "-- $(date +%s)" >> "$W/.github/probe/p_one.luau"
cd "$W"; git add -Af .github; git commit -qm "Probe $NAME: $(basename "$F")"; sha=$(git rev-parse HEAD); git push -q -f origin "HEAD:nyd/probe-$NAME" || exit 1
id=; for i in $(seq 1 25); do sleep 4; id=$(gh run list --repo $REPO --workflow probe.yml --branch "nyd/probe-$NAME" --limit 5 --json databaseId,headSha -q ".[]|select(.headSha==\"$sha\")|.databaseId" | head -1); [ -n "$id" ] && break; done; [ -z "$id" ] && { echo "no run started"; exit 1; }
for i in $(seq 1 60); do [ "$(gh run view $id --repo $REPO --json status -q .status)" = completed ] && break; sleep 5; done
gh run view $id --repo $REPO --log | grep -E "== task|state |results|LOG" | sed 's/^.*Z //' | cut -c1-600
