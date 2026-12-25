# CHOCOBO-RACING-MARIADB-1

Qualify the recurring-race repository protocol against the already-running local MariaDB service. Accepts SQLite checkpoint `bc7849b4193d46cc0e9cd1029246e449356c0e78`; does not repeat its SQLite campaign qualification.

## Scope and isolation

- Python `MariaDBRepository` implements the same publish/claim/commit/finish contract using InnoDB transactions, `SELECT ... FOR UPDATE`, authenticated serialized records, and monotonic row revisions.
- This adapter and `mariadb.sql` are qualification-only. They are not the proposed production schema, DSP migrations, or production integration.
- Bootstrap creates a randomly named, initially absent `qualification_chocobo_racing_<12 hex>` schema and `cqrq_<12 hex>` worker. The worker receives privileges only on that schema. It verifies the server identity, exact InnoDB table inventory, worker identity, and denial of access to `dspdb_fresh`.
- No gameplay rows are read or changed. The shared MariaDB service is not restarted or stopped. Fault injection terminates only qualification worker processes/connections.
- Failover and power-loss testing are explicitly excluded.

## Run

From the repository root, with Python 3.11, Lupa and `mysql-connector-python` installed:

```powershell
py -3.11 tools/chocobo-racing-sim/recurring/persistence/bootstrap_mariadb.py
py -3.11 -B tools/chocobo-racing-sim/recurring/persistence/qualify.py --mariadb --faults-only
py -3.11 -B tools/chocobo-racing-sim/recurring/persistence/qualify.py --mariadb
py -3.11 tools/chocobo-racing-sim/recurring/persistence/cleanup_mariadb.py
```

Bootstrap prompts for the local MariaDB administrator password. It writes randomly generated worker credentials and integrity key only under the ignored, project-local `tmp/chocobo-racing-mariadb-1/`. Keep that file until qualification and reconciliation have succeeded. The cleanup command requires the retained final proof, revalidates the schema, engines, grants and service identity, removes only the exact generated schema and worker, verifies their absence, then deletes the exact secret file. Do not run cleanup after an incomplete or failed final qualification.

## Qualification

The final receipt and qualification output are in [`evidence/`](evidence/). MariaDB 12.3.2 was identified as `DESKTOP-BGGRO04:3306`. The final MariaDB run passed:

- All nine crash edges, including process loss after committed publication/result/completion, with recovery and no duplicate logical result.
- Two simultaneous writers, one accepted claim, expired-lease replacement, stale and duplicate commit rejection, immutable published inputs, and schedule identity checks.
- An induced InnoDB deadlock using only two test connections; one transaction was rolled back as the victim and the other completed.
- Cache revision checks: publication revision `1`, claim revision `2`, stale snapshot invalidated, current snapshot accepted.
- Wrong integrity key, record tampering, incompatible versions, unavailable simulator, bounded recovery, and clock-regression protections.
- Two accelerated 24-hour campaigns: 86,400 ticks each, 96 completed/public results each, zero unavailable/quarantined rows, digest `674030142`; restart campaign used six abrupt worker exits and 98 physical simulations. All 98 published fields matched.

The SQLite checkpoint harness and unchanged Lua simulator/scheduler regression groups also passed after the adapter work. Initial MariaDB campaign attempts exposed an aggregate-query compatibility issue; those failure logs are retained unchanged beside the final successful receipt.

Reconciliation completed and the exact disposable resources were removed. Before cleanup the experiment schema contained 1 configuration row, 88 clock rows and 1,015 race rows. [`cleanup-receipt.json`](evidence/cleanup-receipt.json) records the removed schema/user and verifies their absence; the MariaDB service remained running and `dspdb_fresh` remained present. The randomly generated worker password and integrity key were deleted from the project-local temporary directory after the logs and receipts were preserved.

This proves the isolated adapter against local MariaDB 12.3.2 under process/transaction faults only. It does not qualify MariaDB failover, power loss, production deployment, scheduler leader election, or the normalized production schema.

## Closeout

Retain the evidence directory and this report. After successful reconciliation, the experiment schema, its three InnoDB tables, the schema-limited worker, and the local worker-secret file are removed. No disposable qualification database resource or secret remains; no worktree is removed. Repository changes remain local and unpublished per authorization.
