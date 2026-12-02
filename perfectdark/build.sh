#!/bin/bash
# Builds Perfect Dark (fgsfds/perfect_dark, NTSC final) for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container:
#   /src     fgsfds/perfect_dark at the pinned commit
#   /greeny  this repository
#   /in      optional: icon.jpg (the cover from the Greeny catalog)
#   /out     where the finished port goes
# No ROM is needed to build: YOUR OWN ROM (pd.ntsc-final.z64) goes in the data folder next to the .nro.
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/perfectdark/greeny.patch
[ -f /in/icon.jpg ] && cp /in/icon.jpg dist/nswitch/icon.jpg
source /opt/devkitpro/switchvars.sh 2>/dev/null || true
aarch64-none-elf-cmake -G"Unix Makefiles" -Bbuild . >/dev/null
make -C build -j"$(nproc)"
mkdir -p /out/perfectdark/data
cp build/pd.arm64.nro /out/perfectdark/perfectdark.nro   # folder and name without spaces (HOME menu forwarders)
echo "Put your own Perfect Dark ROM here, named pd.ntsc-final.z64" > /out/perfectdark/data/PUT_ROM_HERE.txt
echo "GREENY_BUILD_OK"
