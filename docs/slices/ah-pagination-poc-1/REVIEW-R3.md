# AH pagination: independent review and Valhalla integration package (source-only)

> Repository copy of the Revision 3 review narrative. References to `patches/`, `source/`, `receipts/` and `docs/` point at the separately delivered review zip; in the repository the same content is the git history of this branch and the sibling files in this folder.

Status: **ready for independent review. Not published, not merged, nothing run.** No database, server, client or new test was used to build this package; existing receipts were recovered, and their hashes re-checked.

**Priority record (unchanged):** Auction House is the primary development priority. Chocobo Raising and Racing are deferred.

**Revision 3 (documentation only, 2026-12-14; supersedes rev2, which mis-stated the reconnect exposure in 7a item 4, now corrected against the Valhalla reference response):** Section 8 now incorporates the confirmed Valhalla developer responses; the listing-limit configuration text is corrected (section 4); the transaction-start/autocommit restoration risk is recorded for #88 (section 7a). No source, test, database or build activity; the code candidate is unchanged. The `docs/` copies are the historical `f2ce04a3` files and were not edited; this README supersedes where they differ.

## 1. Identities (see receipts/identities.txt)
| What | Commit | Tree |
|---|---|---|
| Baseline: DSP `main` (parent of the pagination work) | `f1b568a47d21e45942e701f164b2566d379e20d5` | `adf317f92d1b5c06b8efa9aafc8e84124c924ea5` |
| Read-only pagination POC | `ee83312b654ae59fa56c331daf9622c58969e2a8` | `e3580cd41ce0b1d057a0d762b44daa057114274c` |
| Published cancellation/seven-slot hardening | `6de2263737c0a929e0736cc3567462270f91a011` | `d291e5ca0f5cf41138779d48a15280eaf95b5c6d` |
| **Recommended code candidate** | `5e116cea4bdeb71bb2b004e952692a17230853d3` | `0eb0eff8d0eb49fdcc6cf86104c6bb0a9e7e4e4c` |
| Documentation (docs-only; `src/` and `tools/` identical to candidate) | `f2ce04a335935df729c16531919ca203a62edb14` | `7f54882bbda7d003ef280d3562dfe485c2261454` |
| Excluded occupancy-reset experiment | `0de9544c72f01ea1b9bf75014815c8d4be73029f` (+ later handoff commits on `codex/ah-pagination-hardening-1-review`) | n/a |

Verified: applying `patches/full-delta-main-f1b568a-to-5e116cea.patch` to the baseline index reproduces tree `0eb0eff8...` exactly (done in a scratch index; no checkout touched). `git diff --check` is clean. Branches (local worktrees): candidate/closeout `codex/ah-pagination-closeout`; published `codex/ah-pagination-hardening-1-review`.

## 2. Implementation delta
Six files, +1216/-10 against the baseline: `src/map/auction_display.h` (new, 299), `src/map/packet_system.cpp` (+494), `tools/tests/auction_display_test.cpp` (new, 387), `src/map/map.cpp` (+39), `src/map/map.h` (+5), `src/map/entities/charentity.h` (+2: one `auction_display::Page` member). No SQL files, scripts or other sources change. `patches/`: full delta (use this one), per-commit series (6 commits, `per-commit/`; author e-mail redacted in the `From:` headers, otherwise as `git format-patch` output), the writable increment over the read-only POC, and the 6de22637→candidate correction. `source/` holds the six files at the candidate for reading without applying.

## 3. Corrections in the candidate
- **Seven native slots / cancellation (`6de22637`):** server-side listing count is independent of the client's seven Sales Status rows; pages are seven wide. The page cache stores each row's exact database id. Cancellation eligibility is armed per displayed slot and consumed against that identity; refresh/invalidation clears it, stale pages are refused, unused slots on partial pages are cleared. Cancellation locks the exact row (`SELECT ... FOR UPDATE` by id, seller, `sale = 0`), deletes with an id/seller/price guard and checks one affected row, then `AddItem`, then commit; otherwise rollback.
- **Automatic Sales Status opening (`5e116cea`):** Sales Status opening (`0x05`) is separate from history replay (`0x0A`), so replay can no longer open the screen on its own (server-side change only).
- Manual navigation `!ahnext`, `!ahprev`, `!ahpage N` (wraps; direct jump clamps; 1.5 s refresh cooldown). `ah_trace` gates all new packet diagnostics.

