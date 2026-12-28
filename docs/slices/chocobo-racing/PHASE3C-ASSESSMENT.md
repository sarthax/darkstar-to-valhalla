# Chocobucks and remaining Circuit functions: what upstream actually has (issue #87, phase 3C)

Checked against LandSandBoat `5f77448970` (`scripts/globals/hobbies/chocobo_racing`, zone NPC scripts) on 2026-12-16.

| Function | Upstream state | Here |
|---|---|---|
| Chocobuck exchange NPCs (Palabelle, Gavoroi, Toppi-Meppi) | **Stub.** `chocobucks.lua` starts the event with one parameter (0) and has empty update and finish handlers: no items, no exchange, no rewards. | Not ported. Porting an empty stub would present behavior that does not exist. Needs: the real client event bodies for the three exchange events (876, 552, and the Windurst id), the exchange table, and a retail capture. |
| Grandstand entrance / exit (`stands.lua`) | Implemented: events 261+index and 327+index, pass key item or 50 gil admission, `noPosUpdate` local var. | Not ported. It depends on the grandstand pass key item (client id for this server not verified), the `noPosUpdate` client-position mechanism (no equivalent in this server), and the entrance NPC ids and event bodies, which were not extracted. Needs: key item verified in `ROM/175/35.DAT`, entrance event bytes, and a retail walk-through. |
| Gates and teleport pads (`pads.lua`) | Implemented with trigger areas in the five city zones and five inner pads; events 249-257 and 248+gate*2. | Not ported. It needs trigger areas in five other zones (San d'Oria, Bastok, Windurst, Jeuno, Whitegate), and Circuit zone-in handling. Needs: those zone entry points, the event bodies, and a retail walk-through. |
| Remaining announcements | Registration open/close (signups), team standings (ticks 625/631). | Betting open/closing are done. Registration and standings depend on player-owned racing, which is a separate project (see below). |
| Player-owned racing (signups, entrant registration, team standings) | Present upstream but not reviewed here. | **Kept separate.** Not part of the recurring-race card. |

Nothing above was invented. Where this server's behavior will differ from retail (for example the plain chat line for a refund), the
docs say so.
