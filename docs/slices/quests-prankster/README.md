# The Prankster (Aht Urhgan 60)

Port from LSB `ee1f794`. Pre-Adoulin / ≤Lv90.

## Flow
1. Whitegate **Ahaadah** event 1 → accept
2. Region **11** event 2 → `Prankster_Prog` 1; Ahaadah reminder 15
3. Region **12** event 3 → Prog 2; Ahaadah reminder 16 / then 17
4. Bhaflau **qm3** event 1 → pop **Plague Chigoe** (setPos from qm3); on death → Prog 3
5. qm3 event 2 → `MAP_OF_CAEDARVA_MIRE` (1859); complete
6. Ahaadah event 18 when completed

## Notes
- Regions 11/12 cuboids from LSB `Aht_Urhgan_Whitegate/Zone.lua`.
- qm3 uses Valhalla `sql/npc_list.sql` 16990600 coords (30.711,-32.838,580.932); LSB header `!pos` differs — do not invent/override.
- Plague Chigoe 16990417 stays at 0,0,0 in SQL; pop uses qm3 position + DEATH listener (no `Plague_Chigoe.lua`).
- Stacked on Embers (#230) tip. Zone.lua hunks anchored after region/[1] and csid 526 to stay merge-clean with #136/#190 adjacent inserts.
