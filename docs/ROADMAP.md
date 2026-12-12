# DSP-Valhalla restart roadmap

Remote audit: 2026-12-11, main [f1b568a](https://github.com/sarthax/darkstar-to-valhalla/commit/f1b568a47d21e45942e701f164b2566d379e20d5). This is a proposed restart sequence, not a release decision, live test authorization or assertion about the deployed Valhalla server.

## Sources of truth

- [Tagged slice catalog](slices/STATUS.json): historical tag and retained branch inventory.
- This roadmap: work packages, evidence gaps and proposed priorities.
- [Valhalla Roadmap — Project #1](https://github.com/users/sarthax/projects/1): planning view. Its item/field state was not accessible to the remote audit; reconcile manually or with an authorized project-capable client.
- [Unified Agent Work Board — Project #2](https://github.com/users/sarthax/projects/2): agent execution queue. Existing [add-to-project workflow](../.github/workflows/add-to-project.yml) targets #2, not #1. Do not redirect it or dispatch workers as part of this change.

Track integration (ancestry or verified equivalent content), development disposition, qualification (none/partial/qualified with dated evidence), and portability (dependencies and exact base) independently. Preserve existing issue history, branches, tags and historical evidence. A closed historical issue or integrated branch does not prove feature completeness.

## Remote reconciliation snapshot

84 branches including main: 71 non-main branch heads reachable from main; 11 development branches with unique commits; historical upstream master separately divergent. Eight open PRs and 51 open non-PR issues before this reconciliation issue/PR. Local checkouts, stashes, commits, test assets and DB/deployment state unknown.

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
| 1 | DSP-VALHALLA-RECON-1 | Local agent inventory | Pending: recover all worktrees, uncommitted work, stashes and local evidence without mutations |
| 2 | DSP-SLICE-RECON-1 | [#85](https://github.com/sarthax/darkstar-to-valhalla/issues/85) | Documentation review: align catalog, README, feature status and board |
| 3 | DSP-SAFETY-FIX-1 | [#51](https://github.com/sarthax/darkstar-to-valhalla/pull/51), [#60](https://github.com/sarthax/darkstar-to-valhalla/issues/60) | Review inventory sort guard and ambiguous two-safe garden mutation separately; offline/build gates before runtime |
| 4 | SURVIVAL-GUIDES-COLLAB-1 | [#40](https://github.com/sarthax/darkstar-to-valhalla/issues/40), [#42](https://github.com/sarthax/darkstar-to-valhalla/issues/42), [slice](slices/survival-guides/README.md) | Core integrated; retain historical closed issues, track new collaboration and qualification separately. Obtain contributor's exact base, three arrival fixes, payment fix and 98-destination evidence |
| 5 | MOG-TABLETS-CLOSEOUT-1 | [#24](https://github.com/sarthax/darkstar-to-valhalla/issues/24), [#25](https://github.com/sarthax/darkstar-to-valhalla/issues/25), [status](slices/mog-tablets-super-kupowers/KUPOPOWER_STATUS.md) | Integrated; recover coordinates and captures, qualify all powers and tablet cycle |
| 6 | CHOCOBO-RAISING-CLOSEOUT-1 | [#55](https://github.com/sarthax/darkstar-to-valhalla/issues/55), [#83](https://github.com/sarthax/darkstar-to-valhalla/issues/83), [roadmap](slices/chocobo-raising-core/ROADMAP.md) | Integrated; partial historical runtime evidence; close remaining trainer/client gaps and mount regression |
| 7 | CHOCOBO-RACING-PREP-1 | No dedicated published racing branch located | Recover local research first; scope full racing separately from raising competition, including Chocobucks and vendors; no implementation authorization |
| 8 | FURNISHING-ACQUISITION-1 | feature/furnishing-acquisition-audit | Preserve drafts; review missing items/recipes and source gaps before applying any SQL |
| 9 | DSP-TRUST-RECON-1 | #61–75, #57–59, #76–84 (see [issues](https://github.com/sarthax/darkstar-to-valhalla/issues)) | Reconcile with newer Toolkit and XIHeadless work; keep research and gameplay backports separate |
| Deferred | WARDROBE5-8 | feature/wardrobe5-8-v1 | Owner-paused client work; server-side historical tests are not permission to merge/deploy |

Other integrated feature families (Assault, Salvage, Nyzul, Voidwatch/Voidwalker, RUN/GEO, Mog House, events, NPC realignment, Home Points, Abyssea) retain their catalog statuses and existing issues. Their gameplay qualification was not exhaustively reviewed in this pass.

## Immediate feature findings

- Chocobo Raising head `be9e866` and Mounts head `8a903b1` are ancestors of audit main. The v1 raising tag covers Phase 0 only; no mount release tag was found. Do not relabel old tags as the current combined implementation.
- Mog Tablets v3 `11a2764` and Jugner fix `73e794d` are ancestors of main; 16/29 zones have spawn positions (18 recorded spots), 13 lack them. Event 10109 poll/list and reward details remain incomplete.
- Survival Guides v5 `ba712d6` includes the TextIDs foundation. Main shares the core engine, destination map and three guide SQL files byte-for-byte; exact v5 commit is not an ancestor. Ten historical NPC slot conflicts require current DB verification; do not blindly apply the 98-row legacy import.
- The furnishing audit documents 389 furnishings, 188 without an identified acquisition source and 17 draft recipes; no draft application is authorized.
- Existing Wardrobe 5–8 work is deferred; preserve both server-side and client research.

## Board synchronization checklist

1. Read Project #1 item list, field definitions, views and existing priorities using an authorized project-capable client; save a read-only snapshot.
2. Match existing cards by repository/issue URL and feature-slice key, not title alone. Keep closed history; create follow-up items only where no equivalent exists.
3. Map the proposed dispositions to existing field options; if integration/qualification/portability fields do not exist, propose them before changing schema. Do not repurpose the agent queue's Ready status.
4. Update only confirmed stale metadata; preserve assignments, dates, views, and project #2 workflows. Verify after changes and record before/after.
5. Revisit priorities after local recovery; no gameplay, database, client, merge or agent dispatch implied.

## Qualification rules

Historical headless tests establish only the recorded scenarios and revisions. Capture-backed versus LSB-derived behavior must be distinguished. Require a scoped test plan, exact server/client identity, migration safety and owner approval for later live tests. Portable distributions need a verified base/dependency list and a clean apply/build check independent of main.
