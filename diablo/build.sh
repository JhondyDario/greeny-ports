#!/bin/bash
# Builds Diablo (DevilutionX) for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container, with network access (the build downloads its libraries):
#   /src     DevilutionX source (diasurgical/devilutionX, pinned commit 7215ce7)
#   /greeny  this repository
#   /in      optional: icon.jpg (the cover from the Greeny catalog)
#   /out     where the finished port goes
# The game data is not built in: copy DIABDAT.MPQ from your own copy (GOG or the original CD) next to the .nro.
# With spawn.mpq, the free shareware, it also starts, but only the first two floors.
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/diablo/greeny.patch
[ -f /in/icon.jpg ] && cp /in/icon.jpg Packaging/switch/icon.jpg
source /opt/devkitpro/switchvars.sh
command -v smpq >/dev/null || { apt-get update -qq && apt-get install -y -qq smpq >/dev/null; }
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE=/opt/devkitpro/cmake/Switch.cmake ${CMAKE_EXTRA:-}
cmake --build build -j"$(nproc)"
mkdir -p /out/diablo
cp build/devilutionx.nro /out/diablo/diablo.nro   # folder and name without spaces (HOME menu forwarders)
cp LICENSE.md /out/diablo/LICENSE.md
echo "GREENY_BUILD_OK"
