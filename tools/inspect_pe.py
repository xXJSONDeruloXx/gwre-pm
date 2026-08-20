#!/usr/bin/env python3
"""Inspect PE headers without third-party dependencies.

This intentionally reports metadata only. It does not unpack, patch, or
decompile the supplied executable.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import struct
from pathlib import Path
from typing import Any


class PEFormatError(ValueError):
    """Raised when bytes do not contain a readable PE image."""


MACHINE_NAMES = {
    0x014C: "i386",
    0x8664: "amd64",
    0x01C0: "arm",
    0x01C4: "arm_nt",
    0xAA64: "arm64",
}


def _require(data: bytes, offset: int, size: int) -> None:
    if offset < 0 or offset + size > len(data):
        raise PEFormatError(
            f"truncated PE field at 0x{offset:x} ({size} bytes required)"
        )


def _u16(data: bytes, offset: int) -> int:
    _require(data, offset, 2)
    return struct.unpack_from("<H", data, offset)[0]


def _u32(data: bytes, offset: int) -> int:
    _require(data, offset, 4)
    return struct.unpack_from("<I", data, offset)[0]


def _u64(data: bytes, offset: int) -> int:
    _require(data, offset, 8)
    return struct.unpack_from("<Q", data, offset)[0]


def _read_c_string(data: bytes, offset: int) -> str:
    _require(data, offset, 1)
    end = data.find(b"\0", offset)
    if end == -1:
        end = len(data)
    return data[offset:end].decode("ascii", errors="replace")


def _rva_to_offset(
    rva: int, sections: list[dict[str, Any]], headers_size: int, data_size: int
) -> int | None:
    if rva < headers_size:
        return rva if rva < data_size else None
    for section in sections:
        start = section["virtual_address"]
        span = max(section["virtual_size"], section["raw_size"])
        if start <= rva < start + span:
            offset = section["raw_pointer"] + rva - start
            return offset if offset < data_size else None
    return None


def _parse_imports(
    data: bytes,
    import_rva: int,
    sections: list[dict[str, Any]],
    headers_size: int,
) -> list[str]:
    if not import_rva:
        return []
    offset = _rva_to_offset(import_rva, sections, headers_size, len(data))
    if offset is None:
        return []

    names: list[str] = []
    for index in range(4096):
        descriptor_offset = offset + index * 20
        _require(data, descriptor_offset, 20)
        original_thunk, _, _, name_rva, _ = struct.unpack_from(
            "<IIIII", data, descriptor_offset
        )
        if not any((original_thunk, name_rva)):
            break
        name_offset = _rva_to_offset(name_rva, sections, headers_size, len(data))
        if name_offset is not None:
            names.append(_read_c_string(data, name_offset))
    return names


def parse_pe_bytes(data: bytes, *, source: str = "<bytes>") -> dict[str, Any]:
    """Return useful PE metadata from bytes."""

    _require(data, 0, 0x40)
    if data[:2] != b"MZ":
        raise PEFormatError(f"{source}: missing MZ signature")

    pe_offset = _u32(data, 0x3C)
    _require(data, pe_offset, 24)
    if data[pe_offset : pe_offset + 4] != b"PE\0\0":
        raise PEFormatError(f"{source}: missing PE signature")

    coff_offset = pe_offset + 4
    machine, section_count, timestamp, _, _, optional_size, characteristics = (
        struct.unpack_from("<HHIIIHH", data, coff_offset)
    )
    optional_offset = pe_offset + 24
    _require(data, optional_offset, optional_size)
    optional_magic = _u16(data, optional_offset)
    if optional_magic == 0x10B:
        format_name = "PE32"
        image_base = _u32(data, optional_offset + 28)
        directory_offset = optional_offset + 96
    elif optional_magic == 0x20B:
        format_name = "PE32+"
        image_base = _u64(data, optional_offset + 24)
        directory_offset = optional_offset + 112
    else:
        raise PEFormatError(
            f"{source}: unsupported optional-header magic 0x{optional_magic:04x}"
        )

    entry_point_rva = _u32(data, optional_offset + 16)
    headers_size = optional_offset + optional_size
    section_offset = headers_size
    sections: list[dict[str, Any]] = []
    for index in range(section_count):
        current = section_offset + index * 40
        _require(data, current, 40)
        raw_name = data[current : current + 8].split(b"\0", 1)[0]
        virtual_size, virtual_address, raw_size, raw_pointer = struct.unpack_from(
            "<IIII", data, current + 8
        )
        sections.append(
            {
                "name": raw_name.decode("ascii", errors="replace"),
                "virtual_size": virtual_size,
                "virtual_address": virtual_address,
                "raw_size": raw_size,
                "raw_pointer": raw_pointer,
            }
        )

    import_rva = 0
    import_size = 0
    if directory_offset + 16 <= optional_offset + optional_size:
        import_rva, import_size = struct.unpack_from("<II", data, directory_offset + 8)
    imports = _parse_imports(data, import_rva, sections, headers_size)

    return {
        "source": source,
        "size": len(data),
        "sha256": hashlib.sha256(data).hexdigest(),
        "pe_offset": pe_offset,
        "machine_id": machine,
        "machine": MACHINE_NAMES.get(machine, f"unknown(0x{machine:04x})"),
        "section_count": section_count,
        "timestamp": timestamp,
        "characteristics": characteristics,
        "optional_magic": optional_magic,
        "format": format_name,
        "image_base": image_base,
        "entry_point_rva": entry_point_rva,
        "import_directory": {
            "rva": import_rva,
            "size": import_size,
        },
        "imports": imports,
        "sections": sections,
    }


def parse_pe(path: str | Path) -> dict[str, Any]:
    path = Path(path)
    return parse_pe_bytes(path.read_bytes(), source=str(path))


def _human(result: dict[str, Any], show_imports: bool) -> str:
    lines = [
        f"file: {result['source']}",
        f"size: {result['size']} bytes",
        f"sha256: {result['sha256']}",
        f"machine: {result['machine']} ({result['format']})",
        f"image base: 0x{result['image_base']:x}",
        f"entry point RVA: 0x{result['entry_point_rva']:x}",
        f"sections: {result['section_count']}",
    ]
    if show_imports:
        lines.append("imports:")
        lines.extend(f"  - {name}" for name in result["imports"])
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("path", type=Path)
    parser.add_argument("--json", action="store_true", dest="as_json")
    parser.add_argument("--imports", action="store_true", help="list imported DLLs")
    args = parser.parse_args()
    try:
        result = parse_pe(args.path)
    except (OSError, PEFormatError) as exc:
        parser.error(str(exc))
    if args.as_json:
        print(json.dumps(result, indent=2, sort_keys=True))
    else:
        print(_human(result, args.imports))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
