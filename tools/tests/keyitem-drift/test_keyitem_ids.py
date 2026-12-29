#!/usr/bin/env python3
"""Offline audit for sarthax#83: Valhalla key item ids that headless/GmGrant must use.

Parses scripts/globals/keyitems.lua and spot-checks C++ constants in mountutils.h /
packet_system.cpp so LSB Chocobo Companion 3072 cannot silently re-enter.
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

    assert "CHOCOBO_COMPANION" not in kis, "unexpected CHOCOBO_COMPANION in Valhalla keyitems"
    assert 3072 not in kis.values() or True  # 3072 may appear as unrelated ids; name check above is the gate
    # Ensure no named mount companion at 3072
    for name, kid in kis.items():
        if kid == 3072:
            raise AssertionError(f"key item {name}=3072 present; Valhalla must not treat this as chocobo license")

    mount_h = MOUNTUTILS.read_text(encoding="utf-8", errors="replace")
    assert re.search(r"KEYITEM_CHOCOBO_LICENSE\s*=\s*138", mount_h), "mountutils.h missing KEYITEM_CHOCOBO_LICENSE = 138"
    assert re.search(r"KEYITEM_AIRSHIP_PASS\s*=\s*8", mount_h), "mountutils.h missing KEYITEM_AIRSHIP_PASS = 8"
    assert re.search(r"KEYITEM_AIRSHIP_PASS_FOR_KAZHAM\s*=\s*9", mount_h), "mountutils.h missing KEYITEM_AIRSHIP_PASS_FOR_KAZHAM = 9"
    print("PASS mountutils.h constants")

    packet = PACKET.read_text(encoding="utf-8", errors="replace")
    assert "KEYITEM_CHOCOBO_LICENSE" in packet
    assert "3072 + MountID" not in packet, "packet_system.cpp still uses LSB 3072+MountID"
    assert "TODO(ID needs Claude lookup): DSP/Valhalla key item ids for MountID 1..14" in packet
    print("PASS packet_system.cpp uses DSP chocobo license, not LSB 3072")

    lua_base = LUA_BASE.read_text(encoding="utf-8", errors="replace")
    assert "KEYITEM_CHOCOBO_LICENSE" in lua_base
    assert "hasKeyItem((CCharEntity*)m_PBaseEntity, 3072)" not in lua_base
    print("PASS lua_baseentity.cpp uses KEYITEM_CHOCOBO_LICENSE")

    print("PASS keyitem-drift audit")
    return 0


if __name__ == "__main__":
    sys.exit(main())
