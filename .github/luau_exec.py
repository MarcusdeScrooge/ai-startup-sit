"""Run a Luau script in a headless server of the live place through Open Cloud and print its logs and results."""
import json, os, sys, time, subprocess
key = os.environ["ROBLOX_API_KEY"].strip()
UNI, PLACE = "3589564206", "9662723754"
def call(method, url, body=None):
    args = ["curl", "-sS", "--proto", "=https", "-X", method, "--header", "@-", "-H", "Content-Type: application/json", url]
    if body is not None:
        import tempfile
        f = tempfile.NamedTemporaryFile("w", suffix=".json", delete=False); f.write(json.dumps(body)); f.close()
        args += ["--data-binary", "@" + f.name]
    r = subprocess.run(args, input=f"x-api-key: {key}\n", capture_output=True, text=True)
    try: return json.loads(r.stdout)
    except ValueError: return {"raw": r.stdout[:500], "err": r.stderr[:300]}
import io, contextlib
from concurrent.futures import ThreadPoolExecutor
def one(path):
    out=[]
    def print(*a): out.append(" ".join(str(x) for x in a))
    src = open(path).read()
    t = call("POST", f"https://apis.roblox.com/cloud/v2/universes/{UNI}/places/{PLACE}/luau-execution-session-tasks", {"script": src, "timeout": "280s"})
    print("== task", path, json.dumps(t)[:400])
    p = t.get("path")
    for k in range(40):   # several test runs at once: wait for a free slot instead of failing
        if p or k >= 25 or "INVALID_ARGUMENT" in json.dumps(t): break
        time.sleep(12 + k % 5)
        t = call("POST", f"https://apis.roblox.com/cloud/v2/universes/{UNI}/places/{PLACE}/luau-execution-session-tasks", {"script": src, "timeout": "280s"})
        p = t.get("path")
        if p: print("== task (after waiting)", path)
    if not p: print("== task not started", json.dumps(t)[:300]); return out
    for _ in range(150):
        time.sleep(4)
        s = call("GET", f"https://apis.roblox.com/cloud/v2/{p}")
        if s.get("state") in ("COMPLETE", "FAILED", "CANCELLED"): break
    print("state", s.get("state"), json.dumps(s.get("error"))[:600])
    for r in ((s.get("output") or {}).get("results") or []):
        if isinstance(r, str) and r.startswith("BAKE"): os.makedirs("out", exist_ok=True); open("out/" + r.split(":", 1)[0], "w").write(r); s["output"] = None # R174
    print("results", json.dumps(s.get("output"))[:3000])
    for r in ((s.get("output") or {}).get("results") or []):
        if isinstance(r, str) and len(r) > 3000:
            import base64, zlib
            z = base64.b64encode(zlib.compress(r.encode(), 9)).decode()
            for i in range(0, len(z), 6000):
                print("DUMPZ", z[i:i + 6000])
    lg = call("GET", f"https://apis.roblox.com/cloud/v2/{p}/logs?maxPageSize=2000")
    for page in lg.get("luauExecutionSessionTaskLogs", []):
        for m in page.get("messages", []): print("LOG", m)
    return out
with ThreadPoolExecutor(4) as ex:
    for lines in ex.map(one, sys.argv[1:]):
        for l in lines: print(l, flush=True)
