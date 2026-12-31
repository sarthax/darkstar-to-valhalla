# WotG [S] NM inventory and review (2026-12-31)

| File | Contents |
|---|---|
| `wotg_nm_review.xlsx` | Review sheet: NMs, Loot, TP_Moves, Gaps, Other_Named_Missing. Fill the yellow cells |
| `HANDOFF.md` | Instructions for a live tester |
| `nm_expected.csv` | The 65 hunt NMs as they should be after the slice |
| `gaps.csv` | Unknown, unconfirmed and missing items |
| `test_results.csv` | Blank results table for the tester |
| `all_named_mobs_inventory.csv` | The first sweep of all named mobs, **taken before any porting** (its status column is historical) |

Values come from the database with `sql/slices/wotg-hunt-nms/wotg_hunt_nms.sql` applied to temporary
tables, plus the Lua on this branch. Nothing has been imported or tested in game.

## Discord captures that may help (name match only)

| NM | Capture |
|---|---|
| Olgoi-Khorkhoi | Video, 2021-01-07 |
| Peaseblossom | Video, 2021-01-07 |
| Tethra (also matches Ethniu) | "Mechanics and kill" video and packet link, 2021-06-11 |
| Scylla | Ruszor TP-move packet zip, 2022-04-24 (relevance not checked) |

## Not covered

Other named mobs still missing (sheet `Other_Named_Missing`) are mostly Campaign units and belong
with the parked Campaign work. Name matching there is less reliable.
