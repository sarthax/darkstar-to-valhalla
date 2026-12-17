# Spectator playback: retail-client acceptance (event 210 probe)

**Status: not run on a retail client.** The probe plays one fixed, synthetic race. It is not connected to the recurring
races and is off unless both variables below are set.

## Safety

- Use a disposable server stack with its own database, and a new test character on it. Never a production server or database.
- The probe needs `DSP_CHOC_PLAYBACK_ONCE=1` and `DSP_CHOC_PLAYBACK_CHAR=<that character's id>` in the map server's
  environment, GM level 1 or more, and the character idle in the Circuit grandstand.
- It runs once per map process. It writes nothing to the character; option 17 (payout) gets no reply.
- A retail client uses the standard login ports. If a live server on the same machine holds them, its owner must stop it
  first, or use another machine.

## Recovery when the client is stuck (rehearsed headlessly by `live_playback.py`)

1. Close the game client. Do not try another zone or command.
2. Stop the disposable map server and start it again **without** the two variables. This discards the event state.
3. Wait for the login session to expire (about 100 s), then log in.
4. If the character still cannot move, delete the test character and database. Nothing on them matters.

## Procedure

1. Start the disposable stack. Create the character, set its GM level in that database, log out, note its `charid`.
2. Restart the map server with both variables. Log in; `!pos -65 -14.5 -120 70`; check you can move.
3. Note inventory and gil. Start screen recording and a 240 s timer.
4. Type `!chocoboplayback` once.
5. Watch, then fill in the table. At 240 s, or at any stall, use the recovery steps.
6. Keep the recording and the map log (`[ChocoboPlayback]` lines).

| # | Observation | Pass | Fail |
|---|---|---|---|
| 1 | The race cutscene starts | scene loads | nothing, black screen or crash |
| 2 | Eight chocobos with names are drawn on the track | yes | missing or garbled |
| 3 | They run and finish; first three lanes are 3, 2, 8 | yes | other order or no movement |
| 4 | The scene ends on its own or with the normal cancel | control returns | stuck at 240 s |
| 5 | Afterwards: movement, menus and chat work | all work | any does not |
| 6 | Inventory and gil unchanged | yes | changed |
| 7 | Map log shows options 5, 274, 530, then End | yes | an "unsupported callback" line (record it) |

Acceptance needs 1-6 to pass. A failure in 7 names the next server change.

## What playback still needs after a pass

Feed packet 0x069 from the stored field and result of the race starting now, send event 210 to grandstand players at the
start time (LandSandBoat `broadcast.lua`), and decide the payout reply with betting. None of that is built.
