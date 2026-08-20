# Findings

This file records evidence, not assumptions. Each experiment should state the
hypothesis, command, result, conclusion, and next step.

## 2026-08-19: development-host inventory

Hypothesis: the current workstation may already provide enough of the
translation stack to perform a first launch.

Commands:

    uname -a
    getconf LONG_BIT
    command -v box64
    command -v wine
    command -v weston
    command -v qemu-aarch64
    wine --version
    qemu-aarch64 --version

Observed:

- Linux cachyos, kernel 7.1.8-1-cachyos, x86_64, 64-bit.
- Wine is present as wine-11.15.
- QEMU user-mode is present as qemu-aarch64 version 11.1.0.
- box64 is not installed.
- weston is not installed.
- No Geometry Wars files were found below /home/kurt during the inventory.

Conclusion: a real box64 wine testapp.exe run is blocked on this host by
missing Box64 and game files. QEMU alone does not supply the ARM64 Box64,
Wine, graphics driver, or handheld display environment needed for Milestone A.

Next step: obtain the six required game files and an ARM64 Box64 plus WoW64
Wine runtime, then run the launcher on a real ARM64 Linux target or a
reproducible ARM64 graphics environment.

## 2026-08-20: source installation and first Wine runtime

Hypothesis: the supplied Steam installation and a PortMaster-compatible
Box64/WoW64 stack can be assembled into a target bundle without adding
commercial files to the repository.

The source directory was:

    /home/kurt/.local/share/Steam/steamapps/common/Geometry Wars

`python3 tools/validate_game_files.py --strict` passed for all required files
and the optional shipping executable. The copied source manifest is:

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `GW2.baf` | 4,321,142 | `3e3342023f8ac1352c457110469d6479d3f1432e4fc28b328a186a6a7b6796ef` |
| `GW2_Music.baf` | 54,858,196 | `95549e8e7982a6cfa6de2a015bf49a5d096ee73eca0fe05f66bfcbb755713884` |
| `GW2_PC.dat` | 11,933 | `ce088d09ce3dbdbea90f416cc3a1e997c876ed59516bd9572a74f2bf13ba42e4` |
| `GeometryWars.exe` | 670,720 | `457340226810ea529310f17875d87201cc93635e5a375ea4b5fdb75361887129` |
| `d3dx9_32.dll` | 3,426,072 | `e96693794daa05a75a83c11df2e7b42f2de61567c6ad0b69e353b50f6c88119f` |
| `testapp.exe` | 2,650,112 | `70a03f75c388982e92ba88469ac38a28b0412d59e60bc5d80f6243e0d6035e61` |
| `xinput1_3.dll` | 81,768 | `8d540d484ea41e374fd0107d55d253f87ded4ce780d515d8fd59bbe8c98970a7` |

Runtime inputs selected for the first implementation:

- PortMaster-New Box64 v0.3.5 from the Dicey Dungeons ARM64 port, with
  maximum observed glibc requirement `GLIBC_2.29`; binary SHA-256
  `a82495c02942aef957d763a8dfd2242e6fccff5eb5a0dc81bbed6bfe4baa8ebf`.
- Box64 x86_64 support libraries `libgcc_s.so.1` and `libstdc++.so.6`, copied
  under `runtime/box64/x64/`, with SHA-256 values
  `f1af6240bfa354c56e118ec09a5cc851cf7dfd8d2ab8c8aedf9134539facf8b4` and
  `d014cbcdd9bd60378f453cb0c86aebff8890d7daef721bc9f572842cb4941de2`.
- Kron4ek `wine-11.13-amd64-wow64.tar.xz`, 98,928,388 bytes, SHA-256
  `889423273334f12bf2a4e2249f6ade72d7ceb466f72274925fda1e11b8326164`.
- PortMaster-New `weston_pkg_0.2.aarch64.squashfs`, 55,398,400 bytes, SHA-256
  `0bccaeebc11296bb1fe4278c9677cb82965c5a04bcd63745fa09d78228bc1a93`.
- muOS PortMaster package `2026.07.28-1212`, archive SHA-256
  `764f5d9a5c42f58b97819177af0af71d799a9947af85b352e227c23f6ee9298e`.

The locally built current Box64 binary was not deployed: its cross sysroot
advertised `GLIBC_2.44`, while the PortMaster binary above stays within the
older target-compatible glibc floor.

The ARM64 loader test used the on-card runtime, the system ARM64 sysroot, and
the card's Wine tree:

    qemu-aarch64 -L /usr/aarch64-linux-gnu \
      /usr/aarch64-linux-gnu/lib/ld-linux-aarch64.so.1 \
      --library-path /usr/aarch64-linux-gnu/lib:/usr/aarch64-linux-gnu/lib/aarch64-linux-gnu \
      /run/media/kurt/Lenovo\ 128G/ports/geometrywars/runtime/box64/box64 \
      /run/media/kurt/Lenovo\ 128G/ports/geometrywars/runtime/wine/bin/wine --version

For this host-only QEMU check, `BOX64_LD_LIBRARY_PATH` additionally included
the host's x86_64 library directories; those directories are not part of the
card install. The target launcher supplies the card's Wine and Box64 x86_64
support paths itself.

Observed result: Box64 v0.3.5 started, loaded Wine's `ntdll.so`, and returned
`wine-11.13`. This is a runtime handshake, not game/UI proof.

