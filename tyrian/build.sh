#!/bin/bash
# Builds Tyrian (OpenTyrian) for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container:
#   /src     opentyrian-nx source (pinned commit b4198a9)
#   /greeny  this repository
#   /in      optional: icon.jpg (the cover from the Greeny catalog)
#   /out     where the finished port goes
# The Tyrian 2.1 data is freeware and comes with the source, so the result is ready to play.
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/tyrian/greeny.patch
[ -f /in/icon.jpg ] && cp /in/icon.jpg icon.jpg
source /opt/devkitpro/switchvars.sh
rm -rf build
make -j"$(nproc)"
mkdir -p /out/tyrian
cp opentyrian.nro /out/tyrian/tyrian.nro   # folder and name without spaces (HOME menu forwarders)
cp -r data /out/tyrian/data
# The DOS programs that come with the original data are not needed
find /out/tyrian/data \( -iname '*.exe' -o -iname '*.ovl' -o -iname '*.int' \) -delete
cp COPYING /out/tyrian/COPYING.txt
echo "GREENY_BUILD_OK"
