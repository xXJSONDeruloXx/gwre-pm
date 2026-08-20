# Geometry Wars: Retro Evolved for PortMaster

This repository contains a native OpenGW-based PortMaster port for SBC
handhelds. It includes the launcher, package metadata, vendored build inputs,
source, and release helpers. Commercial game data is not included.

The runtime is:

    PortMaster -> SDL2 -> GL4ES/OpenGL -> OpenGW gameplay/rendering

## User data

Copy these files from a legally obtained Steam installation into
`ports/geometrywars/geometrywars/gamedata/`:

    GW2.baf
    GW2_Music.baf

The native build reads the original audio banks directly. It does not require
the Windows executable, Steam.dll, Wine, Box64, or Windows DLLs.

## Build and package

Build the host version with:

    make -C vendor/opengw

For a target build, provide a target sysroot and SDL2 library, then run:

    TARGET_SYSROOT=/path/to/target-sysroot \
    SDL2_LIBS=/path/to/target/libSDL2-2.0.so.0.2800.5 \
    ./scripts/build-h700.sh

Create the PortMaster-shaped distributable archive with:

    ./scripts/package-port.sh

The output is `dist/geometrywars.zip`. Its contents mirror the archive emitted
by PortMaster-New: the launcher is at the archive root and the port files and
metadata are under `geometrywars/`. It does not contain commercial game data.

## Runtime overrides

The launcher supports these optional environment variables:

    GW_FULLSCREEN=0
    GW_GLOW=1
    GW_PARTICLES=2000
    GW_METRICS=1

Metrics are disabled by default and write diagnostic summaries to the
device-local port log when enabled.

## Legal and provenance

Geometry Wars: Retro Evolved and its data files are commercial software. Users
must provide their own legally obtained files. Do not add those files,
Microsoft redistributables, DRM bypasses, or Steam emulation to this
repository.

OpenGW is GPLv3; the exact source revision is recorded in
`vendor/opengw/UPSTREAM.txt`. GL4ES retains its MIT license in
`vendor/gl4es/LICENSE`.

PortMaster: https://github.com/PortsMaster/PortMaster-New
OpenGW: https://github.com/capehill/opengw
