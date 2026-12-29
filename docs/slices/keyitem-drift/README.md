# Key item id drift (sarthax#83)

## Confirmed Valhalla / DSP ids

| Name | Valhalla id | Source | LSB note |
|------|-------------|--------|----------|
| `AIRSHIP_PASS` | **8** | `scripts/globals/keyitems.lua` | Same numeric id as common LSB |
| `AIRSHIP_PASS_FOR_KAZHAM` | **9** | same | Same numeric id as common LSB |
| `CHOCOBO_LICENSE` | **138** | same; also `KEYITEM_CHOCOBO_LICENSE` in `src/map/utils/mountutils.h` | LSB "Chocobo Companion" is **3072** — do not copy |

Headless GmGrant must remap LSB 3072 → DSP 138 when talking to Valhalla (already done in xiheadless-dsp via `XI_PROTO=dsp`).

## Code that must not use LSB 3072

- Packet `0x1A` mount handler (`packet_system.cpp`) gates chocobo on `KEYITEM_CHOCOBO_LICENSE` (138).
- `lua_baseentity` chocobo-zone check uses the same constant.
- Non-chocobo mounts (`MountID` 1..14): **not enabled** until Claude sources DSP key item ids. Marked `TODO(ID needs Claude lookup)` in `packet_system.cpp`.

## Offline check

```
py -3 tools/tests/keyitem-drift/test_keyitem_ids.py
```
