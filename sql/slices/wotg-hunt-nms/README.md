# Wings of the Goddess hunt NMs

Definitions and positions only, from LandSandBoat. No drops, no behaviour Lua. Not yet tested in game.

`wotg_hunt_nms.sql` adds 22 NMs (20 new pools, 22 groups, 22 spawn rows) and positions Pallas,
Muq_Shabeel and Coquecigrue. It replaces the Stag Beetle at mob id 17113332 with Boll Weevil.
Becut is not included (LSB has no pool for it).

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

## Behaviour still to do
- Death-only stubs in LSB: Vulkodlac, Ankabut, Peaseblossom, Hemodrosophila, Came-cruse, Scylla,
  Prince_Orobas, Ethniu, Tethra.
- Plain DSP Lua: add effects (Boll_Weevil, Demoiselle, Centipedal, GrandGoule,
  Erle, Dyinyinga), stat mods, Tiffenotte/Boll_Weevil/Olgoi respawn windows.
- Engine work: Dyinyinga's step-back distance has no DSP mob mod; its aura on a mob is untested.
- Immunities: petrify, terror and plague are not expressible in the pool column.
- Missing TP move scripts: Gnole (nox_blast and four others; Voirloup, Vulkodlac), Ruszor (Scylla).
- DSP has no hunt registry kill tracking.

## Becut (added after the first 22)

- Lottery from the Gigas Pelters 17334352 and 17334353 (10%, 1 hour). Shock Spikes, Enblizzard, Moribund Hack.
- From the user: position G/H-10 upper level, placeholders, traits, move. From BG-Wiki: family and the two Aptant drops.
- Estimates to check in game: level 83, HP 10000, damage x1.5, drop rates 15%, lottery timing, spawn point, Moribund Hack animation 2111, AoE radius, red-health floor 20%.
- Moribund Hack is also on Pantagruel's move list, so it gains the move too.
- Skill list ids are 1190-1194. 1160-1163 (used earlier) belong to Voidwatch NMs.