## 2026-08-20: mounted Lenovo 128G card installation

The mounted exFAT card was:

    /run/media/kurt/Lenovo 128G

The install was non-overwriting after confirming the Geometry Wars and
PortMaster targets were absent. The final layout is:

- `/ports/geometrywars/` — metadata, user game files, Box64, and Wine;
- `/ROMS/PORTS/Geometry Wars.sh` — PortMaster launcher;
- `/MUOS/PortMaster/` — muOS PortMaster package and
  `libs/weston_pkg_0.2.squashfs`.

The card copy passed strict game-file validation and all seven game-file
hashes matched the Steam source. The runtime entrypoints are regular files
with no residual symlinks, because exFAT rejected Wine's symlinks during the
first copy; the repair copied their targets as regular files.

A bounded `testapp.exe` smoke attempt with `WINEARCH=wow64` reached Wine's
`x86_64-unix/ntdll.so` and attempted to exec the x86_64 Wine preloader. Under
QEMU user mode, the nested exec of the ARM64 Box64 binary returned
`Exec format error`, and Wine reported `could not exec the wine loader`.
This is a QEMU recursive-exec boundary rather than title-screen evidence; the
next meaningful test is the installed launcher on the ARM64 handheld kernel.

## 2026-08-20: crash-log audit and Weston path fix

The only Geometry Wars log present on the mounted card was:

    /run/media/kurt/Lenovo 128G/ports/geometrywars/log.txt

It was five lines, timestamped 2025-11-01, and contained a HarbourMaster
`Unknown runtime weston_pkg_0.2.squashfs` message plus a missing host-side
`/opt/muos/extra/muxstart`. Its timestamp and contents predate this install,
so it is not a fresh handheld crash log; it was preserved as
`log.predeploy-stale.txt` during redeployment.

The launcher previously checked Weston only at `$controlfolder/libs`. If a
muOS device selected an internal PortMaster directory while the runtime was on
the card at `/mnt/mmc/MUOS/PortMaster/libs`, it could incorrectly invoke an
older HarbourMaster and fail with the observed unknown-runtime message. The
launcher now searches both the active PortMaster directory and standard muOS
card paths, logs the selected path, and only invokes HarbourMaster when none
of those locations contains the image. Log setup now precedes CFW-module and
controller initialization so those boundaries are captured on the next run.

## 2026-08-20: fresh handheld log and Wine prefix failure

The next card launch produced a fresh log. Weston mounted and reached the Wine
command, so the Weston-path repair is confirmed. Wine then exited with:

    wine: could not load kernel32.dll, status c0000135

The log showed `WINEPREFIX=/mnt/union/ports/geometrywars/conf/wineprefix`.
On the exFAT card, both `drive_c/windows/system32` and
`drive_c/windows/syswow64` existed but contained zero entries. Wine prefixes
use filesystem links for their built-in DLLs; exFAT cannot represent those
links, leaving Wine unable to resolve `kernel32.dll`.

The launcher now defaults `WINEPREFIX` to `/tmp/geometrywars-wineprefix`, a
symlink-capable device-local path. `GW_WINEPREFIX` remains available for an
explicit persistent path on a filesystem that supports symlinks. The existing
card prefix was left intact as diagnostic evidence rather than deleted.

## 2026-08-20: black screen and missing Steam compatibility DLL

The next handheld log confirmed the prefix repair: it recorded
`prefix=/tmp/geometrywars-wineprefix`, Weston completed startup, and Xwayland
created its window manager. The screen remained black and the log contained no
Wine/D3D diagnostics because the launcher uses `WINEDEBUG=-all` by default.

A clean host-Wine visual run isolated the hidden failure. Without a Steam DLL
beside `testapp.exe`, it displayed a modal `Steam Error` / `Failed to find
Steam` dialog. Copying the user's 32-bit Steam compatibility DLL from:

    /home/kurt/.local/share/Steam/legacycompat/Steam.dll

to the test directory removed that modal error. The source file is a PE32 DLL,
385,312 bytes, SHA-256
`b2000e57123e99bbbe26aaec40cfaf09a4df93959c5148f0db571ed2e3401102`.
The resulting host Xvfb image was still not handheld rendering proof, but it
established the missing runtime input before the next device launch.

The launcher and validator now require user-supplied `Steam.dll` beside the
game executable. It is not committed or redistributed by this repository.

## 2026-08-19: source/precedent review

The official PortMaster guidance and current Box64 examples were inspected
before writing the launcher. The useful baseline is intentionally small:

- use PortMaster's control.txt, get_controls, pm_finish, and runtime helper
  rather than hardcoded CFW paths;
- use weston_pkg_0.2.squashfs through HarbourMaster;
- keep game data user-supplied;
- use a WoW64 Wine tree and Box64 for a 32-bit Windows executable;
- leave device-specific governor, zram, preload, and input workarounds out of
  the first experiment.

Sources are listed in docs/architecture.md and README.md.

## Open questions

- Does testapp.exe start without Steam or a launcher?
- Does the supplied xinput1_3.dll need to remain beside the executable?
- Does WineD3D render on H700's actual GLES/OpenGL path?
- Is DXVK available and faster on each target CFW?
- What prefix size and RSS does a first launch require?
- Does the original input path expose both sticks through Wine XInput?
