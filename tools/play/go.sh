#!/bin/bash
# build the autoplay, push it, wait for the run, print the log
cd /home/claude/play && python3 mkplay.py play.luau >/dev/null && /home/claude/tools/lune run /tmp/one.luau | grep -v "^true"
rm -f /home/claude/wt/.github/probe/*
for part in ${PARTS:-garage,start,cameras,lamps,roads traffic,start,crashes day,start,foot,timed}; do python3 mkplay.py /home/claude/wt/.github/probe/p_${part//,/_}.luau $part >/dev/null; done
 cd /home/claude/wt; git add -Af .github/probe; git commit -qm "Probe: autoplay ${1:-run}" ; git push -q origin nyd/assets; sleep 12
id=$(gh run list --repo MarcusdeScrooge/ai-startup-sit --workflow probe.yml --limit 1 --json databaseId -q '.[0].databaseId')
for i in $(seq 1 68); do s=$(gh run view $id --repo MarcusdeScrooge/ai-startup-sit --json status -q .status); [ "$s" = completed ] && break; sleep 8; done
gh run view $id --repo MarcusdeScrooge/ai-startup-sit --log | grep -E "^.*(== task|state|results|LOG)" | sed 's/^.*Z //' | grep -v "NYD\] asset" > /home/claude/play/out.txt; cut -c1-${2:-420} /home/claude/play/out.txt | head -400
