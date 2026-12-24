# Chocobo Circuit grounds (zone 70)

Officials, food stands, gates, telepads, stand spectators and pre-race cheers around the racing service.
Behaviour and positions come from retail captures 829-846, ported in part from LandSandBoat.

## Setup

1. Build the map server (`lua_baseentity.cpp` keeps decimal path points; `zone_entities.cpp` respawns
   hidden NPCs properly).
2. Import `sql/slices/chocobo-racing/004_circuit_npcs.sql`, then restart the map server.

`CYCLE_SECONDS` in `spectators.lua` is the spectator timetable: 3600 is retail, smaller is for testing.

## Checked in game (2026-12-24, test server)

Race playback, betting, a losing ticket, a winning payout (the ticket's pair was edited to a winner for
this), officials' dialog by nation, telepads and gates, paddock, spectators walking and being talked to.

## Known limits

- A rainy race is shown to viewers as dry, because the client's rain stayed on until zoning. The race
  simulation and betting boards still use the real weather.
- Betting with two characters at once, and disconnecting or zoning mid-purchase, are not checked in game.
- Not every NPC in the zone was talked to.
- Not built: owner registration and racing (needs chocobo raising), synergy, Bonanza.
