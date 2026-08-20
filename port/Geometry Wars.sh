#!/bin/bash

# PortMaster preamble.
if [ -z "$XDG_DATA_HOME" ]; then
  XDG_DATA_HOME="$HOME/.local/share"
fi
if [ -d "/opt/system/Tools/PortMaster/" ]; then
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
GAMEDATA="$GAMEDIR/gamedata"
RUNTIMEDIR="$GAMEDIR/runtime"
WESTON_DIR="/tmp/geometrywars-weston"
WESTON_RUNTIME="weston_pkg_0.2.squashfs"
LOGFILE="$GAMEDIR/log.txt"

mkdir -p "$GAMEDIR"
> "$LOGFILE" && exec > >(tee "$LOGFILE") 2>&1
echo "controlfolder=$controlfolder"
echo "directory=/$directory"
echo "CFW_NAME=${CFW_NAME:-unknown}"
echo "PM_CAN_MOUNT=${PM_CAN_MOUNT:-unknown}"

[ -f "$controlfolder/mod_$CFW_NAME.txt" ] && source "$controlfolder/mod_$CFW_NAME.txt"
get_controls

BOX64="$RUNTIMEDIR/box64/box64"
BOX64_X64_DIR="$RUNTIMEDIR/box64/x64"
WINEDIR="$RUNTIMEDIR/wine"
WINE="$WINEDIR/bin/wine"
WINESERVER="$WINEDIR/bin/wineserver"
# Wine creates built-in DLL links inside a prefix. The SD card is exFAT, so
# keep the default prefix on the device's symlink-capable internal tmpfs.
WINEPREFIX="/tmp/geometrywars-wineprefix"
HOME="$GAMEDIR/conf/home"
WIDTH=640
HEIGHT=480

[ -n "$GW_BOX64" ] && BOX64="$GW_BOX64"
[ -n "$GW_BOX64_X64_DIR" ] && BOX64_X64_DIR="$GW_BOX64_X64_DIR"
[ -n "$GW_WINE_DIR" ] && WINEDIR="$GW_WINE_DIR"
[ -n "$DISPLAY_WIDTH" ] && WIDTH="$DISPLAY_WIDTH"
[ -n "$DISPLAY_HEIGHT" ] && HEIGHT="$DISPLAY_HEIGHT"
[ -n "$GW_WINEPREFIX" ] && WINEPREFIX="$GW_WINEPREFIX"
WINE="$WINEDIR/bin/wine"
WINESERVER="$WINEDIR/bin/wineserver"

fail() {
  pm_message "$1"
  sleep 5
  pm_finish
  exit 1
}

cd "$GAMEDIR" || fail "Could not enter $GAMEDIR"
mkdir -p "$GAMEDIR/conf" "$HOME" "$WINEPREFIX"

missing=""
for file in testapp.exe Steam.dll d3dx9_32.dll xinput1_3.dll GW2.baf GW2_Music.baf GW2_PC.dat; do
  if [ ! -f "$GAMEDATA/$file" ]; then
    missing="$missing $file"
  fi
done
[ -z "$missing" ] || fail "Missing game files:$missing. Copy your own Steam files into $GAMEDATA."

[ -f "$BOX64" ] || fail "Box64 is missing: $BOX64"
[ -f "$BOX64_X64_DIR/libgcc_s.so.1" ] || fail "Box64 support library is missing: $BOX64_X64_DIR/libgcc_s.so.1"
[ -f "$BOX64_X64_DIR/libstdc++.so.6" ] || fail "Box64 support library is missing: $BOX64_X64_DIR/libstdc++.so.6"
[ -f "$WINE" ] || fail "WoW64 Wine is missing: $WINE"
[ -f "$WINESERVER" ] || fail "Wine server is missing: $WINESERVER"

$ESUDO chmod a+x "$BOX64" "$WINE" "$WINESERVER" 2>/dev/null

WESTON_LIB_DIR="$controlfolder/libs"
for runtime_dir in \
  "$controlfolder/libs" \
  "$XDG_DATA_HOME/PortMaster/libs" \
  "/mnt/mmc/MUOS/PortMaster/libs" \
  "/mnt/sdcard/MUOS/PortMaster/libs" \
  "/roms/ports/PortMaster/libs" \
  "/roms/ports/portmaster/libs"; do
  if [ -f "$runtime_dir/$WESTON_RUNTIME" ]; then
    WESTON_LIB_DIR="$runtime_dir"
    break
  fi
