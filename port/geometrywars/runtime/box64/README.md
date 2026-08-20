# Local Box64 input

Place an executable ARM64 Box64 binary at:

    port/geometrywars/runtime/box64/box64

The first target bundle uses the PortMaster-New Box64 v0.3.5 build and also
needs these x86_64 support libraries below `runtime/box64/x64/`:

    libgcc_s.so.1
    libstdc++.so.6

Do not commit it. The launcher also accepts GW_BOX64=/absolute/path/to/box64
and GW_BOX64_X64_DIR=/absolute/path/to/x64 for experiments.
