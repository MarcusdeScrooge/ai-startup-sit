"""Photo materials (CC0, ambientCG): "search" words -> previews and a list, "get" ids -> colour, normal, roughness and height maps at 1K."""
import json, os, subprocess, urllib.parse, zipfile, io
Q = json.load(open("assets/textures.json")); out = "tex"; os.makedirs(out, exist_ok=True)
def get(url):
    r = subprocess.run(["curl", "-sSL", "--fail", "--retry", "2", "--max-time", "120", "--proto", "=https", "-A", "Mozilla/5.0 nyd-assets", url], capture_output=True)
    if r.returncode: print("NO", url, r.stderr[-160:])
    return r.stdout
seen = {}
for q in Q.get("search", []):
    raw = get("https://ambientcg.com/api/v2/full_json?" + urllib.parse.urlencode({"type": "Material", "q": q, "limit": Q.get("limit", 24), "sort": "Popular", "include": "imageData,tagData"}))
    try: rows = json.loads(raw).get("foundAssets", [])
    except Exception as e: print("bad answer", q, raw[:200]); continue
    print(q, len(rows))
    for a in rows:
        i = a["assetId"]
        if i in seen: continue
        p = a.get("previewImage") or {}; u = p.get("256-PNG") or p.get("256-JPG-FFFFFF") or next(iter(p.values()), None)
        seen[i] = dict(q=q, tags=(a.get("tags") or [])[:10]); b = get(u) if u else b""
        if b: open(f"{out}/{i}.png", "wb").write(b)
json.dump(seen, open(f"{out}/list.json", "w"), indent=0)
for i in Q.get("get", []):
    b = get(f"https://ambientcg.com/get?file={i}_{Q.get('res', '1K-JPG')}.zip")
    try: z = zipfile.ZipFile(io.BytesIO(b))
    except Exception as e: print("no zip", i, len(b)); continue
    for n in z.namelist():
        for k in ("Color", "NormalGL", "Displacement"):
            if n.endswith(f"_{k}.jpg"): open(f"{out}/{i}_{k}.jpg", "wb").write(z.read(n))
    print("got", i)
for f in Q.get("files", []):
    b = get(f["url"])
    if b: open(f"{out}/{f['name']}", "wb").write(b); print("file", f["name"], len(b))
