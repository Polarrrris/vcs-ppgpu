# vcs-ppgpu

GTA: Vice City Stories (PSP, ULUS-10160 v1.03) with the **game code from the
[PSPRecomp](https://github.com/jessicanataliagta/PSPRecomp) static recompilation** (VCS profile) and
**PPSSPP's Core and GPU** as everything else: disc boot, kernel, threads, timing, HLE modules,
audio, sceMpeg movies, savedata and rendering (GL or Vulkan). Only the CPU is replaced.
The bridge is [recomp-ppsspp-bridge](https://github.com/Polarrrris/recomp-ppsspp-bridge) (pphle mode),
the same one GTA LCS uses ([lcs-ppgpu](https://github.com/Polarrrris/lcs-ppgpu)).

No game data is in this repository. Bring your own disc image (`.iso`, `.cso` or `.chd`).

## Layout

| Path | What |
| --- | --- |
| `bridge/` | Submodule: recomp-ppsspp-bridge |
| `patches/psprecomp-vcs.patch` | Against PSPRecomp `f6e7d41`: the framework hooks (= `bridge/patches/psprecomp-hooks.patch`) and the VCS profile's `VCSNativeHLE` target (`host/main_pphle.cpp`, SDL input, CMake `VCS_PPSSPP_HLE`, `config/VCSNativeHLE.ini`) |
| `pcgame-hle/` | PC launcher `play-hle.sh` and its ini |
| `HANDOFF.md` | Handoff notes (Chinese) |

## Build (PC)

```sh
git clone --recurse-submodules https://github.com/Polarrrris/vcs-ppgpu.git && cd vcs-ppgpu
B=$PWD/bridge
cmake -S $B/ppsspp -B $B/ppsspp/build-x86-hle -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DHEADLESS=ON -DHEADLESS_CROSS=ON -DUSE_DISCORD=OFF -DUSE_MINIUPNPC=OFF \
  -DUSE_FFMPEG=ON -DUSE_SYSTEM_FFMPEG=ON -DUNITTEST=OFF
ninja -C $B/ppsspp/build-x86-hle Core

git clone https://github.com/jessicanataliagta/PSPRecomp.git && git -C PSPRecomp checkout f6e7d41
git -C PSPRecomp apply ../patches/psprecomp-vcs.patch
cmake -S PSPRecomp -B PSPRecomp/out/x86-hle -G Ninja -DCMAKE_BUILD_TYPE=Release -DPSPRECOMP_PROFILE=vcs \
  -DPSPRECOMP_BUILD_TESTS=OFF -DPSPRECOMP_BUILD_PROFILE_TESTS=OFF -DVCS_PPSSPP_HLE=ON \
  -DVCS_PPGPU_DIR=$B/ppgpu -DPPSSPP_BUILD=$B/ppsspp/build-x86-hle "-DCMAKE_CXX_FLAGS=-isystem $B/ppsspp/ext"
ninja -C PSPRecomp/out/x86-hle VCSNativeHLE      # ~13 min, 234 generated units
```

## Run (PC)

Put the disc at `iso/ULUS10160.iso`, then `BRIDGE=$PWD/bridge pcgame-hle/play-hle.sh`
(`BACKEND=vulkan`, `RES=1..n`). Controls and options are listed at the top of the script.

## License

GPL-2.0-or-later as a whole (PPSSPP). PSPRecomp is MIT.
