# AH-GIL-1: funded purchase settlement (issue #101)

Builds on AH-BUY-2 (PR #102). `ah_purchase_ledger` stays 0 by default. Nothing is deployed or applied to any live database.

## Result

The seller is now paid only after the buyer's gil debit and item have been written and read back. A purchase that is
interrupted before any write is cancelled and the listing is restored. Both E2 and E3 are resolved within the AH
subsystem; no inventory, gil-persistence, engine or trigger change was needed.

## Phase A: persistence assessment

- `char_inventory` is MyISAM like 88 of the 97 tables defined in `sql/`. History shows no recorded reason, and no
  engine-specific use was found (no `LOCK TABLES`, `INSERT DELAYED`, full-text index or MyISAM auto-increment).
- Gil is the `char_inventory` row location 0, slot 0. The logged-in character's memory is authoritative:
  `charutils::UpdateItem` writes the **absolute** quantity from memory on the shared autocommit connection.
- Inventory functions all use the global `SqlHandle`; the managed transaction sessions are separate connections.
  Converting the table therefore does not put any inventory write inside an AH transaction.
- The `auction_house_buy` trigger pays the seller only on an update with `sale <> 0`. Reserving with `buyer_name` set
  and `sale = 0` defers payment with the trigger unchanged, and legacy rows never have that combination.

## Phase B: state machine

| Stage | `auction_house` | `ah_purchase_return.state` |
|---|---|---|
| Reserved, payment pending | `buyer_name` set, `sale=0` | 0, then 1 (claimed) |
| Debit and delivery in progress | reserved | 2 |
| Paid and delivered, seller proceeds pending | reserved | 3 |
| Completed (seller paid) | `sale=bid` | 3 |
| Safely aborted | back on sale | row moved to `ah_purchase_abort` |
| Uncertain, operator needed | reserved | 4 (or a stale 2) |

"Payment confirmed" and "item delivery" are one step (state 2): the adapter debits, adds the item and reads both rows
back. Any mismatch is uncertain.

Rules:
- Reserve: one InnoDB transaction (listing lock, reservation, obligation). Selection and bid pricing are unchanged.
- Finalize: listing lock, obligation lock, `sale=bid`; the trigger pays in the same statement. Guarded by `sale=0`.
- Abort: only states 0 and 1 (no attempt was ever recorded) and only while `sale=0`.
- Cancel, expiry, other buyers and history all skip reserved listings.
- One open purchase per buyer is enforced by a unique key on a generated column, not only by the map thread.

Who runs the recovery steps: the buyer at zone-in and on opening the AH (complete, or cancel if it cannot be honoured);
buyer or seller at the same points and DSGame at startup (pay pending proceeds, cancel reservations unattempted for
300 s). There is no periodic timer.

## Phase C: InnoDB experiments (`receipts/innodb-feasibility.json`)

| | MyISAM | InnoDB |
|---|---|---|
| Debit survives rollback or client death | yes (cannot roll back) | no (rolls back) |
| Server's absolute write erases a transactional debit | yes | yes, after waiting 1.47 s |
| Single-row updates per second, 1 / 8 clients | 3275 / 6300 | 568 / 2762 |

The throughput figures are from one 5 s run each on a development PC with `innodb_flush_log_at_trx_commit=1`; they show
direction, not capacity. The real server ran the purchase, concurrency, session and economic groups with InnoDB
`char_inventory`: 137/137 (`receipts/real-server-innodb.json`), so no compatibility break was seen there.

## Phase D: recommendation

| Approach | Verdict |
|---|---|
| 1. Reservation and deferred seller settlement | **Chosen and implemented.** AH-only, legacy path unchanged |
| 2. Durable gil reservation | Rejected: every gil-spending path would have to honour it |
| 3. InnoDB `char_inventory` and a transactional purchase | Not now: needs a migration, moving inventory writes into the AH transaction, and memory reconciliation |

## Invariants and limits

| Invariant | How |
|---|---|
| No payout without funding | `sale` is set only from state 3 |
| No duplicate debit or delivery | one claim per row; state 2 is never repeated |
| No duplicate proceeds | `sale=0` guard under row lock |
| No cancel or expiry of a reserved listing | `buyer_name` filter in every delete path |
| No history for an aborted purchase | history requires `sale != 0` |
| No automatic replay or refund of ambiguous writes | states 2 and 4 are only resolved by an operator |

Limits:
- **Durability is that of MyISAM.** The read-back proves the database accepted the debit, not that it reached disk. After
  a power or host failure a debit can be lost while the InnoDB records survive, leaving the seller paid and the buyer
  uncharged.
- State 2 or 4 keeps the listing reserved and the seller unpaid until an operator acts. A stale state 2 becomes 4 only
  when the buyer returns. Operator statements: `sql/slices/ah-gil-1/operator_completed.sql` and `operator_cancel.sql`
  (set `@listing` first).
- A reserved listing still shows in the seller's own list and counts toward the listing limit.
- Deploy DSGame and DSSearch together: an old DSSearch shows a reserved listing in sale history.
- Before setting `ah_purchase_ledger=0` again, let open rows drain: the sweeps stop with the switch (reservations stay
  protected, but unsettled).
- Schema: `sql/slices/ah-buy-1/ah_purchase_return.sql` changed in place (new column, unique key, audit table). It has
  only been applied to disposable databases; a database holding the old table must be rebuilt first.
- Not tested: retail client, two DSGame processes, MariaDB process death or unknown COMMIT on the real server, the
  history query through a client, character deletion with an open reservation, gil spent by trade or NPC shop.

## Evidence

- `receipts/real-server.json`: real DSConnect, DSSearch, DSGame and XIHeadless clients, all groups.
- `receipts/model-live.json`: repository and consumer on disposable MariaDB with a model inventory adapter.
- `receipts/real-server-legacy-paths.json`: legacy cancel and buy with both switches off.
- `receipts/regression.txt`: earlier suites on the final source.

The first full real-server run found a defect in this change: the startup sweep ran before the database connection
existed and DSGame exited. It was moved to the end of startup; the database-level suite does not cover that path.

AH-BUY-2 receipts are unchanged and describe the previous behaviour (seller paid at sale).
