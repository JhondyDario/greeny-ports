#!/bin/bash
# Builds Sonic Mania (Sonic-Mania-Decompilation + RSDKv5U) for Switch with Greeny achievements.
# Runs inside the devkitpro/devkita64 container:
#   /src     Sonic-Mania-Decompilation source code (at the pinned commit, without its submodules)
#   /greeny  this repository
#   /in      optional: icon.jpg (the cover from the Greeny catalog)
#   /out     where the finished port goes
# No game files are needed to build: the game data (Data.rsdk) comes from YOUR OWN copy of Sonic Mania
# and is copied next to the .nro on the SD card.
# Built without the Plus content (Encore, Mighty, Ray), as the decompilation authors ask for public builds.
set -euo pipefail

RSDK_COMMIT=bd5939658fa9987bd2d4384799cacd57aa432eec
TINYXML2_COMMIT=e45d9d16d430a3f5d3eee9fe40d5e194e1e5e63a
STB_COMMIT=af1a5bc352164740c1cc1354942b1c6b72eacb8a

# GitHub's source zips do not include submodules: fetch them at the same commits the project pins
fetch() { # <repo> <commit> <dest>
  if [ -n "$(ls -A "$3" 2>/dev/null)" ]; then return; fi
  mkdir -p "$3"
  curl -fsSL --retry 3 "https://github.com/$1/archive/$2.tar.gz" | tar -xz --strip-components=1 -C "$3"
}
cd /src
fetch RSDKModding/RSDKv5-Decompilation "$RSDK_COMMIT" dependencies/RSDKv5
fetch leethomason/tinyxml2 "$TINYXML2_COMMIT" dependencies/RSDKv5/dependencies/all/tinyxml2
fetch nothings/stb "$STB_COMMIT" dependencies/RSDKv5/dependencies/all/stb_vorbis

git apply --whitespace=nowarn /greeny/mania/greeny.patch
(cd dependencies/RSDKv5 && git apply --whitespace=nowarn /greeny/mania/rsdk.patch)

# the cover from the Greeny catalog as the homebrew menu icon, when the builder found it
[ -f /in/icon.jpg ] && cp /in/icon.jpg dependencies/RSDKv5/RSDKv5U/switch-icon.jpg

cmake -B build -DCMAKE_TOOLCHAIN_FILE=/opt/devkitpro/cmake/Switch.cmake -DCMAKE_BUILD_TYPE=Release -DRETRO_DISABLE_PLUS=ON >/dev/null
make -C build -j"$(nproc)"

# the GL shaders go in as a mod, so videos and screen filters work (see the RSDKv5 FAQ)
mkdir -p /out/sonicmania/mods/GLShaders/Data/Shaders
cp build/dependencies/RSDKv5/RSDKv5U.nro /out/sonicmania/sonicmania.nro
cp -r dependencies/RSDKv5/RSDKv5/Shaders/OGL /out/sonicmania/mods/GLShaders/Data/Shaders/   # the Switch build uses OpenGL
printf 'Name=GLShaders\nDescription=GL3 shaders\nAuthor=Ducky\nVersion=1.0.0\nTargetVersion=-1\n' > /out/sonicmania/mods/GLShaders/mod.ini
printf '[Mods]\nGLShaders=y\n' > /out/sonicmania/mods/modconfig.ini
echo "GREENY_BUILD_OK"
