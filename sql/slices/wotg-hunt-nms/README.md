# Wings of the Goddess hunt NMs

Definitions, positions, loot and behaviour, mostly from LandSandBoat. Not yet tested in game.

`wotg_hunt_nms.sql` adds 22 NMs (20 new pools, 22 groups, 22 spawn rows) and positions Pallas,
Muq_Shabeel and Coquecigrue. It replaces the Stag Beetle at mob id 17113332 with Boll Weevil.
Becut was added afterwards without LandSandBoat data (see its section below).

## Spawning
- Timed (spawns on its own): Boll_Weevil, Olgoi-Khorkhoi, Tiffenotte.
- Lottery (through a placeholder, see below): the other spawntype 32 rows except Hemodrosophila.
- Scripted (no spawn trigger yet): the spawntype 128 rows.

## Estimates and choices
- Hemodrosophila level 79-82 is borrowed from nearby Gnats (LSB has 0).
- Vasiliceratops keeps the position DSP already had.
- Ankabut uses the DSP Spider skill list (LSB's list points at a skill that is commented out).

## Test plan
1. Import the SQL, restart the map server.
2. In each zone, `!spawnmob <mobid>`: check model, name, level, position, TP moves and spells.
3. Lottery: kill a placeholder until the NM spawns, kill the NM, check the placeholder returns.

## Lottery placeholders (ids match between LSB and DSP)
| NM | Placeholder (offset from NM id) |
|---|---|
| Habergoass | Ba (-1) |
| Burlibix_Brawnback | Goblin_Blastmaster (-1, +3) |
| Grand_Goule | Gargouille (-7, -6, -5) |
| Demoiselle_Desolee | Dragonfly (+8) |
| Vasiliceratops | Wivre (-3, -67) |
| Voirloup | DecrepitGnole (-1) |
| Centipedal_Centruroides | Mountain_Scolopendrid (-1) |
| Ankabut | Huge_Spider (-4) |
| Dyinyinga | Scabrous_Slug (-1) |
| Erle | Death_Jacket (-6) |
| Big_Bang | Ignis_Djinn (-2, -1) |
| Hemodrosophila | none found |

## Lottery scripts
`scripts/globals/wotg_lottery.lua` holds placeholder ids, chance and cooldown (from LSB) for 27 NMs:
the ones above with a placeholder plus the other [S] lottery NMs already in DSP. Ramponneau and
Morille_Mortelle keep their existing DSP scripts; Hemodrosophila has no placeholder in LSB.
The SQL also stops ten DSP NM groups from spawning on a plain timer.

## Behaviour
- Mob scripts carry the LandSandBoat add effects, stat mods, TP-move and spell choices. Shared add-effect helpers are in `scripts/globals/wotg_nm.lua`.
- Added the missing mob skill scripts, Rafflesia skills 2163-2166, skill lists 1195-1197, spell list 402 (Melusine), and pool immunity/spell fixes.
- Death-only stubs in LandSandBoat, so nothing to port: Vulkodlac, Ankabut, Peaseblossom, Hemodrosophila, Came-cruse, Scylla, Prince_Orobas, Ethniu, Tethra.

Not ported:
- Moves: Call of the Moon (up/down), Aqua Fortis, Spiral Burst, Choke Breath, Fantod, Frog Song, Providence, Bloody Caress.
- Dyinyinga's auras and step-back distance, Zirnitra's draw-in, pet buffs from Familiar.
- Kirtimukha has no pet.
- Scitalis's LandSandBoat resist ranks: DSP has no rank system for them.
- Petrify, terror and plague immunity have no DSP column bit.
- Spawn triggers for the scripted NMs. DSP has no hunt registry kill tracking.

## Becut (added after the first 22)

- Lottery from the Gigas Pelters 17334352 and 17334353 (10%, 1 hour). Shock Spikes, Enblizzard, Moribund Hack.
- From the user: position G/H-10 upper level, placeholders, traits, move. From BG-Wiki: family and the two Aptant drops.
- Estimates to check in game: level 83, HP 10000, damage x1.5, drop rates 15%, lottery timing, spawn point, Moribund Hack animation 2111, AoE radius, red-health floor 20%.
- Moribund Hack is also on Pantagruel's move list, so it gains the move too.
- Skill list ids are 1190-1194. 1160-1163 (used earlier) belong to Voidwatch NMs.

## Loot

- 41 NMs that dropped nothing now have drop lists 4770-4810 (95 rows), covering both new slice NMs and 18 already in the base data.
- Rates are FFXIDB TH0 where there are 30 or more kills, otherwise the LandSandBoat rate. Croque-Mitaine has no LandSandBoat loot, so its two items come from FFXIDB.
- Where an item drops more than once per kill, the measured total is split across LandSandBoat's separate slots.
- Tikbalang shared Cointeach's group, so it moved to a new group (32123), now with its own pool.
- The 18 base-data NMs are set by UPDATE statements: re-run this file after reimporting `mob_groups.sql` or `mob_spawn_points.sql`.
- NMs that already had drops were then checked. Fixed: Melusine and Myradrosh (had shared generic lists, now 4811 and 4812), Zirnitra (generic amphiptere loot, now its own list 4813) and 12 rate or missing-item errors. Steal rows are unchanged.
- Balam-Quitz has no FFXIDB page, so only its items were checked against LandSandBoat.

## Stat and flag corrections (last section of the SQL file)

- Levels, HP/MP, models, jobs, attack delay, immunities, aggro flags, nameplate and entity flags set from LandSandBoat. Existing immunity bits are kept.
- Own rows instead of shared ones: Tikbalang (pool 7205, Tauri), Zirnitra (group 32124, pool 4915, loot 4813, spell list 403), Pallas (pool 7206). Cointeach, Greater_Amphiptere and the Upper Delkfutt's Tower Pallas are unchanged.
- Drumskull Zogdregg casts Stonega III (spell list 404). Its pool is still named Ashmaker_Gotblut; no other mob uses it.
- The untargetable entity flag (0x800) is cleared for Sarcopsylla and Zirnitra, although LandSandBoat sets it.
- These UPDATE statements also need re-running after reimporting the base `mob_*` tables.
- Becut has no LandSandBoat data, so its values remain estimates. LandSandBoat is the only reference here and is not proven to match retail.

The dropped Lyft and similar weapons have no `item_mods` rows.
