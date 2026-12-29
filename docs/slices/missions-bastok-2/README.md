# Slice: missions-bastok-2

Bastok mid-rank finishability vs LSB `ee1f794`, additive on `main`.
Excludes files owned by open `feat/missions-bastok-1` (#189) and `Cid.lua` (open CoP-3 #123).

## Fixes in this pack

| Mission | Change |
|---------|--------|
| 1-2 Geological Survey | Blue→Red Acidity Tester on geyser CS 10/11/12 finish (not bare region enter) |
| 3-1 Four Musketeers | Pashhow CS 10 only while `MissionStatus > 1 and < 22` |
| 3-2 Forsaken Mines | `Blind_Moby` IDLE_DESPAWN 300s |
| 5-1 Darkness Rising | Naji finish parenthesize `(csid == 0x02d0 and option == 0) or csid == 0x02d1` |
| 6-2 Pirate's Cove | Magma/Salamander IDLE_DESPAWN 180s; qm4 spawn Salamander then claim Magma |
| 7-1 Final Image | RoMaeve qm2 (`17277207`) relocates on init + hours 0/6/12/18 |
| 7-2 On My Way | Karst CS `0x02fe` passes `needsToDeliver` when letter still owed to Gumbah |

## Deferred (file owned elsewhere)

- Cid Crystal Line `hasItemQty(613,1)` and Final Image `REINFORCED_CERMET` gate — `Metalworks/npcs/Cid.lua` owned by CoP-3 (#123)
