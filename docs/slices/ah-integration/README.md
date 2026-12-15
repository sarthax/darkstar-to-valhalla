# AH integration: pagination + ledger cancellation (AH-INT-1)

Branch `codex/ah-integration-1` = `codex/95-ah-cancel-consumer` (616a2ebe) merged with `codex/89-ah-pagination-candidate` (38ae7a5a) plus one wiring change.

## What was integrated
- Merge conflicts (`map.cpp`, `map.h`) were config-switch additions on both sides; both kept.
- The paged display's writable cancel (`ah_poc_writable`) used its own DELETE + `AddItem` inside a transaction (the legacy hazard: `char_inventory` is MyISAM, so a failed COMMIT after `AddItem` can duplicate the item). When `ah_cancel_ledger=1` it now routes through `ah_cancel::cancelListing` with the real listing id taken from the display cache. Returned/Pending shows success; Refused/Unresolved shows the client failure and marks the page dirty. With `ah_cancel_ledger=0` the pagination path is byte-for-byte what it was.
- Opening the paged display calls `ah_cancel::sweepSeller` (no-op unless the ledger switch is on), so owed returns are granted on open as they are in the legacy history request.
- Switches for the integrated mode: `ah_readonly_pages`, `ah_poc_writable`, `ah_unlimited_listings`, `ah_cancel_ledger` (all default off). Apply `sql/slices/ah-cancel-consumer/ah_cancel_return_v2.sql` first.

## Qualification (disposable stack, not live acceptance)
- Offline: consumer 217/0, adapter table 13/0, scope scan clean, pagination `auction_display_test` 25 PASS / 0 FAIL, full Release x64 `DSGame-server` build and link clean.
- Headless (real server build, private MariaDB 12.3 on 33931, two synthetic bots, real 0x04E/0x0D packets and `!ahpage` chat): **18/18**. Page notice "Page 1 of 2 ... of 10"; probe + cancel on page 1 returned the item once with ledger state 3; repeat and unarmed cancels changed nothing; after `!ahpage 2` a listing beyond the legacy 7-row limit (9009) was cancelled through the ledger and returned once; the Rare duplicate and a full bag were refused with the listing kept and no ledger row; opening the display granted an owed return once and not again; no duplicate inventory slots and no row left in state 1, 2 or 4. Server-side cancel/probe log lines match (`receipts/map-ah-cancel-lines.txt`).
- Harness: `tools/tests/ah-integration/headless_stack.sh` (up/down; down stops only recorded pids) and `ah_integration_headless.py`. Disposable DB and run dir removed; live server processes were never touched; ports verified closed.

## Not covered
- Paged mode with `ah_cancel_ledger=0` was not re-run headless (code path unchanged; pagination's own offline suite passes).
- Crash windows inside the handler, concurrent sellers, a bot in a real AH zone, Valhalla full-bag fallback, MyISAM `delivery_box`, live gameplay acceptance. `ah_poc_writable` still carries the pagination branch's "experimental" naming and chat banner; renaming is a product decision.
- Schema import had the same pre-existing data-table errors as before (`receipts/schema-import-errors.txt`).
