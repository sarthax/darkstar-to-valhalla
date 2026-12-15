# AH-SAFE-1: zero-price sale duplication

Branch `codex/ah-safe-1` (from `codex/ah-integration-1` @ 48c29eb1). Addresses finding 1 of `docs/slices/ah-integration/RISK-SURVEY.md`.

## Defect (reproduced, not just inferred)
The sell handler (0x04E action 0x0B) accepted `price = 0`. A buyer taking that listing sets `buyer_name` but writes `sale = 0`, so the payout trigger (`NEW.sale != 0`) does nothing and every "unsold" test (`sale = 0`) still matches. The seller's history still listed it and cancel (legacy, paged and ledger paths) returned the item while the buyer also kept theirs. Headless on the unfixed build (`receipts/repro-unfixed-*`, 5/5): seller listed at 0, buyer bought it, seller cancelled, **one item became two** (seller 1, buyer 1).

## Fix
1. `packet_system.cpp` sell (0x0B): refuse `price == 0` with the normal "failed to place up" reply before any insert, fee or item change.
2. `ah_cancel_repository.cpp` (successor revision of the qualified #93 file): the locked read reports any row with a buyer as sold (`IF(buyer_name IS NULL, sale, GREATEST(sale, 1))`), the DELETE adds `AND buyer_name IS NULL`, and schema admission now requires the `buyer_name` column. This protects rows already sold at price 0 in existing data and any future path that sets a buyer without `sale`.
3. Not changed: the legacy cancel path (switch `ah_cancel_ledger=0`) and the history queries still use `sale = 0` only. Rows already sold at 0 in a live database remain cancelable on the legacy path and may still appear in history; with the ledger switch on they are refused. Cleanup of such rows is a data task for the owner.

## Evidence
- Offline: repository suite 246/0 (new case: row with buyer set and `sale = 0` refused as Sold, nothing mutated; admission fake gains `buyer_name`), consumer 217/0, adapter 13/0, scope scans clean, Release x64 `DSGame-server` build clean.
- Headless, real server build, ledger on, fixed build (`receipts/fixed-results.json`, 8/8): price-0 listing refused with item and gil untouched; a row sold at 0 (buyer set, `sale` 0) is not cancelled and gets no ledger row; an ordinary unsold listing still cancels and returns once (ledger state 3); a bad-slot sell is refused; no duplicate inventory slots.
- Harness: `tools/tests/ah-safe/ah_safe_headless.py` (`AH_EXPECT=bug|fixed`), stack script from `tools/tests/ah-integration/`. Stack stopped by recorded pids, disposable data removed, ports verified closed.

## Notes and gaps
- The fixed run's console log was lost to a cleanup mistake (a chained command removed the output folder before the copy); the JSON results were copied afterwards and are complete. The unfixed run's console is retained.
- The ledger proxy campaign (`ah-cancel-txn` live runner) was not re-run; the change to the repository SQL is covered by the fake-driver suite and the headless run only. Re-running that campaign is recommended before this repository revision is treated as runtime-qualified.
- A minimum price above 0 and other price bounds are a product decision and were not added.
