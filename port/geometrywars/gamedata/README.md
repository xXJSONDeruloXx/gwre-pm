# User-supplied game data

Copy these files from the user's legally obtained Geometry Wars: Retro
Evolved Steam installation into this directory:

    d3dx9_32.dll
    GW2.baf
    GW2_Music.baf
    GW2_PC.dat
    Steam.dll
    testapp.exe
    xinput1_3.dll

`Steam.dll` is the 32-bit Steam compatibility DLL. On Linux Steam installs it
is commonly available below `~/.local/share/Steam/legacycompat/Steam.dll`.
Copy it as `Steam.dll`; do not download or commit it.
GeometryWars.exe is optional reference material. The Phase 1 launcher uses
testapp.exe and does not launch the packed shipping executable.
