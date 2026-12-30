# nm-scripts-7 — missing pre-Adoulin NM mob scripts (batch 7)

25 missing/stub NM scripts from LSB `ee1f794`, plus kickback fixes.

## Kickback fixes
- Renames: `Liardtrap.lua`, `DraketraderZlo.lua` (mob_spawn_points names)
- `MOBMOD_EXP_BONUS -100`: Bodach, Stolas
- ADD_EFFECT: Cookieduster (Poison), Liardtrap (Paralyze), Arioch (HP drain),
  Chocoboleech (Water), Steam_Cleaner (TP drain), Graoully (Plague)
- SQL: no `sql/slices/`; safe pools updated in `sql/mob_pools.sql` (2111/1233/3763/1790).
  Shared 2677/2944 → script-only mods
- Bukki Manafont hpp 10–50, TP 3000, GIL_MAX -1, low-HP spam
- DraketraderZlo ATT+100 only ≤50% HP; Long Jump 1064 chain
- Mimas / Porphyrion two-hours; Porphyrion SPECIAL_SKILL/standback
- Pallas SPECIAL_SKILL 0 + `mob_pets` (17117250→tiger)
- Zirnitra despawn on return to roam

## SQL
- `sql/mob_pools.sql` (Ixtab/Enkelados/Steam_Cleaner/Graoully)
- `sql/mob_pets.sql` (Pallas 17117250)

## Kickback (pool collision)
- Mischievous Micholas YJ: pool **7204** (was 7050; 7050 is Auspicious_Tiger_HH in heroines-holdfast). Group 6687 retargeted.
