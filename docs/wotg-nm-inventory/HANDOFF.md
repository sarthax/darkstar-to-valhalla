# Tester handoff: WotG [S] hunt NMs

For a developer's bot running live tests. Goal: report what works and what does not.
Nothing on this branch has been run in game yet.

## Setup

1. Repository `https://github.com/sarthax/darkstar-to-valhalla`, branch `feature/wotg-hunt-nms`.
   Use your own checkout and a test database, never production.
2. Back up the database. The slice changes `mob_droplist`, `mob_groups`, `mob_pools`,
   `mob_skill_lists`, `mob_skills`, `mob_spawn_points`, `mob_spell_lists` and `nm_spawn_points`.
3. Import the slice on top of this branch's base SQL:

   ```
   mysql -u <user> -p <database> < sql/slices/wotg-hunt-nms/wotg_hunt_nms.sql
   ```

   If you later re-import any base `mob_*` table, run the slice again.
4. Restart the map server. The branch changes only Lua, SQL and docs, so no rebuild is needed.
5. Use a GM character (all commands below are permission 1). `!godmode` helps.

## Files to use

| File | Use |
|---|---|
| `nm_expected.csv` | Expected values for all 65 NMs: ids, position, spawn type, placeholders, level, HP, TP moves, spells, script effects, loot |
| `gaps.csv` | Known unknowns. Do not report these as new bugs; do report a value you can confirm |
| `test_results.csv` | **Fill this in and send it back** |
| `wotg_nm_review.xlsx` | The owner's review sheet, same data |

## Commands

| Command | Use |
|---|---|
| `!spawnmob <mobid>` | Force the NM to spawn |
| `!gotoentity <mobid>` | Warp to it (falls back to its spawn point) |
| `!despawnmob <mobid>` | Remove it |
| `!mobhere <mobid>` | Bring it to you if the spawn spot is bad |
| `!checknav <x> <y> <z>` | Check a position against the navmesh |
| `!getid` | Id of the targeted mob |
| `!mobskilldiag` | Pool, jobs, HP%, TP and skill list of the targeted mob |
| `!tp 3000` | With the mob targeted, force a TP move (repeat to see them all) |

## Test each NM

Fill each column with `OK`, `FAIL`, `Partial` or `N/A`.

| Column | Check |
|---|---|
| `spawns_check` | `!spawnmob` works and there is no map-server error |
| `name_model_check` | Name and model look right; it can be targeted |
| `position_check` | On the navmesh, reachable, not inside terrain (give the `!checknav` result) |
| `level_hp_check` | `/check` level is within the expected range; HP is plausible |
| `tp_moves_check` | Each listed move fires with an animation, a name and damage or an effect |
| `spells_check` | Casts the listed spells (`N/A` if none) |
| `behaviour_check` | Each effect in "Script effects" happens (add effects, auras, immunities) |
| `loot_check` | Listed items drop. Say how many kills; low rates cannot be judged from a few |
| `spawn_method_check` | See below |

For every `FAIL` or `Partial`, put in `evidence`: the map-server log line, what you saw, and the
command you ran. Watch the log for Lua errors on spawn, fight, death and despawn.

## Spawn method

- **Lottery** (`Placeholders` column): kill a placeholder until the NM spawns, kill the NM, and
  check that the placeholder comes back and the NM does not return during the cooldown.
  Chances are 5-10% and cooldowns are hours. To test faster, raise `chance` to 100 and lower
  `cooldown` in `scripts/globals/wotg_lottery.lua` on your test server only, and say you did.
  The cooldown is stored in `server_variables` as `[POP]<mobid>`.
- **Timed**: check it is up after a restart and returns after its respawn time.
- **Evening** (Lamina): check it only spawns 18:00-06:00 Vana'diel time.
- **Existing DSP script** (Ramponneau, Morille_Mortelle): check the old method still works.
- **Scripted** and **Lottery (no placeholder)**: no natural spawn exists yet. Mark `N/A`.

## Order of work

1. Smoke test all 65: spawn, position, model, level, one TP move, log errors.
2. The 23 added by this branch (`Origin` column), especially Becut and Hemodrosophila.
3. Lottery NMs: at least one per zone.
4. Behaviour and loot.

## Known not working (do not report as new)

- Scripted NMs have no spawn trigger; Hemodrosophila has no placeholder.
- Moves not ported: Call of the Moon, Aqua Fortis, Spiral Burst, Choke Breath, Fantod, Frog Song,
  Providence, Bloody Caress.
- Dyinyinga auras and step-back, Zirnitra draw-in, Familiar pet buffs, Kirtimukha's pet.
- Petrify, terror and plague immunity; Scitalis resist ranks; hunt registry kill tracking.
- Becut values and Hemodrosophila level are estimates.

## Report back

Return the filled `test_results.csv`, plus a short summary: what works, what fails (worst first),
and any value you confirmed for an entry in `gaps.csv` with its source. Do not include
credentials or personal information. Do not push fixes to this branch without the owner's OK.

## Before importing

Run this from the repository root, pointing at the config of the database you will import into.
Stop if it reports anything: a slice that deletes a drop list another mob uses destroys that loot.

```
py -3 tools/check_sql_id_collisions.py --file sql/slices/wotg-hunt-nms/wotg_hunt_nms.sql --db --conf conf/map_darkstar.conf
```

The first version of this slice used drop lists 4606-4650, which were already in use on a test
database. They are now 4769-4813. **A database that imported the first version cannot be repaired
by importing this one**: restore `mob_droplist` from a backup first.
