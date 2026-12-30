# The Dawn of Delectability (Crystal War 5)

Port from LSB `ee1f794`. Pre-Adoulin / ≤Lv90. No mob scripts.

## Flow
1. Windurst Waters [S] **Ranpi-Monpi** (npc `17162717`) CS 117 → begin, `DawnDelect_Prog` 1
2. Windurst Waters **Ranpi-Monpi** (npc `17752138`) CS 978 → Prog 2 (request ingredients)
3. Trade Pepperoni (5660) + Walnut (5661) + Dragon Fruit (5662) + Bastore Sweeper (5473) → CS 983 → Prog 3 + `DawnDelect_Timer` = `vanaDay()+1`
4. Before timer: CS 982; after: CS 980 → `RANPIMONPI_SPECIALTY` (954), Prog 4
5. Waters [S] CS 118 → del specialty, `CULINARY_KNIFE` (955), Prog 5
6. Waters CS 981 → Trainee Knife (19101); del culinary knife; clear vars

## Priority
Present Ranpi-Monpi: **In a Stew** and **A Crisis in the Making** above Dawn.

## Notes
- Based on `main` (no Omens / #267 stack dependency).
- Present Ranpi priority: **In a Stew** → full **Crisis in the Making** (including AVAILABLE `0x0102`) → Dawn.
- Skipped Flipside / Hammering Hearts / Lost in Translocation — already on open upstream #319 / fork #118.
- Valhalla `npc_list` coords kept (present Ranpi not LSB comment pos).
- Dawn intentionally lives on fork #277; do not re-add to #136.
