# CHOCOBO-RACING-DSP-INTEGRATION-1 receipt

## Disposition

**HOLD — local committed candidate only.** No runtime activation, database
connection, SQL application, server/client launch, event 210 execution,
publication, PR or merge occurred. The issue branch is unpublished.

## Predecessor and work preservation

- Main: `f1b568a47d21e45942e701f164b2566d379e20d5`.
- MariaDB-qualified candidate commit: `bc7849b4193d46cc0e9cd1029246e449356c0e78`; parent `2df891eef890f14966b08426c892d019e27c641f`.
- Candidate source commit: `d0cb6b17b668ea60fee4d851ee36657b53347e3c`, tree `ef5dc26af7de7739cb0bdb7eb02eb0658604322f`.
- Predecessor merge: `813ade59ceed072cb3f20eb2983735bd36dd1d79`, parents exact main `f1b568a47d21e45942e701f164b2566d379e20d5` and predecessor `bc7849b4193d46cc0e9cd1029246e449356c0e78`.
- Final candidate bundle SHA-256: `ed3348583d01fd8fb1af236acd4c107485e3541c09e8be95dfca66439add1f7d`.
- Final MariaDB qualification receipt: `mariadb-qualification-final.log`; 9 abrupt-exit edges, two-worker fencing, deadlock victim, revision/cache validation, two 86,400-tick campaigns, 96 results each, digest `674030142`; restart campaign had six exits and 98 simulations, with all 98 fields matching.
- Cleanup receipt: schema `qualification_chocobo_racing_bc6cd487834e` and worker `cqrq_071a40b4d244@127.0.0.1` removed; pre-cleanup counts configuration=1, clock=88, race=1,015. `dspdb_fresh` gameplay rows were not read or modified.
- Merge commit `813ade59ce` has first parent exact main and second parent the candidate. All predecessor refs remain intact.
- Before transfer, the dirty diff and 18-file untracked inventory are captured in `docs/slices/chocobo-racing-dsp-integration-1/pre-transfer-status.txt`, `pre-transfer-untracked.txt`, and `pre-transfer-diff.patch`; patch SHA-256 `BDC683948AC77C5E68EB74F6B8D929DBEE300A60E529D52EE92DD1C235AB5739`, inventory SHA-256 `FA728FE7C82D65CE184A9B6148F794D86F09CFD604B7CBEF2AFA47162E834648`. The complete original draft remains preserved in the local stash `preserve pre-issue-87 chocobo racing integration drafts and inventory`.

## Work and verification

- Added feature-only Lua files, validated config/service wrapper, bounded tagged codec, proposed additive InnoDB migration/disable plan, native utility boundary, default-off map settings and one task registration gated by successful initialization.
- Copied the qualified MariaDB adapter files byte-for-byte. Per-file SHA-256s are in `PREDECESSOR.md`.
- `py -3.11 -B tools/tests/chocobo-racing-integration/test_service.py`: PASS (codec valid/corrupt inputs; disabled service avoids clock/storage access; invalid schedule rejected).
- Inherited recurring qualification on the transferred Lua tree: 18 groups and 86,400-tick campaign passed; 96 results, 866 events, digest `674030142`.
- Inherited simulator regression: 11 groups passed, including 100 seeded eight-racer races.
- LuaJIT syntax load: all 11 Lua files under the canonical racing directory passed.
- `git diff --check`: PASS after the final project-file edits.
- Release x64 map build command:
  `MSBuild.exe win32/vcxproj/DSGame-server.vcxproj /p:Configuration=Release /p:Platform=x64 /m /nologo /verbosity:minimal`
  Result: PASS. Existing warning classes included D9025 option override, C4267/C4996 and fmt allocator deprecation, C4005 FD_SETSIZE, assorted conversion/deprecation warnings, and LNK4075/LTCG performance notices. No build error.
