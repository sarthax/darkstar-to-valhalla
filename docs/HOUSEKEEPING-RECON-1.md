# HOUSEKEEPING-RECON-1

Primary assignment: `sarthax/NES2PCE-Enhanced`, coordination record `coordination/HOUSEKEEPING-RECON-1/assignment.md`, accepted baseline commit `ace4b561`.

## Source and candidate identities

This review uses a clean checkout of `sarthax/darkstar-to-valhalla`, origin `https://github.com/sarthax/darkstar-to-valhalla.git`, fetched `main` `f1b568a47d21e45942e701f164b2566d379e20d5`; dedicated documentation branch `docs/housekeeping-recon-1` starts there. No local production database, server configuration, credentials, client assets or unrelated files were copied.

Remote PR census:

| PR | Candidate head | Base |
|---|---|---|
| #104 | `973dcd521d78cdbf91590005f4b3008a782886ff` | `codex/ah-gil-1` (#103) |
| #105 | `7ae25942d3341f1874fa0be6dcef510cf1e654bb` | `main` |
| #106 | `99879842c5f6e91a1df81133ec2b115fea35a1cd` | `main` |
| #107 | `f958bb908c6f05436af20ecaf3d21ea4ecf6f341` | `main` |
| #108 | `7152516c27474e7515629c6b4acf6e762277d791` | #107 branch |
| #109 | `3f1cb92f81218359067391ee779da4d6e5e09d74` | #108 branch |
| #110 | `5d1cb1de1061c32dd3c00cee60031af87446f8b0` | #109 branch |
| #113 | `2c13b8c4f6e25681fe845f61d46bb036740ceaf8` | #110 branch |
| #114 | `220be8e3c113e8efeae781946a687949f1fb2c05` | #110 branch |
| #115 | `064d816040a714d03f2b83a20d90c2231c0cc1bd` | #114 branch |
| #116 | `a585a6eb24c00854db5791f5a1271d5169c36a4b` | #115 branch |

The clean clone independently verified by Git ancestry that #113 head is an ancestor of #115 head and #115 head is an ancestor of #116 head. The #115 first-parent/graph history contains merge commit `9103a6dab3` for the #113 betting-safety change, so the history-preserving incorporation is established. The #116 PR base is the exact #115 candidate head. This verifies ancestry only, not runtime behavior. #116 remains the current integration candidate; #115 remains the previously qualified reference. Do not close intermediate PRs.

## Candidate and acceptance review

- #106 is Lua-only in runtime changes (`scripts/commands/chocobo.lua`, `scripts/globals/chocobo_raising*.lua`); it also adds offline/live harnesses and updates the slice roadmap. On exact head `99879842c5f6e91a1df81133ec2b115fea35a1cd`, independently ran `py -3.11 tools/tests/chocobo-raising/test_handkerchief.py`: **7/7**, Python 3.11.9, lupa 2.8, synthetic Lua runtime. Coverage exercises day-seven handout, cure/whistle exclusion, day progression/return, one-time cured scene, hand-in day/zone conditions, leaving the chocobo, and cured-chick whistle search. Persistent state is `ChocoboHandkerchief` in a character variable, but stubs do not verify persistence through restart/reconnect/database recovery. The PR-reported headless disposable-DB **11/11** was not rerun. Retail client/event IDs/odds remain unverified and no retail acceptance follows from the offline pass. Local-only log and manifest: `D:\NES2PCE-Enhanced\evidence\HOUSEKEEPING-RECON-1\tests\ffxi-pr106`.
- #105 is the targeted legacy AH option. On exact head `7ae25942d3341f1874fa0be6dcef510cf1e654bb`, independently built and ran its existing pure helper test with MSVC 19.29.30159 / C++17: **17 checks, 0 failures** for `ah_listing_rules.h`. This does not cover packet/database integration, expiry or retail. The PR-reported real-server **28/28** remains unverified. InnoDB is required for `auction_house` and `delivery_box`; expiry refuses otherwise. Treat that engine/schema prerequisite, conditional item identity protection and multi-server listing concurrency as explicit deployment/acceptance blockers; no production DB conclusion. Test evidence and build output are local under HOUSEKEEPING-RECON-1; repository `tmp/` runner was avoided.
- #104 is the enhanced AH release candidate and offers three adoption packages in `docs/slices/ah-rc-1/PACKAGES.md`. PR reports model **312/312**, full real-server campaign **266/266**, indexed variant **137/137**; reports are not independently reproduced here. All three remain conditional, retail acceptance outstanding, and no merge/deploy/activation is authorized.
- #115 PR reports Windows disposable-stack results across helper/model/live/spectator/betting/recovery and HMAC vectors, but explicitly leaves Linux, graceful shutdown, failover/lost-COMMIT-ack, real-server fault injection and retail rendering unqualified.
- #116 PR reports the 2-second DB timeout and backoff and spectator lifecycle **10/10**, but states the post-fix stall reduction was not conclusively measured and `live_racing`, `live_circuit`, and `live_betting` were not rerun after its C++ change. Preserve #115 as reference; do not treat #116 as accepted. Outstanding regression, database stall measurement, fault-injection, Linux and retail gates remain open.

PR bodies and status checks are authenticated remote metadata. #106 7/7 and #105 17-check pure-helper offline results are independently reproduced here; #106 11/11, #105 28/28 and #104/#116 counts remain PR-reported.

## Acceptance boundaries

- #104: retain all three Auction House adoption options and retail acceptance requirements; no acceptance status is inferred from the PR title or reported tests.
- #105: helper logic passed 17/17 offline checks on exact head. Still require separate packet/database, expiry, InnoDB deployment, concurrency and retail acceptance; PR-reported 28/28 remains reported only.
- #106: 7/7 exact-head offline regression independently reproduced; separate restart/reconnect persistence and retail checks remain outstanding. Stubbed state transitions do not qualify DB durability, and the PR-reported 11/11 was not rerun.
- #107–116: verify full Racing ancestry, specifically incorporation of #113 into #115 and relationship of #116 to that preserved reference. Preserve outstanding regression planning and database stall, fault-injection, Linux and retail acceptance gaps.
- No database, live server or client execution is authorized here. Reported tests remain reported unless independently reproduced against the exact immutable candidate.

## Publication constraint

The source `AGENTS.md` requires pushes to remote `valhalla` and prohibits pushes to `origin`; the clean clone currently has only `origin` configured. Do not push until the repository-specific remote constraint is resolved. No PR is closed, merged or retargeted.
