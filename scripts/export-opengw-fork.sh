#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"
destination="${1:-$repo_root/../opengw-h700}"

if [ -e "$destination" ]; then
  printf 'destination already exists: %s\n' "$destination" >&2
  printf 'choose a new path or remove it after reviewing its contents\n' >&2
  exit 1
fi

mkdir -p "$destination"
rsync -a \
  --exclude='.git' \
  --exclude='build/' \
  --exclude='opengw' \
  --exclude='opengw-*' \
  --exclude='scores.sav' \
  "$repo_root/vendor/opengw/" "$destination/"

fork_readme="$repo_root/vendor/opengw/README.md"
fork_gitignore=""
if [ -f "$repo_root/docs/opengw-fork/README.md" ]; then
  fork_readme="$repo_root/docs/opengw-fork/README.md"
fi
if [ -f "$repo_root/docs/opengw-fork/.gitignore" ]; then
  fork_gitignore="$repo_root/docs/opengw-fork/.gitignore"
fi
cp "$fork_readme" "$destination/README.md"
if [ -n "$fork_gitignore" ]; then
  cp "$fork_gitignore" "$destination/.gitignore"
fi

printf 'exported OpenGW fork staging tree: %s\n' "$destination"
printf 'git metadata was intentionally not created\n'
