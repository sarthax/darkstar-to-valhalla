# Chocobo Racing event 210 — runtime admission HOLD

Event-only initiation is not qualified: it removes the download completion the upstream client contract expects. A full exchange should use upstream ordering and must not wait for option 5 before sending frames. This closes the sequence design question, but does not establish a bounded recovery on `30191204_1`. No native command, diagnostic callback, transport binding, or executable candidate was added.

## Exact source sequence

Sources at LSB `0e8e276fd77cb84387d2706c7b8729290aa57edc`: `scripts/globals/hobbies/chocobo_racing/broadcast.lua`, `scripts/zones/Chocobo_Circuit/Zone.lua`, `src/map/lua/lua_base_entity.cpp` (`StartEventHelper`, `sendChocoboRace`), `src/map/entities/char_entity.cpp` (`queueEvent`, `tryStartNextEvent`, `endCurrentEvent`), `src/map/packets/s2c/0x034_eventnum.cpp`, `src/map/packets/c2s/0x05b_eventend.cpp` and `src/map/packets/s2c/0x052_eventucoff.h`. Packet offsets and fixture generation are in [packet preparation](README.md) and [serializer qualification](PLAYBACK-POC.md).

```text
LSB map server                                         Client
  idle grandstand spectator; prepare one race result
  startEvent(210,{[0]=displayId,[1]=displayId,[2]=10,flags=9})
  0x034 numeric start -------------------------------> initialize event
  0x069 modes 1,2,3@0,3@16,4,5 -----------------------> field/keyframes/result/download flag
  same Lua call; no wait, sleep or receive barrier
                    <--------------------------------- 0x05B UpdatePending (intro option 5)
  0x05C numeric [counter,0,10,0,result,0,0,-5] --------> event state
  0x052 mode 1 --------------------------------------> event receive-pending control
                    <--------------------------------- 0x05B UpdatePending (274 / 530)
  four names, then [intro[half],0,topLane,0,result,0,0,-5]
  0x052 mode 1
                    <--------------------------------- 0x05B UpdatePending (17), if requested
  upstream payout reply (not part of the proposed probe)
                    <--------------------------------- 0x05B End, if emitted
  generic OnEventFinish / endCurrentEvent / 0x052 mode 1
```

The diagram shows enqueue order on the left; client request ordering/timing on the right is an expected upstream flow, not a target-client capture. `tryStartNextEvent` enqueues the numeric event immediately for an idle player. `sendChocoboRace` then pushes the six application frames in that same invocation. The sources do not promise a single UDP datagram. Mode 5 marks the client race download complete, with no server-side wait for an acknowledgment. `-5` is a **server reply word in p7**, option `5` a **client request option**; neither is packet mode 5.

| Surface | Evidence and remaining uncertainty |
|---|---|
| Target event initialization | Fresh read-only Toolkit extraction of installed `ROM4/0/75.DAT` reproduced event 210's special actor `0x7FFFFFF0`, 588-byte body and SHA-256 `8240e328911b6be5fb7c4512a374fdfe94a2882715d497ec0a2faa5f8999b929`. Decompile shows `setCancelData`, p0/p1 capture, p4–p7 reads, and comparison with `0xFFFFFFFB`. Opaque subroutines were not decoded into native packet or cancel behavior. Static corroboration is not runtime evidence. |
| Event mode | LSB `0x034_eventnum.cpp` puts the low 16 bits of event flags in `Mode` and upper bits in `EventPara2`. DSP `src/map/packets/event.cpp` sets the numeric-start mode byte at `0x2E` to 8; the Lua text-table arg cannot set it to 9. Why the target needs 9 and its exact input behavior are unverified. |
| Update and finish routing | DSP `SmallPacket0x05B` reads event at `0x12`, result at `0x08`, and tests mode byte `0x0E` for zero/nonzero. The matching event's stored nonzero override wins over raw result. `LoadEventScript` falls back to zone `Zone.lua`; current Circuit update/finish are no-ops. A future trace must capture raw and effective values and distinguish update versus finish. |
| Receive-pending versus cancel | Both LSB and DSP send `0x052` mode **1** after a valid update. LSB names it `EventRecvPending`; the corresponding DSP enum says `RELEASE_EVENT`. Its name does not establish cancellation. LSB validates exact event/mode; DSP sends mode 1 even for a mismatched event. Mode **2** is the cancellation/skipping control. DSP Lua `release()` emits mode 2 then mode 1 for an active event, but does not clear the server event in that function. No claim that either clears this client cutscene safely. |
| Normal completion | LSB has no race-specific finish callback; generic code processes `End`, resets event and preparation state, clears lock/hidden/substate, and starts the next queued event when applicable. DSP invokes finish and resets a matching event if it wasn't replaced. Exact end option, whether the target requests 17 as a prerequisite to exit, and post-finish controls are unknown. Do not manufacture a payout or finish option. |
| Cancellation | Target DAT requests cancel-data setup; the visible input path, option, mode and behavior in phases of the race remain unverified. A client cancel is only considered successful once controls work and server state clears. |
| Disconnect, re-entry and zoning | DSP sessions are keyed by address and port, and incoming datagrams refresh `last_update`. Closing the client does not send a guaranteed server logout. `map_cleanup` scans every five seconds; the configured idle threshold is 60 s in tracked `conf/map_darkstar.conf`, but the code default is 60000 on the same seconds comparison. Timeout runs `0x00D` shutdown, saves position/status, and later deletes the session/entity; the normal `map_close_session` path also destroys the entity. A new character entity initializes a fresh event. Effective shared config and observed disposal are unverified, so a reconnect alone is not evidence of fresh state. Ordinary zone-out may transfer the character; it is not an authenticated event abort. |

