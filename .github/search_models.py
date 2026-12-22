"""Search Sketchfab for downloadable CC-BY cars and save thumbnails + a list (names, authors, licence, size)."""
import json, os, subprocess, sys, urllib.parse
Q = json.load(open("assets/search.json")); out = "found"; os.makedirs(out, exist_ok=True); seen = {}
def get(url, raw=False):
    r = subprocess.run(["curl", "-sSL", "--proto", "=https", url], capture_output=True); return r.stdout if raw else json.loads(r.stdout or b"{}")
for q in Q["queries"]:
    u = "https://api.sketchfab.com/v3/search?" + urllib.parse.urlencode({"type": "models", "q": q, "downloadable": "true", "license": "by", "count": 24, "sort_by": "-likeCount", "min_face_count": Q.get("min", 15000), "max_face_count": Q.get("max", 900000)})
    for m in get(u).get("results", []):
        if m["uid"] in seen: continue
        th = sorted(m["thumbnails"]["images"], key=lambda t: abs(t["width"] - 448))[0]["url"]
        seen[m["uid"]] = dict(q=q, name=m["name"], user=m["user"]["username"], faces=m.get("faceCount"), likes=m.get("likeCount"), lic=(m.get("license") or {}).get("label"), thumb=th, tags=[t["name"] for t in m.get("tags", [])][:12], desc=(m.get("description") or "")[:400], vcount=m.get("vertexCount"), date=(m.get("publishedAt") or "")[:10])
for uid, d in seen.items():
    open(f"{out}/{uid}.jpg", "wb").write(get(d["thumb"], True))
json.dump(seen, open(f"{out}/list.json", "w"), indent=1, ensure_ascii=False); print(len(seen))
