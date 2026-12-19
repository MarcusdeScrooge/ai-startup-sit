"""Download uploaded Roblox models (ids from argv or assets/manifest.json) and list their parts with Lune."""
import json, os, subprocess, sys
from pathlib import Path
key = os.environ["ROBLOX_API_KEY"].strip()
ids = sys.argv[1:] or [v["assetId"] for v in json.loads(Path("assets/manifest.json").read_text()).values() if v.get("type") == "Model"]
for asset in ids:
    r = subprocess.run(["curl", "-sS", "--proto", "=https", "--header", "@-",
                        f"https://apis.roblox.com/asset-delivery-api/v1/assetId/{asset}"],
                       input=f"x-api-key: {key}\n", capture_output=True, text=True)
    try:
        info = json.loads(r.stdout)
    except ValueError:
        print("asset", asset, "delivery answer:", r.stdout[:300]); continue
    url = info.get("location")
    if not url:
        print("asset", asset, "no location:", r.stdout[:300]); continue
    out = Path(f"/tmp/asset_{asset}.rbxm")
    subprocess.run(["curl", "-sSL", "--proto", "=https", "--compressed", "-o", str(out), url], check=True)
    print("== asset", asset, out.stat().st_size, "bytes")
    subprocess.run([os.environ.get("LUNE", "lune"), "run", ".github/inspect_asset.luau", str(out)])
