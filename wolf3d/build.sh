#!/bin/bash
# Builds Wolfenstein 3D (Wolf4SDL) for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container:
#   /src     Wolf4SDL-NX-Modern source (Thorhax/Wolf4SDL-NX-Modern, pinned commit 5c92012)
#   /greeny  this repository
#   /in      optional: icon.jpg (the cover from the Greeny catalog)
#   /out     where the finished port goes
# Two programs, because Wolf4SDL is compiled for one version of the data:
#   wolf3d.nro       Episode 1 (the shareware, free to share, already inside)
#   wolf3d-full.nro  the full game: put your own *.wl6 files next to it
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/wolf3d/greeny.patch
[ -f /in/icon.jpg ] && cp /in/icon.jpg icon.jpg
source /opt/devkitpro/switchvars.sh
mkdir -p /out/wolf3d
make -j"$(nproc)"
cp Wolf4SDL.nro /out/wolf3d/wolf3d.nro   # folder and name without spaces (HOME menu forwarders)
make clean
make -j"$(nproc)" WOLF_FULL=1
cp Wolf4SDL.nro /out/wolf3d/wolf3d-full.nro
cp license-*.txt readme-wolf.txt /out/wolf3d/
echo "GREENY_BUILD_OK"
