# Geometry Wars: Retro Evolved for PortMaster

This repository is the Phase 1 feasibility scaffold for running the original
Windows/Steam release of Geometry Wars: Retro Evolved on ARM64 handhelds.
The first target is Allwinner H700-class hardware.

The project deliberately starts with the original testapp.exe:

    PortMaster -> Westonpack -> Wine amd64 WoW64 -> Box64 -> testapp.exe

No commercial game files, Microsoft DLLs, Wine builds, Box64 binaries, or
Weston images are included. The repository contains only new code,
documentation, and a PortMaster-shaped launcher.

## Current status

The scaffold, static tooling, and first Wine-based ARM64 runtime bundle are
ready. The Box64-to-Wine handshake has been exercised under QEMU; a real
handheld UI launch is still pending. The installed SD-card layout and exact
runtime/game-file hashes are recorded in docs/findings.md.

This is not yet a distributable PortMaster release. The metadata is an
experimental scaffold and needs a real ARM64 run, controller validation,
audio/rendering measurements, artwork, and license review before submission.

## Quick start

1. Copy the following files from a legally obtained Steam installation into
   port/geometrywars/gamedata/:

       d3dx9_32.dll
       GW2.baf
       GW2_Music.baf
       GW2_PC.dat
       Steam.dll
       testapp.exe
       xinput1_3.dll

`Steam.dll` is the 32-bit Steam compatibility DLL. On a Linux Steam
installation it is commonly available at `~/.local/share/Steam/legacycompat/Steam.dll`.
Copy it as `Steam.dll`; do not download or commit it.
GeometryWars.exe may also be copied for reference, but the launcher does
not use it.

2. Validate the installation:

       python3 tools/validate_game_files.py \
         --root port/geometrywars/gamedata --strict

3. Inspect the executable and provisional BAF metadata:

       python3 tools/inspect_pe.py port/geometrywars/gamedata/testapp.exe
       python3 tools/inspect_baf.py port/geometrywars/gamedata/GW2.baf

4. For an ARM64 smoke test, provide these local-only runtime files:

       port/geometrywars/runtime/box64/box64
       port/geometrywars/runtime/box64/x64/libgcc_s.so.1
       port/geometrywars/runtime/box64/x64/libstdc++.so.6
       port/geometrywars/runtime/wine/bin/wine
       port/geometrywars/runtime/wine/bin/wineserver

   The Wine tree must be an amd64 WoW64 build that can run 32-bit Windows
   programs; the launcher creates a `WINEARCH=wow64` prefix. The PortMaster
   launcher obtains weston_pkg_0.2.squashfs
   through HarbourMaster when the target device supports runtime downloads.

5. Copy port/Geometry Wars.sh and the port/geometrywars/ directory into the
   device's roms/ports/ directory. The launch script uses WineD3D first and
   keeps a direct-launch path for testing without Steam.

## Launcher overrides

The launcher has small environment overrides for controlled experiments:

    GW_BOX64=/path/to/box64
    GW_BOX64_X64_DIR=/path/to/box64/x64
    GW_WINE_DIR=/path/to/wine
    GW_WINEPREFIX=/path/to/prefix
    GW_WINE_DESKTOP=0
    GW_USE_GPTOKEYB=1

The default Wine prefix is `/tmp/geometrywars-wineprefix`, because common
PortMaster SD cards are exFAT and Wine needs symlinks inside the prefix. HOME
and port-owned state remain below `port/geometrywars/conf/`; set
`GW_WINEPREFIX` only to a symlink-capable persistent path. Native XInput is the
default; the optional gptokeyb path is only enabled explicitly after a mapping
has been validated. The launcher records its selected PortMaster/Weston paths
and startup boundary in `port/geometrywars/log.txt`.

## Decision rule

Do not begin a native replacement merely because the translated build is
architecturally inelegant. First establish whether the original executable
boots, renders, accepts twin-stick input, plays audio, and survives a
10-minute H700 session. Only a measured RED result should advance the project
to OpenGW and selective reversing.

## References

- PortMaster-New: https://github.com/PortsMaster/PortMaster-New
- PortMaster contribution guidance:
  https://github.com/PortsMaster/PortMaster-New/blob/main/AGENTS.md
- Head Over Heels Box64/Wine/Weston experiment:
  https://github.com/fernandoalves25/headoverheels-r36s
- OpenGW reference implementation: https://github.com/capehill/opengw

## Legal

Geometry Wars: Retro Evolved and its data files are commercial software.
Users must provide their own legally obtained files. Do not add those files,
Microsoft redistributables, DRM bypasses, or Steam emulation to this
repository.
