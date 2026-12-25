# MariaDB predecessor reconciliation

Recorded before DSP server integration began.

- DSP/checkpoint parent: `bc7849b4193d46cc0e9cd1029246e449356c0e78` (`feat: qualify durable offline chocobo race recovery`), parent `2df891eef890f14966b08426c892d019e27c641f`.
- Accepted chain: DSP base `f1b568a47d21e45942e701f164b2566d379e20d5`; simulator `97037d1edcf4c4c2474442ed843bcdafa8bae83c`; recurring engine `2df891eef890f14966b08426c892d019e27c641f`; SQLite persistence `bc7849b4193d46cc0e9cd1029246e449356c0e78`.
- MariaDB candidate: content bundle SHA-256 `ed3348583d01fd8fb1af236acd4c107485e3541c09e8be95dfca66439add1f7d`. This is a canonical SHA-256 over the sorted lines `<repository-relative path> <lowercase per-file SHA-256>\n` for:
  - `tools/chocobo-racing-sim/recurring/persistence/bootstrap_mariadb.py` — `cd722d94142d93a45a07f3669a7642e637f9fd62d81afe17ad5a6e0601b3804d`
  - `tools/chocobo-racing-sim/recurring/persistence/cleanup_mariadb.py` — `633c9f3e66409018f1212f96c4f8dfc972d0fbdee93285aab4d08c73a6b64c39`
  - `tools/chocobo-racing-sim/recurring/persistence/mariadb.sql` — `ea4fb34ce9ea29b6e60a6be8f0a0f9d3e433874d224a295a69ed2cc6ea1109b6`
  - `tools/chocobo-racing-sim/recurring/persistence/mariadb_repository.py` — `103bd15e8f9d6481afc200ebedadaad67faf2a54c594f8246368ccb596007038`
  - `tools/chocobo-racing-sim/recurring/persistence/qualify.py` — `64d2399cf29fe3d66a32918be691f6e5d19ff3b1bcc6a50e908780d9338fa6fa`
- Local qualification: MariaDB 12.3.2, `DESKTOP-BGGRO04:3306`; 9 abrupt-exit transaction edges; two-worker competing claim/fencing tests; one induced InnoDB deadlock; one revision/cache-invalidation scenario; identity, tamper, bounded recovery and cursor tests; two accelerated 86,400-tick campaigns. Each campaign completed 96/public results with digest `674030142`; the restart campaign had six worker exits, 98 physical simulations, and the 98 fields matched.
- Accepted SQLite/Scheduler/Simulator results: 18 recurring-engine groups and 11 simulator groups passed; SQLite baseline/restart campaigns each recorded 86,400 ticks and 96 completed results.
- Cleanup receipt: [`../chocobo-racing-mariadb-1/evidence/cleanup-receipt.json`](../chocobo-racing-mariadb-1/evidence/cleanup-receipt.json). It records removal of schema `qualification_chocobo_racing_bc6cd487834e`, worker `cqrq_071a40b4d244@127.0.0.1`, and pre-cleanup table counts `clock=88`, `configuration=1`, `race=1,015`. The shared MariaDB service remained running; `dspdb_fresh` remained present and its gameplay records were not read or modified.
- The original MariaDB logs, bootstrap receipt, cleanup receipt, and SQLite regression receipt were copied unchanged into `docs/slices/chocobo-racing-mariadb-1/evidence/`. The exact candidate files listed above are copied into this worktree before integration edits.
