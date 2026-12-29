#!/usr/bin/env python3
"""Thin wrapper: builds and runs the C++ garden debug selection tests.

The policy under test lives in src/map/utils/garden_debug_select.h — the same
header DebugCommand includes. Do not re-implement selection in Python.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]


def main() -> int:
    script = ROOT / "tools/tests/garden-debug-guard/run_cpp_tests.sh"
    return subprocess.call(["bash", str(script)])


if __name__ == "__main__":
    sys.exit(main())
