#!/usr/bin/env python3
"""Inspect the provisional Geometry Wars BAF container evidence.

The exact wave-table offsets are not yet independently verified in this
checkout. This tool therefore reports signatures and printable names instead
of pretending to decode or extract audio.
"""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
from typing import Any


def scan_ascii_strings(data: bytes, minimum: int = 4) -> list[dict[str, Any]]:
    """Return printable ASCII runs with their byte offsets."""

    found: list[dict[str, Any]] = []
    start: int | None = None
    for offset, value in enumerate(data + b"\0"):
        printable = 32 <= value < 127
        if printable and start is None:
            start = offset
        elif not printable and start is not None:
            if offset - start >= minimum:
                found.append(
                    {
                        "offset": start,
                        "text": data[start:offset].decode("ascii"),
                    }
                )
            start = None
    return found


def inspect_baf(path: str | Path, minimum: int = 4) -> dict[str, Any]:
    path = Path(path)
    data = path.read_bytes()
    magic = data[:4].decode("ascii", errors="replace")
    return {
        "source": str(path),
        "size": len(data),
        "sha256": hashlib.sha256(data).hexdigest(),
        "magic": magic,
        "bank_signature": data[:4] == b"BANK",
        "strings": scan_ascii_strings(data, minimum),
        "parser_status": "reconnaissance-only",
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("path", type=Path)
    parser.add_argument("--min-length", type=int, default=4)
    parser.add_argument("--max-strings", type=int, default=200)
    parser.add_argument("--json", action="store_true", dest="as_json")
    args = parser.parse_args()
    if args.min_length < 1:
        parser.error("--min-length must be positive")
    try:
        result = inspect_baf(args.path, args.min_length)
    except OSError as exc:
        parser.error(str(exc))
    result["strings"] = result["strings"][: args.max_strings]
    if args.as_json:
        print(json.dumps(result, indent=2, sort_keys=True))
    else:
        print(f"file: {result['source']}")
        print(f"size: {result['size']} bytes")
        print(f"sha256: {result['sha256']}")
        print(f"magic: {result['magic']!r}")
        print(f"BANK signature: {'yes' if result['bank_signature'] else 'no'}")
        print("printable strings:")
        for item in result["strings"]:
            print(f"  0x{item['offset']:08x}: {item['text']}")
        print(f"parser status: {result['parser_status']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
