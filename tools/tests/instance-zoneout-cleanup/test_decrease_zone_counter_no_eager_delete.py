#!/usr/bin/env python3
"""Regression: CZoneInstance::DecreaseZoneCounter must not free instances.

Zoning out of Assault/Nyzul into another zone used to erase+delete the CInstance
inside DecreaseZoneCounter when Failed/Completed and CharListEmpty. That ran in
the same 0x00D/0x00A turn as the destination IncreaseZoneCounter, use-after-freeing
Lua/entity state and exiting via SIGSEGV -> do_abort -> luautils::free.

LSB #6404 / ee1f794: wipe-mark only here; ZoneServer reaps later.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
SRC = ROOT / "src" / "map" / "zone_instance.cpp"


def _extract_function(src: str, name: str) -> str:
    marker = f"void CZoneInstance::{name}("
    start = src.find(marker)
    if start < 0:
        raise SystemExit(f"missing {marker}")
    # naive brace match from the first '{' after the signature
    i = src.find("{", start)
    depth = 0
    for j in range(i, len(src)):
        if src[j] == "{":
            depth += 1
        elif src[j] == "}":
            depth -= 1
            if depth == 0:
                return src[start : j + 1]
    raise SystemExit(f"unbalanced braces for {name}")


def main() -> int:
    src = SRC.read_text(encoding="utf-8", errors="replace")
    dec = _extract_function(src, "DecreaseZoneCounter")
    zone = _extract_function(src, "ZoneServer")

    # Eager free in DecreaseZoneCounter (the bug).
    if re.search(r"\bdelete\s+instance\b", dec):
        print("FAIL: DecreaseZoneCounter still contains `delete instance`")
        return 1
    if re.search(r"instanceList\.erase\s*\(", dec):
        print("FAIL: DecreaseZoneCounter still erases from instanceList")
        return 1

    # Still mark wipe for active empties (incomplete leave).
    if "SetWipeTime" not in dec:
        print("FAIL: DecreaseZoneCounter must still SetWipeTime for incomplete empties")
        return 1
    if "get_server_start_time()" not in dec:
        print("FAIL: SetWipeTime must use get_server_start_time()+elapsed (Lua convention)")
        return 1

    # ZoneServer remains the reaper.
    if not re.search(r"\bdelete\s+instance\b", zone):
        print("FAIL: ZoneServer must still delete empty Failed/Completed instances")
        return 1
    if "Failed()" not in zone or "Completed()" not in zone or "CharListEmpty()" not in zone:
        print("FAIL: ZoneServer cleanup condition missing Failed/Completed/CharListEmpty")
        return 1

    print("PASS: DecreaseZoneCounter defers instance free to ZoneServer")
    return 0


if __name__ == "__main__":
    sys.exit(main())
