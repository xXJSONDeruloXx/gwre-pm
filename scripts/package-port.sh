#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"
port_root="$repo_root/ports/geometrywars"
binary="$port_root/geometrywars/opengw"
output="$repo_root/dist/geometrywars.zip"

if [ ! -x "$binary" ]; then
  printf 'native executable is missing or not executable: %s\n' "$binary" >&2
  printf 'build it first with scripts/build-h700.sh\n' >&2
  exit 1
fi

for required in \
  "$port_root/Geometry Wars.sh" \
  "$port_root/port.json" \
  "$port_root/gameinfo.xml" \
  "$port_root/README.md" \
  "$port_root/screenshot.png" \
  "$port_root/geometrywars/cover.png" \
  "$port_root/geometrywars/images/marquee.png" \
  "$port_root/geometrywars/gamedata/README.md" \
  "$port_root/geometrywars/licenses/LICENSE.OpenGW.txt" \
  "$port_root/geometrywars/licenses/LICENSE.GL4ES.txt"; do
  if [ ! -f "$required" ]; then
    printf 'required package file is missing: %s\n' "$required" >&2
    exit 1
  fi
done

command -v zip >/dev/null 2>&1 || {
  printf 'zip is required to create the PortMaster archive\n' >&2
  exit 1
}

staging="$(mktemp -d)"
trap 'rm -r "$staging"' EXIT

mkdir -p "$staging/geometrywars/gamedata" "$staging/geometrywars/images" "$staging/geometrywars/licenses"
cp "$port_root/Geometry Wars.sh" "$staging/"
cp "$port_root/README.md" "$staging/geometrywars/geometrywars.md"
cp "$port_root/port.json" "$staging/geometrywars/port.json"
cp "$port_root/gameinfo.xml" "$staging/geometrywars/gameinfo.xml"
cp "$port_root/screenshot.png" "$staging/geometrywars/screenshot.png"
cp "$port_root/geometrywars/cover.png" "$staging/geometrywars/cover.png"
cp "$port_root/geometrywars/opengw" "$staging/geometrywars/"
cp "$port_root/geometrywars/images/marquee.png" "$staging/geometrywars/images/"
cp "$port_root/geometrywars/gamedata/README.md" "$staging/geometrywars/gamedata/"
cp "$port_root/geometrywars/licenses/"*.txt "$staging/geometrywars/licenses/"

mkdir -p "$(dirname "$output")"
rm -f "$output"
(cd "$staging" && find "Geometry Wars.sh" geometrywars -type f -print | LC_ALL=C sort | zip -q -D "$output" -@)

printf 'created %s\n' "$output"
sha256sum "$output"