done

if [ ! -f "$WESTON_LIB_DIR/$WESTON_RUNTIME" ]; then
  [ -f "$controlfolder/harbourmaster" ] || fail "PortMaster Weston runtime is missing. Update PortMaster first."
  echo "Weston runtime not found; asking HarbourMaster for $WESTON_RUNTIME"
  $ESUDO "$controlfolder/harbourmaster" --quiet --no-check runtime_check "$WESTON_RUNTIME"
  for runtime_dir in \
    "$controlfolder/libs" \
    "$XDG_DATA_HOME/PortMaster/libs" \
    "/mnt/mmc/MUOS/PortMaster/libs" \
    "/mnt/sdcard/MUOS/PortMaster/libs" \
    "/roms/ports/PortMaster/libs" \
    "/roms/ports/portmaster/libs"; do
    if [ -f "$runtime_dir/$WESTON_RUNTIME" ]; then
      WESTON_LIB_DIR="$runtime_dir"
      break
    fi
  done
fi
[ -f "$WESTON_LIB_DIR/$WESTON_RUNTIME" ] || fail "Could not obtain $WESTON_RUNTIME"
echo "weston=$WESTON_LIB_DIR/$WESTON_RUNTIME"

$ESUDO mkdir -p "$WESTON_DIR"
if [ "$PM_CAN_MOUNT" != "N" ]; then
  $ESUDO umount "$WESTON_DIR" 2>/dev/null
fi
$ESUDO mount "$WESTON_LIB_DIR/$WESTON_RUNTIME" "$WESTON_DIR" \
  || fail "Could not mount $WESTON_RUNTIME"
[ -f "$WESTON_DIR/westonwrap.sh" ] || fail "Mounted Westonpack has no westonwrap.sh"

echo "Geometry Wars Phase 1 launcher"
echo "game=$GAMEDATA/testapp.exe"
echo "box64=$BOX64"
echo "box64-x64=$BOX64_X64_DIR"
echo "wine=$WINE"
echo "prefix=$WINEPREFIX"
printf 'resolution=%sx%s\n' "$WIDTH" "$HEIGHT"

if [ "$GW_USE_GPTOKEYB" = "1" ] && [ -n "$GPTOKEYB2" ] && [ -f "$GAMEDIR/geometrywars.gptk" ]; then
  "$GPTOKEYB2" "testapp.exe" -c "$GAMEDIR/geometrywars.gptk" &
  pm_platform_helper "$GAMEDATA/testapp.exe"
else
  echo "Input: native Wine XInput; gptokeyb fallback disabled"
fi

if [ -z "$WINEDEBUG" ]; then
  WINEDEBUG=-all
fi
export HOME
export WINEPREFIX
export WINEARCH=wow64
export WINEDEBUG
export WINELOADER="$WINE"
export WINESERVER
export PATH="$WINEDIR/bin:/usr/bin:/bin"

run_wine() {
  $ESUDO env \
    HOME="$HOME" \
    WINEPREFIX="$WINEPREFIX" \
    WINEARCH=wow64 \
    WINEDEBUG="$WINEDEBUG" \
    WINELOADER="$WINE" \
    WINESERVER="$WINESERVER" \
    PATH="$WINEDIR/bin:/usr/bin:/bin" \
    BOX64_PATH="$WINEDIR/bin" \
    BOX64_LD_LIBRARY_PATH="$WINEDIR/lib/wine/x86_64-unix:$WINEDIR/lib:$WINEDIR/lib64:$BOX64_X64_DIR" \
    "$WESTON_DIR/westonwrap.sh" headless noop kiosk crusty_glx_gl4es \
    "$BOX64" "$WINE" "$@"
}

cd "$GAMEDATA" || fail "Could not enter $GAMEDATA"
if [ "$GW_WINE_DESKTOP" = "0" ]; then
  run_wine "testapp.exe"
else
  DESKTOP="/desktop=GeometryWars,"
  DESKTOP="$DESKTOP$WIDTH"
  DESKTOP="$DESKTOP"x"$HEIGHT"
  run_wine explorer "$DESKTOP" "testapp.exe"
fi
rc=$?

if [ "$PM_CAN_MOUNT" != "N" ]; then
  $ESUDO umount "$WESTON_DIR" 2>/dev/null
fi
pm_finish
exit "$rc"
