#!/bin/bash
# Downloads Lune (checks, building). Everything goes to .tools/, which git ignores.
set -e; R=$(cd "$(dirname "$0")/../.." && pwd); mkdir -p "$R/.tools"; cd "$R/.tools"
[ -x lune ] && exit 0
curl -fsSL --retry 3 https://github.com/lune-org/lune/releases/download/v0.11.2/lune-0.11.2-linux-x86_64.zip -o lune.zip
echo "319d7ffaca3a0c18ce3bea918f05a9c4d92baec66b9dde4b497d528bdead6b7e  lune.zip" | sha256sum --check
python3 -c "import zipfile;zipfile.ZipFile('lune.zip').extractall('.')"; chmod +x lune
