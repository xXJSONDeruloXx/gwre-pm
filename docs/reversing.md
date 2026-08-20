# Reversing scope

Reverse engineering is intentionally deferred until the original runtime has
been measured. The executable must not be committed to this repository.

## Initial evidence to preserve

For each supplied executable, record:

- SHA-256 and file size;
- PE machine and optional-header type;
- entry point and image base;
- section table;
- imported DLL names;
- RTTI/type strings and relevant diagnostic strings;
- original PDB/source-path strings when present.

tools/inspect_pe.py records the non-proprietary PE metadata needed for the
first report. It does not decompile or modify the executable.

## Later Ghidra work

If Phase 1 reaches a reproducible blocker, create a local Ghidra project and
export only source-control-safe artifacts:

1. set the PE image base and identify the real application entry;
2. enumerate RTTI descriptors and vtables;
3. match DXUT, MSVC CRT, and STL routines before labeling game code;
4. map gameplay constructors/destructors and diagnostic-string references;
5. maintain address, proposed name, RTTI class, vtable, confidence, notes,
   and OpenGW equivalent in a symbol map.

Priority is spawn progression, scoring/multipliers, AI, movement, collisions,
gravity wells, projectiles, particles/grid interaction, music, and menu/state
behavior. The goal is selective fidelity work, not a recompilable clone of the
whole executable.