- Artifact: `DSGame-server_64.exe`, 1,645,568 bytes, SHA-256 `719B6D6A0FCEB5CF72DB06E2C7C82A9F37A912895AF154781FFCC3F6CEAB6ADF`. It remains local and unlaunched; this is a build of source commit `d0cb6b17b668ea60fee4d851ee36657b53347e3c`.
- Final incremental build warnings: D9025 option override, C4005 `FD_SETSIZE`, fmt allocator deprecation STL4010, and LNK4075 `/EDITANDCONTINUE` ignored under `/OPT:ICF`.
- The build generated `GIT_VER`; it was removed explicitly. Build outputs remain in the project worktree and are not staged or committed.

## Remaining acceptance gap

The production SQL repository adapter/bindings are incomplete. Initialization
fails closed; scheduler activation therefore never occurs. The tests do not
exercise production storage callbacks, stable publication, claims/fences,
commit ambiguity, cache revision, result visibility, restart/missed ticks,
missing schema/database errors or shutdown with active transactions. Thus no
integrated-runtime GO is asserted. The standalone MariaDB evidence does not
qualify the DSP adapter. Continue with HOLD until a complete native adapter,
injectable C++/Lua test harness, and full required offline matrix are present.

## Continuation 1R

- Added a Lua capability gate: an enabled service now requires all nine durable
  repository methods (`load`, `publish`, `claim`, `commit`, `finish`, `due`,
  `watermark`, `observe`, `checkpoint`). Disabled mode still returns before
  requiring a clock or repository. Offline tests prove incomplete repositories
  are rejected and interface shape is admitted. The test doubles here do not
  establish that any method performs correct storage operations.
- `py -3.11 -B tools/tests/chocobo-racing-integration/test_service.py`: PASS
  (codec corruption/bounds, disabled/no-access, invalid config, capability
  admission).
- Re-ran inherited recurring suite: 18 groups and 86,400-tick campaign passed,
  digest `674030142`; simulator regression: 11 groups passed.
- Re-ran Release x64 MSBuild. It was up to date and succeeded. Artifact remains
  `DSGame-server_64.exe`, SHA-256
  `719B6D6A0FCEB5CF72DB06E2C7C82A9F37A912895AF154781FFCC3F6CEAB6ADF`.
- **Not completed:** native durable callbacks and the offline SQL-double
  matrix. The production SQL path still fails closed before scheduler
  registration. Therefore disposition remains HOLD, not GO.

## Native codec continuation

- Added native Windows CNG HMAC-SHA-256 using the qualified domain separator
  `offline-circuit-record-v1\0`, 32-byte minimum key, constant-time signature
  comparison, Lua length-delimited strings, and key clearing on shutdown.
- Lua race payloads append a 32-byte authentication tag and verify it before
  decoding. Configured keys are bounded to 32–4096 bytes; racing remains
  default-off.
- Focused probe compares native signatures to Python `hmac` vectors (empty,
  embedded-NUL, and 8 KiB payloads), rejects tampering and short keys; Lua tests
  cover signed codec round-trip and malformed input.
- `py -3.11 -B tools/tests/chocobo-racing-integration/test_service.py`: PASS.
- Release x64 map-server build: PASS. Artifact SHA-256
  `A7472366B80DA2F9D3688B68BD81AAB2E5187D9EEDA29B246F29A3074D11C799`;
  not launched.
- This is only the codec/crypto capability. Durable SQL repository callbacks
  and transaction/fencing/recovery tests remain incomplete; disposition stays
  **HOLD**.

## Resource accounting and closeout

- Expected: existing project worktree; local source/build/test operations only;
  no database/server/client; local build outputs and receipts.
- Actual: same worktree; LuaJIT/Python service checks; one Release x64 build;
  no MariaDB access or application, no server/client launch, no native event
  execution.
- Retained: merge ancestry, source copies, pre-transfer receipt and stash,
  MariaDB evidence, proposed SQL/docs, build executable and hash.
