# missions-rotz-2 — Rise of the Zilart early/mid finishability

Fill-gaps only vs LSB `ee1f794`. Does not rewrite Valhalla ladders.

## Scope

Early/mid RotZ blockers not covered by closed `feat/missions-rotz-1` (Chamber
pedestals / Ark Angels / Horutoto Jacks / late Uggalepih / Boyahda / Apururu).

Skips open-PR files (`Jakoh_Wahcondalo` on #15, `RoMaeve/Zone` on Bastok-2, etc.).

## Changes

| File | Fix |
|------|-----|
| `Norg/Zone.lua` | Parenthesize Awakening CS gate — bare `or ZilartStatus==2` corrupted ZM8/ZM12 |
| `Norg/npcs/_700.lua` | Remove live `printf` debug in onEventFinish |
| `Chamber_of_Oracles/bcnms/through_the_quicksand_caves.lua` | Correct zone/TextIDs (was Sacrificial_Chamber / Qu'Bia comment) |

## Notes

- `feat/missions-rotz-1` also had the Norg Awakening paren fix but that PR is closed/unmerged; re-applied here so main is not left broken for Mithra-status-2 / RoMaeve players entering Norg.
- Kazham Chieftainess completion remains on `Jakoh_Wahcondalo.lua` (owned by open #15).