## Recovery decision and future admission

Hold deployment until the owner confirms that Auction House has released `D:\Claude\dsp-branches`, `C:\ValhallaXI` and the existing test database. Release is **not confirmed** here. Require a separately reviewed hook-enabled executable and digest; this branch supplies none. Before event 210, prove a bounded recovery on a disposable authorized character without launching that event: identify the effective idle timeout, demonstrate how logs show old session disposal, and verify a successful fresh reconnect and player movement. Estimating a timeout from repo defaults or relying on repeated reconnect attempts does not meet this gate. Alternatively, obtain an approved exclusive-service stop and restore procedure with a measured limit, plus verified client relaunch recovery. No SQL session deletion, client file edits, or guessed zone commands.

Once those gates are satisfied and separately authorized:

1. Reserve the existing environment for one operator and record target `/ver`, DLL/DAT and candidate hashes, real runtime config, original executable/scripts/config and their rollback locations. Use the existing DB with the approved isolated time slot. Record disposable character position, event, inventory/gil and ordinary control before the probe. Verify Circuit grandstand position by a supported operator method; no new coordinates or database fixtures are required.
2. Use the seed-17 eight-racer fixture with binary-frame digest `b03ec274cab685d216cc43582b658fa38913b95182abfb6f47dbf1f11c15434b` from the offline adapter (offline sync values only). Require explicitly reviewed display ID, flags, names/intro values, and a plan for observing option 17 without paying rewards. Stage a default-off, GM-plus-specific-character gate, require idle Circuit context, consume the one-shot token before starting, and scope state to the live character/session.
3. Start event and enqueue the upstream six-frame order once. Capture both map directions and timestamp start params, frame order and sync, raw/effective option and mode, subsequent replies, finish and controls. Observe the actual relative timing of intro request and mode 5 instead of enforcing it. Keep all frame traces labeled **DSP synthetic playback**. Set an operator deadline before start; there must be no second enqueue.
4. On failure, stop probe replies and record the last incoming and outgoing records and screenshot. Attempt normal cancel once if the client is responsive. If controls are not demonstrably restored, close the test client through normal OS controls and wait for **observed** server removal under the prequalified deadline. If removal does not occur, use only the approved exclusive-service stop/restore procedure. Do not reconnect onto a stale session, synthesize a finish option, or use a zone transfer as an unverified escape.
5. Restore original binary/config/scripts before returning the slot, reconnect once to a fresh session, verify movement and a normal unrelated interaction, compare inventory/gil and restore the recorded position via the approved operator method. Save redacted trace and screenshots in the authorized evidence location. No automatic retry.

The future probe must fail closed for disabled mode, unauthorized callers, wrong zone, existing event and duplicate start. Offline tests must exercise those gates, exact ordering and parameters, raw/normalized callback logging, maximum frame count, deadline expiry, finish/cancel cleanup, and disconnect/zone cleanup. Those are **not tested** here because the runtime path is deliberately absent. Next admission decision: qualify recovery of an ordinary disposable session first and obtain a target-bound trace or reviewed static evidence for flags/start and cancel. Do not deploy an event-only probe; when admitted, use the single full exchange above.

## Verification and coordination

Parent `d1a78a026d2ee84f10cb546a1d5edaa407fdb114`; earlier candidates `97037d1edcf4c4c2474442ed843bcdafa8bae83c` and `b290288550f355fa19b61fd7601c9e38c4390f0f`, DSP base `f1b568a47d21e45942e701f164b2566d379e20d5`. All simulator, adapter, serializer, decoder and prior evidence files are unchanged. Offline regressions: 10 Python groups and 11 simulator groups passed, including the existing 100-race batch. No server build: no server source changed. No overlap with Auction House commit `ee83312b654ae59fa56c331daf9622c58969e2a8`.

Expected and actual: one dedicated worktree and branch, read-only source and in-memory DAT inspection, focused regressions, zero use of shared runtime resources. Retain this report and original evidence in place. No project disposable outputs were created or removed. Owner retains future admission and worktree retirement responsibility.
