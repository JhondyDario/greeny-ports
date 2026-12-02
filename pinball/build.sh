#!/bin/bash
# Builds 3D Pinball: Space Cadet (SpaceCadetPinball, Switch fork by averne) with Greeny achievements.
# Runs inside the devkitpro/devkita64 container:
#   /src     averne/SpaceCadetPinball-NX at the pinned commit
#   /greeny  this repository
#   /in      optional: icon.jpg (the cover from the Greeny catalog)
#   /out     where the finished port goes
# No game files are needed to build: the game files (PINBALL.DAT and its sounds, or CADET.DAT) come from
# YOUR OWN copy of the game and go next to the .nro on the SD card.
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/pinball/greeny.patch
if [ -f /in/icon.jpg ]; then cp /in/icon.jpg icon.jpg; else cp SpaceCadetPinball/Icon_1.jpg icon.jpg 2>/dev/null || true; fi
cmake -B build -DCMAKE_TOOLCHAIN_FILE=/opt/devkitpro/cmake/Switch.cmake -DCMAKE_BUILD_TYPE=Release >/dev/null
make -C build -j"$(nproc)"
mkdir -p /out/pinball
cp build/SpaceCadetPinball.nro /out/pinball/pinball.nro   # folder and name without spaces (HOME menu forwarders)
echo "GREENY_BUILD_OK"
