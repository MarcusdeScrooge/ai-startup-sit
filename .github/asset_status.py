# R63 verification: includes final Gothic capsule; this command only reads moderation metadata.
"""Print moderation state of the uploaded assets listed in assets/manifest.json."""
import json, os, subprocess
from pathlib import Path
key = os.environ["ROBLOX_API_KEY"].strip()
for name, row in json.loads(Path("assets/manifest.json").read_text()).items():
    r = subprocess.run(["curl", "-sS", "--proto", "=https", "--header", "@-",
                        f"https://apis.roblox.com/assets/v1/assets/{row['assetId']}?readMask=moderationResult,assetType,displayName"],
                       input=f"x-api-key: {key}\n", capture_output=True, text=True)
    try:
        info = json.loads(r.stdout)
        print("STATUS", name, row["assetId"], info.get("assetType"), (info.get("moderationResult") or {}).get("moderationState"), r.stdout[:160] if "error" in r.stdout.lower() else "")
    except ValueError:
        print("STATUS", name, row["assetId"], "?", r.stdout[:200])
