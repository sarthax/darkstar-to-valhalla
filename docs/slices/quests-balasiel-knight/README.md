# Fix: Balasiel knight tests (unstartable / level gates)

**Depends on #232** (`feat/quests-ws-1`) — stacked so Balasiel Methods Create Madness merges cleanly.

## Bugs fixed
1. Re-offer var: `SquiresTest_Event` (was written but `SquiresTest` read)
2. Test II level **10** (LSB ee1f794); under-level uses `0x029f`/671
3. Knight's Test uses `ADVANCED_JOB_LEVEL`
4. `JOB_GESTURE_PALADIN` on PLD unlock
5. Chanpau → Morjean optional Test II gate

## Local test
- [ ] Decline Squire's Test → re-offer `0x0277`
- [ ] Level 10–14 after Test I → Test II offer
- [ ] Knight's Test at ADVANCED_JOB_LEVEL; gesture KI on complete
- [ ] Methods Create Madness still reachable after knight tests complete
