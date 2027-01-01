# Shadowreign [S] zones: what the sweeps did not cover

Read-only comparison of this branch (with both slices applied to temporary tables)
against LandSandBoat (LSB) 6760d0759d. Counts matched by name can be off where
the two projects spell a name differently. Nothing was live-tested.

## Present already (checked, no action)

- Zone lines: same count as LSB in all 26 zones.
- Weather: every zone has rows. Zone music matches (LSB also leaves day/night unset where DSP has 0).
- Logging, harvesting and mining points: [S] zones are wired in the DSP globals.

## Mobs

The slices add rows and positions. They did not add behaviour or loot.

| Gap | Count |
|---|---|
| Spawn rows in [S] zones after both slices | 8,479 (1,635 groups) |
| Mob groups added by the slices with no drop list | 605 of 630 |
| All [S] spawn rows with no drop list | 2,853 |
| Mob types with no DSP drops | 640 (122 of them NMs) |
| ...of those, LSB has drops | 47 names in 62 groups (4 NM names): now in `wotg_zone_sweep_drops.sql` |
| Mob types with no LSB template of the same name | 323 of 1,573 |
| LSB has steal / resists / immunities, not compared | 198 / 166 / 150 |
| LSB has a spell list, DSP has none | 7 |
| LSB mob scripts with no DSP file | 115 (17 longer than 12 code lines) |
| NM names spawning with no DSP mob script | 137 of 298 |
| NM pools with no skill list | 5 |
| Spawn rows at 0,0,0, not scripted spawn type | 213 (259 before the slices) |

Most missing drops have no LSB source, so they need captures or wiki data.
The longest missing scripts include Dee Zelko the Esoteric, Suu Xicu the Cantabile,
Draketrader Zlodgodd and Galarhigg.

## Zone behaviour

- Rampart gates: Batallia, Rolanberry (and Sauromugue) register trigger areas in LSB
  that open a gate for a mounted player. Ported to the three DSP Zone.lua files; not tested in game.
- Dark Ixion: LSB drives it from onGameHour in East Ronfaure, Batallia, Karugo-Narugo,
  Grauberg, Jugner, Rolanberry and West Sarutabaruta. DSP has no Dark Ixion script.
- Indescript Markings: LSB moves or toggles them on the game hour (Meriphataud, Vunkerl
  checked). DSP has the NPC scripts; whether its Zone.lua does the same is not checked.
- Chocobo digging: LSB has loot tables for 14 [S] zones; no [S] Zone.lua in DSP defines
  onChocoboDig.

## NPCs

- 24 LSB NPC script names have no DSP file: the 8 blocked in the port, plus doors and
  gates (`_2a5`, `_2j9`, `_2q6`, `_3t1`, `_3u3`, Corroded_Gate), `qm` points, and
  home-city campaign NPCs (Millard_IM, Red_Canyon, Eauvague/Miliart/Saphiriance TK).
- Default dialog: LSB lists 231 NPCs in DefaultActions.lua and 108 had no DSP script. 61 scripts were added
  (`gen_defaultdialog.py`); 25 entries could not be confirmed (see [DEFERRED.md](DEFERRED.md)). Having a
  file does not prove it plays the dialog.

## Quests and missions (largest gap)

- Crystal War quests: LSB has 47 quest files; DSP completes 16 of them. 31 missing,
  including the Her Memories series and the nation side quests.
- WotG missions: LSB has 54 mission files; DSP zone scripts only add or complete
  7 WotG mission ids.

## Also still open from earlier passes

Container positions and loot; unpositioned mob and NPC rows; level and position
differences; Campaign Ops (its own branch).

## Suggested order

1. Drop lists LSB already has: done (`wotg_zone_sweep_drops.sql`, not imported). Spawn rows with
   no drops go from 2,853 to 2,515; `wotg_zone_sweep_dropnames.sql` then adds loot for 18 more groups.
2. Rampart gates: done, untested. Default dialog is done where it could be confirmed.
3. Missing mob scripts and NM behaviour.
4. Chocobo digging tables.
5. Crystal War quests, then WotG missions: one slice per quest chain, with CSIDs
   checked against the client DATs.
6. Dark Ixion as its own project.

## NMs still without a drop list (checked 2026-12-31)

Wiki research result: see [LOOT_RESEARCH.md](LOOT_RESEARCH.md). No droplist SQL added (no rates published).

83 names. There is no further loot data to import for them.

| Group | Names | Note |
| --- | --- | --- |
| Voidwalker | 16 | The Voidwalker slice gives drop lists only to some NMs |
| Voidwatch | 17 | Loot comes from the Riftworn Pyxis, not `mob_droplist` |
| Mission or quest (Zeid, Migratory Hippogryph) | 2 | |
| Sandworm and other NMs | 48 | No rates found |

Sources checked:

- FFXIDB: 106 pages exist for these names and zones; every one lists zero drops.
- Mission toolkit wiki database: no usable rates for the last group. Bi'Gho Headtaker's page names Plantbane or
  Power Crossbow with no rate and no clear version of the NM. Kalos Eunomia's page lists items with empty rates.