- Removed exact disposable output: generated `GIT_VER` only.
- Final disposition: local branch `codex/87-chocobo-racing-dsp-integration-1`,
  local committed candidate, unpublished; reviewer/assignment owner controls
  further work and eventual cleanup.

## Continuation 2 (2026-12-16): INTEGRATION GO, supersedes the HOLD above

Owner direction "Resume Chocobo Racing" authorized disposable database and isolated server testing.

- Added `repository.lua` (port of `mariadb_repository.py`, same table layout with a `circuit_` prefix), `runtime.lua`,
  and a native query binding on a dedicated libmariadb connection (any error drops it, so no transaction continues
  on another session). The earlier fatal `Sql_t` helpers are not used. The migration now matches the qualified layout.
- `qualify.py` is the predecessor's final version (SHA-256 `64d2399c...`, as listed in PREDECESSOR.md); the copy
  previously transferred was older.
- `test_repository.py`: 9 crash edges, fencing, deadlock victim, tampering/wrong key, bounded recovery, quiet cursor,
  two 86,400-tick campaigns, 96 results each, digest `674030142`.
- `live_racing.py`: 15/15. Inherited recurring suite: 18 groups, same digest. `test_service.py`: pass.
- Release x64: `DSGame-server_64.exe` SHA-256 `e7147c7dd619277275f11a2e9c278e29682df73d5e94f66cfa2be9b4c4fcb82e`. With `OutDir` overridden the post-build version step
  (`get_git_ver_win.bat`) is not found and MSBuild reports exit 9009; compile and link succeed.
- Seen while importing the base SQL into an empty database, unrelated to this slice (backlog): errors in
  casket_realign_apply, instance_entities, mob_id_realign_apply, mob_pools, mob_spawn_points, npc_id_realign_*.

Closeout: resources were one Release x64 build and two private MariaDB instances (ports 33982, 33983; map udp
56345), all removed, as was the worktree `tmp/`. Only processes started by the tests were stopped. Retained: this
receipt and the test scripts. Left alone: the uncommitted work in `dsp-wt-chocobo-racing-persistence-1` and the
pre-issue-87 stash. Cleanup owner for those: repository owner.

## Continuation 3 (2026-12-16): Phase 2

- 2A/2B (PR stacked on #107): `live_circuit.py` 20/20 on a disposable stack with the headless client; `test_circuit.py` pass; Release x64 builds.
- 2C: the event 210 probe was recovered from `codex/55-chocobo-racing-native-playback-1` (cherry-picked unchanged except the test character is now named by `DSP_CHOC_PLAYBACK_CHAR` instead of a fixed id). `live_playback.py` 11/11 (start event and six frames, replies to options 5/274/530, no reply to 17, one-shot, unchanged character, restart recovery). Native test and fixture check pass. No rendering was observed: see `PLAYBACK-ACCEPTANCE.md`.
- Closeout: disposable stacks (db 33931, auth 55331, data 55330, view 55101, search 55102, msg 55103, map udp 56335) were stopped by recorded pid and removed with the worktree `tmp/`. Retained: scripts, docs and this receipt.

## Continuation 4 (2026-12-16): Phase 3A/3B betting

- `test_betting.py` 63/63 (private database, real Lua modules): purchase validation, ticket encoding, odds, settlement (win, loss, expired, undecided, missed/unavailable/quarantined refund), duplicate redemption, interrupted purchases and redemptions, wrapped race numbers, conservation over 300 random purchases.
- `live_betting.py` 26/26 on real DSConnect + DSGame with the headless client: 28 tickets bought in one event, odds on the 0x073 packet, close boundary, redemption of every ticket (one winner paid 2100 of 2800 bet), restart recovery of a claimed payout, betting table missing.
- Fixes found by live runs: pool double count on cache miss (offline), tickets must be consumed with `tradeComplete` (not `confirmTrade`, which needs per-slot confirmation).
- Disposable stack (db 33931, auth 55331, data 55330, view 55101, search 55102, msg 55103, map 56335) stopped by recorded pid; `tmp/` of the worktree kept until final closeout.
