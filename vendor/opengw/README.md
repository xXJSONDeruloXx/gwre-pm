# OpenGW PortMaster integration snapshot

This is the buildable OpenGW source snapshot used by the PortMaster port for
SBC handhelds. It is derived from the upstream revision recorded in
UPSTREAM.txt and contains the current SDL2, ARM64, BAF-audio, controller,
exit-chord, metrics, and performance adaptations.

The companion fork-ready tree is generated with:

    ./scripts/export-opengw-fork.sh

The PortMaster launcher and package metadata live outside this directory under
ports/geometrywars/. GL4ES is a separate dependency under vendor/gl4es/.

## Build

The default target builds a host SDL2/OpenGL binary:

    make -C vendor/opengw

The target package build uses the repository-level wrapper:

    TARGET_SYSROOT=/path/to/target-sysroot \
    SDL2_LIBS=/path/to/target/libSDL2-2.0.so.0.2800.5 \
    ./scripts/build-h700.sh

The target sysroot must contain the device-compatible runtime libraries,
including glibc, libm, libdl, libpthread, libgcc_s, and libstdc++. Generated
objects and executables are ignored by the PortMaster repository.

## Device metrics

Set GW_METRICS=1 for an opt-in diagnostic run. The launcher log then records
one-second FPS/frame-time summaries with average, p95, and maximum frame time,
event, simulation, and render averages, catch-up tick counts and maximum tick
time, pause state, active enemy/missile/particle counts, score, and multiplier.
Metrics are disabled by default.
