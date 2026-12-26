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
| [`wolf3d`](wolf3d) | Wolfenstein 3D | [Thorhax/Wolf4SDL-NX-Modern](https://github.com/Thorhax/Wolf4SDL-NX-Modern), on Wolf4SDL | Nothing (shareware Episode 1 included) or your own copy | 36 |
| [`quake`](quake) | Quake | [Thorhax/Quakespasm-NX-Modern](https://github.com/Thorhax/Quakespasm-NX-Modern), on QuakeSpasm | The free shareware version or your own copy | 37 |
| [`quake2`](quake2) | Quake II | [Thorhax/Quake2-NX-Modern](https://github.com/Thorhax/Quake2-NX-Modern), on [Yamagi Quake II](https://github.com/yquake2/yquake2) | The free demo or your own copy | 40 |
| [`tyrian`](tyrian) | Tyrian | [theflippedbit/opentyrian-nx](https://github.com/theflippedbit/opentyrian-nx), on [OpenTyrian](https://github.com/opentyrian/opentyrian) | Nothing (freeware) | 37 |
| [`diablo`](diablo) | Diablo | [diasurgical/DevilutionX](https://github.com/diasurgical/DevilutionX) | `DIABDAT.MPQ` from your own copy | 40 |
| [`smw`](smw) | Super Mario World | [snesrev/smw](https://github.com/snesrev/smw) | Your own ROM (USA) | 39 |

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
- **Wolfenstein 3D**: download `wolf3d-greeny.zip`, extract it to `sdmc:/switch/` and open `wolf3d.nro`: the shareware
  Episode 1 is inside. With **your own** full copy, put its `.wl6` files in `sdmc:/switch/wolf3d/` and open
  `wolf3d-full.nro` instead.
- **Tyrian**: download `tyrian-greeny.zip`, extract it to `sdmc:/switch/` and play. It's freeware, everything is inside.
- **Quake**: download `quake-greeny.zip` and extract it to `sdmc:/switch/`. Then add the game, one of these two:
  - **Free (Episode 1)**: download `Quake (Shareware).zip` from
    [this page](https://buildbot.libretro.com/assets/cores/Quake/), extract it and copy its `Quake` folder to `sdmc:/switch/`.
  - **Your own copy**: on Steam, copy the folder `steamapps/common/Quake/Id1` (not the one inside `rerelease`) to
    `sdmc:/switch/quake/`.
- **Quake II**: download `quake2-greeny.zip` and extract it to `sdmc:/switch/`. Then add the game, one of these two:
  - **Free (demo, 3 maps)**: download `Quake II (Demo).zip` from
    [this page](https://buildbot.libretro.com/assets/cores/Quake%20II/), extract it and copy its `Q2demo` folder to `sdmc:/switch/`.
  - **Your own copy**: on Steam, copy the folder `steamapps/common/Quake 2/baseq2` (not the one inside `rerelease`) to
    `sdmc:/switch/quake2/`.

  Both ports find the game files by themselves and put them in their place the first time you open them. If something is
  missing, they say what. The free versions don't have every level, so some achievements need the full game.
- **Diablo**: download `diablo-greeny.zip`, extract it to `sdmc:/switch/`, and put the `DIABDAT.MPQ` of **your own** copy
  in `sdmc:/switch/diablo/`. The shareware `spawn.mpq` also works, but it only has the first two floors.

Zelda, Super Mario 64, Super Mario World and Mega Man X need the builder below: their game graphics (or, for Mega Man X, the game's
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
sdmc:/switch/doom/doom.nro              + doom1.wad or doom.wad
sdmc:/switch/wolf3d/wolf3d.nro          + wolf3d-full.nro
sdmc:/switch/quake/quake.nro            + quakespasm.pak, id1/
sdmc:/switch/quake2/quake2.nro          + baseq2/
sdmc:/switch/tyrian/tyrian.nro          + data/
sdmc:/switch/diablo/diablo.nro          + DIABDAT.MPQ
sdmc:/switch/smw/smw.nro                + smw.ini, smw_assets.dat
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

Check the controls before you share it, with a clean SD folder and no old settings file: every button, both sticks,
the triggers and **+** to open the menu. Three things break them on Switch and not on PC:

- The controllers may be off by default, because the PC version starts with the keyboard (see `smw/greeny.patch`).
- SDL names the buttons by position: `SDL_CONTROLLER_BUTTON_A` is the button at the bottom, **B** on the console.
- SDL always lists eight controllers, connected or not, and doesn't report the first movement of each stick (see
  `quake2/greeny.patch`).

## Build it (Windows)

1. Install [Docker Desktop](https://www.docker.com/products/docker-desktop/) and open it once.
2. Download this repository and double-click **`builder/Build port.bat`**.
3. Pick the port. If it needs a ROM, pick **your own**: it is checked (SHA-1) and never uploaded.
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
Rust for the project's analyzer, and translates the game to C from `in/rom.sfc`) and `smw` (snesrev/smw at
`3697aa82d4ca2428f735bab57605112bc7f1a6e6`, with your ROM as `in/rom.sfc`).

These need no game files to build: `wolf3d` (Thorhax/Wolf4SDL-NX-Modern at `5c92012552be5c3939dea530386f407be9c1642e`),
`quake` (Thorhax/Quakespasm-NX-Modern at `0d0b39022c8b7689760018d5e24035081f62023f`), `quake2`
(Thorhax/Quake2-NX-Modern at `b8e06c9a46798aba621bfa347c73bff6685bf9dc`), `tyrian` (theflippedbit/opentyrian-nx at
`b4198a9516ba534451a4f42b654a6a773d8e1d8c`) and `diablo` (diasurgical/DevilutionX at
`7215ce74272650e14a5250b7ab42360d8629c010`; it downloads its libraries while building).

## Licenses

The patches follow the license of each original project (zelda3, sm and perfect_dark: MIT; NXEngine-evo: GPL-3.0;
Sonic Mania and RSDKv5 decompilations: their own non-commercial license, see each project; Mega Man X Recompiled
and MegaManX-NX: PolyForm Noncommercial 1.0.0; smw: MIT; QuakeSpasm, Yamagi Quake II and OpenTyrian: GPL-2.0; Wolf4SDL: the
id Software license or the GPL, see its `license-*.txt`; DevilutionX: Sustainable Use License, non-commercial). ccleste declares no
license; Celeste Classic is by Maddy Thorson and Noel Berry, and all credit for the game is theirs.
`greeny.h` and the `greeny_*` files are MIT. Cave Story is freeware by Studio Pixel; the English
translation is by Aeon Genesis. Tyrian's data is freeware, released by its authors. The first episode of
Wolfenstein 3D is id Software's shareware.
