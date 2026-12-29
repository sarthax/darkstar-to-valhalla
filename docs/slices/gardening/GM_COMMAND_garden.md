# `!garden` — Mog House gardening debug command (DSP)

Permission 1. Usage: `!garden <action> {value} {slot} {container}`.

## Selection (sarthax#60 / GARD-09)

Omitted slot/container filters use the exact marker **`-1`** (Lua `nil` / missing args become `-1`). Any other negative value is rejected and changes nothing — `!garden clean 0 -2` must not wipe every pot.

| Args | Behaviour |
|---|---|
| (none) / `-1` | Every flowerpot in Mog Safe **and** Safe 2 |
| `{slot}` only | Pots in that slot across both Safes. **Mutating** actions fail closed if more than one Safe matches; pass `{container}` to disambiguate. Read-only `info` / `results` may still list both. |
| `{container}` only | Every pot in that Safe (`1` = Mog Safe, `9` = Mog Safe 2) |
| `{slot} {container}` | Exact `(container,slot)` identity |

Backward compatibility: a slot-only mutating command still works when exactly one Safe has a pot in that slot.

## Setup
1. Rebuild the map server and restart it (C++: `gardenDebug` Lua binding in `lua_baseentity.cpp`, logic in `gardenutils.cpp`).
2. Import the gardening table if you haven't yet: `py -3 tools/DBtool.py` (or import `sql/gardening_results.sql` directly; it DROP/CREATEs the table).
3. Stand inside your Mog House with a pot placed in the Mog Safe or Safe 2. Pots only grow there.

## Actions
| Action | Effect |
|---|---|
| `info` | Lists plant, stage, crystals, strength, dried and examined flags, and time to the next stage (read-only) |
| `plant 1-8` | Empties the pot and sows that type: fruit, herb, grain, vegetable, cactus, tree cuttings, tree saplings, wildgrass |
| `stage 1-11` | Jumps to that stage (10 is mature, 11 is wilted) |
| `grow [n]` | Advances n stages using the normal growth logic |
| `mature` / `wilt` | Jumps to the harvestable stage, or to wilted |
| `ready` | Makes the current stage due now, so the next tick advances it |
| `crystal1 0-8` / `crystal2 0-8` | Sets the first or second (tree) crystal element |
| `strength 0-31` | Sets the plant's hidden strength |
| `dry 0\|1` / `examined 0\|1` | Sets those flags |
| `results` | Shows what a harvest would give right now; it is a random roll (read-only) |
| `clean` | Empties the pot |

Every **mutating** change is saved to the database and re-sent to the client. Selection / identity failures happen before any write.

## Quick test run
```
!garden plant 1
!garden grow 3
!garden crystal1 6
!garden mature
!garden results
```
Then harvest from the pot normally to test the real harvest path.

Ambiguity check (two pots in the same slot, one per Safe):
```
!garden info 0 3          # lists both
!garden mature 0 3        # refuses: ambiguous slot
!garden mature 0 3 1      # mutates Mog Safe only
!garden mature 0 3 9      # mutates Mog Safe 2 only
```

## Offline tests
```
bash tools/tests/garden-debug-guard/run_cpp_tests.sh
# or: py -3 tools/tests/garden-debug-guard/test_selection.py   # builds/runs the same C++ harness
```
These compile `garden_debug_select.h` (the real selection guard), including negative-filter rejection, ambiguous refusal with pots unchanged, and failed precondition.

## Caveats
- `grow` goes through the same code a crystal feed uses, so growing past a crystal stage skips the feed.
- The client may not redraw the pot model until you zone or re-enter the Mog House.
- Basic message ids 256-258 for the examine messages are still unverified against DSP's client.
- Tested in-game 2026-10-05: full plant -> feed -> mature -> harvest flow works. Not every pot/seed/crystal combination tested. The two-Safe slot guard is covered by offline selection tests; live GARD-09 still needs operator authorization.

## Where the code lives
`gardenutils.cpp` (`DebugCommand`, `SelectDebugTargets`), `lua_baseentity.cpp` (`gardenDebug` binding), `scripts/commands/garden.lua`.
