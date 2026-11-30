#!/bin/bash
# Builds sm (Super Metroid) for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container:
#   /src     sm source code (snesrev/sm at the pinned commit)
#   /greeny  this repository
#   /in      folder with rom.sfc (your own Super Metroid JU ROM)
#   /out     where the finished port goes
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/sm/greeny.patch
cd src/platform/switch
# the cover from the Greeny catalog as the homebrew menu icon, when the builder found it
[ -f /in/icon.jpg ] && cp /in/icon.jpg icon.jpg
make -j"$(nproc)"
mkdir -p /out/sm
cp sm.nro sm.ini /out/sm/
# the port reads the game from sm.smc next to it, on your SD card
[ -f /in/rom.sfc ] && cp /in/rom.sfc /out/sm/sm.smc
echo "GREENY_BUILD_OK"
