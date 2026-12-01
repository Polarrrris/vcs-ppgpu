#!/bin/bash
# PGO RECORDING build (slow) of GTA: Vice City Stories (PSP) — recompiled game code as the CPU, PPSSPP's Core as
# the whole system layer (kernel, timing, audio, savedata) and PPSSPP's GPU.
# The disc image is read from vcs-pphle/game/ (ULUS10160.chd, .iso or .cso);
# saves go to vcs-pphle/memstick (PPSSPP format).
# Exit with the PortMaster hotkey (Select+Start).
#
# Settings files in vcs-pphle/ (one value each):
#   backend.txt        gl | vulkan   (vulkan needs EmulationStation to release DRM master)
#   res.txt            internal resolution (default 1 = PSP native)
#   malloc_arena_max.txt

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi
source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/vcs-pphle"
GAMEDATA=$(ls "$GAMEDIR"/game/*.chd "$GAMEDIR"/game/*.iso "$GAMEDIR"/game/*.cso 2>/dev/null | head -n1)
cd "$GAMEDIR" || exit 1
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

export SDL_GAMECONTROLLERCONFIG=$sdl_controllerconfig
export PSPRECOMP_CONFIG="$GAMEDIR/VCSNative.ini"
export SDL_NO_SIGNAL_HANDLERS=1
export SDL_INPUT_LINUX_KEEP_KBD=1
export PPGPU_BACKEND=$(cat "$GAMEDIR/backend.txt" 2>/dev/null || echo gl)
export PPGPU_RES=$(cat "$GAMEDIR/res.txt" 2>/dev/null || echo 1)
ARENA_MAX=$(cat "$GAMEDIR/malloc_arena_max.txt" 2>/dev/null || echo 2)
[ "$ARENA_MAX" != "0" ] && export GLIBC_TUNABLES="glibc.malloc.arena_max=$ARENA_MAX"
echo "backend=$PPGPU_BACKEND res=$PPGPU_RES"

STOPPED=""
for svc in syncthing@ark smbd nmbd; do
  if systemctl is-active --quiet "$svc"; then $ESUDO systemctl stop "$svc" && STOPPED="$STOPPED $svc"; fi
done

$GPTOKEYB "VCSNativeHLE.pgogen" -c "$GAMEDIR/vcs.gptk" &
pm_platform_helper "$GAMEDIR/VCSNativeHLE.pgogen" >/dev/null
mkdir -p "$GAMEDIR/pgo"
export LLVM_PROFILE_FILE="$GAMEDIR/pgo/vcs-%p.profraw"
./VCSNativeHLE.pgogen --game "$GAMEDATA" --memstick "$GAMEDIR/memstick" --assets "$GAMEDIR/assets"

for svc in $STOPPED; do $ESUDO systemctl start "$svc"; done
pm_finish
