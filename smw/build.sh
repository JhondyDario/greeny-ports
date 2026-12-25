#!/bin/bash
# Builds smw (Super Mario World) for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container:
#   /src     smw source code (snesrev/smw, pinned commit 3697aa8)
#   /greeny  this repository
#   /in      folder with rom.sfc (your own Super Mario World USA ROM); optional: icon.jpg
#   /out     where the finished port goes
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/smw/greeny.patch

# smw_assets.dat comes from YOUR ROM (graphics, levels, music). The ROM itself is not copied anywhere.
if [ "${GREENY_TEST_NO_ROM:-0}" != "1" ]; then
  if ! python3 -c "import PIL, yaml" 2>/dev/null; then
    apt-get update -qq >/dev/null && apt-get install -y -qq python3-pil python3-yaml >/dev/null
  fi
  cp /in/rom.sfc smw.sfc
  python3 assets/restool.py --no-include-rom
  rm -f smw.sfc
fi

source /opt/devkitpro/switchvars.sh
cd src/platform/switch
# the cover from the Greeny catalog as the homebrew menu icon, when the builder found it
[ -f /in/icon.jpg ] && cp /in/icon.jpg icon.jpg
make -j"$(nproc)"
mkdir -p /out/smw
cp smw.nro smw.ini /out/smw/
cp /src/LICENSE.txt /out/smw/
[ -f /src/smw_assets.dat ] && cp /src/smw_assets.dat /out/smw/
echo "GREENY_BUILD_OK"
