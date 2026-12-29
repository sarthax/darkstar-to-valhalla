# fix/item-scripts-4

25 item scripts: food effect alignment to LSB `ee1f794` + remaining simple missing ports.
Base: `03aa232`.

## Food effect fixes

| ID | Item | Change |
|----|------|--------|
| 4353 | sea_bass_croute | add MND +5 |
| 4438 | dhalmel_steak | `ATTP` → `FOOD_ATTP` |
| 4486 | dragon_heart | `DEMON_KILLER`; duration **300** (LSB 5×60); keep Galka + `MOD_EAT_RAW_MEAT` check |
| 4538 | roast_pipira | MND −3 → −1 |
| 5144 | serving_of_crimson_jelly | MPHEAL 1 → 2 |
| 5747 | jar_of_marinara_sauce | add HPHEAL +1 |
| 5585 | plate_of_ic_pilav_+1 | caps/stats to LSB |
| 6339–6344 | daifuku ×6 | **restored to prior DSP** (pet mods + player stats); no clear single-value bug without dropping pet effects |

## Missing adds (12)

| ID | Item |
|----|------|
| 5502 | allies_die (ABILITY_ALLIES_ROLL=286) |
| 5836 | tube_of_healing_salve_ii |
| 15754 | sprinters_shoes |
| 15912 | lieutenants_sash |
| 15998 | koccos_earring |
| 16273 | chocobo_pullus_torque |
| 17957 | navy_axe |
| 18035 | deathbone_knife |
| 18122 | broach_lance |
| 18591 | pastoral_staff |
| 18881 | melomane_mallet |
| 18945 | jet_sickle |

## ID sources

- Food/effect values: LSB `ee1f794` `scripts/items/<name>.lua`
- Allies' Roll: `scripts/globals/ability.lua` `ABILITY_ALLIES_ROLL = 286`
- Costume powers: LSB scripts (1997 / 31)
