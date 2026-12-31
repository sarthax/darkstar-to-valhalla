# Wings of the Goddess hunt NMs

Definitions and positions only, from LandSandBoat. No drops, no behaviour Lua. Not yet tested in game.

`wotg_hunt_nms.sql` adds 22 NMs (20 new pools, 22 groups, 22 spawn rows) and positions Pallas,
Muq_Shabeel and Coquecigrue. It replaces the Stag Beetle at mob id 17113332 with Boll Weevil.
Becut is not included (LSB has no pool for it).

## Spawning
- Timed (spawns on its own): Boll_Weevil, Olgoi-Khorkhoi, Tiffenotte.
- Lottery (needs a placeholder script): the other spawntype 32 rows.
- Scripted (no spawn trigger yet): the spawntype 128 rows.

## Estimates and choices
- Hemodrosophila level 79-82 is borrowed from nearby Gnats (LSB has 0).
- Vasiliceratops keeps the position DSP already had.
- Ankabut uses the DSP Spider skill list (LSB's list points at a skill that is commented out).

## Test plan
1. Import the SQL, restart the map server.
2. In each zone, `!spawnmob <mobid>`: check model, name, level, position, TP moves and spells.
