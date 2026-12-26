#!/bin/bash
# Builds Quake II (Yamagi Quake II) for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container:
#   /src     Quake2-NX-Modern source (pinned commit b8e06c9)
#   /greeny  this repository
#   /in      optional: icon.jpg (the cover from the Greeny catalog)
#   /out     where the finished port goes
# The game data is not built in: copy the baseq2 folder of your own copy, or the Q2demo folder of the free demo
# (three maps), next to the .nro. The game and the renderers are inside the .nro: there are no .so files to copy.
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/quake2/greeny.patch
[ -f /in/icon.jpg ] && cp /in/icon.jpg icon.jpg
source /opt/devkitpro/switchvars.sh
cmake -S . -B build-nx -DCMAKE_TOOLCHAIN_FILE=/opt/devkitpro/cmake/Switch.cmake -DNSWITCH=ON -DCMAKE_BUILD_TYPE=Release
cmake --build build-nx -j"$(nproc)"
mkdir -p /out/quake2/baseq2
cp build-nx/release/nxquake2.nro /out/quake2/quake2.nro   # folder and name without spaces (HOME menu forwarders)
cp stuff/yq2.cfg /out/quake2/baseq2/
cp LICENSE /out/quake2/LICENSE.txt
echo "GREENY_BUILD_OK"
