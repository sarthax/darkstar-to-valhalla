# Slice: missions-toau-3

ToAU missions 1–47 finishability pack vs LSB `ee1f794`, seeded from ToAU remaining-gaps inventory.
Avoids toau-1/2 owned hub files (Whitegate Zone / Naja / Imperial / Alzadaal north Runic / Arrapago prevalence).

## Fixes

| # | Item |
|---|------|
| 1 | Caedarva Mire Zone `require missions` (Shades CS 21) |
| 2 | Immortal Sentries package NPCs +150 imperial_standing |
| 3 | Abquhbah CS 3106 SeenAbquhbah for Sweets |
| 4 | Lost Kingdom CS 9 deletes VIAL_OF_SPECTRAL_SCENT |
| 5–7 | missions require on Alzadaal `19`, Shield, Puppet BCNMs |
| 8 | Wajaom `onEventUpdate` for Unraveling 11/21 |
| 13 | `_1e1` door no longer blocks Path of Darkness re-entry |
| 14–15 | quiet printf in Nyzul Path/Nashmeira instances |
| 16 | Legacy BCNM resets AhtUrganStatus |

## Integration notes

- Whitegate region CS **3092** (Sweets) should also require `SeenAbquhbah==1` when toau-1 Zone is merged.
- Pherimociel 10098 / TOAUM40 timer owned by CoP-2 / toau-2 — not retouched here.
