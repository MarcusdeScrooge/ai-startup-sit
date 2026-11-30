"""Publish the place to Apex Impact's start place, then confirm the published revision."""
import json
import os
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from pathlib import Path

UNIVERSE = 3589564206
PLACE_FILE = Path("ApexImpact.rbxlx")
ASSETS = "https://apis.roblox.com/assets/v1"


def request(url, *, key=None, form=None):
    # The key goes to curl on stdin; command arguments and workflow logs contain no key.
    args = ["curl", "--silent", "--show-error", "--fail", "--proto", "=https",
            "--connect-timeout", "12", "--max-time", "90"]
    if form is None:
        args.extend(["--retry", "3", "--retry-max-time", "35"])
    else:
        args.extend(["--request", "PATCH", "--form", "request=" + json.dumps(form),
                     "--form", f"fileContent=@{PLACE_FILE};type=application/xml"])
    if key:
        args.extend(["--header", "@-"])
    args.append(url)
    result = subprocess.run(args, input=f"x-api-key: {key}\n" if key else "",
                            capture_output=True, text=True)
    if result.returncode:
        raise RuntimeError(f"Roblox request failed ({result.stderr.strip()})")
    return json.loads(result.stdout)


def start_place():
    supplied = os.environ.get("ROBLOX_START_PLACE_ID", "").strip()
    if supplied and not re.fullmatch(r"[1-9][0-9]*", supplied):
        raise ValueError("ROBLOX_START_PLACE_ID must be a numeric Start Place ID.")
    try:
        data = request(f"https://games.roblox.com/v1/games?universeIds={UNIVERSE}")
    except RuntimeError:
        data = {}
    matches = [g for g in data.get("data", []) if str(g.get("id")) == str(UNIVERSE)]
    if len(matches) == 1:
        root = str(matches[0].get("rootPlaceId", ""))
        if re.fullmatch(r"[1-9][0-9]*", root):
            if supplied and supplied != root:
                raise ValueError("Configured Place ID differs from the Roblox start place.")
            return root
    if not supplied:
        # For an experience containing exactly one place, that place is its start place.
        listing = request(f"https://develop.roblox.com/v1/universes/{UNIVERSE}/places?limit=100")
        places = listing.get("data", [])
        if not listing.get("nextPageCursor") and len(places) == 1:
            candidate = str(places[0].get("id", ""))
            if re.fullmatch(r"[1-9][0-9]*", candidate):
                supplied = candidate
    if not supplied:
        raise ValueError("Roblox did not return a public start place. In Creator Dashboard "
                         "copy Start Place ID and set the repository variable ROBLOX_START_PLACE_ID.")
    # An owner's explicit start-place selection for a private game. Verify the universe
    # independently before using the authenticated update endpoint.
    details = request(f"https://apis.roblox.com/universes/v1/places/{supplied}/universe")
    if str(details.get("universeId")) != str(UNIVERSE):
        raise ValueError("Configured place belongs to a different Roblox game.")
    return supplied


def publish(key):
    root = ET.parse(PLACE_FILE).getroot()
    if root.tag != "roblox" or root.find("Item[@class='Workspace']") is None:
        raise ValueError("ApexImpact.rbxlx is not a Roblox place.")
    place = start_place()
    print(f"Publishing {PLACE_FILE} to universe {UNIVERSE}, place {place}.", flush=True)
    op = request(f"{ASSETS}/assets/{place}", key=key,
                 form={"assetId": int(place), "assetType": "Place", "published": True})
    path = op.get("path", "")
    if not re.fullmatch(r"operations/[A-Za-z0-9_-]+", path):
        raise RuntimeError("Roblox did not return an operation ID. Check version history before retrying.")
    print(f"Roblox accepted {path}.", flush=True)
    deadline = time.monotonic() + 480
    while time.monotonic() < deadline:
        job = request(f"{ASSETS}/{path}", key=key)
        if job.get("error"):
            raise RuntimeError(f"Roblox operation failed: {job['error'].get('message', job['error'])}")
        if job.get("done"):
            asset = job.get("response", {})
            if (asset.get("path") != f"assets/{place}" or asset.get("isPublished") is not True
                    or not asset.get("revisionId")):
                raise RuntimeError("Roblox finished without confirming the published place version.")
            message = f"Published Roblox place {place}, version {asset['revisionId']}."
            print(message)
            if os.environ.get("GITHUB_STEP_SUMMARY"):
                with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as summary:
                    print(message, file=summary)
            return
        time.sleep(4)
    raise RuntimeError(f"Timed out waiting for {path}. Check Roblox version history before retrying.")


if __name__ == "__main__":
    key = os.environ.get("ROBLOX_API_KEY", "").strip()
    if not key or any(char in key for char in "\r\n"):
        sys.exit("Add ROBLOX_API_KEY under Settings > Secrets and variables > Actions > Secrets.")
    try:
        publish(key)
    except (OSError, ValueError, ET.ParseError, RuntimeError) as error:
        sys.exit(str(error))
