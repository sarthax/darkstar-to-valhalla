# missions-cop-4 — CoP mid finishability (free files)

Fill-gaps only vs LSB `ee1f794`. Does **not** touch open CoP-3 owned files (`bcnm.lua`, Monberaux, `_0p0`, Cid, etc.).

## Fixes

| Area | Change |
|------|--------|
| Sacrarium Keremet | Stop wrongly advancing Secrets of Worship `PromathiaStatus` (Mariselle only) |
| Sacrarium qm2/4–7 | Grant `RELIQUIARIUM_KEY` at status 4 on the spawn drawer (not only other drawers); add `missions` require |
| Spire Holla/Dem/Mea | Mothercrystals leave CS when no other lights yet (param 1); remove debug `print` |
| Spire of Vahzl desires BCNM | Require own zone TextIDs (was Dem) |
| Attohwa Loose_Sand / Lioumere | Require `missions` for Road Forks |
| Bearclaw brothers | Require `keyitems` for `ZEPHYR_FAN` |
| Century of Hardship / Flames for the Dead | Advance Three Paths vars on CS finish, not leave |
| Hu'Xzoi `_iyb` | Require `missions` for Fate Decided |

## Known (owned by #123)

`bcnm.lua` Dem/Mea `[800]`/`[832]` duplicate keys drop `BELOW_THE_ARKS` entry — commented on #123.
