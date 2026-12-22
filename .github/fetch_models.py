"""Download the Sketchfab models listed in assets/sources.json as glTF binaries into assets/source/.

Runs in GitHub Actions with SKETCHFAB_TOKEN (the account's API token, passed to curl on stdin).
Textures are reduced to 1024 px with gltf-transform so files stay small enough for git and Roblox."""
import json
import os
import subprocess
import time
import sys
import zipfile
from pathlib import Path

OUT = Path(os.environ.get("OUT_DIR", "assets/source"))


def run(args, **kw):
    print("+", " ".join(a if "Authorization" not in a else "<auth>" for a in args), flush=True)
    return subprocess.run(args, check=True, **kw)


def download_info(uid, token):
    result = subprocess.run(
        ["curl", "--silent", "--show-error", "--fail-with-body", "--proto", "=https", "--header", "@-",
         f"https://api.sketchfab.com/v3/models/{uid}/download"],
        input=f"Authorization: Token {token}\n", capture_output=True, text=True)
    if result.returncode:
        raise RuntimeError(f"Sketchfab refused {uid}: {result.stdout[:300]} {result.stderr[:200]}")
    return json.loads(result.stdout)


def main():
    token = os.environ.get("SKETCHFAB_TOKEN", "").strip()
    if not token:
        sys.exit("SKETCHFAB_TOKEN secret is not set")
    OUT.mkdir(parents=True, exist_ok=True)
    failed = 0
    for entry in json.loads(Path(os.environ.get("SOURCES", "assets/sources.json")).read_text()):
        target = OUT / f"{entry['name']}.glb"
        if target.exists():
            print("have", target)
            continue
        try:
            for attempt in range(6):  # Sketchfab limits how many downloads may be asked for in a short time
                try:
                    info = download_info(entry["uid"], token)
                    break
                except RuntimeError:
                    if attempt == 5:
                        raise
                    time.sleep(40)
            tmp = Path("/tmp") / entry["name"]
            tmp.mkdir(exist_ok=True)
            if "glb" in info:
                raw = tmp / "raw.glb"
                run(["curl", "-sSfL", "--proto", "=https", "-o", str(raw), info["glb"]["url"]])
            else:
                archive = tmp / "model.zip"
                run(["curl", "-sSfL", "--proto", "=https", "-o", str(archive), info["gltf"]["url"]])
                zipfile.ZipFile(archive).extractall(tmp / "gltf")
                raw = next((tmp / "gltf").rglob("*.gltf"))
            print(entry["name"], "downloaded", raw.stat().st_size // 1024, "KB")
            run(["npx", "--yes", "@gltf-transform/cli@4", "resize", str(raw), str(tmp / "small.glb"),
                 "--width", "1024", "--height", "1024"])
            run(["npx", "--yes", "@gltf-transform/cli@4", "prune", str(tmp / "small.glb"), str(target)])
            print(entry["name"], "saved", target.stat().st_size // 1024, "KB")
        except (RuntimeError, subprocess.CalledProcessError, StopIteration, KeyError) as err:
            failed += 1
            print("FAILED", entry["name"], str(err)[:300])
    if failed:
        print(f"{failed} model(s) failed")


if __name__ == "__main__":
    main()
