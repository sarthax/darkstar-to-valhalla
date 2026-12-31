# The 388 conflicts, checked

Result: nothing to change in the import SQL. Each is LandSandBoat content this client cannot hold, a placeholder, or
something DSP or the slice already has.

## Mobs (192)

| Count | What | Action |
|---|---|---|
| 187 | `Apex_*` and `Locus_*` mobs in Crawlers' Nest [S]. No such name in this client's DAT files. | Leave out |
| 5 | Eldieme Necropolis [S]: `Enkelados_Eldieme`, `Sharpshot_Luttdrutt`, `SaJho_Shieldbreaker`, `Gigass_Stalking_Sapling` (2). No matching client name. Sharpshot Luttdrutt and SaJho Shieldbreaker look to be from The Voracious Resurgence (2020-2023), newer than this client ([mission list](https://ffxiclopedia.fandom.com/wiki/Category:The_Voracious_Resurgence_Missions), [Delkfutt the Great](https://ffxiclopedia.fandom.com/wiki/Delkfutt_the_Great)). | Leave out |

## NPCs (196)

| Count | What | Action |
|---|---|---|
| 63 | LandSandBoat has only a placeholder name (`blank`, `NPC[hex]`, `???`). | Nothing to import |
| 65 | The client has the name, and DSP already has its slots filled. | Already present |
| 34 | The client has the name on an open slot, but LandSandBoat gives no position, or the slot is already filled by the slice. | Nothing to import |
| 34 | Name not matched in the client (19 are `???` points). | Leave out |

No position was lost to slot matching: for every conflicting entry with a position whose name the client has, the
client's slot already has a position.

## Still open (not conflicts)

3,166 named client entities (mostly mobs and NPCs with no LandSandBoat position) have no row in DSP or the slice.
Containers and system objects among them are listed in `OBJECTS.md`. (An earlier version said 31: that count wrongly
treated entries with no position as present.)

The 9 mobs skipped because DSP uses the id for an NPC stay as NPCs. Seven are allies or bosses (for example Zeid and
Klara) to revisit when their battle is scripted; the other two (`Locus_Worker_Lugcrawler`,
`Gigass_Stalking_Sapling`) are bad matches.
