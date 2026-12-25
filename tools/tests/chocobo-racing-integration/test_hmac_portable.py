"""Portable HMAC-SHA256 (non-Windows path) against Python's hmac, key/payload boundary lengths.

Build both probes from the repository root (Windows, MSVC):
  cl /EHsc /O2 /std:c++17 tools\\tests\\chocobo-racing-integration\\codec_probe.cpp src\\map\\utils\\racingpayloadcrypto.cpp bcrypt.lib /Fe:probe_cng.exe
  cl /EHsc /O2 /std:c++17 /DRACING_PORTABLE_HMAC tools\\tests\\chocobo-racing-integration\\codec_probe.cpp src\\map\\utils\\racingpayloadcrypto.cpp /Fe:probe_portable.exe
  py -3 -B tools/tests/chocobo-racing-integration/test_hmac_portable.py probe_cng.exe probe_portable.exe
On Linux the portable path is the only path: build codec_probe.cpp without bcrypt and pass its binary.
"""
import hashlib
import hmac
import os
import subprocess
import sys

DOMAIN = b"offline-circuit-record-v1\0"
count = 0
for probe in map(os.path.abspath, sys.argv[1:]):
    for key_length in (32, 63, 64, 65, 100, 2000):
        for payload_length in (0, 1, 30, 31, 32, 55, 56, 63, 64, 65, 127, 128, 1000, 6000):
            key, payload = os.urandom(key_length), os.urandom(payload_length)
            actual = subprocess.run([probe, "sign", key.hex(), payload.hex()], capture_output=True, text=True).stdout.strip()
            assert actual == hmac.new(key, DOMAIN + payload, hashlib.sha256).hexdigest(), (probe, key_length, payload_length)
            count += 1
print("PASS %d HMAC vectors across %d binaries" % (count, len(sys.argv) - 1))
