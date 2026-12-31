# Porting content from LandSandBoat (LSB) to DSP

For people and bots. Use it whenever you bring anything over from LSB: NMs, mobs, NPCs, quests, items, zones or systems.
`AGENTS.md` (branch rules, never invent an id) still applies. Cloud workers with no client DATs or database: do the
steps you can, and mark the rest `TODO(ID needs Claude lookup)` or put them in the PR's Local test checklist.

**How to use it:** copy the manifest (section 13) into `docs/slices/<name>/MANIFEST.md`, then work down the sections.
Every item ends as **Done**, **Not needed** (say why) or **Blocked** (say on what). Nothing is left unmarked.

## 1. Scope before writing anything

- [ ] List what you are bringing over, one row per thing (mob, NPC, quest, item).
- [ ] Check what DSP **already has**: SQL rows, scripts, enums, globals, other branches. Do not overwrite working content because LSB differs.
- [ ] Read the LSB source for each row. Is it real code or a stub? A stub means the behaviour must be researched, not ported.
- [ ] Is it era-appropriate, and does our client have it? Newer retail content (Apex/Locus mobs, Voracious Resurgence NMs) is left out.
- [ ] Follow the dependency chain (section 2) until it stops, then agree the size with the owner before porting.

## 2. Dependency chain: one thing pulls in many

Walk each row that applies. Each thing you add goes back through this table.

| You add | Then also check |
|---|---|
| Mob / NM | pool, family, group, spawn point, level range, HP/MP, jobs, model, mods (family/pool/spawn), immunities, resistances, drop list, skill list, spell list, script, spawn method |
| Spawn method | placeholders and lottery, timed respawn, `nm_spawn_points`, trade or `???` pop, key item gate, weather/time condition |
| Drop or reward item | `item_basic`, then `item_weapon` / `item_armor` / `item_usable` / `item_furnishing` / `item_puppet` |
| Item with stats | `item_mods`, `item_latents`, `item_mods_pet`; on-use or equip script in `scripts/globals/items/` |
| Item with an effect | status effect script, effect and mod enums (Lua and C++), icon the client can show |
| Scroll or ability item | the spell or ability itself |
| Crafting material or product | `synth_recipes`, guild shop or guild points, the other ingredients and where they come from |
| Quest or trade item | the NPC that takes it, quest or mission entry, key item, reward, fame, title, events |
| Mob TP move | `mob_skills`, `mob_skill_lists`, `scripts/globals/mobskills/<name>.lua`, animation id |
| Spell | spell list row, `spell_list` entry, `scripts/globals/spells/`, job and level |
| Pet or summon | pet data, its spawn rows, its skills |
| NPC | `npc_list` row, script file, `TextIDs` entries, shop stock, events, destination zones |
| Teleport or unlock | the variable or key item it sets, **and whatever reads it** |
| Script call | does the Lua binding exist in C++? Do the globals and enums it uses exist? |

- [ ] Anything that needs a whole system DSP lacks (hunt registry, seasonal events, an instance, campaign) is **Blocked**. Record it; do not fake it.

## 3. LSB to DSP code differences

LSB code does not run here as written.

- [ ] `xi.*` tables and `entity.onTrigger = function` become DSP globals: `function onTrigger(player,npc)`.
- [ ] Zone ids and text come from `require("scripts/zones/<Zone>/TextIDs")`, after clearing `package.loaded` for it. Bare names can hold another zone's value. `zones[...]` does not exist.
- [ ] Every method you call is registered in `src/map/lua/lua_baseentity.cpp` (`LUNAR_DECLARE_METHOD`). A missing one can fail silently (`getAnimationSub` is nil; use `AnimationSub()`).
- [ ] Every enum or constant resolves in `scripts/globals/` (status, keyitems, quests, missions, titles, zone). A nil constant is silent.
- [ ] A new enum must match the C++ header (`modifier.h`, `status_effect.h`) and ship with any C++ change on the same branch.
- [ ] Hook names are ones `src/map/luautils.cpp` actually calls.
- [ ] Script file name equals the `npc_list` or mob `name` exactly, or it is never run.
- [ ] Copy the option and parameter logic of events from LSB, then compare with a working DSP sibling in the same zone.
- [ ] No existing DSP script or global is replaced without reading what already uses it.

## 4. IDs: never trust a number from LSB

The client we ship is fixed. Its DATs are the authority. LSB targets a newer client.

- [ ] Pull the zone fresh: `py -3 D:\Claude\FFXI-Tools\mission_toolkit.py <zone>` (entities, dialog, events).
- [ ] **Entity id:** the DAT slot at that id has the same name. If one is off, check the whole table.
- [ ] **Text id:** find it by the English text, not the number. Offsets differ between ranges of the same zone.
- [ ] **Event (csid):** exists on that entity in that zone's event data. Csids are per zone.
- [ ] **Event arguments:** match a capture or a working sibling. Two calls to one csid use the same count.
- [ ] **Item and key item ids:** match by name. Key items drift heavily between servers.
- [ ] **Model / look, animation, music ids:** confirm the client has them.
- [ ] Quest, mission and title ids match DSP's enums.
- [ ] A captured id may be from a newer client. A mismatch with a working id is a question, not a fix.
- [ ] No source means no id. Mark it unknown.

