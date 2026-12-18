# RACING-BET-SAFE-1 — source candidate (issue #112)

**HOLD for activation.** Independent successor to #110 head `5d1cb1de1061c32dd3c00cee60031af87446f8b0`. Do not reset/rebase the phase-3 betting worktree: unpublished spectator changes are there. This branch changes no spectator, simulator, scheduler, inventory mutation API or AH implementation.

## State contract

| State | Pool membership | Meaning / recovery |
|---|---|---|
| pending | no | no charge intent; stale pending may be voided |
| charge_try | no | debit may or may not have occurred; no automatic replay/refund |
| charged | no | debit confirmed in memory and DB; no issue intent recorded; eligible for guarded refund after 60 s if no ticket exists |
| issue_try | no | ticket insertion may have occurred; manual reconciliation only |
| issued | yes | debit and exact persisted ticket verified |
| void_try | no | refund of unissued charge uncertain; do not replay |
| paywin_try / payref_try | yes | ticket consume / gil credit attempted or acknowledgement unknown; no automatic replay |
| dispose_try | yes | ticket removal uncertain; no automatic replay |
| paid / refunded / disposed | yes | terminal issued wager |
| void | no | terminal unissued wager |

A compare-and-set transition must succeed before each nontransactional attempt. A lost acknowledgement at intent admission means no effect is called, even if the intent committed. A lost final acknowledgement may leave either the intent or terminal state; neither is replayed. For a confirmed charge whose issue admission fails before commit, recovery can refund only via its own durable intent. Native `delGil` return alone is insufficient: online gil and persisted currency row must both agree before and after. Ticket issuance verifies the exact serialized bytes, and redemption checks the actual current trade via a read-only native snapshot before consuming it. The pool cache is invalidated before issuance. The full race number is bound to the counter event, not just the wrapped display number. Serial overflow, malformed lanes, stale menus and new purchases by buyers with unresolved attempts are refused.

## Operator visibility, not automatic correction

`!chocorace recover` reports unresolved attempts and refunds only confirmed charges that have not started ticket issuance. For an administrator on a stopped disposable server, inspect the row and inventory/economic records; the current balance alone cannot establish historical mutation success.

```sql
SELECT serial,race_no,pair,quills,cost,buyer,redeemer,state,payout,created,updated
FROM circuit_wager
WHERE state IN ('charge_try','issue_try','void_try','paywin_try','payref_try','dispose_try')
ORDER BY serial;
```

No write-side operator tool is qualified here. Document an audited, explicit disposition with supporting evidence before any manual adjustment; never assume a missing ticket means no ticket was issued or that a pending payout was not already paid. MyISAM read-back does not prove disk durability after a host outage. This deliberately favors stopping an uncertain operation over duplicating it; a player may require administrator assistance to recover gil or a ticket. A small, safe manual resolution procedure remains a release gate.

## Schema and compatibility

The candidate uses schema marker 2 with the same columns. A fresh disposable install of 003 creates v2; re-running against a database with a v1 marker retains v1 and keeps counters closed. **Do not upgrade v1 rows automatically**: an old claimed row may already have paid. Verify a non-destructive migration/retirement procedure if any v1 ledger exists. No database engine conversion. Betting requires InnoDB wager table and racing must be enabled. No production import or activation.

## Verification

- Focused Lua 5.3 (LuaTeX) test of the actual mutation helper: **95/95 assertions**, covering five signed mutation types across ten success/fault edges including before/after commit acknowledgement and before/after effect; CAS prevents replay in the model. Helper blob `a27da04210c9cd5cda807df4b9ff418e680f4336`; test blob `d92a8eb82ae9dda983ee21f77f4d2cdd2c80dcc6`.
- The existing Windows MariaDB model and real-server harness are adapted to the new conservative state policy, but **not executed** for this successor. No C++ full build, LuaJIT/MariaDB integration, actual packet test, retail client or power-loss test performed.
- Earlier #110 63/63 and 26/26 apply only to its old tree.

## Required local qualification before accepting

1. Windows Release build; verify the current-trade snapshot for exact trade, replacement/cancel, wrong slot/quantity/serial and callback after event close; confirm native code compiles against actual DSP headers.
2. Run helper test, `test_betting.py`, `live_betting.py`, previous circuit and racing suites. Correct harness issues without weakening economic assertions.
3. Reproduce both before/after-effect failures for charge, issue, trade removal, winning/refund credit, disposal and final SQL; lose the real database acknowledgement where feasible. Verify no second grant/refund, no uncharged issued ticket, no payout on an unconfirmed debit. Confirm known charged/no-issue refund, expiry, wrap, stale counter window, invalid pair and serial overflow.
4. Verify real player-to-player ticket transfer, recovery after restart, stable pool at closing, completed-only payout and absence of fabricated odds. Confirm held states remain visible, manual reconciliation is safe, and feature-disabled/old-schema behavior.
5. Do not merge or activate; publish exact successor receipt and disposition. Integrate with the preserved spectator work by a history-preserving merge after its local qualification.

This is a bounded source correction, not an end-to-end exactly-once transaction claim.
