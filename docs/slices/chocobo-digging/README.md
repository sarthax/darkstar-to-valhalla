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

Not ported: LSB's digging gear mods (rare ability, skill-up, fatigue bypass), Egg Helm, and the
greens-kept and skill-up chat messages (no verified text ids for the greens message).

## Slice 3: raised chocobo

Applies only on a Chocobo Whistle mount (mounted subpower 0x40). Ranks are `floor(value / 32)`.

| Stat or ability | Effect |
|---|---|
| Endurance | daily limit +`value / 2`, up to +100 |
| Receptivity | items with weight under 100 get +5% weight per rank |
| Discernment | `(rank - 1) * 5`% chance to get the Gysahl Greens back |
| Burrow, Bore | roll their own layer in addition to the regular one |
| Treasure Finder | rolls the regular layer again if nothing was found |

The server takes the greens before the script runs, so "keep greens" is an `addItem` refund.
It needs a free slot.

Headless live run (2027-01-01, West Sarutabaruta, real `registerChocobo` and whistle script,
item adds intercepted so the bag did not fill):

| Setup | Finds per 2000 digs | Burrow-only / Bore-only | Greens back | Daily limit |
|---|---|---|---|---|
| Rental | 159 | 0 / 0 | 0 | 100 |
| Raised, nothing registered | 121 | 0 / 0 | 0 | 100 |
| Endurance 200, discernment and receptivity 255, Burrow + Bore | 1126 | 272 / 660 | 598 | 200 |
| Treasure Finder | 227 | 0 / 0 | 0 | 100 |

Still to check with a real client: a dig with a whistle-summoned chocobo, two items from one
dig, and the greens refund showing in the bag.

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

## Slice 4: the other 32 zones (2027-01-01)

Digging now covers 58 zones. `add_zones.py` added the hook to every zone on the BG wiki digging
category that lacked it (12 present-day, 13 [S], 7 Adoulin).

- LSB leaves these zones off because it has no regular table for them ([S], Adoulin, Uleguerand,
  Attohwa, Lufaise, Misareaux: "enable them once their regular tables exist"). Regular tables
  here come from `bgwiki_regular.json`.
- Wiki rarity tiers are **estimates** as weights per 1000: VC 240, C 150, U 100, R 50, VR 10,
  SR 5. All have minimum rank 0. Skipped: Conquest Points and Elemental Ore (not items; ores
  have their own roll).
- The dig message ids come from the client DATs. The old 26 zones had stale ids (mostly 2 low,
  so the wrong lines were shown); they are fixed too.
- 20 zones did not allow chocobos. `zone_flags.sql` sets `MISC_CHOCOBO`, which also allows
  riding and mounts there. Run it against the live database and restart the map server.
- Not tested in game.
