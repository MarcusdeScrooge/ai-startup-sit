"""Archives (reversible, not a deletion) exactly the assets named in assets/archive.json. Used once for our own superseded uploads."""
import json, os, urllib.request, urllib.error
for a in json.load(open("assets/archive.json"))["ids"]:
    r = urllib.request.Request(f"https://apis.roblox.com/assets/v1/assets/{int(a)}:archive", data=b"{}", method="POST", headers={"x-api-key": os.environ["ROBLOX_API_KEY"], "content-type": "application/json"})
    try:
        d = json.loads(urllib.request.urlopen(r, timeout=30).read() or b"{}"); print("ARCHIVED", a, d.get("state"), d.get("displayName"))
    except urllib.error.HTTPError as e: print("FAILED", a, e.code, e.read()[:200])
