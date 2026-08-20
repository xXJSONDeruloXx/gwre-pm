from __future__ import annotations

import struct
import tempfile
import unittest
from pathlib import Path

from tools.inspect_baf import inspect_baf, scan_ascii_strings
from tools.inspect_pe import PEFormatError, parse_pe_bytes
from tools.validate_game_files import REQUIRED_FILES, validate_game_files


def synthetic_pe32() -> bytes:
    """Build the smallest PE32 image needed by the metadata tests."""

    data = bytearray(0x400)
    data[0:2] = b"MZ"
    struct.pack_into("<I", data, 0x3C, 0x80)
    data[0x80:0x84] = b"PE\0\0"
    struct.pack_into(
        "<HHIIIHH",
        data,
        0x84,
        0x014C,
        1,
        0,
        0,
        0,
        0xE0,
        0x0102,
    )
    optional = 0x98
    struct.pack_into("<H", data, optional, 0x10B)
    struct.pack_into("<I", data, optional + 16, 0x1000)
    struct.pack_into("<I", data, optional + 28, 0x400000)
    struct.pack_into("<I", data, optional + 92, 16)
    section = optional + 0xE0
    data[section : section + 8] = b".text\0\0\0"
    struct.pack_into("<IIII", data, section + 8, 0x1000, 0x1000, 0x200, 0x200)
    return bytes(data)


class ToolTests(unittest.TestCase):
    def test_pe32_metadata(self) -> None:
        result = parse_pe_bytes(synthetic_pe32())
        self.assertEqual(result["machine"], "i386")
        self.assertEqual(result["format"], "PE32")
        self.assertEqual(result["image_base"], 0x400000)
        self.assertEqual(result["entry_point_rva"], 0x1000)
        self.assertEqual(result["sections"][0]["name"], ".text")

    def test_invalid_pe_is_rejected(self) -> None:
        with self.assertRaises(PEFormatError):
            parse_pe_bytes(b"not a PE")

    def test_baf_strings_and_signature(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "GW2.baf"
            path.write_bytes(b"BANK\0GW2_ingame\0\0Mixer\0")
            result = inspect_baf(path)
        self.assertTrue(result["bank_signature"])
        self.assertEqual(
            [item["text"] for item in result["strings"]],
            ["BANK", "GW2_ingame", "Mixer"],
        )
        self.assertEqual(scan_ascii_strings(b"abcd\0xy\0"), [{"offset": 0, "text": "abcd"}])

    def test_validator_accepts_synthetic_required_set(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            for name in REQUIRED_FILES:
                if name in {"testapp.exe", "Steam.dll", "d3dx9_32.dll", "xinput1_3.dll"}:
                    (root / name).write_bytes(synthetic_pe32())
                elif name in {"GW2.baf", "GW2_Music.baf"}:
                    (root / name).write_bytes(b"BANK\0wave\0")
                else:
                    (root / name).write_bytes(b"GW2_PC\0")
            result = validate_game_files(root, strict=True)
        self.assertTrue(result["ok"], result)
        self.assertEqual(result["errors"], [])

    def test_validator_reports_missing_game_files(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            result = validate_game_files(directory, strict=True)
        self.assertFalse(result["ok"])
        self.assertEqual(len(result["errors"]), len(REQUIRED_FILES))


if __name__ == "__main__":
    unittest.main()
