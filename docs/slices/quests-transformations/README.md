# Transformations (Aht Urhgan 23, BLU AF3)

Port from LSB `ee1f794`. Pre-Adoulin / ≤Lv90.

## Flow
1. Prereq: **Omens** complete, BLU main ≥ `AF3_QUEST_LEVEL`, past Omens timer/must-zone
2. Whitegate **Waoud** CS 720 (pay 1000 gil) → `Transformations_Prog` 1; reminder CS 721
3. **Imperial Whitegate** CS 722 → begin quest; `BluAF_Remaining`=7
4. Alzadaal regions **24** / **25** (LSB cuboids) → CS 2 / 3 → Prog 2 / 3
5. **blank_transformations** (npc_list 17072271) CS 4 → spawn Nepionic Soulflayer (17072129); death → Prog 4
6. blank CS 5 → Magus Keffiyeh (15265) + title PARAGON_OF_BLUE_MAGE_EXCELLENCE; sets `BeastWithin_Timer`

## Notes
- Region 24/25 cuboids from LSB `Alzadaal_Undersea_Ruins/Zone.lua`.
- Soulflayer death via DEATH listener (does not edit `Nepionic_Soulflayer.lua` — open NM PR #249).
- Omens (AF2) is not in this batch; GM `completeQuest` Omens for local test until Omens is ported.
- Stacked on Striking a Balance (`cursor/quests-striking-balance-c11b` / #254).
