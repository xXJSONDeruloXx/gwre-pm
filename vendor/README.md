# Vendored build inputs

This directory contains the source snapshots required to build the native
PortMaster port without a git submodule:

- opengw/ is the pinned OpenGW source used by the SBC handheld PortMaster port.
- gl4es/ is the separately licensed GL4ES static-library source used by target
  builds.

Generated objects, libraries, executables, and scores are ignored. The exact
dependency revisions are also recorded in deps.lock. The OpenGW
snapshot's exact upstream base and license are recorded in opengw/UPSTREAM.txt.
Use scripts/export-opengw-fork.sh to create the companion fork-ready tree.
