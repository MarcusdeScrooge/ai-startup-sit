#!/bin/bash
# geometry of the homes, car parks and dealerships out of the engine -> play/dump.txt
cd /home/claude/play; rm -f /home/claude/wt/.github/probe/*
python3 mkplay.py /home/claude/wt/.github/probe/p_dump.luau dump >/dev/null
cd /home/claude/wt; git add -Af .github; git commit -qm "Probe: geometry dump"; git push -q origin nyd/assets; sleep 12
id=$(gh run list --repo MarcusdeScrooge/ai-startup-sit --workflow probe.yml --limit 1 --json databaseId -q '.[0].databaseId')
for i in $(seq 1 68); do s=$(gh run view $id --repo MarcusdeScrooge/ai-startup-sit --json status -q .status); [ "$s" = completed ] && break; sleep 6; done
gh run view $id --repo MarcusdeScrooge/ai-startup-sit --log > /tmp/dump.log
grep -E "PLAY|ERR|distinct" /tmp/dump.log | sed 's/^.*Z //' | cut -c1-300
python3 - <<'P'
import re,base64,zlib
z=''.join(re.findall(r'DUMPZ (\S+)',open('/tmp/dump.log').read()))
t=zlib.decompress(base64.b64decode(z)).decode() if z else ''
open('/home/claude/play/dump.txt','w').write(t); print(len(t),'chars',t.count('\n'),'lines')
P
