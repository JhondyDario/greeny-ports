#!/bin/bash
# Builds Quake (Quakespasm) for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container:
#   /src     Quakespasm-NX-Modern source (Thorhax/Quakespasm-NX-Modern, pinned commit 0d0b390)
#   /greeny  this repository
#   /in      optional: icon.jpg (the cover from the Greeny catalog)
#   /out     where the finished port goes
# The game data is not built in: copy the Id1 folder of your own copy, or the folder with the free shareware
# PAK0.PAK, next to the .nro. The port finds the file and puts it in id1.
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/quake/greeny.patch
[ -f /in/icon.jpg ] && cp /in/icon.jpg quakespasm/icon.jpg
source /opt/devkitpro/switchvars.sh
cd quakespasm
make -f Makefile.nx -j"$(nproc)"
mkdir -p /out/quake/id1
cp quakespasmnx.nro /out/quake/quake.nro   # folder and name without spaces (HOME menu forwarders)
cp Quake/quakespasm.pak /out/quake/quakespasm.pak
cp LICENSE.txt /out/quake/LICENSE.txt
echo "GREENY_BUILD_OK"
