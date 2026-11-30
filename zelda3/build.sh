#!/bin/bash
# Builds zelda3 (A Link to the Past) for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container:
#   /src     zelda3 source code (snesrev/zelda3 at the pinned commit)
#   /greeny  this repository
#   /in      folder with rom.sfc (your own Zelda: A Link to the Past USA ROM)
#   /out     where the finished port goes
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/zelda3/greeny.patch

# zelda3_assets.dat comes from YOUR ROM (graphics, levels, music). The ROM itself is not copied anywhere.
if [ "${GREENY_TEST_NO_ROM:-0}" != "1" ]; then
  if ! python3 -c "import PIL, yaml" 2>/dev/null; then
    apt-get update -qq >/dev/null && apt-get install -y -qq python3-pil python3-yaml >/dev/null
  fi
  cp /in/rom.sfc zelda3.sfc
  python3 assets/restool.py --extract-from-rom
  rm -f zelda3.sfc
fi

cd src/platform/switch
# the cover from the Greeny catalog as the homebrew menu icon, when the builder found it
[ -f /in/icon.jpg ] && cp /in/icon.jpg icon.jpg
make -j"$(nproc)"
mkdir -p /out/zelda3
cp zelda3.nro zelda3.ini /out/zelda3/
[ -f /src/zelda3_assets.dat ] && cp /src/zelda3_assets.dat /out/zelda3/
echo "GREENY_BUILD_OK"
