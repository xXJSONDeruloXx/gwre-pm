# Phase 1 architecture

## Objective

Prove the original testapp.exe can run on ARM64 before investing in a
replacement engine. The target runtime is:

    ARM64 Linux handheld
      -> PortMaster launcher
      -> Westonpack / Xwayland
      -> amd64 WoW64 Wine
      -> Box64
      -> x86 PE32 testapp.exe
      -> WineD3D -> OpenGL

DXVK is a later comparison path when the target firmware exposes usable
Vulkan. GL4ES-assisted rendering is also deferred until WineD3D produces a
specific desktop-OpenGL incompatibility.

## Repository/runtime split

The repository owns:

- the PortMaster launcher and metadata scaffold;
- static inspection and game-file validation tools;
- synthetic tests and format notes;
- experiment logs and the decision matrix.

The user or a runtime distribution owns:

- testapp.exe and the original data/DLL files;
- an ARM64 Box64 executable;
- an amd64 WoW64 Wine tree;
- PortMaster's Westonpack squashfs.

The launch script does not silently download or redistribute any of these
except for requesting the named PortMaster runtime through HarbourMaster.

## Launcher contract

The launcher:

1. loads PortMaster's control.txt and optional CFW module;
2. checks the seven files required for a direct testapp.exe launch, including
   the user-supplied 32-bit `Steam.dll` compatibility library;
3. checks the local Box64 executable, its x86_64 support libraries, and the
   WoW64 Wine paths;
4. finds `weston_pkg_0.2.squashfs` across the active PortMaster directory and
   the standard muOS card directories, obtains it through HarbourMaster when
   absent, and mounts it;
5. creates a `WINEARCH=wow64` prefix at the device's symlink-capable
   `/tmp/geometrywars-wineprefix` by default; `GW_WINEPREFIX` can override it;
6. starts testapp.exe from its data directory;
7. unmounts Weston and calls pm_finish.

The launcher opens the port log before sourcing the CFW module or initializing
controller handling, and records the selected PortMaster directory, card
directory, CFW, and mount capability before continuing.

The default launch uses a 640x480 Wine virtual desktop because this gives a
stable first compatibility experiment. GW_WINE_DESKTOP=0 allows a direct
window path for A/B testing. No Steam client or API shim is started.

## Rendering order

The first experiment records WineD3D's renderer, OpenGL version, missing
features, and frame behavior. If it fails, repeat with DXVK only on a device
where Vulkan is known to work. Resolution changes and Box64 flags come after
the baseline is observable.

## Precedent-derived choices

The launcher shape follows the current PortMaster conventions used by
Box64/Weston ports: control.txt, get_controls, CFW-neutral control paths,
HarbourMaster runtime checks, westonwrap.sh, and pm_finish. The WoW64
process layout follows the Head Over Heels experiment, but its root-owned
prefix, governor changes, zram changes, and forced input handling are not
copied into this baseline. Those changes require device evidence.
