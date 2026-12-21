set -e
cd /home/claude/ai-startup-sit; git stash -q 2>/dev/null || true; git checkout -q main
cd /home/claude && python3 tools/inject.py Region Midtown Geometry Traffic Peds Venues Client Server MidtownService Mix Cops Display Coachwork "$@"
cd /home/claude/audit && timeout 900 /home/claude/tools/lune run dump.luau 2>&1 | tail -6
