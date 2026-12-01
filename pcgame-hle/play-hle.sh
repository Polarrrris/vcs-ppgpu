#!/usr/bin/env bash
# GTA VCS (PSP) on PC: recompiled game code (PSPRecomp) as the CPU, PPSSPP's
# Core as the system layer and PPSSPP's GPU (recomp-ppsspp-bridge, pphle).
#   ./play-hle.sh                 OpenGL, 2x internal resolution
#   BACKEND=vulkan ./play-hle.sh
#   RES=1 ./play-hle.sh           PSP native resolution
# Controls (VCSNative-hle.ini [Controls]): WASD move / throttle+brake, mouse camera (click
#   into the window to capture, F1 releases), left click fire, right click aim, middle look
#   behind, Space sprint/handbrake, Shift jump/brake, F/Enter vehicle, Q/E or wheel weapon,
#   arrows D-pad, Esc = START (pause), Tab = SELECT, F11 fullscreen. Pad: Xbox-style layout,
#   right stick camera, triggers throttle/brake. Close the window to quit.
# Saves: this folder's memstick/PSP/SAVEDATA (PPSSPP format).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
vcs="$here/.."
bin="$vcs/PSPRecomp/out/x86-hle/bin/VCSNativeHLE"
bridge="${BRIDGE:-$HOME/r36s/recomp-ppsspp-bridge}"   # a recomp-ppsspp-bridge tree with ppsspp/build-x86-hle built
export PPGPU_BACKEND="${BACKEND:-gl}"
export PPGPU_RES="${RES:-2}"
export PSPRECOMP_CONFIG="${INI:-$here/VCSNative-hle.ini}"
cd "$here"
exec "$bin" --game "$vcs/iso/ULUS10160.iso" --memstick "$here/memstick" --assets "$bridge/ppsspp/build-x86-hle/assets" "$@"
