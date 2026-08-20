# Geometry Wars: Retro Evolved

Native OpenGW port for ARM64 PortMaster devices. Thanks to the OpenGW
developers for the game reimplementation and to PortMaster contributors for
the packaging conventions.

## Install

Copy `GW2.baf` and `GW2_Music.baf` from a legally obtained installation into
`geometrywars/gamedata/`. Commercial game data and Windows binaries are not
included.

## Controls

- Left stick or D-pad: move
- Nintendo face layout: X north, A east, B south, Y west for firing
- Start + Select: exit

## Build and testing

Build the host or H700 target from the repository root with the scripts in
`scripts/`. The port has been exercised on muOS/H700 at 640x480; other
PortMaster devices and operating systems still need independent validation.