## 4. Configuration and default-off behaviour (`map.cpp`/`map.h`)
| Setting | Default | Meaning |
|---|---|---|
| `ah_readonly_pages` | off | Master gate for the display/page interception |
| `ah_poc_writable` | off | Writable pagination (needs the master gate too); isolated-experiment flag |
| `ah_unlimited_listings` | off | Removes the per-seller limit in the legacy/read-only path. **Not needed and not consulted for writable pagination**, see below |
| `ah_listing_limit` | 7 | Per-seller limit (legacy and read-only paths); 7 equals the baseline's hard-coded `m_ah_history.size() >= 7`; 0 = unlimited. **Ignored when writable pagination is active** |
| `ah_trace` | off | Packet diagnostics |
**Correction (listing limit):** when `ah_readonly_pages` and `ah_poc_writable` are both on, selling bypasses the configured limit **regardless of `ah_unlimited_listings`**. Source: `packet_system.cpp` computes `writablePagination = ah_readonly_pages && ah_poc_writable`, passes `0` as the limit, and `auction_display::listingAllowed(writablePagination, ah_unlimited_listings, ...)` ORs `writablePagination || unlimited` (`auction_display.h`). Earlier text calling `ah_unlimited_listings` the policy switch for writable pagination was wrong. Enabling writable pagination therefore means unlimited listings per seller; there is no limit-honouring writable mode in this candidate (changing that is a code change, not made here).

With all defaults the legacy path runs: history refresh keeps its 5 s cooldown and `LIMIT 7` query, sell limit stays 7. The only always-executed additions are the per-character display-page member and its reset on legacy refresh (no I/O). The occupancy-reset setting does not exist in this candidate.

