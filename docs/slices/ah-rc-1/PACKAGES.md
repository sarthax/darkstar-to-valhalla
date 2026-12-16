# Auction House release candidate: adoption options (2026-12-16)

Draft, unmerged, undeployed. Every switch is off by default. Administrator procedures: [ADMIN-GUIDE.md](ADMIN-GUIDE.md).
Retail-client acceptance ([RETAIL-CHECKLIST.md](RETAIL-CHECKLIST.md)) has **not** been performed for any option.

| Option | Disposition | Conditions |
|---|---|---|
| A. Standalone pagination | **CONDITIONAL GO** | retail checklist; accept the Sell restriction and unfixed legacy defects below |
| B. Targeted legacy safety fixes | **CONDITIONAL GO** | retail checklist; `auction_house` and `delivery_box` InnoDB |
| C. Enhanced transaction safety | **CONDITIONAL GO** | retail checklist; written acceptance of the MyISAM inventory risk; InnoDB tables, slice SQL, preflight |

A, B and C are alternatives. C already contains A and B.

## A. Standalone pagination
- **Branch:** `codex/89-ah-pagination-candidate` (PR #91, `38ae7a5a8c`).
- **Files:** `src/map/auction_display.h`, `entities/charentity.h`, `map.cpp`, `map.h`, `packet_system.cpp`,
  `tools/tests/auction_display_test.cpp`, `docs/slices/ah-pagination-poc-1/`.
- **Database:** no change. **Binaries:** DSGame only; any matching DSSearch.
- **Configuration:** `ah_readonly_pages: 1` (view), `ah_poc_writable: 1` (cancel/list from pages). Off = legacy.
- **Use:** `!ahnext`, `!ahprev`, `!ahpage N`; 1.5 s refresh cooldown.
- **Risks:** entering Sales Status can leave Sell blocked until the player zones (cause unknown, client side). Writable
  paging ignores `ah_listing_limit`. Legacy listing, cancel and expiry defects (fixed by B) remain.
- **Install / rollback:** replace DSGame; to disable set both switches to 0 and restart; to remove restore the old DSGame.

## B. Targeted legacy safety fixes
- **Branch:** `codex/ah-legacy-safety`, cut from `main`, no pagination, no ledger.
- **Fixes:** gil, equipped/held, non-auctionable and changed items refused at listing; price 0 refused; quantity checked;
  listing count read from the database; listing committed only after the item left; cancel never removes a listing with a
  buyer; expiry returns each item in one transaction.
- **Files:** `src/map/ah_listing_rules.h`, `entities/charentity.h`, `packet_system.cpp`, `src/search/data_loader.cpp`,
  `tools/tests/ah-sell/`.
- **Database:** no schema change, but `auction_house` and `delivery_box` must be InnoDB, otherwise **expiry stops**
  returning items (it logs why). See `docs/slices/ah-exp-1/DEPLOYMENT-PREREQUISITES.md`.
- **Binaries:** DSGame and DSSearch together. **Configuration:** none.
- **Risks:** purchase and cancel keep their original non-atomic inventory steps; augments and signatures are still lost
  on listing; a crash between item removal and listing commit loses that item (it never duplicates).
- **Install / rollback:** stop, back up, replace both binaries; rollback restores the old binaries (no data change).

## C. Enhanced transaction safety
- **Branch:** `codex/ah-rc-1` (stack: PR #97, #98, #99, #100, #102, #103 and this candidate). Includes A.
- **Files:** `git diff main...codex/ah-rc-1` (`src/common` SQL transaction support, AH ledgers in `src/map/utils`,
  `packet_system.cpp`, `map.cpp`, `src/search/data_loader.cpp`, `sql/slices/`, `tools/ah_recovery.py`).
- **Database:** InnoDB `auction_house` and `delivery_box`; `ah_cancel_return_v2.sql`, `ah_purchase_return.sql`,
  `ah_recovery_audit.sql`; optional `ah_indexes_up.sql`. `char_inventory` stays MyISAM.
- **Binaries:** DSGame and DSSearch from the same commit. An old DSSearch still works but can show a reserved listing
  as a price-0 history line when an item has fewer than 10 sales. There is no version handshake: record the binary
  hashes and run `tools/ah_recovery.py preflight` (schema version 2).
- **Configuration:** `ah_purchase_ledger`, `ah_cancel_ledger`, and optionally `ah_readonly_pages`, `ah_poc_writable`.
- **Risks:** host or power failure can lose a recent MyISAM gil or item write while the ledger survives; quarantined
  purchases need an operator; one DSGame process only; the pagination restriction in A.
- **Install / disable / rollback:** ADMIN-GUIDE (drain first).

## Indexes (optional, any option)
Synthetic data, one workstation; compare sets, not absolute times. Full figures: `receipts/index-bench*.json`.

| 1,000,000 rows | shipped | modern LSB set | this set |
|---|---|---|---|
| purchase selection, popular item (ms) | 99.0 | 7.8 | 0.5 |
| seller list, page 10 (ms) | 188 | 0.65 | 0.43 |
| mixed buy/list transactions per second (8 clients) | 332 | 1477 | 2343 |
| index size (MB) | 19.5 | 79.2 | 91.2 |

Rows locked by one popular-item purchase at 100,000 rows: 12,513 shipped, 843 LSB, 2 this set. Expiry selection is
unchanged (about 1.4 ms per batch).

## Evidence
| Check | Result |
|---|---|
| Model suite incl. recovery tool | 312/312 |
| Listing rules unit test / pagination unit test | 17/17, 25/25 |
| A on real servers | 10/10 |
| B on real servers | 28/28 |
| C on real servers, full campaign | 266/266 |
| C with optional indexes | 137/137 |

Real servers means DSConnect, DSSearch and DSGame with the XIHeadless test client on a disposable database. The
campaign covers database process death before claim, during the debit and before seller payment; server restart and
recovery; concurrency and replayed packets; crowded delivery box; seller deletion; reserved-listing history; recovery
tool; drain and preflight. Scenarios marked unsettled are intentional uncertain outcomes held for an operator.
Not covered: retail client, host power loss, multiple map servers, a trade-reserved or in-use item on a real server.

## Production acceptance requirements
Retail-client checklist for the adopted option; target-server compatibility (the target may not be this DSP build);
deployment approval; for C, written acceptance of the residual MyISAM risk. AH architecture is frozen.

## Backlog (not release blocking)
Retail-client acceptance; Sell-blocked-until-zoning; multi-map-server; version handshake; augment/signature loss on
listing; `0x04` commission request sets a bazaar price in memory; listing limit under writable paging (and, in A, limits above 7 or before Sales Status is opened); delivery-box
capacity; `char_inventory` InnoDB (research preserved, not authorized).
