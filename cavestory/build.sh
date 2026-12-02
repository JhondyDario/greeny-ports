#!/bin/bash
# Builds NXEngine-evo (Cave Story) for Switch with Greeny achievements.
# Cave Story is freeware: its data is downloaded from the usual sources (the original freeware
# game with the Aeon Genesis translation, and NXEngine's translations) and packed inside the .nro.
# Runs inside the devkitpro/devkita64 container:
#   /src     nxengine-evo source code (at the pinned commit)
#   /greeny  this repository
#   /in      optional: cavestoryen.zip and all.zip already downloaded
#   /out     where the finished port goes
set -euo pipefail
cd /src
git apply --whitespace=nowarn /greeny/cavestory/greeny.patch

# nxextract pulls the game data out of Doukutsu.exe (built for this PC, not for the Switch)
g++ -O1 -I/greeny/cavestory/shim -Ideps -Ideps/spdlog/include -o /tmp/nxextract \
    src/extract/*.cpp src/stagedata.cpp src/common/misc.cpp

rm -rf release && mkdir release && cd release
get() { if [ -f "/in/$1" ]; then cp "/in/$1" .; else curl -fsSL --retry 3 -o "$1" "$2"; fi; }
get all.zip https://github.com/nxengine/translations/releases/download/v1.14/all.zip
get cavestoryen.zip https://sarcasticat.com/cavestoryen.zip
unzip -q all.zip && unzip -q cavestoryen.zip && rm all.zip cavestoryen.zip
(cd CaveStory && /tmp/nxextract && cp -r data/* ../data/)
rm -rf CaveStory
cp -r ../data/* data/
cd ..

rm -rf build && mkdir build && cd build
cmake -DPLATFORM=switch -DCMAKE_BUILD_TYPE=Release .. >/dev/null
make -j"$(nproc)"
mkdir -p /out/cavestory
cp nx.nro /out/cavestory/cavestory.nro   # no spaces: some HOME menu forwarders cut the path at the first space
echo "GREENY_BUILD_OK"
