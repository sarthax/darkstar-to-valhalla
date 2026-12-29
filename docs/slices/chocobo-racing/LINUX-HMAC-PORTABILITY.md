# Linux HMAC portability (sarthax#111)

## What Valhalla ships

`src/map/utils/racingpayloadcrypto.cpp` signs circuit records with HMAC-SHA256 over:

```
offline-circuit-record-v1\0 || payload
```

(the domain string's trailing NUL is included via `sizeof(domain)`).

| Platform | Backend |
|----------|---------|
| Windows (default) | CNG (`BCrypt*`, SHA-256 HMAC) |
| Windows + `RACING_PORTABLE_HMAC` | Self-contained SHA-256 (same file) |
| Linux / other | Self-contained SHA-256 (default; **no OpenSSL / libcrypto required**) |

Persisted signature bytes are interchangeable across backends when the key and payload match.

Key bounds enforced by `SignPayload`: key length 32..4096 bytes; payload ≤ 1 MiB.

## Linux focused qualification

From repository root:

```bash
# Builds codec_probe.cpp + racingpayloadcrypto.cpp with g++, compares to Python hmac
python3 -B tools/tests/chocobo-racing-integration/test_linux_hmac.py
```

Expected: `PASS N Linux portable HMAC vectors` covering the key/payload matrix used by `test_hmac_portable.py`, plus a tamper check per non-empty payload.

Optional (same probe binary):

```bash
g++ -std=c++17 -O2 \
  tools/tests/chocobo-racing-integration/codec_probe.cpp \
  src/map/utils/racingpayloadcrypto.cpp \
  -o /tmp/racing_probe_portable
python3 -B tools/tests/chocobo-racing-integration/test_hmac_portable.py /tmp/racing_probe_portable
```

## Probe portability note

`codec_probe.cpp` maps `sscanf_s` → `sscanf` when not compiling under MSVC so the same probe builds on Linux.

## HOLD (out of this slice)

- Full Linux map-server link/build with MariaDB and all racing TUs
- Windows CNG ↔ portable cross-check on this host (no MSVC here)
- Production key rotation / DB migration (crypto alone needs none)

Feature remains default-off.
