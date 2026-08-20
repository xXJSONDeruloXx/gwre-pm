# Runtime inputs

This directory documents local runtime inputs. Runtime binaries are ignored
by Git and must not be committed.

Expected development layout:

    runtime/
      box64/box64
      wine/bin/wine
      wine/bin/wineserver

The target Wine tree must be an amd64 WoW64 build capable of launching 32-bit
Windows PE programs. PortMaster's Westonpack is normally fetched from the
PortMaster runtime store rather than copied into this repository.
