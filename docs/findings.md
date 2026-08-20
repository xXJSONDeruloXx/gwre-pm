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
