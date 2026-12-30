# nm-scripts-16 — missing pre-Adoulin NM scripts (batch 16)

LSB `ee1f794` ports. Exact `mob_spawn_points` names. Open **vonmichaeljohnson** and **sarthax** PR file lists + tip diffs grepped before writing (owned mob scripts skipped).

## New missing scripts (37)

| Zone | Mob | Notes |
|------|-----|-------|
| Beadeaux | Bi'Gho Headtaker | JobSpecialMix; spawn name `Bi_Gho_Headtaker` |
| Altar Room | Duu Masa / Fee Jugu / Goo Pake / Kee Taw / Laa Yaku / Poo Yozo | JobSpecialMix |
| Halvung | Farlarder the Shrewd | JobSpecialMix (Mount Zhayolm same-name owned elsewhere) |
| La Vaule [S] | Ashmaker Gotblut / Hawkeyed Dnatbat | JobSpecialMix |
| Batallia Downs [S] | Burlibix Brawnback / Habergoass | STUNRES 50 / REGAIN 75 |
| Uleguerand Range | Magnotaur / Skvader / Father Frost | REGAIN / DA / ice spikes + Snow Maiden PH |
| Vunkerl Inlet [S] | Big Bang | MOD_MOVE 12 |
| Castle Oztroja [S] | Duu Nazo the Spryfooted | EXP_BONUS -100, GIL_MAX -1, REGEN 100 |
| Horlais Peak | Bisan | SILENCERES / SLEEPRES |
| Quicksand Caves | Sabotender Bailarin | GIL 9000; no cmb |
| Riverne A01 | Aiatar | ALWAYS_AGGRO; no cmb |
| Newton Movalpolos | Sword Sorcerer Solisoq | Chainspell @ 75/50/25 (ability 692) |
| Ro'Maeve | Fired Urn | slash-only resists (*RES 0 / UDMG -100) |
| Zi'Tah | Holey Horror | pierce-only resists (*RES 0 / UDMG -100) |
| Ordelle's Caves | Aroma Leech | IDLE_DESPAWN 300 |
| Alzadaal / Arrapago / Aydeewa / Caedarva / Zhayolm | Cheese Hoarder, Lil Apkallu, Wulgaru, Nosferatu, Mahjlaef, Anantaboga, Khromasoul | IDLE_DESPAWN; rage mixin skipped |
| Jugner [S] | Cobraclaw Buchzvotch | IDLE_DESPAWN 300 |
| Batallia Downs | Badshah / Sobbing Sapling | IDLE_DESPAWN 300 / 600 |
| Riverne B01 | Spell Spitter / Chemical Cook / Book Browser | Gobmuffin trio; SUPERLINK 16896152 |

## SQL

n/a — **no** `mob_pools` / groups / spawn edits. Existing Valhalla rows untouched. BASE_DAMAGE_MULTIPLIER omitted (no DSP mobmod; would require pool cmb edits).

## Skips

See `SKIPS.md`.
