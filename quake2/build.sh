#!/bin/bash
# Builds Quake II (Yamagi Quake II) for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container, with network access (it downloads libsolder, the loader of the
# game libraries):
#   /src     Quake2-NX-Modern source (pinned commit b8e06c9)
#   /greeny  this repository
#   /in      optional: icon.jpg (the cover from the Greeny catalog)
#   /out     where the finished port goes
# The game data is not built in: copy the .pak files, the players folder and the video folder of your own copy to
# the baseq2 folder. The pak0.pak of the free demo also works, but it only has three maps.
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/quake2/greeny.patch
[ -f /in/icon.jpg ] && cp /in/icon.jpg icon.jpg
source /opt/devkitpro/switchvars.sh
rm -rf /tmp/libsolder
git clone -q https://github.com/fgsfdsfgs/libsolder /tmp/libsolder
git -C /tmp/libsolder checkout -q 36e5f31a820f7756c81d90e2d7761df7d7c02428
(cd /tmp/libsolder && make -j"$(nproc)" && make install)
cmake -S . -B build-nx -DCMAKE_TOOLCHAIN_FILE=/opt/devkitpro/cmake/Switch.cmake -DNSWITCH=ON -DCMAKE_BUILD_TYPE=Release
cmake --build build-nx -j"$(nproc)"
mkdir -p /out/quake2/baseq2
cp build-nx/release/nxquake2.nro /out/quake2/quake2.nro   # folder and name without spaces (HOME menu forwarders)
cp build-nx/release/ref_*.so /out/quake2/
cp build-nx/release/baseq2/game.so stuff/yq2.cfg /out/quake2/baseq2/
cp LICENSE /out/quake2/LICENSE.txt
echo "GREENY_BUILD_OK"
