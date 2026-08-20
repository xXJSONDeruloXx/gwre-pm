#!/bin/bash

if [ -z "$XDG_DATA_HOME" ]; then
  XDG_DATA_HOME="$HOME/.local/share"
fi

if [ -n "${controlfolder:-}" ] && [ -f "$controlfolder/control.txt" ]; then
  :
elif [ -f "/mnt/mmc/MUOS/PortMaster/control.txt" ]; then
  controlfolder="/mnt/mmc/MUOS/PortMaster"
elif [ -f "/mnt/sdcard/ROMS/PORTS/PortMaster/control.txt" ]; then
  controlfolder="/mnt/sdcard/ROMS/PORTS/PortMaster"
elif [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source "$controlfolder/control.txt"
GAMEDIR="/$directory/ports/geometrywars"
LOGFILE="$GAMEDIR/log.txt"

mkdir -p "$GAMEDIR"
if [ -s "$LOGFILE" ]; then
  cp "$LOGFILE" "$LOGFILE.prev"
fi
: > "$LOGFILE"
exec > >(tee -a "$LOGFILE") 2>&1

echo "Geometry Wars native OpenGW launcher"
echo "controlfolder=$controlfolder"
echo "directory=/$directory"
echo "gamedir=$GAMEDIR"
echo "CFW_NAME=${CFW_NAME:-unknown}"
echo "DEVICE_NAME=${DEVICE_NAME:-unknown}"
echo "DEVICE_ARCH=${DEVICE_ARCH:-unknown}"
echo "DISPLAY=${DISPLAY_WIDTH:-unknown}x${DISPLAY_HEIGHT:-unknown}"

[ -f "$controlfolder/mod_$CFW_NAME.txt" ] && source "$controlfolder/mod_$CFW_NAME.txt"
get_controls

fail() {
  pm_message "$1"
  echo "ERROR: $1"
  sleep 2
  pm_finish
  exit 1
}

cd "$GAMEDIR" || fail "Could not enter $GAMEDIR"

# muOS exposes GL4ES as a system library outside the normal ldconfig paths.
# The CFW adapter also adds any port-local libraries and sets its GL4ES mode.
if [ -n "${CFW_NAME:-}" ] && [ -f "$controlfolder/libgl_${CFW_NAME}.txt" ]; then
  source "$controlfolder/libgl_${CFW_NAME}.txt"
fi
if [ -d "/usr/lib/gl4es" ]; then
  export LD_LIBRARY_PATH="/usr/lib/gl4es:${LD_LIBRARY_PATH:-}"
fi

if [ -n "${sdl_controllerconfig:-}" ]; then
  export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
fi

export GW_DATA_DIR="$GAMEDIR/gamedata"
export GW_FULLSCREEN="${GW_FULLSCREEN:-1}"

[ -f "$GAMEDIR/opengw" ] || fail "Native executable is missing: $GAMEDIR/opengw"
if [ ! -x "$GAMEDIR/opengw" ]; then
  $ESUDO chmod a+x "$GAMEDIR/opengw" 2>/dev/null || true
fi
[ -x "$GAMEDIR/opengw" ] || fail "Native executable is not executable: $GAMEDIR/opengw"
[ -f "$GW_DATA_DIR/GW2.baf" ] || fail "Missing $GW_DATA_DIR/GW2.baf"
[ -f "$GW_DATA_DIR/GW2_Music.baf" ] || fail "Missing $GW_DATA_DIR/GW2_Music.baf"
[ -f "$GAMEDIR/images/marquee.png" ] || fail "Missing $GAMEDIR/images/marquee.png"

echo "binary=$GAMEDIR/opengw"
echo "data=$GW_DATA_DIR"
echo "LD_LIBRARY_PATH=${LD_LIBRARY_PATH:-}"
echo "LIBGL_ES=${LIBGL_ES:-unset} LIBGL_GL=${LIBGL_GL:-unset} LIBGL_FB=${LIBGL_FB:-unset}"
echo "GW_METRICS=${GW_METRICS:-0}"

if [ -n "${pm_platform_helper:-}" ]; then
  pm_platform_helper "$GAMEDIR/opengw"
fi

"$GAMEDIR/opengw"
rc=$?
echo "opengw_exit=$rc"
pm_finish
exit "$rc"
