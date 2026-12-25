# DSP-Valhalla restart roadmap

Remote audit: 2026-12-11, main [f1b568a](https://github.com/sarthax/darkstar-to-valhalla/commit/f1b568a47d21e45942e701f164b2566d379e20d5). This is a proposed restart sequence, not a release decision, live test authorization or assertion about the deployed Valhalla server.

## Status update 2026-12-24

This section supersedes the dated snapshots below where they differ. `main` is still `f1b568a` (2026-10-29): nothing listed here has been merged.

| Work | Where | State | Next step |
|---|---|---|---|
| Chocobo Raising (slices 1-5) and mounts | `main` | Merged; partial runtime evidence | Six guild-shop Lost Chick owners; retail-client checks; [current list](slices/chocobo-raising-core/ROADMAP.md) |
| Crying handkerchief | `feature/chocobo-raising-core`, [#106](https://github.com/sarthax/darkstar-to-valhalla/pull/106) (draft) | 7 offline and 11 test-client checks reported passing; no retail-client check | Retail check, then merge decision |
| Chocobo Racing: schedule, boards, betting, spectating, Circuit grounds | [`feature/chocobo-racing`](https://github.com/sarthax/darkstar-to-valhalla/tree/feature/chocobo-racing) `7887bd294a` (contains [#107](https://github.com/sarthax/darkstar-to-valhalla/pull/107)-[#116](https://github.com/sarthax/darkstar-to-valhalla/pull/116)) | Tested in the retail client on a combined Auction House and racing test build, including a winning payout | Build and run the branch on its own, then a merge decision |
| Auction House safety and pagination | [#89](https://github.com/sarthax/darkstar-to-valhalla/pull/89)-[#105](https://github.com/sarthax/darkstar-to-valhalla/pull/105) (drafts) | Conditional; three adoption options in #104 | Owner choice of package and retail acceptance |
| Trust research and adapters | [#65](https://github.com/sarthax/darkstar-to-valhalla/pull/65)-[#75](https://github.com/sarthax/darkstar-to-valhalla/pull/75) (drafts) | Offline and source-only | Unchanged |
| Housekeeping review of #104-#116 | [#117](https://github.com/sarthax/darkstar-to-valhalla/pull/117) (draft) | Ancestry and two offline suites checked | Review |

Racing open items: two-viewer, disconnect and zone-out checks; rain that stayed on screen after a rainy race (rainy races now display as dry, still being watched); Linux build and database fault cases from the release backlog; player-owned chocobos entering races.

## Sources of truth

- [Tagged slice catalog](slices/STATUS.json): historical tag and retained branch inventory.
- This roadmap: work packages, evidence gaps and proposed priorities.
- [Valhalla Roadmap — Project #1](https://github.com/users/sarthax/projects/1): planning view. Its item/field state was not accessible to the remote audit; reconcile manually or with an authorized project-capable client.
- [Unified Agent Work Board — Project #2](https://github.com/users/sarthax/projects/2): agent execution queue. Existing [add-to-project workflow](../.github/workflows/add-to-project.yml) targets #2, not #1. Do not redirect it or dispatch workers as part of this change.

Track integration (ancestry or verified equivalent content), development disposition, qualification (none/partial/qualified with dated evidence), and portability (dependencies and exact base) independently. Preserve existing issue history, branches, tags and historical evidence. A closed historical issue or integrated branch does not prove feature completeness.

## Remote reconciliation snapshot

84 branches including main: 71 non-main branch heads reachable from main; 11 development branches with unique commits; historical upstream master separately divergent. Eight open PRs and 51 open non-PR issues before this reconciliation issue/PR. At this remote snapshot local checkouts and evidence were unknown; see the dated local recovery update below. Deployed DB/build state remains unverified.

| Unique development branch | Ahead of audit main | Disposition |
|---|---:|---|
| feature/wardrobe5-8-v1 | 37 | Paused; preserve [handoff](https://github.com/sarthax/darkstar-to-valhalla/blob/feature/wardrobe5-8-v1/docs/slices/wardrobe5-8/HANDOFF.md) |
| feature/furnishing-acquisition-audit | 15 | Unfinished drafts; [audit](https://github.com/sarthax/darkstar-to-valhalla/blob/feature/furnishing-acquisition-audit/docs/furnishings/README.md) |
| fix/inventory-sort-invalid-container-20261018 | 1 | Draft [#51](https://github.com/sarthax/darkstar-to-valhalla/pull/51) |
| feature/survival-guides-v5 | 1 | Core Lua/import files identical to main; reconcile npc_list delta, including unrelated Voidwatch edits |
| codex/64-trust-architecture-gap-audit | 2 | [#65](https://github.com/sarthax/darkstar-to-valhalla/pull/65) |
| codex/66-trust-policy-reference | 8 | [#67](https://github.com/sarthax/darkstar-to-valhalla/pull/67) |
| codex/68-trust-adapter-contract | 5 | [#69](https://github.com/sarthax/darkstar-to-valhalla/pull/69) |
| codex/70-trust-policy-adapter-integration | 18 | [#71](https://github.com/sarthax/darkstar-to-valhalla/pull/71); overlapping predecessors, review dependencies |
| codex/72-trust-role-capabilities | 6 | [#73](https://github.com/sarthax/darkstar-to-valhalla/pull/73) |
| codex/74-valhalla-pet-trust-handoff | 2 | [#75](https://github.com/sarthax/darkstar-to-valhalla/pull/75) |
| docs/automated-testing-research-20261020 | 1 | [#57](https://github.com/sarthax/darkstar-to-valhalla/pull/57) |

Historical master is an upstream reference, not a merge candidate. Do not bulk-merge divergent branches.

## Proposed work order / Project #1 reconciliation

These are proposed planning items; reuse existing cards and issue numbers where possible. Do not set Ready, Done, assignees, dates or qualification based only on this table.

| Order | Work package | Existing records | Proposed disposition / exit condition |
|---:|---|---|---|
| 1 | DSP-VALHALLA-RECON-1 | Local agent inventory | Initial inventory reported; preservation/reconciliation and remaining audit gaps pending (see dated update) |
| 2 | DSP-SLICE-RECON-1 | [#85](https://github.com/sarthax/darkstar-to-valhalla/issues/85) | Documentation review: align catalog, README, feature status and board |
| 3 | DSP-SAFETY-FIX-1 | [#51](https://github.com/sarthax/darkstar-to-valhalla/pull/51), [#60](https://github.com/sarthax/darkstar-to-valhalla/issues/60) | Review inventory sort guard and ambiguous two-safe garden mutation separately; offline/build gates before runtime |
| 4 | SURVIVAL-GUIDES-COLLAB-1 | [#40](https://github.com/sarthax/darkstar-to-valhalla/issues/40), [#42](https://github.com/sarthax/darkstar-to-valhalla/issues/42), [slice](slices/survival-guides/README.md) | Core integrated; retain historical closed issues, track new collaboration and qualification separately. Reconcile local test/server-sync fixes first; obtain contributor's exact base, three arrival fixes, payment fix and 98-destination evidence |
| 5 | MOG-TABLETS-CLOSEOUT-1 | [#24](https://github.com/sarthax/darkstar-to-valhalla/issues/24), [#25](https://github.com/sarthax/darkstar-to-valhalla/issues/25), [status](slices/mog-tablets-super-kupowers/KUPOPOWER_STATUS.md) | Integrated; additional historical captures located, coordinate mining and qualification pending |
| 6 | CHOCOBO-RAISING-CLOSEOUT-1 | [#55](https://github.com/sarthax/darkstar-to-valhalla/issues/55), [#83](https://github.com/sarthax/darkstar-to-valhalla/issues/83), [roadmap](slices/chocobo-raising-core/ROADMAP.md) | Integrated; partial historical runtime evidence; close remaining trainer/client gaps and mount regression |
| 7 | CHOCOBO-RACING-PREP-1 | [#87](https://github.com/sarthax/darkstar-to-valhalla/issues/87), feature/chocobo-racing | Superseded: built and pushed, not merged (see 2026-12-24 update) |
| 8 | FURNISHING-ACQUISITION-1 | feature/furnishing-acquisition-audit | Preserve drafts; review missing items/recipes and source gaps before applying any SQL |
| 9 | DSP-TRUST-RECON-1 | #61–75, #57–59, #76–84 (see [issues](https://github.com/sarthax/darkstar-to-valhalla/issues)) | Reconcile with newer Toolkit and XIHeadless work; keep research and gameplay backports separate |
| Deferred | WARDROBE5-8 | feature/wardrobe5-8-v1 | Owner-paused client work; server-side historical tests are not permission to merge/deploy |

Other integrated feature families (Assault, Salvage, Nyzul, Voidwatch/Voidwalker, RUN/GEO, Mog House, events, NPC realignment, Home Points, Abyssea) retain their catalog statuses and existing issues. Their gameplay qualification was not exhaustively reviewed in this pass.

## Upstream opportunities (2026-12-11)

- [Pinned LandSandBoat upstream research](research/LSB_UPSTREAM_REVIEW_2026-12-11.md): Chocobo Raising, Mounts, Mog Tablets and newer selected gameplay, networking, navigation and operational candidates.
- [Chocobo Racing phased roadmap](research/CHOCOBO_RACING_ROADMAP.md): offline simulation through player participation and rewards, with explicit qualification gates. LSB's October racing work is substantial but incomplete; historical local reference identities recovered; exact per-feature source baseline still unknown. See dated local POC dispositions.
- Additional candidates stay in research backlog pending local recovery and owner prioritization: furnishing quests, transport recovery, zone lifecycle, navigation, Assault tutorial/messages, Besieged donations, fishing and A.M.A.N. Trove. No new ready labels or agent assignments.

## Immediate feature findings

- Chocobo Raising head `be9e866` and Mounts head `8a903b1` are ancestors of audit main. The v1 raising tag covers Phase 0 only; no mount release tag was found. Do not relabel old tags as the current combined implementation.
- Mog Tablets v3 `11a2764` and Jugner fix `73e794d` are ancestors of main; 16/29 zones have spawn positions (18 recorded spots), 13 lack them. Event 10109 poll/list and reward details remain incomplete.
- Survival Guides v5 `ba712d6` includes the TextIDs foundation. Main shares the core engine, destination map and three guide SQL files byte-for-byte; exact v5 commit is not an ancestor. Ten historical NPC slot conflicts require current DB verification; do not blindly apply the 98-row legacy import.
- The furnishing audit documents 389 furnishings, 188 without an identified acquisition source and 17 draft recipes; no draft application is authorized.
- Existing Wardrobe 5–8 work is deferred; preserve both server-side and client research.

## Issue and reference reconciliation (2026-12-11)

All 51 catalog entries map to existing repository issues. Before metadata correction, 48 match the proposed manifest's branch/tag/status/integration text; discrepancies: #40 (Survival Guides, historically closed), #47 (VWNM, old v3/v4 references) and #55 (Raising, Phase 0 only). Preserve existing closed state, labels and history; no automatic reclassification as qualified. #24/#25 also need explicit distinction between integrated work and runtime qualification. Board state is still unverified.

Every catalog branch (including aliases), latest tag and recorded superseded tag exists remotely. Five latest tags do not identify the same commit as their retained branch:

| Slice | Branch relative to latest tag | Portability implication |
|---|---|---|
| geo-run-stat-grades | 0 ahead / 1 behind | Use frozen v1 tag rather than branch tip for that snapshot |
| mog-house-2f-patio | 3 ahead / 0 behind | Later tip includes engine packet/zone changes and documentation; qualify separately |
| run-geo-unlock-quests | 1 ahead / 0 behind | Later Luopan SQL change not in v1 |
| voidwatch-officers | 430 ahead / 0 behind | Broad integrated history; do not equate ancestor delta with a portable patch |
| chocobo-raising-core | 81 ahead / 0 behind | v1 annotated tag resolves to d45c6f5 (Phase 0); later raising needs its own qualified distribution |

### Priority portability checks

| Feature | Verified ancestry or packaging evidence | Next gate |
|---|---|---|
| Survival Guides | v5 is 3 commits ahead of TextIDs branch, changing six files; the earlier branch already contains the guide engine. Historical guide README records NPC realignment prerequisites. | Extract full feature scope against agreed target, verify 10 historical slot conflicts; do not cherry-pick only the v5 tail or blindly import all 98 rows |
| Mog Tablets | v3 is 368 commits ahead of master-dsp; compare reaches 300-file listing limit. Jugner fix is 2 commits ahead of v3, one file. Historical slice notes specify Caskets and Moghancement plus realigned NPC IDs. | Verify exact dependency tags, engine/modifier and SQL compatibility and test isolated apply; v3 is not a standalone diff |
| Chocobo Raising | Branch is 702 commits ahead of master-dsp; compare reaches 300-file listing limit. v1 is Phase 0 only; later branch is 81 commits ahead with 109 compare files. | Identify exact pre-feature base and isolate engine, persistence, migration, Lua and NPC changes; separate mount prerequisites |
| Chocobo Mounts | Branch is 727 commits ahead of master-dsp; compare reaches 300-file listing limit. No dedicated mount tag found. | Identify integration dependencies, verify packet/client compatibility, then prepare a separately reviewed distribution |

Ahead/behind figures are ancestry comparisons, not feature-only commit counts. No standalone apply/build was performed. Do not publish new slice tags or alter existing ones until the exact scope, target base and qualification are reviewed.

## Local recovery and current POC dispositions (2026-12-12)

The owner-supplied DSP-VALHALLA-RECON-1 report is a historical local inventory, not a current exhaustive scan. It confirmed local main and the live remote main matched the audit baseline; the primary checkout tracked a stale local reference. It reported 22 clean registered feature worktrees at that time, but newer local candidates now exist. Some Toolkit worktrees, archived repositories and capture contents were not fully inspected. Local commits and test results below are reported by the agents, not independently fetched or reproduced by this documentation PR. Do not publish private machine paths, credentials, raw client assets or capture archives.

### Preservation and recovered work

| Priority | Work package / recovered item | Disposition / next gate |
|---|---|---|
| P0 | DSP-VALHALLA-RECOVERY-1 | Verify backups before cleanup: local-only Topaz-Assault-Backport (reported 86 commits, 79 modified files, 41 untracked paths), DSP local refs and probe, Toolkit stashes and unpublished branch, non-Git research/evidence, configuration and retired snapshot. Full working-tree backup plus Git history, integrity check; preservation assignment proposed, completion not reported. |
| P1 | SURVIVAL-GUIDES-RECON-1 | Local test/server-sync ea404e7bd (four reported unpublished commits: TextID drift and three SG changes); compare against main, TextIDs foundation and SG v5, then contributor's three arrival fixes and payment evidence. No duplicate integration or bulk merge. |
| P1 | MOG-TABLETS-CAPTURE-MINING-1 | Historical Mog Tablet/Veralice/Raguza capture assets and Toolkit model located; mine coordinates with zone, NPC identity, provenance and position evidence. No coordinates newly verified. |
| P2 | KEYITEM-SWEEP-REVIEW-1 | Local feature/keyitem-sweep 5f35288d9f, reported 232 added KI definitions. Verify target DATs, collisions, aliases, dependency consumers before publication. |
| P2 | SUNBREEZE-ENCORE-RECOVERY-1 | Local feature/sunbreeze-mumors-encore 2179f98498, three commits stacked on KI sweep. Reported BCNM 534 scaffold, After-party Pass gating, Mumor/Ullegore, movement captures and rewards. Review scope, SQL, IDs and existing evidence before implementation or publication. |
| P2 | TOPAZ-ASSAULT-RECOVERY-1 | Compare preserved Heroines' Holdfast and Nyzul packages against DSP and Toolkit; distinguish semantic changes from line-ending churn. Separate Topaz repository, not a blanket DSP merge. |
| P2 | Toolkit recovery | Local Scenario Developer c9273e8c9 and historical Survival Guide stash (~650 added lines). Separate Toolkit review; inspect without applying/dropping stashes. |
| Later | Historical refs and archives | test/integration 0d33a4ce66, tmp/assault-rename b5068b2f17, reference/dsp-master-main 3a43646889, retired DSP snapshot 1a508afc02 and two dirty archive repos. Verify unique content and backups before any retirement. |

### Current local development (not merged or published)

| Work package | Reported candidate / evidence | Remaining gate |
|---|---|---|
| AH-PAGINATION-POC-1B/1C | ee83312b654ae59fa56c331daf9622c58969e2a8; opt-in read-only six-item display, next/prev commands, explicit empty parcels; 11 focused groups passed, Release x64 map build passed (993 warnings; baseline comparison unavailable). | Native display unverified. Reopening refreshes current page; no distinct close/open signal established. Experimental mode refuses cancel/post/bid. Reused slot identity, mixed MyISAM/InnoDB inventory/auction transaction and expiration race remain HOLD. |
| AH-PAGINATION-POC-1D | Owner authorized reuse of existing DSP test server/database and installed client for scoped native display qualification. No successful runtime receipt yet. | Verify exclusive reservation, test DB identity, recoverable fixture and before/after state; test 25 listings (6/6/6/6/1), wraps, clearing, refusal and restore. No production access. |
| CHOCOBO-RAISING-CLOSEOUT-2 | f4c538ef4e9eed8570de147d286a56f3c900f42a; documentation-only research, 27 Lua syntax checks and 3 capture-backed card tests. | Six guild NPC contracts incomplete; unchanged; first target Abd-al-Raziq. Historical runner evidence references incomplete. |
| CHOCOBO-RACING-SIM-1 | 97037d1edcf4c4c2474442ed843bcdafa8bae83c; standalone LuaJIT simulator, 11 test groups, 100 races/25,600 lane samples with no reported invariant violations, 0.402 s total. | Offline only; no retail accuracy or client playback acceptance. |
| CHOCOBO-RACING-PACKET-PREP-1 | b290288550f355fa19b61fd7601c9e38c4390f0f; 6 synthetic decoder tests, five modes/six-frame sequence; installed Circuit DAT event 210 and -5 readiness corroborated. | PARTIAL: no target-build playback capture, start flags/presentation/normal exit unresolved. Experimental serializer and gated one-shot hook proposed; no completion receipt. |
| DSP-QUALIFICATION-ENV-PREP-1 | Design ready; reuse DBtool, Toolkit fixtures/evidence and XIHeadless lease/preflight. Owner subsequently approved reuse of existing test environment for AH experiment. | Shared runtime serialized; installed DLL and seven checked DATs matched archived copies but whole-installation stock provenance unverified. Each runtime operation needs its own admission and authorization. |

AH follow-ups remain separate: AH-TRANSACTION-SAFETY-1 (engine/rollback and cross-path correctness), AH-EXPIRATION-SAFETY-1 (atomic claim and return). Do not enable mutation through paginated slots until safety is established. Existing ordinary AH behavior must remain available when the prototype is disabled.

Recommended sequence: protect recovered work first; continue the already authorized local assignments within their scopes; reconcile SG fixes and mine tablet captures offline; serialize native tests on the shared environment; review each candidate independently before any publication or integration. The board remains unverified. This documentation update does not authorize agent dispatch, new runtime work, implementation, cleanup or merges.

## Board synchronization checklist

1. Read Project #1 item list, field definitions, views and existing priorities using an authorized project-capable client; save a read-only snapshot.
2. Match existing cards by repository/issue URL and feature-slice key, not title alone. Keep closed history; create follow-up items only where no equivalent exists.
3. Map the proposed dispositions to existing field options; if integration/qualification/portability fields do not exist, propose them before changing schema. Do not repurpose the agent queue's Ready status.
4. Update only confirmed stale metadata; preserve assignments, dates, views, and project #2 workflows. Verify after changes and record before/after.
5. Revisit priorities after local recovery; no gameplay, database, client, merge or agent dispatch implied.

## Qualification rules

Historical headless tests establish only the recorded scenarios and revisions. Capture-backed versus LSB-derived behavior must be distinguished. Require a scoped test plan, exact server/client identity, migration safety and owner approval for later live tests. Portable distributions need a verified base/dependency list and a clean apply/build check independent of main.
