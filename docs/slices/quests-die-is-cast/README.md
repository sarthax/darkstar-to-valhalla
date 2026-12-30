# The Die is Cast (Aht Urhgan 16)

Port from LSB `ee1f794`. Pre-Adoulin / ≤Lv90.

## Flow
1. Whitegate **Ratihb** event 591 → accept
2. **Ekhu Pesshyadha** event 592 → Prog 1
3. Nashmau **Jijiroon** event 245 → Prog 2
4. Arrapago **qm9** event 212 → Prog 3; then pop **Bukki** (setPos from qm9); on death → Prog 4
5. qm9 event 213 → `BAG_OF_GOLD_PIECES`
6. Ratihb event 593 → Random Ring (15770)

## Notes
- Bukki spawn uses qm9 position (`sql/npc_list.sql` 16999042 / LSB !pos); mob row stays at 0,0,0 without inventing SQL coords.
- COR / AF dialogs on Ratihb stay above Die is Cast.
