# Chocobo digging

Branch: `feature/chocobo-digging`, cut from `main`. Scoping only, no code yet.

## How it is built today

- DSP: `scripts/globals/chocobo_digging.lua` holds the logic. 26 zones each keep their own
  `itemMap` of `{ itemid, abundance, requirement }` and an `onChocoboDig` in `Zone.lua`.
- LSB: one central `scripts/globals/hobbies/chocobo_digging/data.lua` plus `logic.lua`.
  Each zone has up to four layers: TREASURE, REGULAR, BURROW, BORE.

## Problems seen in the DSP logic (read from code, not tested)

- The zone-entry delay in `canDig` is effectively never enforced; the dig delay goes negative with rank.
- The zone dig counter writes `...ITEMS` and reads `..._ITEMS`, and `chocoboDig` never calls it.
- `SkillRank` is used in the ore condition but not defined in `chocoboDig`.
- No reset of the player dig count was found.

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
