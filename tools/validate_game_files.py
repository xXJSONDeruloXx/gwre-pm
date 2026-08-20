#!/usr/bin/env python3
"""Validate the user-supplied Geometry Wars Phase 1 file set."""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
from typing import Any

try:
    from .inspect_pe import PEFormatError, parse_pe
except ImportError:
    from inspect_pe import PEFormatError, parse_pe


REQUIRED_FILES = (
    "testapp.exe",
    "Steam.dll",
    "d3dx9_32.dll",
    "xinput1_3.dll",
    "GW2.baf",
    "GW2_Music.baf",
    "GW2_PC.dat",
)
OPTIONAL_FILES = ("GeometryWars.exe",)
PE32_FILES = ("testapp.exe", "Steam.dll", "d3dx9_32.dll", "xinput1_3.dll")
BAF_FILES = ("GW2.baf", "GW2_Music.baf")


def _hash_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def validate_game_files(root: str | Path, strict: bool = False) -> dict[str, Any]:
    root = Path(root)
    result: dict[str, Any] = {
        "root": str(root),
        "strict": strict,
        "ok": True,
        "files": [],
        "errors": [],
        "warnings": [],
    }

    for name in REQUIRED_FILES + OPTIONAL_FILES:
        path = root / name
        entry: dict[str, Any] = {"name": name, "required": name in REQUIRED_FILES}
        if not path.exists():
            entry["status"] = "missing"
            if name in REQUIRED_FILES:
                result["errors"].append(f"missing required file: {name}")
            else:
                result["warnings"].append(f"optional reference file absent: {name}")
            result["files"].append(entry)
            continue
        if not path.is_file():
            entry["status"] = "not-a-file"
            result["errors"].append(f"not a regular file: {name}")
            result["files"].append(entry)
            continue

        entry["status"] = "present"
        entry["size"] = path.stat().st_size
        entry["sha256"] = _hash_file(path)
        if entry["size"] == 0:
            result["errors"].append(f"empty file: {name}")

        if name in PE32_FILES and entry["size"] > 0:
            try:
                pe = parse_pe(path)
            except (OSError, PEFormatError) as exc:
                result["errors"].append(f"{name}: invalid PE: {exc}")
            else:
                entry["machine"] = pe["machine"]
                entry["format"] = pe["format"]
                if pe["machine_id"] != 0x014C or pe["optional_magic"] != 0x10B:
                    result["errors"].append(
                        f"{name}: expected x86 PE32, got "
                        f"{pe['machine']} {pe['format']}"
                    )

        if name in BAF_FILES and entry["size"] > 0:
            with path.open("rb") as stream:
                signature = stream.read(4)
            entry["bank_signature"] = signature == b"BANK"
            if not entry["bank_signature"]:
                message = f"{name}: does not begin with BANK"
                if strict:
                    result["errors"].append(message)
                else:
                    result["warnings"].append(message)

        result["files"].append(entry)

    result["ok"] = not result["errors"]
    return result


def _print_human(result: dict[str, Any]) -> None:
    print(f"root: {result['root']}")
    for entry in result["files"]:
        line = f"{entry['name']}: {entry['status']}"
        if "size" in entry:
            line += f" ({entry['size']} bytes)"
        if "machine" in entry:
            line += f" [{entry['machine']} {entry['format']}]"
        print(line)
    for warning in result["warnings"]:
        print(f"warning: {warning}")
    for error in result["errors"]:
        print(f"error: {error}")
    print("result: PASS" if result["ok"] else "result: FAIL")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, required=True)
    parser.add_argument("--strict", action="store_true")
    parser.add_argument("--json", action="store_true", dest="as_json")
    args = parser.parse_args()
    result = validate_game_files(args.root, args.strict)
    if args.as_json:
        print(json.dumps(result, indent=2, sort_keys=True))
    else:
        _print_human(result)
    return 0 if result["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