## 5. Collisions

- [ ] New `mob_pools`, `mob_groups`, `mob_droplist` ids: `py -3 tools/check_sql_id_collisions.py --file <sql> --db` (checks every branch).
- [ ] Skill list, spell list, spell, ability and effect ids are free too. Do not add moves to a shared stock list.
- [ ] No mob and NPC share a numeric id.
- [ ] Entity ids encode the zone in bits 12-23; the low part stays below `0x400`.
- [ ] If any id **moves**, update every reference: Lua (literal and `base+offset`), `instance_entities`, `nm_spawn_points`, `treasure_spawn_points`, elevators, transport, zonelines.

## 6. Positions, visibility and state

- [ ] List every row at `0,0,0`. Decide which it is: placed by script (correct, keep hidden), unknown (record the gap) or a bug. Instanced mobs at `0,0,0` never load.
- [ ] Positions come from LSB matched by zone **and name**, or a capture. Never invent one.
- [ ] Y is inverted: a bigger `pos_y` is lower.
- [ ] `!checknav x y z` on the live server for every new position.
- [ ] `status`: visible, hidden or cutscene-only is what the content needs.
- [ ] `entityFlags`: `0x800` makes it untargetable; `0x008` hides the name.
- [ ] Name flags, animation and animationsub look right for the model (doors, chests, props).
- [ ] Blank-named DAT rows are props. Do not delete or rename them.

## 7. Mob correctness

"It spawns" is not enough.

- [ ] Level min and max (a common miss), HP/MP override, jobs (a caster needs a mage job for MP).
- [ ] Model, size, melee reach, speed.
- [ ] Aggro, link, detection, roam, leash and despawn behaviour, claim rules.
- [ ] Immunities, resistances, family and pool mods.
- [ ] Spawn type, respawn timer, placeholders, lottery chance and window.
- [ ] Every group points at an existing pool; every pool points at existing skill and spell lists. A missing pool means the mob silently does not exist.
- [ ] Gil, steal and drop rates have a source.

## 8. SQL

- [ ] Slice SQL goes in `sql/slices/<name>/`, safe to run twice.
- [ ] Delete only the exact ids the file inserts. No wide `BETWEEN`.
- [ ] Column counts checked by script, not by eye.
- [ ] State the import command, what tables it changes, and whether a restart or rebuild is needed.
- [ ] Editing `sql/*.sql` changes nothing live. Re-importing a base table means re-running the slice.
- [ ] Back up before changing a live database; the tables are MyISAM and do not roll back.

## 9. Sources for what LSB does not have

Check all of them before calling a value unknown, and tag each value with its source.

1. Retail captures (`assault_captures`, `D:\Claude\Playthrough Captures`, the Discord scrape).
2. Client DATs.
3. BG wiki (`FFXI-Tools\wiki_lookup.py`) and its forum.
4. FFXIclopedia.
5. wikiwiki.jp (Japanese, often the most detailed per NM).

Wikis are reference, not proof. Record conflicts. A design guess is labelled as a guess.

## 10. Check before handing over

- [ ] Every changed Lua file passes a syntax check.
- [ ] Every new name resolves: constants, bindings, script files, item ids, table references.
- [ ] Apply the SQL to temporary tables, twice; row counts are as expected, no orphan groups.
- [ ] `check_sql_id_collisions.py`, `check_npc_ids.py`, `check_mob_ids.py` show nothing new.
- [ ] Counts you report come from a query or script you ran, not from memory.

## 11. Live test

- [ ] Write a tester handoff with exact commands and expected values (see `docs/wotg-nm-inventory/HANDOFF.md` on `feature/wotg-hunt-nms`).
- [ ] Watch the map-server log: `No Valid Function`, `Mob doesn't exist`, Lua errors.
- [ ] Some failures log nothing (missing hook, nil constant): test each behaviour, not just the spawn.

## 12. Report

State separately: **ported**, **partial** (what is missing), **blocked** (on what), **not verified**, and follow-on
work the port created (new items, recipes, NPCs, systems). Never call something tested that was only read.

## 13. Manifest template

```markdown
# <slice name> manifest
LSB commit: <hash>   DSP base: <branch/commit>

| Thing | Type | Pulled in by | Status (Done/Not needed/Blocked/Todo) | Id source | Notes |
|---|---|---|---|---|---|

## Unknowns (value, where to look)
## Follow-on work created
## SQL to import, in order
## Live test checklist
```

## Keeping this current

When a port hits a new pitfall, add one line to the matching section in the same branch.
