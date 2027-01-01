# Chocobo digging

Branch: `feature/chocobo-digging`, cut from `main`. Slice 1 is written and passes an offline simulation and a headless live run (see below); the Gysahl Greens packet path is not tested.

## How it was built before this branch

- DSP: `scripts/globals/chocobo_digging.lua` holds the logic. 26 zones each keep their own
  `itemMap` of `{ itemid, abundance, requirement }` and an `onChocoboDig` in `Zone.lua`.
- LSB: one central `scripts/globals/hobbies/chocobo_digging/data.lua` plus `logic.lua`.
  Each zone has up to four layers: TREASURE, REGULAR, BURROW, BORE.

## Problems seen in the old DSP logic (read from code, not tested)

- The zone-entry delay in `canDig` is effectively never enforced; the dig delay goes negative with rank.
- The zone dig counter writes `...ITEMS` and reads `..._ITEMS`, and `chocoboDig` never calls it.
- `SkillRank` is used in the ore condition but not defined in `chocoboDig`.
- No reset of the player dig count was found.

## Where slice 1 stopped

Done:
- `chocobo_digging_data.lua` (generated, 649 entries, 26 zones) replaces the per-zone tables.
- `chocobo_digging.lua` rewritten: zone and dig delays, 100 finds per Japanese day, must move
  5 yalms, moon, weather crystals and clusters, day rocks and ores, dig skill.
- Carpenters Landing was missing its two digging message ids; added.
- Dig skill is stored in char var `[DIG]Skill` (tenths). `char_skills` does not restore the
  working value for skill 59 after relog, so only the rank is mirrored there.

Headless live run (2027-01-01, West Sarutabaruta, through a temporary GM command that calls
the zone's `onChocoboDig`):
- Found and fixed: the zone delay never applied, because the server clears local vars right
  after `onZoneIn`. `[DIG]ZoneInTime` is now a char var.
- Passed: wait right after zoning, dig after a minute, wait right after a dig, finds,
  100-find daily limit, skill-up (99 to 111) with rank 1 mirrored to `char_skills`, and
  skill, rank and count surviving a relog. Find rate was 45 of 300 digs with the move check reset.

Still to check with a real client (Gysahl Greens on a chocobo):
- Greens are consumed and the dig animation plays.
- Messages read correctly (include Carpenters Landing).
- Digging twice on one spot finds nothing.

Not ported: personal-chocobo abilities (burrow, bore, treasure finder, stats), Egg Helm and
the skill-up chat message.

Re-run: `py gen_data.py <lsb> <dsp>`, `py test_digging.py <dsp> <lua51_64.dll>`.
`convert_zones.py` was a one-off.

## Proposed slices

1. Port the LSB central table and logic for the zones DSP already digs in. Drop the per-zone tables.
   Check every item name against `item_basic` and every message id against the client DATs.
2. Fatigue with a daily reset, cooldowns, moon, weather crystals, day rocks, ores, dig skill.
3. Raised chocobo: burrow, bore, treasure finder, endurance, discernment, receptivity.
4. `[S]` zones: LSB has BURROW and BORE data only, and lists them as disabled.

## Ties to raising and racing

- Raising (in `main`) already stores the registered chocobo's abilities and stats
  (`getChocoboUserData`) and has the burrow and bore stories. The whistle mounts with
  subpower 0x40, which digging can use to tell a personal chocobo from a rental.
- `feature/chocobo-raising-core` and `feature/chocobo-racing` hold commits that are not in `main`.
  Check them before editing shared files such as `chocobo_raising.lua`.
- Digging needs nothing from racing.

## Zones LSB has not filled

Uleguerand Range, Attohwa Chasm, Lufaise Meadows, Misareaux Coast, Caedarva Mire, Beaucedine,
Xarcabard, Cape Teriggan, Qufim, Behemoth's Dominion, Valley of Sorrows and the Adoulin zones
are commented out of LSB's zone list.