## 5. Preserved behaviours (evidence: diff scope)
Purchase/claim handling, sale-proceeds triggers, delivery-box semantics, auction expiry (disabled) and table engines are untouched: no SQL file or non-AH source changes; the only SQL the delta adds is `SELECT` against `auction_house` (page count/rows, re-verification) plus the one guarded `DELETE` in the writable cancellation path. Purchase code only gains a `markDirty()` on the display page, gated by both flags. No schema, engine or wrapper change; the existing SQL wrapper is used as is (`Sql_SetAutoCommit/GetAutoCommit/TransactionStart/Commit/Rollback`). The AH-TXN-1A managed transaction facility is **not** integrated (separate assignment, issue #90).

## 6. Qualification receipts (receipts/closeout-receipts.txt, docs/COORDINATION.md)
- Focused `auction_display_test.cpp`: compiled with the VS 2026 x64 environment and run, all assertion groups passed (test exe SHA-256 `9CF604CB...8479`, hash re-verified today). The captured run output was not retained, only the recorded PASS and the executable; I did not re-run it (instruction: no repeated testing).
- Release x64 `DSGame-server.vcxproj`: 0 errors, 992 warnings (pre-existing classes), `8664` x64 verified, server exe SHA-256 `588579C5...3C83` (re-verified), `GIT_VER` = candidate. Full 943 KB log not included; its SHA-256 and summary are in the receipts.
- **Owner-reported gameplay (isolated environment, not production qualification):** automatic Sales Status opening correction PASS; pagination and cancellation PASS (occupancy-reset pass B); restoring Sell after the occupancy reset FAIL.

## 7. Known restriction and excluded experiment
Entering Sales Status can leave Sell blocked; closing/reopening the AH does not clear it, zoning does. Whether the client sends a request on a blocked click, and the client message, are unverified (no capture or client DAT validation). The experiment that sent seven empty parcels on `0x0A` (`ah_poc_clear_client_slots`) did not restore selling per the owner, is not a qualified reset, is excluded and default-off; its history is preserved, not transplanted (docs/EXCLUDED-EXPERIMENT-OCCUPANCY-RESET-HANDOFF.md). No further restriction experiments belong to this work.

**Inherited transaction risks / qualification boundaries** (from issue #88's source review, restated): cancellation deletes the InnoDB `auction_house` row and calls `charutils::AddItem` before commit; `AddItem` mutates inventory memory, writes `char_inventory` (MyISAM in the DSP source declaration) and queues packets, so a rollback or a failed/unknown commit cannot undo them (economic divergence is possible). Not a new per-slot regression, but this candidate does not fix it, and the managed wrapper alone would not either. Not qualified: production/live use, failures and concurrency, large-list performance (#88), native navigation controls, and any Valhalla build. The disposable-MariaDB 12.3.2 Windows qualification of the managed facility says nothing about Valhalla's server version (reported 10.11.14 Linux) or about these gameplay paths.

## 7a. Transaction-start / autocommit restoration risk (record for #88; no change made)
Observed in the candidate source (`packet_system.cpp` writable cancellation, and the same pattern in the legacy cancel path and the other AH/trade handlers that use `Sql_GetAutoCommit` / `Sql_SetAutoCommit`) together with the wrapper (`sql.cpp`: `Sql_SetAutoCommit` = `SET @@autocommit = n`, `Sql_GetAutoCommit` = `SELECT @@autocommit`, `Sql_TransactionStart` = `START TRANSACTION`, `Sql_TransactionCommit` = `mysql_commit`), and the confirmed Valhalla facts (one global connection per process; automatic reconnect on long-lived connections):
1. **Partial start leaves autocommit off.** The guard is `if (Sql_SetAutoCommit(false) && Sql_TransactionStart())`. If `SET @@autocommit=0` succeeds and `START TRANSACTION` then fails, the `else` side has no rollback and no restore: the shared connection stays at autocommit 0 for later statements until something resets it.
2. **Failed read is indistinguishable from "off".** `Sql_GetAutoCommit` returns `false` on a query error (and logs a fatal-error line). The handler then "restores" `false`, which turns autocommit off and leaves it off.
3. **Restore result is ignored.** `Sql_SetAutoCommit(isAutoCommitOn)` after commit or rollback is never checked.
4. **Reconnect resets session state.** Valhalla confirms the server rolls an open transaction back when the connection is lost, and `MYSQL_OPT_RECONNECT=1` makes the next call silently open a new session (default autocommit, no transaction). Statements already inside the lost transaction are rolled back. The exposure is the statements that run *after* the loss: if the connection drops after `START TRANSACTION`, the later lock query, `DELETE` and `AddItem` run on the new autocommit session and become durable one by one, and `mysql_commit` on that session still reports success. The handler cannot tell, and the intended all-or-nothing behaviour is gone. Not reproduced here; derived from the confirmed reconnect and rollback behaviour. (The 10-second keepalive ping can itself trigger a reconnect, but the map loop is single-threaded, so it cannot fire inside a handler.)
5. `Sql_TransactionCommit` collapses "failed" and "unknown" into one false (Valhalla confirms failed and unknown outcomes are indistinguishable, with no retry or reconciliation). `AddItem` is an immediate autocommit `INSERT` into MyISAM `char_inventory`, so if the commit fails or is unknown after it, the rollback restores the listing row while the returned item stays: a **duplication window** (item and listing both exist). Valhalla's own legacy cancellation (by item/stack/price) has the same window.
All five are inherited from the baseline wrapper pattern (not new in this candidate) and are only relevant when the writable path is on. No fix is made. The AH-TXN-1A managed facility (R3, disposable-runtime qualified on MariaDB 12.3.2 Windows) addresses 1-4 by design (no reconnect, quarantine, Unknown commit result) but is not integrated into gameplay and was not tested on 10.11.14 Linux.
Also for #88 (performance, deferred): Valhalla's `auction_house` has no seller index, and the page count/rows queries filter by `seller` and `sale`, so they scan on the primary key; measure before any claim. The lock/delete use the primary key.

## 8. Valhalla compatibility assessment
Source: confirmed Valhalla developer responses dated 2026-12-14, relayed by the owner (not independently verified by me; Valhalla requires in-game test-server verification before acceptance).

**Confirmed target facts**
| Area | Valhalla (confirmed) | Effect on this candidate |
|---|---|---|
| Platform | Linux, MariaDB 10.11.14, C++17, CMake, LuaJIT / Lua 5.1 | Candidate was built and tested only on Windows x64/MSVC with MariaDB 12.3.2 (transaction work) and the DSP client library. No Linux/CMake build exists: a **required** target build + focused test run. New files (`auction_display.h`, test) must be added to the CMake source list/test target if the target does not glob. |
| `auction_house` | InnoDB; has all required columns; stable primary ID; **no seller index** | Meets the writable path's requirements (row lock by id needs InnoDB; id is the cancellation identity). No migration needed. Index absence is a #88 performance item, not a compatibility blocker. |
| `char_inventory`, `delivery_box` | MyISAM in production | Unchanged by the delta. Non-transactional: the cancellation `AddItem` write cannot be rolled back (section 7). Source declaration of `delivery_box` InnoDB in DSP differs from production; no assumption made either way. |
| Transaction API | Matches baseline signatures | `Sql_Get/SetAutoCommit`, `Sql_TransactionStart/Commit/Rollback` usable as is; risks in 7a apply. |
| Connection model | One global SQL connection per process; auto-reconnect on long-lived map/login connections | Makes 7a item 4 a real exposure, not hypothetical. No change here. |
| AH protocol | Standard retail; matching action codes; seven native slots; five-second refresh | Matches the candidate's assumptions (0x04/0x05/0x0A/0x0B/0x0C/0x0E, seven rows, 5 s legacy refresh). Candidate's 1.5 s cooldown applies to pagination refreshes only. |
| Cancellation | Currently matches item/stack/price, not listing id | Candidate's legacy path (writable off) behaves identically. Writable path uses the exact listing id with a price guard: **behavioural difference, only when writable is enabled**, and it is the improvement (two identical listings no longer ambiguous). |
| Expiry | Disabled | Matches; delta does not touch expiry. |
| Triggers | `auction_house_buy` (proceeds), `delivery_box_insert` (delivery slots) | Unaffected: delta adds no INSERT/UPDATE on these tables; cancellation only DELETEs an unsold (`sale = 0`) row, which neither trigger covers. `auction_house_buy` is BEFORE UPDATE only, and Valhalla's `char_delete` trigger acts on character deletion; to be confirmed in-game: that deleting an unsold row fires nothing else. |
| Occupancy reset | No existing client solution | Nothing to port; the experiment stays excluded. Selling restriction stays a known limitation. |
| Acceptance | In-game test-server verification required | Gate below. |

**Actual portability requirements (checklist for the target branch)**
1. Build: add `src/map/auction_display.h` and `tools/tests/auction_display_test.cpp` to CMake; build map server and the focused test on Linux/GCC or Clang C++17 (the candidate has only been compiled with MSVC; `auction_display.h` uses standard C++ but this is unverified on the target compiler).
2. Apply the six-file delta to the target `SmallPacket0x04E`, `0x0AD` (chat), `0x00A` (zone-in), `map.cpp/map.h` config and `CCharEntity`; resolve conflicts by hand against Valhalla's current files rather than blind patching. The target's handler is reported to follow the baseline structure, but the actual diff is unseen.
3. Confirm `CAuctionHousePacket` layout and the 0x04C row builder used by `auction_display::parcel` against the target's packet class.
4. Confirm `charutils::AddItem(PChar, LOC_INVENTORY, id, qty, true)` and `ERROR_SLOTID` semantics on the target.
5. Config: add the five keys to the target's `map.conf` handling; keep all off.
6. Run the focused regression and in-game test-server verification: Sales Status opening (no auto-open on history replay), pagination across more than seven listings, per-slot cancellation, buy/sell proceeds and delivery unchanged, and with all flags off legacy behaviour byte-for-byte equivalent in observable gameplay.
7. Disable writable pagination on any server where unlimited listings per seller is not acceptable (it bypasses the limit, section 4).

**Speculative / not required now:** a client-generation or packet-layout difference (developer reports retail-standard protocol); Lua differences (no Lua changes in the delta); changing engines or adding indexes (owner: no mandatory migration); a compatibility shim for the managed transaction facility; an occupancy-reset workaround. None is to be built.

**Preserved:** existing engines, triggers and gameplay behaviour; no mandatory database migration; no speculative compatibility layer.

**Current status:** compatible in design on every confirmed point; **not qualified on Valhalla** until items 1-6 pass on the target and Valhalla's in-game verification accepts it.

## 9. Not done, by instruction
No new functionality, DB access, server start, repeated live testing, publication or merge. Nothing was committed; the package lives in `tmp/ah-pagination-review-package/` of the closeout worktree.
