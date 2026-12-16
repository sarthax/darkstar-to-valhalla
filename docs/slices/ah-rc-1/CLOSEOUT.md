# AH-RC-1 closeout (2026-12-16)

- **Result:** options A, B, C CONDITIONAL GO (PACKAGES.md). Draft PRs #104 (C) and #105 (B); A is PR #91. Nothing merged or deployed.
- **Tested binaries (option C), SHA-256, DSGame then DSSearch:** 2bf76f943b8733a0b2ef371b44a27edfd2fb3333cadeac351b15679fe00a0c71 9c1cbedd8599828ae083a77a429903276f694b51e94c5c46aa98f841f1e4745a
- **Resources:** local MSVC builds; disposable MariaDB, DSConnect, DSSearch, DSGame and test client on loopback ports.
- **Retained:** receipts/ in this folder; the legacy-safety worktree (branch of PR #105).
- **Removed:** disposable databases and runtimes, index benchmark instance, pagination build worktree, build outputs.
- **Incident:** a Windows line-ending bug in the test process list left a test database and DSConnect running and blocked
  one run; both were identified by path, stopped, and the harness fixed. The live server was not touched.
- **Remaining:** retail-client acceptance; owner review and any merge or deployment decision.
