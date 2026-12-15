# Auction House Pagination — Coordination and Qualification Receipt

## Candidate lineage

| Purpose | Commit | Tree |
|---|---|---|
| Published pagination/cancellation hardening | `6de2263737c0a929e0736cc3567462270f91a011` | `d291e5ca0f5cf41138779d48a15280eaf95b5c6d` |
| Recommended code candidate: automatic-opening correction included | `5e116cea4bdeb71bb2b004e952692a17230853d3` | `0eb0eff8d0eb49fdcc6cf86104c6bb0a9e7e4e4c` |
| Isolated occupancy-reset experiment; excluded from candidate | `0de9544c72f01ea1b9bf75014815c8d4be73029f` | `7ef332f525b05c69839d3de50cce455fcdc27f1b` |

The closeout branch is based on the recommended code candidate. Later
experiment commits remain preserved on `codex/ah-pagination-hardening-1-review`.
No history was rewritten, and no experiment source was deleted.

## Owner-reported manual results

- Automatic Sales Status opening correction: **PASS**.
- Pagination and cancellation during Pass B: **PASS**.
- Restoring Sell after occupancy reset: **FAIL**. Closing/reopening AH did not
  restore selling; additional sales remained blocked after activation; zoning
  cleared the restriction.
- These are isolated-environment owner observations, not live production
  qualification. The client-side error message and whether blocked Sell clicks
  transmit a request remain unverified.

The Pass A log snapshot and its recorded SHA-256 are documented in the
occupancy-experiment handoff at
`docs/slices/ah-pagination-poc-1/EXPERIMENTAL-OCCUPANCY-RESET-HANDOFF.md` on
the experiment-history branch. The separate runtime evidence is retained under
`D:\FFXI\Experiments\AH-PAGINATION-POC-1D\log\`. Do not alter or clean up these
receipts as part of this closeout.

## Offline qualification

- Focused test: compiled `tools/tests/auction_display_test.cpp` with the Visual
  Studio 2026 x64 developer environment and ran it. Result: **PASS** (all
  assertion groups). Executable:
  `tmp/ah-pagination-closeout-20261214/auction_display_test.exe`, SHA-256
  `9CF604CB39411C7F7E6D210DBD5B9816C5FCF0911C1C79088B394AAD29918479`.
- Release x64 build: `win32/vcxproj/DSGame-server.vcxproj`, configuration
  `Release|x64`, using Visual Studio 2026 MSBuild and the installed v142 toolset.
  Result: **PASS**, 0 errors (992 warnings, including existing conversion,
  deprecation, and linker-option warnings). Executable:
  `tmp/ah-pagination-closeout-20261214/bin/DSGame-server_64.exe`, SHA-256
  `588579C5EE1E09283B3237ACC3DC0B555C7581C68D8E3F8BDB3F8E3E72A63C83`.
  `dumpbin /headers` verified `8664 machine (x64)`. Build log:
  `tmp/ah-pagination-closeout-20261214/release-x64-build.log`; its generated
  `GIT_VER` records code candidate `5e116cea4bdeb71bb2b004e952692a17230853d3`.
- No live server, game client, database, historical fixtures, or gameplay data
  were used or changed for this closeout.

## Resource and evidence accounting

- Expected use: one focused test compile/run, one Release x64 build, and
  project-local temporary outputs only.
- Actual use: one focused compile/run and one Release x64 build. Retained test
  executable/object, map-server executable/PDB, build log, and generated
  `GIT_VER` under `tmp/ah-pagination-closeout-20261214/`. The temporary copied
  `get_git_ver_win.bat` build helper was removed from that output directory
  after the build. No pre-existing artifacts or experiment receipts were
  removed.
- Final disposition: stop after independent offline review. No merge, push,
  production deployment, live test, DB mutation, fixture reseed, or client
  experiment is authorized.
- Remaining cleanup owner: operator may remove the specifically listed
  project-local qualification outputs when no longer needed; retained
  occupancy-experiment evidence remains under its existing owner and retention
  decision.

## Results

Qualification completed on code candidate
`5e116cea4bdeb71bb2b004e952692a17230853d3`, tree
`0eb0eff8d0eb49fdcc6cf86104c6bb0a9e7e4e4c`. Closeout documentation is recorded
in a separate docs-only commit and does not alter the qualified code.
