# Greeny ports

Switch ports of PC decompilations and remakes, with **[Greeny](https://github.com/JhondyDario/Greeny)
achievements**: pop-ups while you play, the Greeny app, your profile and the website.

Each folder is a small patch on top of the original project (pinned to a fixed commit) that adds
[`greeny.h`](https://github.com/JhondyDario/Greeny/tree/main/sdk) and one file that tells Greeny what
happens in the game. Nothing else changes. No game data is included in this repository.

| Port | Game | Original project | Needs | Achievements |
|---|---|---|---|---|
| [`sm64`](sm64) | Super Mario 64 | [sm64pc/sm64ex](https://github.com/sm64pc/sm64ex), Greeny fork: [greeny-sm64](https://github.com/JhondyDario/greeny-sm64) | Your own ROM (USA) | 46 |
| [`zelda3`](zelda3) | The Legend of Zelda: A Link to the Past | [snesrev/zelda3](https://github.com/snesrev/zelda3) | Your own ROM (USA) | 31 |
| [`sm`](sm) | Super Metroid | [snesrev/sm](https://github.com/snesrev/sm) | Your own ROM (Japan/USA) | 33 |
| [`cavestory`](cavestory) | Cave Story | [nxengine/nxengine-evo](https://github.com/nxengine/nxengine-evo) | Nothing (freeware) | 31 |
| [`mania`](mania) | Sonic Mania | [RSDKModding/Sonic-Mania-Decompilation](https://github.com/RSDKModding/Sonic-Mania-Decompilation) | `Data.rsdk` from your own copy | 32 |
| [`celeste`](celeste) | Celeste Classic | [lemon32767/ccleste](https://github.com/lemon32767/ccleste) | Nothing (included) | 32 |
| [`megamanx`](megamanx) | Mega Man X | [Thorhax/MegaManX-NX](https://github.com/Thorhax/MegaManX-NX), on [mstan/MegaManXSNESRecomp](https://github.com/mstan/MegaManXSNESRecomp) | Your own ROM (USA, Rev 1) | 31 |
| [`perfectdark`](perfectdark) | Perfect Dark | [fgsfds/perfect_dark](https://github.com/fgsfdsfgs/perfect_dark) | Your own ROM (NTSC final) | 31 |
| [`doom`](doom) | Doom | [WinterMute/chocolate-doom](https://github.com/WinterMute/chocolate-doom) (branch `switch-port`), on [Chocolate Doom](https://github.com/chocolate-doom/chocolate-doom) | `doom1.wad` (shareware, free) or your own `doom.wad` | 31 |

Super Mario 64's code lives in its fork, [greeny-sm64](https://github.com/JhondyDario/greeny-sm64); the builder here builds it too.

## Ready to play, no building

From the [latest release](https://github.com/JhondyDario/greeny-ports/releases/latest):

- **Cave Story**: download `cavestory-greeny.zip`, extract it to `sdmc:/switch/` and play. It's freeware, everything is inside.
- **Sonic Mania**: download `sonicmania-greeny.zip`, extract it to `sdmc:/switch/`, and copy the `Data.rsdk` file
  from **your own** copy of the game (PC, or your own Switch copy) into `sdmc:/switch/sonicmania/`. Built without the
  Plus content (Encore, Mighty, Ray), as the decompilation authors ask for public builds.
- **Celeste Classic**: download `celeste-greeny.zip`, extract it to `sdmc:/switch/` and play. Everything is inside.
- **Perfect Dark**: download `perfectdark-greeny.zip`, extract it to `sdmc:/switch/`, and put **your own** ROM
  (NTSC final) in `sdmc:/switch/perfectdark/data/` named `pd.ntsc-final.z64`. The ROM is read when you play.
- **Super Metroid**: download `sm-greeny.zip`, extract it to `sdmc:/switch/`, and put **your own** Super Metroid ROM
  in `sdmc:/switch/sm/` named `sm.smc`. The port reads the game from that file; nothing from the game is included.
- **Doom**: download `doom-greeny.zip`, extract it to `sdmc:/switch/`, and put `doom1.wad` (the free shareware
  version) or **your own** `doom.wad` in `sdmc:/switch/doom/`, next to `doom.nro`. No game data is included.

Zelda, Super Mario 64 and Mega Man X need the builder below: their game graphics (or, for Mega Man X, the game's
code) are made from your ROM on your PC.

## Folders and file names (important)

Every port goes in **its own folder** inside `sdmc:/switch/`, with its files next to the `.nro`, and the `.nro` name
has **no spaces or parentheses**:

```
sdmc:/switch/sm64/sm64.nro
sdmc:/switch/zelda3/zelda3.nro          + zelda3.ini, zelda3_assets.dat
sdmc:/switch/sm/sm.nro                  + sm.ini, sm.smc
sdmc:/switch/cavestory/cavestory.nro
sdmc:/switch/sonicmania/sonicmania.nro  + mods/, Data.rsdk
sdmc:/switch/celeste/celeste.nro        + data/
sdmc:/switch/megamanx/megamanx.nro      + mmx.sfc, assets/, mods/
sdmc:/switch/perfectdark/perfectdark.nro + data/pd.ntsc-final.z64
```

Some HOME menu forwarders (like Sphaira's) cut the path at the first space, so a name like `Cave Story (Greeny).nro`
never starts. The ports also look for their files in their own folder, which a forwarder doesn't set for them.
If you rename or move a port, delete its forwarder and create it again.

**Album stuck loading while a port is open?** That's Atmosphère, not Greeny: the Album button opens the homebrew
menu, which can't load while another homebrew is running on top of a game. Hold **R** while tapping the Album to see
your photos, or close the port first.

**For new ports:** keep this rule (a lowercase folder and `.nro` with the same name, no spaces), go to the `.nro`'s
folder at startup (`chdir` to the folder of `argv[0]`), ignore extra `.nro` arguments, and if the game data lives in
the `.nro`'s romfs, mount it by hand when `romfsInit()` fails (see `cavestory/greeny.patch`).

## Build it (Windows)

1. Install [Docker Desktop](https://www.docker.com/products/docker-desktop/) and open it once.
2. Download this repository and double-click **`builder/Build port.bat`**.
3. Pick the port. For Zelda and Metroid, pick **your own** ROM: it is checked (SHA-1) and never uploaded.
4. The first build downloads ~1 GB of tools and takes 10 to 20 minutes.
5. Copy the folder it makes to `sdmc:/switch/` and open the `.nro` holding **R** while starting a game.

You need Greeny 1.0.3 or newer on the console.

## Build it (Linux / macOS)

```bash
git clone https://github.com/snesrev/zelda3 && cd zelda3 && git checkout 45a149d8b4bb8098f53d1009f76e76e7d8b79bbf && cd ..
mkdir -p in out && cp /path/to/your/zelda3.sfc in/rom.sfc
docker run --rm -v "$PWD/zelda3:/src" -v "$PWD/greeny-ports:/greeny" -v "$PWD/in:/in" -v "$PWD/out:/out" \
  devkitpro/devkita64 bash /greeny/zelda3/build.sh
```

Same for `sm` (snesrev/sm at `578f90b3cc49557bb70060ad033bb90b8cf8ac50`), `cavestory`
(nxengine/nxengine-evo at `decfe2406e5b640153d0b77d34fc2d5c486ea433`) and `mania`
(RSDKModding/Sonic-Mania-Decompilation at `9dc699428420d752af9767bdb13f585ee0881bc0`; its `build.sh` fetches the
RSDKv5 engine at the commit the project pins, and needs no game files) and `celeste` (lemon32767/ccleste at
`261d96f15af430b8111abc7a5250229246654f52`) and `perfectdark` (fgsfdsfgs/perfect_dark
at `a4b58e6dd14d5842d588e9841efa8bceb8b86fc3`, no ROM needed to build) and `megamanx` (Thorhax/MegaManX-NX at
`442fae640cecd9ee5a5a7adaab46245248c0f5da`; its `build.sh` fetches the submodules at the pinned commits, installs
Rust for the project's analyzer, and translates the game to C from `in/rom.sfc`).

## Licenses

The patches follow the license of each original project (zelda3, sm and perfect_dark: MIT; NXEngine-evo: GPL-3.0;
Sonic Mania and RSDKv5 decompilations: their own non-commercial license, see each project; Mega Man X Recompiled
and MegaManX-NX: PolyForm Noncommercial 1.0.0). ccleste declares no
license; Celeste Classic is by Maddy Thorson and Noel Berry, and all credit for the game is theirs.
`greeny.h` and the `greeny_*` files are MIT. Cave Story is freeware by Studio Pixel; the English
translation is by Aeon Genesis.
