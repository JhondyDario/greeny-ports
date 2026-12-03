#!/bin/bash
# Builds Mega Man X (Thorhax/MegaManX-NX, on mstan's Mega Man X Recompiled) for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container:
#   /src     MegaManX-NX source code (at the pinned commit, without its submodules)
#   /greeny  this repository
#   /in      rom.sfc: YOUR OWN Mega Man X (USA) (Rev 1) ROM; optional icon.jpg (the cover from the Greeny catalog)
#   /out     where the finished port goes
# The game's code is translated to C from your ROM on your PC, and the game reads the ROM when you play,
# so the ROM is copied next to the .nro as mmx.sfc. Nothing from the game is in this repository.
set -euo pipefail

# the submodules, at the commits MegaManX-NX pins
RECOMP_UI_COMMIT=3f1d6f122a58823614abce14f5b86f4d165a629c
SNESRECOMP_COMMIT=67e346c5f18ea3670c4da9de23d6ad1692d49164
RECOMP_NET_COMMIT=8c76fb643339144a3a84d5ba8f5defe6250dcd26
RBENGINE_COMMIT=2a03e73693acee0fb78076ea058642c931bef12e
DIZ_COMMIT=b60813ef4785a2f87b1f601e4f8a2be0ee38d9a4

# GitHub's source zips do not include submodules
fetch() { # <repo> <commit> <dest>
  if [ -n "$(ls -A "$3" 2>/dev/null)" ]; then return; fi
  mkdir -p "$3"
  curl -fsSL --retry 3 "https://github.com/$1/archive/$2.tar.gz" | tar -xz --strip-components=1 -C "$3"
}
cd /src
fetch RetroPortingToolKit/recomp-ui "$RECOMP_UI_COMMIT" recomp-ui
fetch RetroPortingToolKit/snesrecomp "$SNESRECOMP_COMMIT" snesrecomp
fetch RetroPortingToolKit/recomp-net "$RECOMP_NET_COMMIT" snesrecomp/lib/recomp-net
fetch RetroPortingToolKit/rbengine "$RBENGINE_COMMIT" snesrecomp/lib/retcomm-rbengine
fetch bogaa/dizProjects "$DIZ_COMMIT" third_party/dizProjects

git apply --whitespace=nowarn /greeny/megamanx/greeny.patch
for sub in snesrecomp recomp-ui; do   # the port's own Switch patches for its submodules
  (cd "$sub" && git apply --whitespace=nowarn "../switch/patches/$sub-switch.patch")
done

# tools the C translation needs: Rust (the project's analyzer) and Pillow (Saber Zero's sprites)
if ! command -v cargo >/dev/null; then
  curl -fsSL --retry 3 https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain none >/dev/null
fi
export PATH="$HOME/.cargo/bin:$PATH"
python3 -c 'import PIL' 2>/dev/null || { apt-get update -qq && apt-get install -y -qq python3-pil >/dev/null; }

# translate the game to C from your ROM
[ -f /in/rom.sfc ] || { echo "Missing /in/rom.sfc (your Mega Man X (USA) (Rev 1) ROM)"; exit 1; }
cp /in/rom.sfc mmx.sfc
bash tools/regen.sh usa --no-tests

# Saber Zero's art and sound, converted from the project's own files (as switch/build.sh does)
SABER=build-switch/saber-cache
mkdir -p "$SABER"
for kind in saber ride; do
  out="$SABER/saber-v1.bin"; [ $kind = ride ] && out="$SABER/ride-zero-v1.bin"
  python3 -I tools/saber/convert_saber_zero.py --manifest "tools/saber/${kind}_zero_manifest.json" \
    --source-dir assets/saber-zero/sprites --out "$out"
done
cc -O2 -Isrc/saber -Itools/saber tools/saber/mmx_saber_sfx_convert.c tools/saber/mmx_saber_sfx_codec.c \
  tools/saber/third_party/stb_vorbis.c -lm -o "$SABER/mmx_saber_sfx_convert"
"$SABER/mmx_saber_sfx_convert" --source-dir assets/saber-zero/sfx --out "$SABER/saber-sfx-v2.bin"

# the cover from the Greeny catalog as the homebrew menu icon, when the builder found it
[ -f /in/icon.jpg ] && cp /in/icon.jpg switch/icon.jpg

export DEVKITPRO=/opt/devkitpro
/opt/devkitpro/portlibs/switch/bin/aarch64-none-elf-cmake -S . -B build-switch -G Ninja \
  -DCMAKE_BUILD_TYPE=Release -DSNESRECOMP_SDL_BACKEND=SDL2 -DBUILD_TESTING=OFF \
  -DMMX_SABER_PREBUILT_CACHE="$PWD/$SABER" >/dev/null
cmake --build build-switch --target MegaManXSNESRecomp_nro

# the SD card layout (as switch/package.sh does), in its own lowercase folder
OUT=/out/megamanx
rm -rf "$OUT" && mkdir -p "$OUT"
cp build-switch/MegaManX.nro "$OUT/megamanx.nro"
cp -r build-switch/assets build-switch/mods "$OUT/"
cp logging.ini "$OUT/"
ws="$OUT/mods/preloaded/packages/megaman-x.enhancement.widescreen/1.0.0/manifest.toml"
[ -f "$ws" ] && sed -i -e 's/^default_enabled = false$/default_enabled = true/' -e 's/^default = "adaptive"$/default = "16:9"/' "$ws"
cp mmx.sfc "$OUT/mmx.sfc" && rm -f mmx.sfc
echo "GREENY_BUILD_OK"
