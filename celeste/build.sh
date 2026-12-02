#!/bin/bash
# Builds Celeste Classic (ccleste) for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container:
#   /src     ccleste source code (lemon32767/ccleste at the pinned commit)
#   /greeny  this repository
#   /in      optional: icon.jpg (the cover from the Greeny catalog)
#   /out     where the finished port goes
# Nothing from you is needed: the game graphics and music come with ccleste.
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/celeste/greeny.patch
[ -f /in/icon.jpg ] && cp /in/icon.jpg icon.jpg
make -f Makefile.switch
mkdir -p /out/celeste
cp celeste.nro /out/celeste/celeste.nro   # folder and name without spaces (HOME menu forwarders)
cp -r data /out/celeste/data              # read from next to the .nro
cp gamecontrollerdb.txt /out/celeste/
echo "GREENY_BUILD_OK"
