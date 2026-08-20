#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"

: "${TARGET_SYSROOT:?TARGET_SYSROOT must point to a copied H700 target sysroot}"
: "${SDL2_LIBS:?SDL2_LIBS must identify the target SDL2 library}"

if [ ! -d "$TARGET_SYSROOT" ]; then
  printf 'TARGET_SYSROOT is not a directory: %s\n' "$TARGET_SYSROOT" >&2
  exit 1
fi

target="${TARGET:-opengw-arm64}"
target_build="${BUILD_DIR:-build-h700}"
cxx="${CXX:-aarch64-linux-gnu-g++}"
gl4es_c="${GL4ES_C:-aarch64-linux-gnu-gcc}"
strip_tool="${STRIP:-aarch64-linux-gnu-strip}"
sdl2_cflags="${SDL2_CFLAGS:--I/usr/include}"

command -v "$cxx" >/dev/null 2>&1 || {
  printf 'C++ cross-compiler not found: %s\n' "$cxx" >&2
  exit 1
}
command -v "$gl4es_c" >/dev/null 2>&1 || {
  printf 'GL4ES C compiler not found: %s\n' "$gl4es_c" >&2
  exit 1
}
command -v "$strip_tool" >/dev/null 2>&1 || {
  printf 'target strip tool not found: %s\n' "$strip_tool" >&2
  exit 1
}

make_args=(
  "TARGET=$target"
  "BUILD=$target_build"
  "GL4ES_BUILD=${GL4ES_BUILD:-$target_build/gl4es}"
  "GL4ES=1"
  "CXX=$cxx"
  "GL4ES_C=$gl4es_c"
  "SDL2_CFLAGS=$sdl2_cflags"
  "SDL2_LIBS=$SDL2_LIBS"
  "TARGET_SYSROOT=$TARGET_SYSROOT"
)

for name in TARGET_DYNAMIC_LINKER TARGET_CRT1 TARGET_CRTI TARGET_CRTN \
    TARGET_CRTBEGIN TARGET_CRTEND TARGET_RUNTIME_LIBS GL4ES_CFLAGS; do
  if [ -n "${!name:-}" ]; then
    make_args+=("$name=${!name}")
  fi
done

make -C "$repo_root/vendor/opengw" "${make_args[@]}"

if [ ! -x "$repo_root/vendor/opengw/$target" ]; then
  printf 'build did not produce an executable: %s\n' "$target" >&2
  exit 1
fi

"$strip_tool" "$repo_root/vendor/opengw/$target"
install -D -m 0755 \
  "$repo_root/vendor/opengw/$target" \
  "$repo_root/ports/geometrywars/geometrywars/opengw"

printf 'staged %s\n' "$repo_root/ports/geometrywars/geometrywars/opengw"
sha256sum "$repo_root/ports/geometrywars/geometrywars/opengw"
