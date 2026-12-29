#!/usr/bin/env python3
"""Offline audit for sarthax#83: MountID 0 uses DSP CHOCOBO_LICENSE 138.

Non-chocobo mounts must keep the previous 3072+MountID gate.
"""

from __future__ import annotations

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[3]
KEYITEMS = ROOT / "scripts" / "globals" / "keyitems.lua"
MOUNTUTILS = ROOT / "src" / "map" / "utils" / "mountutils.h"
PACKET = ROOT / "src" / "map" / "packet_system.cpp"
LUA_BASE = ROOT / "src" / "map" / "lua" / "lua_baseentity.cpp"

EXPECTED = {
    "AIRSHIP_PASS": 8,
    "AIRSHIP_PASS_FOR_KAZHAM": 9,
    "CHOCOBO_LICENSE": 138,
}


def parse_keyitems(path: pathlib.Path) -> dict[str, int]:
    out = {}
    for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
        m = re.match(r"^([A-Z0-9_]+)\s*=\s*(\d+)\s*;", line.strip())
        if m:
            out[m.group(1)] = int(m.group(2))
    return out


def main() -> int:
    kis = parse_keyitems(KEYITEMS)
    for name, want in EXPECTED.items():
        got = kis.get(name)
        assert got == want, f"{name}: keyitems.lua has {got!r}, expected {want}"
        print(f"PASS keyitems.lua {name}={got}")

    mount_h = MOUNTUTILS.read_text(encoding="utf-8", errors="replace")
    assert re.search(r"KEYITEM_CHOCOBO_LICENSE\s*=\s*138", mount_h)
    assert re.search(r"KEYITEM_AIRSHIP_PASS\s*=\s*8", mount_h)
    assert re.search(r"KEYITEM_AIRSHIP_PASS_FOR_KAZHAM\s*=\s*9", mount_h)
    print("PASS mountutils.h constants")

    packet = PACKET.read_text(encoding="utf-8", errors="replace")
    assert "KEYITEM_CHOCOBO_LICENSE" in packet
    assert "3072 + MountID" in packet, "non-chocobo mounts must keep 3072+MountID"
    assert re.search(
        r"requiredKeyItem\s*=\s*\(MountID\s*==\s*0\)\s*\?\s*KEYITEM_CHOCOBO_LICENSE\s*:\s*static_cast<uint16>\(3072\s*\+\s*MountID\)",
        packet,
    ), "MountID 0 must use KEYITEM_CHOCOBO_LICENSE; others 3072+MountID"
    assert "if (MountID != MOUNT_CHOCOBO)" not in packet, "must not disable non-chocobo mounts"
    print("PASS packet_system.cpp MountID 0 -> 138; others unchanged")

    lua_base = LUA_BASE.read_text(encoding="utf-8", errors="replace")
    assert "KEYITEM_CHOCOBO_LICENSE" in lua_base
    print("PASS lua_baseentity.cpp uses KEYITEM_CHOCOBO_LICENSE")

    print("PASS keyitem-drift audit")
    return 0


if __name__ == "__main__":
    sys.exit(main())
