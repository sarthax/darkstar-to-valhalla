# Key item id drift (sarthax#83)

## Confirmed Valhalla / DSP ids

| Name | Valhalla id | Source | LSB note |
|------|-------------|--------|----------|
| `AIRSHIP_PASS` | **8** | `scripts/globals/keyitems.lua` | Same numeric id as common LSB |
| `AIRSHIP_PASS_FOR_KAZHAM` | **9** | same | Same numeric id as common LSB |
| `CHOCOBO_LICENSE` | **138** | same; also `KEYITEM_CHOCOBO_LICENSE` in `src/map/utils/mountutils.h` | LSB "Chocobo Companion" is **3072** — do not use for MountID 0 |

Headless GmGrant must remap LSB 3072 → DSP 138 when talking to Valhalla (already done in xiheadless-dsp via `XI_PROTO=dsp`).

## Packet `0x1A` mount gate

- **MountID 0 (chocobo):** requires `KEYITEM_CHOCOBO_LICENSE` (**138**).
- **MountID ≥ 1:** unchanged from prior Valhalla behaviour — still `hasKeyItem(3072 + MountID)` for players who already hold those key items.

## Offline check

```
py -3 tools/tests/keyitem-drift/test_keyitem_ids.py
```
