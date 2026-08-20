# Local Wine input

Place an amd64 WoW64 Wine tree below this directory, including:

    runtime/wine/bin/wine
    runtime/wine/bin/wineserver

Do not commit the runtime. The launcher also accepts
GW_WINE_DIR=/absolute/path/to/wine.

The first target bundle uses the amd64 WoW64 Wine 11.13 build from Kron4ek's
Wine-Builds releases.
