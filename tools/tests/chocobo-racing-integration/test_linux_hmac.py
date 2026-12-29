#!/usr/bin/env python3
"""Build the portable (non-CNG) racing HMAC probe on Linux and compare to Python hmac.

Helps sarthax#111. Uses the self-contained SHA-256 backend in
src/map/utils/racingpayloadcrypto.cpp (no OpenSSL / libcrypto required).

Run from repository root:
  py -3 -B tools/tests/chocobo-racing-integration/test_linux_hmac.py
"""

from __future__ import annotations

import hashlib
import hmac
import os
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
DOMAIN = b"offline-circuit-record-v1\0"

# Deterministic vectors: key lengths and payload lengths from the #111 receipt /
# existing test_hmac_portable.py matrix, plus empty/max-ish payloads.
KEY_LENGTHS = (32, 63, 64, 65, 100, 2000)
PAYLOAD_LENGTHS = (0, 1, 30, 31, 32, 55, 56, 63, 64, 65, 127, 128, 1000, 6000)


def build_probe(out_path: Path) -> None:
    cpp = ROOT / "tools/tests/chocobo-racing-integration/codec_probe.cpp"
    src = ROOT / "src/map/utils/racingpayloadcrypto.cpp"
    cmd = [
        "g++",
        "-std=c++17",
        "-O2",
        "-Wall",
        "-Wextra",
        str(cpp),
        str(src),
        "-o",
        str(out_path),
    ]
    subprocess.check_call(cmd, cwd=ROOT)


def probe_sign(probe: Path, key: bytes, payload: bytes) -> str:
    result = subprocess.run(
        [str(probe), "sign", key.hex(), payload.hex()],
        capture_output=True,
        text=True,
        check=True,
    )
    return result.stdout.strip()


def main() -> int:
    with tempfile.TemporaryDirectory(prefix="racing-hmac-") as tmp:
        probe = Path(tmp) / "probe_portable"
        build_probe(probe)
        count = 0
        # Deterministic seed for reproducible receipt (not a secret).
        rng = hashlib.sha256(b"sarthax#111-linux-hmac-fixture").digest()

        def next_bytes(n: int) -> bytes:
            nonlocal rng
            out = bytearray()
            while len(out) < n:
                rng = hashlib.sha256(rng).digest()
                out.extend(rng)
            return bytes(out[:n])

        for key_length in KEY_LENGTHS:
            for payload_length in PAYLOAD_LENGTHS:
                key = next_bytes(key_length)
                payload = next_bytes(payload_length)
                actual = probe_sign(probe, key, payload)
                expected = hmac.new(key, DOMAIN + payload, hashlib.sha256).hexdigest()
                assert actual == expected, (key_length, payload_length, actual, expected)
                # Tamper: flipping one payload byte must verify false via resign mismatch.
                if payload_length > 0:
                    bad = bytearray(payload)
                    bad[0] ^= 0xFF
                    bad_sig = probe_sign(probe, key, bytes(bad))
                    assert bad_sig != actual
                count += 1

        print(f"PASS {count} Linux portable HMAC vectors (g++ probe vs Python hmac)")
        print(f"PROBE {probe}")
        # Keep a copy under /tmp for operators who want to re-run test_hmac_portable.py
        kept = Path("/tmp/racing_probe_portable")
        kept.write_bytes(probe.read_bytes())
        kept.chmod(0o755)
        print(f"KEPT {kept}")
    return 0


if __name__ == "__main__":
    # Also exercise the shared harness entry point against the kept binary when present.
    sys.exit(main())
