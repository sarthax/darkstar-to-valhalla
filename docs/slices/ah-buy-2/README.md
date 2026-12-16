# AH-BUY-2: real-server qualification of the purchase handler

Successor to PR #100 (`63b798cd`), which depends on PR #99 (`44ee5cc2`). Draft. Not merged or deployed. `ah_purchase_ledger` stays off by default.

## Environment
Disposable MariaDB 12.3 (own datadir, port 33931, generated password), real DSConnect, DSSearch and DSGame built from this tree, four XIHeadless characters (private patched copy of the bot; the only additions are port overrides and a test-only byte-for-byte datagram replay). Identity, engines, triggers, config, binary SHA-256 and port ownership are checked before execution (`receipts/real-server-final.json`, `notes`). Faults are injected with triggers in the disposable database; DSGame is not instrumented. No production server or database was contacted.

Harness: `tools/tests/ah-buy2/stack.sh` and `ah_buy2_headless.py`.

## Economic integrity findings (reproduced on PR #100, `receipts/baseline.json`, core and economic groups on the unmodified PR #100 binary)
| Id | Defect | Status |
|---|---|---|
| E1 | A buyer with an unpaid purchase could buy again: 2000 gil owed against 1000 held | **Fixed**: one open obligation per buyer, checked inside the sale transaction |
| E4 | A quarantined (state 4) purchase allowed further purchases, and the message promised it would finish | **Fixed**: bids disabled; message says a GM is needed |
| E2 | The buyer can spend the gil elsewhere (shown with the AH listing fee) before the debit; the debt is then uncollectable | **Partly contained, OPEN**: settled on zone-in and AH open, no further bids while unpaid, truthful message, collected once the gil is held. Spending in the window is still possible |
| E3 | The seller can withdraw the proceeds while the buyer has not paid | **OPEN**: needs an architectural decision |
| UX | Full bag / owned Rare answered "no listing" instead of "inventory full" | **Fixed** (0xE5, as the legacy path) |
| UX | A crash between sale and claim left the debt until the buyer opened the AH | **Fixed**: settled on zone-in |

E2 and E3 exist only after a fault between sale commit and buyer debit (DB failure or process death). In healthy operation the debit follows in the same handler call on the single map thread. Closing them needs a gil reservation, or holding seller proceeds until the debit (a change to the sale trigger or an escrow step). Both are redesigns of gil or inventory persistence, so they are left for architectural review. Until then the gil is not conserved in those cases and the affected scenarios are **not** settled transactions.

## Real DSGame handler results (final binary)
Full run: 183/186 (`receipts/real-server-final.json`). One of the three failures was a harness fault (it tried to list equipped starting gear); the economic group was rerun with that fixed: 38/40 (`receipts/real-server-final-econ.json`). The two remaining failures are E2 collectability and E3.

Covered: exact/over/under/zero/over-maximum bids, invalid and unknown item ids, insufficient gil, full bag, Rare, lowest price and tie-breaking, single and 12-stack, simultaneous buyers, purchase vs cancel, purchase vs real DSSearch expiry, datagram replay (buys nothing) vs a new identical packet (a second purchase) and five rapid bids, logout/relog, abrupt disconnect, server restart, pending then settled on AH open, legacy path with the switch off, read-only pagination, missing triggers, MyISAM `ah_purchase_return`/`delivery_box`/`auction_house`, missing table.

**Client-visible** (XIHeadless parsing of real server packets, not a retail client): 0x04C result byte, gil and inventory snapshots, chat messages. Seller proceeds were observed in `delivery_box` and by the delivery-box take in E3.

**Independent database observations**: every scenario asserts gil and item accounting including owed obligations; state 2/4 rows are listed as `unsettled` in the receipts.

## Actual process death (TerminateProcess of DSGame)
| Point | Persisted after death | After restart |
|---|---|---|
| Before sale commit | rolled back, nothing changed | fresh bid works |
| Sale committed, before debit | state 2, not debited, no item | blocked; state 4 after 120 s; never repeated |
| Debited, before item | state 2, debited, no item | same |
| Item added, before finalisation | state 2, debited, item held | same (quarantined although the effects are complete) |
| Sale committed, before claim (state 0) | not debited | settled exactly once on zone-in |

## Model-adapter qualification
`tools/tests/ah-buy` 207/207 (`receipts/model-live.json`), with new PB15 (one open obligation). It caught a defect in the first version of the fix that the real-server matrix missed: reading obligations before the row lock made MariaDB snapshot isolation refuse a second concurrent buyer.

## Regression
See `receipts/regression.txt`.

## Not run or blocked
- Retail client; only XIHeadless.
- Bag filling between precheck and grant on the real server (single thread; model only).
- Unknown COMMIT on the real server (model proxy only).
- MariaDB process death; power loss.
- Two map processes; spending by trade, delivery or shop (only the listing fee was used).

## Also observed, not changed
The legacy sell handler (0x0B) does not check the item id against the slot and accepts slot 0, so gil itself can be listed. Pre-existing; recorded in the backlog.
