# AH-EXP-1: atomic, race-safe auction expiry

Branch `codex/ah-exp-1` (from `codex/ah-safe-1` @ 12690b9f). Addresses findings 2 and 3 of `docs/slices/ah-integration/RISK-SURVEY.md`.

## Defects (both reproduced on the unfixed DSSearch build, `receipts/repro-unfixed-*`)
- **R3, not atomic:** the old task inserted the seller's `delivery_box` row, then deleted the listing; the delete result was ignored. With the listing row locked by another session the delete failed, the listing stayed, and **the same item was delivered 4 times in 4 ticks**.
- **R2, race with a purchase:** the task snapshotted the listing, then deleted by id with no buyer check. A purchase that committed between the snapshot and the delete left the listing deleted **and** returned to the seller, who also received the sale proceeds.

## Fix (`src/search/data_loader.cpp`, `CDataLoader::ExpireAHItems`)
- One InnoDB transaction per listing: locked re-check (`id`, `buyer_name IS NULL`, `sale = 0`, still expired) -> insert the delivery row (must affect 1 row) -> delete with `buyer_name IS NULL AND sale = 0` (must affect 1 row) -> commit. Anything else rolls back; the listing stays up and is retried next tick, so it cannot be delivered twice. An unknown COMMIT outcome is safe for the same reason (either both effects or neither).
- A listing sold, cancelled or already returned since the snapshot is skipped, not delivered.
- Batch bound: 200 listings per tick (ordered by id).
- Fail closed: if `auction_house` and `delivery_box` are not both InnoDB the tick logs an error and expires nothing (listings stay up; no item is at risk). **Owner decision flagged:** a deployment whose tables are MyISAM will stop auto-expiring until they are InnoDB. The repo schema files already declare both InnoDB; production engines are unverified.
- The cancel path is unchanged. Cancel and expiry now exclude each other through the row lock and the conditional delete.

## Evidence (disposable MariaDB 12.3 on loopback + the real DSSearch build; no game server)
- Fixed build, headless 4/4 (`receipts/fixed-results.json`): R1 control, an ordinary expired listing returned exactly once; R3 with the row locked nothing is delivered, and after release it is returned exactly once; R2 the sold listing is not returned (seller has only the proceeds, listing kept with its buyer).
- Fail-closed check (`receipts/fail-closed-check.txt`): with `delivery_box` converted to MyISAM the listing stayed, nothing was delivered, and the error was logged each tick.
- Full Release x64 `DSSearch-server` build clean. Harness: `tools/tests/ah-exp/` (`exp_stack.sh` up/down stops only recorded pids; `ah_exp_headless.py`, `AH_EXPECT=bug|fixed`). Disposable DB and run directory removed, port closed, live processes untouched.

## Not covered
- No offline unit test: `ExpireAHItems` is bound to the live driver and the search server; coverage is the runtime harness above.
- Process death mid-transaction was not injected (InnoDB rollback is the mechanism); expiry of very large backlogs (batching only); interaction with the paged display or the ledger cancel under real client load; delivery box capacity (finding 7); `datediff` still scans without an index (AH-IDX-1).
- The fixed run used one connection per tick as before; behaviour with a second search server is not specified.
