#!/bin/bash
# Builds sm64ex (Super Mario 64) for Switch with Greeny achievements.
# The Greeny changes live in their own fork (JhondyDario/greeny-sm64), so there is no patch here.
# Runs inside the devkitpro/devkita64 container:
#   /src     greeny-sm64 source code (at the pinned commit)
#   /greeny  this repository
#   /in      folder with rom.sfc (your own Super Mario 64 USA ROM, already converted to .z64)
#   /out     where the finished port goes
set -euo pipefail
cd /src
cp /in/rom.sfc baserom.us.z64
# the cover from the Greeny catalog as the homebrew menu icon, when the builder found it
[ -f /in/icon.jpg ] && cp /in/icon.jpg nx_icon.jpg
make TARGET_SWITCH=1 -j"$(nproc)"
rm -f baserom.us.z64
mkdir -p /out/sm64
cp build/us_nx/sm64.us.f3dex2e.nro /out/sm64/sm64.nro   # no spaces: some HOME menu forwarders cut the path at the first space
echo "GREENY_BUILD_OK"
