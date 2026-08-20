# Test matrix

Status values are pass, fail, blocked, and untested. A process that survives
is not proof that the title screen or usable UI rendered.

## Phase 1 matrix

| Target | CFW/driver | Resolution | Renderer | Wine | Box64 | Result | Evidence |
| --- | --- | ---: | --- | --- | --- | --- | --- |
| CachyOS x86_64 host | desktop | n/a | n/a | 11.15 | missing | blocked | docs/findings.md |
| QEMU ARM64 loader | host sysroot | n/a | n/a | 11.13 | 0.3.5 | pass: Wine handshake | docs/findings.md |
| Generic ARM64 secondary | pending | 640x480 | WineD3D | pending | pending | untested | |
| Generic ARM64 secondary | pending | native | DXVK | pending | pending | untested | |
| H700 primary | muOS | 640x480 | WineD3D | pending | pending | untested | |
| H700 primary | muOS | native | DXVK | pending | pending | untested | |
| H700 primary | Knulli | 640x480 | WineD3D | pending | pending | untested | |
| H700 primary | ROCKNIX | 640x480 | WineD3D | pending | pending | untested | |
| H700 primary | ArkOS variant | 640x480 | WineD3D | pending | pending | untested | |

## Per-run measurements

Record the following beside each run:

    device / SoC / RAM
    CFW / kernel / GPU driver
    Wine version / Box64 version
    resolution / renderer / relevant environment flags
    exit status / title-screen or menu evidence
    average FPS / visible stutter or 1% low
    peak RSS / free RAM / swap use
    input path / audio backend
    log paths and exact failure boundary

## Required gates

- Milestone A: splash, title, menu, or attract mode is visibly reached.
- Milestone B: gameplay, both sticks, graphics, audio, and a stable
  10-minute session on H700.
- GREEN: approximately 55-60 FPS with correct graphics and acceptable audio.
- YELLOW: approximately 35-55 FPS, minor rendering issues, or pressure that
  appears optimizable.
- RED: below 35 FPS in normal combat, persistent corruption, frequent
  crashes, or a practical memory requirement above the device budget.
