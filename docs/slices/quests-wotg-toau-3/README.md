# Quests batch: wotg-toau-3 (serpent chain)

Ports four ≤Lv90 ToAU side quests from LSB `ee1f794` into DSP.

## Quests

| Quest | ID | Start | Notes |
|-------|----|-------|-------|
| Saga of the Skyserpent | 43 | Fari-Wari | Halvung qm7 → Wajaom CS 12/13 → day wait |
| Ode to the Serpents | 44 | Fari-Wari | Requires Saga complete; completes after Bow+Fist |
| When the Bow Breaks | 45 | Gaweesh | Trade Frayed Arrow at Giwahb Watchtower |
| Fist of the People | 46 | Talhaal | Talk Fari-Wari → trade Rusty Medal at Leypoint |

Skipped (pre-Adoulin / assets): Give Peace (Mamook), Two Horn (Mamook), Die/Prankster (NM at 0,0,0), Soothing Waters (next batch).

## Local test checklist

1. **Saga** — Fari-Wari 823 → Halvung `???` qm7 at `-11.6 7.9 -185` → LILAC_RIBBON → Fari-Wari 953 warps to Wajaom CS 12→13 → wait one Vana'diel day → Fari-Wari 825 → Imperial Gold Piece + title + 1000 standing.
2. **Ode** — After Saga: Fari-Wari 882 → BIYAADAS_LETTER.
3. **Bow** — Gaweesh 280 → trade Frayed Arrow (2462) at Giwahb Watchtower → title + 500 standing.
4. **Fist** — Talhaal 282 → Fari-Wari 884 → trade Rusty Medal (2461) at Leypoint → title + 500 standing.
5. **Ode complete** — After Bow+Fist: Fari-Wari 883 → gold piece; letter removed.
6. **Priority** — Navigating/Olduum Leypoint trades still work; Fari-Wari default 831 when idle.
