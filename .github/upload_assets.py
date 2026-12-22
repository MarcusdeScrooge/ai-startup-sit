"""Upload 3D models from assets/upload to Roblox through Open Cloud and report their asset IDs.

Runs only from GitHub Actions. The API key arrives in ROBLOX_API_KEY and is passed to curl on stdin,
so it never appears in command arguments or logs. Needs the key permissions asset:read and asset:write
for the creator, in addition to universe:publish used by publish.py."""
import json
import os
import subprocess
import sys
import time
from pathlib import Path

CREATOR = os.environ.get("ROBLOX_CREATOR", "Petsi_Miller")
ASSETS = "https://apis.roblox.com/assets/v1"
TYPES = {".glb": "model/gltf-binary", ".gltf": "model/gltf+json", ".fbx": "model/fbx", ".rbxm": "model/x-rbxm",
         ".png": "image/png", ".jpg": "image/jpeg", ".wav": "audio/wav", ".ogg": "audio/ogg", ".mp3": "audio/mpeg"}
KINDS = {".png": "Image", ".jpg": "Image", ".wav": "Audio", ".ogg": "Audio", ".mp3": "Audio"}
ROOT = Path("assets/upload")
MANIFEST = Path("assets/manifest.json")


def curl(url, *, key=None, method="GET", form=None, body=None):
    args = ["curl", "--silent", "--show-error", "--proto", "=https", "--connect-timeout", "15",
            "--max-time", "180", "--write-out", "\n%{http_code}", "--request", method]
    if key:
        args += ["--header", "@-"]
    if body is not None:
        args += ["--header", "Content-Type: application/json", "--data", json.dumps(body)]
    for name, value in (form or []):
        args += ["--form", f"{name}={value}"] if name == "fileContent" else ["--form-string", f"{name}={value}"]
    args.append(url)
    result = subprocess.run(args, input=f"x-api-key: {key}\n" if key else "", capture_output=True, text=True)
    text, _, status = result.stdout.rpartition("\n")
    if result.returncode or not status.startswith("2"):
        raise RuntimeError(f"{method} {url.split('?')[0]} -> HTTP {status or '?'}: {text[:400]} {result.stderr.strip()[:200]}")
    return json.loads(text) if text.strip() else {}


def introspect(key):
    """Print the key's name, owner and scopes (never the key itself) so permission problems are visible."""
    args = ["curl", "--silent", "--show-error", "--proto", "=https", "--max-time", "30", "--request", "POST",
            "--header", "Content-Type: application/json", "--data-binary", "@-",
            "https://apis.roblox.com/api-keys/v1/introspect"]
    result = subprocess.run(args, input=json.dumps({"apiKey": key}), capture_output=True, text=True)
    try:
        info = json.loads(result.stdout)
    except ValueError:
        print("Key introspection failed:", result.stdout[:200], result.stderr[:200])
        return
    print("Key name:", info.get("name"), "| owner user:", info.get("authorizedUserId"),
          "| enabled:", info.get("enabled"), "| expired:", info.get("expired"))
    for scope in info.get("scopes", []):
        print("  scope", scope.get("name"), scope.get("operations"), scope.get("targetParts"))


def creator_id():
    data = curl("https://users.roblox.com/v1/usernames/users", method="POST",
                body={"usernames": [CREATOR], "excludeBannedUsers": True})
    users = data.get("data", [])
    if len(users) != 1:
        raise RuntimeError(f"Roblox user {CREATOR} not found")
    return users[0]["id"]


def upload(path, key, user, kind=None):
    kind = kind or KINDS.get(path.suffix, "Model")
    request = {"assetType": kind, "displayName": path.stem[:50],
               "description": "NEW YORK DRIVE asset", "creationContext": {"creator": {"userId": str(user)}}}
    op = curl(f"{ASSETS}/assets", key=key, method="POST",
              form=[("request", json.dumps(request)), ("fileContent", f"@{path};type={TYPES[path.suffix]}")])
    name = op.get("path") or f"operations/{op.get('operationId')}"
    for _ in range(60):
        if op.get("done"):
            break
        time.sleep(3)
        op = curl(f"{ASSETS}/{name}", key=key)
    if not op.get("done"):
        raise RuntimeError(f"{path.name}: operation {name} did not finish")
    if "error" in op:
        raise RuntimeError(f"{path.name}: {op['error']}")
    return op["response"]


def main():
    key = os.environ.get("ROBLOX_API_KEY", "").strip()
    if not key:
        sys.exit("ROBLOX_API_KEY is not set")
    done = json.loads(MANIFEST.read_text()) if MANIFEST.exists() else {}
    files = sorted(p for p in ROOT.rglob("*") if p.suffix in TYPES and p.relative_to(ROOT).as_posix() not in done)
    if not files:
        print("Nothing new to upload; every file is already in assets/manifest.json")
        return
    introspect(key)
    user = creator_id()
    print(f"Creator {CREATOR} = user {user}")
    results, failed = [], 0
    for path in files:
        try:
            try:
                r = upload(path, key, user)
            except RuntimeError as err:
                if "Unknown Error" in str(err):  # a hiccup on Roblox's side: once more
                    time.sleep(20)
                    r = upload(path, key, user)
                elif KINDS.get(path.suffix) != "Image" or "HTTP 400" not in str(err):
                    raise
                else:
                    print("Image type refused, retrying as Decal:", str(err)[:160])
                    r = upload(path, key, user, "Decal")
            row = {"file": path.relative_to(ROOT).as_posix(), "type": r.get("assetType"), "assetId": r.get("assetId"), "revisionId": r.get("revisionId"),
                   "moderation": (r.get("moderationResult") or {}).get("moderationState")}
            print("UPLOADED", json.dumps(row))
        except RuntimeError as err:
            failed += 1
            row = {"file": path.relative_to(ROOT).as_posix(), "error": str(err)}
            print("FAILED", json.dumps(row))
        results.append(row)
    Path("uploaded.json").write_text(json.dumps(results, indent=2))
    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a") as f:
            f.write("| File | Asset ID | Moderation |\n|---|---|---|\n")
            for row in results:
                f.write(f"| {row['file']} | {row.get('assetId', row.get('error', ''))} | {row.get('moderation', '')} |\n")
    if failed:
        sys.exit(f"{failed} upload(s) failed")


if __name__ == "__main__":
    main()
