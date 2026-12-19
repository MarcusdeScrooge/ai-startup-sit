"""Download CC0 recordings from BigSoundBank listed in assets/sounds.json into assets/audio-src/ (MP3, else OGG)."""
import json, subprocess
from pathlib import Path
out = Path("assets/audio-src"); out.mkdir(parents=True, exist_ok=True)
for num, title in json.loads(Path("assets/sounds.json").read_text())["ids"].items():
    if any(out.glob(f"{num}.*")):
        continue
    for ext, url in (("mp3", f"https://bigsoundbank.com/UPLOAD/mp3/{num}.mp3?v=d"), ("ogg", f"https://bigsoundbank.com/UPLOAD/ogg/{num}.ogg")):
        target = out / f"{num}.{ext}"
        r = subprocess.run(["curl", "-sSfL", "--proto", "=https", "--max-time", "120", "-o", str(target), url])
        head = target.read_bytes()[:4] if target.exists() else b""
        if r.returncode == 0 and target.stat().st_size > 2000 and not head.startswith(b"<"):
            print("got", target, target.stat().st_size // 1024, "KB", title)
            break
        target.unlink(missing_ok=True)
    else:
        print("FAILED", num, title)
