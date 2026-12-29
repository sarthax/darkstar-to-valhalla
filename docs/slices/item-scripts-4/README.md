# fix/item-scripts-4

25 item scripts: food effect alignment to LSB `ee1f794` + remaining simple missing ports.
Base: `03aa232`.

## Food effect fixes (13)

| ID | Item | LSB delta vs prior DSP |
|----|------|------------------------|
| 4353 | sea_bass_croute | add MND +5 |
| 4438 | dhalmel_steak | `ATTP` → `FOOD_ATTP` |
| 4486 | dragon_heart | `DRAGON_KILLER` → `DEMON_KILLER` (LSB) |
| 4538 | roast_pipira | MND −3 → −1 |
| 5144 | serving_of_crimson_jelly | MPHEAL 1 → 2 |
| 5747 | jar_of_marinara_sauce | add HPHEAL +1 |
| 5585 | plate_of_ic_pilav_+1 | caps/stats to LSB |
| 6339–6344 | rolanberry/bean/grape daifuku (+1) | ACC caps, VIT, DEX/STR/ATTP per LSB |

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
