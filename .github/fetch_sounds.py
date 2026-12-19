"""Download CC0 recordings from BigSoundBank listed in assets/sounds.json into assets/audio-src/ (WAV when offered, else MP3)."""
import json, subprocess
from pathlib import Path
out = Path("assets/audio-src"); out.mkdir(parents=True, exist_ok=True)
for num, title in json.loads(Path("assets/sounds.json").read_text())["ids"].items():
    if any(out.glob(f"{num}.*")):
        continue
    for ext in ("wav", "mp3"):
        target = out / f"{num}.{ext}"
        r = subprocess.run(["curl", "-sSfL", "--proto", "=https", "--max-time", "120", "-o", str(target),
                            f"https://bigsoundbank.com/UPLOAD/{ext}/{num}.{ext}"])
        if r.returncode == 0 and target.stat().st_size > 2000:
            print("got", target, target.stat().st_size // 1024, "KB", title)
            break
        target.unlink(missing_ok=True)
    else:
        print("FAILED", num, title)
