# WotG [S] zone sweep: dry run (2026-12-31)

Nothing was changed. All 26 `[S]` zones, compared three ways:

- **DSP**: the local database, plus the hunt NM slice applied to temporary tables only.
- **Client**: entity names extracted from `C:\ValhallaXI`. These decide which name belongs to which id.
- **LandSandBoat** (`6760d0759d`): positions, levels and templates.

## What it found

| | Count | Notes |
|---|---:|---|
| Mobs to add, with a position | 403 | Mostly fixed spawns in zones DSP barely covers |
| Mobs to add, no position | 2,814 | Name matches the client; LSB places them by script or not at all |
| Empty DSP mob rows that LSB can position | 1,485 | Row exists but has no `mob_groups` entry, so it never spawns |
| Empty DSP mob rows with no LSB position | 4,117 | Same, but nothing to fill the position from |
| NPCs to add, with a position | 87 | |
| NPCs to add, no position | 503 | |
| Positions to fill on existing rows | 63 mob, 33 NPC | |
| Positions that differ by more than 2 units | 45 mob, 157 NPC | Needs `!checknav` or a capture |
| Level ranges that differ | 2,975 | Mostly by 1 to 3 levels; neither side is verified |
| Conflicts (do not import) | 388 | 275 are Crawlers' Nest [S] content newer than this client |
| **Renames or id moves** | **0** | DSP ids already match the client |

## Ids: no shift needed

The 2026-10-12 campaign assessment recorded DSP `[S]` NPC ids as one below captured ids. The reason is that LSB (and, on that evidence, retail) has one more entity than this client, just after each zone's mob block. DSP matches the client. LSB NPC ids must be translated by name before import, which `sweep.py` does (column `lsb_id` keeps the original).

This holds for the client in `C:\ValhallaXI`. It would need rechecking if players use a different client version.

## Limits

- A position or level from LSB is not verified against this server's navmesh or a capture.
- 72 mobs to add have no matching `mob_pools` name in DSP and would need a new pool.
- Drops, spells, skill lists and Lua behaviour were not compared.
- NPC scripts and dialog were not compared; adding an NPC row does not make it do anything.
- The DSP side is the local database, which can differ from `sql/*.sql`.

## Files

- `wotg_zone_sweep.xlsx`: counts by zone and action, then every row on the Mobs and NPCs sheets.
- `BY_ZONE.md`: one line per zone.
- `mob_changes.csv`, `npc_changes.csv`: the same rows as plain text.
- `sweep.py`: reruns the report. It needs the local database, the client extracts and an LSB clone.

## Suggested order

1. Import what is ready: the 403 mobs and 87 NPCs with positions.
2. Fill the 1,485 empty rows that LSB can position.
3. Leave the unpositioned rows until a script or a capture places them. Campaign battle units are likely among these.
