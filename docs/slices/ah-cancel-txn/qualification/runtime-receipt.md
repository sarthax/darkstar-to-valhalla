# AH-TXN-1B runtime qualification receipt (sanitized)

Product candidate `d458d0813581c79e0a24fe0639f32aa78b6bf8f9` (tree `051d88c9ff3c9d7e330209e70e4eacb39e0dbc8d`); runner head `00bdcf9be5df5fb9db3a2ca6dd9fd2be653e9431`.
Server: MariaDB 12.3 (Windows), private datadir, loopback 33917, fault proxy 33918, `innodb_lock_wait_timeout=4`, restricted generated users, synthetic fixtures only. No existing database was accessed.

Result: **99/99 checks passed** (run 5). Runs 1-4 failed in harness setup before any scenario ran (auth plugin x2, init-file statement parsing, SQL comment flattening); no product defect was observed.

| Scenario | Checks | Passed |
|---|---|---|
| S00 | 8 | 8 |
| S01 | 9 | 9 |
| S02 | 7 | 7 |
| S03 | 7 | 7 |
| S04 | 5 | 5 |
| S05 | 6 | 6 |
| S06a | 6 | 6 |
| S06b | 8 | 8 |
| S07 | 7 | 7 |
| S08-commit | 17 | 17 |
| S08-rollback | 17 | 17 |
| S09 | 2 | 2 |

## Check names (all passed)

- **S00**: fact:admit.ok; fact:admit.ok; fact:cancel.outcome; fact:cancel.reason; fact:reconcile.outcome; fact:reconcile.reason; fact:reconcile.unresolved; bad_schema_nothing_mutated
- **S01**: commit_reached_proxy_and_held; observer_sees_neither_change_before_commit; fact:cancel.outcome; fact:cancel.reason; both_changes_visible_together; other_listing_untouched; one_insert_one_delete_one_commit; myisam_sentinel_unchanged; no_statement_names_inventory_or_delivery
- **S02**: commit_reached_proxy_and_held; purchase_blocked_while_cancel_holds_row; fact:cancel.outcome; purchase_affected_zero_rows; entitlement_exists_listing_gone_no_sale; myisam_sentinel_unchanged; no_statement_names_inventory_or_delivery
- **S03**: purchase_claimed_row; fact:cancel.outcome; fact:cancel.reason; no_entitlement_listing_sold; no_write_statement_sent; myisam_sentinel_unchanged; no_statement_names_inventory_or_delivery
- **S04**: fact:first.outcome; fact:second.outcome; one_entitlement_one_write_pair; myisam_sentinel_unchanged; no_statement_names_inventory_or_delivery
- **S05**: commit_reached_proxy_and_held; second_cancel_waits_on_first; one_committed_one_already_cancelled; single_entitlement; myisam_sentinel_unchanged; no_statement_names_inventory_or_delivery
- **S06a**: fact:cancel.outcome; fact:cancel.reason; db_unchanged_after_cut; no_commit_sent_no_replay; fact:cancel.outcome; locks_were_released_new_attempt_commits
- **S06b**: fact:cancel.outcome; fact:cancel.reason; fact:cancel.reconciled; fact:cancel.unresolved; db_unchanged; one_commit_dropped_never_replayed; myisam_sentinel_unchanged; no_statement_names_inventory_or_delivery
- **S07**: fact:cancel.outcome; fact:cancel.reconciled; fact:cancel.unresolved; durable_both_changes; ack_suppressed_one_commit_one_write_pair; myisam_sentinel_unchanged; no_statement_names_inventory_or_delivery
- **S08-commit**: orphaned_sync; server_txn_pending_nothing_visible; fact:a_cancel.outcome; fact:a_cancel.reason; fact:a_cancel.unresolved; released_sync; fact:b_reconcile.outcome; fact:b_reconcile.reason; fact:b_reconcile.unresolved; fact:b_cancel.reason; fact:b_reconcile2.outcome; fact:b_reconcile2.unresolved; fact:b_cancel2.outcome; durable_after_release; orphan_commit_never_replayed_by_repository; myisam_sentinel_unchanged; no_statement_names_inventory_or_delivery
- **S08-rollback**: orphaned_sync; server_txn_pending_nothing_visible; fact:a_cancel.outcome; fact:a_cancel.reason; fact:a_cancel.unresolved; released_sync; fact:b_reconcile.outcome; fact:b_reconcile.reason; fact:b_reconcile.unresolved; fact:b_cancel.reason; fact:b_reconcile2.outcome; fact:b_reconcile2.reason; fact:b_cancel2.outcome; single_entitlement_after_explicit_new_attempt; orphan_commit_never_replayed_by_repository; myisam_sentinel_unchanged; no_statement_names_inventory_or_delivery
- **S09**: instance_dir_removed; ports_closed

## Cleanup
server stopped by its own pid, instance directory removed, ports 33917/33918 verified closed, no server process left.

## Not qualified
MariaDB 10.11/Linux; shared auto-reconnecting connection; real process restart; return consumer; gameplay wiring.

Raw proxy statement logs, server logs and observer snapshots were retained outside Git (review package R3) and are not published here.
