# npc-scripts-3 — Phomiuna east oil lamps + Iron Gate

Ports missing east-gallery oil lamps and Iron Gate `_ir8` from LSB `ee1f794`.

## Scripts
- `_0rx` Water, `_0ry` Ice, `_0rz` Thunder, `_ir0` Light, `_ir1` Dark, `_ir2` Earth, `_ir3` Wind, `_ir4` Fire
- `_ir8` Iron Gate (Bronze Key / THF tools)

## Notes
- Day checks use `VanadielDayElement()` to match existing west lamps (`_0rn`…`_0ru`).
- Lamp pairs open Door `_0rl` (npc_list `16888078`) via relative ID offsets from LSB.
- `_ir8` trade/trigger mirrors DSP `_ir7` with LSB Z-axis gate side.
- No SQL. No existing Valhalla dialogs/quests changed.
