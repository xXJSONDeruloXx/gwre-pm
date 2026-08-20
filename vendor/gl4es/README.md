# Vendored GL4ES

This directory contains the GL4ES source used to provide OpenGL 2.1
fixed-function compatibility for the SBC handheld PortMaster port. It is
vendored from upstream commit `81547d986798e876de8b434193920b606a72363f`
(GL4ES 1.1.7) under its upstream license in `LICENSE`.

The native OpenGW build compiles GL4ES as a static library with
`NO_INIT_CONSTRUCTOR`, `NO_LOADER`, `NOEGL`, and `NOX11`. OpenGW creates its
SDL2 graphics context first, registers `SDL_GL_GetProcAddress`, and then
initializes GL4ES.
