#!/bin/bash
# Builds Chocolate Doom for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container:
#   /src     Chocolate Doom source (WinterMute/chocolate-doom, branch switch-port, pinned commit be91737)
#   /greeny  this repository
#   /in      optional: icon.jpg (the cover from the Greeny catalog)
#   /out     where the finished port goes
# The game data is not built in: put doom1.wad (shareware, free to share) or your own doom.wad
# next to the .nro.
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/doom/greeny.patch
[ -f /in/icon.jpg ] && cp /in/icon.jpg data/doom.jpg
if ! command -v autoreconf >/dev/null; then
    apt-get update -qq || true
    apt-get install -y -qq autoconf automake pkg-config >/dev/null
fi
source /opt/devkitpro/switchvars.sh
./autogen.sh --host=aarch64-none-elf --with-platform=switch --prefix="$PORTLIBS_PREFIX" \
    CFLAGS="-O2 -std=gnu11" >/dev/null
# Only Doom: Heretic, Hexen and Strife are not part of this port.
make -j"$(nproc)" -C textscreen
make -j"$(nproc)" -C opl
make -j"$(nproc)" -C pcsound
make -j"$(nproc)" -C src/doom
make -C src chocolate-doom.nro
mkdir -p /out/doom
cp src/chocolate-doom.nro /out/doom/doom.nro   # folder and name without spaces (HOME menu forwarders)
echo "GREENY_BUILD_OK"
